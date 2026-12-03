# cat

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-cat

Amaira had joined the SRE team of a food delivery company in Gurugram three months earlier. On a busy Friday evening the checkout service started failing for one city right after a config change. Orders were dropping at about 60 a minute. The new `.env` file had been pushed by a developer, and Amaira opened it with `cat`. Every line looked perfect: the Redis host, the port, the password. Yet the service logs kept saying *WRONGPASS invalid username-password pair*.

Things got worse before they got better. While searching for clues, Amaira ran `cat access.log` on a 4 GB file, and the SSH session flooded with text for seven minutes. By the time a senior engineer joined the call and typed one command, `cat -A .env`, about 2,300 orders had failed over 38 minutes. The fix took ten seconds once the hidden character was visible. This lesson is everything Amaira learnt about `cat` that night.

![Map of this topic. A black header node reads cat and points to six parts in a dashed box. Reading files, cat with dash n, dash b and dash s. Hidden characters, cat dash A shows caret M and caret I. Joining and creating, redirects, heredoc and tee. cat at work, Amaira's broken .env file. When not to use it, big logs and binaries. Interview questions, what they really ask.](../images/linux-cat/1796021739177-388048899.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What cat Does

> 💡 **In one line**
> 
> cat (short for concatenate) reads one or more files, or standard input, in order and writes their contents unchanged to standard output, which is your terminal unless you redirect it.

That is the whole job. `cat` does not page, search, edit or format. It simply streams bytes from its inputs to its output. Because the job is so small, it combines well with other tools: you can view a file, glue several files into one, or create a file from text you type.

On Linux you get the GNU coreutils version of `cat`. macOS ships the BSD version, which has fewer long options, so the flags in this lesson are the Linux ones.

---

## 2. Reading Files

The simplest use is to print a small file. These outputs are from an Ubuntu 24.04 server on AWS; your files may differ slightly.

```bash
cat /etc/hostname
cat -n /etc/hosts
```

*`-n` numbers every line, including blank ones.*

```plaintext
checkout-02
     1	127.0.0.1 localhost
     2	
     3	# The following lines are desirable for IPv6 capable hosts
     4	::1 ip6-localhost ip6-loopback
     5	fe00::0 ip6-localnet
     6	ff00::0 ip6-mcastprefix
     7	ff02::1 ip6-allnodes
     8	ff02::2 ip6-allrouters
     9	ff02::3 ip6-allhosts
```

Line numbers are handy when a tool reports an error on line 14 of a config file. Two related flags help with messy files.

- **cat -b:** numbers only the non blank lines, so the numbers match what you actually read.
- **cat -s:** squeezes many blank lines in a row into one, which helps with logs full of empty lines.
- **cat file1 file2:** prints the first file, then the second, with nothing in between. This is the "concatenate" part.

---

## 3. Seeing Hidden Characters

This is the flag that would have saved Amaira 38 minutes. Plain `cat` shows text the way your terminal draws it, so invisible characters stay invisible. `cat -A` makes them visible.

```bash
cat .env
cat -A .env
```

```plaintext
REDIS_HOST=redis.internal
REDIS_PORT=6379
REDIS_PASSWORD=Kx92pLm4
REDIS_HOST=redis.internal^M$
REDIS_PORT=6379^M$
REDIS_PASSWORD=Kx92pLm4^M$
```

Every line ends with `^M$`. The `$` marks the real end of the line, and `^M` is a carriage return. The file had been saved on Windows with CRLF line endings, so the app read the password as `Kx92pLm4` plus an invisible `\r`, and Redis rejected it.

| Flag | What it shows | Use it for |
|---|---|---|
| -A | Everything below at once (same as -vET) | Any file that looks right but behaves wrong |
| -E | A $ at the end of each line | Trailing spaces after a value |
| -T | Tabs as ^I | YAML files, where tabs are not allowed for indentation |
| -v | Other control characters, like ^M for a carriage return | Files copied from Windows or other tools |
| -n / -b | Line numbers, all lines or non blank only | Matching an error message to a line |
| -s | Repeated blank lines squeezed into one | Reading sparse logs |

---

## 4. Joining and Creating Files

`cat` reads its inputs in order and writes one continuous stream. Where that stream goes depends on what follows the command.

![How cat moves data. Top row: files, for example cat a.log b.log, and standard input, which can be the keyboard, a pipe or a heredoc. Both flow into cat, highlighted in yellow, which reads each input in order. cat writes to standard output, one continuous stream, shown in black. Bottom row shows three destinations: the terminal, which is the default. A file, where one arrow replaces and two arrows append. And the next command, through a pipe.](../images/linux-cat/1796021739772-534047128.png)

*cat never cares where data comes from or goes to. Redirects and pipes decide that.*

#### Join files

```bash
cat app-01.log app-02.log > all.log
cat late.log >> all.log
split -b 100M db-backup.tar.gz part_
cat part_* > db-backup.tar.gz
```

*`>` creates or overwrites the target. `>>` appends. The last two lines split a big archive for upload and join the pieces back, in alphabetical order.*

#### Create a file with a heredoc

A heredoc feeds several lines of text into a command. It is the standard way to write config files from scripts, cloud init user data and CI jobs.

```bash
cat <<EOF
Deployed by $USER on $(hostname)
EOF
cat <<'EOF'
Deployed by $USER on $(hostname)
EOF
```

*With a plain EOF marker, variables and commands are expanded. Quoting it as 'EOF' keeps the text exactly as written.*

```plaintext
Deployed by amaira on checkout-02
Deployed by $USER on $(hostname)
```

#### Writing to a root owned file

A common trap: `sudo cat  /etc/logrotate.d/checkout` fails with *Permission denied*. The `sudo` applies to `cat`, but the `>` redirect is done by your own unprivileged shell. Use `sudo tee` instead, which opens the file itself as root.

```bash
sudo tee /etc/logrotate.d/checkout > /dev/null <<'EOF'
/var/log/checkout/*.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
}
EOF
cat /etc/logrotate.d/checkout
```

*`tee` writes to the file and also to the screen, so `> /dev/null` hides the echo. Add `-a` to append.*

---

## 5. Pipelines, and When Not to Use cat

`cat` often starts a pipeline, but many tools read files directly. These two lines give the same answer, and the second one starts one process fewer.

```bash
cat access.log | grep ' 502 ' | wc -l
grep -c ' 502 ' access.log
```

```plaintext
1184
1184
```

Extra `cat` calls are harmless on small files, but in interviews and code reviews people notice them. Keep `cat` for when you really are joining files or need standard input.

#### Check before you cat

Printing a huge file floods your terminal and can freeze a slow SSH session, exactly what happened to Amaira. Check the size first.

```bash
ls -lh access.log
wc -l access.log
```

```plaintext
-rw-r--r-- 1 www-data adm 4.1G Nov 29 21:40 access.log
18734502 access.log
```

![Decision diagram. At the top, need to read a file, check size first with ls -lh, highlighted in yellow. It branches three ways: a small text file, use cat. A large or growing log, use less, head or tail -f. A compressed .gz file, use zcat or zless, shown in black.](../images/linux-cat/1796021740376-873625779.png)

*A two second size check saves a frozen terminal.*

| Command | What it does | Best for |
|---|---|---|
| cat | Prints whole files, in order | Small configs and short files |
| tac | Prints whole files, last line first | Seeing the newest lines of a short log first |
| less | Pages through a file and lets you search | Large files of any size |
| head / tail | First or last lines, 10 by default | Peeking at big logs; tail -f follows a live log |
| zcat | Prints a gzip compressed file | Rotated logs like syslog.2.gz |

> **Note**
> 
> Never cat a binary file such as a compiled program or an image. Its bytes can switch your terminal into a garbled state. If that happens, type reset and press Enter, even if you cannot see what you type.

---

## 6. cat in Everyday DevOps Work

Beyond config files, `cat` is the quickest way to read the many small text files Linux uses to describe itself and the services it runs.

```bash
cat /proc/loadavg
kubectl exec -it checkout-7d9f8b6c5-x2kqp -n shop -- cat /etc/resolv.conf
cat ~/.ssh/id_ed25519.pub
```

*Load averages from the kernel, DNS settings inside a running pod, and your public SSH key to paste into a server or GitHub.*

```plaintext
0.42 0.37 0.30 1/412 48211
search shop.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB7mJk3vQ9pYwX2cF8nLtR4sHd6uE1aZ0bKqVgTyNcPo amaira@laptop
```

- **/proc and /sys:** files here are generated by the kernel on the fly; cat is the standard way to read them.
- **Inside containers:** minimal images often lack less or vim, but almost always have cat.
- **Public keys only:** it is fine to cat a .pub key. Do not cat private keys or secrets into shared terminals or CI logs.

---

## 7. Amaira's Incident, Replayed Properly

A month later the same kind of change hit a different city. This time Amaira had the playbook ready and the fix took under four minutes.

1. **Check size, then read:** `ls -lh .env` shows a tiny file, so `cat -A .env` is safe.
2. **Spot the problem:** every line ends with `^M$`, so the values carry a carriage return.
3. **Fix it in place:** `sed -i 's/\r$//' .env` strips the carriage returns.
4. **Verify:** `cat -A .env` now shows lines ending in a plain `$`.
5. **Restart:** `sudo systemctl restart checkout`, then check the logs for a clean Redis connection.
6. **Prevent it:** add `*.env text eol=lf` to `.gitattributes` so Git always checks the file out with LF endings.

```bash
sed -i 's/\r$//' .env
cat -A .env
```

```plaintext
REDIS_HOST=redis.internal$
REDIS_PORT=6379$
REDIS_PASSWORD=Kx92pLm4$
```

> 💡 **What changed**
> 
> The tool was the same cat Amaira had used on the first night. The difference was knowing that a file can look right and still be wrong, and that cat -A shows the bytes instead of how the terminal draws them. Checking the size first meant the 4 GB log never got near the screen again.

---

## 8. Common Myths

**✅ Pros**

- Reality: cat is built to join files; showing one file is just the simplest case.
- Reality: cat -A reveals carriage returns, tabs and trailing spaces that plain cat hides.
- Reality: less, head and tail handle big files far better and never flood the terminal.
- Reality: most tools like grep, wc and awk read files directly, no cat needed.

**❌ Cons**

- Myth: cat is only for viewing a single file.
- Myth: if cat shows the file correctly, the file is correct.
- Myth: cat is fine for any file, whatever its size.
- Myth: every pipeline should start with cat.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| cat on a multi GB log | The terminal floods and the SSH session may freeze | Check ls -lh first, then use less, head or tail |
| cat file > file | The file is emptied before cat reads it | Write to a new file, then mv it over the old one |
| sudo cat > /etc/something | Permission denied, because your shell does the redirect | Use sudo tee, with -a to append |
| Using > when you meant >> | Existing content is wiped | Use >> to append, and keep backups of configs |
| Unquoted heredoc marker for config files | $VARS are expanded or vanish | Use <<'EOF' when the text must stay literal |
| Trusting plain cat for odd bugs | CRLF endings and tabs stay invisible | Run cat -A on any file that behaves strangely |

---

## 10. Interview Questions on This Topic

cat looks too simple to ask about, which is exactly why interviewers use it to test depth.

| Question | What a strong answer includes |
|---|---|
| What does cat do? | Concatenates files or stdin to stdout; viewing is the simple case |
| How do you find hidden characters in a file? | cat -A, with ^M for carriage return, ^I for tab, $ for line end |
| Why does sudo cat > /etc/file fail? | The redirect runs in your own shell; use sudo tee |
| What is a heredoc, and why quote the marker? | Inline multi line input; quoting stops variable expansion |
| How would you read a 5 GB log? | Not cat: less, tail, grep, after checking size |
| What is a useless use of cat? | cat file \| grep when grep can read the file directly |

#### A weak answer and a strong one

> cat is used to show the contents of a file.

> cat concatenates files or standard input to standard output, so showing a file is only the simplest case. I use it for small configs, to join split files, and with heredocs to write configs from scripts, using sudo tee for root owned paths. For big logs I use less or tail instead. My favourite flag is cat -A: it once showed Windows line endings in an .env file that made Redis reject a password we were sure was right.

The strong answer explains the name, shows real uses and limits, and ends with a debugging story the interviewer can dig into.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

1. Run `cat -n /etc/hosts` and `cat -b /etc/hosts` and compare the numbering.
2. Create a file with Windows endings: `printf 'KEY=value\r\n' > test.env`, then compare `cat test.env` with `cat -A test.env`.
3. Fix it with `sed -i 's/\r$//' test.env` and check again with `cat -A`.
4. Write a heredoc twice, once with `<<EOF` and once with `<<'EOF'`, containing `$HOME`, and compare the results.
5. Try `sudo cat  /etc/demo.conf`, read the error, then do it properly with `sudo tee`.

---

## 12. Key Takeaways

- cat streams files or standard input, in order, to standard output.
- -n and -b number lines, and -s squeezes blank lines.
- cat -A shows hidden characters: ^M for carriage returns, ^I for tabs and $ at each line end.
- Heredocs and sudo tee are the standard way to write config files from scripts.
- Check a file's size before you cat it; use less, head, tail or zcat for big or compressed files.
- Next up is **less**, which lets you page through and search files of any size without flooding your terminal.
