# Passing Arguments

*Bash › 7: Functions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/passing-arguments

Function arguments work exactly like script arguments. That consistency is convenient and it has one consequence worth knowing.

---

## 1. Positional Again

![Arguments arriving as positional parameters inside a function](../images/passing-arguments/1785574093671-573265774.png)

```bash
greet() {
    echo "Name: $1"
    echo "Age: $2"
    echo "Count: $#"
}

greet "Asha" 30
```

Inside the function, `$1` is the function's first argument and not the script's. They are shadowed for the duration of the call.

---

## 2. $0 Is the Exception

```bash
show() { echo "$0"; }
./script.sh
show        # prints ./script.sh, not show
```

`$0` stays the script name. Use `${FUNCNAME[0]}` if you want the function's own name, which is useful in error messages.

---

## 3. A Real-Life Analogy

Handing someone a job with the details attached.

They do not need to know where the details came from. They work with what is in front of them, which is what makes the same function usable from anywhere.

---

## 4. Always Quote

```bash
process() {
    cp "$1" "$2"        # correct
    cp $1 $2            # breaks on a path with a space
}
```

The same quoting rule applies inside functions. A filename with a space becomes two arguments without quotes.

---

## 5. Passing Everything Along

```bash
wrapper() {
    echo "Running with $# arguments"
    real_command "$@"
}
```

`"$@"` passes each argument through separately with its quoting intact. It is what makes a wrapper function transparent.

```bash
real_command $@        # splits on spaces
real_command "$*"      # everything becomes one argument
```

---

## 6. Checking the Count

```bash
deploy() {
    if [[ $# -lt 2 ]]; then
        echo "Usage: deploy <env> <version>" >&2
        return 1
    fi
    local env="$1" version="$2"
    echo "Deploying $version to $env"
}
```

Note `return 1` rather than `exit 1`. A function should signal failure to its caller and let the caller decide whether to stop the script.

---

## 7. Named Arguments

```bash
backup() {
    local source="$1"
    local dest="$2"
    local exclude="${3:-}"

    echo "Backing up $source to $dest"
}
```

Assigning positional parameters to named locals on the first lines makes the rest of the function readable. Three uses of `$2` further down is much harder to follow.

---

