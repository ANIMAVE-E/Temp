# PID & PPID

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-pid-ppid

Aanya was on call for a B2B SaaS company in Gurugram that sold a CRM to about 600 businesses. The CRM API ran under gunicorn with 8 worker processes on a 16 GB Ubuntu server. One Tuesday at 3:40 PM an alert fired: memory at 94%. `ps` showed one gunicorn worker, PID 31877, holding 3.1 GB of RAM because of a memory leak in a PDF export feature.

Aanya ran `kill -9 31877`. Memory dropped, and within one second a brand new gunicorn process appeared with PID 32410. Twenty minutes later it had grown to 1.4 GB. Aanya killed it again, and again a new one appeared. After 45 minutes of whack a mole, a senior engineer looked over and asked one question: "Who is the parent?"

![Map of this topic. In the centre is PID and PPID. Around it are six parts: what they are, a number and its parent. How PIDs are given, counting up and reuse. Finding them with dollar PPID, ps and pgrep. The process tree with pstree and Main PID. Orphans and containers, reparenting and PID 1. And interview questions, what they really ask.](../images/linux-pid-ppid/1796021549557-388357381.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What PID and PPID Are

> 💡 **In one line**
> 
> A PID (process ID) is the unique number the kernel gives each running process, and the PPID (parent process ID) is the PID of the process that created it, which links every process into one family tree.

In the last topic you saw that every process is born when a parent calls `fork()`. The kernel records two numbers at that moment: the new child's own **PID**, and the parent's PID as the child's **PPID**. Commands like `kill`, `top`, `strace` and `/proc` all work with PIDs, so this number is your handle on any process.

The PPID matters just as much. Many programs, like gunicorn, nginx, PostgreSQL and Apache, run a parent (master) process that starts and watches worker children. If you act only on the child, the parent simply replaces it. That is exactly what kept happening to Aanya.

> The PID tells you who a process is. The PPID tells you who is responsible for it.

---

## 2. How PIDs Are Given Out

The kernel hands out PIDs counting upwards. When it reaches the maximum it wraps around and reuses the lowest free numbers. The outputs below are from an Ubuntu 24.04 server; your numbers will differ.

```bash
cat /proc/sys/kernel/pid_max
```

*The highest PID before numbers wrap around.*

```plaintext
4194304
```

The kernel's built in default is 32768, but systemd raises it to 4194304 on 64 bit systems, so a busy Ubuntu 24.04 server can run millions of processes before numbers are reused. Reuse still happens, though, which is why an old PID written in a file can later point at a completely different process.

#### A few PIDs are special

```bash
ps -o pid,ppid,comm -p 1,2
```

*PID 1 and PID 2 are started by the kernel itself, so their parent shows as 0.*

```plaintext
    PID    PPID COMMAND
      1       0 systemd
      2       0 kthreadd
```

| PID | Process | Role |
|---|---|---|
| 0 | Idle task (swapper) | Runs when the CPU has nothing to do; never shown as a normal process |
| 1 | systemd (init) | First user space process, parent of all services, adopts orphans |
| 2 | kthreadd | Parent of all kernel threads, shown in square brackets in ps |

---

## 3. Finding PIDs and Parents

#### Inside your own shell

```bash
echo $$
bash -c 'echo "child $$, parent $PPID"'
sleep 300 &
echo $!
```

*`$$` is the current shell's PID, `$PPID` its parent's PID, and `$!` the PID of the last background job.*

```plaintext
24518
child 24533, parent 24518
[1] 24540
24540
```

The child bash printed its own PID 24533, and its parent is 24518, the shell you typed into.

#### For any process on the server

```bash
ps -o pid,ppid,user,rss,cmd -p 31877
ps -o ppid= -p 31877
pgrep -P 31790 | wc -l
```

*Show a process with its parent, print only the PPID, then count the children of PID 31790.*

```plaintext
    PID    PPID USER       RSS CMD
  31877   31790 crm      3251840 /opt/crm/venv/bin/python3 /opt/crm/venv/bin/gunicorn --workers 8 --bind 127.0.0.1:8000 app:app
  31790
8
```

This was the answer to the senior engineer's question. Worker 31877 had a parent, PID 31790, and that parent had 8 children. The `PPid` line in `/proc/31877/status` shows the same number.

> **Note**
> 
> The RSS column is in kilobytes. 3,251,840 KB is about 3.1 GB, which matched the alert.

---

## 4. Reading the Process Tree

Following PPIDs upwards from any process always leads to PID 1. Drawn out, that gives a tree.

![A process tree. At the top, in black, systemd with PID 1 and PPID 0. It has two children: sshd with PID 812 and PPID 1, and the yellow gunicorn master with PID 31790 and PPID 1. Under sshd is bash with PID 24518 and PPID 24511. Under the gunicorn master are two workers, PID 31877 and PID 31878, each with PPID 31790.](../images/linux-pid-ppid/1796021550316-368382237.png)

*Each process points to its parent. Follow the arrows up and you always reach systemd.*

Between sshd and bash there is usually a per session sshd process, which is why bash's parent is 24511 and not 812. Two commands show the real tree on a server.

```bash
pstree -p 31790
```

*`pstree -p` draws the tree below a PID with every PID shown.*

```plaintext
gunicorn(31790)─┬─gunicorn(31877)
                ├─gunicorn(31878)
                ├─gunicorn(31879)
                ├─gunicorn(31880)
                ├─gunicorn(31881)
                ├─gunicorn(31882)
                ├─gunicorn(31883)
                └─gunicorn(31884)
```

```bash
systemctl status crm --no-pager | head -8
```

*For a systemd service, `Main PID` is the parent you want.*

```plaintext
● crm.service - CRM API (gunicorn)
     Loaded: loaded (/etc/systemd/system/crm.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-11-28 10:14:22 IST; 3 days ago
   Main PID: 31790 (gunicorn)
      Tasks: 9 (limit: 19101)
     Memory: 9.8G (peak: 10.4G)
        CPU: 6h 12min 40.115s
     CGroup: /system.slice/crm.service
```

---

## 5. Orphans and Reparenting

What happens to a child when its parent exits first? It becomes an **orphan**, and the kernel immediately gives it a new parent: PID 1, or the nearest ancestor marked as a subreaper. Nothing is lost; the orphan keeps running.

```bash
bash -c 'sleep 300 & echo "child $!"'
ps -o pid,ppid,cmd -p 24561
```

*The inner bash starts sleep in the background and exits at once, leaving sleep as an orphan.*

```plaintext
child 24561
    PID    PPID CMD
  24561       1 sleep 300
```

The PPID changed to 1. On a server over SSH it is usually 1. On a desktop it may be the PID of a `systemd --user` process, which acts as a subreaper for that user's session. PID 1 also collects the exit codes of adopted children, so orphans do not stay as zombies after they finish.

---

## 6. PIDs Inside Containers

Containers use a **PID namespace**, so a process can have two PIDs at once: one inside the container and a different one on the host. Your app is usually PID 1 inside its container.

```bash
docker inspect -f '{{.State.Pid}}' crm-api
docker exec crm-api cat /proc/1/comm
```

*The first command shows the host PID; the second asks the container what its own PID 1 is.*

```plaintext
51244
gunicorn
```

Being PID 1 has a catch. The kernel does not apply the default action of a signal like SIGTERM to PID 1 unless that process installed a handler for it. If your app is not written to handle SIGTERM, `docker stop` waits 10 seconds and then sends SIGKILL. Use the exec form of `CMD` so your real app is PID 1, and use an app that handles SIGTERM, like gunicorn, or run the container with `docker run --init` to add a tiny init as PID 1.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER 1000:1000
EXPOSE 8000
CMD ["gunicorn", "--workers", "4", "--bind", "0.0.0.0:8000", "app:app"]
```

*Exec form CMD: gunicorn itself is PID 1 and receives SIGTERM directly. With the shell form, PID 1 is /bin/sh, which may not pass the signal on.*

---

## 7. Aanya's Leak, Fixed Properly

Once Aanya looked at the parent, the behaviour made sense. The gunicorn master's whole job is to keep 8 workers alive. Every time a worker died, the kernel sent the master a SIGCHLD signal, and the master forked a replacement.

![Flow in two rows. Top row: kill -9 31877, the worker dies. Then, in yellow, the kernel tells the parent by sending SIGCHLD to PID 31790. Then the master forks a fresh worker. Bottom row: new PID 32410 with the same code and the same leak. Then, in yellow, the real fix is to act on the parent. The black outcome box says max-requests and a HUP reload.](../images/linux-pid-ppid/1796021550909-431292691.png)

*Killing a child only triggers the parent to replace it. The fix lives at the parent.*

1. **Find the parent:** `ps -o ppid= -p 31877` returned 31790, the gunicorn master.
2. **Confirm it is the service:** `systemctl status crm` showed `Main PID: 31790`.
3. **Recycle workers gracefully:** `sudo systemctl reload crm`, which sends SIGHUP to the master so it starts fresh workers and lets old ones finish their requests.
4. **Contain the leak:** add `--max-requests 1000 --max-requests-jitter 100` so each worker is replaced after about 1,000 requests.
5. **Fix the cause:** the team found the PDF export kept every page in a global list and patched it the next day.

```plaintext
[Service]
User=crm
WorkingDirectory=/opt/crm
ExecStart=/opt/crm/venv/bin/gunicorn --workers 8 --max-requests 1000 --max-requests-jitter 100 --bind 127.0.0.1:8000 app:app
ExecReload=/bin/kill -s HUP $MAINPID
Restart=on-failure
```

*The `[Service]` part of `/etc/systemd/system/crm.service`. `$MAINPID` is the master's PID, so a reload always signals the parent.*

Memory on the server never went above 60% again, even before the leak was patched. Nobody needed to remember a PID, because systemd tracked the parent for them.

> 💡 **What changed**
> 
> Aanya stopped treating a worker PID as the thing to fix. Workers come and go, and their PIDs change every time. The parent is stable and in charge, so every action, reload, restart or config change, is now aimed at the parent through systemd.

---

## 8. Common Myths

**✅ Pros**

- Reality: PIDs are reused once numbers wrap, so an old PID can point at a new process.
- Reality: killing a managed child often just makes the parent start a new one.
- Reality: an orphan keeps running and is adopted by PID 1 or a subreaper.
- Reality: inside a container your app is often PID 1, which changes signal handling.

**❌ Cons**

- Myth: a PID belongs to one process forever.
- Myth: killing the busy worker always solves the problem.
- Myth: when a parent dies, all its children die with it.
- Myth: a process has the same PID inside and outside a container.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Killing worker PIDs one by one | The master respawns them endlessly | Find the PPID and reload or fix the parent |
| Trusting an old PID file | The PID may now belong to another process | Use systemctl or check the command with ps first |
| Using kill -9 on the master | Workers are orphaned and no cleanup runs | Use systemctl stop or SIGTERM on the master |
| Shell form CMD in Dockerfiles | The app may never see SIGTERM and gets killed after 10 seconds | Use exec form CMD or docker run --init |
| Hard coding PIDs in scripts | PIDs change on every restart | Look them up with pgrep or $MAINPID |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are PID and PPID? | Unique process number, and the PID of the creator, forming a tree up to PID 1 |
| What is PID 1? | systemd or init, starts services, adopts orphans, reaps their exit codes |
| What happens to an orphan? | Reparented to PID 1 or the nearest subreaper and keeps running |
| Why does a killed worker come back? | The master gets SIGCHLD and forks a replacement |
| Why is PID 1 special in a container? | PID namespace, default signal actions do not apply, use exec form or an init |

#### A weak answer and a strong one

> PID is the process ID and PPID is the parent ID. I use them to kill processes.

> A PID is the kernel's unique number for a process, and the PPID is the PID of the process that forked it, so every process forms a tree back to PID 1. In practice the PPID tells me who will react when I touch a process. When a leaking gunicorn worker kept coming back, I followed its PPID to the master, reloaded it with systemctl so it sent SIGHUP, and added max-requests so workers recycle on their own.

The strong answer explains the tree, links PPID to real behaviour and shows the right target for the fix.

---

## 11. Try This Today

Use WSL, a local VM or a free tier Ubuntu instance. About 15 minutes.

- **Know your shell:** run `echo $$ $PPID`, then `ps -o pid,ppid,cmd -p $$` and match the numbers.
- **Climb the tree:** run `pstree -p -s $$` to see every ancestor of your shell up to systemd.
- **Make an orphan:** run the `bash -c 'sleep 300 & echo "child $!"'` example and check that the PPID becomes 1.
- **Watch a respawn:** install nginx, run `pgrep -a nginx`, kill one worker with `sudo kill PID`, and run pgrep again to see a new worker PID with the same parent.

---

## 12. Key Takeaways

- A PID is a process's unique number; the PPID is the PID of the process that created it.
- PIDs count upwards and are reused after they wrap, so never trust an old PID blindly.
- Use $$, $PPID, $!, ps -o pid,ppid, pgrep -P and pstree -p to read the family tree.
- Orphans are adopted by PID 1 or a subreaper; in containers your app is often PID 1.
- When a child keeps coming back, act on its parent, ideally through systemctl.
- Next up is **ps**, which shows how to list, filter, sort and format processes so you can answer any question about what is running on a server.
