# while Loop

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/while-loop

Not every repeated task has a known number of iterations decided in advance. Sometimes a program needs to keep repeating a block of code for as long as some condition stays true, without knowing ahead of time exactly how many passes that will take.  
The **while** loop covers exactly this case. It has no built-in initialization or update section, just a single condition checked before every pass through the body, which makes it the natural fit whenever the stopping point depends on something that happens while the loop runs.

---

## 1. What Is a while Loop

A **while** loop repeats a block of code for as long as a given boolean condition remains true. Java checks the condition first, and only runs the body if it evaluates to true, then checks the condition again after the body finishes, repeating this cycle until the condition finally becomes false.

![A while loop checks its condition, runs the body if true, then checks the condition again, exiting once the condition is false](images/while-loop/1784220163277-793717001.png)

*There is no separate update section, so the body itself is responsible for eventually making the condition false.*

```java
public class BasicWhileLoop {
    public static void main(String[] args) {
        int i = 1;
        while (i <= 5) {
            System.out.println("i is " + i);
            i++;
        }
    }
}
```

> **while looks like if, but repeats**
>
> A while loop's header looks almost identical to an if statement's header, both are just a boolean condition in parentheses. The difference is entirely in behavior, an if runs its block at most once, while a while keeps running its block over and over for as long as the condition stays true.

---

## 2. Syntax and the Pre-Condition Check

Because a while loop checks its **condition before** the body ever runs, the body can execute zero times. If the condition is already false the very first time it is checked, the loop body never runs at all, not even once.  
This is a meaningful difference from a loop that checks its condition after the body, and it is exactly the right behavior whenever running the body even a single time would be wrong for some starting states.

![When i starts at 10 and the condition checks i less than 5, that condition is false immediately, so the body never runs even a single time](images/while-loop/1784220166704-211572055.png)

*A while loop makes zero passes through its body when the condition starts out false.*

> **Initialize the condition variable before the loop**
>
> Every variable used inside a while loop's condition must already have a value before the loop is ever reached, since the condition is checked immediately. Forgetting to initialize it beforehand is a compile error if the variable has no default value at all.

---

## 3. Execution Flow: Tracing a while Loop

Tracing through a while loop by hand, one iteration at a time, is the most reliable way to understand exactly what it will do. Each pass checks the condition, and if true, runs the entire body before looping back to check the condition again.

![A countdown starting at 3 prints 3, then 2, then 1, and when count reaches 0 the condition becomes false and the loop exits](images/while-loop/1784220169203-664250295.png)

*Each box represents one full pass through the loop body, including whatever statement changes the condition variable.*

```java
public class CountdownExample {
    public static void main(String[] args) {
        int count = 3;
        while (count > 0) {
            System.out.println(count);
            count--;
        }
        System.out.println("Liftoff!");
    }
}
```

---

## 4. Infinite Loop Risk

A while loop has no built-in update section the way a for loop does, so nothing forces the loop's condition variable to change on its own. If the body forgets to update whatever the condition depends on, the condition never becomes false, and the loop repeats forever.  
This is the single biggest practical risk with while loops. The code compiles cleanly and looks entirely reasonable at a glance, but running it either freezes the program or, in a server, quietly consumes CPU without end.

![The condition i less than 5 stays true forever because the body never changes i, so the loop repeats without end](images/while-loop/1784220171701-229588944.png)

*A missing update inside the body is the most common cause of an accidental infinite while loop.*

```java
public class InfiniteLoopBug {
    public static void main(String[] args) {
        int i = 0;
        // BUG: i is never updated inside the body, so this never stops
        while (i < 5) {
            System.out.println("still looping, i is " + i);
            // missing: i++;
        }
    }
}
```

> **Always check what makes the condition eventually false**
>
> Before running a while loop, trace through it and confirm that some statement inside the body actually moves the condition variable toward the point where the condition becomes false. If nothing does, the loop is infinite by construction, not by accident.

---

## 5. When to Prefer while Over for

A **for** loop reads best when the number of iterations is already known before the loop starts, such as looping over every index of an array. A **while** loop reads best when the stopping condition depends on something that only becomes known while the loop is running, such as user input, a search result, or data read from a file or network connection one chunk at a time.

| Situation | Better choice |
|---|---|
| Iterating a fixed number of times, count known upfront | for |
| Looping over every index of an array or collection | for |
| Repeating until the user enters a valid value | while |
| Reading from a file or stream until it runs out of data | while |
| Repeating until a search finds a match or runs out of options | while |

---

## 6. A Real World Example: Validating User Input

Asking a user to keep entering a value until it satisfies some rule, like an age within a sensible range, is a textbook use case for while. There is no way to know in advance how many bad attempts a user will make before entering something valid, which rules out a for loop entirely.

![The program keeps prompting and reading input in a loop, only moving on once the input passes validation](images/while-loop/1784220173283-112050479.png)

*The loop condition here is effectively the opposite of the validation rule, keep looping while the value is invalid.*

```java
import java.util.Scanner;

public class ValidateAge {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        int age = -1;

        while (age < 0 || age > 120) {
            System.out.println("Enter a valid age (0-120):");
            age = scanner.nextInt();
        }

        System.out.println("Age accepted: " + age);
    }
}
```

---

## 7. Key Takeaways

- A **while** loop repeats its body for as long as a boolean condition stays true, checking that condition before every single pass.
- Because the condition is checked first, the body can run zero times if the condition is already false the moment the loop is reached.
- There is no built-in update section, so the body itself must contain a statement that eventually makes the condition false, or the loop runs forever.
- Prefer while over for whenever the number of iterations is not known ahead of time, such as validating input or reading a stream until it ends.
- An infinite while loop usually compiles and runs without any error message, which makes it a genuinely easy mistake to miss during review.
- Tracing a while loop one iteration at a time, by hand, is the most reliable way to confirm exactly when and why it will stop.
