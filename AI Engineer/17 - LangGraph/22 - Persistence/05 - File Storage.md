# File Storage

*AI Engineer › LangGraph › Persistence* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/file-storage

MongoDB from the previous topic stores flexible structured documents well. It is a poor home for large binary content such as a generated PDF report or a chart image or an uploaded file. File Storage means keeping those files on disk or on a mounted volume. The database stores only a reference to each file which is usually its path plus a few facts like size and type.

This matters as soon as an agent starts producing real files. It also matters for LangGraph itself. A checkpointer saves the whole graph state at every step so bytes kept in state get copied into every checkpoint. A short path string costs almost nothing.

![File Storage large binary files PDFs images generated documents kept out of the database entirely](../images/file-storage/1786092002664-758195635.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a reporting agent at a Pune SaaS company that builds a PDF summary for each customer. The first version kept the PDF bytes inside a MongoDB document and also inside graph state. Documents grew large and queries slowed and the biggest reports hit MongoDB's 16 MB document limit. Every checkpoint also carried a copy of the PDF. The fix was to save the PDF to disk and keep only its path in state and in MongoDB.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Large binary files inside a database make backups slow and queries heavy and replicas expensive. Inside LangGraph state they bloat every checkpoint. Neither the database nor the checkpointer is built for this job.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Disks and volumes are built to hold large files and can stream them straight to a user. Keeping files there and only references in the database gives each system the job it is good at.

---

## 2. Core Concepts

### 2.1 Files on disk references in the database

The file bytes live on disk or a mounted volume. The database stores the path or an id plus useful metadata such as content type and size and a SHA-256 hash. The hash lets you detect a file that changed or got corrupted. Any database from this module works for the reference. That includes SQLite and PostgreSQL and MongoDB.

### 2.2 A dedicated storage directory

Write generated files under one dedicated root such as generated_reports and never next to your code. Group them by customer or by date so they are easy to find and easy to delete. Store paths relative to that root. You can then move the root to a new disk or a Docker volume without rewriting every database row.

### 2.3 Referencing files from state

A node that creates a file returns its path as a normal state update. This is the same pattern from Module 2 for passing data between nodes. Later nodes read the path and open the file only if they need it. The checkpointer then stores a short string instead of the bytes.

### 2.4 Safe file names and atomic writes

Never build a path straight from user input. A customer_id like ../../etc would escape your storage folder. This attack is called path traversal. Replace every character outside a safe set before using a value in a file name. Also write to a temporary file first and then rename it into place. The rename is atomic on the same file system so a reader never sees a half written file.

### 2.5 Cleanup and retention

Generated files pile up. Decide how long each kind of file must be kept and delete older ones on a schedule. Delete the database row in the same job so you never keep a reference to a file that no longer exists.

| What | Where it lives | Example |
|---|---|---|
| Structured business data | PostgreSQL or MongoDB from earlier topics | Customer name and report period |
| Large binary files | Disk or a mounted volume | generated_reports/cust-42/2026-Q3.pdf |
| The file reference | A row or document in the database | path and size and sha256 |
| Graph state | The checkpointer | Only the path string |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow generating and referencing a file**
> 
> - A node creates file content such as a PDF report or a chart image.
> - It builds a safe path under the storage root from cleaned values.
> - It writes to a temporary file and renames it to the final name.
> - It returns the path as a state update.
> - A later node records the path and size and hash in the database.
> - A scheduled job deletes files past their retention period together with their rows.

![An agent generating a large file saving it to disk or a mounted volume then storing only the file path in state or MongoDB](../images/file-storage/1786092004669-655090657.png)

---

## 4. Architecture & System Design

### 4.1 Separating binary storage from structured storage

Structured data and binary files belong in different systems. The database answers questions like which reports does customer 42 have. The file system serves the bytes. A path reference connects the two. Your API reads the row and then streams the file back to the user.

### 4.2 Local disk in containers

A container's own file system disappears when the container is replaced. In Docker or Kubernetes mount a volume at the storage root so files survive restarts and deploys. A volume still belongs to one machine. When several servers need the same files you move to Cloud Storage which is the next topic.

---

## 5. Examples

### 5.1 A simple example

A LangGraph node writes a small text report and returns only its path in state.

```python
from pathlib import Path
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

STORAGE_DIR = Path("generated_reports")

class State(TypedDict):
    ticket_id: str
    notes: str
    report_path: str

def write_report(state: State) -> dict:
    STORAGE_DIR.mkdir(parents=True, exist_ok=True)
    path = STORAGE_DIR / f"{state['ticket_id']}.txt"
    path.write_text(f"Ticket {state['ticket_id']}\n{state['notes']}\n", encoding="utf-8")
    return {"report_path": path.as_posix()}

builder = StateGraph(State)
builder.add_node("write_report", write_report)
builder.add_edge(START, "write_report")
builder.add_edge("write_report", END)
graph = builder.compile()

result = graph.invoke({"ticket_id": "T-1001", "notes": "Customer asked for a GST invoice copy."})
print("Path in state:", result["report_path"])
print(Path(result["report_path"]).read_text(encoding="utf-8"), end="")
```

Output:

```text
Path in state: generated_reports/T-1001.txt
Ticket T-1001
Customer asked for a GST invoice copy.
```

### 5.2 A slightly bigger example

A chart image is saved with matplotlib and a reference row is stored in SQLite with its content type and size and SHA-256 hash. The bytes never enter the database.

```python
import hashlib
import sqlite3
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

STORAGE_DIR = Path("generated_reports/charts")
STORAGE_DIR.mkdir(parents=True, exist_ok=True)

db = sqlite3.connect(":memory:")
db.execute("""
    CREATE TABLE files (
        file_id TEXT PRIMARY KEY,
        path TEXT NOT NULL,
        content_type TEXT NOT NULL,
        size_bytes INTEGER NOT NULL,
        sha256 TEXT NOT NULL
    )
""")

def save_chart(file_id: str, months: list[str], spend: list[int]) -> str:
    fig, ax = plt.subplots(figsize=(4, 3))
    ax.bar(months, spend, color="#1f77b4")
    ax.set_title("Monthly cloud spend (Rs thousand)")
    path = STORAGE_DIR / f"{file_id}.png"
    fig.savefig(path, dpi=100)
    plt.close(fig)

    data = path.read_bytes()
    db.execute(
        "INSERT INTO files VALUES (?, ?, ?, ?, ?)",
        (file_id, path.as_posix(), "image/png", len(data), hashlib.sha256(data).hexdigest()),
    )
    db.commit()
    return file_id

file_id = save_chart("chart-cust-42-q3", ["Jul", "Aug", "Sep"], [120, 135, 150])
path, content_type, size = db.execute(
    "SELECT path, content_type, size_bytes FROM files WHERE file_id = ?", (file_id,)
).fetchone()
print("Stored reference:", path, content_type)
print("File exists:", Path(path).exists(), "| size over 5 KB:", size > 5000)
```

Output:

```text
Stored reference: generated_reports/charts/chart-cust-42-q3.png image/png
File exists: True | size over 5 KB: True
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial reporting agent creates a PDF summary and a chart image for each request. Both go into a reports folder on a mounted volume grouped by customer. MongoDB stores the request details plus the two paths and sizes. Reports older than one year are deleted every night together with their references. The database stays small even after thousands of reports.

---

## 6. Code Implementation

A safe save_report function. It cleans names before using them in a path and writes atomically through a temporary file.

```python
import re
from pathlib import Path

STORAGE_DIR = Path("generated_reports")

def safe_name(value: str) -> str:
    cleaned = re.sub(r"[^A-Za-z0-9_-]", "_", value)
    if not cleaned.strip("_"):
        raise ValueError(f"unusable name: {value!r}")
    return cleaned

def save_report(content: str, customer_id: str, period: str) -> str:
    folder = STORAGE_DIR / safe_name(customer_id)
    folder.mkdir(parents=True, exist_ok=True)
    final_path = folder / f"{safe_name(period)}.txt"
    temp_path = final_path.with_suffix(".tmp")
    temp_path.write_text(content, encoding="utf-8")
    temp_path.replace(final_path)
    return final_path.as_posix()

print("Saved report to:", save_report("Quarterly summary for customer 42", "cust-42", "2026-Q3"))
print("Saved report to:", save_report("Sneaky", "../../etc", "passwd"))
```

Output:

```text
Saved report to: generated_reports/cust-42/2026-Q3.txt
Saved report to: generated_reports/______etc/passwd.txt
```

The second call shows the path traversal attempt being neutralised. The file stays inside generated_reports instead of reaching a system folder.

---

## 7. Libraries & Ecosystem

- pathlib from the standard library for building paths and reading and writing files.
- shutil for copying and moving files and checking free disk space.
- hashlib for SHA-256 hashes of stored files.
- fpdf2 or reportlab for creating PDF reports and matplotlib for chart images.
- FastAPI FileResponse or Flask send_file to stream a stored file to the user. Both appear in the next module.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps the database and the checkpoints small and fast.
- Files can be streamed or downloaded without touching the database.
- Disks handle large files far better than database rows or documents.
- No extra service to run for a single server app.

### 8.2 Limitations

- A local path only works on one machine. Other servers cannot see the file.
- The disk can fill up so you need monitoring and a cleanup job.
- Backups of the database and the files must be planned together or references can point to missing files.

### 8.3 Alternatives to consider

For apps running on several servers or needing durable shared files use Cloud Storage which is the next topic. It keeps the same reference pattern but moves the bytes to an object store.

---

## 9. Best Practices

- Never put large binary content in a database row or in graph state.
- Clean every value used in a file name to block path traversal.
- Write to a temporary file and rename it so readers never see partial files.
- Store relative paths plus size and content type and a hash.
- Delete expired files and their references in the same job.

---

## 10. Real Company Usage

Storing files outside the database and keeping only a reference is the standard advice in the PostgreSQL and MongoDB communities. MongoDB documents are capped at 16 MB and its own GridFS feature exists only for files above that size.

Web frameworks follow the same pattern. Django's FileField stores only a path in the database and saves the file through a storage backend that can be local disk or a cloud bucket.

Single server apps often start with local disk and switch the storage backend to cloud storage once they add more servers.

---

## 11. Hands-on Project

This project is a two node graph with a checkpointer. The first node writes a report safely and returns its path. The second records the file in SQLite. A cleanup job then removes a report older than 30 days. os.utime fakes the old date so you can see the cleanup work.

```python
import os
import re
import sqlite3
import time
from pathlib import Path
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

STORAGE_DIR = Path("generated_reports")
RETENTION_DAYS = 30

db = sqlite3.connect("reports.db")
db.execute("""
    CREATE TABLE IF NOT EXISTS report_files (
        path TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        size_bytes INTEGER NOT NULL
    )
""")

def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]", "_", value)

