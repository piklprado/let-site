# =====================================================================
#  Componentes: funções que você pode chamar dentro dos arquivos .Rmd
#
#    ```{r}
#    destaques()             # cartões dos projetos com `destaque: true`
#    ultimas_postagens(3)    # últimas postagens do blog
#    projetos()              # lista completa de projetos
#    publicacoes()           # publicações agrupadas por ano
#    pessoas()               # equipe atual / ex-integrantes, com abas
#    recursos()              # recursos agrupados (data/recursos.yml)
#    ```
#
#  E, no meio do texto:  `r url("people")`  `r pessoa("ana-souza")`
# =====================================================================

# ---------------------------------------------------------------------
#  Pessoas
# ---------------------------------------------------------------------
# Ex-integrante: tem ano de saída (`fim`) ou `status: ex` (quando o ano é desconhecido)
eh_ex <- function(p) !is.null(p$fim %||% NULL) || identical(p$status, "ex")

periodo <- function(p) {
  ini <- p$inicio %||% ""
  fim <- p$fim %||% ""
  if (!nzchar(ini) && !nzchar(fim)) return("")
  paste0(ini, "–", fim)
}

iniciais <- function(nome) {
  partes <- strsplit(trimws(nome), "\\s+")[[1]]
  partes <- partes[!tolower(partes) %in% c("da", "de", "do", "das", "dos", "e")]
  toupper(paste0(substr(partes[1], 1, 1), if (length(partes) > 1) substr(partes[length(partes)], 1, 1) else ""))
}

avatar <- function(p, classe = "avatar") {
  if (!is.null(p$foto %||% NULL)) {
    return(sprintf('<img class="%s" src="%s" alt="%s" loading="lazy">',
                   classe, asset(paste0("img/pessoas/", p$foto)), esc(p$nome)))
  }
  # Sem foto: iniciais sobre a cor do tema
  sprintf('<span class="%s avatar-iniciais" aria-hidden="true">%s</span>',
          classe, esc(iniciais(p$nome)))
}

# Link para a página de uma pessoa (uso no texto: `r pessoa("ana-souza")`)
pessoa <- function(slug) {
  p <- .site$pessoas[[slug]]
  if (is.null(p)) return(esc(slug))
  sprintf('<a href="%s">%s</a>', url_pessoa(slug), esc(p$nome))
}

cartao_pessoa <- function(p) {
  cargo <- campo(p, "cargo")
  h('<li class="pessoa">',
    sprintf('<a class="pessoa-link" href="%s">', url_pessoa(p$slug)),
    avatar(p),
    '<span class="pessoa-texto">',
    sprintf('<span class="pessoa-nome">%s</span>', esc(p$nome)),
    if (!is.null(cargo)) sprintf('<span class="pessoa-cargo"%s>%s</span>', attr_lang(cargo), esc(cargo)) else "",
    '</span></a></li>')
}

linha_ex <- function(p) {
  cargo <- campo(p, "cargo"); destino <- campo(p, "destino")
  per <- periodo(p)
  h(if (nzchar(per)) '<li class="ex">' else '<li class="ex sem-periodo">',
    if (nzchar(per)) sprintf('<span class="ex-periodo">%s</span>', esc(per)) else "",
    '<span class="ex-corpo">',
    sprintf('<a class="ex-nome" href="%s">%s</a>', url_pessoa(p$slug), esc(p$nome)),
    if (!is.null(cargo)) sprintf(' <span class="ex-cargo"%s>%s</span>', attr_lang(cargo), esc(cargo)) else "",
    if (!is.null(destino)) sprintf('<span class="ex-destino"><span class="rotulo">%s:</span> <span%s>%s</span></span>',
                                   tr("hoje"), attr_lang(destino), md(destino, inline = TRUE)) else "",
    '</span></li>')
}

