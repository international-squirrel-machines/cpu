# Reproducing the ISM CPU

The source baseline is [monorepo revision 1e7f6c93](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/cpu). The standalone generator lives in `scripts/build_cpu.py`.

Generate locally with `python3 scripts/build_cpu.py` (ERC 0 / DRC 0). Firmware builds under `firmware/` with the Pico SDK; mechanical STLs export via `shell/export.sh`.
