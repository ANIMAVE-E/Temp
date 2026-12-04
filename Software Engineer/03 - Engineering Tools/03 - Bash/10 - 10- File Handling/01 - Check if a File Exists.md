# Check if a File Exists

*Bash › 10: File Handling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/check-if-a-file-exists

A script that assumes a file is there fails in a confusing way when it is not. One check turns that into a clear message.

---

## 1. The Tests

![Checking before using a file](../images/check-if-a-file-exists/1785574094211-527884935.png)

```bash
[[ -e "$file" ]]      # exists, whatever it is
[[ -f "$file" ]]      # exists and is a regular file
[[ -d "$dir" ]]       # exists and is a directory
[[ -s "$file" ]]      # exists and is not empty
[[ -r "$file" ]]      # you can read it
```

Always quote the variable. A path with a space breaks the test in a way that is hard to spot.

---

## 2. Exists Is Not Enough

```bash
[[ -e /etc/shadow ]]      # true
[[ -r /etc/shadow ]]      # false unless you are root
```

A script that checks `-e` and then fails to read the file has done the wrong check. `-r` answers the question you actually had.

---

## 3. A Real-Life Analogy

Checking a parcel is there and that you can open it.

Two different facts. Confirming the first and assuming the second is how you get halfway through a job and stop.

---

## 4. Failing Clearly

```bash
config="${1:?Usage: $0 <config>}"

[[ -e "$config" ]] || { echo "$config does not exist" >&2; exit 1; }
[[ -f "$config" ]] || { echo "$config is not a regular file" >&2; exit 1; }
[[ -r "$config" ]] || { echo "$config is not readable" >&2; exit 1; }
[[ -s "$config" ]] || { echo "$config is empty" >&2; exit 1; }
```

Four checks and four distinct messages. Whoever runs it knows exactly what is wrong, which is the whole point of checking separately.

---

## 5. Creating If Missing

```bash
[[ -d "$dir" ]] || mkdir -p "$dir"
mkdir -p "$dir"                        # simpler, already safe

[[ -f "$log" ]] || touch "$log"
```

`mkdir -p` does not complain when the directory exists, so the check is redundant. Knowing which commands are already idempotent removes a lot of noise.

---

## 6. Checking a Glob

```bash
if compgen -G "*.log" > /dev/null; then
    echo "log files exist"
fi

shopt -s nullglob
files=(*.log)
(( ${#files[@]} > 0 )) && echo "log files exist"
```

`[[ -f *.log ]]` does not work, because the glob expands to several arguments. Either of the forms above is correct.

---

## 7. Race Conditions

```bash
[[ -f "$file" ]] && rm "$file"        # the file may vanish in between
rm -f "$file"                          # just do it, ignore the error
```

Between the check and the action, another process can change things. Where a command has a flag that makes it tolerant, using that flag is more reliable than checking first.

---

