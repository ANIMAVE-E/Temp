# The logging Module

*Python › Error Handling and Debugging*

Source: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-the-logging-module

Every debugging example across this entire course, from Module 1 onward, genuinely relied on print() to see what a program was actually doing. A Coimbatore textile mill's security office genuinely keeps a real, organized incident register, a routine door check gets one real severity level, a genuine break-in attempt gets a completely different, urgent one, both are genuinely recorded, but with real, distinct importance attached. print() genuinely cannot do this, every message looks exactly identical, logging can.

This topic covers Python's own logging module, the genuine, standard, professional replacement for print()-based debugging in any real, production Python program.

![logging module, genuine severity levels not just print statements, DEBUG through CRITICAL filterable and timestamped](images/python-the-logging-module/1786106689530-612769713.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill's security office genuinely keeps a real, organized incident register, a routine door check gets logged as a minor, everyday note, a genuine break-in attempt gets logged as a critical, urgent entry, both recorded, but with real, distinct severity attached and a genuine timestamp on each. logger.warning("Stock running low") and logger.critical("Machine failure detected") genuinely work the exact same way, both real log messages, but with genuinely distinct, filterable severity.

### 1.2 The business problem

> **The business problem**
>
> print(), used throughout this entire course for debugging, genuinely treats every single message identically, with no real severity, timestamp, or way to filter what actually gets shown.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> The logging module genuinely gives every message a real severity level and timestamp, exactly the security office's incident register, letting a real program's output be filtered, saved, and taken genuinely seriously in production.

---

## 2. Core Concepts

### 2.1 Five genuine severity levels

DEBUG, INFO, WARNING, ERROR, and CRITICAL are genuinely Python's five built-in log levels, ordered from least to most severe, exactly the security office's routine check versus a genuine break-in.

### 2.2 logging.getLogger(__name__), genuinely creating a logger

logger = logging.getLogger(__name__) genuinely creates a real logger tied to the current module, __name__ from Module 17's main-guard topic reused here for a genuinely different purpose.

### 2.3 logger.info(), logger.warning(), genuinely logging a message

logger.warning("Stock running low") genuinely records a message at the WARNING level, automatically timestamped and tagged.

### 2.4 basicConfig(), genuinely controlling what actually shows

logging.basicConfig(level=logging.WARNING) genuinely sets the minimum real severity shown, DEBUG and INFO messages genuinely stay silent below that real threshold.

| Level | Genuine Real Meaning |
|---|---|
| DEBUG | Detailed, genuinely for developers tracing a real problem |
| INFO | A genuine, normal event worth recording |
| WARNING | Something genuinely unexpected, but not yet broken |
| ERROR | A genuine real failure in one specific operation |
| CRITICAL | A genuinely severe failure threatening the whole program |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what logging genuinely does**
>
> import logging, then logging.basicConfig(level=logging.INFO) genuinely sets the real threshold.logger = logging.getLogger(__name__) genuinely creates the logger for this file.logger.info("Order processed") genuinely records a timestamped, leveled message.A message below the real configured threshold, exactly DEBUG, genuinely stays silent.

![logger dot warning of low stock genuinely tagged with real severity and time, can be filtered saved to a real file or silenced](images/python-the-logging-module/1786106691836-269755086.png)

---

## 4. Architecture & System Design

### 4.1 A production system's genuine nervous system

Logging genuinely acts as a real production system's nervous system, exactly the security office's incident register, every meaningful event recorded with real severity, timestamped, and genuinely reviewable long after the program has already finished running.

---

## 5. Examples

### 5.1 A simple example

logging.basicConfig() and one logger genuinely used at each of the five real severity levels, side by side.

### 5.2 A slightly bigger example

logging.basicConfig(filename="app.log") genuinely writing real log messages to a file instead of the console.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill's inventory system genuinely logs a WARNING when stock runs low, and a CRITICAL when a machine failure is detected, exactly this topic's real-life example, both real events reviewable later in the mill's own production log file.

---

## 6. Code Implementation

Here is the textile mill's inventory logging from this topic's production example, worked out fully in code.

```python
import logging

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s",
)
logger = logging.getLogger(__name__)

def check_stock(color, meters_left):
    logger.info(f"Checking stock for {color}")
    if meters_left < 10:
        logger.warning(f"{color} stock is low: {meters_left}m left")
    if meters_left == 0:
        logger.critical(f"{color} is completely out of stock")

check_stock("Red", 45)
check_stock("Blue", 8)
check_stock("Green", 0)
```

---

## 7. Libraries & Ecosystem

- logging, genuinely part of Python's own standard library, no separate installation needed at all.
- Module 17's __name__, reused here as the genuine, standard way to name a logger per module.
- Module 22's next topic, assertions, a genuinely different tool for catching a real problem early during development.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Every message genuinely carries a real severity level and timestamp, exactly the security office's incident register.
- A real threshold, exactly basicConfig(level=...), genuinely silences noisy DEBUG messages in production without deleting any code.
- Log output can genuinely be redirected to a real file, kept long after the program itself has finished running.

### 8.2 Limitations

- Genuinely more setup than a plain print() statement for a truly quick, one-off debugging check.
- Choosing the wrong real severity level, exactly logging a genuine failure as INFO, can hide an important problem from anyone reviewing logs later.

### 8.3 Alternatives to consider

For a genuinely quick, throwaway script never meant to run in production, plain print(), used throughout this entire course so far, remains perfectly fine.

---

## 9. Best Practices

- Replace print() with proper logging the moment code is genuinely headed toward real, production use.
- Choose the real severity level deliberately, exactly WARNING for low stock, CRITICAL for a genuine machine failure.
- Use logging.getLogger(__name__) consistently, exactly this topic's pattern, rather than one single, shared logger everywhere.

---

## 10. Real Company Usage

Every genuinely real production Python service relies on logging, not print(), to record what actually happened, especially once an issue needs investigating well after the fact.

Centralized log aggregation systems at genuinely real companies collect exactly this kind of leveled, timestamped output from many services at once, filtering by real severity to surface genuine problems quickly.

---

## 11. Hands-on Project

Let us build a small program logging genuine student attendance events at appropriate real severity levels.

```python
import logging

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s",
)
logger = logging.getLogger(__name__)

attendance_records = [
    {"name": "Ananya", "percent": 92},
    {"name": "Ravi", "percent": 68},
    {"name": "Meera", "percent": 40},
]

for record in attendance_records:
    logger.info(f"Checking attendance for {record['name']}")
    if record["percent"] < 75:
        logger.warning(f"{record['name']} attendance below 75%: {record['percent']}%")
    if record["percent"] < 50:
        logger.error(f"{record['name']} at serious risk of debarment: {record['percent']}%")
```

Run this program and see genuine, real severity levels, INFO, WARNING, and ERROR, each timestamped and clearly labeled, exactly this topic's core idea applied to a fresh, real attendance-tracking problem.

---

## 12. Production Tips & Debugging

- A genuinely missing log message almost always means it was logged below the real threshold set in basicConfig(level=...).
- Use filename="app.log" in basicConfig() to genuinely keep a real, persistent record beyond a single terminal session.
- Choose logger.exception() specifically inside a Module 13 except block, it automatically genuinely includes the real traceback too.

> **Common mistake**
>
> Genuinely calling logging.basicConfig() more than once across a real program, only the very first real call actually takes effect, a second, different configuration is silently ignored, confusing anyone expecting it to genuinely apply.

---

## 13. Summary

The logging module genuinely gives every message a real severity level and timestamp, exactly the Coimbatore textile mill security office's incident register, the genuine, professional replacement for print()-based debugging used throughout this entire course so far.

- DEBUG, INFO, WARNING, ERROR, and CRITICAL are the five genuine, ordered severity levels.
- basicConfig(level=...) genuinely sets the real threshold controlling what actually gets shown or saved.
- The next topic, assertions, covers a genuinely different, related tool for catching a real problem early during development.
