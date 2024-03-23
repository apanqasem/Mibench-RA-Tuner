#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bmhasrch.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bmhasrch.bc > bmhasrch_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bmhasrch_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bmhisrch.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bmhisrch.bc > bmhisrch_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bmhisrch_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bmhsrch.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bmhsrch.bc > bmhsrch_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bmhsrch_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 pbmsrch_small.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 pbmsrch_small.bc > pbmsrch_small_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} pbmsrch_small_opt.bc

clang ${opt_flag} -lm -o search_small_opt bmhasrch_opt.s bmhisrch_opt.s bmhsrch_opt.s pbmsrch_small_opt.s 

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 pbmsrch_large.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 pbmsrch_large.bc > pbmsrch_large_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} pbmsrch_large_opt.bc

clang ${opt_flag} -lm -o search_large_opt bmhasrch_opt.s bmhisrch_opt.s bmhsrch_opt.s pbmsrch_large_opt.s 

