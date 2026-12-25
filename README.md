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

O plano é criar um driver próprio de desktop virtual, para o jogo rodar isolado do trabalho no mesmo PC. O jogo fica com tela, som, mouse, teclado e controles só dele, sem disputar com os do Windows em uso.

Não é desktop remoto. O desenho ainda precisa ser estudado: um driver de tela sozinho não separa mouse, teclado e som.

## Situação

No começo. A primeira etapa é compilar o Moonlight sem mudanças e instalar ao lado do original. O suporte ao volante e o desktop virtual ainda não existem aqui.

## Projetos de base

- [moonlight-tv](https://github.com/mariotaku/moonlight-tv)
- [Sunshine](https://github.com/LizardByte/Sunshine)
- [moonlight-common-c](https://github.com/moonlight-stream/moonlight-common-c)

Projeto de uso pessoal, sem ligação com esses projetos nem com a Logitech.
