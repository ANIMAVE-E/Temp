# while Loop

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-while-loop

Yuvan was a DevOps engineer at a stock broking app in Hyderabad. The trading API ran on 48 Ubuntu servers, and on a Wednesday the security team flagged an OpenSSL update that had to be on every one of them by Friday. Yuvan kept the server names in `hosts.txt`, one per line, and wrote a quick script: read each name, ssh in, upgrade openssl, add one to a counter, and print the total at the end.

The script finished in about 40 seconds and printed `Patched 0 servers`. That looked like a bug in the counter, the first server clearly showed the new version, and it was a busy week, so Yuvan moved on. Three weeks later an internal scan reported 47 of the 48 servers still on the old OpenSSL. Two separate bugs, both about how the **while loop** reads its input, had quietly cut the job short and hidden the result.

![Map of this topic. A black header node labelled while Loop points to six parts. Repeat while true, the while COMMAND do shape. Conditions that work, tests, commands and true. Counters and waits, with limits, sleep and exit 1. Reading files with while IFS= read -r line. Yuvan's patch run, where only 1 of 48 servers was patched. And interview questions, what they really ask.](../images/scripting-while-loop/1796027345925-284064284.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a while Loop Actually Is

> 💡 **In one line**
> 
> A bash `while` loop runs a command, and as long as that command exits with status 0 it runs the body and checks again; the first non zero status ends the loop.

A `for` loop needs the full list up front. A `while` loop does not. It keeps going as long as something is true: there are more lines to read, a process is still running, a counter is below its limit. That makes it the loop for files of unknown length, retries and waiting.

```bash
while CONDITION_COMMAND; do
  commands
done
```

*The shape of every while loop. The condition is a command, and only its exit status matters.*

```bash
i=1
while (( i <= 3 )); do
  echo "round $i"
  i=$((i + 1))
done
```

*A simple counter. Forget the i=$((i + 1)) line and this loop never ends.*

```plaintext
round 1
round 2
round 3
```

---

## 2. How bash Runs a while Loop

There is no special boolean in bash. The condition is just a command, and bash looks at its exit status, the same `$?` you met in the exit codes topic.

![How a while loop runs, from top to bottom. First bash runs the condition, which can be any command or test. A yellow decision checks whether the exit status is 0. On yes, bash runs the body, everything up to done, and goes back to run the condition again. On no, a non zero status, the black node shows the loop ends at done and the script carries on.](../images/scripting-while-loop/1796027347503-20627981.png)

*The condition runs before every round, including the first. If it fails at once, the body never runs.*

- **Checked first:** if the condition fails the very first time, the body runs zero times.
- **Checked every round:** the condition command runs again after each pass, so it should be cheap or rate limited with `sleep`.
- **Exit status of the loop:** the status of the last command run in the body, or 0 if the body never ran.
- **Something must change:** the body has to move the condition along, by changing a variable, consuming input or waiting for the world to change.

---

## 3. Conditions You Will Actually Use

| Condition | Keeps looping while | Typical use |
|---|---|---|
| (( i < 10 )) | the arithmetic test is true | Counters and limits |
| [[ -f /tmp/deploy.lock ]] | the lock file exists | Waiting for another job to finish |
| pgrep -x apt-get > /dev/null | an apt-get process is running | Waiting before you patch |
| IFS= read -r line | read got another line | Processing a file line by line |
| ! curl -fs --max-time 3 URL | the URL is not healthy yet | Polling a service |
| true or : | always | Menus and daemons that exit with break |

Any command works. `grep -q`, `systemctl is-active --quiet`, `kubectl get` and your own functions all return a status, so they can all drive a loop. Putting `!` in front flips the status.

---

## 4. Counters, Waits and Limits

A loop that waits for the outside world must have a ceiling, or one stuck process can hang a CI job for hours. Before patching, Yuvan's servers sometimes had an automatic apt-get run in progress. This loop waits for it, but gives up after 5 minutes.

```bash
waited=0
while pgrep -x apt-get > /dev/null; do
  if (( waited >= 300 )); then
    echo "apt-get still running after ${waited}s, giving up" >&2
    exit 1
  fi
  echo "apt-get is busy, waiting (${waited}s so far)"
  sleep 10
  waited=$((waited + 10))
done
echo "apt is free, continuing"
```

*Wait while another apt-get runs, check a limit every round, and fail clearly instead of hanging.*

On a fresh Ubuntu 24.04 instance where an automatic update was still running at boot, the output looked like this; your timing will differ:

```plaintext
apt-get is busy, waiting (0s so far)
apt-get is busy, waiting (10s so far)
apt-get is busy, waiting (20s so far)
apt is free, continuing
```

> **Note**
> 
> Use `x=$((x + 1))` rather than `((x++))` in scripts with `set -e`. When x is 0, `((x++))` evaluates to 0, returns status 1, and set -e kills the script on the very first round.

---

## 5. Reading a File Line by Line

This is the most common job for a while loop in DevOps scripts, and it has one correct form that you should type from memory.

```bash
while IFS= read -r line || [[ -n "$line" ]]; do
  echo "host: $line"
done < hosts.txt
```

*The safe pattern. The file is fed with < after done, not piped in.*

- **IFS=:** for this read only, do not trim spaces and tabs from the start and end of the line.
- **-r:** keep backslashes as they are. Without it, `C:\deploy\new` turns into `C:deploynew`.
- **|| [[ -n "$line" ]]:** if the last line has no newline at the end, read returns 1 but still fills the variable. This keeps that last line.
- **done < hosts.txt:** the whole loop reads from the file, and the loop runs in the current shell.

Here is the difference that last guard makes, on a three line file whose last line has no trailing newline, which is common when files are edited in some web editors:

```bash
while IFS= read -r host; do echo "host: $host"; done < hosts.txt
echo "---"
while IFS= read -r host || [[ -n "$host" ]]; do echo "host: $host"; done < hosts.txt
```

```plaintext
host: trade-api-01
host: trade-api-02
---
host: trade-api-01
host: trade-api-02
host: trade-api-03
```

#### Splitting columns

Give `read` several names and set `IFS` to the separator, and each line is split into fields. The last name gets whatever is left over.

```bash
while IFS=, read -r name ip role; do
  printf '%-14s %-12s %s\n' "$name" "$ip" "$role"
done < servers.csv
```

*servers.csv has lines like trade-api-01,10.0.4.11,api.*

```plaintext
trade-api-01   10.0.4.11    api
trade-api-02   10.0.4.12    api
trade-db-01    10.0.5.20    db
```

To loop over a command's output instead of a file, use process substitution: `done < <(kubectl get pods --no-headers)`. It keeps the loop in the current shell, for the reason the next section explains.

---

## 6. The Two Traps That Broke Yuvan's Script

Here is the original script. It looks reasonable, and it has two bugs.

```bash
count=0
cat hosts.txt | while read host; do
  ssh "$host" "sudo apt-get install -y --only-upgrade openssl"
  count=$((count + 1))
done
echo "Patched $count servers"
```

*The original. Do not use this.*

#### Trap one: the pipe runs the loop in a subshell

In bash, every part of a pipeline runs in its own subshell. The loop after `|` increments its own copy of `count`, and that copy disappears when the loop ends. The `echo` runs in the parent shell, where `count` is still 0. That is why the script printed `Patched 0 servers`.

#### Trap two: ssh eats the rest of the file

Every command inside the loop shares the loop's standard input. `read` took the first line, then ssh started and read everything else on standard input to forward it to the remote host. When ssh finished, `read` found the end of the file and the loop stopped after one server.

![Why only one server was patched, in two rows. Top row, left to right: hosts.txt with 48 lines feeds the loop's standard input, which is shared by the body. The yellow node shows read takes line 1, host equals trade-api-01. Bottom row, left to right: the yellow node shows ssh reads standard input too, so lines 2 to 48 are gone. Then read hits end of file and returns exit status 1. The black node shows the loop ends early with 1 of 48 servers patched.](../images/scripting-while-loop/1796027348518-491171978.png)

*ssh, ffmpeg, docker exec -i and anything else that reads standard input can swallow the lines meant for read.*

> 💡 **Who else is reading stdin?**
> 
> Whenever a while read loop stops early for no clear reason, look for a command in the body that reads standard input. Give it `-n` (ssh), `< /dev/null` (most other tools), or read the file on a separate descriptor with `while read -r host <&3; do ... done 3< hosts.txt`.

---

Running `shellcheck` on the original script flags both problems: SC2095 warns that ssh may swallow stdin, and SC2031 warns that `count` was changed in a subshell. Two seconds of linting would have saved three weeks of exposure.

## 7. Yuvan's Patch Script, Rebuilt

1. Feed the file with `done < "$hosts_file"` so counters survive the loop.
2. Read with `IFS= read -r` and keep a last line that has no newline.
3. Skip blank lines and lines that start with `#`.
4. Run ssh with `-n`, BatchMode and a connect timeout.
5. Count successes and failures separately, and exit 1 if anything failed.

```bash
#!/usr/bin/env bash
set -u

hosts_file="${1:-hosts.txt}"
patched=0
failed=0

while IFS= read -r host || [[ -n "$host" ]]; do
  if [[ -n "$host" && "$host" != \#* ]]; then
    echo "Patching $host"
    if ssh -n -o BatchMode=yes -o ConnectTimeout=5 "$host" \
      "sudo apt-get update -qq && sudo apt-get install -y -qq --only-upgrade openssl"; then
      patched=$((patched + 1))
    else
      echo "FAILED: $host" >&2
      failed=$((failed + 1))
    fi
  fi
done < "$hosts_file"

echo "Patched $patched servers, $failed failed"
if (( failed > 0 )); then
  exit 1
fi
```

*patch-openssl.sh. Run it as ./patch-openssl.sh hosts.txt from the jump box.*

The rerun took about 9 minutes. The output, trimmed to the first and last lines, read like this:

```plaintext
Patching trade-api-01
Patching trade-api-02
Patching trade-api-03
Patching trade-api-48
Patched 48 servers, 0 failed
```

Yuvan then ran `ssh -n trade-api-31 "dpkg-query -W openssl"` on a few random hosts to confirm the new version was really installed, and the next internal scan came back clean on all 48.

---

## 8. Common Myths

**✅ Pros**

- Reality: the condition is any command; only its exit status decides.
- Reality: the body can run zero times if the condition fails at once.
- Reality: done < file keeps variables; only the piped form loses them.
- Reality: every waiting loop needs a limit, or it can hang a pipeline for hours.

**❌ Cons**

- Myth: while needs a [ ] test after it.
- Myth: a while loop always runs at least once.
- Myth: variables set inside a while read loop are always lost.
- Myth: while true is fine because the service will come up eventually.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| cat file \| while read ... | Counters and flags reset after the loop | while ... done < file |
| read without -r and IFS= | Backslashes vanish and leading spaces are trimmed | while IFS= read -r line |
| No guard for the last line | A file without a final newline loses its last line | Add \|\| [[ -n "$line" ]] |
| ssh or docker exec -i in the body | The command swallows the remaining lines | ssh -n, < /dev/null, or a separate fd |
| Forgetting to change the counter | The loop never ends | Update the variable in every path |
| while true with no limit or sleep | CPU spins or the job hangs forever | sleep each round and exit after a maximum |

---

## 10. Interview Questions on This Topic

while loops come up in scripting rounds and often in debugging questions, because the traps are so common in real scripts.

| Question | What a strong answer includes |
|---|---|
| How do you read a file line by line? | while IFS= read -r line; done < file, and what IFS= and -r do |
| Why is my counter 0 after the loop? | The piped loop ran in a subshell; feed it with redirection instead |
| My loop over hosts stops after one ssh. Why? | ssh reads stdin; use ssh -n or a separate file descriptor |
| for or while, how do you choose? | for over a known list, while for conditions, input of unknown length, retries |
| Write a loop that waits for a service | Health command as condition, sleep, attempt limit, exit 1 on timeout |

#### A weak answer and a strong one

> I would use cat file | while read line and do the work inside the loop.

> I would write while IFS= read -r line || [[ -n "$line" ]] with done < file, so spaces and backslashes are kept, the last line is not lost, and the loop runs in the current shell so counters survive. If the body calls ssh I add -n, because ssh otherwise reads the rest of the file. I hit both bugs on a 48 server patch run once: the counter said 0 and only one host was patched.

The strong answer gives the exact pattern, explains each part and names both traps with a real story. Interviewers often follow up with the ssh question, and this candidate has already answered it.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

1. Create a test file with no final newline: `printf 'web-1\nweb-2\nweb-3' > hosts.txt`
2. Run `while read -r h; do echo "$h"; done < hosts.txt` and notice web-3 is missing. Add the `|| [[ -n "$h" ]]` guard and run it again.
3. Count lines with `cat hosts.txt | while read -r h; do n=$((n+1)); done; echo "$n"`, then rewrite it with `done < hosts.txt` and compare.
4. Simulate a hungry command: put `cat > /dev/null` inside the body and see the loop stop after one line. Change it to `cat < /dev/null > /dev/null` and see all three lines.
5. Write a loop that waits for `/tmp/ready` to exist with a 60 second limit, then run `touch /tmp/ready` from a second terminal.
6. Run `shellcheck` on your script and fix every warning.

---

## 12. Key Takeaways

- A `while` loop runs its body as long as its condition command exits with status 0, and checks before every round.
- Read files with `while IFS= read -r line || [[ -n "$line" ]]; do ... done < file`.
- A pipe into `while` runs the loop in a subshell, so variables set inside are lost. Use redirection or process substitution.
- Commands that read standard input, like ssh, swallow the loop's input. Use `ssh -n`, `< /dev/null` or a separate descriptor.
- Every loop that waits on something outside the script needs a sleep, a limit and a clear `exit 1`.
- Next up is **until Loop**, which runs while its condition fails and reads naturally for waiting until a service is ready.
