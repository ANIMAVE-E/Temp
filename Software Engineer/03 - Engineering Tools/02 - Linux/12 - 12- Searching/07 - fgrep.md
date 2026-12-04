# fgrep

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/fgrep

`fgrep` searches for text exactly as written, with no pattern interpretation at all. It is now `grep -F`.

---

## 1. Nothing Is Special

![A dot treated as a wildcard by grep and as a dot by fgrep](../images/fgrep/1785568892220-489747198.png)

```bash
grep "1.2.3" versions.txt     # the dots match any character
grep -F "1.2.3" versions.txt  # only the literal string
```

In a regular expression a dot means any character, so `1.2.3` also matches `1x2y3`. Most of the time you did not mean that.

---

## 2. Where It Matters

```bash
grep -F "config[0]" app.log        # brackets are literal
grep -F "$100 (approx)" prices.txt  # dollar and parentheses are literal
grep -F "a.b.c.d" hosts.txt
```

Searching for anything containing punctuation is where this comes up. IP addresses, version numbers, file paths, code snippets and money.

---

## 3. A Real-Life Analogy

Searching with quotation marks around the phrase.

Without them the search engine interprets your words. With them it looks for exactly what you typed. Sometimes interpretation helps and sometimes it is the problem.

---

## 4. It Is Also Faster

With no pattern to compile, `grep -F` uses a simpler and quicker matching algorithm.

On a small file nobody notices. Searching a multi gigabyte log for a fixed string, the difference is real.

---

## 5. Many Patterns at Once

```bash
grep -F -f patterns.txt access.log
```

`-f` reads patterns from a file, one per line. Combined with `-F` this is an efficient way to check a log against a list of a thousand known bad addresses.

```bash
grep -Fvf allowed.txt requests.log    # everything not on the allow list
```

---

## 6. Escaping Instead

```bash
grep "1\.2\.3" versions.txt     # escape each dot
grep -F "1.2.3" versions.txt    # or just do this
```

Both work. The second is easier to read and easier to get right, especially when the string came from somewhere else and you did not write it by hand.

---

## 7. The Three Together

| Command | Pattern handling | Use when |
|---|---|---|
| grep -F | None literal text | Searching for punctuation or fixed strings |
| grep | Basic expressions | Simple patterns like ^ and $ |
| grep -E | Extended expressions | Alternation grouping repetition |

Reach for `-F` more often than you probably do. A surprising number of confusing grep results are a punctuation character quietly acting as an operator.

---

