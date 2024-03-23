#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 patricia.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 patricia.bc > patricia_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} patricia_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 patricia_test.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 patricia_test.bc > patricia_test_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} patricia_test_opt.bc

clang ${opt_flag} -lm -o patricia_opt patricia_opt.s patricia_test_opt.s 

