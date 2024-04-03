#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3
THRESHOLD=$4

LLVM_PATH=$HOME/llvm-project/build/bin
source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration basicmath_small.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 basicmath_small.bc > basicmath_small_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} basicmath_small_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration rad2deg.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 rad2deg.bc > rad2deg_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} rad2deg_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration cubic.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 cubic.bc > cubic_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} cubic_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration isqrt.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 isqrt.bc > isqrt_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} isqrt_opt.bc

clang ${opt_flag} -lm -o basicmath_small_opt basicmath_small_opt.s rad2deg_opt.s cubic_opt.s isqrt_opt.s 

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration basicmath_large.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 basicmath_large.bc > basicmath_large_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} basicmath_large_opt.bc

clang ${opt_flag} -lm -o basicmath_large_opt basicmath_large_opt.s rad2deg_opt.s cubic_opt.s isqrt_opt.s 

