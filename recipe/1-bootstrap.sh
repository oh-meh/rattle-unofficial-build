#!/usr/bin/env bash
# Builds the Rattle compiler from source with upstream's own bootstrap, unmodified.
# Run as an ordinary user on x86-64 Ubuntu 24.04 with AVX2. The release was built on
# 16 shared cores with 30 GiB of memory and 48 GiB of swap, and took 5 hours 42 minutes.
#
# Needs: build-essential git curl python3, and rustup (https://rustup.rs). The checkout's
# antt/rust-toolchain.toml selects the Rust toolchain (nightly-2026-08-15).
set -euo pipefail
COMMIT=3237c1496bb7566637d2bacf51c67d8c984d4e56
WORK=${1:-$HOME/rattle}

source "$HOME/.cargo/env"
[ -d "$WORK/.git" ] || git clone https://github.com/anthropics/rattle.git "$WORK"
git -C "$WORK" checkout --detach "$COMMIT"
[ -z "$(git -C "$WORK" status --porcelain)" ] || { echo "the checkout has local changes"; exit 1; }

(cd "$WORK/antt" && rustup target add x86_64-unknown-linux-musl)
cd "$WORK/rattle"
./bootstrap.sh
sha256sum build/rattle
