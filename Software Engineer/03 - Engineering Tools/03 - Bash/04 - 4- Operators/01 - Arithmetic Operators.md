# Arithmetic Operators

*Bash › 4: Operators*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/arithmetic-operators

Bash treats everything as text by default. Doing maths requires telling it explicitly that you mean numbers.

---

## 1. Double Parentheses

![Arithmetic expansion against plain text](../images/arithmetic-operators/1785573687618-610355286.png)

```bash
result=$(( 5 + 3 ))       # 8
result=5+3                # the literal string 5+3

(( count++ ))             # increment
(( total += 10 ))         # add and assign
```

`$(( ))` evaluates and substitutes the result. `(( ))` evaluates without substituting, which is what you want for incrementing.

---

## 2. The Operators

| Operator | Does |
|---|---|
| + - * / | The usual four |
| % | Remainder |
| ** | Power |
| ++ -- | Increment and decrement |
| += -= *= /= | Operate and assign |

```bash
echo $(( 10 / 3 ))        # 3, integer division
echo $(( 10 % 3 ))        # 1
echo $(( 2 ** 10 ))       # 1024
```

---

## 3. There Are No Decimals

```bash
echo $(( 10 / 3 ))              # 3
echo "scale=2; 10/3" | bc       # 3.33
awk 'BEGIN {print 10/3}'        # 3.33333
```

Bash arithmetic is integers only. Anything with a fractional part needs `bc` or `awk`.

This surprises people calculating percentages or averages, where the answer silently loses its fraction.

---

## 4. A Real-Life Analogy

A calculator that only does whole numbers.

It is fast and correct within its limits. Asking it for a third of ten gives three, and you need a different tool if the remainder matters.

---

## 5. No Dollar Signs Needed Inside

```bash
count=5
echo $(( count + 1 ))       # 6
echo $(( $count + 1 ))      # also 6, the dollar is optional
```

Inside `(( ))`, Bash knows a bare word is a variable. Both forms work and the shorter one is more readable.

---

## 6. In Loops and Conditions

```bash
for (( i=0; i<5; i++ )); do echo $i; done

if (( count > 10 )); then echo "many"; fi

while (( retries < 3 )); do
    retries=$(( retries + 1 ))
done
```

Inside `(( ))` you can use `>` and `<` normally. Outside it, those characters are redirection and would create files.

---

## 7. The Old Way

```bash
result=$(expr 5 + 3)        # spaces are required
result=$(expr 5 \* 3)       # the asterisk must be escaped
```

`expr` is an external program from before Bash had arithmetic. It is slower and fussier and you will still meet it in older scripts.

---

