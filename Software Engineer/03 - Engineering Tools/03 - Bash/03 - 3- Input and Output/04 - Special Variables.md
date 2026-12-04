# Special Variables

*Bash › 3: Input and Output*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/special-variables

Bash sets a handful of variables automatically. Four of them appear in almost every script.

---

## 1. The Ones That Matter

![The four special variables you will use most](../images/special-variables/1785573687618-138938299.png)

| Variable | Holds |
|---|---|
| $# | How many arguments were given |
| $@ | All arguments each one separate |
| $* | All arguments as one string |
| $? | The exit status of the last command |
| $$ | The process id of this shell |
| $0 | The script's name |
| $! | The pid of the last background job |

---

## 2. Always Quote $@

```bash
process "$@"      # each argument stays separate
process $@        # splits on spaces
process "$*"      # everything becomes one argument
```

`"$@"` is what you want in nearly every case. The other two look similar and neither does what people usually mean.

---

## 3. Exit Status

```bash
grep -q ERROR app.log
if [ $? -eq 0 ]; then echo "found"; fi

# simpler
if grep -q ERROR app.log; then echo "found"; fi
```

`$?` changes with every command, so capture it immediately if you need it. Usually you do not, because `if` can test a command directly.

---

## 4. A Real-Life Analogy

The information already printed on a delivery docket.

Nobody filled those fields in by hand. They arrive with the job and you read them when you need them.

---

## 5. Process Ids

```bash
echo "Running as pid $$"
echo $$ > /var/run/myapp.pid

./long-job.sh &
echo "Started as $!"
wait $!
```

A pid file is how a service records which process it is, so that a stop script knows what to signal.

---

## 6. Checking for root

```bash
if [ "$EUID" -ne 0 ]; then
    echo "Please run with sudo" >&2
    exit 1
fi
```

`EUID` is the effective user id and root is always zero. Comparing the numeric id is more reliable than comparing the username.

---

## 7. Useful Bash Variables

```bash
echo "$BASH_VERSION"
echo "$LINENO"                    # the current line number
echo "${BASH_SOURCE[0]}"          # this file's path
echo "${FUNCNAME[0]}"             # the current function name
echo "$RANDOM"                    # a random number
```

`BASH_SOURCE` and `LINENO` are what makes a good error message. Printing the file and line where something failed turns a mysterious script into a debuggable one.

---

