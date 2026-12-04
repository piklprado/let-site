# Gera a documentação do repositório (README.md, CONTRIBUTING.md...) em HTML,
# na pasta _docs/, com índice, sumário e links entre os documentos.
#
#   No R:        source("documentacao.R")
#   No terminal: Rscript documentacao.R
#
# Depois abra _docs/README.html no navegador (não precisa de servidor).
# A pasta _docs/ não é versionada.

local({
  if (!isTRUE(l10n_info()$`UTF-8`)) {
    for (loc in c("C.UTF-8", "en_US.UTF-8", "pt_BR.UTF-8")) if (nzchar(Sys.setlocale("LC_CTYPE", loc))) break
  }
  if (!rmarkdown::pandoc_available()) stop("Pandoc não encontrado.", call. = FALSE)

  arqs <- list.files(".", pattern = "^(README|CONTRIBUTING)\\.md$", recursive = TRUE)
  arqs <- arqs[!grepl("^(_site|_build|_docs)/", arqs)]
  # Ordem: raiz primeiro (README, CONTRIBUTING), depois por pasta
  arqs <- arqs[order(dirname(arqs) != ".", basename(arqs) != "README.md", arqs)]

  titulo_de <- function(f) {
    if (f == "README.md") return("Visão geral")
    if (f == "CONTRIBUTING.md") return("Guia de contribuição")
    paste0(dirname(f), "/")
  }

  # Junta segmentos "a/b/../c" -> "a/c"
  normaliza <- function(p) {
    partes <- strsplit(p, "/", fixed = TRUE)[[1]]
    out <- character()
    for (s in partes) {
      if (s %in% c("", ".")) next
      if (s == ".." && length(out) && utils::tail(out, 1) != "..") out <- utils::head(out, -1) else out <- c(out, s)
    }
    paste(out, collapse = "/")
  }

  css <- '
  body { max-width: 52rem; margin: 0 auto; padding: 1.5rem 1.25rem 4rem;
         font: 16px/1.6 -apple-system, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
         color: #2b2e30; background: #fbfaf7; }
  a { color: #3f6b52; } a:hover { color: #2b2e30; }
  h1, h2, h3 { line-height: 1.25; margin-top: 2rem; }
  h1 { border-bottom: 1px solid #e6e2d8; padding-bottom: .3rem; }
  h2 { border-bottom: 1px solid #eeeae1; padding-bottom: .25rem; }
  code { background: #f1eee7; padding: .1em .35em; border-radius: 4px; font-size: .9em; }
  pre { background: #f1eee7; padding: .9rem 1rem; border-radius: 6px; overflow-x: auto; line-height: 1.45; }
  pre code { background: none; padding: 0; }
  table { border-collapse: collapse; margin: 1rem 0; display: block; overflow-x: auto; }
  th, td { border: 1px solid #e6e2d8; padding: .35rem .65rem; text-align: left; vertical-align: top; }
  th { background: #f4f1ea; }
  blockquote { margin: 1rem 0; padding: .1rem 1rem; border-left: 4px solid #a9cba4; color: #5e6468; background: #f6f4ee; }
  nav.docs { font-size: .9rem; border-bottom: 1px solid #e6e2d8; padding-bottom: .6rem; margin-bottom: 1rem; }
  nav.docs a { margin-right: .9rem; white-space: nowrap; }
  nav.docs a.atual { font-weight: 700; color: #2b2e30; text-decoration: none; }
  #TOC { background: #fff; border: 1px solid #e6e2d8; border-radius: 6px; padding: .5rem 1.25rem; font-size: .92rem; }
  #TOC ul { padding-left: 1.1rem; } #TOC > ul { padding-left: .2rem; list-style: none; }
  '
  f_css <- tempfile(fileext = ".html")
  writeLines(c("<style>", css, "</style>"), f_css, useBytes = TRUE)

  for (f in arqs) {
    saida <- file.path("_docs", sub("\\.md$", ".html", f))
    dir.create(dirname(saida), recursive = TRUE, showWarnings = FALSE)
    pasta <- dirname(f)
    prof <- if (pasta == ".") 0 else length(strsplit(pasta, "/", fixed = TRUE)[[1]])
    ate_raiz_docs <- strrep("../", prof)

    # Barra de navegação entre os documentos
    links <- vapply(arqs, function(g) {
      sprintf('<a href="%s%s"%s>%s</a>', ate_raiz_docs, sub("\\.md$", ".html", g),
              if (g == f) ' class="atual"' else "", titulo_de(g))
    }, "")
    f_nav <- tempfile(fileext = ".html")
    writeLines(c('<nav class="docs">', links, "</nav>"), f_nav, useBytes = TRUE)

    rmarkdown::pandoc_convert(
      normalizePath(f), to = "html5", from = "gfm",
      output = file.path(normalizePath(dirname(saida)), basename(saida)),
      options = c("--standalone", "--toc", "--toc-depth=3", "--wrap=none",
                  paste0("--metadata=pagetitle:LET · ", titulo_de(f)),
                  "--include-in-header", f_css, "--include-before-body", f_nav)
    )

    # Ajusta os links relativos:
    #  - outro .md  -> o .html correspondente em _docs/
    #  - demais arquivos (yml, R, css...) -> o arquivo original no repositório
    html <- readLines(saida, encoding = "UTF-8", warn = FALSE)
    html <- gsub('href="([^":#]+)\\.md((#[^"]*)?)"', 'href="\\1.html\\2"', html, perl = TRUE)
    m <- gregexpr('href="[^"#:][^":]*"', html, perl = TRUE)
    regmatches(html, m) <- lapply(regmatches(html, m), function(v) {
      vapply(v, function(x) {
        alvo <- sub('^href="(.*)"$', "\\1", x)
        if (grepl("\\.html(#.*)?$", alvo) || startsWith(alvo, "/")) return(x)
        destino <- normaliza(if (pasta == ".") alvo else file.path(pasta, alvo))
        sprintf('href="%s%s"', strrep("../", prof + 1), destino)
      }, "", USE.NAMES = FALSE)
    })
    writeLines(enc2utf8(html), saida, useBytes = TRUE)
  }

  message("Documentação gerada em _docs/ (", length(arqs), " arquivos). Abra _docs/README.html")
  if (interactive()) try(utils::browseURL(normalizePath("_docs/README.html")), silent = TRUE)
})
