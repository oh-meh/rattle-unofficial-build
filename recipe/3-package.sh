#!/usr/bin/env bash
# Packs the compiler, the library's compiled crates, and the licenses and notices that
# upstream's bootstrap/notices.sh collects, into one archive with a checksum beside it.
set -euo pipefail
WORK=${1:-$HOME/rattle}
OUT=${2:-$PWD/out}
HERE=$(cd "$(dirname "$0")" && pwd)

source "$HOME/.cargo/env"
commit=$(git -C "$WORK" rev-parse HEAD)
name=rattle-${commit:0:7}-x86_64-linux

# Upstream's script asks crates.io for each crate by exact version. serde_core 1.0.229,
# which the lock file pins, has since been yanked, so that lookup fails. This copy of the
# script falls back to the manifest that Cargo already unpacked for the bootstrap.
# Nothing else differs, and the copy is removed afterwards.
cd "$WORK/rattle"
python3 - <<'PY'
source = open("bootstrap/notices.sh").read()
old = '''    grep -o "[^\\"]*/$1-$2/Cargo.toml")'''
new = '''    grep -o "[^\\"]*/$1-$2/Cargo.toml" || ls "$HOME"/.cargo/registry/src/*/"$1-$2"/Cargo.toml)'''
assert source.count(old) == 1
open("bootstrap/notices-local.sh", "w").write(source.replace(old, new))
PY
bash bootstrap/notices-local.sh
rm bootstrap/notices-local.sh

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/rattle/bin" "$stage/rattle/lib" "$OUT"
install -m 755 build/rattle "$stage/rattle/bin/rattle"
for crate in core os access heap global alloc std; do
  # .rti and .rtc are the crate's interfaces, .rtb its MIR, .rtg its exports and .rto its
  # machine code. .rts is the name under which `rattle build` looks for that code.
  for extension in rti rtc rtb rtg rto; do
    install -m 644 "bazel-bin/library/$crate/$crate.$extension" "$stage/rattle/lib/$crate.$extension"
  done
  ln -s "$crate.rto" "$stage/rattle/lib/$crate.rts"
done
cp -r build/notices "$stage/rattle/notices"
install -m 644 "$WORK/LICENSE" "$stage/rattle/LICENSE"
install -m 644 "$HERE/README-in-archive.md" "$stage/rattle/README.md"

tar --sort=name --owner=0 --group=0 --numeric-owner --mode=go-w --mtime="$(git -C "$WORK" log -1 --format=%cI)" \
  -C "$stage" -cf - rattle | gzip -n -9 > "$OUT/$name.tar.gz"
(cd "$OUT" && sha256sum "$name.tar.gz" | tee "$name.tar.gz.sha256")
sha256sum "$stage/rattle/bin/rattle"
