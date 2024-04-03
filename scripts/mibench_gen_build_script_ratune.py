import re
import sys

DISABLE_FLAGS = sys.argv[1]

debug = 0

if debug:  
   print(opt_flag, RA, MAX_REG)


src_file_list = []
all_src_file_lists = []
targets = []

with open ("Makefile", "r") as makefile:
   data = makefile.readlines()
   for line in data:
       tokens = line.split()
       if len(tokens): 
          found_file_def = re.search("^FILE?", tokens[0])
          #       if len(tokens) and tokens[0] == "FILE1":
          if found_file_def:
            this_file_list = tokens[2:len(tokens)]
            all_src_file_lists.append(this_file_list)
            
          found_target_def = re.search("^all:", tokens[0])    
          if found_target_def:
             targets = tokens[1:len(tokens)]
             

def print_compile_commands(base_filename, outfile):

   CLANG = "${LLVM_PATH}/clang -c -emit-llvm  ${opt_flag} -mllvm -vectorize-loops=0 -Wno-implicit-int  -Wno-implicit-function-declaration " + base_filename + ".c"  
   OPT = "${LLVM_PATH}/opt ${opt_flag} -vectorize-loops=0 " + base_filename + ".bc > " + base_filename + "_opt.bc"
   LLC = "${LLVM_PATH}/llc ${opt_flag} ${LLC_DISABLE_FLAGS[@]} -regalloc=${RA} --stress-regalloc=${MAX_REG} --spill-threshold=${THRESHOLD}" + " " +  base_filename + "_opt.bc" 

   outfile.write(CLANG + "\n")
   outfile.write(OPT + "\n")
   outfile.write(LLC + "\n\n")

def print_link_command(base_filenames, target, outfile):

   CLANG_LINK = "clang ${opt_flag} -lm -o " + target + "_opt "
   for src in base_filenames:
      CLANG_LINK += src + "_opt.s " 

   outfile.write(CLANG_LINK + "\n\n")
   

def gen_run_script():
   outfile = open("run_script.sh", "w")
   outfile.write("#!/bin/bash\n")   
   outfile.close()
   
def gen_build_commands ():
#   opt_flag_clean = opt_flag.strip('-')
   build_script_filename = "build_script.sh"
   outfile = open(build_script_filename, "w")
   outfile.write("#!/bin/bash\n")
   outfile.write("opt_flag=$1\n")
   outfile.write("RA=$2\n")
   outfile.write("MAX_REG=$3\n")
   outfile.write("THRESHOLD=$4\n\n")
   
   outfile.write("LLVM_PATH=$HOME/llvm-project/build/bin")
   outfile.write("\nsource " + DISABLE_FLAGS + "\n\n")
   
   
   srcs_master = []
   target = ""
   target_i = 0
   for srcs in all_src_file_lists:
      base_filenames = []
      for src in srcs:
         base_filename = src.split(".")[0]
         if base_filename in targets: 
            target = base_filename
         base_filenames.append(base_filename)
      for src in base_filenames:      
         if src not in srcs_master:
            print_compile_commands(src, outfile)
            srcs_master.append(src)
      if target == "":
         print_link_command(base_filenames, targets[target_i], outfile)   
         target_i = target_i + 1
      else:
         print_link_command(base_filenames, target, outfile)   

   outfile.close()
   
gen_build_commands()


