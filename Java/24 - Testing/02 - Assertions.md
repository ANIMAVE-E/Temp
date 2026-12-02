# Assertions

*Java › Testing*

Source: https://algorithmxlr8.io/languages/java/module-24-testing/assertions

JUnit covered how **@Test** marks a method as a test case and how the Jupiter engine discovers and runs it. What it did not cover is how that method actually decides whether it passed or failed. That decision belongs entirely to **assertions**, static methods from org.junit.jupiter.api.Assertions that check a condition and stop the test the instant that condition is not met.

This topic covers the core assertion family: **assertEquals**, **assertTrue** and **assertFalse**, **assertNull** and **assertNotNull**, and **assertThrows**, the one built specifically for testing code that is supposed to throw an exception.

---

## 1. Recap: From @Test to Deciding Pass or Fail

A method annotated @Test can contain any code at all, including code that does nothing to verify a result. On its own, @Test only tells the Jupiter engine "run this method as a test." Whether that run counts as a pass or a fail is decided entirely by the assertions called inside it.

![The Assertions class provides several families of static methods: assertEquals and assertNotEquals for comparisons, assertTrue and assertFalse for boolean conditions, assertNull and assertNotNull for presence checks, and assertThrows for exception testing](images/assertions/1784372152543-867795736.png)

*Every method here is a static method, always imported with a static import from org.junit.jupiter.api.Assertions.*

| Method | Checks |
|---|---|
| assertEquals(expected, actual) | The expected and actual values are equal |
| assertTrue(condition) | The condition evaluates to true |
| assertFalse(condition) | The condition evaluates to false |
| assertNull(value) | The value is null |
| assertNotNull(value) | The value is not null |
| assertThrows(type, lambda) | Running the lambda throws an exception of the given type |

---

## 2. assertEquals: Checking Expected vs Actual

**assertEquals** is the assertion used most often, and its argument order matters: the **expected** value comes first, the **actual** value produced by the code under test comes second. Getting this backwards does not break the test, but it does make failure messages read strangely, showing the wrong value as "expected".

```java
package com.algorithmxlr8.calculator;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class CalculatorTest {

    @Test
    void subtract_returnsDifferenceOfTwoNumbers() {
        Calculator calculator = new Calculator();

        int result = calculator.subtract(10, 4);

        assertEquals(6, result);
    }
}
```

![An assertion checks its condition, if it is met nothing happens and the test method continues, if it is not met an AssertionError is thrown and JUnit marks that method failed](images/assertions/1784372154523-203646010.png)

*This same mechanism underlies every assertion in this topic. Only the condition being checked changes.*

> **Comparing double values needs a third argument**
>
> assertEquals(0.3, 0.1 + 0.2) fails, because floating point arithmetic is not exact. For double or float comparisons, use the overload assertEquals(expected, actual, delta), where delta is the acceptable margin of error, for example assertEquals(0.3, 0.1 + 0.2, 0.0001).

---

## 3. assertTrue and assertFalse: Checking a Boolean Condition

**assertTrue** and **assertFalse** take any boolean expression and check that it evaluates to true or false respectively. They fit naturally around methods that already return a boolean, such as a small utility class checking whether a number is even.

```java
package com.algorithmxlr8.util;

public class NumberUtils {

    public static boolean isEven(int number) {
        return number % 2 == 0;
    }
}
```

```java
package com.algorithmxlr8.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertFalse;

class NumberUtilsTest {

    @Test
    void isEven_returnsTrue_forEvenNumber() {
        assertTrue(NumberUtils.isEven(4));
    }

    @Test
    void isEven_returnsFalse_forOddNumber() {
        assertFalse(NumberUtils.isEven(7));
    }
}
```

> **NumberUtils returns for more than one topic**
>
> This same NumberUtils class gains an isPrime method in Parameterized Tests, later in this module, to avoid copy pasting a near identical test method for every input.

---

## 4. assertNull and assertNotNull: Checking for a Value's Presence

**assertNull** and **assertNotNull** check whether a reference is null, useful anywhere a method's result depends on whether something was ever set. A small Person class with an optional nickname field demonstrates both directions cleanly.

```java
package com.algorithmxlr8.profile;

public class Person {

    private final String name;
    private String nickname;

    public Person(String name) {
        this.name = name;
    }

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }
}
```

