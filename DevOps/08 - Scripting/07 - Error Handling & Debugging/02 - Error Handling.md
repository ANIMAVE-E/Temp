# Error Handling

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-error-handling

Manav ran deployments for an edtech company in Hyderabad. The web app lived on four servers, and a 30 line bash script shipped every release: download the tarball from S3, extract it into a new release folder, point the `current` symlink at it and restart the service. It had worked about 200 times, so nobody looked at it closely.

On the morning of a national mock test, with 1.2 lakh students about to log in, Manav deployed version 4.18.0 a few minutes before the build had finished uploading. `aws s3 cp` failed with a 404. The script did not notice. `tar` failed on the missing file. The script did not notice that either. It created an empty release folder, pointed `current` at it, restarted the service on all four servers and printed *Deploy finished*. The site was down for 25 minutes while the support inbox filled up.

Every single command had reported its failure through its exit status. The script simply never asked. That is what error handling fixes.

![Map of this topic. At the top is Error Handling. Below it are six parts: checking commands with if, double ampersand and double pipe. Clear error messages with a die function on stderr. Traps, where EXIT cleans up and ERR reports. Retries and strategy, whether to fail, retry or fall back. A safe deploy, Manav's exam day script. And interview questions, what they really ask.](../images/scripting-error-handling/1796026176889-785589365.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Error Handling Means

> 💡 **In one line**
> 
> Error handling is making a script notice when a command fails, decide what to do about it, tell a human clearly, clean up after itself and exit with a status that reflects what really happened.

By default bash keeps going after a failed command. That is useful in an interactive terminal and dangerous in automation, because each step usually depends on the one before it. A missing download leads to a failed extract, which leads to an empty folder, which leads to an outage.

Good error handling answers four questions for every command that matters: **can this fail**, **what happens next if it does**, **what should the person reading the log see**, and **what must be undone**. You already know the raw material from the previous topic: every command returns an exit status. Now you will act on it.

---

## 2. Checking Commands with if, && and ||

The simplest pattern is to attach a reaction directly to the command that might fail.

```bash
cd /opt/app/releases || exit 1

if ! tar -xzf web.tar.gz -C /opt/app/releases/4.18.0; then
  echo "extract failed" >&2
  exit 4
fi

systemctl is-active --quiet web && echo "web is running"
```

*`||` runs only on failure, `&&` only on success, and `if !` runs a block when the command fails.*

`cd dir || exit 1` deserves special attention. A `cd` that silently fails leaves the script in the wrong directory, and every relative path after it, including any `rm`, now points somewhere you did not intend. ShellCheck flags a bare `cd` with warning SC2164 for exactly this reason.

> **Note**
> 
> a && b || c is not an if else. If a succeeds but b fails, c runs as well. Use a real if block whenever there are two different reactions.

---

## 3. A die Function and Clear Error Messages

Writing `echo ...; exit N` after every command gets repetitive. Most production scripts define a tiny helper, usually called `die`, that prints to stderr and exits with a chosen code.

```bash
die() {
  local code=$1
  shift
  echo "deploy.sh: ERROR: $*" >&2
  exit "$code"
}

[ "$#" -eq 1 ] || die 2 "usage: deploy.sh <version>"
cd /opt/app || die 1 "cannot cd to /opt/app"
mkdir -p /opt/app/releases/4.18.0 || die 1 "cannot create release folder"
```

*One line per check, and every failure gets a message and a distinct exit code.*

If the release folder cannot be created, the person reading the CI log sees one clear line. On an Ubuntu 24.04 runner, the output looks like this:

```plaintext
mkdir: cannot create directory '/opt/app/releases/4.18.0': Permission denied
deploy.sh: ERROR: cannot create release folder
```

- **Send errors to stderr:** with `>&2`. Normal output can then be piped or captured without error text mixed in.
- **Name the script:** a message that starts with `deploy.sh:` is easy to find in a log full of other tools.
- **Say what failed and what it means:** "could not download web-4.18.0.tar.gz" beats "error 3" every time.

---

## 4. Cleaning Up with trap EXIT

`trap` tells bash to run a command when something happens. `trap cleanup EXIT` runs `cleanup` whenever the script ends, whether it finished normally or stopped early with `exit`. That makes it the right place to delete temp folders, release lock files and stop helper processes.

```bash
tmp_dir=$(mktemp -d)
cleanup() {
  rm -rf "$tmp_dir"
}
trap cleanup EXIT
```

*Set the trap straight after creating the thing it must remove.*

Without the trap, every early `exit` in the script would need its own copy of the cleanup code, and sooner or later one would be forgotten. Over months that leaves hundreds of stray folders in `/tmp` and stale lock files that block the next run.

---

## 5. Catching Unchecked Failures with trap ERR

You cannot wrap every line in an `if`. `trap ... ERR` is a safety net: it fires whenever a command fails and nothing checked it. Inside the trap, bash gives you the line number in `$LINENO` and the failing command in `$BASH_COMMAND`.

```bash
#!/usr/bin/env bash
tmp_dir=$(mktemp -d)

cleanup() {
  rm -rf "$tmp_dir"
}

on_error() {
  echo "deploy.sh: status $1 at line $2: $3" >&2
  exit "$1"
}

trap cleanup EXIT
trap 'on_error $? $LINENO "$BASH_COMMAND"' ERR

cp /etc/hosts "$tmp_dir/"
ls /opt/app/releases/missing
echo "this line never runs"
```

*on_error reports the failure and exits; the EXIT trap then cleans up.*

On an Ubuntu 24.04 server the run looks like this:

```plaintext
ls: cannot access '/opt/app/releases/missing': No such file or directory
deploy.sh: status 2 at line 17: ls /opt/app/releases/missing
```

![What happens when an unchecked command fails, top to bottom: the script runs a command such as tar, ln or systemctl. The command fails with a non zero status and nobody checked it. The ERR trap fires and logs the status, line and command, highlighted in yellow. The handler exits with that status to stop before more damage, highlighted in yellow. The EXIT trap runs and removes temp files. Finally the caller sees the failure, shown in black, for example a CI step turning red.](../images/scripting-error-handling/1796026177636-646044249.png)

*ERR catches what you forgot to check; EXIT makes sure cleanup always happens.*

Three rules about ERR save a lot of confusion:

- **It does not stop the script by itself:** the handler above calls `exit`. Without that, bash prints your message and carries on to the next line.
- **Checked commands do not trigger it:** a failure inside an `if` condition, before `&&` or `||`, or after `!` is treated as handled.
- **Functions do not inherit it:** a failure inside a function is not trapped unless you turn on `set -E`, also written `set -o errtrace`.

---

## 6. Retrying Flaky Commands

Some failures are temporary: a 503 from an API, an S3 throttle, a service that needs ten seconds to boot. Failing on the first try wastes a deploy. A small retry function with a growing delay handles these cleanly.

```bash
retry() {
  local attempts=$1
  shift
  local delay=2
  local n
  for ((n = 1; n <= attempts; n++)); do
    if "$@"; then
      return 0
    fi
    if ((n < attempts)); then
      echo "attempt $n/$attempts failed: $*, retrying in ${delay}s" >&2
      sleep "$delay"
      delay=$((delay * 2))
    fi
  done
  echo "giving up after $attempts attempts: $*" >&2
  return 1
}

retry 3 curl -fsS -o /dev/null http://127.0.0.1:3000/health
```

*Runs any command up to N times, doubling the wait each time: 2, 4, 8 seconds.*

When the app needs two tries to come up, the output looks like this:

```plaintext
curl: (7) Failed to connect to 127.0.0.1 port 3000 after 0 ms: Couldn't connect to server
attempt 1/3 failed: curl -fsS -o /dev/null http://127.0.0.1:3000/health, retrying in 2s
```

The `-f` flag matters. Without it, `curl` returns 0 even for an HTTP 500 page, because the transfer itself worked. With `-f`, any HTTP status of 400 or above makes it exit 22.

---

## 7. Choosing a Strategy

Not every failure deserves the same reaction. Ask two questions: is it temporary, and is there a safe fallback?

![Decision flow for a failed command, top to bottom. A command failed, shown in black. Is it temporary, such as a network error, rate limit or 503, highlighted in yellow? If yes, retry with backoff, 2 seconds, 4 seconds, 8 seconds, then give up. If no, is there a safe fallback such as a cache or the previous release, highlighted in yellow? If yes, fall back and warn by logging to stderr. If no, fail fast with a clear message and a non zero exit, shown in black.](../images/scripting-error-handling/1796026178282-98047430.png)

*Retry the temporary, fall back when it is safe, and fail fast for everything else.*

| Strategy | Use it for | Example |
|---|---|---|
| Fail fast | Anything later steps depend on | Download failed, so do not extract |
| Retry with backoff | Network calls and slow starts | Health check, S3 copy, apt update |
| Fall back | When a safe older state exists | Roll the symlink back to the last release |
| Ignore on purpose | Failures that truly do not matter | rm -f old.pid \|\| true, with a reason |
| Log and continue | Batch jobs over many items | One of 40 servers unreachable, report it at the end |

---

## 8. Manav's Deploy Script, Fixed Properly

Here is the rewritten script. It passes ShellCheck with no warnings, and each failure has its own exit code: 2 for usage, 3 for download, 4 for a bad release and 5 for a failed health check after rollback.

```bash
#!/usr/bin/env bash
readonly APP_DIR=/opt/app
readonly BUCKET=s3://acme-releases/web

die() {
  local code=$1
  shift
  echo "deploy.sh: ERROR: $*" >&2
  exit "$code"
}

retry() {
  local attempts=$1
  shift
  local n
  for ((n = 1; n <= attempts; n++)); do
    "$@" && return 0
    ((n < attempts)) && echo "attempt $n/$attempts failed, retrying in $((2 ** n))s" >&2 && sleep $((2 ** n))
  done
  return 1
}

cleanup() {
  rm -rf "$tmp_dir"
}

on_error() {
  echo "deploy.sh: status $1 at line $2: $3" >&2
  exit "$1"
}

[ "$#" -eq 1 ] || die 2 "usage: deploy.sh <version>"
version=$1
release_dir="$APP_DIR/releases/$version"

tmp_dir=$(mktemp -d) || die 1 "cannot create a temp folder"
trap cleanup EXIT
trap 'on_error $? $LINENO "$BASH_COMMAND"' ERR

retry 3 aws s3 cp "$BUCKET/web-$version.tar.gz" "$tmp_dir/" --only-show-errors ||
  die 3 "could not download web-$version.tar.gz"

mkdir -p "$release_dir"
tar -xzf "$tmp_dir/web-$version.tar.gz" -C "$release_dir" ||
  die 4 "could not extract the release"
[ -f "$release_dir/server.js" ] || die 4 "release has no server.js, refusing to switch"

previous=$(readlink -f "$APP_DIR/current")
ln -sfn "$release_dir" "$APP_DIR/current"
sudo systemctl restart web

if ! retry 5 curl -fsS -o /dev/null http://127.0.0.1:3000/health; then
  echo "deploy.sh: health check failed, rolling back to $previous" >&2
  ln -sfn "$previous" "$APP_DIR/current"
  sudo systemctl restart web
  exit 5
fi

echo "deployed $version"
```

*deploy.sh: check, report, clean up, retry and roll back.*

Run against the same missing build, it now stops at the first problem and leaves the live site alone:

```plaintext
$ ./deploy.sh 4.18.0; echo "exit status: $?"
fatal error: An error occurred (404) when calling the HeadObject operation: Key "web/web-4.18.0.tar.gz" does not exist
attempt 1/3 failed, retrying in 2s
fatal error: An error occurred (404) when calling the HeadObject operation: Key "web/web-4.18.0.tar.gz" does not exist
attempt 2/3 failed, retrying in 4s
fatal error: An error occurred (404) when calling the HeadObject operation: Key "web/web-4.18.0.tar.gz" does not exist
deploy.sh: ERROR: could not download web-4.18.0.tar.gz
exit status: 3
```

What Manav changed, in order:

1. **Listed every step that can fail:** download, extract, symlink, restart and health check.
2. **Added die and distinct exit codes:** so the CI log says exactly what broke.
3. **Added trap EXIT:** the temp download folder is always removed.
4. **Added trap ERR:** any unchecked failure now stops the script with a line number.
5. **Wrapped the network calls in retry:** the S3 copy and the health check get a few chances.
6. **Added a rollback:** if the new release is unhealthy, `current` goes back to the previous one.

> 💡 **What changed**
> 
> Two weeks later a release with a broken config reached the servers. The health check failed five times, the script rolled back to 4.17.2 within 40 seconds and exited 5. Students saw nothing. Manav saw a red CI step with a clear message, fixed the config and shipped again after lunch.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: bash continues after a failed command unless you check it or tell it to stop.
- Reality: trap ERR only reports unless the handler calls exit.
- Reality: || true should be rare and always for a reason you can explain.
- Reality: retries help only with temporary failures; a missing file stays missing.

**❌ Cons**

- Myth: a script stops by itself when a command fails.
- Myth: adding trap ERR makes a script safe on its own.
- Myth: adding || true everywhere makes a script robust.
- Myth: retrying every command fixes flaky deploys.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Bare cd before rm or cp | Files are changed in the wrong directory | cd dir \|\| exit 1 |
| Error messages on stdout | Errors get mixed into captured output | Send them to stderr with >&2 |
| Cleanup only at the end | Early exits leave temp files and locks | Use trap cleanup EXIT |
| curl without -f | An HTTP 500 looks like success | Use curl -fsS in scripts |
| Endless retry loops | A hard failure hangs the job for hours | Cap attempts and back off |

---

## 10. Interview Questions on This Topic

Interviewers often hand over a short script and ask what happens when one line fails. These are the questions behind that exercise.

| Question | What a strong answer includes |
|---|---|
| What does bash do after a failed command? | Continues by default; you must check it or use set -e |
| How do you clean up temp files reliably? | trap cleanup EXIT, set right after creating them |
| What is trap ERR for? | Reporting unchecked failures with LINENO and BASH_COMMAND, plus exit |
| When would you retry? | Temporary failures only, with a cap and growing delay |
| Why cd dir \|\| exit? | A failed cd makes later relative paths hit the wrong place |

#### A weak answer and a strong one

> I put echo statements in the script so I know if something fails.

> I check every command that later steps depend on, using if or || with a die function that prints to stderr and exits with a distinct code. trap cleanup EXIT removes temp files on any exit, and an ERR trap that calls exit catches anything I missed, with the line number. Network calls get a capped retry with backoff, and deploys roll back the symlink if the health check fails. That turned a 25 minute outage at my last job into a 40 second automatic rollback.

The strong answer names concrete tools, explains why each one exists and ends with a measurable result.

---

## 11. Try This Today

Use any Linux shell, such as WSL, a Multipass VM or a free tier instance. It takes about 25 minutes.

- **Break it:** write a script that runs `cd /nope` then `touch here.txt`, and see where the file lands.
- **Fix it:** add `|| exit 1` and a `die` function, then run it again.
- **Trap it:** create a temp folder with `mktemp -d`, add `trap cleanup EXIT`, end the script early with `exit 3` and confirm the folder is gone.
- **Catch it:** add the `on_error` ERR trap, run an unchecked `ls /nope` and read the line number it prints.
- **Retry it:** use the retry function on `curl -fsS https://example.com/nope` and watch it give up after three attempts.

---

## 12. Key Takeaways

- Bash keeps going after failures by default, so every important command needs a check.
- A die function sends a clear message to stderr and exits with a distinct code.
- trap cleanup EXIT runs on every exit; trap ERR reports unchecked failures and should call exit.
- Retry only temporary failures, with a cap and a growing delay, and fall back when a safe older state exists.
- Never write a bare cd, and use curl -f so HTTP errors become exit statuses.
- Next up is **set -e**, which makes bash stop on unchecked failures automatically, and shows the surprising places where it does not.
