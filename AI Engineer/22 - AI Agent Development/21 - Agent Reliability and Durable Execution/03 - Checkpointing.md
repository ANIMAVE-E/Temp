# Checkpointing

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-checkpointing

A checkpoint is a saved copy of a task's state at a point in time. If the task stops it restarts from the last checkpoint instead of from zero. Two choices decide how well this works. The first is how often to checkpoint. Rare checkpoints cost little but lose more work after a crash. Frequent ones lose little work but cost more writes. The second is how to write the checkpoint safely. A crash in the middle of writing can leave a half written file that cannot be read. Then the task loses everything. **Checkpointing** done well writes to a temporary file first and swaps it in with one rename so the last good checkpoint always survives.

![Do a batch of work. Write the checkpoint to a temp file. Swap it in with one rename. After a crash load the last good checkpoint](../images/aad-checkpointing/overview.png)

*Save often and save safely.*

This lesson covers choosing an interval and writing checkpoints safely. It also covers which checkpoints to keep. A Python example then scans thirty pages through a crash with different checkpoint plans.

---

## 1. Understanding Checkpoints

These words describe saving task state at points along the way.

- **Checkpoint:** A saved copy of task state at one point in time.
- **Checkpoint interval:** How much work happens between checkpoints.
- **Torn write:** A file left half written because of a crash during writing.
- **Atomic write:** A write that either fully happens or does not happen at all.
- **Rename swap:** Writing to a temp file and renaming it over the old one.
- **Lost work:** Work done after the last checkpoint that must be redone.

> 💡 **Think of It Like This**
> 
> Think of a clerk at a college in Senapati copying old marksheets into a register. Every few pages she writes the page number on a slip and pins it to the notice board.
> 
> She writes the new slip fully at her desk before swapping it with the old one on the board. If she is called away while writing the old slip is still on the board.
> 
> **The slip is the checkpoint. Every few pages is the interval. Finishing the slip before swapping is the atomic write.**

---

## 2. A Real Story: The Half Written File

Senapati is a hill district in northern Manipur on the highway to Kohima. It is home to the Mao and Poumai Naga people.

### 2.1 The Setup

A college in Senapati used an agent to scan and read old marksheets into a database each night. Principal Kholi Kayina wanted the records ready before the new session. Developer Athikho Pao saved a checkpoint by writing the page number straight into one file.

### 2.2 What Went Wrong

Power cuts were common in the evenings. One night the power failed while the checkpoint file was being written. The file was left half written and could not be read. The agent treated it as no checkpoint and began from page one.

Several nights of work were repeated and the deadline slipped by a week.

