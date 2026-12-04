# find

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/find-searching

An earlier module introduced `find` for locating files by name. This topic is about using it as a real search tool, with the tests that make it worth the awkward syntax.

---

## 1. It Walks and Checks

![find walking the disk now against locate reading an index](../images/find-searching/1785568891787-348008017.png)

`find` opens every directory and tests every file. That is slow on a large tree and it is always accurate, because nothing is cached.

---

## 2. Searching by Size

![The find tests you will actually use](../images/find-searching/1785568891787-319175340.png)

```bash
find / -type f -size +1G 2>/dev/null       # files over a gigabyte
find /var -type f -size +100M              # over a hundred megabytes
find . -type f -size -1k                   # tiny files
```

This is the command for a full disk. `du` tells you which directory is big and `find` tells you which individual files are.

---

## 3. Searching by Time

```bash
find . -mtime -1        # modified in the last day
find . -mtime +90       # not touched for over ninety days
find . -mmin -30        # changed in the last thirty minutes
```

`-mmin -30` is the one to remember when something just broke. Whatever changed in the last half hour is a very short list and usually contains the cause.

---

## 4. Searching by Owner and Permission

```bash
find /home -user asha              # owned by a user
find / -perm -4000 2>/dev/null     # setuid programs
find /var/www -perm 777            # world writable, a security problem
```

That second one is a standard security check. A setuid program runs as its owner, so an unexpected one owned by root deserves investigation.

---

## 5. A Real-Life Analogy

Searching a building room by room with a checklist.

You are not looking for one name. You are looking for anything matching a description, which means opening every door and comparing.

---

## 6. Combining Tests

```bash
find /var/log -type f -name '*.log' -size +50M -mtime +30
find . -name '*.tmp' -o -name '*.bak'      # either one
find . -type f ! -name '*.md'              # everything except
```

Tests are joined with and by default. `-o` means or and `!` negates. Parentheses work too and must be escaped from the shell.

---

## 7. Acting on the Results

```bash
find /var/log -name '*.log' -mtime +90 -delete
find . -name '*.sh' -exec chmod +x {} +
find . -name '*.jpg' -exec cp {} /backup/ \;
```

Run it once without the action. Read the list. Then add `-delete` or `-exec`. There is no undo and the pattern that looked right is sometimes not.

---

