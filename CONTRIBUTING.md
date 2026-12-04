# Como contribuir com o site do LET

Guia para a equipe: como propor alterações no site, acompanhar a revisão e
responder a comentários, **pelo navegador** ou **com uma cópia local**.

> **Regra de ouro:** nada vai para o ar sem aprovação. Toda alteração entra
> como um *pull request* (PR); a coordenação revisa, aprova e só então o site
> é atualizado. Então pode experimentar sem medo: você não quebra a página.

Sumário: [Palavras-chave](#palavras-chave) ·
[Caminho A: pelo navegador](#caminho-a-tudo-pelo-navegador) ·
[Caminho B: cópia local](#caminho-b-cópia-local-no-seu-computador) ·
[Revisar o PR de outra pessoa](#revisar-o-pr-de-outra-pessoa) ·
[Boas práticas](#boas-práticas) ·
[Resumo de comandos](#resumo-de-comandos-git) ·
[Para aprender mais](#para-aprender-mais)

---

## Antes de começar

1. Crie uma conta em [github.com](https://github.com) (gratuita).
2. Peça à coordenação para ser adicionado(a) ao repositório. Você receberá um
   convite por e-mail; aceite-o.
3. Leia, no [README](README.md#como-editar-cada-seção), qual arquivo
   corresponde ao que você quer mudar. Na maior parte das vezes será a sua
   ficha, em [`data/pessoas/`](data/pessoas/README.md), ou um post em
   [`blog/`](blog/README.md).

## Palavras-chave

| Termo | O que é |
|---|---|
| **repositório** | a pasta do projeto, com todo o histórico, guardada no GitHub |
| **commit** | um "salvamento" com descrição; o histórico é uma sequência de commits |
| **branch** (ramo) | uma linha paralela de trabalho. A `main` é a versão publicada; cada proposta vive na sua própria branch |
| **pull request (PR)** | o pedido para juntar uma branch à `main`. É onde acontecem a verificação, a revisão e a conversa |
| **revisão** (*review*) | comentários, aprovação ou pedido de mudanças num PR |
| **merge** | juntar a branch do PR à `main`. No nosso caso, isso publica a alteração |
| **clone** | a cópia local do repositório no seu computador |
| **push / pull** | enviar seus commits para o GitHub / trazer as novidades do GitHub |

---

## Caminho A: tudo pelo navegador

Ideal para editar a ficha pessoal, projetos, publicações, recursos, textos de
páginas e posts sem código R. Não precisa instalar nada.

### A1. Propor uma alteração

1. No repositório, navegue até o arquivo (ex.: `data/pessoas/seu-nome.yml`).
2. Clique no **lápis** (*Edit this file*), no canto superior direito do arquivo.
3. Faça as alterações. A aba *Preview* mostra como fica (útil em `.md`).
4. Clique em **Commit changes…**. Na janela que abre:
   - em *Commit message*, escreva um resumo curto (ex.: "Atualiza minha ficha");
   - escolha **Create a new branch for this commit and start a pull request**
     e dê um nome à branch (ex.: `ana/ficha`);
   - clique em **Propose changes**.
5. Na tela *Open a pull request*, confira o título, descreva o que mudou
   (o modelo traz um checklist) e clique em **Create pull request**.

Pronto: o PR está aberto e a coordenação é avisada.

### A2. Mais de um arquivo no mesmo PR

Depois de criar o PR, as próximas edições devem ir **para a mesma branch**:

1. Na página inicial do repositório, clique no seletor de branch (botão que
   mostra `main`, no alto à esquerda) e escolha a sua branch (ex.: `ana/ficha`).
2. Navegue até o outro arquivo e edite normalmente.
3. Em **Commit changes…**, escolha **Commit directly to the `ana/ficha` branch**.

O PR é atualizado automaticamente.

### A3. Enviar uma foto ou outro arquivo

1. Com a **sua branch** selecionada, navegue até a pasta (ex.: `assets/img/pessoas/`).
2. **Add file → Upload files**, arraste o arquivo e faça o commit na sua branch.
3. Reduza a foto antes (até ~1200 px de largura; ver [assets/README.md](assets/README.md#tamanho-dos-arquivos)).

### A4. Acompanhar a verificação e ver a prévia

No fim da página do PR aparece a verificação automática:

- **✓ verde:** o site foi gerado sem erros.
- **✗ vermelho:** algo quebrou. Clique em **Details** para ver a mensagem
  (o erro mais comum é de indentação no YAML).

Para **ver como o site ficou**: aba **Checks → Verificar alterações**. Em
*Summary* aparecem o resultado do build (avisos, traduções pendentes) e, no
fim, o artefato **`previa-do-site`**. Baixe, descompacte e, dentro da pasta,
rode `python3 -m http.server` (ou peça a alguém com cópia local).

### A5. Responder à revisão

A coordenação pode aprovar, comentar ou pedir mudanças (*Request changes*).

1. Leia os comentários na aba **Conversation** ou ao lado das linhas, em
   **Files changed**.
2. Corrija editando os arquivos **na sua branch** (como em A2). Se o revisor
   deixou uma *sugestão* pronta, basta clicar em **Commit suggestion**.
3. Marque cada conversa resolvida com **Resolve conversation**.
4. Peça nova revisão: no quadro **Reviewers**, à direita, clique no ícone de
   setas ao lado do nome do revisor.

### A6. Depois do merge

Quando o PR for aprovado e juntado (*Merged*), o site é atualizado em 2 a 3
minutos. Clique em **Delete branch** na página do PR para manter tudo limpo.

---

## Caminho B: cópia local no seu computador

Necessário para posts com código R (gráficos, análises) e prático para quem
vai mexer em muitos arquivos. Requer R, Pandoc (vem com o RStudio), os
pacotes do site e o [git](https://git-scm.com/downloads). Veja
[Como renderizar o site](README.md#como-renderizar-o-site).

### B1. Uma vez só

```bash
git clone https://github.com/USUARIO/let-site.git
cd let-site
git config user.name  "Seu Nome"
git config user.email "seu-email@usp.br"
```

Para o GitHub aceitar seu `push`, você precisa se autenticar uma vez. O jeito
mais simples é instalar o [GitHub CLI](https://cli.github.com/) e rodar
`gh auth login`. Alternativas (token, SSH) estão no
[Happy Git with R](https://happygitwithr.com/https-pat.html).

### B2. A cada alteração

```bash
git switch main
git pull                          # traz a versão mais recente
git switch -c ana/post-seminario  # cria a sua branch

# ... edite os arquivos ...

Rscript build.R                   # gera o site e mostra erros/avisos
python3 -m http.server -d _site   # confira em http://localhost:8000

git add blog/2026-12-10-seminario _freeze/
git commit -m "Post sobre o seminário de modelos"
git push -u origin ana/post-seminario
```

Para abrir o PR, use **uma** destas opções:

- clique no link que o `git push` mostra no terminal;
- ou abra o repositório no GitHub e clique em **Compare & pull request**;
- ou, com o GitHub CLI: `gh pr create --fill`.

> Posts com código R: sempre inclua a pasta `_freeze/` no commit (ver
> [blog/README.md](blog/README.md#posts-com-código-r)).

### B3. Responder à revisão

Edite os arquivos, e na mesma branch:

```bash
git add -A
git commit -m "Ajustes pedidos na revisão"
git push
```

O PR é atualizado automaticamente.

### B4. Depois do merge

```bash
git switch main
git pull
git branch -d ana/post-seminario
```

### B5. Se a `main` mudou enquanto você trabalhava

Se o PR avisar que há conflitos (*This branch has conflicts*):

```bash
git switch main && git pull
git switch ana/post-seminario
git merge main          # o git aponta os arquivos em conflito
# edite os arquivos, escolhendo entre as versões marcadas com <<<<<<< e >>>>>>>
git add <arquivos-resolvidos>
git commit
git push
```

Na dúvida, peça ajuda no próprio PR: é para isso que ele serve.

### Sem linha de comando

- **RStudio:** abra `let-site.Rproj`; a aba **Git** tem botões para *Pull*,
  *New Branch*, *Commit* e *Push*. Depois do *Push*, abra o PR no GitHub
  (**Compare & pull request**).
- **[GitHub Desktop](https://desktop.github.com/):** *Current branch → New
  branch*, *Commit to …*, *Push origin* e **Create Pull Request**.
- **Emacs:** [Magit](https://magit.vc/) (`b c` cria branch, `c c` faz commit,
  `P u` envia) e [Forge](https://magit.vc/manual/forge/) para criar e revisar
  PRs sem sair do editor.

---

## Revisar o PR de outra pessoa

Qualquer pessoa da equipe pode comentar um PR; a aprovação que libera a
publicação é da coordenação (definida em `.github/CODEOWNERS`).

1. Abra o PR e vá em **Files changed**.
2. Passe o mouse sobre uma linha e clique no **+** para comentar. Para
   propor um texto pronto, use o botão de **sugestão** (ícone ±): o autor
   aceita com um clique.
3. Termine em **Review changes** e escolha **Comment** (só comentários),
   **Approve** (aprovar) ou **Request changes** (pedir mudanças).
4. Para ver o resultado, baixe a prévia (A4) ou, com cópia local:
   `gh pr checkout 12 && Rscript build.R`.

---

## Boas práticas

- **Um assunto por PR.** "Atualiza minha ficha" e "Post do seminário" são dois PRs.
- **Branches com seu nome e o assunto:** `ana/ficha`, `bruno/post-seminario`.
- **Títulos claros** no commit e no PR: o que muda, não "update".
- **Português e inglês juntos**, ou anote no PR o que falta traduzir.
- **Nunca edite `_site/`**: é gerado automaticamente e não é versionado.
- **Fotos leves** e **sem dados pessoais sensíveis** (endereço, telefone).
- **Pergunte no PR.** Comentários são o lugar certo para dúvidas.

---

## Resumo de comandos git

| Para… | Comando |
|---|---|
| copiar o repositório (uma vez) | `git clone <url>` |
| ver o estado dos arquivos | `git status` |
| trazer novidades do GitHub | `git pull` |
| criar e entrar numa branch | `git switch -c nome/assunto` |
| trocar de branch | `git switch main` |
| preparar arquivos para o commit | `git add <arquivo>` ou `git add -A` |
| registrar um commit | `git commit -m "mensagem"` |
| enviar a branch ao GitHub | `git push -u origin nome/assunto` (depois, só `git push`) |
| ver o histórico | `git log --oneline` |
| descartar mudanças não salvas num arquivo | `git restore <arquivo>` |
| abrir um PR (GitHub CLI) | `gh pr create --fill` |
| baixar o PR de alguém para testar | `gh pr checkout <número>` |

---

## Para aprender mais

- [Olá, Mundo](https://docs.github.com/pt/get-started/start-your-journey/hello-world): tutorial de 10 minutos do GitHub (branch, commit, PR, merge), em português.
- [Como criar um pull request](https://docs.github.com/pt/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request) e
  [Revisar alterações em um pull request](https://docs.github.com/pt/pull-requests/collaborating-with-pull-requests/reviewing-changes-in-pull-requests/reviewing-proposed-changes-in-a-pull-request): documentação oficial, em português.
- [Git cheat sheet](https://education.github.com/git-cheat-sheet-education.pdf): folha de consulta de uma página com os comandos mais usados.
- [Happy Git and GitHub for the useR](https://happygitwithr.com/): git e GitHub para quem usa R (instalação, autenticação, RStudio).
- [Pro Git](https://git-scm.com/book/pt-br/v2): o livro completo sobre git, com navegação em português.
