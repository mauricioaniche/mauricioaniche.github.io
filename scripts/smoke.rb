require 'jekyll'
require 'nokogiri'
require 'json'
require 'set'
require 'uri'
require 'time'

root = File.expand_path(ARGV.fetch(0, '_site'))
site = Jekyll::Site.new(Jekyll.configuration('quiet' => true))
site.read
origin = site.config.fetch('url') + site.baseurl.to_s
checks = 0
assert = lambda do |condition, message|
  raise message unless condition
  checks += 1
end
file_for = lambda do |url|
  path = URI::DEFAULT_PARSER.unescape(URI.parse(url).path).delete_prefix(site.baseurl.to_s).sub(%r{^/}, '')
  [File.join(root, path), File.join(root, "#{path}.html"), File.join(root, path, 'index.html')].find { |file| File.file?(file) }
end
assert.call(%w[vendor node_modules scripts docs AGENTS.md Gemfile].none? { |path| File.exist?(File.join(root, path)) }, 'Build leaked development files')
assert.call(site.config['url'] == "https://#{File.read('CNAME').strip}", 'CNAME and canonical host disagree')
html = Dir[File.join(root, '**/*.html')].to_h { |file| [file, Nokogiri::HTML(File.read(file))] }
sitemap = Nokogiri::XML(File.read(File.join(root, 'sitemap.xml'))) { |config| config.strict }
sitemap_urls = sitemap.xpath('//*[local-name()="loc"]').map(&:text)
assert.call(sitemap_urls.any?, 'Empty sitemap')
sitemap_urls.each do |url|
  assert.call(url.start_with?("#{origin}/") && file_for.call(url), "Missing or foreign sitemap URL: #{url}")
end
external_redirects = AgenteZeroRedirects.new.destinations(site)
external_redirects.each do |path, target|
  file = file_for.call(path)
  assert.call(file, "Missing Agente Zero redirect: #{path}")
  document = html.fetch(file)
  assert.call(document.at_css('link[rel="canonical"]')&.[]('href') == target &&
    document.at_css('meta[http-equiv="refresh"]')&.[]('content') == "0; url=#{target}" &&
    document.at_css('meta[name="robots"]')&.[]('content') == 'noindex' &&
    !sitemap_urls.include?("#{origin}#{path}") && !document.at_css('[data-pagefind-body]'),
    "Invalid Agente Zero redirect: #{path}")
end
content_page = html.fetch(file_for.call('/conteudo'))
agentezero_url = site.config.fetch('agentezero_url')
assert.call(content_page.css('.site-nav a').any? { |link| link.text == 'IA' && link['href'] == agentezero_url }, 'IA menu link has the wrong destination')
assert.call(content_page.at_css('section[aria-labelledby="agente-zero"] .button')&.[]('href') == agentezero_url, 'Missing Agente Zero CTA')
external_redirect_files = external_redirects.keys.map { |path| file_for.call(path) }.to_set
site.collections.fetch('media').docs.each do |doc|
  next if doc.data['last_modified_at'] || doc.data['sitemap'] == false
  entry = sitemap.xpath('//*[local-name()="url"]').find { |node| node.at_xpath('./*[local-name()="loc"]').text == "#{origin}#{doc.url}" }
  lastmod = entry&.at_xpath('./*[local-name()="lastmod"]')&.text
  assert.call(lastmod == doc.data['published_on']&.to_s, "Sitemap invents a media modification date: #{doc.url}")
end
html.each do |file, document|
  next if external_redirect_files.include?(file)

  canonical = document.at_css('link[rel="canonical"]')&.[]('href')
  assert.call(canonical && canonical.start_with?("#{origin}/") && (file_for.call(canonical) == file || (document.at_css('meta[http-equiv="refresh"]') && file_for.call(canonical))), "Invalid canonical: #{file}")
  document.css('meta[property="og:url"], link[hreflang], link[type="application/rss+xml"]').each do |node|
    url = node['content'] || node['href']
    assert.call(url.start_with?("#{origin}/") && file_for.call(url), "Invalid discovery URL: #{url}")
  end
  assert.call(!File.read(file).match?(/analytics\.js|UA-10934071-4/), "Universal Analytics remains: #{file}")
  if document.at_css('meta[name="robots"]')&.[]('content').to_s.include?('noindex')
    assert.call(!sitemap_urls.include?(canonical), "Noindex URL in sitemap: #{canonical}")
  end
  document.css('script[type="application/ld+json"]').each do |script|
    graph = JSON.parse(script.text)
    assert.call(graph['@context'] == 'https://schema.org' && graph['@graph'].any?, "Invalid JSON-LD: #{file}")
    graph['@graph'].select { |entry| entry['@type'] == 'BlogPosting' }.each do |article|
      assert.call(%w[headline datePublished dateModified inLanguage image mainEntityOfPage isPartOf author].all? { |key| article[key] }, "Incomplete article schema: #{file}")
      assert.call(article['url'] == canonical && article['mainEntityOfPage']['@id'] == canonical, "Article canonical differs: #{file}")
    end
  end
