# Virtual Environments

*Python › Modules and Packages*

Source: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-virtual-environments

The previous topic ended on a genuine warning, one project needing requests version 2, another genuinely needing version 3, both installed globally, silently breaking one of them. A Bengaluru apartment building genuinely gives each flat its own separate kitchen, rather than one shared kitchen every resident fights over, exactly avoiding that same conflict. A virtual environment is genuinely that separate kitchen for a Python project, its own isolated set of installed packages, kept apart from every other project on the same machine.

This topic covers creating and using a virtual environment, the genuine, standard real fix for the previous topic's version conflict problem, and the real, professional default for starting any serious Python project.

![venv folder, an isolated set of installed packages, each project keeps its own genuine copy](images/python-virtual-environments/1786105131261-867659487.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Bengaluru apartment building genuinely gives each flat its own separate kitchen, rather than one shared kitchen where one resident's masala stock genuinely runs out because another resident used it all. A virtual environment genuinely works the same way, one project's env folder keeps its own requests version 2, a separate project's own env folder keeps requests version 3, neither one genuinely interferes with the other at all.

### 1.2 The business problem

> **The business problem**
>
> Installing every package globally, exactly the previous topic's closing warning, genuinely means two different projects on the exact same machine cannot each have their own real, independent package versions.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A virtual environment genuinely gives each project its own isolated, separate kitchen, exactly the Bengaluru apartment building, letting pip install requests mean something genuinely different in each project without any real conflict.

---

## 2. Core Concepts

### 2.1 python -m venv env, genuinely creating one

python -m venv env genuinely creates a new folder named env, containing its own isolated, private copy of Python and pip, entirely separate from the rest of the machine.

### 2.2 Activating, genuinely switching into it

Running the activate script inside env genuinely switches the current terminal session so python and pip both point at that isolated environment instead of the machine-wide one.

### 2.3 pip install while activated, genuinely local

pip install requests, run while a virtual environment is genuinely active, installs requests only inside that project's own env folder, exactly the apartment building's separate kitchens.

### 2.4 Deactivating, genuinely leaving it

Typing deactivate genuinely exits the virtual environment, returning the terminal session to the machine-wide Python and pip.

| Command | What It Genuinely Does |
|---|---|
| python -m venv env | Creates a new isolated environment named env |
| source env/bin/activate | Activates it on macOS or Linux |
| env\Scripts\activate | Activates it on Windows |
| deactivate | Exits back to the machine-wide Python |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, starting a genuinely isolated project**
>
> Run python -m venv env inside the project folder.Activate it, source env/bin/activate on macOS or Linux.Run pip install requests, it installs genuinely only inside env.Save pip freeze > requirements.txt, from the previous topic, so teammates can recreate this exact real setup.

![python -m venv env, activate switches pip and python to it, pip install here stays local to this project](images/python-virtual-environments/1786105133452-128322688.png)

---

## 4. Architecture & System Design

### 4.1 Many projects, many genuinely separate kitchens

A developer's machine genuinely running several real projects side by side keeps a separate env folder for each one, exactly the apartment building's separate kitchens, each project reading requirements.txt to recreate its own real setup anywhere.

---

## 5. Examples

### 5.1 A simple example

Creating and activating one virtual environment, then confirming pip list shows it starting genuinely empty.

### 5.2 A slightly bigger example

Two separate project folders, each with its own env, each installing a genuinely different version of the same package with no conflict at all.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Bengaluru startup genuinely keeps a separate virtual environment for each of its microservices, one service depending on an older library version, another genuinely needing the newest, exactly the apartment building's separate kitchens, deployed to production servers with zero real conflict between them.

---

## 6. Code Implementation

Here are the real terminal commands from this topic's apartment-building example, setting up one isolated project end to end.

```bash
# Terminal commands, not Python code
python -m venv env
source env/bin/activate

pip install requests
pip freeze > requirements.txt

python weather_app.py

deactivate
```

```python
# weather_app.py, runs only correctly once requests is installed inside env
import requests

response = requests.get("https://wttr.in/Bengaluru?format=%C+%t")
print(response.text.strip())
```

---

## 7. Libraries & Ecosystem

- venv, genuinely part of Python's own standard library since Python 3.3, no separate installation needed at all.
- The previous topic's pip and PyPI, virtual environments genuinely control exactly where pip install actually places a package.
- Module 23's concurrency and Module 25's advanced Python both commonly assume a genuinely activated virtual environment already exists.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely eliminates the version conflict problem from the previous topic's closing warning.
- Keeps a machine's own, global Python genuinely untouched and clean, no matter how many projects exist.
- requirements.txt plus a fresh env genuinely lets any teammate recreate the exact same real setup anywhere.

### 8.2 Limitations

- Adds one genuinely extra real step, activation, before running or installing anything for a project.
- Forgetting to activate before pip install genuinely installs a package globally by mistake instead.

### 8.3 Alternatives to consider

For a genuinely tiny, throwaway script needing no external packages at all, exactly most exercises through Module 16, a virtual environment is real but unnecessary overhead.

---

## 9. Best Practices

- Create a genuinely fresh virtual environment for every real project needing external packages.
- Always activate it before running pip install, avoiding the previous section's common mistake.
- Commit requirements.txt to a real project's repository, never the env folder itself, which is genuinely machine-specific.

---

## 10. Real Company Usage

Nearly every genuinely real Python team, exactly this topic's Bengaluru startup example, uses a separate virtual environment per project or service as an absolute standard, non-negotiable practice.

Production deployment pipelines commonly recreate a genuinely fresh virtual environment from requirements.txt on every single real deploy, guaranteeing an identical, reproducible setup every time.

---

## 11. Hands-on Project

Let us walk through setting up a genuinely isolated environment for a small joke-fetching project, reusing the previous topic's hands-on project.

```bash
# Terminal commands, not Python code
mkdir joke_project
cd joke_project

python -m venv env
source env/bin/activate

pip install requests
pip freeze > requirements.txt
```

```python
# joke_app.py
import requests

url = "https://official-joke-api.appspot.com/random_joke"
response = requests.get(url)

if response.status_code == 200:
    joke = response.json()
    print(f"Setup: {joke['setup']}")
    print(f"Punchline: {joke['punchline']}")
else:
    print(f"Could not fetch a joke, status code {response.status_code}")
```

Run python joke_app.py inside the activated env and see it work correctly, then deactivate, and confirm python -c "import requests" genuinely fails outside it, proving this project's own real isolation, exactly this topic's core idea.

---

## 12. Production Tips & Debugging

- A ModuleNotFoundError despite a genuinely successful pip install almost always means the virtual environment was never actually activated first.
- Check which python or which pip genuinely confirms whether a virtual environment is currently active.
- Never commit the env folder itself to a real repository, requirements.txt alone is genuinely enough to recreate it anywhere.

> **Common mistake**
>
> Running pip install requests without genuinely activating env first, silently installing it globally instead, then wondering why the project still fails inside its own isolated environment.

---

## 13. Summary

A virtual environment genuinely gives each project its own isolated, separate kitchen, exactly the Bengaluru apartment building, letting pip install mean something genuinely different in every single project with zero real conflict.

- python -m venv env creates one, activation switches into it, deactivate exits back out.
- requirements.txt, from the previous topic, plus a fresh env genuinely recreates a project's exact setup anywhere.
- Module 17 is now complete, Module 18 moves on to file handling, genuinely reading and writing real files from disk.
