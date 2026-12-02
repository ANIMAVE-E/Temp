# Numbers (int, float, complex)

*Python › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-numbers-int-float-complex

The previous topic showed you how to create a variable, using a number as the example value. This topic looks specifically at how Python represents numbers, through three distinct types, int for whole numbers, float for decimals, and complex for numbers with an imaginary part.

Understanding these types, and how Python handles them, avoids a whole category of subtle bugs, especially around decimal precision, that catch many beginners off guard.

![Numbers in Python, int, float, and complex, three distinct numeric types](images/python-numbers-int-float-complex/1786096678059-13171336.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a billing system was confused when 0.1 + 0.2 did not print exactly 0.3, instead showing 0.30000000000000004. This is not a bug in Python, it is a genuine limitation of how computers represent decimal numbers in binary. Understanding that floats have limited precision, and using the round() function or the decimal module for money-related calculations, avoided real billing errors in their system.

### 1.2 The business problem

> **The business problem**
>
> Different kinds of numeric data, a whole item count versus a precise price with cents, genuinely need different handling, and treating them all the same way can lead to subtle, hard-to-spot errors.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Knowing the difference between int, float, and complex, and understanding float's limited decimal precision, exactly this topic's real-life example, helps you choose the right numeric type and avoid subtle calculation errors.

---

## 2. Core Concepts

### 2.1 int, whole numbers

An int stores a whole number, positive or negative, with no decimal point, like 42 or -17. Python's int has no fixed size limit, unlike many other languages.

### 2.2 float, decimal numbers

A float stores a number with a decimal point, like 3.14 or -0.5. Floats are stored in a way that can lose a tiny bit of precision, exactly this topic's real-life example.

### 2.3 complex, numbers with an imaginary part

A complex number has a real and an imaginary part, written like 3+4j in Python, genuinely useful in specialized fields like electrical engineering and signal processing, though rarely needed in everyday programming.

### 2.4 Checking a value's type

The built-in type() function tells you exactly which numeric type, or any type, a given value actually is.

| Type | Example | Common Use |
|---|---|---|
| int | 42, -17, 1000000 | Counting items, ages, quantities |
| float | 3.14, -0.5, 99.99 | Prices, measurements, percentages |
| complex | 3+4j | Specialized scientific and engineering math |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, working safely with numbers**
>
> Choose int for whole-number counts, float for anything needing a decimal.Remember floats can have tiny precision errors, exactly the 0.1 + 0.2 example.Use round() when displaying a float, or the decimal module for genuinely precise money math.Use type() any time you are unsure exactly what type a value currently is.

![int for whole numbers like 5, -3, 1000, versus float for decimals like 3.14, -0.5](images/python-numbers-int-float-complex/1786096680198-917378418.png)

---

## 4. Architecture & System Design

### 4.1 Choosing the right type for real data

A genuinely well-designed program picks the numeric type deliberately, int for a product count, float for a price, rather than defaulting to whatever type happens to work in a quick test.

---

## 5. Examples

### 5.1 A simple example

Creating an int and a float, and checking their types with type().

### 5.2 A slightly bigger example

Demonstrating float precision issues, exactly this topic's real-life example, and fixing the display with round().

### 5.3 A real-world production example

> **Real-world production example**
>
> Banking and payment systems commonly avoid Python's regular float entirely for money calculations, instead using the decimal module, which stores numbers in a way that avoids the tiny binary precision errors that would be genuinely unacceptable when handling real customer money.

---

## 6. Code Implementation

Here is the float precision issue from this topic's real-life example, along with the fix.

```python
result = 0.1 + 0.2
print(result)  # Prints 0.30000000000000004

rounded_result = round(result, 2)
print(rounded_result)  # Prints 0.3

item_count = 5
price_per_item = 99.99
print(type(item_count))
print(type(price_per_item))
```

---

## 7. Libraries & Ecosystem

- The built-in type() and round() functions, both used directly for working with numbers safely.
- The decimal module, Python's built-in tool for genuinely precise decimal math, essential for money calculations.
- The fractions module, another built-in option for exact rational number arithmetic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Python's int has no fixed size limit, unlike many other languages where very large numbers can overflow.
- float handles the vast majority of everyday decimal calculations perfectly well.
- complex numbers are built in natively, with no extra library needed for basic use.

### 8.2 Limitations

- float's tiny precision errors, exactly this topic's real-life example, can cause genuine problems in money or highly precise calculations.
- complex numbers are rarely needed outside specialized scientific or engineering work.

### 8.3 Alternatives to consider

For any calculation involving real money, the decimal module is genuinely the safer choice over a plain float, avoiding the exact precision issue this topic's real-life example describes.

---

## 9. Best Practices

- Use int for counts and quantities, float for measurements and approximate decimals.
- Use the decimal module specifically for any calculation involving real money.
- Round a float before displaying it to a user, avoiding a confusing result like 0.30000000000000004.

---

## 10. Real Company Usage

E-commerce and banking companies commonly use the decimal module specifically for price and currency calculations, avoiding float's precision issues in anything touching real money.

Scientific computing companies and research labs rely on complex numbers directly for simulations in physics and engineering.

Nearly every Python codebase uses int and float constantly for everyday counting and measurement, the two most commonly used numeric types by far.

---

## 11. Hands-on Project

Let us build a small shopping total calculator that correctly handles decimal prices, demonstrating the round() fix from this topic in a realistic scenario.

```python
item_prices = [19.99, 5.49, 12.25]

total = 0
for price in item_prices:
    total = total + price

print("Raw total:", total)
print("Rounded total:", round(total, 2))

item_count = len(item_prices)
average_price = total / item_count
print("Average item price:", round(average_price, 2))
```

Run this program and compare the raw total to the rounded one, you will likely see a tiny precision difference, exactly the float behavior this topic explains, cleanly handled with round() before showing the final numbers to a user.

---

## 12. Production Tips & Debugging

- Never compare two floats directly with ==, use round() or a small tolerance check instead, since precision errors can make two mathematically equal floats appear different.
- Use the decimal module for anything involving real financial calculations in production code.
- Use type() liberally while debugging to confirm a value is genuinely the numeric type you expect.

> **Common mistake**
>
> Comparing two float results directly with ==, like checking if 0.1 + 0.2 == 0.3, which returns False due to floating-point precision, even though mathematically the two values should be equal.

---

## 13. Summary

Knowing the difference between int, float, and complex, and understanding float's limited decimal precision, exactly this topic's real-life example, helps you choose the right numeric type and avoid subtle calculation errors.

- int suits whole-number counts, float suits everyday decimals, and complex handles specialized scientific math.
- Use round() or the decimal module to avoid float precision surprises, especially with money.
- The next topic covers strings, Python's type for representing text.
