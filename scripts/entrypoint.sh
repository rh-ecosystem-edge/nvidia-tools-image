#!/bin/bash

set -e
set -o pipefail

# Enable SSHD deamon on port 20024
mkdir -p /var/run/sshd && /usr/sbin/sshd -p 20024

# Install cuda-toolkit, NCCL and NCCL Tests
if [ "x$(echo $INSTALL_RDMA_TOOLS | tr [:upper:] [:lower:])" == "xtrue" ] ;then
        /usr/local/sbin/install-rdma-tools.sh | tee /root/install-rdma-tools.log
fi

# Echo to logs container is ready - Sleep container indefinitly

echo "-------------------------------------------------------------------"
echo "All components for the container have been Installed!"
echo "Testing and tool usage is Ready!"
echo "-------------------------------------------------------------------"
sleep infinity & wait
