# Background Jobs

*Bash › 18: Advanced*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/background-jobs

An ampersand sends a command to the background and gives you the prompt back. In a script it is how you run several things at once.

---

## 1. The Ampersand

![A command running in the background while the script continues](../images/background-jobs/1785574694003-957633420.png)

```bash
long_task &
echo "this runs immediately"

sleep 60 &
jobs
kill %1
```

`jobs` lists what is running and `%1` refers to job number one.

---

## 2. Waiting for Them

```bash
task1 &
task2 &
task3 &
wait
echo "all three finished"
```

`wait` with no argument blocks until every background job is done. Without it the script exits and the jobs may be killed with it.

---

## 3. A Real-Life Analogy

Putting the kettle on and getting the cups out.

Both jobs are happening. You only have to stand still at the point where you need the boiled water.

---

## 4. Checking Each Result

```bash
task1 & pid1=$!
task2 & pid2=$!

wait $pid1 || echo "task1 failed" >&2
wait $pid2 || echo "task2 failed" >&2
```

`$!` holds the process id of the job just started. Waiting on a specific pid gives you that job's exit status, which plain `wait` does not.

---

## 5. Limiting How Many Run at Once

```bash
max=4
for f in *.jpg; do
    while (( $(jobs -r | wc -l) >= max )); do sleep 0.1; done
    convert "$f" "${f%.jpg}.png" &
done
wait
```

Starting a thousand background jobs at once will bring a machine down. `xargs -P` does the same thing more cleanly if the work fits its shape.

---

## 6. Output Interleaves

```bash
task1 > task1.log 2>&1 &
task2 > task2.log 2>&1 &
wait
cat task1.log task2.log
```

Several background jobs writing to the terminal produce a jumble. Giving each one its own file keeps the output readable and preserves the order within each job.

---

## 7. Surviving the Terminal

```bash
nohup long_task &
setsid long_task &
disown -h %1
```

A background job normally dies when the terminal closes. `nohup` detaches it, though for anything long running a systemd unit is a better answer than a detached process nobody can find later.

---

