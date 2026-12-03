#!/usr/bin/env bash
# DevOps Lab runner: practise the 300 problems on your own machine.
#
#   ./lab.sh list [topic-words]     list problems (optionally filter by topic or title)
#   ./lab.sh show   <slug|number>   print the task, checks and hints
#   ./lab.sh start  <slug|number>   fresh home folder + a bash shell inside it
#   ./lab.sh reset  <slug|number>   wipe your work and start the problem again
#   ./lab.sh check  <slug|number>   show the checks; runs checks/<slug>.sh if you wrote one
#   ./lab.sh docker <slug|number>   same as start, but inside a throwaway Docker container
#   ./lab.sh random [1|2|3]         pick a random problem (optionally by level)
#
# Work folders live in $LAB_ROOT (default: ~/.devops-lab). Nothing outside it is touched.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ROOT="${LAB_ROOT:-$HOME/.devops-lab}"

die() { echo "error: $*" >&2; exit 1; }

INDEX="$HERE/problems.tsv"   # number  slug  level  topic  title  folder
find_dir() {  # slug or number -> problem folder
  local key="$1" rel
  if [[ "$key" =~ ^[0-9]+$ ]]; then key=$(printf '%03d' "$((10#$key))"); rel=$(awk -F'\t' -v k="$key" '$1==k{print $6}' "$INDEX")
  else rel=$(awk -F'\t' -v k="$key" '$2==k{print $6}' "$INDEX"); fi
  [ -n "$rel" ] || die "no problem '$1' (try ./lab.sh list)"
  echo "$HERE/$rel"
}
slug_of() { basename "$1" | sed 's/^[0-9]* - //'; }

setup_home() {  # dir -> fresh home path
  local dir="$1" slug home; slug=$(slug_of "$dir"); home="$LAB_ROOT/$slug/home"
  case "$home" in "$LAB_ROOT"/*) ;; *) die "unsafe path";; esac
  rm -rf "$LAB_ROOT/$slug"; mkdir -p "$home"
  bash "$dir/setup.sh" "$home" >/dev/null
  echo "$home"
}

cmd="${1:-help}"; shift || true
case "$cmd" in
  list)
    awk -F'\t' -v f="$(echo "$*" | tr '[:upper:]' '[:lower:]')" \
      'f=="" || index(tolower($0), f) { printf "%-4s %-8s %-28s %-40s %s\n", $1, $3, $4, $2, $5 }' "$INDEX" ;;
  show)  d=$(find_dir "${1:?slug}"); cat "$d/README.md" ;;
  start|reset)
    d=$(find_dir "${1:?slug}"); slug=$(slug_of "$d"); home=$(setup_home "$d")
    echo "== $(head -1 "$d/README.md" | sed 's/^# //')"
    sed -n '/^## Task/,/^## Checks/p' "$d/README.md" | sed '1d;$d'
    echo "== Checks:"; sed -n '/^## Checks/,/^## /p' "$d/README.md" | grep '^- \[ \]' | sed 's/^- \[ \] /  - /'
    echo "== Your home folder: $home   (type 'exit' when done; './lab.sh check $slug' to review)"
    rc="$LAB_ROOT/$slug/.labrc"
    printf 'export HOME=%q\ncd "$HOME"\nPS1="[lab:%s] \\w \\$ "\n[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc" || true\n' "$home" "$slug" > "$rc"
    HOME="$home" bash --rcfile "$rc" -i ;;
  check)
    d=$(find_dir "${1:?slug}"); slug=$(slug_of "$d"); home="$LAB_ROOT/$slug/home"
    [ -d "$home" ] || die "start the problem first: ./lab.sh start $slug"
    if [ -x "$HERE/checks/$slug.sh" ]; then (cd "$home" && HOME="$home" "$HERE/checks/$slug.sh"); else
      echo "No automatic check for '$slug' yet. Check these yourself in $home:"
      sed -n '/^## Checks/,/^## /p' "$d/README.md" | grep '^- \[ \]' | sed 's/^- \[ \] /  - /'
      echo "(Write checks/$slug.sh to make this automatic. See checks/create-project-skeleton.sh.)"
    fi ;;
  docker)
    d=$(find_dir "${1:?slug}"); slug=$(slug_of "$d")
    command -v docker >/dev/null || die "docker is not installed"
    docker image inspect devops-lab >/dev/null 2>&1 || docker build -t devops-lab "$HERE"
    rel="${d#"$HERE"/}"
    docker run --rm -it --network none --memory 256m --pids-limit 128 --cpus 1 \
      -v "$HERE":/lab:ro devops-lab bash -c "bash '/lab/$rel/setup.sh' /tmp/home >/dev/null && cd /tmp/home && echo 'Task: /lab/$rel/README.md' && exec bash -l" ;;
  random)
    awk -F'\t' -v l="${1:-}" 'l=="" || $3=="Level " l {print $1"  "$2"  ("$3")  "$5}' "$INDEX" | shuf -n1 ;;
  *) sed -n '2,13p' "$0" ;;
esac
