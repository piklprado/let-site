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
cole, preencha e faça o commit.

**Pelo R:**

```r
source("R/build_site.R")
nova_pessoa("Maria José Silva", categoria = "mestrado")
# cria data/pessoas/maria-jose-silva.yml a partir do modelo
```

## Campos

```yaml
nome: "Maria José Silva"
categoria: mestrado        # coordenacao | pesquisadores | pos-doc | doutorado | mestrado | graduacao | tecnico
ordem: 1                   # opcional: ordem dentro da categoria (menor vem antes)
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
  cargo: "Mestranda em Ecologia"
  pesquisa_atual: |
    O que você pesquisa agora: pergunta, sistema de estudo, abordagem.
    Aceita **markdown**.
  bio: |
    Trajetória (opcional).
  interesses: [Ecologia de comunidades, Modelos estatísticos]
  formacao:
    - "Bacharelado em Ciências Biológicas, USP (2024)"
  destino:                 # só para ex-integrantes

en:
  cargo: "MSc student in Ecology"
  pesquisa_atual: |
    ...
  interesses: [Community ecology, Statistical models]
  formacao:
    - "BSc in Biological Sciences, USP (2024)"

publicacoes:               # selecionadas; iguais nos dois idiomas
  - "Silva, M. J. (2025). Título. *Revista*, 1, 1–10."
```

- Se um campo em `en:` ficar vazio, o site mostra o texto em português.
- Os projetos de que a pessoa participa aparecem no perfil automaticamente
  (vêm de `pessoas:` em `data/projetos.yml`).

## Foto

Salve em `assets/img/pessoas/` uma imagem **quadrada** (~600×600 px, `.jpg`)
e indique o nome em `foto:`. Sem foto, o site mostra as iniciais sobre a cor
do tema.

## Saída do laboratório

Para mover alguém para a aba **Ex-integrantes**, basta preencher:

```yaml
fim: 2027
pt:
  destino: "Professora na Universidade X"
en:
  destino: "Professor at University X"
```

Se o ano de saída for desconhecido, use `status: ex` no lugar de `fim`.
Mantenha o `cargo` como era no laboratório ("Doutorado em Ecologia").
A lista de ex-integrantes é ordenada pelo ano de saída, do mais recente
para o mais antigo.
