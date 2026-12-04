# find

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/find

`find` walks a directory tree and tests each thing it meets. The syntax is unlike any other command and it is worth the hour it takes to learn.

---

## 1. Where What Then Do

![find walking a tree and testing each entry](../images/find/1785574688671-222845489.png)

```bash
find . -name "*.log"
find /var -type d -name "cache"
find . -mtime -7                  # changed in the last week
find . -size +100M
```

The path comes first, then the tests, then optionally an action. Getting the order wrong gives an error that does not explain itself.

---

## 2. The Tests

| Test | Matches |
|---|---|
| -name "*.log" | Filename case sensitive |
| -iname "*.LOG" | Filename case insensitive |
| -type f / -type d | Regular files / directories |
| -mtime -7 | Modified in the last 7 days |
| -size +100M | Larger than 100 MB |
| -user asha | Owned by a user |
| -perm 777 | An exact permission mode |

---

## 3. Quote the Pattern

```bash
find . -name *.log            # the shell expands it first
find . -name "*.log"          # find sees the pattern
```

Without quotes the shell expands the glob against the current directory, and `find` receives whatever that produced. The error message is confusing enough that this is worth checking first.

---

## 4. A Real-Life Analogy

Searching a building room by room with a checklist.

You open every door and apply the same tests. Anything that passes gets acted on, which is why find is slow and thorough where a database lookup is fast and stale.

---

## 5. Doing Something With Each Result

```bash
find . -name "*.tmp" -delete
find . -name "*.log" -exec gzip {} \;
find . -name "*.log" -exec gzip {} +
find . -name "*.txt" -print0 | xargs -0 rm
```

`{}` is the filename and `\;` ends the command. Using `+` instead batches many files into one call, which is dramatically faster.

---

## 6. Combining Tests

```bash
find . -name "*.log" -size +10M
find . \( -name "*.log" -o -name "*.txt" \)
find . -type f ! -name "*.md"
find . -maxdepth 1 -type f
```

Tests are combined with AND by default. `-o` is OR, `!` is NOT, and the parentheses need escaping because the shell would otherwise take them.

---

## 7. Look Before You Delete

```bash
find /tmp -name "*.tmp" -mtime +7             # list first
find /tmp -name "*.tmp" -mtime +7 -delete     # then act
```

Run it once without the action. `find` with `-delete` and a slightly wrong test is one of the fastest ways to lose data on a server.

---

