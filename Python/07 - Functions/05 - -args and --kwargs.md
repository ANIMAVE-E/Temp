# *args and **kwargs

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-args-and-kwargs

Every function so far in this module has needed a genuinely fixed, known number of parameters. *args and **kwargs remove that restriction entirely, letting a function accept any number of positional arguments, or any number of keyword arguments, without needing to know in advance exactly how many there will be.

This is exactly what you have been using without realizing it, print() itself accepts any number of values precisely because of this exact mechanism.

![args and kwargs, accept any number of arguments, positional and keyword, both flexible](images/python-args-and-kwargs/1786099096409-331966908.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer wanted a function that could sum any number of grocery item prices, sometimes 3 items, sometimes 8, with no way to know the exact count in advance when writing the function. Writing def sum_prices(*prices): let the function accept genuinely any number of positional arguments, sum_prices(50, 120) and sum_prices(50, 120, 30, 15, 200) both working correctly with the exact same function definition.

### 1.2 The business problem

> **The business problem**
>
> A function with a fixed number of parameters genuinely cannot handle a situation where the number of real inputs varies from one call to the next, forcing an awkward workaround like passing in a list every time instead.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> *args and **kwargs let a function accept a genuinely flexible number of positional or keyword arguments, exactly the varying grocery item count in this topic's real-life example, with no fixed limit set in advance.

---

## 2. Core Concepts

### 2.1 *args, any number of positional arguments

*args collects any number of positional arguments into a tuple, covered fully in the next module, letting the function loop over them regardless of exactly how many were genuinely passed in.

### 2.2 **kwargs, any number of keyword arguments

**kwargs collects any number of keyword arguments into a dictionary, covered fully in Module 10, letting the function access each one by the name it was genuinely passed with.

### 2.3 The names args and kwargs are just convention

The actual names args and kwargs are not required by Python itself, only the * and ** symbols genuinely matter, but using these exact names is such a strong, widely followed convention that deviating from it is genuinely confusing.

### 2.4 Combining regular parameters with *args and **kwargs

A function can mix regular, required parameters with *args and **kwargs together, in the specific order regular parameters, then *args, then **kwargs, a genuine, real Python rule.

| Symbol | Collects |
|---|---|
| *args | Any number of positional arguments, into a tuple |
| **kwargs | Any number of keyword arguments, into a dictionary |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using args and kwargs**
>
> Add *args to a function's parameters to accept any number of positional values.Add **kwargs to accept any number of keyword values.Loop over args, or iterate kwargs, inside the function to process whatever was genuinely passed in.Call the function with however many arguments the situation genuinely requires.

![*args collecting any number of positional values, **kwargs collecting any number of keyword values](images/python-args-and-kwargs/1786099098836-422637092.png)

---

## 4. Architecture & System Design

### 4.1 Where args and kwargs genuinely appear

*args and **kwargs appear constantly in genuinely flexible, general-purpose functions and libraries, exactly like the built-in print() function itself, which needs to accept any number of values to print at once.

---

## 5. Examples

### 5.1 A simple example

A function using *args to sum any number of numbers.

### 5.2 A slightly bigger example

The grocery price summing example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A logging wrapper function used throughout a real application uses **kwargs to accept and forward any additional, genuinely optional context, like a user ID or a request ID, to the underlying logging system, without needing to know in advance every single possible piece of context a caller might want to include.

---

## 6. Code Implementation

Here is the grocery price summing example from this topic, worked out fully in code.

```python
def sum_prices(*prices):
    total = sum(prices)
    print(f"Items: {prices}")
    print(f"Total: Rs. {total}")

sum_prices(50, 120)
sum_prices(50, 120, 30, 15, 200)

def print_user_info(**kwargs):
    for key, value in kwargs.items():
        print(f"{key}: {value}")

print_user_info(name="Priya", age=28, city="Mumbai")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, *args and **kwargs are core built-in Python syntax.
- Tuples, covered fully in Module 9, the exact data structure *args collects positional arguments into.
- Dictionaries, covered fully in Module 10, the exact data structure **kwargs collects keyword arguments into.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles a genuinely variable, unknown number of arguments cleanly, exactly this topic's grocery example.
- Powers genuinely flexible, general-purpose functions and libraries used throughout the Python ecosystem.
- Lets a function forward arguments it does not need to know about directly to another function.

### 8.2 Limitations

- Overusing *args and **kwargs can make a function's actual expected inputs genuinely unclear from its definition alone.
- Genuinely harder to document and provide clear error messages for compared to explicit, named parameters.

### 8.3 Alternatives to consider

For a function with a genuinely known, fixed set of parameters, explicit named parameters, from earlier in this module, remain clearer and easier to understand than *args or **kwargs.

---

## 9. Best Practices

- Use *args and **kwargs specifically when the number of arguments is genuinely unknown or variable.
- Prefer explicit, named parameters whenever the function's inputs are genuinely known and fixed.
- Document what *args and **kwargs are expected to contain, since their names alone do not convey that.

---

## 10. Real Company Usage

Logging and monitoring wrapper functions, exactly this topic's production example, use **kwargs extensively to forward flexible, optional context without needing rigid, predefined parameters.

Decorator functions, covered in Module 20, rely heavily on *args and **kwargs to wrap and forward calls to genuinely any function, regardless of that function's specific parameters.

Framework and library authors use *args and **kwargs constantly to build genuinely flexible, general-purpose tools that other developers can use with a wide variety of inputs.

---

## 11. Hands-on Project

Let us build a small program generating a flexible product description, using both *args for tags and **kwargs for optional specifications together.

```python
def describe_product(name, *tags, **specs):
    print(f"Product: {name}")
    if tags:
        print(f"Tags: {', '.join(tags)}")
    if specs:
        print("Specifications:")
        for key, value in specs.items():
            print(f"  {key}: {value}")
    print("-" * 30)

describe_product("Laptop", "electronics", "premium", ram="16GB", storage="512GB SSD")
describe_product("Notebook", "stationery", pages=200)
describe_product("Water Bottle")
```

Run this program and notice how the exact same function definition gracefully handles three genuinely different calls, with a varying number of tags and specifications each time, exactly the flexible, adaptable behavior *args and **kwargs together make possible.

---

## 12. Production Tips & Debugging

- Remember the required order, regular parameters, then *args, then **kwargs, when combining them in one function.
- Print args and kwargs directly inside the function while debugging, confirming exactly what was genuinely passed in.
- Document expected contents clearly, since *args and **kwargs alone give a reader no information about what they should contain.

> **Common mistake**
>
> Writing a function's parameters in the wrong order, like def my_func(**kwargs, *args):, which Python immediately rejects with a SyntaxError, since *args must always come before **kwargs, matching the required, genuine ordering rule.

---

## 13. Summary

*args and **kwargs let a function accept a genuinely flexible number of positional or keyword arguments, exactly the varying grocery item count in this topic's real-life example, with no fixed limit set in advance.

- *args collects positional arguments into a tuple, **kwargs collects keyword arguments into a dictionary.
- They power the genuinely flexible functions and libraries used constantly throughout the Python ecosystem.
- The next topic covers return values, letting a function send a genuine result back to whatever called it, rather than only printing directly.
