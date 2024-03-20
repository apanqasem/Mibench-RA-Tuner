
MIBENCH_HOME=$1
RUN_CONFIG_SCRIPT=$2

pushd ${MIBENCH_HOME} > /dev/null

benches="basicmath bitcount qsort susan dijkstra patricia sytingsearch rijnadel sha FFT"

mibench_run_config_file="runme_large.sh"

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
				 # creates a file called xen_config.sh in the bench directory 
				 python3 ${RUN_CONFIG_SCRIPT} ${mibench_run_config_file}
         popd > /dev/null
      fi
    done
    popd > /dev/null
  fi
done


popd > /dev/null