pessoas <- function() {
  todas <- .site$pessoas
  atuais <- Filter(Negate(eh_ex), todas)
  ex <- Filter(eh_ex, todas)
  ex <- ex[order(-sapply(ex, function(p) as.numeric(p$fim %||% 0)), sapply(ex, function(p) p$nome))]

  cats <- names(.site$i18n$categorias)
  grupos <- ""
  for (ct in c(cats, setdiff(unique(sapply(atuais, function(p) p$categoria %||% "")), cats))) {
    membros <- Filter(function(p) identical(p$categoria %||% "", ct), atuais)
    if (!length(membros)) next
    membros <- membros[order(sapply(membros, function(p) p$ordem %||% 99), sapply(membros, function(p) p$nome))]
    rotulo <- escolhe(.site$i18n$categorias[[ct]]) %||% ct
    grupos <- h(grupos, sprintf('<div class="grupo"><h3 class="grupo-titulo">%s</h3><ul class="pessoas-grade">', esc(rotulo)),
                h(sapply(membros, cartao_pessoa)), '</ul></div>')
  }

  id_a <- tr("ancora_atuais"); id_e <- tr("ancora_ex")
  html_bloco(
    '<div class="abas" data-abas>',
    '<div class="abas-lista" role="tablist">',
    sprintf('<a class="aba" role="tab" id="aba-%1$s" href="#%1$s" aria-controls="%1$s">%2$s <span class="contagem">%3$d</span></a>',
            id_a, tr("membros_atuais"), length(atuais)),
    sprintf('<a class="aba" role="tab" id="aba-%1$s" href="#%1$s" aria-controls="%1$s">%2$s <span class="contagem">%3$d</span></a>',
            id_e, tr("ex_membros"), length(ex)),
    '</div>',
    sprintf('<section class="aba-painel" id="%1$s" role="tabpanel" aria-labelledby="aba-%1$s"><h2 class="so-sem-js">%2$s</h2>%3$s</section>',
            id_a, tr("membros_atuais"), grupos),
    sprintf('<section class="aba-painel" id="%1$s" role="tabpanel" aria-labelledby="aba-%1$s"><h2 class="so-sem-js">%2$s</h2><ul class="ex-lista">%3$s</ul></section>',
            id_e, tr("ex_membros"), h(sapply(ex, linha_ex))),
    '</div>')
}

# Contagens para usar no texto: `r n_membros()`
n_membros <- function() sum(!vapply(.site$pessoas, eh_ex, logical(1)))
n_ex <- function() sum(vapply(.site$pessoas, eh_ex, logical(1)))
n_projetos <- function(ativos = TRUE) {
  if (!ativos) return(length(.site$projetos))
  sum(vapply(.site$projetos, function(p) is.null(p$fim %||% NULL), logical(1)))
}

# ---------------------------------------------------------------------
#  Projetos de pesquisa
# ---------------------------------------------------------------------
cartao_projeto <- function(pr) {
  titulo <- campo(pr, "titulo"); resumo <- campo(pr, "resumo")
  h('<article class="cartao">',
    if (!is.null(pr$area)) sprintf('<p class="cartao-sobre">%s</p>', esc(escolhe(pr$area))) else "",
    sprintf('<h3%s><a href="%s#%s">%s</a></h3>', attr_lang(titulo), url("research"), pr$id, esc(titulo)),
    sprintf('<div class="cartao-texto"%s>%s</div>', attr_lang(resumo), md(resumo)),
    sprintf('<a class="seta" href="%s#%s">%s</a>', url("research"), pr$id, tr("leia_mais")),
    '</article>')
}

destaques <- function(n = 4) {
  prs <- Filter(function(p) isTRUE(p$destaque), .site$projetos)
  prs <- utils::head(prs, n)
  html_bloco('<div class="cartoes">', h(sapply(prs, cartao_projeto)), '</div>')
}

projetos <- function() {
  itens <- sapply(.site$projetos, function(pr) {
    titulo <- campo(pr, "titulo"); desc <- campo(pr, "descricao") %||% campo(pr, "resumo")
    situacao <- if (!is.null(pr$fim %||% NULL)) tr("encerrado") else tr("em_andamento")
    equipe <- unlist(pr$pessoas)
    links <- pr$links %||% list()
    h(sprintf('<article class="projeto" id="%s">', pr$id),
      '<div class="projeto-meta">',
      sprintf('<span class="selo%s">%s</span>', if (!is.null(pr$fim %||% NULL)) " selo-neutro" else "", situacao),
      if (!is.null(pr$inicio %||% NULL)) sprintf('<span>%s</span>', esc(paste0(pr$inicio, "–", pr$fim %||% ""))) else "",
      if (!is.null(pr$parceiros)) sprintf('<span>%s: %s</span>', tr("parceiros"), esc(escolhe(pr$parceiros))) else "",
      if (!is.null(pr$financiamento)) sprintf('<span>%s</span>', esc(escolhe(pr$financiamento))) else "",
      '</div>',
      sprintf('<h3%s>%s</h3>', attr_lang(titulo), esc(titulo)),
      sprintf('<div class="projeto-texto"%s>%s</div>', attr_lang(desc), md(desc)),
      if (length(equipe)) sprintf('<p class="projeto-equipe"><span class="rotulo">%s:</span> %s</p>',
                                  tr("equipe_projeto"), paste(sapply(equipe, pessoa), collapse = ", ")) else "",
      if (length(links)) h('<p class="projeto-links">',
                           h(sapply(links, function(l) sprintf('<a class="seta" href="%s">%s</a>', esc(l$url), esc(escolhe(l$rotulo))))),
                           '</p>') else "",
      '</article>')
  })
  html_bloco('<div class="projetos">', h(itens), '</div>')
}

