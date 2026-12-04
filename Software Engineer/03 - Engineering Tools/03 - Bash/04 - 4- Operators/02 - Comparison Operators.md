# Comparison Operators

*Bash › 4: Operators*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/comparison-operators

Bash uses different operators for numbers and for strings. Mixing them up produces answers that are wrong rather than errors.

---

## 1. Two Sets

![Different operators for strings and for numbers](../images/comparison-operators/1785573688096-166582654.png)

| Meaning | Numbers | Strings |
|---|---|---|
| Equal | -eq | = |
| Not equal | -ne | != |
| Greater than | -gt | > |
| Less than | -lt | < |
| Greater or equal | -ge | >= |
| Less or equal | -le | <= |

---

## 2. Why It Matters

```bash
[ "10" = "10.0" ]     # false, different strings
[ 10 -eq 10 ]          # true, same number

[ "9" \> "10" ]        # true, string comparison
[ 9 -gt 10 ]           # false, correct
```

String comparison of numbers is alphabetical, so 9 comes after 10. That is a genuine bug and it produces no error.

---

## 3. A Real-Life Analogy

Sorting house numbers as text.

Number 9 lands after number 10 on the list. Everything about the sort is working correctly and the result is useless.

---

## 4. Use Double Brackets

```bash
[[ "$a" > "$b" ]]        # no escaping needed
[ "$a" \> "$b" ]         # single brackets need it

(( a > b ))              # for numbers, most readable
```

Inside `[ ]`, the `>` character is redirection and must be escaped. Inside `[[ ]]` it is a comparison.

For numbers, `(( ))` is clearest of all because the operators read normally.

---

## 5. Empty and Unset

```bash
[ -z "$name" ]          # true if empty
[ -n "$name" ]          # true if not empty
[[ -v name ]]           # true if set at all, even if empty
```

Quote the variable. Unquoted and empty, `[ -z $name ]` becomes `[ -z ]`, which is a different test entirely.

---

## 6. Pattern Matching

```bash
[[ "$file" == *.txt ]]           # glob pattern
[[ "$email" =~ ^.+@.+$ ]]        # regular expression
[[ "$name" == a* ]]              # starts with a
```

These only work inside `[[ ]]`. Do not quote the pattern on the right or it becomes a literal string.

---

## 7. Common Mistakes

```bash
if [$a = $b]         # missing spaces, [ is a command
if [ $a = $b ]       # unquoted, breaks on empty or spaced values
if [ "$a" = "$b" ]   # correct
if [[ $a == $b ]]    # also correct, quoting optional here
```

The spaces around the brackets are required because `[` is a command and needs its arguments separated.

---

