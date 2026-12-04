# Cleanup Jobs

*AI Engineer › FastAPI › Background Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/cleanup-jobs

Applications collect stale data over time: expired sessions and half finished uploads and unconfirmed accounts and old password reset tokens. Cleanup jobs remove that data automatically so nobody has to do it by hand.

This is another common use of background work. Unlike the email sends in the previous topic a cleanup job is usually started by a schedule rather than by a user request.

![Expired sessions and temp files removed automatically by a scheduled cleanup job](../images/cleanup-jobs/1786058333050-968164398.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team noticed their upload directory growing without limit. It was full of partial files left behind by interrupted or abandoned uploads. Adding a scheduled cleanup job that removed any temp file older than 24 hours stopped the growth and the disk alerts went away.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Stale data piles up in every real system. Without automated cleanup it quietly eats storage and slows queries and can create security or compliance risk. Old session tokens or personal data kept longer than your retention policy allows are both real liabilities.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Scheduled cleanup jobs remove stale data automatically and keep storage bounded. They also enforce data retention rules consistently instead of relying on someone remembering to run a script.

---

## 2. Core Concepts

### 2.1 What needs cleaning up

Expired sessions and reset tokens and orphaned temp files and unconfirmed accounts past a grace period are the usual candidates. Each one has a clear rule for when it becomes stale such as an expiry time or an age limit.

### 2.2 Scheduled versus on-demand triggers

A scheduled job runs on a timer such as every hour or every night. An on-demand cleanup runs in response to an event such as deleting a user's files when they close their account. Many systems use both and also expose a protected admin endpoint to run the job by hand.

### 2.3 Safety checks before deleting

A cleanup job must confirm data is truly stale before removing it because a bug here deletes data that is still needed. Use a clear cutoff time and test it. A dry run mode that only lists what would be removed lets you check the rule before anything is deleted.

### 2.4 Logging what was cleaned

A well built cleanup job logs how much it removed on every run. That audit trail answers the question when a user reports that something disappeared and it also shows whether the job is running at all.

### 2.5 Running safely with many workers

If you start a scheduler inside the FastAPI app and run four Uvicorn workers you get four copies of the job running at the same time. For small idempotent jobs like deleting old files this is wasteful but harmless. For anything heavier run the job in exactly one place such as a separate cron container or a task queue beat process or protect it with a database lock.

| Data Type | Common Cleanup Rule |
|---|---|
| Expired sessions | Removed once their expiry time has passed |
| Temp upload files | Removed after a grace period such as 24 hours |
| Unconfirmed accounts | Removed after a grace period such as 7 days with no confirmation |
| Password reset tokens | Removed once used or expired |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a cleanup job**
> 
> - Identify data that becomes stale after a known condition or time.
> - Write a function that removes only entries past a clear cutoff and supports a dry run.
> - Schedule it to run periodically in one place or trigger it on a relevant event.
> - Log what was cleaned on every run and alert if the job stops running.

![A scheduled cleanup running on a timer an on-demand cleanup triggered by an event](../images/cleanup-jobs/1786058335032-597012059.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The scheduler starts the cleanup function on a timer. The function compares each item against a cutoff and only then deletes it. Every run writes a log line so you can trace what was removed and when.

![About to delete something genuinely confirmed old enough first then deleted safely](../images/cleanup-jobs/1786058336740-785453874.png)

---

## 5. Examples

### 5.1 A simple example

Removing expired sessions from a database with a single DELETE that uses the expiry time as the safety check. This runs as is with Python's built-in sqlite3.

```python
import sqlite3
import time

conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE sessions (id TEXT PRIMARY KEY, user_id INTEGER, expires_at REAL)")
now = time.time()
conn.executemany(
    "INSERT INTO sessions VALUES (?, ?, ?)",
    [("s1", 1, now - 3600), ("s2", 2, now + 3600), ("s3", 3, now - 60)],
)

def cleanup_expired_sessions(conn, now: float) -> int:
    cur = conn.execute("DELETE FROM sessions WHERE expires_at < ?", (now,))
    conn.commit()
    return cur.rowcount

print("removed", cleanup_expired_sessions(conn, now))
print("left", [row[0] for row in conn.execute("SELECT id FROM sessions")])
```

Output:

```text
removed 2
left ['s2']
```

### 5.2 A slightly bigger example

Removing temp upload files older than 24 hours with a dry run mode and logging. The full version is in section 6 and you run it yourself in section 11.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform ran a nightly job removing unconfirmed signup accounts older than seven days. This freed the usernames and email addresses those accounts were holding for real users. Every removal was logged with the account id so support could answer quickly when someone asked why their unfinished signup was gone.

---

## 6. Code Implementation

A cleanup function for stale temp files that runs every hour from the app lifespan and can also be triggered from an admin endpoint. It handles a missing directory and runs the file work in a thread with asyncio.to_thread so the event loop is not blocked. In a real app protect the admin route with the authentication covered in earlier modules.

```python
import asyncio
import logging
import time
from contextlib import asynccontextmanager
from pathlib import Path
from fastapi import FastAPI

logger = logging.getLogger("cleanup")

TEMP_DIR = Path("/tmp/uploads")
MAX_AGE_SECONDS = 24 * 60 * 60
RUN_EVERY_SECONDS = 60 * 60

def cleanup_temp_files(dry_run: bool = False) -> list[str]:
    if not TEMP_DIR.is_dir():
        logger.warning("Temp dir %s does not exist, nothing to clean", TEMP_DIR)
        return []
    cutoff = time.time() - MAX_AGE_SECONDS
    removed = []
    for path in TEMP_DIR.iterdir():
        if path.is_file() and path.stat().st_mtime < cutoff:
            if not dry_run:
                path.unlink(missing_ok=True)
            removed.append(path.name)
    logger.info("Cleanup %s %d stale temp files", "would remove" if dry_run else "removed", len(removed))
    return removed

async def cleanup_loop():
    while True:
        try:
            await asyncio.to_thread(cleanup_temp_files)
        except Exception:
            logger.exception("Cleanup run failed")
        await asyncio.sleep(RUN_EVERY_SECONDS)

@asynccontextmanager
async def lifespan(app: FastAPI):
    task = asyncio.create_task(cleanup_loop())
    yield
    task.cancel()

app = FastAPI(lifespan=lifespan)

@app.post("/admin/cleanup")
def trigger_cleanup(dry_run: bool = True):
    removed = cleanup_temp_files(dry_run=dry_run)
    return {"dry_run": dry_run, "count": len(removed), "files": removed}
```

---

## 7. Libraries & Ecosystem

- APScheduler for running periodic jobs inside a Python process with cron style or interval triggers.
- cron or Kubernetes CronJob for running a cleanup script on a schedule outside the web app.
- Celery beat or arq cron jobs when you already run a task queue.
- Built-in expiry features such as MongoDB TTL indexes and Redis key expiry and S3 lifecycle rules which remove data without any custom job.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps storage bounded automatically without manual intervention.
- Reduces the real security and compliance risk of accumulating stale unneeded data.
- A clear log trail makes any unexpected removal easy to trace and explain.

### 8.2 Limitations

- A bug in the cutoff check can delete data that was still needed.
- Scheduled jobs need monitoring because a silently failing cleanup job lets stale data pile up anyway.
- A scheduler inside the web app runs once per worker unless you guard it.
- Large deletes can lock tables so very big cleanups should run in batches.

### 8.3 Alternatives to consider

For simple time based expiry let the storage do the work. MongoDB TTL indexes delete documents after a set age and Redis can expire keys and S3 lifecycle rules can delete old objects. These remove the need for a custom cleanup job entirely.

---

## 9. Best Practices

- Always include a clear cutoff check and a dry run mode before deleting anything.
- Log every cleanup run and how much it removed.
- Monitor the job itself because a silently failing job defeats its purpose.
- Run heavy jobs in exactly one place and not once per web worker.
- Delete in batches when a table has millions of stale rows.

---

## 10. Real Company Usage

Most systems that accept file uploads run some form of scheduled temp file cleanup or use storage lifecycle rules for it.

Session and authentication systems commonly clean up expired sessions on a regular schedule.

Platforms that handle personal data often run cleanup jobs to enforce their data retention policy automatically.

---

## 11. Hands-on Project

Here is a self contained version you can run as is. It creates three fake partial uploads in a temp directory with two of them backdated past the 24 hour limit. It then calls the endpoint in dry run mode first and for real second. TestClient lets a plain Python script call the app without starting a server. The Testing module covers it in depth later.

```python
import logging
import os
import tempfile
import time
from pathlib import Path
from fastapi import FastAPI
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(message)s")
logger = logging.getLogger("cleanup")
logger.setLevel(logging.INFO)

TEMP_DIR = Path(tempfile.mkdtemp())
MAX_AGE_SECONDS = 24 * 60 * 60

def cleanup_temp_files(dry_run: bool = False) -> list[str]:
    if not TEMP_DIR.is_dir():
        return []
    cutoff = time.time() - MAX_AGE_SECONDS
    removed = []
    for path in sorted(TEMP_DIR.iterdir()):
        if path.is_file() and path.stat().st_mtime < cutoff:
            if not dry_run:
                path.unlink(missing_ok=True)
            removed.append(path.name)
    logger.info("%s %d files: %s", "would remove" if dry_run else "removed", len(removed), removed)
    return removed

app = FastAPI()

@app.post("/admin/cleanup")
def trigger_cleanup(dry_run: bool = True):
    removed = cleanup_temp_files(dry_run=dry_run)
    return {"dry_run": dry_run, "count": len(removed)}

def make_file(name: str, age_hours: float) -> None:
    path = TEMP_DIR / name
    path.write_text("partial upload")
    old = time.time() - age_hours * 3600
    os.utime(path, (old, old))

if __name__ == "__main__":
    make_file("upload_a.part", 30)
    make_file("upload_b.part", 50)
    make_file("upload_c.part", 2)
    client = TestClient(app)
    print(client.post("/admin/cleanup").json())
    print(client.post("/admin/cleanup", params={"dry_run": False}).json())
    print("left:", sorted(p.name for p in TEMP_DIR.iterdir()))
```

Run the file. In a terminal the log lines and printed responses appear in this order:

```text
INFO would remove 2 files: ['upload_a.part', 'upload_b.part']
{'dry_run': True, 'count': 2}
INFO removed 2 files: ['upload_a.part', 'upload_b.part']
{'dry_run': False, 'count': 2}
left: ['upload_c.part']
```

The two hour old file survives because it is still inside the grace period. Change MAX_AGE_SECONDS to one hour and run it again to see the third file removed too.

---

## 12. Production Tips & Debugging

- If storage keeps growing check whether the cleanup job is running at all by looking for its log line.
- Test the cutoff logic carefully because an off by one mistake in hours or days deletes data too early.
- Alert on cleanup job failures because a silently broken job defeats its purpose.
- Use server time in UTC or plain timestamps for cutoffs so timezone changes do not shift the rule.

> **Common mistake**
> 
> Building a cleanup job with no logging of what it removed. When a user later reports something missing there is no way to tell whether the job deleted it.

---

## 13. Summary

Scheduled cleanup jobs remove stale data automatically and keep storage bounded and reduce manual work and compliance risk.

- Always include a clear cutoff check and a dry run mode before deleting anything.
- Log every cleanup run and run heavy jobs in exactly one place.
- This completes Module 20. The next module covers Routers which organise a growing application into logical groups.

