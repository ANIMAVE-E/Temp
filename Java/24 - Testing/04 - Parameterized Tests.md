# Parameterized Tests

*Java › Testing*

Source: https://algorithmxlr8.io/languages/java/module-24-testing/parameterized-tests

Test Lifecycle covered giving every test a fresh, independent starting point using @BeforeEach. This topic tackles a different, equally common problem: needing the exact same test logic run against several different inputs, without writing a nearly identical @Test method for every single one.

**@ParameterizedTest**, combined with a source of inputs like **@ValueSource** or **@CsvSource**, runs one test method body repeatedly, once per input, reducing what would otherwise be many copy pasted methods down to one.

---

## 1. Recap: The Problem With Copy-Pasted Test Methods

Imagine testing a new isPrime method against several known prime numbers, the ordinary way, one @Test method per value.

```java
class NumberUtilsTest {

    @Test
    void isPrime_returnsTrue_for2() {
        assertTrue(NumberUtils.isPrime(2));
    }

    @Test
    void isPrime_returnsTrue_for3() {
        assertTrue(NumberUtils.isPrime(3));
    }

    @Test
    void isPrime_returnsTrue_for5() {
        assertTrue(NumberUtils.isPrime(5));
    }

    @Test
    void isPrime_returnsTrue_for7() {
        assertTrue(NumberUtils.isPrime(7));
    }
}
```

Every one of these four methods is identical except for one literal number. Adding a fifth value to check means copying a whole method again, and a typo in one copy is easy to miss since the methods all look so similar to each other.

![Six nearly identical @Test methods, each hardcoding one value, collapse into a single @ParameterizedTest method paired with a list of values](images/parameterized-tests/1784372554719-527640240.png)

*The test logic itself never changes across these methods, only the literal value does. That is exactly the situation @ParameterizedTest is built for.*

---

## 2. @ParameterizedTest and @ValueSource: One Method, Many Inputs

Extending NumberUtils, already introduced in Assertions, with an isPrime method gives a real function worth testing against many inputs.

```java
package com.algorithmxlr8.util;

public class NumberUtils {

    public static boolean isEven(int number) {
        return number % 2 == 0;
    }

    public static boolean isPrime(int number) {
        if (number < 2) {
            return false;
        }
        for (int i = 2; i * i <= number; i++) {
            if (number % i == 0) {
                return false;
            }
        }
        return true;
    }
}
```

**@ParameterizedTest** replaces @Test on a method that takes a parameter, and **@ValueSource** supplies the list of literal values that parameter is filled with, one value per run of the method.

```java
package com.algorithmxlr8.util;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertFalse;

class NumberUtilsTest {

    @ParameterizedTest
    @ValueSource(ints = {2, 3, 5, 7, 11, 13})
    void isPrime_returnsTrue_forPrimeNumbers(int number) {
        assertTrue(NumberUtils.isPrime(number));
    }

    @ParameterizedTest
    @ValueSource(ints = {1, 4, 6, 8, 9, 15})
    void isPrime_returnsFalse_forNonPrimeNumbers(int number) {
        assertFalse(NumberUtils.isPrime(number));
    }
}
```

![ValueSource supplies a list of literal values, the Jupiter engine invokes the parameterized test method once for each value, and every invocation is reported and judged as its own independent result](images/parameterized-tests/1784372556858-876399020.png)

*Six values now run through one method body instead of six separate ones, and the true and false cases each got their own focused method.*

> **No new dependency needed**
>
> @ParameterizedTest and @ValueSource live in org.junit.jupiter.params, a different package from @Test and Assertions. No new pom.xml entry is required though, since junit-jupiter, the single dependency Maven Basics already declared, is an aggregator that pulls in the API, the engine, and parameterized test support together.

---

## 3. @CsvSource: Pairing Inputs With Their Expected Output

@ValueSource only supplies a single value per run, enough when a test just checks true or false. Testing Calculator's add method needs more: two inputs and the sum they are expected to produce. **@CsvSource** supplies one comma separated row of values per invocation, bound positionally to the method's parameters in order.

```java
package com.algorithmxlr8.calculator;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.junit.jupiter.api.Assertions.assertEquals;

class CalculatorTest {

    @ParameterizedTest
    @CsvSource({
        "2, 3, 5",
        "10, 5, 15",
        "-1, 1, 0",
        "0, 0, 0"
    })
    void add_returnsSumOfGivenPair(int a, int b, int expected) {
        Calculator calculator = new Calculator();

        int result = calculator.add(a, b);

        assertEquals(expected, result);
    }
}
```

