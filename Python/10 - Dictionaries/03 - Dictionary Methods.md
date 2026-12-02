# Dictionary Methods

*Python › Dictionaries*

Source: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-dictionary-methods

You have already used .get() and .pop() in this module. This topic covers the rest of the genuinely essential dictionary toolkit, .keys(), .values(), .items(), and .update(), the tools you will reach for constantly when working with real dictionary data.

These methods are exactly what let you step back from individual key-value pairs and work with an entire dictionary's structure at once, genuinely essential for the iteration techniques covered in an upcoming topic in this module.

![Dictionary Methods, keys values items and update, the complete built-in toolkit](images/python-dictionary-methods/1786101534097-197945009.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to merge a user's newly submitted profile updates into their existing stored profile, without genuinely losing any fields the user did not choose to update this time. Using existing_profile.update(new_data) merged the two dictionaries directly, overwriting only the fields genuinely present in new_data while leaving every other existing field completely untouched.

### 1.2 The business problem

> **The business problem**
>
> Working with a dictionary often means needing to see every key, every value, or every pair together, or merging one dictionary's data into another, tasks that would be genuinely awkward without dedicated tools.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Dictionary methods give you genuinely reliable, built-in tools for working with an entire dictionary's structure, exactly the profile merge in this topic's real-life example, without writing manual, error-prone code yourself.

---

## 2. Core Concepts

### 2.1 .keys(), every key alone

.keys() returns a genuinely view of every key in the dictionary, useful for checking what fields exist or looping over just the names.

### 2.2 .values(), every value alone

.values() returns a genuinely view of every value in the dictionary, without any of their corresponding keys.

### 2.3 .items(), every key-value pair together

.items() returns every key and its value together as a genuine pair, exactly the form you will loop over constantly, covered fully in the next topic in this module.

### 2.4 .update(), merging in new data

.update(other_dictionary) merges another dictionary's key-value pairs directly in, overwriting matching keys but genuinely leaving every other existing key untouched, exactly this topic's profile merge example.

| Method | Returns |
|---|---|
| .keys() | Every key, without values |
| .values() | Every value, without keys |
| .items() | Every key and value together, as pairs |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using dictionary methods**
>
> Use .keys() when you only genuinely need to see or check field names.Use .values() when you only genuinely need the actual stored data.Use .items() when you genuinely need both together, exactly for looping.Use .update() to merge new data in, exactly this topic's profile merge example.

![keys returning every key alone, values returning every value alone, both simple views into the dictionary](images/python-dictionary-methods/1786101539633-846508147.png)

---

## 4. Architecture & System Design

### 4.1 Dictionary methods throughout real data processing

These methods appear constantly across real, structured data processing, checking available fields, merging configuration data, and iterating through records, exactly the kind of everyday task this topic's toolkit is genuinely built for.

---

## 5. Examples

### 5.1 A simple example

Printing every key and every value from a small dictionary separately.

### 5.2 A slightly bigger example

The profile merge example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A configuration system merges a user's custom settings into a base set of application defaults using .update(), exactly this topic's pattern, letting a user override only the specific settings they genuinely care about while every other default remains completely intact.

---

## 6. Code Implementation

Here is the profile merge example from this topic, worked out fully in code.

```python
existing_profile = {"name": "Priya", "email": "priya@example.com", "age": 28}
new_data = {"age": 29, "city": "Mumbai"}

existing_profile.update(new_data)
print("Merged profile:", existing_profile)

print("\nKeys:", list(existing_profile.keys()))
print("Values:", list(existing_profile.values()))
print("Items:", list(existing_profile.items()))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, .keys(), .values(), .items(), and .update() are core built-in dictionary methods.
- Iterating over dictionaries, covered in the next topic, which relies directly on .items() as its most common pattern.
- Dictionary comprehension, covered in an upcoming topic, which can build a genuinely new dictionary from .items() results.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Provides genuinely reliable, built-in tools for common dictionary-wide operations, exactly this topic's merge example.
- .update() correctly merges data while genuinely preserving every unrelated existing key.
- .items() gives you both key and value together, exactly what looping typically needs.

### 8.2 Limitations

- .update() genuinely overwrites a matching key's value entirely, no partial merge within a nested value happens automatically.
- .keys() and .values() return a genuinely live view, not a fixed list, a subtle detail worth understanding.

### 8.3 Alternatives to consider

For a genuinely deep merge, combining nested dictionaries at every level rather than overwriting them entirely, custom logic or a specialized library is needed beyond .update() alone.

---

## 9. Best Practices

- Use .items() as your default choice when looping and genuinely needing both key and value.
- Use .update() for merging configuration or profile data, exactly this topic's core pattern.
- Convert .keys() or .values() to a real list() when you genuinely need to store or index into the result.

---

## 10. Real Company Usage

Configuration and settings systems, exactly this topic's production example, rely on .update() constantly to merge user overrides into application defaults.

User profile and account management systems use .update() to apply partial profile edits cleanly, exactly this topic's core scenario.

Data processing scripts use .items() extensively as the standard way to loop over and process every key-value pair in a dataset.

---

## 11. Hands-on Project

Let us build a small program managing application settings, using dictionary methods together to merge, inspect, and display configuration data.

```python
default_settings = {
    "theme": "light",
    "notifications": True,
    "language": "en",
    "font_size": 14,
}

user_overrides = {
    "theme": "dark",
    "font_size": 16,
}

final_settings = default_settings.copy()
final_settings.update(user_overrides)

print("Final settings after merge:")
for key, value in final_settings.items():
    print(f"  {key}: {value}")

changed_keys = [key for key in user_overrides.keys() if key in default_settings]
print(f"\nSettings the user customized: {changed_keys}")
```

This program previews Module 8's .copy() applied here to a dictionary and a list comprehension from Module 8, but you can already see .update() and .items() doing exactly their job, merging user overrides cleanly into defaults while keeping the original default_settings genuinely untouched, thanks to .copy() from Module 8's mutability lesson applied here.

---

## 12. Production Tips & Debugging

- Use .copy() before .update() when you genuinely need to preserve the original dictionary unchanged, exactly Module 8's copying lesson applied here.
- Convert .keys() or .values() to list() explicitly if you need to index into or store the result.
- Use .items() as the standard, idiomatic way to loop over both keys and values together.

> **Common mistake**
>
> Calling .update() directly on the original dictionary without first copying it, then being surprised the original default settings were genuinely, permanently modified when the intent was only to preview a merged result temporarily.

---

## 13. Summary

Dictionary methods give you genuinely reliable, built-in tools for working with an entire dictionary's structure, exactly the profile merge in this topic's real-life example, without writing manual, error-prone code yourself.

- .keys(), .values(), and .items() give you different, genuinely useful views into the same dictionary.
- .update() merges another dictionary's data in, overwriting only matching keys.
- The next topic covers dictionary comprehension, applying Module 8's list comprehension idea directly to building a new dictionary in one concise line.
