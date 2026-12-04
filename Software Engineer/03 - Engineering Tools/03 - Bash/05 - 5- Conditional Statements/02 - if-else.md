# if-else

*Bash › 5: Conditional Statements*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/if-else

`else` gives you a branch for when the condition does not hold. One of the two blocks always runs.

---

## 1. Two Branches

![One of the two branches always running](../images/if-else/1785573688097-864447.png)

```bash
if [[ -f config.yml ]]; then
    echo "Using config.yml"
else
    echo "No config found, using defaults"
fi
```

---

## 2. A Real-Life Analogy

A fork in the road with a sign.

You go one way or the other. There is no option to stand still, which is what distinguishes it from a plain `if`.

---

## 3. Exiting on Failure

```bash
if [[ -f "$config" ]]; then
    source "$config"
else
    echo "Config file $config not found" >&2
    exit 1
fi
```

When the else branch exits, an early return is often clearer than the full if-else.

```bash
[[ -f "$config" ]] || { echo "not found" >&2; exit 1; }
source "$config"
```

This is called a guard clause. It keeps the main path of the script at the left margin instead of nested inside a branch.

---

## 4. Nesting

```bash
if [[ -f "$file" ]]; then
    if [[ -r "$file" ]]; then
        process "$file"
    else
        echo "not readable" >&2
    fi
else
    echo "not found" >&2
fi
```

Two levels is already hard to follow. Guard clauses flatten it into four readable lines.

```bash
[[ -f "$file" ]] || { echo "not found" >&2; exit 1; }
[[ -r "$file" ]] || { echo "not readable" >&2; exit 1; }
process "$file"
```

---

## 5. Assigning Based on a Condition

```bash
if [[ "$env" == "prod" ]]; then
    url="https://api.example.com"
else
    url="https://staging.example.com"
fi

# or more compactly
[[ "$env" == "prod" ]] && url="https://api.example.com" || url="https://staging.example.com"
```

The compact form has the three in a row trap. It works here because assignment never fails, and it is worth being aware of the risk.

---

## 6. The Semicolons

```bash
if [ -f file ]; then echo yes; else echo no; fi

if [ -f file ]
then
    echo yes
else
    echo no
fi
```

The semicolon before `then` is only needed when they are on the same line. Bash needs a separator and a newline serves the same purpose.

---

## 7. Returning a Value

```bash
is_prod() {
    if [[ "$ENV" == "prod" ]]; then
        return 0
    else
        return 1
    fi
}

# or simply
is_prod() { [[ "$ENV" == "prod" ]]; }
```

A function's exit status is that of its last command. The second version does the same thing in one line, because the test itself already returns the right status.

---