end
indexable = html.select { |_, document| sitemap_urls.include?(document.at_css('link[rel="canonical"]')&.[]('href')) }
%w[title description].each do |field|
  values = indexable.map do |file, document|
    value = field == 'title' ? document.at_css('title')&.text : document.at_css('meta[name="description"]')&.[]('content')
    assert.call(value && !value.strip.empty?, "Missing #{field}: #{file}")
    assert.call(value != site.config['description'], "Generic site description: #{file}") if field == 'description'
    [value, file]
  end
  duplicates = values.group_by(&:first).select { |_, entries| entries.size > 1 }
  assert.call(duplicates.empty?, "Duplicate #{field}: #{duplicates.values.flatten(1).map(&:last).join(', ')}")
end
responsive = site.data.fetch('responsive_images')
image_metadata = site.data.fetch('image_metadata')
responsive.each do |original, image|
  assert.call(file_for.call(original), "Missing original image: #{original}")
  image.fetch('variants').each do |variant|
    file = file_for.call(variant.fetch('url'))
    metadata = image_metadata[variant.fetch('url')]
    assert.call(file && File.size(file) == variant.fetch('bytes') && metadata && metadata['width'] == variant['width'] && metadata['height'] == variant['height'], "Missing or stale responsive image: #{variant['url']}")
  end
end
html.each do |file, document|
  document.css('.post-hero-image, .publication-cover, .card-image-link img, .hero-portrait > img, .research-card-meta img, .book-cover-link img, .my-photo').each do |image|
    original = image['src'].delete_prefix(site.baseurl.to_s)
    next unless responsive.key?(original)
    variants = image['srcset'].to_s.split(',').map(&:strip)
    expected = responsive.fetch(original).fetch('variants').map { |variant| "#{site.baseurl}#{variant['url']} #{variant['width']}w" }
    assert.call(variants == expected && !image['sizes'].to_s.empty?, "Missing responsive cover or sizes: #{file}: #{original}")
  end
end
posts = site.collections.fetch('blog').docs.reject { |post|
  post.data['noindex'] || post.data['sitemap'] == false || post.data['hide_from_list'] || (!site.future && post.date > site.time)
}
images = []
posts.each do |post|
  file = file_for.call(post.url)
  assert.call(file, "Missing post: #{post.url}")
  document = html.fetch(file)
  image = document.at_css('meta[property="og:image"]')&.[]('content')
  assert.call(image && image.start_with?(origin) && file_for.call(image), "Missing post image: #{post.url}")
  images << image
  assert.call(document.at_css('meta[property="og:image:width"]') && document.at_css('meta[property="og:image:height"]'), "Missing image dimensions: #{post.url}")
  assert.call(document.at_css('script[type="application/ld+json"]'), "Missing article schema: #{post.url}")
  related = document.css('.related-posts a').map { |node| node['href'] }
  assert.call(related.size == [3, posts.size - 1].min && related.uniq == related && !related.include?(post.url), "Invalid related posts: #{post.url}")
  related.each { |url| assert.call(file_for.call(url), "Broken related link: #{url}") }
  conversation = site.data.fetch('conversations', {}).fetch(post.data['slug'], {})
  conversation.fetch('comments', []).each do |comment|
    assert.call(%w[author source url text].all? { |key| comment[key].is_a?(String) && !comment[key].strip.empty? }, 'Incomplete imported comment')
    url = URI.parse(comment['url'])
    hosts = comment['source'] == 'LinkedIn' ? %w[linkedin.com www.linkedin.com] : %w[x.com www.x.com twitter.com www.twitter.com]
    assert.call(%w[LinkedIn X].include?(comment['source']) && url.scheme == 'https' && hosts.include?(url.host), 'Invalid comment source')
    Time.iso8601(comment['published_at']) if comment['published_at']
    assert.call(document.at_css('.post-conversation')&.text&.include?(comment['text']), "Comment missing from article: #{post.url}")
  end
