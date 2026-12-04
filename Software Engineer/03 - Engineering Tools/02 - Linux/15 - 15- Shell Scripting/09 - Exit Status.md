# Exit Status

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/exit-status

Every command returns a number when it finishes. Zero means success and anything else means failure. All shell error handling is built on this.

---

## 1. Checking the Last Command

![Zero meaning success and any other value meaning failure](../images/exit-status/1785569601816-418579756.png)

```bash
ls /tmp
echo $?        # 0

ls /nonexistent
echo $?        # 2
```

`$?` holds the status of the command that just finished. It changes with every command, so capture it immediately if you need it.

Zero for success is backwards from most languages and it is deliberate. There is one way to succeed and many ways to fail, so the non-zero values can distinguish between them.

---

## 2. Setting It in Your Script

```bash
if [ ! -f "$1" ]; then
    echo "File not found" >&2
    exit 1
fi

exit 0        # explicit success
```

A script that exits without a status returns the status of its last command, which is usually not what you meant. Be explicit.

---

## 3. Chaining On Success or Failure

```bash
make && make install         # only install if make succeeded
command || echo "failed"     # only print if it failed
mkdir -p dir && cd dir       # only enter if it exists now
```

`&&` runs the next command only on success and `||` only on failure. This is the shortest form of error handling and it covers a lot of ground.

---

## 4. A Real-Life Analogy

A delivery receipt.

Signed means delivered. A code on the slip says why not otherwise. The recipient does not have to read the whole package to know what happened.

---

## 5. Common Values

| Status | Usually means |
|---|---|
| 0 | Success |
| 1 | General error |
| 2 | Misuse such as a bad argument |
| 126 | Found but not executable |
| 127 | Command not found |
| 130 | Interrupted with Ctrl-C |

`127` is worth recognising. It means the command name was wrong or it is not in `PATH`, rather than that the command itself failed.

---

## 6. Failing Fast

```bash
#!/bin/bash
set -euo pipefail
```

Three settings that every serious script should have.

- **-e** exits as soon as any command fails.
- **-u** treats an unset variable as an error rather than an empty string.
- **-o pipefail** makes a pipeline fail if any stage fails, not just the last one.

Without these a script keeps running after a failure and does the rest of its work on bad data, which is usually worse than stopping.

---

## 7. Cleaning Up on Exit

```bash
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

# work in $tmpdir, it is removed however the script ends
```

`trap ... EXIT` runs on any exit, including an error or an interrupt. It is the reliable way to remove temporary files, and it is far better than a cleanup line at the bottom that never runs when something fails.

---

