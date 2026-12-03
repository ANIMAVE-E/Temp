# Function Declaration

*Scripting › Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-function-declaration

Rehan was the only DevOps engineer at a healthtech SaaS company in Chennai with about 6,000 clinic users. The release script had grown over two years to 640 lines. Somewhere along the way, the same nine line block that printed a timestamped log line, restarted a service and polled its health URL had been copy pasted 14 times, once for each service.

In March the team changed the health endpoint from `/status` to `/health`. Rehan searched the script, updated 13 of the 14 copies and missed the one for the appointments service, which was buried in an `if` block. The next release restarted appointments, polled a URL that no longer existed, gave up after 20 tries and left the old version half stopped. Clinics could not book appointments for 18 minutes. The real problem was not the typo. It was that one piece of logic lived in 14 places. The cure is the first thing every scripting language teaches: write it once as a function and call it by name.

![Map of this topic. A black header node named Function Declaration points to a dashed box with six parts. What a function is, a named block of commands. Inspect and share, using type, declare and source. Two syntaxes, name with parentheses or the function keyword. Rehan's refactor, main and helpers. Define before calling, because bash reads top to bottom. Interview questions, what they really ask.](../images/scripting-function-declaration/1796026394725-13031329.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shell Function Actually Is

> 💡 **In one line**
> 
> A shell function is a named group of commands that the shell stores when it reads the definition and runs, in the current shell, every time you type that name like a command.

Once defined, a function behaves like any other command. You call it by name, pass it words after the name, redirect its output, use it in an `if`, or pipe it into `grep`. The difference from a separate script file is that the function runs inside the shell that is already running. No new process starts, so it is fast and it can see and change the script's variables.

Functions give you three things a long script badly needs:

- **One place to fix:** change the health check once and all 14 services get the fix.
- **Names that explain:** `deploy_service billing-api 8081` reads like a sentence. Nine lines of curl and sleep do not.
- **Small testable pieces:** you can source the file and call one function by hand to see what it does.

> If you have pasted the same block twice, the third paste should be a function.

---

## 2. Two Ways to Declare a Function

```bash
#!/usr/bin/env bash
backup_db() {
  echo "dumping orders database"
}

function rotate_logs {
  echo "rotating logs"
}

backup_db
rotate_logs
```

*Both forms define a function. The first is POSIX; the second comes from ksh and works in bash and zsh.*

```plaintext
dumping orders database
rotating logs
```

| Form | Example | Works in | When to use it |
|---|---|---|---|
| POSIX | backup_db() { ...; } | sh, dash, bash, zsh, ksh, BusyBox sh | Default choice; required for /bin/sh scripts and Alpine images |
| function keyword | function backup_db { ...; } | bash, zsh, ksh | Fine in bash only scripts if your team prefers it |
| Both together | function backup_db() { ...; } | bash and zsh | Avoid; it is neither portable nor standard |

A few syntax rules trip up almost everyone at first:

- **The parentheses stay empty:** you never list parameters inside them. Arguments arrive as `$1`, `$2` and so on, which the next topic covers.
- **Spaces around the braces:** `{` and `}` are reserved words, so they need a space after `{` and a newline or `;` before `}`.
- **One line form:** `greet() { echo "hello"; }` needs that last semicolon. Without it, bash treats `}` as an argument to echo and keeps waiting for the real end.
- **Names:** letters, digits and underscores, starting with a letter or underscore. Use lower case with underscores, like `wait_for_health`, so they never look like environment variables.

Here is the missing semicolon in action, run in bash on Ubuntu 24.04:

```bash
bash -c 'greet() { echo hi }'
```

```plaintext
bash: -c: line 1: syntax error: unexpected end of file
```

---

## 3. Define Before You Call

Bash reads and runs a script from top to bottom, one command at a time. A function definition is itself a command: running it stores the function, nothing more. So a call only works if the definition line has already been executed.

```bash
#!/usr/bin/env bash
log_msg "starting backup"

log_msg() {
  echo "[$(date +%T)] $1"
}

log_msg "backup done"
```

*order.sh: the first call comes before the definition.*

```plaintext
./order.sh: line 2: log_msg: command not found
[14:02:11] backup done
```

The first call fails and the script carries on, because nothing told bash to stop. The second call works because by then the definition has run. Two habits avoid this completely: put every function at the top of the file, and put the code that does the real work in a `main` function that is called on the very last line. Then every function is defined before anything runs, whatever order you wrote them in.

> **Note**
> 
> The body is not checked when the definition runs, only its syntax. A typo like `systemctll restart` inside a function is only discovered the first time that function is called, which may be months later in a rarely used branch. Run shellcheck on every script.

---

## 4. How Bash Finds Your Function

When you type a name, bash goes through a fixed order to decide what to run. In normal bash mode it looks like this:

![Lookup order for a command name. You run log_msg INFO started. First, aliases, shown in grey, are expanded when the line is read. Then bash checks whether the name is a function in the shell's function table, shown in yellow. If yes, the black node runs the body in the current shell. If no, bash checks for a builtin such as echo, cd, read or printf. If that also fails, it searches PATH, or reports command not found.](../images/scripting-function-declaration/1796026396134-641768878.png)

*Functions are checked before builtins and before anything on PATH.*

Because functions come before builtins and PATH, a function can shadow a real command. That is occasionally useful and often a bug. A classic trap:

```bash
ls() {
  ls -la "$@"
}
```

*Broken: the ls inside the body calls the function again, forever, until bash crashes.*

```bash
ls() {
  command ls -la "$@"
}
```

*Fixed: `command` skips functions and runs the real ls.*

Avoid naming functions after common commands and builtins such as `test`, `ls`, `cd` or `kill`. Pick names that describe your task instead.

---

## 5. Inspecting, Removing and Sharing Functions

Once a function is defined, the shell can show it back to you. This is handy when a teammate's `.bashrc` or a sourced library defines something you did not expect.

```bash
log_msg() { echo "[x] $1"; }
type log_msg
declare -F
unset -f log_msg
type log_msg
```

```plaintext
log_msg is a function
log_msg () 
{ 
    echo "[x] $1"
}
declare -f log_msg
bash: type: log_msg: not found
```

- **type name:** says whether a name is an alias, function, builtin or file, and prints the body of a function.
- **declare -F:** lists the names of all defined functions; `declare -f name` prints one body.
- **unset -f name:** removes a function from the current shell.

#### A shared library with source

Several scripts often need the same helpers. Put them in one file and load it with `source` (or its POSIX spelling, a single dot). Sourcing runs the file in the current shell, so its definitions stay available.

```bash
#!/usr/bin/env bash
log_msg() {
  printf '%s [%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" "$2"
}
```

*lib.sh: only definitions, no work, so sourcing it has no side effects.*

```bash
#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
log_msg INFO "nightly cleanup started"
```

*cleanup.sh: loads lib.sh from the same folder, then uses log_msg.*

```plaintext
2026-11-30T20:30:01Z [INFO] nightly cleanup started
```

If you ran `bash lib.sh` instead of sourcing it, the functions would be defined in a child process that exits straight away, and cleanup.sh would see nothing.

---

## 6. Rehan's Release Script, Rebuilt

Rehan replaced the 14 pasted blocks with four small functions and a `main`. You will learn `$1`, `local` and `return` properly in the next few topics; for now, read them as "the first word passed in", "a variable only this function sees" and "report success or failure".

```bash
#!/usr/bin/env bash
set -euo pipefail

log_msg() {
  printf '%s [%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" "$2"
}

die() {
  log_msg ERROR "$1" >&2
  exit 1
}

wait_for_health() {
  local url=$1
  local attempt
  for attempt in $(seq 1 20); do
    if curl -fs --max-time 3 "$url" > /dev/null; then
      log_msg INFO "healthy after attempt $attempt: $url"
      return 0
    fi
    sleep 5
  done
  return 1
}

deploy_service() {
  local name=$1
  local port=$2
  log_msg INFO "restarting $name"
  sudo systemctl restart "$name"
  wait_for_health "http://localhost:$port/health" || die "$name did not become healthy"
}

main() {
  deploy_service billing-api 8081
  deploy_service reports-api 8082
  log_msg INFO "release finished"
}

main "$@"
```

*release.sh, checked with shellcheck. The health path now appears exactly once.*

![Structure of the rebuilt script from top to bottom. The header with the shebang and set -euo pipefail, then the yellow definitions node for log_msg, die and deploy_service, then stored, not run, because bash only remembers them. Then main is defined with the release steps in order, then the black last line node, main with all arguments, runs it all.](../images/scripting-function-declaration/1796026395472-164984088.png)

*Everything above the last line only defines. The single call at the bottom is what actually runs.*

On the app server the output of a normal release looks like this; your times will differ:

```plaintext
2026-11-30T04:12:07Z [INFO] restarting billing-api
2026-11-30T04:12:19Z [INFO] healthy after attempt 3: http://localhost:8081/health
2026-11-30T04:12:19Z [INFO] restarting reports-api
2026-11-30T04:12:26Z [INFO] healthy after attempt 2: http://localhost:8082/health
2026-11-30T04:12:26Z [INFO] release finished
```

> 💡 **What changed**
> 
> The script went from 640 lines to about 180. Adding a new service is now one line in `main`. When the health path changed again later that year, Rehan edited one string in `deploy_service`, and all 14 services picked it up in the next release with no misses.

---

## 7. Function, Alias or Separate Script?

|  | Function | Alias | Separate script |
|---|---|---|---|
| What it is | Named block of commands in the shell | Text replacement for a command name | Its own file run by a new process |
| Takes arguments in the middle | Yes, as $1, $2 and so on | No, words only go at the end | Yes |
| Runs in | Current shell | Current shell | A child process |
| Can change caller's variables or directory | Yes | Yes | No |
| Works inside scripts | Yes | Not by default; bash disables alias expansion in scripts | Yes |
| Best for | Reusable logic in a script or .bashrc | Short typing shortcuts at your prompt | Tools shared across teams and languages |

---

## 8. Common Myths

**✅ Pros**

- Reality: function names go through the same lookup as any command and are found before PATH.
- Reality: the POSIX name() form works everywhere, including sh and Alpine containers.
- Reality: a function runs in the current shell, so no new process is started.
- Reality: even 20 line scripts read better with a main function and helpers.

**❌ Cons**

- Myth: functions are a special feature that only bash has.
- Myth: you must write the function keyword to declare a function.
- Myth: calling a function starts a new bash process like a script does.
- Myth: functions are only worth it in very long scripts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling a function above its definition | command not found, and the script carries on | Define functions at the top and call main on the last line |
| No semicolon in a one line function | Syntax error or the shell waits for more input | Write greet() { echo hi; } |
| Naming a function ls or test | Real commands are shadowed, or the function calls itself forever | Use descriptive names; use command when wrapping a real tool |
| Running a library with bash instead of source | Functions vanish when the child process exits | Use source lib.sh or . lib.sh |
| Copy pasting the same block for each service | Fixes reach some copies and miss others | Write one function and call it with different arguments |
| Using function name() in a /bin/sh script | Fails on dash and BusyBox sh | Use the POSIX name() form |

---

## 10. Interview Questions on This Topic

Function questions usually come early in a scripting round, often followed by a request to refactor a messy script.

| Question | What a strong answer includes |
|---|---|
| How do you declare a function in bash? | name() { ...; } as POSIX, function name { ...; } in bash and ksh, and why POSIX is the safer default |
| Why do I get command not found for my function? | Called before the definition ran; bash executes top to bottom |
| Function versus script? | Function runs in the current shell and can change its state; a script runs in a child process |
| How do you share functions between scripts? | Put them in a library file and source it |
| How would you structure a 500 line deploy script? | Helpers at the top, main at the bottom, main "$@" as the last line, shellcheck in CI |

#### A weak answer and a strong one

> You write the function keyword and then the code in curly braces.

> I use the POSIX form, name() followed by braces, because it also works in sh and Alpine images; bash additionally accepts the function keyword. The definition just stores the function, so it must run before the first call, which is why I keep helpers at the top and call main "$@" on the last line. Functions run in the current shell, so they are cheap and can share state, and I put common helpers like logging in a lib.sh that each script sources. That is how I cut a 640 line release script with 14 copies of the same health check down to one function.

The strong answer gives both syntaxes with a reason to prefer one, explains the ordering rule, and ends with a real result. Expect a follow up on arguments and return values, which are the next topics.

---

## 11. Try This Today

About 20 minutes on any Linux machine, WSL or a free tier cloud instance.

1. Create `lib.sh` with a `log_msg` function like the one in section 5.
2. Create `report.sh` that sources lib.sh, defines a `disk_report` function running `df -h /` and a `memory_report` function running `free -h`, and a `main` that logs a start line, calls both and logs a finish line.
3. End the file with `main "$@"`, then run `bash report.sh`.
4. Move the call to `disk_report` above its definition, outside main, and run it again to see command not found.
5. Open an interactive shell, run `source lib.sh`, then try `type log_msg`, `declare -F` and `unset -f log_msg`.
6. Run `shellcheck -x report.sh`; the `-x` flag lets shellcheck follow the sourced file.

---

## 12. Key Takeaways

- A shell function is a named block of commands that runs in the current shell when you call its name.
- Prefer the POSIX form `name() { ...; }`; `function name { ...; }` is bash, zsh and ksh only.
- A definition only stores the function, so it must run before the first call; keep helpers at the top and call `main "$@"` last.
- Functions are found before builtins and PATH, so avoid names like ls or test, and use `command` when wrapping real tools.
- Share helpers through a library file loaded with `source`, and inspect them with `type` and `declare -F`.
- Next up is **Function Parameters**, which explains how `$1`, `$2`, `$@` and `$#` pass values into a function.
