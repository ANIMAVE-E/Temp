# range() Function

*Python › Loops*

Source: https://algorithmxlr8.io/languages/python/module-6-loops/python-range-function

The for loop, from earlier in this module, needs an existing collection to loop over, but sometimes you simply want to repeat something a fixed number of times, with no genuine list of items involved at all. range() solves exactly this, generating a sequence of numbers you can loop over directly.

This is one of the most frequently used functions alongside a for loop, appearing constantly whenever a program needs to do something a specific, known number of times.

![The range function, generates a sequence of numbers, perfect for repeating something N times](images/python-range-function/1786098523660-599209131.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to print a countdown from 10 down to 1 before a program continued, genuinely useful for a small terminal-based game or tool. Writing for i in range(10, 0, -1): generated exactly the ten numbers needed, counting down, letting the for loop from earlier in this module print each one without ever needing an actual pre-built list of numbers.

### 1.2 The business problem

> **The business problem**
>
> Repeating an action a specific, known number of times, without any real collection of items involved, needs a genuine, convenient way to generate exactly that many loop passes.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> range() generates a sequence of numbers on demand, exactly the countdown in this topic's real-life example, letting a for loop repeat a fixed, known number of times with no actual list needed.

---

## 2. Core Concepts

### 2.1 range() with a single stop value

range(5) generates the numbers 0, 1, 2, 3, 4, starting at zero and stopping just before the given number, a detail genuinely worth remembering carefully.

### 2.2 range() with a start and a stop

range(2, 6) generates 2, 3, 4, 5, starting from the first given number instead of zero, and still stopping just before the second one.

### 2.3 range() with a step

range(0, 10, 2) generates 0, 2, 4, 6, 8, adding a third value that controls how much each number increases, or decreases, exactly this topic's countdown example using a negative step.

### 2.4 range() is lazy, not a real list

range() does not actually build a real list of numbers in memory, it generates each one on demand as a loop needs it, making it genuinely efficient even for a very large range.

| Call | Numbers Generated |
|---|---|
| range(5) | 0, 1, 2, 3, 4 |
| range(2, 6) | 2, 3, 4, 5 |
| range(10, 0, -1) | 10, 9, 8, 7, 6, 5, 4, 3, 2, 1 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using range() with a for loop**
>
> Decide exactly how many times you want to repeat something.Call range() with a stop value, or a start, stop, and optional step.Write for i in range(...): to loop over the generated numbers.Use i inside the loop if you genuinely need the current number, or ignore it if you just need the repetition itself.

![range with a single stop value counting from 0, versus range with start stop and step for full control](images/python-range-function/1786098525738-575901350.png)

---

## 4. Architecture & System Design

### 4.1 range() throughout real, everyday code

range() appears constantly across real Python code, generating page numbers, batch indices, or simply repeating a fixed action a known number of times, genuinely one of the most reached-for built-in functions.

---

## 5. Examples

### 5.1 A simple example

Looping through range(5) and printing each number.

### 5.2 A slightly bigger example

The countdown timer from this topic's real-life example, using a negative step.

### 5.3 A real-world production example

> **Real-world production example**
>
> A data processing script splitting a large dataset into batches of 100 records uses range(0, total_records, 100) to generate exactly the right starting index for each batch, exactly this topic's step parameter, applied to real, large-scale data processing.

---

## 6. Code Implementation

Here is the countdown example from this topic, worked out fully in code.

```python
print("Countdown starting!")

for i in range(10, 0, -1):
    print(i)

print("Liftoff!")

for i in range(0, 21, 5):
    print(i, end=" ")
print()
```

---

## 7. Libraries & Ecosystem

- No external library is needed, range() is a core built-in Python function.
- The for loop, from earlier in this module, which range() is almost always used together with directly.
- list(range(...)), which converts a range into a genuine, real list when you specifically need one.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely efficient, generating numbers on demand rather than building a full list in memory upfront.
- Flexible, supporting a start, stop, and step for precise control over the exact sequence generated.
- Removes the need to manually create a list of numbers just to repeat something a fixed number of times.

### 8.2 Limitations

- The stop value is genuinely exclusive, not included, a detail that trips up many beginners at first.
- range() only generates whole numbers, not decimals, a real limitation for certain calculations.

### 8.3 Alternatives to consider

For a genuinely existing collection you need to process, the plain for loop from earlier in this module, without range(), remains the right, direct choice, reserve range() specifically for repeating a fixed count.

---

## 9. Best Practices

- Remember the stop value is exclusive, range(5) genuinely stops at 4, not 5.
- Use a negative step for counting downward, exactly this topic's countdown example.
- Prefer range() over manually building a list of numbers just to repeat something a fixed number of times.

---

## 10. Real Company Usage

Data processing pipelines, exactly this topic's production example, use range() constantly to generate batch boundaries for processing large datasets in manageable chunks.

Pagination systems across countless web applications use range() to generate page numbers for display.

Testing and simulation code commonly uses range() to repeat an operation a fixed, controlled number of times for benchmarking or generating sample data.

---

## 11. Hands-on Project

Let us build a small program generating a multiplication table for a given number, using range() to control exactly which rows appear.

```python
number = 7

print(f"Multiplication table for {number}:")
for i in range(1, 11):
    result = number * i
    print(f"{number} x {i} = {result}")

print("\nEven multiples only:")
for i in range(2, 21, 2):
    print(f"{number} x {i // number if i % number == 0 else i} = {number * i}")
```

Run this program to see range() controlling exactly which numbers a for loop processes, first generating a clean multiplication table from 1 to 10, then a second, differently stepped range showing even multiples only, exactly the flexible, precise repetition this topic's function is genuinely built for.

---

## 12. Production Tips & Debugging

- Remember the stop value is always exclusive, test with a small range in the REPL, from Module 1, if you are ever unsure.
- Use list(range(...)) directly while debugging, to actually see every number a specific range call would generate.
- Choose the step parameter deliberately, a positive step counts up, a negative one counts down.

> **Common mistake**
>
> Expecting range(1, 10) to include 10, then being confused why a loop processing "1 through 10" actually stops at 9, when range(1, 11) was the correct call to genuinely include 10, since the stop value is always exclusive.

---

## 13. Summary

range() generates a sequence of numbers on demand, exactly the countdown in this topic's real-life example, letting a for loop repeat a fixed, known number of times with no actual list needed.

- It accepts a stop value alone, or a start, stop, and step for full, precise control.
- The stop value is always exclusive, a detail genuinely worth remembering carefully.
- The next topic covers the break statement, letting you exit a loop early, before it would naturally finish on its own.
