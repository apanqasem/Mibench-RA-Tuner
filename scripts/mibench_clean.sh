#!/bin/bash 

path=$1

pushd $path > /dev/null
rm -rf *.bc *.s *_opt output* 
popd > /dev/null




