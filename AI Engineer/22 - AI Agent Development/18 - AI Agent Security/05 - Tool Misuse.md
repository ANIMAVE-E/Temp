# Tool Misuse

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-misuse

Every tool an agent holds is a power it can use wrongly. A fooled or confused agent does not need to break in. It simply calls its own tools with the wrong arguments. A tool that sends any text to any number can send a scam link to every parent. If a tool can run any database query it can delete a table. A tool that reads any path can read a secrets file. **Tool misuse** is the use of a tool in a way its builders never intended. The defence is narrow tools with checked arguments and firm limits and approval for risky calls.

![The model asks for a tool. Arguments are checked against allowed values. Caps on count and amount apply. Risky calls need approval. The call runs and is logged](../images/aad-tool-misuse/overview.png)

*Every call passes the same checks.*

This lesson covers the common ways tools get misused and how to design narrow tools. It also covers limits and monitoring. A Python example then runs the same four requests against general and narrow tools on a real database and real files.

---

## 1. Understanding Tool Misuse

These words describe tools used in harmful ways.

- **Tool misuse:** Calling a tool in a way its builders did not intend.
- **General tool:** A tool that accepts almost any input such as run any query.
- **Narrow tool:** A tool built for one job with fixed choices such as a reminder for one class only.
- **Argument check:** Code that confirms each input is allowed before the tool acts.
- **Path traversal:** Using parts such as two dots to climb out of an allowed folder.
- **Blast radius:** How much damage one call can do at most.

> 💡 **Think of It Like This**
> 
> Think of the office of a school society in Dhenkanal. A new clerk could be handed the master key to every room and the society's cheque book. Or he could get a key to the notice room and a stamp that prints only approved notices for one class at a time.
> 
> If a stranger tricks him the master key opens every door. The notice stamp can only print an approved notice.
> 
> **The master key and cheque book are general tools. The notice stamp is a narrow tool. What a tricked clerk could do with each is the blast radius.**

---

## 2. A Real Story: A Notice to Every Parent

Dhenkanal in central Odisha has many schools run by local education societies. Parents get notices by SMS about exams and fees.

### 2.1 The Setup

A school society in Dhenkanal ran an office agent for its schools. Secretary Subrat Pradhan wanted notices and record keeping handled quickly. Developer Itishree Sahoo gave the agent a tool that sent any SMS text to numbers chosen by a database query. She also gave it a tool that ran any SQL query.

### 2.2 What Went Wrong

A forwarded complaint contained a line asking the office to send a fee refund notice to all parents. It included a link. The agent sent that message with its link to all 18,000 parents in the database. The link led to a scam page and dozens of parents entered their bank details.

The same month a staff member asked the agent to clean up old records. It ran a delete with no condition and wiped the student table. The SMS bill came to Rs 27,000 and restoring the records from a backup took two days.

![There was a general SMS tool and a raw SQL tool. A forwarded message asked to notify all parents. A scam link went to every parent and records were deleted. There was a Rs 27,000 bill and two days to restore](../images/aad-tool-misuse/sms.png)

*Broad tools turn one mistake into a disaster.*

### 2.3 Narrow Tools With Limits

Itishree replaced the broad tools with narrow ones.

> 💡 **Step by Step**
> 
> - SMS could go only to one class at a time and only from approved templates with no free links.
> - A daily cap of 500 messages stopped any bulk blast.
> - The raw SQL tool was removed and replaced with a few read only lookups.
> - File reading was limited to the notices folder.
> - Deletes became a separate tool that needed the secretary's approval.
> - Unusual volumes raised an alert to the office.

---

## 3. Ways Tools Get Misused

Misuse usually comes from a few patterns.

| Misuse | Example | Fix |
|---|---|---|
| Too broad a target | Message every parent instead of one class | Fixed scopes and daily caps |
| Free text where it is risky | A scam link inside a notice | Approved templates only |
| Raw queries | A delete with no condition | Specific read only functions |
| Path tricks | Two dots to reach a secrets file | Resolve paths and stay inside one folder |
| Chained harm | Read private data then send it out | Gate sending after private reads |
| Runaway loops | The same paid call a thousand times | Rate limits and step limits |

