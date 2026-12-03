# Shell Variables

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-shell-variables

Nakul was eight months into a DevOps role at a logistics startup in Pune. The shipment tracking API ran on six Ubuntu servers, and every night at 2:30 AM a small cron script cleaned old files out of the log folder. Nakul had rewritten that script on a Tuesday to make it tidier. The first line set `LOGDIR=/var/log/shipment`. The second line ran `find $LOG_DIR -type f -mtime +7 -delete`. Spot the difference? Nakul did not.

Bash did not complain. `$LOG_DIR` had never been set, so it quietly expanded to nothing, and `find` with no folder searches the current directory. Cron starts jobs in the user's home directory, which was `/home/deploy`. On each server the script removed about 2,300 files older than a week, including the application config and TLS certificates. Nobody noticed until the 9 AM deploy restarted the service and it refused to start. Tracking was down for 35 minutes while 18,000 parcels moved through the hubs without updates.

The fix took four characters, but understanding why took Nakul a full afternoon. This lesson covers everything Nakul learned that afternoon about shell variables.

![Map of this topic. A black header node labelled Shell Variables points to a dashed box with six parts. Top row: create and read, NAME equals value then dollar NAME, in yellow. Quoting rules, double, single and none. Special variables, dollar question mark, dollar dollar, dollar 1 and dollar hash. Bottom row: safe defaults, VAR colon dash x and VAR colon question mark, in yellow. Nakul's cleanup job, one typo and 2,300 files. Interview questions, what they really ask, in grey.](../images/linux-shell-variables/1796021392625-828975495.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shell Variable Is

> 💡 **In one line**
> 
> A shell variable is a named piece of text that lives inside the running shell, which you set with `NAME=value` and read with `$NAME`, and which bash swaps for its value before running each command.

Every bash session and every script has its own small table of names and values. Some come built in, like `HOME` and `PWD`. Others you create. When bash reads a line, it looks for a dollar sign, replaces the name with the stored text, and only then runs the command.

Two facts surprise people coming from Python or Java. First, bash variables have no types. Everything is a string, and numbers are just strings that look like numbers. Second, a variable that was never set is not an error by default. It simply expands to an empty string, which is exactly what bit Nakul.

---

## 2. Creating, Reading and Removing Variables

Assignment has one strict rule: no spaces around the equals sign. Names can use letters, digits and underscores, cannot start with a digit, and are case sensitive, so `port` and `PORT` are two different variables. These outputs come from a script on an Ubuntu 24.04 server, but any bash will print the same.

```bash
APP_NAME=shipment-api
PORT=8080
echo $APP_NAME
echo "Service ${APP_NAME} listens on port ${PORT}"
echo "Backup file: ${APP_NAME}_backup.tar.gz"
echo "Backup file: $APP_NAME_backup.tar.gz"
```

*`${NAME}` with braces marks exactly where the name ends.*

```plaintext
shipment-api
Service shipment-api listens on port 8080
Backup file: shipment-api_backup.tar.gz
Backup file: .tar.gz
```

The last line lost the app name. Bash read `$APP_NAME_backup` as one variable name, found nothing, and printed an empty string. Use braces whenever a variable sits right next to letters, digits or underscores.

#### Spaces, read only values and unset

```bash
APP_NAME = shipment-api
readonly REGION=ap-south-1
REGION=us-east-1
unset PORT
echo "Port is now: ${PORT}"
```

*Saved as `demo.sh` and run with `bash demo.sh`.*

```plaintext
demo.sh: line 1: APP_NAME: command not found
demo.sh: line 3: REGION: readonly variable
Port is now: 
```

- **APP_NAME = value:** with spaces, bash treats `APP_NAME` as a command and `=` as its first argument.
- **readonly:** locks a variable so later code cannot change it. Good for paths and regions a script must never alter.
- **unset:** removes the variable completely. Reading it afterwards gives an empty string.

---

## 3. Quoting: Double, Single and None

Quoting decides what bash does with the value after it is expanded. This is where most real bugs live.

```bash
FILE="sales report.csv"
touch "$FILE"
ls -l $FILE
ls -l "$FILE"
PRICE=499
echo 'Cost is $PRICE'
echo "Cost is $PRICE"
```

```plaintext
ls: cannot access 'sales': No such file or directory
ls: cannot access 'report.csv': No such file or directory
-rw-rw-r-- 1 deploy deploy 0 Nov 30 10:12 'sales report.csv'
Cost is $PRICE
Cost is 499
```

| Form | Variables expanded? | Split on spaces and globbed? | Use it for |
|---|---|---|---|
| $VAR (no quotes) | Yes | Yes, and that is the danger | Almost never; only when you want splitting on purpose |
| "$VAR" (double quotes) | Yes | No, stays one word | The default for every variable you read |
| '$VAR' (single quotes) | No, printed literally | No | Fixed text, awk programs, JSON snippets |
| "${VAR}" (braces inside quotes) | Yes | No | When text follows the name, like "${HOST}_db" |

Unquoted, Nakul's empty `$LOG_DIR` vanished completely, so `find` got no folder at all. Quoted as `"$LOG_DIR"`, it would have passed an empty string, and `find` would have failed with `find: '': No such file or directory` instead of deleting anything.

![How bash processes one command line, in two rows. Top row: bash reads your line, for example rm f DIR slash star dot tmp. Then expansion replaces dollar VAR and dollar command, in yellow. Then word splitting, unquoted only, in yellow. Bottom row: globbing, where star matches files. Then quote removal, where quotes are stripped. Finally the command runs with the final words, in black.](../images/linux-shell-variables/1796021393290-863932326.png)

*Quotes stop the splitting and globbing steps from touching your variable's value.*

---

## 4. Special and Built In Variables

Bash fills some variables for you. The ones below show up in almost every deployment script. Save this as `deploy.sh`:

```bash
#!/bin/bash
echo "Script name: $0"
echo "First argument: $1"
echo "Argument count: $#"
echo "All arguments: $*"
echo "Process ID: $$"
ls /no/such/dir 2>/dev/null
echo "Last exit status: $?"
```

```bash
chmod +x deploy.sh
./deploy.sh shipment-api v2.4.1
```

```plaintext
Script name: ./deploy.sh
First argument: shipment-api
Argument count: 2
All arguments: shipment-api v2.4.1
Process ID: 48213
Last exit status: 2
```

The process ID will differ on your machine. The exit status is 2 because GNU `ls` returns 2 when it cannot access a path you named.

| Variable | Holds | Typical use |
|---|---|---|
| $0 | Name the script was called with | Usage messages |
| $1, $2 ... ${10} | Positional arguments | Service name, version, environment |
| $# and "$@" | Argument count and all arguments as separate words | Checking input, passing arguments on |
| $? | Exit status of the last command, 0 means success | Deciding what to do after a step |
| $$ | PID of the current shell | Unique temp file names, lock files |
| $HOME, $USER, $PWD | Home folder, user name, current folder | Building paths |
| $RANDOM, $SECONDS | Random number 0 to 32767, seconds since the shell started | Jitter in retries, timing a script |

---

## 5. Defaults and Safety With Parameter Expansion

Inside `${ }` bash can do more than read a value. These forms let a script pick sensible defaults, refuse to run with missing input, and trim strings without calling `sed`.

```bash
echo "${ENV_NAME:-staging}"
echo "${#APP_NAME}"
FILE=app-2026-11-30.log
echo "${FILE%.log}"
echo "${FILE#app-}"
echo "${FILE/2026/2027}"
LOG_DIR=""
find "${LOG_DIR:?LOG_DIR is empty}" -mtime +7
```

*Run in the same `demo.sh`, where `APP_NAME` is shipment-api and `ENV_NAME` is not set.*

```plaintext
staging
12
app-2026-11-30
2026-11-30.log
app-2027-11-30.log
demo.sh: line 8: LOG_DIR: LOG_DIR is empty
```

| Form | What it does | Example result |
|---|---|---|
| ${VAR:-word} | Use word if VAR is unset or empty; VAR is not changed | staging |
| ${VAR:=word} | Same, but also assigns word to VAR | VAR now holds word |
| ${VAR:?message} | If unset or empty, print message and exit a script | Stops before damage |
| ${#VAR} | Length of the value | 12 |
| ${VAR%pattern} | Remove shortest match from the end | app-2026-11-30 |
| ${VAR#pattern} | Remove shortest match from the start | 2026-11-30.log |
| ${VAR/old/new} | Replace the first match | app-2027-11-30.log |

![Decision flow for the colon question mark form. The script reaches find with LOG_DIR colon question mark. A yellow decision asks whether LOG_DIR is set and not empty. If yes, the value is used and find runs on /var/log/shipment, leading to a black outcome: only old logs deleted. If no, an error goes to stderr and the script exits with status 1, leading to a black outcome: nothing deleted, and the cron mail shows the error.](../images/linux-shell-variables/1796021394028-312270674.png)

*One guard turns a silent disaster into a loud, harmless failure.*

---

## 6. Command Substitution and Arithmetic

A variable can hold the output of a command. Write `$(command)` and bash runs it and puts its output in place, minus the trailing newline. The older backtick form does the same but is harder to read and nest.

```bash
TODAY=$(date +%F)
HOST=$(hostname -s)
BACKUP="/backups/${HOST}-${TODAY}.tar.gz"
echo "$BACKUP"
COUNT=$(find /var/log/shipment -name '*.log' | wc -l)
echo "Found $COUNT log files"
DISK=$(df --output=pcent / | tail -1 | tr -d ' %')
if (( DISK > 80 )); then echo "Disk at ${DISK}%"; fi
```

*On one of Nakul's servers the output looks like this; your names and numbers will differ.*

```plaintext
/backups/ship-prod-03-2026-11-30.tar.gz
Found 412 log files
Disk at 87%
```

For maths, bash uses `$(( ))`. It only does whole numbers, so `$(( 7 / 2 ))` gives 3. Inside the brackets you can drop the dollar signs: `$(( COUNT * 2 ))` works. For decimals, call a tool like `bc` or `awk`.

---

## 7. Shell Variables vs Environment Variables

A plain variable belongs only to the current shell. Programs and scripts it starts cannot see it until you `export` it, which copies it into the environment passed to every child process.

```bash
GREETING=hello
bash -c 'echo "child sees: $GREETING"'
export GREETING
bash -c 'echo "child sees: $GREETING"'
declare -p GREETING
```

```plaintext
child sees: 
child sees: hello
declare -x GREETING="hello"
```

|  | Shell variable | Environment variable | local inside a function |
|---|---|---|---|
| Created with | NAME=value | export NAME=value | local name=value |
| Visible to child processes | No | Yes | No |
| Lives until | The shell exits or unset | The shell exits or unset | The function returns |
| Listed by | set | env or printenv | declare -p inside the function |
| Typical use | Script internals | Config for apps, PATH, AWS_REGION | Helper function working values |

The next lesson goes deep on the environment. For now, remember that a variable set in a script never leaks back into the terminal that ran it, because the script runs as a child process.

---

## 8. Nakul's Cleanup Script, Done Properly

Here is the version Nakul shipped that afternoon. It passes `shellcheck` with no warnings.

```bash
#!/bin/bash
set -euo pipefail

readonly LOG_DIR="/var/log/shipment"
readonly KEEP_DAYS="${KEEP_DAYS:-7}"

deleted=$(find "${LOG_DIR:?}" -type f -name '*.log' -mtime +"$KEEP_DAYS" -print -delete | wc -l)
echo "$(date '+%F %T') removed ${deleted} files from ${LOG_DIR}"
```

*`cleanup.sh`: strict mode, a read only path, a default that cron can override, and a guard on the folder.*

```plaintext
2026-11-30 02:30:01 removed 214 files from /var/log/shipment
```

1. **set -u** makes any unset variable a fatal error. The original typo would now stop the script with `LOG_DIR: unbound variable` before `find` ever ran.
2. **readonly LOG_DIR** means no later line can change the target by accident.
3. **${KEEP_DAYS:-7}** keeps a safe default while letting a cron entry pass `KEEP_DAYS=14`.
4. **"${LOG_DIR:?}"** is quoted and guarded, so an empty value can never turn into the current directory.
5. **-name '*.log'** limits deletion to log files, even if the folder were wrong.
6. **shellcheck cleanup.sh** runs in CI before the script reaches any server. On the original script it reports SC2034 (LOGDIR appears unused) and SC2153 (possible misspelling: LOG_DIR may not be assigned), which is the exact bug.

> 💡 **What changed**
> 
> The servers, cron and find stayed the same. Nakul now treats every variable as possibly empty and every unquoted expansion as a bug until proven otherwise. That habit alone prevents most shell scripting disasters.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: an unset variable is silently empty unless you use set -u or ${VAR:?}.
- Reality: everything is a string; $(( )) treats strings as integers only when you ask.
- Reality: double quotes are the safe default, and you remove them only with a reason.
- Reality: a script's variables die with the script and never change your terminal.

**❌ Cons**

- Myth: bash stops with an error when you read a variable that does not exist.
- Myth: PORT=8080 creates a number type like in other languages.
- Myth: quotes are optional when you are sure the value has no spaces.
- Myth: running a script that sets variables will set them in my shell too.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Spaces around = | Bash runs the name as a command | Write NAME=value with no spaces |
| Unquoted $VAR | Empty values vanish, spaces split, * globs | Quote every expansion: "$VAR" |
| $NAME_suffix | Bash reads one longer name and prints nothing | Use ${NAME}_suffix |
| No guard on paths in rm or find | An empty variable points at the wrong folder | Use set -u and "${DIR:?}" |
| Uppercase names for script internals | You can overwrite PATH, HOME or USER by accident | Use lowercase for internal variables |

---

## 10. Interview Questions on This Topic

Shell variables come up in DevOps interviews as small live coding tasks or as "what does this line do" questions.

| Question | What a strong answer includes |
|---|---|
| Why must you quote variables? | Word splitting and globbing on unquoted values, empty values disappearing |
| What is the difference between $* and "$@"? | "$@" keeps each argument as its own word, $* joins them |
| How do you give a variable a default? | ${VAR:-default}, and ${VAR:=default} to also assign |
| How do you fail fast on a missing variable? | set -u, or ${VAR:?message} for one variable |
| Shell variable vs environment variable? | export copies it to child processes; plain ones stay in the shell |

#### A weak answer and a strong one

> You set a variable with equals and use dollar to read it. Quotes are good practice.

> You assign with NAME=value, no spaces, and read it with "$NAME" in double quotes, because unquoted values get split on spaces and globbed. Unset variables are silently empty, so in scripts I use set -u and ${DIR:?} before any rm or find. I once saw a cleanup job delete a home directory because of a misspelt variable name, and those two guards would have stopped it.

The strong answer explains why quoting matters, names the exact guards and ties them to a real failure. That is what an interviewer remembers.

---

## 11. Try This Today

This takes about 15 minutes on WSL, a Multipass VM, a free tier cloud instance or the free AWS CloudShell.

- **Make a test folder:** `mkdir -p ~/varlab/logs && cd ~/varlab`, then create files with `touch logs/a.log 'logs/b c.log'`.
- **See splitting:** set `F='logs/b c.log'` and compare `ls $F` with `ls "$F"`.
- **Reproduce Nakul's bug safely:** write a script that sets `LOGDIR=logs` and runs `echo find $LOG_DIR -type f`. Notice the folder is missing.
- **Add the guards:** add `set -u`, run it again, and read the error. Then fix the name and use `"${LOG_DIR:?}"`.
- **Lint it:** install shellcheck with `sudo apt install shellcheck` and run it on your script.

---

## 12. Key Takeaways

- Assign with NAME=value and no spaces; read with "$NAME" or "${NAME}".
- Bash variables are untyped strings, and an unset variable is silently empty by default.
- Double quote every expansion to stop word splitting and globbing.
- $?, $#, "$@", $0 and $$ are the special variables every script uses.
- ${VAR:-default} gives defaults, ${VAR:?} and set -u stop a script before an empty value does damage.
- Next up is **Environment Variables**, which shows how export, env, PATH and config files pass settings to the programs you run.
