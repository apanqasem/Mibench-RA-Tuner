#!/bin/bash

path=$1
reps=$2

pushd $path > /dev/null


source xen_config.sh

total_runtime=0
for ((j = 0; j < $N; j++)); do
	runtime=`(time for ((i = 0; i < $reps; i++)); do eval ./${commands[$j]}; done) 2>&1 | grep "user" | awk '{print $2}'` 
	min=`echo $runtime | awk -F "m" '{print $1}'`
	sec=`echo $runtime | awk -F "m" '{print $2}' | sed 's/s//'`

	# report runtime in seconds 
	runtime=`echo $min $sec | awk -v min=$min -v sec=$sec '{printf "%3.3f\n", min * 60 + sec}'`
	total_runtime=`echo ${total_runtime} ${runtime} | awk -v total=${total_runtime} -v run=${runtime} '{printf "%3.3f", total + run}'` 
done


echo ${total_runtime}

popd > /dev/null
