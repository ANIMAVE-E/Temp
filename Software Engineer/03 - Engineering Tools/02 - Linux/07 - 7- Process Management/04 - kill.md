# kill

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/kill

`kill` stops a process. The name is misleading, because what it actually does is send a signal and ask.

---

## 1. It Sends a Signal

![A polite termination request escalating to a forced kill](../images/kill/1785567735890-865264644.png)

```bash
kill 4821       # send TERM, the polite request
kill -9 4821    # send KILL, which cannot be refused
```

The default signal is TERM. It tells the process to shut down, and a well written program uses that moment to finish writing files and close connections.

KILL is different. It goes to the kernel, not the process. The process gets no chance to do anything, which is exactly why it is a last resort.

---

## 2. Always Try TERM First

A database killed with `-9` mid write can leave corrupt data. An editor killed with `-9` leaves a lock file that blocks the next start.

```bash
kill 4821
sleep 5
ps -p 4821 || echo "gone"
kill -9 4821    # only if it is still there
```

Give it a few seconds. Most processes exit cleanly and you never need the second command.

> **When -9 does not work**
> 
> A process stuck in state D is waiting on the kernel usually on a failed disk or a hung network mount. Even KILL cannot remove it because the kernel will not interrupt that wait. Fixing the underlying device is the only route.

---

## 3. A Real-Life Analogy

Asking someone to leave the building against carrying them out.

The first lets them save their work and pick up their coat. The second is faster and whatever was on their desk stays there in whatever state it was in.

---

## 4. Signals Worth Knowing

| Signal | Number | Effect |
|---|---|---|
| TERM | 15 | Please stop. The default. |
| KILL | 9 | Stopped by the kernel. Cannot be caught. |
| HUP | 1 | Traditionally reload configuration |
| INT | 2 | What Ctrl-C sends |
| STOP | 19 | Pause the process |
| CONT | 18 | Resume a paused process |

```bash
kill -HUP 4821     # reload config without a restart
kill -STOP 4821    # freeze it
kill -CONT 4821    # let it continue
```

`-HUP` is genuinely useful. Many services reread their config on it, so you change a setting without dropping any connections.

---

## 5. Pausing Instead of Killing

`STOP` and `CONT` are underused. A runaway process eating all the CPU can be frozen rather than killed.

That gives you the machine back while you decide what to do, and the process is still there with all its state if you want to investigate.

---

## 6. Permission

You can only signal your own processes. Root can signal anything.

```bash
kill: (1234) - Operation not permitted
```

That message means the process belongs to another user or to the system. `sudo` is the answer, and it is worth being certain about what you are stopping before you use it.

---

