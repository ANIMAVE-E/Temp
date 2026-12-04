# Installing FastAPI

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/installing-fastapi

The last two topics covered ASGI and Uvicorn the pieces underneath FastAPI. This topic covers the practical first step of installing FastAPI itself so you can start writing code on your own machine.

Getting the installation right sets a good foundation for the rest of this course. That means a separate virtual environment for each project the right install command and a record of your dependencies.

![A fresh Python project running pip install with FastAPI and Uvicorn added ready to build](../images/installing-fastapi/1786049539666-40417124.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer installed FastAPI directly into their system wide Python installation without a virtual environment and later ran into a confusing conflict when a different project on the same machine needed a different incompatible version of the same library. Switching to a dedicated virtual environment for each project fixed this permanently each project now had its own isolated independent set of installed packages.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Installing packages system wide without isolation means different projects on the same machine can conflict with each other over which version of a library is actually installed.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Installing FastAPI inside a dedicated virtual environment keeps your project dependencies isolated avoiding conflicts with other projects on the same machine.

---

## 2. Core Concepts

### 2.1 Virtual environments

A virtual environment is an isolated Python setup for one project. It is just a folder (commonly named `.venv` or `venv`) holding its own Python interpreter link and its own `site-packages`. When it is activated `python` and `pip` point into that folder so packages you install stay separate from your system Python and from other projects.

### 2.2 Installing FastAPI itself

The recommended command is `pip install "fastapi[standard]"` run inside your activated virtual environment. The quotes matter because shells like zsh treat square brackets as special characters. Plain `pip install fastapi` installs only the core framework with Starlette and Pydantic and no server.

### 2.3 Installing Uvicorn alongside it

The `[standard]` extra brings in the pieces most projects need. It installs Uvicorn with its speed extras from the previous topic and the `fastapi` command line tool. It also adds httpx for the test client plus python-multipart for forms and file uploads jinja2 for templates and email-validator. If you install plain `fastapi` instead you must add a server yourself with `pip install "uvicorn[standard]"`.

### 2.4 Verifying the installation

Once installed you can verify everything worked. Import FastAPI and print its version. Also run `which python` (or `where python` on Windows) and check that the path points inside your project's virtual environment folder. If it points to the system Python your environment is not active.

### 2.5 Managing dependencies with a requirements file

Real projects record their dependencies so anyone else or any deployment can install the same set. The classic way is a `requirements.txt` file. `pip freeze` writes every installed package with an exact version like `fastapi==0.115.0` including the dependencies you never installed by hand. Newer tools like uv and Poetry keep a short list of what you asked for in `pyproject.toml` and the exact versions in a separate lock file.

| Command | What It Does |
|---|---|
| python -m venv .venv | Creates a new virtual environment in a .venv folder |
| source .venv/bin/activate | Activates it on macOS and Linux (.venv\Scripts\activate on Windows) |
| pip install "fastapi[standard]" | Installs FastAPI with Uvicorn the fastapi CLI and common extras |
| pip freeze > requirements.txt | Saves every installed package with its exact version |
| pip install -r requirements.txt | Recreates the same set of packages on another machine |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow setting up a new FastAPI project**
> 
> - Create a new project folder for your application.
> - Create a virtual environment inside it with `python -m venv .venv`.
> - Activate that virtual environment.
> - Install FastAPI with `pip install "fastapi[standard]"` inside the activated environment.
> - Verify the installation by importing FastAPI and printing its version.
> - Save your dependencies to `requirements.txt`.

![A virtual environment being created isolated with packages installed there instead of system wide](../images/installing-fastapi/1786049225554-204857223.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Installing `fastapi[standard]` brings in the framework itself plus Uvicorn and a few other useful packages in one command. Installing plain `fastapi` gives you only the framework and you add Uvicorn separately.

![Installing FastAPI itself and separately installing Uvicorn with useful extras included](../images/installing-fastapi/1786049542706-966482763.png)

A quick way to confirm everything installed correctly is importing FastAPI in a Python shell. If it imports cleanly with no error the installation worked.

![Importing FastAPI with no error confirming it was installed correctly](../images/installing-fastapi/1786049230770-654308976.png)

---

## 5. Examples

### 5.1 A simple example

Installing FastAPI inside a fresh virtual environment for a brand new side project. On macOS and many Linux systems the command may be `python3` instead of `python`.

```bash
mkdir chai-api && cd chai-api
python3 -m venv .venv
source .venv/bin/activate
pip install "fastapi[standard]"
python -c "import fastapi; print(fastapi.__version__)"
```

### 5.2 A slightly bigger example

A team project where a new member clones the repository and installs exactly what everyone else has with one command. The virtual environment folder itself is never committed. Only `requirements.txt` is.

```bash
git clone https://github.com/your-team/chai-api.git
cd chai-api
python -m venv .venv
source .venv/bin/activate        # Windows PowerShell: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company deployment pipeline installs dependencies directly from a requirements file ensuring the exact same package versions run in production as were tested locally by developers avoiding a whole class of this worked on my machine problems.

---

## 6. Code Implementation

The actual complete set of commands to set up a new FastAPI project from scratch.

```bash
# Create a new project folder and move into it.
mkdir my-fastapi-project
cd my-fastapi-project

# Create and activate a virtual environment.
python -m venv .venv
source .venv/bin/activate   # on Windows: .venv\Scripts\activate

# Install FastAPI with Uvicorn and the fastapi CLI.
pip install "fastapi[standard]"

# Or the minimal route: the framework and a server only.
# pip install fastapi "uvicorn[standard]"

# Save the installed packages to a requirements file.
pip freeze > requirements.txt
```

```bash
# Quickly verify FastAPI installed correctly.
python -c "import fastapi; print(fastapi.__version__)"

# Check that python points inside the virtual environment.
which python   # Windows: where python
```

---

## 7. Libraries & Ecosystem

- pip is Python's standard package installer used to install FastAPI and every other library.
- venv is Python's built in tool for creating isolated virtual environments.
- uv is a very fast installer and project manager written in Rust. In a project created with `uv init` the command `uv add "fastapi[standard]"` creates the environment updates `pyproject.toml` and writes a lock file in one step.
- Poetry and pipenv are older dependency managers that also keep a lock file and some teams still prefer them.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A virtual environment keeps project dependencies isolated and conflict free.
- Installation itself is simple. One pip command installs FastAPI and its server.
- A requirements file makes it easy for anyone to reproduce the exact same environment.

### 8.2 Limitations

- Forgetting to activate the virtual environment before installing can lead to confusing mismatched installs.
- `pip freeze` pins exact versions but it mixes the packages you chose with all their sub dependencies and records no file hashes. A hand written `requirements.txt` with loose versions like `fastapi>=0.110` can install different versions on different days.
- More advanced dependency tools like Poetry have their own learning curve compared to plain pip.

### 8.3 Alternatives to consider

For a team wanting proper lock files uv is now a popular choice because it is fast and handles environments and locking together. `uv init` then `uv add "fastapi[standard]"` and `uv run fastapi dev main.py` replace the venv pip and activate steps. Poetry is a more established alternative with similar ideas.

---

## 9. Best Practices

- Always use a dedicated virtual environment for every project never install directly into your system Python.
- Keep a requirements file updated so your project dependencies are always reproducible.
- Pin specific versions in your requirements file for anything going to production to avoid unexpected changes.

---

## 10. Real Company Usage

Professional Python teams use an isolated environment per project and track dependencies in a requirements file or a lock file.

CI pipelines and Docker builds install dependencies from that tracked file. A typical Dockerfile copies `requirements.txt` first and runs `pip install -r requirements.txt` so the install layer is cached until the file changes.

Onboarding guides usually list these exact steps. Create the environment install from the tracked file then run the app.

---

## 11. Hands-on Project

Here is the exact complete sequence to set up a real project from nothing.

```bash
mkdir my-fastapi-project && cd my-fastapi-project
python -m venv .venv
source .venv/bin/activate

pip install "fastapi[standard]"
pip freeze > requirements.txt
echo ".venv/" > .gitignore
```

```python
# main.py
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"status": "installed correctly"}
```

Start the server with `fastapi dev main.py` (or `uvicorn main:app --reload`) and open `http://127.0.0.1:8000`. You should see `{"status":"installed correctly"}`. That one response confirms the whole chain worked the virtual environment the install and the server. Then open `requirements.txt` and count how many packages it lists. One install command pulled in dozens of dependencies which is exactly why you record them.

## 12. Production Tips & Debugging

- If FastAPI will not import check that your virtual environment is activated and that your editor uses the same interpreter. In VS Code pick it with the Python Select Interpreter command.
- If a package version behaves unexpectedly check whether your requirements file has pinned that exact version.
- Keep your virtual environment folder out of version control and rely on the requirements file to recreate it instead.
- If you see `zsh: no matches found: fastapi[standard]` you forgot the quotes around the package name.

> **Common mistake**
> 
> Installing FastAPI directly into the system wide Python installation instead of a dedicated virtual environment and later running into a confusing version conflict once a second different project needs a different version of the same library.

---

## 13. Summary

Installing FastAPI is simple. It is one pip command run inside a dedicated virtual environment to keep your project dependencies isolated.

- A virtual environment avoids real conflicts between different projects on the same machine.
- A requirements file lets you and anyone else reproduce the exact same environment reliably.
- The next topic covers project structure how to organize a growing FastAPI application sensibly.

