# JUnit

*Java › Testing*

Source: https://algorithmxlr8.io/languages/java/module-24-testing/junit

Build Tools closed with Packaging JAR, covering how **mvn package** or a manual jar command turns compiled classes into a distributable file. Maven Basics also quietly introduced something this module finally opens up properly: its example pom.xml declared a dependency on **junit-jupiter** with scope test, and its commands table already listed **mvn test** as one of the three phases run constantly.

This topic explains what that dependency and that command actually do. **Unit testing** is the practice of writing code that automatically checks your other code, and JUnit is the library almost every Java project uses to write and run those checks.

---

## 1. Why Automated Tests Matter

Every method written so far in this course has been checked by hand: run the program, look at the output, decide if it looks right. That works fine for a small program you run once.  
It breaks down the moment a project grows, because every new change risks silently breaking something that used to work. A **regression** is exactly this: code that worked yesterday, quietly broken by a change made today, that nobody notices until a user hits it.

Automated tests solve this by encoding "does this still work" as code itself. Once a test exists for a piece of behavior, that behavior can be checked in seconds, as often as you like, forever. This is what gives developers the **confidence to refactor**: restructuring code without fear, because the test suite will immediately say if the restructuring broke anything.

> **Refactoring without tests is guessing**
>
> Without a test suite, "I refactored this and it should still work" is a hope, not a fact. With one, it is something you can actually verify in seconds, every single time you make a change.

![Without tests a bug reaches a real user in production, with tests the same bug is caught locally and fixed before it ever ships](images/junit/1784371999431-885872086.png)

*The cost of a bug rises the later it is caught. A test suite catches it at the cheapest possible point, on your own machine.*

---

## 2. JUnit 5 (Jupiter): The Modern Standard

**JUnit 5** is the current standard testing library for Java, and it is actually three pieces working together rather than one single library. The **JUnit Platform** is the foundation that discovers and launches tests and reports the results. The **Jupiter engine** is what runs the modern annotations this module covers, like @Test. The **Vintage engine** exists purely so that older JUnit 4 tests can still run on the same platform, for projects migrating gradually.

![The JUnit Platform launches tests through either the Jupiter engine for modern @Test methods or the Vintage engine for legacy JUnit 4 tests, and Jupiter exposes the org.junit.jupiter.api package developers write against](images/junit/1784372002465-139369488.png)

*Almost every line of code you write imports from the Jupiter API. The Platform and Vintage engine work behind the scenes.*

| JUnit 4 | JUnit 5 (Jupiter) |
|---|---|
| @Before | @BeforeEach |
| @After | @AfterEach |
| @BeforeClass | @BeforeAll |
| @AfterClass | @AfterAll |
| org.junit.Test | org.junit.jupiter.api.Test |

> **Jupiter is the only package you write against**
>
> Day to day, every import in a test file comes from org.junit.jupiter.api. Knowing the Platform and Vintage engine exist explains why old and new tests can coexist in the same project, but you rarely interact with either directly.

---

## 3. The @Test Annotation

The **@Test** annotation, from org.junit.jupiter.api.Test, marks a single method as a test case. That method needs no return value, takes no parameters, and is never called directly from your own code. The Jupiter engine finds every @Test annotated method and calls it for you.

```java
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class FirstTest {

    @Test
    void additionOfTwoPositiveNumbersWorks() {
        int result = 2 + 2;
        assertEquals(4, result);
    }
}
```

![The Jupiter engine scans a test class, finds every method annotated @Test, and runs each one independently, recording a pass or fail for each](images/junit/1784372004217-260864677.png)

*Each @Test method is its own isolated test case. Assertions, covered next, are what actually decide whether a method passes or fails.*

A class can hold as many @Test methods as needed, and each one is treated as a completely separate test case. If one fails, the engine still runs every other @Test method in the class, a point Assertions covers in more depth next.

---

## 4. A Real Example: Testing Calculator's add Method

The rest of this module reuses a small, consistent set of example classes so the focus stays on testing itself rather than on unfamiliar business logic. The first of these is a simple **Calculator** class.

