# htop

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/htop-performance-monitoring

`htop` shows the same data as `top` in a form you can read at a glance. For an investigation that matters more than it sounds.

---

## 1. Per Core Bars

![top always available against htop being easier to read](../images/htop-performance-monitoring/1785571500384-705038944.png)

The single most useful difference. A combined CPU figure hides the most common real problem, which is one saturated core.

A single threaded process pinning one core of eight shows as 12 percent overall in `top`. In `htop` you see seven quiet bars and one full.

---

## 2. Reading the Memory Bar

Green is memory in use by programs. Blue is buffers. Yellow is cache.

A bar that looks full but is mostly yellow is a healthy machine. Cache is reclaimed the moment anything asks for memory.

Watch the swap bar underneath. That is the one that means trouble.

---

## 3. A Real-Life Analogy

A gauge against a number.

Both are accurate. Only one of them tells you at a glance whether you are in the normal range.

---

## 4. Finding Things Quickly

```bash
htop
# F4 then type part of a name to filter
# F5 for the process tree
# F6 to choose the sort column
# F9 to kill the selected process
```

Filtering by name is faster than `ps aux | grep`, and killing without copying a process id removes a real source of mistakes.

---

## 5. The Tree View

```bash
htop -t
```

A web server with twelve workers looks like twelve problems in a flat list and one parent in a tree. Knowing which process is the parent is usually what you need.

---

## 6. Setting It Up

```bash
htop
# F2 for setup
# add a numeric memory meter beside the bar
# add the IO_RATE column
```

Settings save to `~/.config/htop/htoprc`. Adding the IO rate column turns `htop` into a rough substitute for `iotop`.

---

## 7. When It Is Not There

```bash
which htop || top
```

Minimal servers and containers usually lack it. Everything `htop` shows is in `top` with the right keys, so it is worth being fluent in both.

---

