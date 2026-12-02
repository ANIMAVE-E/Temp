# Accessing and Modifying Values

*Python › Dictionaries*

Source: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-accessing-and-modifying-values

The previous topic showed accessing a dictionary value with square brackets, and warned that a genuinely missing key raises a KeyError. This topic covers accessing values safely, updating them, and adding genuinely new key-value pairs, everything needed for real, day-to-day dictionary work.

This is exactly the kind of practical, defensive knowledge that separates a program crashing on unexpected data from one that genuinely handles it gracefully.

![Accessing Safely, get avoids a crash on a missing key, square brackets can raise an error](images/python-accessing-and-modifying-values/1786101481755-775959322.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer processing user profiles from a database found that some users genuinely had no phone number recorded at all, and accessing user["phone"] directly crashed the entire program with a KeyError the moment it hit one of these users. Switching to user.get("phone", "Not provided") returned a genuinely sensible default value instead of crashing, letting the program continue processing every remaining user smoothly.

### 1.2 The business problem

> **The business problem**
>
> Real data is genuinely often incomplete, some records simply do not have every field, and a program that crashes the moment it encounters one missing field is genuinely fragile and unreliable.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Accessing a dictionary value safely with .get(), exactly the missing phone number fix in this topic's real-life example, lets your program handle genuinely incomplete data gracefully instead of crashing.

---

## 2. Core Concepts

### 2.1 The .get() method

dictionary.get(key) returns the value if the key genuinely exists, or None if it does not, never raising an error, exactly the safety this topic's real-life example needed.

### 2.2 .get() with a default value

dictionary.get(key, default_value) returns your own genuinely chosen fallback instead of None when the key is missing, exactly this topic's "Not provided" example.

### 2.3 Adding or updating a value

Writing dictionary[key] = value both adds a genuinely new key-value pair if the key does not yet exist, or updates the existing value if it genuinely does, the exact same syntax handles both cases.

### 2.4 Removing a key with del or .pop()

del dictionary[key] removes a key-value pair entirely, and .pop(key) does the same while also genuinely returning the removed value, similar in spirit to a list's .pop() from Module 8.

| Method | Missing Key Behavior |
|---|---|
| dictionary[key] | Raises a KeyError |
| dictionary.get(key) | Returns None, never raises an error |
| dictionary.get(key, default) | Returns your own chosen default value |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, accessing and modifying values safely**
>
> Use .get(key, default) when a key might genuinely be missing, avoiding a crash.Use square brackets only when you are genuinely certain the key exists.Assign dictionary[key] = value to add or update a value in one consistent step.Use del or .pop() to genuinely remove a key-value pair you no longer need.

![Square brackets raising a KeyError on a missing key, versus get returning None or a chosen default instead](images/python-accessing-and-modifying-values/1786101484151-450474399.png)

---

## 4. Architecture & System Design

### 4.1 Defensive access as standard, professional practice

Genuinely production-ready Python code defaults to .get() for any dictionary field that might realistically be missing, treating square-bracket access as reserved specifically for fields genuinely guaranteed to exist.

---

## 5. Examples

### 5.1 A simple example

Comparing square-bracket access and .get() on a key that genuinely does not exist.

### 5.2 A slightly bigger example

The missing phone number fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A web application reading optional query parameters from an incoming request uses .get() extensively, exactly params.get("page", 1), providing sensible defaults for parameters a user may or may not have genuinely included in their request.

---

## 6. Code Implementation

Here is the missing phone number fix from this topic, worked out fully in code.

```python
user = {"name": "Rohan", "email": "rohan@example.com"}

# print(user["phone"])  # This would raise a KeyError

phone = user.get("phone", "Not provided")
print(f"Phone: {phone}")

user["phone"] = "9876543210"
print(f"Phone after adding: {user.get('phone')}")

user["email"] = "rohan.new@example.com"
print(f"Updated email: {user['email']}")

del user["phone"]
print(f"After removing phone: {user}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, .get(), del, and .pop() are core built-in dictionary functionality.
- Module 13's try and except, an alternative approach for handling a missing key with square-bracket access.
- defaultdict, covered later in this module, an even more convenient tool for genuinely always having a default value.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- .get() prevents a genuine crash on missing, real-world incomplete data, exactly this topic's phone number example.
- Adding and updating share the exact same simple syntax, no separate method needed for either case.
- .pop() conveniently removes and returns a value in one single step.

### 8.2 Limitations

- .get() silently returns None or a default rather than genuinely alerting you that data was actually missing.
- del on a genuinely missing key still raises a KeyError, unlike .get(), a detail worth remembering.

### 8.3 Alternatives to consider

For genuinely needing to know and react specifically to a missing key, rather than silently defaulting, Module 13's try and except around square-bracket access gives you that explicit control.

---

## 9. Best Practices

- Use .get() with a sensible default for any field that might genuinely be missing from real-world data.
- Reserve square-bracket access for fields you are genuinely certain will always exist.
- Use .pop(key, default) instead of plain .pop(key) if the key you are removing might genuinely not exist.

---

## 10. Real Company Usage

Web applications processing user input or query parameters, exactly this topic's production example, rely on .get() constantly for genuinely optional fields.

Data processing pipelines handling real, imperfect data from external sources use .get() defensively throughout, exactly this topic's missing phone number example.

API client code commonly uses .get() when parsing a response, since real external APIs do not always guarantee every field is genuinely present in every response.

---

## 11. Hands-on Project

Let us build a small program processing several customer records with genuinely inconsistent fields, using .get() throughout to handle missing data gracefully.

```python
customers = [
    {"name": "Aarav", "email": "aarav@example.com", "phone": "9876543210"},
    {"name": "Priya", "email": "priya@example.com"},
    {"name": "Rohan", "phone": "9123456780"},
]

for customer in customers:
    name = customer.get("name", "Unknown")
    email = customer.get("email", "No email provided")
    phone = customer.get("phone", "No phone provided")
    print(f"{name}: {email}, {phone}")

customers[1]["phone"] = "9988776655"
print(f"\nAfter adding Priya's phone: {customers[1]}")
```

Run this program and notice how every single customer record, even the genuinely incomplete ones missing an email or phone, is processed cleanly without any crash at all, exactly the defensive, real-world robustness this topic's .get() pattern provides throughout a realistic customer dataset.

---

## 12. Production Tips & Debugging

- Default to .get() with a sensible fallback for any field from genuinely external or user-provided data.
- Use .pop(key, default) rather than plain .pop(key) when the key might genuinely not exist.
- Reserve square-bracket access specifically for keys you are certain, by your own program's logic, will always be present.

> **Common mistake**
>
> Using square-bracket access throughout a data processing pipeline handling genuinely real, external data, then having the entire pipeline crash partway through on the very first record missing an expected field, when .get() with a sensible default would have let processing continue smoothly.

---

## 13. Summary

Accessing a dictionary value safely with .get(), exactly the missing phone number fix in this topic's real-life example, lets your program handle genuinely incomplete data gracefully instead of crashing.

- .get(key, default) never raises an error, square-bracket access does on a genuinely missing key.
- Adding and updating a value share the exact same simple assignment syntax.
- The next topic covers dictionary methods in full, the complete built-in toolkit for working with keys, values, and pairs together.
