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
  if (!nzchar(ini)) return(as.character(fim))   # só o ano de saída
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

# Vínculo atual (curso, cargo ou ocupação). Aceita o nome antigo `cargo`.
vinculo <- function(p, lang = .site$lang) campo(p, "vinculo_atual", lang) %||% campo(p, "cargo", lang)

# Categorias (atividades no laboratório). `categoria` aceita uma ou várias,
# da primeira à última: [graduacao, mestrado, doutorado].
ordem_categorias <- function() names(.site$i18n$categorias)
categorias_de <- function(p) unique(as.character(unlist(p$categoria)))
# A mais alta na ordem de i18n.yml (coordenacao ... tecnico): define o grupo
categoria_principal <- function(p) {
  cs <- categorias_de(p)
  if (!length(cs)) return("")
  cs[order(match(cs, ordem_categorias(), nomatch = 99))][1]
}
# Rótulos das categorias, da mais baixa para a mais alta (ordem inversa)
rotulos_categorias <- function(p) {
  cs <- categorias_de(p)
  if (!length(cs)) return(character())
  cs <- cs[order(-match(cs, ordem_categorias(), nomatch = 0))]
  vapply(cs, function(ct) escolhe(.site$i18n$categorias_item[[ct]]) %||%
           escolhe(.site$i18n$categorias[[ct]]) %||% ct, "", USE.NAMES = FALSE)
}

# Link para a página de uma pessoa (uso no texto: `r pessoa("ana-souza")`)
pessoa <- function(slug) {
  p <- .site$pessoas[[slug]]
  if (is.null(p)) return(esc(slug))
  sprintf('<a href="%s">%s</a>', url_pessoa(slug), esc(p$nome))
}

cartao_pessoa <- function(p) {
  cargo <- vinculo(p)
  h('<li class="pessoa">',
    sprintf('<a class="pessoa-link" href="%s">', url_pessoa(p$slug)),
    avatar(p),
    '<span class="pessoa-texto">',
    sprintf('<span class="pessoa-nome">%s</span>', esc(p$nome)),
    if (!is.null(cargo)) sprintf('<span class="pessoa-cargo"%s>%s</span>', attr_lang(cargo), esc(cargo)) else "",
    resumo_pesquisa_cartao(p$slug),
    '</span></a></li>')
}

# O cartão inteiro já é um link: um <a> dentro dele quebraria o cartão no
# navegador. Mantém o texto e tira só a marcação do link.
sem_links <- function(html) gsub("</?a\\b[^>]*>", "", html, perl = TRUE)

# Resumo da pesquisa no cartão da equipe: vem dos projetos da própria ficha.
# Um projeto: título + resumo. Vários: os títulos (até 3).
resumo_pesquisa_cartao <- function(slug) {
  prs <- projetos_de(slug)
  prs <- Filter(function(pr) !pr$encerrado, prs)
  if (!length(prs)) return("")
  if (length(prs) == 1) {
    t <- campo(prs[[1]], "titulo"); r <- campo(prs[[1]], "resumo")
    return(h(sprintf('<span class="pessoa-pesquisa"%s>%s</span>', attr_lang(t), tit_md(t)),
             if (!is.null(r)) sprintf('<span class="pessoa-resumo"%s>%s</span>', attr_lang(r), sem_links(md(r, inline = TRUE))) else ""))
  }
  tit <- vapply(utils::head(prs, 3), function(pr) tit_md(campo(pr, "titulo")), "")
  extra <- if (length(prs) > 3) sprintf(" +%d", length(prs) - 3) else ""
  sprintf('<span class="pessoa-pesquisa">%s%s</span>', paste(tit, collapse = " · "), extra)
}

# "Atualmente: Professora, UNIFESP" (vínculo atual + destino)
texto_atual <- function(p) {
  partes <- c(esc(vinculo(p)), md(campo(p, "destino"), inline = TRUE))
  partes <- partes[nzchar(partes)]
  if (!length(partes)) return(NULL)
  paste(partes, collapse = ", ")
}

