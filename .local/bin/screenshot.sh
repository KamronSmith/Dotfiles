#!/usr/bin/env bash
pushd ~/Pictures/Screenshots/
grim -g "$(slurp)" name.jpg
popd
