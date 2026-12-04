# Codebase Understanding

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-codebase-understanding

Exploration shows where files are. **Codebase understanding** shows how the code connects. That means knowing what each module defines and what it imports. It means knowing the callers of each function and how data moves through a feature. Before changing a function an agent must know every place that calls it. A syntax tree shows real definitions and calls. A plain text search only finds matching words.

![Parse each file to find definitions and imports. Find the calls between functions and work out the impact of a change. Then edit every caller](../images/aad-codebase-understanding/overview.png)

*Map first. Change second.*

This lesson covers building a code map and using it to judge the impact of a change. It also covers learning intent from tests. A Python example then maps a small trek booking app and lists every caller of a fee function.

---

## 1. Understanding a Codebase

These words describe how pieces of code relate.

- **Definition:** Where a function or class is written.
- **Import:** A line that brings another module's code into a file.
- **Caller:** A function that calls another function.
- **Call graph:** The map of which functions call which.
- **Impact analysis:** Working out what a change will affect before making it.
- **Syntax tree:** The structure Python builds when it parses code. The ast module exposes it.

> 💡 **Think of It Like This**
> 
> Think of the water line in a hill village near Pithoragarh. Before changing the pipe size at the tank the lineman checks which houses draw from that pipe. A map of the line shows every tap.
> 
> A house joined through a side branch is the one most likely to be missed.
> 
> **The pipe map is the call graph and every tap is a caller. The side branch is a call written as fees dot permit_fee that a quick look misses.**

---

## 2. A Real Story: The Caller Nobody Looked For

Pithoragarh in Uttarakhand is the starting point for treks to Munsiyari and beyond. Trek companies there book permits and homestays online.

### 2.1 The Setup

A trek company in Pithoragarh wanted permit fees to depend on group size. Owner Kailash Dhami wanted it live before the season. Developer Pooja Mehra asked a coding agent to add a people argument to the permit fee function.

### 2.2 What Went Wrong

The agent changed the function and updated the one caller in the file it had open. A second caller in the group booking module still used the old form. That module reached it through the fees module name.

Group bookings failed with an error for two days at the start of the season. Forty groups could not book online and many called rivals instead.

![permit_fee got a new argument. The agent updated the one caller it saw. group_booking still called the old way so 40 groups could not book online](../images/aad-codebase-understanding/missed-caller.png)

*The broken caller sat in a file the agent never checked.*

### 2.3 Mapping Before Changing

Pooja added a mapping step before any signature change.

> 💡 **Step by Step**
> 
> - The agent parsed every file and listed definitions and imports.
> - It found every caller of a function from the syntax tree.
> - It read the tests to learn the function's expected behaviour.
> - All callers were updated in one change and the tests were run.
> - The map was saved in the agent's notes for later tasks.

---

## 3. Building a Code Map

Four questions build most of the map.

| Question | How to Answer | In the Example |
|---|---|---|
| What is defined where | Parse each file | permit_fee in fees.py at line 1 |
| What imports what | Read the import statements | Three modules import fees |
| Who calls a function | Find call nodes in the syntax tree | book_trek and group_booking |
| How a feature flows | Follow calls from where it starts | book_trek adds permit and homestay fees |

A call can use a plain name such as permit_fee or a module name such as fees.permit_fee. The map must catch both.

---

## 4. Impact Before Change

The map turns a risky change into a checklist.

![fees.permit_fee is called by booking.book_trek and groups.group_booking which must both change. report.py only imports fees and does not call it](../images/aad-codebase-understanding/impact.png)

*Two callers to update and one module that is safe.*

- **List callers:** Every function that calls the one you will change.
- **List importers:** Modules that may break if a name moves.
- **Check tests:** Tests that cover each caller.
- **Change together:** Update the function and its callers in one change.
- **Consider a default:** Giving the new argument a default value such as `people=1` keeps old callers working while you update them. Then remove the default if every caller should pass it.

> **Golden Rule**
> 
> Find every caller before you change a function's signature. The caller you did not look for is the one that breaks.

### 4.1 Limits of a Simple Map

The map in the example matches calls by name. That is good enough for a small project but it has blind spots in Python.

- **Aliases:** `from fees import permit_fee as pf` makes the call `pf(3)`. A name match misses it unless you track the alias.
- **Same name elsewhere:** `other.permit_fee()` on an unrelated object looks the same as `fees.permit_fee()`. A name match counts it by mistake.
- **Functions as values:** A function stored in a dict or passed to another function is called later under a different name.
- **Dynamic lookups:** `getattr(fees, name)()` cannot be resolved by reading the code at all.

Real coding agents close most of these gaps with a **language server**. It is the same engine that powers go to definition and find all references in an editor. Pyright and Jedi do this for Python. Some agents call one directly as a tool. Others combine a quick text search with a careful read of each hit. Whatever the method the tests remain the final check because no static map is perfect in a dynamic language.

---

## 5. Learning From Tests and Flows

The map shows structure. Tests and flows show intent.

- **Tests describe behaviour:** They say what a function should return for given inputs.
- **Follow one feature:** Trace a booking from its starting function through each call.
- **Note side effects:** Writes to files or databases or outside services.
- **Keep the map:** Save it in notes and rebuild only when files change.

---

## 6. Map a Codebase in Python

