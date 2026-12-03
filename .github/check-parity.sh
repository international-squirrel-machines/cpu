#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
source="$root/.deps/source"
artifacts="$root/artifacts"
mkdir -p "$artifacts"
git -C "$root" rev-parse HEAD > "$artifacts/destination-revision.txt"
git -C "$source" rev-parse HEAD > "$artifacts/source-revision.txt"

build_firmware() {
  (
    local project="$1" label="$2" work="$3"
    trap 'rm -rf -- "$work/source" "$work/build"' EXIT
    cp -a "$project/firmware" "$work/source"
    cmake -S "$work/source" -B "$work/build" -G Ninja -DPICO_BOARD=pico
    cmake --build "$work/build" --target ism_cpu
    test -s "$work/build/ism_cpu.uf2"
    cp "$work/build/ism_cpu.uf2" "$artifacts/$label.uf2"
  )
}

generate_board() {
  local project="$1" generator="$2" helpers="$3" label="$4"
  local output="$artifacts/$label"
  mkdir -p "$output"
  rm -f "$project"/kicad/{erc,drc}.rpt "$project"/kicad/ism-cpu.kicad_{pcb,sch,pro} \
    "$project"/fab/{BOM.csv,ism-cpu-cpl.csv,ism-cpu-gerbers.zip}
  PYTHONPATH="$helpers" /usr/bin/python3 "$generator" 2>&1 | tee "$output/generator.log"
  cp "$project"/kicad/{erc,drc}.rpt "$project"/kicad/ism-cpu.kicad_{pcb,sch,pro} \
    "$project"/fab/{BOM.csv,ism-cpu-cpl.csv,ism-cpu-gerbers.zip} "$output/"
}

export_shell() {
  local project="$1" label="$2"
  local output="$artifacts/$label"
  mkdir -p "$output"
  rm -f "$project"/shell/{base_plate,heatsink_shroud}.{stl,step}
  bash "$project/shell/export.sh"
  for name in base_plate heatsink_shroud; do
    for extension in stl step; do
      test -s "$project/shell/$name.$extension"
      cp "$project/shell/$name.$extension" "$output/"
    done
  done
}

case "$1" in
  firmware)
    firmware_work="$(mktemp -d "$root/.deps/firmware-parity.XXXXXX")"
    build_firmware "$source/cpu" source "$firmware_work"
    build_firmware "$root" destination "$firmware_work"
    sha256sum "$artifacts"/{source,destination}.uf2
    cmp "$artifacts"/{source,destination}.uf2
    ;;
  board)
    ln -s "$root/.deps/library/common" "$root/common"
    ln -s "$root/common" "$root/.deps/build-tools/common"
    generate_board "$source/cpu" "$source/scripts/build_cpu.py" "$source/scripts" source
    generate_board "$root" "$root/scripts/build_cpu.py" "$root/.deps/build-tools/scripts" destination
    PYTHONPATH="$root/.deps/build-tools/scripts" /usr/bin/python3 "$root/.github/compare-parity.py" board "$artifacts/source" "$artifacts/destination"
    ;;
  mechanical)
    export_shell "$source/cpu" source
    export_shell "$root" destination
    /usr/bin/python3 "$root/.github/compare-parity.py" mechanical "$artifacts/source" "$artifacts/destination"
    ;;
  *)
    echo "Expected firmware, board, or mechanical" >&2
    exit 2
    ;;
esac
