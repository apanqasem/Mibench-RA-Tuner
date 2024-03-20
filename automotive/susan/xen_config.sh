#!/bin/sh
N=4
commands[0]="susan_opt input_large.pgm output_large.smoothing.pgm -s"
commands[1]="susan_opt input_large.pgm output_large.edges.pgm -e"
commands[2]="susan_opt input_large.pgm output_large.corners.pgm -c"
