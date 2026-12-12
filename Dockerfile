# Development environment for the SoC virtual prototype.
#
# Provides:
#   - g++ / CMake / make / gdb (host toolchain)
#   - SystemC 3.0.1 (built from source, C++17) at /opt/systemc
#   - Prebuilt RISC-V bare-metal C/C++ toolchain for building firmware
#   - Python 3 (integration tests)
#
# Build:  docker build -t soc-vp .
# Run:    docker run --rm -it -v "$PWD":/workspace soc-vp

FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG SYSTEMC_VERSION=3.0.1

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
    g++ \
    make \
    cmake \
        git \
        gdb \
        ca-certificates \
        wget \
        python3 \
        python3-pip \
        gcc-riscv64-unknown-elf \
        binutils-riscv64-unknown-elf \
        picolibc-riscv64-unknown-elf \
    && rm -rf /var/lib/apt/lists/*

# ---- SystemC (from source, C++17 to match the project) ----
ENV SYSTEMC_HOME=/opt/systemc
RUN git clone --depth 1 --branch ${SYSTEMC_VERSION} \
        https://github.com/accellera-official/systemc.git /tmp/systemc \
    && cmake -S /tmp/systemc -B /tmp/systemc/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CXX_STANDARD=17 \
        -DCMAKE_INSTALL_PREFIX=${SYSTEMC_HOME} \
        -DCMAKE_INSTALL_LIBDIR=lib \
    && cmake --build /tmp/systemc/build -j"$(nproc)" \
    && cmake --install /tmp/systemc/build \
    && rm -rf /tmp/systemc

# Let g++ find SystemC without extra -I/-L flags, and the loader find libsystemc.so at runtime.
ENV CPLUS_INCLUDE_PATH=${SYSTEMC_HOME}/include \
    LIBRARY_PATH=${SYSTEMC_HOME}/lib \
    LD_LIBRARY_PATH=${SYSTEMC_HOME}/lib

WORKDIR /workspace
COPY . /workspace

CMD ["/bin/bash"]
