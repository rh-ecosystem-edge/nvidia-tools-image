#!/bin/bash
#
# Wrapper script to install multiple RDMA tools:
# - Cuda toolkit
# - nccl-tests
# - perftest
# - RDMA Sharp Plugins
# 

set -e
set -o pipefail

# Install CUDA and libraries
dnf -y install cuda-toolkit libnccl libnccl-devel libnccl-static

# Export library paths
export LD_LIBRARY_PATH=/usr/local/cuda/lib64:$LD_LIBRARY_PATH
export LIBRARY_PATH=/usr/local/cuda/lib64:$LIBRARY_PATH
export PATH=$PATH:/usr/lib64/openmpi/bin
export MPI_INC=$(ls -d1 /usr/include/openmpi-*)
export C_INCLUDE_PATH="${MPI_INC}:${C_INCLUDE_PATH}"
export CPLUS_INCLUDE_PATH="${MPI_INC}:${CPLUS_INCLUDE_PATH}"
MPI_LIB_DIR=$(dirname "$(find /usr /opt -name 'libmpi.so.40' 2>/dev/null | head -n 1)")
export LD_LIBRARY_PATH="${MPI_LIB_DIR}:${LD_LIBRARY_PATH}"
echo "$MPI_LIB_DIR" > /etc/ld.so.conf.d/openmpi.conf
ldconfig

# Build perftest with the cuda libraries included
echo "$(date): Installing perftest"
git clone https://github.com/linux-rdma/perftest.git /root/perftest
cd /root/perftest
./autogen.sh
./configure CUDA_H_PATH=/usr/local/cuda/include/cuda.h
make -j
make install
echo "$(date): Done installing perftest"
echo ""

# Build nccl-tests with mpi support
echo "$(date): Installing nccl-tests"
git clone https://github.com/NVIDIA/nccl-tests.git /root/nccl-tests
cd /root/nccl-tests
make -j MPI=1 MPI_HOME=/usr/lib64/openmpi CUDA_HOME=/usr/local/cuda
echo "$(date): Done installing nccl-tests"
echo ""

# Install Spectrum-X plugin from HPCX
echo "$(date): Installing Spectrum-X NCCL plugin"
HPCX_VERSION=v2.52
HPCX_ARCH=$(uname -m)
CUDA_VERSION="cuda$(rpm -q --queryformat '%{VERSION}' cuda-toolkit | cut -d. -f1)"
FILENAME=hpcx-${HPCX_VERSION}-gcc-doca_ofed-redhat9-${CUDA_VERSION}-${HPCX_ARCH}
cd /root
wget --no-verbose https://content.mellanox.com/hpc/hpc-x/${HPCX_VERSION}_${CUDA_VERSION}/${FILENAME}.tbz
mkdir /usr/lib64/nccl_spectrum-x_plugin
tar -xvjf ${FILENAME}.tbz --strip-components=3 -C /usr/lib64/nccl_spectrum-x_plugin ${FILENAME}/nccl_spectrum-x_plugin/lib
rm -f ${FILENAME}.tbz
cd /usr/lib64/nccl_spectrum-x_plugin
ln -sf libyaml-0.so.2.0.6 libyaml-0.so.2
ln -sf libyaml-0.so.2.0.6 libyaml.so
ln -sf libnvhws_flexio.so.1.2610.7 libnvhws_flexio.so.1
ln -sf libnvhws_flexio.so.1.2610.7 libnvhws_flexio.so
echo "/usr/lib64/nccl_spectrum-x_plugin" > /etc/ld.so.conf.d/nccl-spcx.conf
ldconfig
echo "$(date): Done installing Spectrum-X NCCL plugin"
echo ""

# Patchelf required in arm64 before RDMA Sharp Plugins
echo "$(date): Installing patchelf"
git clone https://github.com/NixOS/patchelf.git /root/patchelf && cd /root/patchelf
./bootstrap.sh
./configure
make
make check
make install
echo "$(date): Done installing patchelf"
echo ""

# Build RDMA Sharp Plugins
echo "$(date): Installing nccl-rdma-sharp-plugins"
git clone https://github.com/Mellanox/nccl-rdma-sharp-plugins.git /root/nccl-rdma-sharp-plugins
cd /root/nccl-rdma-sharp-plugins
./autogen.sh
./configure --with-cuda=/usr/local/cuda
make
make install
echo "$(date): Done installing nccl-rdma-sharp-plugins"
echo ""
