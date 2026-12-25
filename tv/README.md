# Moonlight para a TV

O código do `moonlight-tv` não fica copiado aqui. O `compilar.sh` baixa o commit exato, aplica o que está em `patches/` e gera o `.ipk`.

```bash
sudo apt-get install -y git curl cmake build-essential gawk
./tv/compilar.sh
```

O pacote sai em `tv/build/dist/`. Precisa de Linux x86_64; o Ubuntu no WSL serve.

| O quê | Versão |
|---|---|
| moonlight-tv | `41753dba3d804f1d25707c6583640681be004cba` (1.6.37) |
| Kit de compilação | buildroot-nc4 `webos-a38c582` |
| Empacotador | ares-package 0.7.3 |
| Lista de controles | SDL_GameControllerDB `3fcd764d7663159540146fc2840e044938581c1e` |

## Mudanças em relação ao original

`0001-identificador-proprio.patch` troca o identificador para `com.wheellight.moonlight` e o nome na TV e dentro do app para "WheelLight". Assim ele instala ao lado do original, sem substituir.

`0002-lista-de-controles.patch` usa uma versão fixa da lista de controles e para a compilação se ela vier vazia.

O ícone e a tela de abertura vêm de `icones/`, feitos por `icones/gerar.py`, para não confundir com o original.
