# Bash Basics

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-bash-basics

Saanvi worked on the platform team of a logistics company in Hyderabad. Before every release, someone had to back up two folders on each of the 6 billing servers: the app config and a folder called `invoice exports`. A senior engineer had left behind a script for it, and for months the release checklist simply said: run `backup.sh`, then deploy.

One Thursday a release broke the config on all 6 servers, and Saanvi went to restore it. The config archives were fine. The invoice archives were less than 100 bytes each, empty shells. The script had a line like `tar -czf $OUT $SRC`, and because the folder name had a space, bash passed it to tar as two words. tar printed an error, the script carried on anyway, and every release for four months had "backed up" nothing. Rebuilding the exports for 1,200 invoices from the database took the team most of the night.

Nothing in that script was advanced. It failed on the basics: quoting, checking results and exit codes. This lesson covers exactly those basics.

![Map of this topic. A black header node, Bash Basics, points to six parts in a dashed box. Variables and quoting, the source of most bugs. Functions and exit codes, small reusable pieces. Substitution and arguments, such as $(cmd), $1 and $#. Saanvi's backup script, all the basics together. Conditions and loops, if, for and while. And interview questions, what they really ask.](../images/scripting-bash-basics/1796025628595-815309599.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Bash Basics Cover

> 💡 **In one line**
> 
> Bash basics are the handful of building blocks every script is made of: variables, quoting, command substitution, arguments, conditions, loops, functions and exit codes.

**Bash**, the Bourne Again SHell, is the default login shell on most Linux distributions and the shell behind most CI scripts. You already know how to run commands in it. Scripting adds the parts that let a file make decisions and repeat work.

You do not need all of bash. Ten or twelve features cover nearly every DevOps script you will write or review. Learn these well, and especially learn how bash treats spaces and quotes, because that is where Saanvi's script broke.

---

## 2. Variables, Quoting and How Bash Reads a Line

A variable is created with `name=value`, with **no spaces around the equals sign**, and read with `$name` or `${name}`. Double quotes expand variables inside them. Single quotes keep text exactly as written.

```bash
app="billing"
version=3
dir="/opt/app/invoice exports"
echo "Deploying $app v$version"
echo 'Deploying $app v$version'
echo "Backup name: ${app}_v${version}.tar.gz"
ls $dir
ls "$dir"
```

*Braces in `${app}_v` mark where the variable name ends. Without them bash would look for a variable called `app_v`.*

On an Ubuntu 24.04 server where that folder holds two CSV files, the output is:

```plaintext
Deploying billing v3
Deploying $app v$version
Backup name: billing_v3.tar.gz
ls: cannot access '/opt/app/invoice': No such file or directory
ls: cannot access 'exports': No such file or directory
2026-11-28.csv  2026-11-29.csv
```

The unquoted `ls $dir` looked for two things, `/opt/app/invoice` and `exports`. To see why, follow the steps bash takes with every line.

![How bash processes one line, from top to bottom. Bash reads a line such as ls $dir. It splits the line into words, and quotes keep text together. It expands $var, $(cmd) and $((math)), highlighted in yellow. It splits unquoted results on spaces, tabs and newlines, also yellow. It expands globs, so *.log becomes file names. Finally, in black, it runs the command with the final words.](../images/scripting-bash-basics/1796025629419-134355785.png)

*Expansion happens first, then unquoted results get split. Quotes stop the split.*

> 💡 **The golden rule**
> 
> Wrap every variable and every $(command) in double quotes, like "$dir" and "$(date +%F)", unless you have a clear reason to want splitting. One missing pair of quotes is the most common bug in shell scripts.

---

## 3. Command Substitution, Arithmetic and Arguments

`$(command)` runs a command and drops its output into the line. `$((expression))` does whole number maths. Scripts also receive arguments from the command line through special variables.

```bash
#!/usr/bin/env bash
echo "Script name: $0"
echo "First argument: $1"
echo "Number of arguments: $#"
echo "All arguments: $*"
today=$(date +%F)
files=$(find /var/log -maxdepth 1 -name '*.log' | wc -l)
echo "On $today there are $files log files"
echo "Double that is $((files * 2))"
```

*args.sh, run as `./args.sh prod web-01 web-02`.*

```plaintext
Script name: ./args.sh
First argument: prod
Number of arguments: 3
All arguments: prod web-01 web-02
On 2026-11-30 there are 9 log files
Double that is 18
```

| Variable | Holds | Typical use |
|---|---|---|
| `$0` | The script name as it was called | Usage messages |
| `$1`, `$2` | The first and second arguments | Required inputs like an environment name |
| `$#` | How many arguments were passed | Checking that input was given |
| `"$@"` | All arguments, each kept separate | Looping over arguments safely |
| `$?` | Exit code of the last command | Checking if something worked |
| `${1:-staging}` | First argument, or staging if empty | Default values |

For a prompt, use `read -r -p "Environment: " env_name`. The `-r` stops backslashes from being treated as escapes. In automation, prefer arguments over prompts, because nobody is there to type.

---

## 4. Conditions With if and [[ ]]

In bash, `if` runs a command and checks its exit code. `[[ ... ]]` is a bash command built for tests on strings, files and numbers. `(( ... ))` is the clearest way to compare numbers.

```bash
#!/usr/bin/env bash
env_name="${1:-staging}"
config="/opt/app/config/app.yml"

if [[ "$env_name" == "prod" ]]; then
  echo "Production deploy, extra checks on"
elif [[ "$env_name" == "staging" ]]; then
  echo "Staging deploy"
else
  echo "Unknown environment: $env_name" >&2
  exit 1
fi

if [[ -f "$config" && -r "$config" ]]; then
  echo "Config found"
fi

disk=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if (( disk > 85 )); then
  echo "Disk at ${disk}%, stopping deploy"
  exit 1
fi
```

*`>&2` sends the message to standard error, where error messages belong.*

| Test | True when | Example |
|---|---|---|
| `-f path` | A regular file exists | `[[ -f /etc/nginx/nginx.conf ]]` |
| `-d path` | A directory exists | `[[ -d /var/backups ]]` |
| `-z str` / `-n str` | String is empty / not empty | `[[ -z "$TOKEN" ]]` |
| `a == b` | Strings match | `[[ "$env" == prod ]]` |
| `-eq -ne -lt -gt` | Numbers compare inside [[ ]] | `[[ "$count" -gt 0 ]]` |
| `! test` | The test is false | `[[ ! -d "$src" ]]` |

For one line checks, `&&` runs the next command only on success and `||` only on failure: `mkdir -p "$dir" || exit 1`.

When one value can take several fixed choices, a `case` statement reads better than a long chain of `elif` lines. Each pattern ends with `)`, each branch ends with `;;`, and `*` catches everything else.

```bash
case "$env_name" in
  prod) replicas=6 ;;
  staging | qa) replicas=2 ;;
  *) echo "Unknown environment: $env_name" >&2; exit 1 ;;
esac
echo "Scaling to $replicas replicas"
```

---

## 5. Loops: for, while and until

```bash
for server in web-01 web-02 web-03; do
  echo "Checking $server"
done

for log in /var/log/app/*.log; do
  echo "$log is $(du -h "$log" | cut -f1)"
done

while read -r host port; do
  echo "Probing $host on port $port"
done < servers.txt

count=0
until curl -sf http://localhost:8080/health > /dev/null; do
  count=$((count + 1))
  if (( count >= 10 )); then
    echo "App did not start" >&2
    exit 1
  fi
  sleep 3
done
echo "App is healthy"
```

*Four loops you will use constantly. All pass shellcheck.*

- **for over a list:** runs once per word. Good for a short fixed list of servers or environments.
- **for over a glob:** `*.log` expands to matching file names, and each name stays whole even with spaces.
- **while read -r:** reads a file line by line. Never loop over `$(cat file)`, which splits on every space.
- **until with a limit:** waits for an app to become healthy, but gives up after 10 tries so a pipeline never hangs forever.

---

## 6. Functions and Exit Codes

A function groups commands under a name. Inside it, `$1` and `$2` are the function's own arguments, and `local` keeps variables from leaking into the rest of the script. A function reports success with `return 0` and failure with any other number, exactly like a command.

```bash
is_port_open() {
  local host="$1" port="$2"
  timeout 2 bash -c "echo > /dev/tcp/$host/$port" 2>/dev/null
}

if is_port_open db-01 5432; then
  echo "Postgres is reachable"
else
  echo "Postgres is down" >&2
fi
```

*Without a `return`, a function returns the exit code of its last command, here the connection test.*

`return` leaves the function. `exit` ends the whole script. Mixing them up is a classic bug: an `exit` inside a helper can kill a long script halfway through. Saanvi's new script uses this pattern for each folder.

![Flow of one folder through Saanvi's script. A loop, for folder in "$@", calls backup_folder. A yellow decision asks: is it a real folder? If no, the function prints SKIP and returns 1, and the black node adds 1 to the failed count so the exit code shows the miss. If yes, tar -czf creates the archive, then the script prints OK with the size and returns 0.](../images/scripting-bash-basics/1796025630268-78555572.png)

*Every folder either gets archived or gets counted as a failure. Nothing fails silently.*

---

## 7. Saanvi's Backup Script, Rebuilt

Saanvi rewrote the script with every basic in place. It takes folders as arguments, archives each one safely and exits with the number of failures.

```bash
#!/usr/bin/env bash
set -euo pipefail

BACKUP_ROOT="/var/backups/app"
KEEP_DAYS=7

usage() {
  echo "Usage: $0 <folder> [<folder> ...]" >&2
  exit 2
}

backup_folder() {
  local src="$1"
  local name target
  name=$(basename "$src" | tr ' ' '_')
  target="$BACKUP_ROOT/${name}_$(date +%F_%H%M).tar.gz"

  if [[ ! -d "$src" ]]; then
    echo "SKIP $src is not a folder" >&2
    return 1
  fi

  if ! tar -czf "$target" -C "$(dirname "$src")" "$(basename "$src")"; then
    echo "FAIL could not archive $src" >&2
    return 1
  fi

  echo "OK   $src -> $target ($(du -h "$target" | cut -f1))"
}

[[ $# -ge 1 ]] || usage
mkdir -p "$BACKUP_ROOT"

failed=0
for folder in "$@"; do
  backup_folder "$folder" || failed=$((failed + 1))
done

find "$BACKUP_ROOT" -name '*.tar.gz' -mtime +"$KEEP_DAYS" -delete

echo "Done: $(( $# - failed )) of $# folders backed up"
exit "$failed"
```

*backup.sh. Passes shellcheck with no warnings.*

1. `set -euo pipefail` stops on unexpected errors and unset variables.
2. `[[ $# -ge 1 ]] || usage` refuses to run without input and exits with code 2.
3. `"$@"` keeps `invoice exports` as one argument.
4. `backup_folder` checks the folder exists, then checks that tar really succeeded.
5. `find ... -mtime +7 -delete` removes archives older than a week.
6. The exit code is the number of failed folders, so the release pipeline stops if any backup fails.

```bash
sudo ./backup.sh /opt/app/config "/opt/app/invoice exports" /opt/app/uploads
echo "exit code: $?"
```

*Run on billing-01, where the uploads folder had been moved to S3.*

```plaintext
OK   /opt/app/config -> /var/backups/app/config_2026-11-30_1915.tar.gz (12K)
OK   /opt/app/invoice exports -> /var/backups/app/invoice_exports_2026-11-30_1915.tar.gz (184M)
SKIP /opt/app/uploads is not a folder
Done: 2 of 3 folders backed up
exit code: 1
```

The invoice archive is now 184 MB instead of a few bytes, and the missing uploads folder stopped the pipeline instead of hiding. Two weeks later another release went wrong, and Saanvi restored all 6 servers in 11 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: quoting rules are small and fixed; once learned, most bugs disappear.
- Reality: bash has real functions, local variables and return codes.
- Reality: an error message on screen does not stop a script; only exit codes and set -e do.
- Reality: shellcheck catches most beginner mistakes in seconds.

**❌ Cons**

- Myth: bash quoting is random and you just add quotes until it works.
- Myth: bash cannot structure code, so every script is one long list.
- Myth: if a command fails, the script stops by itself.
- Myth: you only find bash bugs when they hit production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Spaces around = like `name = x` | bash runs a command called name | Write `name=x` with no spaces |
| Unquoted `$var` | Names with spaces split into many arguments | Always write `"$var"` |
| Using `$*` to pass arguments on | Arguments with spaces get split | Use `"$@"` |
| Looping over `$(cat file)` | Every word becomes a separate item | Use `while read -r line` |
| Not checking command results | Failures are printed and ignored | Use `if !`, `\|\|` and `set -e` |
| `exit` inside a helper function | The whole script stops early | Use `return` in functions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Single vs double quotes? | Double expands variables, single keeps text literal |
| Why quote variables? | Word splitting and globbing on unquoted expansions |
| $@ vs $*? | "$@" keeps each argument separate, $* joins them |
| How do you read a file line by line? | `while read -r line; do ... done < file` |
| return vs exit? | return leaves a function, exit ends the script, both set an exit code |

#### A weak answer and a strong one

> You should put quotes around variables because it is a best practice.

> After bash expands an unquoted variable, it splits the result on spaces and expands globs. So a path like /opt/app/invoice exports becomes two arguments. Quoting stops that. I once traced empty backups to exactly this, because tar got two wrong paths and the script ignored its exit code. Now I quote everything, use set -euo pipefail and run shellcheck in CI.

The strong answer explains the mechanism, word splitting, and backs it with a real failure and a fix.

---

## 11. Try This Today

About 30 minutes on WSL, a Linux VM or a free tier cloud instance.

- **Break it:** create `mkdir -p "/tmp/lab/my files"`, put a file in it, and run `tar -czf /tmp/t.tgz $d` with `d="/tmp/lab/my files"`. Read the error.
- **Fix it:** quote the variable and run it again. Check the size with `ls -lh /tmp/t.tgz`.
- **Build it:** copy `backup.sh`, change `BACKUP_ROOT` to `/tmp/backups`, run it on two real folders and one fake one, then print `$?`.
- **Lint it:** remove one pair of quotes and run `shellcheck backup.sh` to see the warning it gives.

> **Note**
> 
> Test scripts that delete or overwrite files inside /tmp first. A typo in a cleanup path on a real server is very hard to undo.

---

## 12. Key Takeaways

- Variables use `name=value` with no spaces, and are read with `"$name"`.
- Bash expands, then splits unquoted results; double quotes prevent most bugs.
- `$1`, `$#` and `"$@"` give scripts their inputs.
- `if` checks exit codes; `[[ ]]` and `(( ))` do the tests.
- Functions use `local` and `return`, and scripts must exit non zero on failure.
- Next up is **Shell vs Bash**, which explains why a script that works in bash can break under sh, dash or Alpine's ash.
