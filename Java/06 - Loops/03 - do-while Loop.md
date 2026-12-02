# do-while Loop

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/do-while-loop

Both for and while check their condition before running the loop body even once, which means both can skip the body entirely if the condition starts out false. Some tasks, though, genuinely need to run at least one time no matter what, and only decide afterward whether to repeat.  
The **do-while** loop covers exactly that case. It moves the condition check to the end, after the body, guaranteeing the body always executes at least once before Java ever looks at the condition.

---

## 1. What Is a do-while Loop

A **do-while** loop repeats a block of code for as long as a condition stays true, just like a regular while loop, but with one key structural difference: the body is written first, and the condition check comes after it, wrapped in a while clause at the end.  
Java runs the body, then checks the condition, and only loops back to run the body again if that condition is true. The very first run of the body happens unconditionally, before the condition has been evaluated even once.

![A do-while loop runs its body first, then checks the condition, looping back to the body again only if the condition is true](images/do-while-loop/1784220268962-498458963.png)

*The condition check happens after the body, not before it.*

```java
public class BasicDoWhile {
    public static void main(String[] args) {
        int i = 1;
        do {
            System.out.println("i is " + i);
            i++;
        } while (i <= 5);
    }
}
```

---

## 2. Post-Condition Check: Body Runs First

Because the condition sits at the **end** of a do-while loop, the body always runs before Java evaluates anything. Even if the condition would have been false from the very start, the body still executes exactly once before that condition is ever checked.  
This is the defining behavior that separates do-while from every other loop in Java, and it is precisely why do-while exists as a distinct construct rather than just being syntactic sugar over while.

![Even though i starts at 10 and the condition i less than 5 would be false, the body still runs once before the condition is checked at all](images/do-while-loop/1784220273387-198213937.png)

*A do-while loop runs its body first no matter what the condition would have evaluated to.*

> **The trailing semicolon is mandatory**
>
> A do-while statement must end with a semicolon immediately after the closing parenthesis of its while condition. This is the one place in Java where while is followed by a semicolon, and forgetting it is a compile error, since a plain while loop never ends in a semicolon at all.

---

## 3. Execution Flow: Tracing a do-while Loop

Tracing a do-while loop follows the same discipline as tracing any other loop, one full pass at a time, except the very first pass is guaranteed and happens before any condition is looked at.

![The body runs with i equal to 1, then 2, then 3, printing each value, and only when i becomes 4 does the condition fail and the loop exit](images/do-while-loop/1784220277430-735905044.png)

*Each box is one complete pass through the body, including the update that eventually makes the condition false.*

---

## 4. Guaranteed-At-Least-Once Execution

The practical reason to reach for do-while instead of while is this guarantee: the body is guaranteed to run **at least once**, regardless of what the condition would have evaluated to on a fresh check. A while loop offers no such guarantee, since it can skip its body entirely.  
This matters most whenever the very first pass through the body is what produces or gathers the information the condition needs to check in the first place, such as showing a menu before any user choice even exists yet to validate.

| Loop | When the condition is checked | Minimum number of body runs |
|---|---|---|
| while | Before every pass, including the first | 0 |
| do-while | After every pass, including the first | 1 |

> **Choose based on whether the first run is unconditional**
>
> Ask whether the task genuinely needs to happen at least once before there is anything to check, like displaying a menu or prompting for input the first time. If yes, do-while fits naturally. If the task should be skippable entirely under some starting condition, a plain while loop is the correct choice instead.

---

## 5. A Real World Example: Menu Prompt

A text based menu is the classic real world case for do-while. The menu itself has to be displayed at least once before the user has had any chance to enter a choice, which makes checking a choice variable before the first display both pointless and impossible, since it does not have a meaningful value yet.

![The menu is shown, a choice is read, and the loop repeats showing the menu again unless the choice was the exit option](images/do-while-loop/1784220280062-793024215.png)

*The condition, whether the user chose to exit, can only be evaluated after at least one menu display and one read.*

```java
import java.util.Scanner;

public class MenuPrompt {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        int choice;

        do {
            System.out.println("1. View Balance");
            System.out.println("2. Deposit");
            System.out.println("3. Exit");
            System.out.print("Choose an option: ");
            choice = scanner.nextInt();

            switch (choice) {
                case 1:
                    System.out.println("Balance: 500 dollars");
                    break;
                case 2:
                    System.out.println("Deposit successful");
                    break;
                case 3:
                    System.out.println("Goodbye!");
                    break;
                default:
                    System.out.println("Invalid option, try again");
            }
        } while (choice != 3);
    }
}
```

---

## 6. Common Pitfalls

Just like while, a do-while loop has no built-in update section, so the same infinite loop risk applies: if nothing inside the body changes the value the condition depends on, the condition never becomes false and the loop repeats forever.  
A second, more subtle pitfall is reaching for do-while out of habit when a plain while would be more honest about intent. If there is any starting state where the body genuinely should not run at all, do-while is the wrong tool, since it can never skip its first pass.

![The body keeps running because nothing inside it changes i, so the condition i less than 5 stays true forever](images/do-while-loop/1784220283776-358048460.png)

*The exact same missing update mistake that causes an infinite while loop also causes an infinite do-while loop.*

```java
public class InfiniteDoWhileBug {
    public static void main(String[] args) {
        int i = 0;
        // BUG: i is never updated inside the body
        do {
            System.out.println("still looping, i is " + i);
            // missing: i++;
        } while (i < 5);
    }
}
```

> **Guaranteed once is not always desirable**
>
> Before choosing do-while, confirm that running the body at least once is genuinely correct behavior for every possible starting state, not just the common case. A validation loop that should be skipped entirely when the input is already valid is a case where do-while can quietly do one unwanted extra pass.

---

## 7. Key Takeaways

- A **do-while** loop runs its body first and checks its condition afterward, the exact reverse order of a regular while loop.
- The body of a do-while loop is guaranteed to run at least once, even if the condition would have been false on a very first check.
- A do-while statement must end with a semicolon right after its while condition, the one place in Java where while is followed by one.
- A menu that must display before any user choice exists is the classic real world example where guaranteed-at-least-once execution genuinely matters.
- Just like while, a do-while loop has no built-in update section, so a body that never changes the condition variable creates an infinite loop.
- Choose do-while only when the very first pass through the body is truly unconditional, otherwise a plain while loop better expresses the intent.
