# more

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-more

Sneha was a DevOps engineer at an insurance tech company in Hyderabad. One weekday at 11:15 AM the service that turns approved policies into PDF documents started failing on Kubernetes. Customers who had just paid their premium were not getting their policy papers, and the queue climbed to 3,400 documents. The container's stdout only said `render failed`. The real details were in a 180 MB trace file inside the container at `/app/logs/render-trace.log`.

Sneha ran `kubectl exec` into the pod and typed `less`. The shell replied `less: not found`. The image had been stripped to the bone to pass a security scan, it ran as a non root user, and its root filesystem was read only, so `apt-get install less` failed too. Sneha spent 15 minutes trying to build a debug image while the queue kept growing. Then a teammate typed one command in the same shell: `more`. It was there all along.

![Map of this topic. At the top is more in a black box. Below it six parts in two rows: the simplest pager, one screen at a time. Files and pipes, headers, percent and limits. Keys you need, Space, Enter, slash and q. more or less, picking the right tool. Options that help, -d, -s, +N and +/text. And interview questions, what they really ask.](../images/linux-more/1796021965401-50115099.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What more Actually Is

> 💡 **In one line**
> 
> more is the original Unix pager: it shows text one screen at a time, waits for you to press a key, mostly moves forward only, and quits by itself when it reaches the end.

`more` first appeared in BSD Unix around 1978, long before `less`. On most Linux distributions today the program comes from the **util-linux** project, the same project that provides tools like `mount`, `lsblk` and `dmesg`. BusyBox, which powers many tiny images and rescue shells, has its own small `more` as well.

Because it is so old and so small, more turns up in places where nothing else does: minimal containers, recovery consoles, old Unix systems and even the Windows command prompt, which has its own `more`. You do not need to love it. You need to know it well enough to use it when it is the only pager on the box.

> **Note**
> 
> On macOS, `more` is actually `less` running in a compatibility mode, so it behaves a little differently from the Linux version described here. Practise on a real Linux machine or WSL.

---

## 2. How more Works

more reads enough text to fill your terminal, prints it, and shows a prompt on the last line. It then waits. Every key you press moves it forward, and when the text runs out it exits and drops you back at the shell.

![How more works, in two rows. Top row: more reads a screen from a file or pipe, shows the prompt --More--(12%), and waits for a key such as Space, Enter, slash or q. Bottom row: it moves forward a screen or a line, and at the end of the text more exits by itself.](../images/linux-more/1796021966014-344127647.png)

*more is a simple loop: show a screen, wait, move forward, and quit at the end.*

When you page a file, the prompt includes how far through you are. This is what the bottom line looks like on an Ubuntu 24.04 server while reading `/etc/services`; your percentage will differ.

```bash
more /etc/services
```

```plaintext
--More--(12%)
```

If more's output is not going to a terminal, for example when you redirect it to a file, it does not page at all. It simply copies the text through, just like `cat`.

---

## 3. The Keys You Need

Press `h` at the prompt for the full list. These are the ones that matter.

| Key | What it does |
|---|---|
| Space | Next screen |
| Enter | Next line |
| d | Scroll down 11 lines by default |
| b | Back one screen, only when reading a file |
| /pattern | Search forward for a regular expression |
| n | Jump to the next match of the last search |
| = | Show the current line number |
| :f | Show the file name and current line |
| v | Open the file in your editor at the current line |
| q | Quit |

Many keys take a number in front. `5` then Space moves five lines, and `3` then `/` with a pattern finds the third match. There is no key to jump to the end and no way to search backward, which is the biggest difference from less.

---

## 4. Options That Make more Useful

| Option | What it does | Example |
|---|---|---|
| -d | Friendlier prompt with a hint about Space and q | more -d app.log |
| -s | Squeezes many blank lines into one | more -s report.txt |
| -NUMBER | Sets how many lines a screen shows | more -20 app.log |
| +NUMBER | Starts at that line number | more +5000 app.log |
| +/pattern | Starts two lines before the first match | more +/timeout app.log |

```bash
more -d +/FontNotFound /app/logs/render-trace.log
```

*Start at the first line containing FontNotFound, with the helpful prompt.*

With `-d` the prompt explains itself, which helps on a stressful day. On Ubuntu 24.04 it looks like this:

```plaintext
--More--(3%)[Press space to continue, 'q' to quit.]
```

If you always want certain options, set them in the `MORE` environment variable. more reads it every time it starts, the same way less reads `LESS`.

```bash
export MORE='-d -s'
```

*Add to ~/.bashrc so every more session gets the helpful prompt and squeezed blank lines.*

---

## 5. Files, Pipes and Their Limits

Give more several files and it prints a header before each one, so you always know which file you are reading. Press `:n` to skip to the next file and `:p` to go back to the previous one.

```bash
more /etc/hostname /etc/machine-id
```

On an Ubuntu 24.04 server the output starts like this; your host name and machine ID will differ.

```plaintext
::::::::::::::
/etc/hostname
::::::::::::::
ip-10-0-3-21
::::::::::::::
/etc/machine-id
::::::::::::::
ec2b7f3a91d64c0e8f5a2d17c4b9e306
```

Pipes work too, which is handy for long command output.

```bash
ps aux | more
dmesg | more -d
```

*Page long command output one screen at a time.*

- **No percentage:** with a pipe, more cannot know the total size, so the prompt is just `--More--`.
- **No going back:** the `b` key needs a real file to reread, so it does not work on piped input.
- **No follow mode:** more cannot watch a log grow. Use `tail -f` for that.

---

## 6. more or less: Picking the Right Tool

| Feature | more | less |
|---|---|---|
| Scroll forward | Yes | Yes |
| Scroll backward | Files only, with b | Always |
| Search backward | No | Yes, with ? |
| Filter matching lines | No | Yes, with & |
| Follow a growing file | No | Yes, with F |
| Exits at end of file | Yes, by default | No, waits for q |
| Found on minimal systems | Very often | Often missing |

The rule is simple. If less is installed, use less. If it is not, more is usually still there, and it is far better than flooding your terminal with cat.

![Decision flow for paging long text. It starts with you need to page through long text. First question: is less installed? If yes, use less, which can scroll back, filter and follow. If no, the next question is: is more there? If yes, use more with +/pattern and -d. If no, use head, tail and grep to read the text in small slices.](../images/linux-more/1796021966740-390535976.png)

*Reach for less first, more second, and small slices with head, tail and grep last.*

---

## 7. Sneha's Incident, Replayed Properly

The renderer pod ran with a locked down security context. That is good practice, and it is also why nothing could be installed inside it.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: policy-renderer
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
  containers:
    - name: renderer
      image: registry.example.com/policy-renderer:2.14.0
      securityContext:
        readOnlyRootFilesystem: true
        allowPrivilegeEscalation: false
      volumeMounts:
        - name: logs
          mountPath: /app/logs
  volumes:
    - name: logs
      emptyDir: {}
```

*A non root user and a read only root filesystem block apt, while /app/logs stays writable through an emptyDir volume.*

Here is the same morning once Sneha reaches for more first. It takes about four minutes.

1. **Get a shell:** `kubectl exec -it policy-renderer -- sh`.
2. **Check the pager:** `less` is not found, so do not fight it; `command -v more` prints a path.
3. **Jump to the problem:** `more -d +/FontNotFound /app/logs/render-trace.log` opens right at the first failure.
4. **Read around it:** press Space twice, then `n` to confirm every failure has the same cause.
5. **Fix the cause:** a ConfigMap change that morning had set `FONT_DIR` to the wrong path. Revert it and restart the deployment.
6. **Confirm:** the queue of 3,400 documents drains in about nine minutes.

Inside the pod the first attempts and the working command looked like this:

```plaintext
$ less /app/logs/render-trace.log
sh: 1: less: not found
$ command -v more
/usr/bin/more
$ more -d +/FontNotFound /app/logs/render-trace.log

...skipping
2026-11-27 11:02:41.218 INFO  TemplateLoader - loaded template policy-v7.hbs
2026-11-27 11:02:41.240 INFO  PdfRenderer - rendering policy HYD-2026-884213
2026-11-27 11:02:41.305 ERROR PdfRenderer - FontNotFound: NotoSansTelugu-Regular.ttf not found in /opt/fonts
--More--(3%)[Press space to continue, 'q' to quit.]
```

> 💡 **What changed**
> 
> Sneha did not need a new image, root access or a different tool. The pager that ships almost everywhere was enough to read a 180 MB file and land on the exact error. Knowing the humble fallback turned a 15 minute struggle into a four minute fix.

> **Note**
> 
> For a longer term answer, `kubectl debug` can attach an ephemeral debug container with its own tools to a running pod. That needs the cluster to allow it, so knowing more is still the fastest first step.

---

## 8. Common Myths

**✅ Pros**

- Reality: more is still shipped by util-linux and BusyBox and appears on minimal systems.
- Reality: more can search forward with /pattern and start at a match with +/pattern.
- Reality: on a file, b moves back a screen; only piped input is forward only.
- Reality: on macOS, more is really less, so test Linux behaviour on Linux.

**❌ Cons**

- Myth: more is dead and no modern system has it.
- Myth: more cannot search at all.
- Myth: more can never go backward.
- Myth: more behaves the same on every operating system.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving up when less is missing | Minutes lost building debug images | Check command -v more first |
| Using cat on a big file in a pod | The terminal floods and the useful line scrolls away | Use more +/pattern to jump to it |
| Expecting b to work on a pipe | Nothing happens and you lose your place | Save output to a file or use less |
| Using more to watch a live log | more exits at the end and misses new lines | Use tail -f or less +F |
| Testing more on a Mac | You learn less behaviour, not Linux more | Practise on Linux or WSL |

---

## 10. Interview Questions on This Topic

more usually appears next to less as a comparison question, or as a practical question about debugging minimal containers.

| Question | What a strong answer includes |
|---|---|
| What is the difference between more and less? | less scrolls both ways, searches backward, filters and follows; more is mostly forward only |
| Why would you still use more? | It is often the only pager on minimal images and rescue shells |
| How do you start more at a match? | more +/pattern file |
| Can more go backward? | Yes with b on a file, not on piped input |
| How do you read a big log in a locked down pod? | more or head and tail inside it, or kubectl debug with tools |

#### A weak answer and a strong one

> more is an old version of less, so I would never use it.

> more is the original pager. It goes forward one screen at a time and exits at the end, and on files it can go back with b, but it cannot search backward, filter or follow like less can. I still use it in minimal containers. Last month a pod had a read only root filesystem and no less, so I ran more +/FontNotFound on the trace file and found the bad config in a few minutes.

The strong answer compares the two fairly, knows the exact limits and shows a situation where the older tool was the right call. Interviewers like candidates who can work with what is on the box.

---

## 11. Try This Today

Do this on any Linux machine, WSL, or a free tier cloud instance in about 10 minutes.

```bash
seq 1 5000 | sed 's/^/line /' > /tmp/more-practice.txt
sed -i '3500s/$/ TIMEOUT here/' /tmp/more-practice.txt
more -d +/TIMEOUT /tmp/more-practice.txt
```

*Create a 5,000 line file, plant one marker line, and open more right at it.*

- **Move:** press Space, Enter and `b` and watch the percentage in the prompt change.
- **Locate:** press `=` to see the line number and `:f` to see the file name.
- **Compare:** run `cat /tmp/more-practice.txt | more` and notice the percentage is gone and `b` no longer works.
- **Contrast:** open the same file with `less` and try `G` and `?TIMEOUT`, which more cannot do.

---

## 12. Key Takeaways

- more is the original pager: one screen at a time, mostly forward, and it exits at the end.
- Space, Enter, /pattern, n and q cover most of what you need.
- +NUMBER and +/pattern start more at a line or a match; -d gives a friendlier prompt.
- On piped input there is no percentage and no going back.
- Use less when it exists; use more when it is the only pager on a minimal box.
- Next up is **head**, which shows how to read just the first lines or bytes of a file without opening the rest of it.
