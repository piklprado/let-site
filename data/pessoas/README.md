# `data/pessoas/` — fichas da equipe

Cada pessoa tem **um arquivo** aqui. O nome do arquivo vira o endereço da
página dela:

```
data/pessoas/ana-souza.yml  →  /pt/pessoas/ana-souza/  e  /en/people/ana-souza/
```

Use letras minúsculas, sem acentos, com hífens. Arquivos que começam com `_`
(como `_modelo.yml`) são ignorados.

## Entrar no laboratório

**Pelo GitHub:** abra [`_modelo.yml`](_modelo.yml), copie o conteúdo, clique
em **Add file → Create new file** nesta pasta, dê o nome `seu-nome.yml`,
cole e preencha. Termine com **Commit changes… → Propose changes → Create
pull request**. A coordenação revisa e aprova antes de a página ir para o ar.

**Pelo R:**

```r
source("R/build_site.R")
nova_pessoa("Maria José Silva", categoria = c("graduacao", "mestrado"))
# cria data/pessoas/maria-jose-silva.yml a partir do modelo
```

## Campos

Todas as fichas já trazem **todos os campos**, com um comentário explicando
cada um. Basta preencher o que quiser: campo vazio (ou projeto sem título)
não aparece no site. Resumo dos campos:

```yaml
nome: "Maria José Silva"
categoria: [graduacao, mestrado]   # atividades no lab, da primeira à última (ver abaixo)
ordem: 1                   # opcional: ordem dentro do grupo (menor vem antes)
inicio: 2026               # ano de entrada
fim:                       # ano de saída (ver abaixo)
foto: maria-jose-silva.jpg # opcional: arquivo em assets/img/pessoas/
email: maria@usp.br        # opcional
links:                     # opcionais
  lattes: "http://lattes.cnpq.br/..."
  orcid: "https://orcid.org/..."
  scholar: "https://scholar.google.com/..."
  github: "https://github.com/..."
  site: "https://..."
  cv: "https://.../cv.pdf"

pt:
  vinculo_atual: "Mestranda em Ecologia (USP)"   # curso, cargo ou ocupação atual
  pesquisa_atual: |        # opcional: texto livre antes dos projetos
    Aceita **markdown**.
  bio: |
    Trajetória (opcional).
  interesses: [Ecologia de comunidades, Modelos estatísticos]
  formacao:
    - "Bacharelado em Ciências Biológicas, USP (2024)"
  destino:                 # só para ex-integrantes: instituição ou empresa atual

en:
  vinculo_atual: "MSc student in Ecology (USP)"
  pesquisa_atual: |
    ...
  interesses: [Community ecology, Statistical models]
  formacao:
    - "BSc in Biological Sciences, USP (2024)"

publicacoes:               # selecionadas; iguais nos dois idiomas
  - "Silva, M. J. (2025). Título. *Revista*, 1, 1–10."
```

- Se um campo em `en:` ficar vazio, o site mostra o texto em português.
- Os projetos da pessoa ficam no campo `projetos:` (ver abaixo).

## Projetos de pesquisa

Cada pessoa cadastra **os projetos de que é responsável** na própria ficha.
O mesmo texto aparece em três lugares:

| Onde | O que mostra |
|---|---|
| Cartão na página Pessoas (equipe atual) | título e resumo (com vários projetos, só os títulos) |
| Perfil da pessoa | título, descrição (ou resumo) e subprojetos |
| Página Pesquisa | o projeto completo, com "Responsável: <pessoa>" |

```yaml
projetos:
  - id: inferencia-modelos         # único no site; vira o endereço pesquisa/#inferencia-modelos
    destaque: true                 # candidato à página inicial (até 4 aparecem)
    area: {pt: "Teoria e métodos", en: "Theory and methods"}   # rótulo do cartão na página inicial
    inicio: 2022                   # opcional
    fim:                           # opcional; preenchido = "Encerrado"
    equipe: [alan-barros]          # opcional: outras pessoas que participam
    parceiros: {pt: "LabTrop (USP)", en: "LabTrop (USP)"}       # opcional
    financiamento: {pt: "FAPESP", en: "FAPESP"}                 # opcional
    links:                         # opcional
      - rotulo: {pt: "Dados", en: "Data"}
        url: "https://..."
    imagem: "img/projetos/inferencia.jpg"   # opcional: foto em assets/img/projetos/ (3:2)
    imagem_credito: "Nome"                  # opcional
    pt:
      titulo: "Inferência baseada em modelos"
      resumo: "Uma ou duas frases: aparecem no cartão da equipe e na página inicial."
      descricao: |                 # opcional: texto longo para o perfil e a página Pesquisa
        ...
    en:
      titulo: "Model-based inference"
      resumo: "..."
```

- A coordenação pode listar quantos projetos quiser.
- Quando a pessoa sai do laboratório, seus projetos passam a "Encerrado"
  automaticamente (o ano de `fim` da pessoa vale para eles).
