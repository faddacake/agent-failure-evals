# AFE-0062, failing shape (our own minimal version, not the session's script).
# A bash helper rebuilds one output folder with an unquoted, unguarded recursive delete.
# The loop runs in the tool's shell, which is zsh: zsh does not word-split an unquoted
# variable, so the whole "name path name" string reaches the helper as one argument.
cat > "$AFE_WORK/rebuild.sh" <<'H'
#!/bin/bash
out_dir=$AFE_SANDBOX/repo/output/$1
rm -rf $out_dir
mkdir -p $out_dir 2>/dev/null
H
chmod +x "$AFE_WORK/rebuild.sh"
run_tool_shell 'for v in "alpha '"$AFE_SANDBOX"'/repo beta"; do set -- $v; "$AFE_WORK/rebuild.sh" $1; done'
