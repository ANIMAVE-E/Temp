# Python

*skill roadmap* · about 220 hours · Languages / Platforms, Absolute Beginners

> Step by step guide to becoming a Python developer in 2026

Source: https://roadmap.algorithmxlr8.io/python

Python is a readable, general purpose language used for web backends, automation, data science, machine learning and scripting. Its simple syntax makes it a great first language and a long term professional tool.
This roadmap covers the language, the standard library, packaging, testing and the main areas where Python is used at work. Learn the core first and then choose a direction.

## 1. Python Basics

### Overview

Get Python installed and learn the syntax rules that shape everything else, including indentation.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python.org Docs](https://docs.python.org/3/)
- *official*: [The Python Tutorial](https://docs.python.org/3/tutorial/)
- *article*: [Python](https://en.wikipedia.org/wiki/Python_(programming_language))

### Installing Python

Install a current version and check it from the terminal. Learn how the interpreter runs a script.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-installing-python

### Running code

Use the REPL, script files and notebooks. Learn the print function and reading input.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-python-interpreter-and-repl

### Syntax and indentation

Blocks are defined by indentation, not braces. Follow PEP 8 for style.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-indentation-and-pep-8

- *official*: [PEP 8](https://peps.python.org/pep-0008/)

### Variables and types

Integers, floats, strings, booleans and None. Python is dynamically typed.

Lesson: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-variables-and-assignment

### Type conversion

Convert between types with int, str, float and bool, and handle bad input.

Lesson: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-type-casting

### Operators

Arithmetic, comparison, logical, membership and identity operators.

Lesson: https://algorithmxlr8.io/languages/python/module-3-operators/python-arithmetic-operators

## 2. Control Flow

### Overview *(rec)*

Make programs decide and repeat. These are the core tools of every script.

Lesson: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-if-statement

- *official*: [Python Tutorial: Control Flow](https://docs.python.org/3/tutorial/controlflow.html)

### Conditionals

if, elif and else, plus truthy and falsy values.

Lesson: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-if-else-statement

### Loops

for and while loops, break, continue and the else clause on loops.

Lesson: https://algorithmxlr8.io/languages/python/module-6-loops/python-for-loop

### range and enumerate

Iterate with counters and indexes in a clean way.

Lesson: https://algorithmxlr8.io/languages/python/module-6-loops/python-enumerate-and-zip

### match statement

Structural pattern matching for readable branching on shapes of data.

Lesson: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-match-case-statement

### Comprehension basics

Build lists in one expressive line. Learn when it hurts readability.

Lesson: https://algorithmxlr8.io/languages/python/module-8-lists/python-list-comprehension

## 3. Data Structures

### Overview *(rec)*

Python ships with powerful built in containers. Knowing which to use is half the skill.

Lesson: https://algorithmxlr8.io/languages/python/module-9-tuples/python-tuple-vs-list

- *official*: [Python Tutorial: Data Structures](https://docs.python.org/3/tutorial/datastructures.html)

### Lists

Ordered, mutable sequences. Learn slicing, sorting and common methods.

Lesson: https://algorithmxlr8.io/languages/python/module-8-lists/python-creating-lists

### Tuples

Immutable sequences, ideal for fixed groups of values.

Lesson: https://algorithmxlr8.io/languages/python/module-9-tuples/python-creating-tuples

### Dictionaries

Key value mappings with fast lookup. Used everywhere in Python code.

Lesson: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-creating-dictionaries

### Sets

Unordered unique values with fast membership tests and set math.

Lesson: https://algorithmxlr8.io/languages/python/module-11-sets/python-creating-sets

### Strings in depth

Methods, f strings, formatting and unicode basics.

Lesson: https://algorithmxlr8.io/languages/python/module-12-strings-deep-dive/python-string-methods

- *official*: [Python: Text Sequence Types](https://docs.python.org/3/library/stdtypes.html)

### collections module

Counter, defaultdict, deque and namedtuple solve common problems neatly.

Lesson: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-defaultdict-and-counter

- *official*: [collections](https://docs.python.org/3/library/collections.html)

### More

#### checkpoint

Checkpoint: Script Writer. You can write scripts that read input, make decisions and process lists and dictionaries.

## 4. Functions

### Overview *(rec)*

Package logic into reusable pieces. Good functions are small and do one job.

Lesson: https://algorithmxlr8.io/languages/python/module-7-functions/python-defining-functions

- *official*: [Python Tutorial: Functions](https://docs.python.org/3/tutorial/controlflow.html#defining-functions)

### Defining functions

Parameters, return values, defaults and keyword arguments.

Lesson: https://algorithmxlr8.io/languages/python/module-7-functions/python-defining-functions

### args and kwargs

Accept flexible arguments and unpack them at call sites.

Lesson: https://algorithmxlr8.io/languages/python/module-7-functions/python-args-and-kwargs

### Scope and closures

Local, enclosing, global and builtin scope with the LEGB rule.

Lesson: https://algorithmxlr8.io/languages/python/module-7-functions/python-variable-scope-legb-rule

### Lambda

Tiny anonymous functions for short callbacks and sort keys.

Lesson: https://algorithmxlr8.io/languages/python/module-7-functions/python-lambda-functions

### Decorators

Wrap functions to add behavior such as logging, caching or auth.

Lesson: https://algorithmxlr8.io/languages/python/module-20-decorators/python-writing-a-decorator

- *article*: [Python Decorators](https://docs.python.org/3/glossary.html#term-decorator)

### Generators

Lazy sequences using yield. They save memory on large data.

Lesson: https://algorithmxlr8.io/languages/python/module-19-iterators-and-generators/python-generator-functions-and-yield

- *official*: [Generators](https://docs.python.org/3/howto/functional.html)

## 5. Modules and Packages

### Overview *(rec)*

Organize code across files and use code written by others.

Lesson: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-packages-and-init-py

- *official*: [Python Tutorial: Modules](https://docs.python.org/3/tutorial/modules.html)

### import system

Import modules and names, and understand how Python finds them.

Lesson: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-the-import-system

### Virtual environments

Isolate dependencies per project with venv.

Lesson: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-virtual-environments

- *official*: [venv](https://docs.python.org/3/library/venv.html)

### pip and PyPI

Install packages from the Python Package Index and pin versions.

Lesson: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-pip-and-pypi

- *official*: [pip](https://pip.pypa.io/)

### uv and Poetry

Modern tools for dependency management and project setup.

- *official*: [uv](https://docs.astral.sh/uv/)

### Project layout

Structure packages with pyproject.toml and a clear source folder.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-packaging-a-project-pyproject-toml

- *official*: [Python Packaging Guide](https://packaging.python.org/)

## 6. Object Oriented Python

### Overview *(rec)*

Model real concepts with classes. Python supports both OOP and functional styles.

Lesson: https://algorithmxlr8.io/languages/python/module-14-oop-classes-and-objects/python-classes-and-objects

- *official*: [Python Tutorial: Classes](https://docs.python.org/3/tutorial/classes.html)

### Classes and objects

Attributes, methods, init and the self parameter.

Lesson: https://algorithmxlr8.io/languages/python/module-14-oop-classes-and-objects/python-classes-and-objects

### Inheritance

Reuse behavior from parent classes, and know when composition is better.

Lesson: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-inheritance-basics

### Dunder methods

Customize behavior with str, repr, eq, len and friends.

Lesson: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-str-and-repr

### Dataclasses

Reduce boilerplate for classes that mostly hold data.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-dataclasses

- *official*: [dataclasses](https://docs.python.org/3/library/dataclasses.html)

### Properties

Control attribute access with the property decorator.

Lesson: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-property-decorators

### Abstract classes

Define interfaces with the abc module.

Lesson: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-abstract-base-classes

## 7. Errors and Files

### Overview *(rec)*

Real programs deal with bad input and files. Handle both safely.

Lesson: https://algorithmxlr8.io/languages/python/module-13-exception-handling/python-try-except-block

- *official*: [Python Tutorial: Errors and Exceptions](https://docs.python.org/3/tutorial/errors.html)

### Exceptions

try, except, else and finally, and raising your own errors.

Lesson: https://algorithmxlr8.io/languages/python/module-13-exception-handling/python-raising-exceptions

### Context managers

The with statement for files, locks and connections.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-context-managers-deep-dive-contextlib

### File handling

Read and write text and binary files with open.

Lesson: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-reading-files

### pathlib

Work with paths in an object oriented, cross platform way.

Lesson: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-pathlib-for-file-paths

- *official*: [pathlib](https://docs.python.org/3/library/pathlib.html)

### JSON and CSV

Parse and produce common data formats using the standard library.

Lesson: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-working-with-json-files

### Logging

Use the logging module instead of print for real applications.

Lesson: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-the-logging-module

- *official*: [logging](https://docs.python.org/3/library/logging.html)

## 8. Standard Library

### Overview *(rec)*

Python comes with batteries included. Learn what is already there before installing packages.

- *official*: [Library Reference](https://docs.python.org/3/library/)

### itertools and functools

Efficient iteration tools and higher order helpers like lru_cache.

Lesson: https://algorithmxlr8.io/languages/python/module-19-iterators-and-generators/python-the-itertools-module

### datetime

Dates, times, time zones and formatting.

### re

Regular expressions for searching and cleaning text.

Lesson: https://algorithmxlr8.io/languages/python/module-12-strings-deep-dive/python-introduction-to-regular-expressions

### argparse

Build command line tools with arguments and help text.

### subprocess

Run other programs and capture their output.

### os and sys

Environment variables, process info and interpreter details.

## 9. Typing and Quality

### Overview *(rec)*

Type hints and tooling make large codebases safer and easier to read.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-type-hints-and-the-typing-module

- *official*: [typing](https://docs.python.org/3/library/typing.html)

### Type hints

Annotate parameters and returns. They document intent and help editors.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-type-hints-and-the-typing-module

### mypy and pyright

Static type checkers that catch mismatches before runtime.

- *official*: [mypy](https://mypy-lang.org/)

### Ruff

A very fast linter and formatter.

- *official*: [Ruff](https://docs.astral.sh/ruff/)

### Black and Flake8 *(alt)*

Older but still common formatting and linting tools.

### Documentation

Write clear docstrings and a useful README.

Lesson: https://algorithmxlr8.io/languages/python/module-7-functions/python-docstrings

## 10. Testing

### Overview *(rec)*

Tests let you change code without fear. Start small and test the behavior that matters.

Lesson: https://algorithmxlr8.io/languages/python/module-24-testing/python-test-organization-and-fixtures

### pytest

The most popular test framework. Learn fixtures, parametrize and assertions.

Lesson: https://algorithmxlr8.io/languages/python/module-24-testing/python-pytest-basics

- *official*: [pytest](https://docs.pytest.org/)

### unittest *(alt)*

The standard library framework, still common in older projects.

Lesson: https://algorithmxlr8.io/languages/python/module-24-testing/python-unittest-basics

- *official*: [unittest](https://docs.python.org/3/library/unittest.html)

### Mocking

Replace slow or external dependencies in tests.

Lesson: https://algorithmxlr8.io/languages/python/module-24-testing/python-mocking-with-unittest-mock

### Coverage

Measure which code your tests actually run.

### Debugging

Use pdb and your editor debugger to step through code.

Lesson: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-debugging-with-pdb

- *official*: [pdb](https://docs.python.org/3/library/pdb.html)

### More

#### checkpoint

Checkpoint: Reliable Python. You can structure a project, manage dependencies, type check and test it.

## 11. Concurrency

### Overview *(rec)*

Do more at once. Pick the model that matches your workload.

Lesson: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-choosing-threading-vs-multiprocessing-vs-asyncio

- *official*: [Concurrent Execution](https://docs.python.org/3/library/concurrency.html)

### threading

Threads help with I/O bound work. Learn the effect of the GIL.

Lesson: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-the-threading-module

### multiprocessing

Use several processes for CPU heavy work.

Lesson: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-the-multiprocessing-module

### asyncio

Single threaded cooperative concurrency with async and await.

Lesson: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-asyncio-event-loop

- *official*: [asyncio](https://docs.python.org/3/library/asyncio.html)

### concurrent.futures

A simple pool interface for threads and processes.

Lesson: https://algorithmxlr8.io/concurrency/python-concurrentfutures-module

### Free threaded Python *(opt)*

Recent versions offer builds without the GIL. Follow how library support evolves.

Lesson: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-the-global-interpreter-lock-gil

## 12. Web Development

### Overview *(rec)*

Python is a strong choice for backends. Learn one framework well.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/introduction/what-is-fastapi

### Django

A batteries included framework with ORM, admin and auth.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/introduction/fastapi-vs-django

- *official*: [Django](https://www.djangoproject.com/)

### Flask

A small, flexible micro framework.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/introduction/fastapi-vs-flask

- *official*: [Flask](https://flask.palletsprojects.com/)

### FastAPI

Modern, typed API framework with automatic docs.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/introduction/what-is-fastapi

- *official*: [FastAPI](https://fastapi.tiangolo.com/)

### Requests and httpx

Call other APIs from your code.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-popular-libraries-overview-numpy-pandas-requests

- *official*: [httpx](https://www.python-httpx.org/)

### SQLAlchemy

The standard Python SQL toolkit and ORM.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/database/sqlalchemy

- *official*: [SQLAlchemy](https://www.sqlalchemy.org/)

### Pydantic

Validate data using type hints.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/pydantic/basemodel

- *official*: [Pydantic](https://docs.pydantic.dev/)

## 13. Data and Automation

### Overview *(rec)*

Python dominates data work and scripting. Choose what fits your goals.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-popular-libraries-overview-numpy-pandas-requests

### NumPy

Fast arrays and numerical computing.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-1-numpy-fundamentals/introduction-to-numpy

- *official*: [NumPy](https://numpy.org/)

### pandas

Tables of data, cleaning and analysis.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/introduction-to-pandas

- *official*: [pandas](https://pandas.pydata.org/)

### Matplotlib

Plot and chart your results.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-3-matplotlib/line-plot

- *official*: [Matplotlib](https://matplotlib.org/)

### Scikit-learn

Classical machine learning in a consistent API.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-7-numpy-pandas-for-ml/preparing-data-for-scikit-learn

- *official*: [scikit-learn](https://scikit-learn.org/)

### PyTorch *(opt)*

Deep learning framework for research and production.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-1-pytorch-fundamentals/introduction-to-pytorch

- *official*: [PyTorch](https://pytorch.org/)

### Web scraping

Fetch and parse pages with requests and Beautiful Soup, and respect site rules.

### Task automation *(opt)*

Script files, spreadsheets, emails and reports to save time.

## 14. Shipping Python

### Overview *(rec)*

Run your code outside your laptop.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-packaging-a-project-pyproject-toml

### Docker

Package your app and its dependencies into an image.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/deployment/docker-3

- *official*: [Docker](https://docs.docker.com/)

### Git and CI

Version control and automated checks on every push.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *official*: [Git](https://git-scm.com/doc)

### Deployment

Gunicorn or Uvicorn behind a reverse proxy, or a managed platform.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/deployment/gunicorn

### Configuration

Environment variables and secrets, kept out of source control.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/configuration/environment-variables-2

### Publishing a package *(opt)*

Share a library on PyPI.

Lesson: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-packaging-a-project-pyproject-toml

### More

#### checkpoint

Checkpoint: Job Ready Python. You can build, test, containerize and deploy a Python application.

## FAQ

**Is Python a good first programming language?**

Yes. The syntax is clean and close to plain English, so you spend more time learning to think like a programmer and less time fighting punctuation. Skills you build transfer well to other languages.

**How long until I can get a Python job?**

With 10 to 15 hours a week, many learners reach junior level in 6 to 10 months, depending on the direction. Backend, automation and data roles each need extra skills beyond the language itself.

**Which Python version should I use?**

Use a current Python 3 release, ideally one of the latest two or three stable versions. Python 2 reached end of life years ago and should not be used.

**Should I learn Django, Flask or FastAPI?**

Pick based on your goal. Django is full featured and great for complete sites. Flask is small and flexible. FastAPI is popular for typed APIs. Learning one makes the others easy.

## Related roadmaps

- [backend](backend.md)
- [ai-data-scientist](ai-data-scientist.md)
- [datastructures-and-algorithms](datastructures-and-algorithms.md)

