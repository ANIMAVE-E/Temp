# Variable Scope (LEGB Rule)

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-variable-scope-legb-rule

Every function you have written in this module has used variables genuinely defined inside it, without ever needing to think carefully about where exactly those variables actually live. This topic makes that explicit, covering variable scope, the rules determining exactly where a variable is genuinely visible and accessible within your program.

Understanding scope prevents a whole category of confusing bugs, like a variable seeming to disappear, or accidentally changing a value you did not intend to touch at all.

![Scope, where a variable is genuinely visible, Local, Enclosing, Global, and Built-in](images/python-variable-scope-legb-rule/1786099270348-295550426.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer defined a variable called total inside a function, then was genuinely confused why trying to use that same variable name right after the function call, outside the function entirely, raised a NameError, as if total had never existed at all. Understanding that a variable created inside a function is genuinely local to it, invisible from outside once the function finishes, explained exactly why, and the developer correctly used return, from the previous topic, to get that value back out instead.

### 1.2 The business problem

> **The business problem**
>
> Without clear rules about where a variable is genuinely visible, a program can become confusing, with variables seeming to appear or disappear unpredictably, or being accidentally overwritten from somewhere completely unexpected.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Understanding variable scope explains exactly why a variable defined inside a function is invisible outside it, exactly the confusion in this topic's real-life example, and how Python decides which variable a given name genuinely refers to.

---

## 2. Core Concepts

### 2.1 Local scope, inside the current function

A variable created inside a function is local to it, genuinely visible only within that specific function, and disappearing entirely once the function finishes running.

### 2.2 Global scope, the entire file

A variable created outside any function, directly in your main script, is global, genuinely visible from anywhere in that same file, including from inside a function that reads it.

### 2.3 The LEGB rule, checking order

When Python looks up a variable name, it checks Local scope first, then Enclosing, for a nested function, then Global, then Built-in, Python's own predefined names, stopping at the first match it genuinely finds.

### 2.4 The global keyword

A function can modify a genuinely global variable, rather than creating a new local one, by explicitly declaring global variable_name inside it, though this is generally used carefully and sparingly.

| Scope Level | Where |
|---|---|
| Local | Inside the current function |
| Enclosing | A surrounding function, for a nested function |
| Global | The entire file, outside any function |
| Built-in | Python's own predefined names, like print or len |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, understanding where a variable is visible**
>
> A variable created inside a function is local, genuinely visible only there.A variable created outside any function is global, visible throughout the whole file.Python checks Local, then Enclosing, then Global, then Built-in, in that exact order.Use return, from the previous topic, to send a local value back out, rather than relying on global.

![Local scope inside the current function checked first, global scope checked next if not found locally](images/python-variable-scope-legb-rule/1786099273448-933209947.png)

---

## 4. Architecture & System Design

### 4.1 Local scope as a genuine safety boundary

Keeping variables local by default is genuinely a design strength, not a limitation, it prevents one function from accidentally interfering with another's data, exactly the isolation that makes functions genuinely reliable, reusable building blocks.

---

## 5. Examples

### 5.1 A simple example

A local variable inside a function, genuinely inaccessible outside it.

### 5.2 A slightly bigger example

The confusing total variable scenario from this topic's real-life example, fixed correctly with return.

### 5.3 A real-world production example

> **Real-world production example**
>
> A large, real codebase with hundreds of functions relies entirely on local scope to keep each function's internal working variables genuinely isolated, preventing a bug in one function from silently corrupting data used by a completely unrelated function elsewhere in the same program.

---

## 6. Code Implementation

Here is the confusing total variable scenario from this topic, shown broken and then fixed correctly.

```python
def calculate_total():
    total = 500 + 100
    print("Inside function, total is:", total)

calculate_total()
# print(total)  # This line would raise a NameError, total is local

def calculate_total_fixed():
    total = 500 + 100
    return total

total_outside = calculate_total_fixed()
print("Outside function, total_outside is:", total_outside)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, scope rules are a core, built-in part of how Python itself works.
- The built-in locals() and globals() functions, which let you directly inspect what variables exist in each scope.
- return, from the previous topic, the correct, standard way to get a local value back out of a function.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps each function's internal variables genuinely isolated, preventing accidental interference between unrelated functions.
- Makes a function's behavior easier to reason about, since its local variables cannot be silently changed from outside.
- The LEGB rule gives Python a clear, predictable, consistent way to resolve any variable name.

### 8.2 Limitations

- Can genuinely confuse a beginner expecting a variable to remain visible outside the function that created it, exactly this topic's real-life example.
- Relying on the global keyword to modify global state from inside a function is generally considered a genuine anti-pattern, worth avoiding where possible.

### 8.3 Alternatives to consider

Rather than reaching for the global keyword to modify a global variable from inside a function, returning a new value and reassigning it explicitly outside the function remains the clearer, more genuinely maintainable approach.

---

## 9. Best Practices

- Use return, from the previous topic, to get a value out of a function, rather than relying on global variables.
- Avoid the global keyword where reasonably possible, it makes a function's behavior genuinely harder to predict.
- Give local variables inside different functions the same, clear names freely, they exist in genuinely separate scopes with no conflict.

---

## 10. Real Company Usage

Professional codebases at every company rely fundamentally on local scope, exactly this topic's production example, to keep functions genuinely independent and reliable.

Code review at professional companies commonly flags genuine, unnecessary use of the global keyword, recommending return values instead for clearer, more maintainable code.

Debugging a "variable seems to have the wrong value" bug commonly traces back to a genuine misunderstanding of scope, exactly the LEGB rule this topic explains clearly.

---

## 11. Hands-on Project

Let us build a small program directly demonstrating local versus global scope, including a genuinely correct use of the global keyword for a specific, deliberate case.

```python
visit_count = 0  # A genuine global variable

def track_visit():
    global visit_count
    visit_count += 1
    print(f"This is visit number {visit_count}")

def calculate_discount(price):
    discount_rate = 0.1  # A local variable, isolated to this function
    return price * (1 - discount_rate)

track_visit()
track_visit()
track_visit()

final_price = calculate_discount(1000)
print(f"Final price: Rs. {final_price}")
print(f"Total visits recorded: {visit_count}")
```

Run this program and notice how track_visit() deliberately, explicitly modifies the genuine global visit_count variable, using the global keyword correctly, while discount_rate inside calculate_discount() stays entirely local and never affects anything outside that specific function, exactly the clear, intentional scope boundaries this topic's rules establish.

---

## 12. Production Tips & Debugging

- If a NameError says a variable is not defined, check whether you are trying to use a genuinely local variable from outside its own function.
- Prefer return over the global keyword whenever possible, keeping functions genuinely independent and predictable.
- Use locals() or globals() directly while debugging to inspect exactly which variables exist in a given scope.

> **Common mistake**
>
> Trying to modify a global variable inside a function without the global keyword, like writing visit_count += 1 directly without declaring global visit_count first, which raises an UnboundLocalError, since Python assumes any variable assigned inside a function is local unless explicitly told otherwise.

---

## 13. Summary

Understanding variable scope explains exactly why a variable defined inside a function is invisible outside it, exactly the confusion in this topic's real-life example, and how Python decides which variable a given name genuinely refers to.

- The LEGB rule, Local, Enclosing, Global, Built-in, defines the exact order Python checks when resolving a variable name.
- Prefer return over the global keyword for getting a value out of a function, keeping code genuinely predictable.
- The next topic covers lambda functions, a compact, single-expression way to define a genuinely small, anonymous function.
