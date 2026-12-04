# exit

*Bash › 13: Exit Status*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/exit

`exit` ends a script and hands a number back to whoever ran it. That number is the only thing an automated caller can see.

---

## 1. Zero Means Success

![A script ending with zero on success and non-zero on failure](../images/exit/1785574688670-350486115.png)

```bash
exit 0        # everything worked
exit 1        # something went wrong
exit          # uses the last command's status
```

This is backwards from most programming, where zero is falsy. In a shell, zero is the one way to succeed and every other number is a distinct way to fail.

---

## 2. Why the Convention Exists

A command can succeed in exactly one way and fail in many. Reserving zero for success leaves 255 values to describe what went wrong.

```bash
exit 1        # general error
exit 2        # bad usage
exit 3        # config missing
exit 4        # network unreachable
```

Document the codes in a comment at the top. Anyone writing a wrapper around your script will need them.

---

## 3. A Real-Life Analogy

A form that comes back either approved or with a rejection code.

Approved needs no explanation. Rejected does, and the code tells you which desk to go to next.

---

## 4. The Range Is 0 to 255

```bash
exit 256        # becomes 0, which reads as success
exit -1         # becomes 255
```

Values wrap. `exit 256` reporting success is a genuinely nasty bug, so keep codes small.

---

## 5. Where to Put It

```bash
if [[ ! -f "$config" ]]; then
    echo "Config not found: $config" >&2
    exit 1
fi

echo "Done"
exit 0
```

Fail early and fail loudly. A script that carries on after a missing config produces damage further down that is much harder to trace.

---

## 6. exit Against return

```bash
check() {
    [[ -f "$1" ]] || return 1        # tell the caller
}

check "$file" || exit 1              # the caller decides to stop
```

`exit` inside a function kills the whole script. That is almost never what a helper function should do, so use `return` and let the caller decide.

---

## 7. Reserved Codes

| Code | Meaning |
|---|---|
| 0 | Success |
| 1 | General error |
| 2 | Misuse of a shell builtin |
| 126 | Found but not executable |
| 127 | Command not found |
| 130 | Interrupted with Ctrl-C |

Seeing 127 from a script almost always means a typo in a command name or a missing tool on the machine.

---

