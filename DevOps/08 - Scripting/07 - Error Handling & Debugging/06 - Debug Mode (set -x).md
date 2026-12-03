# Debug Mode (set -x)

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-debug-mode-set-x

Samar worked on the platform team of a food delivery company in Hyderabad. Every release of the order service went through a Jenkins job that copied the build to 8 servers and then ran a small bash script, `deploy-check.sh`, to confirm each server answered `200` on its health endpoint. The script tried 30 times, 10 seconds apart, before giving up.

One Thursday evening, right before the dinner rush, the check failed on every single server. The app itself was fine; Samar could open the health URL in a browser and see `{"status":"UP"}`. Two teammates spent nearly three hours adding `echo` lines to the script, and every echo printed a URL that looked perfect. The release, which carried a fix for failed UPI refunds, sat blocked the whole time.

Samar finally re-ran the script with one extra flag, `bash -x`, and found the bug in about two minutes. This lesson is about that flag: how to switch it on, how to read what it prints, and how to use it without leaking secrets into your CI logs.

![Map of this topic. In the centre is Debug Mode (set -x). Around it are six parts: what it does, prints each command first. Turning it on, with bash -x, set -x and set +x. Reading the trace, the plus signs and a better PS4. Trace to a file, with BASH_XTRACEFD. Secrets and CI, Samar's blocked release. And interview questions, what they really ask.](../images/scripting-debug-mode-set-x/1796034362246-537479306.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What set -x Does

> 💡 **In one line**
> 
> `set -x`, also written `set -o xtrace`, makes bash print every command to stderr after expanding its variables and just before running it, so you see exactly what the script really executed.

The important words are *after expanding*. When you read a script you see `"http://${host}:8080/health"`. The trace shows what that turned into at run time, with real values, real quoting and any invisible characters made visible. Most bash bugs are a variable holding something different from what you assumed, and the trace shows that directly.

Each traced line starts with the value of the `PS4` variable, which is `+ ` by default. The trace goes to stderr, so it does not mix with output you pipe or redirect from stdout.

![How bash traces one line. A script line such as curl http://${host}:8080/health is first expanded by bash: variables, quotes and globs. Then bash asks whether xtrace is on. If yes, it prints PS4 and the expanded command to stderr or to BASH_XTRACEFD, and then runs the command. If no, it runs the command with nothing extra printed.](../images/scripting-debug-mode-set-x/1796034364744-491529016.png)

*The trace is printed after expansion and before the command runs.*

---

## 2. Turning It On and Off

There are three common ways, and each has a place.

#### Trace the whole script from outside

```bash
bash -x deploy-check.sh
```

*No edit needed. Good for a one off run on a server or your laptop.*

#### Trace from inside the script

```bash
set -x
sudo systemctl restart order-service
systemctl is-active order-service
set +x
```

*`set -x` switches tracing on and `set +x` switches it off, so you can trace only the part you suspect.*

```plaintext
+ sudo systemctl restart order-service
+ systemctl is-active order-service
active
+ set +x
```

Notice the last line. `set +x` is itself traced, because tracing is still on when bash prints it.

#### Behind a DEBUG switch

```bash
if [[ "${DEBUG:-0}" == "1" ]]; then
  set -x
fi
```

*Leave this near the top of every script. Then `DEBUG=1 ./deploy-check.sh` traces it and a normal run stays quiet.*

> **Note**
> 
> You can check whether tracing is on with `[[ $- == *x* ]]`. The special variable `$-` holds the single letter flags that are currently set.

---

## 3. Reading the Trace

This is the trace Samar saw, from `bash -x deploy-check.sh` on the Jenkins agent, an Ubuntu 24.04 machine. The script is short:

```bash
#!/usr/bin/env bash
set -euo pipefail

check_health() {
  local host=$1
  local code
  code=$(curl -s -o /dev/null -w '%{http_code}' "http://${host}:8080/health" || true)
  [[ "$code" == "200" ]]
}

while read -r host; do
  if check_health "$host"; then
    echo "${host} healthy"
  else
    echo "${host} NOT healthy" >&2
    exit 1
  fi
done < hosts.txt
```

*deploy-check.sh, the version that blocked the release.*

```plaintext
+ set -euo pipefail
+ read -r host
+ check_health $'10.0.4.12\r'
+ local $'host=10.0.4.12\r'
+ local code
++ curl -s -o /dev/null -w '%{http_code}' $'http://10.0.4.12\r:8080/health'
++ true
+ code=000
+ [[ 000 == \2\0\0 ]]
```

Here is how to read it:

- **One plus sign:** a command running at the top level of the script, or inside a function called from it.
- **Two plus signs:** one level deeper, here inside the `$( )` command substitution. Bash repeats the first character of PS4 once for each level.
- **Quoting:** bash prints values in a form you could paste back into a shell. `$'...'` means the value contains a special character, shown as an escape.
- **The clue:** `\r` is a carriage return. Every host name ended with one, so curl got `http://10.0.4.12\r:8080/health`, failed, and printed `000`.
- **The [[ ]] line:** `\2\0\0` is just how bash shows a literal pattern on the right of `==`. It means the plain text 200.

Echo never showed the problem, because a carriage return is invisible in a terminal and in the Jenkins console. The trace showed it on the third line.

---

## 4. A Better PS4: File, Line and Function

In a 300 line script, a plain `+` does not tell you where you are. Set PS4 to include the file, the line number and the function. Use single quotes, so the variables are expanded each time a line is traced rather than once when PS4 is set.

```bash
export PS4='+ ${BASH_SOURCE##*/}:${LINENO}:${FUNCNAME[0]:-main}: '
bash -x deploy-check.sh
```

```plaintext
+ deploy-check.sh:2:main: set -euo pipefail
+ deploy-check.sh:11:main: read -r host
+ deploy-check.sh:12:main: check_health $'10.0.4.12\r'
+ deploy-check.sh:5:check_health: local $'host=10.0.4.12\r'
+ deploy-check.sh:6:check_health: local code
++ deploy-check.sh:7:check_health: curl -s -o /dev/null -w '%{http_code}' $'http://10.0.4.12\r:8080/health'
++ deploy-check.sh:7:check_health: true
+ deploy-check.sh:7:check_health: code=000
+ deploy-check.sh:8:check_health: [[ 000 == \2\0\0 ]]
```

Now each line says exactly which file, line and function it came from. `${FUNCNAME[0]:-main}` prints `main` when the code is not inside any function. Because PS4 is exported, child bash scripts run as your user pick it up too.

---

## 5. Sending the Trace to a File

A trace on stderr mixes with real error messages, and in a cron job it may vanish. Since bash 4.1 you can send the trace to its own file descriptor with `BASH_XTRACEFD`, and keep stderr clean.

```bash
#!/usr/bin/env bash
set -euo pipefail

if [[ "${DEBUG:-0}" == "1" ]]; then
  exec 5>>"/tmp/deploy-trace-$(date +%F).log"
  BASH_XTRACEFD=5
  PS4='+ ${BASH_SOURCE##*/}:${LINENO}:${FUNCNAME[0]:-main}: '
  set -x
fi

echo "deploying release ${1:?usage: deploy.sh RELEASE}"
```

*With `DEBUG=1`, the trace goes to a dated file in /tmp while normal output and errors look exactly as usual.*

```bash
DEBUG=1 ./deploy.sh v2.14.0
cat /tmp/deploy-trace-2026-11-28.log
```

```plaintext
deploying release v2.14.0
+ deploy.sh:11:main: echo 'deploying release v2.14.0'
```

The terminal shows only the normal message. The trace file holds the traced line, with its file, line number and function. Lines before `set -x` are not traced, which is why the setup itself does not appear.

The simpler alternative is `bash -x script.sh 2> trace.log`, which works on any bash but captures the trace and real errors together in one file.

---

## 6. Keeping Secrets Out of the Trace

The trace prints commands after expansion, which means it prints the *values* of your variables. A token in a header, a database password in a connection string, all of it lands in the log in plain text. CI logs are often readable by the whole engineering team and kept for months.

Turn tracing off around sensitive lines. Wrapping `set +x` in a group with stderr sent to `/dev/null` also hides the `+ set +x` line itself:

```bash
{ set +x; } 2>/dev/null
curl -s -H "Authorization: Bearer ${API_TOKEN}" https://api.example.com/v1/deploys
set -x
```

*The token line is never traced. Tracing resumes after it.*

- **Jenkins:** the Pipeline `sh` step runs the shell with `-xe`, which is why Jenkins logs are full of `+` lines. Credentials bound with `withCredentials` are masked, but values built from them may not be.
- **GitHub Actions:** registered secrets are masked as `***` in logs. A value derived from a secret, such as a base64 encoded copy, is not masked unless you add it with the `::add-mask::` command.
- **Rule of thumb:** never leave a permanent `set -x` in a script that handles credentials. Use the DEBUG switch so tracing is a choice.

> 💡 **Why this matters**
> 
> A trace is the most honest record of what a script did, which is exactly why it is dangerous. Treat a trace log like a database dump: useful, temporary, and never pasted into a public chat or ticket without reading it first.

---

## 7. Related Debug Tools in Bash

| Tool | What it does | When to reach for it |
|---|---|---|
| bash -n script.sh | Reads the script and checks syntax without running anything | Before running a script on a production server |
| bash -v script.sh | Prints each line as it is read, before expansion | Seeing the raw code next to its effect |
| bash -x script.sh | Traces every command after expansion | Finding which value is not what you expected |
| set -x / set +x | Turns the trace on and off inside the script | Tracing one suspicious block only |
| PS4 | Sets the prefix of each traced line | Adding file, line and function names |
| BASH_XTRACEFD | Sends the trace to another file descriptor | Keeping stderr clean, tracing cron jobs |
| trap '...' ERR | Runs code when a command fails | Printing the failing line and exit code |
| shellcheck | Static analysis of the script | Catching quoting and logic bugs before any run |

---

## 8. Samar's Release, Fixed Properly

Once the trace pointed at the carriage return, the whole story made sense. Someone had edited `hosts.txt` on a Windows laptop that morning to add a new server, and the editor saved it with Windows line endings.

![How the release got blocked, in two rows. First row: hosts.txt was edited on Windows and saved with CRLF line endings. read -r host keeps the hidden carriage return. The curl URL becomes malformed and the status code is 000. Second row: the health check fails on all 8 servers, and the release is blocked for 3 hours.](../images/scripting-debug-mode-set-x/1796034366054-222191786.png)

*One invisible character at the end of each line, and the check could never pass.*

Samar fixed it in this order:

1. **Confirm the cause:** `file hosts.txt` printed `ASCII text, with CRLF line terminators`.
2. **Fix the data:** `sed -i 's/\r$//' hosts.txt` stripped the carriage returns, and the release went out in ten minutes.
3. **Fix the script:** strip a trailing `\r` from every host and skip blank lines, so the next CRLF file cannot break it.
4. **Fix the repo:** a `.gitattributes` line, `*.txt text eol=lf`, so Git stores and checks out the file with Unix endings.
5. **Make debugging cheap:** the DEBUG switch, the better PS4 and BASH_XTRACEFD went into the team's script template.
6. **Add a check:** the Jenkins job now fails early if any input file contains a carriage return.

```bash
while read -r host; do
  host=${host%$'\r'}
  [[ -z "$host" ]] && continue
  if check_health "$host"; then
    echo "${host} healthy"
  else
    echo "${host} NOT healthy" >&2
    exit 1
  fi
done < hosts.txt
```

*The new loop. `${host%$'\r'}` removes one trailing carriage return if it is there.*

```plaintext
10.0.4.12 healthy
10.0.4.13 healthy
10.0.4.14 healthy
```

The next time a check failed, the on call engineer ran the Jenkins job with `DEBUG=1` and had a full trace file attached to the build within a minute, instead of three hours of echo lines.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: set -x shows commands after expansion, so you see real values, not the source code.
- Reality: the trace goes to stderr, so 2>/dev/null or a redirect can hide it.
- Reality: tracing prints secrets in plain text unless you switch it off around them.
- Reality: a few targeted set -x and set +x lines beat dozens of echo statements.

**❌ Cons**

- Myth: set -x just prints the lines of the script as written.
- Myth: the trace always appears in the normal output of a script.
- Myth: CI tools always mask anything sensitive that a trace prints.
- Myth: debugging bash means adding echo after every line.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving set -x on in production scripts | Huge logs and leaked tokens | Use a DEBUG switch that is off by default |
| PS4 in double quotes | LINENO is frozen at the line where PS4 was set | Always set PS4 in single quotes |
| #!/usr/bin/env bash -x as the shebang | On Linux env looks for a program named bash -x and fails | Use bash -x script.sh or set -x inside |
| Tracing a whole 500 line script | The real problem is buried in noise | Wrap only the suspicious block |
| Debugging with echo only | Invisible characters like \r stay hidden | Use set -x, or printf '%q\n' "$var" |

---

## 10. Interview Questions on This Topic

Bash debugging questions are common in DevOps and SRE interviews, often as "a script works locally but fails in CI, what do you do?"

| Question | What a strong answer includes |
|---|---|
| What does set -x do? | Prints each command after expansion to stderr, prefixed by PS4 |
| What do + and ++ mean in a trace? | Nesting depth, such as inside $( ) or a subshell |
| How do you add line numbers to a trace? | PS4 with BASH_SOURCE, LINENO and FUNCNAME, in single quotes |
| How do you keep a trace out of stderr? | BASH_XTRACEFD pointing at a file descriptor opened with exec |
| How do you avoid leaking secrets? | { set +x; } 2>/dev/null around sensitive lines, and DEBUG switches |

#### A weak answer and a strong one

> I would add echo statements to see where the script fails.

> I would run it with bash -x, or turn on a DEBUG switch, and set PS4 to show the file, line and function. The trace shows each command after expansion, so I see the real values. Once, every host in our file ended with a carriage return; echo looked fine but the trace showed $'10.0.4.12\r'. I keep tracing off around secrets, and use BASH_XTRACEFD when I need a trace from a cron job.

The strong answer explains why the trace beats echo, shows how to make it readable, and covers the security side without being asked.

---

## 11. Try This Today

About 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

- **Step 1:** create a file with Windows endings: `printf 'one\r\ntwo\r\n' > hosts.txt`.
- **Step 2:** write a loop that reads it and runs `echo "host=[$host]"`. Run it normally and notice how odd but unclear the output looks.
- **Step 3:** run the same script with `bash -x` and find the `$'one\r'` in the trace.
- **Step 4:** set the better PS4 from section 4 and run it again. Then send the trace to a file with BASH_XTRACEFD.
- **Step 5:** add `TOKEN=demo123` and a line that uses it, then hide that line from the trace with `{ set +x; } 2>/dev/null`.

---

## 12. Key Takeaways

- set -x prints each command after expansion and before it runs, so you see real values.
- Use bash -x for a whole script, or set -x and set +x around one block.
- Extra plus signs show nesting, and $'...' in the trace reveals hidden characters like \r.
- A single quoted PS4 with BASH_SOURCE, LINENO and FUNCNAME tells you exactly where each line came from.
- BASH_XTRACEFD sends the trace to its own file and keeps stderr clean.
- Turn tracing off around secrets, and keep it behind a DEBUG switch.
- Next up is **Logging**, which shows how to give scripts timestamped, levelled log messages that stay useful long after the run is over.
