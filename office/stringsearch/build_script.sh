#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3
THRESHOLD=$4

LLVM_PATH=$HOME/llvm-project/build/bin
source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bmhasrch.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bmhasrch.bc > bmhasrch_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bmhasrch_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bmhisrch.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bmhisrch.bc > bmhisrch_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bmhisrch_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bmhsrch.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bmhsrch.bc > bmhsrch_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bmhsrch_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration pbmsrch_small.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 pbmsrch_small.bc > pbmsrch_small_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} pbmsrch_small_opt.bc

clang ${opt_flag} -lm -o search_small_opt bmhasrch_opt.s bmhisrch_opt.s bmhsrch_opt.s pbmsrch_small_opt.s 

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration pbmsrch_large.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 pbmsrch_large.bc > pbmsrch_large_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} pbmsrch_large_opt.bc

clang ${opt_flag} -lm -o search_large_opt bmhasrch_opt.s bmhisrch_opt.s bmhsrch_opt.s pbmsrch_large_opt.s 

