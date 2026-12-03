# killall

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-killall

Tvisha was a DevOps engineer at a travel booking company in Gurugram. Two weeks before the Diwali sale, Tvisha ran a load test from a shared 16 GB test server. The test runner started 48 Node.js worker processes as the `loadtest` user. Halfway through, the runner crashed and left all 48 workers hanging, holding about 14 GB of RAM. The staging API on the same box began swapping, and the QA team of 12 people could not test anything.

Tvisha did not want to type 48 PIDs, so they ran `sudo pkill node`. The workers vanished. So did the staging API, which was also a `node` process, and the `node_exporter` monitoring agent, because pkill matches any name containing the pattern. Staging was down for 35 minutes, Grafana showed a hole in the graphs, and the on call channel lit up with InstanceDown alerts.

![Map of this topic. A black header node, killall, points to six parts in two rows. What killall is, signals by process name. killall vs pkill, exact name or pattern. How it picks targets, the 15 character name. A safe routine, preview, TERM, then KILL. Options that protect you, -u, -i, -o, -w and -v. Interview questions, what they really ask.](../images/linux-killall/1796021572000-48408002.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What killall Is

> 💡 **In one line**
> 
> killall sends a signal, SIGTERM by default, to every process whose name exactly matches the name you give, so you can stop all copies of a program at once without looking up each PID.

Where `kill` needs PIDs, `killall` needs a **process name**. On Linux it comes from the `psmisc` package, the same package that gives you `pstree` and `fuser`. Most full server installs have it, but minimal cloud images and containers often do not, so you may need `sudo apt install psmisc` or `sudo dnf install psmisc`.

Like kill, killall is a messenger. It sends a signal, and SIGTERM is the default. Everything you learned about SIGTERM and SIGKILL in the previous lesson applies here, only multiplied by the number of matching processes.

> **Note**
> 
> On Solaris and some old System V Unix systems, `killall` really does kill *all* processes, and shutdown scripts use it that way. Never type it on a Unix box you do not know.

---

## 2. Basic Usage and What It Prints

The outputs below are from an Ubuntu 24.04 server with psmisc 23.7; your PIDs will differ.

```bash
killall nginx
echo $?
killall -v -u loadtest node
killall redis-server
```

*Plain killall prints nothing on success. `-v` reports each signal sent. A name with no running process prints an error and exits with status 1.*

```plaintext
0
Killed node(51022) with signal 15
Killed node(51023) with signal 15
Killed node(51024) with signal 15
redis-server: no process found
```

The exit status is 0 if at least one process was signalled and 1 if nothing matched. That makes killall usable in scripts, but remember that a non zero status under `set -e` will stop your script. Like kill, you can only signal your own processes unless you use sudo.

---

## 3. How killall Picks Its Targets

killall walks through `/proc`, reads each process's name and compares it with yours. The name it reads is the short **comm** name, which the kernel stores in at most 15 characters. It is not the full command line you see in `ps aux`.

![How killall picks targets, in two rows. Top row from left to right: you run killall -u loadtest node, in black. It walks /proc, every running PID. It reads the name, the comm field, at most 15 characters. Bottom row: apply filters such as exact name, user and age, in yellow, then signal each match, SIGTERM by default, in black.](../images/linux-killall/1796021572706-623452080.png)

*killall matches the short process name, then applies your filters, then signals every match.*

```bash
ps -e -o pid,user,comm | grep -E 'node|php'
ps -o args= -p 2201
```

*Output trimmed to one load test worker. `comm` is what killall matches. `args` is the full command line, which can look very different.*

```plaintext
   1204 prometh+ node_exporter
   2201 root     php-fpm8.3
   2207 www-data php-fpm8.3
   3310 app      node
  51022 loadtest node
php-fpm: master process (/etc/php/8.3/fpm/php-fpm.conf)
```

So `killall php-fpm` finds nothing on this box. The name is `php-fpm8.3`, even though `ps aux` shows "php-fpm: master process". Always check the comm name with `ps -e -o comm` or `pgrep -l` before you write a killall command.

For names longer than 15 characters, killall compares only the first 15 when the full name is not available. Add `-e` (exact) to skip those uncertain matches instead of signalling them.

---

## 4. The Options That Protect You

| Option | What it does | Example |
|---|---|---|
| -u USER | Only processes owned by that user | killall -u loadtest node |
| -i | Ask before each signal | killall -i node |
| -o TIME / -y TIME | Only older than / younger than a time | killall -o 2h node |
| -w | Wait until all signalled processes have exited | killall -w gunicorn |
| -s SIGNAL or -SIGNAL | Send another signal | killall -s HUP nginx |
| -v / -q | Report each signal / stay quiet if none match | killall -v node |
| -I and -r | Ignore case, or treat the name as a regex | killall -r '^celery' |

```bash
killall -i -u loadtest node
```

*Interactive mode asks for every match. Answer y or n.*

```plaintext
Kill node(51022) ? (y/N) y
Kill node(51023) ? (y/N) y
```

`-u` is the most useful guard on shared machines. `-o 2h` is great for stuck cron jobs: it signals only copies that have been running longer than two hours and leaves fresh runs alone. Be careful with `-w`: if a process ignores the signal, killall waits forever, so pair it with `timeout 30 killall -w name`.

---

## 5. killall vs pkill vs kill

pkill, from the procps package, also works by name, but it treats your text as a regular expression and matches any part of the name. That single difference caused Tvisha's outage.

![Comparison for the target name node, shown in black at the top. Left branch: killall node, exact process name, in yellow, matches node only, in black. Right branch: pkill node, regex on the name, in white, matches node, node_exporter and nodemon, in grey.](../images/linux-killall/1796021573368-86353960.png)

*Same word, very different blast radius.*

|  | kill | killall | pkill |
|---|---|---|---|
| Targets by | PID or job spec | Exact process name | Regex on name, or full command line with -f |
| Package | bash builtin and procps | psmisc | procps |
| Preview tool | ps -p | pgrep -x or killall -i | pgrep with the same pattern |
| Filter by user | No | -u | -u |
| Typical risk | Wrong or reused PID | Every copy, all users if run as root | Matches more names than you meant |

If you prefer pkill, add `-x` for an exact match: `pkill -x node` behaves like `killall node`. And always run the matching `pgrep` first, because it uses the same matching rules and only lists.

```bash
pgrep -l node
pgrep -l -x node
```

*The same box as before, trimmed to one of the 48 load test workers. The first command uses pkill style pattern matching, the second uses an exact name like killall.*

```plaintext
1204 node_exporter
3310 node
51022 node
3310 node
51022 node
```

The first list is what `pkill node` would have signalled. The exporter is right there at the top. pkill also has `-f`, which matches against the full command line, such as `pkill -f 'runner.js --vus 50'`. That is powerful for telling apart many processes with the same name, but test the pattern with `pgrep -af` first, because `-f` can even match the shell running your command.

---

## 6. A Safe killall Routine

After the outage, Tvisha wrote this small script for the team. It previews, asks politely, waits and only then forces.

```bash
#!/usr/bin/env bash
set -euo pipefail

name="$1"
user="$2"

if ! pgrep -x -u "$user" "$name" > /dev/null; then
  echo "no $name processes for $user"
  exit 0
fi

echo "found $(pgrep -c -x -u "$user" "$name") $name processes for $user"
killall -q -u "$user" "$name" || true
sleep 10

if pgrep -x -u "$user" "$name" > /dev/null; then
  echo "some $name processes ignored SIGTERM, sending SIGKILL"
  killall -q -s KILL -u "$user" "$name" || true
fi
echo "done"
```

*Usage: `stop-by-name node loadtest`. `pgrep -x -u` uses the same exact name and user rules as killall, so the preview matches what gets signalled.*

```plaintext
found 48 node processes for loadtest
done
```

---

## 7. Tvisha's Load Test Cleanup, Done Properly

Before the sale, a second load test hung in the same way. This time the cleanup took two minutes and nobody noticed.

1. **Look at names:** `ps -e -o pid,user,comm | grep node` shows node workers for both `app` and `loadtest`, plus node_exporter.
2. **Preview:** `pgrep -c -x -u loadtest node` prints 48, the exact count expected.
3. **Ask politely and wait:** `timeout 30 killall -v -w -u loadtest node` sends SIGTERM to those 48 and nothing else, then returns once they have exited.
4. **Verify:** `free -h` shows 13 GiB available again, and `curl -s localhost:3000/health` on the staging API still answers.

> 💡 **What changed**
> 
> Tvisha still stopped 48 processes with one command. The difference was precision: an exact name instead of a pattern, a user filter, and a preview count. The staging API and node_exporter never received a single signal.

---

## 8. Common Myths

**✅ Pros**

- Reality: on Linux, killall only signals processes with the exact name you give.
- Reality: killall node does not touch node_exporter, but pkill node does.
- Reality: killall sends SIGTERM by default, so programs can clean up.
- Reality: killall matches the short comm name, not the full ps aux command line.

**❌ Cons**

- Myth: killall stops every process on the machine.
- Myth: killall and pkill match names the same way.
- Myth: killall forcefully kills, like kill -9.
- Myth: if ps aux shows a name, killall will match it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| sudo killall node on a shared box | Stops every user's node, including production | Add -u USER and preview with pgrep -x |
| Using pkill node for an exact name | Also hits node_exporter and nodemon | Use killall node or pkill -x node |
| Reaching for killall -9 first | No cleanup in dozens of processes at once | Send TERM, wait, then KILL the leftovers |
| Guessing the name from ps aux | No process found, or the wrong target | Check with ps -e -o comm or pgrep -l |
| killall on a systemd service | systemd restarts it or marks it failed | Use systemctl stop or restart |
| killall -w with no timeout | Script hangs on a process that ignores TERM | Wrap it in timeout 30 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| kill vs killall? | PID versus exact process name, both send SIGTERM by default |
| killall vs pkill? | Exact name versus regex; pkill -f matches the full command line |
| Why does killall say no process found? | It matches the 15 character comm name, not the ps aux text |
| How do you limit killall on a shared server? | -u for user, -o for age, -i to confirm, preview with pgrep -x |
| Any portability concern? | On Solaris and System V, killall really kills all processes |

#### A weak answer and a strong one

> killall kills all processes with that name. It is faster than kill because you do not need the PID.

> killall from psmisc sends SIGTERM to every process whose comm name exactly matches, while pkill matches a regex, so pkill node also hits node_exporter. On shared servers I add -u and preview with pgrep -x first. I learned that after pkill node took down a staging API and our exporter. And I never type killall on Solaris, where it means all processes.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Install and start:** run `sudo apt install -y psmisc`, then `for i in 1 2 3; do sleep 500 & done`.
- **Preview:** run `pgrep -c -x sleep` and `ps -e -o pid,comm | grep sleep`.
- **Ask first:** run `killall -i sleep` and answer n for one process, y for the others.
- **See the difference:** run `cp /bin/sleep /tmp/sleepy`, start `sleep 500 &` and `/tmp/sleepy 500 &`, then compare `pgrep -l sleep` with `pgrep -l -x sleep`.

---

## 12. Key Takeaways

- killall signals every process whose name exactly matches, with SIGTERM by default.
- It matches the short comm name of up to 15 characters, so check names with ps -e -o comm.
- -u, -o, -i and -v keep it precise; wrap -w in timeout so scripts never hang.
- pkill matches a regex, so pkill node also hits node_exporter; use -x or killall for exact names.
- Preview with pgrep -x, send TERM, wait, then send KILL only to what is left.
- Next up is **nice & renice**, which shows how to lower or raise a process's CPU priority instead of stopping it.
