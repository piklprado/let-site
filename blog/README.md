# `blog/` — postagens

Cada post é uma **pasta** com a data no início do nome:

```
blog/2026-12-04-novo-site/
├── pt.Rmd        versão em português
├── en.Rmd        versão em inglês (opcional)
└── figura.png    arquivos extras (opcional; copiados junto)
```

Endereços: `/pt/blog/2026-12-04-novo-site/` e `/en/blog/2026-12-04-novo-site/`.

## Criar um post

**Pelo R:**

```r
source("R/build_site.R")
novo_post("Seminário de modelos", titulo_en = "Models seminar",
          autores = "paulo-inacio-prado")
```

**À mão:** crie a pasta `AAAA-MM-DD-titulo-curto/` e um `pt.Rmd`:

```markdown
---
title: "Seminário de modelos"
date: 2026-12-10
autores: [paulo-inacio-prado]     # nomes dos arquivos em data/pessoas/ (viram links)
resumo: "Uma frase que aparece nas listas de posts."
tags: [seminário, métodos]
# capa: "capa.jpg"                # opcional: imagem na pasta do post (3:2); aparece na lista e no topo
# miniatura: "mini.png"           # opcional: imagem só da lista de posts (no lugar da capa)
# miniatura_inteira: true         # mostra a miniatura inteira, sem recorte (figuras, cartazes)
# rascunho: true                  # descomente para não publicar ainda
# math: true                      # ative para fórmulas em LaTeX ($x^2$)
---

Texto do post em **markdown**.
```

- Os posts aparecem do mais recente para o mais antigo, pela `date:`.
- Os três mais recentes aparecem na página inicial.
- **Só em português?** Tudo bem: o post aparece também no blog em inglês,
  com o selo "in Portuguese". Para desligar isso, use
  `blog: mostrar_sem_traducao: false` no `_config.yml`.

## Posts com código R

Nos posts, ao contrário das páginas fixas, os chunks **mostram o código**
(use `echo=FALSE` num chunk para esconder). Gráficos são embutidos na página.

```{r meu-grafico, fig.height=4}
plot(cars)
```

### `_freeze/`: posts congelados

Depois de renderizado, cada post é guardado em `_freeze/<pasta-do-post>/`.
O build só renderiza o post de novo quando **algum arquivo da pasta dele
muda**. Isso significa que:

1. O GitHub Actions **não precisa** instalar os pacotes que você usou no post.
2. Posts pesados não são recalculados a cada build.

**Regra:** se o seu post usa pacotes além de `rmarkdown`/`knitr`, renderize
no seu computador (`source("build.R")`) e faça **commit da pasta `_freeze/`**
junto com o post. Se você editar o post pela web, o servidor tentará
renderizá-lo e pode falhar por falta de pacote; nesse caso, renderize
localmente e faça commit de `_freeze/`.

Para forçar a re-renderização de todos os posts:

```r
source("R/build_site.R"); build_site(refazer_posts = TRUE)
```
