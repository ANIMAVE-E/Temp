# Environment Variables

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-environment-variables

Pihu was the only DevOps engineer at an edtech company in Noida. The LearnHub API ran on four Ubuntu servers, and for a year it had been started by hand inside a `tmux` session. The database URL, Redis address and JWT secret sat at the bottom of `~/.bashrc` on each server. It worked, so nobody touched it. Then Pihu wrote a proper systemd unit so the app would come back on its own after a reboot, tested it once with `node server.js` over SSH, and it ran perfectly.

On Sunday night the cloud provider applied a kernel patch and rebooted all four servers at 1 AM. systemd started the service exactly as designed. It crashed in under a second with `Error: DATABASE_URL is not set`, restarted a few times, and gave up. At 7 AM, 31,000 students tried to join their morning live classes and got a login error. It took Pihu 25 minutes to understand why an app that worked over SSH had no config under systemd.

The answer is what environment variables are, who passes them to whom, and which files each kind of process actually reads. That is this lesson.

![Map of this topic. A black header node labelled Environment Variables points to a dashed box with six parts. Top row: inheritance, export copies to children, in yellow. Reading the env, with env, printenv and /proc. PATH and friends, how commands are found. Bottom row: where to set them, profile, bashrc and systemd, in yellow. Pihu's reboot, a service with no config. Interview questions, what they really ask, in grey.](../images/linux-environment-variables/1796021602528-408889675.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Environment Variable Is

> 💡 **In one line**
> 
> An environment variable is a `NAME=value` string in a list that every Linux process receives from its parent when it starts, used to pass settings like PATH, HOME, region names and database URLs without changing code.

In the last lesson you met shell variables, which live only inside one shell. An environment variable is a shell variable that has been **exported**. The kernel hands a copy of the exported list to every new program the shell starts. The program can read it with `getenv()` in C, `os.environ` in Python or `process.env` in Node.js.

The key word is *copy*. A child gets a snapshot of the parent's environment at the moment it starts. Changes in the child never flow back to the parent, and changes in the parent later do not reach a child that is already running.

---

## 2. Reading the Environment

These outputs come from an Ubuntu 24.04 server on AWS, logged in over SSH as `ubuntu`. Your values will differ.

```bash
printenv HOME SHELL LANG
echo "$PATH"
env | wc -l
```

*`printenv NAME` prints only exported variables. `env` with no arguments lists the whole environment.*

```plaintext
/home/ubuntu
/bin/bash
C.UTF-8
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin
22
```

#### Reading another process's environment

Every process exposes the environment it started with at `/proc/PID/environ`. Entries are separated by null bytes, so convert them to newlines first. Only the process owner and root can read this file.

```bash
PID=$(pgrep -o cron)
sudo cat /proc/"$PID"/environ | tr '\0' '\n'
```

```plaintext
LANG=C.UTF-8
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin
INVOCATION_ID=4f1c0b5e9a2d4c7e8b3f6a1d2c9e7b40
JOURNAL_STREAM=8:21345
SYSTEMD_EXEC_PID=1187
```

Notice how small that list is. cron was started by systemd, and systemd does not read your `~/.bashrc`. This one command would have shown Pihu the problem in seconds.

---

## 3. export and Inheritance

A variable becomes part of the environment only when you export it. You can also set a variable for one command by writing it in front of that command.

```bash
DEPLOY_ENV=staging
bash -c 'echo "child: ${DEPLOY_ENV:-<empty>}"'
export DEPLOY_ENV
bash -c 'echo "child: ${DEPLOY_ENV:-<empty>}"'
bash -c 'DEPLOY_ENV=prod; echo "child changed it to $DEPLOY_ENV"'
echo "parent still has: $DEPLOY_ENV"
```

```plaintext
child: <empty>
child: staging
child changed it to prod
parent still has: staging
```

![How the environment is inherited, in two rows. Top row: the parent shell runs export APP_ENV equals prod. Then fork and exec, where the environment is copied, in yellow. Then the child process reads APP_ENV equals prod. Bottom row: the child changes it, but only its own copy, in yellow. Finally, in black, the parent is unchanged and still has APP_ENV equals prod.](../images/linux-environment-variables/1796021603142-741701582.png)

*Environment flows down from parent to child, never back up.*

#### One command, one value

```bash
date
TZ=Asia/Kolkata date
```

*`TZ` is set only for the second `date` process; the shell itself is not changed.*

```plaintext
Mon Nov 30 04:42:10 UTC 2026
Mon Nov 30 10:12:10 IST 2026
```

- **export NAME=value:** set and export in one step.
- **export -n NAME:** stop exporting, but keep it as a shell variable.
- **unset NAME:** remove it completely.
- **env -u NAME command:** run one command with that variable removed.
- **env -i command:** run one command with an empty environment, useful to test how a script behaves under cron or systemd.

---

## 4. PATH: How Linux Finds Commands

When you type `kubectl`, bash searches each folder in `PATH` from left to right and runs the first match. If no folder has it, you get *command not found*, even when the binary exists somewhere else on disk.

```bash
command -v kubectl
type -a python3
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

*Add your own folder in front and keep the old value with `:$PATH`.*

```plaintext
/usr/local/bin/kubectl
python3 is /usr/bin/python3
python3 is /bin/python3
```

`type -a` shows every match in order. On Ubuntu, `/bin` is a link to `/usr/bin`, so the same file appears twice. The classic mistake is `export PATH=/opt/tools/bin` without `:$PATH`. That throws away every system folder, and suddenly `ls` and `sudo` are not found in that shell.

---

## 5. Variables You Will Meet at Work

| Variable | What it controls | Example value |
|---|---|---|
| PATH | Folders searched for commands | /usr/local/bin:/usr/bin:/bin |
| HOME, USER, SHELL | Home folder, user name, login shell | /home/ubuntu, ubuntu, /bin/bash |
| LANG, LC_ALL | Language, sorting and number formats | C.UTF-8, en_IN.UTF-8 |
| TZ | Time zone for that process | Asia/Kolkata |
| EDITOR | Editor opened by crontab -e, git commit | vim |
| HTTP_PROXY, HTTPS_PROXY, NO_PROXY | Corporate proxy settings for curl, apt and others | http://proxy.corp:3128 |
| AWS_PROFILE, AWS_REGION | Which AWS CLI profile and region to use | prod, ap-south-1 |
| KUBECONFIG | Which kubeconfig file kubectl reads | /home/ubuntu/.kube/staging |
| JAVA_HOME | Which JDK build tools use | /usr/lib/jvm/java-21-openjdk-amd64 |

> **Note**
> 
> Many tools let an environment variable override a config file. `AWS_REGION=ap-south-1 aws s3 ls` uses Mumbai for that one command even if your profile says something else. When a tool behaves strangely, check `env` before you blame the config.

---

## 6. Where to Set Them Permanently

This is where Pihu's reboot went wrong. Each kind of process reads a different set of files, and some read none at all.

| Location | Read by | Good for |
|---|---|---|
| /etc/environment | pam_env at login (SSH, console); plain KEY=value, no $VAR expansion | System wide PATH or proxy for logged in users |
| /etc/profile and /etc/profile.d/*.sh | Login shells for every user | Team wide shell settings |
| ~/.profile (or ~/.bash_profile) | Your login shell; Ubuntu's default ~/.profile also sources ~/.bashrc | Personal PATH and tools |
| ~/.bashrc | Interactive bash shells | Aliases, prompt, personal exports |
| systemd unit Environment= and EnvironmentFile= | That one service, nothing else | App config for services |
| Top of a crontab | Jobs in that crontab | PATH and settings for cron jobs |

![Decision diagram. A yellow diamond asks how the process started. If by SSH login, it is a login shell that reads /etc/profile, ~/.profile and ~/.bashrc. If by systemd, the service reads only Environment= and EnvironmentFile= from its unit. If by cron, the job gets a tiny environment where PATH is /usr/bin:/bin. All three lead to a black node: set each variable where that process reads it.](../images/linux-environment-variables/1796021603736-370221679.png)

*A service started by systemd never sees what you put in ~/.bashrc.*

---

## 7. Environment for Services, Containers and Secrets

For a systemd service, put config in an environment file that only root can read, and point the unit at it.

```plaintext
DATABASE_URL=postgres://learnhub@db-prod.internal:5432/learnhub
REDIS_URL=redis://cache-prod.internal:6379
JWT_SECRET=replace-with-real-secret
```

*`/etc/learnhub/api.env`: plain KEY=value lines, no `export`.*

```plaintext
[Unit]
Description=LearnHub API
After=network-online.target
Wants=network-online.target

[Service]
User=learnhub
WorkingDirectory=/opt/learnhub
EnvironmentFile=/etc/learnhub/api.env
Environment=NODE_ENV=production
Environment=PORT=3000
ExecStart=/usr/bin/node /opt/learnhub/server.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

*`/etc/systemd/system/learnhub-api.service`*

systemd reads the file as root before switching to the `learnhub` user, so mode 600 owned by root is fine. In Docker the same idea is `docker run --env-file app.env`, and in Kubernetes it is the `env` list in the container spec, with secrets pulled from a Secret object:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: learnhub-api
spec:
  containers:
    - name: api
      image: learnhub/api:2.3.0
      env:
        - name: NODE_ENV
          value: production
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: learnhub-db
              key: url
```

Environment variables are convenient for secrets, not secure by themselves. They show up in `/proc/PID/environ` for the owner and root, in `docker inspect`, in crash reports and in any debug page that dumps the environment. Values set with `Environment=` are visible to every user through `systemctl show`. For real secrets, use a file with tight permissions, systemd's `LoadCredential=`, or a manager such as AWS Secrets Manager or SSM Parameter Store.

---

## 8. Pihu's Fix, Step by Step

1. **Confirm the cause:** `journalctl -u learnhub-api -n 20` shows the same error on every restart.
2. **Move config out of ~/.bashrc** into `/etc/learnhub/api.env` and remove it from the shell files.
3. **Lock it down:** `sudo chown root:root /etc/learnhub/api.env` and `sudo chmod 600 /etc/learnhub/api.env`.
4. **Point the unit at it** with `EnvironmentFile=`, then `sudo systemctl daemon-reload` and `sudo systemctl restart learnhub-api`.
5. **Verify from the process itself,** not from the shell, using `/proc`.
6. **Test a real reboot** on one server before trusting the other three.

```plaintext
Nov 30 01:14:07 api-1 node[912]: Error: DATABASE_URL is not set
Nov 30 01:14:07 api-1 systemd[1]: learnhub-api.service: Main process exited, code=exited, status=1/FAILURE
Nov 30 01:14:07 api-1 systemd[1]: learnhub-api.service: Failed with result 'exit-code'.
```

*What `journalctl` showed after the 1 AM reboot.*

```bash
PID=$(systemctl show -p MainPID --value learnhub-api)
sudo cat /proc/"$PID"/environ | tr '\0' '\n' | sort | grep -E '^(DATABASE_URL|NODE_ENV|PORT)='
```

```plaintext
DATABASE_URL=postgres://learnhub@db-prod.internal:5432/learnhub
NODE_ENV=production
PORT=3000
```

> 💡 **What changed**
> 
> The app code did not change at all. Pihu stopped assuming that every process sees the same environment as an SSH session, and started putting each setting where the process that needs it actually reads it. The next patch reboot passed without anyone noticing.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: services started by systemd read only their unit's Environment= and EnvironmentFile= settings.
- Reality: a child gets a copy; changing it never affects the parent shell.
- Reality: environment variables leak through /proc, docker inspect and logs, so treat them as visible.
- Reality: a script run as ./script.sh cannot change your shell; only source can.

**❌ Cons**

- Myth: if a variable works in my SSH session, the service will see it too.
- Myth: a script can export a variable back to the terminal that ran it.
- Myth: putting a password in an environment variable hides it.
- Myth: export inside a script sets it for the whole server.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App config in ~/.bashrc | Works by hand, fails under systemd or after reboot | Use EnvironmentFile= in the unit |
| PATH=/new/dir without :$PATH | Every system command disappears in that shell | export PATH="/new/dir:$PATH" |
| Cron job assumes your PATH | aws or kubectl is not found at 2 AM | Set PATH at the top of the crontab or use full paths |
| PATH="$PATH:/opt/bin" in /etc/environment | pam_env does not expand $PATH, so PATH becomes literal text | Write the full value, or use /etc/profile.d |
| Secrets in Environment= lines | Any user can read them with systemctl show | Root only EnvironmentFile or LoadCredential= |

---

## 10. Interview Questions on This Topic

Expect these in the Linux round, and often again in the Docker and Kubernetes rounds.

| Question | What a strong answer includes |
|---|---|
| Shell variable vs environment variable? | export copies it to child processes; plain variables stay in the shell |
| Why does my app work by hand but not as a service? | systemd does not read ~/.bashrc; use Environment= or EnvironmentFile= |
| Why does a cron job fail with command not found? | Cron's minimal PATH, fix with PATH in the crontab or full paths |
| How do you see a running process's environment? | /proc/PID/environ with tr to split on null bytes |
| Are env vars safe for secrets? | Visible in /proc, inspect output and logs; prefer secret managers or tight files |

#### A weak answer and a strong one

> Environment variables are global variables in Linux that all programs can use. You set them with export.

> They are NAME=value strings each process inherits as a copy from its parent. export marks a shell variable for that copy. Different starters read different files: login shells read profile and bashrc, systemd services read only their unit's Environment and EnvironmentFile, and cron gives a tiny PATH. I once fixed a service that crashed after a reboot because its database URL lived in bashrc; I moved it to a root only EnvironmentFile and checked /proc/PID/environ.

The strong answer fixes the "global" misconception, explains inheritance and shows the candidate has debugged it on a real server.

---

## 11. Try This Today

About 20 minutes on any Ubuntu VM, WSL or a free tier cloud instance.

- **Watch inheritance:** run the `DEPLOY_ENV` example from section 3 and confirm each line of output.
- **Peek at a service:** find the PID of `sshd` with `pgrep -o sshd` and read its environment from `/proc`. Compare it with `env` in your shell.
- **Break PATH safely:** open a new shell with `bash`, run `export PATH=/tmp`, try `ls`, then type `exit`.
- **Build a tiny service:** create a unit that runs `/usr/bin/env` with `Environment=GREETING=namaste`, start it, and read the output with `journalctl -u` and your unit name.

---

## 12. Key Takeaways

- An environment variable is an exported NAME=value that every child process receives as a copy.
- Changes flow from parent to child only, never back up.
- PATH is searched left to right; always extend it with :$PATH.
- Login shells, systemd services and cron jobs each read different places, so set variables where that process looks.
- Environment variables are visible in several places, so handle secrets with tighter tools.
- Next up is **Shebang (#!/bin/bash)**, which explains how the first line of a script tells Linux which interpreter should run it.