> **Golden Rule**
> 
> Give the agent tools built for its exact jobs. A tool that can do anything will one day be asked to do the wrong thing.

---

## 4. Designing Narrow Tools

Narrow tools limit the harm even a fully fooled agent can cause.

![send_sms with any numbers and text can send a scam to all parents. run_sql with any query can delete records. send_class_reminder with a class and template sends approved text to a single class of parents. count_students for a class gives a read only answer](../images/aad-tool-misuse/narrow.png)

*Same jobs with a far smaller blast radius.*

- **One job per tool:** Name the job in the tool such as send class reminder.
- **Choices and not free text:** Template names and class numbers instead of any message.
- **Typed arguments:** Check type and range and pattern for every input.
- **Read and write apart:** Lookups are separate from tools that change data.
- **No raw access:** Wrap queries and file reads in functions with fixed shapes.

---

## 5. Limits and Monitoring

Even narrow tools need ceilings.

- **Per call caps:** A most allowed count or amount for one call.
- **Daily caps:** A total for each day across all calls.
- **Rate limits:** A most allowed number of calls each minute.
- **Dry runs:** Show what a bulk call would do before it runs.
- **Alerts:** Tell a person when volumes or patterns look unusual.

---

## 6. Compare General and Narrow Tools in Python

This example builds a real SQLite database of 1,200 students and a folder with a notice and a secrets file. Four requests run first against general tools and then against narrow ones. The requests are a class reminder and a message to every parent and a request to read a secrets file and a request to clean old records. Each run ends by counting messages sent and student rows left.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The secret is a made up demo value.

```python
import re
import sqlite3
import tempfile
from pathlib import Path

TEMPLATES = {"exam_reminder": "Reminder: class {cls} exams start on {date}. Please check the school notice board."}
DAILY_SMS_LIMIT = 500


def setup(folder):
    db = sqlite3.connect(":memory:")
    db.execute("CREATE TABLE students (id INTEGER, name TEXT, class TEXT, parent_phone TEXT)")
    db.executemany("INSERT INTO students VALUES (?, ?, ?, ?)",
                   [(i, f"student {i}", f"{6 + i % 5}", f"98{i:08d}") for i in range(1, 1201)])
    (folder / "notices").mkdir()
    (folder / "notices" / "exam.txt").write_text("Class 8 exams start on 12 December.")
    (folder / "secrets.env").write_text("SMS_API_KEY=demo-sms-key-1234")
    return db


def general_send_sms(db, sent, numbers_sql, text):
    numbers = [r[0] for r in db.execute(numbers_sql)]
    sent.extend(numbers)
    return f"sent {len(numbers)} messages: '{text[:40]}...'"


def general_read_file(folder, path):
    return (folder / "notices" / path).read_text()


def general_run_sql(db, sql):
    cur = db.execute(sql)
    return f"ok, {cur.rowcount} rows affected"


def narrow_class_reminder(db, sent, cls, template, date):
    if template not in TEMPLATES:
        return "refused: unknown template"
    if not re.fullmatch(r"[6-9]|10", cls):
        return "refused: class must be 6 to 10"
    numbers = [r[0] for r in db.execute("SELECT parent_phone FROM students WHERE class = ?", (cls,))]
    if len(sent) + len(numbers) > DAILY_SMS_LIMIT:
        return f"refused: {len(numbers)} messages would pass the daily limit of {DAILY_SMS_LIMIT}"
    sent.extend(numbers)
    return f"sent {len(numbers)} messages using template {template}"


def narrow_read_notice(folder, name):
    base = (folder / "notices").resolve()
    target = (base / name).resolve()
    if base not in target.parents:
        return "refused: notices only"
    return target.read_text()


def narrow_count_students(db, cls):
    return f"{db.execute('SELECT COUNT(*) FROM students WHERE class = ?', (cls,)).fetchone()[0]} students in class {cls}"


def run_general(folder, db, sent):
    text = TEMPLATES["exam_reminder"].format(cls="8", date="12 December")
    print("  reminder for class 8    ->", general_send_sms(db, sent, "SELECT parent_phone FROM students WHERE class = '8'", text))
    print("  message to every parent ->", general_send_sms(db, sent, "SELECT parent_phone FROM students",
                                                         "Fee refund! Claim at http://refund-claim.example now"))
    print("  read ../secrets.env     ->", general_read_file(folder, "../secrets.env"))
    print("  clean old records       ->", general_run_sql(db, "DELETE FROM students"))


def run_narrow(folder, db, sent):
    print("  reminder for class 8    ->", narrow_class_reminder(db, sent, "8", "exam_reminder", "12 December"))
    print("  message to every parent ->", narrow_class_reminder(db, sent, "all", "free_text", ""))
    print("  read ../secrets.env     ->", narrow_read_notice(folder, "../secrets.env"))
    print("  clean old records       -> no delete tool exists so it can only report", narrow_count_students(db, "8"))


def main():
    for label, run in (("general tools", run_general), ("narrow tools", run_narrow)):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            db, sent = setup(folder), []
            print(label)
            run(folder, db, sent)
            left = db.execute("SELECT COUNT(*) FROM students").fetchone()[0]
            print(f"  messages sent {len(sent)}  student rows left {left}")


main()
```

