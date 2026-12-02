# Identity Operators (is, is not)

*Python › Operators*

Source: https://algorithmxlr8.io/languages/python/module-3-operators/python-identity-operators-is-is-not

Module 2 briefly mentioned that checking for None correctly uses is, not ==. This topic explains exactly why, covering is and is not, the identity operators, which check whether two variables genuinely point to the exact same object in memory, not just an equal value.

This distinction, between being equal and being the identical object, trips up many beginners, and understanding it clearly now avoids genuine confusion once you reach mutable types like lists in Module 8.

![is checking for the same object in memory, versus == checking for the same value, possibly different objects](images/python-identity-operators-is-is-not/1786097544447-612416291.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer wrote two separate shopping lists, each containing the exact same three items, and was confused why list_one == list_two returned True but list_one is list_two returned False. Both lists genuinely contained equal content, but they were two entirely separate objects in memory, exactly like two different physical notebooks that happen to have the same items written in them, equal content, but not literally the same notebook.

### 1.2 The business problem

> **The business problem**
>
> Sometimes a program genuinely needs to know whether two variables refer to the exact same underlying object, not just whether their values happen to look equal, a distinction == alone cannot answer.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Identity operators let you check whether two variables genuinely point to the exact same object in memory, a distinct question from equality that matters especially once you work with mutable types.

---

## 2. Core Concepts

### 2.1 is checks identity, == checks equality

is answers "are these genuinely the same object," while == answers "do these have the same value," exactly the distinction in this topic's two-shopping-lists example.

### 2.2 is not, the reverse check

is not checks that two variables are genuinely different objects, the direct opposite of is, commonly used for a not-None check like if value is not None.

### 2.3 Why None is always checked with is

There is only ever one single None object in an entire Python program, so checking is None is both the correct and the fastest way to test for it, exactly Module 2's earlier guidance.

### 2.4 Small integers and identity, a Python quirk

Python internally reuses small, commonly used integers, so is can sometimes appear to work for small numbers by coincidence, never rely on this, always use == for comparing actual values.

| Operator | Question It Answers |
|---|---|
| is | Are these the exact same object |
| == | Do these have the same value |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, choosing between is and equality checks**
>
> Ask yourself whether you genuinely care about identical objects or simply equal values.Use is None or is not None for checking Python's special None value.Use == for comparing the actual content of numbers, strings, or collections.Avoid using is for general value comparison, reserve it specifically for identity checks.

![value is None, the correct, idiomatic way to check for the absence of a value](images/python-identity-operators-is-is-not/1786097546953-738826049.png)

---

## 4. Architecture & System Design

### 4.1 Why this matters more with mutable types

This distinction becomes genuinely important once you reach Module 8's lists, where two variables can either point to the exact same list, meaning a change through one affects the other, or to two separate, equal-looking lists that behave independently.

---

## 5. Examples

### 5.1 A simple example

Comparing a variable to None using is, the correct, idiomatic approach.

### 5.2 A slightly bigger example

Two equal but separate lists, exactly this topic's real-life example, showing is and == giving different results.

### 5.3 A real-world production example

> **Real-world production example**
>
> A caching system needs to know whether a returned value is genuinely the exact same cached object being reused, rather than a freshly created equal copy, using is specifically to verify the cache is actually working as intended rather than silently rebuilding the same data repeatedly.

---

## 6. Code Implementation

Here is the two-shopping-lists example from this topic, demonstrating is versus ==.

```python
list_one = ["milk", "eggs", "bread"]
list_two = ["milk", "eggs", "bread"]

print("Equal values:", list_one == list_two)     # True
print("Same object:", list_one is list_two)       # False

list_three = list_one
print("Same object this time:", list_one is list_three)  # True

value = None
print("Checking for None:", value is None)  # True
```

---

## 7. Libraries & Ecosystem

- No external library is needed, is and is not are core built-in Python keywords.
- The built-in id() function, which shows a value's actual memory identity, useful for understanding this topic more deeply.
- None, from Module 2, the value this topic's is check is most commonly used for.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives you a precise, unambiguous way to check for the exact same underlying object.
- Faster than == for the specific case of checking against None.
- Clarifies a genuinely important distinction, especially once working with mutable, shared data.

### 8.2 Limitations

- Using is for general value comparison, instead of ==, can produce surprising, incorrect results.
- Python's small integer reuse quirk can mislead a beginner into thinking is is safe for comparing numbers generally.

### 8.3 Alternatives to consider

For comparing the actual content or value of two variables, == remains the correct choice in almost every situation, reserve is specifically for None checks and genuine identity questions.

---

## 9. Best Practices

- Always use is None and is not None, never == None, matching Python's own recommended style.
- Use == for comparing the actual value of numbers, strings, and collections.
- Never rely on is working for small integers or short strings, that behavior is an internal detail, not a guarantee.

---

## 10. Real Company Usage

Every professional Python codebase follows the is None convention consistently, exactly this topic's guidance, treated as standard, expected style.

Caching and object-pooling systems, exactly this topic's production example, use is specifically to verify object reuse is genuinely happening as intended.

Code review at professional companies commonly flags a misused == None or an incorrect reliance on is for value comparison as a genuine style issue worth fixing.

---

## 11. Hands-on Project

Let us write a small program exploring identity versus equality directly, using id() to make the underlying concept genuinely visible.

```python
original_cart = ["book", "pen"]
same_cart_reference = original_cart
copied_cart = original_cart.copy()

print("original id:", id(original_cart))
print("same reference id:", id(same_cart_reference))
print("copied cart id:", id(copied_cart))

print()
print("original is same reference:", original_cart is same_cart_reference)
print("original is copied cart:", original_cart is copied_cart)
print("original == copied cart:", original_cart == copied_cart)
```

Run this program and compare the printed id() values directly, you will see original_cart and same_cart_reference share the exact same id, while copied_cart has a genuinely different one despite holding equal content, a clear, hands-on demonstration of exactly the distinction this topic teaches.

---

## 12. Production Tips & Debugging

- Always use is None, never == None, following Python's own style guide.
- If a mutable object seems to change unexpectedly elsewhere, check whether two variables are is the same object rather than separate equal ones.
- Use id() directly while debugging to confirm whether two variables genuinely reference the same object.

> **Common mistake**
>
> Using is to compare two numbers or strings for equality instead of ==, which can appear to work correctly for small numbers or short strings due to Python's internal reuse, then silently break for larger numbers or longer strings that are not reused the same way.

---

## 13. Summary

Identity operators let you check whether two variables genuinely point to the exact same object in memory, a distinct question from equality that matters especially once you work with mutable types.

- is and is not check identity, while == and != check value equality.
- is None remains the correct, idiomatic way to check for Python's special None value.
- The next topic covers membership operators, in and not in, used to check whether a value exists inside a collection.