end
site.data.fetch('conversations', {}).each_key do |slug|
  assert.call(posts.any? { |post| post.data['slug'] == slug }, "Conversation has no public post: #{slug}")
end
assert.call(images.uniq.size == images.size, 'Posts share a social image')
{ 'feed.xml' => posts.reject { |post| post.data['lang'] == 'en' }, 'en/feed.xml' => posts.select { |post| post.data['lang'] == 'en' } }.each do |filename, entries|
  feed = Nokogiri::XML(File.read(File.join(root, filename))) { |config| config.strict }
  items = feed.css('item')
  assert.call(items.size == [50, entries.size].min, "Wrong feed item count: #{filename}")
  items.each do |item|
    assert.call(item.at_css('description').text.include?('<p>'), "Feed lacks full HTML: #{item.at_css('link').text}")
    enclosure = item.at_css('enclosure')
    image = enclosure && file_for.call(enclosure['url'])
    assert.call(image && File.size(image) == enclosure['length'].to_i && enclosure['type'].start_with?('image/'), 'Invalid RSS enclosure')
    assert.call(file_for.call(item.at_css('link').text), 'Missing feed destination')
  end
end
%w[llms.txt llms-full.txt].each do |filename|
  content = File.read(File.join(root, filename))
  assert.call(content.start_with?('# ') && !content.match?(/\{%|\{\{/), "Missing or unresolved LLM export: #{filename}")
end
full = File.read(File.join(root, 'llms-full.txt'))
posts.each { |post| assert.call(full.include?("URL: #{origin}#{post.url}\n"), "Post missing from LLM export: #{post.url}") }
robots = File.read(File.join(root, 'robots.txt'))
assert.call(robots.include?("Sitemap: #{origin}/sitemap.xml"), 'Missing sitemap in robots.txt')
index = html.fetch(file_for.call('/indice'))
taxonomy = site.data.fetch('ai_topics') + site.data.fetch('index_terms').fetch('entries')
term_ids = taxonomy.map { |term| term.fetch('id') }
assert.call(term_ids.uniq == term_ids, 'Duplicate taxonomy IDs')
site.collections.fetch('blog').docs.each do |post|
  tags = Array(post.data['tags'])
  assert.call(!tags.include?('ia'), "IA blog post belongs in Agente Zero: #{post.url}")
  assert.call(tags.any? && tags.uniq == tags && (tags - term_ids).empty?, "Missing, duplicate or unknown blog tags: #{post.url}")
end
catalog_urls = index.css('#index-titulos [data-index-reference] > a').map { |node| node['href'] }
posts.each do |post|
  assert.call(catalog_urls.count(post.url) == 1, "Post missing or repeated in title index: #{post.url}")
  article = html.fetch(file_for.call(post.url))
  assert.call(article.css('.article-topics > li').size == post.data['tags'].size, "Blog tags are not all visible: #{post.url}")
  post.data['tags'].each do |id|
    references = index.css("#verbete-#{id} [data-index-reference] > a").map { |node| node['href'] }
    assert.call(references.include?(post.url), "Tagged post missing from index term #{id}: #{post.url}")
  end
  article.css('.article-topics a').each do |link|
    assert.call(file_for.call(link['href']), "Broken topic link: #{link['href']}")
  end
end
index.css('[data-index-term]').each do |term|
  id = term['id'].delete_prefix('verbete-')
  page = html.fetch(file_for.call("/indice/#{id}/"))
  expected = term.css('[data-index-reference] > a').map { |node| node['href'] }.sort
  actual = page.css('.index-entry-references > li > a').map { |node| node['href'] }.sort
  assert.call(expected == actual, "Index term associations differ: #{id}")
end
JSON.parse(File.read('scripts/published-urls.json')).each do |url|
  assert.call(file_for.call(url), "Previously published URL disappeared: #{url}")
end
search = JSON.parse(File.read(File.join(root, 'pagefind/pagefind-entry.json')))
indexed = html.values.count { |document| document.at_css('[data-pagefind-body]') }
assert.call(search.fetch('languages').values.sum { |language| language.fetch('page_count') } == indexed, 'Pagefind skipped content')
%w[pagefind.js pagefind-ui.js pagefind-ui.css].each do |asset|
  assert.call(File.size?(File.join(root, 'pagefind', asset)), "Missing search asset: #{asset}")
end
puts "#{checks} checks passed: #{posts.size} posts, #{sitemap_urls.size} sitemap URLs, #{index.css('[data-index-term]').size} term pages."
