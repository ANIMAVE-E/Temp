# Test Lifecycle

*Java › Testing*

Source: https://algorithmxlr8.io/languages/java/module-24-testing/test-lifecycle

Assertions covered why one failing assertion only fails the single @Test method it happened in, never the whole suite. That independence between test methods only holds up if the **object being tested** is also independent from one test to the next. If two tests quietly share the same mutable object, one test's leftover changes can bleed into another, no matter how correct each test's own assertions are.

This topic covers JUnit's **test lifecycle annotations**: **@BeforeEach** and **@AfterEach**, which run around every single test method, and **@BeforeAll** and **@AfterAll**, which run exactly once for an entire test class.

---

## 1. Recap: Fresh State Matters, Not Just Independent Assertions

A common mistake when starting out with tests is creating one object at the top of a test class and reusing it across every test method, the same way a single Calculator instance was reused informally in earlier examples. For a Calculator with no internal state, that causes no harm. For an object like a bank account, whose balance changes every time a method is called on it, reusing the same instance quietly connects tests that should have nothing to do with each other.

JUnit's lifecycle annotations exist specifically to give every test method a clean, predictable starting point, without repeating the same setup code inside each one.

---

## 2. @BeforeEach and @AfterEach: Running Around Every Test Method

A method annotated **@BeforeEach** runs immediately before every single @Test method in the class, and a method annotated **@AfterEach** runs immediately after every single one finishes. The most common use of @BeforeEach is exactly this: building a fresh object before each test runs, so no test ever starts from wherever the previous test happened to leave things.

```java
package com.algorithmxlr8.banking;

public class BankAccount {

    private double balance;

    public BankAccount(double initialBalance) {
        this.balance = initialBalance;
    }

    public void deposit(double amount) {
        balance += amount;
    }

    public void withdraw(double amount) {
        if (amount > balance) {
            throw new IllegalStateException("Insufficient balance");
        }
        balance -= amount;
    }

    public double getBalance() {
        return balance;
    }
}
```

```java
package com.algorithmxlr8.banking;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class BankAccountTest {

    private BankAccount account;

    @BeforeEach
    void setUp() {
        account = new BankAccount(100.0);
    }

    @AfterEach
    void tearDown() {
        System.out.println("Balance at end of test: " + account.getBalance());
    }

    @Test
    void deposit_increasesBalance() {
        account.deposit(50.0);

        assertEquals(150.0, account.getBalance());
    }

    @Test
    void withdraw_decreasesBalance() {
        account.withdraw(30.0);

        assertEquals(70.0, account.getBalance());
    }
}
```

![Each test method gets its own BeforeEach and AfterEach call wrapped around it, so setUp runs fresh before every test and tearDown runs right after](images/test-lifecycle/1784372317940-399916350.png)

*Neither test method above ever sees a balance left over from the other, because setUp rebuilds the account before each one runs.*

> **@AfterEach is for more than logging**
>
> The example above prints a balance for illustration, but @AfterEach is genuinely useful for closing a file, a database connection, or a network resource that a test opened, or deleting a temporary file a test created, so nothing leaks from one test into the next.

---

## 3. @BeforeAll and @AfterAll: Running Once for the Whole Class

Some setup is too expensive to repeat before every single test method, opening a real database connection pool being the classic example. **@BeforeAll** runs exactly once, before any test method in the class, and **@AfterAll** runs exactly once, after every test method has finished.

```java
class LifecycleDemoTest {

    @BeforeAll
    static void beforeAll() {
        System.out.println("BeforeAll: runs once, before any test method");
    }

    @BeforeEach
    void beforeEach() {
        System.out.println("BeforeEach: runs before every test method");
    }

    @Test
    void firstTest() {
        System.out.println("Running firstTest");
    }

    @Test
    void secondTest() {
        System.out.println("Running secondTest");
    }

    @AfterEach
    void afterEach() {
        System.out.println("AfterEach: runs after every test method");
    }

    @AfterAll
    static void afterAll() {
        System.out.println("AfterAll: runs once, after every test method finished");
    }
}
```

```bash
BeforeAll: runs once, before any test method
BeforeEach: runs before every test method
Running firstTest
AfterEach: runs after every test method
BeforeEach: runs before every test method
Running secondTest
AfterEach: runs after every test method
AfterAll: runs once, after every test method finished
```

![BeforeAll runs once before anything else, then every BeforeEach, Test, and AfterEach for the whole class runs, then AfterAll runs once at the very end](images/test-lifecycle/1784372320102-44951220.png)

*No matter how many @Test methods a class has, BeforeAll and AfterAll each run exactly one time total, never once per test.*

| Aspect | @BeforeEach / @AfterEach | @BeforeAll / @AfterAll |
|---|---|---|
| Runs | Before or after every single @Test method | Once, before or after the entire class |
| Must be static | No, ordinary instance methods | Yes, by default |
| Typical use | Building a fresh object per test, cleaning up per test resources | Expensive setup shared safely across every test, like a connection pool |

---

## 4. Why @BeforeAll and @AfterAll Must Be Static

By default, JUnit creates a **brand new instance** of the test class for every single @Test method it runs. This is precisely why @BeforeEach reliably gives each test a fresh object: setUp runs on a new instance every time, right along with the test method it precedes.

