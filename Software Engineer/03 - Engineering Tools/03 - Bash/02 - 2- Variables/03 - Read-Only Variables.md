# Read-Only Variables

*Bash › 2: Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/read-only-variables

A read-only variable cannot be changed once set. It is Bash's nearest thing to a constant.

---

## 1. Declaring One

![A readonly variable refusing later assignment](../images/read-only-variables/1785573687618-35912450.png)

```bash
readonly PI=3.14159
readonly CONFIG_PATH="/etc/myapp.conf"
declare -r MAX_RETRIES=5      # the same thing
```

```bash
PI=3
bash: PI: readonly variable
```

The assignment fails and Bash prints an error. In a script with `set -e`, that error stops the script.

---

## 2. It Cannot Be Unset Either

```bash
unset PI
bash: unset: PI: cannot unset: readonly variable
```

There is no way to remove it from the current shell. Starting a new shell is the only route.

---

## 3. A Real-Life Analogy

A value printed on a form rather than written in a blank.

Nobody can change it by filling something else in. Getting a different value means printing a new form.

---

## 4. Where It Is Useful

```bash
#!/bin/bash
readonly SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly LOG_FILE="/var/log/myapp.log"
readonly MAX_RETRIES=3
```

Configuration set once at the top of a script is exactly the case for it. A later function cannot accidentally reassign `LOG_FILE` and start writing somewhere unexpected.

---

## 5. Listing Them

```bash
readonly -p          # every read-only variable
declare -r          # the same list
```

You will find several already set by Bash itself, including `UID`, `EUID` and `BASHOPTS`. Those are read-only for good reason.

---

## 6. Exporting and Read-Only Together

```bash
declare -rx APP_ENV="production"
readonly APP_ENV
export APP_ENV
```

The flags combine. `-r` makes it constant and `-x` exports it, so child processes see a value nothing in the script can change.

---

## 7. It Only Protects This Shell

```bash
readonly PI=3.14159
bash -c 'PI=3; echo $PI'      # 3, a different shell
```

Read-only applies to the shell that declared it. A child process gets a copy of the value and can do what it likes with its own.

It is a guard against your own mistakes rather than a security mechanism.

---

