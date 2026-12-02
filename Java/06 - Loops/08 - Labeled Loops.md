# Labeled Loops

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/labeled-loops

A plain break or continue only ever affects the single loop it is written directly inside, the nearest enclosing one. That is usually exactly right, but inside nested loops it occasionally is not, when the goal is to stop or skip an outer loop from deep inside an inner one.  
Java solves this with **labels**, names attached to a loop that break and continue can target explicitly, reaching past however many inner loops sit in between.

---

## 1. What Is a Labeled Loop

A **labeled loop** is a loop with an identifier attached to it, called a label, placed immediately before the loop itself and followed by a colon. The label does not change how the loop runs on its own, it simply gives that exact loop a name that break and continue can refer back to directly, from anywhere inside it, no matter how deeply nested.

![A label is an identifier followed by a colon, written directly before the loop, and break label or continue label refer back to that exact loop](images/labeled-loops/1784220908662-673075042.png)

*The label itself does nothing until a break or continue statement inside the loop actually references it.*

```java
public class MinimalLabelExample {
    public static void main(String[] args) {
        outer:
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                if (i == 1 && j == 1) {
                    break outer;
                }
                System.out.println("i=" + i + ", j=" + j);
            }
        }
    }
}
```

---

## 2. Labeling the Outer Loop: Syntax

The most common pattern is labeling the **outermost** loop of a nested group, since that is usually the one that needs to be stopped or skipped from somewhere deep inside the nesting. The label sits directly above the outer loop's own for, while, or do keyword, with nothing else in between them.  
Once labeled, that outer loop can be targeted with break outer or continue outer from literally any level of nesting inside it, even three or four loops deep, without needing every intermediate loop to also be labeled.

![Only the outermost of three nested loops carries a label, yet break outer or continue outer can still be used from inside the innermost loop](images/labeled-loops/1784220910795-797296463.png)

*A label only needs to exist on the specific loop being targeted, not on every level in between.*

```java
public class ThreeLevelNesting {
    public static void main(String[] args) {
        outer:
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                for (int k = 0; k < 3; k++) {
                    if (i == 1 && j == 1 && k == 1) {
                        break outer; // exits all three loops at once
                    }
                    System.out.println(i + "," + j + "," + k);
                }
            }
        }
    }
}
```

> **A label is just an identifier, like a variable name**
>
> A loop label follows the same naming rules as a variable name, letters, digits, and underscores, not starting with a digit, and it cannot be a reserved keyword. It lives in its own naming space though, so a label can share a name with a variable elsewhere without conflicting.

---

## 3. Labeled break: Exiting a Specific Outer Loop

A **labeled break**, written as break followed by a label name, exits the exact loop that label is attached to, immediately, unwinding through any loops nested inside it along the way. This is the tool for stopping every level of a nested search the instant an answer is found anywhere inside it.

![The moment the search condition is met at any level of nesting, break search exits the labeled outer loop and every loop nested inside it in one step](images/labeled-loops/1784220912643-198291817.png)

*A plain, unlabeled break here would have only stopped the innermost loop.*

```java
public class FindFirstTrueCell {
    public static void main(String[] args) {
        boolean[][] flags = {
            {false, false, false},
            {false, true, false},
            {false, false, true}
        };
        int foundRow = -1;
        int foundCol = -1;

        search:
        for (int row = 0; row < flags.length; row++) {
            for (int col = 0; col < flags[row].length; col++) {
                if (flags[row][col]) {
                    foundRow = row;
                    foundCol = col;
                    break search;
                }
            }
        }

        System.out.println("First true cell at row " + foundRow + ", col " + foundCol);
    }
}
```

---

## 4. Labeled continue: Continuing a Specific Outer Loop

A **labeled continue**, written as continue followed by a label name, abandons whatever remains of every loop nested inside the labeled one and jumps straight to that labeled loop's own next iteration. It is the tool for skipping an entire outer pass, inner loop and all, the moment something deep inside signals that the rest of it is not worth processing.

![The instant a row is found to need skipping, continue rows abandons the rest of the inner loop and jumps straight to the next row of the outer labeled loop](images/labeled-loops/1784220914370-643957299.png)

*A plain, unlabeled continue here would only have skipped to the next value within the same row.*

