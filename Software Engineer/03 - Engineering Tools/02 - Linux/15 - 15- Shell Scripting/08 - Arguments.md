# Arguments

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/arguments

Arguments are what turn a script into something reusable. The same code runs against a different file because the filename came from outside.

---

## 1. The Positional Parameters

![How a command line maps onto the positional parameters](../images/arguments/1785569601816-884950006.png)

```bash
./backup.sh /data /mnt/backup

# inside the script
$0    # ./backup.sh
$1    # /data
$2    # /mnt/backup
$#    # 2
$@    # all of them
```

`$0` is the script itself, which is why it is used in usage messages.

---

## 2. Checking the Count First

```bash
if [ $# -ne 2 ]; then
    echo "Usage: $0 <source> <destination>" >&2
    exit 1
fi
```

Every script that takes arguments should start with this. Without it, a missing argument becomes an empty variable and the script does something unintended with a path like `/`.

---

## 3. Quote $@

```bash
process "$@"      # each argument stays separate
process $@        # splits on spaces, breaks on filenames with spaces
process "$*"      # joins everything into one argument
```

`"$@"` is the one you want in nearly every case. It expands to each argument individually with quoting preserved.

> **Worth memorising**
> 
> Always write "$@" with the quotes. Unquoted $@ and quoted "$*" both look similar and neither does what you usually mean.

---

## 4. A Real-Life Analogy

A form letter with blanks.

The letter is written once. The name and address are supplied when it is sent. Nobody rewrites the letter for each recipient.

---

## 5. Defaults

```bash
target="${1:-/tmp}"        # use /tmp if no argument given
count="${2:-10}"

file="${1:?Usage: $0 <file>}"   # or fail with a message
```

Defaults make a script pleasant to use for the common case while still allowing the unusual one.

---

## 6. Flags

```bash
while [[ $# -gt 0 ]]; do
    case "$1" in
        -v|--verbose) VERBOSE=1; shift ;;
        -f|--file)    FILE="$2"; shift 2 ;;
        -h|--help)    usage; exit 0 ;;
        *)            echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done
```

`shift` discards the first argument and moves everything down. This loop is the standard way to handle flags and it is worth keeping a copy of.

---

## 7. Passing Arguments Along

```bash
#!/bin/bash
# a wrapper that adds one flag
exec realcommand --config /etc/my.conf "$@"
```

`exec` replaces the script with the real command rather than running it as a child. The wrapper disappears from the process list and signals reach the real program directly.

---

