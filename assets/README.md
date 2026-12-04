# `assets/` — aparência

```
assets/
├── css/style.css       cores, fontes e layout
├── js/site.js          menu no celular, abas da página Pessoas, lembrar idioma
└── img/
    ├── logo-simbolo.png   grafo do logo (cabeçalho)
    ├── logo-completo.png  logo completo (rodapé)
    ├── favicon.png        ícone da aba do navegador
    ├── pessoas/           fotos da equipe
    ├── projetos/          imagens dos projetos
    ├── home/              foto da faixa da página inicial
    └── galeria/           fotos da galeria
```

Tudo aqui é copiado como está para `_site/assets/`.

## Cores

O site usa fundo creme, texto grafite e **uma** cor pastel de destaque.
Escolha o tema no `_config.yml`:

```yaml
tema: salvia     # nó verde do logo
tema: manteiga   # nó amarelo do logo
```

As quatro cores dos nós do logo aparecem só na faixa fina do topo e do
rodapé. Os valores ficam no início de `css/style.css`:

```css
:root {
  --no-verde: #a9d0a6;  --no-vermelho: #eeb3a6;   /* faixa e logo */
  --no-azul:  #a9bfe0;  --no-amarelo:  #ecd78a;

  --tom:        #d4e4d0;  /* fundos: botões, bloco de colaboração */
  --tom-claro:  #e7f0e4;  /* selos, etiquetas */
  --tom-borda:  #a9cba4;  /* bordas, menu ativo, sublinhados */
  --tom-texto:  #3f6b52;  /* links e números (escuro, para leitura) */
}
.tema-manteiga { --tom: #f2e7bf; ... }
```

Para criar um terceiro tema (por exemplo, com o nó azul), copie o bloco
`.tema-manteiga`, renomeie para `.tema-nevoa`, troque as quatro cores e use
`tema: nevoa` no `_config.yml`. Mantenha `--tom-texto` escuro: ele é usado em
textos e links.

## Fontes

Carregadas do Google Fonts em `layouts/base.html`: Source Serif 4 (títulos),
Source Sans 3 (texto) e Courier Prime (marca "let", como no logo). Para
trocar, edite o `<link>` em `layouts/base.html` e as variáveis `--serif`,
`--sans` e `--mono` em `style.css`.

## Imagens

**Todas as imagens são opcionais.** Cada espaço só aparece se o campo estiver
preenchido *e* o arquivo existir; sem imagem, a página fica exatamente como
sem o campo, sem buraco e sem imagem genérica no lugar. Se um campo apontar
para um arquivo que não existe, o build avisa e omite a imagem.

| Espaço | Onde salvar | Campo | Formato exibido |
|---|---|---|---|
| Foto da pessoa (cartão e perfil) | `img/pessoas/` | `foto:` na ficha (`data/pessoas/`) | quadrado, ~600 px |
| Imagem de projeto (cartão da página inicial e página Pesquisa) | `img/projetos/` | `imagem:` no projeto (ficha da pessoa) | 3:2, ~1200×800 |
| Capa de post (lista do blog e topo do post) | na pasta do post | `capa:` no cabeçalho do `.Rmd` | 3:2, ~1200×800 |
| Faixa larga na página inicial | `img/home/` | `foto:` no cabeçalho de `content/*/index.Rmd` | 21:8 (3:2 no celular), ~1800 px de largura |
| Galeria | `img/galeria/` | lista em `data/galeria.yml` | 3:2, ~1200×800 |

As imagens são **cortadas automaticamente** para o formato do espaço
(preenchem o quadro sem distorcer). Deixe o assunto principal perto do centro.

Campos complementares, todos opcionais:

```yaml
# projeto (na ficha)
imagem: "img/projetos/aves.jpg"
imagem_legenda: {pt: "Tiê-sangue em fragmento", en: "Brazilian tanager in a fragment"}
imagem_credito: "Nome de quem fotografou"
imagem_alt: {pt: "descrição para leitores de tela", en: "..."}

# post (cabeçalho do .Rmd)
capa: "capa.jpg"
capa_legenda: "..."
capa_credito: "..."

# página inicial (cabeçalho do index.Rmd)
foto: "img/home/campo.jpg"
foto_legenda: "..."
foto_credito: "..."
```

O crédito aparece como "Foto: Nome" (ou "Photo: Nome" em inglês).

### Tamanho dos arquivos

Fotos de celular ou câmera têm 3 a 10 MB, pesado demais para a web. Antes de
incluir, reduza para a largura indicada acima e salve como JPEG com qualidade
~80 (cerca de 150 a 400 KB). Por exemplo, com ImageMagick:

```bash
convert original.jpg -resize 1200x -quality 80 -strip assets/img/projetos/aves.jpg
```

ou pelo próprio GIMP: *Imagem → Redimensionar* e *Arquivo → Exportar como* JPEG.

### Imagens dentro do texto

- **Em páginas fixas:** salve em `img/` e use `![descrição](`r asset("img/arquivo.jpg")`)`.
- **Em posts:** salve na pasta do post e use `![descrição](arquivo.jpg)`.
  Atenção: imagens no texto de posts são embutidas no HTML, por isso reduza
  o tamanho antes.

## Logo

Os PNGs do logo foram gerados a partir de `originais/logoLET.xcf`, com os
quatro nós recoloridos nos tons da paleta por `originais/recolorir_logo.py`.
Para trocar, substitua os arquivos mantendo os nomes (fundo transparente;
`logo-simbolo.png` com ~120 px de altura).

## Estrutura HTML

Cabeçalho, menu, faixa e rodapé ficam em `../layouts/base.html`. Os
`{{campos}}` entre chaves duplas são preenchidos pelo build (título, menu,
conteúdo etc.). Mexa com cuidado.