![The checkpoint was written in place. A power cut came mid write. The checkpoint file was half written. The night's scanning started from zero](../images/aad-checkpointing/torn.png)

*The save itself was not safe.*

### 2.3 Safer Checkpoints

Athikho changed how and when checkpoints were written.

> 💡 **Step by Step**
> 
> - A checkpoint was written every five pages.
> - Each checkpoint went first to a temp file.
> - A single rename swapped the temp file in.
> - A crash during writing left the old checkpoint whole.
> - On start the agent read the newest whole checkpoint.
> - Old checkpoints were kept for a day in case of trouble.

---

## 3. How Often to Checkpoint

The interval trades writing cost against lost work. Agent frameworks make this choice for you in their own way. LangGraph for example saves a checkpoint after every step of the graph when you give it a checkpointer. Your own long jobs need the choice made on purpose.

![Rare checkpoints need few writes and redo much work. Frequent checkpoints need many writes and redo little work](../images/aad-checkpointing/tradeoff.png)

*Pick by the cost of redoing work.*

| Interval | Writes | Work Lost on Crash |
|---|---|---|
| Only at the end | One | Everything |
| Every 10 pages | Few | Up to 9 pages |
| Every 5 pages | Some | Up to 4 pages |
| Every page | Many | Only the page in progress |
| After each side effect | As needed | Never repeat a payment or message |

> **Golden Rule**
> 
> Checkpoint right after every step that changes the outside world. Cheap steps can be batched but payments and messages should never wait for the next checkpoint.

---

## 4. Writing Checkpoints Safely

A checkpoint that can be corrupted is worse than none because it gives false confidence.

- **Write to a temp file:** The real checkpoint is untouched while writing.
- **Swap with one rename:** `os.replace` is atomic when the temp file sits in the same folder and on the same disk as the real one.
- **Flush before the swap:** For a real power cut call `flush` and `os.fsync` on the temp file before the rename. Otherwise the rename can reach the disk before the data does.
- **Check on load:** Refuse a checkpoint that does not parse.
- **Keep the previous one:** Fall back if the newest is damaged.
- **Use a database transaction:** When state lives in a database it gives the same safety.

---

## 5. What to Keep

Checkpoints pile up and need tidy rules.

- **Small records:** Store ids and positions and not whole documents.
- **Keep a few:** The last two or three are enough for most tasks.
- **Delete when done:** A finished task no longer needs its checkpoints.
- **Label with task id:** Never load a checkpoint from another task.

---

## 6. Checkpointing in Python

This example scans thirty pages at forty seconds each with a crash on page 28. It compares four plans from no checkpoint to a checkpoint after every page. It then repeats the every five pages plan with a torn write during the last checkpoint before the crash. One run writes in place and the other uses a temp file and a rename.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Checkpoints live in a temporary folder that is removed at the end.

```python
import json
import os
import tempfile
from pathlib import Path

PAGES = 30
CRASH_AT = 28
SECONDS_PER_PAGE = 40


class Crash(Exception):
    pass


def write_plain(path, data, torn=False):
    text = json.dumps(data)
    path.write_text(text[: len(text) // 2] if torn else text)
    if torn:
        raise Crash("power cut while writing the checkpoint")


def write_atomic(path, data, torn=False):
    tmp = path.with_suffix(".tmp")
    text = json.dumps(data)
    tmp.write_text(text[: len(text) // 2] if torn else text)
    if torn:
        raise Crash("power cut while writing the checkpoint")
    os.replace(tmp, path)


def load(path):
    try:
        return json.loads(path.read_text())["next_page"]
    except (FileNotFoundError, json.JSONDecodeError, KeyError):
        return 0


def run(path, every, writer, crash_at=None, torn=False, counter=None):
    start = load(path)
    done, writes = 0, 0
    counter = counter if counter is not None else [0]
    for page in range(start, PAGES):
        if crash_at is not None and page == crash_at:
            raise Crash(f"crash on page {page}")
        done += 1
        if (page + 1) % every == 0 or page + 1 == PAGES:
            writes += 1
            counter[0] += 1
            is_torn = torn and crash_at is not None and page + 1 == (crash_at // every) * every
            writer(path, {"next_page": page + 1}, torn=is_torn)
    return start, done, writes


def scenario(label, every, writer, torn=False):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "scan.ckpt"
        counter = [0]
        try:
            run(path, every, writer, crash_at=CRASH_AT, torn=torn, counter=counter)
        except Crash:
            pass
        start, done, writes = run(path, every, writer, counter=counter)
        redone = CRASH_AT - start
        print(f"{label:<34}{start:>7}{redone:>8}{redone * SECONDS_PER_PAGE:>8} s{counter[0]:>8}")


def main():
    print(f"Scanning {PAGES} pages with a crash on page {CRASH_AT}")
    print()
    print(f"{'plan':<34}{'resume':>7}{'redone':>8}{'lost':>10}{'writes':>8}")
    scenario("no checkpoint until the end", PAGES, write_plain)
    scenario("checkpoint every 10 pages", 10, write_plain)
    scenario("checkpoint every 5 pages", 5, write_plain)
    scenario("checkpoint every page", 1, write_plain)
    print()
    scenario("every 5 pages plain torn write", 5, write_plain, torn=True)
    scenario("every 5 pages atomic torn write", 5, write_atomic, torn=True)


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as checkpointing.py and run `python checkpointing.py`.

```text
Scanning 30 pages with a crash on page 28

plan                               resume  redone      lost  writes
no checkpoint until the end             0      28    1120 s       1
checkpoint every 10 pages              20       8     320 s       3
checkpoint every 5 pages               25       3     120 s       6
checkpoint every page                  28       0       0 s      30

every 5 pages plain torn write          0      28    1120 s      11
every 5 pages atomic torn write        20       8     320 s       7
```

### 6.3 How the Code Works

1. **write_plain.** Writes the checkpoint straight into the file and can leave half a file.
2. **write_atomic.** Writes a temp file and swaps it in with os.replace.
3. **load.** Reads the next page and falls back to zero if the file is missing or broken.
4. **run.** Scans pages and writes a checkpoint at the chosen interval.
5. **scenario.** Crashes once and then resumes and prints pages redone and writes.

Look at the first four lines. No checkpoint lost 1120 seconds while a checkpoint every page lost nothing but needed thirty writes. Every five pages lost only 120 seconds with six writes. With a torn write the plain file broke and the scan began from zero. The atomic version kept the checkpoint at page 20.

### 6.4 Try These Changes Yourself

1. Move the crash to page 11 and compare the plans again.
2. Keep the previous checkpoint and fall back to it when the newest is broken.
3. Add the task id to each checkpoint and refuse one from another task.

---

## 7. Common Mistakes

These mistakes make checkpoints fail when they are needed.

### 7.1 Mistakes Teams Make

- Saving only at the end of the task.
- Writing checkpoints in place.
- Not checking a checkpoint when loading it.
- Checkpointing whole documents instead of positions.
- Batching side effects between checkpoints.
- Never cleaning up old checkpoints.

> **Golden Rule**
> 
> Write checkpoints to a temp file and rename them into place. A crash during the write then leaves the previous copy untouched.

---

## 8. Interview Questions

These questions check whether you understand checkpointing.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a checkpoint? | A saved copy of task state at one point. |
| What decides the interval? | Cost of writes against cost of redoing work. |
| What is a torn write? | A file left half written by a crash. |
| How do you write a checkpoint atomically? | Write a separate file and swap it in with one rename. |
| When must you checkpoint right away? | After any step with a side effect. |
| What if the newest checkpoint is broken? | Fall back to the previous good one. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Pick an interval by the cost of lost work.
- Checkpoint right after side effects.
- Swap new checkpoints in with a rename.
- Check checkpoints when loading.
- Keep a few and clean up the rest.

### 9.2 What Comes Next

A checkpoint is only half the story. The next lesson **Resuming Interrupted Tasks** covers picking work up again correctly.

