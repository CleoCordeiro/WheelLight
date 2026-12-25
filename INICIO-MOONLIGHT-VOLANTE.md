# Moonlight próprio com volante G923: arquivo de início

Escrito em 25/12/2026. Descreve o projeto e o plano. Não traz endereços nem dados pessoais.

> **Regra: os dados sensíveis ficam somente no PC e não são levados para o repositório.**
> Isso vale para endereços da rede, acessos, senhas, chaves, caminhos de pastas e dados pessoais, em código, documentos, registros de teste e commits.
> Eles ficam no `DADOS-DO-PC.md`, fora do repositório. Colocar esse nome no `.gitignore` e conferir as mudanças antes de cada commit.

## 1. Objetivo

Jogar **City Car Driving** (Steam, 493490), que roda no PC, na TV LG da sala, com o **Logitech G923 ligado na USB da TV**, com força no volante. Enquanto isso, o PC continua livre para trabalhar: imagem, som, mouse e teclado separados do jogo.

```text
G923 (USB da TV) → Moonlight nosso (TV) → rede → Sunshine nosso (PC) → volante virtual → jogo
G923 (motor)     ← Moonlight nosso (TV) ← rede ← Sunshine nosso (PC) ← força do jogo
```

### Decisões

- Fazer versões nossas do Moonlight (TV) e do Sunshine (PC), com o volante tratado por dentro, como já acontece com o controle de Xbox.
- Uso pessoal. Não é preciso acompanhar as atualizações dos projetos originais.
- Talvez criar, mais adiante, um **driver virtual próprio**, para o jogo rodar em segundo plano.

## 2. Segurança do motor

- O motor do volante pode machucar. **Só ligar com o dono do volante ao lado dele e com o OK dado naquela hora.**
- Ligam o motor: `-armar` na TV e `-motor N` (N maior que 0) no PC.
- O padrão é sempre motor desligado (simulação). O primeiro teste usa teto de 10%.
- A proteção fica **na TV**: teto de força, efeitos curtos renovados o tempo todo e força solta em silêncio, queda da rede, erro ou fechamento do app.

## 3. Equipamentos

- TV LG com webOS 4.5, kernel 4.4.84, ARM 32 bits (armv7l).
- PC com Windows 11, Sunshine e vJoy 2.2.2 (dispositivo 1).
- Logitech G923 de Xbox/PC, USB `046d:c26e`.

Endereços, acessos e pastas ficam em um arquivo local, fora do repositório.

### Volante visto pela TV

- Aparece em dois `hidraw`. Na última leitura: `hidraw1` (interface 0) e `hidraw2` (interface 1); `hidraw0` era o controle remoto. **Os números mudam:** procurar por `046d:c26e` em `/sys/class/hidraw/*/device/uevent`.
- Força: HID++, recurso `0x8123`, índice 11, 64 espaços de efeito, giro de 900°. Descobrir o índice em tempo de execução, não fixar.
- Resposta medida: 2,0 ms em média, 2,29 ms no pior caso.
- Leitura por `/dev/input/event*`: eixo 0 = volante; 1, 2 e 5 = pedais, invertidos (`255 - valor`); 16 e 17 = direcional.

| Botão | Função | Botão | Função |
|---|---|---|---|
| 1 a 4 | A, B, X, Y | 12 | ré |
| 5 / 6 | borboleta direita / esquerda | 13 a 16 | marchas 1 a 4 |
| 7 / 8 | Menu / View | 20 / 21 | 5ª / 6ª |
| 9 / 10 | RSB / LSB | 22 / 23 | mais / menos |
| 11 | Xbox | 26 | Enter |

O direcional vai como POV.

## 4. O que já existe

Pasta local `volante-g923` (Go, 1.426 linhas, ainda fora do repositório). É uma ponte por fora do Moonlight e a base para portar para C/C++.

| Arquivo | O que faz |
|---|---|
| `tv/hidpp.go` | Conversa com o motor por HID++ |
| `tv/main.go` | Programa da TV: aplica a força, com teto e proteções |
| `efeitos/efeitos.go` | Lê os pacotes de força do vJoy e junta em uma força e até 4 condições (mola, amortecimento, inércia, atrito) |
| `linha/linha.go` | Formato da mensagem de força do PC para a TV |
| `pc/main.go` | Liga o volante ao vJoy e devolve a força |
| `teste/efeitos_sdl.py` | Manda efeitos ao vJoy sem abrir o jogo |

- Na TV (`g923-forca`): `-limite` (padrão 10%), `-puxao`, `-consulta` (só lê) e `-armar` (**liga o motor**). Efeitos de 300 ms, renovados a cada 100 ms.
- No PC (`ponte.exe`): `-gravar ARQUIVO`, `-tempo`, `-inverter` e `-motor N` (0 = simula; maior que 0 **liga o motor**).
- Compilar para a TV: `GOOS=linux GOARCH=arm GOARM=7`.
- A leitura do volante usa `/tmp/g923-sinais`, compilado de `sinais.go`, que está em outra pasta local.

