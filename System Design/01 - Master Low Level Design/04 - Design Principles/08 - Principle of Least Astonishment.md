# Principle of Least Astonishment

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/principle-of-least-astonishment

This principle is simple: Code should behave the way a reasonable developer expects it to behave.**

**

When a developer reads code, they build a mental picture of what will happen. If the actual behavior is different from that expectation, the code becomes confusing and bugs become harder to find.  
**

The goal is to make code predictable. A reader should not be surprised by what happens when a function is called.

---

## 1. Where Expectations Come From

Before reading a function's implementation, developers form expectations based on its **name**, **parameters**, **return type**, and the common conventions of the language.

For example, a function named `getTotal()` naturally suggests that it will simply return a value.

A developer would not expect it to update a database, send an email, or modify application state.

If it does something unexpected, the code becomes surprising. The function may still work correctly, but every future developer now has to remember an unusual rule that the code itself never communicated.

The Principle of Least Astonishment encourages us to write code that matches common expectations. When names, signatures, and behavior all align, code becomes easier to read, easier to maintain, and much less likely to cause mistakes.

---

## 2. Code Examples: Matching vs Violating Expectations

A method named`getTotal()`creates a very clear expectation: it should simply return the total amount.

### Wrong: Violates Expectations

**javascript**

```javascript
class Order {

    double getTotal() {

        lastAccessedAt = Instant.now();      // changes state

        auditLogger.record("Total viewed");  // performs I/O

        return calculateTotal();
    }
}
```

**python**

```python
from datetime import datetime


class AuditLogger:
    def record(self, message):
        print(f"[AUDIT] {message}")


class Order:
    def __init__(self):
        self.price = 250.0
        self.last_accessed_at = None
        self.audit_logger = AuditLogger()

    def get_total(self):
        self.last_accessed_at = datetime.now()      # changes state

        self.audit_logger.record("Total viewed")    # performs I/O

        return self._calculate_total()

    def _calculate_total(self):
        return self.price


if __name__ == "__main__":
    order = Order()
    # Calling a plain-looking getter secretly mutates state and performs I/O
    print(f"Total: {order.get_total()}")
```

**java**

```java
import java.time.Instant;

public class Main {
    public static void main(String[] args) {
        Order order = new Order();
        // Calling a plain-looking getter secretly mutates state and performs I/O
        System.out.println("Total: " + order.getTotal());
    }
}

class AuditLogger {
    void record(String message) {
        System.out.println("[AUDIT] " + message);
    }
}

class Order {

    private double price = 250.0;
    private Instant lastAccessedAt;
    private AuditLogger auditLogger = new AuditLogger();

    double getTotal() {

        lastAccessedAt = Instant.now();      // changes state

        auditLogger.record("Total viewed");  // performs I/O

        return calculateTotal();
    }

    private double calculateTotal() {
        return price;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <chrono>
#include <string>
#include <iomanip>

class AuditLogger {
public:
    void record(const std::string& message) {
        std::cout << "[AUDIT] " << message << std::endl;
    }
};

class Order {
public:
    Order() : price_(250.0) {}

    double getTotal() {
        lastAccessedAt_ = std::chrono::system_clock::now(); // changes state

        auditLogger_.record("Total viewed"); // performs I/O

        return calculateTotal();
    }

private:
    double calculateTotal() const { return price_; }

    double price_;
    std::chrono::system_clock::time_point lastAccessedAt_;
    AuditLogger auditLogger_;
};

int main() {
    Order order;
    // Calling a plain-looking getter secretly mutates state and performs I/O
    double total = order.getTotal();
    std::cout << std::fixed << std::setprecision(1) << "Total: " << total << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class AuditLogger
{
    public void Record(string message)
    {
        Console.WriteLine("[AUDIT] " + message);
    }
}

class Order
{
    private double price = 250.0;
    private DateTime lastAccessedAt;
    private AuditLogger auditLogger = new AuditLogger();

    public double GetTotal()
    {
        lastAccessedAt = DateTime.UtcNow;

        auditLogger.Record("Total viewed");

        return CalculateTotal();
    }

    private double CalculateTotal()
    {
        return price;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Order order = new Order();
        Console.WriteLine("Total: " + order.GetTotal().ToString("0.0", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type AuditLogger struct{}

func (a *AuditLogger) Record(message string) {
	fmt.Println("[AUDIT] " + message)
}

type Order struct {
	price          float64
	lastAccessedAt time.Time
	auditLogger    *AuditLogger
}

func NewOrder() *Order {
	return &Order{price: 250.0, auditLogger: &AuditLogger{}}
}

func (o *Order) GetTotal() float64 {
	o.lastAccessedAt = time.Now()

	o.auditLogger.Record("Total viewed")

	return o.calculateTotal()
}

func (o *Order) calculateTotal() float64 {
	return o.price
}

func main() {
	order := NewOrder()
	fmt.Printf("Total: %.1f\n", order.GetTotal())
}
```

