# continue

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/continue

Not every unwanted case inside a loop deserves stopping the whole loop over. Often a single iteration just needs to be skipped, like an invalid entry in a list of otherwise valid data, while every other iteration should keep running normally.  
The **continue** statement handles exactly that. It skips whatever code remains in the current pass through the loop and jumps straight to the next iteration, without touching the loop itself.

---

## 1. What continue Does

A **continue** statement immediately stops executing the rest of the current iteration's code and moves on to the loop's next iteration. Unlike break, the loop itself is completely unaffected, it keeps running exactly as it would have anyway, just skipping the remainder of this one pass.

![When continue is reached, any remaining code in that pass through the loop is skipped and execution jumps straight to the next iteration](images/continue/1784220769161-437706827.png)

*The loop keeps going, only the rest of the current iteration is abandoned.*

```java
public class BasicContinue {
    public static void main(String[] args) {
        for (int i = 0; i < 10; i++) {
            if (i % 2 == 0) {
                continue;
            }
            System.out.println(i);
        }
    }
}
```

---

## 2. continue Skips to the Next Iteration, Not the Whole Loop

The core distinction between continue and break is where control ends up. break sends control to the line right after the loop entirely, ending it. continue sends control back to the loop's own next iteration, condition check included, the loop is still very much running.

![Even indices trigger continue and skip their print statement entirely, but the loop still moves on and odd indices print normally](images/continue/1784220771209-325914152.png)

*The loop never stops, it only ever skips the rest of one specific pass at a time.*

> **continue does not skip the update in a for loop**
>
> In a for loop specifically, continue jumps to the update expression before checking the condition again, it does not bypass it. This is different from a while loop, covered in the next section, where the update has to be written carefully or continue can skip it entirely.

---

## 3. continue in for vs while: A Common Infinite Loop Trap

A for loop's update expression is part of the loop's own header, so continue always runs it automatically before the condition is checked again. A while loop has no such built-in update, continue jumps straight to the condition, and any update statement written after the continue in the loop body never runs at all on that pass.  
This is a genuinely easy way to accidentally write an infinite while loop, since the code looks correct and even runs successfully for a while before getting stuck.

![In a for loop continue safely runs the update expression from the header, but in a while loop continue skips straight to the condition, bypassing any update written below it](images/continue/1784220773131-836905594.png)

*The fix for a while loop is placing the update before the continue can ever skip past it.*

```java
public class ContinueWhileBug {
    public static void main(String[] args) {
        int i = 0;
        // BUG: continue skips the i++ below, i never changes past 2
        while (i < 5) {
            if (i == 2) {
                continue;
            }
            System.out.println(i);
            i++;
        }
    }
}
```

```java
public class ContinueWhileFixed {
    public static void main(String[] args) {
        int i = -1;
        while (i < 4) {
            i++; // runs first, every single time, continue cannot skip it
            if (i == 2) {
                continue;
            }
            System.out.println(i);
        }
    }
}
```

> **Move the update ahead of any continue in a while loop**
>
> Placing the statement that changes the condition variable at the very top of the while loop's body, before any continue could possibly run, guarantees it always executes on every single pass, closing off this entire category of bug.

---

## 4. Labeled continue for Nested Loops

A plain continue only affects the loop it is directly written inside, moving that loop to its own next iteration. Sometimes the goal is bigger, skipping the rest of an entire outer iteration, inner loop included, the moment something inside the inner loop signals it should be skipped. A **labeled continue** does exactly this.  
Just like a labeled break, a label is written as an identifier followed by a colon, directly before the loop it names. Writing continue followed by that label jumps straight to the next iteration of the labeled loop, abandoning whatever remained of the inner loop entirely.

![The moment the inner loop finds a value that should be skipped, continue outer abandons the rest of the inner loop and jumps straight to the outer loop’s next iteration](images/continue/1784220774793-9371701.png)

*Without the label, only the inner loop would move to its next value, the outer loop would not skip ahead.*

```java
public class SkipRowWithLabeledContinue {
    public static void main(String[] args) {
        int[][] grid = {
            {1, 2, 3},
            {4, -5, 6},
            {7, 8, 9}
        };

        outer:
        for (int row = 0; row < grid.length; row++) {
            for (int col = 0; col < grid[row].length; col++) {
                if (grid[row][col] < 0) {
                    System.out.println("Skipping row " + row + ", it has a negative value");
                    continue outer;
                }
                System.out.println(grid[row][col]);
            }
        }
    }
}
```

> **Labeled continue is far rarer than labeled break**
>
> Skipping an entire outer iteration from deep inside a nested loop is a genuinely less common need than stopping everything with a labeled break. When it does come up, though, like abandoning an entire row of data the moment it is found to be invalid, there is rarely a cleaner alternative.

---

## 5. break vs continue Comparison

Since break and continue are both used inside loop bodies, often guarded by a similar looking if condition, it is worth having their difference laid out side by side rather than relying on memory alone.

| Aspect | break | continue |
|---|---|---|
| What it does | Exits the loop entirely | Skips to the next iteration of the loop |
| Rest of the current iteration | Never runs | Never runs |
| Remaining iterations after this one | Never run | Still run, starting from the next one |
| Labeled version | break label exits a specific named loop | continue label jumps to the next iteration of a specific named loop |

---

## 6. A Real World Example: Filtering Invalid Entries

Skipping invalid or unwanted entries while summarizing a larger data set, like averaging only the valid scores in a list that also contains a few bad, negative placeholder values, is a natural and common fit for continue. There is no reason to stop processing the rest of the data just because one entry should not count.

![Invalid, negative values trigger continue and never reach the running sum, while every valid value gets added in as the loop continues normally](images/continue/1784220776330-735049416.png)

*The loop finishes the entire list, only individual bad entries are skipped.*

```java
public class SumValidScoresOnly {
    public static void main(String[] args) {
        int[] scores = {85, -1, 92, -5, 78};
        int sum = 0;
        int validCount = 0;

        for (int score : scores) {
            if (score < 0) {
                continue; // skip invalid entries entirely
            }
            sum += score;
            validCount++;
        }

        double average = (double) sum / validCount;
        System.out.println("Average of valid scores: " + average);
    }
}
```

---

## 7. Key Takeaways

- A **continue** statement skips whatever code remains in the current loop iteration and jumps straight to the next one, the loop itself keeps running.
- The key difference from break is that continue never stops the loop, it only ever abandons the rest of one specific pass through it.
- In a for loop, continue still safely runs the update expression from the header, but in a while loop it can skip an update written after it, risking an infinite loop.
- A **labeled continue**, written as continue followed by a label name, jumps to the next iteration of a specific named outer loop from deep inside a nested inner loop.
- Filtering out invalid entries while still processing every other value in a larger data set is one of the most common genuine uses of continue.
- Placing the statement that updates a while loop's condition variable before any continue that could skip it is the reliable fix for continue-related infinite loops.
