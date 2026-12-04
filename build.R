# Gera o site em _site/
#   No RStudio:  source("build.R")
#   No terminal: Rscript build.R
#
# Para forçar a re-renderização de todos os posts do blog:
#   build_site(refazer_posts = TRUE)

if (!isTRUE(l10n_info()$`UTF-8`)) {        # garante acentos corretos
  for (loc in c("C.UTF-8", "en_US.UTF-8", "pt_BR.UTF-8")) if (nzchar(Sys.setlocale("LC_CTYPE", loc))) break
}
source("R/build_site.R", encoding = "UTF-8")
build_site()

# Pré-visualização local (opcional):
#   servr::httd("_site")      # ou, no terminal: python3 -m http.server -d _site
