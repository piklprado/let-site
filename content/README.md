# `content/` — páginas fixas

Cada página existe uma vez em cada idioma:

| Seção | Português | Inglês | `key:` | Endereço |
|---|---|---|---|---|
| Início | `pt/index.Rmd` | `en/index.Rmd` | `home` | `/pt/`, `/en/` |
| Pesquisa | `pt/pesquisa.Rmd` | `en/research.Rmd` | `research` | `/pt/pesquisa/`, `/en/research/` |
| Ensino | `pt/ensino.Rmd` | `en/teaching.Rmd` | `teaching` | `/pt/ensino/`, `/en/teaching/` |
| Pessoas | `pt/pessoas.Rmd` | `en/people.Rmd` | `people` | `/pt/pessoas/`, `/en/people/` |
| Recursos | `pt/recursos.Rmd` | `en/resources.Rmd` | `resources` | `/pt/recursos/`, `/en/resources/` |

O **nome do arquivo** define o endereço. A **`key:`** liga as duas versões:
é assim que o botão PT/EN sabe para onde ir. Ao editar uma página, edite a
outra versão também (ou anote para traduzir depois: o build avisa).

## Anatomia de uma página

````markdown
---
title: "Pesquisa"                  # título (e rótulo no menu)
key: research                      # liga as versões pt/en
lead: "Frase de abertura."         # opcional: aparece abaixo do título
menu: "Pesquisa"                   # opcional: rótulo do menu, se diferente do título
description: "..."                 # opcional: resumo para buscadores
---

Texto em **markdown**.

## Um subtítulo

```{r}
linhas()          # quadros das linhas de pesquisa, com seus projetos
```
````

- Texto comum é markdown: `**negrito**`, `*itálico*`, `[link](https://...)`, listas com `-`.
- Chunks de R **não mostram o código** nas páginas fixas (nos posts mostram).

## Funções disponíveis

Em chunks ```` ```{r} ````:

| Função | Mostra | Dados |
|---|---|---|
| `destaques()` | cartões dos projetos com `destaque: true` | `projetos:` das fichas + `data/projetos.yml` |
| `linhas()` | quadros das linhas de pesquisa; cada um com botão que mostra os projetos da linha | `data/linhas.yml` + campo `linha:` dos projetos |
| `projetos()` | (alternativa) projetos em andamento, com subprojetos, e lista de encerrados | `projetos:` das fichas + `data/projetos.yml` |
| `publicacoes()` | publicações agrupadas por ano | `data/publicacoes.yml` |
| `pessoas()` | abas Equipe atual / Ex-integrantes | `data/pessoas/` |
| `recursos()` | recursos agrupados | `data/recursos.yml` |
| `ultimas_postagens(3)` | últimos posts do blog | `blog/` |
| `faixa_foto()` | foto larga, se houver `foto:` no cabeçalho da página | `assets/img/` |
| `img_curso("img/ensino/x.png", inteira = TRUE)` | imagem no topo de um cartão de disciplina (moldura 16:10; `inteira = TRUE` não recorta) | `assets/img/ensino/` |
| `galeria(titulo = "...", n = 6)` | grade de fotos com legendas (some se a lista estiver vazia) | `data/galeria.yml` |

No meio do texto, com `` `r ...` ``:

| Código | Resultado |
|---|---|
| `` `r url("people")` `` | endereço de uma página pela `key` (`home`, `research`, `teaching`, `people`, `resources`, `blog`) |
| `` `r pessoa("paulo-inacio-prado")` `` | link com o nome da pessoa |
| `` `r n_membros()` `` / `` `r n_ex()` `` / `` `r n_projetos()` `` / `` `r n_linhas()` `` | contagens automáticas |
| `` `r asset("img/foto.jpg")` `` | endereço de um arquivo em `assets/` |

Exemplo de link interno: `[veja a equipe](`r url("people")`)`.

## Blocos de layout

Trechos entre `::: {.classe}` e `:::` viram caixas com estilo próprio. Os
principais:

| Bloco | Uso |
|---|---|
| `::: {.hero}` com `{.hero-texto}` e `{.hero-lado}` | abertura da página inicial, em duas colunas |
| `::: {.secao}` | seção da página inicial, com linha divisória |
| `::: {.secao .secao-dupla}` | seção em duas colunas |
| `::: {.bloco-colab}` | caixa colorida de "Estudantes e colaboração" (lista numerada vira passos) |
| `::: {.curso-lista}` com `::: {.curso}` | cartões de disciplinas |
| `[Texto]{.sobretitulo}` | rótulo pequeno em maiúsculas acima de um título |
| `[Texto](url){.botao}` / `{.botao .botao-sec}` | botão principal / secundário |

Blocos podem ser aninhados; cada `:::` fecha o último aberto.

---

## Página inicial

`pt/index.Rmd` / `en/index.Rmd`. Ordem dos blocos:

1. **Apresentação** (`.hero-texto`): rótulo da instituição, título e dois
   parágrafos. Edite o texto livremente.
2. **Em resumo** (`.hero-lado`): lista curta. Os números com `` `r n_...()` ``
   se atualizam sozinhos.
   Logo abaixo, `faixa_foto()` mostra uma foto larga **se** houver `foto:` no
   cabeçalho do arquivo (veja os comentários no topo do `index.Rmd`).
3. **Pesquisa em destaque**: `destaques()`. Para escolher os projetos,
   use `destaque: true` no projeto, na ficha do responsável (até 4 aparecem).
4. **Atualizações**: `ultimas_postagens(3)` mostra os últimos posts.
5. **Estudantes e colaboração** (`.bloco-colab`): a lista numerada vira os
   passos. O botão "Faça parte" do topo abre esta caixa (`<details id="colaboracao">`).
6. **Galeria**: `galeria(...)` mostra até 6 fotos de `data/galeria.yml`.
   Com a lista vazia, a seção inteira (inclusive o título) não aparece.

## Pesquisa

`pt/pesquisa.Rmd` / `en/research.Rmd`: texto introdutório (opcional)
seguido de `linhas()`. As linhas, com imagem, publicações representativas
e texto de orientação, ficam em
[`data/linhas.yml`](../data/README.md#linhas-de-pesquisa); os projetos, nas
fichas pessoais ([`data/pessoas/`](../data/pessoas/README.md#projetos-de-pesquisa)).

## Ensino

`pt/ensino.Rmd` / `en/teaching.Rmd`: texto livre. Cada disciplina é um
cartão:

```markdown
::: {.curso}
[Pós-graduação]{.sobretitulo}

### Nome da disciplina (CÓDIGO)

Descrição em uma ou duas frases. [Materiais](https://...)
:::
```

Cole novos cartões dentro do bloco `::: {.curso-lista}`.

## Pessoas

`pt/pessoas.Rmd` / `en/people.Rmd`: só o texto de introdução e a chamada
`pessoas()`. As pessoas são editadas em [`data/pessoas/`](../data/pessoas/README.md).

## Recursos

`pt/recursos.Rmd` / `en/resources.Rmd`: introdução e `recursos()`. Os itens
são editados em [`data/recursos.yml`](../data/README.md#recursos).

---

## Criar uma página nova

Exemplo: uma página "Eventos".

1. Crie `content/pt/eventos.Rmd` com `key: events` e `title: "Eventos"`.
2. Crie `content/en/events.Rmd` com `key: events` e `title: "Events"`.
3. Para pô-la no menu, acrescente `events` em `menu:` no `_config.yml`.
