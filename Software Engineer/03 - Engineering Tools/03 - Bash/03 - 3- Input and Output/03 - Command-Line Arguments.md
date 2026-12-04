# Command-Line Arguments

*Bash › 3: Input and Output*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/command-line-arguments

Arguments make a script reusable. The same code runs against a different file because the filename came from outside.

---

## 1. The Positional Parameters

![A command line mapping onto the positional parameters](../images/command-line-arguments/1785573687618-516932119.png)

```bash
./backup.sh /data /mnt/backup

# inside the script
$0    # ./backup.sh
$1    # /data
$2    # /mnt/backup
```

`$0` is the script itself, which is why it appears in usage messages.

---

## 2. Check the Count First

```bash
if [ $# -ne 2 ]; then
    echo "Usage: $0 <source> <destination>" >&2
    exit 1
fi
```

Every script that takes arguments should start with this. Without it, a missing argument becomes an empty string and the script does something unintended with a path like `/`.

---

## 3. A Real-Life Analogy

A form letter with blanks.

Written once. The name and address are filled in when it is sent, and nobody rewrites the letter per recipient.

---

## 4. Quote Them

```bash
cp "$1" "$2"        # correct
cp $1 $2            # breaks on a path with a space
```

Same rule as any variable. A filename with a space becomes two arguments without quotes.

---

## 5. Defaults

```bash
target="${1:-/tmp}"        # use /tmp if not given
count="${2:-10}"
file="${1:?Usage: $0 <file>}"   # or fail with a message
```

Defaults make a script pleasant for the common case while still allowing the unusual one.

---

## 6. Handling Flags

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

`shift` discards the first argument and moves the rest down. This loop is the standard way to parse flags and worth keeping a copy of.

---

## 7. More Than Nine

```bash
echo $10       # this is $1 followed by a zero
echo ${10}     # the tenth argument
```

Braces are required from ten onwards. Without them Bash reads `$1` and then a literal `0`, which produces something that looks almost right.

---