![Each CsvSource row is split by comma and bound positionally, so the row 2, 3, 5 fills a with 2, b with 3, and expected with 5](images/parameterized-tests/1784372558687-708024838.png)

*Four rows here replace what would otherwise be four separate, near identical test methods.*

> **Column order must match parameter order**
>
> CsvSource binds values purely by position, not by name. Reordering the method's parameters without reordering the CSV rows to match silently tests the wrong thing, since JUnit has no way to know a and b were meant to swap.

---

## 4. How Each Input Is Reported

A parameterized test method does not appear in a report as one single result. The Jupiter engine reports every invocation separately, by default labeled with an index and the argument it ran with, which is exactly what makes it possible to tell which specific input failed without reading any code.

```bash
isPrime_returnsTrue_forPrimeNumbers(int)
  [1] 2 -> PASS
  [2] 3 -> PASS
  [3] 5 -> PASS
  [4] 7 -> PASS
  [5] 11 -> PASS
  [6] 13 -> PASS
```

![isPrime_returnsTrue_forPrimeNumbers reports each invocation separately, invocation 1 with input 2 passed, invocation 4 with input 7 passed, invocation 6 with input 13 failed](images/parameterized-tests/1784372560269-145336442.png)

*If input 13 failed, the report says so directly. Nothing about reading the test method itself is needed to know which value broke.*

The default name attribute can also be customized directly on @ParameterizedTest, using placeholders like {0} for the first argument, to make the report read even more clearly.

```java
@ParameterizedTest(name = "isPrime({0}) should be true")
@ValueSource(ints = {2, 3, 5, 7, 11, 13})
void isPrime_returnsTrue_forPrimeNumbers(int number) {
    assertTrue(NumberUtils.isPrime(number));
}
```

---

## 5. Other Parameter Sources, Briefly

@ValueSource and @CsvSource cover the large majority of real parameterized tests, but JUnit provides a few other sources for less common shapes of input.

![@ParameterizedTest can draw its inputs from @ValueSource for one literal value per run, @CsvSource for a row of values per run, @EnumSource for every constant of a given enum, or @MethodSource for values built by a separate factory method](images/parameterized-tests/1784372562279-320009679.png)

*@ValueSource and @CsvSource, covered in depth above, handle the large majority of real test cases on their own.*

| Source | What it provides |
|---|---|
| @ValueSource | A single literal value per invocation: ints, strings, doubles, and a few other simple types |
| @CsvSource | One comma separated row of values per invocation, bound positionally to multiple parameters |
| @EnumSource | Every constant of a given enum, one per invocation |
| @MethodSource | Values supplied by a separate factory method, for cases too complex for a literal list |

> **Reach for @MethodSource only when literals stop being enough**
>
> @ValueSource and @CsvSource keep the list of inputs right next to the test that uses them, which is easier to read at a glance. @MethodSource is worth the extra indirection mainly when the inputs themselves need to be built with real Java code, not just typed as literals.

---

## 6. Why This Actually Reduces Duplication

The isPrime example in Section 1 needed a new @Test method, several lines long, for every single number worth checking. The parameterized version in Section 2 needs exactly one method, and adding a seventh or eighth value to check means adding one number to an existing list, not writing a new method at all.

This matters beyond just fewer lines of code. A bug fixed in the test logic itself now only needs fixing in one place. A new edge case discovered later is one new value added to an existing list, reviewed in a one line diff, rather than a new method that has to be checked for having copied the assertion correctly.

---

## 7. Key Takeaways

- **@ParameterizedTest** runs a single test method body once per supplied input, replacing many near identical @Test methods with one.
- **@ValueSource** supplies a list of single literal values, one per invocation, ideal for a simple true or false check like isPrime.
- **@CsvSource** supplies one row of comma separated values per invocation, bound positionally to multiple method parameters, ideal for input and expected output pairs.
- No new Maven dependency is needed: the junit-jupiter aggregator already declared in this course's pom.xml includes parameterized test support alongside the core API and engine.
- Every invocation of a parameterized test is reported separately, by index and argument by default, so a failing input is identified directly without reading the test method's code.
- Fewer, better maintained test methods is the real payoff: a new input to check becomes one new value in a list, not a new copy pasted method.
