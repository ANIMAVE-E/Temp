# Parameters and Arguments

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-parameters-and-arguments

The previous topic's functions always did the exact same thing every time they were called. Parameters and arguments change that entirely, letting a function accept genuinely different input each time, making it flexible enough to handle a real range of situations rather than just one fixed case.

This topic also clarifies a distinction many beginners blur together, parameters and arguments are related but genuinely different terms, and knowing the difference helps you read Python documentation and error messages far more confidently.

![Parameters, placeholders a function expects, arguments, the real values you pass in](images/python-parameters-and-arguments/1786098928437-338728920.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> The previous topic's greet_customer() function always printed the exact same generic message, unable to greet a specific customer by their actual name. Rewriting it as def greet_customer(name): let it accept a genuinely different name every single time it was called, greet_customer("Priya") and greet_customer("Rohan") each producing a personalized message from the exact same function.

### 1.2 The business problem

> **The business problem**
>
> A function that always does the exact same thing, with no way to accept different input, is genuinely limited, forcing you to write a nearly identical, separate function for every slightly different situation.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Parameters let a function accept genuinely different input each time it is called, exactly the personalized greeting in this topic's real-life example, making one function flexible enough to handle many different situations.

---

## 2. Core Concepts

### 2.1 A parameter is a placeholder

A parameter, written inside the parentheses when you define a function, like name in def greet_customer(name):, is a placeholder name for whatever value will genuinely be passed in later.

### 2.2 An argument is the real value

An argument is the actual, real value you pass in when calling the function, like "Priya" in greet_customer("Priya"), filling in the parameter's placeholder for that specific call.

### 2.3 A function can accept several parameters

You can define several parameters separated by commas, like def calculate_total(price, quantity):, letting a function accept genuinely several pieces of related input at once.

### 2.4 Arguments are matched by position by default

By default, arguments are matched to parameters strictly by their position, the first argument fills the first parameter, and so on, an important detail this course revisits with keyword arguments soon.

| Term | Where It Appears |
|---|---|
| Parameter | In the function definition, a placeholder name |
| Argument | In the function call, the actual real value |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, defining and calling a function with parameters**
>
> Write def, the function name, and one or more parameter names inside the parentheses.Use those parameter names directly inside the function's code, exactly like any other variable.When calling the function, pass in the real arguments, matched by position.Python runs the function with the parameters genuinely holding those specific argument values.

![A function defined with a name parameter, called with Priya as the actual argument](images/python-parameters-and-arguments/1786098932021-520227481.png)

---

## 4. Architecture & System Design

### 4.1 Parameters as a function's real interface

A function's parameters genuinely define its interface, exactly what information it needs to do its job, making a well-chosen set of parameters just as important to a function's design as the code inside it.

---

## 5. Examples

### 5.1 A simple example

A function accepting a single number parameter and printing its square.

### 5.2 A slightly bigger example

The personalized greeting from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A shipping cost calculator function accepts weight and destination as parameters, letting the exact same function correctly calculate a genuinely different shipping cost for every single order, based on that order's own specific weight and destination.

---

## 6. Code Implementation

Here is the personalized greeting example from this topic, worked out fully in code.

```python
def greet_customer(name):
    print(f"Hello, {name}! Welcome to our store.")

greet_customer("Priya")
greet_customer("Rohan")

def calculate_total(price, quantity):
    total = price * quantity
    print(f"Total for {quantity} items at Rs. {price} each: Rs. {total}")

calculate_total(150, 3)
calculate_total(499, 1)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, parameters and arguments are core built-in Python syntax.
- Default arguments, covered in the next topic, which let a parameter have a fallback value if no argument is given.
- Keyword arguments, covered soon in this module, an alternative to strict positional matching.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes one function flexible enough to handle many genuinely different situations, exactly this topic's greeting example.
- Clearly documents exactly what information a function genuinely needs to do its job.
- Removes the need to write nearly identical, separate functions for slightly different inputs.

### 8.2 Limitations

- Too many parameters on one function can make it genuinely hard to remember the correct calling order.
- Strict positional matching, by default, can lead to a genuinely confusing bug if arguments are passed in the wrong order.

### 8.3 Alternatives to consider

For a function with many parameters where call-site clarity genuinely matters, keyword arguments, covered soon in this module, let you name each argument explicitly rather than relying purely on position.

---

## 9. Best Practices

- Give each parameter a genuinely descriptive name, exactly like price and quantity, clearly stating what it represents.
- Keep the number of parameters on one function reasonably small, restructuring if it grows unwieldy.
- Double check argument order carefully when calling a function with several positional parameters.

---

## 10. Real Company Usage

Every real function across a professional codebase relies on well-chosen parameters, exactly this topic's shipping calculator example, to handle a genuine range of real, varying input.

API design across countless real systems is fundamentally about choosing the right parameters for each function or endpoint, directly determining what a caller genuinely needs to provide.

Code review at professional companies commonly flags a function with too many parameters, recommending it be restructured into smaller, more focused functions instead.

---

## 11. Hands-on Project

Let us build a small program with a function calculating a restaurant bill, accepting several parameters to handle genuinely different orders flexibly.

```python
def calculate_bill(food_cost, tax_rate, tip_percentage):
    tax = food_cost * tax_rate
    tip = food_cost * (tip_percentage / 100)
    total = food_cost + tax + tip

    print(f"Food cost: Rs. {food_cost}")
    print(f"Tax: Rs. {round(tax, 2)}")
    print(f"Tip: Rs. {round(tip, 2)}")
    print(f"Total: Rs. {round(total, 2)}")
    print("-" * 30)

calculate_bill(500, 0.05, 10)
calculate_bill(1200, 0.05, 15)
```

Run this program and see how one single, well-designed function correctly calculates a genuinely different total bill for two completely different orders, exactly the flexibility parameters make possible, all without needing to write two separate, nearly identical functions.

---

## 12. Production Tips & Debugging

- Double check the order of arguments matches the order of parameters when calling a function positionally.
- Give parameters names that clearly describe their role, making a function's definition genuinely self-documenting.
- Print parameter values at the start of a function while debugging, confirming they hold exactly what you expect.

> **Common mistake**
>
> Accidentally swapping the order of two arguments, like calling calculate_total(3, 150) instead of calculate_total(150, 3), which runs without any error at all but silently produces a completely wrong total, since Python has no way to know the arguments were meant in a different order.

---

## 13. Summary

Parameters let a function accept genuinely different input each time it is called, exactly the personalized greeting in this topic's real-life example, making one function flexible enough to handle many different situations.

- A parameter is a placeholder in the definition, an argument is the real value passed in when calling.
- Arguments are matched to parameters by position by default, order genuinely matters.
- The next topic covers default arguments, letting a parameter fall back to a sensible value when no argument is genuinely provided for it.
