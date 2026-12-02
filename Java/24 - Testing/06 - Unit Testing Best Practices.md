# Unit Testing Best Practices

*Java › Testing*

Source: https://algorithmxlr8.io/languages/java/module-24-testing/unit-testing-best-practices

JUnit opened this module with @Test and how tests are discovered and run. Assertions covered how a test actually decides pass or fail. Test Lifecycle covered giving every test a fresh, independent starting point. Parameterized Tests covered running one method against many inputs instead of copy pasting. Mockito Basics covered testing a class in isolation from its real, slow, or external dependencies.

None of that guarantees the tests themselves are actually **good** tests. A test can use every mechanism covered so far and still be confusing, brittle, or nearly worthless. This closing topic of Module 24 covers the habits that keep a test suite genuinely useful long after it was first written.

---

## 1. Recap: From Working Tests to Good Tests

Every topic in this module added a mechanism: an annotation, an assertion, a lifecycle hook, a parameter source, a mock. Mechanically correct use of all of them still leaves real choices in how a test is written, choices that decide whether that test helps or quietly gets in the way months later.

The practices in this topic are not new JUnit or Mockito features. They are how experienced teams actually use the features this whole module already covered.

---

## 2. The AAA Pattern: Arrange, Act, Assert

Nearly every well written test, including almost every example shown across this entire module, follows the same three part shape, often called **AAA**: **Arrange** the objects and inputs a test needs, **Act** by calling the one method under test, then **Assert** that the result is what was expected.

```java
@Test
void deposit_increasesBalance() {
    // Arrange
    BankAccount account = new BankAccount(100.0);

    // Act
    account.deposit(50.0);

    // Assert
    assertEquals(150.0, account.getBalance());
}
```

![Arrange builds the object and inputs a test needs, Act calls the one method under test, and Assert checks the result that call produced](images/unit-testing-best-practices/1784372851601-886237916.png)

*This same three part shape appears in nearly every test written across this module, whether the comments are actually written out or not.*

Testing code that is expected to throw, using assertThrows from Assertions, naturally folds Act and Assert into a single line, since making the call and checking what it throws happen together.

```java
@Test
void shouldThrowException_whenBalanceIsInsufficient() {
    // Arrange
    BankAccount account = new BankAccount(50.0);

    // Act and Assert
    assertThrows(IllegalStateException.class, () -> account.withdraw(100.0));
}
```

> **The comments are optional, the shape is not**
>
> Writing out Arrange, Act, and Assert as comments is a helpful habit while learning, but the value is in keeping each part distinct and in that order, not in the comments themselves. Most experienced teams stop writing the comments once the pattern becomes automatic.

---

## 3. One Test, One Behavior

A single @Test method should focus on **one logical behavior**. This does not mean a test can only ever contain one assertion call, checking several properties of a single resulting object is still one behavior. It means unrelated scenarios, like a deposit, a withdrawal, and an error case, do not belong crammed into the same test method.

```java
@Test
void badTest_checksEverythingAtOnce() {
    BankAccount account = new BankAccount(100.0);

    account.deposit(50.0);
    assertEquals(150.0, account.getBalance());

    account.withdraw(30.0);
    assertEquals(120.0, account.getBalance());

    assertThrows(IllegalStateException.class, () -> account.withdraw(1000.0));
}
```

```java
@Test
void deposit_increasesBalance() {
    BankAccount account = new BankAccount(100.0);

    account.deposit(50.0);

    assertEquals(150.0, account.getBalance());
}

@Test
void withdraw_decreasesBalance() {
    BankAccount account = new BankAccount(100.0);

    account.withdraw(30.0);

    assertEquals(70.0, account.getBalance());
}

@Test
void shouldThrowException_whenBalanceIsInsufficient() {
    BankAccount account = new BankAccount(100.0);

    assertThrows(IllegalStateException.class, () -> account.withdraw(1000.0));
}
```

![One bloated test checking deposit, withdraw, and an exception all at once gives no clear signal about which behavior broke when it fails, while three focused tests each point directly at the one behavior that broke](images/unit-testing-best-practices/1784372853709-211343775.png)

*The second version is longer in total lines, but every individual failure tells you immediately and precisely what stopped working.*

> **Watch the failure message, not just the line count**
>
> Splitting badTest_checksEverythingAtOnce into three focused tests means a single broken behavior fails exactly one test method by name, instead of failing one long test at whichever assertion happened to come first.

---

## 4. Descriptive Test Names as Documentation

JUnit already covered naming conventions like methodName_condition_expectedResult. This topic's shouldThrowException_whenBalanceIsInsufficient is a concrete example of that convention doing real work: reading the name alone tells you the exact behavior and the exact condition that triggers it, with no need to open the method body at all.

| Test name | What it actually communicates |
|---|---|
| testWithdraw | Almost nothing beyond which method is involved |
| withdraw_test2 | Even less, and invites a testWithdraw and a withdraw_test2 to silently drift apart in meaning |
| shouldThrowException_whenBalanceIsInsufficient | The exact behavior expected and the exact condition that triggers it |

