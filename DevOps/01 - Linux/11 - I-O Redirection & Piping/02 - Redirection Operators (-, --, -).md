# Redirection Operators (>, >>, <)

*Linux › I/O Redirection & Piping*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-redirection-operators

Lakshmi was a cloud engineer at an edtech company in Chennai. A new teammate, Arun, joined on a Monday and needed SSH access to the 14 servers behind the course video platform. Lakshmi had done this many times by hand. This time, to save effort, Lakshmi wrote a quick loop that connected to each server and ran `echo '<Arun's key>' > ~/.ssh/authorized_keys`.

The loop finished in 20 seconds. Ten minutes later the CI pipeline failed with `Permission denied (publickey)`, and six engineers found they could not log in anywhere. The single `>` had replaced each `authorized_keys` file with just one line, wiping the deploy key and every other teammate's key on all 14 servers. Releases were blocked for 90 minutes while the team got back in through AWS Systems Manager Session Manager and restored the keys from their Git repository. The right operator was `>>`, one extra character.

![Map of this topic. At the top is Redirection Operators. Below it are six parts in two rows. First row: overwrite with the greater than sign, the file is emptied first. Append with two greater than signs, for logs and config lines. Input with the less than sign, files and here documents. Second row: redirecting errors with 2 greater than, 2 greater than ampersand 1 and ampersand greater than. Safety nets: noclobber, sudo and truncate. And interview questions, what they really ask.](../images/linux-redirection-operators/1796022023208-933501360.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Redirection Is

> 💡 **In one line**
> 
> Redirection is the shell rewiring a command's stdin, stdout or stderr to a file before the command starts, using operators like > to overwrite, >> to append and < to read.

In the last topic you saw that every process starts with descriptors 0, 1 and 2 pointing at the terminal. Redirection changes where they point. The important part is **who** does it: the shell, not the command. When you type `sort data.txt > out.txt`, bash opens `out.txt`, connects descriptor 1 to it and only then starts `sort`. The `sort` program has no idea a file is involved.

![How the shell handles sort data.txt greater than out.txt. Top row from left to right: you type the command. The shell opens out.txt and empties it, highlighted in yellow. The shell points fd 1 at out.txt. Bottom row: sort starts and writes to fd 1 as usual. Finally out.txt, in black, holds the sorted lines.](../images/linux-redirection-operators/1796022023866-585583682.png)

*The file is opened, and emptied, before the command even starts.*

That order explains the most famous redirection trap. `sort data.txt > data.txt` leaves you with an empty file, because the shell empties `data.txt` before `sort` gets to read it.

---

## 2. Writing and Overwriting With >

A single `>` sends stdout to a file. If the file does not exist, it is created. If it exists, it is **truncated to zero bytes first** and then written. The commands below were run on an Ubuntu 24.04 server; your sizes will differ.

```bash
df -h / > disk-report.txt
cat disk-report.txt
uptime > disk-report.txt
cat disk-report.txt
```

*The second redirect replaces the first report completely.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        29G  8.4G   21G  29% /
 11:42:05 up 12 days,  3:18,  1 user,  load average: 0.08, 0.05, 0.01
```

`>` on its own is short for `1>`. Errors still go to the terminal. A redirect with no command at all, `> file`, simply creates or empties a file, which is why you will see `: > app.log` used to clear a log.

---

## 3. Appending With >>

`>>` opens the file in append mode. Existing content stays, and new lines go at the end. This is what you want for logs, history files and any file that holds a list, like `authorized_keys` or `/etc/hosts`.

```bash
echo "$(date '+%F %T') deploy v2.4.1 started" >> deploy.log
echo "$(date '+%F %T') deploy v2.4.1 finished" >> deploy.log
cat deploy.log
```

```plaintext
2026-11-30 11:45:10 deploy v2.4.1 started
2026-11-30 11:47:52 deploy v2.4.1 finished
```

In a crontab, `>>` keeps a running history of every run instead of only the last one.

```plaintext
*/5 * * * * /opt/scripts/health-check.sh >> /var/log/health-check.log 2>&1
```

*A crontab line: append both stdout and stderr of every run to one log file.*

---

## 4. Feeding a File Into stdin With <

`<` connects a file to descriptor 0. The command reads the file as if you were typing it. Compare these two ways of counting lines.

```bash
wc -l /etc/passwd
wc -l < /etc/passwd
```

```plaintext
34 /etc/passwd
34
```

*With < the shell opens the file, so wc never learns its name and prints only the number.*

You meet `<` most often when loading data into tools that read stdin, like `mysql orders < backup.sql` to restore a database dump, or a `while read` loop that walks through a list of servers.

#### Here documents and here strings

A **here document**, written `<<EOF`, feeds several lines typed inside the script into stdin until a line that says `EOF`. Combined with `cat >`, it is the standard way to write a small config file from a script.

```bash
cat > app.env <<EOF
APP_ENV=production
APP_HOST=$(hostname)
EOF
cat app.env
```

*Variables and $( ) are expanded. Quote the marker, as in <<'EOF', to keep the text exactly as written.*

```plaintext
APP_ENV=production
APP_HOST=web-01
```

A **here string**, `<<<`, feeds one string. `wc -w <<< "one two three"` prints 3.

---

## 5. Redirecting stderr and Combining Streams

Put a descriptor number in front of the operator to move a different stream. `2>` moves stderr, and `2>&1` means "make descriptor 2 point wherever descriptor 1 points right now".

```bash
find / -name '*.conf' 2> /dev/null | head -3
./backup.sh > backup.log 2>&1
./backup.sh &> backup.log
```

*Hide permission errors from find, then two ways to save both streams of a script to one file.*

`/dev/null` is a special file that throws away everything written to it. `&>` is bash shorthand for `> file 2>&1`. It does not work the same way in plain `sh`, which matters because cron runs jobs with `/bin/sh`, which is dash on Ubuntu. There, `cmd &> file` runs the command in the background and empties the file. Use `> file 2>&1` in crontabs and scripts that must be portable.

#### Order matters

Redirections are processed from left to right, and `2>&1` copies where descriptor 1 points at that moment.

![Two side by side boxes. Left: cmd greater than app.log 2 greater than ampersand 1, read left to right. Step 1, fd 1 goes to app.log. Step 2, fd 2 copies fd 1. Result in yellow: both streams in app.log. Right: cmd 2 greater than ampersand 1 greater than app.log, read left to right. Step 1, fd 2 copies fd 1, which is still the terminal. Step 2, fd 1 goes to app.log. Result in grey: errors still on screen.](../images/linux-redirection-operators/1796022024557-496264578.png)

*Same operators, different order, different result.*

| Operator | What it does | Typical use |
|---|---|---|
| > file | stdout to file, truncating it first | Fresh reports, generated config |
| >> file | stdout appended to file | Logs, adding lines to lists |
| < file | file becomes stdin | Loading SQL dumps, while read loops |
| 2> file | stderr to file | Separate error log |
| 2>> file | stderr appended to file | Error history across runs |
| > file 2>&1 | both streams to one file | Cron jobs, portable scripts |
| &> file | both streams to one file, bash only | Interactive bash |
| <<EOF | here document into stdin | Writing config from scripts |
| >\| file | overwrite even when noclobber is on | Deliberate overwrite |

Inside a script, `exec >> /var/log/deploy.log 2>&1` on its own line redirects everything the rest of the script prints, with no need to add operators to every command.

---

## 6. Safety Nets: noclobber, sudo and Truncating

#### Turn on noclobber

With `set -o noclobber`, bash refuses to overwrite an existing file with `>`. Appending still works, and `>|` overwrites when you really mean it.

```bash
set -o noclobber
echo "test" > deploy.log
echo "test" >| deploy.log
```

```plaintext
bash: deploy.log: cannot overwrite existing file
```

*Only the first echo fails. The >| on the last line overwrites on purpose.*

#### sudo does not cover the redirect

This fails even though it starts with sudo, because the redirect is done by your own shell, which runs as you, before sudo even starts.

```bash
sudo echo "vm.swappiness=10" > /etc/sysctl.d/99-swap.conf
echo "vm.swappiness=10" | sudo tee /etc/sysctl.d/99-swap.conf > /dev/null
```

*The first line fails. The second lets tee, running as root, open the file.*

```plaintext
bash: /etc/sysctl.d/99-swap.conf: Permission denied
```

#### Emptying a log that is still open

Deleting a log that an app still has open does not free disk space until the app closes it. Truncating keeps the same file and frees the space at once: `sudo truncate -s 0 /var/log/app/app.log`.

> **Note**
> 
> A redirect happens before the command runs, as the user running your shell. If the file is wrong, protected or emptied, it was the shell that did it, not the command.

---

## 7. Lakshmi's Keys, Fixed Properly

After restoring access, Lakshmi rewrote the key script so the same mistake could not happen again, then tested it on a single staging server before touching production.

1. **Use append:** `>>` adds the key and keeps every existing line.
2. **Make it safe to rerun:** `grep -qxF` checks if the exact key is already there before appending.
3. **Read hosts with <:** the loop reads `hosts.txt` through stdin.
4. **Stop ssh eating the list:** `ssh -n` points ssh's own stdin at `/dev/null`, otherwise ssh swallows the rest of `hosts.txt` and the loop stops after one server.
5. **Log both streams:** the whole run is appended to a log with `>> ... 2>&1`.
6. **Test small first:** run against a file with one staging host, check access, then run for all 14.

```bash
#!/usr/bin/env bash
set -euo pipefail

key=$(cat new-key.pub)

while read -r host; do
  ssh -n "$host" "grep -qxF '$key' ~/.ssh/authorized_keys || echo '$key' >> ~/.ssh/authorized_keys"
  echo "$host done"
done < hosts.txt
```

*add-key.sh. Run it as ./add-key.sh >> add-key.log 2>&1*

```plaintext
web-01 done
web-02 done
web-03 done
...
worker-14 done
```

*The end of add-key.log after a run against all 14 hosts.*

> 💡 **Why the loop needed ssh -n**
> 
> Inside the loop, stdin is hosts.txt because of the < at the end. Every command in the loop inherits that stdin. ssh reads from stdin to forward it to the remote side, so without -n it quietly consumes the remaining host names. Redirection affects every command that inherits the stream, not just the one you were thinking of.

Arun's key went onto all 14 servers on the next try, the deploy key stayed where it was, and a second run changed nothing, which was exactly the point.

---

## 8. Common Myths

**✅ Pros**

- Reality: the shell sets up redirection; the command only sees open descriptors.
- Reality: > empties the file before the command runs, even if the command then fails.
- Reality: sudo covers the command, not the redirect your own shell performs.
- Reality: &> is a bash feature; use > file 2>&1 where sh may run the script.

**❌ Cons**

- Myth: commands like sort or echo handle the > themselves.
- Myth: if a command fails, the file you redirected into is left untouched.
- Myth: sudo echo text > file writes the file as root.
- Myth: &> works the same in every shell.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using > to add a line | The whole file is replaced, as with Lakshmi's keys | Use >> and check for duplicates first |
| sort file > file | The file is emptied before sort reads it | Write to a new file, then mv it into place |
| 2>&1 > file | Errors still go to the terminal | Write > file 2>&1 |
| &> in a crontab | Under sh the job goes to the background and the log is emptied | Use >> file 2>&1 |
| Deleting an open log file | Disk space is not freed | Truncate it with truncate -s 0 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Difference between > and >>? | Truncate and write versus append, and why that matters for lists and logs |
| What does 2>&1 mean? | Point descriptor 2 where descriptor 1 points now; order is left to right |
| Why does sudo echo x > /etc/file fail? | Your shell does the redirect as you; use sudo tee or sudo sh -c |
| What happens with sort f > f? | The shell truncates f first, so the result is empty |
| How do you discard output? | Redirect to /dev/null, for example 2>/dev/null for errors only |

#### A weak answer and a strong one

> > writes to a file and >> adds to it, and 2>&1 is for errors.

> The shell handles redirection before the command starts. > truncates the file and writes, >> appends, < feeds a file into stdin. 2>&1 points stderr wherever stdout points at that moment, so > log 2>&1 captures both but 2>&1 > log does not. I once saw a single > wipe authorized_keys on 14 servers, so for list files I append and check for duplicates first.

The second answer explains who does the work, gets the order rule right and shows the cost of a wrong operator.

---

## 11. Try This Today

On WSL, a Multipass VM or a free tier Ubuntu instance, in a practice folder, about 15 minutes.

- **Overwrite versus append:** run `date > t.txt` twice and `date >> t.txt` twice, and check with `cat t.txt` each time.
- **See the trap:** create a file with `printf 'b\na\n' > s.txt`, run `sort s.txt > s.txt` and look at what is left.
- **Order test:** run `ls /etc/hostname /nope > o.txt 2>&1`, then `ls /etc/hostname /nope 2>&1 > o.txt`, and compare the screen and the file.
- **Safety:** turn on `set -o noclobber` and try to overwrite `t.txt`, then use `>|`.

---

## 12. Key Takeaways

- The shell performs redirection before the command starts, as the user running the shell.
- > truncates then writes, >> appends, and < makes a file the command's stdin.
- 2> moves stderr, and > file 2>&1 sends both streams to one file; order matters.
- Use noclobber, sudo tee and truncate -s 0 to avoid the classic accidents.
- For files that hold lists, append and check for duplicates instead of overwriting.
- Next up is **Pipes (|)**, which connects one command's stdout straight into another command's stdin so you can build powerful one line tools.
