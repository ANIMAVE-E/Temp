# while Loop

*Python › Loops*

Source: https://algorithmxlr8.io/languages/python/module-6-loops/python-while-loop

The for loop, from the previous topic, repeats once per item in an existing collection. The while loop takes a genuinely different approach, repeating for as long as a condition, exactly Module 3's comparison operators, stays true, with no fixed collection needed at all.

This is the right tool when you genuinely do not know in advance how many times something needs to repeat, only the condition under which it should keep going.

![The while loop, repeats as long as a condition stays true, no collection needed, just a condition](images/python-while-loop/1786098468550-772925761.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A simple number guessing game needed to keep asking the player to guess a secret number until they genuinely got it right, with no way to know in advance how many attempts that would take. A while loop, checking while guess != secret_number:, kept the game running exactly as many times as needed, ending naturally the moment the player finally guessed correctly.

### 1.2 The business problem

> **The business problem**
>
> A for loop needs a known collection to loop over, but many real situations need to repeat until a genuinely uncertain condition changes, with no way to know the exact number of repetitions in advance.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> The while loop repeats as long as a condition stays true, exactly the guessing game in this topic's real-life example, letting your program keep going until something genuinely changes, with no fixed count needed.

---

## 2. Core Concepts

### 2.1 The basic while loop syntax

while condition:, followed by an indented block, exactly Module 5's if syntax, keeps running that block over and over as long as the condition remains true.

### 2.2 The condition is rechecked every single pass

Unlike a for loop, Python rechecks the while condition fresh at the start of every single pass, stopping the moment it becomes false.

### 2.3 Something inside the loop must eventually change the condition

For a while loop to genuinely end, something inside its block must eventually make the condition false, exactly the player's guess changing in this topic's guessing game example.

### 2.4 The risk of an infinite loop

If nothing inside the loop ever changes the condition, the while loop runs forever, called an infinite loop, a genuinely common and important bug to watch for carefully.

| Loop Type | Repeats Based On |
|---|---|
| for loop, previous topic | Every item in an existing collection |
| while loop, this topic | A condition staying true |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a while loop safely**
>
> Write while, followed by a condition, and a colon.Indent the code that should repeat while that condition stays true.Make sure something inside the block genuinely can change the condition eventually.Python stops the loop the very next time it checks and finds the condition false.

![A condition checked, the block running and rechecking while true, the loop ending once false](images/python-while-loop/1786098470600-162734442.png)

---

## 4. Architecture & System Design

### 4.1 while loops for genuinely uncertain repetition

A while loop fits naturally wherever the number of repetitions genuinely depends on something happening during the program's own run, a user's input, a network response, or a calculation converging on an answer.

---

## 5. Examples

### 5.1 A simple example

A while loop counting up from 1 to 5.

### 5.2 A slightly bigger example

The number guessing game from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A server application uses a while loop to keep listening for incoming requests indefinitely, running while True: with an internal condition that could eventually stop it, exactly the same "keep going until something changes" pattern this topic teaches, applied to real, always-running production software.

---

## 6. Code Implementation

Here is the number guessing game from this topic, worked out fully in code.

```python
secret_number = 7
guess = 0
attempts = 0

while guess != secret_number:
    guess = int(input("Guess the secret number (1-10): "))
    attempts += 1
    if guess != secret_number:
        print("Wrong guess, try again!")

print(f"Correct! You guessed it in {attempts} attempts")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the while loop is core built-in Python syntax.
- break, covered in an upcoming topic in this module, often used to exit a while loop early from inside it.
- input(), from Module 4, commonly combined with a while loop for repeated, interactive user prompts.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles genuinely uncertain repetition where the exact count is not known in advance.
- Fits naturally for interactive programs waiting on real user input, exactly this topic's guessing game.
- Simple, direct syntax mirroring an if statement's structure, familiar from Module 5.

### 8.2 Limitations

- Genuinely risks an infinite loop if the condition never actually changes, a real, common bug.
- Less suited than a for loop specifically for processing every item in a known, existing collection.

### 8.3 Alternatives to consider

For looping over an existing, known collection, the for loop, from the previous topic, remains the clearer, more direct choice, reserve while loops for genuinely condition-based repetition.

---

## 9. Best Practices

- Always confirm something inside the loop can genuinely change the condition, avoiding an accidental infinite loop.
- Prefer a for loop over a while loop whenever you are simply processing a known, existing collection.
- Add a genuine safety limit, like a maximum attempt count, for a while loop depending on unpredictable user input.

---

## 10. Real Company Usage

Server and background service applications, exactly this topic's production example, rely on while loops constantly to keep running and responding indefinitely.

Interactive command-line tools use while loops to keep prompting a user until they provide genuinely valid input or choose to exit.

Scientific and numerical computing code commonly uses while loops for calculations that repeat until a result converges to a sufficiently accurate answer.

---

## 11. Hands-on Project

Let us build a small program simulating a simple ATM withdrawal menu, using a while loop to keep the menu running until the user genuinely chooses to exit.

```python
balance = 5000
running = True

while running:
    print(f"\nCurrent balance: Rs. {balance}")
    choice = input("Withdraw (W), Check balance (B), or Exit (E)? ").upper()

    if choice == "W":
        amount = int(input("Enter amount to withdraw: "))
        if amount <= balance:
            balance -= amount
            print(f"Withdrew Rs. {amount}. New balance: Rs. {balance}")
        else:
            print("Insufficient balance")
    elif choice == "B":
        print(f"Your balance is Rs. {balance}")
    elif choice == "E":
        running = False
        print("Thank you for using our ATM. Goodbye!")
    else:
        print("Invalid choice, please try again")
```

Run this program and interact with the menu, watching the while loop keep the whole program running until you genuinely choose to exit, exactly the kind of real, interactive, condition-based repetition this topic's pattern is built for.

---

## 12. Production Tips & Debugging

- If a program seems to hang, check whether a while loop's condition genuinely has a way to become false.
- Add a print statement of the condition's current value inside the loop while debugging an unexpected infinite loop.
- Consider a maximum iteration safety limit for any while loop whose end condition depends on unpredictable external input.

> **Common mistake**
>
> Writing while count < 10: but forgetting to actually increment count anywhere inside the loop's block, causing the condition to remain true forever and the program to hang in a genuine infinite loop.

---

## 13. Summary

The while loop repeats as long as a condition stays true, exactly the guessing game in this topic's real-life example, letting your program keep going until something genuinely changes, with no fixed count needed.

- Something inside the loop must eventually change the condition, or the loop runs forever.
- It suits genuinely uncertain repetition, while the for loop suits processing a known, existing collection.
- The next topic covers range(), a built-in function that generates a sequence of numbers, often used together with a for loop to repeat something a fixed number of times.
