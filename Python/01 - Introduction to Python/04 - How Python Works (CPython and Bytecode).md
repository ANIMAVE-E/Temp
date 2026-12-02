# How Python Works (CPython and Bytecode)

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-how-python-works-cpython-and-bytecode

Earlier in this module you learned that Python is interpreted, and that the REPL runs your code line by line. This topic looks a little deeper, at what actually happens between typing python filename.py and seeing your program run.

You do not need to memorize every internal detail here, but understanding this gives you a much clearer mental model of why Python behaves the way it does, especially once you reach topics like performance and concurrency much later in this course.

![Your .py source compiled to bytecode, run by the CPython virtual machine](images/python-how-python-works-cpython-and-bytecode/1786096350697-465655941.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer noticed a __pycache__ folder full of .pyc files appearing inside their project after running their scripts a few times, and wondered what these files were and whether they were safe to delete. Understanding that these are simply cached bytecode, an intermediate step Python creates to avoid recompiling unchanged files every single run, explained exactly why they existed and confirmed they were safe to delete, since Python would just regenerate them.

### 1.2 The business problem

> **The business problem**
>
> Without understanding that Python has an internal compilation step, developers can be confused by files like .pyc appearing in their projects, or by questions about why Python behaves differently from a fully compiled language.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Knowing that Python source code is compiled to bytecode and then run by CPython's virtual machine explains what those .pyc files are, and gives a clearer picture of how Python actually executes your code.

---

## 2. Core Concepts

### 2.1 CPython, the standard implementation

CPython is the default, most widely used implementation of Python, written in the C programming language. When people say "the Python interpreter," they usually mean CPython specifically.

### 2.2 Bytecode, an in-between step

Before your code actually runs, CPython first translates it into bytecode, a lower-level, platform-independent set of instructions that is faster for the computer to process than your original readable source code.

### 2.3 The Python Virtual Machine

Once your code is bytecode, it is executed by the Python Virtual Machine, a part of CPython that reads and runs bytecode instructions one at a time.

### 2.4 .pyc files cache the bytecode

Python saves compiled bytecode in .pyc files inside a __pycache__ folder, exactly this topic's real-life example, so it does not need to recompile a file that has not changed since the last run.

| Stage | What Happens |
|---|---|
| Your source code | Plain, human-readable .py file |
| Bytecode | A compiled, faster-to-run intermediate form |
| Python Virtual Machine | Actually executes the bytecode |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, from source code to running program**
>
> You write and save your code in a .py file.When you run it, CPython compiles it into bytecode automatically.Python may cache that bytecode in a .pyc file for next time.The Python Virtual Machine executes the bytecode, producing your program's actual behavior.

![A source.py file compiled to .pyc bytecode, then executed by the interpreter](images/python-how-python-works-cpython-and-bytecode/1786096352660-905945385.png)

---

## 4. Architecture & System Design

### 4.1 Why this matters for performance

Understanding this pipeline helps explain why Python, while genuinely convenient to write, runs slower than a fully compiled language like C, since there is an extra layer, the virtual machine, interpreting bytecode instructions at runtime.

---

## 5. Examples

### 5.1 A simple example

Running a script once and noticing a __pycache__ folder appear afterward.

### 5.2 A slightly bigger example

Using Python's built-in dis module to actually view the bytecode a small function compiles to.

### 5.3 A real-world production example

> **Real-world production example**
>
> Teams building performance-sensitive Python applications sometimes inspect bytecode using tools like dis specifically to understand why one way of writing a function runs faster than another, even though both produce the exact same result.

---

## 6. Code Implementation

You can actually see bytecode yourself using Python's built-in dis module.

```python
import dis

def add_numbers(a, b):
    return a + b

dis.dis(add_numbers)
```

Running this prints a readable listing of the exact bytecode instructions Python generated for this simple function, showing operations like LOAD_FAST and BINARY_ADD.

---

## 7. Libraries & Ecosystem

- CPython, the reference implementation this entire course, and most of the Python world, actually runs on.
- dis, Python's built-in module for inspecting the bytecode any function compiles down to.
- PyPy, an alternative Python implementation that compiles code more aggressively for genuinely faster execution in some cases.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Bytecode caching, exactly this topic's .pyc file explanation, speeds up repeated runs of an unchanged file.
- The bytecode itself is platform-independent, part of why the same .py file runs identically on different operating systems.
- Understanding this pipeline demystifies otherwise confusing files and folders Python creates automatically.

### 8.2 Limitations

- The extra interpretation step at runtime is a genuine reason Python is slower than a fully compiled language for raw computation.
- Beginners rarely need to think about bytecode day to day, this is background knowledge more than a daily tool.

### 8.3 Alternatives to consider

For genuinely performance-critical code, some teams write that specific piece in C or Rust and call it from Python, sidestepping the interpreter overhead entirely for just that part.

---

## 9. Best Practices

- Never manually edit or worry about .pyc files, Python manages them automatically.
- Add __pycache__ to your project's ignore list, exactly like you would for any other automatically generated file.
- Treat this topic as background understanding rather than something to actively manage day to day.

---

## 10. Real Company Usage

Companies with large Python codebases sometimes profile and inspect bytecode when optimizing a genuinely performance-critical section of their application.

Teams building Python packages for distribution understand this pipeline well enough to know that .pyc caching is purely an internal optimization, not something end users need to think about.

Engineers debugging subtle performance differences between two ways of writing the same logic occasionally reach for the dis module to compare their actual bytecode.

---

## 11. Hands-on Project

Let us write and run a small script, then look at the cache folder Python creates for it, and inspect its bytecode directly.

```python
# math_helper.py
def square(n):
    return n * n

if __name__ == "__main__":
    print(square(5))
```

Run this file with python math_helper.py, then check the folder, you should see a __pycache__ directory appear containing a .pyc file. You can also run python -m dis math_helper.py from your terminal to see the actual bytecode instructions Python generated for this small script.

---

## 12. Production Tips & Debugging

- Always add __pycache__/ to your .gitignore file, so cached bytecode never gets committed to version control.
- If a code change does not seem to take effect, deleting the __pycache__ folder and rerunning can rule out a stale cache, though this is rarely actually the cause.
- Use the dis module only when you genuinely need to understand a performance difference, not as a routine debugging step.

> **Common mistake**
>
> Accidentally committing __pycache__ folders and .pyc files to a shared Git repository, cluttering it with automatically generated files that should never have been tracked in the first place.

---

## 13. Summary

Knowing that Python source code is compiled to bytecode and then run by CPython's virtual machine explains what those .pyc files are, and gives a clearer picture of how Python actually executes your code.

- CPython is the standard Python implementation, compiling your code to bytecode before running it.
- .pyc files cache that bytecode, speeding up repeated runs of an unchanged file.
- The next topic finally has you write and run your very first real Python program from a saved file.
