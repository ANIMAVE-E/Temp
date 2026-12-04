# Defining Functions

*Bash › 7: Functions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/defining-functions

A function is a named block of commands. Once a script passes about fifty lines, functions are the difference between something maintainable and something nobody wants to touch.

---

## 1. The Syntax

![A function defined and then called](../images/defining-functions/1785574093671-684054184.png)

```bash
greet() {
    echo "Hello, $1"
}

greet "Asha"        # Hello, Asha
```

There is no parameter list in the definition. Arguments arrive as `$1`, `$2` and so on, exactly as they do for the script itself.

---

## 2. Definition Must Come First

```bash
greet "Asha"        # error, not defined yet

greet() { echo "Hello, $1"; }
```

Bash reads top to bottom. That is why scripts conventionally put all functions at the top and the actual work at the bottom.

---

## 3. A Real-Life Analogy

A recipe step written once and referred to.

Rather than repeating make the sauce four times, you describe it once and point at it. Changing it then changes every dish that uses it.

---

## 4. The Older Form

```bash
function greet {
    echo "Hello, $1"
}

greet() { ... }        # POSIX, works everywhere
```

The `function` keyword is a Bash extension. The parenthesis form is portable and is what most style guides recommend.

---

## 5. A Useful Structure

```bash
#!/bin/bash
set -euo pipefail

log()  { echo "[$(date +%T)] $*"; }
die()  { echo "Error: $*" >&2; exit 1; }
usage() { echo "Usage: $0 <file>" >&2; }

main() {
    [[ $# -eq 1 ]] || { usage; exit 1; }
    log "Processing $1"
}

main "$@"
```

Helpers at the top, a `main` function, one line at the bottom that runs it. This scales from twenty lines to five hundred without becoming unreadable.

---

## 6. Sharing Between Scripts

```bash
# lib.sh
log() { echo "[$(date +%T)] $*"; }

# script.sh
source ./lib.sh
log "started"
```

`source` runs a file in the current shell, so its functions become available. That avoids copying the same helpers into every script.

---

## 7. Listing and Removing

```bash
declare -F              # every function name
declare -f greet        # one function's body
unset -f greet          # remove it
type greet              # what greet actually is
```

`type` is useful when a name might be a function, an alias or a real command. It tells you which.

---

