# flatbed v3 — notas

## Novidades

### 1. Editor persistente (JSON)
- Novo botão no editor: **Guardar no servidor (persistente)**. Requer a posição recolhida e a baixada guardadas.
- Grava em `data/models.json` (bone, posições, offsets, tamanho e winch). Sobrepõe o `Shared.Models` do mesmo modelo.
- É carregado no arranque do servidor e aplicado em direto a todos os clientes, sem restart. Modelos novos ganham ox_target na hora.
- Permissão: a mesma ACE do editor (`flatbed.editor`). O servidor valida tipos, intervalos e nomes antes de gravar.
- Config: `Shared.EditorPersist` (true/false) e `Shared.EditorFile`.
- Para voltar ao config original, apaga a entrada do modelo em `data/models.json` e faz `ensure flatbed`.

### 2. Progress bar e sons
Tudo em `Shared.Feedback`:
- `progress.enabled`, `type` (`bar`/`circle`), `position`, `canCancel`, `bed` (barra ao subir/descer a rampa, duração calculada pela animação real) e `durations` (`attach`, `detach`, `hook`, `winchAttach`, em ms; 0 = sem espera).
- `sounds.enabled`, `distance`, `beepInterval` e um som por ação (`bedStart`, `bedBeep`, `bedEnd`, `attach`, `detach`, `winchHook`, `winchAttach`, `winchRelease`). Cada um é `{ name, set }`; põe `false` para desligar um som.
- Os sons são tocados por cada cliente próximo, via state bags, sem eventos novos.

### 3. Modo rampa fixa (reboques sem rampa móvel)
Para reboques sem braço animado, a rampa é um prop colocado por script (ideia do `ts_flatbed`).

**Editor** (`/flatbededitor`): ao criar o veículo escolhe-se o **tipo**: *Caixa móvel* (como antes) ou *Fixa (prop de rampa)*, mais o modelo do prop (por defeito `Shared.Ramp.model`). No tipo fixo o menu tem:
1. **Modelo do prop da rampa**: valida o modelo e recria o prop.
2. **Criar / mover rampa**: cria o prop preso ao veículo; `←/→` muda de eixo (X, Y, Z, inclinação, rolamento, rotação), `↑/↓` ajusta, `SHIFT` rápido, `ALT` fino, `ENTER` guarda, `BACKSPACE` cancela. Os valores guardados são exactamente os do attach usado em jogo.
3. **Modelo do veículo de teste** (por defeito `sultan`).
4. **Posicionar veículo**: a rampa fica sólida e o veículo de teste nasce atrás do reboque; conduz até à posição final e `ENTER` guarda os offsets.
5. **Bone**: opcional. Vazio = raiz do veículo (o que o `ts_flatbed` faz). Mudar o bone depois de posicionar obriga a repetir os offsets.
6. **Guardar no servidor** e **Imprimir config** (exige rampa e veículo posicionados).

**Em jogo** (modelos com `type = "fixed"`): ox_target com *Colocar/Recolher a rampa*, *Prender* e *Soltar* veículo (soltar só com a rampa colocada). Colocar a rampa congela o reboque; recolher descongela. O estado vai em `flatbed:ramp` (state bag) e cada cliente cria o seu prop local, preso uma vez e fixo no mundo (`client/ramp.lua`), até `Shared.Ramp.renderDistance`.

Formato de um modelo fixo em `shared.lua` ou `data/models.json`:
```lua
[`nome_do_modelo`] = {
	type = "fixed",
	bone = "chassis", -- opcional; sem bone = raiz do veículo
	rampModel = "imp_prop_flatbed_ramp",
	ramp = { x = 0.0, y = -4.0, z = 0.0, pitch = 0.0, roll = 0.0, yaw = 180.0 },
	size = { width = 1.5, length = 3.5, height = 2.0 },
	offsets = { x = 0.0, y = -1.0, z = 0.9 }
}
```
- `size` é a zona onde o veículo conta como "em cima do reboque", centrada nos `offsets`. Não é editada no editor; ajusta à mão no JSON se o reboque for longo.
- O prop da rampa não vem no zip; tem de existir no teu servidor (stream). O servidor valida o nome mas não consegue confirmar que o modelo existe.
- O guincho é suportado em modelos móveis e fixos; nos fixos pode usar um bone ou a raiz do veículo.
- Sons: *Colocar/Recolher* usa o som `bedEnd`. Duração da barra em `Shared.Feedback.progress.durations.ramp`.

