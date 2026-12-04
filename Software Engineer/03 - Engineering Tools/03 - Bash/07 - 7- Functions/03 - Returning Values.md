# Returning Values

*Bash › 7: Functions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/returning-values

Bash functions cannot return a string. There are two mechanisms and confusing them is the most common function mistake.

---

## 1. Two Different Things

![Printing a value against returning an exit status](../images/returning-values/1785574093672-367067859.png)

```bash
get_count() {
    echo "42"              # print the value
}
result=$(get_count)        # capture it

is_valid() {
    [[ -f "$1" ]]          # return an exit status
}
if is_valid config.yml; then echo ok; fi
```

To return data you print it. To return success or failure you use the exit status. They are separate mechanisms.

---

## 2. return Is Only a Number

```bash
get_name() {
    return "Asha"          # error, numeric argument required
}

get_name() {
    echo "Asha"            # correct
}
```

`return` accepts 0 to 255 and sets the exit status. It is not a way to hand back a value.

---

## 3. A Real-Life Analogy

A yes or no answer against a written report.

Someone can nod or shake their head, which is the exit status. Handing you a document is a different action, and that is printing.

---

## 4. The Implicit Return

```bash
is_prod() {
    [[ "$ENV" == "prod" ]]
}
```

A function's exit status is that of its last command. The test already returns the right status, so no explicit `return` is needed.

---

## 5. Capturing Runs a Subshell

```bash
count=0
increment() { (( count++ )); }
result=$(increment)
echo $count        # still 0
```

`$( )` runs the function in a subshell, so any variable it changes is lost. This is the same trap as a loop on the right of a pipe.

```bash
increment        # call it directly, no capture
echo $count      # 1
```

---

## 6. Returning Through a Variable

```bash
get_config() {
    local -n out=$1        # nameref, Bash 4.3 and later
    out="value"
}
get_config result
echo "$result"
```

A nameref lets a function write into a variable the caller names. It avoids the subshell problem and it is harder to read, so use it only when the value is large enough to matter.

---

## 7. Both at Once

```bash
find_config() {
    local path="/etc/myapp.conf"
    [[ -f "$path" ]] || return 1
    echo "$path"
}

if config=$(find_config); then
    echo "Using $config"
else
    echo "No config found" >&2
fi
```

The function prints the value and returns a status. The caller captures one and tests the other, which is the idiomatic shape.

---

