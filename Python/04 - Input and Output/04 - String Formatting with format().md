# String Formatting with format()

*Python › Input and Output*

Source: https://algorithmxlr8.io/languages/python/module-4-input-and-output/python-string-formatting-with-format

The previous topic covered f-strings, the modern, genuinely preferred way to format text. This topic covers .format(), the approach that came before f-strings and is still genuinely common in existing codebases, especially ones written before Python 3.6.

You will likely reach for f-strings for your own new code, but understanding .format() means you can read and work with older Python code confidently too.

![The format method, placeholders filled in with values, the approach before f-strings existed](images/python-string-formatting-with-format/1786097887389-326751729.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer maintaining an older company codebase, written before Python 3.6, encountered lines like "Hello, {}! You have {} new messages.".format(name, count) throughout the project. Understanding .format()'s placeholder-filling syntax let them read and confidently modify that existing code, even though they would use f-strings for any brand new code they wrote themselves going forward.

### 1.2 The business problem

> **The business problem**
>
> A large amount of real, existing Python code was written before f-strings existed, and understanding .format() is genuinely necessary to work confidently with that code.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Understanding .format(), the string formatting approach used before f-strings, lets you read and maintain existing Python code confidently, exactly the older codebase scenario in this topic's real-life example.

---

## 2. Core Concepts

### 2.1 Placeholders with curly braces

.format() uses empty curly braces {} as placeholders inside a string, filled in order by the values passed into the .format() call itself.

### 2.2 Positional and named placeholders

You can use plain {} filled in order, {0} and {1} to reference arguments by position explicitly, or {name} to reference them by a genuinely descriptive name.

### 2.3 Formatting numbers with format specifiers

Adding a colon and a specifier inside the braces, like {:.2f}, controls exactly how a number displays, rounding a float to two decimal places for example.

### 2.4 f-strings versus .format()

f-strings and .format() ultimately achieve the same goal, embedding values into text, but f-strings are generally considered more readable and are the modern default for new code.

| Approach | Example |
|---|---|
| .format(), positional | "{} is {}".format(name, age) |
| .format(), named | "{n} is {a}".format(n=name, a=age) |
| f-string, previous topic | f"{name} is {age}" |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using .format()**
>
> Write your string with empty curly brace placeholders where values should go.Call .format() directly on that string, passing the values to insert.Python fills each placeholder in order, or by the position or name you specify.The result is a new, fully formatted string, exactly like an f-string produces.

![A string with curly brace placeholders, format called with values, placeholders replaced in order](images/python-string-formatting-with-format/1786097889477-596250912.png)

---

## 4. Architecture & System Design

### 4.1 Where you will genuinely encounter .format()

You will most commonly meet .format() while reading existing codebases, tutorials, or Stack Overflow answers written before Python 3.6 became widespread, rather than choosing to write it yourself in new code today.

---

## 5. Examples

### 5.1 A simple example

Filling two positional placeholders with .format().

### 5.2 A slightly bigger example

Using named placeholders and a number format specifier together.

### 5.3 A real-world production example

> **Real-world production example**
>
> Some widely used, long-standing Python libraries still use .format() internally in parts of their codebase written before f-strings existed, and gradually migrating that code to f-strings, while keeping full backward compatibility, is a genuinely common, ongoing maintenance task in real, mature open-source projects.

---

## 6. Code Implementation

Here is the older codebase example from this topic, worked out fully with .format().

```python
name = "Rohit"
message_count = 5

greeting = "Hello, {}! You have {} new messages.".format(name, message_count)
print(greeting)

named_greeting = "Hello, {n}! You have {c} new messages.".format(n=name, c=message_count)
print(named_greeting)

price = 1499.999
formatted_price = "Price: Rs. {:.2f}".format(price)
print(formatted_price)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, .format() is a core built-in string method.
- f-strings, from the previous topic, the modern, genuinely preferred alternative for any new code.
- The older percent-based formatting, an even earlier approach you may occasionally still encounter in genuinely old code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Works in every version of Python 3, without the version restriction f-strings carry.
- Named placeholders can make a genuinely long formatted string clearer about what each value represents.
- Widely understood and still common enough to be worth reading fluently.

### 8.2 Limitations

- Generally considered less readable than an f-string for the exact same result.
- Requires more typing, the .format() call and matching placeholder positions, compared to an f-string's directness.

### 8.3 Alternatives to consider

For any brand new code you write yourself, f-strings, from the previous topic, remain the recommended, modern choice, reserve .format() knowledge specifically for reading and maintaining existing code.

---

## 9. Best Practices

- Write new code using f-strings, from the previous topic, rather than .format(), matching modern Python style.
- Recognize and read .format() confidently when you encounter it in existing code.
- Use named placeholders over plain positional ones when maintaining .format()-based code, for genuinely better clarity.

---

## 10. Real Company Usage

Companies maintaining older, established Python codebases, exactly this topic's real-life example, still encounter .format() regularly and expect their developers to understand it.

Many teams gradually migrate .format()-based code to f-strings as they touch and update older files, a genuinely common incremental modernization practice.

Tutorials, documentation, and Stack Overflow answers written before widespread Python 3.6 adoption commonly use .format(), making it worth recognizing when researching a solution online.

---

## 11. Hands-on Project

Let us build the same weather report from the previous topic, this time using .format() instead of an f-string, to directly compare the two approaches on identical content.

```python
city = "Delhi"
temperature_celsius = 28
humidity = 55

temperature_fahrenheit = (temperature_celsius * 9/5) + 32

report = """
Weather Report for {city}
Temperature: {temp_c}C ({temp_f:.1f}F)
Humidity: {hum}%
""".format(city=city, temp_c=temperature_celsius, temp_f=temperature_fahrenheit, hum=humidity)

print(report)
```

Run this program and compare it directly against the f-string version from the previous topic, both produce the exact same result, letting you genuinely appreciate why f-strings are now generally considered the cleaner, more direct choice.

---

## 12. Production Tips & Debugging

- When maintaining older code, keep using .format() consistently within that file rather than mixing formatting styles randomly.
- Use named placeholders for any .format() call with more than two or three values, genuinely improving readability.
- Consider migrating .format() to an f-string when you are already making other changes to that same line of code.

> **Common mistake**
>
> Mismatching the number of positional placeholders and provided values, like "{} and {} and {}".format(a, b), which raises an IndexError since there are three placeholders but only two values were actually provided.

---

## 13. Summary

Understanding .format(), the string formatting approach used before f-strings, lets you read and maintain existing Python code confidently, exactly the older codebase scenario in this topic's real-life example.

- It uses curly brace placeholders filled by position or name, similar in spirit to an f-string's result.
- Prefer f-strings for new code, but recognize .format() fluently when reading existing code.
- The final topic in this module ties input() and type casting together fully, covering reading and converting user input robustly.