That same behavior is exactly why @BeforeAll and @AfterAll cannot be ordinary instance methods. Since a new instance exists per test, no single instance is ever around for the whole class, so nothing an instance method sets up could survive from one test to the next anyway. A **static** method belongs to the class itself rather than any one instance, which is the only thing that can genuinely run once and be seen by every test.

![JUnit creates a separate instance of the test class for testOne, testTwo, and testThree, but static members belong to the class itself and are shared across all three instances](images/test-lifecycle/1784372321690-521818031.png)

*This is not an arbitrary rule enforced for no reason. It follows directly from JUnit giving every test method its own fresh instance by default.*

> **There is an escape hatch: @TestInstance(PER_CLASS)**
>
> Annotating a test class with @TestInstance(TestInstance.Lifecycle.PER_CLASS) tells JUnit to reuse one single instance for every test method in that class, which then allows @BeforeAll and @AfterAll to be ordinary, non-static instance methods. The tradeoff is that it reintroduces the exact shared instance state this topic otherwise avoids, so it is used deliberately, not as a default habit.

---

## 5. The Full Picture: BankAccount With All Four Annotations

Putting all four annotations together on the running BankAccount example shows how a genuinely expensive resource, a connection pool, is opened once for the whole class, while every individual test still starts from its own untouched account.

```java
package com.algorithmxlr8.banking;

import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class BankAccountTest {

    private static int connectionPoolSize;
    private BankAccount account;

    @BeforeAll
    static void openConnectionPool() {
        connectionPoolSize = 10;
        System.out.println("Connection pool opened once for the whole class");
    }

    @AfterAll
    static void closeConnectionPool() {
        connectionPoolSize = 0;
        System.out.println("Connection pool closed once, after every test finished");
    }

    @BeforeEach
    void setUp() {
        account = new BankAccount(100.0);
    }

    @Test
    void deposit_increasesBalance() {
        account.deposit(50.0);

        assertEquals(150.0, account.getBalance());
    }

    @Test
    void withdraw_decreasesBalance() {
        account.withdraw(30.0);

        assertEquals(70.0, account.getBalance());
    }
}
```

| Step | What Runs |
|---|---|
| 1 | openConnectionPool, once, before either test |
| 2 | setUp, building a fresh BankAccount for deposit_increasesBalance |
| 3 | deposit_increasesBalance runs and passes |
| 4 | setUp, building another fresh BankAccount for withdraw_decreasesBalance |
| 5 | withdraw_decreasesBalance runs and passes |
| 6 | closeConnectionPool, once, after both tests finished |

---

## 6. Shared Mutable State and Flaky Tests

Skipping @BeforeEach and instead sharing one static BankAccount across every test method looks harmless at first glance, since each test's own assertion still looks correct in isolation. The problem only appears once the order tests happen to run in changes, and **JUnit does not guarantee test methods run in the order they are declared**.

```java
class FlakyBankAccountTest {

    private static BankAccount sharedAccount = new BankAccount(100.0);

    @Test
    void deposit_increasesBalance() {
        sharedAccount.deposit(50.0);

        assertEquals(150.0, sharedAccount.getBalance());
    }

    @Test
    void withdraw_decreasesBalance() {
        sharedAccount.withdraw(30.0);

        assertEquals(70.0, sharedAccount.getBalance());
    }
}
```

If deposit_increasesBalance happens to run first, the balance goes from 100 to 150, that test passes, then withdraw_decreasesBalance runs on the same shared account and goes from 150 to 120, but it asserts 70 and fails. Run the exact same two tests in the opposite order and deposit_increasesBalance is the one that fails instead. Nothing about either test's own logic changed, only which one runs first, which is the exact definition of a **flaky test**.

![With one shared static BankAccount, running the deposit test before the withdraw test makes both pass, but running them in the opposite order makes one of them fail, purely because of leftover state](images/test-lifecycle/1784372324171-649792452.png)

*The tests did not become wrong. They were always order dependent, and that dependency stayed hidden until the order happened to change.*

![With @BeforeEach creating a brand new BankAccount before every test, both the deposit test and the withdraw test start from the same clean balance every time, regardless of which one runs first](images/test-lifecycle/1784372328007-581628646.png)

*This is the exact fix Section 2 already showed. A fresh object per test is not a stylistic preference, it is what makes a test's outcome independent of test order.*

> **Flaky tests erode trust in the whole suite**
>
> A test that sometimes passes and sometimes fails, for no code reason, teaches a team to ignore red test results altogether, which defeats the entire purpose of having a test suite. Shared mutable state between tests is one of the most common root causes.

---

## 7. Key Takeaways

- **@BeforeEach** and **@AfterEach** run before and after every single @Test method, most commonly used to build a fresh object so no test starts from another test's leftover state.
- **@BeforeAll** and **@AfterAll** run exactly once for the whole class, suited to genuinely expensive setup like opening a connection pool.
- @BeforeAll and @AfterAll must be static by default, because JUnit creates a new test class instance per test method, so only the class's own static members can persist across every one of them.
- @TestInstance(PER_CLASS) allows non-static @BeforeAll and @AfterAll by reusing one instance for the whole class, at the cost of reintroducing shared instance state.
- Sharing one mutable object across tests without resetting it makes test outcomes depend on execution order, since JUnit does not guarantee tests run in declaration order, producing exactly what is meant by a **flaky test**.
- A fresh, independent object built in @BeforeEach for every test is what actually guarantees a test's result depends only on its own logic, never on which other tests ran before it.
