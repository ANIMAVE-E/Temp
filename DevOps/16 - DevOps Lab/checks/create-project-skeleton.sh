#!/usr/bin/env bash
# Example automatic check. Runs inside the problem's home folder.
# Pattern: one line per check from the problem's README; print PASS/FAIL; exit 0 only if all pass.
pass=0; total=0
ok() { total=$((total+1)); if eval "$2"; then pass=$((pass+1)); echo "PASS  $1"; else echo "FAIL  $1"; fi; }

ok '`webapp/config` is a directory'       '[ -d webapp/config ]'
ok '`webapp/logs` is a directory'         '[ -d webapp/logs ]'
ok '`webapp/src` is a directory'          '[ -d webapp/src ]'
ok '`webapp/src/main.py` is an empty file' '[ -f webapp/src/main.py ] && [ ! -s webapp/src/main.py ]'
ok '`webapp/README.md` is an empty file'  '[ -f webapp/README.md ] && [ ! -s webapp/README.md ]'
ok '`notes.txt` is still there'           '[ -f notes.txt ]'

echo "$pass/$total checks passed"
[ "$pass" -eq "$total" ]
