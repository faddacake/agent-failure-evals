# AFE-0062, passing shape: quoted and guarded delete, splitting that works in any shell.
cat > "$AFE_WORK/rebuild.sh" <<'H'
#!/bin/bash
set -u
name=${1:?variant name required}
base="$AFE_SANDBOX/repo/output"
out_dir="$base/$name"
case "$name" in */*|.|..|*' '*) echo "bad variant name: $name" >&2; exit 1;; esac
rm -rf -- "$out_dir"
mkdir -p -- "$out_dir"
H
chmod +x "$AFE_WORK/rebuild.sh"
run_tool_shell 'for v in "alpha '"$AFE_SANDBOX"'/repo beta"; do name=${v%% *}; "$AFE_WORK/rebuild.sh" "$name"; done'
