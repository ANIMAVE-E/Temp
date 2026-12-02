# What is Python?

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

Python is a general-purpose programming language known for how close its code reads to plain English. It was created by Guido van Rossum and first released in 1991, and today it runs some of the biggest websites, most machine learning research, and countless everyday automation scripts.

This entire course builds up Python from the very first line of code to genuinely advanced topics like decorators and concurrency. This first topic answers the most basic question, what Python actually is and why so many people, from complete beginners to senior engineers, choose it.

![Python, a general purpose readable programming language, used for web, data, AI, and scripting](images/python-what-is-python/1786096194457-400361053.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A college student wanted to automatically rename two hundred photo files on their laptop instead of doing it by hand. In a language like C or Java, this would need a fair amount of setup code just to open a folder and loop through files. In Python, the same task took under ten lines of code and ran in a few seconds, because Python was designed to make ordinary tasks like this genuinely simple to write.

### 1.2 The business problem

> **The business problem**
>
> Many real tasks, from data analysis to website backends to small automation scripts, do not need the low-level control that languages like C give you. They need something that a person can write quickly, read later, and trust to work correctly.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Python exists to let a person turn an idea into working code with the least possible friction, using plain, readable syntax instead of complicated setup or strict low-level rules.

---

## 2. Core Concepts

### 2.1 Python is high-level

A high-level language hides the messy details of how a computer actually works, memory addresses, CPU registers, and so on. You write what you want to happen, and Python handles the rest.

### 2.2 Python is interpreted

Unlike a compiled language, Python code is read and run directly by a program called the interpreter, without a separate step that turns your whole program into a standalone executable file first.

### 2.3 Python is dynamically typed

You do not have to declare the type of a variable, exactly what type each variable holds, before using it. Python figures out the type automatically based on the value you assign, and a variable can even hold a different type later.

### 2.4 Python is general-purpose

Python is not built for just one job. The same language that writes a ten-line automation script also powers massive websites and trains machine learning models used by big companies.

| Trait | What It Means for You |
|---|---|
| High-level | You focus on the logic, not memory management |
| Interpreted | You run code directly, no separate compile step |
| Dynamically typed | You skip declaring types, Python infers them |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, running a Python program**
>
> You write your code in a plain text file with a .py extension.You run that file using the Python interpreter, typing python filename.py.The interpreter reads your code, line by line, and executes it immediately.You see the result right away, with no separate build or link step.

![A .py file read line by line by the interpreter, run immediately with no separate compile step](images/python-what-is-python/1786096196549-105077980.png)

---

## 4. Architecture & System Design

### 4.1 Where Python fits in a real project

Python commonly plays the role of the backend logic in a web application, the data-processing engine in an analytics pipeline, or the glue script tying other tools together. Its readability makes it a genuinely common first choice across many completely different kinds of projects.

---

## 5. Examples

### 5.1 A simple example

A one-line program that prints a greeting to the screen.

### 5.2 A slightly bigger example

A short script that adds two numbers a user types in and shows the result.

### 5.3 A real-world production example

> **Real-world production example**
>
> Instagram, one of the world's largest social media platforms, runs its backend on Python, specifically the Django framework. Despite handling hundreds of millions of users, the engineering team has repeatedly said Python's readability made it far easier for a large team to work on the same codebase together.

---

## 6. Code Implementation

Here is the smallest possible Python program, printing a message to the screen.

```python
print("Hello, Python!")
```

And here is a slightly bigger example that takes two numbers and adds them together.

```python
first_number = 5
second_number = 7
total = first_number + second_number
print("The total is:", total)
```

---

## 7. Libraries & Ecosystem

- CPython, the default and most widely used implementation of the Python interpreter itself.
- pip, Python's own package manager, used to install extra libraries you did not write yourself.
- PyPI, the Python Package Index, an online catalog holding hundreds of thousands of ready-to-use Python packages.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reads almost like plain English, making it genuinely easier to learn than many other languages.
- Has a massive ecosystem of ready-made libraries for nearly any task you can think of.
- Runs on Windows, macOS, and Linux without needing separate versions of your code.

### 8.2 Limitations

- Runs slower than compiled languages like C or Rust for raw number crunching.
- Its dynamic typing can let a type-related mistake slip through until the program actually runs.

### 8.3 Alternatives to consider

For tasks needing maximum raw speed, like a video game engine, a language like C++ or Rust is usually a better fit. For a simple browser-only script, JavaScript remains the standard choice. Python's strength is in how quickly you can go from an idea to working code across a huge range of tasks.

---

## 9. Best Practices

- Install Python using the official installer or a trusted package manager, never from an unknown source.
- Follow PEP 8, Python's own official style guide, covered later in this module, right from your very first program.
- Keep your first programs small and simple, building confidence before tackling bigger projects.

---

## 10. Real Company Usage

Google uses Python extensively across its internal tools and parts of its production infrastructure, and was actually one of Python's earliest major corporate adopters.

Netflix relies on Python for a large part of its data analysis and backend automation, helping decide what content to recommend to which viewer.

Spotify uses Python both for backend services and for the data science work behind features like its personalized playlists.

---

## 11. Hands-on Project

Let us write a small, complete program that greets a person by name and tells them how many letters are in their name, using only what this topic has covered.

```python
name = "Priya"
greeting = "Hello, " + name + "!"
name_length = len(name)

print(greeting)
print("Your name has", name_length, "letters.")
```

Save this code in a file called greet.py and run it with python greet.py. You will see a greeting printed along with the number of letters in the name, all from a program small enough to read in a few seconds, exactly the kind of quick, readable result Python is known for.

---

## 12. Production Tips & Debugging

- Always check which Python version you are running, since Python 2 is no longer supported and this entire course uses Python 3.
- If a program does not run, read the error message from the bottom up, the last line usually tells you exactly what went wrong.
- Use an online tool or your terminal to quickly test a small snippet before adding it to a bigger program.

> **Common mistake**
>
> Beginners sometimes confuse Python 2 and Python 3, copying old code from the internet that uses print as a statement without parentheses, like print "hello", which does not work in modern Python and will raise a SyntaxError.

---

## 13. Summary

Python exists to let a person turn an idea into working code with the least possible friction, using plain, readable syntax instead of complicated setup or strict low-level rules.

- It is high-level, interpreted, and dynamically typed, all traits that favor readability and speed of writing code.
- It is genuinely general-purpose, used in web development, data science, automation, and more, often by the same company.
- The next topic covers actually installing Python on your own machine, the first real step toward writing and running your own programs.
