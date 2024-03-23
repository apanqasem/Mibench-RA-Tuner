#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 sha_driver.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 sha_driver.bc > sha_driver_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} sha_driver_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 sha.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 sha.bc > sha_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} sha_opt.bc

clang ${opt_flag} -lm -o sha_opt sha_driver_opt.s sha_opt.s 

