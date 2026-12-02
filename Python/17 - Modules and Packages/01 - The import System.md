# The import System

*Python › Modules and Packages*

Source: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-the-import-system

A Chennai grocery shop does not manufacture its own weighing scale, sugar, or plastic bags, it genuinely imports them from separate suppliers and uses them together on one counter. Every program since Module 1 has used exactly this idea already, print() and input() come from Python's own built-in supplier, and math.sqrt(), used occasionally in earlier modules, comes from a separate module entirely, brought in through import.

This topic looks directly at how import genuinely works underneath, how Python actually locates a module, runs it exactly once, and makes its names usable in your own file, the real foundation for organizing any program larger than a single file.

![import statement, Python locates and runs the module once, names become usable in the current file](images/python-the-import-system/1786104719647-611871170.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Chennai grocery shop genuinely imports its weighing scale from one supplier and its billing printer from another, combining both on one counter rather than building either from scratch. import math, in a Python program computing distances, genuinely does the same thing, sqrt and pi are brought in from Python's own math module, ready to use immediately without writing that logic yourself.

### 1.2 The business problem

> **The business problem**
>
> Writing every single function and value inside one giant file, exactly what every program from Module 1 through Module 16 has done so far, genuinely becomes unmanageable once a real project grows past a few hundred lines.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> import lets code genuinely live in separate files and be reused across many programs, exactly the Chennai shop combining separately-sourced equipment on one counter, rather than duplicating logic everywhere it is needed.

---

## 2. Core Concepts

### 2.1 A module, genuinely just a .py file

A module is genuinely nothing more than a single Python file, math.py is a real file somewhere on disk, import math simply makes its contents usable in your own file.

### 2.2 import module_name

import math brings in the entire module, its functions and values are then genuinely accessed with the module name as a prefix, math.sqrt(16), math.pi.

### 2.3 from module import name

from math import sqrt brings in genuinely only sqrt itself, usable directly as sqrt(16), with no math prefix needed at all.

### 2.4 import module_name as alias

import math as m genuinely renames the module for convenience, m.sqrt(16), commonly seen with longer module names in real projects.

### 2.5 sys.modules, genuinely running a module only once

Python genuinely tracks every already-imported module in sys.modules, importing the same module a second time anywhere in a program reuses that same result rather than genuinely running the file again.

| Import Style | Usage | When To Prefer It |
|---|---|---|
| import math | math.sqrt(16) | Using many names from one module, keeping origin clear |
| from math import sqrt | sqrt(16) | Using one or two names frequently |
| import math as m | m.sqrt(16) | A long or commonly-aliased module name |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what import math genuinely does**
>
> Python genuinely checks sys.modules first, has math already been imported anywhere in this run.If not found, Python genuinely searches sys.path, a list of real directories, for math.py.The file is genuinely run exactly once, top to bottom, its names collected.The module is genuinely stored in sys.modules, and made available in your file as math.

![import math checks sys.modules first, not found, so it locates and runs math.py once](images/python-the-import-system/1786104724609-499091650.png)

---

## 4. Architecture & System Design

### 4.1 sys.path, genuinely where Python looks

sys.path is a genuinely real, ordered list of directories, Python searches it in order to locate a module, the current script's own folder is genuinely checked first, before Python's standard library locations.

---

## 5. Examples

### 5.1 A simple example

import math, then using math.sqrt() and math.pi directly.

### 5.2 A slightly bigger example

Comparing all three import styles side by side on the exact same math module.

### 5.3 A real-world production example

> **Real-world production example**
>
> A billing script for an Indian retail shop genuinely imports datetime for the invoice date, random for a demo discount code, and its own separately-written pricing module, exactly this topic's Chennai shop combining separately-sourced equipment on one counter.

---

## 6. Code Implementation

Here is the billing script from this topic's production example, worked out fully in code.

```python
import math
from datetime import date
import random as rnd

item_price = 499.0
quantity = 3

subtotal = item_price * quantity
tax = round(subtotal * 0.18, 2)
total = round(subtotal + tax, 2)

discount_code = rnd.randint(1000, 9999)
today = date.today()

print(f"Invoice date: {today}")
print(f"Subtotal: Rs {subtotal}")
print(f"Tax (18%): Rs {tax}")
print(f"Total: Rs {total}")
print(f"Discount code: DEAL{discount_code}")
print(f"Rounded total (ceiling): Rs {math.ceil(total)}")
```

---

## 7. Libraries & Ecosystem

- math, datetime, random, all part of Python's own standard library, always available, no installation needed.
- Module 17's own upcoming topics, creating your own module and packages, extend this exact same import mechanism to your own files.
- Module 17's pip and PyPI topic, which covers installing modules that are not part of the standard library at all.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets code genuinely live in separate, focused files, exactly the Chennai shop's separately-sourced equipment.
- A module genuinely runs only once no matter how many files import it, avoiding wasted, repeated work.
- Python's enormous standard library, math and datetime included, becomes usable with a single import line.

### 8.2 Limitations

- from module import * brings in every single name at once, genuinely risking silent name collisions, best avoided in real projects.
- A module with a genuine typo in its name raises ModuleNotFoundError, a common early mistake worth watching for.

### 8.3 Alternatives to consider

For a program genuinely small enough to fit comfortably in one file, exactly most exercises through Module 16, skipping import entirely and writing everything directly remains simpler.

---

## 9. Best Practices

- Prefer import module_name for clarity, exactly the billing script above, over from module import *.
- Group all import statements at the very top of a file, a widely followed real convention.
- Use import module_name as alias only for a genuinely long or commonly-aliased module name.

---

## 10. Real Company Usage

Every genuinely real Python codebase, from a small script to a large production service, relies on import to organize code across many separate files, exactly this topic's billing script combining three separate modules.

Companies commonly enforce import ordering and style through automated linters, keeping large codebases genuinely consistent across many contributors.

---

## 11. Hands-on Project

Let us build a small program combining three standard library modules to genuinely generate a simple daily report.

```python
import statistics
from datetime import date
import random as rnd

rnd.seed(7)
daily_sales = [rnd.randint(500, 5000) for _ in range(7)]

print(f"Report generated on {date.today()}")
print(f"Daily sales this week: {daily_sales}")
print(f"Total: Rs {sum(daily_sales)}")
print(f"Average: Rs {round(statistics.mean(daily_sales), 2)}")
print(f"Highest day: Rs {max(daily_sales)}")
print(f"Lowest day: Rs {min(daily_sales)}")
```

Run this program and see three genuinely separate standard library modules, statistics, datetime, and random, combined into one working report, exactly this topic's core idea of importing separately-sourced pieces onto one counter.

---

## 12. Production Tips & Debugging

- A ModuleNotFoundError almost always means a genuine typo in the module name, or a module that needs installing first, covered in this module's pip topic.
- Check what a module genuinely offers using dir(math) or help(math) directly in the interpreter from Module 1.
- Avoid from module import * in any real project, it genuinely hides exactly where a name came from.

> **Common mistake**
>
> Naming your own file math.py or random.py, genuinely shadowing Python's real standard library module of the exact same name, causing deeply confusing errors when the standard library module is needed elsewhere.

---

## 13. Summary

import brings in code from a separate file, exactly the Chennai shop's separately-sourced weighing scale and billing printer, combined together on one counter, a module genuinely runs only once no matter how many times it is imported.

- import module_name, from module import name, and import module_name as alias are the three genuine import styles.
- sys.modules and sys.path together genuinely determine exactly how Python locates and reuses a module.
- The next topic, creating your own module, applies this exact same import mechanism to a file you genuinely write yourself.
