# tac

*Linux › 4: Viewing File Contents*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/tac

`tac` is `cat` spelled backwards and that is exactly what it does. It prints a file with the last line first.

---

## 1. Reversing Line Order

![tac printing a file's lines in reverse order](../images/tac/1785567066474-484759082.png)

```bash
tac notes.txt
```

It reverses lines and not characters. The text on each line stays exactly as it was.

---

## 2. Why Anyone Wants This

Logs are written oldest first. When you open one you almost always want newest first.

```bash
tac /var/log/syslog | head -20     # the twenty newest entries, newest at top
tac app.log | grep -m1 ERROR      # the most recent error and then stop
```

That second one is genuinely useful. `grep -m1` stops at the first match, so on a reversed file it finds the latest occurrence and does not read the rest.

---

## 3. A Real-Life Analogy

Flipping a stack of receipts.

They were dropped in the box oldest first. Turn the stack over and today's is on top, which is the one you were looking for.

---

## 4. tac Against tail

|  | tail | tac |
|---|---|---|
| Order | Original oldest first | Reversed newest first |
| Reads | Only the end | The whole file |
| Can follow live | Yes with -f | No |

On a very large file `tail` is far cheaper because it seeks to the end. `tac` has to read everything in order to reverse it.

```bash
tail -100 huge.log | tac    # cheap and gives newest first
```

That combination is the practical answer. Take the end with `tail` and reverse only that.

---

## 5. Reversing on Something Other Than Lines

```bash
tac -s ',' data.txt      # treat a comma as the separator
```

Rarely needed and worth knowing exists. It lets you reverse records that are not line based.

---

## 6. Not to Be Confused With rev

```bash
echo "hello" | tac    # hello
echo "hello" | rev    # olleh
```

`tac` reverses the order of lines. `rev` reverses the characters within each line. Different tools and the names are close enough to catch people out.

---

