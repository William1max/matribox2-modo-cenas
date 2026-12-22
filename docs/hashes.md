# Hashes (SHA-256)

Use para conferir que você está com o arquivo certo. Os `.bin` estão nas Releases, não no código.

| Arquivo | SHA-256 |
|---|---|
| Base: `QME-100_WHITELED_V1.3.0.bin` (comunidade) | `45ad81bc32f734cb562a29552ad18236768eb9d83e37fba73a5fb5ec952d0e82` |
| Resultado do patch V2 (modo cenas) | `f0cd744e7a463e7b02fa105e8b7a32765285fe2a314827a78ee6a1f35e0e9279` |
| Resultado da sonda de memória | `54c2c8d5a6c806e20ca7b69830e63473b72764040940b52f638e28ced478e007` |

Observações:
- Em relação ao oficial da Sonicake V1.3.0, a versão da comunidade difere em apenas 969 bytes e
  grava normalmente pelo app. O patch só altera 194 bytes (a rotina do CTRL).
- Se o seu arquivo-base tiver outro hash, `aplicar_patch.py` ainda confere a assinatura da rotina e
  recusa se não bater, mas o resultado **não foi testado** nesse caso.
