# Docstrings

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-docstrings

Module 1 covered plain comments, notes for a human reader that Python itself completely ignores. Docstrings are genuinely different, a special kind of string placed as the very first line inside a function, that Python tools, editors, and the built-in help() function can actually read and display.

Writing a genuinely clear docstring for every meaningful function is a real hallmark of professional, well-documented Python code, and this topic shows you exactly how to write one properly.

![A Docstring, a description built into the function, readable by help and tools, not just comments](images/python-docstrings/1786099213103-691047991.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A new developer joining a team encountered a function called calculate_shipping(weight, zone) with no genuine documentation at all, and had to actually read through the entire function's code just to understand what values it expected and what it returned. If the function had included a clear docstring explaining its parameters and return value, the new developer could have simply called help(calculate_shipping) and understood it in seconds, without reading a single line of the actual implementation.

### 1.2 The business problem

> **The business problem**
>
> Without documentation built directly into a function, understanding what it does, what it expects, and what it returns requires genuinely reading and interpreting its entire implementation, a real waste of time for anyone else using it.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A docstring gives a function genuine, built-in documentation that tools like help() can read directly, exactly what would have saved the new developer real time in this topic's real-life example.

---

## 2. Core Concepts

### 2.1 A docstring is the function's very first line

A docstring is a triple-quoted string, exactly Module 2's syntax, placed as the genuinely first line inside a function's indented block, immediately after the def line.

### 2.2 Accessible through help() and __doc__

Calling help(function_name) displays a function's docstring directly, and function_name.__doc__ gives you the raw docstring text as a genuine, usable string value.

### 2.3 A good docstring describes purpose, parameters, and return

A genuinely well-written docstring briefly explains what the function does, what each parameter represents, and what it returns, exactly the missing documentation in this topic's real-life example.

### 2.4 Docstrings versus regular comments

Unlike Module 1's plain comments, which Python tools completely ignore, a docstring is a genuine, readable part of the function object itself, accessible programmatically by any tool that inspects it.

| Feature | Regular Comment | Docstring |
|---|---|---|
| Readable by help() | No | Yes |
| Accessible via .__doc__ | No | Yes |
| Placement | Anywhere | The function's first line |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a good docstring**
>
> Write your function's def line and open its indented block.As the genuinely first line, write a triple-quoted string briefly describing what it does.Mention each parameter's purpose and what the function genuinely returns.Anyone can now call help(your_function) to read this documentation directly.

![A regular comment ignored entirely by Python tools, versus a docstring readable by help, IDEs, and documentation tools](images/python-docstrings/1786099215376-693386515.png)

---

## 4. Architecture & System Design

### 4.1 Docstrings as living documentation

A docstring lives directly inside the function it documents, genuinely reducing the risk of documentation drifting out of sync with the actual code, compared to separate documentation kept in an entirely different file.

---

## 5. Examples

### 5.1 A simple example

A one-line docstring on a simple function, viewed with help().

### 5.2 A slightly bigger example

The shipping calculation function from this topic's real-life example, given a genuinely complete docstring.

### 5.3 A real-world production example

> **Real-world production example**
>
> Popular Python libraries like requests and pandas rely almost entirely on well-written docstrings for their documentation, with tools automatically generating readable online documentation websites directly from those very docstrings written inside the actual source code.

---

## 6. Code Implementation

Here is the shipping calculation function from this topic, given a genuinely complete docstring.

```python
def calculate_shipping(weight, zone):
    """
    Calculate the shipping cost for a package.

    Parameters:
        weight (float): The package weight in kilograms.
        zone (str): The delivery zone, either "local" or "national".

    Returns:
        float: The calculated shipping cost in rupees.
    """
    base_rate = 20 if zone == "local" else 50
    return base_rate + (weight * 10)

print(calculate_shipping(2.5, "national"))
help(calculate_shipping)
```

---

## 7. Libraries & Ecosystem

- The built-in help() function, which reads and displays a docstring directly.
- The __doc__ attribute, giving you programmatic access to a function's raw docstring text.
- Sphinx, a popular tool that automatically generates full documentation websites directly from well-written docstrings.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lives directly inside the function, genuinely reducing the risk of outdated, disconnected documentation.
- Accessible programmatically through help() and .__doc__, exactly what a plain comment cannot offer.
- Widely recognized, professional standard across the entire Python ecosystem.

### 8.2 Limitations

- A docstring that is never actually updated when the function's behavior changes becomes genuinely misleading.
- Writing a genuinely thorough docstring for every single small function can feel like real overhead for a quick script.

### 8.3 Alternatives to consider

For a genuinely small, throwaway script where documentation is unlikely to matter, a brief comment, from Module 1, may be sufficient, reserve full docstrings for functions genuinely meant to be reused or shared.

---

## 9. Best Practices

- Write a docstring for every function genuinely meant to be reused, shared, or maintained over time.
- Keep a docstring updated whenever the function's actual behavior, parameters, or return value change.
- Follow a consistent docstring style throughout a project, exactly the parameters-and-returns format shown in this topic.

---

## 10. Real Company Usage

Popular open-source libraries, exactly this topic's production example, rely almost entirely on well-maintained docstrings for their entire public documentation.

Companies with genuinely large, shared codebases commonly require a docstring on every public function as part of their code review standards.

New developer onboarding at most companies relies heavily on reading existing docstrings to understand an unfamiliar codebase quickly, exactly this topic's real-life example.

---

## 11. Hands-on Project

Let us build a small program with two well-documented functions, each with a genuinely complete, professional docstring.

```python
def calculate_bmi(weight_kg, height_m):
    """
    Calculate Body Mass Index (BMI).

    Parameters:
        weight_kg (float): Weight in kilograms.
        height_m (float): Height in meters.

    Returns:
        float: The calculated BMI value, rounded to two decimal places.
    """
    bmi = weight_kg / (height_m ** 2)
    return round(bmi, 2)

def classify_bmi(bmi):
    """
    Classify a BMI value into a category.

    Parameters:
        bmi (float): The BMI value to classify.

    Returns:
        str: One of "Underweight", "Normal", "Overweight", or "Obese".
    """
    if bmi < 18.5:
        return "Underweight"
    elif bmi < 25:
        return "Normal"
    elif bmi < 30:
        return "Overweight"
    else:
        return "Obese"

my_bmi = calculate_bmi(70, 1.75)
category = classify_bmi(my_bmi)
print(f"BMI: {my_bmi}, Category: {category}")

help(calculate_bmi)
```

Run this program, and try calling help(classify_bmi) too, you will see Python display each function's docstring directly, exactly the kind of genuinely useful, built-in documentation this topic's pattern provides, with zero need to read either function's actual implementation to understand how to use it.

---

## 12. Production Tips & Debugging

- Write a docstring as the very first line inside every function meant to be reused or shared with others.
- Keep it genuinely updated whenever the function's actual parameters or behavior change.
- Use help(function_name) whenever exploring an unfamiliar function, exactly the fast, built-in way to understand it.

> **Common mistake**
>
> Writing a docstring once and never updating it after later changing what the function actually does or returns, leaving anyone who reads it, including help(), with genuinely outdated, misleading information about the function's real current behavior.

---

## 13. Summary

A docstring gives a function genuine, built-in documentation that tools like help() can read directly, exactly what would have saved the new developer real time in this topic's real-life example.

- It is a triple-quoted string as the function's very first line, accessible through help() and .__doc__.
- A good docstring describes purpose, parameters, and return value clearly.
- The next topic covers variable scope and the LEGB rule, explaining exactly where a variable is genuinely visible and accessible within your program.