### Testado

- Testes automáticos de `linha`, `efeitos` e `tv`.
- Caminho completo **com motor desligado**: efeitos → vJoy → ponte → simulação na TV, com 68 pacotes de força lidos.
- Falta de sinal solta os pedais; os programas se religam; fechar a ponte encerra os da TV.

### Ainda não testado

- Motor de verdade e lado certo da força.
- Se o City Car Driving manda força para o vJoy.
- Se o jogo aceita o volante em segundo plano.
- Se o app Moonlight consegue mesmo abrir, ler e escrever no `hidraw`.
- Se o SDL do Moonlight tenta pegar o G923 como controle comum.
- Compilação do Moonlight e do Sunshine.

## 5. Códigos de partida

| Projeto | Endereço | Commit estudado |
|---|---|---|
| Moonlight para TV | https://github.com/mariotaku/moonlight-tv | `41753dba3d804f1d25707c6583640681be004cba` |
| Sunshine | https://github.com/LizardByte/Sunshine | `1e72aee6bc1e0fe601ee4ae7495c9d1cd1c0a06b` |
| Protocolo comum | https://github.com/moonlight-stream/moonlight-common-c | `b9260364ceec3cdf41cd617aab11a7a0bdbdbc6c` |

- A versão instalada na TV é a `v1.6.36` (`89221f66b79e06178a6465503cc5a306d2794786`). Existe a `v1.6.37` (`0b76df2bd4efb765d4e1cfdc1860d28e9c2463e3`).
- Clonar de novo com submódulos: as cópias usadas no estudo são temporárias. **As linhas citadas abaixo valem para os commits da tabela.**
- O `moonlight-tv` fixa a sua própria versão do `moonlight-common-c` em `core/moonlight-common-c`: `e41355ea01670fd4c830b384009d31dd0339a705`, **diferente da tabela**. Conferir ali as linhas do protocolo. TV e PC precisam da mesma definição das mensagens novas.
- O `moonlight-tv` é GPL v3. Se um dia o programa for distribuído, vale conferir as obrigações das licenças.
- Sugestão: guardar os códigos no repositório com o commit de origem anotado, já que não vamos seguir as atualizações.

## 6. Desenho proposto

É uma proposta tirada da leitura dos códigos; nada disso foi compilado.

### TV: ler o volante e aplicar a força

- Criar `src/app/stream/input/session_wheel.c/.h`. O melhor modelo é `session_evmouse.c`: thread própria que lê o aparelho direto e só envia quando `session_accepting_input` permite.
- Ligar em `session_input.c/.h`, nos mesmos pontos do `evmouse` (linhas 47 a 114): iniciar, parar, interromper, ativar e desativar.
- Criar uma opção como `FEATURE_INPUT_WHEEL` no `CMakeLists.txt`, igual a `FEATURE_INPUT_EVMOUSE` (linhas 82 e 288).
- Receber a força em `src/app/stream/connection/session_connnection.c` (nome escrito assim mesmo), em `connection_callbacks` (linha 74), ao lado de `rumble`.
- Conferir `src/app/input/input_gamepad.c`, `app_input_init_gamepad`: só abre o que o SDL reconhece como controle. Se pegar o G923, ignorar `046d:c26e` ali.

**Permissões:** o app roda como usuário 5097, grupo 5000. Dentro da área dele há `hidraw0` a `hidraw31` com leitura e escrita para o grupo 5000. Então **deve** funcionar sem root, mas falta provar. `/dev/input` entra só para leitura.

### Protocolo

- TV → PC: `src/Input.h` usa os códigos `0x55000001` a `0x55000007`. Criar um código novo para o volante, longe desses. Enviar por uma função nova no estilo `LiSend...`, em `src/Limelight.h`.
- PC → TV: `src/ControlStream.c` usa `0x5500` a `0x5503`, e o Sunshine usa também `0x5504`. Criar um tipo novo para a força, tratado nos três trechos: linhas 786 a 903 (dois trechos) e 922 a 948.
- Estado do volante: posição em 16 bits, três pedais, botões (pelo menos 26), direcional e contador. Mandar o estado completo, para uma perda se corrigir sozinha.
- Força: valor constante, até 4 condições e contador, como em `linha/linha.go`.
- Combinar a versão na conexão, para um Moonlight ou Sunshine comum não receber mensagem desconhecida.

### PC: entregar ao jogo e devolver a força

