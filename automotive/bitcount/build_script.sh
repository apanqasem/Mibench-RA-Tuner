#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3


source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitcnt_1.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitcnt_1.bc > bitcnt_1_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitcnt_1_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitcnt_2.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitcnt_2.bc > bitcnt_2_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitcnt_2_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitcnt_3.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitcnt_3.bc > bitcnt_3_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitcnt_3_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitcnt_4.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitcnt_4.bc > bitcnt_4_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitcnt_4_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitcnts.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitcnts.bc > bitcnts_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitcnts_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitfiles.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitfiles.bc > bitfiles_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitfiles_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bitstrng.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bitstrng.bc > bitstrng_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bitstrng_opt.bc

clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 bstr_i.c
opt ${opt_flag} -vectorize-loops=0 -enable-new-pm=0 bstr_i.bc > bstr_i_opt.bc
llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} bstr_i_opt.bc

clang ${opt_flag} -lm -o bitcnts_opt bitcnt_1_opt.s bitcnt_2_opt.s bitcnt_3_opt.s bitcnt_4_opt.s bitcnts_opt.s bitfiles_opt.s bitstrng_opt.s bstr_i_opt.s 

