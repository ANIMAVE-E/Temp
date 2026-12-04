# pwd

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/pwd

The terminal is a place with no windows. There is no title bar telling you which folder you are in.

`pwd` is how you ask.

---

## 1. Print Working Directory

That is the whole name and the whole job.

![pwd reporting the absolute path of your current directory](../images/pwd/1785520297363-665610939.png)

```bash
pwd
/home/asha/projects
```

It always prints an absolute path starting at `/`. There is never any ambiguity about where you are.

---

## 2. Why You Need It

Relative commands depend entirely on where you are standing. `rm -rf old` deletes a folder called old in your current directory. Which one that is depends on a fact you might have wrong.

Running `pwd` before anything destructive costs nothing. It is the cheapest safety check on the system.

---

## 3. A Real-Life Analogy

The you are here marker on a shopping centre map.

Every direction on that map is useless until you know which dot is you. Turn left is not an instruction anyone can follow without it.

---

## 4. The Prompt Usually Shows It

Most shells put the current directory in the prompt already, which is why beginners rarely type `pwd`.

But the prompt often shortens it. It may show only the last folder name, or replace your home with `~`. When you need the exact full path, ask for it.

```bash
echo $PWD    # the shell keeps it in a variable too
```

---

## 5. Where It Actually Matters

Scripts are the real use. A script may be run from anywhere, and a relative path inside it means something different each time.

```bash
#!/bin/bash
# Work relative to the script and not to wherever it was launched from
cd "$(dirname "$0")"
echo "Running in $(pwd)"
```

Without that, a cron job or a colleague running your script from a different folder gets different behaviour, and the failure is confusing because the script itself looks correct.

---

## 6. Symbolic Links

There is one subtlety. If you reached a directory through a symbolic link, `pwd` shows the path you took rather than the real one.

```bash
pwd     # the path you walked through
pwd -P  # the real physical path with links resolved
```

Use `-P` when you need certainty about which actual directory you are in.

---

