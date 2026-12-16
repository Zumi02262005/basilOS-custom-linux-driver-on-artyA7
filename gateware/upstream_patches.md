# Hooking jc_arty into linux-on-litex-vexriscv

`make.py` finds boards by scanning the classes in `boards.py`, and turns the class name
into the `--board` name (`JcArty` -> `jc_arty`). Two small edits, kept as a patch file
in your repo (`git diff > gateware/linux-on-litex.patch`) so you can re-apply them after
pulling upstream.

## 1. boards.py: add a board class (after `class ArtyA7`)

```python
# JC's Arty: reference Arty SoC + Pmod VGA + SPI mailbox ------------------------------------
class JcArty(Board):
    def __init__(self):
        import sys, os
        sys.path.insert(0, os.path.expanduser("%TODO: path to your repo/gateware"))
        from jc_arty_target import JCArtySoC
        Board.__init__(self, JCArtySoC, soc_capabilities={
            # %TODO(P1/P5a): copy the Arty's capability set from class Arty above,
            # then add "framebuffer" (and/or "video_terminal" while testing video).
            # Do NOT add anything that claims Pmod JA, JB or JC.
        })
```

## 2. make.py: give jc_arty the Pmod MicroSD too

Find

```python
if board_name in ["arty", "arty_a7"]:
    from litex_boards.extensions.pmod import PmodSDCard
```

and add `"jc_arty"` to that list.

## Build

```bash
./make.py --board=jc_arty --variant=a7-100 --build      # or scripts/build_gateware.sh
```

Never pass `--with-swd-debug`: it claims Pmod JB, which the VGA uses.
