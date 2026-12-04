# Local Variables

*Bash › 7: Functions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/local-variables

Variables in Bash are global by default. A function that forgets `local` can quietly overwrite something the rest of the script was using.

---

## 1. Global Unless Declared

![A variable staying inside a function only when declared local](../images/local-variables/1785574093672-660738397.png)

```bash
count=10

bad() {
    count=5              # changes the global
}

good() {
    local count=5        # its own copy
}

bad; echo $count         # 5
good; echo $count        # unchanged
```

---

## 2. The Bug It Causes

```bash
process_all() {
    for i in {1..3}; do
        process_one "$i"
        echo "outer loop: $i"
    done
}

process_one() {
    for i in {1..10}; do :; done      # no local, clobbers the outer i
}
```

The outer loop's counter is overwritten by the inner function. The loop behaves strangely and nothing in either function looks wrong.

Declaring `local i` in the inner function fixes it entirely.

---

## 3. A Real-Life Analogy

A shared whiteboard against your own notepad.

Writing on the whiteboard changes what everyone else sees. Most of the time you wanted a notepad and did not say so.

---

## 4. Declare Everything Local

```bash
deploy() {
    local env="$1"
    local version="$2"
    local timestamp
    timestamp=$(date +%s)

    echo "Deploying $version to $env at $timestamp"
}
```

Every variable a function introduces should be `local` unless you deliberately want it shared. It costs one word and removes a whole class of bug.

---

## 5. Declare and Assign Separately

```bash
local result=$(risky_command)      # exit status is lost

local result
result=$(risky_command) || return 1   # status is checked
```

`local` is itself a command with its own exit status. Combining declaration and a command substitution hides whether the command failed.

With `set -e` this is a real problem, because the failure is silently swallowed.

---

## 6. Locals Are Visible to Called Functions

```bash
outer() {
    local secret="value"
    inner
}

inner() {
    echo "$secret"        # prints value
}
```

Bash uses dynamic scoping. A local variable is visible to anything the function calls, which is different from most languages.

It is occasionally useful and mostly a reason to name locals carefully.

---

## 7. Other Declarations

```bash
local -r MAX=10           # local and read-only
local -i count=0          # integer
local -a items=()         # array
local -A config=()        # associative array
```

`local -i` makes arithmetic work without `$(( ))`, since assignments to an integer variable are evaluated.

---

