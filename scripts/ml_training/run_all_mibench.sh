#!/bin/bash
set -euo pipefail

# =========================
#   CONFIGURATION
# =========================
ROOT_DIR="$HOME/mibench_ra_tune"
RESULTS_DIR="$ROOT_DIR/scripts/ml_training/results"
METRICS="-e perf::L1-DCACHE-LOADS -e L1-dcache-loads -e perf::L1-DCACHE-LOAD-MISSES -e L1-dcache-load-misses"

BENCH_LIST=( basicmath bitcount qsort susan dijkstra stringsearch sha FFT )

# -------------------------
# Helpers
# -------------------------
sanitize_suffix() {
  local s="$1"
  s="$(echo "$s" | sed -E 's/[^A-Za-z0-9]+/_/g' | sed -E 's/_+/_/g' | sed -E 's/^_|_$//g')"
  echo "${s:0:40}"
}

find_bench_dir() {
  local bench="$1"
  local found

  # Only search in the source tree, skip results dir
  found=$(find "$ROOT_DIR" -path "$RESULTS_DIR" -prune -o -type d -name "$bench" -print -quit 2>/dev/null || true)
  if [ -n "$found" ]; then
    echo "$found"
    return 0
  fi

  found=$(find "$ROOT_DIR" -path "$RESULTS_DIR" -prune -o -type d -path "*/$bench" -print -quit 2>/dev/null || true)
  if [ -n "$found" ]; then
    echo "$found"
    return 0
  fi

  return 1
}

