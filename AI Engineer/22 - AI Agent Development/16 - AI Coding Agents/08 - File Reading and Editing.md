# File Reading and Editing

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-file-reading-and-editing

Every code change ends in an edit to a file. How the edit is made decides what else might stop working. Rewriting a whole file from memory can drop lines nobody asked to change. A loose replace can hit two places when one was meant. An edit made on an old copy can undo someone else's work. **File reading and editing** done safely follows simple rules. Read the file with line numbers before editing. Change exact text that appears once. Refuse to edit a file that changed since it was read. Show the diff after every edit.

![Read with line numbers and then make an exact edit from old text to new text. If the old text is not found exactly once refuse and ask for more context. If it is apply the edit and show the diff](../images/aad-file-reading-and-editing/overview.png)

*Small exact edits that can be checked.*

This lesson covers reading files well and making exact edits. It also covers stale copies and diffs. A Python example then builds an edit tool and shows each safety check at work.

---

## 1. Understanding Safe Edits

These words describe how agents change files.

- **Line numbers:** Numbers shown with each line so edits and reports can point at exact places.
- **Range read:** Reading only the lines needed instead of a whole long file.
- **Exact edit:** Replacing one piece of old text with new text.
- **Uniqueness check:** Refusing an edit when the old text appears more or fewer than once.
- **Stale copy:** A version of a file read earlier that no longer matches the disk.
- **Diff:** The lines an edit removed and added.

> 💡 **Think of It Like This**
> 
> Think of a clerk at a college office in Tura correcting a fee notice. He reads the notice first and finds the exact line. He corrects that line with a pen and initials it.
> 
> He does not type the whole notice again from memory. If someone else has pinned a newer notice he reads that one before making his correction.
> 
> **Finding the line is reading with numbers and the pen mark is an exact edit. The initials are the diff. A newer notice means the old copy is stale.**

---

## 2. A Real Story: The Line That Disappeared

Tura in the Garo Hills of Meghalaya has colleges that serve students from across the region. Hostel and scholarship seats are filled through an online portal.

### 2.1 The Setup

A college in Tura kept its fee and seat rules in one Python file. Bursar Tengsrang Marak asked for the hostel late fee to be cut. Developer Chimchi Momin gave the task to a coding agent.

### 2.2 What Went Wrong

The agent's first try replaced the late rate everywhere it appeared. That cut the tuition late fee as well. On the second try it wrote the whole file again from memory. The new file left out the line with the scholarship seats.

The admission portal then showed no scholarship seats at all. Thirty students could not apply for two days before anyone noticed.

![One value had to change. The whole file was rewritten from memory and the scholarship seat line was dropped. Thirty students could not apply](../images/aad-file-reading-and-editing/rewrite.png)

*The change was small. The rewrite was not.*

### 2.3 Editing Safely

Chimchi replaced the agent's write tool with a careful edit tool.

> 💡 **Step by Step**
> 
> - Every file was read with numbered lines before any change.
> - Edits replaced exact text that had to appear exactly once.
> - Edits on a file that had changed since it was read were refused.
> - Every edit returned its diff for the agent and the person to see.
> - Whole file writes were allowed only for brand new files.

---

## 3. Reading Files Well

Good reading makes good edits possible.

| Practice | Why |
|---|---|
| Show line numbers | Edits and reports can point at exact places |
| Read ranges | Long files stay out of the context |
| Read before every edit | The agent sees the code as it is now |
| Read around the target | Nearby lines show what else depends on it |

---

## 4. Exact Edits

An exact edit changes one known piece of text and leaves the rest alone. Most coding agents give the model an edit tool of exactly this shape. Anthropic's text editor tool for Claude has a `str_replace` command that takes old text and new text and fails unless the old text matches exactly once. Other coding agents use the same idea or a patch in diff format.

- **Old text must match:** If it is not found the edit fails loudly.
- **Once only:** If it appears twice add more surrounding lines to make it unique.
- **Small pieces:** Change a few lines at a time rather than whole blocks.
- **Show the diff:** Return the removed and added lines after each edit.
- **No rewrites from memory:** Write whole files only when creating new ones.

> **Golden Rule**
> 
> Edit exact text that appears exactly once. If it appears twice add context until only one place matches.

---

## 5. Stale Copies

Other people and tools change files while the agent works.

![The agent reads the file and then someone else changes it. Before editing the tool checks whether the fingerprint matches the one taken at reading. If not it reads again first. If yes it edits](../images/aad-file-reading-and-editing/stale.png)

*Never edit an outdated copy.*

- **Fingerprint on read:** Store a hash of the file when it is read.
- **Compare on edit:** Refuse the edit if the file's hash has changed.
- **Read again:** Then make the edit on the current version.

---

## 6. Build an Edit Tool in Python

This example writes a fee rules file where the late rate appears twice. An edit tool reads with line numbers and refuses a non unique edit. It accepts the same edit with more context and refuses an edit on a stale copy. Last it shows what a rewrite from memory would have dropped.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import difflib
import hashlib
import pathlib
import tempfile

RULES = """def tuition_late_fee(days):
    late_rate = 0.05
    return 20000 * late_rate * days


def hostel_late_fee(days):
    late_rate = 0.05
    return 8000 * late_rate * days


HOSTEL_SEATS_GIRLS = 120
HOSTEL_SEATS_BOYS = 90
SCHOLARSHIP_SEATS = 30
"""


