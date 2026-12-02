# Writing Files

*Python › File Handling*

Source: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-writing-files

The past two topics opened and read real files, this one covers genuinely putting data onto disk in the first place, the exact step that created sales_log.txt and attendance.txt in earlier examples. A Chennai courier office genuinely writes each new parcel's details into a real dispatch register, sometimes starting a genuinely fresh page, sometimes adding onto the existing one, exactly the choice between "w" mode and "a" mode from the opening-files topic.

This topic looks closely at file.write() and file.writelines(), the genuine tools for putting real, permanent text onto disk.

![write or writelines, text becomes real bytes on disk, w mode erases, a mode appends](images/python-writing-files/1786105337566-188517750.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Chennai courier office genuinely writes each new parcel's details into a real dispatch register, choosing a fresh page for a brand new register, or genuinely adding onto today's existing page for one already in use. file.write(), opened in "a" mode, exactly this topic's dispatch.txt example, genuinely adds each new parcel entry onto the end without ever erasing what came before.

### 1.2 The business problem

> **The business problem**
>
> Data computed by a program, exactly every example through Module 17, genuinely vanishes the moment the program ends, with no real way for a courier office to keep a permanent dispatch record at all.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> file.write() genuinely turns in-memory data into real, permanent bytes on disk, exactly the courier office's dispatch register, letting a program's output genuinely survive beyond a single run.

---

## 2. Core Concepts

### 2.1 file.write(text), genuinely one string at a time

file.write("Hello\n") genuinely writes exactly that string to the file, including a real newline character if you want one, write() never adds one automatically.

### 2.2 file.writelines(list), genuinely many strings at once

file.writelines(["a\n", "b\n"]) genuinely writes each string from a real list, exactly Module 8's lists, one after another, again with no automatic newlines added.

### 2.3 "w" mode, genuinely a fresh start

Opening in "w" mode genuinely erases any existing content the instant the file opens, exactly a courier office starting a genuinely brand new register.

### 2.4 "a" mode, genuinely adding on

Opening in "a" mode genuinely adds new content onto the end of an existing file, exactly the courier office adding a new parcel entry onto today's existing page.

| Method | Genuinely Writes |
|---|---|
| file.write(text) | One string exactly as given |
| file.writelines(list) | Every string in a list, one after another |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, logging a real parcel dispatch**
>
> Open dispatch.txt in "a" mode, adding onto any existing real record.Call file.write() with the new parcel's details, including a trailing newline.The write is genuinely buffered briefly in memory.Calling close() genuinely flushes it to real, permanent disk storage.

![file dot write of a real line, buffered in memory briefly, flushed to real disk on close](images/python-writing-files/1786105340910-666722757.png)

---

## 4. Architecture & System Design

### 4.1 Buffering, genuinely why close matters

A write genuinely sits briefly in an in-memory buffer before the operating system actually commits it to disk, close() genuinely guarantees that final flush happens, exactly why the previous topic warned about forgetting it.

---

## 5. Examples

### 5.1 A simple example

Opening a file in "w" mode and writing three separate lines with three separate write() calls.

### 5.2 A slightly bigger example

The exact same three lines, now written in a single writelines() call from a real list.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Chennai courier office's dispatch software genuinely opens dispatch.txt in "a" mode for every single new parcel, exactly this topic's real-life example, building a genuine permanent, ever-growing record across many real days of operation.

---

## 6. Code Implementation

Here is the courier office's dispatch logging from this topic's production example, worked out fully in code.

```python
def log_dispatch(parcel_id, destination, weight_kg):
    file = open("dispatch.txt", "a")
    file.write(f"{parcel_id} | {destination} | {weight_kg}kg\n")
    file.close()

log_dispatch("PCL1001", "Chennai to Madurai", 2.5)
log_dispatch("PCL1002", "Chennai to Coimbatore", 1.2)
log_dispatch("PCL1003", "Chennai to Trichy", 4.0)

file = open("dispatch.txt", "r")
print("Today's dispatch record:")
print(file.read())
file.close()
```

---

## 7. Libraries & Ecosystem

- No external library is needed, write() and writelines() are core built-in file methods.
- Module 18's the with statement, the genuinely safer standard way to guarantee a write is properly flushed and the file properly closed.
- Module 18's working with CSV files and JSON files, both build on this exact same writing foundation for structured real data.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a program genuinely produce real, permanent output, exactly the courier office's dispatch register.
- "w" and "a" modes give precise, deliberate real control over erasing versus appending.
- writelines() genuinely writes many lines efficiently from one real list at once.

### 8.2 Limitations

- write() never adds a newline automatically, a genuinely easy detail to forget, producing one long, unreadable line.
- "w" mode's silent erasure, opened accidentally on an existing file, can genuinely destroy real data with no warning at all.

### 8.3 Alternatives to consider

For structured data genuinely needing a defined format, exactly tabular or nested data, the upcoming CSV and JSON topics offer a more genuinely suitable real approach than plain write().

---

## 9. Best Practices

- Always genuinely include \n explicitly when a new line is wanted, write() never adds one on its own.
- Double-check "w" versus "a" mode deliberately before writing to a file that genuinely already holds real data.
- Prefer writelines() over a loop of separate write() calls when a real list of lines already exists.

---

## 10. Real Company Usage

Application logs, exactly this topic's dispatch.txt, are genuinely one of the most common real files written continuously by production systems, almost always opened in "a" mode.

Report generation and data export features across genuinely real companies rely directly on write() or writelines() to produce a real, downloadable file.

---

## 11. Hands-on Project

Let us build a small program genuinely logging a shop's daily expenses to a real file, appending one entry per real transaction.

```python
def log_expense(category, amount):
    file = open("expenses.txt", "a")
    file.write(f"{category}: Rs {amount}\n")
    file.close()

log_expense("Rent", 15000)
log_expense("Electricity", 2200)
log_expense("Supplies", 3400)

file = open("expenses.txt", "r")
lines = file.readlines()
file.close()

total = sum(float(line.split("Rs")[-1].strip()) for line in lines)
print(f"Total expenses so far: Rs {total}")
```

Run this program a few times in a row and see expenses.txt genuinely grow with each real run, "a" mode never erasing the previous entries, exactly this topic's courier office dispatch register building up over many real days.

---

## 12. Production Tips & Debugging

- One giant, unreadable line in a written file almost always means a missing \n in a write() call.
- Real data unexpectedly gone from a file almost always means it was accidentally opened in "w" mode instead of "a".
- Always genuinely close() after writing, or better, use the with statement, covered in the very next topic.

> **Common mistake**
>
> Opening a file in "w" mode inside a real loop that runs multiple times, each pass genuinely erases everything the previous pass wrote, leaving only the very last entry behind.

---

## 13. Summary

file.write() and file.writelines() genuinely turn in-memory data into real, permanent bytes on disk, exactly the Chennai courier office's dispatch register, "w" mode starts fresh, "a" mode adds on.

- write() genuinely writes one string exactly as given, no automatic newline at all.
- writelines() genuinely writes every string from a real list, one after another.
- The next topic, the with statement, covers the genuinely safer standard way to guarantee both reading and writing close properly, even when an error occurs.
