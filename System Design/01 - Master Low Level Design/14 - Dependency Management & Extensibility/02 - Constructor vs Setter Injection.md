# Constructor vs Setter Injection

*Master Low Level Design › Dependency Management & Extensibility*

Source: https://algorithmxlr8.io/lld/constructor-vs-setter-injection

### Introduction

Imagine your `OrderService` already works with three required dependencies. Now you add a new `FraudDetectionService`, but only a few enterprise customers actually use it.

If you put it in the constructor, every place that creates `OrderService` suddenly breaks and must provide this new dependency, even though most customers don't need it.

This raises an important question:

> Is this dependency required for the object to work, or is it genuinely optional?

The answer determines whether you should use **constructor injection** or **setter injection**.

### Note
Real-Life Analogy
Think of buying a car.

An **engine** is required. A car without an engine isn't a valid car, so it must be installed before the car leaves the factory. This is like **constructor injection**.

A **roof rack** is optional. The car works perfectly without it, and you can add it later if needed. This is like **setter injection**.

Required dependencies belong in the constructor. Optional dependencies can be added later through setters.

## 1. Understanding the Two Styles

**Constructor Injection** provides dependencies when the object is created. The object cannot exist without these dependencies, making them part of the object's required contract. Since they never change, they can also be made immutable.

**Setter Injection** provides dependencies after the object has already been created. The object can exist without these dependencies for some time, making them optional, configurable, or replaceable while the application is running.

#### What each one actually costs and buys you

### 1. Constructor Injection

****

**The object is fully valid the moment it is created because all required dependencies are provided upfront. There is no time where the object can exist in a half-configured state.**

![image.png](../images/constructor-vs-setter-injection/1782675354641-246276824.png)

The dependency can be stored in a `final` or immutable field because it never changes during the object's lifetime. If a required dependency is missing, the error happens immediately during object creation rather than later at runtime.

The downside is that the constructor grows as more required dependencies are added. A constructor with too many parameters is often a sign that the class has too many responsibilities and should probably be split into smaller classes.

---

### 2. Setter Injection

****

**The object can be created before all dependencies are provided. This makes the dependency genuinely optional, allows it to be configured later, or even replaced while the object is already in use.**

![image.png](../images/constructor-vs-setter-injection/1782675354870-944756018.png)

Because the dependency is set after construction, there is a real period where the object exists but the dependency has not been provided yet. A caller can forget to call the setter, and the bug only appears later when that code path executes.

Since the dependency may be changed after the object is created, it usually cannot be stored in a `final` or immutable field. This approach gives more flexibility but provides weaker guarantees that the object is fully configured.

---

## 2. Real-life example: Fixing the OrderService from the story

The fix isn't to abandon constructor injection the repository and pricing engine genuinely are required, and should stay exactly where they were in the previous lesson.

The **fix** is recognizing that fraud detection is a different kind of dependency entirely, and giving it the injection style that matches what it actually is.

#### Two dependencies, Two different contracts

![image.png](../images/constructor-vs-setter-injection/1782675355113-713200029.png)

This diagram shows that **not all dependencies are the same**. Some are required for the object to work, while others are optional.

`OrderRepository` and `PricingEngine` are required dependencies. `OrderService` cannot function without them, so they are provided through the constructor. The object becomes fully valid as soon as it is created.

`FraudDetectionService` is an optional dependency. Most customers may never use it, so forcing everyone to provide it in the constructor would add unnecessary complexity. Instead, it is provided through a setter only when needed.

The main idea is simple:

- **Required dependencies → Constructor Injection**
- **Optional dependencies → Setter Injection**

The solid line in the diagram represents a required dependency that must exist at creation time, while the dashed line represents an optional dependency that can be added later.

### Fix in code

**javascript**

```javascript
// BROKEN — forcing an optional dependency into the constructor breaks every existing caller

class OrderService {
    OrderService(OrderRepository repo, PricingEngine pricing, FraudDetectionService fraud) {
        // every caller that doesn't have fraud detection now has to pass null
    }
}

// FIXED — required dependencies via constructor, optional via setter

class OrderService {
    private final OrderRepository repository;     // required — final, immutable, enforced at construction
    private final PricingEngine pricing;          // required — same guarantee
    private FraudDetectionService fraudDetection;   // optional — not final, may stay null

    OrderService(OrderRepository repository, PricingEngine pricing) {
        this.repository = repository;        // old callers compile and run unchanged
        this.pricing = pricing;
    }

    void setFraudDetectionService(FraudDetectionService fraudDetection) {
        this.fraudDetection = fraudDetection;   // called only by the customers who actually need it
    }

    void placeOrder(Order order) {
        if (fraudDetection != null) {     // must check, because it's genuinely optional
            fraudDetection.screen(order);
        }

        // ... pricing and repository logic, unaffected by this change ...
    }
}
```

