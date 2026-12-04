# renice

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/renice

`nice` sets priority when a process starts. `renice` changes it on something already running.

---

## 1. Changing a Running Process

![nice setting priority at launch and renice changing it later](../images/renice/1785567735890-629012155.png)

```bash
renice -n 15 -p 4821          # by process id
sudo renice -n 10 -u asha     # everything owned by a user
sudo renice -n 5 -g devs      # everything owned by a group
```

This is the command for the situation you actually hit. A job is already running, it is hurting the machine, and killing it would waste an hour of work.

---

## 2. The Realistic Scenario

```bash
top                        # find the heavy process
renice -n 19 -p 4821       # push it out of the way
top                        # confirm the machine recovered
```

Three commands and the server is usable again while the job still finishes. Compared with killing it and starting over, this is almost always the better trade.

---

## 3. A Real-Life Analogy

Asking a delivery driver to wait five minutes.

They still deliver. They just stop blocking the entrance while everyone else gets through. Nobody has to cancel the delivery.

---

## 4. You Cannot Undo It Without root

A normal user may only increase their nice value, which means only lower the priority.

```bash
renice -n 10 -p 4821    # fine
renice -n 0 -p 4821     # denied, that is raising priority again
```

Once you have been polite you cannot take it back. Only root can move a process back up the scale, which is worth knowing before you push something to 19 on a whim.

---

## 5. Whole Users at Once

```bash
sudo renice -n 15 -u builder
```

On a shared build server this is the standard move. One account's jobs get pushed down as a group without touching anything else on the machine.

---

## 6. It Is Not a Cure

`renice` helps when CPU is the contended resource and there is other work waiting.

If the machine is swapping, or the disk is saturated, or one process has a memory leak, priority is irrelevant. Check what is actually scarce before assuming scheduling is the problem.

---

