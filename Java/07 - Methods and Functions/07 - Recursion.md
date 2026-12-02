# Recursion

*Java › Methods and Functions*

Source: https://algorithmxlr8.io/languages/java/module-7-methods-and-functions/recursion

**Recursion** is a method solving a problem by calling itself, on a smaller version of the same problem, until it reaches a version simple enough to answer directly. It can feel almost magical the first time it clicks, and genuinely confusing right up until it does.  
This topic builds recursion up carefully: what a base case and recursive case actually are, what really happens on the call stack while a recursive method runs, two classic worked examples, the real risk of stack overflow, and, just as importantly, when recursion is genuinely the right tool versus when a simple loop is the better choice.

---

## 1. What Is Recursion?

A **recursive method** is a method that calls itself, directly or indirectly, as part of doing its own work. This is not a special language feature, it is just an ordinary method call, it just happens that the method being called is the same one currently running. What makes this useful, rather than an infinite loop, is that each recursive call is made on a **smaller or simpler version** of the original problem, so the calls eventually shrink down to something trivial to answer.

A classic mental model is a set of Russian nesting dolls. Opening one doll reveals a smaller, structurally identical doll inside, and you keep opening dolls the same way until you reach the smallest one, which does not open further. Recursion works the same way: the same logic applied over and over to a shrinking version of the problem, until the shrinking stops.

---

## 2. Base Case and Recursive Case

Every correct recursive method needs exactly two kinds of logic. The **base case** is the simplest possible version of the problem, small enough to answer directly, with no further recursive calls at all. The **recursive case** is everything else: it breaks the current problem down into a smaller version of itself, calls the method again on that smaller version, and combines that result into an answer for the current call.

![factorial checks for its base case first, and only makes a recursive call when it is not yet at the base case](images/recursion/1784221707690-525570276.png)

*Without a base case, a recursive method has no way to ever stop calling itself. The base case is what makes recursion finite instead of infinite.*

```java
public class Factorial {

    public static int factorial(int n) {
        if (n == 0) {
            return 1; // base case
        }
        return n * factorial(n - 1); // recursive case
    }
}
```

> **The base case must actually be reachable**
>
> It is not enough to write a base case, every recursive call must genuinely move **closer** to it. If factorial(n-1) were mistakenly written as factorial(n), the base case would exist in the code but would never actually be reached, since n would never change.

---

## 3. Visualizing the Call Stack

Each time a method calls itself, Java does not overwrite the current call, it pushes a brand new **stack frame** on top of the call stack, with its own completely separate copy of that call's local variables and parameters. The original call is paused, still sitting on the stack underneath, waiting for the new call to finish and return a value before it can continue.

![Calling factorial of 4 pushes a new stack frame for factorial of 3, then 2, then 1, then 0, each one waiting on the next](images/recursion/1784221710209-314103192.png)

*The call stack grows one frame deeper with every recursive call, all the way down until the base case is finally reached.*

Once the base case is reached and returns a real value, the stack starts **unwinding**: each paused call resumes exactly where it left off, now with the return value it was waiting for, computes its own result, and returns that result to whichever call is waiting just below it.

![factorial of 0 returns 1, and each paused call above it multiplies that result by its own n as the stack unwinds](images/recursion/1784221711795-338967860.png)

*Unwinding is the mirror image of the growth phase: each frame finishes and pops off the stack, handing its result down to the frame that called it.*

---

## 4. Classic Example: Factorial

The factorial of a non-negative integer n, written n!, is the product of every whole number from 1 up to n, with 0! defined as 1. It is one of the cleanest possible introductions to recursion because its own mathematical definition is already written recursively: n! is n times (n minus 1)!, bottoming out at 0! equals 1.

```java
public class Factorial {

    public static int factorial(int n) {
        if (n == 0) {
            return 1;
        }
        return n * factorial(n - 1);
    }

    public static void main(String[] args) {
        System.out.println(factorial(4)); // prints 24
        System.out.println(factorial(0)); // prints 1
    }
}
```

| Call | Waiting On | Eventually Returns |
|---|---|---|
| factorial(4) | factorial(3) | 24 |
| factorial(3) | factorial(2) | 6 |
| factorial(2) | factorial(1) | 2 |
| factorial(1) | factorial(0) | 1 |
| factorial(0) | nothing, this is the base case | 1 |

---

## 5. Classic Example: Fibonacci

The Fibonacci sequence, 0, 1, 1, 2, 3, 5, 8, and onward, is defined so that each number is the sum of the two before it. Written recursively, fib(n) is fib(n-1) plus fib(n-2), with fib(0) equal to 0 and fib(1) equal to 1 as the two base cases. Unlike factorial, this recursion is interesting because each call branches into **two** further recursive calls, not just one.

