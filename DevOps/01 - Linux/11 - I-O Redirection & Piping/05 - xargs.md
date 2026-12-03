# xargs

*Linux › I/O Redirection & Piping*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-xargs

Hemant was a platform engineer at an online grocery company in Hyderabad. At 11 PM on a Saturday, an alert said the image server's 500 GB data volume was 96% full. The culprit was `/data/thumbs`, holding about 3.2 lakh product thumbnails, and roughly 2.4 lakh of them were older than six months and no longer used. The fix looked obvious, so Hemant typed `rm /data/thumbs/*.jpg`.

The shell answered `Argument list too long`. Next came `find /data/thumbs -mtime +180 | xargs rm`, which deleted most files but threw about 1,800 errors for names like `Diwali offer banner.jpg`, because the spaces split each name into three. Then the CDN cache had to be refreshed on 40 web servers, and Hemant did them one by one over SSH, which took 40 minutes. The night ended at 1:30 AM with the disk fixed and a strong feeling that there had to be a better way.

There was, and most of it is one command used properly: `xargs`.

![Map of this topic. A black header node named xargs points to six parts. What xargs does, input lines become arguments. Parallel runs, -P and exit codes. Everyday flags, -n, -I, -r and -t. Real DevOps jobs, pods, images and servers. Safe filenames, find -print0 and xargs -0. And interview questions, what they really ask.](../images/linux-xargs/1796022020876-187794511.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What xargs Actually Does

> 💡 **In one line**
> 
> xargs reads items from standard input and runs a command with those items as its arguments, splitting them into as many runs as needed so the system limit on argument length is never crossed.

Pipes send data into a program's stdin. Many commands, like `rm`, `kill`, `docker rm` and `kubectl delete`, ignore stdin and only act on arguments. `xargs` is the bridge. It takes the lines coming down the pipe and places them after the command you give it.

```bash
printf 'app.log\ndb.log\ncache.log\n' | xargs rm -v
```

*Three names arrive on stdin, and xargs runs `rm -v app.log db.log cache.log` once.*

```plaintext
removed 'app.log'
removed 'db.log'
removed 'cache.log'
```

If you give no command at all, xargs uses `echo`, which is a handy way to see what it would pass along. `xargs` is part of GNU findutils and is installed on all common server distributions.

---

## 2. How xargs Builds Commands

The Linux kernel limits how many bytes of arguments and environment a single new program can receive. On a typical server that limit is around 2 MB. A glob like `*.jpg` over 2.4 lakh long file paths blows past it, so the kernel refuses to start `rm` at all.

```bash
rm /data/thumbs/*.jpg
xargs --show-limits < /dev/null
```

*The second command prints the limits xargs works with. On an Ubuntu 24.04 server the output looks like this; your numbers will differ.*

```plaintext
-bash: /usr/bin/rm: Argument list too long
Your environment variables take up 2425 bytes
POSIX upper limit on argument length (this system): 2092679
POSIX smallest allowable upper limit on argument length (all systems): 4096
Maximum length of command we could actually use: 2090254
Size of command buffer we are actually using: 131072
Maximum parallelism (--max-procs must be no greater): 2147483647
```

`xargs` avoids the error by filling a buffer with as many arguments as fit, running the command, and repeating until the input runs out.

![How xargs builds commands, from top to bottom. stdin carries file names from find or a list. xargs, in yellow, splits the input on blanks and newlines. It then builds batches with as many arguments as fit the limit. Two black nodes show the result: a first run, rm file1 to file5000, and a second run, rm file5001 to file9000.](../images/linux-xargs/1796022021548-780026621.png)

*One long list becomes a few command runs, each under the kernel limit.*

---

## 3. Everyday xargs Flags

#### See what will run before it runs

```bash
ls *.tmp | xargs -t rm
```

*`-t` prints each command to stderr before running it. `-p` goes further and asks for y or n each time.*

```plaintext
rm a.tmp b.tmp c.tmp
```

#### Limit arguments per command

```bash
seq 1 5 | xargs -n 2 echo
```

```plaintext
1 2
3 4
5
```

#### Place the item anywhere with -I

```bash
ls /etc/nginx/sites-enabled | xargs -I {} cp /etc/nginx/sites-enabled/{} /backup/nginx/{}.bak
```

*`-I {}` runs one command per input line and replaces `{}` with that line, wherever it appears.*

#### Do nothing on empty input

```bash
docker ps -aq --filter status=exited | xargs -r docker rm
```

*GNU xargs runs the command once even when stdin is empty, so `docker rm` would complain. `-r` skips the run when there is no input.*

| Flag | Meaning | Typical use |
|---|---|---|
| -n N | At most N arguments per command | Tools that accept one item at a time |
| -I {} | One line per command, replace {} with it | Item in the middle of a command |
| -0 | Items are separated by a null byte | With find -print0 for safe filenames |
| -d '\n' | Use only newline as the separator | Lines that contain spaces |
| -r | Do not run if input is empty | Cleanup commands in scripts and cron |
| -t | Print each command before running it | Checking what will happen |
| -p | Ask before each command | Careful manual deletes |
| -P N | Run up to N commands in parallel | Many servers, many downloads |
| -a file | Read items from a file, not stdin | Server or URL lists |

---

## 4. Filenames with Spaces: -print0 and -0

By default xargs splits on any blank or newline and treats quotes and backslashes specially. That is fine for hostnames and pod names, and dangerous for file names. This is what happened to Hemant.

```bash
find /data/thumbs -name '*.jpg' -mtime +180 | xargs rm
```

```plaintext
rm: cannot remove '/data/thumbs/Diwali': No such file or directory
rm: cannot remove 'offer': No such file or directory
rm: cannot remove 'banner.jpg': No such file or directory
```

A name with an apostrophe, like `Rahul's cart.jpg`, is worse. xargs stops with `unmatched single quote` and leaves the rest of the list untouched.

The fix is to separate names with the null byte, the one character a Linux file name can never contain. `find -print0` writes names that way and `xargs -0` reads them that way.

```bash
find /data/thumbs -type f -name '*.jpg' -mtime +180 -print0 | xargs -0 -r rm -f
```

*Safe for spaces, quotes and newlines in names. Other tools have the same option, such as `grep -lZ` and `sort -z`.*

For a plain delete, `find ... -delete` is even simpler. xargs earns its place when the command is something other than delete, or when you want batching and parallel runs.

| Approach | Runs the command | Handles odd names | Speed on 2 lakh files |
|---|---|---|---|
| find ... -exec cmd {} \; | Once per file | Yes | Slow, one process per file |
| find ... -exec cmd {} + | In batches | Yes | Fast |
| find ... -print0 \| xargs -0 cmd | In batches | Yes | Fast, and can run in parallel |
| find ... \| xargs cmd | In batches | No, breaks on spaces and quotes | Fast but unsafe |
| while read -r f; do cmd "$f"; done | Once per line | Spaces yes, newlines no | Slow |

---

## 5. Running in Parallel with -P

`-P N` tells xargs to keep up to N commands running at the same time. Combine it with `-n 1` or `-I {}` so each command gets one item. This is how Hemant's 40 server task drops from 40 minutes to about 5.

```bash
xargs -a servers.txt -P 8 -I {} ssh -o ConnectTimeout=5 -o BatchMode=yes {} 'sudo systemctl restart nginx && echo "{} ok"'
echo "xargs exit: $?"
```

*Reads 40 hostnames from `servers.txt` and restarts nginx on 8 of them at a time.*

```plaintext
web03 ok
web01 ok
web02 ok
ssh: connect to host web17 port 22: Connection timed out
xargs: ssh: exited with status 255; aborting
xargs exit: 124
```

This trap catches many people. ssh exits with 255 when it cannot connect, and xargs treats 255 as a signal to stop reading input. One dead host means the servers after it are never touched. Wrap the command so a failure becomes exit 1, and xargs keeps going.

```bash
xargs -a servers.txt -P 8 -I {} sh -c 'ssh -o ConnectTimeout=5 -o BatchMode=yes "$1" "sudo systemctl restart nginx" && echo "$1 ok" || { echo "$1 FAILED"; exit 1; }' _ {}
echo "xargs exit: $?"
```

*The host is passed to `sh -c` as `$1`, and any failure exits with 1 instead of 255.*

```plaintext
web02 ok
web01 ok
web03 ok
ssh: connect to host web17 port 22: Connection timed out
web17 FAILED
web05 ok
...
web40 ok
xargs exit: 123
```

![Parallel runs with xargs, from top to bottom. servers.txt has one hostname per line. xargs -P 3 -I {}, in yellow, runs up to 3 commands at once. It starts three workers side by side: ssh web01, ssh web02 and ssh web03, each restarting nginx. All three lead into a black node, the xargs exit status, 0 if all pass and 123 if any fail.](../images/linux-xargs/1796022022107-153043963.png)

*xargs keeps N commands busy and reports one combined exit status at the end.*

Two things to know about parallel runs. Output from different commands can arrive in any order and can mix, which is why each line above includes the host name. And the exit status tells you whether anything failed.

| xargs exit status | Meaning |
|---|---|
| 0 | Every command succeeded |
| 123 | At least one command exited with status 1 to 125 |
| 124 | A command exited with 255, so xargs stopped |
| 125 | A command was killed by a signal |
| 126 | The command was found but could not run |
| 127 | The command was not found |

---

## 6. xargs in Real DevOps Work

Most real uses follow one pattern: a command lists things, xargs acts on them.

```bash
kubectl get pods -n staging --field-selector=status.phase=Failed -o name | xargs -r kubectl delete -n staging
docker images -f dangling=true -q | xargs -r docker rmi
git branch --merged main --format='%(refname:short)' | grep -vx main | xargs -r git branch -d
grep -rlZ 'old-api.internal' /etc/nginx/conf.d | xargs -0 -r sed -i 's/old-api\.internal/api.internal/g'
xargs -a urls.txt -n 1 -P 4 curl -sSfO
```

*Delete failed pods, remove dangling images, clean merged branches, update a hostname in many config files, and download a list of files four at a time.*

> **Note**
> 
> Always dry run a destructive pipeline first. Replace the final command with echo, or add -t or -p, check the list, and only then run it for real.

---

## 7. Hemant's Night, Replayed Properly

Two weeks later the same alert fired on another image server. This time Hemant finished in 12 minutes.

1. **Measure first:** `find /data/thumbs -type f -name '*.jpg' -mtime +180 | wc -l` shows 2,38,914 files to remove.
2. **Dry run:** `find ... -print0 | head -z -n 5 | xargs -0 echo rm -f` shows the exact command for five files.
3. **Delete safely:** `find ... -print0 | xargs -0 -r rm -f` removes every old file, including names with spaces and quotes.
4. **Verify:** `df -h /data` drops from 96% to 41%.
5. **Refresh the fleet:** the `xargs -P 8` loop with the `sh -c` wrapper clears the cache on all 40 servers in about 5 minutes, even when one host is down.
6. **Check failures:** exit status 123 means a host failed, so rerun just that one and add a weekly cleanup timer.

> 💡 **What changed**
> 
> Hemant's tools were the same: find, rm and ssh. What changed was letting xargs handle the batching, using null bytes so names could not break, and letting -P do the waiting in parallel instead of a human doing it one server at a time.

---

## 8. Common Myths

**✅ Pros**

- Reality: xargs splits on blanks by default, so use -print0 with -0 for file names.
- Reality: xargs batches arguments and runs as few commands as the limit allows.
- Reality: GNU xargs runs the command once on empty input unless you add -r.
- Reality: xargs -P gives simple parallelism with no extra tools installed.

**❌ Cons**

- Myth: piping find into xargs is always safe for any file name.
- Myth: xargs runs the command once for every single input line.
- Myth: if nothing comes down the pipe, nothing runs.
- Myth: running commands in parallel needs Ansible or a custom script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| find \| xargs rm with no -0 | Names with spaces or quotes break or hit the wrong file | find -print0 \| xargs -0 rm |
| Leaving out -r in cron jobs | docker rm or kubectl delete runs with no args and errors | Add -r on GNU systems |
| Using du -ch with xargs for a total | Several batches print several totals, tail shows one | Use du -ch --files0-from=- with find -print0 |
| Running a destructive xargs blind | A wrong filter deletes the wrong things | Dry run with echo or -t first |
| -P without -n 1 or -I | One process gets many items, so little runs in parallel | Pair -P with -n 1 or -I {} |
| Running ssh straight from xargs -P | One unreachable host returns 255 and xargs aborts | Wrap in sh -c and exit 1 on failure |
| Ignoring the exit status | One failed server hides among many ok lines | Check for 123 and log host names |

---

## 10. Interview Questions on This Topic

xargs comes up in Linux and scripting rounds, often as a follow up to a find question.

| Question | What a strong answer includes |
|---|---|
| What does xargs do? | Turns stdin items into arguments and batches them under the argument limit |
| Why Argument list too long? | Kernel limit on argument size; xargs or find -exec + avoids it |
| How do you handle spaces in names? | find -print0 with xargs -0, or -d '\n' for line lists |
| xargs vs find -exec? | -exec \; is per file, -exec + and xargs batch, xargs can also run in parallel |
| How do you run a command on 50 servers at once? | xargs -P with -I {} and ssh, then check exit code 123 |

#### A weak answer and a strong one

> xargs is used to pass output of one command to another command.

> xargs reads items from stdin and runs a command with them as arguments, in batches that fit the kernel's argument limit, which is why it fixes Argument list too long. For file names I always use find -print0 with xargs -0 so spaces cannot break anything, and -r so nothing runs on empty input. With -P I restart a service across 40 servers eight at a time and check for exit status 123 to catch any host that failed.

The strong answer explains why xargs exists, shows the safe pattern and gives a real parallel use with a way to catch failures.

---

## 11. Try This Today

Use any Linux shell: WSL, a Multipass VM or a free tier cloud instance. It takes about 20 minutes.

- **Make test files:** `mkdir lab && cd lab && seq -f 'file%g.txt' 20000 | xargs touch && touch 'my report.txt'`.
- **Hit the limit:** try `rm $(seq -f '/tmp/a-very-long-directory-name-%g.txt' 200000)` and read the error.
- **Break it on purpose:** run `ls | xargs ls -l` and spot the error for `my report.txt`.
- **Fix it:** run `find . -name '*.txt' -print0 | xargs -0 -t ls -l | tail -2`.
- **Go parallel:** compare `time seq 1 8 | xargs -n 1 sleep` with `time seq 1 8 | xargs -n 1 -P 8 sleep`.

---

## 12. Key Takeaways

- xargs turns items from stdin into command arguments, in batches that fit the kernel limit.
- Use find -print0 with xargs -0 whenever the items are file names.
- -n and -I control how many items go to each command, and -r skips empty input.
- -P runs commands in parallel, and exit status 123 means at least one of them failed.
- Dry run destructive pipelines with echo or -t before running them for real.
- Next up is **ifconfig / ip**, which starts the networking module by showing how to see and change a server's network interfaces and addresses.
