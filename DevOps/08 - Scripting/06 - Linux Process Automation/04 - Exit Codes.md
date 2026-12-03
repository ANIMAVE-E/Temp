# Exit Codes

*Scripting › Linux Process Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-exit-codes

Arjun was a DevOps engineer at a logistics startup in Gurugram. The web dashboard that 18,000 delivery drivers used to see their routes was a React app, built and pushed to an S3 bucket by a short `deploy.sh` script. The script ran `npm run build`, piped the output through `tee` into a log file, and then synced the `dist` folder to S3. It had worked for eight months.

One Tuesday morning a developer merged a change with a TypeScript error. The build failed halfway. The deploy job still showed a green tick, and `aws s3 sync` uploaded a half written `dist` folder with a new `index.html` pointing at JavaScript files that did not exist. For 25 minutes every driver opening the dashboard saw a blank white page, and the support team took more than 300 calls.

The log clearly showed `error TS2322`. The build had reported its failure in the one place that scripts actually read, its exit code, and the pipe through `tee` threw that number away. This lesson is about that number.

![Map of this topic. A black header node, Exit Codes, points to six parts in a dashed box. Reading $?, where 0 means success. set -e and pipefail, which stop on the first failure. Codes with meaning, such as 1, 2, 126, 127 and 137. Exit codes at work, Arjun's green but broken deploy. Acting on codes with &&, || and if. And interview questions, what they really ask.](../images/scripting-exit-codes/1796026010478-122615592.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Exit Code Is

> 💡 **In one line**
> 
> An exit code is the small number from 0 to 255 that every process hands back to its parent when it ends, where 0 means success and any other value means some kind of failure.

Every program, from `ls` to a Java service, finishes by calling `exit` with a number. The kernel keeps that number until the parent process collects it. When the parent is your shell, it stores the number in the special variable `$?`.

Output is for humans. The exit code is for machines. Cron, systemd, Docker, Kubernetes, Jenkins and GitHub Actions do not read your log lines to decide whether a step worked. They look only at this number. That is why getting exit codes right is the difference between a pipeline that catches a broken build and one that ships it.

---

## 2. Reading $? and the Codes You Will Meet

`$?` always holds the status of the *last* command that finished, so read it immediately. Here is a small script, `codes.sh`, run on an Ubuntu 24.04 server.

```bash
#!/usr/bin/env bash
ls /etc/hosts
echo "ls existing file: $?"
ls /nope
echo "ls missing file: $?"
grep -q "nginx" /etc/hosts
echo "grep no match: $?"
notacommand
echo "unknown command: $?"
```

*codes.sh: four commands, each followed by its exit status.*

```plaintext
/etc/hosts
ls existing file: 0
ls: cannot access '/nope': No such file or directory
ls missing file: 2
grep no match: 1
codes.sh: line 8: notacommand: command not found
unknown command: 127
```

Notice that `grep` returning 1 is not an error. It is grep's way of saying "no match". Each tool documents its own codes in its man page, under a section usually called *EXIT STATUS*.

| Code | Usual meaning | Where you see it |
|---|---|---|
| 0 | Success | Every command that worked |
| 1 | General failure, or a "no" answer | grep found nothing, diff found differences |
| 2 | Misuse or serious trouble | Bad arguments to a builtin, GNU ls on a missing path |
| 22 | HTTP error with curl -f | curl -f got a 4xx or 5xx response |
| 124 | Command timed out | timeout 30 ./slow.sh ran past 30 seconds |
| 126 | Found but cannot execute | Script without the execute permission |
| 127 | Command not found | Typo, or the tool is not on PATH |
| 128 + n | Killed by signal n | 130 is Ctrl+C, 137 is SIGKILL, 143 is SIGTERM |
| 255 | Exit status out of range, or ssh failed | ssh could not connect to the host |

Only 8 bits survive, so `exit 256` becomes 0 and `exit 300` becomes 44. Keep your own codes between 1 and 125 so they never clash with the shell's special values.

---

## 3. Acting on Exit Codes: &&, || and if

The shell gives you three ways to branch on an exit code without ever typing `$?`.

```bash
mkdir -p /opt/app/releases && echo "releases folder ready"
systemctl is-active --quiet nginx || echo "nginx is down"
if curl -fsS --max-time 5 http://localhost:8080/healthz > /dev/null; then
  echo "app healthy"
else
  echo "health check failed with code $?"
fi
```

*`&&` runs the next command only on success, `||` only on failure, and `if` picks a branch from the exit status of the command after it.*

```plaintext
releases folder ready
nginx is down
health check failed with code 7
```

Here nginx is stopped and nothing listens on port 8080. `systemctl is-active --quiet` prints nothing and answers with its exit code alone. curl exit code 7 means it could not connect at all; with `-f` it would return 22 if the app answered with an HTTP error.

![Decision flow for an exit code. A command finishes and the process calls exit with a number. The shell stores the status, and $? holds a number from 0 to 255. If the status is 0, the success path runs: && runs the next command and if takes the then branch. If the status is 1 to 255, the failure path runs: the or-list runs and if takes the else branch. With set -e on, the script stops right there.](../images/scripting-exit-codes/1796026011214-390293717.png)

*Every branch in a shell script is really a check on an exit code.*

> **Note**
> 
> `if` in bash does not test true or false values. It runs a command and checks whether it exited 0. Even `[[ -f file ]]` is a command that exits 0 or 1.

---

## 4. The Pipeline Trap: set -e and pipefail

This is exactly what broke Arjun's deploy. A pipeline's exit status is, by default, the status of its **last** command. The failures of earlier commands are silently dropped.

```bash
false | true
echo "status=$? each=${PIPESTATUS[*]}"
set -o pipefail
false | true
echo "status=$?"
```

*`PIPESTATUS` is a bash array holding the exit code of every command in the last pipeline.*

```plaintext
status=0 each=1 0
status=1
```

![Flow of Arjun's failing pipeline in two rows. First row: npm run build fails with exit 1, the pipe passes its output on, and tee build.log writes the log fine and exits 0. Second row: the pipeline status decides which number wins. Without pipefail the status is 0 and the deploy continues. With pipefail the status is 1 and set -e stops the script.](../images/scripting-exit-codes/1796026012004-6388007.png)

*Without pipefail, tee's success hides the build's failure.*

Three settings work together at the top of almost every serious bash script:

- **set -e:** exit the script as soon as a command fails. It does not fire for commands tested by `if`, `while`, `!`, or the left side of `&&` and `||`, because there a failure is expected.
- **set -u:** treat an unset variable as an error instead of an empty string.
- **set -o pipefail:** make a pipeline fail if any command in it fails, using the status of the last one that failed.

> 💡 **The real lesson**
> 
> set -e is a safety net, not error handling. It stops the script, but it cannot clean up or explain what went wrong. For steps that matter, check the exit code yourself with if, print a clear message to stderr and exit with a code you chose.

---

## 5. Setting Your Own Exit Codes

`exit N` ends a script with status N. `return N` does the same for a function. Without a number, both use the status of the last command that ran. Here is Arjun's rewritten deploy script.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly BUCKET="s3://fleet-dashboard-prod"
readonly HEALTH_URL="https://fleet.example.com/healthz"

npm ci
npm run build 2>&1 | tee build.log

if [[ ! -s dist/index.html ]]; then
  echo "build produced no dist/index.html" >&2
  exit 3
fi

aws s3 sync dist/ "$BUCKET" --delete

if ! curl -fsS --max-time 10 "$HEALTH_URL" > /dev/null; then
  echo "health check failed after deploy" >&2
  exit 4
fi

echo "deploy ok"
```

*deploy.sh: pipefail catches the failed build, and two custom codes say exactly which check failed.*

- **set -euo pipefail:** a failed `npm run build` now fails the pipeline, so the script stops before any upload.
- **exit 3:** a distinct code for "the build output is missing", easy to spot in CI.
- **exit 4:** a distinct code for "deployed but unhealthy", which should page someone.
- **>&2:** error messages go to stderr, so they show up even when stdout is redirected.

```plaintext
src/routes/RouteMap.tsx(41,7): error TS2322: Type 'string' is not assignable to type 'number'.
$ echo $?
1
```

That is the end of the output when the same TypeScript error comes back; the npm lines around it vary by npm version. The script stops at the build line, nothing reaches S3, and the job turns red.

---

## 6. Exit Codes Beyond the Shell

The same number travels through every tool in a DevOps stack.

#### Docker and Kubernetes

```bash
docker run --rm alpine:3.20 sh -c 'exit 3'; echo "container exited $?"
kubectl describe pod api-7c9f8d6b5-xk2lp | grep -A3 'Last State'
```

*`docker run` returns the exit code of the container's main process. Kubernetes records it for every container restart.*

```plaintext
container exited 3
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 30 Nov 2026 10:12:44 +0530
```

137 is 128 + 9: the container was killed with SIGKILL, here by the kernel's out of memory killer because it went over its memory limit. A container that exits 1 over and over usually means the app itself crashed, so read its logs with `kubectl logs --previous`.

#### systemd and CI

```plaintext
$ systemctl status report-worker
     Active: failed (Result: exit-code) since Mon 2026-11-30 09:41:02 IST; 3min ago
    Process: 2214 ExecStart=/opt/report/run.sh (code=exited, status=4/NOPERMISSION)
   Main PID: 2214 (code=exited, status=4/NOPERMISSION)
```

systemd shows the code next to `status=`. For codes 1 to 7 it adds an old LSB name, so a script's own exit 4 shows up as `4/NOPERMISSION` even when it has nothing to do with permissions. Read the number, not the label. In GitHub Actions, GitLab CI and Jenkins, a step fails the moment its command exits non zero. One detail worth knowing: a GitHub Actions `run` step on Linux with no `shell` set uses `bash -e`, while `shell: bash` adds `-o pipefail` too.

---

## 7. Arjun's Fix, Step by Step

1. **Find the lost code:** run the build with `PIPESTATUS` printed and see `1 0`, the build failing and tee succeeding.
2. **Add the safety net:** put `set -euo pipefail` at the top of `deploy.sh`.
3. **Check the output:** exit 3 if `dist/index.html` is missing or empty.
4. **Verify after upload:** curl the health URL with `-f` and exit 4 if it fails.
5. **Set the CI shell:** add `shell: bash` to the workflow steps so pipefail is on everywhere.
6. **Test the failure:** push a branch with a deliberate type error and confirm the job turns red with nothing uploaded.

Two weeks later another bad merge came in. The deploy job failed at the build step in 40 seconds, the S3 bucket still served the previous version, and not one of the 18,000 drivers noticed anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: tools decide success from the exit code alone, whatever the output says.
- Reality: a pipeline returns the last command's status unless pipefail is set.
- Reality: non zero means "not the happy path". grep and diff return 1 for a normal answer.
- Reality: set -e skips commands inside if, while and && or || lists, so it is a net, not a plan.

**❌ Cons**

- Myth: if a command printed an error, the script must have failed.
- Myth: if any command in a pipe fails, the whole pipe fails.
- Myth: every non zero exit code means something crashed.
- Myth: set -e catches every failure in the script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping into tee without pipefail | The first command's failure is lost | Use set -o pipefail or check PIPESTATUS |
| Reading $? after another command | You get the echo's status, not the one you wanted | Save it at once: rc=$? |
| Ending a script with echo "done" | The script always exits 0 | Exit with a code that reflects the real result |
| Using curl without -f | A 500 response still exits 0 | Use curl -fsS for checks |
| Custom codes above 125 | They clash with 126, 127 and signal codes | Pick codes from 1 to 125 |
| Adding \|\| true everywhere | Real failures are hidden forever | Ignore only the commands you mean to |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an exit code? | 0 to 255 from every process, 0 success, read with $? |
| What do 126, 127 and 137 mean? | Not executable, not found, killed by SIGKILL (128 + 9), often OOM |
| Why use set -euo pipefail? | Stop on failure, catch unset variables, do not hide pipe failures |
| A CI step printed errors but passed. Why? | Exit code was 0, often a pipe into tee or a trailing echo |
| How do you get every status in a pipe? | The PIPESTATUS array, read right after the pipeline |

#### A weak answer and a strong one

> Exit code 0 means the command worked and 1 means it failed.

> Every process returns a number from 0 to 255, and the shell keeps it in $?. Zero is success, anything else is a failure or a no, like grep returning 1 for no match. 126 and 127 mean not executable and not found, and 128 plus n means killed by signal n, so 137 in Kubernetes is usually an OOM kill. I start scripts with set -euo pipefail, because we once shipped a broken build when npm failed but tee exited 0.

The strong answer covers the range, the special codes, the signal rule, and a real pipeline failure the candidate learned from.

---

## 11. Try This Today

About 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

- **Read codes:** run `ls /nope; echo $?`, `grep -q root /etc/passwd; echo $?` and `timeout 1 sleep 5; echo $?`. You should see 2, 0 and 124.
- **Catch the trap:** run `false | tee /tmp/x.log; echo $?`, then `set -o pipefail` and run it again.
- **Signal codes:** start `sleep 100`, press Ctrl+C and check that `$?` is 130.
- **Your own codes:** write a script that exits 3 if a file is missing and 4 if it is empty, and test both cases.

---

## 12. Key Takeaways

- Every process exits with a number from 0 to 255; 0 is success and the shell stores it in $?.
- 126 is not executable, 127 is not found, and 128 + n means killed by signal n, so 137 is SIGKILL.
- A pipeline returns its last command's status; set -o pipefail and PIPESTATUS stop failures hiding.
- Use set -euo pipefail as a net, and explicit checks with clear custom codes for steps that matter.
- Docker, Kubernetes, systemd and every CI system judge success only by the exit code.
- Next up is **Signals**, which explains how processes are told to stop, pause or reload, and how your scripts can catch those messages and clean up.
