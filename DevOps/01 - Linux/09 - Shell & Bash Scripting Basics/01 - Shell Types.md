# Shell Types

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-shell-types

Aditya had moved from backend work to the DevOps team at an HR and payroll software company in Hyderabad. About 2,000 client companies ran salaries on the platform, and on the last Friday of the month a payroll tax fix had to go live before 6 PM. For a year the team had deployed by running `./deploy.sh` from their MacBooks. Aditya's job that week was to move the deploy into a GitHub Actions pipeline so nobody had to run it from a laptop again.

The new pipeline step was one line: `sh deploy.sh v4.12.0`, inside a `debian:bookworm-slim` container. It failed instantly with *Syntax error: "(" unexpected* on line 4. Aditya reran it five times, checked the file for hidden Windows line endings, compared it byte by byte with the copy that worked on a laptop, and lost 70 minutes while support kept asking when the fix would land. The script was fine. The shell was different. This lesson explains why.

![Map of this topic. A black header node labelled Shell Types points to a dashed box with six parts. What a shell is, the command interpreter. Shells you will meet, bash, dash, zsh and ash. How a shell starts, as login, interactive or script. bash vs POSIX sh, why scripts break. Aditya's release, where one word fixed it. And interview questions, what they really ask.](../images/linux-shell-types/1796021512636-66416451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shell Actually Is

> 💡 **In one line**
> 
> A shell is the program that reads your commands, expands variables and wildcards, starts other programs and runs scripts, and Linux has several different shells that share a common core but differ in features and syntax.

When you SSH into a server, the kernel does not read what you type. A shell does. It shows the prompt, splits your line into words, expands `$HOME` and `*.log`, then asks the kernel to run the program. When you run a script, a shell reads it line by line in the same way.

The shell is just an ordinary program in `/usr/bin`. That is why a server can have several installed at once, why each user can pick a different one, and why the same script can behave differently depending on which shell runs it.

> Your script is not written in "Linux". It is written in the language of one particular shell.

---

## 2. The Shells You Will Meet

Most shells descend from the original Bourne shell `sh` from Unix in the late 1970s. The POSIX standard later defined what a portable `sh` must support, and every shell below implements at least most of that core.

| Shell | Where you meet it | What it is good at |
|---|---|---|
| sh (POSIX) | The name /bin/sh on every system; it points to a real shell | Portable scripts that run anywhere |
| bash | Default login shell on Ubuntu, RHEL, Rocky, Amazon Linux | Interactive use and scripts with arrays, [[ ]] and more |
| dash | /bin/sh on Ubuntu and Debian | Very fast, small, strict POSIX; boots and system scripts |
| zsh | Default login shell on macOS since Catalina | Interactive comfort: completion, themes, plugins |
| BusyBox ash | /bin/sh in Alpine container images | Tiny size for containers and embedded systems |
| ksh | Older enterprise Unix and some AIX shops | Scripting features that inspired bash |
| fish | Developer laptops | Friendly interactive use; not POSIX compatible |

Two facts from this table cause most real world confusion. On Ubuntu and Debian, `/bin/sh` is **dash**, not bash. On RHEL and its relatives, `/bin/sh` is **bash** running in POSIX mode. A script that leans on bash features can pass every test on RHEL and then fail on the first Ubuntu box or Debian container.

---

## 3. How a Shell Starts: Login, Interactive and Script

The same bash binary behaves differently depending on how it was started, mostly in which startup files it reads.

![How bash decides which startup files to read, top to bottom. A black node, bash starts, branches into three kinds of shell. A login shell, from SSH, su with a dash, or the console, reads /etc/profile then ~/.profile, highlighted in yellow. An interactive non-login shell, such as a new terminal tab, reads ~/.bashrc with aliases and prompt, highlighted in yellow. A non-interactive shell, used for scripts and cron jobs, reads no rc files and only BASH_ENV if it is set, shown in grey.](../images/linux-shell-types/1796021513326-624792415.png)

*Scripts and cron jobs do not read your .bashrc, which explains many "it works in my terminal" bugs.*

- **Login shell:** started when you log in over SSH or with `su -`. bash reads `/etc/profile`, then the first of `~/.bash_profile`, `~/.bash_login` or `~/.profile`. On Ubuntu, `~/.profile` in turn loads `~/.bashrc`.
- **Interactive non-login shell:** a new terminal tab or typing `bash` inside a shell. It reads `~/.bashrc` (and `/etc/bash.bashrc` on Ubuntu).
- **Non-interactive shell:** running a script or a cron job. No prompt, no aliases from your rc files, and a much smaller PATH under cron.

> **Note**
> 
> An alias or PATH change in ~/.bashrc does not exist inside your scripts or cron jobs. Put what scripts need inside the script itself.

---

## 4. Which Shell Am I In?

These commands are read only and safe anywhere. The outputs are from an Ubuntu 24.04 server reached over SSH; yours may differ.

```bash
echo "$SHELL"
echo "$0"
ps -p $$ -o pid=,comm=
```

*`$SHELL` is your login shell from the account record. `$0` and `ps -p $$` show the shell running right now.*

```plaintext
/bin/bash
-bash
   2214 bash
```

The leading dash in `-bash` means this is a login shell. If you type `sh` and run the same commands, `$SHELL` still says /bin/bash, because it records the login shell, while `ps` shows *sh*. Trust `ps -p $$` for the current shell.

```bash
readlink -f /bin/sh
grep -v '^#' /etc/shells
getent passwd aditya
```

*What /bin/sh really points to, the shells allowed for login, and the login shell stored for one user.*

```plaintext
/usr/bin/dash
/bin/sh
/usr/bin/sh
/bin/bash
/usr/bin/bash
/bin/rbash
/usr/bin/rbash
/bin/dash
/usr/bin/dash
aditya:x:1001:1001:Aditya:/home/aditya:/bin/bash
```

The last field of the passwd line is the login shell. On a RHEL 9 server, `readlink -f /bin/sh` prints `/usr/bin/bash` instead, which is the whole difference in one line.

---

## 5. bash Versus POSIX sh: Why Scripts Break

bash adds many features on top of POSIX sh. They are useful, but dash and BusyBox ash do not have most of them.

| Feature | bash | dash (POSIX sh) | Portable way |
|---|---|---|---|
| Arrays: list=(a b c) | Works | Syntax error: "(" unexpected | Loop over words or use "$@" |
| [[ $x == web* ]] | Works | [[: not found | case or [ "$x" = "web1" ] |
| source file.sh | Works | source: not found | . ./file.sh |
| Brace ranges {1..5} | Expands to 1 2 3 4 5 | Stays as the text {1..5} | seq 1 5 |
| function deploy { } | Works | Syntax error | deploy() { ... } |
| Here string <<< "$x" | Works | Syntax error | printf '%s\n' "$x" \| cmd |
| echo -e "a\tb" | Interprets escapes | Prints -e literally | printf 'a\tb\n' |

This is exactly what hit Aditya. The pipeline ran `sh deploy.sh`, so the `#!/bin/bash` line at the top was ignored and dash read the file.

![What happens when you run sh deploy.sh, top to bottom. A black node says sh deploy.sh, and the shebang is ignored. A yellow node asks what /bin/sh is here, checked with readlink -f /bin/sh. It branches to three answers: dash on Ubuntu and Debian images, bash in POSIX mode on RHEL, Rocky and Amazon Linux, and BusyBox ash on Alpine images. All three lead to a black fix node: run ./deploy.sh or bash deploy.sh.](../images/linux-shell-types/1796021513959-403456796.png)

*Typing sh in front of a script picks the shell for you, whatever the first line says.*

```plaintext
deploy.sh: 4: Syntax error: "(" unexpected
```

*The dash error on Debian. The 4 is the line number, where the array was defined.*

---

## 6. Changing Shells and Locking Service Accounts

Each user's login shell lives in `/etc/passwd`, and you change it with standard tools rather than editing the file.

```bash
chsh -s /usr/bin/zsh
sudo usermod -s /bin/bash deploy
sudo useradd --system --shell /usr/sbin/nologin appsvc
```

*Change your own shell, set another user's shell, and create a service account that cannot log in.*

The shell you pick with `chsh` must be listed in `/etc/shells`. For service accounts that only run a daemon, `/usr/sbin/nologin` is the safe choice: anyone who tries to log in as that user just gets a message and is disconnected.

```plaintext
This account is currently not available.
```

*What sudo su - appsvc prints when the shell is nologin.*

---

## 7. Aditya's Release, Replayed Properly

Once Aditya ran `readlink -f /bin/sh` inside the container and saw `/usr/bin/dash`, the fix took ten minutes.

1. **Confirm the shell:** inside the job container, `readlink -f /bin/sh` printed `/usr/bin/dash`.
2. **Stop overriding the shebang:** commit the script as executable with `git update-index --chmod=+x deploy.sh` and call it as `./deploy.sh`.
3. **Make the shebang portable:** use `#!/usr/bin/env bash` so it finds bash wherever it is installed.
4. **Lint it:** run `shellcheck deploy.sh` in the pipeline before the deploy step.
5. **Ship:** the payroll fix went live at 4:55 PM, and every later deploy used the same pipeline.

```bash
#!/usr/bin/env bash
set -euo pipefail

servers=(web1 web2 web3)
release="${1:?usage: deploy.sh RELEASE}"

for host in "${servers[@]}"; do
  if [[ "$host" == web* ]]; then
    echo "Deploying $release to $host"
    ssh -n "deploy@$host" sudo /opt/app/bin/switch-release "$release"
  fi
done
```

*deploy.sh, written for bash on purpose, with a shebang that says so.*

```yaml
name: deploy
on:
  workflow_dispatch:
    inputs:
      release:
        description: Release tag to deploy
        required: true
jobs:
  deploy:
    runs-on: ubuntu-24.04
    container: debian:bookworm-slim
    steps:
      - uses: actions/checkout@v4
      - name: Install tools
        run: apt-get update && apt-get install -y --no-install-recommends shellcheck openssh-client
      - name: Lint the script
        run: shellcheck deploy.sh
      - name: Deploy
        shell: bash
        env:
          RELEASE: ${{ inputs.release }}
        run: ./deploy.sh "$RELEASE"
```

*The pipeline after the fix. The step calls ./deploy.sh, so the shebang decides the shell.*

If a script must run in tiny images where bash may not exist, the other option is to write it in plain POSIX sh. The same loop becomes:

```bash
#!/bin/sh
set -eu

release="${1:?usage: deploy.sh RELEASE}"

for host in web1 web2 web3; do
  case "$host" in
    web*)
      echo "Deploying $release to $host"
      ssh -n "deploy@$host" sudo /opt/app/bin/switch-release "$release"
      ;;
  esac
done
```

*No arrays and no [[ ]], so dash, ash and bash all run it. Check it with shellcheck -s sh.*

> 💡 **What changed**
> 
> The script never had a bug. It was a bash script being read by dash. The habit Aditya kept is simple: decide which shell a script is written for, say so in the shebang, never put sh in front of it, and let shellcheck catch anything that does not fit that shell.

---

## 8. Common Myths

**✅ Pros**

- Reality: on Ubuntu and Debian, /bin/sh is dash, a different shell.
- Reality: running sh script.sh ignores the shebang completely.
- Reality: zsh is the macOS default for interactive use; servers still default to bash.
- Reality: scripts and cron jobs do not read ~/.bashrc.

**❌ Cons**

- Myth: sh is just another name for bash everywhere.
- Myth: the #!/bin/bash line is always respected, however you run the file.
- Myth: because a Mac uses zsh, servers do too.
- Myth: an alias in .bashrc is available everywhere on the system.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running bash scripts with sh script.sh | dash or ash reads them and fails on arrays or [[ ]] | chmod +x and run ./script.sh, or bash script.sh |
| Testing only on a Mac | macOS has zsh and an old bash 3.2, so behaviour differs | Test in the same image or distro you deploy to |
| Trusting $SHELL for the current shell | It shows the login shell, not the one running | Use ps -p $$ |
| Relying on .bashrc in cron jobs | PATH and aliases are missing, jobs fail at night | Set PATH and variables inside the script |
| Giving service users /bin/bash | A leaked key gives an interactive shell | Use /usr/sbin/nologin |
| Using #!/bin/sh with bash syntax | Works on RHEL, breaks on Ubuntu and Alpine | Pick one: #!/usr/bin/env bash or strict POSIX |

---

## 10. Interview Questions on This Topic

Shell questions usually come early, and the sh versus bash question separates people who have run scripts in containers from those who have not.

| Question | What a strong answer includes |
|---|---|
| What is a shell? | Command interpreter in user space; reads commands, expands, starts programs, runs scripts |
| Is sh the same as bash? | No; /bin/sh is dash on Ubuntu and Debian, bash in POSIX mode on RHEL, ash on Alpine |
| Login vs non-login shell? | Which files are read: /etc/profile and ~/.profile versus ~/.bashrc; scripts read neither |
| How do you find the current shell? | ps -p $$, echo $0, and why $SHELL can mislead |
| What shell should a service account have? | /usr/sbin/nologin, so it can run a daemon but not log in |

#### A weak answer and a strong one

> sh and bash are basically the same. bash is just the newer version of sh.

> sh is a POSIX standard, and /bin/sh points to whichever shell the distro chose: dash on Ubuntu and Debian, bash in POSIX mode on RHEL, BusyBox ash on Alpine. bash adds arrays, [[ ]] and other extras that dash does not have. So I write either strict POSIX with #!/bin/sh or bash with #!/usr/bin/env bash, run it through shellcheck, and never call a bash script with sh. A pipeline once failed for me because of exactly that.

The strong answer explains what sh really is, gives concrete distro defaults, and turns the knowledge into habits that prevent outages.

---

## 11. Try This Today

Use any free Linux environment: WSL, a Multipass VM, a free tier cloud instance, or Docker if you already have it.

- **Find your shells:** run `ps -p $$ -o comm=`, `echo $SHELL` and `readlink -f /bin/sh`.
- **Break a script on purpose:** save `list=(a b c); echo "${list[1]}"` as `t.sh`. Run `bash t.sh`, then `sh t.sh` on Ubuntu, and compare.
- **Compare images:** run `docker run --rm alpine readlink -f /bin/sh` and the same with `debian:bookworm-slim` and `rockylinux:9`.
- **Lint:** install shellcheck with `sudo apt install shellcheck` and run it on `t.sh` with and without `-s sh`.

---

## 12. Key Takeaways

- A shell is the command interpreter; bash, dash, zsh, ash and others share a POSIX core but differ in features.
- /bin/sh is dash on Ubuntu and Debian, bash in POSIX mode on RHEL, and BusyBox ash on Alpine.
- Running sh script.sh ignores the shebang, so bash only syntax fails under dash and ash.
- Login shells read /etc/profile and ~/.profile, interactive shells read ~/.bashrc, and scripts read neither.
- Use ps -p $$ for the current shell, and /usr/sbin/nologin for service accounts.
- Next up is **Bash Prompt**, which shows how to read and customise PS1 so you always know which server, user and folder you are in.
