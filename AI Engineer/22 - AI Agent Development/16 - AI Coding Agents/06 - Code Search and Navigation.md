# Code Search and Navigation

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-code-search-and-navigation

Agents spend much of their time looking for code. The way they search decides what they will change. A **plain text search** finds every line containing a word. That includes longer names that contain it and text inside strings. A **whole word search** drops the longer names. A **symbol search** reads the syntax tree and finds only the real definition and the real calls. Good **code search and navigation** starts broad and then narrows. It confirms with symbols before any edit and jumps straight to the definition.

![Plain text search gives 9 hits. Whole word search gives 5. Symbol search gives 1 definition and 2 calls. Then the agent goes to the definition](../images/aad-code-search-and-navigation/overview.png)

*Each step narrows the list to what really matters.*

This lesson compares the three kinds of search and shows how to narrow results. A Python example then searches a small homestay app for one function and shows how many hits each kind returns.

---

## 1. Understanding Code Search

These words describe ways to find code.

- **Plain text search:** Finding every line that contains a piece of text.
- **Whole word search:** Finding the text only where it stands as a complete word.
- **Symbol search:** Finding definitions and calls by reading the syntax tree.
- **Definition:** The place where a function or class is written.
- **Reference:** Any place that uses a name such as a call or an import.
- **Go to definition:** Jumping straight to where a name is defined.

> 💡 **Think of It Like This**
> 
> Think of finding a guest named Tani at a homestay register in Ziro. Searching every page for the letters tani also finds Taniya and Mitani. A careful clerk looks for Tani as a whole name.
> 
> A better clerk checks the guest list by room number. That gives exactly one person and the room where she is staying.
> 
> **The letters tani are a plain text search and the whole name is a word search. The room list is the symbol search and the room is the definition.**

---

## 2. A Real Story: Every Match Got Edited

Ziro in Arunachal Pradesh is a valley of rice fields and pine hills. Its music festival fills every homestay for a week each year.

### 2.1 The Setup

A homestay booking platform in Ziro sent guests text messages through a function called send_sms. Owner Tage Rinyo wanted it moved to a new message provider before the festival. Developer Michi Yasung asked a coding agent to update send_sms. The agent found the code by searching for the letters.

### 2.2 What Went Wrong

The search returned nine lines. They included send_sms_alert and a counter named resend_sms_count and a log message string. The agent edited every one of them.

It renamed parts of the alert function and broke it. During festival week the check in alerts stopped. About 200 guests missed their check in messages and many arrived to locked gates.

![A search for send_sms matched send_sms_alert and a counter too. The agent edited every match and check in alerts stopped working](../images/aad-code-search-and-navigation/loose-search.png)

*A loose search turned one change into six.*

### 2.3 Searching With Care

Michi gave the agent better search tools.

> 💡 **Step by Step**
> 
> - The agent searched for whole words and not just letters.
> - It limited searches to source folders and skipped tests and logs at first.
> - It confirmed definitions and calls with a symbol search before editing.
> - Hits inside strings were listed but never edited without a reason.
> - It opened the definition and read it before changing anything.

---

## 3. Three Kinds of Search

Each kind trades speed for precision.

| Kind | Finds | In the Example |
|---|---|---|
| Plain text | Every line with the letters | 9 hits including send_sms_alert |
| Whole word | The name as a complete word | 5 hits including a log string |
| Symbol | Real definitions and calls | 1 definition and 2 calls |

Plain text search is fast and good for a first look. Symbol search is exact and right for deciding what to edit. A whole word search sits in between.

---

## 4. Narrowing the Results

Good search starts broad and narrows step by step.

![Start broad with a word search. Limit it to source folders. Confirm with a symbol search and then open the exact lines](../images/aad-code-search-and-navigation/narrow.png)

*Broad to find and narrow to act.*

- **Use word boundaries:** Match the whole name and not parts of longer names.
- **Limit the folders:** Search source first and tests separately.
- **Confirm with symbols:** Check which hits are the true definition and its calls.
- **Treat strings with care:** A name inside a log message is not a call.
- **Read before editing:** Open each line in its file and look at the code around it.

> **Golden Rule**
> 
> Confirm every hit with a symbol search before editing. A name inside another name or a string is not the code you meant.

---

## 5. Navigating Code

Once the right name is found the agent moves through the code around it.

- **Go to definition:** Open the function itself before changing it.
- **Find all calls:** List every place that uses it.
- **Follow imports:** See which modules bring it in.
- **Read nearby tests:** Find tests that call the function.
- **Show line numbers:** Report hits as file and line so edits are exact.

Real coding agents rarely write these searches by hand. Plain and whole word search usually run through ripgrep. Its `-w` flag matches whole words and `--glob` or `--type` limits the files. Go to definition and find all references usually come from a language server. That is the same engine an editor such as VS Code uses. When no language server is running a parser such as tree-sitter or Python's own ast module gives a lighter symbol search. The example below uses ast so it runs with nothing installed.

---

## 6. Search Code in Python

This example writes four small modules for a homestay app. It searches for send_sms in three ways and lists the hits from each. Then it jumps to the definition.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import ast
import pathlib
import re
import tempfile

