# `originais/` — arquivos-fonte do logo

| Arquivo | O que é |
|---|---|
| `logoLET.xcf` | Logo original do LET (GIMP), com 3 camadas: grafo, "let" e subtítulo |
| `logoLET-pastel-completo.png` | Logo completo com os nós recoloridos (fundo transparente) |
| `recolorir_logo.py` | Script que troca as cores dos nós pelos tons pastel da paleta |

Esta pasta não é publicada no site.

## Refazer o logo pastel

Requer ImageMagick e Python com Pillow (`pip install pillow`).

```bash
# 1. extrair as camadas do .xcf
convert originais/logoLET.xcf camada_%d.png

# 2. recolorir os nós do grafo (camada 0)
python3 originais/recolorir_logo.py camada_0.png camada_0_pastel.png

# 3. símbolo para o cabeçalho
convert camada_0_pastel.png -trim +repage -resize x120 assets/img/logo-simbolo.png

# 4. logo completo (posições das camadas conforme o .xcf)
convert -size 630x400 xc:none camada_0_pastel.png -geometry +0+0 -composite \
  camada_1.png -geometry +303+4 -composite camada_2.png -geometry +338+181 -composite \
  -trim +repage -resize 520x assets/img/logo-completo.png

# 5. favicon
convert camada_0_pastel.png -trim +repage -resize 64x64 -gravity center \
  -background none -extent 64x64 assets/img/favicon.png
```

Para mudar os tons, edite o dicionário `alvo` no início de `recolorir_logo.py`
e as variáveis `--no-*` em `assets/css/style.css`.
