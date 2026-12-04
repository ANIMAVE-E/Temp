# egrep

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/egrep

`egrep` is `grep` with extended regular expressions. It is now written `grep -E`, and the old name still works everywhere.

---

## 1. What Extended Means

![The three grep modes and what each one parses](../images/egrep/1785568892220-373422751.png)

```bash
grep -E "error|warning" app.log
egrep "error|warning" app.log      # identical, older spelling
```

In basic `grep`, characters like `|`, `+`, `?`, `(` and `{` are literal unless you escape them. Extended mode treats them as operators without escaping.

```bash
grep "error\|warning" app.log     # basic, with backslashes
grep -E "error|warning" app.log   # extended, readable
```

---

## 2. What You Get

| Pattern | Matches |
|---|---|
| a\|b | Either a or b |
| (ab)+ | One or more repeats of ab |
| colou?r | colour or color |
| [0-9]{3} | Exactly three digits |
| ^(GET\|POST) | Lines starting with either word |

```bash
grep -E "^(GET|POST) /api" access.log
grep -E "[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}" access.log
```

That second pattern finds IP addresses. Writing it in basic `grep` means escaping the braces and it becomes very hard to read.

---

## 3. A Real-Life Analogy

Two versions of a search box.

One takes plain words. The other lets you write and, or and wildcards. Same underlying index and a great deal more expressive power in the second.

---

## 4. Practical Examples

```bash
grep -E "ERROR|FATAL|CRITICAL" app.log        # any severity
grep -Ev "^(#|$)" config.conf                 # drop comments and blanks
grep -E "user_(id|name|email)" schema.sql     # related column names
```

That middle line is the config reading trick from the previous topic, done in one command instead of two piped ones.

---

## 5. Which Name to Use

`egrep` is deprecated. Recent versions print a warning suggesting `grep -E`.

It will keep working for a long time because too many scripts use it. For anything new, write `grep -E`.

---

## 6. Beyond Extended

```bash
grep -P "\d{3}-\d{4}" contacts.txt      # Perl compatible
grep -P "(?<=user=)\w+" app.log         # lookbehind
```

`-P` enables Perl syntax with shorthand classes like `\d` and features like lookbehind. It is not available on every system, so avoid it in scripts that must be portable.

---

