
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

opt_flags="-O3"
ras="basic" #  greedy"
max_regs="16" #  8 16"
#spill_thresholds="0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.2 0.5 1.5 2 4 8 16"
#spill_thresholds="0.0 0.01 0.05 0.1 0.15 0.2 0.5 1.5 2 4 8 16"
spill_thresholds="0.0 -0.01 -0.05 -0.1 -0.15 -0.2 -0.5 -1.5 -2 -4 -8 -16"
for domain in `ls`; do
  if [ -d $domain ]; then
    pushd $domain > /dev/null
    for bench in `ls`; do
      if exists_in_list "$benches" $bench; then
         pushd $bench > /dev/null
#				 cp ${MIBENCH_HOME}/scripts/${bench}_random_200_O1_basic_3_best.sh ${MIBENCH_HOME}/scripts/llc_disable_flags.sh
				 for opt in ${opt_flags}; do 
					 for ra in ${ras}; do 
						 for max_reg in ${max_regs}; do 
							 for spill_threshold in ${spill_thresholds}; do
								 if [ $bench = basicmath ]; then 
									 ./${BUILD_SCRIPT} ${opt} ${ra} ${max_reg} ${spill_threshold}  2> /dev/null
								 else
#									 max_reg=3
									 ./${BUILD_SCRIPT} ${opt} ${ra} ${max_reg} ${spill_threshold}   2> /dev/null
								 fi
								 runtime=`${RUN_SCRIPT} . ${reps}`
								 echo "$bench,${opt},${ra},${max_reg},${spill_threshold},${runtime}"
							 done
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



