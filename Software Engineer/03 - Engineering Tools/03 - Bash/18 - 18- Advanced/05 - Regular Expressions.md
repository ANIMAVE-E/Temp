# Regular Expressions

*Bash › 18: Advanced*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/regular-expressions

Bash has regular expression matching built in. It removes a pipe to `grep` and it hands back the captured parts.

---

## 1. The Match Operator

![A string tested against a pattern with the parts captured](../images/regular-expressions/1785574694002-761901473.png)

```bash
if [[ "$email" =~ ^[^@]+@[^@]+\.[a-z]+$ ]]; then
    echo "looks like an email"
fi

[[ "$input" =~ ^[0-9]+$ ]] && echo "all digits"
```

`=~` works only inside `[[ ]]`. It uses extended regular expressions, so no escaping of `+` or `?` is needed.

---

## 2. Do Not Quote the Pattern

```bash
[[ "$s" =~ "^[0-9]+$" ]]        # matches that literal text
[[ "$s" =~ ^[0-9]+$ ]]           # a real pattern

re='^[0-9]+$'
[[ "$s" =~ $re ]]                # or put it in a variable
```

Quoting the right side makes it a literal string. Putting the pattern in an unquoted variable is the readable way to keep a long one manageable.

---

## 3. A Real-Life Analogy

A shape sorter.

The pattern is the hole and the string either fits or it does not. Capture groups are the parts you keep once it has gone through.

---

## 4. The Captured Parts

```bash
date="2026-08-01"
if [[ "$date" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]]; then
    year="${BASH_REMATCH[1]}"
    month="${BASH_REMATCH[2]}"
    day="${BASH_REMATCH[3]}"
fi
```

`BASH_REMATCH[0]` is the whole match and the rest are the groups in order. This is the main reason to use `=~` rather than `grep -q`.

Read it on the next line, because the following match overwrites it.

---

## 5. Regex Against Globs

```bash
[[ "$f" == *.txt ]]              # glob, no quotes on the right
[[ "$f" =~ \.txt$ ]]             # regex

case "$f" in *.txt) ... ;; esac  # glob
```

A glob is enough for a filename pattern and is faster to read. Reach for a regex when you need alternation, repetition counts or captures.

---

## 6. Practical Validation

```bash
is_ip() {
    local re='^([0-9]{1,3}\.){3}[0-9]{1,3}$'
    [[ "$1" =~ $re ]]
}

is_semver() {
    [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
}
```

Wrapping a pattern in a named function makes the calling code readable and gives the pattern one place to be fixed.

---

## 7. Portability

```bash
[[ "$s" =~ \d+ ]]           # no, \d is not POSIX ERE
[[ "$s" =~ [0-9]+ ]]        # yes
[[ "$s" =~ \w+ ]]           # unreliable
[[ "$s" =~ [[:alnum:]]+ ]]  # yes
```

Bash uses POSIX extended regular expressions, not Perl ones. The character classes people remember from other languages mostly do not exist here.

---

