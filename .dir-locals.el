;;; Configuração do Emacs para este projeto.
;;; `C-x p c' (project-compile) gera o site a partir de qualquer arquivo:
;;; roda `Rscript build.R' na raiz do repositório.
((nil . ((compile-command . "Rscript build.R")))
 (yaml-mode . ((indent-tabs-mode . nil)
               (tab-width . 2)))
 (markdown-mode . ((indent-tabs-mode . nil))))
