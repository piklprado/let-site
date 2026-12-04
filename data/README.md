# `data/` — dados do site

Arquivos YAML com o conteúdo estruturado. Cada item é escrito **uma vez**,
com blocos ou campos `pt` e `en` para o que muda de idioma.

| Arquivo | Conteúdo | Aparece em |
|---|---|---|
| [`pessoas/`](pessoas/README.md) | uma ficha por pessoa | Pessoas, perfis, projetos, posts |
| `projetos.yml` | projetos de pesquisa | Início (destaques), Pesquisa, perfis |
| `publicacoes.yml` | publicações | Pesquisa |
| `recursos.yml` | tutoriais, cursos, códigos, dados | Recursos |
| `galeria.yml` | fotos e legendas da galeria (opcional) | Início (ou onde houver `galeria()`) |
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

**Os projetos de pesquisa ficam nas fichas pessoais**, no campo `projetos:`
de `data/pessoas/<nome>.yml`. A pessoa da ficha é a responsável principal, e
o projeto aparece no cartão dela na página Pessoas, no perfil e na página
Pesquisa. Subprojetos (por exemplo, de estudantes) apontam para o projeto
"pai" com `dentro_de:`. Tudo isso está em [pessoas/README.md](pessoas/README.md#projetos-de-pesquisa).

`projetos.yml` serve só para projetos **sem um responsável único** na equipe
(institucionais, coletivos). Os campos são os mesmos, mais `responsavel:` e
`equipe:` opcionais:

```yaml
- id: rede-colaboracao
  equipe: [paulo-inacio-prado, alan-barros]
  pt: {titulo: "Rede de colaboração", resumo: "..."}
  en: {titulo: "Collaboration network", resumo: "..."}
```

Na página Pesquisa, os projetos aparecem nesta ordem: primeiro os de
`projetos.yml`, depois os das fichas (coordenação, pós-doutorado, doutorado...).
Projetos encerrados vão para uma lista compacta no fim.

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
ficam aqui: `categorias` traz os rótulos dos grupos, **na ordem hierárquica**
usada na página Pessoas, e `categorias_item` o rótulo de cada atividade no
perfil e na lista de ex-integrantes. Para criar uma
nova categoria, acrescente uma linha em `categorias:` e use o mesmo nome no
campo `categoria:` das fichas.
