# jobs

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/jobs

A shell can run more than one thing at a time. `jobs` lists what this shell currently has going.

---

## 1. What a Job Is

![A job moving between foreground stopped and background](../images/jobs/1785567735890-615128817.png)

```bash
jobs
[1]+  Stopped                 vim notes.txt
[2]-  Running                 ./backup.sh &
```

A job belongs to the shell that started it. Open a second terminal and `jobs` there is empty, because those jobs belong to the first shell.

---

## 2. The Three States

| State | Means |
|---|---|
| Running | In the background working |
| Stopped | Paused usually by Ctrl-Z |
| Done | Finished since you last looked |

Stopped is not the same as killed. The process still exists with all its memory intact and it is simply not being scheduled.

---

## 3. A Real-Life Analogy

Papers on your desk.

One is in front of you. Two are pushed to the side, one being worked on by someone else and one just sitting there. All three are yours and only one has your attention.

---

## 4. Job Numbers

```bash
jobs -l         # include process ids
fg %1           # bring job 1 forward
kill %2         # kill job 2
kill %%         # kill the current job
```

The percent sign means this is a job number and not a process id. Mixing them up sends a signal to some unrelated process, so the notation matters.

---

## 5. The Typical Sequence

```bash
vim notes.txt      # editing
# press Ctrl-Z
jobs               # [1]+ Stopped vim notes.txt
grep -r TODO .     # do something else
fg                 # back into vim, exactly where you left it
```

This is the reason `jobs` is worth knowing. You do not need a second terminal to run one quick command.

---

## 6. Jobs Do Not Survive the Shell

Close the terminal and its jobs receive a hangup signal and usually die.

```bash
nohup ./long-job.sh &      # ignore the hangup
disown %1                  # detach a job you already started
```

For anything that must outlive the session, `tmux` or `screen` is the better answer. They keep a whole shell alive on the server and you reattach to it later.

---

