# Recursion

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-recursion

Recursion is when a method solves a problem by calling itself on a smaller piece of the same problem. Each call waits for the smaller call to finish and then builds its own answer. Trees and folders and many interview puzzles are much easier to express this way.

![Factorial of 3 calls Factorial of 2 which calls the base case Factorial of 1 and the results 1 then 2 then 6 come back up](../images/csharp-recursion/overview.png)

*Calls go down to the base case and results come back up*

This lesson explains the two parts every recursive method needs. You will trace the call stack for factorial and see what happens when the base case is missing. You will also learn when a plain loop is the better choice.

---

## 1. Why Recursion Exists

Some problems contain smaller copies of themselves.

### 1.1 A story from Hoshiarpur

> 💡 **Step by Step**
> 
> - Simran runs a wedding photo studio in Hoshiarpur and Gurpreet manages her storage.
> - Each wedding folder holds event folders and each event folder holds more folders of photos.
> - A loop could not know how deep the folders go so his first script missed photos.
> - He wrote one method that counts photos in a folder and calls itself for every subfolder.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a long queue at a cinema hall where you want to know your position. You ask the person in front and they ask the person in front of them. The first person in line says one and each person adds one on the way back.
> 
> **Asking the person in front is the recursive call. The first person who simply knows the answer is the base case of the method. Adding one on the way back is the work done after the call returns.**

---

## 2. The Two Parts of Recursion

Every correct recursive method has a base case and a recursive case that calls itself.

```csharp
static long Factorial(int n)
{
    if (n <= 1)
    {
        return 1;
    }
    return n * Factorial(n - 1);
}
```

| Part | Role | In Factorial |
|---|---|---|
| Base case | Stops the recursion with a direct answer | `n <= 1` gives 1 |
| Recursive case | Calls itself on a smaller input | `n * Factorial(n - 1)` |
| Progress | Each call moves toward the base case | n drops by one every time |

If any of these is missing the method never stops. The usual bug is a base case that the input can skip over such as checking `n == 0` when n starts negative.

---

## 3. How It Works Inside

Each call gets its own stack frame with its own copy of the parameters.

1. `Factorial(3)` pushes a frame and calls `Factorial(2)` before it can multiply.
2. `Factorial(2)` pushes another frame and calls `Factorial(1)`.
3. `Factorial(1)` hits the base case and returns 1 without another call.
4. The frames pop one by one and each finishes its multiplication to give 2 and then 6.

### 3.1 When the base case is missing

The stack has a fixed size and every frame takes space from it.

![A method with no base case keeps pushing frames until the stack of about 1 MB runs out and StackOverflowException ends the process](../images/csharp-recursion/overflow.png)

*Missing base case leads to a stack overflow*

In .NET a `StackOverflowException` cannot be caught. The whole process stops at once. C# also does not promise tail call optimisation so even correct recursion that goes tens of thousands of levels deep can overflow.

---

## 4. Full Demo Program

This program runs five small recursive methods. It needs .NET 10 or newer to run with `dotnet run rec.cs`.

```csharp
Console.WriteLine(Rec.Factorial(5));
Console.WriteLine(Rec.DigitSum(9475));
Console.WriteLine(Rec.Power(2, 10));
Console.WriteLine(Rec.Reverse("Simran"));
Rec.Countdown(3);

static class Rec
{
    public static long Factorial(int n) => n <= 1 ? 1 : n * Factorial(n - 1);

    public static int DigitSum(int n) => n < 10 ? n : n % 10 + DigitSum(n / 10);

    public static long Power(long b, int e)
    {
        if (e == 0)
        {
            return 1;
        }
        long half = Power(b, e / 2);
        return e % 2 == 0 ? half * half : half * half * b;
    }

    public static string Reverse(string s) => s.Length <= 1 ? s : Reverse(s.Substring(1)) + s[0];

    public static void Countdown(int n)
    {
        if (n == 0)
        {
            Console.WriteLine("Go");
            return;
        }
        Console.WriteLine(n);
        Countdown(n - 1);
    }
}
```

The output is below.

```plaintext
120
25
1024
narmiS
3
2
1
Go
```

1. `Factorial(5)` multiplies 5 by 4 by 3 by 2 by 1 to get 120.
2. `DigitSum` peels off the last digit with `% 10` and recurses on the rest so 9475 gives 25.
3. `Power` halves the exponent on each call so 2 to the 10 needs only five levels.
4. `Reverse` moves the first letter to the end after reversing the rest.
5. `Countdown` prints before it recurses so the numbers appear in falling order.

Try these changes yourself.

- Move the print in `Countdown` below the recursive call and predict the new order.
- Write `Fib(n)` recursively and time `Fib(40)` to feel the cost of repeated work.
- Call `Factorial(25)` and notice the overflow of `long` which is a different problem from stack overflow.

---

## 5. Recursion or a Loop

Most recursive methods can also be written with a loop.

| Use recursion when | Use a loop when |
|---|---|
| The data is a tree or nested folders | You walk a flat list or a range of numbers |
| Divide and conquer splits the work | The depth could reach many thousands |
| The recursive version is much clearer | Speed and memory matter most |

---

## 6. Common Mistakes

These cause most recursion bugs.

- Forgetting the base case or writing one the input can skip.
- Not making the input smaller on each call.
- Recomputing the same values again and again as in naive Fibonacci.
- Using recursion for very deep inputs and crashing with a stack overflow.

> **Golden Rule**
> 
> Write the base case first. Then make sure every recursive call moves closer to it.

---

## 7. Interview Questions

Recursion questions show up in nearly every coding round.

| Question | Short answer |
|---|---|
| What is a base case? | The condition where the method answers directly without calling itself |
| What happens without a base case in .NET? | StackOverflowException ends the process and cannot be caught |
| Does C# guarantee tail call optimisation? | No. Deep recursion can still overflow the stack |
| How do you speed up naive recursive Fibonacci? | Store results you already computed which is called memoisation |
| Can every recursive method be written as a loop? | Yes. Sometimes with an explicit stack data structure |

---

## 8. Quick Revision

Remember these points.

- A recursive method calls itself on a smaller input.
- It needs a base case and a recursive case that makes progress.
- Each call has its own stack frame and its own parameters.
- A missing base case crashes the process with a stack overflow.
- Prefer loops for flat data and very deep inputs.

This completes Module 7. The next lesson **Single Dimensional Arrays** starts Module 8 and shows how to store many values of one type in a single variable.

