# Error Handling

*Bash › 17: Best Practices*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/error-handling

A script that fails silently is worse than one that crashes. Handling errors means saying what went wrong, tidying up and exiting with a code that means something.

---

## 1. The Three Parts

![A failure reported cleaned up and exited with a code](../images/error-handling/1785574693999-928217015.png)

```bash
die() {
    echo "Error: $*" >&2
    exit 1
}

[[ -f "$config" ]] || die "config not found: $config"
```

One small helper covers most cases. Errors go to stderr and the exit code is non-zero, which is what any caller expects.

---

## 2. Start With Strict Mode

```bash
#!/bin/bash
set -euo pipefail
```

This handles every failure you did not think about. Explicit checks then go on the steps where you want a better message than the default.

---

## 3. A Real-Life Analogy

A machine that stops and shows which part jammed.

One that stops with a blank screen is technically safe and useless. The message is what turns a two hour investigation into a two minute fix.

---

## 4. Clean Up on the Way Out

```bash
tmpdir=$(mktemp -d)
cleanup() {
    rm -rf "$tmpdir"
}
trap cleanup EXIT
```

An `EXIT` trap runs on success, on failure and on `Ctrl-C`. Cleanup written at the bottom of the script only runs when nothing goes wrong, which is the case that needed it least.

---

## 5. Report Where It Failed

```bash
set -E
trap 'echo "Failed at line $LINENO: $BASH_COMMAND" >&2' ERR
```

An `ERR` trap fires on any failing command and can print the line and the command itself. `set -E` makes it apply inside functions too.

---

## 6. Retrying

```bash
retry() {
    local n=0 max=3 delay=2
    until "$@"; do
        (( ++n >= max )) && return 1
        echo "Attempt $n failed, retrying in ${delay}s" >&2
        sleep "$delay"
        (( delay *= 2 ))
    done
}

retry curl -fsSL "$url" -o output.json
```

Network calls fail for reasons that go away. Retrying with a growing delay handles that without hammering the other end.

---

## 7. Validate Up Front

```bash
check_deps() {
    local missing=()
    for cmd in curl jq aws; do
        command -v "$cmd" >/dev/null || missing+=("$cmd")
    done
    (( ${#missing[@]} == 0 )) || die "missing commands: ${missing[*]}"
}

check_deps
```

Checking everything at the start means the script fails before it has changed anything. Discovering a missing tool halfway through leaves the system in a state nobody planned for.

---

