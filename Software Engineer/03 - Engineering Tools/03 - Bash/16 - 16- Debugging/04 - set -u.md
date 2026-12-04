# set -u

*Bash › 16: Debugging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/set-u

By default an unset variable expands to nothing and the script carries on. `set -u` makes that an error.

---

## 1. Fail on an Unset Variable

![An unset variable stopping the script when set -u is on](../images/set-u/1785574693443-394975644.png)

```bash
set -u
echo "$undefined_var"        # error, script stops

# without it
echo "$undefined_var"        # prints an empty line
```

---

## 2. The Bug It Prevents

```bash
rm -rf "$BUILD_DIR/"*
```

If `BUILD_DIR` is unset because of a typo, that line becomes `rm -rf /*`. It is one of the most expensive mistakes in shell scripting and `set -u` stops it before anything is deleted.

---

## 3. A Real-Life Analogy

A form that refuses to submit with a blank field.

Accepting it and treating blank as zero is how an invoice goes out for nothing. Refusing costs a moment and saves the rest.

---

## 4. Deliberately Optional Values

```bash
set -u

echo "${OPTIONAL:-default}"        # use a default
echo "${OPTIONAL-}"                # allow empty
[[ -n "${OPTIONAL:-}" ]] && echo "set"
```

`${VAR:-}` is the pattern for a variable that legitimately may not exist. It keeps `set -u` useful everywhere else.

---

## 5. Demanding a Value

```bash
: "${API_KEY:?API_KEY is not set}"
: "${BUILD_DIR:?BUILD_DIR is not set}"

deploy "${1:?Usage: $0 <environment>}"
```

`${VAR:?message}` stops with your message rather than a generic one. Putting these at the top of a script documents its requirements and enforces them at the same time.

---

## 6. Arrays and Positional Parameters

```bash
set -u
empty=()
echo "${empty[@]}"          # error before Bash 4.4
echo "${empty[@]:-}"        # safe

echo "$1"                    # error when called with no arguments
echo "${1:-}"                # safe
```

An empty array used to count as unset. On any script that must run on macOS, which ships Bash 3.2, use the safe form.

---

## 7. Adding It to an Old Script

```bash
set -u
bash -n script.sh        # syntax only, will not catch this
bash script.sh           # run it and see where it stops
```

Turning `set -u` on in an existing script usually reveals several unset variables at once. Each one is a real latent bug, so fix them rather than removing the line.

---

