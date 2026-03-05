#!/bin/bash
cd ~/SYNCConnect/lite/out
a=$(ldd sgl.hex | grep "not found" | wc -l)
a+=$(ldd dccp | grep "not found" | wc -l)
echo a
exit 0