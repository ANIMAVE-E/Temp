# Shebang (#!/bin/bash)

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-shebang-binbash

Viraj worked on the platform team of a payments company in Chennai. The order database ran on 12 Ubuntu servers, and Viraj had written a small disk check that posted to the team's Slack channel whenever a disk crossed 80%. It used a bash array to list the mount points. Viraj tested it in the terminal with `./check_disk.sh`, saw the right output, added it to cron every five minutes, and moved on.

Three days later a database server hit 100% disk at 11:40 AM and stopped accepting writes. Checkout failed for 20 minutes during a sale. Nobody had been warned, because the alert script had not run successfully even once under cron. Every five minutes it died with `Syntax error: "(" unexpected`, and Ubuntu quietly discarded the error because no mail server was installed.

The script was missing one line at the top: `#!/bin/bash`. This lesson explains why that line matters so much and what happens without it.

![Map of this topic. A black header node labelled Shebang, hash bang bin bash, points to a dashed box with six parts. Top row: what hash bang means, the kernel reads line 1, in yellow. Ways to run a script: dot slash, bash and source. sh is not bash, dash on Ubuntu. Bottom row: /bin/bash versus env, a fixed path or a PATH lookup, in yellow. Viraj's silent cron, 3 days without alerts. Interview questions, what they really ask, in grey.](../images/linux-shebang-binbash/1796021783664-976381641.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shebang Is

> 💡 **In one line**
> 
> A shebang is the first line of a script, starting with `#!` followed by the full path of an interpreter, which tells the Linux kernel which program should run the file when you execute it directly.

The name comes from the two characters: *hash* (#) and *bang* (!). It only works on the very first line, and the `#!` must be the first two bytes of the file. No blank line, no space before it, no invisible byte order mark.

```bash
#!/bin/bash
set -euo pipefail
echo "Running on $(hostname -s) with bash ${BASH_VERSION}"
```

*A minimal bash script. The shebang names the interpreter; line 2 turns on strict mode.*

To the interpreter, the shebang is just a comment, because `#` starts a comment in bash, Python, Perl and most scripting languages. To the kernel, it is an instruction.

---

## 2. How the Kernel Uses the Shebang

When you type `./check_disk.sh`, bash asks the kernel to run the file using the `execve()` system call. The kernel looks at the first bytes. A compiled program starts with the ELF signature. A script starts with `#!`, so the kernel reads the rest of that line, starts that interpreter, and passes your script's path to it as an argument.

![How the kernel handles a shebang, in two rows. Top row: you run ./check_disk.sh. The execve system call in the kernel reads the first bytes. It finds hash bang and reads /bin/bash, in yellow. Bottom row: the kernel starts /bin/bash ./check_disk.sh, in yellow. bash skips line 1 because the hash makes it a comment. Finally, in black, the script runs in bash.](../images/linux-shebang-binbash/1796021784482-281213977.png)

*The kernel, not your shell, reads the shebang.*

You can see those first bytes yourself. The output below is from an Ubuntu 24.04 server; any Linux will show the same bytes for the same file.

```bash
head -c 16 check_disk.sh | xxd
file check_disk.sh
```

```plaintext
00000000: 2321 2f62 696e 2f62 6173 680a 7365 7420  #!/bin/bash.set 
check_disk.sh: Bourne-Again shell script, ASCII text executable
```

`23 21` are the bytes for `#!`, and `0a` is the newline that ends the shebang line. On Linux the kernel reads at most 256 bytes of this line, and everything after the interpreter path is passed as a single argument. That detail matters in section 5.

---

## 3. Three Ways to Run a Script

How you start a script decides whether the shebang is used at all. This is the source of a lot of "works for me" bugs.

| How you run it | Needs execute permission? | Uses the shebang? | Runs in |
|---|---|---|---|
| ./check_disk.sh | Yes, chmod +x | Yes | A new process with the interpreter named in line 1 |
| bash check_disk.sh | No, only read | No, line 1 is just a comment | A new bash process |
| sh check_disk.sh | No | No | A new sh process, which is dash on Ubuntu |
| source check_disk.sh or . check_disk.sh | No | No | Your current shell, so variables and cd stay |
| /opt/ops/check_disk.sh from cron | Yes | Yes, if present | Started through /bin/sh -c by cron |

```bash
chmod +x check_disk.sh
./check_disk.sh
bash -n check_disk.sh
```

*`bash -n` checks syntax without running anything.*

If you forget `chmod +x`, the shell answers `bash: ./check_disk.sh: Permission denied`. The same message appears when the file sits on a file system mounted with `noexec`, which is common for `/tmp` on hardened servers.

---

## 4. Why sh Is Not bash

Many people assume `/bin/sh` is bash. On Debian and Ubuntu it is **dash**, a small, fast POSIX shell that does not support bash extras. On RHEL, Rocky Linux and Amazon Linux it points to bash. On Alpine, the base of many Docker images, `/bin/sh` is BusyBox ash and bash is not installed by default.

```bash
readlink -f /bin/sh
```

*Run on Ubuntu 24.04 and then on Amazon Linux 2023.*

```plaintext
/usr/bin/dash
/usr/bin/bash
```

| Feature | bash | dash (POSIX sh) |
|---|---|---|
| Arrays: list=(a b c) | Yes | No, Syntax error: "(" unexpected |
| [[ ... ]] tests | Yes | No, [[: not found |
| (( count++ )) arithmetic | Yes | No; use $(( )) instead |
| ${var//old/new} replace all | Yes | No, Bad substitution |
| source file | Yes | No; use . file |
| function name { } | Yes | No; use name() { } |

These bash only features are often called *bashisms*. If your script uses any of them, its shebang must say bash. If you truly need it to run on any POSIX shell, write `#!/bin/sh` and test it with `dash` or `shellcheck -s sh`.

---

## 5. #!/bin/bash or #!/usr/bin/env bash

There are two popular ways to point at bash, and both are correct in the right place.

| Shebang | How it finds the interpreter | Best for |
|---|---|---|
| #!/bin/bash | Fixed path, no lookup | Servers and images you control; cron and systemd jobs |
| #!/usr/bin/env bash | env searches PATH for bash | Scripts shared across Linux, macOS and BSD, or a newer bash installed elsewhere |
| #!/bin/sh | Fixed path to the system POSIX shell | Small portable scripts with no bashisms |
| #!/usr/bin/env python3 | env searches PATH, so a virtualenv's python3 wins | Python tools and scripts |
| #!/usr/bin/env -S bash -eu | env splits the rest into separate arguments | Passing more than one flag on Linux (GNU coreutils 8.30 or later) |

The `env` form depends on `PATH`, and cron's PATH is tiny, so a bash found only in `/usr/local/bin` may not be found there. The fixed path form fails on systems where bash lives somewhere else, such as FreeBSD.

> **Note**
> 
> Put options like `-e` on line 2 as `set -euo pipefail`, not on the shebang line. Someone will eventually run `bash script.sh`, which ignores the shebang and its flags, but never skips line 2.

---

## 6. Shebangs for Other Languages

The kernel does not care which language it is. Any interpreter path works. Here is a Python version of the disk check:

```python
#!/usr/bin/env python3
import shutil
import sys

total, used, free = shutil.disk_usage("/")
pct = used * 100 // total
print(f"root disk at {pct}%")
sys.exit(1 if pct >= 80 else 0)
```

*`disk_check.py`: make it executable and run it like any command.*

```bash
chmod +x disk_check.py
./disk_check.py
echo "exit code: $?"
```

```plaintext
root disk at 63%
exit code: 0
```

The same idea gives you `#!/usr/bin/env node` for Node.js tools and `#!/usr/bin/awk -f` for awk programs. The file extension means nothing to Linux; only the shebang and the execute bit matter.

---

## 7. When the Shebang Is Missing or Broken

Without a shebang, `execve()` fails with the error `ENOEXEC`, and the shell that tried to run the file decides what to do. bash runs it itself in a child bash. dash hands it to `/bin/sh`, which on Ubuntu is dash again. So the same file behaves differently depending on who launched it.

![Decision diagram. A yellow diamond asks whether line 1 starts with hash bang. If yes, the kernel starts that interpreter, leading to a black outcome: the same interpreter whether run from a terminal or cron. If no, execve fails with ENOEXEC, leading to a black outcome: the calling shell guesses, bash in a terminal and dash under cron.](../images/linux-shebang-binbash/1796021785185-190728015.png)

*Without a shebang, the interpreter depends on who started the script.*

| Error you see | Cause | Fix |
|---|---|---|
| Permission denied | No execute bit, or a noexec mount | chmod +x, or run from a normal folder |
| /bin/bash^M: bad interpreter: No such file or directory | Windows CRLF line endings; the path ends in a carriage return | sed -i 's/\r$//' file or dos2unix file |
| bad interpreter: No such file or directory | Interpreter not at that path, for example bash on Alpine | Install it, or fix the path |
| Syntax error: "(" unexpected | bash syntax run by dash | Add #!/bin/bash and run it directly |
| [[: not found | dash does not know [[ | Same fix, or use [ ] for POSIX |

```plaintext
bash: ./deploy.sh: /bin/bash^M: bad interpreter: No such file or directory
```

*The classic error after editing a script in a Windows editor. `file deploy.sh` would report *with CRLF line terminators*.*

---

## 8. Viraj's Fix, Step by Step

Here is the old script as cron saw it, and the error it produced on every run:

```bash
THRESHOLD=80
mounts=(/ /var/lib/postgresql)
for m in "${mounts[@]}"; do
  echo "$m $THRESHOLD"
done
```

*The first lines of the old `check_disk.sh`: no shebang, and a bash array on line 2.*

```plaintext
/opt/ops/check_disk.sh: 2: Syntax error: "(" unexpected
```

In Viraj's terminal, bash ran the file itself and the array worked. Cron runs each job through `/bin/sh -c`, so dash got the file and choked on line 2. The repaired script:

```bash
#!/bin/bash
set -euo pipefail

readonly THRESHOLD=80
readonly WEBHOOK_URL="${WEBHOOK_URL:?set WEBHOOK_URL in the crontab}"
mounts=(/ /var/lib/postgresql)

for m in "${mounts[@]}"; do
  used=$(df --output=pcent "$m" | tail -1 | tr -d ' %')
  if (( used >= THRESHOLD )); then
    curl -fsS -X POST -H 'Content-Type: application/json' \
      -d "{\"text\":\"$(hostname -s): $m at ${used}%\"}" "$WEBHOOK_URL"
  fi
done
```

*Shebang on line 1, strict mode on line 2, and it passes `shellcheck`.*

1. **Add the shebang** `#!/bin/bash` as the very first line.
2. **Check the bytes** with `head -c 2 check_disk.sh | xxd` and `file check_disk.sh`.
3. **Set permissions** with `chmod 755 check_disk.sh`.
4. **Test the way cron runs it:** `env -i /bin/sh -c /opt/ops/check_disk.sh` gives an empty environment and the same shell cron uses, so the missing `WEBHOOK_URL` fails loudly instead of being picked up from your session.
5. **Keep cron output** by appending `>> /var/log/check_disk.log 2>&1` to the crontab line.
6. **Add shellcheck to CI**; it warns with SC2148 when a script has no shebang.

> 💡 **What changed**
> 
> The logic of the script was always right. What Viraj learned is that a script without a shebang has no fixed interpreter, so it behaves one way in a terminal and another way under cron. With line 1 in place, the alert fired at 82% on the next busy day, two hours before it would have mattered.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: on Ubuntu and Debian, /bin/sh is dash, which rejects bash features.
- Reality: the .sh extension means nothing to Linux; the shebang and execute bit decide.
- Reality: bash script.sh ignores the shebang completely, including any flags on it.
- Reality: a script that works in your terminal can still fail under cron if line 1 is missing.

**❌ Cons**

- Myth: sh and bash are the same thing on every Linux.
- Myth: naming a file deploy.sh makes Linux run it with a shell.
- Myth: putting -e on the shebang line protects every way the script is run.
- Myth: if ./script.sh works for me, cron will run it the same way.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No shebang at all | Interpreter depends on the caller; cron uses dash | Always start with #!/bin/bash or #!/usr/bin/env bash |
| #!/bin/sh with bashisms | Fails on Ubuntu and Alpine | Say bash if you use bash features |
| Blank line or space before #! | Kernel does not see a shebang | #! must be the first two bytes |
| Saving with CRLF endings | bad interpreter with ^M | Set your editor to LF, or run dos2unix |
| Testing only with bash script.sh | Never exercises the shebang | Test with ./script.sh and through /bin/sh -c |

---

## 10. Interview Questions on This Topic

This is a favourite quick question in Linux and scripting rounds, and it often leads to a cron debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What does #!/bin/bash do? | Kernel reads it during execve and starts that interpreter with the script path |
| #!/bin/bash vs #!/usr/bin/env bash? | Fixed path vs PATH lookup; portability vs predictability |
| Does bash script.sh use the shebang? | No, bash is chosen explicitly and line 1 is a comment |
| Why does a script work by hand but fail in cron? | Missing shebang, dash as /bin/sh, minimal PATH |
| What is bad interpreter ^M? | CRLF line endings from Windows; fix with dos2unix or sed |

#### A weak answer and a strong one

> The shebang tells the script to use bash. You should always add it at the top.

> The shebang is the #! line the kernel reads during execve. It starts the named interpreter and passes the script path as an argument. It only matters when you run the file directly; bash script.sh ignores it. Without it, the calling shell decides, and under cron on Ubuntu that is dash, so arrays and [[ ]] break. I once traced three days of missing disk alerts to exactly that, and the fix was #!/bin/bash plus testing through /bin/sh -c.

The strong answer names the kernel and execve, explains when the shebang is ignored, and shows real debugging experience.

---

## 11. Try This Today

About 15 minutes on any Ubuntu machine, WSL, or a free tier cloud instance.

- **Make a bash only script:** create `arr.sh` with `list=(a b c)` and `echo "${list[1]}"`, and no shebang. Run `chmod +x arr.sh`.
- **Run it three ways:** `./arr.sh`, `bash arr.sh` and `sh arr.sh`. Note which one fails and why.
- **Simulate cron:** run `/bin/sh -c ./arr.sh` and read the error.
- **Fix it:** add `#!/bin/bash` as line 1 and repeat all four runs.
- **Break the line endings:** run `sed -i 's/$/\r/' arr.sh`, then `./arr.sh` and `file arr.sh`. Fix it with `sed -i 's/\r$//' arr.sh`.

---

## 12. Key Takeaways

- The shebang is the #! first line that tells the kernel which interpreter runs the script.
- It is used only when you execute the file directly; bash script.sh and source ignore it.
- /bin/sh is dash on Ubuntu, so bash features need a bash shebang.
- #!/bin/bash is predictable; #!/usr/bin/env bash is portable but depends on PATH.
- Put strict mode on line 2 and keep files in LF line endings.
- Next up is **Writing & Running Scripts**, which builds a complete script from scratch with arguments, exit codes, logging and safe ways to run it.