```java
package com.algorithmxlr8.profile;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertNotNull;

class PersonTest {

    @Test
    void nickname_isNull_whenNeverSet() {
        Person person = new Person("Aditi");

        assertNull(person.getNickname());
    }

    @Test
    void nickname_isNotNull_afterBeingSet() {
        Person person = new Person("Aditi");
        person.setNickname("Adi");

        assertNotNull(person.getNickname());
    }
}
```

---

## 5. assertThrows: Testing Code That Should Throw

Exception Hierarchy and try-catch, back in Module 10, covered how Java code throws and handles exceptions. **assertThrows** is the assertion built specifically to verify that behavior: it runs a lambda, and passes only if that lambda throws an exception of exactly the given type.

Extending Calculator with a divide method that throws ArithmeticException on division by zero gives a real, concrete case to test.

```java
package com.algorithmxlr8.calculator;

public class Calculator {

    public int add(int a, int b) {
        return a + b;
    }

    public int subtract(int a, int b) {
        return a - b;
    }

    public int divide(int a, int b) {
        if (b == 0) {
            throw new ArithmeticException("Division by zero");
        }
        return a / b;
    }
}
```

```java
@Test
void divide_throwsArithmeticException_whenDividingByZero() {
    Calculator calculator = new Calculator();

    ArithmeticException exception = assertThrows(
        ArithmeticException.class,
        () -> calculator.divide(10, 0)
    );

    assertEquals("Division by zero", exception.getMessage());
}
```

![assertThrows runs the given lambda, if the expected exception type is thrown it returns that exception and the test passes, if no exception or the wrong type is thrown the test fails](images/assertions/1784372156338-173471543.png)

*assertThrows returns the thrown exception itself, letting a test go on to check its message or other properties, exactly as shown above.*

![ArithmeticException is an unchecked RuntimeException, the same hierarchy Exception Hierarchy covered, and assertThrows(ArithmeticException.class, lambda) confirms specifically that type was thrown by dividing by zero](images/assertions/1784372158064-500717711.png)

*assertThrows works with any Throwable type, checked or unchecked, custom or built in.*

| Approach | How it checks for the exception |
|---|---|
| Old JUnit 4 style | Call the method inside a try block, catch the exception manually, and call fail() if the catch block is never reached |
| assertThrows (JUnit 5) | One line: assertThrows(ExceptionType.class, lambda) fails automatically if the exception never happens, and returns it if it does |

> **assertThrows fails if nothing is thrown too**
>
> It is easy to assume assertThrows only checks the exception's type, but it equally fails the test if the lambda completes normally without throwing anything at all. Both directions are covered by one call.

---

## 6. Why a Failing Assertion Only Fails Its Own Test Method

When an assertion's condition is not met, it throws an **AssertionError**. The Jupiter engine catches that error at the boundary of the single @Test method it was running, records that one method as failed, and moves straight on to the next @Test method in the class.

This is exactly why JUnit shows a per method pass or fail count rather than stopping at the first failure: **one broken test never hides the results of every other test**, which matters enormously once a class holds dozens of test methods.

![Three @Test methods in the same class run independently, testOne passes, testTwo fails its assertion, and testThree still runs and passes on its own](images/assertions/1784372159732-831476029.png)

*A failure is scoped to the single method it happened in. A CI report showing 47 passed and 1 failed is telling you exactly that, not that the whole run stopped at the first problem.*

> **One test method, one assertion failure, one AssertionError**
>
> The moment one assertion fails inside a method, any code written after it in that same method never runs, since the AssertionError immediately exits the method. Other @Test methods are entirely unaffected.

---

## 7. Key Takeaways

- Assertions, from org.junit.jupiter.api.Assertions, are what actually decide whether a @Test method passes or fails, not the @Test annotation itself.
- **assertEquals(expected, actual)** compares two values, and needs a third delta argument when comparing double or float values.
- **assertTrue** and **assertFalse** check a boolean condition directly, fitting naturally around methods that already return boolean.
- **assertNull** and **assertNotNull** check whether a reference was ever set.
- **assertThrows(type, lambda)** is purpose built for exceptions covered back in Module 10: it fails if the expected exception never happens, and returns it if it does.
- A failed assertion throws an AssertionError scoped to its own @Test method only, which is why one failing test never prevents every other test in the class from running and reporting its own result.
