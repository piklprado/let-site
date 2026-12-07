# `data/` — dados do site

Arquivos YAML com o conteúdo estruturado. Cada item é escrito **uma vez**,
com blocos ou campos `pt` e `en` para o que muda de idioma.

| Arquivo | Conteúdo | Aparece em |
|---|---|---|
| [`pessoas/`](pessoas/README.md) | uma ficha por pessoa | Pessoas, perfis, projetos, posts |
| `linhas.yml` | linhas de pesquisa | Pesquisa |
| `projetos.yml` | projetos coletivos, sem responsável único | Início (destaques), Pesquisa, perfis |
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

## Linhas de pesquisa

`linhas.yml` lista as linhas de pesquisa, na ordem em que aparecem na
página Pesquisa. Cada linha vira um quadro com título, texto, imagem
(opcional) e dois botões: **Publicações representativas**, que abre a lista
do campo `publicacoes:`, e **Ver projetos**, que abre a lista dos projetos
ligados à linha. Botões sem conteúdo não aparecem. Linhas não têm datas.

O campo `aceita_estudantes: true` mostra o selo "Aceitando orientações"
(en: "Accepting students"). Se `orientacao:` (em `pt` e `en`) tiver texto,
o selo vira um botão que abre uma caixa com esse texto: use-a para explicar
a linha e o tipo de projeto que você aceita orientar.

```yaml
- id: autonomia
  aceita_estudantes: true
  imagem: "img/linhas/autonomia.jpg"      # foto 3:2 em assets/img/linhas/
  imagem_credito: "Nome de quem fotografou"
  publicacoes:
    - "Autor, A. & Prado, P. I. (2024). Título. *Oikos*, 10, 1–12. [DOI](https://doi.org/...)"
  pt:
    titulo: "Autonomia de sistemas ecológicos"
    resumo: "Uma ou duas frases."
    imagem_legenda: "Legenda da foto"
    orientacao: |
      Que perguntas a linha aborda e que tipo de projeto aceito orientar.

      Pode ter vários parágrafos.
  en:
    titulo: "Autonomy of ecological systems"
    resumo: "One or two sentences."
    imagem_legenda: "Photo caption"
    orientacao: |
      What questions the line addresses and which projects I take on.
```

Um projeto entra numa linha pelo campo `linha:` na ficha de quem é
responsável por ele (`linha: teoria-comunidades`, ou
`linha: [teoria-comunidades, paisagens]` para mais de uma). Subprojetos
aparecem dentro do projeto pai, sem precisar de `linha:`. Projetos
principais sem linha aparecem num quadro "Outros projetos" no fim.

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

Na página Pesquisa, os projetos aparecem dentro das linhas de pesquisa
(veja acima): primeiro os em andamento, depois os encerrados, do mais
recente ao mais antigo.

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
