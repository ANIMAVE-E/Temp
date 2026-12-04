# Checking the Exit Status

*Bash › 13: Exit Status*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/checking-the-exit-status

Every command reports whether it worked. A script that never checks is a script that keeps going after the important step failed.

---

## 1. The Question Mark Variable

![Reading the exit status and branching on it](../images/checking-the-exit-status/1785574688671-250296965.png)

```bash
grep "pattern" file.txt
echo $?          # 0 if found, 1 if not, 2 on an error
```

`$?` holds the status of the command that just finished. It is overwritten by the next command, including `echo`.

---

## 2. Capture It Immediately

```bash
risky_command
echo "Running checks"
if [[ $? -ne 0 ]]; then ... fi        # this tests echo

risky_command
status=$?
echo "Running checks"
if [[ $status -ne 0 ]]; then ... fi   # correct
```

This is the most common mistake with `$?`. Anything between the command and the test replaces the value.

---

## 3. Usually You Do Not Need It

```bash
if grep -q "pattern" file.txt; then
    echo "found"
fi

command || echo "failed" >&2
command && echo "worked"
```

`if` tests a command's status directly. Reaching for `$?` when `if` would do is a sign of translating from another language.

---

## 4. A Real-Life Analogy

A delivery receipt you have to read before signing for the next one.

Once the second arrives, the first receipt is gone. Note it down or accept that you no longer know.

---

## 5. Stop on the First Failure

```bash
set -euo pipefail
```

- `-e` stops the script when any command fails
- `-u` stops when an unset variable is used
- `-o pipefail` makes a pipeline fail if any stage fails

Three words at the top of a script remove most of the manual checking. It is the single highest value line you can add.

---

## 6. Allowing a Failure

```bash
set -e

grep pattern file.txt || true        # allowed to find nothing

if ! command; then
    echo "handled" >&2
fi
```

With `set -e`, a command inside an `if` or followed by `||` does not stop the script. That is how you handle expected failures.

---

## 7. Pipelines

```bash
false | true
echo $?                       # 0, the last command's status

set -o pipefail
false | true
echo $?                       # 1

echo "${PIPESTATUS[@]}"       # the status of every stage
```

`PIPESTATUS` is an array holding each stage's result. Read it on the very next line, since the following command replaces it.

---

