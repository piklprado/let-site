# `assets/` — aparência

```
assets/
├── css/style.css       cores, fontes e layout
├── js/site.js          menu no celular, abas da página Pessoas, lembrar idioma
└── img/
    ├── logo-simbolo.png   grafo do logo (cabeçalho)
    ├── logo-completo.png  logo completo (rodapé)
    ├── favicon.png        ícone da aba do navegador
    └── pessoas/           fotos da equipe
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

- **Logo:** os PNGs foram gerados a partir de `originais/logoLET.xcf`, com os
  quatro nós recoloridos nos tons da paleta por `originais/recolorir_logo.py`.
  Para trocar o logo, substitua os arquivos mantendo os nomes (fundo
  transparente; `logo-simbolo.png` com ~120 px de altura).
- **Fotos da equipe:** `img/pessoas/nome-sobrenome.jpg`, quadradas, ~600 px.
- **Imagens em páginas:** salve em `img/` e use no texto
  `![descrição](`r asset("img/arquivo.jpg")`)`.
- **Imagens em posts:** salve na própria pasta do post e use `![descrição](arquivo.jpg)`.

## Estrutura HTML

Cabeçalho, menu, faixa e rodapé ficam em `../layouts/base.html`. Os
`{{campos}}` entre chaves duplas são preenchidos pelo build (título, menu,
conteúdo etc.). Mexa com cuidado.