linha_ex <- function(p) {
  cats <- rotulos_categorias(p); atual <- texto_atual(p)
  per <- periodo(p)
  h(if (nzchar(per)) '<li class="ex">' else '<li class="ex sem-periodo">',
    if (nzchar(per)) sprintf('<span class="ex-periodo">%s</span>', esc(per)) else "",
    '<span class="ex-corpo">',
    sprintf('<a class="ex-nome" href="%s">%s</a>', url_pessoa(p$slug), esc(p$nome)),
    if (length(cats)) sprintf(' <span class="ex-cargo">%s</span>', esc(paste(cats, collapse = ", "))) else "",
    if (!is.null(atual)) sprintf('<span class="ex-destino"><span class="rotulo">%s:</span> %s</span>', tr("hoje"), atual) else "",
    '</span></li>')
}

pessoas <- function() {
  todas <- .site$pessoas
  atuais <- Filter(Negate(eh_ex), todas)
  ex <- Filter(eh_ex, todas)
  ex <- ex[order(-sapply(ex, function(p) as.numeric(p$fim %||% 0)), sapply(ex, function(p) p$nome))]

  cats <- names(.site$i18n$categorias)
  grupos <- ""
  for (ct in c(cats, setdiff(unique(vapply(atuais, categoria_principal, "")), cats))) {
    membros <- Filter(function(p) identical(categoria_principal(p), ct), atuais)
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
# Projetos principais (sem contar subprojetos) em andamento
n_projetos <- function(ativos = TRUE, subprojetos = FALSE) {
  prs <- .site$projetos
  if (!subprojetos) prs <- Filter(function(pr) is.null(pr$dentro_de), prs)
  if (ativos) prs <- Filter(function(pr) !pr$encerrado, prs)
  length(prs)
}

# ---------------------------------------------------------------------
#  Projetos de pesquisa
#  Vêm de duas fontes, juntadas por monta_projetos() no build:
#   1. o campo `projetos:` de cada ficha em data/pessoas/ (a pessoa é a
#      responsável principal);
#   2. data/projetos.yml, para projetos sem um responsável único no lab
#      (use `responsavel:` se houver).
#  Um projeto com `dentro_de: <id>` é subprojeto do projeto <id>.
# ---------------------------------------------------------------------
monta_projetos <- function(base, pessoas) {
  out <- list()
  cats <- names(.site$i18n$categorias)
  adiciona <- function(pr, resp = NULL) {
    pr$responsavel <- pr$responsavel %||% resp
    eq <- unique(c(unlist(pr$equipe), unlist(pr$pessoas)))
    pr$equipe <- setdiff(eq, pr$responsavel)
    tit <- pr$pt$titulo %||% pr$en$titulo %||% "projeto"
    pr$id <- pr$id %||% slugify(paste(pr$responsavel %||% "", tit))
    p_resp <- if (!is.null(pr$responsavel)) pessoas[[pr$responsavel]] else NULL
    pr$encerrado <- !is.null(pr$fim %||% NULL) || (!is.null(p_resp) && eh_ex(p_resp))
    if (is.null(pr$fim %||% NULL) && !is.null(p_resp) && eh_ex(p_resp)) pr$fim <- p_resp$fim
    out[[length(out) + 1]] <<- pr
  }
  for (pr in Filter(function(pr) !is.null(pr$pt$titulo %||% pr$en$titulo %||% NULL), lapply(base, limpa))) adiciona(pr)
  if (length(pessoas)) {
    ordem <- order(match(vapply(pessoas, categoria_principal, ""), cats, nomatch = 99),
                   vapply(pessoas, function(p) p$nome, ""))
    for (p in pessoas[ordem]) for (pr in p$projetos) adiciona(pr, p$slug)
  }
  ids <- vapply(out, `[[`, "", "id")
  if (any(duplicated(ids))) warning("Projetos com id repetido: ", paste(unique(ids[duplicated(ids)]), collapse = ", "), call. = FALSE)
  names(out) <- ids
  for (i in seq_along(out)) {
    pai <- out[[i]]$dentro_de %||% NULL
    if (!is.null(pai) && is.null(out[[pai]])) {
      message("  aviso: projeto '", out[[i]]$id, "' aponta para dentro_de: '", pai, "', que não existe. Mostrado como projeto principal.")
      out[[i]]$dentro_de <- NULL
    }
  }
  out
}

subprojetos <- function(id) Filter(function(pr) identical(pr$dentro_de, id), .site$projetos)
# Projetos dos quais a pessoa é responsável principal
projetos_de <- function(slug) Filter(function(pr) identical(pr$responsavel, slug), .site$projetos)
# Projetos em que a pessoa participa (sem ser a responsável)
participacoes_de <- function(slug) Filter(function(pr) slug %in% pr$equipe, .site$projetos)

periodo_projeto <- function(pr) {
  ini <- pr$inicio %||% NULL; fim <- pr$fim %||% NULL
  if (is.null(ini) && is.null(fim)) return("")
  if (is.null(ini)) return(as.character(fim))      # só o ano de conclusão (ex.: defesa)
  if (identical(as.character(ini), as.character(fim))) return(as.character(fim))  # 2012–2012 -> 2012
  paste0(ini, "–", fim %||% "")
}

ancora <- function(pr) paste0(url("research"), "#", pr$id)

# Título de projeto: aceita markdown simples (nomes científicos em *itálico*)
tit_md <- function(x) md(x, inline = TRUE)

# Links do projeto (ex.: texto completo da tese), como setas
# Links do projeto e, numa linha própria iniciada por "Apoio:", os do campo apoio:
links_projeto <- function(pr, classe = "projeto-links") {
  # url: endereço externo; ou pagina: chave de página do site (+ ancora: opcional)
  href <- function(l) if (!is.null(l$pagina)) paste0(url(l$pagina), if (!is.null(l$ancora)) paste0("#", l$ancora) else "") else l$url
  um <- function(ls) h(sapply(ls, function(l) sprintf('<a class="seta" href="%s">%s</a>', esc(href(l)), esc(escolhe(l$rotulo)))))
  out <- ""
  if (length(pr$links)) out <- h(out, sprintf('<p class="%s">', classe), um(pr$links), '</p>')
  if (length(pr$apoio)) out <- h(out, sprintf('<p class="%s projeto-apoio"><span class="rotulo">%s:</span> ', classe, tr("apoio")), um(pr$apoio), '</p>')
  out
}

cartao_projeto <- function(pr) {
  titulo <- campo(pr, "titulo"); resumo <- campo(pr, "resumo")
  tem_img <- img_existe(pr$imagem)
  h(if (tem_img) '<article class="cartao com-imagem">' else '<article class="cartao">',
    if (tem_img) sprintf('<a class="cartao-img" href="%s" tabindex="-1" aria-hidden="true"><img src="%s" alt="" loading="lazy"></a>',
                         ancora(pr), img_src(pr$imagem)) else "",
    if (!is.null(pr$area)) sprintf('<p class="cartao-sobre">%s</p>', esc(escolhe(pr$area))) else "",
    sprintf('<h3%s><a href="%s">%s</a></h3>', attr_lang(titulo), ancora(pr), tit_md(titulo)),
    sprintf('<div class="cartao-texto"%s>%s</div>', attr_lang(resumo), md(resumo)),
    if (!is.null(pr$responsavel)) sprintf('<p class="cartao-resp">%s</p>', esc(.site$pessoas[[pr$responsavel]]$nome %||% "")) else "",
    sprintf('<a class="seta" href="%s">%s</a>', ancora(pr), tr("leia_mais")),
    '</article>')
}

destaques <- function(n = 4) {
  prs <- Filter(function(p) isTRUE(p$destaque) && !p$encerrado, .site$projetos)
  prs <- utils::head(prs, n)
  html_bloco('<div class="cartoes">', h(sapply(prs, cartao_projeto)), '</div>')
}

linha_responsavel <- function(pr) {
  partes <- character()
  if (!is.null(pr$responsavel))
    partes <- c(partes, sprintf('<span class="rotulo">%s:</span> %s', tr("responsavel"), pessoa(pr$responsavel)))
  if (length(pr$equipe))
    partes <- c(partes, sprintf('<span class="rotulo">%s:</span> %s', tr("equipe_projeto"),
                                paste(vapply(pr$equipe, pessoa, ""), collapse = ", ")))
  if (!length(partes)) return("")
  sprintf('<p class="projeto-equipe">%s</p>', paste(partes, collapse = " &nbsp;·&nbsp; "))
}

# Selos de prêmio de um projeto (campo `premios:`): cada item é uma chave de
# `premios` em data/i18n.yml (ex.: tese_ppg_ecologia) ou um texto {pt, en}.
selos_premio <- function(pr) {
  ps <- pr$premios
  if (!length(ps)) return("")
  cat <- .site$i18n$premios
  rot <- vapply(ps, function(x) {
    if (is.character(x) && length(x) == 1 && !is.null(cat[[x]])) escolhe(cat[[x]]) else escolhe(x) %||% ""
  }, "")
  rot <- rot[nzchar(rot)]
  if (!length(rot)) return("")
  sprintf('<p class="premios">%s</p>',
          paste(sprintf('<span class="selo selo-premio"><span class="premio-icone" aria-hidden="true">★</span> %s</span>', esc(rot)), collapse = " "))
}

item_subprojeto <- function(sp) {
  titulo <- campo(sp, "titulo"); resumo <- campo(sp, "resumo")
  resp <- if (!is.null(sp$responsavel)) .site$pessoas[[sp$responsavel]] else NULL
  # nível do trabalho (ex.: Mestrado) se houver; senão, o vínculo atual da pessoa
  cargo <- escolhe(sp$area) %||% (if (!is.null(resp)) vinculo(resp) else NULL)
  meta <- c(if (!is.null(resp)) pessoa(sp$responsavel),
            if (!is.null(cargo)) esc(cargo),
            if (nzchar(periodo_projeto(sp))) esc(periodo_projeto(sp)),
            if (!sp$encerrado) sprintf('<span class="selo">%s</span>', tr("em_andamento")))
  h(sprintf('<li class="subprojeto" id="%s">', sp$id),
    sprintf('<p class="sub-titulo"%s>%s</p>', attr_lang(titulo), tit_md(titulo)),
    if (length(meta)) sprintf('<p class="sub-meta">%s</p>', paste(meta, collapse = " · ")) else "",
    selos_premio(sp),
    if (!is.null(resumo)) sprintf('<p class="sub-resumo"%s>%s</p>', attr_lang(resumo), md(resumo, inline = TRUE)) else "",
    pubs_projeto(sp),
    '</li>')
}

artigo_projeto <- function(pr) {
  titulo <- campo(pr, "titulo"); desc <- campo(pr, "descricao") %||% campo(pr, "resumo")
  links <- pr$links %||% list()
  subs <- subprojetos(pr$id)
  subs <- subs[order(vapply(subs, function(s) s$encerrado, logical(1)))]   # ativos primeiro
  h(sprintf('<article class="projeto" id="%s">', pr$id),
    '<div class="projeto-meta">',
    sprintf('<span class="selo%s">%s</span>', if (pr$encerrado) " selo-neutro" else "",
            if (pr$encerrado) tr("encerrado") else tr("em_andamento")),
    if (nzchar(periodo_projeto(pr))) sprintf('<span>%s</span>', esc(periodo_projeto(pr))) else "",
    if (!is.null(pr$parceiros)) sprintf('<span>%s: %s</span>', tr("parceiros"), esc(escolhe(pr$parceiros))) else "",
    if (!is.null(pr$financiamento)) sprintf('<span>%s</span>', esc(escolhe(pr$financiamento))) else "",
    '</div>',
    if (img_existe(pr$imagem)) figura(img_src(pr$imagem), "projeto-img", alt = escolhe(pr$imagem_alt) %||% "",
                                      legenda = escolhe(pr$imagem_legenda), credito = pr$imagem_credito) else "",
    sprintf('<h3%s>%s</h3>', attr_lang(titulo), tit_md(titulo)),
    sprintf('<div class="projeto-texto"%s>%s</div>', attr_lang(desc), md(desc)),
    linha_responsavel(pr),
    links_projeto(pr),
    pubs_projeto(pr),
    if (length(subs)) h('<div class="subprojetos">',
                        sprintf('<h4>%s <span class="contagem">%d</span></h4>', tr("subprojetos"), length(subs)),
                        '<ul>', h(sapply(subs, item_subprojeto)), '</ul></div>') else "",
    '</article>')
}

projetos <- function(encerrados = TRUE) {
  principais <- Filter(function(pr) is.null(pr$dentro_de), .site$projetos)
  ativos <- Filter(function(pr) !pr$encerrado, principais)
  fechados <- Filter(function(pr) pr$encerrado, principais)
  # encerrados: do mais recente para o mais antigo (sem ano vão para o fim)
  ano_fim <- vapply(fechados, function(pr) suppressWarnings(as.numeric(pr$fim %||% NA)), numeric(1))
  fechados <- fechados[order(-ano_fim, na.last = TRUE)]
  out <- h('<div class="projetos">', h(sapply(ativos, artigo_projeto)), '</div>')
  if (encerrados && length(fechados)) {
    out <- h(out, sprintf('<h3 class="projetos-encerrados-titulo">%s</h3>', tr("projetos_encerrados")),
             '<ul class="projetos-encerrados">',
             h(sapply(fechados, function(pr) {
               t <- campo(pr, "titulo")
               meta <- c(if (!is.null(pr$area)) esc(escolhe(pr$area)),
                         if (!is.null(pr$responsavel)) pessoa(pr$responsavel),
                         if (nzchar(periodo_projeto(pr))) esc(periodo_projeto(pr)),
                         if (length(pr$links)) sprintf('<a href="%s">%s</a>', esc(pr$links[[1]]$url), esc(escolhe(pr$links[[1]]$rotulo))))
               h(sprintf('<li id="%s"><span class="enc-titulo"%s>%s</span>', pr$id, attr_lang(t), tit_md(t)),
                 if (length(meta)) sprintf(' <span class="enc-meta">%s</span>', paste(meta, collapse = " · ")) else "",
                 if (length(subprojetos(pr$id))) h('<ul>', h(sapply(subprojetos(pr$id), item_subprojeto)), '</ul>') else "",
                 '</li>')
             })), '</ul>')
  }
  html_bloco(out)
}

# ---------------------------------------------------------------------
#  Linhas de pesquisa (data/linhas.yml)
#  Cada projeto principal entra na(s) linha(s) do seu campo `linha:`;
#  subprojetos aparecem dentro do projeto pai.
# ---------------------------------------------------------------------
linhas_do_projeto <- function(pr) unlist(pr$linha)
n_linhas <- function() length(.site$linhas)

# ordem: em andamento primeiro; depois encerrados, do mais recente ao mais antigo
ordena_projetos <- function(prs) {
  if (!length(prs)) return(prs)
  enc <- vapply(prs, function(pr) isTRUE(pr$encerrado), logical(1))
  fim <- vapply(prs, function(pr) suppressWarnings(as.numeric(pr$fim %||% NA)), numeric(1))
  prs[order(enc, -fim, na.last = TRUE)]
}

n_projetos_arvore <- function(prs) sum(vapply(prs, function(pr) 1L + length(subprojetos(pr$id)), integer(1)))

item_linha <- function(pr) {
  titulo <- campo(pr, "titulo"); resumo <- campo(pr, "resumo") %||% campo(pr, "descricao")
  subs <- ordena_projetos(subprojetos(pr$id))
  meta <- c(if (!is.null(pr$responsavel)) pessoa(pr$responsavel),
            if (!is.null(pr$area)) esc(escolhe(pr$area)),
            if (nzchar(periodo_projeto(pr))) esc(periodo_projeto(pr)),
            if (!is.null(pr$financiamento)) esc(escolhe(pr$financiamento)),
            if (!pr$encerrado) sprintf('<span class="selo">%s</span>', tr("em_andamento")))
  h(sprintf('<li class="lp%s" id="%s">', if (length(subs)) " lp-com-subs" else "", pr$id_html %||% pr$id),
    sprintf('<p class="lp-titulo"%s>%s</p>', attr_lang(titulo), tit_md(titulo)),
    sprintf('<p class="sub-meta">%s</p>', paste(meta, collapse = " · ")),
    selos_premio(pr),
    if (!is.null(resumo)) sprintf('<div class="lp-resumo"%s>%s</div>', attr_lang(resumo), md(resumo)) else "",
    links_projeto(pr),
    pubs_projeto(pr),
    if (length(subs)) h('<div class="subprojetos">',
                        sprintf('<h4>%s <span class="contagem">%d</span></h4>', tr("subprojetos"), length(subs)),
                        '<ul>', h(sapply(subs, item_subprojeto)), '</ul></div>') else "",
    '</li>')
}

# Selo "Aceitando orientações": com texto em `orientacao`, abre uma caixa explicativa
# Publicações resultantes de um projeto (campo `publicacoes` do projeto)
pubs_projeto <- function(pr) {
  pubs <- Filter(function(x) nzchar(trimws(x)), as.character(unlist(pr$publicacoes)))
  if (!length(pubs)) return("")
  bloco_expansivel("projeto-pubs", tr("pubs_projeto"), tr("ocultar_publicacoes"), length(pubs),
                   h('<ul class="pubs projeto-pubs-lista">', h(sprintf('<li>%s</li>', sapply(pubs, md, inline = TRUE))), '</ul>'))
}

selo_orientacao <- function(l) {
  if (!isTRUE(l$aceita_estudantes)) return("")
  txt <- campo(l, "orientacao")
  if (is.null(txt)) return(sprintf('<span class="selo selo-aceita">%s</span>', tr("aceita_estudantes")))
  h('<details class="linha-orientacao">',
    sprintf('<summary class="selo selo-aceita">%s</summary>', tr("aceita_estudantes")),
    sprintf('<div class="orientacao-caixa"%s>%s</div>', attr_lang(txt), md(txt)),
    '</details>')
}

# botão (details) que mostra/oculta uma lista
bloco_expansivel <- function(classe, rotulo_mostrar, rotulo_ocultar, n, corpo) {
  h(sprintf('<details class="linha-expande %s">', classe),
    sprintf('<summary><span class="mostrar">%s</span><span class="ocultar">%s</span> <span class="contagem">%d</span></summary>',
            rotulo_mostrar, rotulo_ocultar, n),
    corpo, '</details>')
}

quadro_linha <- function(l, prs) {
  prs <- ordena_projetos(prs)
  n <- n_projetos_arvore(prs)
  titulo <- campo(l, "titulo") %||% l$titulo
  texto <- campo(l, "descricao") %||% campo(l, "resumo")
  pubs <- Filter(function(x) nzchar(trimws(x)), as.character(unlist(l$publicacoes)))
  h(sprintf('<article class="linha" id="linha-%s">', l$id),
    if (img_existe(l$imagem)) figura(img_src(l$imagem), "linha-img", alt = campo(l, "imagem_alt") %||% "",
                                     legenda = campo(l, "imagem_legenda"), credito = l$imagem_credito) else "",
    '<div class="linha-cab">',
    sprintf('<h3%s>%s</h3>', attr_lang(titulo), tit_md(titulo)),
    '</div>',
    if (!is.null(texto)) sprintf('<div class="linha-texto"%s>%s</div>', attr_lang(texto), md(texto)) else "",
    selo_orientacao(l),
    '<div class="linha-acoes">',
    if (length(pubs)) bloco_expansivel("linha-pubs", tr("ver_publicacoes"), tr("ocultar_publicacoes"), length(pubs),
                                       h('<ul class="pubs linha-pubs-lista">', h(sprintf('<li>%s</li>', sapply(pubs, md, inline = TRUE))), '</ul>')) else "",
    if (n) bloco_expansivel("linha-projetos", tr("ver_projetos"), tr("ocultar_projetos"), n,
                            h('<ul class="lp-lista">', h(sapply(prs, item_linha)), '</ul>')) else "",
    '</div>',
    '</article>')
}

linhas <- function(outros = TRUE) {
  principais <- Filter(function(pr) is.null(pr$dentro_de), .site$projetos)
  ids_linhas <- vapply(.site$linhas, function(l) l$id, "")
  out <- ""
  for (l in .site$linhas) {
    prs <- Filter(function(pr) l$id %in% linhas_do_projeto(pr), principais)
    # subprojeto que declara também outra linha, além da do pai, aparece nela por conta própria
    extras <- Filter(function(pr) {
      if (is.null(pr$dentro_de) || !(l$id %in% linhas_do_projeto(pr))) return(FALSE)
      pai <- .site$projetos[[pr$dentro_de]]
      is.null(pai) || !(l$id %in% linhas_do_projeto(pai))
    }, .site$projetos)
    extras <- lapply(extras, function(pr) { pr$id_html <- paste0(pr$id, "--", l$id); pr })
    out <- h(out, quadro_linha(l, c(prs, extras)))
  }
  sem <- Filter(function(pr) !any(linhas_do_projeto(pr) %in% ids_linhas), principais)
  for (pr in sem) if (!is.null(pr$linha))
    message("  aviso: projeto '", pr$id, "' aponta para linha: '", paste(pr$linha, collapse = ", "), "', que não existe em data/linhas.yml.")
  if (outros && length(sem))
    out <- h(out, quadro_linha(list(id = "outros", titulo = tr("outros_projetos")), sem))
  html_bloco('<div class="linhas">', out, '</div>')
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
  href <- paste0(.site$root, caminho_post(p$pasta, p$lang_post))
  # miniatura: só na lista (cai para a capa); miniatura_inteira: sem recorte
  mini <- p$miniatura %||% p$capa
  tem_capa <- img_existe(mini, base = file.path("blog", p$pasta))
  h(if (tem_capa) '<li class="post-item com-capa">' else '<li class="post-item">',
    sprintf('<time datetime="%s">%s</time>', p$data, data_curta(p$data)),
    '<div>',
    sprintf('<a class="post-titulo" href="%s"%s>%s</a>%s', paste0(.site$root, caminho_post(p$pasta, p$lang_post)),
            lang_attr, esc(p$title), selo),
    if (!is.null(p$resumo)) sprintf('<p class="post-resumo"%s>%s</p>', lang_attr, md(p$resumo, inline = TRUE)) else "",
    '</div>',
    if (tem_capa) sprintf('<a class="post-capa%s" href="%s" tabindex="-1" aria-hidden="true"><img src="%s%s" alt="" loading="lazy"></a>',
                          if (isTRUE(p$miniatura_inteira)) " post-capa-inteira" else "", href, href, mini) else "",
    '</li>')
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
      h(if (!is.null(r$id)) sprintf('<li class="recurso" id="%s">', esc(r$id)) else '<li class="recurso">',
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

# ---------------------------------------------------------------------
#  Foto em faixa larga (página inicial ou qualquer página)
#  No cabeçalho do .Rmd:   foto: "img/home/campo.jpg"
#                          foto_legenda: "Texto"   (opcional)
#                          foto_credito: "Nome"    (opcional)
#  No corpo:               ```{r} faixa_foto() ```
#  Sem `foto:` (ou sem o arquivo), não aparece nada.
# ---------------------------------------------------------------------
faixa_foto <- function(arquivo = rmarkdown::metadata$foto,
                       legenda = rmarkdown::metadata$foto_legenda,
                       credito = rmarkdown::metadata$foto_credito,
                       alt = rmarkdown::metadata$foto_alt %||% "") {
  if (!img_existe(arquivo)) return(html_bloco(""))
  html_bloco(figura(img_src(arquivo), "faixa-foto", alt = alt, legenda = legenda, credito = credito))
}

# ---------------------------------------------------------------------
#  Imagem no topo de um cartão de disciplina (páginas de Ensino)
#  Dentro do bloco ::: {.curso}, antes do sobretítulo:
#    ```{r}
#    img_curso("img/ensino/arquivo.png")
#    ```
#  Todas as imagens ocupam a mesma moldura (16:10), para os cartões ficarem
#  uniformes. Por padrão a imagem é recortada para preencher a moldura;
#  inteira = TRUE mostra a imagem toda, sobre fundo branco (bom para
#  figuras e desenhos). posicao ajusta o recorte (ex.: "top", "left").
#  Sem arquivo, não aparece nada.
# ---------------------------------------------------------------------
img_curso <- function(arquivo, alt = "", credito = NULL, inteira = FALSE, posicao = NULL) {
  if (!img_existe(arquivo)) return(html_bloco(""))
  estilo <- if (!is.null(posicao)) sprintf(' style="object-position: %s"', esc(posicao)) else ""
  html_bloco(sprintf('<figure class="curso-img%s"><img src="%s" alt="%s" loading="lazy"%s>%s</figure>',
                     if (isTRUE(inteira)) " curso-img-inteira" else "",
                     img_src(arquivo), esc(alt), estilo,
                     if (!is.null(credito)) sprintf('<figcaption class="credito">%s</figcaption>', md(credito, inline = TRUE)) else ""))
}

# ---------------------------------------------------------------------
#  Galeria (data/galeria.yml + fotos em assets/img/galeria/)
#  ```{r} galeria(titulo = "O laboratório em imagens", n = 6) ```
#  Sem fotos, não aparece nada (nem o título).
# ---------------------------------------------------------------------
galeria <- function(titulo = NULL, n = Inf, sobretitulo = NULL) {
  fotos <- Filter(function(f) img_existe(f$arquivo), .site$galeria %||% list())
  if (!length(fotos)) return(html_bloco(""))
  fotos <- utils::head(fotos, n)
  itens <- vapply(fotos, function(f) {
    leg <- escolhe(f$legenda)
    figura(img_src(f$arquivo), "galeria-item", alt = escolhe(f$alt) %||% (leg %||% ""),
           legenda = leg, credito = f$credito, link = img_src(f$arquivo))
  }, "")
  html_bloco('<div class="secao galeria-secao">',
             if (!is.null(sobretitulo)) sprintf('<span class="sobretitulo">%s</span>', esc(sobretitulo)) else "",
             if (!is.null(titulo)) sprintf('<h2>%s</h2>', esc(titulo)) else "",
             '<div class="galeria">', h(itens), '</div></div>')
}
