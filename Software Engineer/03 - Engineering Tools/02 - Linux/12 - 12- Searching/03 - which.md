# which

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/which

`which` tells you which program will actually run when you type a command. It answers a question that comes up whenever two versions of something are installed.

---

## 1. Searching PATH

![which searching PATH and reporting the first match](../images/which/1785568892219-214877397.png)

```bash
which python3
/usr/bin/python3

which -a python3      # every match, in PATH order
/usr/local/bin/python3
/usr/bin/python3
```

`-a` is the interesting one. When two versions exist, the first line is the one that runs and the rest are shadowed.

---

## 2. The Problem It Solves

```bash
python3 --version
Python 3.9.2

which -a python3
/usr/local/bin/python3
/usr/bin/python3
```

You installed Python 3.12 and the system still reports 3.9. `which -a` shows you why. An older binary sits earlier in `PATH` and wins.

```bash
echo $PATH | tr ':' '\n'    # read PATH one directory per line
```

---

## 3. A Real-Life Analogy

Two people in an office with the same first name.

You call the name and one of them answers. Which one depends on who is closest to the door. Knowing that explains a lot of confusion.

---

## 4. It Only Sees Programs

```bash
which cd
# nothing
```

`cd` is built into the shell and is not a file, so `which` finds nothing. The same applies to aliases and shell functions.

```bash
type cd          # cd is a shell builtin
type -a python3  # covers builtins, aliases and files
```

`type` is the better tool for this reason. It understands everything the shell might run, not just files on disk.

---

## 5. In Scripts

```bash
if ! which docker > /dev/null 2>&1; then
    echo "docker is not installed"
    exit 1
fi
```

A dependency check at the top of a script. It fails immediately with a clear message rather than halfway through with a command not found.

```bash
command -v docker >/dev/null || { echo "need docker"; exit 1; }
```

`command -v` is the portable version and is what most style guides recommend, since `which` behaves differently across systems.

---

## 6. Exit Status

```bash
which nonexistent
echo $?     # 1, meaning not found
```

Zero means found and non-zero means not found. That is what makes the script checks above work without parsing any output.

---

