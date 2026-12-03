# User Input

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-user-input

Navya was the only platform engineer at an edtech company in Hyderabad. Every developer needed a Linux account on the shared build server, and the team had a small script for that called `add-dev.sh`. It asked three questions one after another: the username, the team and a final *Create this account? (y/n)*. For one or two joiners a month, nobody minded.

Then a Monday came with 25 interns starting together. Navya sat at the terminal for 2 hours and 10 minutes answering 75 prompts. Somewhere around joiner number 17, the team name went in as *bakend* instead of *backend*. The script created the account anyway, the `usermod` line failed with `group 'bakend' does not exist`, and the error scrolled past unnoticed. That intern could not read the deploy folder for two days and spent the time thinking they had broken something.

The problem was not the number of interns. It was a script that took input in only one way, trusted every answer and could not run without a person sitting in front of it. This lesson covers how good scripts take input: prompts, arguments, flags and files, and how they check every value before using it.

![Map of this topic. A black header node labelled User Input points to a dashed box with six parts in two rows. Top row: Prompting with read, the -r, -p, -s, -t and -n options, in yellow. Arguments and flags, $1, quoted $@ and getopts, in white. Picking the source, flags, terminal or fail, in white. Bottom row: Validating input, regex, allow lists and loops, in yellow. Files and pipes, while IFS= read -r, in white. Interview questions, what they really ask, in grey.](../images/scripting-user-input/1796025722761-958406928.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What User Input Means in a Script

> 💡 **In one line**
> 
> User input is any value a script gets from outside its own code at run time, whether typed at a prompt with `read`, passed as arguments and flags like `$1` or `-u`, or fed in through a file or pipe on standard input.

A script with every value hard coded does exactly one job. The moment it accepts input, the same script can create any user, deploy any version or clean any environment. That flexibility is also the risk: the script is now running on values you did not write and cannot fully predict.

In DevOps work you will meet three input channels again and again. **Arguments and flags** are typed on the command line, so they work equally well for a person and for Jenkins, GitHub Actions or cron. **Interactive prompts** ask a person a question while the script runs. **Standard input** lets a script read lines from a file or another command. Environment variables are a fourth channel, and they get their own topic later in this course.

---

## 2. Prompting with read

`read` is a Bash builtin. It reads one line from standard input and stores it in one or more variables. The form you should use almost every time is `read -r -p "Question: " var`.

```bash
#!/usr/bin/env bash
read -r -p "Username: " username
read -r -p "Region [ap-south-1]: " region
region="${region:-ap-south-1}"
echo "Creating $username in $region"
```

*`-p` shows the prompt on the same line. An empty answer falls back to the default shown in brackets.*

```plaintext
Username: riya_m
Region [ap-south-1]: 
Creating riya_m in ap-south-1
```

That is what you see in a terminal when you type *riya_m* and then just press Enter for the region. The `-r` flag stops `read` from treating backslashes as escape characters. Without it, a Windows style path such as `C:\new\temp` loses its backslashes, and shellcheck warns about it as SC2162.

#### Splitting one line into several variables

```bash
echo "ap-south-1 prod 3" | { read -r region env count; echo "$region|$env|$count"; }
echo "ap-south-1 prod 3 extra" | { read -r region env; echo "$region|$env"; }
```

```plaintext
ap-south-1|prod|3
ap-south-1|prod 3 extra
```

`read` splits the line on spaces and gives one word to each variable. The last variable gets everything that is left, which is why `env` held *prod 3 extra* in the second line.

#### Options worth knowing

| Option | What it does | Typical use |
|---|---|---|
| -r | Keeps backslashes as normal characters | Use it on every read |
| -p "text" | Shows a prompt, only when input is a terminal | Asking a question |
| -s | Does not echo what is typed | Passwords and tokens |
| -t 10 | Gives up after 10 seconds, returns non zero | Optional confirmations |
| -n 1 | Returns after one character, no Enter needed | Quick y or n answers |
| -a arr | Stores the words in an indexed array | A list of hosts on one line |

```bash
#!/usr/bin/env bash
read -r -s -p "DB password: " db_pass
echo
read -r -p "Type the environment name to confirm restore: " confirm
if [[ "$confirm" != "staging" ]]; then
  echo "Aborted. Nothing was restored." >&2
  exit 1
fi
if ! read -r -t 10 -n 1 -p "Start now? [y/N] " go; then
  echo
  echo "No answer in 10 seconds, stopping." >&2
  exit 1
fi
echo
[[ "$go" == [yY] ]] || exit 0
echo "Restoring with a ${#db_pass} character password"
```

*A restore helper: a hidden password, a typed confirmation and a timed yes or no.*

The `echo` after `read -s` matters, because the Enter key is not echoed either and the next prompt would otherwise start on the same line. Asking people to type the environment name, instead of *y*, is a habit worth copying for anything destructive. It forces them to read which environment they are about to touch.

---

## 3. Arguments and Flags

Prompts need a person. Arguments do not, and that makes them the main way automation passes values to a script. Bash puts them into the positional parameters `$1`, `$2` and so on, with `$#` holding the count and `"$@"` holding all of them.

```bash
#!/usr/bin/env bash
echo "script: $0"
echo "first: $1, second: $2"
echo "count: $#"
for arg in "$@"; do
  echo "arg: $arg"
done
```

*pos.sh, run as `bash pos.sh riya_m "data team" --dry-run`*

```plaintext
script: pos.sh
first: riya_m, second: data team
count: 3
arg: riya_m
arg: data team
arg: --dry-run
```

The quoted *data team* arrived as one argument because the caller quoted it, and `"$@"` kept it whole. Writing `$@` or `$*` without quotes would split it into two.

#### Named flags with getopts

Positional arguments get confusing past two or three. `getopts`, another builtin, parses short flags like `-u riya_m -t data` in any order.

```bash
#!/usr/bin/env bash
usage() {
  echo "Usage: $0 -u USERNAME -t TEAM [-k KEYFILE]" >&2
  exit 2
}

username="" team="" keyfile=""
while getopts ":u:t:k:h" opt; do
  case "$opt" in
    u) username="$OPTARG" ;;
    t) team="$OPTARG" ;;
    k) keyfile="$OPTARG" ;;
    h) usage ;;
    :) echo "Option -$OPTARG needs a value" >&2; usage ;;
    *) echo "Unknown option -$OPTARG" >&2; usage ;;
  esac
done
shift $(( OPTIND - 1 ))
[[ -n "$username" && -n "$team" ]] || usage
echo "user=$username team=$team key=${keyfile:-none} extra=$#"
```

*In `":u:t:k:h"` a colon after a letter means that flag takes a value. The leading colon lets the script print its own error messages.*

```plaintext
$ bash args.sh -u riya_m -t data
user=riya_m team=data key=none extra=0
$ bash args.sh -u riya_m -t
Option -t needs a value
Usage: args.sh -u USERNAME -t TEAM [-k KEYFILE]
$ bash args.sh -x
Unknown option -x
Usage: args.sh -u USERNAME -t TEAM [-k KEYFILE]
```

`getopts` handles only single letter flags. Long options such as `--user` need a manual `while` and `case` loop with `shift`, or the external `getopt` command from util-linux, which exists on Linux but behaves differently on macOS.

---

## 4. Picking Where Input Comes From

A script that will run both by hand and in a pipeline should decide its input source in a fixed order. Flags first, a prompt only when a person is actually there, and a clear failure otherwise.

![Decision flow for getting a value. The script starts and needs a username. A yellow decision asks whether it was passed as a flag or argument. If yes, use it and then validate it. If no, a second yellow decision asks whether standard input is a terminal, tested with -t 0. If yes, prompt with read and then validate. If no, shown in black, stop with a usage message so the script never hangs in CI or cron.](../images/scripting-user-input/1796025723523-91334920.png)

*Flags first, prompts only for humans, and a loud stop when neither is possible.*

The test `[[ -t 0 ]]` is true when file descriptor 0, standard input, is connected to a terminal. In a Jenkins job, a GitHub Actions step, a cron job or `ssh host 'script.sh'` without `-t`, it is false.

```bash
echo y | bash -c 'if [[ -t 0 ]]; then echo terminal; else echo "no terminal"; fi'
```

```plaintext
no terminal
```

Without this check, two bad things can happen. If stdin is empty, `read` hits end of input at once, returns a non zero status and leaves the variable empty, so the script carries on with blank values. If stdin is an open pipe that never sends anything, `read` waits forever and the CI job hangs until its timeout. Note also that `-p` prompts are not shown at all when input is not a terminal, so logs give no clue what the script was waiting for.

---

## 5. Validating Input Before Use

Every value from outside is a guess until you check it. The pattern is always the same: read, apply a default, test against a rule and either continue or explain and ask again.

![Validation loop from top to bottom. read -r value, where the user types something. Apply default, where an empty answer becomes 7. A yellow decision asks whether the value matches the rule, a regex and a range. If no, explain the problem on stderr and go back to read to ask again. If yes, shown in black, the safe value lets the script continue.](../images/scripting-user-input/1796025724146-3723369.png)

*Interactive scripts loop until the value is valid. Non interactive scripts should stop instead.*

```bash
#!/usr/bin/env bash
while true; do
  read -r -p "Days of backups to keep [7]: " days
  days="${days:-7}"
  if [[ "$days" =~ ^[1-9][0-9]*$ ]] && (( days <= 90 )); then
    break
  fi
  echo "Please enter a whole number from 1 to 90." >&2
done
echo "Keeping backups for $days days"
```

*keep.sh. The regex rejects text, zero and leading zeros before any arithmetic happens.*

```plaintext
Days of backups to keep [7]: seven
Please enter a whole number from 1 to 90.
Days of backups to keep [7]: 120
Please enter a whole number from 1 to 90.
Days of backups to keep [7]: 14
Keeping backups for 14 days
```

The regex check comes before `(( ))` for a reason. Bash arithmetic treats a value like `08` as octal and fails with *value too great for base*, and it would evaluate text such as a variable name instead of rejecting it.

- **Shape:** `[[ "$v" =~ ^[a-z][a-z0-9_]{2,31}$ ]]` for a username, `^v[0-9]+\.[0-9]+\.[0-9]+$` for a release tag.
- **Allow list:** a `case` statement or a list of known teams, environments or regions, so typos like *bakend* are rejected.
- **Existence:** `[[ -r "$file" ]]` for a file you will read, `getent group "$team"` for a Linux group.
- **Errors to stderr:** send messages with `>&2` so they do not mix into output another command may be parsing.

> **Note**
> 
> Never pass raw input to `eval` or build a command string from it. Keep values in quoted variables, and Bash will treat them as data, not as code.

---

## 6. Reading Many Values from a File or Pipe

When input is a list, such as 25 joiners, 40 hostnames or 300 S3 keys, put it in a file and loop over it. The safe loop is `while IFS= read -r line`, or with a separator as shown here for a CSV.

```plaintext
# username,team
aarav_k,backend
meera_s,data

farhan_q,devops
```

*joiners.csv, with a header comment and one blank line*

```bash
#!/usr/bin/env bash
while IFS=, read -r user team; do
  [[ -z "$user" || "$user" == \#* ]] && continue
  echo "user=$user team=$team"
done < joiners.csv
```

```plaintext
user=aarav_k team=backend
user=meera_s team=data
user=farhan_q team=devops
```

`IFS=,` applies only to that `read`, so the rest of the script keeps normal splitting. The redirect `< joiners.csv` sits after `done`, which feeds the whole loop. Avoid `cat joiners.csv | while read ...` if you need variables after the loop. In Bash each part of a pipeline runs in a subshell, so values set inside it disappear, as this one liner shows by printing empty brackets.

```bash
echo hi | read -r v; echo "[$v]"
```

```plaintext
[]
```

---

## 7. Navya's Script, Fixed Properly

Navya rewrote `add-dev.sh` to accept a CSV file, or single flags, and to prompt only when a person is at a terminal. Every value is checked before `useradd` runs. It passes `shellcheck` cleanly.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly TEAMS="backend frontend data devops"

die() { echo "error: $*" >&2; exit 1; }
valid_user() { [[ "$1" =~ ^[a-z][a-z0-9_]{2,31}$ ]]; }
valid_team() { [[ " $TEAMS " == *" $1 "* ]]; }

ask() {
  local answer
  [[ -t 0 ]] || die "no terminal to ask '$1', pass -u and -t or -f instead"
  read -r -p "$1" answer
  printf '%s' "$answer"
}

add_one() {
  local user="$1" team="$2"
  valid_user "$user" || die "bad username '$user'"
  valid_team "$team" || die "unknown team '$team', use one of: $TEAMS"
  useradd -m -s /bin/bash -G "$team" "$user"
  echo "created $user in $team"
}

file="" user="" team=""
while getopts ":f:u:t:" opt; do
  case "$opt" in
    f) file="$OPTARG" ;;
    u) user="$OPTARG" ;;
    t) team="$OPTARG" ;;
    *) die "usage: $0 -f joiners.csv | -u USER -t TEAM" ;;
  esac
