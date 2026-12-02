# Bitwise Operators

*Python › Operators*

Source: https://algorithmxlr8.io/languages/python/module-3-operators/python-bitwise-operators

Every number in a computer is ultimately stored as a sequence of binary bits, ones and zeros. Bitwise operators let you work directly with those individual bits, a genuinely specialized tool you will not use in everyday scripts, but one that shows up in specific real situations like permission flags and low-level data processing.

This topic covers the six bitwise operators Python offers, and gives you a genuine sense of when they are actually useful, rather than treating them as an abstract curiosity.

![Bitwise Operators, working directly on binary bits, AND, OR, XOR, and shifts](images/python-bitwise-operators/1786097489812-748812085.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A file system needed to store several permissions, read, write, and execute, for a single file as efficiently as possible. Rather than three separate boolean variables, engineers commonly represent each permission as a single bit inside one number, combined using the bitwise OR operator. Checking whether a specific permission is set uses the bitwise AND operator, a technique still genuinely used in real operating systems today.

### 1.2 The business problem

> **The business problem**
>
> Some genuinely low-level situations, like combining several flags into one compact number, need to work directly with the individual bits inside a value rather than treating it as a whole.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Bitwise operators let you work directly with the individual binary bits inside a number, exactly the technique file permission systems use to combine several flags into one compact value.

---

## 2. Core Concepts

### 2.1 Bitwise AND and OR

& compares two numbers bit by bit, keeping a 1 only where both have a 1, while | keeps a 1 where either number has a 1, exactly this topic's permission-combining example.

### 2.2 Bitwise XOR

^ produces a 1 only where the two numbers genuinely differ at that specific bit position, useful for detecting a change between two values.

### 2.3 Bitwise NOT

~ flips every bit in a number, turning every 1 into a 0 and every 0 into a 1, a genuinely less commonly used operator in everyday code.

### 2.4 Left and right shift

> shifts to the right, effectively dividing, both genuinely fast operations at the bit level.

| Operator | Meaning |
|---|---|
| &, \| | Bitwise AND, bitwise OR |
| ^, ~ | Bitwise XOR, bitwise NOT |
| > | Left shift, right shift |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, combining flags with bitwise operators**
>
> Assign each flag a distinct bit position, like 1, 2, and 4.Combine several flags into one number using the bitwise OR operator.Check if a specific flag is set using the bitwise AND operator against that flag's value.Store or transmit the single combined number instead of several separate values.

![Read permission combined with write permission using OR, both stored in one number](images/python-bitwise-operators/1786097493013-812418349.png)

---

## 4. Architecture & System Design

### 4.1 Where bitwise operators genuinely appear

Bitwise operators show up in networking code, low-level file handling, cryptography, and performance-critical systems, but genuinely rarely in typical everyday application code, which is why this topic is intentionally brief compared to earlier ones.

---

## 5. Examples

### 5.1 A simple example

Using & and | on two small numbers and observing the bit-level result.

### 5.2 A slightly bigger example

Combining and checking permission flags, exactly this topic's file system example.

### 5.3 A real-world production example

> **Real-world production example**
>
> Networking protocols represent IP address subnet masks using bitwise AND operations to quickly determine which network a given address belongs to, an extremely fast, low-level calculation that bitwise operators are genuinely built for.

---

## 6. Code Implementation

Here is the file permission example from this topic, worked out in code.

```python
READ = 1
WRITE = 2
EXECUTE = 4

permissions = READ | WRITE
print("Combined permissions:", permissions)

can_read = permissions & READ != 0
can_execute = permissions & EXECUTE != 0

print("Can read:", can_read)
print("Can execute:", can_execute)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, bitwise operators are core built-in Python syntax.
- The bin() function, which shows you a number's actual binary representation, genuinely useful for learning this topic.
- The enum module, covered later in this course, which often uses bitwise flags for combinable options in a more structured way.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Extremely fast, since it operates directly on a number's underlying binary representation.
- Lets you store several flags compactly in one single number, exactly this topic's permission example.
- Essential for certain specialized domains like networking and low-level system programming.

### 8.2 Limitations

- Genuinely rare in everyday application code, most Python developers use it only occasionally, if ever.
- Code using bitwise operators can be harder to read without clear comments explaining the intent.

### 8.3 Alternatives to consider

For simple flag combinations in everyday code, several separate boolean variables, or a dictionary of named flags, is often more readable than bitwise flags, reserve this technique for genuinely performance-sensitive or low-level situations.

---

## 9. Best Practices

- Reserve bitwise operators for genuinely low-level situations, not as a default choice for simple flag combinations.
- Always comment bitwise code clearly, since the bit-level logic is not immediately obvious to every reader.
- Use bin() while learning, to actually see the binary representation an operation is working on.

---

## 10. Real Company Usage

Operating systems and file storage services use bitwise flags extensively for permission systems, exactly this topic's core example, going back decades in computing history.

Networking infrastructure companies rely on bitwise operations constantly for extremely fast address and subnet calculations.

Graphics and game engines occasionally use bitwise operators for compact state representation, where performance at a very low level genuinely matters.

---

## 11. Hands-on Project

Let us build a small program simulating a simple set of user permission flags, combining and checking them exactly like a real access control system would.

```python
READ = 1
WRITE = 2
DELETE = 4
ADMIN = 8

user_permissions = READ | WRITE

print("Binary representation:", bin(user_permissions))

print("Can read:", (user_permissions & READ) != 0)
print("Can write:", (user_permissions & WRITE) != 0)
print("Can delete:", (user_permissions & DELETE) != 0)

user_permissions |= DELETE
print("After granting delete access:")
print("Can delete:", (user_permissions & DELETE) != 0)
```

Run this program to see permissions combined, checked, and granted using pure bitwise logic, exactly the compact, efficient technique real permission systems have relied on for decades, now genuinely implemented in your own working code.

---

## 12. Production Tips & Debugging

- Use bin() liberally while debugging bitwise code, seeing the actual binary values makes the logic far clearer.
- Always give each flag a distinct power-of-two value, 1, 2, 4, 8, ensuring they can combine without overlapping.
- Reach for bitwise operators only when a genuine performance or storage need justifies their reduced readability.

> **Common mistake**
>
> Assigning flag values that are not distinct powers of two, like 1, 2, and 3, causing the combined bit patterns to overlap incorrectly and making individual flags impossible to check reliably with bitwise AND.

---

## 13. Summary

Bitwise operators let you work directly with the individual binary bits inside a number, exactly the technique file permission systems use to combine several flags into one compact value.

- &, |, ^, ~, > cover every common bit-level operation Python offers.
- They are genuinely rare in everyday code, reserved for low-level, performance-sensitive, or flag-combining situations.
- The next topic covers identity operators, is and is not, used to check whether two variables genuinely point to the exact same object.
