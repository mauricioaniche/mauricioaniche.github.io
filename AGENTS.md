# Trabalho neste site

Este é um site Jekyll. O acervo fica em `_blog`, `_media`, `_talks` e
`_publications`. Preserve datas, URLs, categorias, tags e conteúdo ao trocar
ilustrações. Mantenha `ia` entre as tags quando inteligência artificial for assunto central;
essa tag alimenta a página `/ia` sem substituir as categorias existentes.

## Agendamento de novos posts

Ao escrever um novo post, prepare a publicação no blog, no Substack e
em dois formatos no LinkedIn: post de texto e carrossel.

1. Consulte os próximos agendamentos do LinkedIn pelo Alun Creators e escolha a
   primeira data disponível na agenda da conta, no fuso `America/Sao_Paulo`.
   Use a cadência da conta e as orientações em `docs/social-posts.md` para definir
   o horário. Confirme com o usuário o texto e a data que ainda não tiverem sido
   aprovados, conforme o fluxo de agendamento do Alun Creators.
2. Use a mesma data no front matter do artigo em `_blog`, seguindo a convenção
   de horário do site. Valide o build e deixe a entrada no deploy que alimenta a
   publicação agendada. Ao incluir a URL do blog no LinkedIn, considere o horário
   da reconstrução diária descrito em `docs/site-maintenance.md`.
3. Agende o texto do LinkedIn pelo Alun Creators. Prepare os slides com o
   projeto `../instagram-carrossel`, seguindo a revisão editorial do projeto.
   Exporte os slides em ordem num PDF e agende-o como carrossel do LinkedIn
   por meio de um post editorial com mídia no Alun Creators. Use a mesma data
   para os dois formatos e a cadência da conta para definir os horários.
4. Confira a data e o horário salvos para o post de texto no LinkedIn, no fuso
   `America/Sao_Paulo`. Abra o site do Substack no Chrome e use o painel da
   Agente Zero para agendar o artigo completo, com a capa do blog, para a mesma
   data e o mesmo horário. Inclua a publicação no site e o envio por e-mail e
   pelo app.
5. Quando o usuário também pedir o carrossel do Instagram, use
   `../instagram-carrossel` para preparar os PNGs e a legenda. Agende o carrossel
   pelo painel do Voapost na mesma data, respeitando a cadência do Instagram.
6. Confira as datas e os horários de cada publicação na agenda de cada canal
   e a data de publicação no blog. Se houver dúvida após uma tentativa,
   consulte a agenda antes de repetir a operação para evitar duplicatas.

## SEO, imagens e leitura em celular

Ao adicionar ou atualizar uma página ou entrada do acervo:

- Escreva uma `description` própria, fiel ao conteúdo. Não reutilize a descrição
  geral do site nem descrições de outras páginas. Use um título que identifique
  o assunto; nas páginas fixas, `seo_title` permite contextualizar o título do
  navegador e dos previews sem alterar o `title` exibido na página.
- Preserve as URLs publicadas, datas originais e referências. Não invente datas
  de atualização, credenciais, resultados ou promessas de visibilidade em IA.
- Para capas, retratos e cards, reutilize `_includes/responsive-image.html` com
  `src`, `alt` e `sizes` adequado à largura real no layout. Imagens decorativas
  nos cards com título adjacente devem manter `alt` vazio. Use `loading='lazy'`
  fora da primeira tela; a foto principal mantém `fetchpriority='high'`.
- Execute `npm run assets` depois de adicionar ou mudar imagens ou metadados.
  O comando gera WebP responsivo, cards sociais e os manifestos em `_data/`.
  Versione os derivados e manifestos junto da alteração. Não edite os arquivos
  gerados manualmente. Preserve os originais, os downloads e as imagens de
  compartilhamento; não aplique conversão em massa a gráficos internos.
- Confira no Chrome a página e o card em desktop e em uma janela de 375 px.
  URLs extensas devem quebrar dentro do texto, sem aumentar a largura da página.
  Tabelas e blocos de código devem rolar em seus próprios contêineres. Verifique
  também qual imagem o navegador carregou, sua nitidez e o recorte.
- Antes de publicar, rode `npm run build` e
  `bundle exec ruby scripts/check-publishing.rb`. O smoke test impede descrições
  genéricas ou duplicadas, títulos duplicados e imagens responsivas ausentes.
  Depois do deploy, confira a versão publicada; o build local não comprova
  indexação, tráfego ou citações em respostas de IA.

## Índice remissivo

Sempre que adicionar um artigo ou outra entrada ao acervo, revise o índice
remissivo em `/indice`. Confira se a nova entrada aparece nos verbetes
pertinentes e na lista completa por título. Reutilize os assuntos de
`_data/ai_topics.yml` e revise os verbetes, aliases e categorias em
`_data/index_terms.yml`, acrescentando termos quando necessário para cobrir
os assuntos, pessoas, empresas, ferramentas e obras do novo conteúdo.
Evite verbetes duplicados e associações indevidas. Gere o site e confira
os links, as contagens, a busca e os filtros antes de publicar.

## Assuntos dos artigos de IA

Além de `ia`, atribua tags específicas aos artigos do blog e artigos externos.
Use os identificadores e nomes em `_data/ai_topics.yml`, por exemplo
`tags: [ia, revisao-de-codigo, testes]`. Escolha assuntos centrais que ajudem
quem quer se aprofundar; evite marcar toda menção incidental. Tags de modelos
e ferramentas, como `kimi`, `opencode` e `codex`, devem indicar discussão
relevante sobre eles. Reutilize a taxonomia existente e acrescente um assunto
novo ao arquivo de dados somente quando houver necessidade real.