**python**

```python
# BROKEN - forcing an optional dependency into the constructor breaks every existing caller
#
# class OrderService:
#     def __init__(self, repo, pricing, fraud):
#         # every caller that doesn't have fraud detection now has to pass None
#         pass

# FIXED - required dependencies via constructor, optional via setter


class Order:
    def __init__(self, order_id, base_amount):
        self.order_id = order_id
        self.base_amount = base_amount


class OrderRepository:
    def save(self, order):
        print(f"Order saved: {order.order_id}")


class PricingEngine:
    def calculate_price(self, order):
        return order.base_amount * 1.0


class FraudDetectionService:
    def screen(self, order):
        print(f"Fraud check passed for order: {order.order_id}")


class OrderService:
    def __init__(self, repository, pricing):
        self._repository = repository            # required - set once, never reassigned
        self._pricing = pricing                   # required - same guarantee
        self._fraud_detection = None              # optional - may stay None

    def set_fraud_detection_service(self, fraud_detection):
        self._fraud_detection = fraud_detection   # called only by the customers who actually need it

    def place_order(self, order):
        final_price = self._pricing.calculate_price(order)
        print(f"Calculated price: {final_price}")

        if self._fraud_detection is not None:     # must check, because it's genuinely optional
            self._fraud_detection.screen(order)
        else:
            print("No fraud detection configured for this order")

        self._repository.save(order)


if __name__ == "__main__":
    order1 = Order("ORD-1", 100.0)
    basic_service = OrderService(OrderRepository(), PricingEngine())
    basic_service.place_order(order1)

    print("---")

    order2 = Order("ORD-2", 250.0)
    enterprise_service = OrderService(OrderRepository(), PricingEngine())
    enterprise_service.set_fraud_detection_service(FraudDetectionService())
    enterprise_service.place_order(order2)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order1 = new Order("ORD-1", 100.0);
        OrderService basicService = new OrderService(new OrderRepository(), new PricingEngine());
        basicService.placeOrder(order1);

        System.out.println("---");

        Order order2 = new Order("ORD-2", 250.0);
        OrderService enterpriseService = new OrderService(new OrderRepository(), new PricingEngine());
        enterpriseService.setFraudDetectionService(new FraudDetectionService());
        enterpriseService.placeOrder(order2);
    }
}

// BROKEN - forcing an optional dependency into the constructor breaks every existing caller
//
// class OrderService {
//     OrderService(OrderRepository repo, PricingEngine pricing, FraudDetectionService fraud) {
//         // every caller that doesn't have fraud detection now has to pass null
//     }
// }

// FIXED - required dependencies via constructor, optional via setter

class Order {
    private final String id;
    private final double baseAmount;

    Order(String id, double baseAmount) {
        this.id = id;
        this.baseAmount = baseAmount;
    }

    String getId() {
        return id;
    }

    double getBaseAmount() {
        return baseAmount;
    }
}

class OrderRepository {
    void save(Order order) {
        System.out.println("Order saved: " + order.getId());
    }
}

class PricingEngine {
    double calculatePrice(Order order) {
        return order.getBaseAmount() * 1.0;
    }
}

class FraudDetectionService {
    void screen(Order order) {
        System.out.println("Fraud check passed for order: " + order.getId());
    }
}

class OrderService {
    private final OrderRepository repository;      // required - final, immutable, enforced at construction
    private final PricingEngine pricing;            // required - same guarantee
    private FraudDetectionService fraudDetection;    // optional - not final, may stay null

    OrderService(OrderRepository repository, PricingEngine pricing) {
        this.repository = repository;     // old callers compile and run unchanged
        this.pricing = pricing;
    }

    void setFraudDetectionService(FraudDetectionService fraudDetection) {
        this.fraudDetection = fraudDetection;   // called only by the customers who actually need it
    }

    void placeOrder(Order order) {
        double finalPrice = pricing.calculatePrice(order);
        System.out.println("Calculated price: " + finalPrice);

        if (fraudDetection != null) {    // must check, because it's genuinely optional
            fraudDetection.screen(order);
        } else {
            System.out.println("No fraud detection configured for this order");
        }

        repository.save(order);
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <utility>

// BROKEN - forcing an optional dependency into the constructor breaks every existing caller
//
// class OrderService {
// public:
//     OrderService(OrderRepository& repo, PricingEngine& pricing, FraudDetectionService& fraud) {
//         // every caller that doesn't have fraud detection now has to pass a null/placeholder
//     }
// };

// FIXED - required dependencies via constructor, optional via setter

class Order {
public:
    Order(std::string id, double baseAmount) : id_(std::move(id)), baseAmount_(baseAmount) {}

    const std::string& getId() const { return id_; }
    double getBaseAmount() const { return baseAmount_; }

private:
    std::string id_;
    double baseAmount_;
};

class OrderRepository {
public:
    void save(const Order& order) {
        std::cout << "Order saved: " << order.getId() << std::endl;
    }
};

class PricingEngine {
public:
    double calculatePrice(const Order& order) {
        return order.getBaseAmount() * 1.0;
    }
};

class FraudDetectionService {
public:
    void screen(const Order& order) {
        std::cout << "Fraud check passed for order: " << order.getId() << std::endl;
    }
};

class OrderService {
public:
    OrderService(OrderRepository& repository, PricingEngine& pricing)
        : repository_(repository), pricing_(pricing), fraudDetection_(nullptr) {}   // old callers compile and run unchanged

    void setFraudDetectionService(FraudDetectionService& fraudDetection) {
        fraudDetection_ = &fraudDetection;   // called only by the customers who actually need it
    }

    void placeOrder(const Order& order) {
        double finalPrice = pricing_.calculatePrice(order);
        std::cout << "Calculated price: " << std::fixed << std::setprecision(1) << finalPrice << std::endl;

        if (fraudDetection_ != nullptr) {    // must check, because it's genuinely optional
            fraudDetection_->screen(order);
        } else {
            std::cout << "No fraud detection configured for this order" << std::endl;
        }

        repository_.save(order);
    }

private:
    OrderRepository& repository_;             // required - reference, immutable, enforced at construction
    PricingEngine& pricing_;                  // required - same guarantee
    FraudDetectionService* fraudDetection_;    // optional - pointer, may stay nullptr
};

int main() {
    OrderRepository repository;
    PricingEngine pricing;
    FraudDetectionService fraud;

    Order order1("ORD-1", 100.0);
    OrderService basicService(repository, pricing);
    basicService.placeOrder(order1);

    std::cout << "---" << std::endl;

    Order order2("ORD-2", 250.0);
    OrderService enterpriseService(repository, pricing);
    enterpriseService.setFraudDetectionService(fraud);
    enterpriseService.placeOrder(order2);

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Order order1 = new Order("ORD-1", 100.0);
        OrderService basicService = new OrderService(new OrderRepository(), new PricingEngine());
        basicService.PlaceOrder(order1);

        Console.WriteLine("---");

        Order order2 = new Order("ORD-2", 250.0);
        OrderService enterpriseService = new OrderService(new OrderRepository(), new PricingEngine());
        enterpriseService.SetFraudDetectionService(new FraudDetectionService());
        enterpriseService.PlaceOrder(order2);
    }
}

class Order
{
    private readonly string id;
    private readonly double baseAmount;

    public Order(string id, double baseAmount)
    {
        this.id = id;
        this.baseAmount = baseAmount;
    }

    public string GetId()
    {
        return id;
    }

    public double GetBaseAmount()
    {
        return baseAmount;
    }
}

class OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved: " + order.GetId());
    }
}

class PricingEngine
{
    public double CalculatePrice(Order order)
    {
        return order.GetBaseAmount() * 1.0;
    }
}

class FraudDetectionService
{
    public void Screen(Order order)
    {
        Console.WriteLine("Fraud check passed for order: " + order.GetId());
    }
}

class OrderService
{
    private readonly OrderRepository repository;
    private readonly PricingEngine pricing;
    private FraudDetectionService fraudDetection;

    public OrderService(OrderRepository repository, PricingEngine pricing)
    {
        this.repository = repository;
        this.pricing = pricing;
    }

    public void SetFraudDetectionService(FraudDetectionService fraudDetection)
    {
        this.fraudDetection = fraudDetection;
    }

    public void PlaceOrder(Order order)
    {
        double finalPrice = pricing.CalculatePrice(order);
        Console.WriteLine("Calculated price: " + finalPrice.ToString("0.0", CultureInfo.InvariantCulture));

        if (fraudDetection != null)
        {
            fraudDetection.Screen(order);
        }
        else
        {
            Console.WriteLine("No fraud detection configured for this order");
        }

        repository.Save(order);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Order struct {
	id         string
	baseAmount float64
}

func NewOrder(id string, baseAmount float64) *Order {
	return &Order{id: id, baseAmount: baseAmount}
}

func (o *Order) GetId() string {
	return o.id
}

func (o *Order) GetBaseAmount() float64 {
	return o.baseAmount
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("Order saved: " + order.GetId())
}

type PricingEngine struct{}

func (p *PricingEngine) CalculatePrice(order *Order) float64 {
	return order.GetBaseAmount() * 1.0
}

type FraudDetectionService struct{}

func (f *FraudDetectionService) Screen(order *Order) {
	fmt.Println("Fraud check passed for order: " + order.GetId())
}

type OrderService struct {
	repository     *OrderRepository
	pricing        *PricingEngine
	fraudDetection *FraudDetectionService
}

func NewOrderService(repository *OrderRepository, pricing *PricingEngine) *OrderService {
	return &OrderService{repository: repository, pricing: pricing}
}

func (s *OrderService) SetFraudDetectionService(fraudDetection *FraudDetectionService) {
	s.fraudDetection = fraudDetection
}

func (s *OrderService) PlaceOrder(order *Order) {
	finalPrice := s.pricing.CalculatePrice(order)
	fmt.Println("Calculated price: " + strconv.FormatFloat(finalPrice, 'f', 1, 64))

	if s.fraudDetection != nil {
		s.fraudDetection.Screen(order)
	} else {
		fmt.Println("No fraud detection configured for this order")
	}

	s.repository.Save(order)
}

func main() {
	order1 := NewOrder("ORD-1", 100.0)
	basicService := NewOrderService(&OrderRepository{}, &PricingEngine{})
	basicService.PlaceOrder(order1)

	fmt.Println("---")

	order2 := NewOrder("ORD-2", 250.0)
	enterpriseService := NewOrderService(&OrderRepository{}, &PricingEngine{})
	enterpriseService.SetFraudDetectionService(&FraudDetectionService{})
	enterpriseService.PlaceOrder(order2)
}

```

