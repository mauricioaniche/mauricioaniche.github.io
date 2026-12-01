---
title: "Vibe coding e camadas de contexto"
layout: post
date: "2027-01-14T00:00:00-03:00"
category: Engenharia
tags: [ia, arquitetura, contexto, guardrails, produto, vibe-coding]
description: "Como uma camada de contexto compartilhada pode sustentar aplicações criadas por usuários e sistemas centrais mantidos por devs, a partir da proposta de Rod Johnson."
image: "/assets/images/content/editorial-3d/blog-2027-01-14-vibe-coding-e-camadas-de-contexto.jpg"
image_alt: "Estruturas pequenas e diferentes compartilham uma base translúcida com encaixes e conexões comuns."
---

O Rod Johnson, criador do Spring, escreveu um texto legal, *The Personal Software Platform: Making User-Owned Applications Safe* (em tradução livre, *A plataforma de software pessoal: tornando seguros os aplicativos que pertencem ao usuário*).

O texto traz provocações muito interessantes.

- As pessoas não técnicas da empresa não vão parar de vibe codar. O que precisamos fazer é garantir que elas consigam vibe codar com segurança.
- Escrever código já não é mais vantagem nenhuma pro dev. Mas arquitetura, sim.
- Antes, os devs precisavam “adivinhar” qual interface o usuário gostaria de ter, e o usuário tinha que usar aquela interface fixa, quer quisesse, quer não. Agora, com IA, cada um pode construir sua própria interface.
- Enquanto as pessoas criam suas próprias UIs, o trabalho do dev é garantir que a camada de contexto tenha as informações necessárias, como identidade, integrações, dados e fluxos de trabalho, além dos guardrails.
- Com a camada de contexto certa, a UI importa menos. Nas palavras do Rod, “Não precisamos confiar no código gerado. Precisamos confiar nos limites dentro dos quais ele é executado.”

Mais uma frase do Rod me marcou. “O futuro não consiste em milhares de aplicações mantidas individualmente, cada uma com sua própria pilha tecnológica. Trata-se, sim, de capacidades de negócio estáveis, disponibilizadas por meio de interfaces de usuário cada vez mais personalizadas, dinâmicas e descartáveis.”

Visão muito interessante mesmo. Uma camada que centraliza todo o contexto me parece um caminho natural pra esse novo mundo agêntico. Quanto mais código os agentes escrevem, mais precisamos desse contexto compartilhado pra que eles possam trabalhar com eficiência e qualidade.

Uma coisa que ainda não me é clara é se todo mundo vai querer customizar suas interfaces. Com uma interface padrão, você aprende uma vez e segue usando.

Customizar é legal e já era fácil em ferramentas de BI e low-code. Agora é mil vezes mais fácil, pois basta um prompt. Ainda assim, meu chute é que a maioria das pessoas vai preferir pagar pra alguém fazer isso.

Pequenas aplicações de que você precisa na hora, como dashboards, relatórios dinâmicos, microapps com formulários e micro-SaaS, vão sim ser criadas por pessoas não técnicas na hora. Elas nem vão perceber que estão vibe-codando. Um prompt ou uma mensagem de áudio vai gerar o dashboard que elas querem.

Agora, com UIs mais “pesadas”, como o CRM da empresa ou um processo de vendas mais complexo, ainda acho que pouca gente de fora da engenharia vai querer pôr a mão na massa.

Então, eu complementaria o gráfico do Rod. Manteria a camada de contexto como ele propôs. Acima dela ficariam as aplicações de usuário, que qualquer um pode criar, e as aplicações centrais da empresa, que continuam sendo mantidas por devs.

<figure style="margin: 32px 0;">
  <a href="{{ '/assets/images/blog/versoes-camada-de-contexto.png' | relative_url }}">
    <img src="{{ '/assets/images/blog/versoes-camada-de-contexto.png' | relative_url }}" alt="Na proposta de Rod Johnson, vários tipos de aplicativos usam uma camada de contexto compartilhada. Na minha versão, a mesma camada atende tanto aos apps criados pelos usuários quanto aos apps centrais mantidos por desenvolvedores." width="1536" height="1024" loading="lazy" decoding="async">
  </a>
  <figcaption>As duas propostas compartilham identidade, integrações, fluxos de trabalho e acesso a dados. Na minha versão, a camada atende explicitamente tanto aos apps criados pelos usuários quanto aos apps centrais da empresa.</figcaption>
</figure>

[Leia o artigo original de Rod Johnson no Medium](https://medium.com/@springrod/the-personal-software-platform-making-user-owned-applications-safe-9f79b88a1e6a).
