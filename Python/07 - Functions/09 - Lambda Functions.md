# Lambda Functions

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-lambda-functions

Every function in this module so far has used def, a genuinely named, multi-line definition. This topic covers lambda, a way to write a genuinely small, unnamed function in a single line, perfect for a quick piece of logic you need only briefly, often as an argument to another function.

You briefly saw a preview of this back in Module 6's enumerate and zip topic. This topic covers lambda functions properly, including exactly when they genuinely help and when a full def function remains the better choice.

![A Lambda, a small unnamed function in one line, for a quick throwaway piece of logic](images/python-lambda-functions/1786100373976-351135061.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to sort a list of products by price, a genuinely simple, one-time sorting rule that did not deserve an entire separate, named function definition just for this one use. Writing sorted(products, key=lambda p: p["price"]) expressed the exact sorting logic directly inline, right where it was genuinely needed, without cluttering the rest of the program with a small function that would only ever be used once.

### 1.2 The business problem

> **The business problem**
>
> Writing a full, named function with def for a genuinely tiny, one-time piece of logic, used only once as an argument to another function, adds real, unnecessary ceremony for something so small.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A lambda function lets you write a genuinely small, unnamed function in one line, exactly the sorting key in this topic's real-life example, without the ceremony of a full, separately named def function.

---

## 2. Core Concepts

### 2.1 The lambda syntax

lambda arguments: expression defines an unnamed function taking those arguments and returning the result of that single expression, with no explicit return keyword needed at all.

### 2.2 A lambda always returns exactly one expression

Unlike a full def function, a lambda can only contain one single expression, genuinely no multi-line logic, loops, or several statements are possible inside it.

### 2.3 Used most commonly as an argument to another function

A lambda is most commonly passed directly as an argument to another function, exactly this topic's sorted() key example, rather than assigned to a variable and reused repeatedly.

### 2.4 lambda versus def

A lambda genuinely suits a small, one-time, single-expression need, while a full def function remains the right choice for anything reused, multi-line, or genuinely needing a docstring from the previous topic.

| Style | Best Fit |
|---|---|
| def, from earlier in this module | A named, reusable, potentially multi-line function |
| lambda, this topic | A small, one-time, single-expression function |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing and using a lambda**
>
> Identify a genuinely small, one-time piece of logic needed as an argument to another function.Write lambda, its arguments, a colon, and the single expression to evaluate.Pass it directly where it is needed, like sorted()'s key parameter.Fall back to a full def function if the logic genuinely grows beyond one simple expression.

![A full def function, named and multi-line, versus a lambda, anonymous, one line, used immediately](images/python-lambda-functions/1786100376495-907595232.png)

---

## 4. Architecture & System Design

### 4.1 lambda for inline, throwaway logic

lambda genuinely shines specifically as an inline argument to functions like sorted(), filter(), and map(), covered in Module 21, where a tiny, one-time piece of logic is needed right at the call site itself.

---

## 5. Examples

### 5.1 A simple example

A lambda that doubles a number, called directly.

### 5.2 A slightly bigger example

The product sorting example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A dashboard displaying a list of tasks commonly uses a lambda directly inside sorted() to order tasks by their due date, priority, or another single field, exactly this topic's sorting pattern, without ever needing a separately named function just for that one specific sort.

---

## 6. Code Implementation

Here is the product sorting example from this topic, worked out fully in code.

```python
products = [
    {"name": "Laptop", "price": 55000},
    {"name": "Mouse", "price": 500},
    {"name": "Keyboard", "price": 1200},
]

sorted_by_price = sorted(products, key=lambda p: p["price"])

for product in sorted_by_price:
    print(f"{product['name']}: Rs. {product['price']}")

double = lambda x: x * 2
print(double(5))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, lambda is a core built-in Python keyword.
- sorted(), the built-in function whose key parameter commonly pairs with a lambda.
- map() and filter(), covered fully in Module 21, both frequently used together with lambda functions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely concise for a small, one-time piece of logic, exactly this topic's sorting key example.
- Avoids cluttering a program with tiny, separately named functions used only once.
- Reads directly inline, right where the logic is genuinely needed, improving local readability.

### 8.2 Limitations

- Limited to exactly one single expression, genuinely unsuited to anything requiring multiple statements or a loop.
- Cannot have a docstring, from the previous topic, making it genuinely unsuited to anything needing real documentation.

### 8.3 Alternatives to consider

For any logic genuinely reused in more than one place, or complex enough to need multiple lines, a full def function, from earlier in this module, remains the clearer, more appropriate choice over a lambda.

---

## 9. Best Practices

- Reserve lambda specifically for a genuinely small, one-time, single-expression need.
- Switch to a full def function the moment the logic grows beyond one simple expression.
- Avoid assigning a lambda to a variable purely to reuse it repeatedly, a named def function is genuinely clearer for that.

---

## 10. Real Company Usage

Dashboard and reporting tools, exactly this topic's production example, use lambda functions constantly as inline sorting keys for displaying ordered data.

Data processing scripts commonly use lambda together with map() and filter(), covered in Module 21, for quick, inline data transformations.

Code review at professional companies generally welcomes a well-used lambda for a genuinely simple case, while recommending a full def function once the logic grows even slightly more complex.

---

## 11. Hands-on Project

Let us build a small program filtering and sorting a list of employees, using lambda functions for both operations cleanly.

```python
employees = [
    {"name": "Aarav", "salary": 45000, "department": "Sales"},
    {"name": "Priya", "salary": 62000, "department": "Engineering"},
    {"name": "Rohan", "salary": 38000, "department": "Sales"},
    {"name": "Sneha", "salary": 71000, "department": "Engineering"},
]

sales_team = list(filter(lambda e: e["department"] == "Sales", employees))
sorted_by_salary = sorted(employees, key=lambda e: e["salary"], reverse=True)

print("Sales team:")
for emp in sales_team:
    print(f"  {emp['name']}: Rs. {emp['salary']}")

print("\nAll employees, highest salary first:")
for emp in sorted_by_salary:
    print(f"  {emp['name']}: Rs. {emp['salary']}")
```

This program previews filter(), covered fully in Module 21, but you can already see two separate lambda functions doing exactly their job, one filtering employees by department, the other providing a sorting key by salary, each genuinely small enough to not deserve a full, separately named function.

---

## 12. Production Tips & Debugging

- Keep a lambda genuinely simple, if it starts feeling hard to read on one line, switch to a full def function.
- Use a lambda specifically as an inline argument, not assigned to a variable for repeated, general reuse.
- Remember a lambda has no docstring, from the previous topic, reserve real documentation for full def functions.

> **Common mistake**
>
> Trying to squeeze genuinely complex, multi-step logic into a single lambda expression, producing a line that is technically valid but genuinely hard for anyone, including the original author later, to read and understand at a glance.

---

## 13. Summary

A lambda function lets you write a genuinely small, unnamed function in one line, exactly the sorting key in this topic's real-life example, without the ceremony of a full, separately named def function.

- lambda arguments: expression defines it, limited to exactly one single expression.
- It suits a small, one-time need, most commonly as an inline argument to another function like sorted().
- The final topic in this module covers recursion, a genuinely different technique where a function calls itself to solve a problem.
