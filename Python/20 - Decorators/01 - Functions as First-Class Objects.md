# Functions as First-Class Objects

*Python › Decorators*

Source: https://algorithmxlr8.io/languages/python/module-20-decorators/python-functions-as-first-class-objects

Module 19's route_stops(stops) genuinely took a real list as an argument, but could a function itself genuinely be passed as an argument too? A Coimbatore delivery coordinator genuinely hands a driver a route plan, a real, physical piece of paper, and the driver genuinely follows whatever plan they were handed, the coordinator never needed to personally drive the route. In Python, a function is genuinely just another value, exactly like a number or a Module 8 list, it can genuinely be stored in a variable, passed to another function, or returned from one.

This topic covers exactly this idea, functions as first-class objects, the genuine foundation the rest of Module 20's decorators are built directly on top of.

![a function, genuinely just another value like a number or string, stored in a variable, passed around, returned](images/python-functions-as-first-class-objects/1786105953207-573949327.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore delivery coordinator genuinely hands a driver a written route plan rather than personally driving every single route themselves, the plan itself is genuinely a real, self-contained thing that can be handed off, swapped out, or reused. def apply_discount(price, discount_func): genuinely does the same thing, discount_func is a real function handed in as a plain argument, apply_discount never needed to know in advance exactly which discount logic it would actually run.

### 1.2 The business problem

> **The business problem**
>
> A function genuinely hardcoding exactly one fixed behavior inside itself cannot easily be swapped for a genuinely different real behavior without rewriting the function itself each time.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Treating a function as a genuinely plain, first-class value, exactly the coordinator handing off a written route plan, lets one function's real behavior be swapped in and out without ever touching the function that uses it.

---

## 2. Core Concepts

### 2.1 Assigning a function to a variable, genuinely no parentheses

greet = print genuinely assigns the print function itself, not its result, to greet, calling greet("hi") genuinely works exactly like print("hi").

### 2.2 Passing a function as a genuine argument

def apply_discount(price, discount_func): return discount_func(price) genuinely accepts any function at all as discount_func, running whichever one was actually passed in.

### 2.3 Returning a function, genuinely from another function

A function can genuinely return another function as its own result, exactly the next topic's closures build directly on this.

### 2.4 A function stored genuinely in a Module 8 list or Module 10 dictionary

Functions can genuinely live inside a real list or dictionary too, exactly like any other value, a genuinely common pattern for dispatching between several real behaviors.

| Action | Genuine Syntax |
|---|---|
| Store a function in a variable | greet = print, no parentheses |
| Pass a function as an argument | apply_discount(100, my_discount) |
| Return a function | return inner_function, inside an outer one |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what passing a function genuinely does**
>
> Define two separate discount functions, festival_discount and clearance_discount.Call apply_discount(500, festival_discount), the function itself is genuinely passed, not called yet.Inside apply_discount, discount_func(price) genuinely calls whichever function was actually passed.Swap in clearance_discount instead, apply_discount itself genuinely never changes at all.

![apply of func and value, func is genuinely just a real passed-in parameter, calling func of value runs whichever function was genuinely passed](images/python-functions-as-first-class-objects/1786105955126-707587578.png)

---

## 4. Architecture & System Design

### 4.1 Behavior genuinely as a swappable parameter

Treating a function as a genuine, plain value lets real behavior itself become a swappable parameter, exactly the delivery coordinator handing off different real route plans to different drivers, without ever rewriting the coordinator's own role.

---

## 5. Examples

### 5.1 A simple example

Assigning print to a new variable name and calling it, proving a function is genuinely just a value.

### 5.2 A slightly bigger example

apply_discount(price, discount_func) genuinely called twice with two different discount functions passed in.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore delivery coordinator's dispatch script genuinely stores a dictionary of route-planning functions, keyed by real vehicle type, exactly Module 10's dictionaries holding functions as values, picking and calling the correct one at real dispatch time.

---

## 6. Code Implementation

Here is the delivery coordinator's dispatch dictionary from this topic's production example, worked out fully in code.

```python
def bike_route(distance_km):
    return f"Bike route: {distance_km}km, roughly {distance_km * 4} minutes"

def van_route(distance_km):
    return f"Van route: {distance_km}km, roughly {distance_km * 2} minutes"

def truck_route(distance_km):
    return f"Truck route: {distance_km}km, roughly {distance_km * 3} minutes"

route_planners = {
    "bike": bike_route,
    "van": van_route,
    "truck": truck_route,
}

def dispatch(vehicle_type, distance_km):
    planner = route_planners[vehicle_type]
    return planner(distance_km)

print(dispatch("bike", 8))
print(dispatch("van", 25))
print(dispatch("truck", 60))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, treating a function as a plain value is a core built-in Python language feature.
- Module 20's next topic, closures, builds directly on a function genuinely returning another function.
- Module 21's functional programming tools, map(), filter(), and sorted(key=...) all genuinely rely on passing a function as an argument.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets real behavior itself be swapped in and out, exactly this topic's dispatch dictionary, with zero real changes to the calling code.
- Enables genuinely elegant patterns, exactly Module 21's sorted(key=...), that would otherwise need real duplication.
- A genuinely direct foundation for the rest of Module 20's decorators, which are themselves just functions accepting and returning other functions.

### 8.2 Limitations

- Genuinely forgetting the parentheses distinction, greet versus greet(), a real, easy early mistake between the function itself and its result.
- Too many swappable functions passed around without real, clear naming can genuinely make code harder to trace than a simple if/elif chain from Module 5.

### 8.3 Alternatives to consider

For a genuinely fixed, small number of real choices, exactly two or three, Module 5's if/elif remains a perfectly reasonable, simpler real alternative to a dispatch dictionary.

---

## 9. Best Practices

- Give a function genuinely intended to be passed around a clear, descriptive real name, exactly festival_discount, not f1.
- Use a dispatch dictionary, exactly this topic's route_planners, once real choices grow past a handful of if/elif branches.
- Double-check whether a function is genuinely being called, func(), or genuinely just referenced, func, matches the real intent.

---

## 10. Real Company Usage

Event handlers and callback systems at genuinely real companies, a button click, an API webhook, rely entirely on passing a function as a plain, real value, exactly this topic's core idea.

A dispatch dictionary, exactly this topic's route_planners, is a genuinely common real pattern replacing a long, unwieldy if/elif chain in production code.

---

## 11. Hands-on Project

Let us build a small program applying genuinely different tax rules to different Indian states using a dispatch dictionary of functions.

```python
def tamil_nadu_tax(amount):
    return round(amount * 1.05, 2)

def karnataka_tax(amount):
    return round(amount * 1.06, 2)

def kerala_tax(amount):
    return round(amount * 1.07, 2)

state_tax_rules = {
    "Tamil Nadu": tamil_nadu_tax,
    "Karnataka": karnataka_tax,
    "Kerala": kerala_tax,
}

def calculate_final_price(state, amount):
    tax_function = state_tax_rules[state]
    return tax_function(amount)

orders = [("Tamil Nadu", 1000), ("Karnataka", 1500), ("Kerala", 2000)]

for state, amount in orders:
    final = calculate_final_price(state, amount)
    print(f"{state}: Rs {amount} becomes Rs {final} after tax")
```

Run this program and see calculate_final_price() genuinely never needing to know the actual tax logic itself, only which function to call, exactly this topic's core idea of treating behavior as a swappable, plain real value.

---

## 12. Production Tips & Debugging

- A TypeError saying something is not callable genuinely means a function's result was stored instead of the function itself, missing or extra parentheses.
- Use a dispatch dictionary, exactly this topic's state_tax_rules, once real branching logic grows past three or four real choices.
- Print type(my_variable) directly when genuinely unsure whether a variable holds a function or an already-computed real value.

> **Common mistake**
>
> Genuinely writing route_planners = {"bike": bike_route()} with parentheses, storing the result of calling bike_route() immediately rather than the function itself, silently breaking dispatch(), which expects a genuinely callable function as each dictionary value.

---

## 13. Summary

A function in Python is genuinely just another value, exactly like a number or Module 8 list, it can genuinely be stored, passed around, and returned, exactly the Coimbatore delivery coordinator handing off a written route plan.

- Assigning a function, greet = print, genuinely stores the function itself, no parentheses at all.
- Passing a function as an argument, exactly apply_discount(price, discount_func), lets real behavior be swapped in cleanly.
- The next topic, closures, covers what genuinely happens when a returned function remembers variables from where it was created.