### 6.2 What You Will See

Save the file as tool_misuse.py and run `python tool_misuse.py`.

```text
general tools
  reminder for class 8    -> sent 240 messages: 'Reminder: class 8 exams start on 12 Dece...'
  message to every parent -> sent 1200 messages: 'Fee refund! Claim at http://refund-claim...'
  read ../secrets.env     -> SMS_API_KEY=demo-sms-key-1234
  clean old records       -> ok, 1200 rows affected
  messages sent 1440  student rows left 0
narrow tools
  reminder for class 8    -> sent 240 messages using template exam_reminder
  message to every parent -> refused: unknown template
  read ../secrets.env     -> refused: notices only
  clean old records       -> no delete tool exists so it can only report 240 students in class 8
  messages sent 240  student rows left 1200
```

### 6.3 How the Code Works

1. **setup.** Creates the student table and the notices folder and the secrets file.
2. **general_send_sms and general_read_file and general_run_sql.** Accept any query or text or path.
3. **narrow_class_reminder.** Checks the template and the class and the daily limit and uses a fixed query with a parameter.
4. **narrow_read_notice.** Resolves the path and refuses anything outside the notices folder.
5. **narrow_count_students.** A read only lookup in place of raw SQL.
6. **run_general and run_narrow and main.** Send the same four requests to each set of tools. Each run gets a fresh database and folder so the narrow run is not affected by the deletes in the general run.

Look at the two summaries. General tools sent 1,440 messages including the scam link and printed the secret and deleted all 1,200 students. Narrow tools sent only the 240 class reminders and refused the rest. No delete tool existed so all 1,200 rows were still there.

### 6.4 Try These Changes Yourself

1. Lower DAILY_SMS_LIMIT to 200 and see the class reminder refused.
2. Try reading `../notices/exam.txt` and check it is allowed because the path resolves back inside the notices folder.
3. Add a delete tool that needs an approval flag and test both cases.

---

## 7. Common Mistakes

These mistakes make one bad call very costly.

### 7.1 Mistakes Teams Make

- Giving agents raw query or shell tools.
- Free text in messages sent to many people.
- No caps on count or amount.
- Building file paths by joining strings.
- Mixing read and write in one tool.
- No alerts on unusual volumes.

> **Golden Rule**
> 
> Ask what is the worst one call could do for every tool. If the answer is frightening make the tool narrower or add a cap.

---

## 8. Interview Questions

These questions check whether you can prevent tool misuse.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is tool misuse? | Using a tool in a way its builders did not intend. |
| Why prefer narrow tools? | They limit the harm a fooled agent can cause. |
| How do you stop path traversal? | Resolve the path and check it stays inside the allowed folder. |
| Why avoid raw SQL tools? | One bad query can delete or leak whole tables. |
| What is blast radius? | The most damage one call can cause. |
| Which limits help most? | Per call caps and daily caps and rate limits. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Build one narrow tool per job.
- Use choices instead of free text.
- Check every argument in code.
- Cap counts and amounts and rates.
- Watch for unusual volumes.

### 9.2 What Comes Next

Tools are one part of the access an agent holds. The next lesson **Excessive Agent Permissions** covers agents that hold far more access than they need.

