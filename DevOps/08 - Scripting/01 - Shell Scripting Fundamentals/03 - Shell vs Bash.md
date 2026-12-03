# Shell vs Bash

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-shell-vs-bash

Atharv was a site reliability engineer at a SaaS company in Gurugram that ran its API on 8 Ubuntu 22.04 servers. Logs grew fast, so Atharv wrote a small cleanup script: if the `/var` disk was above 80%, delete API logs older than three days. Atharv tested it on a server with `./cleanup.sh`, watched it free 6 GB, and added a crontab line on all 8 servers: `0 * * * * sh /opt/scripts/cleanup.sh`.

Nine days later, three servers hit 100% disk within an hour of each other. The API returned errors for 35 minutes and about 14,000 requests failed. The cleanup script had run every hour, 216 times on each server, and done nothing each time. Every run printed one line, `/opt/scripts/cleanup.sh: 3: [[: not found`, into a cron mail nobody read, and every run exited with code 0.

The script was written for bash. The crontab line ran it with `sh`, and on Ubuntu `sh` is not bash at all. This lesson explains that difference, which catches almost every engineer once.

![Map of this topic. A black header node, Shell vs Bash, points to six parts in a dashed box. Shell is a category, and bash is one member. Bashisms, features sh does not have. The shell family, sh, bash, dash, ash and zsh. Atharv's silent failure, sh script.sh in cron. What /bin/sh really is, which differs by distro. And interview questions, what they really ask.](../images/scripting-shell-vs-bash/1796026014351-37428747.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Shell Is the Category, Bash Is One Shell

> 💡 **In one line**
> 
> A shell is any program that reads commands and runs them, sh usually means the POSIX standard shell language, and bash is one popular shell that supports that standard plus many extra features of its own.

"Shell" is a general word, like "browser". Chrome is a browser, and so is Firefox. In the same way, bash is a shell, and so are dash, zsh, ksh and BusyBox ash. They all run commands, pipes and redirects the same way, but each adds its own features.

**sh** is the confusing one. It started as the Bourne shell, written by Stephen Bourne for Unix in 1979. Today `sh` mostly means the language defined by the **POSIX** standard, and `/bin/sh` on a Linux server is a link to whichever real shell the distribution picked to play that role.

**bash**, the Bourne Again SHell, was written by Brian Fox for the GNU Project in 1989. It understands POSIX sh scripts and adds arrays, `[[ ]]`, brace expansion, `source` and much more. Those extras are called **bashisms**.

> Every bash script is a shell script. Not every shell can run a bash script.

---

## 2. The Shell Family You Will Meet

![The shell family. At the top in black is POSIX sh, a standard and not a program. Below it, in one row: bash, highlighted yellow, which is sh on RHEL and Amazon Linux. dash, which is sh on Ubuntu and Debian. BusyBox ash, which is sh on Alpine. In a second row, in grey: zsh, the macOS login shell, and ksh, found on older Unix systems.](../images/scripting-shell-vs-bash/1796026015292-499136187.png)

*One standard, several programs. Which one answers to /bin/sh depends on the system.*

| Shell | Where you meet it | Good to know |
|---|---|---|
| bash | Default login shell on most Linux servers, GitHub Actions `run:` steps on Linux | Most features, most common for DevOps scripts |
| dash | `/bin/sh` on Ubuntu and Debian | Small and fast, strict POSIX, no bashisms |
| BusyBox ash | `/bin/sh` in Alpine containers | Tiny; Alpine has no bash unless you install it |
| zsh | Default login shell on macOS since Catalina (10.15) | Interactive favourite; scripts still usually target bash or sh |
| ksh | AIX and older Unix systems | Korn shell; inspired many bash features |
| fish | Some developer laptops | Friendly, but not POSIX compatible at all |

macOS deserves a warning. It still ships `/bin/bash`, but at version 3.2 from 2007, because newer bash versions use the GPLv3 licence. Features like `mapfile` or `${var,,}` fail there. Install a current bash with Homebrew if you test scripts on a Mac.

---

## 3. What /bin/sh Really Is on Your Server

These commands tell you which shell you are in and what `sh` points to. They are read only and safe anywhere.

```bash
echo "$SHELL"
ps -p $$ -o comm=
readlink -f /bin/sh
bash --version | head -1
```

*`$SHELL` is your login shell from the user database. `ps -p $$` shows the shell actually running right now. `readlink -f` follows the /bin/sh link to the real program.*

On an Ubuntu 24.04 server the output looks like this; your version may differ slightly:

```plaintext
/bin/bash
bash
/usr/bin/dash
GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
```

Run the same commands on Amazon Linux 2023 and the third line changes to `/usr/bin/bash`. On RHEL, Fedora and Amazon Linux, `sh` is bash running in POSIX mode, and that mode still accepts most bashisms. That is exactly why a script can pass on one distribution and break on another.

| System | /bin/sh points to | Bashisms under sh |
|---|---|---|
| Ubuntu, Debian | dash | Fail |
| RHEL, Fedora, Amazon Linux | bash in POSIX mode | Mostly work |
| Alpine Linux | BusyBox ash | Some work, many fail, arrays fail |
| macOS | bash 3.2 in POSIX mode by default | Mostly work, old version |

---

## 4. Bashisms and Their POSIX Equivalents

If a script must run under plain `sh`, avoid these features or use the portable form.

| Bash feature | Example | POSIX sh way |
|---|---|---|
| Double bracket test | `[[ $a == prod ]]` | `[ "$a" = prod ]` |
| Arrays | `servers=(web-01 web-02)` | `set -- web-01 web-02`, then `"$@"` |
| Brace ranges | `for i in {1..5}` | `while` loop with a counter, or `seq 1 5` |
| echo with -e | `echo -e "a\tb"` | `printf 'a\tb\n'` |
| source | `source ./env.sh` | `. ./env.sh` |
| Case change | `${env,,}` | `tr '[:upper:]' '[:lower:]'` |
| function keyword | `function deploy {` | `deploy() {` |

Here is a small script written in plain POSIX sh. It runs the same on dash, ash and bash.

```bash
#!/bin/sh
set -- web-01 web-02 web-03
for server in "$@"; do
  printf 'Checking %s\n' "$server"
done
i=0
while [ "$i" -lt 3 ]; do
  i=$((i + 1))
done
. ./env.sh
env_name=$(printf '%s' "PROD" | tr '[:upper:]' '[:lower:]')
if [ "$env_name" = "prod" ]; then
  printf 'Production, %s tries\n' "$i"
fi
```

*Tested under dash. `set --` replaces the positional arguments, the usual POSIX stand in for a simple array.*

```plaintext
Checking web-01
Checking web-02
Checking web-03
Production, 3 tries
```

---

## 5. How Atharv's Script Failed Without Failing

Atharv's script started with `#!/bin/bash` and used `[[ ]]`:

```bash
#!/bin/bash
used=$(df --output=pcent /var | tail -1 | tr -dc '0-9')
if [[ $used -gt 80 ]]; then
  find /var/log/api -name '*.log' -mtime +3 -delete
  echo "cleaned, disk was ${used}%"
fi
```

*cleanup.sh, version one. Valid bash, and shellcheck has no complaints because the shebang says bash.*

The script itself was fine. The way it was started was not.

![Two ways of starting the same file. On the left, ./cleanup.sh runs the file as a program. The kernel reads the shebang #!/bin/bash, and bash runs it, highlighted in yellow:       works and the disk is cleaned. On the right, sh cleanup.sh, which the cron line used. The shebang is ignored because sh treats it as a comment, and /bin/sh is dash. The black result:   : not found, the if is treated as false, and the script exits 0.](../images/scripting-shell-vs-bash/1796026015995-56742247.png)

*Running a file with sh ignores the shebang. The script never got bash.*

When you type `sh cleanup.sh`, you choose the interpreter yourself. dash opens the file, treats `#!/bin/bash` as an ordinary comment and runs the rest. Under dash, `[[` is just an unknown command. It fails with code 127, `if` treats that as false, the `find` never runs, and the script ends with code 0. You can reproduce the exact message:

```bash
sh /opt/scripts/cleanup.sh
echo "exit code: $?"
```

```plaintext
/opt/scripts/cleanup.sh: 3: [[: not found
exit code: 0
```

> 💡 **The silent part**
> 
> A failed test inside if never stops a script, even with set -e, because if is designed to handle failure. So a bashism in a condition does not crash under dash. It quietly picks the else path, and the script reports success.

---

## 6. Choosing: Write for bash or for sh?

There is no single right answer. Decide per script, and then make the choice explicit.

1. **Ask where it will run.** Ubuntu servers, CI runners and Debian based images always have bash available. Minimal Alpine or distroless images may not.
2. **If bash is available, use bash.** Start with `#!/usr/bin/env bash` or `#!/bin/bash` and enjoy arrays, `[[ ]]` and `set -o pipefail`.
3. **If the script must run anywhere, write POSIX sh.** Container entrypoints for Alpine images and installers are the usual cases. Start with `#!/bin/sh` and avoid bashisms.
4. **Run it the way its shebang says.** Use `./script.sh`, or call the matching interpreter. Never `sh` a bash script.
5. **Lint for the right shell.** shellcheck reads the shebang. Run `shellcheck -s sh` to check a file as POSIX sh.

Linting Atharv's script as POSIX sh would have caught the problem before it ever reached a server:

```bash
shellcheck -s sh cleanup.sh
```

```plaintext
In cleanup.sh line 3:
if [[ $used -gt 80 ]]; then
   ^----------------^ SC3010 (warning): In POSIX sh, [[ ]] is undefined.
```

Atharv fixed both sides. The crontab now runs `/opt/scripts/cleanup.sh` directly so the shebang decides, and a POSIX version of the script is kept for the team's Alpine based jobs:

```bash
#!/bin/sh
set -eu
used=$(df -P /var | awk 'NR==2 {gsub("%", ""); print $5}')
if [ "$used" -gt 80 ]; then
  find /var/log/api -name '*.log' -mtime +3 -delete
  echo "cleaned, disk was ${used}%"
fi
```

*cleanup.sh, POSIX version. `df -P` is the portable output format; `--output` exists only in GNU df.*

Shellcheck now runs on every script in the team's CI. In the following month the 8 servers never went above 74% disk, and two more `sh` versus `bash` mistakes were caught in review instead of in production.

---

## 7. Common Myths

**✅ Pros**

- Reality: sh is a standard; /bin/sh is dash, bash or ash depending on the system.
- Reality: the shebang is only used when the file is run as a program, not when passed to sh.
- Reality: bash scripts are fine wherever bash is guaranteed, which is most servers and CI runners.
- Reality: zsh is great interactively, but scripts should target bash or sh explicitly.

**❌ Cons**

- Myth: sh and bash are the same program with two names.
- Myth: a #!/bin/bash line means the script always runs in bash.
- Myth: you must always write POSIX sh to be professional.
- Myth: if a script works in my Mac terminal, it works on every server.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running bash scripts with `sh script.sh` | dash ignores the shebang and bashisms fail | Run `./script.sh` or `bash script.sh` |
| `#!/bin/sh` on a script full of arrays | Breaks on Ubuntu and Alpine | Use a bash shebang, or remove the bashisms |
| Testing only on a Mac | Old bash 3.2 or zsh hides real behaviour | Test in a container of the target distro |
| Assuming bash exists in containers | Alpine images fail to start with no such file or directory | Install bash or write POSIX sh |
| Reading `$SHELL` to find the current shell | It shows the login shell, not the running one | Use `ps -p $$ -o comm=` |
| Ignoring cron mail and exit codes | Silent failures run for days | Log output and alert on failures |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between sh and bash? | sh is the POSIX standard shell; bash is a superset with extras |
| What is /bin/sh on Ubuntu and on RHEL? | dash on Ubuntu and Debian, bash in POSIX mode on RHEL |
| Why does ./script.sh work but sh script.sh fail? | sh ignores the shebang and runs the file with dash |
| Name some bashisms. | `[[ ]]`, arrays, `{1..5}`, `source`, `echo -e` |
| Why might an entrypoint fail on Alpine? | No bash by default, /bin/sh is BusyBox ash |

#### A weak answer and a strong one

> sh is the old shell and bash is the new improved version of it, so they mostly work the same.

> sh is the POSIX shell language, and /bin/sh links to a real shell that depends on the distro: dash on Ubuntu, bash in POSIX mode on RHEL, BusyBox ash on Alpine. bash supports POSIX plus extras like arrays and double brackets. I once found a cron job calling sh on a bash script, so [[ was not found, the if quietly went false and logs filled the disk. Now I run scripts by their shebang and lint with shellcheck.

The strong answer names real systems, explains the mechanism and shows the candidate has debugged this in production.

---

## 10. Try This Today

About 15 minutes on an Ubuntu VM, WSL or a free tier Ubuntu instance.

- **Look:** run `readlink -f /bin/sh` and `ps -p $$ -o comm=` and note the answers.
- **Break:** save a file with `#!/bin/bash` and `if [[ 1 -eq 1 ]]; then echo yes; fi`. Run it with `bash`, then with `sh`, and compare.
- **Measure:** after the `sh` run, print `$?` and notice the exit code is 0.
- **Fix:** rewrite the test as `[ 1 -eq 1 ]`, run `shellcheck -s sh` on it and confirm both shells print yes.

> **Note**
> 
> If Docker is installed, run `docker run --rm -it alpine:3.20 sh` and try `bash` inside it. The command is not found, which is the reason many container entrypoints are written in POSIX sh.

---

## 11. Key Takeaways

- Shell is the category; bash, dash, ash and zsh are shells; sh is the POSIX standard.
- /bin/sh is dash on Ubuntu and Debian, bash in POSIX mode on RHEL and Amazon Linux, BusyBox ash on Alpine.
- Bashisms like `[[ ]]` and arrays fail under dash, often silently inside an `if`.
- `sh script.sh` ignores the shebang; run scripts by their shebang instead.
- Use bash where it is guaranteed, POSIX sh where it may not be, and lint with shellcheck for the right shell.
- Next up is **Script Execution**, which covers shebangs, permissions, PATH and the different ways a script can be run and why the results differ.
