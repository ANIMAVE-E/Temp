# Reading Files

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-reading-files

Ved was a DevOps engineer at an edtech company in Kochi. On a Tuesday morning a critical OpenSSH security update came out, and the security team asked for all 120 Ubuntu servers to be patched by evening. The server list already lived in `servers.txt`, one hostname per line, and a teammate had added the two newest hosts to it from a Windows laptop the week before. Ved wrote a six line loop that read the file and ran the upgrade over SSH on each host.

The script printed `patching web-001`, then `all servers patched`, and finished in about 20 seconds. Ved closed the ticket. Nine days later the company's monthly vulnerability scan flagged 119 servers as still vulnerable. Only `web-001` had been patched. The team spent a Saturday patching everything under pressure. Even then `web-119` failed with `Could not resolve hostname` although the name looked perfectly fine, and `web-120` was silently skipped.

Nothing was wrong with SSH or apt. Every problem came from how the script **read the file**.

![Map of this topic. A black header node, Reading Files, points to six parts in a dashed box. Quick looks, cat, head, tail and wc. Fields and whole files, IFS, mapfile and dollar sign less than file. The safe loop, while IFS= read -r. Reading at work, Ved's 120 server patch. Edge cases, the last line and CRLF endings. And interview questions, what they really ask.](../images/scripting-reading-files/1796026159786-191183331.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Reading a File Means in a Script

> 💡 **In one line**
> 
> Reading a file in a script means feeding its contents into commands or a loop, most often one line at a time with `while IFS= read -r line; do ...; done < file`, so each line can be checked, split and acted on.

Scripts read files all the time: lists of servers, config values, CSV exports, log files, `/etc/passwd`, version files written by a build. The goal is always the same. Get each line exactly as it is in the file, with spaces and backslashes intact, and without skipping any line.

That sounds simple, and the basic loop is short. But a handful of small details decide whether the loop reads 120 lines or 1, and whether `web-119` is really `web-119` or `web-119` plus an invisible character.

---

## 2. Quick Ways to Look Inside a File

Before writing a loop, look at the file. These commands do not change anything.

| Command | What it shows | When to use it |
|---|---|---|
| `cat servers.txt` | The whole file | Small files |
| `head -n 5 servers.txt` | The first 5 lines | Checking the format of a big file |
| `tail -n 50 /var/log/nginx/error.log` | The last 50 lines | Recent log entries |
| `tail -f /var/log/syslog` | New lines as they arrive | Watching a live log |
| `less big.log` | A scrollable view, search with / | Huge files |
| `wc -l servers.txt` | Number of newline characters | Counting lines |
| `file servers.txt` | Text type and line endings | Spotting Windows files |

Ved should have started with the last two. On the server list, they printed this:

```bash
wc -l servers.txt
file servers.txt
```

```plaintext
119 servers.txt
servers.txt: ASCII text, with CRLF, LF line terminators
```

Two warnings in two lines. The file has 120 hostnames but `wc -l` counts newline characters, so 119 means the last line has no newline at the end. And *CRLF, LF line terminators* means some lines were saved on Windows and some on Linux.

---

## 3. The Safe Line by Line Loop

This is the pattern to memorise. Every part of it has a job.

```bash
while IFS= read -r host; do
  printf 'host: %s\n' "$host"
done < servers.txt
```

*The file goes in at the end of the loop with `<`, not through `cat`.*

- **`done < servers.txt`:** opens the file once and makes it the input of the whole loop. No extra process, and the loop runs in the current shell, so counters keep their values.
- **`read`:** takes one line from that input, removes the newline and stores it in `host`. At the end of the file it returns status 1 and the loop stops.
- **`IFS=`:** sets the field separator to nothing for this one `read`, so leading and trailing spaces are kept.
- **`-r`:** keeps backslashes as normal characters instead of treating them as escapes.

![Flow of a while read loop. done less than servers.txt makes the file the loop's input. read takes one line, shown in yellow: the newline is removed and the text is kept. If it got a line, the loop body runs and uses the variable host, then goes back to read for the next line. At the end of the file, read returns status 1 and the loop ends, shown in black.](../images/scripting-reading-files/1796026161924-903741805.png)

*read is called once per line until it hits the end of the file.*

Here is why `IFS=` and `-r` matter. A config file holds a Windows share path with two leading spaces.

```bash
while read line; do printf '[%s]\n' "$line"; done < share.txt
while IFS= read -r line; do printf '[%s]\n' "$line"; done < share.txt
```

```plaintext
[\fs01backupsnightly]
[  \\fs01\backups\nightly]
```

*The first loop lost the spaces and three backslashes. The second kept the line exactly.*

> **Note**
> 
> Avoid `for host in $(cat servers.txt)`. It splits on every space and tab, not on lines, and it expands wildcards like `*` against files in the current folder. It works on a neat list until the day it does not.

---

## 4. Edge Cases: The Last Line and Windows Endings

#### A last line without a newline

`read` returns status 1 when it reaches the end of the file, even if it has just read some text. A plain loop therefore drops a final line that has no newline. One extra check fixes it.

```bash
while IFS= read -r host || [[ -n "$host" ]]; do
  printf '%s\n' "$host"
done < servers.txt
```

*If `read` fails but `host` is not empty, there was a last line without a newline, so run the body once more.*

#### CRLF line endings

Windows ends lines with two characters, `\r\n`. Linux uses only `\n`. `read` strips the `\n` and leaves the `\r`, so `host` becomes `web-119\r`. It prints like a normal name, but DNS has never heard of it. You can see the hidden character with `od -c`, which prints every byte. Here are the last 32 bytes of Ved's file:

```bash
tail -c 32 servers.txt | od -c
```

```plaintext
0000000    w   e   b   -   1   1   7  \n   w   e   b   -   1   1   8  \n
0000020    w   e   b   -   1   1   9  \r  \n   w   e   b   -   1   2   0
0000040
```

*`web-119` ends in `\r \n`, and `web-120` has no newline at all.*

Fix it once with `dos2unix servers.txt` or `sed -i 's/\r$//' servers.txt`, or strip it inside the loop with `host="${host%$'\r'}"` so the script works whatever editor touched the file.

---

## 5. Splitting Lines into Fields

Set `IFS` to a separator and give `read` several variable names. Each field lands in its own variable, and the last variable gets whatever is left. Use `_` for fields you do not need.

```bash
while IFS=: read -r user _ uid _ _ home shell; do
  printf '%-8s uid=%-5s home=%-14s shell=%s\n' "$user" "$uid" "$home" "$shell"
done < <(grep -E '^(root|deploy):' /etc/passwd)
```

*Fields in `/etc/passwd` are separated by colons.*

On an Ubuntu 24.04 server with a `deploy` user, the output looks like this; your users will differ.

```plaintext
root     uid=0     home=/root          shell=/bin/bash
deploy   uid=1001  home=/home/deploy   shell=/bin/bash
```

Most real files also have comments and blank lines. Skip them at the top of the loop with `[[ -z "$line" || "$line" == \#* ]] && continue`. For real CSV with quoted commas, use a proper tool such as Python's `csv` module, because `IFS=,` cannot handle quotes.

---

## 6. Reading a Whole File at Once

Sometimes you want the whole file, not a loop.

```bash
version="$(< VERSION)"
mapfile -t hosts < servers.txt
printf '%s hosts, first is %s\n' "${#hosts[@]}" "${hosts[0]}"
```

*`$(< file)` reads a file without starting `cat`. `mapfile` (also called `readarray`) needs bash 4 or newer.*

```plaintext
120 hosts, first is web-001
```

- **`$(< file)`:** good for small values like a version number or a token file. Trailing newlines are removed.
- **`mapfile -t`:** loads every line into an array, with `-t` removing the newlines. Handy when you need the count or random access.
- **The while loop:** still the best choice for big files, because it never holds the whole file in memory.

---

## 7. Ved's Patch Script, Fixed Properly

Here is the original loop. ShellCheck flags it immediately.

```bash
#!/usr/bin/env bash
while read host; do
  echo "patching $host"
  ssh "deploy@$host" 'sudo apt-get update -qq && sudo apt-get install -y --only-upgrade openssh-server'
done < servers.txt
echo "all servers patched"
```

```plaintext
In patch.sh line 2:
while read host; do
^-- SC2095 (info): ssh may swallow stdin, preventing this loop from working properly.
      ^--^ SC2162 (info): read without -r will mangle backslashes.


In patch.sh line 4:
  ssh "deploy@$host" 'sudo apt-get update -qq && sudo apt-get install -y --only-upgrade openssh-server'
  ^-- SC2095 (warning): Use ssh -n to prevent ssh from swallowing stdin.
```

*Output of `shellcheck patch.sh`, trimmed.*

SC2095 is the big one. Every command inside the loop shares the loop's input, which is `servers.txt`. `ssh` reads its input so it can forward it to the remote command, and it swallowed the remaining 119 lines in one go. The next `read` found the end of the file and the loop quietly ended.

![How ssh ate the server list, in two rows. First row: the loop input is servers.txt with 120 lines, read takes web-001, then ssh starts and shares the same input, shown in yellow. Second row: ssh reads the other 119 lines, shown in yellow, then read hits the end of the file and the loop stops after 1 server, shown in black.](../images/scripting-reading-files/1796026162686-856455928.png)

*Any command inside the loop that reads its input can drain the file.*

The fixed script handles every problem from this lesson.

```bash
#!/usr/bin/env bash
set -uo pipefail

readonly HOSTS_FILE="${1:-servers.txt}"
readonly PATCH_CMD='sudo apt-get update -qq && sudo apt-get install -y -qq --only-upgrade openssh-server'
ok=0
failed=0

if [[ ! -r "$HOSTS_FILE" ]]; then
  echo "cannot read $HOSTS_FILE" >&2
  exit 1
fi

while IFS= read -r host || [[ -n "$host" ]]; do
  host="${host%$'\r'}"
  [[ -z "$host" || "$host" == \#* ]] && continue
  if ssh -n -o BatchMode=yes -o ConnectTimeout=5 "deploy@${host}" "$PATCH_CMD"; then
    echo "patched $host"
    ok=$((ok + 1))
  else
    echo "FAILED $host" >&2
    failed=$((failed + 1))
  fi
done < "$HOSTS_FILE"

echo "done: ${ok} patched, ${failed} failed"
(( failed == 0 ))
```

1. **Check the file first:** `[[ -r ]]` stops early with a clear message if the list is missing or unreadable.
2. **Read lines safely:** `IFS= read -r` keeps each line exactly, and `|| [[ -n "$host" ]]` keeps the last one.
3. **Strip Windows endings:** `${host%$'\r'}` removes a trailing carriage return if there is one.
4. **Skip noise:** blank lines and `#` comments are ignored.
5. **Protect the input:** `ssh -n` gives ssh an empty input, and `BatchMode=yes` fails fast instead of waiting for a password.
6. **Count and report:** the final line exits 1 if any host failed, so nobody closes a ticket on a partial run.

The real run on all 120 hosts took about 14 minutes. The middle of the output is trimmed here.

```plaintext
patched web-001
patched web-002
patched web-003
...
FAILED web-087
...
patched web-120
done: 119 patched, 1 failed
```

`web-087` was powered off for a disk replacement, and it was patched the next morning. The following scan came back clean.

> 💡 **What changed**
> 
> Ved did not need a new tool. The fixed script is still a while loop over a text file. What changed was respecting the details: read lines exactly, never let another command share the loop's input, and treat a file from another machine as untrusted until its endings are checked.

---

## 8. Common Myths

**✅ Pros**

- Reality: wc -l counts newline characters, so a missing final newline makes it one short.
- Reality: a command inside the loop can read the loop's input; ssh, ffmpeg and some database clients often do.
- Reality: for x in $(cat file) splits on spaces and expands wildcards, so it is not a line reader.
- Reality: a file edited on Windows can look perfect and still carry a hidden carriage return on every line.

**❌ Cons**

- Myth: wc -l always shows exactly how many lines a file has.
- Myth: only read can take input from the file inside a while read loop.
- Myth: for line in $(cat file) is a simpler way to read a file line by line.
- Myth: if a hostname prints correctly, it must be correct.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| `read` without `-r` | Backslashes disappear from paths | Always use `read -r` |
| No `IFS=` | Leading and trailing spaces are lost | Write `IFS= read -r line` |
| `ssh` inside the loop | The loop stops after the first host | Use `ssh -n` or `< /dev/null` |
| Ignoring the last line | The final host is never processed | Add `\|\| [[ -n "$line" ]]` |
| Trusting files from Windows | Names end in a hidden `\r` | Run `file`, then strip `\r` |

---

## 10. Interview Questions on This Topic

Reading files is a favourite scripting question because the short answer hides several traps.

| Question | What a strong answer includes |
|---|---|
| How do you read a file line by line in bash? | `while IFS= read -r line; do ...; done < file` and what each part does |
| Why use `-r` and `IFS=`? | Keep backslashes and keep leading or trailing spaces |
| Your loop over a host list stops after one host. Why? | A command like ssh reads stdin; use `ssh -n` or redirect from `/dev/null` |
| Why is `for line in $(cat file)` wrong? | Word splitting on spaces and wildcard expansion |
| A hostname from a file fails DNS but looks right. What do you check? | CRLF endings with `file` or `od -c`, strip the `\r` |

#### A weak answer and a strong one

> I would use cat file and loop over it with a for loop, then do whatever I need with each line.

> I use while IFS= read -r line with the file redirected into done, which keeps spaces and backslashes and runs in the current shell. I add || [[ -n $line ]] so a last line without a newline is not lost, strip a trailing carriage return for files from Windows, and use ssh -n inside the loop so ssh cannot eat the remaining lines. I learned that last one when a patch run stopped after one of 120 servers.

The second answer gives the exact pattern, explains each part and names the traps from real experience.

---

## 11. Try This Today

This takes about 20 minutes on any Linux machine, WSL or the free Google Cloud Shell.

- **Step 1:** create a test file with `printf 'web-001\r\nweb-002\r\n  web-003\nweb-004' > hosts.txt`.
- **Step 2:** run `wc -l hosts.txt`, `file hosts.txt` and `od -c hosts.txt`, and explain each result.
- **Step 3:** read it with a plain `while read line` loop, printing `[$line]`, and note what is missing or wrong.
- **Step 4:** switch to the safe loop from section 7, with the last line check and `\r` stripping, and confirm all four names print cleanly.
- **Step 5:** add `ssh localhost true` without `-n` inside the loop and watch it stop early, then add `-n`.

---

## 12. Key Takeaways

- Use `while IFS= read -r line; do ...; done < file` to read a file line by line exactly as written.
- Add `|| [[ -n "$line" ]]` to keep a last line that has no newline.
- Check files from other machines with `file` and strip `\r` before trusting them.
- Commands like `ssh` share the loop's input; use `ssh -n` so they cannot drain it.
- Split fields with `IFS=:` and several variables, and read small files whole with `$(< file)` or `mapfile`.
- Next up is **Writing Files**, which covers redirects, appending, here documents and writing files safely so a half written config never goes live.
