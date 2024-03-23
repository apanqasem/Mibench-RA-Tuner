#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 basicmath_small.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 basicmath_small.bc > basicmath_small_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} basicmath_small_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 rad2deg.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 rad2deg.bc > rad2deg_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} rad2deg_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 cubic.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 cubic.bc > cubic_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} cubic_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 isqrt.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 isqrt.bc > isqrt_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} isqrt_opt.bc

clang ${opt_flag} -lm -o basicmath_small_opt basicmath_small_opt.s rad2deg_opt.s cubic_opt.s isqrt_opt.s 

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 basicmath_large.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 basicmath_large.bc > basicmath_large_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} basicmath_large_opt.bc

clang ${opt_flag} -lm -o basicmath_large_opt basicmath_large_opt.s rad2deg_opt.s cubic_opt.s isqrt_opt.s 