- O campo livre `pesquisa_atual:` continua existindo: se preenchido, abre a
  seção de pesquisa do perfil, antes dos projetos.
- Quem aparece em `equipe:` de um projeto ganha esse projeto na lista
  "Participa de" do próprio perfil (exceto a coordenação, que não tem essa lista).
- `apoio:` lista, no mesmo formato de `links:`, os auxílios que financiam o
  projeto; aparecem numa linha própria, depois de "Apoio:".
- `publicacoes:` lista os artigos resultantes do projeto, um por item, em
  markdown (revista em *itálico* e link para o DOI), do mais recente ao mais
  antigo. Aparecem numa caixa "Publicações do projeto", que abre ao clique, no
  perfil da pessoa e na página Pesquisa. Um artigo de dois projetos (de duas
  pessoas) é repetido em cada um deles.
- `premios:` marca teses e dissertações premiadas com um selo, ex.:
  `premios: [tese_ppg_ecologia]`. As chaves e os textos ficam em
  `data/i18n.yml` (`premios:`); para um prêmio novo, acrescente uma chave lá.
- `linha:` liga o projeto a uma linha de pesquisa de `data/linhas.yml`
  (ex.: `linha: paisagens`); é com ela que o projeto aparece na página
  Pesquisa. Subprojetos herdam a linha do projeto pai.

### Subprojetos

Para que o projeto de um(a) estudante apareça **dentro** de um projeto da
orientação, basta indicar o `id` do projeto "pai":

```yaml
# data/pessoas/alan-barros.yml
projetos:
  - id: coexistencia-arvores
    dentro_de: inferencia-modelos    # id de um projeto da ficha da coordenação
    inicio: 2023
    pt:
      titulo: "Modelos de coexistência em comunidades arbóreas"
      resumo: "Compara modelos neutros e de nicho com dados de parcelas permanentes."
    en:
      titulo: "Coexistence models in tree communities"
      resumo: "Compares neutral and niche models with permanent-plot data."
```

Resultado:

- na página Pesquisa, o projeto do aluno aparece como cartão em
  **Subprojetos** do projeto pai, dentro da linha de pesquisa do pai, com
  nome, vínculo atual e período;
- no perfil da coordenação, o projeto pai lista os subprojetos e seus
  responsáveis;
- no perfil do aluno, aparece "Subprojeto de <projeto pai>";
- no cartão do aluno na página Pessoas, aparecem o título e o resumo.

Os `id` disponíveis estão na ficha de quem coordena o projeto pai. Se o `id`
em `dentro_de` não existir, o build avisa e mostra o projeto como principal.

### Categorias: atividades no laboratório

O campo `categoria` lista **todas** as atividades que a pessoa desenvolve ou
desenvolveu no laboratório, da primeira até a última:

```yaml
categoria: [graduacao, mestrado, doutorado]
```

| Categoria | Atividade |
|---|---|
| `graduacao` | graduação (iniciação científica) |
| `mestrado` | mestrado |
| `doutorado` | doutorado |
| `pos-doc` | pós-doutorado |
| `pesquisadores` | pesquisa associada |
| `tecnico` | equipe técnica |
| `coordenacao` | coordenação |

- Na aba **Equipe atual**, a pessoa aparece no grupo da categoria **mais
  alta**, na ordem coordenação → pesquisadores → pós-doc → doutorado →
  mestrado → graduação → técnico.
- Na aba **Ex-integrantes** e no perfil, as categorias aparecem da primeira à
  última: "Graduação, Mestrado, Doutorado".
- A ordem e os rótulos ficam em `data/i18n.yml` (`categorias` e `categorias_item`).

### Vínculo atual e destino

- `vinculo_atual`: o curso (estudantes), o cargo (docentes, técnicos) ou, para
  ex-integrantes, a ocupação atual ("Professora", "Analista ambiental").
- `destino`: só para ex-integrantes, a **instituição ou empresa** onde estão
  agora ("UNIFESP", "reGreen").

Na lista de ex-integrantes os dois aparecem juntos: *Atualmente: Professora, UNIFESP*.

## Foto

Salve em `assets/img/pessoas/` uma imagem **quadrada** (~600×600 px, `.jpg`)
e indique o nome em `foto:`. Sem foto, o site mostra as iniciais sobre a cor
do tema.

## Saída do laboratório

Para mover alguém para a aba **Ex-integrantes**, basta preencher:

```yaml
fim: 2027
pt:
  vinculo_atual: "Professora"
  destino: "Universidade X"
en:
  vinculo_atual: "Professor"
  destino: "University X"
```

Se o ano de saída for desconhecido, use `status: ex` no lugar de `fim`.
O curso feito no laboratório fica registrado em `categoria` e, se quiser, em
`formacao` ("Doutorado em Ecologia, USP (2023)").
A lista de ex-integrantes é ordenada pelo ano de saída, do mais recente
para o mais antigo.