FILES = {
    "sms.py": ("def send_sms(phone, text):\n    return f'sent to {phone}'\n\n\n"
               "def send_sms_alert(phone):\n    return send_sms(phone, 'Check in today')\n"),
    "booking.py": ("from sms import send_sms\n\n\n"
                   "def confirm(phone):\n    log = 'send_sms failed twice last week'\n"
                   "    return send_sms(phone, 'Booking confirmed')\n"),
    "stats.py": "resend_sms_count = 0\n\n\ndef bump():\n    return resend_sms_count + 1\n",
    "alerts.py": "import sms\n\n\ndef morning(phone):\n    return sms.send_sms_alert(phone)\n",
}


def text_search(root, word):
    return [f"{p.name}:{n}" for p in sorted(root.glob("*.py"))
            for n, line in enumerate(p.read_text().splitlines(), 1) if word in line]


def word_search(root, word):
    pattern = re.compile(rf"\b{re.escape(word)}\b")
    return [f"{p.name}:{n}" for p in sorted(root.glob("*.py"))
            for n, line in enumerate(p.read_text().splitlines(), 1) if pattern.search(line)]


def symbol_search(root, name):
    found = {"definition": [], "calls": []}
    for p in sorted(root.glob("*.py")):
        for node in ast.walk(ast.parse(p.read_text())):
            if isinstance(node, ast.FunctionDef) and node.name == name:
                found["definition"].append(f"{p.name}:{node.lineno}")
            if isinstance(node, ast.Call):
                called = getattr(node.func, "id", None) or getattr(node.func, "attr", None)
                if called == name:
                    found["calls"].append(f"{p.name}:{node.lineno}")
    return found


def main(root):
    for name, text in FILES.items():
        (root / name).write_text(text)
    target = "send_sms"
    plain = text_search(root, target)
    words = word_search(root, target)
    symbols = symbol_search(root, target)
    print(f"plain text   {len(plain)} hits  {plain}")
    print(f"whole word   {len(words)} hits  {words}")
    print(f"symbols      definition {symbols['definition']}  calls {symbols['calls']}")
    noise = sorted(set(plain) - set(symbols["definition"]) - set(symbols["calls"]))
    print(f"plain text hits that are neither the definition nor a call: {noise}")
    file, line = symbols["definition"][0].split(":")
    print(f"go to definition -> {file} line {line}: {(root / file).read_text().splitlines()[int(line) - 1]}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as code_search.py and run `python code_search.py`.

```text
plain text   9 hits  ['alerts.py:5', 'booking.py:1', 'booking.py:5', 'booking.py:6', 'sms.py:1', 'sms.py:5', 'sms.py:6', 'stats.py:1', 'stats.py:5']
whole word   5 hits  ['booking.py:1', 'booking.py:5', 'booking.py:6', 'sms.py:1', 'sms.py:6']
symbols      definition ['sms.py:1']  calls ['booking.py:6', 'sms.py:6']
plain text hits that are neither the definition nor a call: ['alerts.py:5', 'booking.py:1', 'booking.py:5', 'sms.py:5', 'stats.py:1', 'stats.py:5']
go to definition -> sms.py line 1: def send_sms(phone, text):
```

### 6.3 How the Code Works

1. **FILES.** Modules with the function and a longer named alert function and a counter and a log string.
2. **text_search.** Lists every line that contains the letters.
3. **word_search.** Uses a regular expression with word boundaries.
4. **symbol_search.** Parses each file and finds the definition and the calls.
5. **The last line.** Opens the definition at its file and line.

Look at the counts. Plain text found 9 lines and the word search found 5. Only 3 were the real definition and calls. The six other plain text hits were the lines the agent in the story should have left alone. One of them still deserves a second look. The import on booking.py line 1 is a real reference to send_sms. It needs no change here because only the body of the function changes. A rename would have to update it too. A fuller symbol search records imports as well as calls.

### 6.4 Try These Changes Yourself

1. Add an import of send_sms under another name and see which search finds it.
2. Search only files that do not start with test.
3. Print three lines of code around each symbol hit.

---

## 7. Common Mistakes

These mistakes turn a search into a wrong edit.

### 7.1 Mistakes Teams Make

- Editing every plain text match.
- Forgetting word boundaries.
- Treating names inside strings as calls.
- Searching the whole disk including packages.
- Reporting hits without file and line.
- Editing a hit without reading the code around it.

> **Golden Rule**
> 
> Report search hits as file and line. An exact place makes an exact edit possible.

---

## 8. Interview Questions

These questions check whether you can search code well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does plain text search miss? | It rarely misses a name that is spelled out. Its problem is too many hits. It does miss calls made through an alias such as import send_sms as notify. |
| What does a word boundary do? | Matches the name only as a whole word. |
| What does symbol search find? | Real definitions and calls from the syntax tree. |
| When is plain text search useful? | For a quick first look. |
| Why read the code around a hit? | To confirm it is the code you mean to change. |
| Why include line numbers? | So edits land on the exact place. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plain text search is broad and noisy.
- Word boundaries remove longer names.
- Symbol search finds the true definition and its callers.
- Narrow before you edit.
- Read each hit in its file first.

### 9.2 What Comes Next

Finding the right code is half of the work. The next lesson **Task Planning for Code Changes** covers deciding what to change before changing it.

