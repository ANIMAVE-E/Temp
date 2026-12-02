# Membership Operators (in, not in)

*Python › Operators*

Source: https://algorithmxlr8.io/languages/python/module-3-operators/python-membership-operators-in-not-in

You have already seen a preview of in used with a dictionary back in Module 2's None Type topic. This topic formally covers membership operators, in and not in, which check whether a specific value exists inside a collection like a string, list, or dictionary.

This is genuinely one of the most frequently used operators in real Python code, offering a clean, readable way to ask "does this exist here" without writing a manual search loop yourself.

![Membership Operators, in and not in, checking if a value exists inside a collection](images/python-membership-operators-in-not-in/1786097594932-57569201.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A ticket booking system needed to check whether a customer's selected seat number was already in a list of booked seats before confirming a new booking. Writing if seat_number in booked_seats answered this instantly and clearly, with no need to manually loop through every single booked seat comparing each one individually.

### 1.2 The business problem

> **The business problem**
>
> Checking whether a value exists inside a collection by manually writing a loop and comparing each item individually is genuinely repetitive and adds unnecessary complexity for such a common task.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Membership operators let you check whether a value exists inside a collection in one clean, readable line, exactly the seat availability check in this topic's booking system example.

---

## 2. Core Concepts

### 2.1 in, checking for presence

in returns True if a value is found inside a collection, and False otherwise, working across strings, lists, tuples, dictionaries, and sets alike.

### 2.2 not in, checking for absence

not in returns the exact opposite of in, True when a value is genuinely not found inside the collection.

### 2.3 Works with strings too

in works on strings as well, checking whether a smaller piece of text exists inside a larger one, like "cat" in "concatenate" returning True.

### 2.4 Checking dictionary keys by default

When used with a dictionary, in checks the dictionary's keys by default, not its values, a detail worth remembering as you approach Module 10's dictionary deep dive.

| Collection Type | What in Checks |
|---|---|
| String | Whether a smaller piece of text exists inside it |
| List or tuple | Whether a specific item exists inside it |
| Dictionary | Whether a specific key exists inside it |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, checking membership**
>
> Identify the collection you want to search inside.Write value in collection to check for presence.Write value not in collection to check for absence instead.Use the resulting boolean directly in an if statement or store it in a variable.

![Checking if mango is in the fruit list, producing True or False, with no manual loop needed](images/python-membership-operators-in-not-in/1786097597123-483900098.png)

---

## 4. Architecture & System Design

### 4.1 Membership checks throughout real programs

Membership checks appear constantly across real applications, checking if a username is already taken, if an item is in stock, or if a word appears in a piece of text, exactly the kind of everyday task this operator is genuinely built for.

---

## 5. Examples

### 5.1 A simple example

Checking if a number exists inside a list of numbers.

### 5.2 A slightly bigger example

The seat booking check from this topic's real-life example, using in against a list of booked seats.

### 5.3 A real-world production example

> **Real-world production example**
>
> A username registration system checks if username in existing_usernames before allowing a new account to be created, exactly this topic's membership pattern, preventing two different users from ever registering the exact same username.

---

## 6. Code Implementation

Here is the seat booking example from this topic, worked out in code.

```python
booked_seats = ["A1", "A2", "B3", "C5"]
requested_seat = "B3"

if requested_seat in booked_seats:
    print("Sorry, seat", requested_seat, "is already booked")
else:
    print("Seat", requested_seat, "is available")

new_seat = "D7"
if new_seat not in booked_seats:
    booked_seats.append(new_seat)
    print("Seat", new_seat, "booked successfully")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, in and not in are core built-in Python keywords.
- Lists, dictionaries, and sets, covered in Modules 8, 10, and 11, all support membership checks directly.
- if statements, covered in the next module, which frequently use a membership check as their condition.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely concise and readable, expressing exactly the intent of a search in one clean line.
- Works consistently across strings, lists, tuples, dictionaries, and sets.
- Removes the need to write a manual search loop for such a common task.

### 8.2 Limitations

- Checking membership in a very large list repeatedly can be genuinely slower than using a set, covered in Module 11, for the same purpose.
- With a dictionary, in checks keys by default, a detail that can confuse a beginner expecting it to check values instead.

### 8.3 Alternatives to consider

For genuinely frequent membership checks against a large collection, converting it to a set first, covered in Module 11, offers meaningfully faster lookup performance than a plain list.

---

## 9. Best Practices

- Use in directly instead of writing a manual loop to search for a value, it is both clearer and more idiomatic.
- Remember dictionary membership checks the keys by default, use .values() explicitly if you need to check values instead.
- Consider a set instead of a list for a collection you will check membership against very frequently.

---

## 10. Real Company Usage

Booking and reservation systems across travel, entertainment, and events rely on membership checks constantly, exactly this topic's seat booking example, to prevent double bookings.

User registration systems universally check username or email membership before allowing a new signup, exactly this topic's production example.

Content moderation systems commonly check whether a specific banned word appears within a larger piece of user-submitted text, using string membership directly.

---

## 11. Hands-on Project

Let us build a small program checking a shopping cart against available stock, using membership operators throughout, exactly this topic's core real-world pattern.

```python
available_stock = ["laptop", "mouse", "keyboard", "monitor"]
shopping_cart = ["laptop", "webcam", "mouse"]

print("Checking cart items against available stock:")
for item in shopping_cart:
    if item in available_stock:
        print(item, "- available, added to order")
    else:
        print(item, "- not available, removed from order")

out_of_stock_items = [item for item in shopping_cart if item not in available_stock]
print()
print("Items that could not be fulfilled:", out_of_stock_items)
```

This program briefly previews a for loop and list comprehension, covered fully in the next two modules, but you can already see membership operators doing exactly the core work, cleanly checking each cart item against real stock availability.

---

## 12. Production Tips & Debugging

- Use in for readable, direct membership checks instead of manually looping and comparing.
- Remember dictionary membership checks keys, not values, by default, a genuinely common point of confusion.
- Switch a large, frequently checked list to a set, covered in Module 11, once performance genuinely matters.

> **Common mistake**
>
> Assuming "email" in user_dict checks whether "email" is a value stored somewhere in the dictionary, when it actually checks whether "email" is one of the dictionary's keys, a distinction that catches many beginners off guard until they learn it clearly.

---

## 13. Summary

Membership operators let you check whether a value exists inside a collection in one clean, readable line, exactly the seat availability check in this topic's booking system example.

- in checks for presence, not in checks for absence, both working across strings, lists, and dictionaries.
- Dictionary membership checks keys by default, a detail worth remembering clearly.
- The final topic in this module covers operator precedence, the rules determining which operator Python evaluates first in a complex expression.
