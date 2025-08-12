#!/bin/bash

path=$1
OPT_FLAG=$2
RA=$3
MAX_REG=$4
THRESH=$5

pushd $path > /dev/null
./build_script.sh ${OPT_FLAG} ${RA} ${MAX_REG} ${THRESH} 2> /dev/null
popd > /dev/null

echo 0.0
