# top

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/top

`ps` gives you one moment. `top` keeps watching and refreshes, which is what you want when something is going wrong right now.

---

## 1. A Live View

![ps giving a single snapshot while top refreshes continuously](../images/top/1785567735889-296745363.png)

```bash
top        # press q to quit
```

It redraws every few seconds with processes sorted by CPU. The heaviest thing on the machine sits at the top of the list, which is usually the thing you came to find.

---

## 2. The Header

```bash
top - 14:32:01 up 12 days,  3:14,  2 users,  load average: 0.42, 0.35, 0.28
Tasks: 214 total,   1 running, 213 sleeping,   0 stopped,   0 zombie
%Cpu(s):  3.2 us,  1.1 sy,  0.0 ni, 95.5 id,  0.2 wa
```

The header is often more useful than the process list.

- **up** tells you how long since the last reboot.
- **load average** is the queue length over one, five and fifteen minutes.
- **id** is idle CPU. If this is high and the machine feels slow, CPU is not the problem.
- **wa** is time waiting on disk. A high number here means storage is the bottleneck.

---

## 3. Load Average Is Not a Percentage

![The same load number meaning different things on different core counts](../images/top/1785567735889-715600328.png)

This is the number people misread most often. Load is roughly how many processes want CPU right now.

A load of 4.0 on a single core machine means work is queuing badly. The same 4.0 on eight cores means the machine is half idle.

```bash
nproc    # how many cores you actually have
```

Always compare load against that number. On its own it means nothing.

---

## 4. A Real-Life Analogy

Watching the arrivals board instead of taking a photo of it.

The photo tells you what was showing. The board keeps updating, so you can watch a delay appear and see which flight caused it.

---

## 5. Keys Worth Knowing

| Key | Does |
|---|---|
| M | Sort by memory |
| P | Sort by CPU the default |
| k | Kill a process by typing its PID |
| 1 | Show each core separately |
| u | Filter to one user |
| q | Quit |

`M` and `1` are the two you will reach for. Memory problems and one saturated core are both invisible in the default view.

---

## 6. Running It Once

```bash
top -bn1 | head -20
```

`-b` is batch mode and `-n1` means one iteration. This makes `top` printable, which lets you use it in a script or write the output to a file.

---

## 7. Reading the Wait Column

A machine can be slow with plenty of idle CPU and free memory. When that happens, check `wa`.

High wait means processes are blocked on disk. Adding CPU or RAM will change nothing. The fix is faster storage or fewer reads and writes.

---

