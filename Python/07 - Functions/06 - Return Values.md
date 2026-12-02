# Return Values

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-return-values

Every function in this module so far has used print() to show its result directly. This topic covers something genuinely more powerful, return, which sends an actual value back to whatever called the function, letting that value be stored, combined with other data, or used in further calculations.

This is a genuinely crucial distinction, printing shows something to a human, returning gives your program itself a real value to work with, and nearly every useful function you write from here on will use return rather than print().

![return, sends a real value back to the caller, different from just printing](images/python-return-values/1786099155888-883541883.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer wrote a function that printed a calculated tax amount directly, but then genuinely needed to use that tax amount in a later calculation elsewhere in the program, and had no way to actually get it back, printing had only shown it on screen, not given the program a usable value. Rewriting the function to return tax_amount instead of printing it let the caller store the actual result in a variable and use it in further calculations, exactly what printing alone could never provide.

### 1.2 The business problem

> **The business problem**
>
> A function that only prints its result is genuinely a dead end, the value shown on screen cannot be stored, combined with other data, or used anywhere else in the program.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> return sends an actual, usable value back to whatever called the function, exactly the tax amount fix in this topic's real-life example, letting that result be stored and used further, unlike print() alone.

---

## 2. Core Concepts

### 2.1 return sends a value back

The return keyword, followed by a value or expression, immediately ends the function and sends that value back to wherever the function was genuinely called from.

### 2.2 Capturing a returned value

You capture a function's returned value by assigning the call itself to a variable, like result = calculate_tax(500), letting you use that real value anywhere afterward.

### 2.3 A function with no return gives None

A function with no return statement at all, exactly Module 2's None from earlier in this course, automatically returns None, worth remembering if you accidentally try to use a print()-only function's "result."

### 2.4 return immediately ends the function

The moment Python reaches a return statement, the function stops running entirely, exactly like break stops a loop, any code after it in that same function never runs.

| Approach | Result |
|---|---|
| print(value) | Shows the value on screen, gives no usable result back |
| return value | Sends the value back, usable by the caller directly |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using return correctly**
>
> Calculate or determine the value your function should genuinely produce.Write return, followed by that value or expression.When calling the function, assign the call to a variable to capture the returned value.Use that variable anywhere afterward, exactly like any other real value.

![A function computing a result, return sending it back, the caller storing or using it](images/python-return-values/1786099159266-808542978.png)

---

## 4. Architecture & System Design

### 4.1 return as the foundation of composable functions

Functions that return real values can be genuinely combined and chained together, one function's returned result feeding directly into another, exactly the composable building-block design that real, professional Python programs are built from.

---

## 5. Examples

### 5.1 A simple example

A function returning the square of a number, captured and used in a further calculation.

### 5.2 A slightly bigger example

The tax calculation fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A function validating a user's email format returns True or False rather than printing anything at all, letting the calling code decide exactly what to do with that result, show an error, proceed with registration, or log the attempt, exactly the flexible, composable design return values enable.

---

## 6. Code Implementation

Here is the tax calculation fix from this topic, worked out fully in code.

```python
def calculate_tax(amount):
    tax_rate = 0.05
    tax_amount = amount * tax_rate
    return tax_amount

order_amount = 1200
tax = calculate_tax(order_amount)
total = order_amount + tax

print(f"Order: Rs. {order_amount}")
print(f"Tax: Rs. {round(tax, 2)}")
print(f"Total: Rs. {round(total, 2)}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, return is a core built-in Python keyword.
- Nearly every built-in function you have already used, like len(), sum(), and round(), returns a value rather than printing directly.
- Multiple return values, using a comma-separated tuple, a genuinely convenient pattern covered in Module 9.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives the caller a genuinely usable result, exactly the tax calculation fix in this topic's real-life example.
- Lets functions be combined and chained together, one's result feeding into another.
- Keeps a function's core logic separate from how its result is actually displayed or used.

### 8.2 Limitations

- A function returning nothing at all silently gives None, a genuinely common source of confusion for beginners.
- Code after a return statement within the same function never runs, a real detail worth remembering.

### 8.3 Alternatives to consider

For a function whose entire purpose genuinely is to display something directly to the user, like this course's earlier greeting examples, print() alone remains the right, appropriate choice, not every function needs to return a value.

---

## 9. Best Practices

- Use return for any function whose result genuinely needs to be used further in the program, not just displayed.
- Avoid mixing print() and return for the same core result, choose one clear responsibility per function.
- Capture a function's returned value in a clearly named variable, making its purpose genuinely obvious to a reader.

---

## 10. Real Company Usage

Validation functions across nearly every real application, exactly this topic's email validation example, return True or False, letting the calling code decide what to do with that result.

Calculation and business logic functions throughout real financial and e-commerce systems return their results specifically so they can be used in further calculations, exactly this topic's tax example.

Well-designed professional codebases keep a clear, consistent distinction between functions that return values for further use and functions that exist purely to display something.

---

## 11. Hands-on Project

Let us build a small program with several functions that return values and work together, exactly the composable, chained function design this topic establishes.

```python
def calculate_subtotal(price, quantity):
    return price * quantity

def calculate_discount(subtotal, discount_percent):
    return subtotal * (discount_percent / 100)

def calculate_final_total(subtotal, discount):
    return subtotal - discount

price = 250
quantity = 4
discount_percent = 10

subtotal = calculate_subtotal(price, quantity)
discount = calculate_discount(subtotal, discount_percent)
final_total = calculate_final_total(subtotal, discount)

print(f"Subtotal: Rs. {subtotal}")
print(f"Discount: Rs. {discount}")
print(f"Final total: Rs. {final_total}")
```

Run this program and notice how each function's returned value feeds directly into the next calculation, exactly the composable, building-block design return values genuinely make possible, with no function needing to know how its result will eventually be used.

---

## 12. Production Tips & Debugging

- If a variable holding a function's "result" turns out to be None, check whether that function actually has a return statement at all.
- Remember any code written after a return statement within the same function never runs, a genuine, common source of confusion.
- Keep each function's responsibility clear, either it returns a value for further use, or it displays something directly, rarely both at once.

> **Common mistake**
>
> Writing a function that prints its result instead of returning it, then trying to use that function's call directly in a calculation, like total = calculate_tax(500) + 100, and getting a confusing TypeError since the function actually returned None, not the printed value the developer visually saw on screen.

---

## 13. Summary

return sends an actual, usable value back to whatever called the function, exactly the tax amount fix in this topic's real-life example, letting that result be stored and used further, unlike print() alone.

- A function with no return statement automatically returns None, a genuinely common source of confusion.
- Functions that return values can be combined and chained together, exactly the composable design this course builds toward.
- The next topic covers docstrings, a formal, standard way to document exactly what a function does, its parameters, and what it returns.
