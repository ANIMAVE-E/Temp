# Monitoring Memory with htop

*Linux › 10: Memory Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/monitoring-memory-with-htop

`htop` shows the same memory information as `top` and makes it far easier to read at a glance.

---

## 1. The Memory Bar

![What each colour in the htop memory bar represents](../images/monitoring-memory-with-htop/1785568483583-255184832.png)

`htop` draws memory as a coloured bar rather than a row of numbers.

- **Green** is memory used by programs. This is the part that matters.
- **Blue** is buffers.
- **Yellow** is cache, which the kernel will give back on demand.

A bar that looks nearly full but is mostly yellow is a healthy machine. A bar that is mostly green with a filling swap bar underneath is a machine in trouble.

---

## 2. Why the Colours Beat the Numbers

The whole confusion around Linux memory comes from cache being counted as used. `htop` solves it visually.

You do not have to remember which column to read. The colour tells you immediately whether the memory is genuinely committed or merely being borrowed for cache.

---

## 3. A Real-Life Analogy

A fuel gauge with a reserve marking.

A bare number tells you litres remaining. The gauge shows you at a glance whether you are in the comfortable range or into the reserve. Same information and a very different reading speed.

---

## 4. Sorting and Filtering

```bash
htop
# F6 then select PERCENT_MEM to sort by memory
# F4 then type a name to filter
# u then pick a user
```

`F6` and choosing `PERCENT_MEM` is the equivalent of pressing `M` in `top`. Sorting by `M_RESIDENT` gives you absolute figures instead of percentages.

---

## 5. Watching the Swap Bar

Under the memory bar is a swap bar. On a healthy machine it stays at zero.

Swap creeping up while memory is mostly green means the machine has genuinely run out. The fix is more RAM, fewer processes or finding the leak, and no amount of tuning will substitute for one of those.

---

## 6. Setting Up the Display

```bash
htop
# F2 for setup
# add the Memory meter as a text display alongside the bar
```

The setup screen lets you add meters and columns. Adding a numeric memory readout next to the bar gives you both the quick visual and the exact figure.

Settings are saved to `~/.config/htop/htoprc`, so it is worth spending two minutes on a machine you use often.

---

