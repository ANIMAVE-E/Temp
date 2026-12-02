# Installing Python

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-installing-python

The previous topic explained what Python is and why it is worth learning. Before writing a single line of code, you need Python actually installed on your own computer, along with a way to check that the installation genuinely worked.

This topic walks through installing Python on Windows, macOS, and Linux, and confirming the installation from your terminal, the text-based tool every developer uses to run commands.

![A Python installer adding python and pip to your system, ready to run from a terminal](images/python-installing-python/1786096243525-604694911.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A new student downloaded Python from an unofficial website and installed it, only to find that typing python in their terminal did nothing at all. It turned out the installer had not been added to their system PATH, a setting that tells the computer where to find the python command. Reinstalling from the official python.org site, and checking the box to add Python to PATH, fixed it in under a minute.

### 1.2 The business problem

> **The business problem**
>
> Without Python properly installed and reachable from a terminal, none of the code you write anywhere in this course can actually run on your own machine.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Installing Python correctly, with it reachable from your terminal, is the one-time setup step that makes every single topic after this one possible to actually try yourself.

---

## 2. Core Concepts

### 2.1 The official source, python.org

The safest and most reliable place to download Python is the official website, python.org, which always hosts the latest stable release for every major operating system.

### 2.2 Adding Python to PATH

PATH is a system setting listing where your computer looks for commands you type. Adding Python to PATH during installation, exactly this topic's real-life example, is what lets you type python from any folder in your terminal.

### 2.3 pip comes bundled with Python

Modern Python installers automatically include pip, the package manager you will use throughout this course to install extra libraries, with no separate download needed.

### 2.4 Checking your installation

After installing, typing python --version in your terminal should print the exact version number, confirming the installation genuinely worked before you move on.

| Operating System | Recommended Install Method |
|---|---|
| Windows | Official installer from python.org, with Add to PATH checked |
| macOS | Official installer from python.org, or Homebrew |
| Linux | Usually preinstalled, or your distribution's package manager |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, installing and verifying Python**
>
> Go to python.org and download the latest stable installer for your operating system.Run the installer, making sure to check any Add to PATH option.Open a terminal, Command Prompt on Windows, Terminal on macOS or Linux.Type python --version and confirm a version number is printed.

![Opening a terminal, typing python --version, seeing the version shown](images/python-installing-python/1786096245493-757226323.png)

---

## 4. Architecture & System Design

### 4.1 What actually gets installed

Installing Python places the interpreter program itself, the standard library of built-in modules, and pip onto your system, along with the PATH entry that lets your terminal find all of it.

---

## 5. Examples

### 5.1 A simple example

Running python --version on Windows to confirm the installed version.

### 5.2 A slightly bigger example

Running pip --version to confirm the package manager installed alongside Python.

### 5.3 A real-world production example

> **Real-world production example**
>
> Professional development teams often standardize on one exact Python version across every developer's machine, listed in a project's documentation, so that everyone's installation behaves identically and avoids the "it works on my machine" problem entirely.

---

## 6. Code Implementation

These are terminal commands, not Python code, but they are the very first commands you will run in this entire course.

```bash
python --version
pip --version
```

On some systems, especially macOS and Linux, you may need python3 instead of python.

```bash
python3 --version
pip3 --version
```

---

## 7. Libraries & Ecosystem

- python.org, the official source for downloading Python on any operating system.
- Homebrew, a popular package manager for macOS that can also install Python.
- pyenv, a tool many developers use later to manage multiple Python versions on one machine.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The official installer is free, well-tested, and available for every major operating system.
- pip comes bundled automatically, meaning no separate installation step for the package manager.
- Installation typically takes just a few minutes on any modern computer.

### 8.2 Limitations

- Some operating systems ship with an older Python version preinstalled, which can cause confusion about which python command actually runs.
- Forgetting to check Add to PATH on Windows is a genuinely common first-time mistake, exactly this topic's real-life example.

### 8.3 Alternatives to consider

Tools like Anaconda bundle Python with many data science libraries preinstalled, useful for that specific use case, but heavier than a plain Python install for someone just starting to learn the language itself.

---

## 9. Best Practices

- Always download Python from the official python.org site, never a third-party mirror.
- On Windows, always check Add Python to PATH during installation.
- Verify the installation immediately with python --version before writing any code.

---

## 10. Real Company Usage

Companies with large engineering teams commonly document one specific supported Python version, ensuring every new hire's machine is set up identically from day one.

Many teams use containerization tools, covered later in other courses, specifically to avoid Python installation differences between developers' machines entirely.

Open-source projects on GitHub typically list their required Python version clearly in a README file, exactly the version-checking habit this topic establishes.

---

## 11. Hands-on Project

Once Python is installed, let us confirm everything works by opening the interactive interpreter and running one line of code directly.

```python
# In your terminal, type:
python

# Then, inside the Python prompt that appears, type:
print("Python is installed and working!")

# Exit the interactive prompt with:
exit()
```

Running these steps confirms not just that Python is installed, but that you can interact with it directly from your terminal, exactly the setup every following topic in this course will build on.

---

## 12. Production Tips & Debugging

- If python is not recognized as a command, reinstall and make sure to check the Add to PATH option this time.
- On macOS and Linux, try python3 if plain python does not work, since many systems reserve python for an older, preinstalled version.
- Restart your terminal after installing, since PATH changes sometimes only take effect in a fresh terminal window.

> **Common mistake**
>
> Installing Python but never restarting the terminal afterward, then wrongly assuming the installation failed when the command still is not recognized, when simply opening a new terminal window would have picked up the updated PATH.

---

## 13. Summary

Installing Python correctly, with it reachable from your terminal, is the one-time setup step that makes every single topic after this one possible to actually try yourself.

- Always install from the official python.org site, checking Add to PATH on Windows.
- pip comes bundled automatically, ready for installing extra libraries later in this course.
- The next topic covers the Python interpreter and REPL in more depth, the interactive tool you just used to run your first line of code.
