# Functions

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/functions

A function is a named block of commands. Once a script passes about fifty lines, functions are the difference between something maintainable and something nobody wants to touch.

---

## 1. Defining and Calling

```bash
greet() {
    echo "Hello, $1"
}

greet "Asha"      # Hello, Asha
```

No parameter list in the definition. Arguments arrive as `$1`, `$2` and so on, exactly as they do for the script itself.

---

## 2. Local Variables

![A variable staying inside a function only when declared local](../images/functions/1785569601816-646611421.png)

```bash
process() {
    local count=0        # only inside this function
    temp=5               # changes the whole script
}
```

Variables are global by default. A function that forgets `local` can overwrite something the rest of the script was using, and that bug is genuinely hard to find.

Declare every function variable as `local` unless you deliberately want it shared.

---

## 3. Returning a Value

```bash
get_count() {
    echo "42"            # print the result
}
result=$(get_count)      # capture it

is_valid() {
    [ -f "$1" ]          # return an exit status
}
if is_valid config.yml; then echo ok; fi
```

`return` in Bash sets an exit status between 0 and 255. It cannot return a string.

To return data you print it and the caller captures it. To return success or failure you use the exit status. Those are two different mechanisms and mixing them up is common.

---

## 4. A Real-Life Analogy

A recipe step written once and referred to.

Rather than repeating make the sauce four times in a cookbook, you describe it once and point at it. Changing the recipe then changes every dish that uses it.

---

## 5. Definition Order Matters

```bash
greet "Asha"      # error, not defined yet

greet() { echo "Hello, $1"; }
```

Bash reads top to bottom. A function must be defined before the line that calls it, which is why scripts conventionally put all functions at the top and the actual work at the bottom.

---

## 6. A Useful Pattern

```bash
#!/bin/bash
set -euo pipefail

log()  { echo "[$(date +%T)] $*"; }
die()  { echo "Error: $*" >&2; exit 1; }

main() {
    [ $# -eq 1 ] || die "Usage: $0 <file>"
    log "Processing $1"
}

main "$@"
```

Helpers at the top, a `main` function, and one line at the bottom that runs it. This structure scales from twenty lines to five hundred without becoming unreadable.

---

## 7. Sharing Functions

```bash
# lib.sh
log() { echo "[$(date +%T)] $*"; }

# script.sh
source ./lib.sh
log "started"
```

`source` runs a file in the current shell, so its functions become available. This is how you avoid copying the same helpers into every script.

---