When a developer calls`getTotal()`, they expect a simple read operation. Instead, the method updates data and writes logs behind the scenes. The name gives no warning about these side effects.

---

### Right: Matches Expectations

**javascript**

```javascript
class Order {

    double getTotal() {

        return calculateTotal();
    }

    void recordAccess() {

        lastAccessedAt = Instant.now();
        auditLogger.record("Total viewed");
    }
}
```

**python**

```python
from datetime import datetime


class AuditLogger:
    def record(self, message):
        print(f"[AUDIT] {message}")


class Order:
    def __init__(self):
        self.price = 250.0
        self.last_accessed_at = None
        self.audit_logger = AuditLogger()

    def get_total(self):
        return self._calculate_total()

    def record_access(self):
        self.last_accessed_at = datetime.now()
        self.audit_logger.record("Total viewed")

    def _calculate_total(self):
        return self.price


if __name__ == "__main__":
    order = Order()
    # get_total() is now a pure read, exactly what its name promises
    print(f"Total: {order.get_total()}")
    # Side effects are explicit and opt-in
    order.record_access()
```

**java**

```java
import java.time.Instant;

public class Main {
    public static void main(String[] args) {
        Order order = new Order();
        // getTotal() is now a pure read, exactly what its name promises
        System.out.println("Total: " + order.getTotal());
        // Side effects are explicit and opt-in
        order.recordAccess();
    }
}

class AuditLogger {
    void record(String message) {
        System.out.println("[AUDIT] " + message);
    }
}

class Order {

    private double price = 250.0;
    private Instant lastAccessedAt;
    private AuditLogger auditLogger = new AuditLogger();

    double getTotal() {

        return calculateTotal();
    }

    void recordAccess() {

        lastAccessedAt = Instant.now();
        auditLogger.record("Total viewed");
    }

    private double calculateTotal() {
        return price;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <chrono>
#include <string>
#include <iomanip>

class AuditLogger {
public:
    void record(const std::string& message) {
        std::cout << "[AUDIT] " << message << std::endl;
    }
};

class Order {
public:
    Order() : price_(250.0) {}

    double getTotal() const {
        return calculateTotal();
    }

    void recordAccess() {
        lastAccessedAt_ = std::chrono::system_clock::now();
        auditLogger_.record("Total viewed");
    }

private:
    double calculateTotal() const { return price_; }

    double price_;
    std::chrono::system_clock::time_point lastAccessedAt_;
    AuditLogger auditLogger_;
};

int main() {
    Order order;
    // getTotal() is now a pure read, exactly what its name promises
    std::cout << std::fixed << std::setprecision(1) << "Total: " << order.getTotal() << std::endl;
    // Side effects are explicit and opt-in
    order.recordAccess();
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class AuditLogger
{
    public void Record(string message)
    {
        Console.WriteLine("[AUDIT] " + message);
    }
}

class Order
{
    private double price = 250.0;
    private DateTime lastAccessedAt;
    private AuditLogger auditLogger = new AuditLogger();

    public double GetTotal()
    {
        return CalculateTotal();
    }

    public void RecordAccess()
    {
        lastAccessedAt = DateTime.UtcNow;
        auditLogger.Record("Total viewed");
    }

    private double CalculateTotal()
    {
        return price;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Order order = new Order();
        Console.WriteLine("Total: " + order.GetTotal().ToString("0.0", CultureInfo.InvariantCulture));
        order.RecordAccess();
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type AuditLogger struct{}

func (a *AuditLogger) Record(message string) {
	fmt.Println("[AUDIT] " + message)
}

type Order struct {
	price          float64
	lastAccessedAt time.Time
	auditLogger    *AuditLogger
}

func NewOrder() *Order {
	return &Order{price: 250.0, auditLogger: &AuditLogger{}}
}

func (o *Order) GetTotal() float64 {
	return o.calculateTotal()
}

func (o *Order) RecordAccess() {
	o.lastAccessedAt = time.Now()
	o.auditLogger.Record("Total viewed")
}

func (o *Order) calculateTotal() float64 {
	return o.price
}

func main() {
	order := NewOrder()
	fmt.Printf("Total: %.1f\n", order.GetTotal())
	order.RecordAccess()
}
```

