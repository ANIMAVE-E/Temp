# input() Function

*Python › Input and Output*

Source: https://algorithmxlr8.io/languages/python/module-4-input-and-output/python-input-function

print() sends information out to the user. input() does the exact opposite, pausing your program and waiting to receive information back from whoever is running it. Together, these two functions let your program have a genuine, two-way conversation with a real person.

This topic covers exactly how input() works, and one critical detail that trips up nearly every beginner, everything it returns is always text, even if the user types what looks like a number.

![The input function, pauses and waits for the user, always returns text, a string](images/python-input-function/1786097781002-540032340.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A student building a simple calculator asked the user to type two numbers using input(), then tried adding them directly with +, only to get a genuinely confusing result, the numbers were joined together as text instead of added mathematically, "5" + "3" became "53", not 8. This is exactly the type casting lesson from Module 2 in action, input() always returns a string, requiring an explicit int() or float() conversion before any real math can happen.

### 1.2 The business problem

> **The business problem**
>
> A program that only works with fixed, hardcoded values cannot respond to what a real user actually wants, input() is what makes a program genuinely interactive.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> input() lets your program pause and receive real information from the person running it, always as text, which you then convert using the type casting techniques from Module 2 whenever you need a genuine number.

---

## 2. Core Concepts

### 2.1 input() pauses your program

When Python reaches an input() call, it stops running and waits, genuinely indefinitely, until the user types something and presses Enter.

### 2.2 A prompt message

input() accepts an optional message, like input("Enter your name: "), displayed to the user right before they type, making it genuinely clear what your program is asking for.

### 2.3 Always returns a string

No matter what the user types, even 42, input() always returns it as a str, exactly the source of this topic's calculator bug, requiring explicit casting for any numeric use.

### 2.4 Combining with type casting

Wrapping input() directly with int() or float(), like int(input("Enter your age: ")), converts the text immediately, a genuinely common and idiomatic Python pattern.

| Call | What Happens |
|---|---|
| input() | Waits for text, no prompt shown |
| input("Enter age: ") | Shows a prompt, then waits for text |
| int(input("Enter age: ")) | Shows a prompt, waits, then converts to a number |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, getting real input from a user**
>
> Call input() with a clear prompt message explaining what you want.Your program pauses until the user types something and presses Enter.The typed text is returned to you as a string, always.Cast it with int() or float() immediately if you genuinely need a number.

![The program pausing, the user typing something, the text returned as a str](images/python-input-function/1786097783101-664730396.png)

---

## 4. Architecture & System Design

### 4.1 input() as the start of real interactivity

Every genuinely interactive command-line program, a quiz, a calculator, a to-do list manager, is built around input() collecting what the user wants, then acting on it, exactly the pattern the rest of this course builds toward.

---

## 5. Examples

### 5.1 A simple example

Asking for a user's name and greeting them with it.

### 5.2 A slightly bigger example

The calculator bug from this topic's real-life example, shown broken and then fixed with proper casting.

### 5.3 A real-world production example

> **Real-world production example**
>
> Command-line setup wizards, used by countless developer tools during installation, rely entirely on input() to ask a series of configuration questions, storing each typed answer, cast to the correct type where needed, to build a working configuration file for the tool.

---

## 6. Code Implementation

Here is the calculator bug from this topic, shown broken and then fixed.

```python
first_number_text = input("Enter first number: ")
second_number_text = input("Enter second number: ")

wrong_sum = first_number_text + second_number_text
print("Wrong result (text joined):", wrong_sum)

correct_sum = int(first_number_text) + int(second_number_text)
print("Correct result (numbers added):", correct_sum)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, input() is a core built-in Python function.
- int() and float(), from Module 2, essential companions to input() for any numeric use.
- try and except, covered in Module 13, essential for gracefully handling genuinely invalid user input.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes a program genuinely interactive, responding to real input rather than fixed, hardcoded values.
- Simple, single-function syntax with an optional built-in prompt message.
- Works consistently in any terminal, on any operating system Python supports.

### 8.2 Limitations

- Always returns text, requiring explicit casting for any numeric use, exactly this topic's calculator bug.
- A user typing genuinely invalid text, like letters instead of numbers, will crash a program that blindly casts without checking.

### 8.3 Alternatives to consider

For a real web or graphical application, input() is not used at all, user input instead comes through a web form or a graphical interface element, both genuinely different mechanisms covered outside this course's scope.

---

## 9. Best Practices

- Always include a clear prompt message, telling the user exactly what you expect them to type.
- Cast input() immediately when you need a number, rather than leaving it as text until later in your code.
- Anticipate invalid input and plan to handle it gracefully once you reach Module 13's exception handling.

---

## 10. Real Company Usage

Developer tools with command-line setup wizards, exactly this topic's production example, rely on input() to walk a user through initial configuration step by step.

Educational and training scripts commonly use input() to build simple interactive quizzes and exercises for learners.

Small internal automation scripts within companies often use input() when a human genuinely needs to confirm or provide a specific value before the script proceeds.

---

## 11. Hands-on Project

Let us build a small interactive program calculating a person's Body Mass Index, correctly casting text input into real numbers for the calculation.

```python
name = input("Enter your name: ")
weight_text = input("Enter your weight in kg: ")
height_text = input("Enter your height in meters: ")

weight = float(weight_text)
height = float(height_text)

bmi = weight / (height ** 2)

print()
print("Hello,", name)
print("Your BMI is:", round(bmi, 2))
```

Run this program and enter real values when prompted, the correctly cast weight and height let the actual math work, exactly the fix this topic's calculator bug needed, producing a genuinely accurate BMI calculation from raw text input.

---

## 12. Production Tips & Debugging

- Always cast input() to int() or float() before doing any math with it.
- Include a clear, specific prompt, vague prompts like input() alone leave a user unsure what to type.
- Anticipate that a real user might type something unexpected, and plan ahead for Module 13's exception handling.

> **Common mistake**
>
> Forgetting to cast input() before a math operation, then getting a confusing TypeError or a text-concatenation result instead of the expected numeric calculation, exactly this topic's core calculator bug.

---

## 13. Summary

input() lets your program pause and receive real information from the person running it, always as text, which you then convert using the type casting techniques from Module 2 whenever you need a genuine number.

- It always returns a string, requiring explicit int() or float() casting for numeric use.
- A clear prompt message makes your program genuinely easy for a real user to interact with correctly.
- The next topic covers f-strings, a modern, clean way to build formatted output combining variables and text together.
