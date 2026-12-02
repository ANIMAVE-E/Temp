# Mockito Basics

*Java › Testing*

Source: https://algorithmxlr8.io/languages/java/module-24-testing/mockito-basics

Parameterized Tests covered running one test method against many inputs. Every example in this module so far, Calculator, NumberUtils, BankAccount, has had one thing in common: no real external dependency to worry about. A real application rarely stays that simple, and testing a class that depends on a database, a network call, or another slow, unpredictable service needs a different tool.

**Mockito** is the standard library for creating fake, controllable stand-ins for exactly those dependencies, so a class can be tested entirely on its own, in isolation.

---

## 1. The Problem: Testing a Class in Isolation From Its Dependencies

Consider an OrderService that depends on an OrderRepository to actually store and look up orders, the same OrderService named as Packaging JAR's runnable jar example back in Module 23.

```java
package com.algorithmxlr8.orderservice;

public class Order {

    private final String id;
    private final double amount;

    public Order(String id, double amount) {
        this.id = id;
        this.amount = amount;
    }

    public String getId() {
        return id;
    }

    public double getAmount() {
        return amount;
    }
}
```

```java
package com.algorithmxlr8.orderservice;

public interface OrderRepository {

    Order findById(String id);

    void save(Order order);
}
```

```java
package com.algorithmxlr8.orderservice;

public class OrderService {

    private final OrderRepository orderRepository;

    public OrderService(OrderRepository orderRepository) {
        this.orderRepository = orderRepository;
    }

    public Order getOrder(String id) {
        Order order = orderRepository.findById(id);
        if (order == null) {
            throw new IllegalArgumentException("Order not found: " + id);
        }
        return order;
    }

    public void placeOrder(Order order) {
        orderRepository.save(order);
    }
}
```

A real OrderRepository implementation would open a real database connection. Testing OrderService directly against that real implementation would mean every test needs a running database, runs slowly, and can fail for reasons that have nothing to do with OrderService's own logic at all.

![OrderService normally depends on a real OrderRepository that hits an actual database, but a test can give it a mock OrderRepository instead, a fake object fully controlled by the test](images/mockito-basics/1784372698136-204924856.png)

*Nothing about OrderService's own code changes. Only what gets passed into its constructor changes between production and a test.*

