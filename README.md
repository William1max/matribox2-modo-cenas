# Matribox II – Modo Cenas (experimental)

Projeto de engenharia reversa do firmware da **Sonicake Matribox II (QME-100)** para criar um
**Modo Cenas** nos três footswitches CTRL.

> ## ⚠️ Aviso — leia antes de qualquer coisa
> Isto é um **projeto experimental, sem relação com a Sonicake**. Gravar firmware modificado
> **pode travar a pedaleira e apagar ou alterar os seus presets** (o próprio app avisa:
> *"USER PRESETS MAY BE LOST OR CHANGED AFTER FIRMWARE UPDATING"*).
> Faça backup dos presets que importam e use por **sua conta e risco**.
> Existe caminho de recuperação (veja [docs/04-gravar-e-recuperar.md](docs/04-gravar-e-recuperar.md)),
> mas ele não devolve presets perdidos.
> Só foi testado na **Matribox II (QME-100)** com firmware **V1.3.0**. **Não** use em outro modelo
> (por exemplo a Matribox II Pro, QME-200).

## O que já funciona (V2 — testado em hardware)

- **BASE** = o estado normal dos blocos do preset.
- **CTRL 1, 2 e 3 = cenas 1, 2 e 3.** Cada cena liga/desliga o conjunto de blocos configurado no CTRL
  (pelo app, em *CTRL Settings*).
- Trocar de um CTRL para outro **troca de cena** (a anterior desliga).
- Pisar de novo na cena ativa **volta à BASE**.

## O que ainda não existe

- Modelos e valores de knobs por cena (próxima etapa; depende de achar memória segura — veja
  [docs/05-proximos-passos.md](docs/05-proximos-passos.md)).
- LED mudando de cor; aviso ao app do PC sobre a mudança de cena (o app pode mostrar o estado antigo).
- Guardar as cenas no preset (hoje elas usam as máscaras do CTRL).

## Conteúdo

| Pasta | O quê |
|---|---|
| `docs/` | O que descobrimos: formato do arquivo, protocolo USB, mapa da memória, design das cenas, causa de um travamento, como gravar e recuperar |
| `src/modo_cenas_v2.s` | O patch do Modo Cenas (assembly ARM Thumb, 190 bytes) |
| `src/sonda_memoria.s` | Firmware de teste para descobrir memória livre (não é o modo cenas) |
| `tools/` | Monta o código, aplica no firmware e simula no PC antes de gravar |

**Os arquivos `.bin` ficam nas [Releases](https://github.com/William1max/matribox2-modo-cenas/releases)**, não no código. Eles contêm firmware da Sonicake / da comunidade com a nossa alteração de 194 bytes; os direitos do firmware original são da Sonicake e, se ela pedir, retiramos os arquivos.
Se preferir montar você mesmo a partir do seu próprio firmware, veja os hashes em [docs/hashes.md](docs/hashes.md).

## Como reproduzir

Requisitos (Linux ou WSL): `binutils-arm-none-eabi`, `python3`, e `pip install unicorn`.

```bash
# 1) monta o código
bash tools/montar.sh src/modo_cenas_v2.s v2.bin

# 2) aplica no SEU firmware original (não altera o original; cria um arquivo novo)
python3 tools/aplicar_patch.py QME-100_WHITELED_V1.3.0.bin v2.bin QME-100_SCENES_V2.bin

# 3) simula no PC (confere pilha, registradores e interrupções)
python3 tools/simular.py QME-100_SCENES_V2.bin
```

O hash esperado do resultado está em [docs/hashes.md](docs/hashes.md). Para gravar, use o
*Firmware Update* do app oficial Matribox II.

## Créditos e contexto

- Firmware-base: versão "WHITELED" da comunidade (repositório `Mgrpoisom/matribox-2-custom-`) sobre o
  firmware oficial da Sonicake.
- O comportamento (BASE + cenas) foi inspirado no **Smart Box CFW**, firmware customizado de código
  fechado para a Sonicake Smart Box. Nenhum código dele foi usado.
- Ferramentas: Ghidra, Binwalk, USBPcap, GNU binutils, Unicorn.
- Marcas e nomes pertencem aos seus donos.

## Licença

Código e documentação deste repositório: MIT (veja [LICENSE](LICENSE)). Firmware de terceiros **não**
está coberto por esta licença: os `.bin` das Releases seguem os direitos do firmware original (Sonicake / comunidade). A MIT vale só para o código e os textos que escrevemos.
