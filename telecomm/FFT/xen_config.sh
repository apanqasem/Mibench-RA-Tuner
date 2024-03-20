#!/bin/sh
N=2
commands[0]="fft_opt 8 32768 > output_large.txt"
commands[1]="fft_opt 8 32768 -i > output_large.inv.txt"