- `src/input.cpp`: função `passthrough` do volante (exemplos nas linhas 1466 a 1716), validação do tamanho (perto da 1874), junção de pacotes (1989 e 2163) e distribuição (2281).
- `src/stream.cpp`: tipos de mensagem (linhas 39 a 73) e envio de retorno (1059 a 1141).
- `src/platform/windows/input.cpp`: ligar ao vJoy e receber a força com `FfbRegisterGenCB`, no mesmo processo que assume o dispositivo 1.
- Se a conexão cair: pedais soltos, botões soltos e força zero.

### Volante virtual: vJoy primeiro, driver próprio depois

- O vJoy já funciona aqui e aceita força. Começar por ele separa os problemas.
- O Sunshine atual usa a `libvirtualhid` e tem o ViGEm como reserva. O ViGEm só imita controles de Xbox 360 e DualShock 4.
- Pela documentação, a `libvirtualhid` não cita volante. O perfil genérico aceita força constante e senoidal, mas como vibração, e ignora os outros efeitos. No Windows, exige licença paga.
- A biblioteca é MIT, mas o driver usa a "LizardByte Source-Available License 1.0". Ler o texto antes de pensar em usar esse código.
- Driver próprio no Windows precisa de assinatura. Confirmar as exigências (modo de teste, certificado, Secure Boot) antes de prometer. **Não desligar proteções do Windows sem o OK do dono do PC.**
- Driver próprio **não garante** jogo em segundo plano: isso depende também de como o jogo lê o volante sem foco. Testar primeiro com o vJoy.

## 7. Etapas

| Etapa | Fazer | Pronto quando |
|---|---|---|
| **1. Compilar igual** | Compilar o `moonlight-tv` sem mudanças e instalar ao lado do original | O nosso abre na TV, transmite a tela do PC, e o original continua lá |
| **2. Ler o volante** | Ler o G923 dentro do app, sem escrever nada nele | Volante, pedais e botões aparecem certos no registro do app |
| **3. Mandar ao PC** | Pacote novo, Sunshine nosso e vJoy | O jogo reconhece e dirige; se a conexão cai, os pedais soltam |
| **4a. Força simulada** | Trazer a força do jogo até a TV, com motor desligado | Os efeitos do jogo aparecem no registro, com os limites aplicados |
| **4b. Força real** | Ligar o motor a 10%, **com o dono ao lado do volante** | Lado certo, sem tranco, e solta ao fechar ou perder a rede |
| **5. Uso separado** | Jogo na TV e trabalho no PC ao mesmo tempo | Som, imagem, mouse e teclado não se misturam |
| **6. Driver próprio** | Só se o vJoy não bastar | Decidido com base no que a etapa 5 mostrar |

Dá para adiantar, sem motor: gravar com `ponte.exe -gravar ARQUIVO` se o jogo manda força para o vJoy. **Se não mandar, a etapa 4 muda.**

### Etapa 1 em detalhes

- A compilação do `moonlight-tv` precisa de Linux. Opções:
  1. Instalar um Ubuntu no WSL. É a recomendada: fica no PC e não depende do Docker.
  2. Usar o Docker.
  3. Usar o GitHub Actions. Conferir a cota da conta.
- Kit de compilação: `openlgtv/buildroot-nc4`, versão `webos-a38c582`, arquivo `arm-webos-linux-gnueabi_sdk-buildroot-x86_64.tar.gz`. Depois de extrair, rodar `relocate-sdk.sh`.
- Compilar com `./scripts/webos/easy_build.sh -DCMAKE_BUILD_TYPE=Debug`, com `TOOLCHAIN_FILE` apontando para o `toolchainfile.cmake` do kit. A receita completa está em `.github/actions/build-webos/action.yml`.
- Também é preciso o empacotador `ares-package` (projeto `webosbrew/ares-cli-rs`). O resultado é um `.ipk`.
- Trocar o identificador do app na linha 103 do `CMakeLists.txt` (`WEBOS_APPINFO_ID`), por exemplo para `com.exemplo.moonlight.volante`, para não substituir o original. Procurar outros lugares que dependam do nome.
- Com identificador novo, conferir de novo a área isolada do app e o acesso ao `hidraw`.
- O modo desenvolvedor da LG expira; pode ser preciso renovar.

## 8. O que esperar

- O Moonlight próprio deixa o volante integrado e elimina os programas avulsos. **O atraso da transmissão de vídeo continua.**
- Para jogar sem esse atraso, a alternativa é um computador ligado na TV por HDMI, com o volante nele.
- Uma busca rápida não achou projeto pronto de Moonlight/Sunshine com volante e força. Não prova que não exista.

## 9. Referências

- Força da Logitech no Linux (não cobre o `c26e`): https://github.com/berarma/new-lg4ff
- Adaptador de força Logitech: https://github.com/sonik-br/lgff_wheel_adapter
- Driver HID++ do RS50: https://github.com/mescon/logitech-rs50-linux-driver
- Driver da `libvirtualhid`: https://docs.lizardbyte.dev/projects/libvirtualhid/latest/md_docs_2windows-driver.html