done

(( EUID == 0 )) || die "run as root, for example with sudo"

if [[ -n "$file" ]]; then
  [[ -r "$file" ]] || die "cannot read $file"
  while IFS=, read -r u t; do
    [[ -z "$u" || "$u" == \#* ]] && continue
    add_one "$u" "$t"
  done < "$file"
else
  [[ -n "$user" ]] || user=$(ask "Username: ")
  [[ -n "$team" ]] || team=$(ask "Team ($TEAMS): ")
  add_one "$user" "$team"
fi
```

*add-dev.sh: three ways in, one validation path, and no silent typos.*

Run with `sudo ./add-dev.sh -f joiners.csv` on the build server, a file with a typo stops at the bad row before that account is created.

```plaintext
created aarav_k in backend
created meera_s in data
error: unknown team 'bakend', use one of: backend frontend data devops
```

1. **Collect:** HR shares the joiner list, and Navya saves it as a CSV with one `username,team` per line.
2. **Check first:** run the script and fix any row it rejects. Rows before the bad one are already created and are skipped next time by removing them from the file.
3. **Run once:** all 25 accounts are created in under a minute.
4. **Automate:** the same script now runs from a Jenkins job with `-f`, and the `-t 0` check means it can never sit waiting for a prompt.
5. **Keep the human path:** for a single joiner, `sudo ./add-dev.sh` still asks the two questions.

> 💡 **What changed**
> 
> The next intern batch of 31 took 52 seconds instead of an afternoon, and the one typo in the list was caught before an account was made. Navya did not add a single new tool. The script simply stopped trusting its input and stopped assuming a person would always be there.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: flags and files make a script usable by both people and pipelines; prompts are an optional extra.
- Reality: read without -r mangles backslashes, so -r belongs on every read.
- Reality: piping into read runs it in a subshell, so the variable is gone afterwards in Bash.
- Reality: input must be checked for shape, allowed values and existence before use.

**❌ Cons**

- Myth: a friendly script should always ask questions interactively.
- Myth: read -r is only needed for unusual input.
- Myth: echo value | read var sets var for the rest of the script.
- Myth: if a value looks right on screen, it is safe to use.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| read without -r | Backslashes in paths and passwords disappear | Always write read -r |
| Prompting in CI or cron | The job hangs or runs with empty values | Use flags and check [[ -t 0 ]] before prompting |
| No validation | Typos like bakend create broken accounts | Check with regex, allow lists and existence tests |
| Unquoted $@ | Arguments with spaces are split apart | Loop over "$@" |
| cat file \| while read | Variables set in the loop vanish | Use done < file |
| Arithmetic before checking digits | 08 fails as octal, text gets evaluated | Match ^[1-9][0-9]*$ first |

---

## 10. Interview Questions on This Topic

Input handling is a favourite in scripting rounds because it reveals whether a candidate has run scripts in automation, not just on a laptop.

| Question | What a strong answer includes |
|---|---|
| Why use read -r? | Without it backslashes are treated as escapes and lost |
| $@ vs $* vs "$@"? | "$@" keeps each argument whole; the others split or join |
| How do you parse flags in Bash? | getopts with an option string, OPTARG and shift $((OPTIND - 1)) |
| How do you read a password? | read -r -s, then echo a newline, never pass it as an argument |
| Script hangs in Jenkins. Why? | It waits on read; check -t 0 and accept flags instead |
| How do you read a file line by line? | while IFS= read -r line; do ...; done < file |

#### A weak answer and a strong one

> I use read -p to ask the user for input and store it in a variable.

> For automation I take input as flags with getopts, so Jenkins or cron can call the script. I only prompt when [[ -t 0 ]] is true, always with read -r, and with -s for secrets. Every value is validated with a regex or an allow list before use, and errors go to stderr. Lists come from a file using while IFS=, read -r with the redirect after done, so variables survive the loop.

The strong answer shows the candidate thinks about where the script will run, not just how to ask a question. It also names the subshell trap, which interviewers love to probe.

---

## 11. Try This Today

Around 25 minutes in any Bash shell, such as WSL, a Multipass VM or a free tier cloud instance.

- **Prompt:** write a script that asks for an environment with `read -r -p` and defaults to *staging*.
- **Validate:** accept only *dev*, *staging* or *prod* using a `case` statement, and loop until the answer is valid.
- **Add flags:** add `getopts` so `-e prod` skips the prompt entirely.
- **Test non interactive:** run `echo | ./env.sh` and make sure it stops with a usage message instead of continuing with an empty value.
- **Read a file:** put five hostnames in `hosts.txt` and print each with `while IFS= read -r host`, then count them in a variable after the loop.

---

## 12. Key Takeaways

- Scripts get input from arguments and flags, interactive prompts and standard input.
- Use `read -r -p` for prompts, `-s` for secrets and `-t` for timed confirmations.
- Prefer flags parsed with `getopts` so the same script works for people and pipelines.
- Prompt only when `[[ -t 0 ]]` is true, otherwise stop with a usage message.
- Validate every value with a regex, an allow list or an existence check before using it.
- Next up is **Output**, which covers how scripts talk back with `echo` and `printf`, and why stdout and stderr must stay separate.