![OrderServiceTest exercises only OrderService's own logic, while a real OrderRepository implementation, like one backed by a real database, gets its own separate set of tests](images/mockito-basics/1784372700375-267034329.png)

*This is exactly what unit isolation means: one class's logic tested on its own, with every dependency replaced by a controlled fake.*

> **Mockito needs its own dependency**
>
> Unlike parameterized tests, Mockito is not part of junit-jupiter at all. It needs its own pom.xml entries, org.mockito:mockito-core, and, for the cleaner @Mock syntax covered later in this topic, org.mockito:mockito-junit-jupiter, both with scope test.

---

## 2. mock(): Creating a Fake Object

**mock()**, a static method from org.mockito.Mockito, takes a class or interface and returns a fake object implementing it. That fake object has none of the real logic behind it, every method simply returns a default empty value, like null or zero, until it is explicitly told what to do.

```java
import static org.mockito.Mockito.mock;

OrderRepository orderRepository = mock(OrderRepository.class);
```

![mock(OrderRepository.class) produces a fake object implementing OrderRepository, with no real logic inside, returning nothing meaningful until stubbed](images/mockito-basics/1784372702340-222977434.png)

*This fake object can be passed anywhere a real OrderRepository is expected, since it genuinely implements the same interface.*

---

## 3. when() and thenReturn(): Stubbing Behavior

A freshly created mock returns null from every method by default, which is rarely useful on its own. **when(...).thenReturn(...)** tells the mock exactly what to return for one specific method call, a process called **stubbing**.

```java
import static org.mockito.Mockito.when;

Order expectedOrder = new Order("order-1", 250.0);
when(orderRepository.findById("order-1")).thenReturn(expectedOrder);
```

![when(repository.findById(id)) describes the exact call being configured, and thenReturn(expectedOrder) makes that specific call return expectedOrder whenever it happens](images/mockito-basics/1784372704364-700783110.png)

*Only calls that match the stubbed arguments exactly return the stubbed value. Any other argument falls back to the default empty value.*

> **Stubbing matches arguments exactly**
>
> when(orderRepository.findById("order-1")).thenReturn(expectedOrder) only applies to calls made with exactly the string "order-1". Calling findById with a different id on the same mock returns null, since that call was never stubbed. Mockito's argument matchers, like any(), relax this when needed, but exact values are the default and the common case.

---

## 4. Putting It Together: OrderService With a Mocked OrderRepository

Combining mock() and when().thenReturn() gives a complete, real test for getOrder, run entirely without a real database.

```java
package com.algorithmxlr8.orderservice;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class OrderServiceTest {

    @Test
    void getOrder_returnsOrderFromRepository() {
        OrderRepository orderRepository = mock(OrderRepository.class);
        Order expectedOrder = new Order("order-1", 250.0);
        when(orderRepository.findById("order-1")).thenReturn(expectedOrder);

        OrderService orderService = new OrderService(orderRepository);
        Order result = orderService.getOrder("order-1");

        assertEquals(expectedOrder, result);
    }
}
```

![OrderService is written against the OrderRepository interface, a real implementation is wired in for production, and a Mockito mock is wired in for the test, without OrderService itself ever changing](images/mockito-basics/1784372707267-428282607.png)

*OrderService has no idea whether it is talking to a real database or a mock. It only knows it received something implementing OrderRepository.*

---

## 5. verify(): Checking a Method Was Actually Called

Some methods, like placeOrder, matter for what they cause to happen rather than what they return. **verify()** checks that a specific method was actually called on a mock, which is exactly the kind of check assertEquals cannot express on its own.

```java
package com.algorithmxlr8.orderservice;

import org.junit.jupiter.api.Test;

import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;

class OrderServiceTest {

    @Test
    void placeOrder_savesOrderThroughRepository() {
        OrderRepository orderRepository = mock(OrderRepository.class);
        OrderService orderService = new OrderService(orderRepository);
        Order order = new Order("order-2", 99.0);

        orderService.placeOrder(order);

        verify(orderRepository).save(order);
    }
}
```

![orderService.placeOrder(order) internally calls repository.save(order), and verify(repository).save(order) confirms that exact call actually happened](images/mockito-basics/1784372709120-637332617.png)

*If placeOrder had a bug and never called save, verify would fail the test immediately, even though there was no return value to assert on.*

> **verify() can also check how many times, or never**
>
> verify(orderRepository, times(2)).save(order) requires the call to have happened exactly twice, and verify(orderRepository, never()).save(order) requires it never happened at all. The plain verify(orderRepository).save(order) shown above is shorthand for exactly once.

| Mockito call | What it does |
|---|---|
| mock(Type.class) | Creates a fake object implementing the given class or interface |
| when(mock.method(args)).thenReturn(value) | Stubs one specific method call to return the given value |
| verify(mock).method(args) | Confirms that exact method call actually happened on the mock |

---

## 6. A Cleaner Syntax: @ExtendWith(MockitoExtension.class) and @Mock

Calling mock() by hand inside every test method works, but real projects usually reach for a shorter form: annotating a field with **@Mock** and the test class with **@ExtendWith(MockitoExtension.class)**, both from Mockito's JUnit 5 integration.

```java
package com.algorithmxlr8.orderservice;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock
    private OrderRepository orderRepository;

    @Test
    void getOrder_returnsOrderFromRepository() {
        Order expectedOrder = new Order("order-1", 250.0);
        when(orderRepository.findById("order-1")).thenReturn(expectedOrder);

        OrderService orderService = new OrderService(orderRepository);
        Order result = orderService.getOrder("order-1");

        assertEquals(expectedOrder, result);
    }
}
```

MockitoExtension creates the mock behind the @Mock annotated field automatically before each test, the same way @BeforeEach builds a fresh object, so no test method needs to call mock() itself. Both styles produce an identical mock underneath.

| Approach | How the mock is created |
|---|---|
| Manual mock() | Each test method calls mock(OrderRepository.class) itself, no extra setup needed on the class |
| @ExtendWith(MockitoExtension.class) and @Mock | The extension creates the mock automatically before each test, the class only declares an annotated field |

---

## 7. Key Takeaways

- Mockito solves testing a class in isolation from real, slow, or unpredictable dependencies like a database or an external service.
- **mock(Type.class)** creates a fake object implementing a given class or interface, with no real logic inside until stubbed.
- **when(mock.method(args)).thenReturn(value)** stubs a mock so a specific call returns a specific value, matching arguments exactly by default.
- **verify(mock).method(args)** confirms a specific method was actually called on the mock, useful for behavior that matters more than any return value.
- Mockito needs its own pom.xml dependencies, mockito-core and, for the @Mock annotation style, mockito-junit-jupiter, neither pulled in by junit-jupiter.
- @ExtendWith(MockitoExtension.class) with @Mock fields is the common real-world shorthand for calling mock() manually inside every test method.
