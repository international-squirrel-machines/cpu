# Reproducing the ISM CPU

The source baseline is [monorepo revision 1e7f6c93](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/cpu). The standalone generator lives in `scripts/build_cpu.py`.

## Local CAD deps

Pin shared assets next to this tree (same layout CI uses):

```bash
mkdir -p .deps
git clone https://github.com/international-squirrel-machines/ism-kicad-library .deps/library
git -C .deps/library checkout 03ef1296e7b5082cb1ba091fed146666599f1cbb
git clone https://github.com/international-squirrel-machines/ism-hardware-build-tools .deps/build-tools
git -C .deps/build-tools checkout c3c0c61636a2f96c0ee50e68ff98bfe933381b8f
ln -sfn .deps/library common
ln -sfn library .deps/common
# Optional: expose build-tools helpers as scripts/ (keep a copy of build_cpu.py).
```

Generate with `python3 scripts/build_cpu.py` (ERC 0 / DRC 0). Firmware builds under `firmware/` with the Pico SDK; mechanical STLs export via `shell/export.sh`.

CAD verify (optional local): check out `ism-cad-verifier` @ `69b12c03051669784ef25d67d9bab177906ffdce` into `tools/`, then `python3 tools/cad_verify.py --repo . --out cad-verify-out`.
