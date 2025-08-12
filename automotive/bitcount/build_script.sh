#!/bin/bash
opt_flag=$1
RA=$2
MAX_REG=$3
THRESHOLD=$4

LLVM_PATH=$HOME/llvm-project/build/bin
source /home/Faculty/aq10/mibench/scripts/llc_disable_flags.sh

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitcnt_1.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitcnt_1.bc > bitcnt_1_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitcnt_1_opt.bc
#echo "${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitcnt_1_opt.bc"


${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitcnt_2.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitcnt_2.bc > bitcnt_2_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitcnt_2_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitcnt_3.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitcnt_3.bc > bitcnt_3_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitcnt_3_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitcnt_4.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitcnt_4.bc > bitcnt_4_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitcnt_4_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitcnts.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitcnts.bc > bitcnts_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitcnts_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitfiles.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitfiles.bc > bitfiles_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitfiles_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bitstrng.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bitstrng.bc > bitstrng_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bitstrng_opt.bc

${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration bstr_i.c
${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 bstr_i.bc > bstr_i_opt.bc
${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD} bstr_i_opt.bc

clang ${opt_flag} -lm -o bitcnts_opt bitcnt_1_opt.s bitcnt_2_opt.s bitcnt_3_opt.s bitcnt_4_opt.s bitcnts_opt.s bitfiles_opt.s bitstrng_opt.s bstr_i_opt.s 

