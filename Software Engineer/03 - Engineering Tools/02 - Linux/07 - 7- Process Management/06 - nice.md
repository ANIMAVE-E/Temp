# nice

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/nice

Every process competes for CPU. `nice` lets you say that some work matters less than everything else.

---

## 1. The Scale

![The nice scale from minus twenty to plus nineteen](../images/nice/1785567735890-721451533.png)

The number runs from -20 to +19. Confusingly, a higher number means lower priority.

Think of it as how nice this process is being to the others. A nice process steps aside. A process at -20 does not.

```bash
nice -n 10 tar czf backup.tar.gz /home     # run this politely
nice -n 19 ./long-job.sh                   # only when nothing else wants CPU
```

---

## 2. Only root Can Raise Priority

```bash
nice -n -5 ./job.sh
nice: cannot set niceness: Permission denied
```

Anyone can make their own work less important. Making it more important needs `sudo`, otherwise every user would simply set themselves to -20 and the scale would mean nothing.

---

## 3. A Real-Life Analogy

Standing aside in a queue.

You let people through when they arrive. You still get served, just not while anyone else is waiting. Nobody needs permission to be polite, and jumping the queue is a different matter.

---

## 4. When It Actually Helps

- A backup or archive job that must not slow down a live service.
- A compile running on the machine you are also using.
- Batch processing on a shared server.
- Anything long running that nobody is waiting on.

```bash
nice -n 15 rsync -a /data /backup
```

On an idle machine the nice job runs at full speed. It only steps back when something else wants the CPU, which is exactly the behaviour you want.

---

## 5. It Only Affects CPU

This is the limitation that catches people out.

`nice` does nothing about disk or network. A backup at nice 19 still saturates the disk, and if disk is the bottleneck then niceness changes nothing at all.

```bash
ionice -c 3 nice -n 19 tar czf backup.tar.gz /home
```

`ionice` is the equivalent for disk. Class 3 is idle, meaning only run when nothing else needs the disk. The two together are what a genuinely considerate background job looks like.

---

## 6. Checking It

```bash
ps -eo pid,ni,comm | head
top        # the NI column
```

Most processes sit at 0. Seeing something at 19 usually means someone deliberately made it a background job, and seeing a negative number means someone with root decided it mattered.

---