This example writes four small modules for a trek booking app. It parses each one with the ast module and lists definitions and imports and calls. Then it works out who must change if the permit fee function gains an argument.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import ast
import pathlib
import tempfile

FILES = {
    "fees.py": ("def permit_fee(days):\n    return 300 * days\n\n\n"
                "def homestay_fee(nights):\n    return 1200 * nights\n"),
    "booking.py": ("from fees import permit_fee, homestay_fee\n\n\n"
                   "def book_trek(days):\n    return permit_fee(days) + homestay_fee(days - 1)\n"),
    "groups.py": ("import fees\n\n\n"
                  "def group_booking(days, people):\n    return [fees.permit_fee(days) for _ in range(people)]\n"),
    "report.py": ("import fees\n\n\n"
                  "def nightly_report(nights):\n    return f'Homestay income {fees.homestay_fee(nights)}'\n"),
}


def called_name(node):
    if isinstance(node.func, ast.Name):
        return node.func.id
    if isinstance(node.func, ast.Attribute):
        return node.func.attr
    return None


def map_code(root):
    defs, imports, calls = {}, {}, []
    for path in sorted(root.glob("*.py")):
        tree = ast.parse(path.read_text())
        module = path.stem
        imports[module] = sorted({a.name for n in ast.walk(tree) if isinstance(n, ast.Import) for a in n.names} |
                                 {n.module for n in ast.walk(tree) if isinstance(n, ast.ImportFrom)})
        for func in [n for n in tree.body if isinstance(n, ast.FunctionDef)]:
            defs[func.name] = (module, [a.arg for a in func.args.args], func.lineno)
            for node in ast.walk(func):
                if isinstance(node, ast.Call) and called_name(node):
                    calls.append((f"{module}.{func.name}", called_name(node), node.lineno))
    return defs, imports, calls


def main(root):
    for name, text in FILES.items():
        (root / name).write_text(text)
    defs, imports, calls = map_code(root)
    print("definitions")
    for name, (module, args, line) in defs.items():
        print(f"  {module}.py:{line}  {name}({', '.join(args)})")
    print("imports")
    for module, used in imports.items():
        print(f"  {module} uses {used or 'nothing'}")
    target = "permit_fee"
    callers = [(caller, line) for caller, called, line in calls if called == target]
    print(f"who calls {target}")
    for caller, line in callers:
        print(f"  {caller} at line {line}")
    home = defs[target][0]
    touched = {caller.split(".")[0] for caller, _ in callers}
    safe = [m for m, used in imports.items() if home in used and m not in touched]
    print(f"impact: changing {target}({', '.join(defs[target][1])}) to {target}(days, people) means "
          f"{len(callers)} callers must change while {safe} only import {home}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as code_map.py and run `python code_map.py`.

```text
definitions
  booking.py:4  book_trek(days)
  fees.py:1  permit_fee(days)
  fees.py:5  homestay_fee(nights)
  groups.py:4  group_booking(days, people)
  report.py:4  nightly_report(nights)
imports
  booking uses ['fees']
  fees uses nothing
  groups uses ['fees']
  report uses ['fees']
who calls permit_fee
  booking.book_trek at line 5
  groups.group_booking at line 5
impact: changing permit_fee(days) to permit_fee(days, people) means 2 callers must change while ['report'] only import fees
```

### 6.3 How the Code Works

1. **FILES.** Four modules where fees are used in different ways.
2. **called_name.** Reads the name of a call whether it is plain or through a module.
3. **map_code.** Parses each file and collects definitions and imports and calls.
4. **callers.** Filters the calls down to the function being changed.
5. **safe.** Modules that import fees but never call the function.

Look at the callers list. It found book_trek with a plain call and group_booking with a call through the module name. The report module imports fees but is safe because it never calls permit_fee.

### 6.4 Try These Changes Yourself

1. Import permit_fee under a different name and see whether the map still finds it.
2. Add a test file and list which tests call each function.
3. Print the full call graph as caller to called pairs.

---

## 7. Common Mistakes

These mistakes break code the agent never looked at.

### 7.1 Mistakes Teams Make

- Changing a signature without finding its callers.
- Relying on text search that misses renamed imports.
- Ignoring calls made through a module name.
- Reading code without reading its tests.
- Rebuilding the map at every step instead of saving it.
- Assuming one file holds the whole feature.

> **Golden Rule**
> 
> Use the syntax tree for definitions and calls and a language server when you need exact references. Text search finds words while the tree finds real code.

---

## 8. Interview Questions

These questions check whether you can understand a codebase.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a call graph? | A map of which functions call which. |
| What is impact analysis? | Working out what a change will affect before making it. |
| Why use a syntax tree instead of text search? | It sees real definitions and calls and ignores matching words in comments or strings. |
| What must happen before changing a signature? | Find and update every caller. |
| What do tests tell an agent? | The behaviour the code is expected to have. |
| Which call form is easy to miss? | A call made through a module name. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Map definitions and imports and calls.
- Use the syntax tree for exact answers.
- List every caller before a signature change.
- Read tests to learn intent.
- Save the map and refresh it when files change.

### 9.2 What Comes Next

A map helps most when the agent can find things quickly. The next lesson **Code Search and Navigation** covers searching code well.

