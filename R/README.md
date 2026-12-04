# `R/` — motor do site

Para manter o conteúdo, você não precisa mexer aqui. Este guia é para quem
for mudar o funcionamento do site.

| Arquivo | Papel |
|---|---|
| `build_site.R` | Função principal `build_site()`: lê dados, renderiza páginas, perfis, posts, gera a raiz, 404, sitemap e o relatório de traduções. Também cria o ambiente `labsite`, onde vivem todas as funções. |
| `utils.R` | Utilitários: idiomas (`escolhe()`, `campo()`, `tr()`), links relativos (`url()`, `asset()`), markdown (`md()`), datas, preenchimento do layout (`preenche()`). |
| `components.R` | `monta_projetos()` (junta os projetos das fichas e de `data/projetos.yml`, resolve `dentro_de`) e as funções chamadas dentro dos `.Rmd`: `destaques()`, `projetos()`, `publicacoes()`, `pessoas()`, `recursos()`, `ultimas_postagens()`, `pessoa()`, `n_membros()`... |
| `novo.R` | Atalhos `nova_pessoa()` e `novo_post()`. |

## Dependências

Só `rmarkdown`, `knitr`, `yaml` e `commonmark`, mais o Pandoc. Os pacotes
usados *dentro* de posts não são dependências do site (ver `_freeze/` em
`blog/README.md`).

## Como uma página é gerada

1. `carrega_paginas_conteudo()` lê o cabeçalho de cada `.Rmd` e monta um
   registro (`.site$paginas`) com idioma, `key` e caminho. Isso acontece
   **antes** de renderizar, para que `url()` funcione em qualquer página.
2. `renderiza_rmd()` copia o `.Rmd` para `_build/`, roda
   `rmarkdown::render()` com `html_fragment()` (gera só o miolo) num ambiente
   que enxerga as funções de `components.R`.
3. `grava_pagina()` encaixa o miolo em `layouts/base.html`, com menu, troca
   de idioma, metadados `hreflang` e rodapé, e grava `_site/<caminho>/index.html`.

O estado da página atual (idioma, prefixo relativo até a raiz) fica em
`.site$lang` e `.site$root`. Todos os links são relativos, gerados por
`url()`, `asset()` e `url_pessoa()`.

## Pontos de extensão comuns

- **Novo componente** (ex.: lista de eventos a partir de `data/eventos.yml`):
  carregue o YAML em `build_site()` (`.site$eventos <- le_yaml(...)`) e crie
  a função em `components.R` retornando `html_bloco(...)`.
- **Novo campo na ficha pessoal:** edite `gera_pessoa()` em `build_site.R`
  e acrescente o rótulo em `data/i18n.yml`.
- **Novo idioma:** acrescente-o em `idiomas:` no `_config.yml`, crie
  `content/<idioma>/`, blocos `<idioma>:` nos dados e traduções em `i18n.yml`.
