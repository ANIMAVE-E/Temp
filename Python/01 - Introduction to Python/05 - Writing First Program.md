# Writing First Program

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-writing-first-program

You have used the REPL to run one line at a time, and learned what happens internally when Python runs your code. Now it is time to write and save your very first real Python program in a proper file, exactly the way every program in the rest of this course will be written.

This topic is deliberately simple. The goal is to get comfortable with the basic loop of writing code in an editor, saving it, and running it from your terminal, a routine you will repeat constantly from here on.

![A saved .py file, reusable, run anytime with python filename.py](images/python-writing-first-program/1786096399113-612062071.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A beginner had been typing every example directly into the REPL, and grew frustrated retyping the same lines every time they closed their terminal. Saving that same code into a file called practice.py meant they could run python practice.py any time, as many times as they wanted, without retyping a single line.

### 1.2 The business problem

> **The business problem**
>
> Code typed only into the REPL disappears the moment you close it, which is genuinely fine for a quick test but useless for any program you actually want to keep and run again.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Saving code in a .py file lets you write, keep, share, and rerun a real program as many times as you want, which is how every genuine Python project, big or small, actually works.

---

## 2. Core Concepts

### 2.1 A text editor or IDE

You write Python code in a plain text editor or an IDE, a program built specifically for writing code, like VS Code, which adds helpful features like color-coded syntax.

### 2.2 The .py file extension

Saving a file with a .py extension tells your computer, and Python itself, that this file contains Python code meant to be run by the interpreter.

### 2.3 Running the file from a terminal

You run a saved file by typing python followed by its filename in your terminal, exactly like python hello.py, from the same folder the file is saved in.

### 2.4 The print function

print() is the most basic way to display output from your program, sending whatever you give it to the screen.

| Tool | Purpose |
|---|---|
| Text editor or IDE | Where you write and save your code |
| Terminal | Where you run your saved .py file |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing and running your first program**
>
> Open a text editor and create a new file.Write your Python code and save the file with a .py extension.Open your terminal and navigate to the folder containing the file.Run it by typing python filename.py.

![Writing code in an editor, saving as hello.py, running it from a terminal](images/python-writing-first-program/1786096401394-975839333.png)

---

## 4. Architecture & System Design

### 4.1 The write-save-run cycle

This write, save, run cycle is the foundation of nearly all programming work, and it is exactly the loop you will repeat for every single example throughout this entire course.

---

## 5. Examples

### 5.1 A simple example

A one-line program printing a single message.

### 5.2 A slightly bigger example

A program printing several lines and doing a small calculation.

### 5.3 A real-world production example

> **Real-world production example**
>
> Every real Python application, from a simple script to a massive production website, starts exactly this way, as one or more saved .py files that get run, whether directly by a developer or automatically by a server.

---

## 6. Code Implementation

Here is your first real, saved Python program.

```python
print("This is my first Python program!")
print("I am learning Python step by step.")
```

---

## 7. Libraries & Ecosystem

- VS Code, one of the most popular free code editors, with excellent built-in Python support.
- PyCharm, a dedicated Python IDE with many advanced features for larger projects.
- Your operating system's terminal, Command Prompt, Terminal, or a similar tool, used to actually run your files.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A saved file can be run again and again without retyping anything.
- Files can be shared with others, or saved to version control systems like Git.
- This is exactly how every real Python project is structured, not just for learning.

### 8.2 Limitations

- Slightly slower for a truly one-off test than just typing directly into the REPL.
- Requires remembering which folder you saved your file in to run it correctly.

### 8.3 Alternatives to consider

For a genuinely quick, throwaway check, the REPL from two topics ago remains faster, save files specifically for anything you want to keep or run more than once.

---

## 9. Best Practices

- Give your files clear, descriptive names, like calculate_total.py, not generic names like test.py.
- Save your files in a dedicated folder for this course, keeping your work organized as you progress.
- Run your file after every meaningful change, catching mistakes early rather than writing a large amount of untested code.

---

## 10. Real Company Usage

Every professional Python codebase is, at its core, a collection of saved .py files organized into a project structure, exactly the same basic idea you just practiced with one file.

Companies use version control systems like Git specifically to track changes to these saved files over time, something impossible with code typed only into a REPL.

New developers at any company go through this exact same write, save, run cycle daily, just with much larger and more complex files.

---

## 11. Hands-on Project

Let us write a slightly bigger first program, one that introduces a variable and does a small calculation, saved properly as a file.

```python
# my_first_program.py
name = "Rohan"
age = 22

print("Hello, my name is", name)
print("I am", age, "years old")
print("Next year I will be", age + 1, "years old")
```

Save this as my_first_program.py and run it with python my_first_program.py. You will see three lines of output, all generated from a file you can now run as many times as you like, and can extend with more lines any time you want.

---

## 12. Production Tips & Debugging

- If your terminal says the file cannot be found, make sure you are in the same folder as the file, or provide its full path.
- Save your file before running it, an unsaved change will not show up when you run the program.
- Keep file names lowercase with underscores, like my_first_program.py, matching Python's own naming convention.

> **Common mistake**
>
> Running python filename.py from a completely different folder than where the file was actually saved, causing a confusing "No such file or directory" error even though the file genuinely exists somewhere on the computer.

---

## 13. Summary

Saving code in a .py file lets you write, keep, share, and rerun a real program as many times as you want, which is how every genuine Python project, big or small, actually works.

- The write, save, run cycle is the foundation you will repeat throughout this entire course.
- print() is your first tool for seeing what your program actually does.
- The next topic covers indentation and PEP 8, Python's own official style rules that keep code like this readable.
