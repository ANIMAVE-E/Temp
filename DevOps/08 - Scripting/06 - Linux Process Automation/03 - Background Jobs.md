# Background Jobs

*Scripting › Linux Process Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-background-jobs

Ruhi was the only SRE at an online test prep company in Pune. Every night a bash script pulled the application logs from 12 servers into an archive box, one server after another, with `rsync`. Each pull took about three minutes, so the whole job ran for 38 minutes. Most of that time the script just sat waiting on the network.

The real pain came at month end. Ruhi had to run a backfill script that rebuilt 2.1 million rows of test results, and it took about two hours. Ruhi started it over SSH from a laptop at home, watched it for a while, and went to make chai. The Wi-Fi router restarted at the 74 minute mark. When Ruhi reconnected, the backfill process was simply gone, with no error in any log. The whole run had to start again, and the results dashboard was late for 9,000 students.

Both problems had the same root. Ruhi did not yet know how the shell runs work in the background, how it tracks that work, and what happens to it when the terminal disappears. This lesson covers exactly that.

![Map of this topic. A black header node, Background Jobs, points to six parts in a dashed box. The ampersand, which frees the prompt and gives a PID. wait in scripts, which collects every exit status. Job control with Ctrl+Z, jobs, fg and bg. Jobs at work, Ruhi's 38 minute log pull. Surviving logout with nohup, disown and tmux. And interview questions, what they really ask.](../images/scripting-background-jobs/1796025819685-325181495.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Background Job Is

> 💡 **In one line**
> 
> A background job is a command the shell starts without waiting for it to finish, so your prompt or your script carries on while the command keeps running as a child process of that shell.

Normally the shell runs a command in the **foreground**. It starts the process, gives it the terminal, and waits. You get your prompt back only when the command exits. Put an `&` at the end and the shell starts the process, prints its job number and PID, and returns immediately.

The shell keeps a small **job table** of everything it started this way. Each entry has a job number like `%1`, a PID, a state (Running, Stopped, Done) and the command text. That table is what `jobs`, `fg`, `bg` and `wait` work with.

---

## 2. Starting a Job With & and Reading $!

The outputs in this lesson are from bash 5.2 on an Ubuntu 24.04 server; your PIDs will differ.

```bash
sleep 600 &
echo "last background PID is $!"
jobs -l
```

*`&` starts the job, `$!` holds the PID of the most recent background job, and `jobs -l` lists the job table with PIDs.*

```plaintext
[1] 48213
last background PID is 48213
[1]+ 48213 Running                 sleep 600 &
```

`[1]` is the job number and `48213` is the process ID. Save `$!` straight away if you need it, because the next `&` overwrites it.

Do not confuse `&` with `&&`. `a && b` runs `b` only if `a` succeeded. `a & b` starts `a` in the background and runs `b` right away, without waiting.

> **Note**
> 
> When a background job finishes, bash tells you just before the next prompt, with a line like `[1]+  Done                    sleep 600`. If it failed, you see `Exit 3` or similar in place of `Done`.

---

## 3. Ctrl+Z, jobs, fg and bg

Job control lets you move a running command between the foreground and the background. Say you started the backfill in the foreground by mistake.

```bash
./backfill.sh
jobs -l
bg %2
jobs
```

*Press Ctrl+Z after starting the script. That stops it. `bg %2` resumes job 2 in the background.*

```plaintext
^Z
[2]+  Stopped                 ./backfill.sh
[1]- 48213 Running                 sleep 600 &
[2]+ 51877 Stopped                 ./backfill.sh
[2]+ ./backfill.sh &
[1]-  Running                 sleep 600 &
[2]+  Running                 ./backfill.sh &
```

The `+` marks the *current* job, the one `fg` or `bg` acts on if you give no number. The `-` marks the previous one. To bring the backfill back to the screen, run `fg %2`; bash prints the command and hands it the terminal again.

![State diagram of a job. You run a command, ./backfill.sh, and it becomes a foreground job that owns the terminal. Ctrl+Z sends SIGTSTP and the job becomes a stopped job, paused but still listed. bg %2 sends SIGCONT and it becomes a background job that runs while the prompt is free. fg %2 brings it back to the foreground. When the process exits it reaches Done, and the shell reports its exit status.](../images/scripting-background-jobs/1796025820390-332617887.png)

*Ctrl+Z, bg and fg only move a job between states. The process and its PID stay the same.*

---

## 4. Keeping Jobs Alive After You Log Out

This is what killed Ruhi's backfill. When an SSH connection drops, the terminal it was attached to disappears. The kernel sends **SIGHUP** (hang up) to the shell, and bash passes SIGHUP on to every job in its table before it exits. The default action of SIGHUP is to terminate the process. A plain `&` job dies quietly.

![Flow of what happens when an SSH session drops, in two rows. First row: the Wi-Fi drops and the SSH connection closes, sshd hangs up so the terminal goes away, and bash gets SIGHUP because its terminal is gone. Second row: bash forwards SIGHUP to every job it owns. A plain job started with an ampersand is killed by SIGHUP. A job started with nohup or marked with disown -h keeps running.](../images/scripting-background-jobs/1796025821139-66734682.png)

*A dropped connection reaches your job as a SIGHUP from its own shell.*

#### Option 1: nohup

```bash
nohup ./backfill.sh > backfill.log 2>&1 &
echo $!
```

*`nohup` starts the command with SIGHUP ignored. Redirect output yourself, or nohup appends it to `nohup.out`.*

```plaintext
[1] 52210
52210
```

After reconnecting, find it with `pgrep -af backfill` and follow progress with `tail -f backfill.log`.

#### Option 2: disown, for a job already running

```bash
disown -h %1
disown %1
```

*`disown -h` keeps the job in the table but stops bash sending it SIGHUP. Plain `disown` removes it from the table entirely, so `jobs` and `fg` no longer see it.*

Disowning helps only if the job's output does not depend on the terminal. If it keeps writing to a terminal that has gone, those writes fail and many programs exit. Redirect output to a file when you start anything long.

#### Option 3: tmux, when you want to come back to the screen

```bash
tmux new -s backfill
./backfill.sh
tmux attach -t backfill
```

*Start a named session and run the script inside it. Press Ctrl+B then D to detach. Later, from any new SSH login, attach again.*

tmux runs the shell inside its own server process, so an SSH drop only disconnects your view. The job never sees a hang up. For work that must survive reboots and restart on failure, a background job is the wrong tool; that is a systemd service, which a later module covers.

| Method | Survives SSH drop | See live output later | Survives reboot |
|---|---|---|---|
| cmd & | No | No | No |
| nohup cmd > log 2>&1 & | Yes | Yes, through the log file | No |
| disown -h on a running job | Yes, if output goes to a file | Only through a log file | No |
| tmux or screen session | Yes | Yes, reattach the session | No |
| systemd service | Yes | Yes, with journalctl | Yes, when enabled |

---

## 5. Background Jobs Inside Scripts

In a script, job control is off by default. Ctrl+Z, `fg` and `bg` belong to interactive shells. What scripts use is `&`, `$!` and the `wait` builtin. Here is the parallel version of Ruhi's nightly log pull.

```bash
#!/usr/bin/env bash
set -euo pipefail

mapfile -t hosts < hosts.txt
mkdir -p archive
pids=()

for host in "${hosts[@]}"; do
  rsync -az "deploy@${host}:/var/log/app/" "archive/${host}/" > "archive/${host}.rsync.log" 2>&1 &
  pids+=("$!")
done

failed=0
for i in "${!pids[@]}"; do
  if wait "${pids[$i]}"; then
    echo "ok   ${hosts[$i]}"
  else
    echo "FAIL ${hosts[$i]} (exit $?)"
    failed=$((failed + 1))
  fi
done

echo "${failed} of ${#hosts[@]} hosts failed"
(( failed == 0 ))
```

*pull_logs.sh: start one rsync per host, remember each PID, then wait on every PID and count failures.*

- **pids+=("$!"):** stores each PID right after its job starts, before the next `&` changes `$!`.
- **wait "$pid":** blocks until that one process exits and returns its exit status, so a failed rsync is visible.
- **exit $?:** inside the `else` branch, `$?` is still the status that `wait` returned.
- **(( failed == 0 )):** the last command decides the script's exit status, so cron or a CI job can see that something failed.

```plaintext
ok   10.0.4.11
ok   10.0.4.12
ok   10.0.4.13
FAIL 10.0.4.19 (exit 255)
ok   10.0.4.20
...
1 of 12 hosts failed
```

rsync exits with 255 when the SSH connection itself fails, and the per host log file says why.

---

## 6. Running Many Jobs, But Not Too Many

Twelve hosts in parallel is fine. Five hundred is not. Too many jobs at once can exhaust CPU and memory, hit the open file limit, or trip the target's sshd limit on unauthenticated connections. When the list is long, cap the number running at once.

```bash
xargs -P 4 -I {} rsync -az "deploy@{}:/var/log/app/" "archive/{}/" < hosts.txt
echo "xargs exit status: $?"
```

*`xargs -P 4` keeps at most four rsync processes running and starts the next host as soon as one finishes.*

```plaintext
xargs exit status: 123
```

`xargs` returns 123 when any command it ran exited with a status from 1 to 125, so a failure is still caught. In pure bash, `wait -n` (bash 4.3 and later) waits for whichever job finishes next, which is the building block for your own throttled loop.

| Way to wait | What it waits for | Return status |
|---|---|---|
| wait | Every background child | 0, even if some jobs failed |
| wait "$pid" | One specific process | That process's exit status |
| wait -n | The next job to finish | That job's exit status |
| xargs -P N | All commands, N at a time | 123 if any command failed |

> 💡 **Why parallel helped Ruhi**
> 
> Each rsync spent most of its time waiting on the network, not using the CPU. Running twelve waits at once overlaps them, so the total time drops to roughly the slowest single host. For CPU heavy work, running more jobs than you have cores mostly makes them queue.

---

## 7. Ruhi's Fix, Step by Step

1. **Rewrite the log pull:** start one `rsync` per host with `&`, store each `$!` in an array.
2. **Wait on every PID:** print ok or FAIL per host and exit non zero if any failed, so the cron alert fires.
3. **Redirect every job's output:** one log file per host, so twelve outputs never mix on screen.
4. **Measure:** the nightly pull now finishes in about 5 minutes instead of 38.
5. **Run the backfill safely:** open `tmux new -s backfill` on the server and start the script inside it.
6. **Detach and check later:** Ctrl+B then D, then `tmux attach -t backfill` from any connection.

The next month end, Ruhi's laptop lost Wi-Fi twice during the two hour backfill. Each time Ruhi reconnected, attached to the tmux session and found the script still printing progress. The dashboard went out on time to all 9,000 students.

---

## 8. Common Myths

**✅ Pros**

- Reality: & only frees the prompt. The job still belongs to your shell and gets SIGHUP when the terminal hangs up.
- Reality: nohup only ignores SIGHUP. It does not restart a crashed process or start it again after a reboot.
- Reality: plain wait returns 0 even when jobs failed. Wait on each PID to see each status.
- Reality: parallel jobs help when work waits on network or disk. CPU heavy jobs beyond the core count just queue.

**❌ Cons**

- Myth: adding & makes a process run forever, even after you log out.
- Myth: nohup turns a script into a proper service.
- Myth: wait with no arguments tells you if any job failed.
- Myth: more parallel jobs is always faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long job with & over SSH | It dies on SIGHUP when the connection drops | Use tmux, or nohup with a log file |
| No output redirection | Output spills over your prompt and fails after logout | Send stdout and stderr to a log file |
| Plain wait at the end of a script | Failed jobs go unnoticed and the script exits 0 | Store each $! and wait on each PID |
| Starting hundreds of jobs at once | CPU, memory or connection limits get hit | Cap concurrency with xargs -P or wait -n |
| Background job that asks for input | It stops with SIGTTIN and never finishes | Pass input from a file, or use flags like -y |
| Reading $! much later | It holds the newest job's PID, not the one you meant | Save $! into a variable straight away |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does & do at the end of a command? | Runs it as a background child, returns the prompt, sets $! |
| How do you move a running command to the background? | Ctrl+Z to stop it, then bg; fg brings it back |
| Why did my job die when SSH dropped? | SIGHUP from the shell; fix with nohup, disown -h or tmux |
| How do you run tasks in parallel and catch failures? | & per task, save PIDs, wait on each PID, non zero exit if any failed |
| nohup vs systemd service? | nohup ignores SIGHUP only; a service adds restart, logs and boot start |

#### A weak answer and a strong one

> You put an ampersand after the command and it runs in the background, and you can use nohup so it keeps running.

> The ampersand starts the command as a child of the shell and returns the prompt, and $! gives its PID. It still gets SIGHUP when the terminal hangs up, so for long work over SSH I use tmux or nohup with output going to a log. In scripts I start tasks with &, save each PID and wait on each one, because plain wait returns 0 even if a job failed. I cut a 38 minute log pull to about 5 minutes that way.

The second answer explains the mechanism, names the SIGHUP trap, covers failure handling in scripts and ends with a real result the interviewer can ask about.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

- **Job control:** run `sleep 300`, press Ctrl+Z, then `jobs -l`, `bg`, `fg` and finally Ctrl+C.
- **Parallel script:** write a script that starts five `sleep` commands of 1 to 5 seconds plus one `false` with `&`, saves each PID, and waits on each one. Check that it reports exactly one failure and exits 1.
- **SIGHUP test:** on a cloud instance, start `sleep 900 &` and `nohup sleep 900 > /dev/null 2>&1 &`, close the SSH window, reconnect, and run `pgrep -a sleep` to see which survived.

---

## 12. Key Takeaways

- & starts a command as a background child of the shell, and $! holds its PID.
- Ctrl+Z stops a job; bg resumes it in the background and fg brings it back.
- A dropped terminal sends SIGHUP to your jobs. Use tmux, or nohup with a log file, for long work over SSH.
- In scripts, save each PID and wait on each one; plain wait hides failures.
- Cap parallel work with xargs -P or wait -n so you do not overload the server.
- Next up is **Exit Codes**, which explains the numbers every command and background job leaves behind and how scripts use them to decide what to do next.
