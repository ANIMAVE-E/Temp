# Dependency Injection (DI)

*Master Low Level Design › Dependency Management & Extensibility*

Source: https://algorithmxlr8.io/lld/dependency-injection

Imagine your teammate is writing a unit test for `OrderService`. They create an `InMemoryOrderRepository` and pass it to the service so the test can run without a real database. But the test still tries to connect to PostgreSQL.

**The reason is simple:** `OrderService` ignores the repository that was provided and creates its own `PostgresOrderRepository`internally.

You fixed one problem by introducing an interface, but the class is still deciding which implementation to use. The code is still tightly coupled and difficult to test.

Dependency Injection solves this problem by moving the responsibility of creating dependencies outside the class. The class simply receives a ready-to-use dependency and focuses only on its business logic.

> **Note**
> 
> Real-Life Analogy
> Think of a laptop charger. The laptop doesn't generate its own electricity. It simply has a power plug and expects electricity to be provided.
> 
> The electricity might come from a wall socket, a generator, or a battery backup. The laptop doesn't know and doesn't care where it came from.
> 
> Dependency Injection works the same way. A class should not create its own dependencies. It should simply declare what it needs and let someone else provide it. This makes the class easier to test, easier to change, and much more flexible.

---

## 1. What is dependency injection

**Dependency injection** is a technique where an object receives the other objects it depends on from an external source typically passed into its constructor, a setter method, or a method parameter rather than creating those dependencies itself internally.

The class declares what it needs, usually as an interface or abstract type, and something outside the class calling code, a test, or a dedicated dependency injection framework is responsible for constructing the concrete dependency and handing it over.

This is what makes the dependency inversion principle from the coupling and cohesion lesson actually achievable in practice: depending on an abstraction only fully decouples a class if that class also never constructs the concrete implementation of that abstraction itself.

---

## 2. The three ways a dependency can be injected

### Dependency Injection can happen in three different ways, depending on when and how the dependency is provided to the object.

### 1. Constructor Injection

Dependencies are passed through the constructor when the object is created.

The object cannot exist without these dependencies, so they are guaranteed to be available throughout its lifetime. This is the most common and recommended approach for required dependencies.

> **When to use:** When a dependency is mandatory and the object cannot work without it.

---

### 2. Setter Injection

Dependencies are provided after the object has already been created through setter methods.

This means the object can exist without the dependency for some time, making the dependency optional or configurable later.

> **When to use:** When a dependency is optional or may change after object creation.

---

### 3. Interface Injection

The class implements a specific interface, and the dependency injection framework calls a method defined by that interface to provide the dependency.

The class becomes aware of the injection mechanism because it must implement the injection interface.

> **When to use:** Rarely used today. Mostly found in older frameworks before constructor injection became the standard approach.

### 

#### Real-life example: fixing the OrderService from the story

Let's go back and fix the exact bug the teammate found `OrderService` constructing its own repository internally, ignoring whatever was meant to be substituted in for testing.

---

### Who is responsible for construction

**Before: Broken (Tightly Coupled)**

![image.png](../images/dependency-injection/1782674138976-211729014.png)

`OrderService`creates`PostgresOrderRepository`itself, so the dependency is fixed and cannot be replaced. Every test ends up using the real database.

**After: Fixed (Dependency Injection)**

![image.png](../images/dependency-injection/1782674139202-935487384.png)

The repository is created outside and passed into`OrderService`. The service simply uses whatever implementation it receives and no longer decides which repository to create.

### The dependency arrow points the same way it should

### `OrderService` depends only on the repository interface and never knows which database implementation is being used.

The repository is created outside and passed into `OrderService`, making the code flexible, replaceable, and easy to test.

### Fix in code

**java**

