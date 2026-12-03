# Environment Variables

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-environment-variables

Pari was the only DevOps engineer at an edtech startup in Hyderabad that sold after school maths classes. Every night at 1:30 AM a Bash script called `send-progress.sh` pulled the day's scores from PostgreSQL and emailed a short progress note to about 18,400 parents. Pari had written the script on a Tuesday, run it by hand twice from an SSH session, watched the test emails arrive, and added it to cron before going home.

On Friday morning the support team had 260 angry tickets. Parents had not received a single progress note for three nights. The cron log had one line repeated every night: `report-gen: command not found`. Pari ran the script by hand again and it worked perfectly. The difference was invisible. In Pari's terminal, `~/.bashrc` added `/opt/report/bin` to `PATH` and exported the database URL. Cron never reads `~/.bashrc`. The script had been starting every night with almost nothing in its environment.

About 55,000 emails were simply never sent. This lesson covers what Pari learned that Friday: what environment variables are, how they travel from one process to the next, and why the same script can behave differently depending on who starts it.

![Map of this topic. A black header node labelled Environment Variables points to a dashed box with six parts in two rows. Top row: What they are, named values a process carries, in yellow. export and inheritance, parent to child and never back, in white. Read, set, remove, with printenv, env and unset, in white. Bottom row: Where values come from, bashrc, cron, systemd and sudo, in yellow. Pari's report job, fixed for cron properly, in white. Interview questions, what they really ask, in grey.](../images/scripting-environment-variables/1796027218316-664911412.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Environment Variable Is

> 💡 **In one line**
> 
> An environment variable is a named piece of text, like `PATH=/usr/bin:/bin`, that every process carries with it and hands a copy of to every program it starts.

Every process on Linux has an **environment**: a small list of `NAME=value` pairs that the kernel stores with the process when it starts. Your shell has one, `nginx` has one, and the Python script your cron job runs has one. Programs read it to find out things like where to look for commands (`PATH`), which user is running them (`USER`), and how to connect to a database (`DATABASE_URL`).

This is why environment variables are the standard way to pass configuration in DevOps. The same container image or script can talk to a staging database on Monday and a production one on Tuesday without a code change. Docker, Kubernetes, GitHub Actions and systemd all speak this language. If you understand how the environment is passed around, a whole class of "works on my machine" problems stops being mysterious.

---

## 2. Shell Variables vs Environment Variables

When you write `APP_ENV=staging` in Bash, you create a **shell variable**. It lives only inside that shell. To put it in the environment, so that programs started from this shell receive it, you **export** it.

```bash
APP_ENV=staging
bash -c 'echo "child sees: [$APP_ENV]"'
export APP_ENV
bash -c 'echo "child sees: [$APP_ENV]"'
```

*The single quotes stop the parent shell from expanding the variable, so the child shell does the expanding.*

```plaintext
child sees: []
child sees: [staging]
```

The first child sees nothing because the variable was never exported. After `export`, the second child gets a copy. You can check which kind a variable is with `declare -p`. The `-x` flag means exported.

```bash
DEPLOY_ID=42
declare -p APP_ENV DEPLOY_ID
```

```plaintext
declare -x APP_ENV="staging"
declare -- DEPLOY_ID="42"
```

The usual convention is UPPERCASE names for exported variables and lowercase names for variables that only matter inside your script. That way you never overwrite something important like `PATH` or `HOME` by accident.

---

## 3. How Inheritance Works

When a shell runs a program, the kernel creates a new process (fork) and loads the program into it (exec). At that moment the child receives a copy of every exported variable. It is a copy, not a shared link.

![How a variable travels to a child process, in two rows. Top row: the parent shell has APP_ENV=staging, local only, in white. Then export APP_ENV marks it for children, in yellow. Then fork and exec, where the child gets a copy, in white. Second row: the child process reads its own copy, in white. Then the child changes it, and the parent never sees that change, in black.](../images/scripting-environment-variables/1796027219605-192755084.png)

*Values flow down from parent to child at start time. Nothing ever flows back up.*

```bash
export PORT=8080
bash -c 'export PORT=9090; echo "child: $PORT"'
echo "parent: $PORT"
```

```plaintext
child: 9090
parent: 8080
```

Two practical rules come from this. First, a script you run with `./set-env.sh` cannot change variables in your terminal, because it runs as a child. If you want a file to set variables in your current shell, you **source** it with `source set-env.sh` or `. set-env.sh`, which runs it inside the current shell. Second, a process that is already running will not notice a new value. You must restart it so it starts again with the new environment.

---

## 4. Reading, Setting and Removing Variables

#### Reading

```bash
printenv HOME PATH LANG
echo "Home is $HOME"
env | sort | head -5
```

*`printenv NAME` prints one value, `env` with no arguments prints the whole environment.*

On an Ubuntu 24.04 server logged in over SSH, the first command prints something like this; your values will differ.

```plaintext
/home/pari
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin
C.UTF-8
```

#### Setting for one command only

```bash
LOG_LEVEL=debug ./send-progress.sh
env -u LOG_LEVEL ./send-progress.sh
env -i PATH=/usr/bin:/bin HOME="$HOME" ./send-progress.sh
```

*The first line passes LOG_LEVEL to one run only. `env -u` removes one variable for that run. `env -i` starts from an empty environment, a quick way to test how a script behaves under cron.*

#### Removing and defaults

```bash
unset DEPLOY_ID
export -n APP_ENV
level="${LOG_LEVEL:-info}"
: "${REPORT_DB_URL:?REPORT_DB_URL is not set}"
```

*`unset` deletes a variable, `export -n` keeps it but stops exporting it. `:-` gives a default, `:?` stops the script with an error if the value is missing.*

#### Looking inside a running process

```bash
pgrep -f report-gen
tr '\0' '\n' < /proc/48213/environ | grep -E '^(REPORT|LOG)_'
```

*`/proc/PID/environ` holds the environment a process started with, separated by NUL bytes, so `tr` turns them into new lines.*

```plaintext
48213
REPORT_DB_URL=postgres://report_ro@10.0.4.12:5432/school
LOG_LEVEL=info
```

That last trick answers the question "what values is this service really running with?" during an incident. You can read your own processes this way; another user's processes need `sudo`.

---

## 5. Variables You Will Meet Every Day

| Variable | What it controls | Typical value |
|---|---|---|
| PATH | Folders the shell searches for commands, left to right | /usr/local/bin:/usr/bin:/bin |
| HOME | The user's home folder, also what ~ expands to | /home/pari |
| USER | Name of the logged in user | pari |
| SHELL | The user's login shell | /bin/bash |
| PWD | Current working directory | /opt/report |
| LANG | Language and character encoding for tools | C.UTF-8 |
| TZ | Time zone for date and many log timestamps | Asia/Kolkata |
| EDITOR | Editor opened by crontab -e, git commit and others | vim |

`PATH` deserves special care. When you add a folder, always keep the old value: `export PATH="/opt/report/bin:$PATH"`. Writing `export PATH=/opt/report/bin` replaces the whole list, and suddenly `ls` and `grep` stop working in that shell. You can check which file a command name resolves to with `command -v report-gen`.

---

## 6. Where the Values Come From

A script never has "the" environment. It has whatever its launcher gave it. This is the exact point Pari missed.

![Decision diagram. A yellow diamond asks who started the script. Three white branches below it: your terminal, which reads ~/.profile and ~/.bashrc. cron, which gives a tiny set of variables with PATH=/usr/bin:/bin. systemd, which passes only what the unit file sets. All three arrows meet at a black box: the script sees only what its launcher passed in.](../images/scripting-environment-variables/1796027220629-912309104.png)

*The same script gets a different environment depending on what started it.*

| Started by | What the environment contains | How to give it what it needs |
|---|---|---|
| SSH login shell | Values from /etc/environment, /etc/profile and ~/.profile | export lines in ~/.profile |
| New terminal tab (non login) | Inherited values plus ~/.bashrc | export lines in ~/.bashrc |
| cron | A small fixed set: HOME, LOGNAME, SHELL=/bin/sh, PATH=/usr/bin:/bin | NAME=value lines in the crontab, or load a file inside the script |
| systemd service | Only a few basics plus what the unit file sets | Environment= and EnvironmentFile= in the unit |
| sudo | A reset, safe list; PATH becomes secure_path | sudo --preserve-env=NAME, if the sudoers policy allows it |
| docker run | Only ENV from the image plus what you pass | -e NAME=value or --env-file app.env |

For a systemd service the unit file is the single source of truth. After editing it, run `sudo systemctl daemon-reload` and restart the service, then confirm with `systemctl show -p Environment report.service`.

```plaintext
[Service]
Type=oneshot
EnvironmentFile=/etc/report/report.env
Environment=LOG_LEVEL=info
ExecStart=/opt/report/send-progress.sh
```

*Part of a systemd unit. EnvironmentFile reads NAME=value lines from a file, Environment sets one value inline.*

---

## 7. Pari's Report Job, Fixed Properly

Pari did not copy `~/.bashrc` into cron. Instead the script now builds its own environment, so it behaves the same no matter who starts it.

1. **Move config into one file:** `/etc/report/report.env`, owned by the report user with `chmod 600`.
2. **Set PATH inside the script:** list every folder the script needs, including `/opt/report/bin`.
3. **Load the file with auto export:** `set -a` exports every variable the file defines, `set +a` turns that off again.
4. **Fail loudly:** `${NAME:?message}` stops the run with a clear error if a value is missing.
5. **Test like cron:** run it under `env -i` before trusting the schedule.
6. **Log every run:** send output to a log file so the next failure is visible the same night.

```plaintext
REPORT_DB_URL=postgres://report_ro@10.0.4.12:5432/school
SMTP_HOST=email-smtp.ap-south-1.amazonaws.com
LOG_LEVEL=info
```

*/etc/report/report.env, plain NAME=value lines with no spaces around =*

```bash
#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/report/bin:/usr/local/bin:/usr/bin:/bin"

set -a
. /etc/report/report.env
set +a

: "${REPORT_DB_URL:?REPORT_DB_URL is not set}"
: "${SMTP_HOST:?SMTP_HOST is not set}"
REPORT_DATE="${REPORT_DATE:-$(date +%F)}"
export REPORT_DATE

echo "$(date '+%F %T') starting report for $REPORT_DATE"
report-gen --date "$REPORT_DATE" --send
```

*The new send-progress.sh. Nothing in it depends on Pari's personal shell setup.*

```bash
env -i HOME=/home/pari /opt/report/send-progress.sh
crontab -l
```

*First a cron style test with an empty environment, then the final crontab.*

```plaintext
2026-11-28 10:42:07 starting report for 2026-11-28
report-gen: 18412 progress notes queued for sending
MAILTO=pari@example.com
30 1 * * * /opt/report/send-progress.sh >> /var/log/report/cron.log 2>&1
```

> 💡 **What changed**
> 
> The script stopped trusting whatever environment it happened to inherit. It now sets PATH, loads its own config and refuses to run with missing values. That is the habit that makes scripts behave the same in a terminal, in cron, in systemd and in a CI runner.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: export copies a value to child processes only; other terminals and the parent never see it.
- Reality: cron and systemd start scripts with a tiny environment and never read ~/.bashrc.
- Reality: a running process keeps the environment it started with until you restart it.
- Reality: the same user and root can read a process's environment from /proc, and tools often print it in debug logs.

**❌ Cons**

- Myth: export makes a variable global for the whole server.
- Myth: if a script works in my terminal, it will work the same in cron.
- Myth: exporting a new value instantly updates services that are already running.
- Myth: environment variables are a hidden place nobody else can read.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting a variable without export | The child script or program sees an empty value | export it, or pass it for one run with NAME=value command |
| Running ./set-env.sh to load values | The values vanish when that child shell exits | source it with . ./set-env.sh |
| Relying on ~/.bashrc in cron jobs | command not found and empty config at night | Set PATH and load an env file inside the script |
| export PATH=/opt/tool/bin | Every other command disappears from the shell | export PATH="/opt/tool/bin:$PATH" |
| Naming a script variable PATH or HOME | Command lookup or ~ breaks in strange ways | Use lowercase names for script only variables |
| Running env in a CI log | Tokens and passwords end up in build logs | Print only the names you need, or use the CI's masked secrets |

---

## 10. Interview Questions on This Topic

Environment variables come up in Linux, scripting, Docker and Kubernetes rounds, often through a debugging story.

| Question | What a strong answer includes |
|---|---|
| Shell variable vs environment variable? | export, copies passed to child processes, declare -p showing -x |
| Can a child process change its parent's environment? | No, it gets a copy at exec; use source to run a file in the current shell |
| A script works by hand but fails in cron. Why? | Minimal cron environment, PATH=/usr/bin:/bin, no ~/.bashrc; set PATH and load config in the script |
| How do you pass config to a systemd service? | Environment= and EnvironmentFile=, daemon-reload, restart, systemctl show -p Environment |
| How do you see what a running process was started with? | Reading /proc/PID/environ with tr, and why a restart is needed for new values |

#### A weak answer and a strong one

> Environment variables are global variables. You set them with export and then every program can use them.

> An environment variable is a NAME=value pair carried by a process. export marks a shell variable so child processes get a copy at exec time, but nothing flows back to the parent and running processes keep their old values. That is why cron jobs fail when they depend on ~/.bashrc: cron starts with PATH=/usr/bin:/bin. I fixed exactly that by setting PATH and loading an env file with set -a inside the script, then testing with env -i.

The strong answer explains the copy model, names a real failure and shows a tested fix. That is what interviewers want to hear from someone who has been on call.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine: WSL on Windows, a Multipass VM on a Mac, or a free tier Ubuntu instance.

- **Export test:** set `FOO=bar`, run `bash -c 'echo $FOO'`, then `export FOO` and run it again.
- **Capture cron's view:** run `crontab -e` and add `* * * * * env > /tmp/cron-env.txt`. Wait one minute.
- **Compare:** run `diff <(env | sort) <(sort /tmp/cron-env.txt)` and count how many variables cron does not have.
- **Clean up:** remove the line with `crontab -e`, then read your own shell's start values with `tr '\0' '\n' < /proc/$$/environ | head`.

---

## 12. Key Takeaways

- Every process carries an environment of NAME=value pairs, and children receive a copy when they start.
- export turns a shell variable into an environment variable; nothing ever flows back to the parent.
- cron, systemd, sudo and Docker each build a different environment, so never assume your terminal's values.
- Good scripts set PATH, load their own config with set -a and stop early with ${NAME:?} when something is missing.
- Use printenv, declare -p and /proc/PID/environ to see what a process really has.
- Next up is **Strings**, which covers quoting, length, slicing, search and replace inside Bash so you can clean and build text without calling extra tools.