Now the behavior matches the names.

- `getTotal()` only returns the total.
- `recordAccess()` handles tracking and logging.

A developer can understand what will happen simply by reading the method names.

- If a method is named `getSomething()`, readers expect it to only read data.
- If it modifies state, writes logs, sends emails, updates a cache, or performs database operations, the behavior becomes surprising.

---

## 3. Common Ways This Principle Gets Violated

Operator Overloading That Means Something Unexpected: **Operators like `+`, `-`, or `*` come with built-in expectations. If `+` is overloaded to send a network request or perform some unrelated action, readers will be confused because the operator no longer behaves the way they expect.

The behavior may work, but it is surprising.

---

**1. Constructors with Expensive Side Effects: **Creating an object is usually expected to be simple and safe.

If a constructor opens a database connection, calls an external API, or writes a file, developers may accidentally trigger expensive operations just by creating an object. The behavior is hidden and unexpected.

---

**2. Inconsistent Error Handling: **A function should handle similar failures in a consistent way. If one method returns `null` when data is missing and another throws an exception for the same situation, callers must remember different rules for different methods.

Consistency makes code easier to understand and use.

---

**3. Setters That Silently Change Values **Suppose someone calls:

**javascript**

```javascript
setAge(-5);
```

**python**

```python
class Person:
    def __init__(self):
        self.age = 0

    def set_age(self, age):
        # Astonishing behavior: silently clamps instead of rejecting or accepting as-is
        self.age = max(age, 0)

    def get_age(self):
        return self.age


if __name__ == "__main__":
    person = Person()
    person.set_age(-5)
    # Caller believes age is -5, but it was silently changed to 0
    print(f"Stored age: {person.get_age()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Person person = new Person();
        person.setAge(-5);
        // Caller believes age is -5, but it was silently changed to 0
        System.out.println("Stored age: " + person.getAge());
    }
}

class Person {

    private int age;

    void setAge(int age) {
        // Astonishing behavior: silently clamps instead of rejecting or accepting as-is
        this.age = Math.max(age, 0);
    }

    int getAge() {
        return age;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <algorithm>

class Person {
public:
    void setAge(int age) {
        // Astonishing behavior: silently clamps instead of rejecting or accepting as-is
        age_ = std::max(age, 0);
    }

    int getAge() const { return age_; }

private:
    int age_ = 0;
};

int main() {
    Person person;
    person.setAge(-5);
    // Caller believes age is -5, but it was silently changed to 0
    std::cout << "Stored age: " << person.getAge() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Person
{
    private int age;

    public void SetAge(int age)
    {
        this.age = Math.Max(age, 0);
    }

    public int GetAge()
    {
        return age;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Person person = new Person();
        person.SetAge(-5);
        Console.WriteLine("Stored age: " + person.GetAge());
    }
}
```

**go**

```go
package main

import "fmt"

type Person struct {
	age int
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func (p *Person) SetAge(age int) {
	p.age = maxInt(age, 0)
}

func (p *Person) GetAge() int {
	return p.age
}

func main() {
	person := &Person{}
	person.SetAge(-5)
	fmt.Printf("Stored age: %d\n", person.GetAge())
}
```

Most developers expect one of two outcomes:

- The value is accepted.
- An error is reported.

If the setter silently changes `-5` to `0`, the caller may believe the age is `-5` while the object stores `0`.

