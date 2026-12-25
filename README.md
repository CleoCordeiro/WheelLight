# WheelLight

Port do Moonlight com suporte ao volante **Logitech G923**, incluindo a força no volante (force feedback), e com um **desktop virtual próprio**, isolado do Windows em uso.

O objetivo é jogar na TV, com o volante ligado na USB da própria TV, um jogo que roda no PC. O volante é tratado por dentro do Moonlight e do Sunshine, como já acontece com o controle de Xbox.

```text
G923 (USB da TV) → Moonlight (TV) → rede → Sunshine (PC) → volante virtual → jogo
G923 (motor)     ← Moonlight (TV) ← rede ← Sunshine (PC) ← força do jogo
```

## O que vai ter

- Moonlight para TV LG (webOS) que lê o volante, os pedais e os botões do G923.
- Sunshine para Windows que entrega o volante ao jogo e devolve a força.
- Proteções na TV: limite de força, e motor solto se a rede cair ou o app fechar.

## Desktop virtual

O jogo roda isolado do trabalho no mesmo PC, com tela, som, mouse, teclado e controles só dele, sem disputar com os do Windows em uso. Não é desktop remoto.

O caminho preferido é reutilizar o que já existe e só criar um driver próprio para o que faltar. Um driver de tela sozinho não separa mouse, teclado e som.

## Situação

No começo. A primeira etapa é compilar o Moonlight sem mudanças e instalar ao lado do original. O suporte ao volante e o desktop virtual ainda não existem aqui.

## Projetos de base

- [moonlight-tv](https://github.com/mariotaku/moonlight-tv)
- [Sunshine](https://github.com/LizardByte/Sunshine)
- [moonlight-common-c](https://github.com/moonlight-stream/moonlight-common-c)

## Caminho escolhido

O volante parte do MoonlightWeb: o driver virtual dele e a parte que recria o G923 no Windows entram no nosso Sunshine, no lugar do vJoy. A TV continua com o Moonlight, porque o MoonlightWeb só lê o volante pelo Chrome ou Edge de um computador. A proteção do motor continua na TV.

## Para reutilizar ou estudar

Nada disto foi testado aqui ainda.

| Projeto | O que interessa | Licença |
|---|---|---|
| [MoonlightWeb](https://github.com/stdll00/moonlight-web) | Leva o G923 ao jogo no Windows com força, por um driver virtual próprio. O cliente é o navegador do computador, não a TV LG | GPL v3 |
| [MultiSeat](https://github.com/vibesoftwarecoder/MultiSeat) | Uma sessão do Windows por pessoa, com som e transmissão separados. Há um [problema aberto](https://github.com/vibesoftwarecoder/MultiSeat/issues/15) com a tela virtual por sessão | MIT |
| [Apollo](https://github.com/ClassicOldSong/Apollo) | Variação do Sunshine com tela virtual (SudoVDA) | GPL v3 |
| [Virtual Display Driver](https://github.com/VirtualDrivers/Virtual-Display-Driver) | Tela virtual assinada, configurada pelo VDD Control | MIT |

Projeto de uso pessoal, sem ligação com esses projetos nem com a Logitech.
