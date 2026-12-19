#!/usr/bin/env bash
# Compiles the standard library's seven crates with the bootstrapped compiler, through
# upstream's Bazel rules. Only the "code" output group is built, so no proof is checked.
#
# Needs Bazelisk on the PATH as `bazel`; the checkout's .bazelversion selects Bazel 9.3.1.
set -euo pipefail
WORK=${1:-$HOME/rattle}

source "$HOME/.cargo/env"
cd "$WORK/rattle"
bazel build --output_groups=code //library/{core,os,access,heap,global,alloc,std}
