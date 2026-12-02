# __name__ == "__main__"

*Python › Modules and Packages*

Source: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-name-main

The previous topic's pricing.py ran perfectly fine when imported by billing.py, but what if pricing.py also had a few test print statements at the bottom, genuinely meant only for checking it directly? Those exact same print statements would genuinely run every single time billing.py imported it too, cluttering real output nobody asked for. This is exactly the problem __name__ == "__main__" solves, letting a file behave differently when run directly versus when genuinely imported elsewhere.

A Chennai electrician's multimeter has both a genuine standalone testing mode and a mode for being wired directly into a larger circuit, the exact same device, two genuinely distinct behaviors depending on how it is actually used.

![name equals main, true only when a file is run directly, false when the same file is imported elsewhere](images/python-name-main/1786104966768-689651972.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Chennai electrician's multimeter genuinely runs a quick self-test when switched on standalone, but skips that self-test entirely when wired directly into a larger circuit for a real measurement. pricing.py, from the previous topic, can genuinely do the same, running its own demo prints only when executed directly, staying silent when billing.py imports it.

### 1.2 The business problem

> **The business problem**
>
> Code sitting at the top level of a module, exactly pricing.py from the previous topic, genuinely runs immediately the moment that file is imported, even test or demo code never meant to run inside billing.py at all.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> if __name__ == "__main__": genuinely lets one file behave two different ways, exactly the multimeter's standalone versus wired-in modes, based on whether it was run directly or genuinely imported elsewhere.

---

## 2. Core Concepts

### 2.1 __name__, a genuinely built-in variable

Every single module genuinely has a built-in __name__ variable, automatically set by Python itself, holding either "__main__" or the module's own actual name.

### 2.2 Run directly, __name__ is genuinely "__main__"

Typing python pricing.py directly in the terminal genuinely sets pricing.py's own __name__ to the literal string "__main__".

### 2.3 Imported elsewhere, __name__ is genuinely the module name

billing.py doing import pricing genuinely sets pricing.py's own __name__ to "pricing" instead, never "__main__" at all.

### 2.4 The guard itself

if __name__ == "__main__": wraps code meant to genuinely run only when the file executes directly, exactly the electrician's self-test running only in standalone mode.

| How pricing.py Runs | Its Own __name__ Value | Guarded Code Runs |
|---|---|---|
| python pricing.py directly | "__main__" | Yes |
| import pricing from billing.py | "pricing" | No |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, adding a main guard to pricing.py**
>
> Write pricing.py's genuine functions exactly as in the previous topic.Add if __name__ == "__main__": at the very bottom.Indent genuine demo or test code underneath that guard.Running python pricing.py directly executes the demo, billing.py importing it stays silent.

![python pricing.py sets name to main string, demo code inside the guard runs](images/python-name-main/1786104968963-844407435.png)

---

## 4. Architecture & System Design

### 4.1 Dual-purpose files across a real project

A genuinely well-organized project commonly gives every module its own small main guard, letting any file be tested directly in isolation while remaining a clean, silent import for the rest of the project, exactly the electrician's dual-mode multimeter.

---

## 5. Examples

### 5.1 A simple example

A single print(__name__) statement, run directly versus imported, showing the two genuinely different values.

### 5.2 A slightly bigger example

pricing.py from the previous topic, now with a demo block guarded by if __name__ == "__main__":.

### 5.3 A real-world production example

> **Real-world production example**
>
> A validators.py module, from the previous topic's hands-on project, genuinely includes a handful of quick self-test calls under its own main guard, letting a developer run python validators.py directly to sanity-check it, without those test calls ever running inside check_order.py.

---

## 6. Code Implementation

Here is pricing.py from the previous topic, now with a genuine main guard added.

```python
# pricing.py
TAX_RATE = 0.05

def calculate_tax(amount):
    return round(amount * TAX_RATE, 2)

def calculate_discount(amount, percent):
    return round(amount * percent / 100, 2)

def final_amount(amount, discount_percent=0):
    discount = calculate_discount(amount, discount_percent)
    taxed_amount = amount - discount
    tax = calculate_tax(taxed_amount)
    return round(taxed_amount + tax, 2)

if __name__ == "__main__":
    print("Running pricing.py directly, self-test mode")
    print(f"final_amount(1000, 10) = {final_amount(1000, 10)}")
    print(f"calculate_tax(500) = {calculate_tax(500)}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, __name__ is a core built-in variable Python sets automatically on every module.
- Module 24's testing, where a main guard commonly separates a module's real logic from its own quick manual checks.
- The previous topic's creating your own module, this topic's main guard applies directly on top of that exact same file.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a single file, exactly pricing.py, genuinely serve two purposes, a clean import and a standalone, testable script.
- Keeps demo or test output from ever leaking into a real program that merely imports the module.
- A genuinely standard, widely recognized pattern any experienced Python developer immediately understands.

### 8.2 Limitations

- Adds a small amount of genuine boilerplate to every module that wants this dual behavior.
- Forgetting the guard entirely means demo code genuinely runs on every single import, exactly this topic's opening problem.

### 8.3 Alternatives to consider

For a module genuinely never run directly, only ever imported, exactly most modules inside a real package, the main guard can reasonably be skipped altogether.

---

## 9. Best Practices

- Place if __name__ == "__main__": genuinely at the very bottom of a module, after every function definition.
- Keep the guarded block focused purely on demo, testing, or command-line behavior, never real reusable logic.
- Give a script meant to genuinely be run directly, not just imported, a main guard as standard practice.

---

## 10. Real Company Usage

Nearly every genuinely real Python file meant to be run directly, from a small script to a production entry point, uses if __name__ == "__main__": as its actual starting point, exactly this topic's pricing.py.

Command-line tools written in Python commonly place their genuine argument-parsing and execution logic entirely inside this guard, keeping the file safely importable elsewhere too.

---

## 11. Hands-on Project

Let us build a small temperature_utils.py module with a genuine main guard, demonstrating both its dual-purpose behavior.

```python
# temperature_utils.py
def celsius_to_fahrenheit(c):
    return (c * 9 / 5) + 32

def fahrenheit_to_celsius(f):
    return (f - 32) * 5 / 9

if __name__ == "__main__":
    print("Self-test mode for temperature_utils.py")
    for c in [0, 25, 37, 100]:
        print(f"{c}C is {celsius_to_fahrenheit(c)}F")
```

```python
# weather_report.py
import temperature_utils

today_celsius = 34
print(f"Today: {today_celsius}C is {temperature_utils.celsius_to_fahrenheit(today_celsius)}F")
```

Run python temperature_utils.py directly and see the self-test output, then run python weather_report.py and see the exact same module import silently, with no self-test output at all, exactly this topic's core idea proven in real, runnable code.

---

## 12. Production Tips & Debugging

- If demo or test output genuinely appears unexpectedly when importing a module, check for missing main guard around that code.
- print(__name__) directly inside any module is a genuinely quick way to confirm whether it is running directly or being imported.
- A main guard belongs in every module genuinely meant to also be run directly, not only ever imported.

> **Common mistake**
>
> Writing genuinely real logic, like a function other files need to import, inside the if __name__ == "__main__": block itself, that logic then silently becomes unavailable to any file that imports the module, since the guarded block never runs on import at all.

---

## 13. Summary

if __name__ == "__main__": lets a single file, exactly pricing.py from the previous topic, genuinely behave two different ways, exactly the electrician's multimeter's standalone versus wired-in modes.

- __name__ is genuinely "__main__" when a file runs directly, and the module's own name when it is genuinely imported.
- Code inside the guard runs only in the standalone case, keeping imports genuinely clean and silent.
- The next topic, packages and __init__.py, covers organizing many modules like pricing.py together into one genuine folder.
