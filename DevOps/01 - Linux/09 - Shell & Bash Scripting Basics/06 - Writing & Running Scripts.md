# Writing & Running Scripts

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-writing-running-scripts

Sia worked in the support engineering team of a logistics startup in Pune that tracks about 1,200 delivery vans. Every morning at 9, Sia logged into six Ubuntu servers one by one and typed the same five commands: `uptime`, `df -h`, `free -h`, `systemctl status nginx` and a quick look at the app log. It took around 30 minutes every day, and the commands lived on a sticky note on the monitor.

One Monday, tired after a long weekend, Sia skipped server four. Its root disk was already at 97%. By 11:40 it hit 100%, the tracking API stopped saving location updates, and dispatchers could not see their vans for 50 minutes. The team lead's advice was short: put those commands in a script so a human never skips a server again. Sia tried, and hit three errors in a row: *Permission denied*, *command not found* and a strange *bad interpreter* message. This lesson walks through every one of them.

![Map of this topic. A black header node reads Writing and Running Scripts and points to six parts in a dashed box. Your first script, shebang, commands and chmod. Safer scripts, set -euo pipefail and shellcheck. Ways to run it, dot slash, bash, source and PATH. Script at work, Sia's six server check. Arguments and input, dollar 1, dollar hash and read. Interview questions, what they really ask.](../images/linux-writing-running-scripts/1796021424353-262543050.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shell Script Really Is

> 💡 **In one line**
> 
> A shell script is a plain text file of commands that bash runs from top to bottom, so a task you used to type by hand runs the same way every time with one command.

Anything you can type at the prompt can go into a script: commands, variables, pipes, `if` checks and loops. There is no compiler. Bash reads the file and runs each line as if you had typed it.

Scripts usually end in `.sh`, but Linux does not care about the extension. Two things decide how a script runs: the **shebang** on the first line, which you met in the previous topic, and the **execute permission** on the file. Get both right and a script behaves like any other command on the system.

---

## 2. Your First Script, Line by Line

Create a folder for your scripts and open a new file in nano.

```bash
mkdir -p ~/scripts
cd ~/scripts
nano hello.sh
```

*`mkdir -p` creates the folder only if it does not already exist.*

```bash
#!/bin/bash
name="Sia"
today=$(date +%F)
echo "Hello $name, today is $today"
echo "You are on $(hostname)"
```

*The full content of hello.sh. Save with Ctrl+O and exit nano with Ctrl+X.*

- **Line 1:** `#!/bin/bash` is the shebang. It tells the kernel to hand this file to `/bin/bash`.
- **Line 2:** sets a shell variable. There must be no spaces around `=`.
- **Line 3:** `$(date +%F)` runs `date` and stores its output, such as 2026-11-30, in a variable. This is called command substitution.
- **Lines 4 and 5:** print text. Double quotes keep the sentence together and still expand `$name` and `$today`.

---

## 3. Making It Executable and Running It

This is where Sia hit the first two errors. On an Ubuntu 24.04 server it looks like this; your user name and times will differ.

```bash
./hello.sh
ls -l hello.sh
```

```plaintext
-bash: ./hello.sh: Permission denied
-rw-rw-r-- 1 sia sia 107 Nov 30 09:12 hello.sh
```

The permission string `-rw-rw-r--` has no `x`, so nobody may execute the file. Add the execute bit and try again.

```bash
chmod +x hello.sh
ls -l hello.sh
./hello.sh
```

*`chmod +x` adds execute permission. `chmod u+x` adds it only for the owner, and `chmod 755` sets rwxr-xr-x in one go.*

```plaintext
-rwxrwxr-x 1 sia sia 107 Nov 30 09:12 hello.sh
Hello Sia, today is 2026-11-30
You are on app-01
```

#### Why the ./ is needed

When you type a command name without a slash, bash searches only the folders listed in `PATH`, in order. Your current folder is not in that list on purpose: otherwise a file called `ls` planted in a shared folder could run instead of the real `ls`. The `./` means "the file right here" and skips the search.

```bash
hello.sh
echo "$PATH"
```

```plaintext
hello.sh: command not found
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin
```

---

## 4. Four Ways to Run a Script

The same file can be run in four ways, and they do not behave the same.

| How you run it | Needs execute bit? | Which shell runs it | Changes your current shell? |
|---|---|---|---|
| ./hello.sh | Yes | The one named in the shebang | No, it runs in a child process |
| bash hello.sh | No, only read permission | bash, and the shebang is ignored | No, it runs in a child process |
| source hello.sh or . hello.sh | No, only read permission | Your current shell | Yes, variables and cd stay |
| hello (file in a PATH folder) | Yes | The one named in the shebang | No, it runs in a child process |

Here is what happens behind the scenes with the first and the last style.

![Top to bottom flow of running a script. You type dot slash healthcheck.sh. The shell starts a child, a new process with a new PID. The kernel reads line one and finds the hash bang shebang, highlighted in yellow. Then /bin/bash runs the file line by line, top to bottom. Finally the script ends and its exit code goes back to your shell, shown in black.](../images/linux-writing-running-scripts/1796021425044-152818531.png)

*Your interactive shell waits while a separate bash process runs the script.*

#### Child process versus source

A script that runs `cd` only changes the folder of its own child process.

```bash
cat goto-logs.sh
./goto-logs.sh
pwd
source goto-logs.sh
pwd
```

```plaintext
#!/bin/bash
cd /var/log/nginx || exit 1
pwd
/var/log/nginx
/home/sia/scripts
/var/log/nginx
/var/log/nginx
```

With `./` you end up back in `/home/sia/scripts`. With `source` your own shell moved. That is why files like `~/.bashrc` and Python's `venv/bin/activate` are sourced, not executed. Be careful though: an `exit` inside a sourced file closes your own terminal session.

#### Putting your script on PATH

To run a script from anywhere like a normal command, put it in a folder that is on `PATH`. On Ubuntu, `~/.profile` adds `~/bin` to `PATH` at login if that folder exists. For every user on the server, use `/usr/local/bin`.

```bash
mkdir -p ~/bin
cp healthcheck.sh ~/bin/healthcheck
export PATH="$HOME/bin:$PATH"
sudo install -m 755 healthcheck.sh /usr/local/bin/healthcheck
command -v healthcheck
```

*`install -m 755` copies the file and sets its permissions in one step. `command -v` shows which file will actually run.*

```plaintext
/home/sia/bin/healthcheck
```

---

## 5. Passing Arguments and Reading Input

Arguments let the same script work on any server or file you pass to it.

```bash
#!/bin/bash
echo "Script name: $0"
echo "First argument: $1"
echo "Number of arguments: $#"
echo "All arguments: $*"
```

*args.sh*

```bash
./args.sh web-01 web-02
```

```plaintext
Script name: ./args.sh
First argument: web-01
Number of arguments: 2
All arguments: web-01 web-02
```

- **$0:** the name the script was called with.
- **$1 to $9:** positional arguments. From the tenth one on, use braces: `${10}`.
- **$#:** how many arguments were passed. Perfect for a usage check.
- **"$@":** every argument as a separate word. Use it in loops: `for host in "$@"`.
- **$*:** all arguments joined into one string, fine for printing only.

To ask for input, use `read`. `-r` keeps backslashes as they are and `-p` shows a prompt.

```bash
#!/bin/bash
read -r -p "Which service should I restart? " svc
sudo systemctl restart "$svc"
systemctl is-active "$svc"
```

*ask.sh. Quoting "$svc" keeps an odd answer from turning into two arguments.*

---

## 6. Writing Safer Scripts

A script does exactly what it says, including the wrong thing. These habits catch most problems early.

#### Start every script with strict mode

```bash
#!/bin/bash
set -euo pipefail
```

- **set -e:** stop the script when a command fails, instead of carrying on with the next line.
- **set -u:** treat an unset variable as an error, so a typo like `$LOGDIR` does not silently become an empty string.
- **set -o pipefail:** make a pipeline fail if any command in it fails, not only the last one.

#### Check syntax and trace a run

```bash
bash -n healthcheck.sh
bash -x hello.sh
```

*`bash -n` reads the script without running anything and reports syntax errors. `bash -x` prints each command, after expansion, before it runs.*

```plaintext
+ name=Sia
++ date +%F
+ today=2026-11-30
+ echo 'Hello Sia, today is 2026-11-30'
Hello Sia, today is 2026-11-30
++ hostname
+ echo 'You are on app-01'
You are on app-01
```

`bash -n` printed nothing, which means the syntax is fine. In the trace, each `+` line is a command bash ran, and `++` marks a command inside `$( )`.

#### Run shellcheck before every commit

`shellcheck` is a free linter for shell scripts. Install it with `sudo apt install shellcheck`. Here it catches a line that could wipe a server if a variable is ever empty.

```bash
#!/bin/bash
LOG_DIR=/var/log/app
rm -rf $LOG_DIR/*
```

*cleanup.sh, a dangerous first draft*

```bash
shellcheck cleanup.sh
```

```plaintext
In cleanup.sh line 3:
rm -rf $LOG_DIR/*
       ^--------^ SC2115 (warning): Use "${var:?}" to ensure this never expands to /* .

For more information:
  https://www.shellcheck.net/wiki/SC2115 -- Use "${var:?}" to ensure this nev...
```

The fix is `rm -rf "${LOG_DIR:?}"/*`. The `:?` makes bash stop with an error if `LOG_DIR` is unset or empty, instead of running `rm -rf /*`.

#### The bad interpreter error

Sia's third error came from writing the script in Notepad on Windows. Windows ends lines with CRLF, so the shebang became `/bin/bash` plus an invisible `\r`.

```bash
./healthcheck.sh
file healthcheck.sh
sed -i 's/\r$//' healthcheck.sh
```

*`file` reveals the line endings. The `sed` command strips the carriage returns. `dos2unix healthcheck.sh` does the same job if it is installed.*

```plaintext
-bash: ./healthcheck.sh: /bin/bash^M: bad interpreter: No such file or directory
healthcheck.sh: Bourne-Again shell script, ASCII text executable, with CRLF line terminators
```

---

## 7. Sia's Health Check, Done Properly

Here is Sia's final script. It checks each server named in the arguments over SSH and shouts if a disk crosses 85%.

```bash
#!/bin/bash
set -euo pipefail

LIMIT=85

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 host [host ...]" >&2
  exit 1
fi

for host in "$@"; do
  echo "== $host =="
  if ! report=$(ssh -o ConnectTimeout=5 -o BatchMode=yes "$host" \
    "uptime -p; df --output=pcent / | tail -1; systemctl is-active nginx || true"); then
    echo "WARN could not reach $host" >&2
    continue
  fi
  printf '%s\n' "$report"
  used=$(sed -n 2p <<< "$report" | tr -dc '0-9')
  if (( used > LIMIT )); then
    echo "ALERT $host disk at ${used}%"
  fi
done
```

*healthcheck.sh. It passes shellcheck with no warnings.*

- **Usage check:** with no arguments it prints a usage line to stderr and exits with code 1.
- **ssh options:** `ConnectTimeout=5` stops a dead server from hanging the run, and `BatchMode=yes` fails instead of waiting for a password prompt.
- **|| true on the remote side:** a stopped nginx should be reported, not treated as an unreachable server.
- **The disk number:** `sed -n 2p` takes the second line and `tr -dc '0-9'` keeps only the digits.

Sia followed the same routine for every change to the script:

![Workflow in two rows. Top row from left to right: write the script in nano or vim with LF line endings, then bash -n for a syntax check only, then shellcheck which catches quoting bugs, highlighted in yellow. Bottom row: chmod plus x to set the execute bit, then run it, the health check on 6 servers, shown in black.](../images/linux-writing-running-scripts/1796021425799-540318480.png)

*Write, check, lint, make executable, run. The checks take seconds.*

1. **Write:** edit the file on the server or in an editor set to LF line endings.
2. **Syntax check:** `bash -n healthcheck.sh` prints nothing when the syntax is fine.
3. **Lint:** `shellcheck healthcheck.sh` must come back clean.
4. **Install:** `sudo install -m 755 healthcheck.sh /usr/local/bin/healthcheck` so the whole team can use it.
5. **Run:** `healthcheck app-01 app-02 app-03 app-04 app-05 app-06`.

A test run against two of the servers shows the format. Your uptimes and disk numbers will differ.

```bash
healthcheck app-01 app-04
```

```plaintext
== app-01 ==
up 6 weeks, 2 days, 3 hours, 12 minutes
 61%
active
== app-04 ==
up 6 weeks, 2 days, 3 hours, 10 minutes
 91%
active
ALERT app-04 disk at 91%
```

> 💡 **What changed**
> 
> The morning check went from 30 minutes of typing to under a minute, and the script never skips server four. The commands were the same ones on the sticky note. Putting them in a tested script made them repeatable, shareable and impossible to forget.

---

## 8. Common Myths

**✅ Pros**

- Reality: a useful script can be five lines long, and most DevOps scripts are under fifty.
- Reality: the extension is only a hint for humans; the shebang and execute bit decide how it runs.
- Reality: bash scripts still glue together CI jobs, Docker entrypoints and server setup everywhere.
- Reality: a tested script is safer than a human typing commands at 2 AM.

**❌ Cons**

- Myth: scripting is real programming, so beginners should wait.
- Myth: a file must end in .sh to run as a script.
- Myth: tools like Ansible and Terraform have made shell scripts useless.
- Myth: automating commands is risky, so it is better to type them by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting chmod +x | Permission denied when running ./script.sh | Run chmod +x once after creating the file |
| Typing script.sh without ./ | command not found, because the folder is not on PATH | Use ./script.sh or install it into a PATH folder |
| Saving with Windows line endings | bad interpreter: /bin/bash^M | Use LF endings, or fix with sed -i 's/\r$//' or dos2unix |
| Leaving variables unquoted | Names with spaces split, empty values expand to dangerous paths | Quote every "$var" and run shellcheck |
| Expecting cd in a script to move you | Your shell stays in the old folder | Use source only when you really want to change the current shell |
| No usage check for arguments | The script runs with empty values and does damage | Check $# at the top and print a usage line |

---

## 10. Interview Questions on This Topic

Expect at least one of these in any Linux or DevOps round.

| Question | What a strong answer includes |
|---|---|
| How do you run a shell script? | chmod +x then ./script.sh, or bash script.sh, and how they differ |
| Why do we need ./ before a script? | PATH lookup, current folder left out for security |
| What is the difference between source and ./? | Current shell versus child process, effect on cd and variables |
| What does set -euo pipefail do? | Stop on errors, fail on unset variables, fail on pipeline errors |
| How do you debug a failing script? | bash -n, bash -x, shellcheck, and checking line endings with file |
| $@ versus $*? | "$@" keeps each argument separate, $* joins them into one string |

#### A weak answer and a strong one

> I write the commands in a .sh file and run it with sh.

> I start with a shebang and set -euo pipefail, make the file executable with chmod +x and run it with ./ because the current folder is not on PATH. Running it with bash ignores the shebang, and source runs it in my own shell, which is why activate scripts are sourced. Before I share a script I run bash -n and shellcheck. Last month that caught an unquoted rm -rf $DIR/* in a cleanup script.

The weak answer also hides a bug: `sh` on Ubuntu is dash, not bash, so bash features like `[[ ]]` can break.

---

## 11. Try This Today

This takes about 20 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

1. Create `~/scripts/sysinfo.sh` that prints the hostname, `uptime -p`, root disk usage with `df -h /` and memory with `free -h`.
2. Run `./sysinfo.sh` before `chmod +x` and read the error, then fix it.
3. Add a check so the script accepts a disk limit as `$1` and prints ALERT when usage is above it.
4. Run `bash -n`, `bash -x` and `shellcheck` on it, and fix anything shellcheck reports.
5. Copy it to `~/bin/sysinfo`, log out and back in, and run `sysinfo 80` from any folder.

---

## 12. Key Takeaways

- A script is a text file of commands that bash runs top to bottom.
- The shebang picks the interpreter, and chmod +x makes the file executable.
- ./ is needed because the current folder is not on PATH; install scripts into ~/bin or /usr/local/bin to run them by name.
- ./ and bash run a script in a child process, while source runs it in your current shell.
- set -euo pipefail, quoted variables, bash -n and shellcheck prevent most script disasters.
- Next up is **Exit Codes**, which shows how every command and script reports success or failure, and how to act on it.
