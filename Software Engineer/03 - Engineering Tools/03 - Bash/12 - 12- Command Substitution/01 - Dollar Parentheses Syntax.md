# Command Substitution

*Bash › 12: Command Substitution*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/dollar-parentheses-syntax

Command substitution runs a command and puts its output where the expression was. It is how a script gets values from the system.

---

## 1. The Syntax

![A command running and its output replacing the expression](../images/dollar-parentheses-syntax/1785574094540-32263019.png)

```bash
today=$(date +%F)
file_count=$(ls | wc -l)
branch=$(git rev-parse --abbrev-ref HEAD)

echo "There are $file_count files on $today"
```

Everything inside `$( )` runs in a subshell and its standard output replaces the expression.

---

## 2. Trailing Newlines Are Stripped

```bash
content=$(cat file.txt)        # the final newline is removed
```

This is almost always convenient and occasionally not. If a trailing newline matters, add a marker and strip it yourself.

```bash
content=$(cat file.txt; echo x)
content="${content%x}"
```

---

## 3. A Real-Life Analogy

Asking a question mid-sentence and using the answer.

Send it on the fourteenth, checking the calendar as you speak. The answer is substituted into the instruction before it is carried out.

---

## 4. Always Quote It

```bash
files=$(ls)
echo $files          # collapses newlines and splits on spaces
echo "$files"        # preserves the layout
```

The same quoting rule as any expansion. Unquoted, the output is split on whitespace and globs are expanded.

---

## 5. Nesting

```bash
echo "Today is $(date -d "$(cat date.txt)" +%A)"
latest=$(ls -t $(find . -name '*.log') | head -1)
```

`$( )` nests cleanly because the parentheses match. That is the main practical advantage over backticks.

---

## 6. Exit Status

```bash
output=$(risky_command)
if [[ $? -ne 0 ]]; then echo "failed"; fi

if output=$(risky_command); then
    echo "$output"
else
    echo "failed" >&2
fi
```

The substitution takes the command's exit status, so the second form tests and captures in one step.

Watch out with `local`. Writing `local x=$(cmd)` takes the status of `local`, not of the command.

---

## 7. Avoid It Where Bash Can Do the Job

```bash
name=$(basename "$path")        # starts a process
name="${path##*/}"              # built in

dir=$(dirname "$path")
dir="${path%/*}"
```

Inside a loop over thousands of items, replacing a substitution with a parameter expansion turns minutes into seconds.

---

