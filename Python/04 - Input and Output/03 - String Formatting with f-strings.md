# String Formatting with f-strings

*Python › Input and Output*

Source: https://algorithmxlr8.io/languages/python/module-4-input-and-output/python-string-formatting-with-f-strings

Back in Module 2, you built messages by chaining strings together with +. This topic introduces f-strings, the modern, genuinely preferred way to embed variables directly inside a piece of text, without any awkward chaining at all.

f-strings are used constantly throughout professional Python code today, and once you see how they work, you will likely never want to go back to the old + chaining approach.

![An f-string, variables embedded directly in text, the modern preferred way to format strings](images/python-string-formatting-with-f-strings/1786097835342-307928604.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building an order confirmation message had a genuinely long chain, "Hello, " + name + "! Your order of " + str(quantity) + " " + item + " costs Rs. " + str(price) + ".", full of + signs and str() casts that made the actual message hard to read at a glance. Rewriting it as an f-string, f"Hello, {name}! Your order of {quantity} {item} costs Rs. {price}.", made the intended final message immediately obvious just by reading it.

### 1.2 The business problem

> **The business problem**
>
> Building a message by chaining many pieces of text and variables together with + becomes genuinely hard to read, and requires manually casting every number to a string first.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> f-strings let you embed variables directly inside a piece of text using curly braces, producing genuinely readable, easy-to-write formatted messages without manual casting or chaining.

---

## 2. Core Concepts

### 2.1 The f prefix

Placing an f directly before a string's opening quote, like f"...", tells Python to treat curly braces inside it specially, evaluating whatever is inside them.

### 2.2 Embedding a variable directly

Wrapping a variable name in curly braces inside an f-string, like f"Hello, {name}", inserts that variable's current value directly into the text, with no + or casting needed.

### 2.3 Embedding an expression, not just a variable

You can put a genuine expression inside the braces too, not just a plain variable, like f"Total: {price * quantity}", and Python evaluates it directly before inserting the result.

### 2.4 No manual casting needed

Unlike the + chaining approach, an f-string automatically converts a number to text for you, exactly the str() calls that cluttered this topic's real-life example.

| Approach | Example |
|---|---|
| Plus chaining | "Hello, " + name + "!" |
| f-string | f"Hello, {name}!" |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, building a message with an f-string**
>
> Write your string normally, but add an f directly before the opening quote.Wrap any variable or expression you want embedded in curly braces.Python evaluates each expression and inserts its value directly into the text.The result is one clean, readable, fully formatted string.

![Plus signs joining pieces, harder to read, versus an f-string with braces, clear and modern](images/python-string-formatting-with-f-strings/1786097837687-963574117.png)

---

## 4. Architecture & System Design

### 4.1 f-strings throughout real Python code

f-strings are genuinely the standard, expected way to build formatted text across modern professional Python code, appearing in log messages, error messages, and user-facing output alike.

---

## 5. Examples

### 5.1 A simple example

Embedding a single variable directly into a greeting message.

### 5.2 A slightly bigger example

The order confirmation message from this topic's real-life example, rebuilt cleanly with an f-string.

### 5.3 A real-world production example

> **Real-world production example**
>
> Error logging throughout real production systems commonly uses f-strings to build detailed, readable messages like f"Failed to process order {order_id} for user {user_id}", making a log genuinely easy to search and understand when something goes wrong.

---

## 6. Code Implementation

Here is the order confirmation message from this topic, rebuilt with an f-string.

```python
name = "Kavya"
item = "notebook"
quantity = 3
price = 150

message = f"Hello, {name}! Your order of {quantity} {item} costs Rs. {price * quantity}."
print(message)

# Compare to the old, harder-to-read way
old_message = "Hello, " + name + "! Your order of " + str(quantity) + " " + item + " costs Rs. " + str(price * quantity) + "."
print(old_message)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, f-strings are a core built-in Python feature since Python 3.6.
- The .format() method, covered in the next topic, an older alternative approach to the same problem.
- The logging module, covered later in this course, where f-strings are used extensively for message formatting.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely readable, the final message is immediately clear just by glancing at the code.
- No manual casting needed, numbers and other types convert automatically inside the braces.
- Supports full expressions, not just plain variables, exactly this topic's price * quantity example.

### 8.2 Limitations

- Only available in Python 3.6 and later, a genuine consideration if working with a very old codebase.
- A very complex expression inside the braces can hurt readability if overused, keep expressions reasonably simple.

### 8.3 Alternatives to consider

The .format() method, covered in the next topic, and the older percent-based formatting both still work in Python, but f-strings are genuinely the recommended, modern default for nearly all new code.

---

## 9. Best Practices

- Use f-strings as your default choice for building any formatted text combining variables and words.
- Keep expressions inside the curly braces reasonably simple, moving complex logic into a separate variable first if needed.
- Prefer f-strings over + chaining consistently, matching modern, idiomatic Python style.

---

## 10. Real Company Usage

Nearly every modern Python codebase uses f-strings as the default choice for building formatted messages, exactly this topic's core recommendation.

Logging and error reporting systems across real production applications rely heavily on f-strings for clear, detailed, readable messages, exactly this topic's production example.

Code review at professional companies commonly recommends converting older + chaining or .format() code to f-strings when it is touched, as part of general code quality improvement.

---

## 11. Hands-on Project

Let us build a small program generating a personalized weather report, using f-strings throughout, including an embedded expression for a temperature conversion.

```python
city = "Mumbai"
temperature_celsius = 32
humidity = 68

temperature_fahrenheit = (temperature_celsius * 9/5) + 32

report = f"""
Weather Report for {city}
Temperature: {temperature_celsius}C ({temperature_fahrenheit:.1f}F)
Humidity: {humidity}%
"""

print(report)

if temperature_celsius > 30:
    print(f"It's a hot day in {city}, stay hydrated!")
```

Run this program to see an f-string combined with a triple-quoted string from Module 2, producing a clean, multi-line, fully formatted weather report, with an embedded expression handling the Celsius-to-Fahrenheit conversion directly inline.

---

## 12. Production Tips & Debugging

- Prefer f-strings by default for any text combining variables with words.
- Use :.1f inside the braces, exactly this topic's temperature example, to control decimal precision directly within the f-string.
- If an f-string raises a NameError, check that every variable referenced inside its braces genuinely exists at that point in your code.

> **Common mistake**
>
> Forgetting the f prefix entirely, writing "Hello, {name}!" without it, which prints the literal text {name} instead of the variable's actual value, since Python only treats curly braces specially inside a genuine f-string.

---

## 13. Summary

f-strings let you embed variables directly inside a piece of text using curly braces, producing genuinely readable, easy-to-write formatted messages without manual casting or chaining.

- Prefix a string with f, and wrap any variable or expression in curly braces to embed it.
- They are the modern, genuinely preferred way to build formatted text in professional Python code.
- The next topic covers .format(), an older but still occasionally seen alternative to f-strings.
