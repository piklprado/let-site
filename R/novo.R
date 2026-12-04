# =====================================================================
#  Atalhos para criar conteúdo novo já no formato certo
#
#    nova_pessoa("Maria José Silva", categoria = c("graduacao", "mestrado"))
#    novo_post("Seminário de métodos", titulo_en = "Methods seminar",
#              autores = "ana-souza")
# =====================================================================

nova_pessoa <- function(nome, categoria = "doutorado", inicio = format(Sys.Date(), "%Y")) {
  slug <- slugify(nome)
  destino <- file.path("data/pessoas", paste0(slug, ".yml"))
  if (file.exists(destino)) stop("Já existe: ", destino, call. = FALSE)
  modelo <- readLines("data/pessoas/_modelo.yml", encoding = "UTF-8")
  modelo <- gsub("Nome Sobrenome", nome, modelo, fixed = TRUE)
  modelo <- gsub("nome-sobrenome", slug, modelo, fixed = TRUE)
  modelo <- sub("^nome:.*$", sprintf('nome: "%s"', nome), modelo)
  modelo <- sub("^categoria:.*$", sprintf("categoria: [%s]", paste(categoria, collapse = ", ")), modelo)
  modelo <- sub("^inicio:.*$", sprintf("inicio: %s", inicio), modelo)
  escreve_texto(modelo, destino)
  message("Criado: ", destino, "\nFoto (opcional): assets/img/pessoas/", slug, ".jpg")
  if (interactive() && requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable())
    rstudioapi::navigateToFile(destino)
  invisible(destino)
}

novo_post <- function(titulo, titulo_en = NULL, autores = NULL, data = Sys.Date(),
                      idiomas = c("pt", "en")) {
  pasta <- file.path("blog", paste0(format(as.Date(data)), "-", slugify(titulo)))
  if (dir.exists(pasta)) stop("Já existe: ", pasta, call. = FALSE)
  dir.create(pasta, recursive = TRUE)
  aut <- if (length(autores)) paste0("[", paste(autores, collapse = ", "), "]") else "[]"
  for (l in idiomas) {
    t <- if (l == "en") (titulo_en %||% paste("[EN]", titulo)) else titulo
    corpo <- c("---",
               sprintf('title: "%s"', t),
               sprintf("date: %s", format(as.Date(data))),
               sprintf("autores: %s", aut),
               'resumo: ""',
               "tags: []",
               "# rascunho: true   # descomente para não publicar ainda",
               "---", "",
               if (l == "pt") "Escreva aqui. Pode usar **markdown** e blocos de código R." else "Write here. You can use **markdown** and R code chunks.",
               "")
    escreve_texto(corpo, file.path(pasta, paste0(l, ".Rmd")))
  }
  message("Criado: ", pasta)
  invisible(pasta)
}
