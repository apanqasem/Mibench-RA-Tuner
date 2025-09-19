
MIBENCH_HOME=$1
RUN_SCRIPT=$2

pushd ${MIBENCH_HOME} > /dev/null

benches="basicmath bitcount qsort susan dijkstra patricia stringsearch sha FFT"

mibench_run_config_file="runme_large.sh"

BUILD_SCRIPT="build_script.sh" # each bench directory already has it, assuming gen_build_script has been run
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

reps=20

opt_flags="-O1 -O2 -O3"
ras="basic greedy"
max_regs="3 4 6 8 10 12 14 16"
for domain in `ls`; do
  if [ -d $domain ]; then
#    echo $domain
    pushd $domain > /dev/null
    for bench in `ls`; do
      if exists_in_list "$benches" $bench; then
         pushd $bench > /dev/null
				 for opt in ${opt_flags}; do 
					 for ra in ${ras}; do 
						 for max_reg in ${max_regs}; do 
							 if [ $bench = basicmath ]; then 
								 ./${BUILD_SCRIPT} ${opt} ${ra} ${max_reg}  2> /dev/null
							 else
#								 max_reg=3
								 ./${BUILD_SCRIPT} ${opt} ${ra} ${max_reg} 2> /dev/null
							 fi
							 runtime=`${RUN_SCRIPT} . ${reps}`
							 echo "$bench,${opt},${ra},${max_reg},${runtime}"
						 done
					 done
				 done
         popd > /dev/null
      fi
    done
    popd > /dev/null
  fi
done


popd > /dev/null



