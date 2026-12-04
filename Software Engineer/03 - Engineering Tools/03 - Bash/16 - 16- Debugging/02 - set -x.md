# set -x

*Bash › 16: Debugging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/set-x

`set -x` turns tracing on from inside the script. It gives you the same output as `bash -x` for exactly the part you care about.

---

## 1. Turning It On and Off

![Tracing switched on for a section and off again](../images/set-x/1785574693442-787606710.png)

```bash
#!/bin/bash
echo "quiet"

set -x
risky_section
set +x

echo "quiet again"
```

`set -x` enables and `set +x` disables. The plus sign meaning off looks backwards and it is consistent across every shell option.

---

## 2. Why Not Just bash -x

On a script with a loop over ten thousand files, a full trace is unreadable. Narrowing it to the twenty lines you suspect turns a wall of output into something you can actually study.

---

## 3. A Real-Life Analogy

Turning on a dashcam for one difficult junction.

Recording the whole journey gives you hours of footage. You only ever wanted the ten seconds where something went wrong.

---

## 4. Behind a Flag

```bash
DEBUG="${DEBUG:-0}"
[[ "$DEBUG" == "1" ]] && set -x

# then
DEBUG=1 ./script.sh
```

This leaves the debugging in place without it firing on every run. Turning it on later needs no code change, which matters when the problem only happens on the server.

---

## 5. Tracing One Function

```bash
process() {
    set -x
    local result
    result=$(compute "$1")
    set +x
    echo "$result"
}
```

Note that `set -x` inside a function affects the rest of the script too unless you turn it off. It is not scoped to the function.

---

## 6. Restoring the Previous State

```bash
trace_section() {
    local was_set=""
    [[ $- == *x* ]] && was_set=1
    set -x
    do_work
    [[ -n "$was_set" ]] || set +x
}
```

`$-` holds the currently active option letters. Checking it means a helper does not switch off tracing the caller had deliberately turned on.

---

## 7. Making the Trace Readable

```bash
export PS4='+ ${BASH_SOURCE##*/}:${LINENO}:${FUNCNAME[0]:-main}: '
set -x
```

File, line and function on every traced line. In a script split across several sourced files, this is the difference between a useful trace and a confusing one.

---

