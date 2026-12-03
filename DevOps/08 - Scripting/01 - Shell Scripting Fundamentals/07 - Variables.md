# Variables

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-variables

Shaurya was a junior DevOps engineer at a logistics startup in Pune. The company ran its delivery tracking API on 3 Ubuntu servers, and every evening release went out through a 60 line Bash script that a senior engineer had written two years earlier. One Thursday the team lead asked Shaurya to move releases from `/srv/releases` to `/srv/tracker/releases`. The old path was typed out by hand 11 times in the script.

Shaurya did the sensible thing and put the path in a variable called `RELEASE_DIR` at the top. But in the cleanup line near the bottom, the name went in as `$RELASE_DIR`, one letter missing. Bash does not complain about a variable that does not exist. It quietly replaces it with nothing, so `rm -rf $RELASE_DIR/*` became `rm -rf /*`. The script ran as the `deploy` user, which could not delete system files but did own `/srv/tracker`. The live app vanished from all 3 servers, the API was down for 47 minutes and about 2,300 delivery updates piled up in the queue.

Nobody lost their job, but Shaurya spent the weekend learning how shell variables really behave. This lesson walks through the same ground: how variables are created and read, how Bash expands them, and the small habits that would have stopped that typo at the very first line.

![Map of this topic. A black header node labelled Variables points to a dashed box with six parts in two rows. Top row: Create and read, NAME=value then $NAME, in yellow. Quoting and braces, why quoted $VAR matters, in white. How expansion works, splitting and globbing, in white. Bottom row: Defaults and guards, the :- and :? forms and set -u, in yellow. Scope and special variables, local, readonly, $1 and $?, in white. Interview questions, what they really ask, in grey.](../images/scripting-variables/1796025511486-763718577.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shell Variable Is

> 💡 **In one line**
> 
> A shell variable is a name that holds a piece of text, which you set with `NAME=value` and read back with `$NAME`, so a script can store a path, a version or a count once and reuse it everywhere.

In Bash, every variable is a string unless you ask for something else. `replicas=3` stores the text *3*, and Bash only treats it as a number when you use it inside arithmetic like `$(( replicas + 1 ))`. There are no types to declare and no keyword like `let` or `var` in front of a normal assignment.

Variables are what turn a list of commands into a reusable script. Instead of typing `/srv/tracker/releases` eleven times, you type it once. When the path changes again next year, you change one line. That is the whole point, and it is also why one wrong character in a variable name can do so much damage.

---

## 2. Creating and Reading Variables

The rules are short, but each one trips people up at least once.

- **No spaces around =:** `env_name=staging` works. `env_name = staging` makes Bash look for a command called `env_name`.
- **Valid names:** letters, digits and underscores, and the name cannot start with a digit. `app_v2` is fine, `2app` is not.
- **Case sensitive:** `version` and `VERSION` are two different variables.
- **Reading needs $:** `$env_name` or `${env_name}` gives the value. Writing never uses the dollar sign.

```bash
#!/bin/bash
env_name="staging"
replicas=3
echo "Deploying to $env_name with $replicas replicas"
echo "Log file: ${env_name}_deploy.log"
echo "Log file: $env_name_deploy.log"
```

*The last line is a deliberate bug. Bash reads the longest valid name it can, so it looks for a variable called `env_name_deploy`.*

Running this as `bash vars.sh` on any Linux machine prints the following.

```plaintext
Deploying to staging with 3 replicas
Log file: staging_deploy.log
Log file: .log
```

The braces in `${env_name}_deploy.log` tell Bash exactly where the name ends. Without them, `env_name_deploy` does not exist, expands to an empty string and you get a file called `.log`. No error, no warning. This silent empty string is the same behaviour that hurt Shaurya.

#### What a space before = does

```bash
env_name = staging
```

```plaintext
env_name: command not found
```

On Ubuntu with Bash 5 the message is exactly this when typed at a prompt. Inside a script it is prefixed with the script name and line number, for example `./deploy.sh: line 3: env_name: command not found`.

---

## 3. Quoting: Why "$VAR" Matters

When a variable is **not** inside double quotes, Bash does two extra things to its value after expanding it. It splits the value into separate words wherever it finds spaces, tabs or newlines, and then it treats any `*`, `?` or `[` as a file pattern. Double quotes switch both of those off.

```bash
FILE="Daily Report.csv"
touch "$FILE"
ls -l $FILE
ls -l "$FILE"
```

*One file name with a space, listed once without quotes and once with them.*

On an Ubuntu 24.04 server the output looks like this; the date and owner will differ.

```plaintext
ls: cannot access 'Daily': No such file or directory
ls: cannot access 'Report.csv': No such file or directory
-rw-rw-r-- 1 ubuntu ubuntu 0 Nov 30 10:12 'Daily Report.csv'
```

Without quotes, `ls` received two arguments, *Daily* and *Report.csv*, and neither exists. With quotes it received one. Single quotes are different again: `'$FILE'` prints the literal text *$FILE* because nothing inside single quotes is expanded.

| You write | Bash passes | Use it when |
|---|---|---|
| $FILE | Daily and Report.csv as two words | Almost never in scripts |
| "$FILE" | Daily Report.csv as one word | Default for every variable |
| "${FILE}" | Same, with a clear name boundary | Text follows the name, like ${FILE}.bak |
| '$FILE' | The literal text $FILE | You want no expansion at all |

> **Note**
> 
> A simple rule covers 95% of cases: put double quotes around every variable you read, unless you can say exactly why you want splitting.

---

## 4. How Bash Expands a Variable

Knowing the order Bash works in explains almost every strange variable bug. Before a command runs, Bash rewrites the line in stages. The ones that matter for variables are shown below.

![Expansion steps in order, top row left to right then second row. The line you wrote, rm -rf $DIR/*. Parameter expansion, where $DIR becomes its value, highlighted in yellow. Word splitting, where unquoted values are split on spaces. Then on the second row, globbing, where an unquoted star matches files. Finally the command runs with the final arguments, shown in black.](../images/scripting-variables/1796025512209-764763350.png)

*Quotes stop the word splitting and globbing steps from touching a variable's value.*

1. **Parameter expansion:** `$DIR` is replaced by its value. If `DIR` was never set, the value is an empty string.
2. **Command substitution and arithmetic:** `$(...)` and `$(( ... ))` are replaced by their results, in the same pass from left to right.
3. **Word splitting:** unquoted results are split into separate arguments using the characters in `IFS`, which is space, tab and newline by default.
4. **Globbing:** unquoted words containing `*`, `?` or `[...]` are replaced by matching file names.
5. **Quote removal:** the quote characters themselves are dropped and the command runs.

Now replay Shaurya's line. `$RELASE_DIR` expanded to nothing, leaving `/*`. Globbing then turned `/*` into `/bin /boot /etc ... /srv /usr /var`, and `rm -rf` walked through every one of them, deleting whatever the `deploy` user owned.

#### Storing command output and numbers

Variables often hold the result of a command or a calculation. `$(command)` runs the command and captures its output, with trailing newlines removed. `$(( expression ))` does integer arithmetic.

```bash
#!/bin/bash
today=$(date +%F)
host=$(hostname -s)
free_gb=$(df -BG --output=avail / | tail -1 | tr -dc '0-9')
total=$(( 3 * 4 ))
echo "Report for ${host} on ${today}"
echo "Free space on /: ${free_gb} GB"
echo "Total pods: ${total}"
```

*`df -BG --output=avail` is the GNU form found on Ubuntu, RHEL and Amazon Linux.*

```plaintext
Report for ip-10-0-3-21 on 2026-11-30
Free space on /: 14 GB
Total pods: 12
```

This output is from an AWS Ubuntu instance, where the short host name is built from the private IP. You will also see the old backtick form ``date`` in legacy scripts. It does the same job, but `$(...)` nests cleanly and is easier to read, so prefer it.

---

## 5. Defaults, Required Values and set -u

Bash has a small family of expansions that decide what happens when a variable is missing or empty. These are the tools that turn a silent empty string into either a safe default or a loud stop.

```bash
#!/bin/bash
unset REGION
echo "Region: ${REGION:-ap-south-1}"
REGION=""
echo "Region: ${REGION-not-used}"
echo "Region: ${REGION:-ap-south-1}"
: "${LOG_LEVEL:=info}"
echo "Log level: $LOG_LEVEL"
echo "Version: ${VERSION:?VERSION must be set}"
echo "never printed"
```

*Saved as `defaults.sh` and run with `bash defaults.sh`.*

```plaintext
Region: ap-south-1
Region: 
Region: ap-south-1
Log level: info
defaults.sh: line 9: VERSION: VERSION must be set
```

Read the output line by line. `:-` gives a default when the variable is unset *or* empty. Without the colon, `-` only reacts to unset, so the empty `REGION` printed as blank. `:=` also saves the default into the variable. `:?` prints the message to stderr and stops the script with a non zero exit status, which is why the last echo never ran.

![Decision flow for the :? guard. The script reaches rm -rf with ${DIR:?} followed by /*. A yellow decision asks whether DIR is set and not empty. If yes, the value is used and rm runs on the real path. If no, shown in black, the script stops right there with an error on stderr and rm never runs.](../images/scripting-variables/1796025512998-977189657.png)

*One extra :? inside the braces would have turned Shaurya's outage into a one line error message.*

#### set -u for the whole script

`:?` protects one place. `set -u` protects every place: any read of a variable that was never set becomes a fatal error. Most production scripts start with `set -euo pipefail`, where `-e` stops on a failed command and `-o pipefail` makes a pipeline fail if any part of it fails.

```plaintext
./deploy.sh: line 52: RELASE_DIR: unbound variable
```

That is the message Shaurya's script would have printed with `set -u` at the top, on line 52, before anything was deleted.

---

## 6. Scope, readonly and Special Variables

A plain assignment creates a **shell variable** that lives in the current shell only. Child processes such as `python3` or `terraform` do not see it unless you `export` it, which is the subject of the Environment Variables topic later in this course. Inside a function, `local` keeps a variable from leaking into the rest of the script.

```bash
#!/bin/bash
readonly APP_NAME="tracker"
count=0
bump() {
  local step=5
  count=$(( count + step ))
}
bump
echo "count=$count step=${step:-unset}"
APP_NAME="other"
```

*`step` exists only inside `bump`. Changing a `readonly` variable fails.*

```plaintext
count=5 step=unset
./scope.sh: line 10: APP_NAME: readonly variable
```

Bash also fills in a set of **special variables** for you. You will use these in almost every real script.

| Variable | Holds | Typical use |
|---|---|---|
| $0 | Name of the script as it was called | Usage messages |
| $1, $2 ... ${10} | Positional arguments | deploy.sh v2.4.1 prod |
| $# | Number of arguments | Check that enough were passed |
| "$@" | All arguments, each kept as one word | Pass arguments on to another command |
| $? | Exit status of the last command, 0 means success | Decide what to do after a command |
| $$ | Process ID of the current shell | Unique temp file names |
| $! | PID of the last background job | Wait for or kill a background task |

A naming habit saves a lot of trouble: use lowercase for your own script variables and keep uppercase for environment variables and constants. That way you never overwrite `PATH`, `HOME` or `USER` by accident, which breaks every command that follows.

---

## 7. Shaurya's Script, Fixed Properly

Here is the release script after Shaurya rewrote it with everything from this lesson. It passes `shellcheck` with no warnings.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly APP_NAME="tracker"
readonly RELEASE_ROOT="/srv/${APP_NAME}/releases"
readonly KEEP=5
VERSION="${1:?usage: deploy.sh VERSION}"
TIMESTAMP="$(date +%Y%m%d%H%M%S)"
TARGET="${RELEASE_ROOT}/${VERSION}_${TIMESTAMP}"

echo "Deploying ${APP_NAME} ${VERSION} to ${TARGET}"
mkdir -p "${TARGET}"
tar -xzf "/tmp/${APP_NAME}-${VERSION}.tar.gz" -C "${TARGET}"
ln -sfn "${TARGET}" "/srv/${APP_NAME}/current"

count=$(find "${RELEASE_ROOT:?}" -mindepth 1 -maxdepth 1 -type d | wc -l)
if (( count > KEEP )); then
  find "${RELEASE_ROOT:?}" -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' \
    | sort -n | head -n "$(( count - KEEP ))" | cut -d' ' -f2- \
    | xargs -r rm -rf --
fi
echo "Done. Keeping the newest ${KEEP} releases."
```

*deploy.sh: constants are readonly, the version is required, every read is quoted and the delete path is guarded twice.*

1. **One source of truth:** the path is built once from `APP_NAME`, so it can never drift between lines.
2. **Required input:** `${1:?...}` refuses to run without a version.
3. **Typos fail fast:** `set -u` turns a misspelled name into an immediate error.
4. **Guarded deletes:** `${RELEASE_ROOT:?}` can never expand to an empty string next to `rm`.
5. **Quoted everywhere:** no value is split or globbed by surprise.
6. **Checked by a tool:** `shellcheck deploy.sh` runs in CI before the script reaches a server.

For comparison, this is what `shellcheck` says about the original cleanup line. Three of these four warnings point straight at the outage.

```plaintext
In deploy.sh line 52:
rm -rf $RELASE_DIR/*
       ^-----------^ SC2115 (warning): Use "${var:?}" to ensure this never expands to /* .
       ^---------^ SC2086 (info): Double quote to prevent globbing and word splitting.
       ^---------^ SC2153 (info): Possible misspelling: RELASE_DIR may not be assigned. Did you mean RELEASE_DIR?
```

> 💡 **What changed**
> 
> Shaurya did not need a new tool or a bigger server. The fix was a handful of habits: quote every variable, use braces when text follows a name, guard anything near `rm` with `:?`, start with `set -euo pipefail` and let shellcheck read the script before a server does. The next release took 4 minutes and deleted only the old release folders.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: Bash replaces an unset variable with an empty string and keeps going unless you use set -u or :?.
- Reality: Bash variables are strings; numbers only behave like numbers inside $(( )) or with declare -i.
- Reality: quoting is about word splitting and globbing, and it matters even for values without spaces today.
- Reality: a plain variable is invisible to child processes until it is exported.

**❌ Cons**

- Myth: Bash will warn you if you mistype a variable name.
- Myth: replicas=3 creates an integer variable.
- Myth: quotes are only needed when a value has spaces.
- Myth: any variable you set is available to every program the script runs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Spaces around = | Bash runs the name as a command | Write NAME=value with no spaces |
| Unquoted $VAR | Values split on spaces and * expands to files | Always write "$VAR" |
| $name_suffix without braces | Bash reads a longer, unset name | Use ${name}_suffix |
| rm -rf $DIR/* with no guard | Empty DIR turns into rm -rf /* | Use "${DIR:?}"/* and set -u |
| Using PATH or USER as your own name | Overwrites a system variable and breaks commands | Use lowercase names for script variables |
| Expecting a set variable in a child program | The program sees nothing | export it, covered in Environment Variables |

---

## 10. Interview Questions on This Topic

Variables come up early in any scripting round, usually as a small debugging question rather than a definition.

| Question | What a strong answer includes |
|---|---|
| Why does NAME = value fail? | Spaces make Bash treat NAME as a command name |
| Difference between $VAR and "$VAR"? | Word splitting and globbing happen only when unquoted |
| When do you need ${VAR}? | When text follows the name, plus default and guard forms like ${VAR:-x} |
| ${VAR:-x} vs ${VAR:=x} vs ${VAR:?msg}? | Use default, use and assign default, or stop with an error |
| What does set -u do? | Reading an unset variable becomes a fatal error |
| What are $?, $# and "$@"? | Last exit status, argument count, all arguments kept intact |

#### A weak answer and a strong one

> A variable stores a value. You write NAME=value and use $NAME to get it back.

> You assign with NAME=value, no spaces, and read with "$NAME" in double quotes, because unquoted values go through word splitting and globbing. I use ${NAME} when text follows the name, ${1:?usage} for required arguments, and set -euo pipefail at the top, because Bash silently expands an unset variable to an empty string. I once saw rm -rf $DIR/* become rm -rf /* from a typo, and ${DIR:?} plus shellcheck catches exactly that.

The strong answer explains *why* quotes matter, names the guard forms and ties them to a real failure. Interviewers often follow up with "what does SC2086 mean?", and this candidate is ready for it.

---

## 11. Try This Today

About 20 minutes on any Linux shell: WSL on Windows, Multipass on a Mac or a free tier cloud instance.

- **Install shellcheck:** `sudo apt install -y shellcheck` on Ubuntu or Debian.
- **Break it on purpose:** write a script with `dir=/tmp/lab`, then `echo rm -rf $dri/*` with a typo. The `echo` in front keeps it harmless and shows what would have run.
- **Run shellcheck:** read each warning and fix it until the script is clean.
- **Add guards:** put `set -u` at the top and change the line to `echo rm -rf "${dir:?}"/*`, then try it with the variable unset.
- **Play with defaults:** print `${REGION:-ap-south-1}` with `REGION` unset, empty and set to `us-east-1`, and note what changes.

---

## 12. Key Takeaways

- Assign with `NAME=value`, no spaces, and read with `"$NAME"` or `"${NAME}"`.
- Bash variables are strings, and an unset variable silently becomes an empty string.
- Unquoted variables go through word splitting and globbing, so quote every read by default.
- `:-` gives a default, `:=` saves it, `:?` stops the script, and `set -u` guards every read.
- Use `local` in functions, `readonly` for constants and lowercase names for your own variables.
- Next up is **User Input**, which shows how scripts read values from people and arguments with `read`, `$1` and friends, and how to validate them before use.
