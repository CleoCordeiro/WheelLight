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

`0003-leitura-do-volante.patch` lê o G923 (`046d:c26e`) direto do `hidraw` durante a transmissão e mostra volante, pedais e botões no registro do app. O aparelho é aberto só para leitura, então nada disso liga o motor. O app também deixa de tratar o G923 como controle comum, para a vibração do jogo não chegar ao motor.

`0004-abrir-no-ultimo-pc.patch` faz o app abrir já transmitindo o último app do último PC. A opção "Abrir direto no último PC" fica nas configurações do computador e vem ligada.

`0005-dois-servidores-no-mesmo-pc.patch` mostra os dois servidores quando o mesmo PC roda dois Sunshines. O PC anuncia os dois na mesma resposta da rede, e o original só aproveitava um deles.

O ícone e a tela de abertura vêm de `icones/`, feitos por `icones/gerar.py`, para não confundir com o original.
