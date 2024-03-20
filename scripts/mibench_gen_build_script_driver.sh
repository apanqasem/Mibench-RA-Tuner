#!/bin/bash


MIBENCH_HOME=$1
BUILD_SCRIPT=$2
shift
shift
BUILD_SCRIPT_ARGS=$@

pushd ${MIBENCH_HOME} > /dev/null

benches="basicmath bitcount qsort susan dijkstra patricia sytingsearch rijnadel sha FFT" 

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
				 echo -e "   Generating build scripts for $bench ..." 
 			   python3 ${BUILD_SCRIPT} ${BUILD_SCRIPT_ARGS}
				 popd > /dev/null
			fi
		done 	
		popd > /dev/null
	fi
done


popd > /dev/null