![testWithdraw tells you almost nothing about what is actually checked, while shouldThrowException_whenBalanceIsInsufficient tells you the exact behavior and condition being tested](images/unit-testing-best-practices/1784372855532-51627141.png)

*A well named test suite reads almost like a specification of the class's behavior, one method name at a time.*

---

## 5. Testing Behavior, Not Implementation Details

A good test verifies **what** a class does, through its public methods, never **how** it does it internally. Reaching into a private method, an internal field, or an internal data structure ties a test to an implementation choice that has nothing to do with correctness, and can break the test the moment that internal detail changes, even when the observable behavior stays perfectly correct.

```java
@Test
void badTest_invokesPrivateMethodDirectly() throws Exception {
    BankAccount account = new BankAccount(100.0);

    Method calculateInterest = BankAccount.class.getDeclaredMethod("calculateInterest");
    calculateInterest.setAccessible(true);
    double interest = (double) calculateInterest.invoke(account);

    assertEquals(2.0, interest);
}
```

```java
@Test
void applyInterest_increasesBalanceByCalculatedAmount() {
    BankAccount account = new BankAccount(100.0);

    account.applyInterest();

    assertEquals(102.0, account.getBalance());
}
```

![A test that calls a private method directly through reflection breaks the moment that private method is renamed, even if behavior is unchanged, while a test that calls the public applyInterest method and checks getBalance survives any internal rewrite](images/unit-testing-best-practices/1784372857474-431419174.png)

*Renaming calculateInterest, or replacing it with an entirely different internal calculation, never touches applyInterest_increasesBalanceByCalculatedAmount, as long as the observable result stays correct.*

> **This is exactly what makes refactoring safe**
>
> JUnit opened this module by tying tests to the confidence to refactor. A test coupled to implementation details takes that confidence away again, since it can fail from a harmless internal rewrite, not from an actual bug.

---

## 6. Test Coverage: A Useful Signal, Not a Goal to Chase

**Test coverage** measures which lines or branches of code actually ran during the test suite. It is genuinely useful for spotting code nobody has tested at all. It is not, by itself, a measure of whether the tests that do exist are actually any good.

```java
@Test
void coverageOnly_callsMethodWithNoRealAssertion() {
    BankAccount account = new BankAccount(100.0);

    account.deposit(50.0);
    // No real assertion here at all, yet this line of production code
    // still counts as covered by a coverage report
}
```

This test executes the deposit line, so a coverage tool happily counts it as covered. It checks nothing at all, so a real bug in deposit would still leave this test passing. A codebase can reach a high coverage percentage entirely full of tests shaped like this one, while catching almost nothing.

![A test that runs deposit with no real assertion still counts toward coverage but catches nothing, while a test with a real assertion on the resulting balance also counts toward coverage and actually catches bugs](images/unit-testing-best-practices/1784372859357-71305447.png)

*Coverage percentage cannot tell these two tests apart. Only reading the test itself can.*

> **An honest take on coverage targets**
>
> Chasing a specific coverage number, like a mandated 100%, tends to produce exactly the hollow kind of test shown above, written purely to make a number move. Coverage is far more useful as a way to find genuinely untested code than as a target to hit for its own sake.

---

## 7. Module Wrap-Up: Testing

This closes Module 24, Testing. JUnit opened with @Test and how the Jupiter engine discovers and runs a test method. Assertions covered the family of checks, assertEquals, assertTrue, assertFalse, assertNull, assertNotNull, and assertThrows, that actually decide a test's outcome. Test Lifecycle covered @BeforeEach and @BeforeAll giving every test a clean, independent starting point. Parameterized Tests covered running one method against many inputs with @ValueSource and @CsvSource. Mockito Basics covered testing a class in isolation from its real dependencies using mock, when, thenReturn, and verify. This topic closed the loop, covering how to write tests, using every one of those tools, that stay clear, focused, and trustworthy.

![JUnit's @Test marks a test case, Assertions decide pass or fail, Test Lifecycle gives every test fresh state, Parameterized Tests reduce duplication across inputs, Mockito isolates real dependencies, and Best Practices is what keeps all of it worth trusting](images/unit-testing-best-practices/1784372861124-542224522.png)

*Calculator, NumberUtils, BankAccount, and OrderService together carried one running example across all six topics of this module.*

---

## 8. Key Takeaways

- The **AAA pattern**, Arrange, Act, Assert, is the shape behind nearly every well written test in this entire module.
- A test should focus on **one logical behavior**, not several unrelated scenarios crammed into one method, so a failure points directly at what actually broke.
- A **descriptive test name**, like shouldThrowException_whenBalanceIsInsufficient, documents the exact behavior and condition being tested, without needing to read the method body.
- Good tests verify **observable behavior** through public methods, never internal implementation details, which is what keeps a test suite safe to refactor against.
- **Test coverage** is a useful signal for finding untested code, but a high percentage does not by itself mean the tests are actually catching bugs.
- This wraps up Module 24, Testing: from @Test and assertions, through fresh test state and reduced duplication, to isolating real dependencies and writing tests worth trusting.