```java
public class Main {
    public static void main(String[] args) {
        BrokenOrderService broken = new BrokenOrderService();
        broken.placeOrder(100);

        AppConfig config = new AppConfig();
        OrderService service = config.buildOrderService();
        service.placeOrder(101);

        testOrderLookup();
    }

    // Test — the teammate's original problem, now actually solved
    static void testOrderLookup() {
        OrderRepository fakeRepository = new InMemoryOrderRepository();
        OrderService service = new OrderService(fakeRepository);   // no real database touched, ever
        service.placeOrder(202);
        System.out.println("Test passed: " + fakeRepository.count() + " order saved in memory");
    }
}

interface OrderRepository {
    void save(int orderId);
    int count();
}

class PostgresOrderRepository implements OrderRepository {
    private int saved = 0;

    public void save(int orderId) {
        saved++;
        System.out.println("Saved order " + orderId + " to Postgres");
    }

    public int count() {
        return saved;
    }
}

class InMemoryOrderRepository implements OrderRepository {
    private int saved = 0;

    public void save(int orderId) {
        saved++;
        System.out.println("Saved order " + orderId + " to memory (no real database touched)");
    }

    public int count() {
        return saved;
    }
}

// BEFORE — the exact bug the teammate found, constructs its own dependency
class BrokenOrderService {
    private final OrderRepository repository;

    BrokenOrderService() {
        this.repository = new PostgresOrderRepository();   // decided internally, can never be overridden
    }

    void placeOrder(int orderId) {
        repository.save(orderId);
    }
}

// AFTER — constructor injection, the standard and most common form
class OrderService {
    private final OrderRepository repository;

    OrderService(OrderRepository repository) {   // received from outside, never constructed here
        this.repository = repository;
    }

    void placeOrder(int orderId) {
        repository.save(orderId);
    }
}

// Production composition root — the ONE place that decides which concrete class to use
class AppConfig {
    OrderService buildOrderService() {
        OrderRepository repository = new PostgresOrderRepository();
        return new OrderService(repository);   // injected here, once, in one obvious place
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order_id):
        pass

    @abstractmethod
    def count(self):
        pass


class PostgresOrderRepository(OrderRepository):
    def __init__(self):
        self.saved = 0

    def save(self, order_id):
        self.saved += 1
        print(f"Saved order {order_id} to Postgres")

    def count(self):
        return self.saved


class InMemoryOrderRepository(OrderRepository):
    def __init__(self):
        self.saved = 0

    def save(self, order_id):
        self.saved += 1
        print(f"Saved order {order_id} to memory (no real database touched)")

    def count(self):
        return self.saved


# BEFORE — the exact bug the teammate found, constructs its own dependency
class BrokenOrderService:
    def __init__(self):
        self.repository = PostgresOrderRepository()   # decided internally, can never be overridden

    def place_order(self, order_id):
        self.repository.save(order_id)


# AFTER — constructor injection, the standard and most common form
class OrderService:
    def __init__(self, repository: OrderRepository):   # received from outside, never constructed here
        self.repository = repository

    def place_order(self, order_id):
        self.repository.save(order_id)


# Production composition root — the ONE place that decides which concrete class to use
class AppConfig:
    def build_order_service(self):
        repository = PostgresOrderRepository()
        return OrderService(repository)   # injected here, once, in one obvious place


# Test — the teammate's original problem, now actually solved
def test_order_lookup():
    fake_repository = InMemoryOrderRepository()
    service = OrderService(fake_repository)   # no real database touched, ever
    service.place_order(202)
    print(f"Test passed: {fake_repository.count()} order saved in memory")


def main():
    broken = BrokenOrderService()
    broken.place_order(100)

    config = AppConfig()
    service = config.build_order_service()
    service.place_order(101)

    test_order_lookup()


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class OrderRepository {
public:
    virtual void save(int orderId) = 0;
    virtual int count() = 0;
    virtual ~OrderRepository() {}
};

class PostgresOrderRepository : public OrderRepository {
private:
    int saved = 0;
public:
    void save(int orderId) override {
        saved++;
        cout << "Saved order " << orderId << " to Postgres" << endl;
    }
    int count() override { return saved; }
};

class InMemoryOrderRepository : public OrderRepository {
private:
    int saved = 0;
public:
    void save(int orderId) override {
        saved++;
        cout << "Saved order " << orderId << " to memory (no real database touched)" << endl;
    }
    int count() override { return saved; }
};

// BEFORE — the exact bug the teammate found, constructs its own dependency
class BrokenOrderService {
private:
    OrderRepository* repository;
public:
    BrokenOrderService() {
        repository = new PostgresOrderRepository();   // decided internally, can never be overridden
    }
    ~BrokenOrderService() { delete repository; }
    void placeOrder(int orderId) { repository->save(orderId); }
};

// AFTER — constructor injection, the standard and most common form
class OrderService {
private:
    OrderRepository* repository;
public:
    OrderService(OrderRepository* repository) {   // received from outside, never constructed here
        this->repository = repository;
    }
    void placeOrder(int orderId) { repository->save(orderId); }
};

// Production composition root — the ONE place that decides which concrete class to use
class AppConfig {
private:
    PostgresOrderRepository postgres;
public:
    OrderService buildOrderService() {
        OrderRepository* repository = &postgres;
        return OrderService(repository);   // injected here, once, in one obvious place
    }
};

// Test — the teammate's original problem, now actually solved
void testOrderLookup() {
    InMemoryOrderRepository fakeRepository;
    OrderService service(&fakeRepository);   // no real database touched, ever
    service.placeOrder(202);
    cout << "Test passed: " << fakeRepository.count() << " order saved in memory" << endl;
}

int main() {
    BrokenOrderService broken;
    broken.placeOrder(100);

    AppConfig config;
    OrderService service = config.buildOrderService();
    service.placeOrder(101);

    testOrderLookup();
    return 0;
}

```

