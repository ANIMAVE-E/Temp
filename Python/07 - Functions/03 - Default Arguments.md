# Default Arguments

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-default-arguments

The previous topic's functions required every single parameter to be filled in with an argument on every call. Default arguments let a parameter genuinely fall back to a sensible value when the caller does not provide one, making that specific parameter optional.

This is genuinely useful for a parameter that has one sensible value most of the time, but occasionally needs to be different, avoiding forcing every single caller to specify it explicitly.

![Default Arguments, a fallback value if none is given, making some parameters genuinely optional](images/python-default-arguments/1786098984634-314997360.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A restaurant's bill calculator function needed a tax rate parameter, but the tax rate was genuinely the same 5 percent for the overwhelming majority of orders, with only occasional special cases needing something different. Writing def calculate_bill(food_cost, tax_rate=0.05): let most calls simply omit the tax rate entirely, calculate_bill(500), while still allowing a specific call to override it when genuinely needed, calculate_bill(500, tax_rate=0.08).

### 1.2 The business problem

> **The business problem**
>
> Forcing every single caller of a function to specify a parameter that almost always has the exact same, sensible value is genuinely repetitive and adds unnecessary friction to using that function.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Default arguments let a parameter fall back to a sensible value when the caller does not provide one, exactly the tax rate in this topic's restaurant bill example, while still allowing it to be overridden when genuinely needed.

---

## 2. Core Concepts

### 2.1 Setting a default value

Writing parameter=value directly in the function definition, like tax_rate=0.05, gives that parameter a default it falls back to whenever the caller does not provide their own value.

### 2.2 Omitting an argument uses the default

Calling the function without that specific argument, exactly calculate_bill(500) in this topic's example, automatically uses the parameter's default value instead.

### 2.3 Overriding the default

Passing a genuine value for that parameter anyway, exactly calculate_bill(500, tax_rate=0.08), overrides the default entirely for that specific call.

### 2.4 Default parameters must come after non-default ones

Python requires every parameter with a default value to come after every parameter without one in the function's definition, a genuine syntax rule worth remembering.

| Call | tax_rate Used |
|---|---|
| calculate_bill(500) | 0.05, the default |
| calculate_bill(500, tax_rate=0.08) | 0.08, explicitly overridden |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using default arguments**
>
> Identify a parameter that genuinely has one sensible, common value most of the time.Write parameter=default_value directly in the function's definition.Callers can omit that argument entirely to use the default.Callers can still provide their own value whenever the default genuinely does not apply.

![An argument provided being used, no argument provided falling back to the default value instead](images/python-default-arguments/1786098987222-723166879.png)

---

## 4. Architecture & System Design

### 4.1 Default arguments as sensible, built-in assumptions

A well-chosen default argument encodes a genuine, sensible assumption directly into the function itself, reducing how much every single caller needs to know or specify to use it correctly.

---

## 5. Examples

### 5.1 A simple example

A greeting function with a default language of "English", overridable when needed.

### 5.2 A slightly bigger example

The restaurant bill tax rate example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A logging function used throughout a real application commonly has a default log level of "INFO", letting most calls simply log a message without specifying a level at all, while still allowing a genuinely critical error to explicitly override it to "ERROR" when needed.

---

## 6. Code Implementation

Here is the restaurant bill tax rate example from this topic, worked out fully in code.

```python
def calculate_bill(food_cost, tax_rate=0.05):
    tax = food_cost * tax_rate
    total = food_cost + tax
    print(f"Food: Rs. {food_cost}, Tax: Rs. {round(tax, 2)}, Total: Rs. {round(total, 2)}")

calculate_bill(500)
calculate_bill(500, tax_rate=0.08)
calculate_bill(food_cost=1000, tax_rate=0.12)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, default arguments are core built-in Python syntax.
- Keyword arguments, covered in the next topic, often used together with default arguments for genuinely clear function calls.
- *args and **kwargs, covered soon in this module, for handling a genuinely variable number of arguments beyond fixed defaults.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes genuine repetition for callers who almost always want the same, sensible value.
- Still allows full flexibility for the genuinely rare case needing something different.
- Makes a function's most common usage noticeably shorter and cleaner to write.

### 8.2 Limitations

- A mutable default argument, like an empty list, has a genuinely surprising, well-known pitfall worth learning carefully.
- Too many default parameters can sometimes hide what a function actually needs to work correctly.

### 8.3 Alternatives to consider

For a parameter that should genuinely always be provided explicitly, with no sensible universal default, simply leave it as a required parameter, from the previous topic, rather than forcing an arbitrary default value.

---

## 9. Best Practices

- Choose a default value that genuinely represents the most common, sensible case for that parameter.
- Avoid using a mutable object, like an empty list, directly as a default value, a genuinely well-known Python pitfall.
- Place every default parameter after every required one in the function's definition, following Python's ordering rule.

---

## 10. Real Company Usage

Logging and configuration functions across nearly every real application, exactly this topic's production example, rely heavily on default arguments for their most common, everyday case.

Library and framework authors design their functions' default arguments especially carefully, since those defaults directly shape how easy the library genuinely is for other developers to use correctly.

API client libraries commonly default parameters like timeout duration or retry count to sensible values, letting most calls omit them entirely while still allowing genuine customization.

---

## 11. Hands-on Project

Let us build a small program generating a personalized email subject line, using default arguments for the parts that are genuinely the same most of the time.

```python
def generate_email_subject(customer_name, order_status="confirmed", store_name="TechMart"):
    subject = f"{store_name}: Your order for {customer_name} has been {order_status}"
    print(subject)

generate_email_subject("Priya")
generate_email_subject("Rohan", order_status="shipped")
generate_email_subject("Ananya", order_status="delivered", store_name="TechMart Express")
```

Run this program and notice how the first call needs only the genuinely required customer name, relying entirely on sensible defaults for the rest, while later calls override exactly the specific parts that genuinely need to differ, exactly the flexibility default arguments this topic's pattern provides.

---

## 12. Production Tips & Debugging

- Never use a mutable object like [] or {} directly as a default argument value, use None and create the actual mutable object inside the function instead.
- Choose default values that genuinely represent the most common real-world case for that parameter.
- Document unusual or non-obvious default values clearly, exactly Module 4's docstring guidance covered soon in this module.

> **Common mistake**
>
> Using a mutable default like def add_item(item, cart=[]):, not realizing that same single list object is genuinely shared and reused across every single call that omits the cart argument, silently accumulating items across completely unrelated calls instead of starting fresh each time.

---

## 13. Summary

Default arguments let a parameter fall back to a sensible value when the caller does not provide one, exactly the tax rate in this topic's restaurant bill example, while still allowing it to be overridden when genuinely needed.

- A parameter=value pattern in the function definition sets its default, callers can omit or override it freely.
- Never use a mutable object directly as a default value, a genuinely well-known Python pitfall.
- The next topic covers keyword arguments, letting you pass arguments by name rather than strict position, for genuinely clearer function calls.
