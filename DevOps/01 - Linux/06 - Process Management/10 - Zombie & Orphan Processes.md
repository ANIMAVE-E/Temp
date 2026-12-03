# Zombie & Orphan Processes

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-zombie-orphan-processes

Ruhi was a DevOps engineer at a B2B SaaS company in Hyderabad. One of their services generated invoice PDFs for about 600 business customers. It was a Node.js app in Kubernetes that used Puppeteer to drive a headless Chromium browser for every PDF. It worked well, until it did not. Every third day, around 11 AM, PDF generation stopped and the logs filled with `spawn /usr/bin/chromium EAGAIN`. By the time anyone noticed, 2,300 invoices were stuck in the queue.

The team's fix was a calendar reminder to restart the pods every two days. Ruhi hated that. One morning, before restarting, Ruhi opened a shell in the failing pod and ran `top`. The header said **1019 zombie**. The pod had a limit of 1024 processes, and almost all of them were dead processes that nobody had cleaned up. This lesson explains what that means and how Ruhi fixed it with one line in a Dockerfile.

![Map of this topic. A black header node reads Zombie and Orphan Processes. It points to a dashed box with six parts: how a process ends, covering exit, wait and reaping; spotting zombies with ps, top and /proc; making and fixing one with fork and waitpid; orphans, adopted by PID 1; containers, why PID 1 matters; and interview questions, what they really ask.](../images/linux-zombie-orphan-processes/1796021440439-129311636.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Zombie and Orphan Processes Actually Are

> 💡 **In one line**
> 
> A **zombie** is a process that has finished but whose parent has not yet collected its exit status, and an **orphan** is a process that is still running after its parent has died, so it gets a new parent, usually PID 1.

They sound alike but they are opposites. A zombie is *dead* and waiting for its parent. An orphan is *alive* and has lost its parent. Orphans are normal and harmless; Linux simply hands them to a new parent. Zombies are also normal for a split second after every process exits. They become a problem only when a parent never collects them and they pile up.

> A zombie is not a process that is using resources. It is a process ID that nobody has signed off yet.

---

## 2. How a Process Ends: exit, wait and the Parent

Every process except PID 1 is created by a parent, usually with `fork()` followed by `exec()`. When the child finishes, the kernel frees its memory, open files and most of its state straight away. It keeps one small thing: an entry in the process table with the PID, the exit code and some resource usage numbers. That entry waits for the parent to ask "how did my child end?" by calling `wait()` or `waitpid()`. Collecting it is called **reaping**.

![Process lifecycle, top to bottom. A parent forks a child and the child gets its own PID. The child runs and exits; memory is freed but the status is kept. A yellow decision asks: has the parent called wait()? If yes, the child is reaped and its PID and entry are removed, shown in black. If no, it becomes a zombie in state Z, shown as defunct, in grey. If the parent then exits, PID 1 adopts the zombie and reaps it.](../images/linux-zombie-orphan-processes/1796021441157-310452858.png)

*Exit frees almost everything. wait() frees the rest.*

The kernel also sends the parent a `SIGCHLD` signal when a child exits. Well written programs either handle that signal and call `waitpid()`, or set `SIGCHLD` to be ignored, which tells Linux to reap children automatically. Shells like bash do this for you, which is why you rarely see zombies from commands you type.

|  | Zombie | Orphan |
|---|---|---|
| Is it running? | No, it has already exited | Yes, still running |
| State in ps | Z, shown as defunct | Whatever it is doing: R, S, D |
| Who is the parent? | The original parent, which is not calling wait() | PID 1 or the nearest subreaper |
| Uses memory or CPU? | No, only a process table entry and a PID | Yes, like any process |
| Can kill remove it? | No, it is already dead | Yes, like any process |
| Is it a problem? | Only when many pile up | Usually not |

---

## 3. Spotting Zombies on a Server

The quickest check is the `top` header. These lines are from inside Ruhi's failing pod, a Debian 12 based image; your numbers will differ.

```plaintext
Tasks: 1024 total,   1 running,   4 sleeping,   0 stopped, 1019 zombie
%Cpu(s):  3.1 us,  1.2 sy,  0.0 ni, 95.4 id,  0.0 wa,  0.0 hi,  0.3 si,  0.0 st
```

To list them, filter `ps` on the STAT column. Zombies have a state starting with `Z`.

```bash
ps -eo pid,ppid,stat,args | awk 'NR == 1 || $3 ~ /^Z/' | head -5
```

*Keep the header line and every row whose state starts with Z.*

```plaintext
    PID    PPID STAT COMMAND
  48211       1 Z    [chromium] <defunct>
  48215       1 Z    [chromium] <defunct>
  48219       1 Z    [chromium] <defunct>
  48230       1 Z    [chromium] <defunct>
```

The PPID column is the important part. A zombie only goes away when its parent reaps it, so you need to know who the parent is. This one liner counts zombies per parent:

```bash
ps -eo ppid=,stat= | awk '$2 ~ /^Z/ {print $1}' | sort | uniq -c | sort -rn | head -3
ps -o pid,args -p 1
```

```plaintext
   1019 1
    PID COMMAND
      1 node server.js
```

All 1,019 zombies belonged to PID 1, and inside this container PID 1 was `node server.js`. You can confirm a single process from `/proc` as well:

```bash
grep -E '^(State|PPid)' /proc/48211/status
cat /sys/fs/cgroup/pids.max /sys/fs/cgroup/pids.current
```

```plaintext
State:	Z (zombie)
PPid:	1
1024
1024
```

Zombies still count against the cgroup `pids.max` limit until they are reaped. With 1,024 out of 1,024 used, the next `fork()` fails with `EAGAIN`, which is exactly the error in Ruhi's logs.

---

## 4. Making a Zombie on Purpose, Then Fixing It

The best way to understand zombies is to create one. This Python script forks a child that exits at once, and the parent never calls wait.

```python
import os
import time

pid = os.fork()
if pid == 0:
    os._exit(0)
print(f"parent {os.getpid()} child {pid}", flush=True)
time.sleep(120)
```

*zombie.py: the child exits straight away, and the parent sleeps for two minutes without reaping it.*

```bash
python3 zombie.py &
sleep 1
ps -o pid,ppid,stat,args --ppid "$!"
```

```plaintext
parent 6120 child 6121
    PID    PPID STAT COMMAND
   6121    6120 Z    [python3] <defunct>
```

Now try to kill it with `kill -9 6121`. Nothing changes, because you cannot kill something that has already exited. The fix belongs in the parent: call `waitpid()`.

```python
import os
import time

pid = os.fork()
if pid == 0:
    os._exit(3)
_, status = os.waitpid(pid, 0)
print(f"child {pid} exited with code {os.waitstatus_to_exitcode(status)}", flush=True)
time.sleep(120)
```

*reap.py: the parent waits for the child and reads its exit code, so no zombie is left behind.*

```plaintext
child 6188 exited with code 3
```

Run the same `ps` check against `reap.py` and it prints only the header. When you cannot change the parent's code, you have three choices: get the parent to call wait (some programs do it when sent `SIGCHLD`), restart or kill the parent so PID 1 adopts and reaps the zombies, or put a proper init process in front of it.

---

## 5. Orphans and Who Adopts Them

When a parent exits before its child, the child is not killed. The kernel re-parents it to the nearest **subreaper** above it, or to PID 1 if there is none. On a normal server PID 1 is `systemd`, which reaps everything it adopts, so orphans never become stuck zombies there.

```bash
bash -c 'sleep 300 & echo "child $!"'
ps -o pid,ppid,stat,args -C sleep
```

*The inner bash starts sleep in the background and exits immediately, leaving sleep as an orphan.*

Over SSH on an Ubuntu 24.04 server the output looks like this; your PIDs will differ.

```plaintext
child 9142
    PID    PPID STAT COMMAND
   9142       1 S    sleep 300
```

The PPID is now 1. On a desktop session you may instead see the PID of `systemd --user`, because it marks itself as a subreaper with `prctl(PR_SET_CHILD_SUBREAPER)`. Orphans are how daemons and `nohup` jobs keep running after you log out, so they are often intentional.

> **Note**
> 
> Orphans are fine. Orphans that end up under a PID 1 that does not reap are where zombies come from. That is the container problem in the next section.

---

## 6. Why Containers Collect Zombies

In a container, the first process you start becomes PID 1 inside its own PID namespace. Every orphan in that container is adopted by it. If PID 1 is a real init, that is fine. If PID 1 is your app, like `node server.js` or `python app.py`, it usually only waits for children it started itself. Grandchildren that get re-parented to it are never reaped.

![How the zombies built up in Ruhi's pod, in two rows. First row: Chromium helper processes outlive their parent, the orphans are adopted by PID 1 which is node, and node never waits for unknown children, highlighted in yellow. Second row: zombies pile up, 1,019 in three days, highlighted in yellow; the pids.max limit of 1024 is reached; and spawn fails with EAGAIN so PDFs stop, in black.](../images/linux-zombie-orphan-processes/1796021441767-762823781.png)

*The app never asked to be an init system, but as PID 1 it became one.*

The standard fix is a tiny init such as **tini** as PID 1. It starts your app as its child, forwards signals like `SIGTERM` to it, and reaps every zombie it adopts. Docker can add one for you with `docker run --init`, and Docker Compose has `init: true`. For Kubernetes, bake it into the image:

```dockerfile
FROM node:22-bookworm-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends tini=0.19.0-1 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
USER 1000
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["node", "server.js"]
```

*The Chromium install lines are left out to keep it short. ENTRYPOINT makes tini PID 1 and CMD becomes its child.*

Another Kubernetes option is to share the process namespace between containers in a pod. The pod's pause container then becomes PID 1 and reaps zombies for everyone.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-pdf
spec:
  replicas: 3
  selector:
    matchLabels:
      app: invoice-pdf
  template:
    metadata:
      labels:
        app: invoice-pdf
    spec:
      shareProcessNamespace: true
      containers:
        - name: app
          image: registry.example.com/invoice-pdf:2.8.1
          ports:
            - containerPort: 3000
```

*With `shareProcessNamespace: true`, containers in the pod can also see each other's processes, so only use it when that is acceptable.*

---

## 7. Ruhi's Fix, Replayed Properly

Here is how Ruhi went from restarting pods every two days to never thinking about it again.

1. **Measure:** `top` in the pod showed 1,019 zombies, and `pids.current` was 1024 of 1024.
2. **Find the parent:** the per parent count showed every zombie under PID 1, which was `node server.js`.
3. **Understand why:** Chromium helper processes outlived the browser process, became orphans, and were adopted by node, which never reaps unknown children.
4. **Fix the image:** installed tini and set `ENTRYPOINT ["/usr/bin/tini", "--"]`, so node runs as a child of a real init.
5. **Verify:** after the rollout, `ps -o pid,args -p 1` showed `/usr/bin/tini -- node server.js`, and the zombie count stayed at 0 under load.
6. **Remove the workaround:** deleted the two day restart reminder and added an alert on `pids.current` above 80% of `pids.max`.

> 💡 **What actually changed**
> 
> The app code did not change at all. Ruhi stopped asking a Node.js web server to do the job of an init system. Thirty days later the pods had not been restarted once, and no invoice got stuck in the queue.

---

## 8. Common Myths

**✅ Pros**

- Reality: a zombie holds no memory or CPU, only a PID and a process table entry.
- Reality: kill -9 cannot remove a zombie; the parent must reap it or exit.
- Reality: orphans are normal and are adopted by PID 1 or a subreaper.
- Reality: every process is briefly a zombie; only ones that stay are a bug.

**❌ Cons**

- Myth: zombies eat RAM and slow the server down.
- Myth: kill -9 on the zombie PID will clean it up.
- Myth: an orphan process is always a bug that must be killed.
- Myth: seeing one zombie in top means the server is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running kill -9 on zombies | Nothing happens and time is wasted during an incident | Find the parent with the PPID column and deal with it |
| Rebooting the server to clear zombies | Every healthy service goes down for nothing | Restart only the parent service that is not reaping |
| Running the app as PID 1 in a container | Orphans are never reaped and zombies pile up | Use tini, docker run --init or Compose init: true |
| Restarting pods on a schedule | The bug stays and returns under heavier load | Fix the reaping and alert on pids.current |
| Confusing orphans with zombies | Killing healthy background daemons | Check the STAT column: Z is a zombie, S or R is alive |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a zombie process? | Exited child whose parent has not called wait(), state Z, holds only a PID and exit status |
| How do you get rid of zombies? | Parent reaps with waitpid or ignores SIGCHLD, or the parent exits and PID 1 reaps them |
| What is an orphan? | Running process whose parent died, re-parented to PID 1 or a subreaper |
| Why can zombies take down a service? | They hold PIDs, so pids.max or pid_max fills up and fork fails with EAGAIN |
| Why use tini in containers? | The app becomes PID 1 and may not reap orphans or forward signals; tini does both |

#### A weak answer and a strong one

> A zombie is a process that is stuck and you have to kill it with kill -9.

> A zombie is a child that has exited but whose parent has not called wait(), so the kernel keeps its PID and exit status. It uses no memory, and kill cannot remove it because it is already dead. I find the parent through the PPID column and either fix the parent's reaping or restart it so PID 1 adopts and reaps the zombies. In one Kubernetes pod, 1,019 zombies under node as PID 1 filled pids.max, and adding tini as the entrypoint fixed it for good.

The strong answer explains the mechanism, says why kill does not work, gives the real fix through the parent, and ends with a measured incident.

---

## 11. Try This Today

On any Linux VM, WSL or free tier cloud instance, about 15 minutes.

- **Make a zombie:** save `zombie.py` from section 4, run it in the background and confirm the Z state with `ps -o pid,ppid,stat,args --ppid`.
- **Try to kill it:** run `kill -9` on the zombie PID and see that it stays.
- **Clear it properly:** kill the parent Python process and check again; PID 1 adopts and reaps the zombie.
- **Make an orphan:** run the `bash -c 'sleep 300 & ...'` example and check that its PPID is 1.
- **Containers:** if you have Docker, compare `docker run --rm alpine:3.20 ps` with `docker run --rm --init alpine:3.20 ps` and see who is PID 1.

---

## 12. Key Takeaways

- A zombie has exited but has not been reaped; an orphan is still running but has lost its parent.
- Zombies use no memory or CPU, but each holds a PID, and too many make fork fail with EAGAIN.
- You cannot kill a zombie; the parent must call wait(), or exit so PID 1 can reap it.
- On a host, systemd as PID 1 reaps orphans; in a container your app is PID 1 unless you add tini or --init.
- Count zombies per parent with ps and the PPID column, and alert on pids.current before it reaches pids.max.
- Next up is **init vs systemd**, which explains what PID 1 really is on a Linux server, how the old SysV init worked and why almost every distribution moved to systemd.