**go**

```go
package main

import "fmt"

type OrderRepository interface {
	Save(orderID int)
	Count() int
}

type PostgresOrderRepository struct {
	saved int
}

func (r *PostgresOrderRepository) Save(orderID int) {
	r.saved++
	fmt.Printf("Saved order %d to Postgres\n", orderID)
}

func (r *PostgresOrderRepository) Count() int {
	return r.saved
}

type InMemoryOrderRepository struct {
	saved int
}

func (r *InMemoryOrderRepository) Save(orderID int) {
	r.saved++
	fmt.Printf("Saved order %d to memory (no real database touched)\n", orderID)
}

func (r *InMemoryOrderRepository) Count() int {
	return r.saved
}

// BEFORE — the exact bug the teammate found, constructs its own dependency
type BrokenOrderService struct {
	repository OrderRepository
}

func NewBrokenOrderService() *BrokenOrderService {
	return &BrokenOrderService{repository: &PostgresOrderRepository{}} // decided internally, can never be overridden
}

func (s *BrokenOrderService) PlaceOrder(orderID int) {
	s.repository.Save(orderID)
}

// AFTER — constructor injection, the standard and most common form
type OrderService struct {
	repository OrderRepository
}

func NewOrderService(repository OrderRepository) *OrderService { // received from outside, never constructed here
	return &OrderService{repository: repository}
}

func (s *OrderService) PlaceOrder(orderID int) {
	s.repository.Save(orderID)
}

// Production composition root — the ONE place that decides which concrete class to use
type AppConfig struct{}

func (c *AppConfig) BuildOrderService() *OrderService {
	var repository OrderRepository = &PostgresOrderRepository{}
	return NewOrderService(repository) // injected here, once, in one obvious place
}

// Test — the teammate's original problem, now actually solved
func testOrderLookup() {
	fakeRepository := &InMemoryOrderRepository{}
	service := NewOrderService(fakeRepository) // no real database touched, ever
	service.PlaceOrder(202)
	fmt.Printf("Test passed: %d order saved in memory\n", fakeRepository.Count())
}

func main() {
	broken := NewBrokenOrderService()
	broken.PlaceOrder(100)

	config := &AppConfig{}
	service := config.BuildOrderService()
	service.PlaceOrder(101)

	testOrderLookup()
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        BrokenOrderService broken = new BrokenOrderService();
        broken.PlaceOrder(100);

        AppConfig config = new AppConfig();
        OrderService service = config.BuildOrderService();
        service.PlaceOrder(101);

        TestOrderLookup();
    }

    // Test — the teammate's original problem, now actually solved
    static void TestOrderLookup()
    {
        IOrderRepository fakeRepository = new InMemoryOrderRepository();
        OrderService service = new OrderService(fakeRepository);   // no real database touched, ever
        service.PlaceOrder(202);
        Console.WriteLine("Test passed: " + fakeRepository.Count() + " order saved in memory");
    }
}

interface IOrderRepository
{
    void Save(int orderId);
    int Count();
}

class PostgresOrderRepository : IOrderRepository
{
    private int saved = 0;

    public void Save(int orderId)
    {
        saved++;
        Console.WriteLine("Saved order " + orderId + " to Postgres");
    }

    public int Count()
    {
        return saved;
    }
}

class InMemoryOrderRepository : IOrderRepository
{
    private int saved = 0;

    public void Save(int orderId)
    {
        saved++;
        Console.WriteLine("Saved order " + orderId + " to memory (no real database touched)");
    }

    public int Count()
    {
        return saved;
    }
}

// BEFORE — the exact bug the teammate found, constructs its own dependency
class BrokenOrderService
{
    private readonly IOrderRepository repository;

    public BrokenOrderService()
    {
        this.repository = new PostgresOrderRepository();   // decided internally, can never be overridden
    }

    public void PlaceOrder(int orderId)
    {
        repository.Save(orderId);
    }
}

// AFTER — constructor injection, the standard and most common form
class OrderService
{
    private readonly IOrderRepository repository;

    public OrderService(IOrderRepository repository)   // received from outside, never constructed here
    {
        this.repository = repository;
    }

    public void PlaceOrder(int orderId)
    {
        repository.Save(orderId);
    }
}

// Production composition root — the ONE place that decides which concrete class to use
class AppConfig
{
    public OrderService BuildOrderService()
    {
        IOrderRepository repository = new PostgresOrderRepository();
        return new OrderService(repository);   // injected here, once, in one obvious place
    }
}

```

