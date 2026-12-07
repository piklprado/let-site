# Site do LET — Laboratório de Ecologia Teórica

> Para ler esta documentação no navegador, com links entre os guias, rode
> `source("documentacao.R")` (ou `Rscript documentacao.R`) e abra
> `_docs/README.html`.

Site do Laboratório de Ecologia Teórica (Departamento de Ecologia, IB-USP).
É um site **estático e bilíngue** (português primeiro, inglês depois), escrito
em **R Markdown** e publicado pelo **GitHub Pages**.

- Todo o conteúdo fica em arquivos de texto (`.Rmd` e `.yml`) que qualquer
  pessoa do grupo pode editar, inclusive pela interface web do GitHub.
- Um script em R (`build.R`) transforma esses arquivos em HTML na pasta `_site/`.
- A cada `push` na branch `main`, o GitHub gera e publica o site sozinho.
- Os links internos são relativos: a pasta `_site/` funciona no GitHub Pages,
  num domínio institucional ou copiada para o servidor da USP.

---

## Sumário

1. [Estrutura do repositório](#estrutura-do-repositório)
2. [Como editar cada seção](#como-editar-cada-seção)
3. [Como renderizar o site](#como-renderizar-o-site)
4. [Como o bilinguismo funciona](#como-o-bilinguismo-funciona)
5. [Revisão e publicação](#revisão-e-publicação)
6. [Publicação](#publicação)
7. [Problemas comuns](#problemas-comuns)

---

## Estrutura do repositório

```
.
├── _config.yml            Configurações gerais: nome, endereço, menu, cor do tema, URL
├── build.R                Gera o site em _site/  (source("build.R"))
├── documentacao.R         Gera estes READMEs em HTML em _docs/ (para ler localmente)
├── CONTRIBUTING.md        Guia da equipe: propor alterações, PRs, revisão, git
├── let-site.Rproj         Projeto do RStudio
│
├── content/               PÁGINAS FIXAS, uma por idioma            → content/README.md
│   ├── pt/                index.Rmd, pesquisa.Rmd, ensino.Rmd, pessoas.Rmd, recursos.Rmd
│   └── en/                index.Rmd, research.Rmd, teaching.Rmd, people.Rmd, resources.Rmd
│
├── data/                  DADOS ESTRUTURADOS (bilíngues)           → data/README.md
│   ├── pessoas/           uma ficha .yml por pessoa + _modelo.yml  → data/pessoas/README.md
│   ├── linhas.yml         linhas de pesquisa (página Pesquisa)
│   ├── projetos.yml       projetos coletivos, sem responsável único (os demais ficam nas fichas)
│   ├── publicacoes.yml    publicações
│   ├── recursos.yml       tutoriais, cursos, códigos, bases de dados
│   ├── galeria.yml        fotos da galeria (opcional)
│   └── i18n.yml           textos fixos da interface ("Saiba mais", "Ex-integrantes"...)
│
├── blog/                  POSTAGENS, uma pasta por post            → blog/README.md
│   └── AAAA-MM-DD-titulo/ pt.Rmd e/ou en.Rmd (+ imagens, PDFs)
│
├── assets/                CSS, JavaScript, logo, fotos             → assets/README.md
│   ├── css/style.css      cores, fontes, layout
│   ├── js/site.js         menu no celular, abas de Pessoas
│   └── img/               logo, favicon e fotos: pessoas/, projetos/, home/, galeria/
│
├── layouts/base.html      HTML comum a todas as páginas (cabeçalho, rodapé)
├── R/                     MOTOR do site (raramente precisa mexer)  → R/README.md
├── originais/             logo original do GIMP e script de recoloração
│
├── _freeze/               posts já renderizados (VERSIONAR — ver blog/README.md)
├── _site/                 site gerado (NÃO versionar; criado pelo build)
├── .dir-locals.el         Emacs: `C-x p c` gera o site
└── .github/
    ├── workflows/
    │   ├── verificar.yml  gera o site em cada pull request (sem publicar)
    │   └── publicar.yml   publica no GitHub Pages a cada merge em main
    ├── CODEOWNERS         quem aprova as alterações
    └── pull_request_template.md   checklist dos pull requests
```

Regra geral: **conteúdo** vive em `content/`, `data/` e `blog/`; **aparência**
vive em `assets/` e `layouts/`; o **motor** vive em `R/`.

---

## Como editar cada seção

| Quero mudar…                                          | Onde                                             | Guia |
|-------------------------------------------------------|--------------------------------------------------|------|
| Texto de apresentação da página inicial               | `content/pt/index.Rmd` e `content/en/index.Rmd`  | [content/](content/README.md#página-inicial) |
| Quadro "Em resumo" e "Estudantes e colaboração"       | os mesmos `index.Rmd`                            | [content/](content/README.md#página-inicial) |
| Meus projetos de pesquisa (e o resumo no meu cartão)  | `data/pessoas/meu-nome.yml` → `projetos:`        | [data/pessoas/](data/pessoas/README.md#projetos-de-pesquisa) |
| Linhas de pesquisa: texto, imagem, publicações e caixa "Aceitando orientações" | `data/linhas.yml`                                | [data/](data/README.md#linhas-de-pesquisa) |
| Linha de pesquisa de um projeto                       | ficha do responsável → `linha:`                  | [data/](data/README.md#linhas-de-pesquisa) |
| Projeto de aluno como subprojeto de outro             | ficha do aluno → `dentro_de:`                    | [data/pessoas/](data/pessoas/README.md#subprojetos) |
| Destaques da página inicial                           | `destaque: true` no projeto                      | [data/pessoas/](data/pessoas/README.md#projetos-de-pesquisa) |
| Texto introdutório da página Pesquisa                 | `content/pt/pesquisa.Rmd`, `content/en/research.Rmd` | [content/](content/README.md#pesquisa) |
| Publicações                                           | `data/publicacoes.yml`                           | [data/](data/README.md#publicações) |
| Disciplinas (Ensino)                                  | `content/pt/ensino.Rmd`, `content/en/teaching.Rmd` | [content/](content/README.md#ensino) |
| Minha ficha pessoal                                   | `data/pessoas/meu-nome.yml`                      | [data/pessoas/](data/pessoas/README.md) |
| Entrada / saída de integrantes                        | `data/pessoas/*.yml` (campo `fim`)               | [data/pessoas/](data/pessoas/README.md#saída-do-laboratório) |
| Tutoriais, códigos, bases de dados (Recursos)         | `data/recursos.yml`                              | [data/](data/README.md#recursos) |
| Nova postagem no blog                                 | `blog/AAAA-MM-DD-titulo/`                        | [blog/](blog/README.md) |
| Nome do lab, endereço, e-mail, redes, menu            | `_config.yml`                                    | [abaixo](#_configyml) |
| Cor do site (sálvia ou manteiga)                      | `_config.yml` → `tema:`                          | [assets/](assets/README.md#cores) |
| Fotos: pessoas, projetos, capa de post, faixa da página inicial, galeria | `assets/img/` + um campo no arquivo correspondente | [assets/](assets/README.md#imagens) |
| Logo e favicon                                        | `assets/img/`                                    | [assets/](assets/README.md#logo) |
| Rótulos fixos ("Saiba mais", "Equipe atual"...)       | `data/i18n.yml`                                  | [data/](data/README.md#textos-da-interface) |

### `_config.yml`

```yaml
site:
  sigla: "let"                      # ao lado do símbolo no cabeçalho
  nome: {pt: "...", en: "..."}      # nome completo
  email: "prado@ib.usp.br"            # vazio = não aparece
  redes: {github: "...", ...}       # links do rodapé
  url: "https://..."                # endereço público final (metadados e sitemap)
  cname: ""                         # domínio próprio no GitHub Pages
tema: salvia                        # salvia | manteiga
menu: [research, teaching, people, resources]   # itens e ordem do menu
```

### Editando pelo GitHub (sem instalar nada)

As alterações da equipe passam por **revisão antes de ir para o ar**
(ver [Revisão e publicação](#revisão-e-publicação)):

1. Abra o arquivo no GitHub e clique no lápis (**Edit this file**).
2. Faça a alteração e clique em **Commit changes…** → **Propose changes**.
3. Na tela seguinte, clique em **Create pull request** e descreva o que mudou.
4. Uma verificação automática gera o site e mostra se há erros (✓ ou ✗).
5. A coordenação revisa e aprova; o site é atualizado em 2 a 3 minutos.

Isso funciona para fichas pessoais, projetos, publicações, recursos e textos
das páginas. Posts com código R que geram gráficos precisam ser renderizados
no seu computador antes (ver [blog/README.md](blog/README.md#posts-com-código-r)).

---

## Como renderizar o site

### 1. Instale (uma vez)

- [R](https://cran.r-project.org/) ≥ 4.1 e [RStudio](https://posit.co/download/rstudio-desktop/) (o RStudio já traz o Pandoc)
- Os pacotes:

```r
install.packages(c("rmarkdown", "knitr", "yaml", "commonmark"))
```

### 2. Clone o repositório

```bash
git clone https://github.com/SEU-USUARIO/let.git
```

e abra `let-site.Rproj` no RStudio.

### 3. Gere o site

```r
source("build.R")
```

ou, no terminal, `Rscript build.R`. No Emacs, `C-x p c` (`project-compile`)
roda o build na raiz do projeto a partir de qualquer arquivo aberto
(configurado em `.dir-locals.el`). O resultado vai para `_site/`. No final
aparece um resumo, incluindo a lista de **traduções pendentes**:

```
Páginas...
Pessoas (20)...
Blog (2 posts)...
Traduções pendentes (1):
  · post '2026-12-03-tutoriais' sem [en]
Pronto: 55 páginas em _site/ (2.0s)
```

### 4. Veja no navegador

Os arquivos usam links relativos, mas o navegador bloqueia algumas coisas
quando você abre o HTML direto do disco. Use um servidor local:

```r
servr::httd("_site")                    # no R (install.packages("servr"))
```
```bash
python3 -m http.server -d _site 8000    # ou no terminal → http://localhost:8000
```

### O que o build faz

```
_config.yml + data/*.yml ─┐
content/pt|en/*.Rmd ──────┼─► R/build_site.R ─► knitr + pandoc ─► layouts/base.html ─► _site/
blog/*/pt|en.Rmd ─────────┘        (posts já renderizados são lidos de _freeze/)
```

1. Lê a configuração e os dados (`data/`).
2. Renderiza cada página de `content/` com R Markdown. Dentro delas, funções
   como `destaques()` ou `pessoas()` montam blocos a partir dos dados.
3. Gera uma página para cada pessoa a partir da ficha em `data/pessoas/`.
4. Renderiza os posts do blog (ou reaproveita os de `_freeze/`).
5. Envolve tudo no layout comum, copia `assets/` e grava em `_site/`.
6. Cria o redirecionamento da raiz para `/pt/`, a página 404, o `sitemap.xml`
   e, se configurado, o `CNAME`.

Opções:

```r
source("R/build_site.R")
build_site(refazer_posts = TRUE)   # re-renderiza todos os posts, ignorando _freeze/
build_site(saida = "outra-pasta")  # grava em outro lugar
```

---

## Como o bilinguismo funciona

- **Endereços:** `/pt/...` e `/en/...`. A raiz do site leva a `/pt/` (ou ao
  último idioma escolhido pelo visitante).
- **Páginas fixas:** um arquivo por idioma, ligados pelo campo `key:`
  (`pesquisa.Rmd` e `research.Rmd` têm `key: research`). O botão PT/EN leva
  à página equivalente.
- **Pessoas e projetos:** um único arquivo com blocos `pt:` e `en:`. Dados
  neutros (nome, links, publicações) são escritos uma vez só.
- **Blog:** `pt.Rmd` e `en.Rmd` na mesma pasta. Se só existir um, o post
  aparece nos dois blogs, com o selo "em português" no blog em inglês.
- **Faltou tradução?** O site mostra o texto em português no lugar, e o build
  lista o que está pendente.

---

## Revisão e publicação

```
alguém da equipe          verificar.yml              coordenação          publicar.yml
edita e abre um PR  ──►  gera o site, mostra  ──►  revisa e aprova  ──►  publica no
(branch própria)          erros e uma prévia        (merge em main)      GitHub Pages
```

- **Nada vai para o ar sem aprovação.** Só `main` é publicada, e só a
  coordenação pode juntar alterações em `main`.
- **Cada pull request é verificado.** O site é gerado num servidor do
  GitHub; o resumo (erros, avisos de imagem, traduções pendentes) aparece na
  aba *Checks* do PR, com uma prévia do site para baixar (artefato
  `previa-do-site`).
- **A coordenação pode enviar direto para `main`**, sem PR.

### Para a equipe: como propor e acompanhar alterações

O passo a passo completo está no **[guia de contribuição](CONTRIBUTING.md)**:

| Quero… | Guia |
|---|---|
| editar pelo navegador e abrir um PR | [Caminho A](CONTRIBUTING.md#caminho-a-tudo-pelo-navegador) |
| incluir vários arquivos ou fotos no mesmo PR | [A2](CONTRIBUTING.md#a2-mais-de-um-arquivo-no-mesmo-pr) e [A3](CONTRIBUTING.md#a3-enviar-uma-foto-ou-outro-arquivo) |
| ver se o site foi gerado e baixar a prévia | [A4](CONTRIBUTING.md#a4-acompanhar-a-verificação-e-ver-a-prévia) |
| responder aos comentários da revisão | [A5](CONTRIBUTING.md#a5-responder-à-revisão) (navegador) ou [B3](CONTRIBUTING.md#b3-responder-à-revisão) (local) |
| trabalhar na minha cópia local e abrir o PR | [Caminho B](CONTRIBUTING.md#caminho-b-cópia-local-no-seu-computador) |
| revisar o PR de um colega | [Revisar o PR de outra pessoa](CONTRIBUTING.md#revisar-o-pr-de-outra-pessoa) |
| um resumo de git e links para aprender | [Comandos](CONTRIBUTING.md#resumo-de-comandos-git) e [Para aprender mais](CONTRIBUTING.md#para-aprender-mais) |

O GitHub também mostra um link para esse guia sempre que alguém abre um PR.

### Configuração (uma vez, pela conta de administrador)

1. **Quem aprova:** em `.github/CODEOWNERS`, troque `@SEU-USUARIO-GITHUB` pelo
   seu usuário do GitHub (e de quem mais puder aprovar).
2. **Equipe:** *Settings → Collaborators → Add people*, com o papel **Write**.
3. **Proteção da `main`:** *Settings → Rules → Rulesets → New ruleset → New
   branch ruleset*:
   - *Ruleset name:* `Proteger main`; *Enforcement status:* **Active**
   - *Bypass list:* **Add bypass → Repository admin** (para você continuar
     enviando direto)
   - *Target branches:* **Add target → Include default branch**
   - Marque **Restrict deletions** e **Block force pushes**
   - Marque **Require a pull request before merging**, com
     *Required approvals* = 1 e **Require review from Code Owners**
   - Marque **Require status checks to pass** → *Add checks* → `verificar`
     (o nome aparece depois do primeiro PR)
   - **Create**

> Rulesets são gratuitos em repositórios **públicos** (o que o GitHub Pages
> gratuito já exige). Em repositórios privados, exigem plano pago.

### Revisando e aprovando um PR (coordenação)

- **No navegador:** aba *Files changed* para ver o que mudou; aba *Checks* para
  o resultado do build e a prévia; **Review changes → Approve** e depois
  **Merge pull request**. Para pedir ajustes, use **Request changes** com
  comentários nas linhas.
- **No Emacs (Magit + Forge):** `N f f` busca os PRs; abra o PR, faça
  checkout (`b y`), gere o site (`C-x p c`) e veja localmente.
- **Pela linha de comando:** `gh pr checkout 12 && Rscript build.R`.

---

## Publicação

### GitHub Pages (automático)

1. Envie o repositório para o GitHub (branch `main`).
2. Em **Settings → Pages → Build and deployment → Source**, escolha **GitHub Actions**.
3. A cada `push` (ou merge de PR) em `main`, o fluxo
   `.github/workflows/publicar.yml` instala o R, roda `build.R` e publica `_site/`.
4. Ajuste `site.url` no `_config.yml` para o endereço final.

### Endereço institucional

- **Domínio próprio (recomendado):** peça à TI um registro DNS `CNAME` de,
  por exemplo, `let.ib.usp.br` para `SEU-USUARIO.github.io`. Coloque o domínio
  em `site.cname` e em Settings → Pages → Custom domain. Atualize `site.url`.
- **Redirecionamento:** a TI redireciona (301) o endereço institucional para
  o endereço do GitHub Pages.
- **Servidor da USP:** rode `source("build.R")` e copie o conteúdo de
  `_site/` para a pasta pública do servidor. Funciona em qualquer subpasta.

---

## Problemas comuns

| Sintoma | Solução |
|---|---|
| `Pacote 'xxx' não instalado` | `install.packages(c("rmarkdown","knitr","yaml","commonmark"))` |
| `pandoc not found` | Rode pelo RStudio ou instale o [Pandoc](https://pandoc.org/installing.html) |
| Acentos estranhos (`Ã©`) | Salve os arquivos em UTF-8 (padrão do RStudio) |
| Erro de YAML (`mapping values are not allowed`) | Coloque entre aspas textos com `:` — ex.: `vinculo_atual: "Professor: Ecologia"` |
| A pessoa não aparece | O nome do arquivo não pode começar com `_` e deve terminar em `.yml` |
| O post não aparece | Verifique `date:` (AAAA-MM-DD) e se não há `rascunho: true` |
| GitHub Actions falhou num post | O post usa um pacote que o servidor não tem: renderize localmente e faça commit de `_freeze/` |
| Mudei o CSS e nada mudou | Recarregue sem cache (Ctrl+Shift+R) |
