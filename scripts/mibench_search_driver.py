import sys
import subprocess
import csv          # logfiles 
import random

debug = 0

if len(sys.argv) < 6:
    print("\nusage: ")
    print("     python3 mibench_search_driver.py search_algm max_iters name_of_search_space_file\n")
    exit()

search = str(sys.argv[1])
max_iters = int(sys.argv[2])
ss_filename = str(sys.argv[3]) 
bench_path = str(sys.argv[4]) 
reps = str(sys.argv[5]) 
# search-point Evaluation Configuration 
next_eval_point_filename="llc_disable_flags.sh"

run_script="./mibench_run_script.sh"
build_script="./mibench_build_script.sh"
clean_script="./mibench_clean.sh"
bench_name = bench_path.split("/")[-1] 

opt_flags = "-O1"
opt_flags_clean = opt_flags.strip('-')
RA = "basic"
max_reg = 3

csv_log_filename = bench_name + "_" + search + "_" + str(max_iters) + "_" + opt_flags_clean + "_" + RA + "_" + str(max_reg) + ".csv"


def print_encoded_search_point(point):
    for i in range(len(point)):
        print(point[i].val, " ", end="")
    print()


def print_search_point_for_eval(point, ss):
    index = 0
    next_eval_point_file = open(next_eval_point_filename, "w")
    for i in range(len(point)):
        if point[i]:
            print_str = "LLC_DISABLE_FLAGS[" +  str(index) + "]=\"" + ss[i].flag_name + "\"\n"
            next_eval_point_file.write(print_str)
            index = index + 1
    next_eval_point_file.close()
    
def eval_search_point():
    obj_metric = subprocess.check_output([run_script, bench_path, reps],
                                         text=True)
    return obj_metric

def build_bench_with_search_point():
    if [ bench_name == "basicmath" ]:
        val = subprocess.check_output([build_script, bench_path, opt_flags, RA, str(4), str(0.0)],
                                      text=True)
    else: 
        val = subprocess.check_output([build_script, bench_path, opt_flags, RA, str(max_reg), str(0.0)],
                                      text=True)
    return val 


def clean():
        val = subprocess.check_output([clean_script, bench_path],
                                      text=True)
    

def log_search_results(log_filename, data, meta_data):
    with open(log_filename, 'w', newline='') as logfile: 
        csv_writer = csv.writer(logfile, delimiter=',')
        header_row = []
        for i in range(len(meta_data)): 
          header_row.append(meta_data[i].flag_name)
        csv_writer.writerow(header_row)
        row = []
        for i in range(len(data)):
            row = data[i].search_point
            row.append(data[i].obj_metric)
            csv_writer.writerow(row) 
        

def random_search(ss, max_iters):    
    search_data = []
    for i in range(max_iters):
        point = []
        for j in range(len(ss)):
            val = random.randint(0, 1)
            point.append(val)
        print_search_point_for_eval(point, ss)
        clean()
        ret_val = str(build_bench_with_search_point())
        obj_metric = float(eval_search_point())
        search_data.append(search_data_row(point, obj_metric))
    return search_data
                           
# search space definiion 
class opt_flag:
    def __init__(self, flag_name, val):
        self.flag_name = flag_name
        self.val = val

class search_point: 
    def __init__(self, vals):
        self.vals = vals

class search_data_row:
    def __init__(self, search_point, obj_metric):
        self.search_point = search_point
        self.obj_metric = obj_metric
        
# builid search space from file 
ss_file = open(ss_filename, "r")
ss = []
for flag in ss_file:
    ss.append(opt_flag(flag.rstrip(), True))

if search == "random":
    search_data = random_search(ss, max_iters)
    log_search_results(csv_log_filename, search_data, ss)
        

if debug:
    for point in ss:
        print("Flag Name: ", point.flag_name) 
        print("Flag Value: ", point.val) 


    