The fix is small in terms of lines changed, but the consequence is large:`OrderService `went from a class that always decides its own dependency to a class that has an opinion about *what kind *of thing it needs  an`OrderRepository` with zero opinion about *which specific implementation *shows up.

The decision moved to exactly one place, called the composition root, which is the only part of the system that's allowed to know about concrete classes like`PostgresOrderRepository`at all.

---

## 3. How this connects to ideas already covered

- It completes Dependency Inversion: **Depending on an interface alone is not enough. If a class still creates the concrete implementation itself, it remains tightly coupled. Dependency Injection completes Dependency Inversion by moving the creation of dependencies outside the class.
- It makes the Repository Pattern truly swappable: **The `OrderRepository` interface becomes useful only when something else decides which implementation to provide. Otherwise, switching from PostgreSQL to an in-memory repository still requires changing the service code.
- It is Composition at construction time: **Composition means one object holds another object instead of inheriting from it. Dependency Injection answers the next question: who creates that object and passes it in? The answer is an external component.

---

## 4. Common Mistakes

**Mistake 1: Depending on an interface but creating the concrete class internally**

A class may accept an `OrderRepository` but still call `new PostgresOrderRepository()` inside. This defeats the purpose of Dependency Injection because the dependency is still hardcoded.

---

**Mistake 2: Injecting too many dependencies**

If a constructor needs eight or nine dependencies, the class is probably doing too many things. The solution is usually to split the class into smaller responsibilities.

---

**Mistake 3: Composition logic scattered everywhere**

If multiple places in the code decide which repository implementation to create, changing that implementation later becomes difficult. Object creation should happen in one central place.

---

**Mistake 4: Using a DI framework too early**

For small applications, manual dependency injection is often simpler and easier to understand. Dependency Injection frameworks become valuable only when wiring a large number of objects manually becomes difficult.

---

## 5. Quick Reference

- Principle:** A class receives its dependencies from outside and never creates them itself.
- Power Cord Analogy:** A device with a power cord doesn't care where electricity comes from; it simply uses it.
- Constructor Injection:** The recommended approach where dependencies are passed through the constructor.
- Composition Root:** The single place responsible for creating and wiring all objects together.
- Dependency Inversion + DI:** A class becomes fully decoupled only when it depends on an abstraction and stops creating the implementation itself.
- Frameworks:** Start with manual injection and introduce a DI framework only when the application's size and complexity justify it.
