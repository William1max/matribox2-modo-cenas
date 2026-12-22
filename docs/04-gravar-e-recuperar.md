# 4. Como gravar e como recuperar

> Reforçando: pode apagar/alterar presets. Faça backup antes (o app exporta **um preset por vez**,
> botão de exportar ao lado de "Preset", arquivo `.prst`).

## Gravar
1. Abra o app **Matribox II** (testado com a V1.3.1), com a pedaleira conectada.
2. Menu (☰) → **Firmware Update** → ícone de pasta → escolha o `.bin`.
   - Dica: se o seletor recusar caminhos longos, copie o arquivo para uma pasta curta (ex.: Downloads).
3. Clique em **Update**. O app avisa que presets podem ser perdidos; **Continue**.
4. Espere a barra terminar. A pedaleira reinicia, reconecta e o app recarrega os presets.
5. Se o app voltar à tela "Connected" com o botão Update e **não** recarregar os presets, desligue e
   religue a pedaleira (energia e USB).

## Se a pedaleira travar
1. Feche o app (Gerenciador de Tarefas, se precisar).
2. Desligue energia e USB, espere ~10 s e religue **sem pisar nos footswitches**.
3. Se ela não voltar ao normal, use o **Force Update** (modo de atualização forçada):
   - Desconecte a energia mantendo o USB; segure **footswitch 2 + 3** junto com o **knob PARA** e
     conecte a energia; abra o app e use *Firmware Update*.
   - Grave o firmware original (da Sonicake ou o da comunidade).
4. Nesse modo o PC enxerga um único dispositivo USB ("V1.0.0") em vez de três.

## Voltar ao normal
Grave de novo o firmware original pelo mesmo caminho. Os presets que o firmware modificado tenha
alterado **não** voltam sozinhos.
