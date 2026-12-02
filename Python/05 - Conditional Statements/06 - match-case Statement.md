# match-case Statement

*Python › Conditional Statements*

Source: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-match-case-statement

The elif ladder handles any multi-way decision, but for the genuinely common case of comparing one single value against several distinct, exact possibilities, Python 3.10 introduced match-case, a cleaner, more structured alternative worth knowing.

This is one of Python's newer features, and while elif remains perfectly valid and common, match-case can make certain kinds of decisions noticeably more readable.

![match-case, matches a value against several patterns, a newer alternative to a long elif ladder](images/python-match-case-statement/1786098283808-151000589.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a command-line tool needed to respond differently to several exact commands, "start", "stop", "restart", and "status", and their elif ladder checking command == "start", command == "stop", and so on, felt repetitive for what was fundamentally just checking one value against several exact possibilities. Rewriting it with match-case expressed the same logic more directly, each case reading almost like a label rather than a repeated comparison.

### 1.2 The business problem

> **The business problem**
>
> An elif ladder repeatedly comparing the exact same variable against several different exact values can feel genuinely repetitive, since the variable name is written again and again for every single condition.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> match-case lets you compare one value against several exact patterns cleanly, exactly the command-checking scenario in this topic's real-life example, without repeating the same comparison over and over.

---

## 2. Core Concepts

### 2.1 The match keyword

match, followed by the value you want to check and a colon, starts the whole structure, genuinely similar in spirit to starting an if statement.

### 2.2 Each case is a pattern to compare against

Each case line lists one specific value to compare the matched value against, running its indented block only if that specific pattern matches.

### 2.3 The underscore as a catch-all

A case _: at the end acts as a catch-all, exactly like a final else in an elif ladder, matching anything that did not match an earlier case.

### 2.4 match-case versus elif

match-case genuinely shines for checking one value against several exact possibilities, while elif remains the better, more flexible choice for checking several genuinely different conditions or ranges.

| Situation | Better Fit |
|---|---|
| One value against several exact options | match-case |
| Several genuinely different range-based conditions | elif ladder |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a match-case statement**
>
> Write match, followed by the value you want to check, and a colon.Add a case line for each exact possible value, indented, with its own colon.Indent the code to run for each matching case beneath it.Add case _: at the end to catch anything that did not match.

![A value compared against each case in order, the first matching case running](images/python-match-case-statement/1786098285803-316298775.png)

---

## 4. Architecture & System Design

### 4.1 Where match-case genuinely fits

match-case fits naturally for command handling, status codes, and any situation where a program branches based on one variable holding one of several known, exact values, exactly this topic's command-line tool example.

---

## 5. Examples

### 5.1 A simple example

Matching a single letter grade against several exact cases.

### 5.2 A slightly bigger example

The command-line tool example from this topic's real-life example, handling four distinct commands.

### 5.3 A real-world production example

> **Real-world production example**
>
> An HTTP request handler might use match-case to branch based on the exact HTTP method received, "GET", "POST", "PUT", or "DELETE", cleanly expressing each distinct case without repeating the method variable's name in every single comparison, exactly this topic's core benefit applied to real web server code.

---

## 6. Code Implementation

Here is the command-line tool example from this topic, worked out fully in code.

```python
command = "restart"

match command:
    case "start":
        print("Starting the service...")
    case "stop":
        print("Stopping the service...")
    case "restart":
        print("Restarting the service...")
    case "status":
        print("Checking service status...")
    case _:
        print("Unknown command:", command)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, match-case is core built-in Python syntax since Python 3.10.
- The elif ladder, from earlier in this module, still the right choice for range-based or genuinely varied conditions.
- Enum classes, covered later in this course, which often pair naturally with match-case for a fixed set of named options.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids repeating the same variable name in every single condition, exactly this topic's core benefit.
- Reads cleanly for checking one value against several known, exact possibilities.
- Supports more advanced pattern matching beyond simple values, useful for more complex data shapes.

### 8.2 Limitations

- Only available in Python 3.10 and later, a genuine consideration for compatibility with older environments.
- Genuinely less suited to range-based conditions, like score >= 90, where an elif ladder remains clearer.

### 8.3 Alternatives to consider

For a genuinely range-based or otherwise complex condition, the elif ladder, from earlier in this module, remains the better, more flexible and widely compatible choice.

---

## 9. Best Practices

- Use match-case specifically for one value against several exact, known possibilities.
- Always include a case _: catch-all, exactly like a final else, to handle any genuinely unexpected value.
- Keep using elif for range-based conditions, where match-case does not genuinely offer a clearer alternative.

---

## 10. Real Company Usage

Teams building command-line tools and simple request routers, exactly this topic's examples, increasingly adopt match-case for cleaner, more direct handling of a fixed set of known commands or values.

Companies with a genuine Python version requirement of 3.10 or later have started introducing match-case gradually into new code, while keeping existing elif ladders unchanged.

Code review at companies using modern Python commonly suggests match-case specifically when reviewing a long elif ladder that repeatedly checks the exact same variable.

---

## 11. Hands-on Project

Let us build a small program simulating a simple vending machine, using match-case to handle several distinct product codes.

```python
product_code = "B2"

match product_code:
    case "A1":
        print("Dispensing: Chips - Rs. 20")
    case "A2":
        print("Dispensing: Chocolate - Rs. 30")
    case "B1":
        print("Dispensing: Soda - Rs. 40")
    case "B2":
        print("Dispensing: Water - Rs. 15")
    case _:
        print("Invalid product code:", product_code)
        print("Please select a valid option")
```

Run this program and try changing product_code to different values, including one that does not exist, watching match-case correctly select the matching case or fall through to the catch-all, exactly the clean, direct branching this topic's pattern is genuinely built for.

---

## 12. Production Tips & Debugging

- Confirm your Python version supports match-case, it requires Python 3.10 or later.
- Always include a case _: catch-all, avoiding silently doing nothing for an unexpected value.
- Use match-case specifically for exact value matching, not as a general replacement for every elif ladder.

> **Common mistake**
>
> Forgetting the case _: catch-all entirely, then having the program silently do nothing at all when given a genuinely unexpected value, with no error and no feedback, making a real bug much harder to notice and diagnose.

---

## 13. Summary

match-case lets you compare one value against several exact patterns cleanly, exactly the command-checking scenario in this topic's real-life example, without repeating the same comparison over and over.

- Each case lists one exact value to compare against, with case _: as a genuinely essential catch-all.
- It fits exact-value matching best, while elif remains the right choice for range-based conditions.
- The final topic in this module covers truthy and falsy values, a foundational Python concept affecting how every condition you have written so far actually gets evaluated.
