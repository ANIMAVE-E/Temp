# Recovery After Process Crashes

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-recovery-after-process-crashes

Processes crash. Memory runs out or the machine reboots or a bug throws an error nobody expected. Everything held in memory is gone. A supervisor restarts the process but a fresh start with no memory repeats work and may hit the same crash again and again. **Recovery after process crashes** is what the agent does when it starts. It replays a durable event log to rebuild where every task stood. It checks work that was in flight against outside systems by reference before redoing it. It counts crashes per task. A task that has crashed the process more than a set number of times is quarantined so the rest of the work can carry on.

![The process starts. It replays the event log. It checks in flight work with outside systems. It quarantines tasks that keep crashing. It carries on with the rest](../images/aad-recovery-after-process-crashes/overview.png)

*Start up knowing where you were.*

This lesson covers the event log and the steps of a safe startup. It also covers crash loops. A Python example then runs a parcel delivery agent through two kinds of crash with and without a log.

---

## 1. Understanding Crash Recovery

These words describe coming back after a process dies.

- **Process crash:** The running program stops suddenly and loses its memory.
- **Supervisor:** A system that restarts a crashed process.
- **Event log:** An append only record of what happened in order.
- **Replay:** Reading the event log to rebuild the current state.
- **Crash loop:** A process that crashes on the same task after every restart.
- **Quarantine:** Setting aside a task that keeps crashing so others can run.

> 💡 **Think of It Like This**
> 
> Think of a courier office in Belonia where the dispatcher writes every action in a day book. Parcel P1 out with driver. P1 delivered. P2 out with driver.
> 
> When the dispatcher falls ill a colleague takes over. She reads the day book from the top and knows exactly which parcels are done. A parcel whose address keeps causing confusion is put on a separate shelf so the van can leave.
> 
> **The day book is the event log. Reading it is the replay. The separate shelf is quarantine.**

---

## 2. A Real Story: The Morning Loop

Belonia is the headquarters of South Tripura district on the border with Bangladesh. Goods move from it to towns like Sabroom and Santirbazar.

### 2.1 The Setup

A courier office in Belonia used an agent to assign parcels to drivers and send delivery OTPs to customers. Manager Subrata Saha wanted the morning run planned before eight. Developer Rupali Das kept all progress in memory and relied on the server to restart the agent if it stopped.

### 2.2 What Went Wrong

One morning a parcel came with a huge manifest that made the agent run out of memory. The server restarted it. The agent began from the first parcel and sent the same OTPs again. Then it hit the same parcel and crashed again.

This went on all morning. Customers got the same OTP four times and parcels after the bad one were never assigned.

![One huge manifest crashed the process. The restart began from the top. OTPs were sent again and the same crash came again. Parcels were stuck all morning](../images/aad-recovery-after-process-crashes/loop.png)

*Restarting without memory repeated everything.*

### 2.3 A Safe Startup

Rupali added an event log and a startup routine.

> 💡 **Step by Step**
> 
> - Every start and finish was appended to an event log.
> - On startup the agent replayed the log to rebuild its state. A start with no finish was written down as a crash for that parcel.
> - A parcel started but not finished had its OTP checked by reference.
> - OTPs already sent were not sent again.
> - A parcel that crashed the agent twice was quarantined.
> - Staff got an alert to look at quarantined parcels.

---

## 3. The Event Log

An append only log is the simplest durable record.

![The log holds start P1 and done P1 and start P2 and crash P4. Replaying it gives the latest state](../images/aad-recovery-after-process-crashes/log.png)

*Write what happened and rebuild from it.*

| Event | Meaning After Replay |
|---|---|
| start P2 with no done | P2 was in flight when the crash came |
| done P1 | P1 is finished |
| crash P4 | P4 caused one crash |
| quarantine P4 | P4 is set aside |

> **Golden Rule**
> 
> Append events to the log before and after every step with a side effect. A start with no matching done is how recovery finds work that was cut off.

---

## 4. Steps of a Safe Startup

Startup is a small program of its own.

- **Replay:** Rebuild state from the log or checkpoint.
- **Find in flight work:** Starts without a done.
- **Check outside:** Look up the step by its reference before redoing it.
- **Check crash counts:** Quarantine repeat offenders.
- **Resume the rest:** Carry on in the normal way.

---

## 5. Breaking Crash Loops

A restart that repeats the crash helps nobody.

- **Count crashes per task:** A process that runs out of memory cannot write anything as it dies. So at startup record a crash for any task that was started but never finished.
- **Quarantine after a limit:** Two or three crashes is enough.
- **Back off restarts:** The supervisor should wait longer between restarts. Kubernetes does this on its own and shows the pod state as CrashLoopBackOff.
- **Alert people:** A quarantined task needs a human to look.
- **Guard memory:** Limit input size so one item cannot exhaust the machine.

---

## 6. Crash Recovery in Python

This example assigns six parcels and sends an OTP for each. Parcel P4 always crashes the process. The naive agent keeps nothing so each restart sends the same OTPs again and dies on P4. The careful agent writes every event to a log file. Its first run also loses power right after sending the OTP for P2. On each restart it replays the log and checks the SMS gateway before resending. After two crashes it quarantines P4.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The log file lives in a temporary folder that is removed at the end.

