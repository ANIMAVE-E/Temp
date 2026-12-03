// Builds the ONE bash script that a sandbox runs for every Run / File / Check / Submit.
// Same idea as the site: fresh box -> starting files -> replay history (quiet) -> do the action -> print a meta trailer.
'use strict';
const fs = require('fs');
const path = require('path');

const HOME = '/tmp/home';
const META = '__LAB_META__';          // marks the start of the machine-readable trailer
const CHK = '__LAB_CHECK__';          // one line per check result

const b64 = s => Buffer.from(String(s), 'utf8').toString('base64');

// setup.sh from problems/<topic>/<n - slug>/setup.sh (it accepts the home dir as $1)
function setupBody(setupPath) {
  return fs.readFileSync(setupPath, 'utf8').replace(/\r\n/g, '\n');
}

function prelude(setupPath) {
  return [
    '#!/bin/bash',
    // In a real sandbox the box is brand new, so /tmp/home is empty. In EXECUTOR=local the runner passes a fresh temp dir.
    `H="\${LAB_HOME:-${HOME}}"`,
    'rm -rf "$H" 2>/dev/null; mkdir -p "$H"',
    'export HOME="$H"',
    // 1) starting files. Run the problem's setup.sh quietly.
    `printf '%s' '${b64(setupBody(setupPath))}' | base64 -d > /tmp/.lab_setup.sh`,
    'bash /tmp/.lab_setup.sh "$H" >/dev/null 2>&1; rm -f /tmp/.lab_setup.sh',
    'cd "$H"',
    // 2) "exit" must not kill the script, or we lose the trailer. Bash lets a function shadow the builtin.
    'exit() { return "${1:-0}"; }',
    'logout() { return 0; }',
    // helper to run one base64 command in the CURRENT shell (so cd / export / functions persist)
    '__lab_eval() { eval "$(printf %s "$1" | base64 -d)"; }',
  ];
}

function replay(history) {
  // old output is thrown away; stdin is closed so `read` never waits
  return history.map(c => `__lab_eval '${b64(c)}' </dev/null >/dev/null 2>&1`);
}

function trailer() {
  // exit code, cwd, then the file tree (path, type, mode, size), capped at 500 rows
  return [
    `printf '\\n${META}\\t%s\\t%s\\n' "$__rc" "$PWD"`,
    'cd "$H" 2>/dev/null && find . -mindepth 1 -printf \'%P\\t%y\\t%m\\t%s\\n\' 2>/dev/null | head -501',
  ];
}

// RUN: replay, then the new command with its output (stdout + stderr merged, like the site)
function runScript({ setupPath, history, command }) {
  return [...prelude(setupPath), ...replay(history),
    `__lab_eval '${b64(command)}' </dev/null 2>&1; __rc=$?`, ...trailer()].join('\n') + '\n';
}

// FILE: replay, then print one file (path is relative to home)
function fileScript({ setupPath, history, filePath }) {
  return [...prelude(setupPath), ...replay(history),
    'cd "$H"',
    `__f=$(printf %s '${b64(filePath)}' | base64 -d)`,
    'if [ -f "$__f" ]; then cat -- "$__f"; __rc=0; else __rc=44; fi', ...trailer()].join('\n') + '\n';
}

// CHECK / SUBMIT: replay, then each check in a subshell from $HOME. Checks never see the user's output.
function checkScript({ setupPath, history, checks }) {
  const lines = checks.map((c, i) =>
    `if ( cd "$H" && __lab_eval '${b64(c.test)}' ) </dev/null >/dev/null 2>&1; then echo "${CHK}\t${i}\t1"; else echo "${CHK}\t${i}\t0"; fi`);
  return [...prelude(setupPath), ...replay(history), 'cd "$H"', ...lines, '__rc=0', ...trailer()].join('\n') + '\n';
}

// ---------- parse what the sandbox printed ----------
function cap(text, max = 16000) {
  const bytes = Buffer.byteLength(text);
  if (text.length <= max) return { text, bytes, truncated: false };
  const half = Math.floor(max / 2);
  return { text: text.slice(0, half) + '\n...\n' + text.slice(-half), bytes, truncated: true };
}

function parse(stdout) {
  const i = stdout.lastIndexOf('\n' + META + '\t');
  if (i < 0) return { body: stdout, exitCode: null, cwd: HOME, tree: [], treeTruncated: false, broken: true };
  const body = stdout.slice(0, i);
  const rest = stdout.slice(i + 1).split('\n');
  const [, rc, cwd] = rest[0].split('\t');
  let rows = rest.slice(1).filter(Boolean);
  const treeTruncated = rows.length > 500; rows = rows.slice(0, 500);
  const T = { f: 'file', d: 'dir', l: 'link' };
  const tree = rows.map(r => { const [p, y, m, s] = r.split('\t'); return { path: p, type: T[y] || y, mode: m, size: +s }; })
    .sort((a, b) => a.path.localeCompare(b.path));
  return { body, exitCode: rc === '' ? null : +rc, cwd, tree, treeTruncated, broken: false };
}

function parseChecks(body, checks) {
  const got = {};
  for (const l of body.split('\n')) { const p = l.split('\t'); if (p[0] === CHK) got[+p[1]] = p[2] === '1'; }
  const results = checks.map((c, i) => ({ label: c.label, passed: !!got[i] }));
  return { results, passedCount: results.filter(r => r.passed).length, totalCount: results.length };
}

module.exports = { HOME, runScript, fileScript, checkScript, parse, parseChecks, cap };
