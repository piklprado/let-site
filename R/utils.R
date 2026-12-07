# =====================================================================
#  Funções utilitárias: idiomas, links, markdown, datas, templates
#  (carregadas no ambiente do site por R/build_site.R)
# =====================================================================

`%||%` <- function(a, b) {
  if (is.null(a) || length(a) == 0) return(b)
  if (length(a) == 1 && (is.na(a) || identical(trimws(as.character(a)), ""))) return(b)
  a
}

# Escapa texto para HTML
esc <- function(x) {
  x <- as.character(x %||% "")
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

# Converte markdown (campos dos arquivos YAML) em HTML
md <- function(x, inline = FALSE) {
  x <- paste(x %||% "", collapse = "\n")
  if (!nzchar(trimws(x))) return("")
  h <- commonmark::markdown_html(x, extensions = TRUE, smart = TRUE)
  h <- trimws(h)
  if (inline) h <- sub("(?s)^<p>(.*)</p>$", "\\1", h, perl = TRUE)
  h
}

# Junta pedaços de HTML
h <- function(...) paste0(..., collapse = "")

# Bloco de HTML cru para inserir a partir de um chunk do R Markdown
html_bloco <- function(...) {
  knitr::asis_output(paste0("\n\n```{=html}\n", h(...), "\n```\n\n"))
}

# ---------------------------------------------------------------------
#  Idiomas
# ---------------------------------------------------------------------
idiomas <- function() unlist(.site$cfg$idiomas)
idioma_padrao <- function() idiomas()[1]

# Escolhe o valor do idioma atual em uma lista {pt: ..., en: ...}.
# Se faltar tradução, usa o idioma padrão e marca o atributo "lang".
escolhe <- function(v, lang = .site$lang) {
  if (is.null(v)) return(NULL)
  if (is.list(v) && !is.null(names(v)) && any(names(v) %in% idiomas())) {
    out <- v[[lang]]
    if (is.null(out) || identical(out, "")) {
      for (l in idiomas()) {
        if (!is.null(v[[l]]) && !identical(v[[l]], "")) {
          out <- v[[l]]; attr(out, "lang") <- l; break
        }
      }
    }
    return(out)
  }
  v
}

# Campo de um objeto com blocos por idioma (pessoas, projetos):
#   obj$pt$cargo / obj$en$cargo  -> campo(obj, "cargo")
campo <- function(obj, nome, lang = .site$lang) {
  v <- obj[[lang]][[nome]]
  if (!is.null(v) && !identical(v, "")) return(v)
  for (l in idiomas()) {
    v <- obj[[l]][[nome]]
    if (!is.null(v) && !identical(v, "")) { attr(v, "lang") <- l; return(v) }
  }
  NULL
}

# Atributo lang="..." quando o texto exibido está em outro idioma
attr_lang <- function(v) {
  l <- attr(v, "lang")
  if (is.null(l) || l == .site$lang) "" else sprintf(' lang="%s"', l)
}

# Texto fixo da interface (data/i18n.yml)
tr <- function(chave, lang = .site$lang) {
  v <- .site$i18n[[chave]]
  if (is.null(v)) return(chave)
  escolhe(v, lang)
}

# ---------------------------------------------------------------------
#  Links (sempre relativos, para o site funcionar em qualquer endereço)
# ---------------------------------------------------------------------

# Caminho (a partir da raiz do site) de uma página pela chave
caminho <- function(chave, lang = .site$lang) {
  if (chave == "home") return(paste0(lang, "/"))
  if (chave == "blog") return(paste0(lang, "/blog/"))
  p <- Filter(function(x) x$tipo == "pagina" && x$chave == chave && x$lang == lang,
              .site$paginas)
  if (length(p)) return(p[[1]]$caminho)
  NULL
}

# URL relativa de uma página pela chave: url("people"), url("home")
url <- function(chave, lang = .site$lang) {
  p <- caminho(chave, lang) %||% caminho("home", lang)
  paste0(.site$root, p)
}

# Endereço de um arquivo em assets/: asset("img/logo.svg")
asset <- function(arquivo) paste0(.site$root, "assets/", arquivo)

# ---------------------------------------------------------------------
#  Imagens opcionais: só aparecem se o campo estiver preenchido E o
#  arquivo existir. Caminhos relativos a assets/ (ex.: "img/projetos/aves.jpg")
#  ou endereços completos (https://...).
# ---------------------------------------------------------------------
eh_url <- function(x) grepl("^https?://", x)
img_existe <- function(x, base = "assets") {
  x <- x %||% NULL
  if (is.null(x)) return(FALSE)
  if (eh_url(x)) return(TRUE)
  ok <- file.exists(file.path(.site$proj, base, x))
  if (!ok) {
    aviso <- paste0(base, "/", x)
    if (!aviso %in% .site$avisos_img) {
      .site$avisos_img <- c(.site$avisos_img, aviso)
      message("  aviso: imagem não encontrada (será omitida): ", aviso)
    }
  }
  ok
}
img_src <- function(x) if (eh_url(x)) x else asset(x)

# <figure> com legenda/crédito opcionais
figura <- function(src, classe, alt = "", legenda = NULL, credito = NULL, link = NULL) {
  cap <- c(if (!is.null(legenda)) md(legenda, inline = TRUE),
           if (!is.null(credito)) sprintf('<span class="credito">%s</span>', md(credito, inline = TRUE)))
  img <- sprintf('<img src="%s" alt="%s" loading="lazy">', src, esc(alt))
  if (!is.null(link)) img <- sprintf('<a href="%s">%s</a>', link, img)
  h(sprintf('<figure class="%s">', classe), img,
    if (length(cap)) sprintf('<figcaption>%s</figcaption>', paste(cap, collapse = " ")) else "",
    '</figure>')
}

caminho_pessoa <- function(slug, lang = .site$lang) {
  paste0(caminho("people", lang) %||% paste0(lang, "/people/"), slug, "/")
}
url_pessoa <- function(slug, lang = .site$lang) paste0(.site$root, caminho_pessoa(slug, lang))

caminho_post <- function(pasta, lang = .site$lang) paste0(lang, "/blog/", pasta, "/")

# Profundidade -> prefixo relativo até a raiz ("../../")
prefixo_raiz <- function(caminho) {
  n <- length(strsplit(sub("/$", "", caminho), "/", fixed = TRUE)[[1]])
  if (!nzchar(caminho)) n <- 0
  paste(rep("../", n), collapse = "")
}

# ---------------------------------------------------------------------
#  Datas
# ---------------------------------------------------------------------
data_longa <- function(d, lang = .site$lang) {
  d <- as.Date(d)
  m <- .site$i18n$meses[[lang]][as.integer(format(d, "%m"))]
  dia <- as.integer(format(d, "%d")); ano <- format(d, "%Y")
  if (lang == "pt") sprintf("%d de %s de %s", dia, m, ano) else sprintf("%s %d, %s", m, dia, ano)
}
data_curta <- function(d, lang = .site$lang) {
  d <- as.Date(d)
  m <- substr(.site$i18n$meses[[lang]][as.integer(format(d, "%m"))], 1, 3)
  sprintf("%s %s %s", format(d, "%d"), m, format(d, "%Y"))
}

# ---------------------------------------------------------------------
#  Templates: substitui {{chave}} pelos valores (conteúdo por último)
# ---------------------------------------------------------------------
preenche <- function(tpl, valores) {
  for (n in names(valores)) {
    tpl <- gsub(paste0("{{", n, "}}"), valores[[n]] %||% "", tpl, fixed = TRUE)
  }
  tpl
}

# Converte um texto em slug: "Maria José da Silva" -> "maria-jose-da-silva"
slugify <- function(x) {
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- tolower(gsub("[^A-Za-z0-9]+", "-", x))
  gsub("^-|-$", "", x)
}

le_texto <- function(f) paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
escreve_texto <- function(x, f) {
  dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
  writeLines(enc2utf8(x), f, useBytes = TRUE)
}
