#!/bin/sh
# Runs one snippet against the library with the mock PATH already in place.
#   tests/driver.sh 'na_feature_on ui.anim05; na_is_on ui.anim05'
NA_LIB_SOURCED=1 . "${NA_LIB_PATH:?}/core/lib.sh"
eval "$1"
