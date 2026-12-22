# eda-env

One container image with the open-source tools for RTL lint and simulation, SystemC and RISC-V
bare-metal builds, so every machine (Windows with Docker Desktop, Linux, CI) has the same versions.
Vendor tools (Vivado, Quartus, VCS) are not inside: mount them from the host.

## Use

```bash
docker build -t eda-env:latest .
./scripts/enter.sh ..            # Linux / WSL: shell with the parent folder at /work
eda-doctor                       # inside: version of every tool, exit 1 if one is missing
```

```powershell
.\scripts\enter.ps1 ..           # Windows PowerShell
```

Or with compose: `WORK_DIR=.. docker compose run --rm eda`. To use Vivado or Quartus from the
container, install the Linux version on the host and uncomment the mounts in `compose.yaml`.

## Contents

Ubuntu 24.04 packages (Verilator, Icarus Verilog, GTKWave, OpenOCD, CMake, Ninja), the xPack
`riscv-none-elf-gcc` toolchain, SystemC built from the Accellera repository with C++17 at
`/opt/systemc` (`SYSTEMC_HOME`), and a Python venv with FuseSoC, cocotb, pytest, pyserial and PyYAML.
Versions are pinned by `ARG` in the `Dockerfile`; `eda-doctor` prints what was installed.

## License

Apache License 2.0, see [LICENSE](LICENSE). Copyright 2026 Nguyễn Đình Nhật Nguyên.
The image downloads third-party tools at build time; each keeps its own license.
