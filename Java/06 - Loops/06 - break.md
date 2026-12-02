# break

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/break

A loop normally keeps running until its own condition becomes false, checking that condition on its own schedule. Sometimes, though, something happens inside the loop body itself that makes continuing pointless, like finding the exact value a search was looking for.  
The **break** statement handles exactly that, stopping a loop immediately from the inside, the moment it runs, regardless of what the loop's own condition would otherwise say.

---

## 1. What break Does

A **break** statement immediately exits the loop it is directly inside, skipping the rest of the current iteration's code and every remaining iteration entirely. Control jumps straight to the line of code right after the loop, as if the loop's condition had just become false.

![When a break statement is reached inside a running loop, the loop exits immediately, skipping any remaining code in that pass and every future iteration](images/break/1784220639685-262065951.png)

*break does not finish the current iteration first, it exits the instant it runs.*

```java
public class BasicBreak {
    public static void main(String[] args) {
        for (int i = 0; i < 10; i++) {
            if (i == 5) {
                break;
            }
            System.out.println(i);
        }
        System.out.println("Loop stopped early at i = 5");
    }
}
```

> **break belongs to loops and switch alike**
>
> The break keyword is not exclusive to loops, it also appears inside switch statements to stop fall through between cases. Its core behavior, immediately exiting the nearest enclosing block it is allowed inside of, is the same idea in both places.

---

## 2. break Inside a Loop: Stopping a Search Early

The most common real reason to use break is stopping a search the moment its answer is found. Once a matching value has been located, checking the rest of the array or collection only wastes time, since the result cannot change by continuing to look.

![The loop checks index 0 and index 1 without a match, finds the target at index 2 and runs break, and never even looks at indices 3 and 4](images/break/1784220641843-260671663.png)

*Every iteration skipped after the match is work that break saved.*

```java
public class LinearSearchWithBreak {
    public static void main(String[] args) {
        int[] values = {4, 7, 2, 9, 1};
        int target = 2;
        int foundIndex = -1;

        for (int i = 0; i < values.length; i++) {
            if (values[i] == target) {
                foundIndex = i;
                break; // no need to keep scanning once found
            }
        }

        System.out.println("Found at index: " + foundIndex);
    }
}
```

> **break saves real work, not just lines of code**
>
> On a large array, stopping the instant a match is found instead of checking every remaining element can be the difference between a search that finishes instantly and one that keeps scanning millions of unnecessary values.

---

## 3. break Inside switch vs Loop

A break statement always exits the **nearest enclosing** switch or loop, never anything further out. When a switch statement is itself written inside a loop, a break inside one of that switch's cases exits only the switch, the surrounding loop is completely unaffected and simply continues on to its next iteration.

| Where break appears | What it exits |
|---|---|
| Inside a loop (for, while, do-while) | That loop only |
| Inside a switch statement | That switch block only |
| Inside a switch that is itself inside a loop | Only the switch, the loop keeps running |
| Inside a loop, written as break label | The labeled loop, even from inside a nested inner loop |

![A break inside a switch case only exits the switch, while a break directly inside a loop exits the whole loop, since break always targets its nearest enclosing switch or loop](images/break/1784220643331-926924220.png)

*The rule is always the same, break targets whichever is closest, a switch or a loop, never both at once.*

```java
public class BreakInSwitchVsLoop {
    public static void main(String[] args) {
        for (int i = 1; i <= 3; i++) {
            switch (i) {
                case 2:
                    System.out.println("Skipping detailed handling for 2");
                    break; // exits only the switch, the for loop continues
                default:
                    System.out.println("Handling value " + i);
            }
            System.out.println("End of loop body for i = " + i);
        }
    }
}
```

---

## 4. Labeled break for Nested Loops

A plain break only exits the single loop it is directly written inside, which is a problem when a match is found deep inside a nested loop and the goal is to stop every level of looping at once, not just the innermost one. A **labeled break** solves this by naming the specific loop to exit.  
A label is an identifier followed by a colon, placed immediately before the loop it names. Writing break followed by that label name exits that exact labeled loop directly, unwinding through any loops nested inside it along the way.

![Once the target is found anywhere in the grid, break search exits both the inner loop and the outer labeled loop in a single step](images/break/1784220644811-344353672.png)

*Without the label, only the inner loop would have stopped, the outer loop would have kept scanning further rows.*

```java
public class GridSearchWithLabeledBreak {
    public static void main(String[] args) {
        int[][] grid = {
            {1, 2, 3},
            {4, 5, 6},
            {7, 8, 9}
        };
        int target = 5;
        boolean found = false;

        search:
        for (int row = 0; row < grid.length; row++) {
            for (int col = 0; col < grid[row].length; col++) {
                if (grid[row][col] == target) {
                    found = true;
                    break search; // exits both loops immediately
                }
            }
        }

        System.out.println("Target found: " + found);
    }
}
```

> **A label goes right before the loop keyword**
>
> A label like search followed by a colon must sit directly in front of the for, while, or do keyword it names, with no other statement in between. The name after break must match the label exactly, since it is how Java identifies which specific loop to exit.

---

## 5. Common Pitfalls

The single most common mistake is expecting a plain, unlabeled break inside a nested loop to stop every level of looping at once. It does not, it only ever exits the loop it is directly written inside, leaving every loop further out completely untouched and still running.

![A plain break written inside the inner loop only stops that inner loop, the outer loop is unaffected and simply moves on to its next iteration](images/break/1784220646326-139289807.png)

*Reaching for a labeled break, covered in the previous section, is the fix whenever an outer loop needs to stop too.*

```java
public class BreakOnlyExitsInnermost {
    public static void main(String[] args) {
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                if (j == 1) {
                    break; // only exits this inner loop
                }
                System.out.println("i=" + i + ", j=" + j);
            }
        }
        // to exit the outer loop too, a labeled break is required instead
    }
}
```

> **break outside a loop or switch does not compile**
>
> Writing a bare break statement anywhere that is not inside a loop or a switch, such as directly inside an if block with no enclosing loop at all, is a compile time error. Java only allows break where it has a clear loop or switch for it to actually exit out of.

---

## 6. Key Takeaways

- A **break** statement immediately exits the loop it is directly inside, skipping any remaining code in that iteration and every iteration after it.
- Stopping a search the instant a match is found, rather than scanning every remaining element, is the most common real reason to reach for break.
- break always exits its nearest enclosing switch or loop, so a break inside a switch that sits inside a loop only exits the switch, not the loop.
- A **labeled break**, written as break followed by a label name, exits a specific named loop directly, even from deep inside a nested inner loop.
- A plain, unlabeled break inside nested loops only ever stops the innermost loop it is written in, the outer loops keep running unaffected.
- A bare break statement outside of any loop or switch is a compile time error, Java requires it to have something valid to actually exit.
