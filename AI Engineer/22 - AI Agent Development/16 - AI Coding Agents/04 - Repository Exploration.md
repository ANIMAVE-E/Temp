# Repository Exploration

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-repository-exploration

Before a coding agent changes anything it must learn the layout of a repository it has never seen. Most files on disk are not the project's own code. There are git internals and installed packages and virtual environments. There is build output and vendored copies of other libraries. **Repository exploration** means skimming with care. The agent respects ignore rules and reads the README and manifest files first. It finds the entry points and the tests. It marks outside code as off limits and writes a short summary to guide the next steps.

![List files with ignore rules. Read the README and manifests. Locate where the program starts and where tests live. Mark vendored code and write a short summary for later steps](../images/aad-repository-exploration/overview.png)

*Skim the map before walking the roads.*

This lesson covers what to skip and what to read first. It also covers finding the start file and writing a summary. A Python example then explores a repository of 409 files and finds the 8 that matter.

---

## 1. Understanding Exploration

These words describe what an agent finds in a repository.

- **Ignore rules:** The .gitignore file listing files and folders that git should not track such as installed packages and build output.
- **Manifest:** A file listing dependencies and commands such as requirements.txt or package.json.
- **Entry point:** The file that starts the program.
- **Vendored code:** A copy of someone else's library kept inside the repository.
- **Generated files:** Output from a build that is made again on every build.
- **Repository summary:** A few lines describing languages and entry points and tests and rules.

> 💡 **Think of It Like This**
> 
> Think of a new cook at a sweet shop in Almora. On the first day he reads the recipe board and the list of stock. The main kitchen and the tasting table are shown to him next.
> 
> He leaves the shelf of packed sweets from other brands alone and ignores the waste bin. He does not open every box in the godown.
> 
> **The recipe board is the README and the stock list is the manifest. The main kitchen is the entry point and the tasting table is the tests. Other brands' sweets are vendored code.**

---

## 2. A Real Story: The Fix That Vanished

Almora in Uttarakhand is known for Bal Mithai and copper ware. Its sweet shops now ship orders across the country.

### 2.1 The Setup

A sweet shop in Almora ran an order site and wanted the online payment fee changed. Owner Mohan Chandra Pant wanted it done before Diwali. Developer Tanuja Bora handed the task to a coding agent.

### 2.2 What Went Wrong

The agent listed and opened every file it could find. That included thousands of files of installed packages. It used up much of its budget before reaching the shop's own code.

Its search for pay first hit a vendored copy of the payment library and it edited that copy. The tests passed. Then the next dependency update replaced the vendor folder. So the fee went back to the old value and Diwali orders were charged wrong for two days.

![The agent read every file including packages. It found pay in the vendored SDK and edited the vendor copy. The next install wiped the fix](../images/aad-repository-exploration/vendor-edit.png)

*The change landed in code the project does not own.*

### 2.3 Exploring With Care

Tanuja changed how the agent explored a new repository.

> 💡 **Step by Step**
> 
> - The agent skipped .git and every folder named in .gitignore.
> - It read the README and the manifest files first.
> - It found the entry point and the test folder.
> - Vendored and generated folders were marked as do not edit.
> - A short summary of the repository went into the agent's notes.

---

## 3. What to Skip and What to Read

Sort the repository before reading any code.

![In a repository skip .git and packages and build output. Read the README and manifests first. Explore the source and tests. Treat vendored code as read only](../images/aad-repository-exploration/sort.png)

*Four piles. Only one is for editing.*

| Item | Example | Treat As |
|---|---|---|
| Git internals | .git | Skip |
| Installed packages | node_modules and venv | Skip |
| Build output | build and dist | Skip |
| Vendored libraries | vendor/payments_sdk | Read only and never edit |
| README and manifests | README.md and requirements.txt | Read first |
| Source and tests | src and tests | Explore and change |

### 3.1 Listing Files the Way Real Agents Do

The example below reads only simple folder names from .gitignore. Real ignore rules are richer. They allow patterns such as `*.log` and negation with `!` and nested .gitignore files in sub folders. Writing your own matcher for all of this is easy to get wrong.

So real coding agents lean on tools that already understand these rules.

- **git ls-files:** Lists only the files git tracks. Ignored files never appear.
- **ripgrep:** The `rg --files` command lists files and skips anything matched by .gitignore by default.
- **A depth limit:** List the top two levels first. Open a deeper folder only when the task points there.

A repository with fifty thousand tracked files still needs care. Listing every name would fill the context on its own. Counting files per folder and showing only the top levels gives the model a map it can actually read.

---

## 4. Finding Your Way

A few clues reveal how a project fits together.

- **Entry points:** Files with a main block or an app object start the program. Manifests often name them too. Look at the scripts section of package.json or pyproject.toml and at a Dockerfile or Procfile.
- **Tests:** Folders full of files that start with test show where checks live.
- **Commands:** The README and manifests and build scripts show how to run and build.
- **Notes:** A project notes file may already list rules for agents.
- **Sizes:** Counting files per folder shows where the real code sits.

> **Golden Rule**
> 
> Never edit vendored or generated code. The next install or build will overwrite your change without a word.

---

## 5. A Summary to Carry Forward

Exploration ends with a few lines that the agent keeps in every later step.

- **Languages:** What the project is written in.
- **Entry and tests:** Where the program starts and where tests live.
- **Commands:** How to run and test and build.
- **Off limits:** Vendored and generated folders.
- **Refresh:** Rebuild the summary when the layout changes.

---

## 6. Explore a Repository in Python

This example builds a repository with real source and tests plus hundreds of files of packages and build output and a vendored library. The explorer applies the ignore rules and reads the key files. It finds the entry point and tests and writes a summary.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import collections
import json
import pathlib
import tempfile

