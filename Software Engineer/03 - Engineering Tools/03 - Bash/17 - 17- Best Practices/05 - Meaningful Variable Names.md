# Meaningful Variable Names

*Bash › 17: Best Practices*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/meaningful-variable-names

Shell scripts have a reputation for being unreadable, and short variable names are most of the reason.

---

## 1. Say What It Holds

![A short name against a descriptive one](../images/meaningful-variable-names/1785574694000-326520250.png)

```bash
d=/var/log
f=app.log
n=7

log_dir=/var/log
log_file=app.log
retention_days=7
```

The second version needs no comment. Six months later that is the difference between reading the script and reverse engineering it.

---

## 2. A Real-Life Analogy

Labelled boxes in a loft.

Box 1 and box 2 made sense on the day you packed them. Winter coats still makes sense three years later.

---

## 3. The Usual Convention

```bash
readonly MAX_RETRIES=3            # constants, upper case
readonly CONFIG_PATH="/etc/app.conf"

local file_count=0                 # locals, lower case
local user_name="asha"
```

Upper case for constants and environment variables, lower case for everything else. It follows the convention the shell itself uses, since `PATH` and `HOME` are upper case.

---

## 4. Do Not Shadow the Environment

```bash
PATH="/my/scripts"        # breaks every command after this
HOME="/tmp"
USER="admin"
IFS=","                    # affects all word splitting
```

These names are already in use by the shell. Overwriting `PATH` in particular produces a script that stops finding commands with no obvious cause.

```bash
script_path="/my/scripts"        # pick your own name
```

---

## 5. Loop Variables Can Be Short

```bash
for i in {1..10}; do ... done              # fine, a counter
for f in *.txt; do ... done                # fine, obvious

for config_file in "${config_files[@]}"; do
    validate "$config_file"
done
```

A one line loop over an obvious thing does not need a long name. A loop body of twenty lines does, because by the end you have forgotten what `f` was.

---

## 6. Include the Unit

```bash
timeout=30              # seconds? milliseconds?
timeout_seconds=30
max_size_mb=100
cache_ttl_minutes=15
```

A number with no unit gets multiplied by the wrong thing eventually. Putting it in the name makes the mistake impossible to write.

---

## 7. Say What Is True Not What Is Not

```bash
if [[ "$not_disabled" == "false" ]]        # two negatives
if [[ "$enabled" == "true" ]]              # clear

is_verbose=1
has_config=0
```

A double negative in a condition is read wrong about half the time. Naming the positive form removes the problem entirely.

---

