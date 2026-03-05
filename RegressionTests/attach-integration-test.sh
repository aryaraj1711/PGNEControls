#!/bin/bash

BUILDER_IMAGE=${1:-regression-server:1.0}
echo Attaching to $BUILDER_IMAGE
docker run -it --rm -v $PWD:/`basename $PWD` -w /`basename $PWD` $BUILDER_IMAGE bash
