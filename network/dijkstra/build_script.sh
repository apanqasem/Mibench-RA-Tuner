#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3
THRESHOLD=$4

LLVM_PATH=$HOME/llvm-project/build/bin
source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration dijkstra_large.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 dijkstra_large.bc > dijkstra_large_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} dijkstra_large_opt.bc

clang ${opt_flag} -lm -o dijkstra_large_opt dijkstra_large_opt.s 

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration dijkstra_small.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 dijkstra_small.bc > dijkstra_small_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} dijkstra_small_opt.bc

clang ${opt_flag} -lm -o dijkstra_small_opt dijkstra_small_opt.s 