The code works, but the behavior is surprising because the caller was never informed that the value was changed.

---

**3. The Common Theme: **All of these examples break the same rule:

> The code behaves differently from what its name, signature, or language conventions lead a reader to expect.

When behavior matches expectations, code feels natural and easy to use. When it doesn't, developers must constantly remember special cases, making bugs more likely.

---

## 4. Why This Is Worse Than an Ordinary Bug

An ordinary bug is usually easy to detect. The code produces the wrong result, a test fails, and the problem becomes visible immediately.

A violation of the Principle of Least **Astonishment** is more dangerous because the code may still produce the correct result.

**The problem is not in what the function returns**. The problem is in the hidden behavior that nobody expected.

**For example**, a method named `getTotal()` may return the correct total, so all tests pass. But if it also updates a database record or writes to a log file, that side effect may go unnoticed because nobody expected a getter to change anything.

Since developers write tests based on their expectations, they usually test the return value and ignore the hidden behavior. As a result, the surprising side effect can remain undetected for a long time.

> **In short**, an ordinary bug breaks the expected result. A least-astonishment violation breaks the reader's expectations. The first is easy to spot with tests, while the second often survives because nobody thought there was anything unusual to test in the first place.

---

## 5. How to Apply This Principle While Writing Code

1. Think like a reader.** Before writing the implementation, look only at the function's name and signature. Ask yourself what you would expect it to do if you had never seen the code before. The implementation should match that expectation.
2. Follow language conventions.** Developers build expectations from the language and frameworks they use every day. Following common conventions makes your code predictable and easier to understand.
3. Rename when behavior and name don't match.** If a function's behavior is different from what its name suggests, change the name. A clear name is better than forcing every reader to remember a special exception.
4. Keep error handling consistent.** Similar failures should be handled the same way throughout a module. If "not found" returns an `Optional`, use that pattern everywhere. If it throws an exception, be consistent with that approach.
5. Make behavior obvious from the signature.** A developer should be able to make a reasonable guess about what a function does just by reading its name, parameters, and return type.
6. Avoid hidden side effects.** Functions that look like simple reads should not secretly modify data, write logs, send requests, or update state. Unexpected behavior creates confusion and makes bugs harder to find.
7. Prefer predictability over cleverness.** Clever code may save a few lines, but predictable code is easier to read, debug, and maintain. The best code rarely surprises its readers.

---

## 6. Common Mistakes

**Mistake 1: Naming a Method After Only Part of What It Does: **A method named `save()` should mainly save data.

If it also validates input, recalculates values, and sends events, the name hides important behavior from the caller. Either give it a more descriptive name or split the work into separate methods.

---

**Mistake 2: Reusing a Well-Known Name for a Different Meaning: **Developers expect common method names to behave in familiar ways.

If a method named `equals()` behaves differently from how `equals()` normally works, it breaks expectations and can cause confusion throughout the codebase.

---

**Mistake 3: Being Clever Instead of Being Clear: **Code should be easy to understand at first glance.

A clever one-line solution may look impressive, but if other developers have to stop and decode it, the code becomes harder to maintain. Prefer clarity over cleverness.

---

**Mistake 4: Inconsistent Error Handling: **Similar failures should be handled the same way.

If one method returns `null` when data is missing and another throws an exception for the same situation, callers must remember different rules for each method. Consistency makes code easier to use and understand.

---

## 7. Quick Reference

**The Main Test: **Ask yourself: Does this code behave the way a reasonable developer would expect from its name and signature?

**Where Expectations Come From: **Expectations come from:

- The method name
- Parameter types
- Return type
- Language conventions

**Why Violations Are Dangerous: **The code may return the correct result while performing unexpected actions behind the scenes. These hidden behaviors often escape testing because nobody expected them.

**A Simple Self-Check: **Read the method signature without looking at the implementation. Can you accurately predict what it does? If not, the design may need improvement.

**When Name and Behavior Conflict: **Change the name. It is easier to rename a method than to force every future developer to remember a special exception.

**Consistency Is Part of the Contract: **Handle the same kind of failure the same way everywhere.

Don't return `null` in one method and throw an exception in another for the same situation. Consistent behavior makes code predictable and easier to maintain.
