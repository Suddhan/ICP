#!/bin/bash
# Compile the DUT and the testbench into ./work (uses filelist.f).
# Run "source sourceme" once in the shell first so vlog/vsim are on the PATH.
cd "$(dirname "$0")" || exit 1
[ -d work ] || vlib work || exit 1
vlog -sv -timescale 1ns/1ns +acc=pr -work work -f filelist.f
