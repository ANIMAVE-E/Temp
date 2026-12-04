# batch

*Linux › 32: Scheduling Tasks*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/batch

`batch` is `at` with one difference. Instead of a time, it waits until the machine is not busy.

---

## 1. Running When Load Is Low

![batch holding a job until the machine is quiet](../images/batch/1785571499210-67902880.png)

```bash
echo "/usr/local/bin/heavy-report.sh" | batch
batch
batch> ./process-data.sh
batch> <Ctrl-D>
```

The job is queued and starts once the load average drops below a threshold, usually 1.5.

---

## 2. A Real-Life Analogy

Leaving a task with the note do this when you get a quiet moment.

It is not urgent. It should not interrupt the work that is, and it will get done eventually.

---

## 3. Where It Fits

- A report that takes an hour and nobody is waiting for.
- Reindexing or recalculating something after a bulk import.
- Compressing or archiving old files.
- Any batch processing on a shared machine.

The common thread is work that must happen and has no deadline.

---

## 4. Changing the Threshold

```bash
sudo systemctl edit atd
[Service]
ExecStart=
ExecStart=/usr/sbin/atd -f -l 4.0
```

`-l` sets the load threshold. On an eight core machine the default of 1.5 is very conservative and the queue may never run.

Set it relative to your core count rather than accepting the default.

---

## 5. Managing It

```bash
atq             # batch jobs appear here too, in queue b
at -c 5
atrm 5
```

`batch` and `at` share a queue and the same management commands. The queue letter distinguishes them.

---

## 6. Against nice

```bash
nice -n 19 ./heavy-job.sh        # runs now, yields CPU
echo "./heavy-job.sh" | batch     # waits for a quiet moment
```

`nice` starts immediately and steps aside when something else wants the CPU. `batch` does not start at all until the machine is quiet.

```bash
echo "nice -n 19 ionice -c 3 ./heavy-job.sh" | batch
```

Combining them is the most considerate possible way to run a large job on a shared machine.

---

## 7. It Only Watches CPU

The load average is the trigger. A machine with idle CPU and a saturated disk looks quiet to `batch` and is not.

For disk heavy work, `ionice -c 3` is the part that actually helps, and it is worth adding regardless.

---

