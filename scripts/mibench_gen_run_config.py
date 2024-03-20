import sys

input_filename=sys.argv[1]

with open(input_filename, "r", newline='') as infile, open("xen_config.sh", "w", newline='') as outfile:
   data = infile.readlines()
   commands = len(data) - 1
   i = 0
   for line in data:
       tokens = line.split()
       if len(tokens):
           if tokens[0] == "#!/bin/sh":
               outfile.write(line)
               outfile.write("N=" + str(commands) + "\n")
           else:
               prog = tokens[0]
               new_prog = prog + "_opt"
               new_command = line.replace(prog,new_prog)
               new_command = new_command.strip()
               outfile.write("commands[" + str(i) + "]=\"" + new_command + "\"\n")
               i = i + 1