## Alterações técnicas
- `fxmanifest.lua`: `client_scripts` agora lista os ficheiros por ordem. Novos ficheiros: `client/ramp.lua`, `client/feedback.lua` e `client/sync.lua` (ficheiros novos têm de ser adicionados à lista).
- Os alvos do ox_target ficam em `BedTargets` (`client/function.lua`) e `Winch.targetOptions` (`client/winch.lua`).
- Novos: evento `flatbed:server:setRamp`, evento `flatbed:server:saveModel`, evento `flatbed:client:syncModel`, callback `flatbed:getModels`.
- Novas chaves de locale (en/pt/fr): `editor_save_*`, `editor_persist_disabled`, `progress_*`.
- Sem SQL e sem dependências novas.

## Testar em jogo
1. `/flatbededitor`, ajustar um modelo, **Guardar no servidor**. Confirmar que `data/models.json` foi escrito.
2. `ensure flatbed` e ver se o modelo mantém os valores. Com outro jogador ligado, ver se vê a alteração sem restart.
3. Baixar/subir a rampa: barra + beeps. Prender/soltar veículo: barra e som. Guincho: barra ao pegar no gancho e ao prender.
4. Trocar `progress.type` para `circle` e desligar `sounds.enabled` para validar os switches.
5. Se algum som não se ouvir, trocar `name`/`set` em `Shared.Feedback.sounds` (não foi possível testar o áudio no jogo).
6. Tipo fixo: criar um modelo fixo, mover a rampa, posicionar o veículo, guardar. Em jogo, colocar a rampa, subir o veículo, prender, recolher a rampa, colocar de novo e soltar.
7. Com outro jogador por perto, confirmar que vê a rampa aparecer e desaparecer, e que a rampa some ao afastar-se mais de `renderDistance`.

---

## v3.1 — sequência de portas/extras, permissão do editor e correções

### 1. Sequência de portas, extras e rampa (modelos móveis e fixos)
Cada modelo pode ter `mode` e `sequence` (no `shared.lua` ou em `data/models.json`):
```lua
[`nome_do_modelo`] = {
	mode = "menu", -- "auto" (por defeito) ou "menu"
	sequence = {
		{ type = "door",  index = 5, time = 1200 },
		{ type = "extra", index = 2, show = true, time = 300 },
		{ type = "ramp" },
		{ type = "door",  index = 4, time = 800 },
	},
	closedCoords = ..., openedCoords = ..., size = ..., offsets = ...
}
```
- **Baixar** corre a lista de cima para baixo; **subir** corre ao contrário, revertendo cada passo (o `show` do extra inverte). A rampa é um passo: o que está antes dela corre antes de mexer, o que está depois corre depois. Se faltar, a rampa corre no fim.
- Cada porta/extra só executa se ainda não estiver no estado final, e só espera (`time`) se executou.
- `mode = "auto"`: os targets *Baixar/Subir a rampa* correm a sequência completa (a barra de progresso inclui o tempo dos passos).
- `mode = "menu"`: aparece o target **Controlos do flatbed**, que abre o submenu nativo do ox_target com *Executar sequência completa (baixar/subir)*, *Baixar/Subir a rampa* (só a rampa) e cada porta/extra individualmente (*Abrir/Fechar*, *Mostrar/Esconder*, só a opção que faz sentido pelo estado).
- Cada porta/extra aparece uma vez por lista (o editor e o servidor impedem repetidos). Máx. 12 passos, `time` 0–10000 ms.
- Portas 0–7 e extras 0–20. O servidor só guarda o estado (`flatbed:parts`); quem aplica as natives é o cliente que controla o veículo.
- Modelos `fixed` suportam portas/extras e guincho. A sequência não move o prop da rampa: colocar/recolher continua a ser uma ação independente.

