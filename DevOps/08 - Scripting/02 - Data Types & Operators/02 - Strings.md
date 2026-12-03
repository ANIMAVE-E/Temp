# Strings

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-strings

Charvi was a DevOps engineer at a logistics company in Pune. One of the first scripts Charvi inherited was a nightly cron job on the file server. It looked for folders under `/data/uploads` older than 30 days, compressed each one into `/data/archive`, and deleted the original. It had run quietly for a year and saved about 400 GB of disk.

Then the finance team created a folder called `Invoices March`, with a space in the name. At 1:30 AM the script split that one name into two words, `/data/uploads/Invoices` and `March`. It archived and then deleted `/data/uploads/Invoices`, the live folder holding 1,812 current invoice PDFs for 9 warehouses. The Slack message still said "Archived old folders", so nobody noticed until the finance team called at 10 AM. Charvi spent the next 3 hours digging the files back out of the wrong archive while 40 people waited.

Nothing was wrong with tar, find or rm. The bug was how the script treated text. In Bash almost everything is a string, and the rules for quoting decide whether a string stays one piece or breaks apart. This lesson is those rules.

![Map of this topic. A black header node labelled Strings points to a dashed box with six parts in two rows of three. Three kinds of quotes, single, double and ANSI C, in yellow. Word splitting and globs, why bare variables bite. Building and measuring, joining, length and slices. Comparing and reading, with double brackets, read -r and command substitution, in yellow. Charvi's archive script, broken then fixed. Interview questions, what they really ask, in grey.](../images/scripting-strings/1796034142136-285898930.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a String Is in Bash

> 💡 **In one line**
> 
> A string in Bash is any sequence of characters held in a variable or written on a command line, and because Bash stores every variable as text by default, the way you quote that text decides whether it reaches a command as one argument or many.

Most languages have separate types for text, numbers and lists. Bash mostly does not. When you write `count=5`, Bash stores the character `5` as text. It only treats that text as a number inside an arithmetic context like `$(( ))`, which the next topic covers. File paths, branch names, log lines, JSON bodies and command output are all plain strings.

That simplicity is why shell scripts are quick to write. It is also why they break in strange ways. Bash does extra work on unquoted text before a command ever sees it, and that work is exactly what deleted Charvi's invoices.

---

## 2. Single, Double and ANSI C Quotes

Bash gives you three ways to quote a string, plus the option of no quotes at all. Each one changes what Bash does to the text.

```bash
env_name="prod"
echo 'Deploying to $env_name'
echo "Deploying to $env_name"
echo "Host is $(hostname), user is \"$USER\""
echo $'line one\nline two\ttabbed'
```

*Single quotes keep text exactly. Double quotes expand variables and command substitution. `$'...'` turns escapes like `\n` and `\t` into real characters.*

On an Ubuntu 24.04 server logged in as `ubuntu`, the output looks like this. Your host name will differ.

```plaintext
Deploying to $env_name
Deploying to prod
Host is web-02, user is "ubuntu"
line one
line two	tabbed
```

| Style | Variables expand? | $( ) runs? | Escapes like \n? | Word splitting? | Use it for |
|---|---|---|---|---|---|
| 'single' | No | No | No | No | Fixed text, regex, awk and jq programs |
| "double" | Yes | Yes | Only \" \$ \` \\ | No | Almost every variable in a script |
| $'ansi' | No | No | Yes | No | Tabs, newlines, special characters |
| no quotes | Yes | Yes | No | Yes, plus globbing | Very rare, only when you want splitting |

A single quoted string cannot contain a single quote, not even with a backslash. To print `it's`, use double quotes, `"it's"`, or `$'it\'s'`.

---

## 3. Word Splitting and Globbing: Why Bare Variables Bite

When a variable is written without quotes, Bash does two extra steps after replacing it with its value. First, **word splitting** breaks the value wherever it finds a character from `IFS`, which is space, tab and newline by default. Second, **globbing** treats `*`, `?` and `[ ]` as file name patterns and replaces them with matching files.

![How Bash treats one variable from top to bottom. A white node says dir holds one value, /data/uploads/Invoices March. It leads to a yellow decision node asking how is it written. On the quoted branch the result is a yellow node, one argument, /data/uploads/Invoices March. On the bare branch the value goes to a white node, splitting and globbing, which breaks the value on spaces and expands the star into file names, and ends at a black node, two arguments, /data/uploads/Invoices and March.](../images/scripting-strings/1796034143109-317362202.png)

*The same value becomes one argument or two, depending only on the quotes.*

`printf '[%s]\n'` prints each argument it receives inside brackets, so it shows exactly what a command sees.

```bash
dir="/data/uploads/Invoices March"
printf '[%s]\n' $dir
printf '[%s]\n' "$dir"

msg="Disk usage * high"
echo $msg
echo "$msg"
```

*Run this in a folder that has a few files in it to see globbing happen.*

```plaintext
[/data/uploads/Invoices]
[March]
[/data/uploads/Invoices March]
Disk usage app.log backup.sh notes.txt high
Disk usage * high
```

The bare `$dir` became two arguments. The bare `$msg` had its `*` replaced by every file in the current folder. Now picture `rm -rf $dir` instead of `printf`, and you have Charvi's incident.

> **Note**
> 
> The rule that prevents most shell bugs fits in one line: put double quotes around every `$variable` and every `$(command)`, unless you can explain why it must be bare.

---

## 4. Building and Measuring Strings

#### Joining strings

Bash has no join operator. You place strings next to each other, and use braces when a variable name touches other text.

```bash
service="payments"
env="prod"
name="${service}-${env}"
echo "$service_backup.tar.gz"
echo "${service}_backup.tar.gz"
log="started"
log+=", archived"
log+=", uploaded"
echo "$name"
echo "$log"
```

*`+=` appends to an existing string. Without braces, Bash reads `$service_backup` as one variable name.*

```plaintext
.tar.gz
payments_backup.tar.gz
payments-prod
started, archived, uploaded
```

The first line is the classic trap. There is no variable called `service_backup`, so it expands to nothing and you get `.tar.gz`. With `set -u` turned on, Bash stops with an "unbound variable" error instead, which is much easier to spot.

#### Length and slices

```bash
commit="9f3c2a17b8e44d0c"
echo "${#commit}"
echo "${commit:0:7}"
echo "${commit: -4}"
```

*`${#var}` is the length. `${var:offset:length}` takes a slice, counting from 0.*

```plaintext
16
9f3c2a1
4d0c
```

Notice the space in `${commit: -4}`. Without it, `${commit:-4}` means "use 4 if commit is empty", a completely different feature, and it prints the whole hash. Short commit hashes for image tags and release notes are a common daily use of slicing.

---

## 5. Comparing Strings and Reading Text

#### Comparing

```bash
branch="release/2026.11"
if [[ $branch == release/* ]]; then
  echo "release branch"
fi
if [[ $branch == "release/*" ]]; then
  echo "never printed"
fi
if [[ -z "${SLACK_WEBHOOK:-}" ]]; then
  echo "SLACK_WEBHOOK is empty" >&2
fi
```

*Inside `[[ ]]` an unquoted right side is a pattern and a quoted right side is literal text. `-z` is true for an empty string and `-n` for a non empty one.*

```plaintext
release branch
SLACK_WEBHOOK is empty
```

`[[ ]]` does not word split variables, so `$branch` on the left is safe without quotes. The older `[ ]` does split them, so quote everything there. When in doubt, quote.

#### Capturing command output

`$(command)` runs a command and returns its output as a string, with all trailing newlines removed. Wrap it in double quotes like any variable: `host="$(hostname)"`.

#### Reading lines safely

```bash
while IFS= read -r line; do
  printf '<%s>\n' "$line"
done < folders.txt
```

*`IFS=` keeps leading and trailing spaces. `-r` stops backslashes from being treated as escapes.*

For a `folders.txt` holding `  Invoices March` and `C:\temp`, this prints `<  Invoices March>` and `<C:\temp>` exactly. Drop `-r` and the backslash disappears. Drop `IFS=` and the leading spaces vanish.

A **here string** feeds a variable to a command's standard input without `echo` and a pipe: `grep -c ERROR <<< "$log_text"` counts matching lines in a string you already hold.

---

## 6. Strings That Leave Your Script

Strings often go to another program that has its own rules: a JSON API, a config file or an email. That is where hand built strings break.

![Decision about quoting from top to bottom. A yellow decision node asks what does the text need. Three white options: single quotes, exact text where nothing expands. Double quotes, where variables and command substitution expand. ANSI C quotes, where tab and newline escapes work. All three lead to a black node, never a bare variable, quote every expansion.](../images/scripting-strings/1796034143989-141118673.png)

*Pick the quote by what the text needs, then quote every expansion.*

#### JSON for webhooks and APIs

```bash
msg='Archive failed for "Invoices March" on web-02'
curl -fsS -X POST -H 'Content-Type: application/json' \
  -d "{\"text\": \"$msg\"}" "$SLACK_WEBHOOK"

payload="$(jq -cn --arg text "$msg" '{text: $text}')"
echo "$payload"
curl -fsS -X POST -H 'Content-Type: application/json' \
  -d "$payload" "$SLACK_WEBHOOK"
```

*The first call builds JSON by hand and breaks on the double quotes inside the message. The second lets `jq --arg` escape everything.*

Slack rejects the first call with HTTP 400 and the body `invalid_payload`. Because of `-f`, curl exits non zero, so a `set -e` script stops instead of carrying on silently. The `jq` version prints a safe payload and Slack answers `ok`.

```plaintext
curl: (22) The requested URL returned error: 400
{"text":"Archive failed for \"Invoices March\" on web-02"}
ok
```

#### Multi line text with a heredoc

```bash
cat > /tmp/archive-report.txt <<EOF
Archive report for $(hostname)
Folder: $dir
Date: $(date +%F)
EOF
```

*With `<<EOF` variables expand. Write `<<'EOF'` to keep the text exactly as typed, which is what you want when writing a script or config that contains `$` signs.*

Prefer `printf` over `echo` for anything that may start with a dash or contain backslashes. `echo` behaves differently across shells, while `printf '%s\n' "$value"` always prints the value as is.

---

## 7. Charvi's Archive Script, Rewritten

Here is the original job, with the lines shellcheck flags.

```bash
#!/bin/bash
src=/data/uploads
dest=/data/archive
for dir in $(find $src -mindepth 1 -maxdepth 1 -type d -mtime +30); do
  name=$(basename $dir)
  tar -czf $dest/$name.tar.gz $dir
  rm -rf $dir
done
curl -X POST -d "{\"text\": \"Archived old folders on $(hostname)\"}" $SLACK_WEBHOOK
```

*The `for` loop splits find's output on spaces before any line even runs.*

```plaintext
In old.sh line 4:
for dir in $(find $src -mindepth 1 -maxdepth 1 -type d -mtime +30); do
           ^-- SC2044 (warning): For loops over find output are fragile. Use find -exec or a while read loop.

In old.sh line 7:
  rm -rf $dir
         ^--^ SC2086 (info): Double quote to prevent globbing and word splitting.
```

Charvi fixed it in this order:

1. **Read names safely:** `find ... -print0` separates names with a null byte, and `read -r -d ''` reads up to each null, so spaces and even newlines in names survive.
2. **Quote every expansion:** `"$dir"`, `"$(basename "$dir")"` and `"$archive"`.
3. **Use braces when joining:** `"${dest_root}/${name}_${stamp}.tar.gz"`.
4. **Fail early:** `set -euo pipefail`, so `rm` never runs if `tar` failed, and `${SLACK_WEBHOOK:?}` stops the script if the webhook is missing.
5. **Add `--` before paths:** a folder name starting with a dash can no longer be read as an option.
6. **Build JSON with jq:** no hand escaped quotes.
7. **Gate it in CI:** run `shellcheck` on every pull request that touches a script.

```bash
#!/usr/bin/env bash
set -euo pipefail

src_root="/data/uploads"
dest_root="/data/archive"
stamp="$(date +%F)"
webhook="${SLACK_WEBHOOK:?SLACK_WEBHOOK is not set}"
count=0

while IFS= read -r -d '' dir; do
  name="$(basename "$dir")"
  archive="${dest_root}/${name}_${stamp}.tar.gz"
  tar -czf "$archive" -C "$src_root" -- "$name"
  rm -rf -- "$dir"
  printf 'archived [%s] to [%s]\n' "$name" "$archive"
  count=$((count + 1))
done < <(find "$src_root" -mindepth 1 -maxdepth 1 -type d -mtime +30 -print0)

msg="Archived ${count} folders on $(hostname) for ${stamp}"
payload="$(jq -cn --arg text "$msg" '{text: $text}')"
curl -fsS -X POST -H 'Content-Type: application/json' -d "$payload" "$webhook"
```

*archive-uploads.sh, which passes shellcheck with no warnings.*

On the file server, a dry run against a copy of the data printed this. The last line is Slack's reply.

```plaintext
archived [Invoices March] to [/data/archive/Invoices March_2026-11-30.tar.gz]
archived [GST Returns Q2] to [/data/archive/GST Returns Q2_2026-11-30.tar.gz]
ok
```

> 💡 **What changed**
> 
> The tools stayed the same: find, tar, rm and curl. What changed was that every string kept its shape from the moment it was read to the moment it reached a command. The live Invoices folder has not been touched since, and the job has archived folders with spaces, brackets and Hindi names without a single surprise.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: quoting is about how Bash splits and expands text, not about style, and a missing pair of quotes can delete data.
- Reality: double quotes are the safe default; single quotes are for text that must not expand.
- Reality: [[ ]] protects variables from splitting, but the right side of == is still a pattern unless quoted.
- Reality: jq or a real language should build JSON; hand escaped strings break on the first quote.

**❌ Cons**

- Myth: quotes only matter for file names with spaces, so you can skip them most of the time.
- Myth: single and double quotes do the same thing in Bash, just like in some other languages.
- Myth: once you use [[ ]], quoting no longer matters anywhere inside it.
- Myth: building a JSON body with escaped quotes in a string is good enough for alerts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving $var or $(cmd) unquoted | Values split on spaces and * expands to file names | Write "$var" and "$(cmd)" every time |
| Looping with for over $(find ...) or $(ls) | Names with spaces become several items | Use find -print0 with while IFS= read -r -d '' |
| Writing $name_backup | Bash looks for a variable called name_backup | Write ${name}_backup |
| Using single quotes around a variable | The literal text $env_name is printed | Use double quotes when something must expand |
| Writing ${var:-4} for the last 4 characters | It becomes a default value, not a slice | Add the space: ${var: -4} |
| Reading lines with plain read | Backslashes and leading spaces are lost | Use IFS= read -r line |

---

## 10. Interview Questions on This Topic

String handling questions come up in almost every shell scripting round, often as a "what does this print" puzzle.

| Question | What a strong answer includes |
|---|---|
| Difference between single and double quotes? | Single keeps text literal; double expands $var, $( ) and backticks but stops splitting and globbing |
| Why should you quote "$var"? | Word splitting on IFS and glob expansion, with an rm -rf or file path example |
| How do you get a string's length or a substring? | ${#var} and ${var:offset:length}, plus the space in ${var: -4} |
| How do you loop over file names safely? | find -print0 with while IFS= read -r -d '', or find -exec |
| How do you send a variable inside JSON from a script? | jq -n --arg, never hand escaped quotes |

#### A weak answer and a strong one

> Double quotes let variables work and single quotes don't. I usually add quotes when there is a space in the value.

> Single quotes keep text exactly as typed. Double quotes still expand variables and command substitution, but they stop word splitting and globbing, which is why I quote every expansion by default. An unquoted $dir holding "Invoices March" becomes two arguments, and with rm -rf that deletes the wrong folder. I run shellcheck in CI to catch SC2086 before it reaches a server.

The strong answer explains the mechanism, gives a concrete failure and names a way to prevent it on a team, which is exactly what interviewers probe next.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL or a free tier cloud instance.

- **Create test folders:** `mkdir -p lab/'Invoices March' lab/Invoices lab/'-rf'` and `cd lab`.
- **See the split:** set `dir="Invoices March"`, then compare `printf '[%s]\n' $dir` with `printf '[%s]\n' "$dir"`.
- **Loop safely:** run `find . -mindepth 1 -type d -print0 | while IFS= read -r -d '' d; do printf '[%s]\n' "$d"; done` and confirm all three names print whole.
- **Slice a hash:** print `${#h}`, `${h:0:7}` and `${h: -4}` for `h="$(git rev-parse HEAD)"` in any Git repo.
- **Lint:** install shellcheck with `sudo apt install shellcheck`, save Charvi's old script and read every warning it prints.

---

## 12. Key Takeaways

- Bash stores variables as text, so almost everything in a script is a string.
- Single quotes keep text literal, double quotes expand variables and $( ), and $'...' turns escapes into real characters.
- Unquoted expansions go through word splitting and globbing; quote every $var and $(cmd).
- Use ${var} when joining, ${#var} for length and ${var:offset:length} for slices.
- Read lines with IFS= read -r, loop over files with find -print0, and build JSON with jq.
- Next up is **Numbers**, which shows when Bash treats a string as an integer, why decimals need other tools and how to validate numeric input.
