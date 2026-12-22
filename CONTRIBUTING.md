# Como contribuir

Qualquer ajuda é bem-vinda: testes em hardware, achados de engenharia reversa, código e documentação.
Abra uma *issue* para conversar antes de mexer em algo grande.

## Regras de ouro
1. **Nunca grave na pedaleira um arquivo que você não simulou** com `tools/simular.py`.
2. Toda mudança que mexe em interrupções, pilha ou registradores precisa passar na simulação com
   `PRIMASK_final=0` (foi a causa do travamento das V0/V1 — veja `docs/03`).
3. Teste primeiro só **uma** pedaleira, com backup dos presets, e saiba usar o Force Update
   (`docs/04`).
4. Informe sempre o modelo (só QME-100), a versão do firmware e o hash do arquivo usado.

## Onde ajudar
- **Knobs e modelos por cena** — achar memória segura (ver `docs/05`; rode a sonda e relate o resultado).
- **LED por estado** (BASE/cena) e **aviso ao app** (as notificações do original foram omitidas por
  falta de espaço nos 194 bytes; precisa de um "cave" de código ou de reorganizar a rotina).
- **Achar o despachador do footswitch** (quem chama `0x86CA`), para liberar mais espaço.
- **Persistência** das cenas no preset (formato de salvamento).
- **Editor de cenas no PC** (protocolo SysEx está em `docs/01`).
- Testar sobre o firmware **oficial** da Sonicake (hoje só testado sobre a versão da comunidade).

## Como relatar um teste
Use a *issue* "Relato de teste" com: pedaleira, firmware-base e hash, arquivo gravado e hash, o que
você fez e o que aconteceu (travou? voltou ao normal com Force Update?).

## Estilo
Documentação em português (pt-BR). Código com comentários objetivos. Commits curtos e descritivos.
