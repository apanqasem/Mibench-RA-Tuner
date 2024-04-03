#!/bin/bash

#
# Traverses the mibench directories and runs the the build script with supplied arguments

MIBENCH_HOME=$1
OPT_FLAG=$2
RA=$3
MAX_REG=$4
THRESHOLD=$5

pushd ${MIBENCH_HOME} > /dev/null

benches="basicmath bitcount qsort susan dijkstra patricia stringsearch sha FFT" 

function exists_in_list() {
  benches=$1
  bench=$2

  for b in $benches; do
    if [ "$b" == "$bench" ]; then
      return 0
    fi
  done
  return 1
}


for domain in `ls`; do
	if [ -d $domain ]; then 
		echo $domain
		pushd $domain > /dev/null
		for bench in `ls`; do
			if exists_in_list "$benches" $bench; then 
				 echo -e "  " $bench
				 pushd $bench > /dev/null
				 echo -e "   Building  $bench ..." 
				 chmod u+x build_script.sh
				 ./build_script.sh ${OPT_FLAG} ${RA} ${MAX_REG} ${THRESHOLD}
				 popd > /dev/null
			fi
		done 	
		popd > /dev/null
	fi
done


popd > /dev/null