```python
import json
import tempfile
from pathlib import Path

PARCELS = ["P1", "P2", "P3", "P4", "P5", "P6"]
POISON = "P4"
MAX_CRASHES = 2


class Crash(Exception):
    pass


class SmsGateway:
    def __init__(self):
        self.sent = []

    def send(self, parcel, ref):
        self.sent.append((parcel, ref))

    def has(self, ref):
        return any(r == ref for _, r in self.sent)


def append(log, event):
    with log.open("a") as f:
        f.write(json.dumps(event) + "\n")


def replay(log):
    state = {"done": set(), "crashes": {}, "quarantined": set(), "in_flight": None}
    if not log.exists():
        return state
    for line in log.read_text().splitlines():
        e = json.loads(line)
        if e["type"] == "start":
            state["in_flight"] = e["parcel"]
        elif e["type"] == "done":
            state["done"].add(e["parcel"])
            state["in_flight"] = None
        elif e["type"] == "crash":
            state["crashes"][e["parcel"]] = state["crashes"].get(e["parcel"], 0) + 1
            state["in_flight"] = None
        elif e["type"] == "quarantine":
            state["quarantined"].add(e["parcel"])
    return state


def careful_run(log, sms, crash_after_sms_on=None):
    state = replay(log)
    if state["in_flight"]:
        p = state["in_flight"]
        append(log, {"type": "crash", "parcel": p})
        state["crashes"][p] = state["crashes"].get(p, 0) + 1
        state["in_flight"] = None
    for p in PARCELS:
        if p in state["done"] or p in state["quarantined"]:
            continue
        if state["crashes"].get(p, 0) >= MAX_CRASHES:
            append(log, {"type": "quarantine", "parcel": p})
            state["quarantined"].add(p)
            continue
        append(log, {"type": "start", "parcel": p})
        if p == POISON:
            raise Crash(f"out of memory on {p}")
        ref = f"otp-{p}"
        if not sms.has(ref):
            sms.send(p, ref)
        if p == crash_after_sms_on:
            raise Crash(f"power cut after the OTP for {p}")
        append(log, {"type": "done", "parcel": p})
    return state


def naive_run(sms, done):
    for p in PARCELS:
        if p == POISON:
            raise Crash(f"out of memory on {p}")
        sms.send(p, f"otp-{p}")
        done.append(p)


def main():
    sms = SmsGateway()
    print("Naive restart loop with nothing saved")
    for restart in range(1, 5):
        done = []
        try:
            naive_run(sms, done)
        except Crash as err:
            print(f"  start {restart}  handled {' '.join(done)}  then {err}")
    print(f"  OTP messages sent {len(sms.sent)} for {len(PARCELS)} parcels and P5 P6 never handled")
    print()
    with tempfile.TemporaryDirectory() as tmp:
        log = Path(tmp) / "events.jsonl"
        sms = SmsGateway()
        print("Careful restart with an event log")
        crash_on = "P2"
        for restart in range(1, 6):
            try:
                careful_run(log, sms, crash_after_sms_on=crash_on)
                state = replay(log)
                print(f"  start {restart}  finished  done {' '.join(sorted(state['done']))}  quarantined {' '.join(sorted(state['quarantined']))}")
                break
            except Crash as err:
                state = replay(log)
                print(f"  start {restart}  {err}  done so far {' '.join(sorted(state['done'])) or 'none'}")
                crash_on = None
        print(f"  OTP messages sent {len(sms.sent)} for {len(PARCELS)} parcels")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as crash_recovery.py and run `python crash_recovery.py`.

```text
Naive restart loop with nothing saved
  start 1  handled P1 P2 P3  then out of memory on P4
  start 2  handled P1 P2 P3  then out of memory on P4
  start 3  handled P1 P2 P3  then out of memory on P4
  start 4  handled P1 P2 P3  then out of memory on P4
  OTP messages sent 12 for 6 parcels and P5 P6 never handled

Careful restart with an event log
  start 1  power cut after the OTP for P2  done so far P1
  start 2  out of memory on P4  done so far P1 P2 P3
  start 3  out of memory on P4  done so far P1 P2 P3
  start 4  finished  done P1 P2 P3 P5 P6  quarantined P4
  OTP messages sent 5 for 6 parcels
```

### 6.3 How the Code Works

1. **append.** Adds one JSON event per line to the log file.
2. **replay.** Rebuilds done and in flight and crash counts and quarantined parcels.
3. **SmsGateway.has.** Checks whether an OTP with a reference was already sent.
4. **careful_run.** At startup records a crash for the parcel left in flight. Then it skips done and quarantined parcels and logs every step.
5. **naive_run.** Starts from the top with nothing saved.

Look at the naive loop. Four restarts sent twelve OTPs and P5 and P6 were never handled. The careful agent lost power after the OTP for P2 and did not send it again. It crashed twice on P4 and then quarantined it. It finished P5 and P6 with only five OTPs for five parcels.

### 6.4 Try These Changes Yourself

1. Set MAX_CRASHES to 1 and count the restarts.
2. Remove the SMS check and see the duplicate OTP for P2.
3. Add a backoff between restarts and print it.

---

## 7. Common Mistakes

These mistakes turn one crash into many problems.

### 7.1 Mistakes Teams Make

- Keeping progress only in memory.
- Restarting from the top every time.
- Redoing in flight steps without checking outside.
- No crash count per task.
- Restarting instantly in a tight loop.
- No alert for quarantined tasks.

> **Golden Rule**
> 
> Quarantine a task after it crashes the process a few times. One bad input should never stop all the work behind it.

---

## 8. Interview Questions

These questions check whether you can design crash recovery.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is lost in a process crash? | Everything held in memory. |
| What is an event log? | A file where events are only ever added in order. |
| How is in flight work found? | A start event with no done event. |
| What should startup check before redoing a step? | The outside system by reference. |
| What is a crash loop? | Crashing on the same task after every restart. |
| How is a crash loop broken? | Count crashes and quarantine the task. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Log every step to durable storage.
- Replay the log on startup.
- Check outside systems before redoing.
- Count crashes and quarantine.
- Back off restarts and alert people.

### 9.2 What Comes Next

All these ideas fit into one design. The last lesson of this module **Designing Durable Agent Systems** brings them together.

