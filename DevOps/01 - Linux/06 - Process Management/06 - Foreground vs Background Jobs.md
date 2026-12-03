# Foreground vs Background Jobs

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-foreground-vs-background-jobs

Ahana was a backend engineer at an edtech company in Pune that sold attendance and exam software to about 2,000 schools. Every Sunday night Ahana took a full dump of the 38 GB reporting database on a jump server, so the analytics team could build Monday's school reports from it. The dump took about 50 minutes. Ahana started it over SSH from home and then made dinner.

One Sunday the home wifi blinked at the 41 minute mark. The SSH window froze, then closed. When Ahana logged back in, the dump process was gone and a half written 31 GB file sat on the disk, useless. The second attempt used `./backup.sh &` because a colleague said the ampersand runs things "in the background, so it is safe". The wifi blinked again and that job died too. Two hours lost, and the Monday reports reached the schools at noon instead of 8 AM.

![Map of this topic. A black header node, Foreground vs Background Jobs, points to six parts in two rows. Foreground and background, who owns the terminal. When SSH drops, SIGHUP and dead jobs. Starting jobs, the ampersand sign and the jobs command. Keeping jobs alive, nohup, disown and tmux. Moving jobs, Ctrl+Z, bg and fg. Interview questions, what they really ask.](../images/linux-foreground-vs-background-jobs/1796021255960-970304422.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Foreground and Background Jobs Are

> 💡 **In one line**
> 
> A foreground job is the command that currently owns your terminal, so it gets your keyboard input and Ctrl+C, while a background job runs from the same shell without holding the terminal, so you get your prompt back and can keep working.

A **job** is a command line you started from the shell, either one process or a pipeline like `grep error app.log | sort`. Each job has its own **process group**. The terminal marks exactly one group as the *foreground* group, and Ctrl+C and Ctrl+Z become signals sent only to that group.

Every other job started from the shell is a *background* job. It still runs, uses CPU and can write to the screen, but it cannot read from the keyboard. Job control is a feature of the shell itself, which is why commands like `jobs`, `fg` and `bg` are bash builtins and not separate programs in `/usr/bin`.

---

## 2. Starting a Job in the Background With &

Put `&` at the end of any command and the shell starts it as a background job. The shell prints the job number in square brackets and the PID of the process, then gives you the prompt straight away. The outputs in this lesson are from bash 5.2 on an Ubuntu 24.04 server; your PIDs will differ.

```bash
sleep 600 &
echo $!
jobs -l
```

*`$!` holds the PID of the most recent background job. `jobs -l` lists this shell's jobs with their PIDs.*

```plaintext
[1] 24817
24817
[1]+ 24817 Running                 sleep 600 &
```

The `+` after `[1]` marks the *current* job, the one `fg` and `bg` act on when you give them no argument. A `-` marks the previous job. You can also see foreground and background from `ps`: a `+` in the STAT column means the process belongs to the terminal's foreground group.

```bash
ps -o pid,stat,cmd
```

```plaintext
    PID STAT CMD
  24790 Ss   -bash
  24817 S    sleep 600
  24850 R+   ps -o pid,stat,cmd
```

Here `ps` itself is in the foreground (`R+`), while `sleep` has no plus sign. Note that `jobs` only knows jobs started from the current shell; a second SSH window shows nothing, though `ps` still sees the process.

---

## 3. Moving Jobs Around: Ctrl+Z, bg and fg

Started something in the foreground that will take 50 minutes? Do not cancel it. Press **Ctrl+Z** to pause it, then send it to the background with `bg`.

```bash
./backup.sh
bg
jobs
fg %1
```

*Ctrl+Z is pressed while backup.sh runs. Then bg resumes it in the background, jobs confirms it, and fg %1 brings it back to the front.*

```plaintext
^Z
[1]+  Stopped                 ./backup.sh
[1]+ ./backup.sh &
[1]+  Running                 ./backup.sh &
./backup.sh
```

![State diagram of a job. A black node, you run a command such as ./backup.sh, leads to Foreground, which owns the keyboard and screen, in yellow. From Foreground, Ctrl+Z leads to Stopped, paused but still in memory. From Stopped, bg %1 leads to Background, which runs while the prompt is free, in yellow. From Background, fg %1 leads back to Foreground. From Foreground, Ctrl+C leads to a black node, Ended, because SIGINT stops the job.](../images/linux-foreground-vs-background-jobs/1796021256592-829016052.png)

*One job can move between foreground, stopped and background many times.*

| Key or command | Signal or action | Effect on the job |
|---|---|---|
| Ctrl+C | SIGINT to the foreground group | Usually ends the job |
| Ctrl+Z | SIGTSTP to the foreground group | Pauses it; the shell marks it Stopped |
| bg %1 | SIGCONT, job stays in background | Resumes a stopped job without the terminal |
| fg %1 | SIGCONT, job becomes foreground | Resumes it and gives it the terminal |
| Ctrl+\ | SIGQUIT to the foreground group | Ends it and may write a core dump |

> **Note**
> 
> A stopped job uses no CPU but keeps all its memory, open files and locks. A forgotten stopped job holding a database lock can block other work for hours. Run `jobs` before you log out.

---

## 4. Job Specs and Talking to the Terminal

Builtins like `fg`, `bg`, `kill` and `wait` accept a **job spec** that starts with `%`. It saves you from looking up PIDs.

| Job spec | Means | Example |
|---|---|---|
| %1 | Job number 1 | fg %1 |
| %+ or %% | The current job (marked +) | bg %% |
| %- | The previous job (marked -) | fg %- |
| %backup | Job whose command starts with backup | fg %backup |
| %?dump | Job whose command contains dump | kill %?dump |

A background job may write to your screen, which is why its output can suddenly appear in the middle of your typing. It may not read from the keyboard. If it tries, the kernel sends it **SIGTTIN** and it stops until you bring it to the foreground.

```bash
cat &
```

*cat with no file wants keyboard input, so it stops as soon as it runs in the background.*

```plaintext
[2] 24901
[2]+  Stopped (tty input)     cat
```

This is why a background `apt install` or a script with a `read` prompt seems to "hang". It is stopped, waiting for a keyboard it may not use. Answer the prompt in the foreground or pass flags like `-y`.

---

## 5. What Happens When the Terminal Closes

This is the part that cost Ahana two hours. When an SSH connection drops, `sshd` closes the terminal device, for example `/dev/pts/0`. The kernel sends **SIGHUP** (hang up) to the shell. Before bash exits, it sends SIGHUP on to every job it started, running or stopped. Most programs, including shell scripts and `pg_dump`, end when they receive SIGHUP.

![Flow when SSH drops, from top to bottom: the wifi drops and the SSH connection is lost. Then sshd closes the terminal pts/0. Then bash gets SIGHUP and passes it on to jobs, in yellow. Below it, bash leads to two outcomes: a plain ampersand job gets SIGHUP and dies, in grey, and a job started with nohup, which ignores SIGHUP, or inside tmux, which never receives it, is safe and keeps running, in black.](../images/linux-foreground-vs-background-jobs/1796021257149-278648307.png)

*The ampersand frees your prompt. It does not protect the job from a dropped connection.*

So `&` alone did nothing for the second attempt. The job was in the background, but it was still a child of a shell that was about to forward SIGHUP. A clean `exit` behaves a little differently: with the default `huponexit` setting off, bash does not send SIGHUP on a normal exit, and if there are stopped jobs it refuses to exit the first time.

```bash
exit
```

```plaintext
exit
There are stopped jobs.
```

Type `exit` again and the shell leaves anyway. Do not rely on clean exits in real life. Laptops sleep, VPNs reconnect and wifi blinks.

---

## 6. Keeping Jobs Alive: nohup, disown and tmux

#### nohup: ignore the hang up from the start

```bash
nohup ./backup.sh > /var/tmp/backup.log 2>&1 &
tail -f /var/tmp/backup.log
```

*`nohup` sets SIGHUP to be ignored, then runs the script. The redirect sends both output streams to a log you can follow.*

If you skip the redirect, nohup prints `nohup: ignoring input and appending output to 'nohup.out'` and writes output to `nohup.out` in the current directory. Always redirect, so you know where the log is.

#### disown: rescue a job you already started

```bash
./backup.sh > /var/tmp/backup.log 2>&1 &
disown -h %1
jobs
```

*`disown -h` keeps the job in the table but tells bash not to send it SIGHUP. Plain `disown %1` removes it from the job table completely.*

```plaintext
[1] 25200
[1]+  Running                 ./backup.sh > /var/tmp/backup.log 2>&1 &
```

#### tmux: a terminal that survives you

`tmux` runs a server process on the machine that owns its own terminals. Your SSH session only attaches to it, so if SSH drops, everything inside keeps running and you can attach again.

```bash
sudo apt install -y tmux
tmux new -s backup
./backup.sh
tmux ls
tmux attach -t backup
```

*Inside tmux, press Ctrl+b and then d to detach. `tmux ls` lists sessions and `attach` brings one back.*

```plaintext
[detached (from session backup)]
backup: 1 windows (created Sun Nov 29 22:05:11 2026)
```

| Method | Survives SSH drop | Can reattach to screen | Where output goes |
|---|---|---|---|
| command & | No, gets SIGHUP | No | Your terminal, then lost |
| nohup command & | Yes | No | nohup.out or your redirect |
| disown -h after & | Yes, if output is redirected | No | Your redirect |
| tmux or screen | Yes | Yes | The tmux window and its history |
| systemd-run | Yes, managed by systemd | No | journalctl for that unit |

---

## 7. Background Jobs Inside Scripts

Background jobs are also how a script runs work in parallel. Start each task with `&`, save each PID from `$!`, then use `wait` to collect their exit codes. Ahana later used this to dump three smaller databases at the same time.

```bash
#!/usr/bin/env bash
set -euo pipefail

pids=()
for db in reports users payments; do
  pg_dump -Fc -d "$db" -f "/backup/${db}.dump" &
  pids+=("$!")
done

status=0
for pid in "${pids[@]}"; do
  if ! wait "$pid"; then
    status=1
  fi
done

echo "all dumps finished with status $status"
exit "$status"
```

*Three dumps run in parallel. `wait "$pid"` returns that job's exit code, so one failed dump makes the whole script fail.*

Without the `wait` loop the script would exit in a second, and a cron job or CI step would report success while the dumps were still running or had failed.

---

## 8. Ahana's Backup, Done Properly

The next Sunday Ahana ran the same 50 minute dump with a small routine that now lives in the team runbook.

1. **Connect and check:** `ssh ahana@10.20.1.15`, then `df -h /backup` to confirm there is room for 38 GB.
2. **Start a named session:** `tmux new -s sunday-dump`.
3. **Run with a log:** `./backup.sh 2>&1 | tee /var/tmp/backup.log` inside tmux.
4. **Detach:** press Ctrl+b then d, and close the laptop if needed.
5. **Check later:** `tmux attach -t sunday-dump` or `tail /var/tmp/backup.log` from any new SSH session.
6. **Verify:** `pg_restore --list /backup/reports.dump | head` proves the dump file is readable before telling analytics.

That night the wifi blinked twice. Ahana reattached and saw the dump still going. It finished at minute 52, and the Monday reports went out at 7:40 AM.

> 💡 **What changed**
> 
> The script stayed the same. Ahana stopped tying a long job to a fragile SSH terminal. Use the foreground for quick interactive work, the background for things you will check on soon, and tmux or nohup for anything that must outlive your connection.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: & only frees the prompt; the job still gets SIGHUP when the session dies.
- Reality: a stopped job is paused and keeps its memory, files and locks.
- Reality: jobs lists only this shell's jobs; ps shows every process.
- Reality: tmux keeps the job and its screen alive, so you can reattach later.

**❌ Cons**

- Myth: adding & makes a job safe from a dropped SSH connection.
- Myth: Ctrl+Z kills a program, so it is gone after you press it.
- Myth: if jobs shows nothing, nothing from earlier is still running.
- Myth: nohup and tmux do the same thing, so it does not matter which one.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long job with only & over SSH | It dies when the connection drops | Use tmux, or nohup with a log file |
| Pressing Ctrl+Z to "quit" | Job stays stopped, holding locks | Use Ctrl+C, or fg and quit properly |
| Background command that asks a question | It stops with tty input and seems hung | Use -y flags or run it in the foreground |
| nohup without a redirect | Output lands in a random nohup.out | Redirect to a known log path |
| Script with & but no wait | Script exits early and hides failures | Save $! and wait for every PID |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Foreground vs background job? | Terminal's foreground process group gets keyboard input and Ctrl+C; background jobs do not |
| What does Ctrl+Z do? | Sends SIGTSTP, job stops; resume with bg or fg, which send SIGCONT |
| Why did my & job die after logout? | Shell received SIGHUP and forwarded it to its jobs |
| nohup vs disown vs tmux? | nohup ignores SIGHUP from start, disown -h for running jobs, tmux allows reattach |
| How do you run tasks in parallel in bash? | Start with &, store $!, wait on each PID and check exit codes |

#### A weak answer and a strong one

> Background jobs run behind the scenes. I just put & at the end so the job keeps running even if I log out.

> A foreground job is in the terminal's foreground process group, so it gets my keystrokes and Ctrl+C. With & or Ctrl+Z and bg, it runs without the terminal. But & does not protect it from SIGHUP when SSH drops, so for long jobs I use tmux, or nohup with a redirect, or disown -h if it is already running. We once lost a 50 minute dump to a wifi blink, and tmux fixed that.

---

## 11. Try This Today

This takes about 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Start and inspect:** run `sleep 300 &`, then `jobs -l` and `ps -o pid,stat,cmd`, and find the plus sign.
- **Pause and move:** run `sleep 400`, press Ctrl+Z, then `bg`, `jobs` and `fg %2`, and finish it with Ctrl+C.
- **See SIGHUP:** SSH into the machine, run `sleep 900 &`, close the window, reconnect and run `pgrep -a sleep`. It is gone.
- **Survive it:** repeat with `nohup sleep 900 > /tmp/s.log 2>&1 &` and again inside `tmux new -s lab`, and confirm both are still there.

---

## 12. Key Takeaways

- The foreground job owns the terminal and receives Ctrl+C and Ctrl+Z; background jobs run without it.
- Ctrl+Z stops a job, bg resumes it in the background and fg brings it back to the front.
- jobs, fg, bg and job specs like %1 are bash builtins that work only in the shell that started the job.
- A dropped SSH session sends SIGHUP, and a plain & job dies with it.
- Use nohup with a redirect, disown -h, tmux or systemd-run for jobs that must outlive the connection.
- In scripts, pair & with $! and wait so parallel work is finished and checked.
- Next up is **kill**, which shows how to send SIGTERM, SIGKILL and other signals to any process by PID or job number.
