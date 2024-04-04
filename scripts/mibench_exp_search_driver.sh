#!/bin/bash

#
# Driver script calls mibench_search_driver.py with different parameters 
#
source mibench_paths.sh

num_bench=${#MB_PATH[@]}

max_iters=200
reps=20


for ((i = 0; i < ${num_bench}; i++ )); do  
	echo ${MB_PATH[$i]} "..."
	python3 mibench_search_driver.py random ${max_iters} all_llc_disable_flags_no_param_llvm16 ${MB_PATH[$i]} ${reps}
done

##
## code for generating paths, if needed; paths are in mibench_paths.sh 
##

# i=0
# path=`pwd`
# echo "MB_PATH[$i]=\"$path\"" 
# i=$(($i + 1))
