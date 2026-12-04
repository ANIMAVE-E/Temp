# The do while Loop

*C# › Loops*

Source: https://algorithmxlr8.io/languages/csharp/module-6-loops/csharp-the-do-while-loop

Some jobs must happen at least once before you can decide whether to repeat them. A menu has to be shown before the user can choose to exit. A message must be sent before you know if it failed. The do while loop runs its body first and checks the condition after each pass.

![The loop starts by running the body which shows the menu then checks if the choice is not 3 and repeats while True and exits when False](../images/csharp-the-do-while-loop/overview.png)

*A do while loop runs the body before the check*

This lesson covers the syntax of do while and the semicolon it needs. You will see how it differs from while and when it fits better. You will also meet a scope rule that surprises many learners.

---

## 1. Work First and Check After

Some questions only make sense after the first attempt.

### 1.1 A story from Dhamtari

> 💡 **Step by Step**
> 
> - Dilip runs a rice mill in Dhamtari with a small console tool for the weighbridge operator.
> - The tool shows a menu with options to weigh a truck or print a slip or exit.
> - His first version used a while loop and needed a dummy value so the menu would show the first time.
> - His daughter Chitra switched to do while so the menu always shows once and repeats until the operator picks exit.

### 1.2 At least once

Its body always runs one time. Only then is the condition checked. That removes the need for fake starting values. Without it you would have to set the menu choice to some dummy text just to get into a while loop for the first time.

> 💡 **Think of It Like This**
> 
> Think of tasting a curry while cooking. You always taste it once. Only after tasting do you decide whether it needs more salt and another taste.
> 
> **Tasting is the body of the loop. Deciding if it needs more salt is the condition. You never decide before the first taste which is why the body always runs at least once.**

---

## 2. Syntax

The condition sits after the body and ends with a semicolon.

```csharp
do
{
    choice = ReadChoice();
} while (choice != "3");
```

| Point | Detail |
|---|---|
| Body runs first | The condition is checked after each pass |
| Minimum passes | One |
| Semicolon | Required after the closing bracket of the condition |
| Typical use | Menus and retries and checks that need one attempt |

### 2.1 The scope rule

A variable declared inside the braces is not visible in the condition. Writing `string choice = ...` inside the body and then `while (choice != "3")` does not compile. Declare the variable before the do keyword and assign it inside.

---

## 3. while Versus do while

The only difference is when the first check happens.

![With stock at 0 a while loop checks first and runs zero times while the do form starts with the body and checks afterwards so it runs once](../images/csharp-the-do-while-loop/compare.png)

*The same condition in two loops*

In practice do while is less common than the other two loops. Most loops in real code can legally run zero times. Menus and retries and some numeric routines such as counting digits are the main places where the first pass must always happen.

Pick while when zero passes is a valid outcome. Pick do while when the first pass must always happen.

---

## 4. A Demo with a Menu and Retries

This program runs four do while loops. The menu uses a fixed list of choices in place of typing so the run is repeatable. It needs .NET 10 or newer to run as a single file.

```csharp
string[] choices = ["2", "1", "3"];
int pick = 0;
string choice;
do
{
    choice = choices[pick];
    pick++;
    Console.WriteLine($"Menu shown and user chose {choice}");
} while (choice != "3");
Console.WriteLine("Exited the menu");

int attempts = 0;
bool sent;
do
{
    attempts++;
    sent = attempts == 2;
    Console.WriteLine($"Attempt {attempts}: {(sent ? "sent" : "failed")}");
} while (!sent && attempts < 3);

int stock = 0;
do
{
    Console.WriteLine($"Checked stock once: {stock}");
} while (stock > 0);

int n = 0;
int digits = 0;
do
{
    digits++;
    n /= 10;
} while (n != 0);
Console.WriteLine($"Digits in 0: {digits}");
```

Save it as menu.cs and run `dotnet run menu.cs`. The output is below.

```plaintext
Menu shown and user chose 2
Menu shown and user chose 1
Menu shown and user chose 3
Exited the menu
Attempt 1: failed
Attempt 2: sent
Checked stock once: 0
Digits in 0: 1
```

1. The menu shows for choices 2 and 1 and 3. After 3 the condition is False so the loop ends.
2. The send loop fails on attempt 1 and succeeds on attempt 2 so `!sent` stops it.
3. The attempts limit of 3 would stop the loop even if every send failed.
4. The stock check runs once even though stock is 0.
5. Counting digits of 0 gives 1 which is correct. A while loop would have given 0.

Try these changes yourself.

- Set n to 4520 and check that the digit count is 4.
- Make every send fail and confirm the loop stops after 3 attempts.
- Move the declaration of choice inside the body and read the error.

---

## 5. Common Mistakes

These trip people up with this loop.

- Forgetting the semicolon after the condition.
- Declaring the loop variable inside the body where the condition cannot see it.
- Using do while when zero passes would be correct and then running work that should not happen.
- Writing a retry loop with no attempt limit.

> **Golden Rule**
> 
> Use do while only when the body must run at least once. Always give retry loops a maximum number of attempts.

---

## 6. Interview Questions

These checks are common.

| Question | Answer |
|---|---|
| Difference between while and do while? | while checks first and do while checks after one pass |
| Minimum passes of this loop? | One |
| Is a semicolon needed after the condition? | Yes |
| Can the condition see a variable declared in the body? | No. Declare it before the loop |
| Give a typical use of do while | A menu that must show at least once |

---

## 7. Quick Revision

Remember these points.

- The body comes first and the check comes after.
- It always runs at least once.
- A semicolon follows the condition.
- Declare loop state before the do keyword.
- Retry loops need an attempt limit.

The next lesson **The foreach Loop** walks through every item of a collection without an index.

