#!/bin/bash
 
# Cores to bind the iperf3 server processes to
CORES=$1
 
# Calculate the first_core and last_core to provide the CPU range
first_core=$(echo $CORES | cut -d "-" -f1)
last_core=$(echo $CORES | cut -d "-" -f2)
 
# Loop over the ports (5201 + i*2) for i in the given CPU range and run iperf3 servers
for i in $(seq $first_core $last_core); do
   echo "Running iperf3 server on core $i"
   taskset -c $i iperf3 -s -p $((5201 + i * 2)) > /dev/null 2>&1 &
done
