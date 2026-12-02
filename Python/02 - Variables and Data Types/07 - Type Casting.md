# Type Casting

*Python › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-type-casting

Earlier in this module, you saw that combining a string with a number directly using + raises a TypeError. Type Casting is the deliberate act of converting a value from one type to another, exactly the fix needed for that kind of mismatch.

This comes up constantly in real programs, especially when reading input from a user, which always arrives as text, even if it looks like a number.

![Type Casting, deliberately converting one type to another, int, float, str, and more](images/python-type-casting/1786096984982-567103829.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer built a small age calculator, asking the user to type their birth year, but adding that input directly to a number crashed with a TypeError. The input, even though it looked like a number to a human, was actually stored as a string. Wrapping it with int() converted it into a genuine number Python could do math with, fixing the crash immediately.

### 1.2 The business problem

> **The business problem**
>
> Data does not always arrive in the exact type your program needs, especially user input, which always comes in as text, even numbers, requiring an explicit conversion before it can be used correctly.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Type casting lets you deliberately convert a value from one type to another, exactly what is needed to turn text input into a real number your program can actually calculate with.

---

## 2. Core Concepts

### 2.1 int(), converting to a whole number

int() converts a value, commonly a string of digits, into a whole number, exactly this topic's birth year example.

### 2.2 float(), converting to a decimal

float() converts a value into a decimal number, useful when the text represents a price or measurement with a decimal point.

### 2.3 str(), converting to text

str() converts a value, like a number, into text, genuinely useful when you want to combine it with other text using +.

### 2.4 Casting can fail

Trying to convert text that is not actually a valid number, like int("hello"), raises a ValueError, a genuine possibility to handle carefully, especially with real user input.

| Function | Converts To |
|---|---|
| int(value) | A whole number |
| float(value) | A decimal number |
| str(value) | Text |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, casting a value safely**
>
> Identify the type mismatch, like text that needs to become a number.Wrap the value in int(), float(), or str(), whichever type you actually need.Store the converted result in a variable, or use it directly.Be ready to handle a possible ValueError if the value genuinely cannot be converted.

![Text input, a str, converted with int of that text, into a real number](images/python-type-casting/1786096987403-597734869.png)

---

## 4. Architecture & System Design

### 4.1 Where casting shows up in real programs

Type casting appears constantly wherever data crosses a boundary, user input, reading a file, or an API response, all of which typically deliver text that your program must deliberately convert before using as a genuine number.

---

## 5. Examples

### 5.1 A simple example

Converting a string of digits into an int with int().

### 5.2 A slightly bigger example

Converting user input text into a number for a calculation, exactly this topic's birth year example.

### 5.3 A real-world production example

> **Real-world production example**
>
> A web form collecting a customer's order quantity always receives that value as text, even though it looks like a number on screen, and the backend code must explicitly cast it to an int before calculating the total price, exactly the same conversion this topic teaches, applied to a real online order.

---

## 6. Code Implementation

Here is the birth year example from this topic, fixed with proper type casting.

```python
birth_year_text = "1998"
current_year = 2026

birth_year = int(birth_year_text)
age = current_year - birth_year
print("Your age is:", age)

price = 499
price_as_text = "Price: " + str(price)
print(price_as_text)
```

---

## 7. Libraries & Ecosystem

- The built-in int(), float(), str(), and bool() functions, all used directly for type conversion.
- try and except, covered in Module 13, used together with casting to gracefully handle invalid input.
- The input() function, covered in the next module, which always returns text needing casting for numeric use.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets you fix a type mismatch deliberately and explicitly, exactly this topic's birth year fix.
- Simple, direct function calls, int(), float(), str(), with no complicated syntax.
- Essential for working with real user input, which always arrives as text.

### 8.2 Limitations

- Casting genuinely invalid text, like int("hello"), raises a ValueError that must be handled.
- Casting a float to an int truncates the decimal part rather than rounding it, a subtle detail worth remembering.

### 8.3 Alternatives to consider

For genuinely safer conversion of user input, combining casting with a try and except block, covered fully in Module 13, prevents your entire program from crashing on invalid input.

---

## 9. Best Practices

- Always cast user input to the correct type before doing any math with it.
- Remember int() truncates a float's decimal part rather than rounding, use round() first if you genuinely need rounding.
- Anticipate that casting can fail, and plan to handle invalid input gracefully once you learn exception handling.

---

## 10. Real Company Usage

Every web form and API accepting numeric input from a user relies on explicit type casting on the backend, exactly this topic's order quantity example, before any calculation can happen.

Data processing pipelines reading from files or external sources constantly cast text values into their correct numeric types before analysis.

Financial systems are especially careful with casting, since a silently truncated decimal from an incorrect int() cast could genuinely misrepresent a real amount of money.

---

## 11. Hands-on Project

Let us build a small program simulating a simple restaurant bill calculator, casting text values into the correct numeric types before calculating.

```python
item_price_text = "250.50"
quantity_text = "3"

item_price = float(item_price_text)
quantity = int(quantity_text)

subtotal = item_price * quantity
tax = subtotal * 0.05
total = subtotal + tax

print("Subtotal:", round(subtotal, 2))
print("Tax:", round(tax, 2))
print("Total bill:", round(total, 2))

final_message = "Your total bill is Rs. " + str(round(total, 2))
print(final_message)
```

Run this program to see text values, exactly as they would arrive from a real form or file, correctly cast into float and int before any calculation happens, and cast back into text at the very end to build a final, readable message.

---

## 12. Production Tips & Debugging

- Cast input as early as possible in your program, before it is used anywhere else, catching a bad value immediately.
- Remember int(3.9) gives 3, not 4, casting truncates rather than rounds, use round() first if you need genuine rounding.
- A ValueError from casting almost always means the original text was not a genuinely valid number, check its actual source.

> **Common mistake**
>
> Assuming int() rounds a decimal number, then being surprised that int(9.9) produces 9, not 10, when the intent was actually to round to the nearest whole number, which requires round() first, then int(), or simply round() alone.

---

## 13. Summary

Type casting lets you deliberately convert a value from one type to another, exactly what is needed to turn text input into a real number your program can actually calculate with.

- int(), float(), and str() are the core functions for converting between these common types.
- Casting can fail with a ValueError on genuinely invalid input, worth anticipating carefully.
- The final topic in this module covers mutable versus immutable types, a foundational distinction affecting how Python actually handles your data behind the scenes.
