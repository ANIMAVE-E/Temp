# Mutable vs Immutable Types

*Python › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-mutable-vs-immutable-types

This closing topic of Module 2 covers a distinction that will genuinely matter throughout the rest of this course, whether a type is mutable, meaning it can be changed in place after creation, or immutable, meaning it cannot.

Every type you have met so far, int, float, str, bool, and None, is immutable. Module 8 introduces lists, your first genuinely mutable type, and this topic prepares you to understand exactly why that distinction matters.

![Mutable types can be changed in place, immutable types cannot be changed once created](images/python-mutable-vs-immutable-types/1786097039357-984169947.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer tried to change a single letter in a string directly, writing name[0] = "A" to change "amit" to "Amit", and got a confusing TypeError. Strings in Python are immutable, once created, their contents genuinely cannot be changed. The correct fix was creating an entirely new string, like "A" + name[1:], rather than trying to edit the original in place.

### 1.2 The business problem

> **The business problem**
>
> Without understanding which types can be changed in place and which cannot, you can write code that either crashes unexpectedly or, more subtly, changes data you did not intend to change at all.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Knowing whether a type is mutable or immutable explains why some values can be edited directly and others require creating a brand new value, exactly the confusion in this topic's string example.

---

## 2. Core Concepts

### 2.1 Immutable types cannot change

int, float, str, bool, and tuples, covered in Module 9, are all immutable. Once created, their value can never be changed, any "modification" actually creates a brand new value.

### 2.2 Mutable types can change in place

Lists, dictionaries, and sets, covered in Modules 8, 10, and 11, are mutable, meaning you can genuinely change their contents after creation without making a whole new object.

### 2.3 Reassignment is not mutation

Writing x = 10 after x = 5 does not mutate the number 5, it makes x point to an entirely new value, 10. This is genuinely different from mutating a list's contents in place.

### 2.4 Why this matters for function arguments

When you pass a mutable object into a function, covered fully in Module 7, changes made inside that function can genuinely affect the original object, something that never happens with an immutable type.

| Immutable | Mutable |
|---|---|
| int, float, str, bool, tuple | list, dict, set |
| Cannot change after creation | Can be changed in place |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, telling mutable and immutable apart**
>
> Check which type you are working with, string and number types are immutable.For an immutable type, any change actually creates a brand new value.For a mutable type, like a list, you can genuinely edit its contents directly.Keep this distinction in mind especially once you start passing values into functions.

![A list, mutable, editable directly, versus a string, immutable, requiring a new one to be created](images/python-mutable-vs-immutable-types/1786097042047-936003340.png)

---

## 4. Architecture & System Design

### 4.1 Why this distinction matters at scale

In a larger program, understanding mutability prevents a whole category of subtle bugs, like a function accidentally modifying a list that another part of the program still expected to be unchanged.

---

## 5. Examples

### 5.1 A simple example

Trying to change a single character in a string directly, exactly this topic's real-life example, and seeing the error.

### 5.2 A slightly bigger example

A preview of a mutable list being changed in place, contrasted directly against an immutable string.

### 5.3 A real-world production example

> **Real-world production example**
>
> A shopping cart system representing items as a mutable list can add or remove items directly from the same cart object as a customer shops, while a customer's confirmed order, once placed, is often represented using an immutable structure specifically so it can never accidentally be altered after the fact.

---

## 6. Code Implementation

Here is the string mutation error from this topic, along with the correct fix, plus a quick preview of a mutable list.

```python
name = "amit"
# name[0] = "A"  # This line would raise a TypeError

fixed_name = "A" + name[1:]
print(fixed_name)  # Amit

# A quick preview of a mutable list, covered fully in Module 8
fruits = ["apple", "banana"]
fruits[0] = "mango"
print(fruits)  # ['mango', 'banana'], changed in place successfully
```

---

## 7. Libraries & Ecosystem

- The built-in id() function, which shows whether an object's identity genuinely changed after an operation, revealing mutability.
- The copy module, covered later in this course, essential for safely duplicating a mutable object.
- Lists, dictionaries, and sets, the mutable types covered in full detail in the upcoming modules of this course.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Immutable types are genuinely safer to share across a program, since they can never be accidentally changed.
- Mutable types let you efficiently update large collections of data in place, without recreating them entirely.
- Understanding this distinction prevents a whole category of subtle bugs before they ever happen.

### 8.2 Limitations

- Immutable types require creating a new value for every change, exactly this topic's string example, which can feel less direct.
- Mutable types can be accidentally changed by one part of a program in a way another part did not expect.

### 8.3 Alternatives to consider

When you genuinely need to prevent accidental changes to a collection, tuples, covered in Module 9, offer an immutable alternative to a mutable list.

---

## 9. Best Practices

- Remember strings and numbers are always immutable, any "change" actually creates a new value.
- Be deliberate when passing a mutable object, like a list, into a function, knowing it can genuinely be changed there.
- Use the copy module when you need a genuinely independent duplicate of a mutable object, not just another name pointing to the same one.

---

## 10. Real Company Usage

Financial and order-processing systems commonly use immutable structures specifically for confirmed, finalized data, exactly this topic's placed-order example, preventing accidental changes after the fact.

Shopping cart and editing features commonly use mutable structures, like lists, exactly because they need to be changed frequently as a user interacts with them.

Bug reports involving "data that changed unexpectedly" are frequently traced back to a misunderstanding of mutability, exactly the kind of confusion this topic's concepts prevent.

---

## 11. Hands-on Project

Let us write a small program directly comparing mutable and immutable behavior, using id() to see exactly what happens underneath.

```python
# Immutable example: a string
text = "hello"
print("Original id:", id(text))
text = text + " world"
print("New id after change:", id(text))
print("Notice the id changed, a brand new string was created")

print()

# Mutable example: a list
numbers = [1, 2, 3]
print("Original id:", id(numbers))
numbers.append(4)
print("Id after change:", id(numbers))
print("Notice the id stayed the same, the same list was changed in place")
```

Run this program and compare the id() values printed for each case. The string's id genuinely changes after modification, proving a brand new string was created, while the list's id stays exactly the same, proving it was truly changed in place, a clear, hands-on demonstration of this topic's core distinction.

---

## 12. Production Tips & Debugging

- If a value seems to unexpectedly change somewhere else in your code, check whether it is a mutable type being shared and modified from multiple places.
- Use the copy module's copy() or deepcopy() when you need a genuinely independent duplicate of a mutable object.
- Remember tuples, unlike lists, are immutable, a useful choice when you want to guarantee a collection cannot be changed.

> **Common mistake**
>
> Passing a mutable list into a function, modifying it there, and being surprised the original list outside the function also changed, not realizing that both names actually point to the exact same underlying mutable object.

---

## 13. Summary

Knowing whether a type is mutable or immutable explains why some values can be edited directly and others require creating a brand new value, exactly the confusion in this topic's string example.

- int, float, str, bool, and tuple are immutable, list, dict, and set are mutable.
- Mutating a shared mutable object can affect every part of a program that references it.
- This closes out Module 2, having covered variables, numbers, strings, booleans, None, dynamic typing, type casting, and now mutability, the complete foundation of Python's data types the rest of this course builds directly on.