KEY_FILES = ("README.md", "requirements.txt", "package.json", "pyproject.toml", "AGENTS.md")
THIRD_PARTY = ("vendor",)


def make_repo(root):
    files = {
        "README.md": "# Bal Mithai Orders\nOnline orders for the Almora shop.\nRun with python src/server.py\n",
        "requirements.txt": "flask==3.1.0\n",
        "package.json": '{"name": "orders-ui", "scripts": {"build": "vite build"}}\n',
        ".gitignore": "node_modules/\nvenv/\nbuild/\n",
        "src/server.py": "from orders import place_order\n\nif __name__ == '__main__':\n    print('serving')\n",
        "src/orders.py": "def place_order(item, kg):\n    return {'item': item, 'kg': kg}\n",
        "tests/test_orders.py": "from src.orders import place_order\n",
        "vendor/payments_sdk/client.py": "def pay(amount):\n    return 'ok'\n",
        ".git/HEAD": "ref: refs/heads/main\n",
    }
    for n in range(300):
        files[f"node_modules/pkg{n}/index.js"] = "module.exports = {}\n"
    for n in range(80):
        files[f"venv/lib/site/mod{n}.py"] = "x = 1\n"
    for n in range(20):
        files[f"build/assets/chunk{n}.js"] = "var a=1\n"
    for name, text in files.items():
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)


def ignored(root):
    rules = (root / ".gitignore").read_text().split() if (root / ".gitignore").exists() else []
    return {".git"} | {rule.strip("/") for rule in rules}


def explore(root):
    skip = ignored(root)
    every = [p for p in root.rglob("*") if p.is_file()]
    kept = [p for p in every if p.relative_to(root).parts[0] not in skip]
    by_type = collections.Counter(p.suffix or p.name for p in kept)
    entry = [str(p.relative_to(root)) for p in kept if p.suffix == ".py" and "__main__" in p.read_text()]
    tests = sorted({str(p.relative_to(root).parent) for p in kept if p.name.startswith("test_")})
    vendored = sorted({p.relative_to(root).parts[0] + "/" + p.relative_to(root).parts[1] for p in kept
                       if p.relative_to(root).parts[0] in THIRD_PARTY})
    return every, kept, skip, by_type, entry, tests, vendored


def main(root):
    make_repo(root)
    every, kept, skip, by_type, entry, tests, vendored = explore(root)
    print(f"files on disk {len(every)}  files worth reading {len(kept)}  skipped folders {sorted(skip)}")
    print(f"file types    {dict(sorted(by_type.items(), key=lambda kv: (-kv[1], kv[0])))}")
    print(f"key files     {[k for k in KEY_FILES if (root / k).exists()]}")
    print(f"readme says   {(root / 'README.md').read_text().splitlines()[1]}")
    print(f"entry point   {entry}")
    print(f"tests live in {tests}")
    print(f"vendored code {vendored}  so do not edit it")
    print("summary for the model:")
    build = json.loads((root / "package.json").read_text())["scripts"]["build"]
    print(f"  Python app with entry {entry[0]} and tests in {tests[0]}. Front end builds with {build!r}.")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as explore_repo.py and run `python explore_repo.py`.

```text
files on disk 409  files worth reading 8  skipped folders ['.git', 'build', 'node_modules', 'venv']
file types    {'.py': 4, '.gitignore': 1, '.json': 1, '.md': 1, '.txt': 1}
key files     ['README.md', 'requirements.txt', 'package.json']
readme says   Online orders for the Almora shop.
entry point   ['src/server.py']
tests live in ['tests']
vendored code ['vendor/payments_sdk']  so do not edit it
summary for the model:
  Python app with entry src/server.py and tests in tests. Front end builds with 'vite build'.
```

### 6.3 How the Code Works

1. **make_repo.** Builds source and tests and 400 files of packages and environment and build output.
2. **ignored.** Reads .gitignore and always adds .git.
3. **explore.** Keeps files outside skipped folders and counts types and finds entry points and tests and vendored code.
4. **KEY_FILES.** The files worth reading first.
5. **The summary.** Two lines the agent can carry into every later step.

Look at the first line. Of 409 files only 8 were worth reading. The vendored payment library was found and marked so the agent would not edit it. The summary named the entry point and tests and the build command.

### 6.4 Try These Changes Yourself

1. Remove node_modules from .gitignore and see the count jump.
2. Add a pyproject.toml and include it in the summary.
3. Count lines of code per folder and print the largest.

---

## 7. Common Mistakes

These mistakes waste the agent's budget or put changes in the wrong place.

### 7.1 Mistakes Teams Make

- Reading installed packages and environments.
- Ignoring the .gitignore file.
- Editing vendored code.
- Skipping the README.
- Guessing the test command.
- Opening every file before having a question.

> **Golden Rule**
> 
> Read the README and manifests before any source file. They tell you how the project runs in a few lines.

---

## 8. Interview Questions

These questions check whether you can explore a repository well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Which folders should an agent skip? | .git and packages and environments and build output. |
| What should it read first? | The README and the manifest files. |
| How do you find an entry point? | Look for a main block or an app object. |
| Why not edit vendored code? | The next install overwrites it. |
| What goes in a repository summary? | Languages and the start file and tests and commands and off limits folders. |
| Why respect .gitignore? | It lists folders that hold outside or generated files. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Most files on disk belong to tools and packages.
- Respect ignore rules and skip packages and builds.
- Read the README and manifests first.
- Locate the start file and the tests and mark vendored code.
- Keep a short summary for later steps.

### 9.2 What Comes Next

Knowing the layout is the start. The next lesson **Codebase Understanding** covers how the pieces of code connect.

