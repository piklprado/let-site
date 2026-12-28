# =====================================================================
#  Motor do site: lê conteúdo e dados, renderiza R Markdown e grava
#  o HTML estático em _site/.  Uso:  source("build.R")
# =====================================================================

if (!isTRUE(l10n_info()$`UTF-8`)) {        # garante acentos corretos
  for (loc in c("C.UTF-8", "en_US.UTF-8", "pt_BR.UTF-8")) if (nzchar(Sys.setlocale("LC_CTYPE", loc))) break
}

local({
  for (p in c("rmarkdown", "knitr", "yaml", "commonmark")) {
    if (!requireNamespace(p, quietly = TRUE)) {
      stop("Pacote '", p, "' não instalado. Rode: install.packages(c('rmarkdown','knitr','yaml','commonmark'))", call. = FALSE)
    }
  }
})

# Todas as funções do site vivem neste ambiente (não poluem o global)
labsite <- new.env()
sys.source("R/utils.R", envir = labsite)
sys.source("R/components.R", envir = labsite)
sys.source("R/novo.R", envir = labsite)
assign(".site", new.env(), envir = labsite)

with(labsite, {

# ---------------------------------------------------------------------
#  Leitura dos dados
# ---------------------------------------------------------------------
le_yaml <- function(f) if (file.exists(f)) yaml::read_yaml(f, eval.expr = FALSE) else list()

# Remove campos vazios (null, "", listas vazias) para que fichas com todos
# os campos do modelo, ainda não preenchidos, funcionem como se os campos
# não existissem.
limpa <- function(x) {
  if (is.character(x) && length(x) > 1) return(x[nzchar(trimws(x))])
  if (!is.list(x)) return(x)
  x <- lapply(x, limpa)
  vazio <- vapply(x, function(v) is.null(v) || length(v) == 0 ||
                    (is.character(v) && length(v) == 1 && !nzchar(trimws(v))), logical(1))
  x[!vazio]
}
tem_titulo <- function(pr) !is.null(pr$pt$titulo %||% NULL) || !is.null(pr$en$titulo %||% NULL)

carrega_pessoas <- function() {
  arqs <- list.files("data/pessoas", pattern = "\\.ya?ml$", full.names = TRUE)
  arqs <- arqs[!startsWith(basename(arqs), "_")]          # _modelo.yml é ignorado
  ps <- lapply(arqs, function(f) {
    p <- limpa(le_yaml(f))
    p$projetos <- Filter(tem_titulo, p$projetos %||% list())   # ignora projetos ainda sem título
    p$slug <- p$slug %||% sub("\\.ya?ml$", "", basename(f))
    p
  })
  stats::setNames(ps, sapply(ps, `[[`, "slug"))
}

carrega_paginas_conteudo <- function() {
  out <- list()
  for (lang in idiomas()) {
    arqs <- list.files(file.path("content", lang), pattern = "\\.Rmd$", full.names = TRUE)
    for (f in arqs) {
      fm <- rmarkdown::yaml_front_matter(f)
      nome <- sub("\\.Rmd$", "", basename(f))
      slug <- fm$slug %||% nome
      cam <- if (nome == "index") paste0(lang, "/") else paste0(lang, "/", slug, "/")
      out[[length(out) + 1]] <- list(tipo = "pagina", lang = lang, chave = fm$key %||% nome,
                                     caminho = cam, fonte = f, meta = fm)
    }
  }
  out
}

carrega_posts <- function() {
  pastas <- list.dirs("blog", recursive = FALSE)
  pastas <- pastas[!startsWith(basename(pastas), "_")]
  posts <- lapply(pastas, function(d) {
    versoes <- list()
    for (lang in idiomas()) {
      f <- file.path(d, paste0(lang, ".Rmd"))
      if (file.exists(f)) {
        fm <- rmarkdown::yaml_front_matter(f)
        if (isTRUE(fm$rascunho)) next
        versoes[[lang]] <- c(fm, list(fonte = f))
      }
    }
    if (!length(versoes)) return(NULL)
    data <- versoes[[1]]$date %||% substr(basename(d), 1, 10)
    list(pasta = basename(d), dir = d, data = as.character(as.Date(data)), versoes = versoes)
  })
  posts <- Filter(Negate(is.null), posts)
  posts[order(sapply(posts, `[[`, "data"), decreasing = TRUE)]
}

# ---------------------------------------------------------------------
#  Layout comum (cabeçalho, menu, rodapé)
# ---------------------------------------------------------------------
monta_menu <- function(secao_atual) {
  itens <- sapply(unlist(.site$cfg$menu), function(ch) {
    pg <- Filter(function(x) x$tipo == "pagina" && x$chave == ch && x$lang == .site$lang, .site$paginas)
    if (!length(pg) && ch != "blog") return("")
    rotulo <- if (ch == "blog") tr("blog_titulo") else (pg[[1]]$meta$menu %||% pg[[1]]$meta$title)
    atual <- if (identical(secao_atual, ch)) ' aria-current="page"' else ""
    sprintf('<li><a href="%s"%s>%s</a></li>', url(ch), atual, esc(rotulo))
  })
  h(itens)
}

# Endereço (lista de linhas, pt/en) e telefones do rodapé, em _config.yml
rodape_endereco <- function(cfg) {
  linhas <- as.character(unlist(escolhe(cfg$endereco)))
  if (!length(linhas)) linhas <- escolhe(cfg$instituicao)
  linhas <- esc(linhas)
  linhas[1] <- sprintf('<a href="%s">%s</a>', esc(cfg$instituicao_url %||% "#"), linhas[1])
  tels <- vapply(cfg$telefones %||% list(), function(t) {
    num <- t$numero; tel <- paste0("+", gsub("[^0-9]", "", num))
    rot <- escolhe(t$rotulo)
    sprintf('<a href="tel:%s">%s</a>%s', tel, esc(num), if (!is.null(rot)) sprintf(" (%s)", esc(rot)) else "")
  }, "")
  sprintf('<address class="rodape-endereco">%s</address>', paste(c(linhas, tels), collapse = "<br>"))
}

monta_rodape <- function() {
  cfg <- .site$cfg$site
  redes <- cfg$redes %||% list()
  # Ícone do GitHub: Octicons mark-github (MIT)
  icones_redes <- list(github = '<svg class="icone-rede" viewBox="0 0 16 16" width="18" height="18" aria-hidden="true" focusable="false"><path fill="currentColor" d="M8 0c4.42 0 8 3.58 8 8a8.013 8.013 0 0 1-5.45 7.59c-.4.08-.55-.17-.55-.38 0-.27.01-1.13.01-2.2 0-.75-.25-1.23-.54-1.48 1.78-.2 3.65-.88 3.65-3.95 0-.88-.31-1.59-.82-2.15.08-.2.36-1.02-.08-2.12 0 0-.67-.22-2.2.82-.64-.18-1.32-.27-2-.27-.68 0-1.36.09-2 .27-1.53-1.03-2.2-.82-2.2-.82-.44 1.1-.16 1.92-.08 2.12-.51.56-.82 1.28-.82 2.15 0 3.06 1.86 3.75 3.64 3.95-.23.2-.44.55-.51 1.07-.46.21-1.61.55-2.33-.66-.15-.24-.6-.83-1.23-.82-.67.01-.27.38.01.53.34.19.73.9.82 1.13.16.45.68 1.31 2.69.94 0 .67.01 1.3.01 1.49 0 .21-.15.45-.55.38A7.995 7.995 0 0 1 0 8c0-4.42 3.58-8 8-8Z"/></svg>')
  nomes <- c(github = "GitHub", bluesky = "Bluesky", youtube = "YouTube", instagram = "Instagram")
  links_redes <- h(sapply(names(redes), function(n) {
    u <- redes[[n]] %||% ""
    if (!nzchar(u)) "" else sprintf('<li><a class="rede-%s" href="%s">%s%s</a></li>', n, esc(u), icones_redes[[n]] %||% "", nomes[[n]] %||% n)
  }))
  h('<div class="rodape-grade">',
    '<div class="rodape-lab">',
    sprintf('<img class="rodape-logo" src="%sassets/img/logo-completo.png" alt="%s" width="220" height="95">', .site$root, esc(escolhe(cfg$nome))),
    rodape_endereco(cfg),
    '</div>',
    '<ul class="rodape-links">',
    if (nzchar(cfg$email %||% "")) sprintf('<li><a href="mailto:%1$s">%1$s</a></li>', esc(cfg$email)) else "",
    sprintf('<li><a href="%s">%s</a></li>', url("blog"), tr("blog_titulo")),
    links_redes,
    '</ul></div>',
    sprintf('<p class="rodape-nota">%s %s · %s</p>', tr("atualizado"), data_longa(Sys.Date()), tr("feito_com")))
}

# Envolve o conteúdo de uma página no layout e grava em _site/
grava_pagina <- function(caminho, conteudo, titulo, alternativo = list(), secao = NULL,
                         descricao = NULL, classe = "", extra_head = "") {
  cfg <- .site$cfg$site
  nome_lab <- escolhe(cfg$nome)
  outro <- setdiff(idiomas(), .site$lang)[1]

  # Página equivalente no outro idioma (ou a home, se não houver tradução)
  alt <- alternativo[[outro]] %||% caminho("home", outro)
  alternates <- ""
  base <- sub("/$", "", cfg$url %||% "")
  if (nzchar(base)) {
    alternates <- h(sprintf('<link rel="canonical" href="%s/%s">', base, caminho),
                    sprintf('<link rel="alternate" hreflang="%s" href="%s/%s">', .site$lang, base, caminho))
    if (!is.null(alternativo[[outro]]))
      alternates <- h(alternates, sprintf('<link rel="alternate" hreflang="%s" href="%s/%s">', outro, base, alternativo[[outro]]))
  }

  troca <- sprintf('<a class="idioma" href="%s%s" hreflang="%s" lang="%s" data-idioma="%s" title="%s">%s</a>',
                   .site$root, alt, outro, outro, outro, esc(tr("idioma_outro")), esc(tr("idioma_outro_curto")))

  titulo_completo <- if (identical(titulo, nome_lab)) nome_lab else paste0(titulo, " · ", nome_lab)
  html <- preenche(.site$layout, list(
    lang = .site$lang,
    titulo = esc(titulo_completo),
    descricao = esc(descricao %||% escolhe(cfg$descricao)),
    alternates = alternates,
    extra_head = extra_head,
    raiz = .site$root,
    classe = classe,
    tema = .site$cfg$tema %||% "salvia",
    pular = tr("pular_conteudo"),
    home = url("home"),
    sigla = esc(cfg$sigla %||% ""),
    nome_lab = esc(nome_lab),
    menu_rotulo = tr("menu"),
    menu = monta_menu(secao),
    troca_idioma = troca,
    rodape = monta_rodape(),
    conteudo = conteudo
  ))
  escreve_texto(html, file.path(.site$saida, caminho, "index.html"))
  .site$gerados <- c(.site$gerados, caminho)
}

cabecalho_pagina <- function(titulo, lead = NULL, sobre = NULL) {
  h('<header class="pagina-cab">',
    if (!is.null(sobre)) sprintf('<p class="sobretitulo">%s</p>', esc(sobre)) else "",
    sprintf('<h1>%s</h1>', esc(titulo)),
    if (!is.null(lead)) sprintf('<p class="lead">%s</p>', md(lead, inline = TRUE)) else "",
    '</header>')
}

# ---------------------------------------------------------------------
#  Renderização de R Markdown
# ---------------------------------------------------------------------
# embutir = TRUE (posts): figuras embutidas no HTML, para o _freeze/ guardar tudo.
# embutir = FALSE (páginas): figuras vão para index_files/ e são copiadas
# para _site/; assim o pandoc não tenta embutir as fotos do site.
renderiza_rmd <- function(fonte, pasta_trabalho, mostrar_codigo = FALSE, copiar_pasta = FALSE,
                          embutir = TRUE, destino = NULL) {
  unlink(pasta_trabalho, recursive = TRUE)
  dir.create(pasta_trabalho, recursive = TRUE, showWarnings = FALSE)
  if (copiar_pasta) {
    file.copy(list.files(dirname(fonte), full.names = TRUE, all.files = FALSE),
              pasta_trabalho, recursive = TRUE)
  }
  tmp <- file.path(pasta_trabalho, "index.Rmd")
  file.copy(fonte, tmp, overwrite = TRUE)

  # Fórmulas: marcadas para o MathJax (carregado só nos posts com `math: true`).
  # O pandoc 3.11 trocou --mathjax por --math-method=mathjax; usamos a forma
  # certa para a versão instalada, evitando o aviso "Deprecated: --mathjax".
  arg_math <- if (rmarkdown::pandoc_available("3.11")) "--math-method=mathjax" else "--mathjax"
  fmt <- rmarkdown::html_fragment(section_divs = FALSE, fig_width = 7, fig_height = 4.5,
                                  mathjax = FALSE, pandoc_args = arg_math,
                                  self_contained = embutir)
  fmt$knitr$opts_chunk$echo <- mostrar_codigo
  fmt$knitr$opts_chunk$message <- FALSE
  fmt$knitr$opts_chunk$warning <- FALSE
  fmt$knitr$opts_chunk$fig.align <- "center"

  env <- new.env(parent = labsite)
  out <- rmarkdown::render(tmp, output_format = fmt, output_file = "index.html",
                           envir = env, quiet = TRUE, knit_root_dir = normalizePath(pasta_trabalho))
  figs <- file.path(pasta_trabalho, "index_files", "figure-html")
  if (!embutir && !is.null(destino) && dir.exists(figs)) {
    dest <- file.path(destino, "index_files")
    dir.create(dest, recursive = TRUE, showWarnings = FALSE)
    file.copy(figs, dest, recursive = TRUE, overwrite = TRUE)
  }
  le_texto(out)
}

# ---------------------------------------------------------------------
#  Geração de cada tipo de página
# ---------------------------------------------------------------------
gera_pagina_conteudo <- function(pg) {
  .site$lang <- pg$lang
  .site$root <- prefixo_raiz(pg$caminho)
  corpo <- renderiza_rmd(pg$fonte, file.path("_build", pg$caminho), embutir = FALSE,
                         destino = file.path(.site$saida, pg$caminho))
  eh_home <- pg$chave == "home"

  alternativo <- list()
  for (l in setdiff(idiomas(), pg$lang)) alternativo[[l]] <- caminho(pg$chave, l)

  conteudo <- if (eh_home) {
    corpo
  } else {
    h(cabecalho_pagina(pg$meta$title, pg$meta$lead, pg$meta$sobretitulo),
      sprintf('<div class="prosa">%s</div>', corpo))
  }
  grava_pagina(pg$caminho, conteudo, if (eh_home) escolhe(.site$cfg$site$nome) else pg$meta$title,
               alternativo, secao = pg$chave, descricao = pg$meta$description,
               classe = if (eh_home) "pg-home" else paste0("pg-", pg$chave))
}

# Um projeto na página da pessoa responsável
bloco_projeto_perfil <- function(pr) {
  titulo <- campo(pr, "titulo"); texto <- campo(pr, "descricao") %||% campo(pr, "resumo")
  pai <- if (!is.null(pr$dentro_de)) .site$projetos[[pr$dentro_de]] else NULL
  subs <- subprojetos(pr$id)
  meta <- c(if (!is.null(pai)) sprintf('%s <a href="%s">%s</a>', tr("subprojeto_de"), ancora(pai), tit_md(campo(pai, "titulo"))),
            if (nzchar(periodo_projeto(pr))) esc(periodo_projeto(pr)),
            if (!is.null(pr$financiamento)) esc(escolhe(pr$financiamento)),
            if (pr$encerrado) sprintf('<span class="selo selo-neutro">%s</span>', tr("encerrado")))
  h('<div class="perfil-projeto">',
    sprintf('<h3%s><a href="%s">%s</a></h3>', attr_lang(titulo), ancora(pr), tit_md(titulo)),
    if (length(meta)) sprintf('<p class="sub-meta">%s</p>', paste(meta, collapse = " · ")) else "",
    selos_premio(pr),
    if (!is.null(texto)) sprintf('<div class="prosa"%s>%s</div>', attr_lang(texto), md(texto)) else "",
    links_projeto(pr),
    pubs_projeto(pr),
    if (length(subs)) sprintf('<p class="perfil-subs"><span class="rotulo">%s:</span> %s</p>', tr("subprojetos"),
                              paste(vapply(subs, function(sp) sprintf('<a href="%s">%s</a> (%s)', ancora(sp), tit_md(campo(sp, "titulo")),
                                                                        esc(.site$pessoas[[sp$responsavel %||% ""]]$nome %||% "")), ""),
                                    collapse = "; ")) else "",
    '</div>')
}

gera_pessoa <- function(p, lang) {
  .site$lang <- lang
  cam <- caminho_pessoa(p$slug, lang)
  .site$root <- prefixo_raiz(cam)

  cargo <- vinculo(p)
  ex <- eh_ex(p)
  links <- p$links %||% list()
  rot_links <- .site$i18n$links
  lista_links <- h(sapply(names(links), function(n) {
    u <- links[[n]] %||% ""
    if (!nzchar(u)) return("")
    sprintf('<li><a href="%s">%s</a></li>', esc(u), esc(escolhe(rot_links[[n]]) %||% n))
  }))
  if (!is.null(p$email)) lista_links <- h(sprintf('<li><a href="mailto:%1$s">%1$s</a></li>', esc(p$email)), lista_links)

  interesses <- campo(p, "interesses")
  formacao <- campo(p, "formacao")
  destino <- campo(p, "destino")
  meus_projetos <- projetos_de(p$slug)
  participa <- participacoes_de(p$slug)
  pubs <- unlist(p$publicacoes)

  secao <- function(rotulo, corpo) sprintf('<section class="perfil-secao"><h2>%s</h2>%s</section>', rotulo, corpo)

  # Ordem da coluna principal: Sobre; Projetos atuais (se houver); Projetos
  # realizados (encerrados, do mais recente para o mais antigo); Publicações.
  # O texto livre pesquisa_atual abre "Projetos atuais" (ou, para ex-integrantes,
  # "Projetos realizados").
  principal <- ""
  bio <- campo(p, "bio")
  if (!is.null(bio)) principal <- secao(tr("sobre"), sprintf('<div class="prosa"%s>%s</div>', attr_lang(bio), md(bio)))
  # coordenação: linhas de pesquisa (data/linhas.yml), com link para a página Pesquisa
  if ("coordenacao" %in% unlist(p$categoria) && length(.site$linhas))
    principal <- h(principal, secao(tr("linhas_pesquisa"), h('<ul class="perfil-linhas">', h(sapply(.site$linhas, function(l) {
      t <- campo(l, "titulo"); r <- campo(l, "resumo")
      h(sprintf('<li><a href="%s#linha-%s"%s>%s</a>', url("research"), l$id, attr_lang(t), tit_md(t)),
        if (isTRUE(l$aceita_estudantes)) sprintf(' <span class="selo selo-aceita">%s</span>', tr("aceita_estudantes")) else "",
        if (!is.null(r)) sprintf('<p%s>%s</p>', attr_lang(r), md(r, inline = TRUE)) else "", '</li>')
    })), '</ul>')))
  texto_pesq <- campo(p, "pesquisa_atual")
  bloco_texto <- if (!is.null(texto_pesq)) sprintf('<div class="prosa"%s>%s</div>', attr_lang(texto_pesq), md(texto_pesq)) else ""
  atuais <- Filter(function(pr) !pr$encerrado, meus_projetos)
  realizados <- Filter(function(pr) pr$encerrado, meus_projetos)
  if (length(realizados)) {
    ano_fim <- vapply(realizados, function(pr) suppressWarnings(as.numeric(pr$fim %||% NA)), numeric(1))
    realizados <- realizados[order(-ano_fim, na.last = TRUE)]
  }
  texto_em_atuais <- !ex && nzchar(bloco_texto)
  if (length(atuais) || texto_em_atuais)
    principal <- h(principal, secao(tr("projetos_atuais"),
                                    h(if (texto_em_atuais) bloco_texto else "",
                                      h(sapply(atuais, bloco_projeto_perfil)))))
  if (length(realizados) || (ex && nzchar(bloco_texto)))
    principal <- h(principal, secao(tr("projetos_realizados"),
                                    h(if (ex) bloco_texto else "",
                                      h(sapply(realizados, bloco_projeto_perfil)))))
  if (length(pubs)) principal <- h(principal, secao(tr("publicacoes_sel"), h('<ul class="pubs">', h(sprintf('<li>%s</li>', sapply(pubs, md, inline = TRUE))), '</ul>')))

  lateral <- ""
  if (length(interesses)) lateral <- h(lateral, secao(tr("interesses"), h('<ul class="etiquetas"', attr_lang(interesses), '>', h(sprintf('<li>%s</li>', esc(unlist(interesses)))), '</ul>')))
  if (length(formacao)) lateral <- h(lateral, secao(tr("formacao"), h('<ul class="lista-simples"', attr_lang(formacao), '>', h(sprintf('<li>%s</li>', sapply(unlist(formacao), md, inline = TRUE))), '</ul>')))
  # coordenação participa de tudo: não lista "Participa de"
  if ("coordenacao" %in% unlist(p$categoria)) participa <- list()
  if (length(participa)) lateral <- h(lateral, secao(tr("participa"), h('<ul class="lista-simples">', h(sapply(participa, function(pr) sprintf('<li><a href="%s">%s</a></li>', ancora(pr), tit_md(campo(pr, "titulo"))))), '</ul>')))

  aviso_ex <- if (ex) h('<p class="aviso-ex"><span class="selo selo-neutro">', tr("ex_membro"), '</span> ',
                        if (nzchar(periodo(p))) sprintf('%s %s', tr("no_lab"), esc(periodo(p))) else "",
                        if (!is.null(texto_atual(p))) sprintf(' · %s: %s', tr("hoje"), texto_atual(p)) else "",
                        '</p>') else ""

  voltar <- paste0(url("people"), if (ex) paste0("#", tr("ancora_ex")) else "")
  conteudo <- h(
    sprintf('<p class="migalha"><a href="%s">← %s</a></p>', voltar, tr("voltar_pessoas")),
    '<header class="perfil-cab">', avatar(p, "perfil-foto"), '<div>',
    if (length(rotulos_categorias(p))) sprintf('<p class="sobretitulo">%s</p>', esc(paste(rotulos_categorias(p), collapse = " · "))) else "",
    sprintf('<h1>%s</h1>', esc(p$nome)),
    # para ex-integrantes, o vínculo atual aparece em "Atualmente", no aviso abaixo
    if (!ex && !is.null(cargo)) sprintf('<p class="perfil-cargo"%s>%s</p>', attr_lang(cargo), esc(cargo)) else "",
    aviso_ex,
    if (nzchar(lista_links)) h('<ul class="perfil-links">', lista_links, '</ul>') else "",
    '</div></header>',
    '<div class="perfil-corpo"><div class="perfil-principal">', principal, '</div>',
    '<aside class="perfil-lateral">', lateral, '</aside></div>')

  alternativo <- list()
  for (l in setdiff(idiomas(), lang)) alternativo[[l]] <- caminho_pessoa(p$slug, l)
  grava_pagina(cam, conteudo, p$nome, alternativo, secao = "people",
               descricao = cargo, classe = "pg-perfil")
}

gera_post <- function(post, lang, refazer = FALSE) {
  v <- post$versoes[[lang]]
  .site$lang <- lang
  cam <- caminho_post(post$pasta, lang)
  .site$root <- prefixo_raiz(cam)

  # "Congelamento": posts só são re-renderizados quando algo na pasta muda.
  # Assim o GitHub Actions não precisa instalar os pacotes usados nos posts.
  arqs <- sort(list.files(post$dir, full.names = TRUE, recursive = TRUE))
  hash <- paste(basename(arqs), unname(tools::md5sum(arqs)), sep = ":", collapse = "\n")
  dir_frz <- file.path("_freeze", post$pasta)
  f_html <- file.path(dir_frz, paste0(lang, ".html"))
  f_hash <- file.path(dir_frz, paste0(lang, ".md5"))
  if (!refazer && file.exists(f_html) && file.exists(f_hash) && identical(le_texto(f_hash), hash)) {
    corpo <- le_texto(f_html)
  } else {
    message("   renderizando post ", post$pasta, " [", lang, "]")
    corpo <- renderiza_rmd(v$fonte, file.path("_build", cam), mostrar_codigo = TRUE, copiar_pasta = TRUE)
    escreve_texto(corpo, f_html); escreve_texto(hash, f_hash)
  }

  # Arquivos extras da pasta do post (PDFs, imagens) vão junto
  extras <- list.files(post$dir, full.names = TRUE)
  extras <- extras[!grepl("\\.(Rmd|md5)$", extras)]
  if (length(extras)) {
    dest <- file.path(.site$saida, cam); dir.create(dest, recursive = TRUE, showWarnings = FALSE)
    file.copy(extras, dest, recursive = TRUE, overwrite = TRUE)
  }

  autores <- unlist(v$autores)
  aviso <- ""
  outros <- setdiff(names(post$versoes), lang)
  alternativo <- list()
  for (l in setdiff(idiomas(), lang)) {
    alternativo[[l]] <- if (l %in% outros) caminho_post(post$pasta, l) else caminho("blog", l)
  }

  conteudo <- h(
    sprintf('<p class="migalha"><a href="%s">← %s</a></p>', url("blog"), tr("voltar_blog")),
    '<article class="post">',
    '<header class="pagina-cab post-cab">',
    sprintf('<p class="sobretitulo"><time datetime="%s">%s</time></p>', post$data, data_longa(post$data)),
    sprintf('<h1>%s</h1>', esc(v$title)),
    if (!is.null(v$resumo)) sprintf('<p class="lead">%s</p>', md(v$resumo, inline = TRUE)) else "",
    if (length(autores)) sprintf('<p class="post-autores">%s %s</p>', tr("por"), paste(sapply(autores, pessoa), collapse = ", ")) else "",
    if (length(v$tags)) h('<ul class="etiquetas">', h(sprintf('<li>%s</li>', esc(unlist(v$tags)))), '</ul>') else "",
    '</header>',
    if (img_existe(v$capa, base = post$dir)) figura(v$capa, "post-capa-grande", alt = v$capa_alt %||% "",
                                                    legenda = v$capa_legenda, credito = v$capa_credito) else "",
    sprintf('<div class="prosa">%s</div>', corpo),
    '</article>')

  extra <- if (isTRUE(v$math)) '<script defer src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-chtml.js"></script>' else ""
  grava_pagina(cam, conteudo, v$title, alternativo, secao = "blog",
               descricao = v$resumo, classe = "pg-post", extra_head = extra)
}

gera_indice_blog <- function(lang) {
  .site$lang <- lang
  cam <- caminho("blog", lang)
  .site$root <- prefixo_raiz(cam)
  alternativo <- list()
  for (l in setdiff(idiomas(), lang)) alternativo[[l]] <- caminho("blog", l)
  conteudo <- h(cabecalho_pagina(tr("blog_titulo"), tr("blog_intro")),
                lista_posts(posts_do_idioma(lang)))
  grava_pagina(cam, conteudo, tr("blog_titulo"), alternativo, secao = "blog", classe = "pg-blog")
}

# ---------------------------------------------------------------------
#  Arquivos da raiz: redirecionamento, 404, sitemap, CNAME
# ---------------------------------------------------------------------
gera_raiz <- function() {
  padrao <- idioma_padrao()
  langs <- paste0('"', idiomas(), '"', collapse = ",")
  html <- sprintf('<!DOCTYPE html>
<html lang="%1$s"><head><meta charset="utf-8">
<title>%2$s</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<script>
  // Respeita a última escolha de idioma do visitante; senão, %1$s
  var l = "%1$s"; try { var s = localStorage.getItem("idioma"); if ([%3$s].indexOf(s) > -1) l = s; } catch (e) {}
  location.replace(l + "/");
</script>
<meta http-equiv="refresh" content="1; url=%1$s/">
</head><body><p><a href="%1$s/">%2$s</a></p></body></html>', padrao, esc(escolhe(.site$cfg$site$nome, padrao)), langs)
  escreve_texto(html, file.path(.site$saida, "index.html"))

  # 404 do GitHub Pages: usa endereços absolutos, pois pode ser servida em qualquer caminho
  base <- sub("/$", "", .site$cfg$site$url %||% "")
  .site$lang <- padrao
  .site$root <- if (nzchar(base)) paste0(base, "/") else "/"
  grava_pagina("404-tmp", h(cabecalho_pagina("404", "Página não encontrada · *Page not found*"),
                            sprintf('<p><a class="seta" href="%s">%s</a> &nbsp; <a class="seta" href="%sen/" lang="en">%s</a></p>',
                                    url("home", padrao), escolhe(.site$cfg$site$nome, padrao), .site$root, escolhe(.site$cfg$site$nome, "en")))
               , "404", classe = "pg-404")
  file.rename(file.path(.site$saida, "404-tmp", "index.html"), file.path(.site$saida, "404.html"))
  unlink(file.path(.site$saida, "404-tmp"), recursive = TRUE)
  .site$gerados <- setdiff(.site$gerados, "404-tmp")

  if (nzchar(base)) {
    urls <- sprintf("  <url><loc>%s/%s</loc></url>", base, unique(.site$gerados))
    escreve_texto(c('<?xml version="1.0" encoding="UTF-8"?>',
                    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">', urls, '</urlset>'),
                  file.path(.site$saida, "sitemap.xml"))
  }
  cname <- .site$cfg$site$cname %||% ""
  if (nzchar(cname)) escreve_texto(cname, file.path(.site$saida, "CNAME"))
  escreve_texto("", file.path(.site$saida, ".nojekyll"))
}

# ---------------------------------------------------------------------
#  Relatório de traduções pendentes
# ---------------------------------------------------------------------
relatorio_traducoes <- function() {
  pend <- character()
  langs <- idiomas()
  chaves <- unique(sapply(Filter(function(x) x$tipo == "pagina", .site$paginas), `[[`, "chave"))
  for (ch in chaves) for (l in langs) if (is.null(caminho(ch, l))) pend <- c(pend, sprintf("página '%s' sem versão [%s]", ch, l))
  for (p in .site$pessoas) for (l in langs) for (cp in c("vinculo_atual", "pesquisa_atual")) {
    if (!is.null(campo(p, cp, "pt")) && is.null(p[[l]][[cp]])) pend <- c(pend, sprintf("pessoa '%s': campo '%s' sem [%s]", p$slug, cp, l))
  }
  for (pr in .site$projetos) for (l in langs) if (is.null(pr[[l]]$titulo)) pend <- c(pend, sprintf("projeto '%s' sem [%s]", pr$id, l))
  for (po in .site$posts) for (l in langs) if (is.null(po$versoes[[l]])) pend <- c(pend, sprintf("post '%s' sem [%s]", po$pasta, l))
  if (length(pend)) {
    message("\nTraduções pendentes (", length(pend), "):")
    message(paste0("  · ", pend, collapse = "\n"))
  } else message("\nTodas as traduções em dia.")
  invisible(pend)
}

# ---------------------------------------------------------------------
#  Função principal
# ---------------------------------------------------------------------
build_site <- function(saida = "_site", refazer_posts = FALSE) {
  t0 <- Sys.time()
  .site$cfg <- le_yaml("_config.yml")
  .site$i18n <- le_yaml("data/i18n.yml")
  .site$layout <- le_texto("layouts/base.html")
  .site$saida <- saida
  .site$proj <- normalizePath(".")
  .site$avisos_img <- character()
  .site$galeria <- le_yaml("data/galeria.yml")
  .site$gerados <- character()

  .site$pessoas <- carrega_pessoas()
  .site$projetos <- monta_projetos(le_yaml("data/projetos.yml"), .site$pessoas)
  .site$linhas <- le_yaml("data/linhas.yml") %||% list()
  .site$publicacoes <- le_yaml("data/publicacoes.yml")
  .site$recursos <- le_yaml("data/recursos.yml")
  .site$posts <- carrega_posts()
  .site$paginas <- carrega_paginas_conteudo()

  unlink(saida, recursive = TRUE)
  dir.create(saida, showWarnings = FALSE)
  file.copy("assets", saida, recursive = TRUE)
  unlink(list.files(file.path(saida, "assets"), pattern = "^(README\\.md|\\.gitkeep)$", recursive = TRUE, full.names = TRUE, all.files = TRUE))

  message("Páginas...")
  for (pg in .site$paginas) gera_pagina_conteudo(pg)
  message("Pessoas (", length(.site$pessoas), ")...")
  for (p in .site$pessoas) for (l in idiomas()) gera_pessoa(p, l)
  message("Blog (", length(.site$posts), " posts)...")
  for (po in .site$posts) for (l in names(po$versoes)) gera_post(po, l, refazer = refazer_posts)
  for (l in idiomas()) gera_indice_blog(l)
  gera_raiz()

  unlink("_build", recursive = TRUE)
  relatorio_traducoes()
  message(sprintf("\nPronto: %d páginas em %s/ (%.1fs)", length(unique(.site$gerados)), saida,
                  as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  invisible(TRUE)
}

}) # fim do with(labsite)

# Atalhos no ambiente global
build_site <- labsite$build_site
nova_pessoa <- labsite$nova_pessoa
novo_post <- labsite$novo_post
