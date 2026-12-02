# Input using Scanner

*Java › Input and Output*

Source: https://algorithmxlr8.io/languages/java/module-4-input-and-output/input-using-scanner

Printing output is only half of an interactive program, the other half is reading what the user actually types. **java.util.Scanner** is the standard, beginner friendly way to read keyboard input in Java.  
This topic covers setting a Scanner up, reading different types of values with it, and the single most common beginner bug in all of Java input handling: mixing nextInt with nextLine.

---

## 1. Introducing java.util.Scanner

Scanner lives in the **java.util** package, so it needs an explicit import at the top of your file, unlike System which Java makes available everywhere automatically. A Scanner does not read input on its own, it wraps an existing input source and adds convenient methods for pulling typed values out of it.

To read from the keyboard, you construct a Scanner around **System.in**, the standard input stream. From that point on, calling methods on the Scanner object reads whatever the user types into the terminal.

![A Scanner wraps System.in and turns raw keyboard input into typed method calls](images/input-using-scanner/1784216724149-20679497.png)

*One Scanner object is normally created once near the start of main and reused for every read in the program.*

```java
import java.util.Scanner;

public class ScannerSetup {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter your name: ");
        String name = scanner.nextLine();
        System.out.println("Hello, " + name + "!");
    }
}
```

---

## 2. Reading Different Data Types

Scanner provides a separate reading method for every primitive type you commonly need, plus one for reading a single word and one for reading an entire line. Java automatically converts, or attempts to convert, the text the user typed into the matching type.

![Scanner offers a specific reading method for each type: nextInt, nextDouble, next, nextLine, and nextBoolean](images/input-using-scanner/1784216727452-623129263.png)

*Calling the wrong method for what the user actually typed throws an InputMismatchException at runtime.*

| Method | Reads | Example input |
|---|---|---|
| nextInt() | One whole number | 42 |
| nextDouble() | One decimal number | 19.99 |
| next() | One word, stops at whitespace | Alice |
| nextLine() | Everything up to the next newline | Alice Johnson |
| nextBoolean() | true or false | true |

```java
Scanner scanner = new Scanner(System.in);
System.out.print("Enter quantity: ");
int quantity = scanner.nextInt();
System.out.print("Enter unit price: ");
double price = scanner.nextDouble();
System.out.println("Total: " + (quantity * price));
```

> **An InputMismatchException is a common runtime crash**
>
> If the user types abc where nextInt() expects a number, the program crashes with an InputMismatchException unless that possibility is caught in a try or checked ahead of time with hasNextInt(), covered later in this topic.

---

## 3. The nextInt Then nextLine Trap

This is, without exaggeration, the single most reported beginner bug involving Java input. It happens whenever a program calls **nextInt**, **nextDouble**, or **next**, and then immediately calls **nextLine** right after.

nextInt reads only the digits that make up the number itself, it does not consume the newline character that was generated when the user pressed Enter. That leftover newline stays sitting in the input buffer, waiting to be read.

![nextInt stops right after the digits, leaving the Enter key newline behind in the buffer](images/input-using-scanner/1784216729263-883008417.png)

*The very next nextLine call reads that leftover newline instead of waiting for new input, and returns an empty string immediately.*

```java
Scanner scanner = new Scanner(System.in);

System.out.print("Enter your age: ");
int age = scanner.nextInt();

System.out.print("Enter your name: ");
String name = scanner.nextLine(); // BUG: reads the leftover newline, name becomes ""

System.out.println("Age: " + age + ", Name: " + name);
```

> **Why this looks so confusing the first time**
>
> The program never crashes, it simply skips asking for the name and prints an empty string, which makes the bug feel mysterious rather than obviously wrong. It is not a Scanner malfunction, it is exactly how a buffered input stream is supposed to behave.

![Two reliable fixes: consume the leftover newline explicitly, or stop mixing token and line reads entirely](images/input-using-scanner/1784216730826-686362960.png)

*Either fix removes the bug completely, pick whichever fits the rest of the program's style.*

```java
Scanner scanner = new Scanner(System.in);

System.out.print("Enter your age: ");
int age = scanner.nextInt();
scanner.nextLine(); // consumes the leftover newline character

System.out.print("Enter your name: ");
String name = scanner.nextLine();

System.out.println("Age: " + age + ", Name: " + name);
```

