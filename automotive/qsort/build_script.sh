#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 qsort_small.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 qsort_small.bc > qsort_small_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} qsort_small_opt.bc

clang ${opt_flag} -lm -o qsort_small_opt qsort_small_opt.s 

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 qsort_large.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 qsort_large.bc > qsort_large_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} qsort_large_opt.bc

clang ${opt_flag} -lm -o qsort_large_opt qsort_large_opt.s 

