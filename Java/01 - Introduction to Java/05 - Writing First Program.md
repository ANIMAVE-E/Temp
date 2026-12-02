# Writing First Program

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/writing-first-program

This is the topic where everything from the last three lessons, the JDK, the compiler, the JVM, comes together into something you actually run yourself.  
By the end, you will have written, compiled, and executed a real Java program from the command line, and you will understand exactly what every line of it does.

---

## 1. Setting Up a File

You do not need a heavyweight IDE to write your first Java program, a plain text editor and a terminal are enough to understand what is really happening. Create a new folder for your practice code, and inside it, a file named exactly **HelloWorld.java**.

> **Why the exact filename matters**
>
> Java enforces a strict rule: if a class is declared **public**, the file it lives in must be named identically to that class, including capitalization, plus the **.java** extension. This is covered in detail in section 4 below.

---

## 2. Your First Program

Type the following into **HelloWorld.java** exactly as written. Every character matters, Java is a strict, case-sensitive language.

```java
public class HelloWorld {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
    }
}
```

That is a complete, runnable Java program. Nothing can be removed from it, not even the seemingly odd **public static void main(String[] args)** line, and still have it run the same way.

---

## 3. Anatomy of the File

Every piece of executable Java code lives inside a **class**, and every class that should run as a standalone program needs one specific method: **main**. Nothing runs "loose" at the top level the way it can in Python or JavaScript.

![The file contains a class, the class contains a main method, the main method contains one statement](images/writing-first-program/1784200490825-971401316.png)

*This nesting is not optional style, it is required structure: Java has no concept of a statement that exists outside any class.*

- **public class HelloWorld**: declares a class named HelloWorld, visible from anywhere (that is what public means).
- **public static void main(String[] args)**: the exact method signature the JVM looks for as the program's entry point.
- **System.out.println("Hello, World!");**: the one statement that actually runs, printing text followed by a newline.

---

## 4. Breaking Down "public static void main(String[] args)"

This line confuses almost every beginner because it packs five separate concepts into one line. Each word is doing real, specific work.

![The main method signature broken into its five parts: public, static, void, main, and its parameter](images/writing-first-program/1784200492840-695420320.png)

*This exact combination of keywords is what the JVM searches for when it starts your program; changing any of them stops your class from being runnable.*

| Keyword | Why it is required |
|---|---|
| public | The JVM (outside your class) must be able to call this method, so it cannot be private or restricted. |
| static | The JVM calls main before any object of your class exists, so main cannot belong to an instance, it must belong to the class itself. |
| void | main does not return a value back to the JVM; the program communicates results through output (or exit codes), not a return value. |
| main | The exact, fixed name the JVM looks for as the program's entry point. Any other name is just a regular method the JVM will never call automatically. |
| String[] args | An array of command-line arguments passed in when the program is launched, empty if none were given. |

---

## 5. The Filename Rule

A rule that trips up nearly every beginner at least once: if a class is declared **public**, the source file it lives in **must** be named exactly after that class.

![class HelloWorld compiles fine when saved as HelloWorld.java, but fails to compile when saved under any other filename](images/writing-first-program/1784200494385-479764603.png)

*The compiler checks this before anything else, a mismatched filename is a compile-time error, not a warning.*

```java
// This will FAIL to compile if the file is named Hello.java
public class HelloWorld {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
    }
}
```

A file is allowed to contain more than one class, but at most **one** of them may be **public**, and that one must match the filename. This rule exists so the compiler (and other developers) can always find a public class just by looking at its filename.

---

## 6. Compiling and Running It

With the file saved, open a terminal in the same folder and run two separate commands, one to compile, one to run.

```bash
javac HelloWorld.java
java HelloWorld
```

![javac compiles HelloWorld.java into HelloWorld.class, then java runs that compiled class and prints the output](images/writing-first-program/1784200496493-764866715.png)

*Notice the second command uses the class name, HelloWorld, with no .java or .class extension, that trips up almost every beginner the first time.*

After running **javac**, look at your folder, you will now see a new **HelloWorld.class** file next to your source file. That is the compiled bytecode described in the previous two topics, and it is what the **java** command actually executes.

---

## 7. Common First-Run Errors

Nearly every Java beginner hits one of the same four mistakes in their first session. Recognizing them immediately saves a lot of confused debugging.

![Four common beginner mistakes: missing semicolons, filename mismatches, running with a .java extension, or skipping compilation entirely](images/writing-first-program/1784200498038-316757072.png)

*Each of these produces a specific, readable error message once you know what it is pointing at.*

| Mistake | What you will see |
|---|---|
| Forgetting a semicolon | **";" expected**, pointing at the line right after the missing one. |
| Filename does not match the public class | **class HelloWorld is public, should be declared in a file named HelloWorld.java**. |
| Running "java HelloWorld.java" instead of "java HelloWorld" | Either an error or (in newer Java versions) it is silently treated as launching a single-file source program, which can behave differently than expected. |
| Running java before javac ever succeeded | **Error: could not find or load main class HelloWorld**, because no .class file exists yet. |

---

## 8. A Slightly More Real Example

"Hello, World!" proves your setup works, but it does not use any real logic. Here is a small, genuinely useful next step: reading input from the user and doing something with it.

```java
import java.util.Scanner;

public class TipCalculator {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.print("Enter your bill amount: ");
        double bill = scanner.nextDouble();

        double tip = bill * 0.10;
        double total = bill + tip;

        System.out.println("Tip (10%): " + tip);
        System.out.println("Total to pay: " + total);

        scanner.close();
    }
}
```

Compile and run it exactly the same way: **javac TipCalculator.java**, then **java TipCalculator**. This one program already demonstrates reading user input, doing arithmetic, and formatting output, the same three ingredients behind most real command-line tools.

---

## 9. Writing Code in an IDE Instead

Once the command-line workflow makes sense, most working developers switch to an IDE (Integrated Development Environment) for day-to-day work, not because the terminal steps change, but because the IDE runs them for you.

![A plain text editor requires you to run javac and java yourself; an IDE runs both automatically behind a single Run button](images/writing-first-program/1784200499778-171499219.png)

*Popular choices for Java are IntelliJ IDEA (built specifically around Java) and VS Code with the Java extension pack.*

> **Why learn the terminal way first**
>
> An IDE's "Run" button is just automating the exact **javac** then **java** sequence you just learned. Understanding it manually first means IDE error messages, build failures, and deployment scripts will never feel like a mystery later.

---

## 10. Key Takeaways

- Every runnable Java program needs exactly one **public static void main(String[] args)** method as its entry point.
- A file containing a **public** class must be named identically to that class, plus the **.java** extension.
- Compiling (**javac File.java**) and running (**java ClassName**, no extension) are always two separate steps.
- Most first-run errors trace back to one of four causes: a missing semicolon, a filename mismatch, a wrong extension on the run command, or forgetting to compile first.
- An IDE does not change any of this, it just runs **javac** and **java** for you behind a Run button.
