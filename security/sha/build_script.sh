#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3
THRESHOLD=$4

LLVM_PATH=$HOME/llvm-project/build/bin
source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration sha_driver.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 sha_driver.bc > sha_driver_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} sha_driver_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration sha.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 sha.bc > sha_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} sha_opt.bc

clang ${opt_flag} -lm -o sha_opt sha_driver_opt.s sha_opt.s 