Every existing call site that constructs an`OrderService`compiles and runs completely unchanged the fix didn't break a single one of the forty places the teammate was worried about, because the constructor's required parameter list never grew.

Only the small number of enterprise-customer code paths that actually need fraud detection have to call the new setter at all, and the rest of the codebase never even has to know it exists.

---

## 3. A Practical Decision Test

**1. Can the object work correctly without this dependency?**

If the answer is **no**, the dependency is required and belongs in the constructor.

For example, an `OrderService` without an `OrderRepository` or `PricingEngine` cannot do its job at all. The object should not even be created without them.

---

**2. Would forcing it into the constructor hurt callers that don't need it?**

If most callers would have to pass `null`, a dummy object, or some placeholder just to satisfy the constructor, the dependency is probably optional.

> For example, only a few enterprise customers may use `FraudDetectionService`. Forcing every caller to provide it creates unnecessary complexity.

---

**3. Does the dependency need to change after the object is created?**

Required dependencies rarely change during the object's lifetime. They are usually fixed once the object is constructed.

If a dependency might be added later, replaced, or reconfigured while the object is already running, it is a good candidate for setter injection.

---

## 4. Common Mistakes

**Mistake 1: Putting an optional dependency in the constructor**

This forces every caller to provide something they may never use. Over time, constructors become bloated and difficult to maintain.

---

**Mistake 2: Using setter injection for a required dependency**

The object can be created in a broken state and may fail later because someone forgot to call the setter. Constructor injection prevents this problem entirely.

---

**Mistake 3: Forgetting to handle a missing optional dependency**

If a dependency is optional, the code that uses it must first check whether it was actually provided. Otherwise, runtime errors can occur.

---

**Mistake 4: Mixing styles inconsistently**

If some required dependencies use constructors and other required dependencies use setters, it becomes difficult to understand which dependencies are guaranteed to exist and which are optional.

---

## 5. Quick Reference

**Constructor Injection: **Use it when the dependency is required and the object cannot work without it.

**Setter Injection: **Use it when the dependency is optional and can be added or changed later.

**Car Analogy: **An engine is required and installed at the factory. A roof rack is optional and can be added later.

**Decision Rule: **Ask three questions:

1. Can the object work without this dependency?
2. Would forcing it into the constructor hurt callers that don't need it?
3. Does the dependency need to change later?

Choosing the wrong approach causes problems either way: optional dependencies make constructors painful, while required dependencies behind setters allow broken objects to exist.
