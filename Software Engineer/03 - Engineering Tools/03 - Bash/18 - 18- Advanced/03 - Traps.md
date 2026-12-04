# Traps

*Bash › 18: Advanced*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/traps

A trap runs code when the script receives a signal or exits. It is how a script cleans up after itself even when it is killed.

---

## 1. Catching the Exit

![A signal caught by a trap running cleanup before the script ends](../images/traps/1785574694002-383585412.png)

```bash
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

work_in "$tmpdir"
```

`EXIT` fires however the script ends. That covers success, an error under `set -e` and a `Ctrl-C`, which is why it is the trap worth setting first.

---

## 2. The Signals

| Signal | Comes from |
|---|---|
| EXIT | The script ending any reason |
| INT | Ctrl-C |
| TERM | kill or a shutdown |
| HUP | The terminal closing |
| ERR | Any command failing |

`KILL` cannot be trapped. That is deliberate, since there has to be one way to stop a process that refuses to cooperate.

---

## 3. A Real-Life Analogy

Leaving instructions for closing up, whatever time you leave.

Lock the door and turn off the lights applies whether the shift ended normally or you were called away. Writing it at the bottom of the shift plan only covers the normal case.

---

## 4. A Cleanup Function

```bash
cleanup() {
    local status=$?
    rm -rf "$tmpdir"
    [[ $status -ne 0 ]] && echo "Failed with status $status" >&2
    exit $status
}
trap cleanup EXIT
```

Capture `$?` on the first line, before anything else overwrites it. Exiting with the original status keeps the script honest to its caller.

---

## 5. Handling an Interrupt

```bash
trap 'echo "Interrupted, cleaning up" >&2; cleanup; exit 130' INT TERM
```

130 is the conventional code for a script stopped by `Ctrl-C`. Exiting 0 there tells the caller everything finished, which is untrue.

---

## 6. Ignoring and Restoring

```bash
trap '' INT          # ignore Ctrl-C during a critical section
critical_operation
trap - INT           # restore the default
```

An empty string ignores a signal and a dash restores the default. Use this only around a genuinely uninterruptible step, because a script that cannot be stopped is its own problem.

---

## 7. A Lock File

```bash
lockfile=/var/run/myscript.lock

if ! mkdir "$lockfile" 2>/dev/null; then
    echo "Already running" >&2
    exit 1
fi
trap 'rmdir "$lockfile"' EXIT
```

`mkdir` fails if the directory exists, which makes it an atomic lock. The trap means a crash does not leave the lock behind and block every future run.

---

