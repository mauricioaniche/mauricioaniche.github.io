require 'uri'

class AgenteZeroRedirects < Jekyll::Generator
  priority :high

  def generate(site)
    destinations(site).each do |path, target|
      page = Jekyll::PageWithoutAFile.new(site, site.source, '', 'redirect.html')
      page.data = { 'permalink' => path, 'redirect_to' => target, 'sitemap' => false }
      site.pages << page
    end
  end

  def destinations(site)
    home = site.config.fetch('agentezero_url')
    posts = site.data.fetch('agentezero_posts').to_h { |path| [path, URI.join(home, path).to_s] }
    posts.merge('/ia' => home)
  end
end
