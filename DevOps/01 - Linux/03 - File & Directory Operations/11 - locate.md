# locate

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-locate

Rudra worked as a cloud support engineer at a logistics startup in Pune. One Monday at 10 AM the security team sent an urgent message: the old wildcard TLS certificate had leaked in a public repository, and every copy of the file `wildcard-2025.pem` had to be found and removed from 12 production servers before noon. Nobody knew where people had copied it over the last year.

Rudra did what most beginners do and ran `sudo find / -name wildcard-2025.pem` on the first server. It crawled for more than 4 minutes. On the database server it pushed disk IO wait to 35%, and the order tracking API started timing out for drivers on the road. A senior engineer stopped the search and asked one question: why are you walking the whole disk when `locate` already has an index of it? That question saved the morning, and it also taught Rudra the one trap that comes with locate.

![Map of this topic. At the top is locate in a black box. Below it six parts in two rows: the database idea, search an index and not the disk. Flags you will use, -i, -c, -b, -r and -e. Install and build, plocate and updatedb. locate or find, picking the right tool. Keeping it fresh, the timer and updatedb.conf. And interview questions, what they really ask.](../images/linux-locate/1796020817419-53601316.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What locate Actually Is

> 💡 **In one line**
> 
> locate finds files by name by searching a prebuilt database of every path on the system, so it answers in milliseconds instead of walking the disk, but it only knows what existed when that database was last updated.

The command has been around in Unix for decades. On modern distributions the program behind it is usually **plocate**, a fast rewrite that replaced the older **mlocate**. Ubuntu, Debian and Fedora ship plocate, while RHEL 9 family systems such as Rocky Linux 9 commonly still have mlocate. For daily use they behave almost the same: you type `locate` and a part of a file name, and you get back full paths.

The important word is *database*. locate never looks at your disk when you search. It reads an index file that another program, `updatedb`, built earlier. That is where both its speed and its blind spot come from.

> find asks the disk. locate asks a list that someone made last night.

---

## 2. How locate Works Under the Hood

There are two separate jobs, and they run at different times.

![How locate works, in two rows. Top row: a timer runs once a day and starts updatedb, which walks the disk and writes plocate.db, the index file. Bottom row: locate reads that index, an access check hides paths your user cannot read, and the results arrive in milliseconds.](../images/linux-locate/1796020818103-791093569.png)

*updatedb does the slow work once a day. locate only reads the finished index.*

- **updatedb:** walks every directory except the ones excluded in `/etc/updatedb.conf` and writes all the path names into one compressed file. On plocate systems that file is `/var/lib/plocate/plocate.db`.
- **The timer:** a systemd timer (or a daily cron job on older systems) runs updatedb once a day, usually around midnight.
- **locate:** opens the database, finds the paths that match your pattern and prints them. It never touches the files themselves.
- **Access check:** plocate only shows paths that your user could actually reach. A normal user will not see files inside `/etc/ssl/private`, so you use `sudo locate` for system paths.

---

## 3. Installing locate and Building the Database

Many minimal cloud images do not include locate. On Ubuntu or Debian you install the plocate package, then build the database once by hand so you do not have to wait for the nightly run.

```bash
sudo apt update && sudo apt install -y plocate
sudo updatedb
ls -lh /var/lib/plocate/plocate.db
```

*Install plocate, build the index now, then check that the database file exists.*

On an Ubuntu 24.04 server on AWS the output of the last command looks like this; your size and time will differ.

```plaintext
-rw-r----- 1 root plocate 3.1M Nov 30 10:12 /var/lib/plocate/plocate.db
```

Notice the owner and group. The file belongs to `root` and the `plocate` group, and normal users cannot read it directly. The locate program itself is allowed to read it and then filters results based on what your user may see. On Fedora the package name is also `plocate`; on RHEL 9 family systems run `dnf search locate` to see which one your release offers.

#### When does it update by itself?

```bash
systemctl list-timers plocate-updatedb.timer
```

```plaintext
NEXT                        LEFT     LAST                        PASSED       UNIT                   ACTIVATES
Tue 2026-12-01 00:07:31 IST 13h left Mon 2026-11-30 00:04:12 IST 10h ago      plocate-updatedb.timer plocate-updatedb.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
```

This one line tells you how stale your results can be. Here the index was built 10 hours ago, so anything created after midnight is invisible to locate.

---

## 4. Everyday Searches and the Flags That Matter

By default, a pattern with no wildcard characters matches anywhere in the full path. That is why a plain search often returns more than you expect.

```bash
locate nginx.conf
```

*A plain search matches the text anywhere in the path.*

```plaintext
/etc/nginx/nginx.conf
/home/rudra/backup/nginx.conf.2026-10-14
/opt/legacy/nginx/conf/nginx.conf
```

If the pattern contains a wildcard such as `*`, it must match the whole path instead. Quote it so the shell does not expand it first.

```bash
locate '*/nginx.conf'
```

*Only paths that end in /nginx.conf. The backup copy is gone.*

```plaintext
/etc/nginx/nginx.conf
/opt/legacy/nginx/conf/nginx.conf
```

| Flag | What it does | Example |
|---|---|---|
| -i | Ignore case | locate -i readme.md |
| -c | Print only the number of matches | locate -c '*.pem' |
| -b | Match against the file name only, not the full path | locate -b nginx.conf |
| -r | Use a regular expression | locate -r '\.pem$' |
| -e | Show only files that still exist right now | locate -e wildcard-2025.pem |
| -l N | Stop after N results | locate -l 5 '*.log' |
| -d FILE | Search a different database file | locate -d /tmp/billing.db invoice |

#### Combining flags

```bash
locate -c '*.pem'
locate -b -r '^wildcard.*\.pem$'
```

*Count every .pem file, then list files whose name starts with wildcard and ends in .pem.*

```plaintext
47
/opt/billing/certs/wildcard-2025.pem
/home/deploy/old-certs/wildcard-2025.pem
```

The certificate in `/etc/ssl/private` is missing from that list, not because it is absent but because a normal user cannot enter that directory. Running the same command with `sudo` shows it.

> **Note**
> 
> locate is fast enough to run in a loop or inside a script, but its results are only as fresh as the last updatedb. Treat every answer as "as of the last index".

---

## 5. Keeping the Database Fresh and Focused

Two things decide what locate can see: when updatedb last ran, and what it was told to skip. The skip list lives in `/etc/updatedb.conf`.

```bash
grep -E '^PRUNE' /etc/updatedb.conf
```

On Ubuntu 24.04 the output looks like this; the file system list is trimmed here because it is very long.

```plaintext
PRUNE_BIND_MOUNTS="yes"
PRUNEPATHS="/tmp /var/spool /media /var/lib/os-prober /var/lib/ceph /home/.ecryptfs /var/lib/schroot"
PRUNEFS="NFS afs autofs binfmt_misc ceph cgroup cgroup2 cifs ... nfs nfs4 proc sysfs tmpfs ..."
```

- **PRUNEPATHS:** directories updatedb never enters. Files in `/tmp` will never show up in locate.
- **PRUNEFS:** file system types to skip. Network shares such as NFS and CIFS, and memory file systems such as tmpfs, are skipped so updatedb does not crawl a remote server every night.
- **PRUNE_BIND_MOUNTS:** skips bind mounts so the same files are not indexed twice.

#### A private index for one folder

updatedb can also build a separate database for just one directory tree, which is handy on a data volume that the system index skips.

```bash
sudo updatedb -U /opt/billing -o /tmp/billing.db
sudo locate -d /tmp/billing.db invoice | head -3
```

*-U sets the starting directory and -o sets the output file.*

```plaintext
/opt/billing/archive/invoice-2026-09.csv
/opt/billing/archive/invoice-2026-10.csv
/opt/billing/templates/invoice.html
```

![Decision flow for choosing a tool. Start: you need to find a file. First question: was it created after the last updatedb run? If yes, run sudo updatedb or search with find. If no, second question: do you need size, age or owner filters? If yes, use find because it reads the real disk. If no, use locate and get an answer in milliseconds.](../images/linux-locate/1796020818705-945569182.png)

*Two quick questions decide whether locate is the right tool.*

---

## 6. locate Compared With find and which

|  | locate | find | which |
|---|---|---|---|
| Where it looks | A prebuilt database | The live file system | Only directories in your PATH |
| Speed on a full server | Milliseconds | Seconds to minutes | Instant |
| Sees files created a minute ago | No, not until updatedb runs | Yes | Yes, if they are in PATH |
| Filters by size, age, owner | No | Yes, with -size, -mtime, -user | No |
| Can act on results | Only by piping to other tools | Yes, with -exec and -delete | No |
| Disk load | Almost none | Heavy on large trees | Almost none |
| Best for | "Where is that file called X?" | "Files matching rules, then act" | "Which binary runs when I type X?" |

locate tells you where to look; find tells you what is there now and lets you act on it.

---

## 7. Rudra's Certificate Hunt, Done Properly

Here is how the same Monday went once Rudra stopped the find command. The whole job across 12 servers took under 10 minutes and caused no load spike.

1. **Check the index age:** `systemctl list-timers plocate-updatedb.timer` showed the last run at 12:04 AM.
2. **Refresh it:** a teammate had copied the certificate at 9 AM that day, so Rudra ran `sudo updatedb` first. It took about 6 seconds because it reads directory entries, not file contents.
3. **Search with sudo:** `sudo locate -e -b -r '^wildcard-2025.pem$'` showed every copy, including the one in `/etc/ssl/private`. In the regex the dot matches any character, which is harmless for a name like this.
4. **Confirm before deleting:** for each path, `ls -l` showed the owner and date so nothing new was removed by mistake.
5. **Remove and verify:** after removing the files, another `sudo updatedb` and search returned nothing.
6. **Repeat everywhere:** a short loop did the same on all 12 servers.

```bash
#!/usr/bin/env bash
set -euo pipefail

name="${1:?usage: find-cert.sh FILE_NAME}"

while read -r host; do
  printf '== %s\n' "$host"
  ssh -n "$host" sudo updatedb
  ssh -n "$host" sudo locate -e -b -r "^${name}\$" || printf '   no copy found\n'
done < servers.txt
```

*find-cert.sh: refresh the index and search on every host listed in servers.txt. The -n flag stops ssh from eating the host list.*

Running `./find-cert.sh wildcard-2025.pem` printed this for the first three servers; the host names are from that team's internal DNS.

```plaintext
== app-01.internal
/etc/ssl/private/wildcard-2025.pem
== app-02.internal
/etc/ssl/private/wildcard-2025.pem
/home/deploy/old-certs/wildcard-2025.pem
== db-01.internal
   no copy found
```

> 💡 **What changed**
> 
> Rudra did not get a faster disk. Rudra stopped asking the disk a question the index could answer, and remembered that the index is only as fresh as its last updatedb. Refresh first, then search, then confirm with ls before deleting.

---

## 8. Common Myths

**✅ Pros**

- Reality: locate reads an index, so it misses anything created or renamed since updatedb last ran.
- Reality: plocate hides paths your user cannot reach, so use sudo to search system directories.
- Reality: locate matches names only; it cannot search inside files. Use grep for content.
- Reality: updatedb skips /tmp, network shares and tmpfs by default, so those files never appear.

**❌ Cons**

- Myth: locate searches the disk live, just faster than find.
- Myth: if locate shows nothing, the file definitely does not exist.
- Myth: locate can find a word inside log files.
- Myth: every directory on the server is in the locate database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting locate for new files | A file copied this morning does not show up | Run sudo updatedb first, or use find |
| Searching without sudo | Files in protected directories are silently hidden | Use sudo locate for system paths |
| Leaving wildcards unquoted | The shell expands *.pem in your current folder first | Always quote patterns: locate '*.pem' |
| Forgetting the substring rule | nginx.conf also matches nginx.conf.bak and more | Use -b with a regex, or a full path pattern |
| Acting on stale results | Scripts try to delete files that are already gone | Add -e or check each path before acting |
| Running find / on a busy server | IO wait spikes and the app slows down | Ask locate first, then run find on a small folder |

---

## 10. Interview Questions on This Topic

locate usually comes up as a comparison with find, often in the Linux basics round.

| Question | What a strong answer includes |
|---|---|
| How is locate different from find? | Prebuilt database versus live walk, speed, freshness, filters and actions |
| Why does locate not show a file you just created? | The database is built by updatedb, usually once a day by a timer |
| Where does the database live? | /var/lib/plocate/plocate.db on plocate systems; older mlocate used /var/lib/mlocate |
| How do you stop updatedb indexing a folder? | Add it to PRUNEPATHS in /etc/updatedb.conf |
| Why might locate miss files for a normal user? | plocate filters results to paths the user is allowed to reach |

#### A weak answer and a strong one

> locate is a faster version of find.

> locate searches a database of file names that updatedb builds, usually once a day from a systemd timer, so it answers in milliseconds but misses anything newer than the last run. find walks the live disk, so it is slower but current, and it can filter by size, age or owner and act with -exec. When I had to remove a leaked certificate from 12 servers, I ran updatedb, searched with sudo locate -e, then confirmed each path with ls before deleting.

The strong answer explains why locate is fast, names its blind spot and shows the candidate knows how to work around it under pressure.

---

## 11. Try This Today

This takes about 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Install:** `sudo apt install -y plocate`, then `sudo updatedb`.
- **Search:** run `locate sshd_config` and then `locate '*/sshd_config'`, and compare the results.
- **See the blind spot:** create `touch ~/locate-test.txt`, run `locate locate-test` and see nothing. Run `sudo updatedb` and search again.
- **See the other blind spot:** delete the file, search again and notice the stale path. Then try `locate -e locate-test`.
- **Compare speed:** time `locate -c '*.conf'` against `sudo find / -name '*.conf' 2>/dev/null | wc -l` and write down both numbers.

---

## 12. Key Takeaways

- locate searches a database of path names, so it is very fast and puts almost no load on the disk.
- updatedb builds that database, usually once a day from a systemd timer, and /etc/updatedb.conf decides what it skips.
- Files created after the last updatedb are invisible, and deleted files can still appear unless you use -e.
- Quote your patterns, use -b and -r for exact names, and use sudo to see protected paths.
- Use locate to find where things are, and find when you need fresh results, filters or actions.
- Next up is **Wildcards & Globbing**, which explains how the shell turns patterns like *.log into real file names, and why quoting them matters so much.