```java
public class SkipFlaggedRows {
    public static void main(String[] args) {
        int[][] data = {
            {5, 8, 2},
            {4, -1, 9},
            {7, 3, 6}
        };

        rows:
        for (int row = 0; row < data.length; row++) {
            for (int col = 0; col < data[row].length; col++) {
                if (data[row][col] < 0) {
                    System.out.println("Row " + row + " has invalid data, skipping it entirely");
                    continue rows;
                }
                System.out.println("Processing value " + data[row][col]);
            }
        }
    }
}
```

---

## 5. Labels Are Not Limited to the Outermost Loop

Although labeling the outermost loop is the most common pattern, a label can be attached to **any** loop in a nested group, including a middle loop in a three level nesting. Labeling a middle loop lets an innermost loop skip or stop that middle loop specifically, without touching the outer loop at all.

![The middle loop carries the label, so continue middle from inside the innermost loop jumps to the middle loop's next iteration while the outer loop keeps running completely unaffected](images/labeled-loops/1784220916195-978899053.png)

*The outer loop has no idea anything happened, only the labeled middle loop and everything nested inside it are affected.*

```java
public class LabelMiddleLoop {
    public static void main(String[] args) {
        for (int i = 0; i < 2; i++) {
            middle:
            for (int j = 0; j < 3; j++) {
                for (int k = 0; k < 3; k++) {
                    if (k == 1) {
                        continue middle; // skips to the next j, outer i is unaffected
                    }
                    System.out.println(i + "," + j + "," + k);
                }
            }
        }
    }
}
```

---

## 6. A Real World Example: Searching a Seating Chart

Finding the first available seat in a theater or a flight, represented as a grid of rows and columns where each cell is either occupied or free, is a genuinely useful place for a labeled break. The search needs to stop completely, both the row loop and the seat loop within that row, the instant a free seat is found anywhere in the chart.

![The chart is scanned row by row, and the moment a free seat is found, break seatSearch stops the search across every row and every seat in that row at once](images/labeled-loops/1784220918037-603288623.png)

*Without the label, finding a free seat in row 1 would still leave the outer loop free to keep scanning further rows unnecessarily.*

```java
public class FindAvailableSeat {
    public static void main(String[] args) {
        boolean[][] occupied = {
            {true, true, true},
            {true, false, true},
            {true, true, true}
        };
        int seatRow = -1;
        int seatCol = -1;

        seatSearch:
        for (int row = 0; row < occupied.length; row++) {
            for (int col = 0; col < occupied[row].length; col++) {
                if (!occupied[row][col]) {
                    seatRow = row;
                    seatCol = col;
                    break seatSearch;
                }
            }
        }

        if (seatRow != -1) {
            System.out.println("Available seat: row " + seatRow + ", col " + seatCol);
        } else {
            System.out.println("No seats available");
        }
    }
}
```

---

## 7. Common Pitfalls and When Labels Are Not Needed

Most Java code never needs a label at all, a plain break or continue is enough whenever only the immediately enclosing loop needs to be affected. Reaching for a label on every nested loop out of habit, rather than only when an outer loop genuinely needs to be targeted from deep inside, makes code harder to read for no real benefit.  
A less obvious pitfall is forgetting that a label only does anything when a break or continue statement actually names it. An unused label is not an error, but it is a strong signal that either the label is unnecessary or a break or continue elsewhere was meant to reference it and does not.

| Statement | Effect without a label | Effect with a label |
|---|---|---|
| break | Exits only the nearest enclosing loop or switch | Exits the exact labeled loop, unwinding any loops nested inside it |
| continue | Skips to the next iteration of the nearest enclosing loop | Skips to the next iteration of the exact labeled loop, abandoning any nested inner loop |

> **Reach for a label only when a plain break or continue cannot say what you mean**
>
> If a plain, unlabeled break or continue already expresses the intended behavior, adding a label anyway adds nothing but visual noise. Labels earn their place specifically when an outer loop needs to be stopped or skipped from somewhere nested two or more levels inside it.

---

## 8. Key Takeaways

- A **label** is an identifier followed by a colon, written directly before a loop, giving that loop a name that break and continue can target explicitly.
- A labeled outer loop can be targeted with break label or continue label from any level of nesting inside it, not just the loop directly beneath it.
- **break label** exits the exact labeled loop immediately, unwinding through every loop nested inside it in a single step.
- **continue label** abandons the rest of every loop nested inside the labeled one and jumps straight to that labeled loop's next iteration.
- A label can be attached to any loop in a nested group, not only the outermost one, letting an inner loop target a specific middle loop without affecting the outer loop.
- Most code never needs a label at all, they earn their place specifically when a plain, unlabeled break or continue cannot reach the loop that actually needs to be affected.