# -------------------------
# Run a single discovered command
# -------------------------
run_single_cmd() {
  local bench="$1"
  local src_dir="$2"
  local raw_cmd="$3"
  local variant="$4"
  local bench_variant="$5"
  # local build_variant="$6"

  bench_variant="$(sanitize_suffix "$bench_variant")"

  # Add build_variant naming convention
  local program_out="program_output_${bench_variant}.txt"
  local perf_out="perf_totals_${bench_variant}.txt"
  local measure_dir="hpctoolkit-${bench_variant}-measurements"
  local db_dir="hpctoolkit-${bench_variant}-database"
  local struct_file="${bench_variant}.hpcstruct"

  echo
  echo "----"
  echo "Running variant: ${bench_variant}"
  echo "Cmd: $raw_cmd"
  echo "Src dir: $src_dir"
  echo "----"
  echo

  pushd "$src_dir" >/dev/null

  local first_word
  first_word=$(echo "$raw_cmd" | awk '{print $1}')
  if [ -x "./$first_word" ] && [[ "$first_word" != ./* ]]; then
    raw_cmd="$(echo "$raw_cmd" | sed -E "s#^${first_word}#./${first_word}#")"
    first_word="./$first_word"
  fi

  local has_redirect=0
  local redir_target=""
  if echo "$raw_cmd" | grep -q '>'; then
    has_redirect=1
    redir_target=$(echo "$raw_cmd" | awk -F'>' '{for(i=2;i<=NF;i++){sub(/^[ \t]+/,"",$i); split($i,a," "); print a[1]; exit}}' || true)
    redir_target="$(echo "$redir_target" | sed -E 's/[[:space:]]*(2>&1)?$//')"
  fi

  echo "[PERF] Running baseline perf stat for ${bench_variant}..."
  if [ "$has_redirect" -eq 1 ]; then
    perf stat -e L1-dcache-loads,L1-dcache-load-misses \
      bash -c "exec $raw_cmd" 2> "$perf_out"
  else
    perf stat -e L1-dcache-loads,L1-dcache-load-misses \
      bash -c "exec $raw_cmd" > "$program_out" 2> "$perf_out"
  fi

  echo "[HPCRUN] Profiling ${bench_variant}..."
  rm -rf "$measure_dir"
  hpcrun -o "$measure_dir" $METRICS bash -c "exec $raw_cmd" > /dev/null 2>&1

  echo "[HPCSTRUCT] Generating structure for ${bench_variant}..."
  local exe_token
  exe_token=$(echo "$raw_cmd" | awk '{print $1}')
  exe_token="${exe_token#./}"
  if [ -x "./$exe_token" ]; then
    hpcstruct -o "$struct_file" "./$exe_token" || true
  else
    for cand in "${bench}" "${bench}_${variant}" "${bench}_small" "${bench}_large" "$exe_token"; do
      if [ -x "./$cand" ]; then
        hpcstruct -o "$struct_file" "./$cand" || true
        break
      fi
    done
  fi

  if [ -d "$measure_dir" ]; then
    hpcstruct "$measure_dir" || true
  fi

  echo "[HPCPROF] Generating database for ${bench_variant}..."
  rm -rf "$db_dir"
  if [ -f "$struct_file" ]; then
    hpcprof -S "$struct_file" "$measure_dir" -o "$db_dir" || true
  else
    hpcprof "$measure_dir" -o "$db_dir" || true
  fi

  if [ "$has_redirect" -eq 1 ] && [ -n "$redir_target" ]; then
    if [ -f "$redir_target" ]; then
      cp -f "$redir_target" "$program_out" || true
    else
      local rtbase
      rtbase="$(basename "$redir_target")"
      if [ -f "./$rtbase" ]; then
        cp -f "./$rtbase" "$program_out" || true
      else
        : > "$program_out"
      fi
    fi
  else
    if [ ! -f "$program_out" ]; then
      : > "$program_out"
    fi
  fi

# local dest="$RESULTS_DIR/$bench/$bench_variant/$build_variant"
  local dest="$RESULTS_DIR/$bench/$bench_variant"
  rm -rf "$dest"
  mkdir -p "$dest"

  if [ -f "$struct_file" ]; then mv -f "$struct_file" "$dest/"; fi
  if [ -d "$db_dir" ]; then mv -f "$db_dir" "$dest/"; fi
  if [ -d "$measure_dir" ]; then mv -f "$measure_dir" "$dest/"; fi
  if [ -f "$perf_out" ]; then mv -f "$perf_out" "$dest/"; fi
  if [ -f "$program_out" ]; then mv -f "$program_out" "$dest/"; fi

  echo "[RESULTS] Collected into $dest"

  popd >/dev/null
}

# -------------------------------------------------------------
# New wrapper for running a command within a build variant
# -------------------------------------------------------------
run_single_cmd_wrapper(){
  local bench="$1"
  local src_dir="$2"
  local build_variant="$3"
  
  local has_any=0
  for variant in small large; do
    if [ -f "runme_${variant}.sh" ]; then has_any=1; fi
  done
  if [ "$has_any" -eq 0 ]; then
    echo "[WARN] neither runme_small.sh nor runme_large.sh found in $src_dir. Skipping."
    popd >/dev/null
    return 1
  fi

  for variant in small large; do
    local runme_file="runme_${variant}.sh"
    if [ ! -f "$runme_file" ]; then continue; fi

    mapfile -t lines < <(grep -v '^\s*#' "$runme_file" | sed -E '/^\s*$/d' || true)
    if [ ${#lines[@]} -eq 0 ]; then
      echo "[WARN] $runme_file contains no executable lines; skipping."
      continue
    fi

    for raw_cmd in "${lines[@]}"; do
      cmd=$(echo "$raw_cmd" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')

      # -------------------------------
      # Determine optional meaningful suffix
      # -------------------------------
      case "$cmd" in
        *-s*) suffix="smoothing" ;;
        *-e*) suffix="edges" ;;
        *-c*) suffix="corners" ;;
        *-i*) suffix="inverse" ;;
        *) suffix="" ;;
      esac

      bench_variant="${bench}_${variant}"
      if [ -n "$suffix" ]; then
        bench_variant="${bench_variant}_${suffix}"
      fi

      run_single_cmd "$bench" "$src_dir" "$cmd" "$variant" "$bench_variant" "$build_variant"
    done
  done
}

# -------------------------
# Main worker for a benchmark base name
# -------------------------
run_benchmark_dynamic() {
  local bench="$1"

  echo "==========================================="
  echo " Searching benchmark: $bench"
  echo "==========================================="

  local src_dir
  src_dir=$(find_bench_dir "$bench") || { echo "Error: could not find source dir for $bench under $ROOT_DIR"; return 1; }

  echo "Found source dir: $src_dir"

  pushd "$src_dir" >/dev/null

  # added this new line here from below
  mkdir -p "$RESULTS_DIR/$bench"
  
  # build variant loop - added by Apan
  opt_flags="-O1" #-O2 -O3"
  ras="basic" # greedy"
  max_regs="3 4" # 6 8 10 12 14 16"
  # for opt in ${opt_flags}; do 
  # 	for ra in ${ras}; do 
  #		for max_reg in ${max_regs}; do 
  #        		./build_script.sh ${opt} ${ra} ${max_reg}
  #			build_variant = "${opt}_${ra}_${max_regs}"
  #       		run_single_cmd_wrapper bench, src_dir, build_variant
  #     	done  
  # 	done
  # done

  if [ -f Makefile ]; then
    echo "[BUILD] Patching Makefile (remove -static, ensure -g)..."
    cp Makefile Makefile.bak
    sed -i 's/-static//g' Makefile
    if ! grep -q -- "-g" Makefile; then
      echo "[PATCH] Adding -g flag..."
      sed -i 's/gcc /gcc -g /g' Makefile || true
    else
      echo "[PATCH] -g already present."
    fi
  else
    echo "[WARN] No Makefile in $src_dir (skipping patch)."
  fi

  echo "[BUILD] Running make in $src_dir..."
  make clean >/dev/null 2>&1 || true
  if ! make >/dev/null 2>&1; then
    echo "[BUILD] make failed in $src_dir. Restoring Makefile if backed up and aborting."
    if [ -f Makefile.bak ]; then mv -f Makefile.bak Makefile; fi
    popd >/dev/null
    return 1
  fi
  echo "[BUILD] make completed."

  if [ -f Makefile.bak ]; then mv -f Makefile.bak Makefile; fi

  # refactor run command code - Apan 
  # wrap the code in this function into a new function run_single_cmd_wrapper()
  # insert call to run_single_cmd_wrapper() in the triply nested at line: 179
  # make sure output file/directories from each variant is distinguishable 
  # mkdir -p "$RESULTS_DIR/$bench" # maybe move this before the triple-nested loop

# Begin new function
  local has_any=0
  for variant in small large; do
    if [ -f "runme_${variant}.sh" ]; then has_any=1; fi
  done
  if [ "$has_any" -eq 0 ]; then
    echo "[WARN] neither runme_small.sh nor runme_large.sh found in $src_dir. Skipping."
    popd >/dev/null
    return 1
  fi

  for variant in small large; do
    local runme_file="runme_${variant}.sh"
    if [ ! -f "$runme_file" ]; then continue; fi

    mapfile -t lines < <(grep -v '^\s*#' "$runme_file" | sed -E '/^\s*$/d' || true)
    if [ ${#lines[@]} -eq 0 ]; then
      echo "[WARN] $runme_file contains no executable lines; skipping."
      continue
    fi

    for raw_cmd in "${lines[@]}"; do
      cmd=$(echo "$raw_cmd" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')

      # -------------------------------
      # Determine optional meaningful suffix
      # -------------------------------
      case "$cmd" in
        *-s*) suffix="smoothing" ;;
        *-e*) suffix="edges" ;;
        *-c*) suffix="corners" ;;
        *-i*) suffix="inverse" ;;
        *) suffix="" ;;
      esac

      bench_variant="${bench}_${variant}"
      if [ -n "$suffix" ]; then
        bench_variant="${bench_variant}_${suffix}"
      fi

      run_single_cmd "$bench" "$src_dir" "$cmd" "$variant" "$bench_variant" # "$build_variant"
    done
  done
# End new function

  popd >/dev/null

  echo "[DONE] Completed benchmark: $bench"
  return 0
}

# -------------------------
# MAIN: iterate over BENCH_LIST
# -------------------------
mkdir -p "$RESULTS_DIR"

for bench in "${BENCH_LIST[@]}"; do
  run_benchmark_dynamic "$bench" || { echo "[ERROR] Benchmark $bench failed — stopping."; exit 1; }
done

echo "==========================================="
echo "ALL BENCHMARKS COMPLETED!"
echo "Results are under: $RESULTS_DIR"
echo "==========================================="
