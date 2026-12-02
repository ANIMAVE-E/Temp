# for Loop

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/for-loop

Some tasks need to run a fixed, known number of times, counting up from a starting point to an ending point. Writing that counter by hand with a **while** loop works, but the three moving pieces, the starting value, the stopping condition, and the step, end up scattered across different lines.  
The **for** loop exists exactly for this shape of repetition. It bundles initialization, condition, and update into a single header, so all three pieces that control the loop live in one place instead of being spread across the loop body.

---

## 1. What Is a for Loop

A **for** loop repeats a block of code a controlled number of times, using a header made of three parts separated by semicolons: an **initialization**, a **condition**, and an **update**.  
Java evaluates the initialization exactly once, then repeatedly checks the condition before each pass through the body, running the update after every pass. As soon as the condition evaluates to false, the loop exits and control moves to the line right after it.

![A for loop initializes once, checks its condition, runs the body if true, runs the update, then checks the condition again until it is false](images/for-loop/1784220047226-600526164.png)

*The condition is always checked before the body runs, never after.*

```java
public class BasicForLoop {
    public static void main(String[] args) {
        for (int i = 0; i < 5; i++) {
            System.out.println("i is " + i);
        }
    }
}
```

---

## 2. Anatomy of the for Loop Header

Each of the three parts in a for loop's header has a distinct job, and understanding what each one does independently makes the whole loop easy to reason about.  
The **initialization** declares and sets up a loop control variable, and runs only once, right before the loop begins. The **condition** is a boolean expression checked before every iteration, including the very first one, and the loop continues only while it stays true. The **update** runs at the end of every iteration, typically incrementing or decrementing the control variable.

| Part | When it runs | Typical content |
|---|---|---|
| Initialization | Once, before the loop starts | int i = 0 |
| Condition | Before every iteration, including the first | i less than some limit |
| Update | After every iteration body completes | i++ or i-- |

![The for header splits into initialization, condition, and update, each with a different job and a different timing](images/for-loop/1784220050480-619761462.png)

*All three parts are separated by semicolons, and each one has exactly one job.*

> **Forgetting a semicolon is a compile error**
>
> The two semicolons separating the three parts of a for header are mandatory even when a part is left empty, as in a loop like for(;condition;). Leaving one out, or replacing it with a comma, will not compile at all, so the compiler catches this mistake immediately rather than letting it slip into runtime behavior.

---

## 3. Execution Order Step by Step

The exact order for loop pieces run in surprises many beginners the first time they trace through one by hand. The initialization runs first, and only once, no matter how many times the loop body ends up executing.  
After that, Java repeats a fixed cycle: check the condition, run the body if the condition is true, run the update, then check the condition again. The update always runs after the body, never before it, and the very last thing that happens before the loop exits is a condition check that evaluates to false.

![The for loop cycles through check condition, run body, run update, then checks the condition again, exiting only when the condition is false](images/for-loop/1784220054436-312541287.png)

*Initialization happens exactly once, everything else repeats.*

```java
public class TraceExecutionOrder {
    public static void main(String[] args) {
        for (int i = 0; i < 3; i++) {
            System.out.println("body running, i is " + i);
        }
        // Output:
        // body running, i is 0
        // body running, i is 1
        // body running, i is 2
        // after i becomes 3, the condition i < 3 is false, so the loop exits
    }
}
```

---

## 4. Common Off-By-One Mistakes

An **off-by-one error** happens when a loop's condition runs one iteration too many or one too few, usually because of a small mix-up between **less than** and **less than or equal to**. This is one of the single most common bugs beginners write, and it often does not throw an error immediately, or throws one that seems to come from nowhere.  
When looping over an array by index, a valid index only ever goes up to the array's length minus one, since indices start counting at zero. Using less than or equal to the array's length instead of strictly less than reaches one index past the end.

![An array of length 5 has valid indices 0 through 4, using i less than or equal to 5 tries an invalid index and throws, using i less than 5 stays correct](images/for-loop/1784220060301-383016428.png)

*The length of an array is always one more than its highest valid index.*

```java
public class OffByOneBug {
    public static void main(String[] args) {
        int[] scores = {90, 85, 78, 92, 88};

        // BUG: <= reaches index 5, which does not exist
        // for (int i = 0; i <= scores.length; i++) {
        //     System.out.println(scores[i]);
        // }

        // Correct: < stops at index 4, the last valid index
        for (int i = 0; i < scores.length; i++) {
            System.out.println(scores[i]);
        }
    }
}
```

> **The fix is almost always a one character change**
>
> Swapping less than or equal to for strictly less than, or the other way around depending on the intent, is usually all it takes to fix an off-by-one bug. The habit that prevents it is deciding up front whether the loop should run length times, ending at index length minus one, or run a different, explicitly counted number of times.

---

## 5. Multiple Variables and Optional Parts

A for header is not limited to one variable. The initialization and update parts can each hold multiple comma separated expressions, letting two counters move together through the same loop, one counting up while another counts down.  
All three parts of a for header are technically optional. Leaving all of them empty, written as for(;;), produces a loop with no built-in stopping condition at all, meaning it runs forever unless a break statement or a return inside the body stops it.

```java
public class TwoCounters {
    public static void main(String[] args) {
        for (int i = 0, j = 10; i < j; i++, j--) {
            System.out.println("i is " + i + ", j is " + j);
        }
    }
}
```

![Two variables, i counting up and j counting down, are both updated in the same for header until the condition i less than j becomes false](images/for-loop/1784220062913-874508730.png)

*A comma separates multiple initialization or update expressions inside the same header.*

---

## 6. A Real World Example: Summing an Array

Adding up every value in a list of numbers, like a set of exam scores or a shopping cart's item prices, is a task that comes up constantly in real programs, and a for loop is the natural tool for it whenever the exact number of elements is already known from the array's length.

![Starting from sum equal to zero, each iteration of the for loop adds one more array element into sum until the loop has visited every index](images/for-loop/1784220065046-961593425.png)

*The accumulator variable sum is declared once, outside the loop, so its value survives across every iteration.*

```java
public class SumAndAverage {
    public static void main(String[] args) {
        int[] scores = {90, 85, 78, 92, 88};
        int sum = 0;

        for (int i = 0; i < scores.length; i++) {
            sum += scores[i];
        }

        double average = (double) sum / scores.length;
        System.out.println("Total: " + sum);
        System.out.println("Average: " + average);
    }
}
```

---

## 7. Key Takeaways

- A **for** loop bundles initialization, condition, and update into one header, keeping all three moving parts of a counted loop in a single place.
- Execution always follows the same cycle: initialize once, then repeatedly check the condition, run the body, and run the update, exiting the moment the condition is false.
- An **off-by-one error**, usually confusing less than with less than or equal to, is one of the most common for loop bugs and often the cause of an out of bounds exception.
- A for header can hold multiple comma separated expressions in its initialization and update parts, letting more than one variable move together through the loop.
- All three parts of a for header are optional, and leaving them all empty produces an infinite loop unless something inside the body stops it.
- A for loop is the natural choice whenever the number of iterations is known ahead of time, such as looping over every index of an array.