class FileTools:
    def __init__(self, root):
        self.root, self.seen = root, {}

    def read(self, name, start=1, end=None):
        text = (self.root / name).read_text()
        self.seen[name] = hashlib.sha256(text.encode()).hexdigest()
        lines = text.splitlines()[start - 1:end]
        return "\n".join(f"{n:>3}  {line}" for n, line in enumerate(lines, start))

    def edit(self, name, old, new):
        path = self.root / name
        text = path.read_text()
        if name not in self.seen:
            return "refused: read the file before editing it"
        if self.seen[name] != hashlib.sha256(text.encode()).hexdigest():
            return "refused: the file changed since it was last read so read it again"
        count = text.count(old)
        if count == 0:
            return "refused: the old text was not found so read the file again"
        if count > 1:
            return f"refused: the old text appears {count} times so add more context"
        updated = text.replace(old, new)
        path.write_text(updated)
        self.seen[name] = hashlib.sha256(updated.encode()).hexdigest()
        diff = difflib.unified_diff(text.splitlines(), updated.splitlines(), lineterm="", n=0)
        return "\n".join(line for line in diff if line[:1] in "+-" and line[:3] not in ("+++", "---"))


def main(root):
    (root / "rules.py").write_text(RULES)
    tools = FileTools(root)
    print("read lines 5 to 8")
    print(tools.read("rules.py", 5, 8))
    print()
    print("edit 1 ->", tools.edit("rules.py", "late_rate = 0.05", "late_rate = 0.02"))
    old = "def hostel_late_fee(days):\n    late_rate = 0.05"
    new = "def hostel_late_fee(days):\n    late_rate = 0.02"
    print("edit 2 ->", tools.edit("rules.py", old, new))
    (root / "rules.py").write_text((root / "rules.py").read_text().replace("SEATS_BOYS = 90", "SEATS_BOYS = 95"))
    print("edit 3 ->", tools.edit("rules.py", "SCHOLARSHIP_SEATS = 30", "SCHOLARSHIP_SEATS = 35"))
    tools.read("rules.py")
    print("edit 4 ->", tools.edit("rules.py", "SCHOLARSHIP_SEATS = 30", "SCHOLARSHIP_SEATS = 35"))
    print()
    from_memory = "def tuition_late_fee(days):\n    late_rate = 0.05\n    return 20000 * late_rate * days\n"
    current = (root / "rules.py").read_text()
    lost = [line for line in difflib.ndiff(current.splitlines(), from_memory.splitlines())
            if line.startswith("- ") and line[2:].strip()]
    print(f"a whole file rewrite from memory would drop {len(lost)} lines:")
    for line in lost:
        print(f"  {line}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as edit_tool.py and run `python edit_tool.py`.

```text
read lines 5 to 8
  5  
  6  def hostel_late_fee(days):
  7      late_rate = 0.05
  8      return 8000 * late_rate * days

edit 1 -> refused: the old text appears 2 times so add more context
edit 2 -> -    late_rate = 0.05
+    late_rate = 0.02
edit 3 -> refused: the file changed since it was last read so read it again
edit 4 -> -SCHOLARSHIP_SEATS = 30
+SCHOLARSHIP_SEATS = 35

a whole file rewrite from memory would drop 6 lines:
  - def hostel_late_fee(days):
  -     late_rate = 0.02
  -     return 8000 * late_rate * days
  - HOSTEL_SEATS_GIRLS = 120
  - HOSTEL_SEATS_BOYS = 95
  - SCHOLARSHIP_SEATS = 35
```

### 6.3 How the Code Works

1. **RULES.** A file where late_rate = 0.05 appears in two functions.
2. **read.** Returns numbered lines for a range and stores a fingerprint of the file.
3. **edit.** Refuses files that were never read or have changed since. It refuses old text that is missing or appears more than once and returns a diff on success.
4. **The outside change.** Plays another person editing the file between read and edit.
5. **difflib.ndiff.** Lists the lines a rewrite from memory would lose.

Look at the four edits. The first was refused because the text appeared twice. The second added the function line and changed only the hostel rate. The third was refused because the file had changed. The fourth worked after a fresh read. The last block lists six lines that writing from memory would have lost.

### 6.4 Try These Changes Yourself

1. Edit text that does not exist and read the message.
2. Change the tool to refuse edits that remove more than five lines.
3. Read lines 10 to 12 only and print them.

---

## 7. Common Mistakes

These mistakes change more than the task needed.

### 7.1 Mistakes Teams Make

- Rewriting whole files to change one value.
- Replacing text that appears in several places.
- Editing without reading the file first.
- Editing a copy that has gone stale.
- Hiding the diff from the person.
- Reading huge files whole instead of in ranges.

> **Golden Rule**
> 
> Return the diff after every edit. A change that cannot be seen cannot be checked.

---

## 8. Interview Questions

These questions check whether you can edit files safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why avoid whole file rewrites? | They can drop lines nobody asked to change. |
| What is an exact edit? | Replacing one known piece of old text with new text. |
| What if the old text appears twice? | Add more context until only one place matches. |
| What is a stale copy? | A version read earlier that no longer matches the disk. |
| How do you catch a stale copy? | Compare a stored fingerprint before editing. |
| Why show the diff? | So the agent and the person can check the change. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Read numbered lines first.
- Replace text found in one place only.
- Refuse edits on stale files.
- Show what each edit removed and added.
- Write whole files only when creating them.

### 9.2 What Comes Next

Agents also run commands such as tests and builds. The next lesson **Terminal and Shell Tools** covers running them safely.

