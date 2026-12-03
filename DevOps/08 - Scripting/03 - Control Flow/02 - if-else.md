# if-else

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-if-else

Rudra was the only DevOps engineer at an edtech startup in Pune that ran live quizzes for about 40,000 school students. Releases went out every evening through a small bash script called `deploy.sh`. It copied the new build, restarted the service and printed one cheerful line at the end: `Deploy finished`. The script printed that line every single time, no matter what had happened above it.

One Thursday at 7:05 PM, a release shipped with a wrong database password in its config. The service restarted, failed to connect, and started returning 502 errors. The script still said `Deploy finished`, so Rudra closed the laptop. For the next 25 minutes around 3,000 students in an evening quiz saw an error page, and the support team got more than 400 messages before anyone noticed. The fix that came out of that night was small: the script learned to ask one question, did the health check pass, and to do something different for each answer. That question is an **if-else**.

![Map of this topic. A black header node labelled if-else points to six parts. Exit status decides, where 0 means true. Commands as conditions, such as systemctl, grep and curl. Test brackets, the single bracket, double bracket and double parentheses forms. Rudra's deploy fix, with a health check and rollback. Combining checks with and, or and the trap in that one liner. And interview questions, what they really ask.](../images/scripting-if-else/1796025490526-27924839.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What if-else Actually Is

> 💡 **In one line**
> 
> An if-else runs a condition, and if that condition succeeds (exit status 0) bash runs the `then` block, otherwise it runs the `else` block, so exactly one of the two paths always runs.

In the previous topic you met the plain `if`, which runs a block only when the condition is true and does nothing otherwise. That is fine for optional work like printing a debug line. In real automation, though, the false case almost always needs its own action: send an alert, roll back, exit with an error, or pick a default. `else` gives that second path a home.

```bash
if CONDITION; then
  commands when CONDITION succeeds
else
  commands when CONDITION fails
fi
```

*The shape of every if-else in bash. `then` starts the first block, `else` starts the second, and `fi` (if spelt backwards) closes it.*

A tiny working example you can paste into any Linux terminal:

```bash
f=/etc/hosts
if [ -f "$f" ]; then
  echo "found $f"
else
  echo "missing $f"
fi
```

```plaintext
found /etc/hosts
```

Change `f` to `/etc/nothing` and run it again. This time the `else` branch prints `missing /etc/nothing`. One script, two outcomes, and you always know which one happened.

---

## 2. How Bash Decides: Exit Status, Not True or False

This is the idea that confuses people coming from Python or Java. Bash has no real boolean type. The thing after `if` is always a **command**, and bash looks at that command's **exit status**. Exit status 0 means success, which bash treats as true. Anything from 1 to 255 means failure, which bash treats as false.

![Flow of an if-else from top to bottom. First bash runs the condition, which can be any command or test. Then a yellow decision asks whether the exit status is 0. If yes, the then block runs and the else block is skipped. If the status is anything from 1 to 255, the else block runs and the then block is skipped. Both paths meet at fi, a black node, and the script continues.](../images/scripting-if-else/1796025491165-59664607.png)

*bash only asks one question: did the condition command exit with 0?*

Even the square bracket is a command. `[` is a shell builtin (there is also a `/usr/bin/[` file on most systems), and `]` is just its last argument. You can see the exit status yourself with `$?`, which holds the status of the last command:

```bash
[ 5 -gt 3 ]; echo $?
[ 5 -gt 9 ]; echo $?
grep -q root /etc/passwd; echo $?
```

```plaintext
0
1
0
```

> **Note**
> 
> Because the condition is a command, bash runs it fully before deciding. If that command has side effects, like `mkdir` or `curl`, those side effects happen whichever branch is chosen.

---

## 3. The Three Ways to Write a Test

Most conditions you write are comparisons. Bash gives you three tools for them, and picking the right one avoids a whole class of bugs.

| Form | What it is | Best for | Example |
|---|---|---|---|
| [ ... ] | POSIX test command, works in sh and bash | Portable scripts, simple file checks | [ -f "$f" ] |
| [[ ... ]] | Bash keyword with safer parsing | Strings, patterns, combining with && and \|\| | [[ $env == prod* ]] |
| (( ... )) | Bash arithmetic evaluation | Integer maths and comparisons | (( usage >= 85 )) |
| any command | Uses the command's own exit status | Service, file content, network checks | systemctl is-active --quiet nginx |

#### Operators you will use every week

| Operator | Meaning | Example |
|---|---|---|
| -f / -d | Path is a regular file / a directory | [ -d /opt/app/releases ] |
| -e / -s | Path exists / file exists and is not empty | [ -s /etc/app/config.yaml ] |
| -x / -r / -w | Executable / readable / writable by you | [ -x /usr/local/bin/kubectl ] |
| -z / -n | String is empty / not empty | [ -z "$TOKEN" ] |
| = and != | Strings are equal / not equal | [ "$ENV" = "prod" ] |
| -eq -ne -lt -le -gt -ge | Integer comparisons | [ "$count" -ge 3 ] |
| ! | Negates the result | [ ! -f /tmp/lock ] |

`-gt` compares numbers, while `>` inside `[[ ]]` compares strings alphabetically. So `[[ 10 > 9 ]]` is false, because the character 1 sorts before 9. For numbers use `-gt` or `(( ))`.

---

## 4. Your First Real if-else: A Disk Check

Rudra's second job after the deploy fix was a disk alert, because the quiz servers wrote large answer logs. Here is the script:

```bash
#!/usr/bin/env bash
usage=$(df --output=pcent / | tail -1 | tr -dc '0-9')

if [ "$usage" -ge 85 ]; then
  echo "WARNING: root disk at ${usage}%"
else
  echo "OK: root disk at ${usage}%"
fi
```

*`df --output=pcent /` prints only the use percentage of the root disk. `tail -1` drops the header and `tr -dc '0-9'` keeps only the digits, so `usage` becomes a plain number like 91.*

On an Ubuntu 24.04 server with a nearly full root disk, the output looks like this; your number will differ:

```plaintext
WARNING: root disk at 91%
```

- **Quotes around $usage:** if `df` ever returns nothing, an unquoted empty variable leaves `[ -ge 85 ]`, which errors out. Quoted, you get a clear integer error instead of a confusing one.
- **-ge, not >=:** inside single brackets, `>` is a redirection and would create a file called `=`. Numeric comparisons in `[ ]` always use the letter operators.
- **Spaces matter:** `["$usage" -ge 85]` without spaces fails, because `[` is a command and needs to be a separate word.

---

## 5. Commands as Conditions

The most useful if-else lines in DevOps scripts do not use brackets at all. They ask a real tool a yes or no question and trust its exit status.

```bash
if systemctl is-active --quiet nginx; then
  echo "nginx is running"
else
  echo "nginx is down, starting it" >&2
  sudo systemctl start nginx
fi

if grep -q "OutOfMemoryError" /var/log/app/app.log; then
  echo "Found OOM errors in the log"
else
  echo "No OOM errors"
fi

if ! id deploy >/dev/null 2>&1; then
  echo "User deploy does not exist"
fi
```

- **systemctl is-active --quiet:** prints nothing and exits 0 only if the unit is active.
- **grep -q:** quiet mode, exits 0 as soon as it finds a match, 1 if not found and 2 if the file cannot be read.
- **curl -fsS:** `-f` makes curl exit with code 22 on HTTP 400 or higher, `-s` hides the progress bar and `-S` still shows real errors.
- **! command:** flips the result, so the block runs when the command fails.
- **>&2:** sends the warning to standard error, where log collectors and cron emails expect problems to go.

> Writing `if [ $(grep -c error app.log) -gt 0 ]` works, but `if grep -q error app.log` says the same thing faster and stops at the first match.

---

## 6. Combining Conditions and the One Line Trap

Inside `[[ ]]` you can join tests with `&&` (and) and `||` (or):

```bash
if [[ "$ENV" == "prod" && "$(whoami)" != "deploy" ]]; then
  echo "Only the deploy user can release to prod" >&2
  exit 1
else
  echo "Checks passed for $ENV"
fi
```

Run as a normal user with `ENV=prod`, it prints the error and exits with status 1:

```plaintext
Only the deploy user can release to prod
```

Now the trap. Many people shorten an if-else into one line using `A && B || C`. It looks the same, but it is not:

```bash
nginx -t && sudo systemctl reload nginx || echo "nginx config is broken"
```

*If `nginx -t` passes but the reload itself fails, `C` still runs and blames the config, which sends you debugging the wrong thing.*

`C` runs when `A` fails *or* when `B` fails. A real if-else runs `else` only when the condition fails. Try `true && false || echo "C ran"` and you will see `C ran` printed even though the condition was true. Keep the one liner for cases where `B` cannot fail, like a plain `echo`, and use a full if-else everywhere else.

> 💡 **Rule of thumb**
> 
> If the then block contains anything that can fail, such as a restart, a copy or an API call, write a proper if-else. The two extra lines are cheaper than a misleading alert at night.

---

## 7. Rudra's Deploy Script, Fixed

Here is the deploy script after that Thursday. Every risky step now has a decision attached to it.

![Deploy flow from top to bottom: check that the release folder exists, then switch the current symlink and restart the service, then a yellow health check with curl -fsS on the health URL. From the health check, a pass leads to the then branch, a black node that prints healthy and exits 0. A fail leads to the else branch, which rolls back to the previous release and exits 1.](../images/scripting-if-else/1796025491914-472283058.png)

*The health check result chooses the branch, so a broken release can no longer look like a success.*

```bash
#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/opt/quizapp"
NEW_RELEASE="$1"
HEALTH_URL="http://localhost:8080/health"

if [ ! -d "$APP_DIR/releases/$NEW_RELEASE" ]; then
  echo "Release $NEW_RELEASE not found in $APP_DIR/releases" >&2
  exit 1
fi

PREVIOUS=$(readlink -f "$APP_DIR/current")
ln -sfn "$APP_DIR/releases/$NEW_RELEASE" "$APP_DIR/current"
sudo systemctl restart quizapp
sleep 10

if curl -fsS --max-time 5 "$HEALTH_URL" >/dev/null; then
  echo "Deploy of $NEW_RELEASE is healthy"
else
  echo "Health check failed, rolling back to $(basename "$PREVIOUS")" >&2
  ln -sfn "$PREVIOUS" "$APP_DIR/current"
  sudo systemctl restart quizapp
  exit 1
fi
```

*deploy.sh, checked with ShellCheck. The release folder check stops early, and the health check if-else chooses between success and rollback.*

When the same bad config shipped again a month later, the run looked like this on the quiz server:

```plaintext
$ ./deploy.sh 2026-11-20-1904
curl: (22) The requested URL returned error: 502
Health check failed, rolling back to 2026-11-19-1858
$ echo $?
1
```

1. **Fail fast on bad input:** the first if stops the script when the release folder is missing.
2. **Remember the way back:** `PREVIOUS` stores the old release before anything changes.
3. **Switch and restart:** the symlink points to the new release and the service restarts.
4. **Ask the real question:** the health check is the condition, not a guess.
5. **Act on both answers:** success prints a message, failure rolls back and exits 1 so the CI job turns red.

A note on `set -e`: a failing command used as an `if` condition does not stop the script, because bash expects that command might fail. That is exactly why the curl check can sit under `set -euo pipefail` safely. The rollback took 12 seconds, and students saw nothing.

---

## 8. Common Myths

**✅ Pros**

- Reality: bash checks exit status, so 0 is true and any non zero value is false.
- Reality: [ is a command, so it needs spaces around it and around every operator.
- Reality: a command used as an if condition does not trigger set -e when it fails.
- Reality: A && B || C runs C when B fails too, so it is not a safe if-else.

**❌ Cons**

- Myth: bash if works on true and false values like Python.
- Myth: spaces inside the brackets are just style.
- Myth: set -e kills the script whenever any command fails, even inside if.
- Myth: A && B || C is just a shorter if-else.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted variables in [ ] | Empty value gives unary operator expected | Quote every variable: "$ENV" |
| Using > for numbers in [ ] | Creates a file named = or compares as text | Use -gt, -ge or (( )) |
| No spaces around [ and ] | command not found errors | Write [ "$a" = "$b" ] with spaces |
| Using A && B \|\| C for risky steps | C runs when B fails, giving wrong alerts | Write a full if-else block |
| Empty else with only echo | Script continues as if all is fine | Exit non zero or take a real action |
| Testing $? after another command | $? now holds the wrong status | Put the command directly after if |

---

## 10. Interview Questions on This Topic

Interviewers like if-else because a short answer shows whether you understand how the shell really works.

| Question | What a strong answer includes |
|---|---|
| How does bash decide if a condition is true? | Exit status of the condition command, 0 is true, 1 to 255 is false |
| Difference between [ ] and [[ ]]? | [ is a POSIX command, [[ is a bash keyword with safer parsing, patterns and && \|\| |
| Why quote variables in tests? | Empty or spaced values break word splitting and give errors |
| Is A && B \|\| C the same as if-else? | No, C also runs when B fails |
| Does set -e stop on a failed if condition? | No, conditions are exempt, the else branch runs instead |

#### A weak answer and a strong one

> if-else checks whether something is true or false and runs the right block.

> bash runs the condition as a command and checks its exit status. Zero runs the then block, anything else runs the else block. I prefer asking tools directly, like curl -fsS on a health URL or systemctl is-active --quiet, instead of parsing output. In our deploy script the health check is the if condition, and the else branch rolls back and exits 1 so the pipeline fails loudly.

The strong answer explains the exit status mechanism, names real commands and flags, and ends with a production use that a follow up question can dig into.

---

## 11. Try This Today

Build a small service checker in about 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Step 1:** create `check.sh` that takes a service name as `$1`.
- **Step 2:** use `if systemctl is-active --quiet "$1"; then` to print `$1 is running`, and in `else` print `$1 is down` to standard error and `exit 1`.
- **Step 3:** run it with `cron` (running by default on Ubuntu), then with a fake name like `nosuch`, and check `echo $?` each time.
- **Step 4:** run `shellcheck check.sh` and fix anything it reports.

---

## 12. Key Takeaways

- An if-else always runs exactly one of its two blocks, so the false case gets a real action.
- bash decides by exit status: 0 runs then, anything else runs else.
- Use [ ] for portable checks, [[ ]] for strings and combined tests, and (( )) for integer maths.
- Commands like systemctl is-active --quiet, grep -q and curl -fsS make the cleanest conditions.
- A && B || C is not an if-else, because C also runs when B fails.
- A health check inside if-else turned Rudra's silent bad deploy into a 12 second rollback.
- Next up is **elif**, which lets one if test several conditions in order, such as picking settings for dev, staging and prod.
