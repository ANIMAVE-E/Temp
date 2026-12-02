# Packaging a Project (pyproject.toml)

*Python › Advanced Python*

Source: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-packaging-a-project-pyproject-toml

The previous topic's pip install requests genuinely brought someone else's published, real code into a project, this final topic in this entire course covers the exact real reverse, turning your own code into something installable the exact same way. A Coimbatore textile mill genuinely does not just weave cloth for itself, it packages finished bolts properly, labeled, boxed, ready to ship, so any real customer anywhere can genuinely receive and use them correctly. pyproject.toml genuinely does this for a Python project, describing it clearly enough that pip can genuinely install it anywhere.

This final topic of the entire course covers packaging a Python project with pyproject.toml, the genuine, standard modern way to make your own code installable exactly like Module 17's requests or the previous topic's pandas.

![pyproject.toml, genuinely turns your own code into an installable package, the exact same real system behind requests and pandas](images/python-packaging-a-project-pyproject-toml/1786108016480-480250395.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill genuinely does not simply weave cloth and leave it in a pile, it properly packages every finished bolt, labeled with fabric type, length, and care instructions, boxed and ready to ship, so any real customer anywhere can genuinely receive and correctly use it. pyproject.toml genuinely does the exact same thing for a Python project, describing its name, version, and real dependencies clearly enough that pip install your_package genuinely works correctly for anyone, anywhere, exactly like Module 17's requests.

### 1.2 The business problem

> **The business problem**
>
> Every single project built across this entire course genuinely lived as loose, real files in one folder, genuinely fine for learning, but not yet something another developer could genuinely pip install and reuse cleanly.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> pyproject.toml genuinely turns a folder of real Python files into an installable package, exactly the textile mill's properly labeled, boxed bolt of cloth, ready for any real developer to pip install and use.

---

## 2. Core Concepts

### 2.1 pyproject.toml, genuinely the project's real description

pyproject.toml, a single, genuinely real configuration file at a project's root, describes its name, version, and dependencies, exactly the textile mill's bolt label.

### 2.2 [project] name and version, genuinely identifying it

name = "textile-mill-tools" and version = "1.0.0", written inside pyproject.toml, genuinely give the package its real, unique identity on an index like Module 17's PyPI.

### 2.3 dependencies, genuinely listing what it needs

dependencies = ["requests", "pandas"], inside pyproject.toml, genuinely lists every real package this project itself depends on, exactly Module 17's requirements.txt but in this modern, real format.

### 2.4 Module 17's package structure, genuinely required underneath

The project still genuinely needs Module 17's __init__.py-based package folder structure underneath pyproject.toml, this file describes that existing real structure, it does not replace it.

| File Or Folder | Genuine Real Role |
|---|---|
| pyproject.toml | Describes the genuine project, name, version, dependencies |
| your_package/__init__.py | Module 17's package structure, still genuinely required |
| pip install . | Genuinely installs this project locally, using pyproject.toml |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, packaging the textile mill's own tools**
>
> Organize code as a genuine Module 17 package, exactly textile_tools/__init__.py.Write pyproject.toml at the project root, genuinely naming it and listing dependencies.Run pip install . from that same real folder.import textile_tools genuinely works from anywhere else on that same real machine afterward.

![pip install your own project, pyproject.toml genuinely tells pip how to build it, import your_package genuinely works anywhere afterward](images/python-packaging-a-project-pyproject-toml/1786108020732-136857361.png)

---

## 4. Architecture & System Design

### 4.1 From a personal script to a genuinely shareable package

pyproject.toml genuinely marks the real transition from a personal, one-off script to a genuinely shareable, installable package, exactly the textile mill's finished, labeled, boxed bolt of cloth ready to actually ship to a real customer.

---

## 5. Examples

### 5.1 A simple example

A minimal pyproject.toml genuinely written for a small, single-module project, installed locally with pip install .

### 5.2 A slightly bigger example

pyproject.toml genuinely extended with real dependencies, exactly requests and pandas from the previous topic, installed automatically alongside the project itself.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill genuinely packages its own internal pricing.py and billing.py modules, from Module 17's earlier topics, into a real, installable textile_tools package, exactly this topic's core idea, letting every internal team pip install it consistently.

---

## 6. Code Implementation

Here is the textile mill's packaged pricing tools from this topic's production example, worked out fully, showing the real project structure and pyproject.toml content.

```text
# Project folder structure:
# textile_tools_project/
#   pyproject.toml
#   textile_tools/
#     __init__.py
#     pricing.py
```

```python
# textile_tools/pricing.py
TAX_RATE = 0.05

def final_amount(amount, discount_percent=0):
    discount = round(amount * discount_percent / 100, 2)
    taxed_amount = amount - discount
    tax = round(taxed_amount * TAX_RATE, 2)
    return round(taxed_amount + tax, 2)
```

```toml
# pyproject.toml
[project]
name = "textile-tools"
version = "1.0.0"
description = "Internal pricing tools for the Coimbatore textile mill"
dependencies = [
    "requests",
]

[build-system]
requires = ["setuptools"]
build-backend = "setuptools.build_meta"
```

```python
# After running: pip install .
from textile_tools import pricing

print(f"Final amount: Rs {pricing.final_amount(1200, discount_percent=10)}")
```

---

## 7. Libraries & Ecosystem

- setuptools, genuinely the most common real build backend referenced inside pyproject.toml.
- Module 17's pip and PyPI, pyproject.toml is genuinely what makes a project installable through that exact same real system.
- Every single library across Module 25, NumPy, Pandas, Requests, is genuinely itself distributed using this exact same real pyproject.toml mechanism.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns a personal project into something genuinely installable and shareable, exactly the textile mill's labeled, boxed bolt.
- Dependencies are genuinely declared clearly in one real file, exactly this topic's dependencies list.
- The exact same real system used by every major library covered throughout this entire course.

### 8.2 Limitations

- Genuinely unnecessary ceremony for a small, personal script never meant to be shared or reused elsewhere.
- Publishing to Module 17's real PyPI publicly requires additional real steps beyond this topic's local pip install . coverage.

### 8.3 Alternatives to consider

For a genuinely small, personal script, exactly most hands-on projects throughout this entire course, skipping packaging entirely and simply running the file directly remains perfectly fine.

---

## 9. Best Practices

- Package a genuinely real project once it needs sharing or reuse across multiple, separate real projects or teams.
- List every genuine real dependency explicitly inside pyproject.toml, exactly this topic's dependencies field.
- Follow Module 17's package folder structure underneath pyproject.toml, both genuinely work together, not as alternatives.

---

## 10. Real Company Usage

Every genuinely real, professional Python project intended for reuse, exactly an internal company library or a genuinely public open-source tool, uses pyproject.toml as the real, modern, standard packaging approach.

Companies commonly package genuinely internal, shared tools, exactly this topic's textile_tools example, so every team can pip install the exact same real, consistent version.

---

## 11. Hands-on Project

Let us package a small student-grading utility, closing out this course's final hands-on project with the complete, real packaging structure.

```text
# Project folder structure:
# grading_tools_project/
#   pyproject.toml
#   grading_tools/
#     __init__.py
#     grader.py
```

```python
# grading_tools/grader.py
def grade_for_marks(marks):
    if marks >= 90:
        return "A"
    elif marks >= 75:
        return "B"
    elif marks >= 40:
        return "C"
    return "Fail"

def class_average(marks_list):
    return round(sum(marks_list) / len(marks_list), 2)
```

```toml
# pyproject.toml
[project]
name = "grading-tools"
version = "1.0.0"
description = "A small student grading utility built across this entire Python course"
dependencies = []

[build-system]
requires = ["setuptools"]
build-backend = "setuptools.build_meta"
```

```python
# After running: pip install .
from grading_tools import grader

marks = [88, 92, 79, 65]
print(f"Class average: {grader.class_average(marks)}")
for m in marks:
    print(f"{m} marks: Grade {grader.grade_for_marks(m)}")
```

Run pip install . inside grading_tools_project, then run the final script from anywhere else on the machine, and see import grading_tools genuinely work correctly, exactly this topic's and this entire course's final proof, your own code, packaged and installed exactly like NumPy, Pandas, or Requests.

---

## 12. Production Tips & Debugging

- A genuinely missing __init__.py inside the package folder, exactly Module 17's requirement, is a common real cause of a failed install.
- Run pip install -e . during genuinely active development, so real code changes apply immediately without reinstalling.
- Keep pyproject.toml's dependencies list genuinely accurate, missing one causes a real ImportError for anyone else installing the project.

> **Common mistake**
>
> Genuinely forgetting Module 17's underlying package structure, __init__.py and the correct real folder layout, pyproject.toml alone genuinely describes a project, it does not replace the actual, real package structure that must already exist underneath it correctly.

---

## 13. Summary

pyproject.toml genuinely turns a folder of Python files into an installable package, exactly the Coimbatore textile mill's properly labeled, boxed, ready-to-ship bolt of cloth, using the exact same real system behind every library covered throughout this entire course.

- The [project] section genuinely names a package and lists its real dependencies, [build-system] genuinely specifies how to build it.
- Module 17's package structure, __init__.py included, remains genuinely required underneath pyproject.toml.
- This is the final topic of the entire 160-topic Python course, congratulations on completing a genuinely comprehensive journey from print("Hello World") all the way to packaging your own, real, installable Python project.
