#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 main.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 main.bc > main_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} main_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 fftmisc.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 fftmisc.bc > fftmisc_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} fftmisc_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 fourierf.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 fourierf.bc > fourierf_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} fourierf_opt.bc

clang ${opt_flag} -lm -o fft_opt main_opt.s fftmisc_opt.s fourierf_opt.s 

