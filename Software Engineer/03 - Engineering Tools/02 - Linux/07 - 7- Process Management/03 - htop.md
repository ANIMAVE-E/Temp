# htop

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/htop

`htop` does what `top` does and is far easier to use. If you have any choice about it, install it.

---

## 1. What It Adds

![The three things htop adds over top](../images/htop/1785567735890-501597820.png)

```bash
sudo apt install htop
htop
```

- A coloured bar per CPU core, so an unevenly loaded machine is obvious at a glance.
- Scrolling with the arrow keys, both down the list and sideways to read long commands.
- Killing a process by selecting it, with no PID to copy.
- A tree view on one keypress.

---

## 2. Why the Bars Matter

`top` shows one combined CPU figure by default. That average hides the most common real problem.

A single threaded program pinning one core on an eight core machine shows as 12 percent overall. It looks fine and the application is completely stuck. In `htop` you see seven quiet bars and one at 100 percent.

---

## 3. A Real-Life Analogy

A dashboard with one gauge against one per wheel.

Average tyre pressure looks healthy right up to the moment you notice it is averaging three good tyres and one flat.

---

## 4. The Keys

| Key | Does |
|---|---|
| F6 | Choose the sort column |
| F4 | Filter by name |
| F5 | Tree view |
| F9 | Kill the selected process |
| F10 | Quit |
| u | Show only one user |

`F4` then typing part of a name is the fastest way to find something. No `grep` and no PID hunting.

---

## 5. Reading Memory Correctly

The memory bar is coloured and the colours mean different things.

Green is memory in use by programs. Blue is buffers. Yellow is cache. Cache is not wasted memory. Linux uses free RAM to cache disk reads and hands it straight back when a program asks for it.

A machine showing almost all memory used is usually fine. What matters is swap usage, which appears on its own bar underneath.

---

## 6. When top Is All You Have

Minimal servers and containers often ship without `htop`.

```bash
which htop || top
```

Everything `htop` shows is available in `top` with the right keys. It is worth knowing both, because the machine that is on fire is usually the one with nothing installed.

---