| Fix | How it works |
|---|---|
| Extra nextLine() call | A throwaway scanner.nextLine() right after nextInt() or nextDouble() consumes only the leftover newline, discarding its empty result. |
| Read everything with nextLine() | Read every value as a full line, then convert it yourself with Integer.parseInt or Double.parseDouble, avoiding token methods altogether. |

---

## 4. Reading a Full Line with nextLine

nextLine reads everything typed up to, and including, the next newline character, then returns that text without the newline itself. Unlike next(), it does not stop at the first space, which makes it the right choice whenever the input can legitimately contain spaces, like a full name or a sentence.

```java
Scanner scanner = new Scanner(System.in);
System.out.print("Enter your full address: ");
String address = scanner.nextLine();
System.out.println("Shipping to: " + address);
```

> **next() versus nextLine() for names**
>
> scanner.next() called on "Ada Lovelace" reads only "Ada" and leaves "Lovelace" waiting in the buffer for the next read. If you actually want the whole name, nextLine() is the correct method, not next().

---

## 5. Checking Input Before Reading

Scanner also provides a family of **hasNext** methods, hasNextInt(), hasNextDouble(), hasNext(), and hasNextLine(), each of which peeks at the next token without consuming it and returns true or false depending on whether a matching value is there.

![hasNextInt checks the next token without consuming it, letting the loop decide whether to keep reading](images/input-using-scanner/1784216732447-258198030.png)

*This pattern is the standard way to read an unknown number of values until the input naturally runs out.*

```java
Scanner scanner = new Scanner(System.in);
boolean nextIsInt = scanner.hasNextInt();
System.out.println("Is the next token an int? " + nextIsInt);
scanner.close();
```

> **This is far more useful paired with a loop**
>
> On its own, hasNextInt() just answers a yes or no question about the next token. Paired with a loop, covered in Module 6: Loops, it becomes the standard way to keep reading values until the input naturally runs out.

---

## 6. Closing the Scanner

Scanner implements Closeable, so it holds a resource that should eventually be released with **scanner.close()**. In a short program that reads input once and then exits, this matters less, the JVM reclaims everything on exit anyway, but it is still good habit to close what you open.

![Closing a Scanner built on System.in also closes System.in itself, affecting any Scanner created afterward](images/input-using-scanner/1784216734810-706302923.png)

*This is the one real gotcha with closing: only close a System.in based Scanner once, at the very end of the program.*

> **Do not create a second Scanner over System.in**
>
> Because closing a Scanner wrapped around System.in closes the underlying stream too, creating and closing multiple Scanner objects over System.in in the same program can leave later reads failing. Create one Scanner near the top of main, reuse it everywhere, and close it once at the end.

---

## 7. A Complete Example

Here is a small grade calculator that ties together several of the ideas above: reading a name with nextLine and reading numeric scores with nextDouble. It reads exactly three scores here to keep things simple, once Module 6 introduces loops, you will be able to generalize this to any number of scores.

```java
import java.util.Scanner;

public class GradeCalculator {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.print("Enter student name: ");
        String studentName = scanner.nextLine();

        System.out.print("Enter score 1: ");
        double score1 = scanner.nextDouble();
        System.out.print("Enter score 2: ");
        double score2 = scanner.nextDouble();
        System.out.print("Enter score 3: ");
        double score3 = scanner.nextDouble();

        double average = (score1 + score2 + score3) / 3;
        System.out.printf("%s's average score: %.2f%n", studentName, average);

        scanner.close();
    }
}
```

---

## 8. Key Takeaways

- **Scanner**, from java.util, wraps System.in and exposes typed reading methods like nextInt, nextDouble, and nextLine.
- nextInt, nextDouble, and next stop at the first whitespace and leave the trailing newline in the buffer, which is exactly what causes the classic nextInt then nextLine trap.
- Fix the trap either by adding a throwaway nextLine() call right after a token read, or by reading everything as lines and parsing the values yourself.
- The hasNext family of methods, like hasNextInt, lets you check what kind of token is next without consuming it, ideal for reading an unknown amount of input.
- Closing a Scanner built on System.in also closes System.in, so create and close only one such Scanner per program.