```java
public class Fibonacci {

    public static int fib(int n) {
        if (n == 0) return 0; // base case
        if (n == 1) return 1; // base case
        return fib(n - 1) + fib(n - 2); // two recursive calls
    }

    public static void main(String[] args) {
        for (int i = 0; i <= 6; i++) {
            System.out.print(fib(i) + " ");
        }
        // prints: 0 1 1 2 3 5 8
    }
}
```

![fib of 4 branches into fib of 3 and fib of 2, and those branch further, until every branch hits a base case](images/recursion/1784221713309-39956695.png)

*Each call to fib spawns two more calls, forming a branching tree rather than a single straight chain like factorial.*

> **This naive version recomputes the same values repeatedly**
>
> Look closely at the tree: fib(2) gets computed more than once, as part of both the fib(3) branch and the fib(2) branch. For larger n, this naive recursive Fibonacci becomes extremely slow, since the number of calls roughly doubles with every increase in n. Techniques covered later in this course, like memoization, fix this by remembering results already computed.

---

## 6. Stack Overflow: The Real Risk of Recursion

The call stack is not unlimited. Every stack frame uses real memory, and the JVM enforces a maximum stack depth. A recursive method that never reaches its base case, whether because the base case is missing entirely or because a bug prevents the problem from ever actually shrinking toward it, will keep pushing new frames until the stack runs out of room, at which point the JVM throws a **StackOverflowError** and the program crashes.

```java
public class Broken {

    public static void countDown(int n) {
        System.out.println(n);
        countDown(n - 1); // never checks for a base case, never stops
    }

    public static void main(String[] args) {
        countDown(5); // eventually throws StackOverflowError
    }
}
```

![Without a base case, countDown keeps calling itself, the stack keeps growing, and eventually the JVM throws StackOverflowError](images/recursion/1784221714958-912266935.png)

*This is the single most common recursion bug: a missing or unreachable base case turns useful recursion into a guaranteed crash.*

> **Even correct recursion has limits**
>
> Even a correctly written recursive method can hit StackOverflowError if it is given an input that requires an extremely large number of nested calls, since each open call still occupies a stack frame until it returns. This is one real reason iteration is sometimes preferred over recursion for very large inputs.

---

## 7. Recursion vs Iteration: Choosing the Right Tool

Almost anything recursion can do, a loop can also do, and for straightforward counting or accumulating tasks, like summing the numbers from 1 to n, a plain loop is usually simpler, faster, and safer, with no risk of stack overflow at all. Recursion earns its keep on a different kind of problem: ones that are naturally **self-similar**, where each piece of the problem looks like a smaller copy of the whole.

![A folder containing files and subfolders, where each subfolder has the exact same shape as the top-level folder](images/recursion/1784221716540-21911251.png)

*Tree-shaped and self-similar problems, like navigating nested folders, are exactly where recursion tends to produce far cleaner code than an equivalent loop.*

| Situation | Better Fit |
|---|---|
| Summing numbers in a simple range | Iteration, a straightforward loop is simpler and uses constant stack space. |
| Walking a tree or nested folder structure of unknown depth | Recursion, the self-similar structure maps naturally onto recursive calls. |
| Very large inputs where stack depth is a real concern | Iteration, to avoid StackOverflowError entirely. |
| Algorithms naturally defined recursively, like many sorting algorithms | Recursion, since forcing them into a loop often makes the code harder to follow, not easier. |

---

## 8. Common Mistakes with Recursion

- **Missing a base case entirely**: guarantees infinite recursion and a StackOverflowError.
- **A base case that is never actually reached**: the code checks for it, but the recursive call never moves the input closer to it.
- **Doing far more repeated work than necessary**: the naive Fibonacci example recomputes the same smaller calls many times over.
- **Using recursion for simple, flat, countable tasks**: this works, but often makes the code harder to read and slower than a plain loop would have been.
- **Forgetting each recursive call has its own separate copy of local variables**: a common source of confusion when a value seems to reset between calls, it never actually shared state to begin with.

---

## 9. Key Takeaways

- Recursion is a method calling itself on a smaller version of the same problem, until it reaches a base case simple enough to answer directly.
- Every recursive method needs a base case that stops the recursion, and a recursive case that genuinely shrinks the problem toward that base case.
- Each recursive call pushes a new stack frame with its own local variables, and results flow back down as the stack unwinds after the base case is reached.
- Factorial is a clean single-branch recursion example, while Fibonacci demonstrates branching recursion, along with the real cost of recomputing the same values.
- A missing or unreachable base case, or simply too much recursion depth, causes a StackOverflowError, a real and common runtime crash.
- Recursion shines on naturally self-similar, tree-shaped problems. Plain iteration is usually simpler and safer for straightforward counting or accumulating tasks.