**Editor** (movel): opções novas **Modo (automático / menu no target)** e **Sequência (portas, extras, rampa)**:
adicionar porta (só as válidas do modelo) ou extra (só os que existem), subir/descer, editar, testar passo, remover, e *Testar sequência completa*. *Testar animação* corre a sequência. *Posicionar veículo* abre todos os passos antes de nascer o veículo de teste. *Imprimir* e *Guardar no servidor* incluem `mode` e `sequence`.

### 2. Permissão do editor
O comando passou a ser registado com `lib.addCommand(Shared.EditorCommand, { restricted = 'group.admin' })` (`server/editor.lua`).
- **Guardar no servidor** agora usa a mesma permissão do comando (ACE `command.flatbededitor`) em vez de `flatbed.editor`. `Shared.EditorAce` foi removido.
- Dar acesso: `add_principal identifier.license:XXXX group.admin` no `server.cfg`. O `lib.addCommand` precisa de poder correr `add_ace`; se a consola avisar, adiciona `add_ace resource.ox_lib command.add_ace allow`.

### 3. "Guardar no servidor" não gravava
Causa provável (reproduzida com um teste): o comando já não verificava permissão, mas `flatbed:server:saveModel` exigia a ACE `flatbed.editor`. Um admin que só tivesse a ACE do comando (ex.: `add_ace group.admin command allow`) abria o editor e o servidor ignorava o save **em silêncio** (sem erro nem escrita). Agora:
- a permissão é a do comando;
- sem permissão, dados inválidos ou falha de escrita há notificação ao jogador **e** linha na consola do servidor (`saved 'modelo' to data/models.json` quando grava);
- `mode`/`sequence` são validados (tipos, intervalos, sem repetidos) antes de gravar.

### 4. Modelo fixo sem guincho
O menu do editor de modelos `fixed` não mostra o ponto do guincho; agora também `WinchPointMode`, o marcador, `Winch:GetAnchor` e o servidor (`Sanitize`) ignoram `winch` em modelos fixos.

### Alterações técnicas
- Novo `client/menu.lua` (a registar em `fxmanifest.lua` depois de `function.lua`); `MenuTargets.Register(hash)` é chamado no arranque e no `sync.lua`, e remove/recria as opções quando o modo ou os passos mudam por sync.
- Eventos novos: `flatbed:server:runSequence`, `flatbed:server:setPart`. State bag novo: `flatbed:parts`.
- Locales (en/pt/fr): `menu_*`, `editor_mode_*`, `editor_sequence_*`, `editor_step_*`, `editor_add_*`, `door_0`…`door_7`, etc.

### Por testar em jogo
1. Natives usadas de memória: `GetIsDoorValid`, `SetVehicleDoorShut`, `DoesExtraExist`, `IsVehicleExtraTurnedOn`, `SetVehicleExtra` (o `SetVehicleDoorOpen` foi confirmado na documentação).
2. Mudar extras pode recriar o visual ou causar pequenos saltos em alguns veículos.
3. O tempo de cada passo é fixo (`time`); o servidor não lê o ângulo da porta.
4. Se o servidor reiniciar a meio de uma sequência, o estado fica parcial (não há recuperação).
5. Dois jogadores a interagir: o cooldown (`Shared.ActionCooldown`) é global por jogador, não por evento.


## v3.2 — suporte unificado a plataformas móveis e fixas

- O editor fixo permite definir o ponto do guincho, adicionar portas/extras à sequência e guardar esses dados.
- O guincho fixo usa o bone configurado ou, sem bone, as coordenadas locais da raiz do veículo.
- Os controlos de portas/extras aparecem no submenu do ox_target para modelos fixos e móveis em modo `menu`. Nos modelos fixos, a sequência não anima a rampa; colocar/recolher o prop continua independente.
- Prender/soltar veículos em plataformas fixas exige que a rampa esteja colocada.
- A gravação JSON confirma a escrita relendo o ficheiro, usa codificação alternativa se a opção de indentação não for suportada e apresenta erros no cliente e na consola.
- A permissão de gravação aceita a mesma ACE usada pelo comando, além das ACEs `group.admin` e `flatbed.editor`, para evitar bloqueios por diferenças de configuração.