class State(TypedDict):
    customer_id: str
    period: str
    summary_text: str
    report_path: str

def generate_report(state: State) -> dict:
    folder = STORAGE_DIR / safe_name(state["customer_id"])
    folder.mkdir(parents=True, exist_ok=True)
    final_path = folder / f"{safe_name(state['period'])}.txt"
    temp_path = final_path.with_suffix(".tmp")
    temp_path.write_text(
        f"Report for {state['customer_id']} ({state['period']})\n\n{state['summary_text']}\n",
        encoding="utf-8",
    )
    temp_path.replace(final_path)
    return {"report_path": final_path.as_posix()}

def record_file(state: State) -> dict:
    size = Path(state["report_path"]).stat().st_size
    db.execute(
        "INSERT OR REPLACE INTO report_files VALUES (?, ?, ?)",
        (state["report_path"], state["customer_id"], size),
    )
    db.commit()
    return {}

def cleanup_old_reports(now: float) -> list[str]:
    cutoff = now - RETENTION_DAYS * 86400
    removed = []
    for (path,) in db.execute("SELECT path FROM report_files").fetchall():
        file = Path(path)
        if not file.exists() or file.stat().st_mtime < cutoff:
            file.unlink(missing_ok=True)
            db.execute("DELETE FROM report_files WHERE path = ?", (path,))
            removed.append(path)
    db.commit()
    return removed

