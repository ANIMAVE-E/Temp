# Continuous Monitoring with watch

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Resource Monitoring, Time Synchronization, Process Signals, Terminal Sessions |
| Lab page | [https://labex.io/labs/continuous-monitoring-with-watch-636114](https://labex.io/labs/continuous-monitoring-with-watch-636114) |

> In this lab, you will learn how to use the watch command in Linux to execute a program periodically and monitor the output in real-time.

## Steps

1. Introduction
2. Watch Time (watch) *(checked)*
3. Highlight Changes (watch -d) *(checked)*
4. Stop Watching (Ctrl+C) *(checked)*
5. Summary

---

## 1. Introduction

Waiting for a pot to boil? Don't check every 2 minutes. **Watch** it.

In Linux, `watch` runs a command every 2 seconds and shows the result live.

Don't type `ls` over and over. Use `watch`.

This is a small command with a surprisingly practical purpose. Many monitoring tasks are really about noticing change over time, and `watch` gives you a lightweight way to observe that without setting up a full dashboard.

## 2. Watch Time (watch)

See the time update live.

```bash
watch date
```

Output:

```plaintext
Every 2.0s: date ... Sat Jan 01 12:00:02 2024
Sat Jan 01 12:00:02 UTC 2024
```

It updates every 2 seconds.

When you are ready to continue, press **Ctrl + C** to stop `watch` and return to the prompt.

This repeated execution model is useful whenever the same command becomes interesting only because its output changes.

*This step is checked by the lab.*

## 3. Highlight Changes (watch -d)

Missed a change? Use `-d` (Differences) to highlight changes.

After you return to the prompt, start `watch` again with a command whose numbers may change:

Monitor RAM:

```bash
watch -d free -h
```

Output:

```plaintext
Mem:           2.0Gi       150Mi       1.5Gi ...
```

Changing numbers will light up.

When you are done checking memory usage, press **Ctrl + C** again.

Highlighting differences matters because humans are better at noticing movement and contrast than at re-reading the whole screen over and over.

*This step is checked by the lab.*

## 4. Stop Watching (Ctrl+C)

Each time you run `watch`, it takes over your screen until you interrupt it.

To exit:

- Press **Ctrl + C** (Interrupt).

Your prompt returns.

This is another example of a terminal program taking control temporarily and then handing control back to the shell when you interrupt it.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to automate your observation. You learned:

- **watch <command>**: Run a command repeatedly (every 2s).
- **watch -d <command>**: Highlight changes so you don't miss them.
- **Ctrl + C**: Stop watching and get back to work.

Use `watch` whenever you find yourself pressing the Up Arrow + Enter repeatedly!

