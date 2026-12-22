#!/usr/bin/env bash
# Print the version of every tool the image should have; exit 1 if one is missing.
missing=0
check() {
    local name=$1; shift
    if command -v "$name" >/dev/null 2>&1; then
        printf '%-22s %s\n' "$name" "$("$@" 2>&1 | head -n1)"
    else
        printf '%-22s MISSING\n' "$name"; missing=1
    fi
}
check verilator          verilator --version
check iverilog           iverilog -V
check riscv-none-elf-gcc riscv-none-elf-gcc --version
check cmake              cmake --version
check make               make --version
check python3            python3 --version
check fusesoc            fusesoc --version
check cocotb-config      cocotb-config --version
check pytest             pytest --version
check openocd            openocd --version
ver_h="${SYSTEMC_HOME:-/opt/systemc}/include/sysc/kernel/sc_ver.h"
if [ -f "$ver_h" ]; then
    printf '%-22s %s\n' systemc "$(awk '/#define SC_VERSION_(MAJOR|MINOR|PATCH)[ \t]/ {print $3}' "$ver_h" | paste -sd.)"
else
    printf '%-22s MISSING\n' systemc; missing=1
fi
# Vendor tools are optional: they come from host mounts.
for t in vivado quartus_sh vcs; do
    command -v "$t" >/dev/null 2>&1 && printf '%-22s %s\n' "$t" "$(command -v "$t")" || printf '%-22s not mounted (optional)\n' "$t"
done
exit $missing
