# Conditions

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/conditions

Conditions are what let a script make a decision. Bash has an unusual syntax here and knowing which brackets to use removes most of the difficulty.

---

## 1. The Basic Shape

![An if statement branching on a condition](../images/conditions/1785569601816-286389285.png)

```bash
if [ -f config.yml ]; then
    echo "Found it"
else
    echo "Missing"
fi
```

The spaces inside the brackets are required. `[` is actually a command, so `[-f` is read as a command name that does not exist.

---

## 2. File Tests

| Test | True when |
|---|---|
| -f path | It exists and is a regular file |
| -d path | It exists and is a directory |
| -e path | It exists whatever it is |
| -r path | You can read it |
| -w path | You can write to it |
| -x path | You can execute it |
| -s path | It exists and is not empty |

```bash
[ -f "$file" ] || die "no such file: $file"
[ -d "$dir" ] || mkdir -p "$dir"
```

---

## 3. Comparing Values

```bash
[ "$a" = "$b" ]        # strings equal
[ "$a" != "$b" ]       # strings differ
[ "$n" -eq 5 ]         # numbers equal
[ "$n" -gt 5 ]         # greater than
[ -z "$s" ]            # string is empty
[ -n "$s" ]            # string is not empty
```

Strings use `=` and numbers use `-eq`. Mixing them up is a classic bug, because `[ "10" = "10.0" ]` is false while `[ 10 -eq 10 ]` is true.

---

## 4. Use Double Brackets

```bash
if [[ -f $file && $count -gt 0 ]]; then
    echo "ready"
fi
```

`[[ ]]` is a Bash builtin rather than a command. It handles unquoted variables safely, supports `&&` and `||` inside, and allows pattern matching.

```bash
[[ $name == a* ]]         # pattern match
[[ $email =~ ^.+@.+$ ]]   # regular expression
```

Use `[[ ]]` in any script with a `#!/bin/bash` line. Use `[ ]` only when the script must run under plain `sh`.

---

## 5. A Real-Life Analogy

A checklist at a door.

Do you have a ticket. Is it for today. Both must be true to go in. The order of checks and how they combine is the whole logic of the door.

---

## 6. Testing Command Success

```bash
if grep -q ERROR app.log; then
    echo "errors found"
fi

if ! ping -c1 example.com &>/dev/null; then
    echo "host unreachable"
fi
```

`if` tests an exit status, so any command can go there directly. There is no need to capture output and compare it.

---

## 7. case for Many Branches

```bash
case "$1" in
    start)   start_service ;;
    stop)    stop_service ;;
    restart) stop_service; start_service ;;
    *)       echo "Usage: $0 {start|stop|restart}" >&2; exit 1 ;;
esac
```

`case` is far more readable than a chain of `elif` when you are matching one value against several options. The `*` branch is the catch all and should always be there.

---