A página `/ia` deriva os filtros dessa taxonomia e dos artigos de cada seção.
Mantenha as tags no front matter para que os filtros, contagens, links e
paginação funcionem juntos. Confira combinações de tags e a navegação em celular.

## Favoritos da página de IA

Para destacar uma entrada de qualquer coleção na primeira seção de `/ia`,
mantenha a tag `ia` e adicione `ia_favorite: 1` ao front matter, usando um
número para definir sua posição (menores primeiro). A seleção é manual;
remova esse campo para retirar a entrada dos favoritos. Ela continua também
na seção do seu tipo de conteúdo.

## Ilustrações das entradas

O usuário aprovou em 15/10/2026 um estilo de **cartoon editorial alegre,
colorido e divertido**. Cada entrada deve ter uma imagem própria, relacionada
ao conteúdo. Isso vale para posts, podcasts, artigos externos, palestras e
publicações científicas. Não volte a usar a mesma imagem genérica em várias
entradas.

### Referências aprovadas

Veja as cinco amostras em `assets/images/blog/cartoon/` e seus prompts em
`assets/images/blog/cartoon/prompts.json`. Exemplos:

- `julgamento-engenheiro-cartoon.jpg`: humano e robô escolhendo uma ponte.
- `testando-agentes-cartoon.jpg`: robôs num circuito de testes.
- `senso-critico-ia-cartoon.jpg`: pessoa refletindo sobre um quebra-cabeça.
- `repensar-code-review-cartoon.jpg`: revisão colaborativa numa esteira.
- `seguranca-ia-cartoon.jpg`: inspeção de um escudo remendado.

### Direção de arte

- Cartoon 2D com formas arredondadas, personagens expressivos, contornos
  desenhados à mão, sombreamento suave de guache e textura discreta de papel.
- Cores vivas, luz acolhedora e clima otimista. Evite aparência corporativa
  genérica, fundos escuros repetidos e a repetição de um único ícone.
- Uma cena concreta que comunique a ideia central do texto. Leia o título e o
  conteúdo antes de escolher a metáfora. Varie cenários, enquadramentos,
  personagens, objetos e paletas entre entradas próximas.
- Robôs só quando fizerem sentido para o assunto. Podcasts podem incluir uma
  conversa com microfones e elementos do tema. Não use a mesma dupla de
  microfones como única diferença entre episódios.
- Pessoas ilustradas são personagens genéricos; não represente convidados ou
  autores como se fossem retratos reais.
- Nas publicações científicas, a capa é uma metáfora editorial, não uma figura
  de resultados. Não invente gráficos, estatísticas ou conclusões do estudo.
- Não inclua texto, títulos, letras, números, trechos de código, marcas,
  assinaturas ou marcas-d'água dentro da imagem.
- Composição horizontal em proporção 8:5. Rostos e objetos importantes devem
  ficar na região central, com margens para o corte dos cards. A cena precisa
  continuar legível como miniatura.

### Geração e integração

1. Use a skill `imagegen` e o gerador de imagens integrado, conforme as
   capacidades disponíveis. Gere uma imagem por entrada. Não substitua a
   geração por um SVG ou por um desenho feito em código. Prefira configurações
   econômicas se a ferramenta oferecer esse controle, sem mudar de modelo ou
   exigir uma chave de API desnecessariamente.
2. Use o modelo de prompt abaixo e uma cena diferente para o conteúdo novo.
   Consulte também `assets/images/content/cartoon/prompts.json`, que registra
   os prompts e a cobertura da migração do acervo.
3. Inspecione as imagens antes de entregar ou publicar o trabalho: assunto,
   estilo, anatomia, enquadramento, ausência de texto e legibilidade no card.
   Para lotes grandes, revise também galerias de miniaturas para detectar
   repetições. Corrija problemas relevantes encontrados nessa revisão.
4. Preserve o original gerado. Salve uma cópia otimizada para web em
   `assets/images/content/cartoon/<colecao>-<slug>.jpg`. Nunca deixe a imagem
   referenciada pelo site apenas no diretório pessoal do gerador.
5. Para imagens opacas, use JPEG com aproximadamente 1200 px de largura e
   qualidade 80–85. No macOS, uma conversão possível é:

   ```sh
   sips -s format jpeg -s formatOptions 80 --resampleWidth 1200 \
     original.png --out assets/images/content/cartoon/colecao-slug.jpg
   ```

6. Atualize `image` e `image_alt` no front matter. A descrição alternativa deve
   descrever a cena de forma breve em português. Não altere imagens internas
   de gráficos científicos, slides ou diagramas originais ao trocar a capa.
7. Registre o prompt e o arquivo final no manifesto, preservando as entradas
   anteriores. Não regenere imagens já aprovadas sem necessidade.
8. Gere o site e confira o card e a página de detalhe em desktop e celular.
   Verifique que o arquivo existe, carrega corretamente e é exclusivo daquela
   entrada. Confirme que não houve alteração em datas, links ou textos.

### Modelo de prompt

```text
Use case: illustration-story.
Asset type: landscape editorial cover for a software engineering website.
Article title and short synopsis: [context only, do not render as text].
Scene: [specific metaphor for this entry, distinct from neighboring covers].
Style: cheerful colorful hand-painted 2D cartoon; rounded expressive adult
characters, hand-drawn dark outlines, gentle gouache shading, subtle paper
grain. Happy, playful, welcoming. Use robots only if relevant to the subject.
Palette: [a distinct harmonious combination of vivid colors].
Composition: horizontal 8:5; readable at thumbnail size; keep important faces
and objects inside the central 85 percent; generous cropping margins.
One complete scene, no collage or panels. No text, letters, numbers, code,
logos, signatures or watermark. Editorial metaphor, not scientific results.
```
