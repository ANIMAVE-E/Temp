# Script Execution

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-script-execution

Kiara had moved from application support to the platform team at a logistics startup in Pune six weeks earlier. The company ran 12 Ubuntu servers that handled shipment tracking for about 40,000 parcels a day, and Kiara had written a small release script called `release.sh` plus a helper called `setenv.sh` that set the region and moved into the app folder. On a laptop it all worked. On release night it did not.

First `./release.sh` answered with *Permission denied*. A teammate suggested `sh release.sh`, which failed with *Syntax error: "(" unexpected* on line 6. Then `./setenv.sh` ran without errors, yet `echo $APP_REGION` printed an empty line and the prompt was still in the home folder. The release window slipped by 50 minutes, three warehouse managers kept calling, and Kiara could not explain why the same file behaved four different ways.

Nothing was wrong with the scripts. Every problem came from *how* they were run, and that is what this lesson is about.

![Map of this topic. A black header node reads Script Execution and points to a dashed box with six parts. Four ways to run, using ./, bash, sh and source, in yellow. Run or source, child shell or current shell, in yellow. Execute permission, chmod +x and ls -l. PATH and the dot, why ./ is needed. How the kernel runs it, fork, execve and the interpreter. And interview questions, what they really ask, in grey.](../images/scripting-script-execution/1796027114405-249147022.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Script Execution Actually Means

> 💡 **In one line**
> 
> Script execution is the process by which a shell hands a text file of commands to an interpreter, either in a new child process (when you run it) or inside the current shell (when you source it), and the way you start it decides which interpreter is used, which permissions are checked and whether its changes survive.

A shell script is a text file. The CPU cannot run text, so an interpreter such as `bash` or `dash` reads it and carries out each line. Script execution is about three questions: **who** reads the file, **in which process** it runs, and **what has to be true** before Linux allows it.

---

## 2. Four Ways to Run the Same Script

These look similar but behave very differently.

| How you start it | Who interprets it | Needs execute bit? | New process? | Changes to cd and variables |
|---|---|---|---|---|
| ./release.sh | Whatever the #! line names | Yes | Yes, a child process | Lost when it ends |
| bash release.sh | bash, the #! line is ignored | No, read is enough | Yes, a child process | Lost when it ends |
| sh release.sh | /bin/sh, which is dash on Ubuntu and Debian | No, read is enough | Yes, a child process | Lost when it ends |
| source setenv.sh or . setenv.sh | The shell you are already in | No, read is enough | No | Stay in your shell |
| release.sh (no path) | Found through PATH, then the #! line | Yes | Yes, a child process | Lost when it ends |

The `sh` row explains Kiara's syntax error. The script used a bash array, `servers=(app1 app2 app3)`. On Ubuntu, `/bin/sh` points to `dash`, a smaller POSIX shell that does not understand arrays. Typing `sh` in front of the file name told Linux to ignore the script's first line and use dash anyway.

```bash
sh release.sh
```

*Forcing dash to read a script written for bash.*

```plaintext
release.sh: 6: Syntax error: "(" unexpected
```

*Dash prints the file name, the line number and the token it could not parse.*

> **Note**
> 
> `source` is a bash builtin. The single dot `.` is the POSIX spelling and also works in dash and ash.

---

## 3. Execute Permission and Permission denied

When you run a file directly, the kernel checks that the file has the execute bit for you. A new file from an editor usually does not have it.

```bash
ls -l release.sh
./release.sh
```

*Check the permission bits, then try to run the file.*

```plaintext
-rw-r--r-- 1 kiara kiara 612 Nov 30 21:04 release.sh
bash: ./release.sh: Permission denied
```

*On an Ubuntu 24.04 server the output looks like this. There is no x anywhere in -rw-r--r--.*

Fix it with `chmod`. The `u+x` form adds execute for the owner only, which is enough for a personal script. `+x` alone adds it for owner, group and others, subject to your umask.

```bash
chmod u+x release.sh
ls -l release.sh
```

*Give the owner execute permission and confirm it.*

```plaintext
-rwxr--r-- 1 kiara kiara 612 Nov 30 21:05 release.sh
```

If the script lives in Git, commit the bit so every clone gets it. `git update-index --chmod=+x release.sh` records the mode change even when you commit from a Windows laptop, and `git ls-files -s release.sh` then shows mode `100755` instead of `100644`.

#### When chmod is not enough

Some servers mount `/tmp` or a data disk with the `noexec` option for security. Files there can never be executed directly, even with `rwx` permissions, and you get the same *Permission denied*. Check with `findmnt -no OPTIONS /tmp`. If you see `noexec`, either move the script somewhere like `/opt/scripts` or run it as `bash /tmp/script.sh`, which only needs read permission.

---

## 4. How Linux Runs ./deploy.sh, Step by Step

![Steps from top to bottom when a script runs. You type ./deploy.sh in your bash session. Bash forks a child, a new process with a copy of the parent. The kernel runs execve and checks the execute permission, in yellow. The kernel reads the #! line and finds /usr/bin/env bash, in yellow. The interpreter starts and bash reads it line by line. Finally the exit code returns and the parent sees it in $?, shown in black.](../images/scripting-script-execution/1796027115117-256937692.png)

*Running a script is a fork, an execve and an interpreter reading your file.*

1. **Fork:** your interactive bash creates a child process. The child gets a copy of exported variables and the current directory.
2. **execve:** the child asks the kernel to execute `./deploy.sh`. The kernel checks the execute bit and the mount options.
3. **Shebang:** the file is text, not a compiled program, so the kernel looks at the first two bytes. If they are `#!`, it runs the interpreter named on that line and passes your script's path to it.
4. **Interpret:** bash opens the file and runs it line by line.
5. **Exit:** the script ends with the status of its last command or an explicit `exit`, and your shell stores that number in `$?`.

If the file has no `#!` line at all, execve fails, but bash notices and runs the file in a subshell of itself. Other callers behave differently: systemd and a Python `subprocess` call fail with *Exec format error*, and anything that goes through `sh -c`, such as cron, quietly falls back to sh. That is why the next lesson treats the shebang as required, not optional.

```bash
./deploy.sh
echo "exit status: $?"
```

*Every script returns a number. Zero means success, anything else means failure.*

```plaintext
Deploying build 2026.11.30-3 to 4 servers
exit status: 0
```

---

## 5. Run or Source: Child Shell or Current Shell

Here is the `setenv.sh` that confused Kiara:

```bash
#!/usr/bin/env bash
export APP_REGION=ap-south-1
export APP_ENV=production
cd /opt/shiptrack || exit 1
```

*A helper meant to prepare the terminal before a release.*

![Two paths from a black node, your terminal shell, with PWD /home/kiara. Left path: ./setenv.sh runs as a program, then a child shell gets a copy of variables, then the child exits and cd and export vanish, shown in grey. Right path in yellow: source setenv.sh reads into this shell, then the same shell runs it with no new process, then changes stay and cd and export persist, shown in black.](../images/scripting-script-execution/1796027115741-560629957.png)

*Running creates a child that throws its changes away. Sourcing keeps them.*

When Kiara ran `./setenv.sh`, a child bash set the variables, changed directory and exited. A child process can never change its parent's environment, so the terminal looked untouched.

```bash
./setenv.sh
echo "region=$APP_REGION pwd=$PWD"
source setenv.sh
echo "region=$APP_REGION pwd=$PWD"
```

```plaintext
region= pwd=/home/kiara
region=ap-south-1 pwd=/opt/shiptrack
```

*The first echo runs after the child has exited. The second runs after sourcing.*

- **Source it:** when the file's whole job is to change your current shell: environment files, Python virtualenv `activate` scripts, `~/.bashrc` after an edit.
- **Run it:** for everything else. A script that does work should run in its own process so a stray `exit` or `cd` cannot affect your terminal.

Be careful with `exit` inside a sourced file. In a sourced script, `exit 1` closes your whole terminal or SSH session. Use `return 1` in files meant to be sourced.

---

## 6. PATH, the Dot and Debug Modes

Why can you type `ls` but have to type `./release.sh`? Because bash finds a bare command name by searching the folders listed in `PATH`, in order, and the current folder is not on that list. That is deliberate, so a planted file named `ls` cannot run instead of the real one.

```bash
echo "$PATH"
release.sh
command -v release.sh || echo "not on PATH"
```

*Show the search path, try the bare name, then ask bash where it would find it.*

```plaintext
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin
release.sh: command not found
not on PATH
```

*Typical output for a normal user on an Ubuntu 24.04 server.*

To run a team script by name from anywhere, install it into a folder already on PATH, for example `sudo install -m 0755 release.sh /usr/local/bin/release`.

#### Checking and tracing before you trust it

Bash has two flags every DevOps engineer uses on release nights. `bash -n` only parses the file and reports syntax errors without running anything. `bash -x` runs it and prints each command after expansion, prefixed with `+`.

```bash
bash -n release.sh && echo "syntax ok"
bash -x release.sh staging
```

*Parse only, then run with tracing.*

```plaintext
syntax ok
+ set -euo pipefail
+ TARGET=staging
+ servers=(app1 app2 app3)
+ for host in "${servers[@]}"
+ echo 'Releasing to app1 (staging)'
Releasing to app1 (staging)
```

*The first lines of a traced run. Lines starting with + are bash showing its work.*

---

## 7. Kiara's Release, Run Properly

On the next release night Kiara followed a short routine. The run took 7 minutes across all 12 servers, and nobody had to call anyone.

```bash
#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:?usage: release.sh <staging|production>}"
servers=(app1 app2 app3)

for host in "${servers[@]}"; do
  echo "Releasing to ${host} (${TARGET})"
  ssh "deploy@${host}" "sudo systemctl restart shiptrack"
done

echo "Release finished for ${#servers[@]} servers"
```

*release.sh, checked with shellcheck. The first line names bash, so ./release.sh always gets bash and never dash.*

1. **Check the mode:** `ls -l release.sh` and, if needed, `chmod u+x release.sh` plus `git update-index --chmod=+x`.
2. **Check syntax:** `bash -n release.sh` before touching any server.
3. **Prepare the shell:** `source setenv.sh`, because its job is to change the current terminal.
4. **Run the script:** `./release.sh production`, never `sh release.sh`.
5. **Check the result:** `echo $?` must print 0 before closing the change ticket.
6. **Automate it:** the same `bash -n` and shellcheck checks now run in the CI pipeline on every pull request.

> 💡 **What changed**
> 
> The scripts barely changed. Kiara now runs work scripts as programs with the right interpreter, sources only files meant to change the current shell, and checks syntax and exit codes instead of trusting a quiet terminal.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: sh script.sh ignores the #! line, and on Ubuntu sh is dash, not bash.
- Reality: bash script.sh only needs read permission; ./script.sh needs execute permission too.
- Reality: a script can never change its parent shell's directory or variables; only sourcing can.
- Reality: chmod +x does nothing on a noexec mount; move the file or call the interpreter.

**❌ Cons**

- Myth: sh, bash and ./ are three spellings of the same thing.
- Myth: if chmod was forgotten, the script simply cannot run at all.
- Myth: a script that runs cd will leave your terminal in the new folder.
- Myth: Permission denied always means the file is missing the x bit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a bash script with sh | Arrays and [[ ]] fail under dash with syntax errors | Use ./script.sh with a bash shebang, or bash script.sh |
| Running an env file with ./ | Variables and cd vanish when the child exits | source it, or use . in POSIX shells |
| Using exit in a sourced file | Your terminal or SSH session closes | Use return in files meant to be sourced |
| Saving scripts with Windows line endings | bad interpreter: /bin/bash^M error | Convert with dos2unix or set the editor to LF |
| Adding . to PATH to skip ./ | A planted file can run in place of a real command | Install shared scripts into /usr/local/bin |
| Ignoring the exit status | A failed step looks like success in CI | Check $? or let set -e stop on the first failure |

---

## 10. Interview Questions on This Topic

One question here quickly shows whether someone has really worked on servers.

| Question | What a strong answer includes |
|---|---|
| What is the difference between ./script.sh and bash script.sh? | Execute bit vs read only, shebang used vs ignored, both start a child process |
| Why does source behave differently? | Runs in the current shell, no new process, so cd and exported variables persist |
| You get Permission denied after chmod +x. Why? | noexec mount, a directory missing x, or SELinux; check findmnt and run with bash |
| Why is the current folder not on PATH? | Security: a planted file could shadow a real command |
| How do you debug a script that fails silently? | bash -n for syntax, bash -x for tracing, check $? and use set -euo pipefail |

#### A weak answer and a strong one

> You can run a script with ./ or with bash, they are basically the same. If it says permission denied you do chmod 777.

> ./script.sh needs the execute bit and uses the interpreter from the shebang. bash script.sh only needs read permission and always uses bash. Both run in a child process, so cd and exports are lost; for an environment file I use source. If chmod u+x does not fix Permission denied, I check findmnt for noexec. On a release last year a script failed under sh because Ubuntu's sh is dash, so we added a bash shebang and a bash -n check in CI.

The strong answer explains the mechanism, avoids 777 and ends with a real incident.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Create:** a file `where.sh` with a bash shebang, then `cd /tmp`, `export LAB=on` and `echo $$` to print the process ID.
- **Run it three ways:** `bash where.sh`, then `./where.sh` (watch it fail, then `chmod u+x`), then `source where.sh`. After each, run `pwd`, `echo $LAB` and `echo $$`.
- **Break it:** add `arr=(a b)` to the file and run `sh where.sh`. Read the dash error and explain it.
- **Trace it:** run `bash -x where.sh` and match each `+` line to your source.

---

## 12. Key Takeaways

- How you start a script decides the interpreter, the permission check and whether changes survive.
- ./script.sh needs the execute bit and follows the shebang; bash script.sh and sh script.sh ignore it.
- On Ubuntu and Debian, sh is dash, so bash features fail under sh script.sh.
- Running creates a child process; only source or . can change your current shell.
- bash -n, bash -x and $? turn a silent failure into a clear answer.
- Next up is **Shebang (#!/bin/bash)**, which explains exactly how that first line picks the interpreter, and when to use #!/bin/bash, #!/usr/bin/env bash or #!/bin/sh.
