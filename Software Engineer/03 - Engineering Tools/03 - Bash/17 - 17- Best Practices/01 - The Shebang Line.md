# The Shebang Line

*Bash › 17: Best Practices*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/the-shebang-line

The first line of a script tells the system which interpreter to use. Without it, what happens depends on who runs the file and how.

---

## 1. Two Characters and a Path

![The kernel reading the shebang and starting the interpreter](../images/the-shebang-line/1785574693443-525531959.png)

```bash
#!/bin/bash
echo "hello"
```

The `#!` must be the very first two bytes of the file. A blank line or a space before it and the line is just a comment.

---

## 2. What Actually Happens

When you run `./script.sh`, the kernel reads the first line, finds the interpreter path and starts that program with your file as its argument.

```bash
./script.sh            # becomes /bin/bash ./script.sh
```

This is why a script with no shebang can still work. Your shell falls back to running it itself, which stops being true the moment something else executes it.

---

## 3. A Real-Life Analogy

A label on a document saying which language it is written in.

A reader who guesses will usually be right and will occasionally be badly wrong. The label removes the guess.

---

## 4. bash Against sh

```bash
#!/bin/bash        # Bash features available
#!/bin/sh          # POSIX only, more portable
```

On many systems `/bin/sh` is not Bash. Arrays, `[[ ]]` and `local` are Bash extensions and will fail under a stricter shell.

If the script uses any of them, say `bash` and mean it.

---

## 5. The env Form

```bash
#!/usr/bin/env bash        # finds bash on PATH
#!/bin/bash                 # a fixed location
```

Bash lives in `/usr/local/bin` on BSD and on macOS with Homebrew. `env` finds whichever one is first on the path, which is usually the newer one.

The fixed path is more predictable and matters when a script runs under `sudo` with a sanitised environment.

---

## 6. Arguments in the Shebang

```bash
#!/bin/bash -e             # works
#!/usr/bin/env bash -e     # does not work reliably

#!/usr/bin/env bash
set -euo pipefail          # do it here instead
```

Only one argument can be passed through a shebang, and the `env` form does not handle it portably. Putting the options on a `set` line is clearer anyway.

---

## 7. When It Is Ignored

```bash
bash script.sh          # shebang ignored, bash was named
sh script.sh            # shebang ignored, runs under sh
source script.sh        # runs in the current shell
./script.sh             # shebang used
```

Naming the interpreter overrides the line entirely. A script that works with `bash script.sh` and fails with `./script.sh` almost always has the wrong shebang or is not executable.

---

