# Open-source EDA image for RTL lint/sim, SystemC and RISC-V bare-metal builds.
# Vendor tools (Vivado, Quartus, VCS) are not installed: mount them from the host (compose.yaml).
# Ubuntu 24.04 because 22.04 ships Verilator 4.038, too old for Ibex.
FROM ubuntu:24.04

ARG XPACK_GCC_VERSION=14.2.0-3
ARG SYSTEMC_TAG=2.3.4
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake ninja-build make git ca-certificates curl xz-utils \
        python3 python3-venv python3-pip \
        verilator iverilog gtkwave srecord device-tree-compiler \
        openocd picocom \
    && rm -rf /var/lib/apt/lists/*

# RISC-V bare-metal toolchain (xPack).
RUN curl -fsSL -o /tmp/gcc.tgz \
        "https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/v${XPACK_GCC_VERSION}/xpack-riscv-none-elf-gcc-${XPACK_GCC_VERSION}-linux-x64.tar.gz" \
    && mkdir -p /opt/xpack && tar -xzf /tmp/gcc.tgz -C /opt/xpack && rm /tmp/gcc.tgz \
    && ln -s /opt/xpack/xpack-riscv-none-elf-gcc-${XPACK_GCC_VERSION} /opt/xpack/riscv-gcc
ENV PATH=/opt/xpack/riscv-gcc/bin:$PATH

# SystemC from the Accellera repository, built with C++17.
RUN git clone --depth 1 --branch ${SYSTEMC_TAG} https://github.com/accellera-official/systemc.git /tmp/systemc \
    && cmake -S /tmp/systemc -B /tmp/systemc/build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_STANDARD=17 -DCMAKE_INSTALL_PREFIX=/opt/systemc \
    && cmake --build /tmp/systemc/build && cmake --install /tmp/systemc/build \
    && rm -rf /tmp/systemc
ENV SYSTEMC_HOME=/opt/systemc

# Python tools in a venv (Ubuntu 24.04 blocks system-wide pip).
COPY requirements.txt /tmp/requirements.txt
RUN python3 -m venv /opt/venv && /opt/venv/bin/pip install --no-cache-dir -r /tmp/requirements.txt
ENV PATH=/opt/venv/bin:$PATH

COPY scripts/doctor.sh /usr/local/bin/eda-doctor
RUN chmod +x /usr/local/bin/eda-doctor

WORKDIR /work
CMD ["bash"]