builder = StateGraph(State)
builder.add_node("generate_report", generate_report)
builder.add_node("record_file", record_file)
builder.add_edge(START, "generate_report")
builder.add_edge("generate_report", "record_file")
builder.add_edge("record_file", END)
graph = builder.compile(checkpointer=InMemorySaver())

for customer, period, text in [
    ("cust-42", "2026-Q2", "Spending was flat this quarter."),
    ("cust-42", "2026-Q3", "Spending rose 12 percent mainly on software licences."),
]:
    config = {"configurable": {"thread_id": f"{customer}-{period}"}}
    result = graph.invoke(
        {"customer_id": customer, "period": period, "summary_text": text}, config
    )
    print("Saved:", result["report_path"])

saved_state = graph.get_state({"configurable": {"thread_id": "cust-42-2026-Q3"}}).values
print("Checkpoint keeps the path:", saved_state["report_path"])
print("Files tracked:", db.execute("SELECT COUNT(*) FROM report_files").fetchone()[0])

old_file = STORAGE_DIR / "cust-42" / "2026-Q2.txt"
forty_days_ago = time.time() - 40 * 86400
os.utime(old_file, (forty_days_ago, forty_days_ago))
print("Removed by cleanup:", cleanup_old_reports(time.time()))
print("Files tracked:", db.execute("SELECT COUNT(*) FROM report_files").fetchone()[0])
print(Path("generated_reports/cust-42/2026-Q3.txt").read_text(encoding="utf-8"), end="")
```

Output:

```text
Saved: generated_reports/cust-42/2026-Q2.txt
Saved: generated_reports/cust-42/2026-Q3.txt
Checkpoint keeps the path: generated_reports/cust-42/2026-Q3.txt
Files tracked: 2
Removed by cleanup: ['generated_reports/cust-42/2026-Q2.txt']
Files tracked: 1
Report for cust-42 (2026-Q3)

Spending rose 12 percent mainly on software licences.
```

The checkpoint holds only the path string. The SQLite table tracked both reports and the cleanup removed the old file and its row together. Running the script again gives the same output because the Q2 report is regenerated and then cleaned up again.

---

## 12. Production Tips & Debugging

- FileNotFoundError on a second server means the file lives only on the first server's disk. Move to shared storage.
- Monitor free disk space and alert well before the volume fills.
- Set file permissions so only the app user can read generated reports with customer data.
- Schedule cleanup with cron or a background worker and log what it deleted.
- Move to Cloud Storage once a deployment spans several servers.

> **Common mistake**
> 
> Saving a local file path in a database shared by several app servers. A request served by another server cannot open the file because it exists only on the disk of the server that created it. That limitation is exactly what Cloud Storage in the next topic solves.

---

## 13. Summary

File Storage keeps large binary content on disk or a mounted volume. The database and the graph state keep only a small reference.

- Store paths plus size and type and a hash. Never store the bytes in a row or in state.
- Clean file names and write atomically.
- Delete expired files together with their references.
- The next topic Cloud Storage applies the same pattern to a shared object store for multi server apps.

