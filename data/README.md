# `data/` — dados do site

Arquivos YAML com o conteúdo estruturado. Cada item é escrito **uma vez**,
com blocos ou campos `pt` e `en` para o que muda de idioma.

| Arquivo | Conteúdo | Aparece em |
|---|---|---|
| [`pessoas/`](pessoas/README.md) | uma ficha por pessoa | Pessoas, perfis, projetos, posts |
| `projetos.yml` | projetos de pesquisa | Início (destaques), Pesquisa, perfis |
| `publicacoes.yml` | publicações | Pesquisa |
| `recursos.yml` | tutoriais, cursos, códigos, dados | Recursos |
| `i18n.yml` | textos fixos da interface | todas as páginas |

## Dicas de YAML

- A **indentação** importa: use 2 espaços, nunca tab.
- Textos com `:` `#` `[` ou `{` devem ir entre aspas: `"Professor: Ecologia"`.
- Texto de vários parágrafos usa `|` e as linhas seguintes indentadas:
  ```yaml
  descricao: |
    Primeiro parágrafo com **markdown**.

    Segundo parágrafo.
  ```
- Bilíngue curto, em uma linha: `area: {pt: "Interações", en: "Interactions"}`.
- Campo vazio ou ausente simplesmente não aparece no site.

---

## Projetos

`projetos.yml` é uma lista. Cada projeto:

```yaml
- id: aves-mata-atlantica          # identificador único (vira âncora: pesquisa/#aves-mata-atlantica)
  destaque: true                   # aparece na página inicial (máximo 4)
  area: {pt: "Biodiversidade em escalas", en: "Biodiversity across scales"}  # rótulo do cartão
  inicio: 2022                     # opcional
  fim:                             # opcional; preenchido = "Encerrado"
  pessoas: [paulo-inacio-prado, alan-barros]   # nomes dos arquivos em data/pessoas/
  parceiros: {pt: "LEPAC (USP)", en: "LEPAC (USP)"}   # opcional
  financiamento: {pt: "FAPESP", en: "FAPESP"}          # opcional
  links:                           # opcional
    - rotulo: {pt: "Dados", en: "Data"}
      url: "https://..."
  pt:
    titulo: "Aves da Mata Atlântica"
    resumo: "Uma frase para o cartão da página inicial."
    descricao: |                   # opcional: texto longo da página Pesquisa
      ...
  en:
    titulo: "Atlantic Forest birds"
    resumo: "..."
```

- A ordem no arquivo é a ordem no site.
- Quem está em `pessoas:` ganha o projeto listado no próprio perfil.

## Publicações

`publicacoes.yml` é uma lista (enquanto estiver vazia, `[]`, a página mostra
"Lista de publicações em construção"):

```yaml
- ano: 2025
  ref: "Prado, P. I. & Sobrenome, A. Título do artigo. *Revista*, 10, 1–20."
  doi: "10.0000/xxxx"               # opcional → botão DOI
  pdf: "https://..."                # opcional → botão PDF
  link: "https://..."               # opcional → botão Link
  pessoas: [paulo-inacio-prado]     # opcional
```

A referência é igual nos dois idiomas e aceita markdown (`*itálico*`). As
publicações são agrupadas por ano, da mais recente para a mais antiga.

> Publicações *selecionadas* de cada pessoa ficam na ficha dela, em
> `data/pessoas/`, no campo `publicacoes:`.

## Recursos

`recursos.yml` é uma lista de grupos, e cada grupo tem itens:

```yaml
- grupo: {pt: "Linguagem R", en: "R language"}
  itens:
    - tipo: {pt: "Tutorial", en: "Tutorial"}
      titulo: {pt: "Introdução ao R", en: "Introduction to R"}
      descricao: {pt: "...", en: "..."}
      url: "https://..."
```

## Textos da interface

`i18n.yml` guarda rótulos fixos como "Saiba mais", "Equipe atual",
"Ex-integrantes", os nomes das categorias de pessoas e os meses. Para mudar
um rótulo, edite aqui. Exemplo:

```yaml
membros_atuais: {pt: "Equipe atual", en: "Current members"}
```

As categorias de pessoas (`coordenacao`, `doutorado`, `mestrado`...) também
ficam aqui, **na ordem em que aparecem** na página Pessoas. Para criar uma
nova categoria, acrescente uma linha em `categorias:` e use o mesmo nome no
campo `categoria:` das fichas.