# ---------------------------------------------------------------------
#  Publicações (data/publicacoes.yml)
# ---------------------------------------------------------------------
publicacoes <- function(pessoa = NULL, max = Inf) {
  pubs <- .site$publicacoes
  if (!is.null(pessoa)) pubs <- Filter(function(p) pessoa %in% unlist(p$pessoas), pubs)
  if (!length(pubs)) return(html_bloco(sprintf('<p class="vazio">%s</p>', tr("pub_vazio"))))
  anos <- sort(unique(sapply(pubs, function(p) p$ano)), decreasing = TRUE)
  out <- ""
  for (a in anos) {
    doano <- Filter(function(p) p$ano == a, pubs)
    out <- h(out, sprintf('<div class="pub-ano"><h3>%s</h3><ul class="pubs">', a),
             h(sapply(doano, item_publicacao)), '</ul></div>')
  }
  html_bloco('<div class="publicacoes">', out, '</div>')
}

item_publicacao <- function(p) {
  links <- ""
  if (!is.null(p$doi)) links <- h(links, sprintf(' <a class="pub-link" href="https://doi.org/%s">DOI</a>', esc(p$doi)))
  if (!is.null(p$pdf)) links <- h(links, sprintf(' <a class="pub-link" href="%s">PDF</a>', esc(p$pdf)))
  if (!is.null(p$link)) links <- h(links, sprintf(' <a class="pub-link" href="%s">Link</a>', esc(p$link)))
  sprintf('<li>%s%s</li>', md(p$ref, inline = TRUE), links)
}

# ---------------------------------------------------------------------
#  Blog
# ---------------------------------------------------------------------
posts_do_idioma <- function(lang = .site$lang) {
  mostrar <- isTRUE(.site$cfg$blog$mostrar_sem_traducao)
  out <- list()
  for (p in .site$posts) {
    if (!is.null(p$versoes[[lang]])) {
      out[[length(out) + 1]] <- c(p$versoes[[lang]], list(pasta = p$pasta, data = p$data, lang_post = lang))
    } else if (mostrar) {
      l <- names(p$versoes)[1]
      out[[length(out) + 1]] <- c(p$versoes[[l]], list(pasta = p$pasta, data = p$data, lang_post = l))
    }
  }
  out
}

item_post <- function(p) {
  outro <- p$lang_post != .site$lang
  selo <- if (outro) sprintf(' <span class="selo selo-neutro">%s</span>',
                             tr(if (p$lang_post == "pt") "em_portugues" else "em_ingles")) else ""
  lang_attr <- if (outro) sprintf(' lang="%s"', p$lang_post) else ""
  h('<li class="post-item">',
    sprintf('<time datetime="%s">%s</time>', p$data, data_curta(p$data)),
    '<div>',
    sprintf('<a class="post-titulo" href="%s"%s>%s</a>%s', paste0(.site$root, caminho_post(p$pasta, p$lang_post)),
            lang_attr, esc(p$title), selo),
    if (!is.null(p$resumo)) sprintf('<p class="post-resumo"%s>%s</p>', lang_attr, md(p$resumo, inline = TRUE)) else "",
    '</div></li>')
}

lista_posts <- function(posts) {
  if (!length(posts)) return(sprintf('<p class="vazio">%s</p>', tr("blog_vazio")))
  h('<ul class="posts">', h(sapply(posts, item_post)), '</ul>')
}

ultimas_postagens <- function(n = .site$cfg$blog$posts_na_home %||% 3) {
  html_bloco(lista_posts(utils::head(posts_do_idioma(), n)),
             sprintf('<p><a class="seta" href="%s">%s</a></p>', url("blog"), tr("todas_postagens")))
}

# ---------------------------------------------------------------------
#  Recursos (data/recursos.yml)
# ---------------------------------------------------------------------
recursos <- function() {
  out <- ""
  for (g in .site$recursos) {
    itens <- sapply(g$itens, function(r) {
      titulo <- escolhe(r$titulo); desc <- escolhe(r$descricao)
      h('<li class="recurso">',
        if (!is.null(r$tipo)) sprintf('<span class="recurso-tipo">%s</span>', esc(escolhe(r$tipo))) else "",
        sprintf('<a class="recurso-titulo" href="%s"%s>%s</a>', esc(r$url %||% "#"), attr_lang(titulo), esc(titulo)),
        if (!is.null(desc)) sprintf('<p%s>%s</p>', attr_lang(desc), md(desc, inline = TRUE)) else "",
        '</li>')
    })
    out <- h(out, sprintf('<section class="recursos-grupo"><h2>%s</h2><ul class="recursos">', esc(escolhe(g$grupo))),
             h(itens), '</ul></section>')
  }
  html_bloco(out)
}
