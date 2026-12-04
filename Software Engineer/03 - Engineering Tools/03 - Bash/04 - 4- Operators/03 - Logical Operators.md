# Logical Operators

*Bash › 4: Operators*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/logical-operators

Logical operators combine conditions and chain commands. In Bash they do both, which is genuinely useful and occasionally confusing.

---

## 1. Chaining Commands

![Commands running conditionally based on the previous exit status](../images/logical-operators/1785573688096-918829723.png)

```bash
make && make install          # install only if make succeeded
command || echo "failed"      # print only if it failed
mkdir -p dir && cd dir
```

`&&` runs the next command only when the previous one succeeded. `||` only when it failed.

This is the shortest form of error handling and it covers a lot of ground.

---

## 2. Inside Conditions

```bash
if [[ -f config.yml && -r config.yml ]]; then
    echo "exists and is readable"
fi

if [[ "$env" == "prod" || "$env" == "staging" ]]; then
    echo "deployed environment"
fi
```

Inside `[[ ]]` the same operators combine tests. Inside single brackets you need `-a` and `-o`, which are harder to read and deprecated.

---

## 3. A Real-Life Analogy

Instructions with conditions attached.

Post the letter and then file the copy. Or if posting fails, tell me. Nobody files the copy if the letter never went.

---

## 4. Negation

```bash
if ! grep -q ERROR app.log; then
    echo "no errors"
fi

if [[ ! -f config.yml ]]; then
    echo "missing"
fi
```

`!` inverts the result. It works both on a command's exit status and inside a test.

---

## 5. Combining Both Forms

```bash
[ -f config.yml ] || { echo "missing config" >&2; exit 1; }

command -v docker >/dev/null || { echo "need docker"; exit 1; }
```

Braces group several commands into one unit. Note the semicolon before the closing brace, which is required.

This idiom appears constantly at the top of scripts for dependency checks.

---

## 6. The Three in a Row Trap

```bash
test && echo "yes" || echo "no"
```

This looks like an if-else and it is not. If `echo "yes"` itself fails, the `||` branch also runs and you get both.

`echo` essentially never fails so it usually works. With a real command in the middle it is a genuine bug, and a proper `if` is clearer.

---

## 7. With set -e

```bash
set -e
command_that_might_fail || true
```

With `set -e`, any failing command stops the script. `|| true` marks one as acceptable to fail, which is how you allow a specific exception.

---

