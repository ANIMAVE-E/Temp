# Return Values

*Scripting › Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-return-values

Esha was a site reliability engineer at a food delivery company in Hyderabad. Every release of the checkout service went out as a canary: the new version took 5% of traffic for 10 minutes, then a bash script counted the HTTP 5xx errors in the canary's nginx log. More than 50 errors meant roll back. Anything else meant promote to 100%. For eight months the count sat between 0 and 12, and the gate did its job quietly.

On a Saturday at 8:05 PM, right in the dinner rush, release v2.42.0 went out with a bad database pool setting. The canary threw 300 errors in ten minutes. The script printed `canary errors: 44` and promoted the release. For 23 minutes about a third of checkouts failed. Around 11,000 orders never went through, close to ₹38 lakh of food that was never cooked. In the postmortem Esha found the cause in one line: the counting function used `return "$count"` to hand back the number, and bash had quietly turned 300 into 44.

![Map of this topic. A black header node named Return Values points to a dashed box with six parts. return and dollar question mark, a status from 0 to 255. Returning data, echo plus command substitution. Other ways back, namerefs and globals. Esha's canary gate, 300 errors, not 44. Status and data together, if not x equals the output of f. Interview questions, what they really ask.](../images/scripting-return-values/1796034205015-629124263.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Return Value Means in Bash

> 💡 **In one line**
> 
> A bash function hands back two different things: an **exit status**, a number from 0 to 255 set with `return` that only says success or failure, and **output**, any text it prints to stdout, which the caller captures with `$( )`.

In languages like Python or Java, `return` sends back any value you like: a string, a list, a large number. Bash works differently. A shell function behaves like a small command. Commands do not return values; they finish with an exit status, and they print text. Your function does exactly the same.

So the first question for any function you write is simple. Does the caller need a *yes or no*, or does it need *data*? A yes or no goes through `return`. Data such as a count, a version tag, a file path or a JSON blob goes through stdout. Mixing the two up is what cost Esha's team that Saturday night.

> return answers "did it work?". stdout answers "what did you find?".

---

## 2. return and the Exit Status

`return N` ends the function and sets its exit status to N. The caller reads it from `$?` right after the call, or more often tests it directly with `if`, `&&` or `||`. By convention 0 means success and anything else means some kind of failure, just like with commands.

```bash
is_port_open() {
  local host=$1 port=$2
  if timeout 2 bash -c "</dev/tcp/$host/$port" 2>/dev/null; then
    return 0
  fi
  return 1
}

if is_port_open 10.0.4.12 5432; then
  echo "postgres is reachable"
else
  echo "postgres is down" >&2
fi
```

*A yes or no question is the perfect job for `return`. The caller never looks at a number; it just branches on success.*

Two details matter in daily work. First, if a function ends without any `return`, its status is the status of the last command it ran. Second, `return` with no number uses the status of the command just before it. That makes small check functions very short.

```bash
user_exists() {
  id "$1" >/dev/null 2>&1
}

user_exists deploy && echo "deploy user found"
user_exists ghost || echo "no user called ghost"
```

*The status of `id` becomes the status of the function. No explicit `return` is needed.*

#### The 0 to 255 trap

An exit status is a single byte, so it can only hold 0 to 255. Bash does not complain if you pass a bigger number. It keeps only the remainder after dividing by 256. This is exactly what happened to Esha's 300 errors.

```bash
big() { return 300; }
big
echo "300 came back as $?"

wrap() { return 256; }
wrap
echo "256 came back as $?"
```

```plaintext
300 came back as 44
256 came back as 0
```

The second line is even worse than the first. A function that found 256 problems would report 0, which every caller reads as perfect success. The rule is firm: never use `return` to send back a count, a size, a port number or anything that is real data. `shellcheck` catches a literal like `return 300` as error SC2152, but it cannot catch `return "$count"`, because the value only exists at run time.

---

## 3. Returning Data with echo and $( )

To send data back, the function prints it, and the caller captures it with **command substitution**, `$( )`. Bash runs the function in a subshell, collects everything it writes to stdout, removes trailing newlines and puts the result in your variable.

```bash
get_image_tag() {
  local service=$1
  kubectl get deployment "$service" -n prod \
    -o jsonpath='{.spec.template.spec.containers[0].image}' | cut -d: -f2
}

tag=$(get_image_tag checkout)
echo "checkout is running $tag"
```

*The function prints one line, the image tag. The caller stores it in `tag`.*

Against a production cluster the output looks like this; your tag will differ.

```plaintext
checkout is running v2.41.2
```

Because stdout is now the data channel, it has to stay clean. Every progress message, warning or debug line must go to **stderr** with `>&2`. stderr still shows up in the terminal and in cron mail, but `$( )` never captures it.

```bash
log() {
  printf '%s %s\n' "$(date +%H:%M:%S)" "$*" >&2
}

count_errors() {
  log "counting 5xx lines in $1"
  awk '$9 ~ /^5/ { n++ } END { print n + 0 }' "$1"
}
```

*`log` writes to stderr, so only the number from `awk` reaches the caller. In the nginx combined log format, field 9 is the status code.*

![One function with three outputs. A black node, count_errors runs, one function with three outputs, splits into three paths. The exit status, set by return N and limited to 0 to 255, goes to the caller, who tests it with if, double ampersand, double pipe or dollar question mark. stdout, where echo or printf write the data, goes to the caller, who captures it with errors equals the output of count_errors. stderr, the grey path for log lines written with redirect to file descriptor 2, goes to the terminal or a log file and is never captured by command substitution.](../images/scripting-return-values/1796034205647-26609805.png)

*Status, data and logs travel on three separate channels. Keep each one for its own job.*

---

## 4. The Half Fix That Still Promoted

The first patch after the incident moved the count to `echo`, which was right. But the function also printed a friendly progress line with a plain `echo`. Esha caught it in staging, where the gate promoted a release that had 300 errors all over again.

```bash
count_errors() {
  echo "counting 5xx lines"
  echo 300
}

errors=$(count_errors)
if [ "$errors" -gt 50 ]; then
  echo rollback
else
  echo promote
fi
```

Run with bash, the output is this.

```plaintext
t.sh: line 7: [: counting 5xx lines
300: integer expression expected
promote
```

The variable held two lines, not a number. The `[` test failed with status 2, `if` treated that as false, and the script fell into the `else` branch. A broken comparison looked exactly like a healthy canary. Two lessons come out of this: keep stdout for data only, and design gates so that any failure leads to the safe choice, which here is rollback.

---

## 5. Other Ways to Send Values Back

Command substitution is the most common way, but it runs the function in a subshell. Any variable the function sets disappears when the subshell ends, and a fork per call adds up inside a loop of thousands. Bash has two other options.

#### A nameref (bash 4.3 and newer)

```bash
get_disk_use() {
  local -n out_ref=$1
  out_ref=$(df --output=pcent / | tail -1 | tr -dc '0-9')
}

root_pct=""
get_disk_use root_pct
echo "root disk at ${root_pct}%"
```

*The caller passes a variable *name*. `local -n` makes `out_ref` an alias for it, so assigning to `out_ref` sets `root_pct` directly.*

```plaintext
root disk at 63%
```

Pick a nameref name the caller is unlikely to use. If the caller passed a variable that is itself called `out_ref`, bash warns about a circular name reference and the value never arrives.

#### A global variable

The oldest trick is to set an agreed global, often in capitals like `RESULT`. It is fast and works in bash 3.2, which macOS still ships. It is also fragile, because any other function can overwrite it. Use it only in small scripts.

| Method | How the caller gets it | Good for | Watch out for |
|---|---|---|---|
| return N | $? or if, &&, \|\| | Success or failure, yes or no checks | Only 0 to 255; bigger values wrap |
| echo plus $( ) | var=$(func) | Counts, tags, paths, JSON | Logs on stdout pollute the value; subshell cost |
| Nameref, local -n | func var_name | Hot loops, arrays, many values | Needs bash 4.3 or newer; name clashes |
| Global variable | Read RESULT after the call | Tiny scripts, bash 3.2 | Any function can overwrite it |

---

## 6. Getting Status and Data Together

Most real functions need both: the data, and a way to say it could not be produced. The exit status of a command substitution assignment is the exit status of the function inside it, so you can test both in one line.

```bash
set -o pipefail

if ! tag=$(get_image_tag checkout); then
  echo "could not read the checkout image tag" >&2
  exit 1
fi
echo "current tag: $tag"
```

*`pipefail` matters here: without it, the pipeline's status is the status of `cut`, which succeeds even when `kubectl` fails.*

> **Note**
> 
> Write `local tag` on one line and `tag=$(...)` on the next. If you write `local tag=$(...)` in one line, `$?` holds the status of the `local` builtin, which is almost always 0, and the failure disappears. The next topic covers this in detail.

---

## 7. Esha's Canary Gate, Fixed Properly

Here is the gate as Esha rewrote it. The count travels on stdout, logs go to stderr, the exit status only says whether counting worked, and every doubtful path ends in rollback.

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG=/var/log/nginx/canary-access.log
LIMIT=50

log() { printf '%s %s\n' "$(date +%H:%M:%S)" "$*" >&2; }

count_errors() {
  local file=$1
  if [[ ! -r $file ]]; then
    log "cannot read $file"
    return 2
  fi
  log "counting 5xx lines in $file"
  awk '$9 ~ /^5/ { n++ } END { print n + 0 }' "$file"
}

main() {
  local errors
  if ! errors=$(count_errors "$LOG"); then
    log "error count failed, rolling back to be safe"
    ./rollback.sh
    exit 1
  fi
  log "canary 5xx count: $errors (limit $LIMIT)"
  if (( errors > LIMIT )); then
    ./rollback.sh
  else
    ./promote.sh
  fi
}

main "$@"
```

*canary-gate.sh: `count_errors` prints the number and returns 2 only when it cannot read the log.*

Replaying the v2.42.0 canary log on a staging box gives this; the last line comes from `rollback.sh`.

```plaintext
20:15:07 counting 5xx lines in /var/log/nginx/canary-access.log
20:15:07 canary 5xx count: 300 (limit 50)
rolling back checkout to v2.41.2
```

![Decision flow of the fixed canary gate. The canary runs for 10 minutes on 5 percent of checkout traffic. count_errors prints 300 on stdout. A decision asks whether the function succeeded with exit status 0. If no, the grey path rolls back because the count cannot be trusted. If yes, a second decision asks whether 300 is above the limit of 50. If yes, the black outcome rolls back and restores v2.41.2. If no, the release is promoted to 100 percent of traffic.](../images/scripting-return-values/1796034206363-597581058.png)

*Data decides the threshold check. The exit status decides whether the data can be trusted at all.*

> 💡 **What changed**
> 
> The tools stayed the same: bash, awk and the same nginx log. What changed was using each channel for its own job. The number travels as text, so 300 stays 300, and a failure to count leads to rollback instead of a silent promote.

Two weeks later a release with a bad cache key threw 87 errors during its canary. The gate logged `canary 5xx count: 87 (limit 50)` and rolled back in under a minute. Customers never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: return sets only an exit status from 0 to 255; data goes out on stdout.
- Reality: a value of 256 comes back as 0, which every caller reads as success.
- Reality: stderr is for humans and logs; $( ) captures stdout only.
- Reality: a function without return still has a status, from its last command.

**❌ Cons**

- Myth: return works like Python and can send back any value.
- Myth: a big number just gets capped at 255, so it is still a failure.
- Myth: anything a function prints ends up in the captured variable.
- Myth: a function with no return statement always reports success.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| return "$count" for real numbers | Values wrap at 256, so 300 becomes 44 | echo the number and capture it with $( ) |
| Progress messages with plain echo | Captured value holds extra lines and breaks math | Send logs to stderr with >&2 |
| local x=$(func) on one line | $? is the status of local, so failures vanish | Declare with local first, assign on the next line |
| Pipelines without pipefail | Status comes from the last command only | Use set -o pipefail in scripts |
| Gates that promote on any odd result | A broken check looks like a healthy one | Make every failure path take the safe action |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it quickly shows whether someone has only copied scripts or has actually debugged them.

| Question | What a strong answer includes |
|---|---|
| How does a bash function return a value? | Exit status with return for success or failure, data on stdout captured with $( ) |
| What range can return use? | 0 to 255; larger values wrap modulo 256, so 256 becomes 0 |
| Why send logs to stderr inside a function? | $( ) captures stdout only, so logs on stdout corrupt the returned data |
| How do you get data and a failure signal together? | if ! var=$(func); then handle; plus pipefail for pipelines |
| When would you use a nameref? | To set a caller's variable without a subshell, in bash 4.3 or newer |

#### A weak answer and a strong one

> You use return to send the value back, and then read it with dollar question mark.

> A bash function has an exit status and an output. return sets the status, only 0 to 255, so I use it for success or failure. Data goes to stdout and the caller captures it with command substitution, while logs go to stderr so they do not pollute the value. I once fixed a canary gate where return turned 300 errors into 44 and promoted a bad release.

The strong answer names both channels, gives the range limit with its real consequence, and closes with an incident the candidate understood deeply. That is what makes an interviewer trust the rest of the answers.

---

## 11. Try This Today

You need any Linux shell: WSL, a Multipass VM, a free tier cloud instance or the Cloud Shell in your cloud console. It takes about 15 minutes.

1. Write `f() { return 300; }`, call it and print `$?`. Then try 255, 256 and 511 and predict each result before you run it.
2. Write `count_lines() { wc -l < "$1"; }` and capture it with `n=$(count_lines /etc/passwd)`. Print `$n`.
3. Add `echo "counting..."` inside the function and capture it again. See the value break, then change it to `echo "counting..." >&2`.
4. Make the function `return 2` when the file is missing, and call it with `if ! n=$(count_lines /nope); then echo failed; fi`.
5. If your bash is 4.3 or newer, rewrite it with `local -n` and compare.
6. Run `shellcheck` on your script and fix whatever it reports.

---

## 12. Key Takeaways

- A bash function gives back an exit status and output, and they have different jobs.
- return sets only a status from 0 to 255; larger numbers wrap, so 300 becomes 44 and 256 becomes 0.
- Return data by printing it to stdout and capturing it with `var=$(func)`.
- Keep stdout clean: logs and warnings go to stderr with `>&2`.
- Use `if ! var=$(func)` and `pipefail` to get the data and a failure signal together.
- Next up is **Local Variables**, which shows how to keep a function's working variables from leaking into the rest of the script and why `local x=$(cmd)` hides failures.