```java
package com.algorithmxlr8.calculator;

public class Calculator {

    public int add(int a, int b) {
        return a + b;
    }
}
```

```java
package com.algorithmxlr8.calculator;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class CalculatorTest {

    @Test
    void add_returnsSumOfTwoPositiveNumbers() {
        Calculator calculator = new Calculator();

        int result = calculator.add(2, 3);

        assertEquals(5, result);
    }
}
```

![Calculator.java is production code living in src/main/java, CalculatorTest.java is test code living in the separate src/test/java tree, and it is the test class that exercises the production class](images/junit/1784372005762-850733485.png)

*This is exactly the standard layout Maven Basics and Project Structure already described. Test code always lives in its own parallel tree, never mixed into src/main/java.*

> **The Test suffix is not just a style choice**
>
> Maven's Surefire plugin and Gradle's default test task both look specifically for classes named *Test (or Test*) in src/test/java. Naming a class CalculatorTests or CalculatorSpec risks it being silently skipped, depending on how the build tool is configured.

---

## 5. Test Naming Conventions

A test method name is read far more often than it is written, usually while staring at a failure in a CI log at the worst possible time. A good name describes exactly what is being checked, without needing to open the method body to understand it.

| Style | Example |
|---|---|
| methodName_condition_expectedResult | add_returnsSumOfTwoPositiveNumbers |
| should_expectedResult_when_condition | shouldReturnSum_whenBothNumbersArePositive |
| plain descriptive sentence | addingTwoPositiveNumbersReturnsTheirSum |

> **Pick one convention and stay consistent**
>
> JUnit does not enforce any particular naming style. What matters is that every test in a codebase follows the same pattern, so a failing test's name alone tells you what broke, before you even read the stack trace. Unit Testing Best Practices, later in this module, returns to this in more depth.

---

## 6. Discovering and Running Tests

Tests rarely run one method at a time by hand. A build tool discovers every test class in src/test/java automatically and runs all of them together, exactly as Maven Basics already showed with its **mvn test** command.

```bash
mvn test
```

```bash
[INFO] -------------------------------------------------------
[INFO]  T E S T S
[INFO] -------------------------------------------------------
[INFO] Running com.algorithmxlr8.calculator.CalculatorTest
[INFO] Tests run: 1, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 0.02 s
[INFO]
[INFO] Results:
[INFO]
[INFO] Tests run: 1, Failures: 0, Errors: 0, Skipped: 0
[INFO]
[INFO] BUILD SUCCESS
```

![mvn test compiles src/main/java, then compiles src/test/java, then the Jupiter engine runs every @Test method, then a console report is printed](images/junit/1784372007312-759935182.png)

*Gradle's gradle test command follows the same shape: compile, compile tests, run, report.*

![Clicking the run icon next to a test method in an IDE launches the JUnit engine for just that method, showing a green check on success or a red X with the assertion message on failure](images/junit/1784372008901-362763677.png)

*Most IDEs also let a whole class or the entire src/test/java tree run at once, using the same underlying engine mvn test uses.*

> **This is exactly what a CI pipeline runs**
>
> A continuous integration pipeline typically runs mvn test (or gradle test) on every push or pull request, blocking a merge if any test fails. The command is identical to the one you would type locally.

---

## 7. Key Takeaways

- Automated tests catch **regressions**, code that used to work silently breaking, and give developers the confidence to refactor safely.
- **JUnit 5 (Jupiter)** is the current standard: the Platform launches tests, the Jupiter engine runs modern @Test methods, and the Vintage engine runs legacy JUnit 4 tests.
- **@Test**, from org.junit.jupiter.api, marks a method as an independent test case that the engine discovers and calls for you.
- Test code lives in a separate src/test/java tree, in classes conventionally named with a Test suffix so build tools discover them automatically.
- A clear, consistent **naming convention** makes a failing test's name useful on its own, before reading the stack trace.
- mvn test (or gradle test) compiles both source trees, runs every discovered test through the engine, and prints a pass or fail report, the same mechanism an IDE's run button and a CI pipeline both use.
