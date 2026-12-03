# pwd

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-pwd

Kabir was the only DevOps engineer on call at an edtech company in Hyderabad when the 6:40 PM release went out. Twenty minutes later, 12,000 students were halfway through a live mock test and the login service had started throwing errors. The team deployed Capistrano style: every release lived in its own timestamped folder under `/var/www/learnhub/releases`, and a symlink called `current` pointed at the live one. Rolling back meant pointing `current` at the previous release, `20261127-1615`.

Kabir already had a terminal open inside `/var/www/learnhub/current`, reading logs. Kabir switched the symlink, typed `pwd`, saw `/var/www/learnhub/current`, and ran `./bin/restart.sh`. The errors did not stop. For 26 more minutes students kept getting kicked out, while the dashboard said the rollback was done. The shell had never left the broken release. `pwd` had told the truth about the path Kabir typed, not about the directory the shell was actually in.

![Map of this topic. A black header node labelled pwd points to six parts in a dashed box. What pwd prints, your current directory, in yellow. Logical vs physical, -L, -P and symlinks, in yellow. Builtin vs /usr/bin/pwd, different defaults. pwd in scripts, PWD and the script folder. Any process, pwdx, /proc and containers. Interview questions, what they really ask, in grey.](../images/linux-pwd/1796020926890-326989210.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What pwd Actually Does

> 💡 **In one line**
> 
> `pwd` (print working directory) prints the absolute path of the directory your shell is in right now, the place every relative path is resolved from.

In the previous topic you used `cd` to move. `pwd` is how you confirm where you landed. It takes no file arguments and has only two options that matter: `-L` and `-P`.

On an Ubuntu 24.04 server, after logging in as the user `kabir`, the output looks like this:

```bash
pwd
cd /etc/nginx/sites-available
pwd
```

```plaintext
/home/kabir
/etc/nginx/sites-available
```

The path is always absolute, starting from `/`. That makes it safe to paste into a runbook, a ticket or another command. Most prompts show it too: the default Ubuntu prompt `kabir@ip-10-0-2-14:/etc/nginx/sites-available$` uses `\w` in `PS1`, which is the same information in a shorter form, with your home shown as `~`.

---

## 2. Logical and Physical Paths

This is the part of `pwd` that matters in production. The shell keeps two different answers to "where am I":

- **The logical path:** a string in the variable `PWD`. It is built from the path you typed with `cd`, symlinks included.
- **The physical directory:** what the kernel actually has as the process's current working directory. Symlinks are already resolved here, because the kernel follows them at the moment you `cd`.

`pwd -L` prints the logical path. `pwd -P` prints a path with every symlink resolved. Here is the difference on Kabir's server, where `current` points to `releases/20261127-1615`:

```bash
cd /var/www/learnhub/current
pwd
pwd -L
pwd -P
ls -l /var/www/learnhub/current
```

```plaintext
/var/www/learnhub/current
/var/www/learnhub/current
/var/www/learnhub/releases/20261127-1615
lrwxrwxrwx 1 deploy deploy 40 Nov 27 16:15 /var/www/learnhub/current -> /var/www/learnhub/releases/20261127-1615
```

![How pwd answers. You run cd /var/www/learnhub/current. The shell keeps two things, highlighted in yellow: the PWD string and the kernel's current working directory. pwd or pwd -L prints the PWD string, which gives /var/www/learnhub/current, the path you typed, shown in grey. /usr/bin/pwd asks the kernel with getcwd(), which gives releases/20261127-1615, the real directory, shown in black.](../images/linux-pwd/1796020927722-513095891.png)

*The logical answer comes from a string the shell remembers. The physical answer comes from the kernel.*

> **Note**
> 
> Bash's builtin `pwd -P` works by resolving the symlinks in the remembered `PWD` string. That is right almost always. After a symlink is switched underneath you, though, it can show the new target while the shell is still in the old directory. When it really matters, ask the kernel with `/usr/bin/pwd` or `readlink /proc/$$/cwd`.

---

## 3. The Builtin and /usr/bin/pwd

There are two `pwd` commands on every Linux server. Bash has a builtin, and GNU coreutils ships a separate program. Typing `pwd` always runs the builtin.

```bash
type -a pwd
```

```plaintext
pwd is a shell builtin
pwd is /usr/bin/pwd
pwd is /bin/pwd
```

On Ubuntu 24.04, `/bin` is a symlink to `/usr/bin`, so the last two lines are the same file. The important part is that the two commands have different defaults.

|  | Builtin pwd | /usr/bin/pwd (coreutils) |
|---|---|---|
| Default mode | -L, the logical path | -P, the physical path (unless POSIXLY_CORRECT is set) |
| Where the answer comes from | The PWD string the shell keeps | The kernel, through getcwd() |
| Starts a new process | No | Yes |
| Affected by set -o physical | Yes, then it behaves like -P | No |
| Best use | Everyday use and scripts | Proving which directory you are really in |

Two related variables are worth knowing. `PWD` is what the builtin prints, so `echo "$PWD"` gives the same result without running anything. `OLDPWD` holds the previous directory, which is what `cd -` uses.

---

## 4. pwd in Scripts

Scripts often need two different directories, and mixing them up is a classic bug:

- **Where the script was called from:** `$PWD`. This depends on whoever ran it, and for cron jobs it is the user's home.
- **Where the script file lives:** needed to find config files shipped next to it. `pwd` alone cannot give you this.

The standard bash idiom combines `cd` and `pwd` inside a subshell, so the script's own directory never changes:

```bash
#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="$script_dir/config/app.env"

echo "called from:     $PWD"
echo "script lives in: $script_dir"
[[ -f "$config" ]] || { echo "missing $config" >&2; exit 1; }
```

*Saved as /opt/tools/where.sh. ShellCheck reports no issues on it.*

Run from Kabir's home directory, it prints:

```plaintext
called from:     /home/kabir
script lives in: /opt/tools
```

Prefer `"$PWD"` over `"$(pwd)"` when you only need the logical path. It gives the same result in almost every case and skips a command substitution. Always quote both, because directory names can contain spaces.

---

## 5. Finding the Directory of Any Process

`pwd` only tells you about your own shell. During incidents you usually want to know where a *running service* is working from. The kernel exposes this for every process as a symlink at `/proc/PID/cwd`, and the `pwdx` tool from procps prints it neatly. Run as root on Kabir's server, with the app on PID 48213:

```bash
sudo pwdx 48213
sudo readlink /proc/48213/cwd
```

```plaintext
48213: /var/www/learnhub/releases/20261127-1615
/var/www/learnhub/releases/20261127-1615
```

This is always the physical directory, because it comes straight from the kernel. It is the fastest way to prove which release a service is really running.

#### Inside containers

Containers have their own working directory, set by `WORKDIR` in the image or `-w` at run time. Without either, it is `/`.

```bash
docker run --rm ubuntu:24.04 pwd
docker run --rm -v "$PWD":/work -w /work ubuntu:24.04 pwd
kubectl exec deploy/learnhub -- pwd
```

```plaintext
/
/work
/app
```

The last line assumes the image sets `WORKDIR /app`. If a container cannot find its config file, checking its working directory this way is one of the first things to try.

---

## 6. Kabir's Rollback, Done Properly

![Timeline of the rollback trap in two rows. First row: at 6:45 PM Kabir runs cd into current, and the kernel cwd is release 1840. Then the symlink is switched, so current now means 1615. Second row: pwd prints current and looks correct, highlighted in yellow. /usr/bin/pwd shows the shell is still in release 1840, also in yellow. Finally, cd into current again, and the shell is now really in 1615, shown in black.](../images/linux-pwd/1796020928340-909438993.png)

*A symlink switch changes what a path means. It does not move shells or processes that are already inside the old directory.*

In the post incident review, Kabir walked through exactly why `./bin/restart.sh` had restarted the broken code: the relative path was resolved from the kernel's working directory, which was still release 1840. The fix was a short checklist and a script that never trusts an old shell.

1. **Switch the symlink atomically:** `ln -sfn` replaces `current` in one step.
2. **Re-enter the directory:** `cd` to `current` again after every switch, never reuse an old terminal.
3. **Check both views:** print the logical path and the physical one from `/usr/bin/pwd`.
4. **Use absolute paths:** restart through `systemctl`, not a relative `./bin` script.
5. **Prove what is running:** `pwdx` on the service's main PID must show the good release.

```bash
#!/usr/bin/env bash
set -euo pipefail

app="/var/www/learnhub"
good="$app/releases/20261127-1615"

ln -sfn "$good" "$app/current"
cd "$app/current" || exit 1
echo "logical:  $(pwd -L)"
echo "physical: $(/usr/bin/pwd)"
sudo systemctl restart learnhub
pwdx "$(systemctl show -p MainPID --value learnhub)"
```

*rollback.sh. ShellCheck reports no issues on it.*

```plaintext
[Service]
User=deploy
WorkingDirectory=/var/www/learnhub/current
ExecStart=/usr/bin/node server.js
Restart=on-failure
```

*The relevant part of the learnhub systemd unit. systemd enters WorkingDirectory fresh on every restart, so the symlink is followed again each time.*

```plaintext
logical:  /var/www/learnhub/current
physical: /var/www/learnhub/releases/20261127-1615
51877: /var/www/learnhub/releases/20261127-1615
```

The next rollback, two weeks later, took 90 seconds. All three lines agreed, and the error graph dropped to zero before anyone in the test noticed.

> 💡 **What changed**
> 
> Kabir stopped reading pwd as "where my code is running" and started reading it as "the path my shell remembers". A path is a name; a working directory is a real place held by the kernel. Symlink deployments make those two drift apart, so the check has to look at both.

---

## 7. Common Myths

**✅ Pros**

- Reality: plain pwd prints the logical path, which can include symlinks.
- Reality: switching a symlink does not move shells or processes already inside the old target.
- Reality: bash's builtin and /usr/bin/pwd have different defaults, -L and -P.
- Reality: pwd shows only your shell; use pwdx or /proc/PID/cwd for a service.

**❌ Cons**

- Myth: pwd always shows the real directory on disk.
- Myth: once current points to the new release, everything uses it.
- Myth: pwd and /usr/bin/pwd are the same command.
- Myth: pwd can tell you where a running service is working from.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting an old terminal after a deploy | The shell is still in the old release | cd to the path again, then check |
| Using pwd to find the script's folder | It returns the caller's directory | Use dirname of BASH_SOURCE with cd and pwd |
| Unquoted $(pwd) in commands | Paths with spaces split into two arguments | Always write "$PWD" or "$(pwd)" |
| Relative paths after a symlink switch | ./bin/restart.sh runs the old copy | Use absolute paths and systemctl |
| Checking pwd inside a container you never set up | Config not found because cwd is / | Set WORKDIR or pass -w |

---

## 9. Interview Questions on This Topic

A simple command like `pwd` is a favourite way to test whether you understand symlinks and processes.

| Question | What a strong answer includes |
|---|---|
| What is the difference between pwd -L and pwd -P? | Logical path with symlinks versus physical path with symlinks resolved |
| Why might pwd show the wrong release after a rollback? | The kernel cwd stays in the old directory; the PWD string only remembers the name |
| How do you find a running process's working directory? | pwdx PID or readlink /proc/PID/cwd |
| How does a script find its own directory? | cd to dirname of BASH_SOURCE in a subshell, then pwd |
| Builtin pwd vs /usr/bin/pwd? | Builtin defaults to -L from PWD; coreutils defaults to -P via getcwd() |

#### A weak answer and a strong one

> pwd prints the present working directory, so you know which folder you are in.

> pwd prints the shell's working directory. By default it is the logical path, so it keeps symlinks like current, while pwd -P or /usr/bin/pwd shows the physical directory. That difference matters for symlink deployments: after a rollback an old shell still sits in the previous release even though pwd prints current. So I re-enter the directory, restart through systemd and confirm the running release with pwdx on the main PID.

The strong answer explains logical and physical paths and then shows how the candidate uses that knowledge on a real rollback.

---

## 10. Try This Today

This takes about 15 minutes on WSL, Multipass or a free tier Ubuntu instance.

- **Build a release layout:** `mkdir -p ~/lab/releases/r1 ~/lab/releases/r2`, then `ln -sfn ~/lab/releases/r1 ~/lab/current`.
- **Compare the views:** `cd ~/lab/current`, then run `pwd`, `pwd -P` and `/usr/bin/pwd`.
- **Recreate the trap:** in the same shell, run `ln -sfn ~/lab/releases/r2 ~/lab/current`, then `touch marker`, `pwd`, `/usr/bin/pwd` and `readlink /proc/$$/cwd`. Check which release got the marker file.
- **Look at a real process:** run `sleep 300 &` from `/tmp`, then `pwdx $!`.

---

## 11. Key Takeaways

- `pwd` prints the absolute path of the shell's current working directory.
- Plain `pwd` is logical and keeps symlinks; `/usr/bin/pwd` asks the kernel for the physical directory.
- Switching a symlink does not move shells or processes already inside the old target.
- Use `pwdx` or `/proc/PID/cwd` to see where a running service works from.
- In scripts, quote `"$PWD"` and find the script's own folder with `BASH_SOURCE`.
- Next up is **mkdir**, which creates directories, including whole release trees in one command with `-p`.
