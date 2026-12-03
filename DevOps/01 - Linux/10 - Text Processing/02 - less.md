# less

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-less

Rahul was an SRE at a food delivery company in Pune. On a Saturday at 7:40 PM, right in the dinner rush, the payment callback for orders started failing. Within ten minutes about 1,800 orders were stuck in a pending state, and the support team was flooded with messages from hungry and annoyed customers. The order service wrote everything to one file on an EC2 instance with 4 GB of RAM, and that file had grown to 2.3 GB.

Rahul first ran `cat` on the log. The terminal scrolled for six minutes before Rahul gave up with Ctrl+C, having read nothing useful. Next came `vim`, which started loading the whole file into memory. The server's free memory dropped fast, the order service itself slowed down, and Rahul had to kill vim after three minutes. Nine minutes gone, the incident worse, and the answer was sitting near the end of the file the whole time. A teammate on the call said one word: *less*.

![Map of this topic. At the top is less in a black box. Below it six parts in two rows: the pager idea, read huge files instantly. Follow mode, F and +F on live logs. Moving around, Space, b, g and G. Options that help, -N, -S, -R and the LESS variable. Search and filter, slash, question mark, n and ampersand. And interview questions, what they really ask.](../images/linux-less/1796021738467-847452406.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What less Actually Is

> 💡 **In one line**
> 
> less is a terminal pager that shows a file or command output one screen at a time, lets you scroll both ways, search and filter, and opens even multi gigabyte files instantly because it reads only the part you are looking at.

A **pager** is a program that puts long text on your screen one page at a time instead of dumping all of it. The oldest Unix pager is `more`, which could only go forward. `less` was written in the 1980s as a better version that can also go backward, which is where the old joke "less is more" comes from.

You already use less without knowing it. `man` pages, `git log`, `journalctl` and `systemctl status` all hand their output to less when it is longer than your screen. Once you learn its keys, you learn them for all of those tools at once.

```bash
less /var/log/syslog
journalctl -u nginx --since "1 hour ago"
kubectl logs deploy/order-service --since=1h | less
```

*Open a file directly, let journalctl page its own output, or pipe any command into less.*

> cat shows you everything. less shows you what you are looking at.

---

## 2. How less Reads a File, and Why cat and vim Struggle

When less opens a regular file, it does not load it. It reads roughly one screen of text, shows it and waits. When you press a key that jumps somewhere else, it seeks straight to that position in the file and reads only that part. Memory use stays small whether the file is 2 KB or 20 GB.

![How less reads a file, in two rows. Top row: less opens the file without a full read, reads one screen of a few KB of text, then waits for you to press a key such as Space, G or slash. Bottom row: it seeks to that spot and reads only what it needs, then shows the new screen while memory stays small.](../images/linux-less/1796021739345-204698538.png)

*less reads on demand. That is why a 2.3 GB log opens in under a second.*

| Tool | What it does with a 2.3 GB log | Good for |
|---|---|---|
| cat | Prints every line to the terminal, which takes minutes | Small files and joining files |
| vim | Loads the file into an editing buffer, using lots of RAM | Editing config files |
| less | Opens at once and reads only the visible part | Reading and searching any size of file |
| tail -f | Shows new lines only, with no search or scroll back | Quick watch of the newest lines |

One small exception: when less reads from a pipe, it cannot seek, so it keeps what it has read in memory buffers to let you scroll back. For a normal file on disk, it seeks directly.

---

## 3. Moving Around Inside less

These keys cover almost everything you will do in less. Press `h` inside less at any time for the full built in help.

| Key | What it does |
|---|---|
| Space or f | Forward one screen |
| b | Back one screen |
| d and u | Down or up half a screen |
| j, k or arrow keys | One line down or up |
| g or < | Jump to the first line |
| G or > | Jump to the last line |
| 200g | Jump to line 200 |
| 50% | Jump to the middle of the file |
| ma then 'a | Set mark a, then return to it later |
| v | Open the current file in your editor |
| q | Quit |

If you want to land at the end straight away, put the command on the command line with a plus sign. `less +G app.log` opens the file already showing the last screen, which is where the newest log lines are.

---

## 4. Searching and Filtering

Searching is where less saves the most time during an incident.

- **/pattern:** search forward from where you are. Patterns are regular expressions, so `/ERROR|WARN` finds either word.
- **?pattern:** search backward. After `G`, this finds the most recent match first, which is usually what you want with logs.
- **n and N:** jump to the next or previous match in the same direction.
- **&pattern:** show only the lines that match, like a live grep inside less. Type `&` and press Enter with an empty pattern to see every line again.
- **&!pattern:** the reverse: hide the matching lines. `&!healthcheck` removes noisy health check lines.

Case matters by default. Start less with `-i` and searches ignore case unless your pattern contains a capital letter. You can also turn it on after opening by typing `-i` and pressing Enter inside less.

```bash
less -i +/timeout /var/log/order-service/app.log
```

*Open the log with case insensitive search and jump straight to the first line containing timeout.*

Here is what the screen looks like after typing `&ERROR` on a test log with 200,000 lines; only the matching lines remain, and the `&` before the prompt reminds you a filter is on.

```plaintext
2026-11-28T02:00:19.997Z ERROR order-service req=997 msg=ok
2026-11-28T02:00:39.994Z ERROR order-service req=1994 msg=ok
2026-11-28T02:00:59.991Z ERROR order-service req=2991 msg=ok
2026-11-28T02:01:19.988Z ERROR order-service req=3988 msg=ok
2026-11-28T02:01:39.985Z ERROR order-service req=4985 msg=ok
& :
```

---

## 5. Following a Live Log

`tail -f` shows new lines as they arrive, but you cannot scroll up or search. less has a follow mode that gives you both. Press `F` inside less, or open the file with `less +F`, and new lines stream in at the bottom.

![Follow mode loop from top to bottom: open with less +F to start at the live end. Follow mode, new lines stream in. Press Ctrl+C to stop following but stay inside less. Search with question mark ERROR and read the lines around it. Press F to follow the log again.](../images/linux-less/1796021740003-434218706.png)

*Ctrl+C pauses the stream without closing less, so you can search and then resume.*

```bash
less +F /var/log/nginx/access.log
```

*Start in follow mode at the end of the file.*

On an Ubuntu 24.04 server the bottom line shows this while less is waiting for new data:

```plaintext
Waiting for data... (interrupt to abort)
```

Pressing Ctrl+C here does not kill less. It only stops following, so you can scroll and search. Press `F` again to resume. This is the habit that separates a calm on call engineer from one juggling three terminals.

---

## 6. Options and the LESS Variable

| Option | What it does | When to use it |
|---|---|---|
| -N | Shows line numbers | Sharing an exact line with a teammate |
| -S | Chops long lines instead of wrapping | JSON logs and wide CSV files; use the right arrow to scroll |
| -R | Shows colour codes as colours | Coloured output from git, grep or ls |
| -i | Smart case insensitive search | Almost always |
| -M | Long prompt with line numbers and percent | Knowing where you are in a big file |
| -X | Leaves the text on screen after you quit | Copying something after closing less |
| -F | Quits at once if the text fits one screen | Short outputs piped into less |

Instead of typing these every time, put your favourites in the `LESS` environment variable. less reads it on every start, and so do git and journalctl when they call less.

```bash
export LESS='-R -i -M -S'
export PAGER=less
```

*Add these two lines to ~/.bashrc so every less session gets colours, smart search, a long prompt and chopped lines.*

With `-M` on, the prompt tells you exactly where you are. On a 200,000 line test file opened on a Mac the bottom line looked like this; your file name and numbers will differ.

```plaintext
app.log lines 1-11/200000 0%
```

> **Note**
> 
> Be careful with `-N` on huge files. To jump to the end with line numbers on, less must count every line first, and you will see Calculating line numbers while it reads the whole file. Turn numbers on only when you need them.

---

## 7. Rahul's Incident, Replayed Properly

Here is the same Saturday evening once Rahul knows less. The whole investigation takes about 90 seconds.

1. **Check the size first:** `ls -lh /var/log/order-service/app.log` shows 2.3G, so cat and vim are out.
2. **Open at the end:** `less -i +G /var/log/order-service/app.log` opens instantly on the newest lines.
3. **Search backward:** `?exception` lands on the most recent stack trace.
4. **Filter the noise:** `&timeout` shows only timeout lines, and the first one is at 19:42:13.
5. **Read the context:** clear the filter with `&` and Enter, then press `b` to read the lines just before 19:42.
6. **Watch the fix land:** after the cache team restarts the overloaded Redis node, press `F` and watch the callbacks succeed in real time.

```bash
ls -lh /var/log/order-service/app.log
less -i +G /var/log/order-service/app.log
```

```plaintext
-rw-r----- 1 app adm 2.3G Nov 28 19:51 /var/log/order-service/app.log
```

Inside less, the `&timeout` filter showed lines like these, which pointed straight at the cache:

```plaintext
2026-11-28T19:42:13.118Z ERROR [http-nio-8080-exec-42] PaymentCallback - Redis call failed: io.lettuce.core.RedisCommandTimeoutException: Command timed out after 2 second(s)
2026-11-28T19:42:13.402Z ERROR [http-nio-8080-exec-17] PaymentCallback - Redis call failed: io.lettuce.core.RedisCommandTimeoutException: Command timed out after 2 second(s)
```

> 💡 **What changed**
> 
> The server, the file and the bug were exactly the same. What changed was opening the file in a way that costs nothing: jump to the end, search backward, filter, then follow. Rahul found the cause in 90 seconds instead of losing nine minutes and slowing the server down.

---

## 8. Common Myths

**✅ Pros**

- Reality: less reads on demand, so file size barely changes how fast it opens.
- Reality: Ctrl+C in follow mode only pauses; less keeps running.
- Reality: & filters lines inside less, so you often do not need a separate grep.
- Reality: man, git log and journalctl already use less, so the keys pay off everywhere.

**❌ Cons**

- Myth: big files must be opened in an editor to read them properly.
- Myth: Ctrl+C always exits whatever program you are in.
- Myth: you need grep first and less second for every search.
- Myth: less is an old tool nobody needs now that we have dashboards.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running cat on a huge log | The terminal scrolls for minutes and you see nothing | Use less +G and search backward |
| Opening production logs in vim | Large memory use and a risk of editing the file | Use less, which is read only |
| Searching forward from the top | You find the oldest error, not the latest | Press G, then search with ? |
| Turning on -N for a 10 GB file | less counts every line before jumping | Add line numbers only when needed |
| Forgetting an active & filter | Lines seem missing from the log | Look for & in the prompt and clear it |

---

## 10. Interview Questions on This Topic

less comes up as a practical question in Linux and on call rounds, often as "how would you read a huge log file?"

| Question | What a strong answer includes |
|---|---|
| How do you read a 5 GB log file? | less, not cat or vim, because it reads on demand; open with +G |
| less vs more? | less scrolls both ways and has search and filter; more is mostly forward only |
| How do you find the latest error? | G to jump to the end, then ?ERROR and n |
| less +F vs tail -f? | Both follow, but less lets you pause with Ctrl+C, scroll, search and resume with F |
| How do you show only matching lines? | &pattern inside less, and &!pattern to hide lines |

#### A weak answer and a strong one

> I would open the log file with less and scroll down until I find the error.

> I would check the size with ls -lh first. For anything large I open it with less -i +G, because less reads only what is on screen, so it opens instantly and does not eat RAM like vim. Then I search backward with ?exception to get the latest one, use &timeout to filter, and press F to follow the log while the fix rolls out.

The strong answer explains why less is fast, uses the exact keys and finishes with a real workflow. That tells the interviewer the candidate has actually done this during an incident.

---

## 11. Try This Today

Practise on a fake log in about 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

```bash
seq 1 300000 | awk '{ printf "2026-11-28 10:%02d INFO req=%d\n", $1 % 60, $1 }' > /tmp/practice.log
for i in 1000 150000 299000; do sed -i "${i}s/INFO/ERROR/" /tmp/practice.log; done
less -i -M +G /tmp/practice.log
```

*Create a 300,000 line practice log, plant three ERROR lines, then open it at the end.*

- **Search:** press `?error` and then `n` to walk back through all three planted errors.
- **Filter:** type `&ERROR` to see only those lines, then clear it with `&` and Enter.
- **Jump:** type `150000g` to land on a line by number, and `50%` for the middle.
- **Follow:** in a second terminal run `echo 'ERROR new' >> /tmp/practice.log` while less is in `F` mode and watch the line appear.

---

## 12. Key Takeaways

- less is a pager that reads files on demand, so even multi gigabyte logs open instantly with little memory.
- Space, b, g and G move you around; q quits; h shows help.
- Use G then ?pattern to find the latest error, n and N to move between matches, and &pattern to filter.
- F or less +F follows a live log, and Ctrl+C pauses without closing less.
- Put your favourite options such as -R -i -M -S in the LESS variable.
- Next up is **more**, which covers the older, simpler pager that is still there when less is missing on a minimal server or container.
