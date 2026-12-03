# Fail Fast Principle

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/fail-fast-principle

Most software failures do not happen because a system encounters an error. They happen because the system encounters an error and continues running anyway.

Imagine a payments service processing an order with missing data. One component notices the problem but silently uses a default value. Another component assumes the data is valid and performs calculations based on it. A third component completes the transaction without realizing anything is wrong. By the time the issue is discovered, the incorrect result has already propagated through multiple systems.

In many cases, the safest action is not to continue. The safest action is to stop immediately when something unexpected occurs.

This idea is the foundation of the **Fail Fast Principle**.

Instead of hiding errors, guessing missing values, or allowing invalid state to spread through the system, a fail-fast design detects problems early and stops execution as soon as they are found. This makes bugs easier to identify, easier to fix, and far less likely to cause damage elsewhere in the system.

> **Note**
> 
> A Real-Life Analogy Before Any Code
> Think about a smoke detector.
> 
> The moment it detects smoke, it raises an alarm. It doesn't wait, guess, or try to hide the problem. It immediately tells everyone that something is wrong.
> 
> Fail-fast systems work the same way.
> 
> When software detects invalid data or an unexpected situation, it should stop and report the problem immediately instead of continuing with bad data.
> 
> The longer an error is ignored, the more damage it can cause.

---

## 1. What Is the Fail Fast Principle?

The Fail Fast Principle** states that a system should detect and report errors as soon as they occur rather than continuing with invalid or unexpected data.

Instead of guessing a default value, ignoring the problem, or hoping it gets fixed later, the system immediately stops and reports the error.

This is typically done by validating inputs, checking assumptions, and enforcing rules at the earliest possible point.

---

## 2. Why This Matters

The opposite of failing fast is not success. The opposite is **failing later**, often far away from the actual cause of the problem.

When a system ignores an error and continues, the original issue gets passed from one component to another. By the time the failure becomes visible, the real cause is often hidden behind several layers of processing.

In the opening example, the real problem was a missing shipping address. However, the visible symptom was a $0 order total discovered hours later after the order had already been processed and shipped.

A fail-fast system would have stopped immediately when the address was missing. The cause and the failure would have been the same event.

A system that does not fail fast allows errors to spread, making them harder to trace, harder to debug, and often more expensive to fix.

#### Fail Fast: Stop at the Source

The system detects the missing address immediately and throws an error. The order is stopped before any incorrect calculations or actions can happen.

---

#### Failure at a Distance: What Happened

The system ignores the missing address and continues processing. The error spreads through multiple systems and is discovered much later as a completely different problem ($0 order total).

---

## 3. Real-Life Example: Fixing the Order Pipeline

Let's revisit the order-processing system from the opening story.

The original failure happened because the system allowed an invalid order to continue through the pipeline. The missing shipping address was never rejected, so each downstream system made decisions based on incorrect data.

The fail-fast fix is simple:

> Validate the order before any business logic runs.

#### Where the Check Happens

As soon as an order enters the system, the required fields are validated.

If the shipping address is missing, the request is rejected immediately and processing stops.

If the validation passes, the order continues to pricing, discounts, checkout, and shipping.

This prevents bad data from reaching the rest of the system.

### Where the Responsibility Lives

The validation responsibility belongs to a dedicated `OrderValidator`.

`OrderService` calls the validator first. Only after validation succeeds does it invoke the pricing engine and discount calculator.

This guarantees that downstream components never need to handle invalid orders because invalid orders can never reach them.

### Why This Is Fail Fast

The pricing engine understands pricing. The discount calculator understands discounts. Neither of them should be responsible for deciding whether an order is valid. The validator is the first component capable of detecting the problem, so it is also the correct place to stop the system.

---

## 4. The same fix in code:  Fixing the Order Pipeline

BEFORE:** pricing engine silently tolerates missing data, exactly like the incident

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PricingEngine pricing = new PricingEngine();

        List<Double> items = new ArrayList<>();
        items.add(100.0);

        Order withAddress = new Order("ORD-1", "12 MG Road, Pune", items);
        Order withoutAddress = new Order("ORD-2", null, items);

        System.out.println("Order " + withAddress.getId() + " shipping: " + pricing.calculateShipping(withAddress));
        System.out.println("Order " + withoutAddress.getId() + " shipping: " + pricing.calculateShipping(withoutAddress));
    }
}

class Order {
    private final String id;
    private final String address;
    private final List<Double> items;

    Order(String id, String address, List<Double> items) {
        this.id = id;
        this.address = address;
        this.items = items;
    }

    String getId() { return id; }
    String getAddress() { return address; }
    List<Double> getItems() { return items; }
}

class PricingEngine {

    double calculateShipping(Order order) {

        if (order.getAddress() == null) return 0.0;   // silent default — the actual bug

        return shippingRateFor(order.getAddress());

    }

    double shippingRateFor(String address) {
        return 50.0;
    }

}
```

**python**

```python
class Order:
    def __init__(self, id, address, items):
        self.id = id
        self.address = address
        self.items = items

    def get_id(self):
        return self.id

    def get_address(self):
        return self.address

    def get_items(self):
        return self.items


class PricingEngine:

    def calculate_shipping(self, order):

        if order.get_address() is None:
            return 0.0   # silent default, the actual bug

        return self.shipping_rate_for(order.get_address())

    def shipping_rate_for(self, address):
        return 50.0


def main():
    pricing = PricingEngine()
    items = [100.0]

    with_address = Order("ORD-1", "12 MG Road, Pune", items)
    without_address = Order("ORD-2", None, items)

    print(f"Order {with_address.get_id()} shipping: {pricing.calculate_shipping(with_address)}")
    print(f"Order {without_address.get_id()} shipping: {pricing.calculate_shipping(without_address)}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Order {
public:
    Order(const std::string& id, const std::string& address, bool hasAddress, const std::vector<double>& items)
        : id_(id), address_(address), hasAddress_(hasAddress), items_(items) {}

    const std::string& id() const { return id_; }
    bool hasAddress() const { return hasAddress_; }
    const std::string& address() const { return address_; }
    const std::vector<double>& items() const { return items_; }

private:
    std::string id_;
    std::string address_;
    bool hasAddress_;
    std::vector<double> items_;
};

class PricingEngine {
public:
    double calculateShipping(const Order& order) {

        if (!order.hasAddress()) return 0.0;   // silent default, the actual bug

        return shippingRateFor(order.address());
    }

    double shippingRateFor(const std::string& address) {
        return 50.0;
    }
};

int main() {
    PricingEngine pricing;
    std::vector<double> items = {100.0};

    Order withAddress("ORD-1", "12 MG Road, Pune", true, items);
    Order withoutAddress("ORD-2", "", false, items);

    std::cout << std::fixed;
    std::cout.precision(1);
    std::cout << "Order " << withAddress.id() << " shipping: " << pricing.calculateShipping(withAddress) << "\n";
    std::cout << "Order " << withoutAddress.id() << " shipping: " << pricing.calculateShipping(withoutAddress) << "\n";
    return 0;
}
```

**javascript**

```javascript
class PricingEngine {

    double calculateShipping(Order order) {

        if (order.getAddress() == null) return 0.0;   // silent default — the actual bug

        return shippingRateFor(order.getAddress());

    }

}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        PricingEngine pricing = new PricingEngine();

        List<double> items = new List<double>();
        items.Add(100.0);

        Order withAddress = new Order("ORD-1", "12 MG Road, Pune", items);
        Order withoutAddress = new Order("ORD-2", null, items);

        Console.WriteLine("Order " + withAddress.Id + " shipping: " + pricing.CalculateShipping(withAddress).ToString("0.0", CultureInfo.InvariantCulture));
        Console.WriteLine("Order " + withoutAddress.Id + " shipping: " + pricing.CalculateShipping(withoutAddress).ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Order
{
    public string Id { get; private set; }
    public string Address { get; private set; }
    public List<double> Items { get; private set; }

    public Order(string id, string address, List<double> items)
    {
        Id = id;
        Address = address;
        Items = items;
    }
}

class PricingEngine
{
    public double CalculateShipping(Order order)
    {
        if (order.Address == null) return 0.0;   // silent default, the actual bug

        return ShippingRateFor(order.Address);
    }

    public double ShippingRateFor(string address)
    {
        return 50.0;
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id         string
	address    string
	hasAddress bool
	items      []float64
}

func NewOrder(id string, address string, hasAddress bool, items []float64) *Order {
	return &Order{id: id, address: address, hasAddress: hasAddress, items: items}
}

func (o *Order) GetID() string       { return o.id }
func (o *Order) HasAddress() bool    { return o.hasAddress }
func (o *Order) GetAddress() string  { return o.address }
func (o *Order) GetItems() []float64 { return o.items }

type PricingEngine struct{}

func (p *PricingEngine) CalculateShipping(order *Order) float64 {

	if !order.HasAddress() {
		return 0.0 // silent default, the actual bug
	}

	return p.ShippingRateFor(order.GetAddress())
}

func (p *PricingEngine) ShippingRateFor(address string) float64 {
	return 50.0
}

func main() {
	pricing := &PricingEngine{}
	items := []float64{100.0}

	withAddress := NewOrder("ORD-1", "12 MG Road, Pune", true, items)
	withoutAddress := NewOrder("ORD-2", "", false, items)

	fmt.Printf("Order %s shipping: %.1f\n", withAddress.GetID(), pricing.CalculateShipping(withAddress))
	fmt.Printf("Order %s shipping: %.1f\n", withoutAddress.GetID(), pricing.CalculateShipping(withoutAddress))
}
```

**AFTER:** fail fast, at the earliest point the problem can be understood

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();

        List<Double> items = new ArrayList<>();
        items.add(100.0);
        items.add(100.0);

        Order[] orders = {
            new Order("ORD-1", "12 MG Road, Pune", items),
            new Order("ORD-2", null, items),
            new Order("ORD-3", "7 Park Street, Kolkata", new ArrayList<>())
        };

        for (Order order : orders) {
            try {
                service.placeOrder(order);
            } catch (IllegalArgumentException e) {
                System.out.println("Rejected: " + e.getMessage());
            }
        }
    }
}

class Order {
    private final String id;
    private final String address;
    private final List<Double> items;

    Order(String id, String address, List<Double> items) {
        this.id = id;
        this.address = address;
        this.items = items;
    }

    String getId() { return id; }
    String getAddress() { return address; }
    List<Double> getItems() { return items; }
}

class PricingEngine {
    double calculateShipping(Order order) {
        return 50.0;
    }
}

class DiscountCalculator {
    double applyDiscounts(Order order, double shipping) {
        double subtotal = 0.0;
        for (double price : order.getItems()) subtotal += price;
        return subtotal * 0.9 + shipping;
    }
}

class OrderRepository {
    void save(Order order, double total) {
        System.out.println("Saved order " + order.getId() + " with total " + total);
    }
}

class OrderValidator {

    void validate(Order order) {

        if (order.getAddress() == null)

            throw new IllegalArgumentException("Order " + order.getId() + " is missing a shipping address");

        if (order.getItems().isEmpty())
            throw new IllegalArgumentException("Order " + order.getId() + " has no items");
    }
}

class OrderService {

    private final OrderValidator validator = new OrderValidator();
    private final PricingEngine pricing = new PricingEngine();
    private final DiscountCalculator discounts = new DiscountCalculator();
    private final OrderRepository repository = new OrderRepository();

    void placeOrder(Order order) {

        validator.validate(order);   // checked FIRST — before pricing ever sees this order
        double shipping = pricing.calculateShipping(order);

        double total = discounts.applyDiscounts(order, shipping);
        repository.save(order, total);
    }
}
```

**python**

```python
class Order:
    def __init__(self, id, address, items):
        self.id = id
        self.address = address
        self.items = items

    def get_id(self):
        return self.id

    def get_address(self):
        return self.address

    def get_items(self):
        return self.items


class PricingEngine:
    def calculate_shipping(self, order):
        return 50.0


class DiscountCalculator:
    def apply_discounts(self, order, shipping):
        subtotal = sum(order.get_items())
        return subtotal * 0.9 + shipping


class OrderRepository:
    def save(self, order, total):
        print(f"Saved order {order.get_id()} with total {total}")


class OrderValidator:

    def validate(self, order):

        if order.get_address() is None:
            raise ValueError(f"Order {order.get_id()} is missing a shipping address")

        if not order.get_items():
            raise ValueError(f"Order {order.get_id()} has no items")


class OrderService:

    def __init__(self):
        self.validator = OrderValidator()
        self.pricing = PricingEngine()
        self.discounts = DiscountCalculator()
        self.repository = OrderRepository()

    def place_order(self, order):

        self.validator.validate(order)   # checked FIRST, before pricing ever sees this order
        shipping = self.pricing.calculate_shipping(order)

        total = self.discounts.apply_discounts(order, shipping)
        self.repository.save(order, total)


def main():
    service = OrderService()
    items = [100.0, 100.0]

    orders = [
        Order("ORD-1", "12 MG Road, Pune", items),
        Order("ORD-2", None, items),
        Order("ORD-3", "7 Park Street, Kolkata", []),
    ]

    for order in orders:
        try:
            service.place_order(order)
        except ValueError as e:
            print(f"Rejected: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

class Order {
public:
    Order(const std::string& id, const std::string& address, bool hasAddress, const std::vector<double>& items)
        : id_(id), address_(address), hasAddress_(hasAddress), items_(items) {}

    const std::string& id() const { return id_; }
    bool hasAddress() const { return hasAddress_; }
    const std::string& address() const { return address_; }
    const std::vector<double>& items() const { return items_; }

private:
    std::string id_;
    std::string address_;
    bool hasAddress_;
    std::vector<double> items_;
};

class PricingEngine {
public:
    double calculateShipping(const Order& order) {
        return 50.0;
    }
};

class DiscountCalculator {
public:
    double applyDiscounts(const Order& order, double shipping) {
        double subtotal = 0.0;
        for (double price : order.items()) subtotal += price;
        return subtotal * 0.9 + shipping;
    }
};

class OrderRepository {
public:
    void save(const Order& order, double total) {
        std::cout << "Saved order " << order.id() << " with total " << total << "\n";
    }
};

class OrderValidator {
public:
    void validate(const Order& order) {

        if (!order.hasAddress())
            throw std::invalid_argument("Order " + order.id() + " is missing a shipping address");

        if (order.items().empty())
            throw std::invalid_argument("Order " + order.id() + " has no items");
    }
};

class OrderService {
public:
    void placeOrder(const Order& order) {

        validator.validate(order);   // checked FIRST, before pricing ever sees this order
        double shipping = pricing.calculateShipping(order);

        double total = discounts.applyDiscounts(order, shipping);
        repository.save(order, total);
    }

private:
    OrderValidator validator;
    PricingEngine pricing;
    DiscountCalculator discounts;
    OrderRepository repository;
};

int main() {
    std::cout << std::fixed;
    std::cout.precision(1);

    OrderService service;
    std::vector<double> items = {100.0, 100.0};

    std::vector<Order> orders = {
        Order("ORD-1", "12 MG Road, Pune", true, items),
        Order("ORD-2", "", false, items),
        Order("ORD-3", "7 Park Street, Kolkata", true, {})
    };

    for (const Order& order : orders) {
        try {
            service.placeOrder(order);
        } catch (const std::invalid_argument& e) {
            std::cout << "Rejected: " << e.what() << "\n";
        }
    }
    return 0;
}
```

**javascript**

```javascript
class OrderValidator {

    void validate(Order order) {

        if (order.getAddress() == null)

            throw new IllegalArgumentException("Order " + order.getId() + " is missing a shipping address");

        if (order.getItems().isEmpty())
            throw new IllegalArgumentException("Order " + order.getId() + " has no items");
    }
}

class OrderService {

    void placeOrder(Order order) {

        validator.validate(order);   // checked FIRST — before pricing ever sees this order
        double shipping = pricing.calculateShipping(order);

        double total = discounts.applyDiscounts(order, shipping);
        repository.save(order, total);
    }
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();

        List<double> items = new List<double>();
        items.Add(100.0);
        items.Add(100.0);

        Order[] orders = new Order[]
        {
            new Order("ORD-1", "12 MG Road, Pune", items),
            new Order("ORD-2", null, items),
            new Order("ORD-3", "7 Park Street, Kolkata", new List<double>())
        };

        foreach (Order order in orders)
        {
            try
            {
                service.PlaceOrder(order);
            }
            catch (ArgumentException e)
            {
                Console.WriteLine("Rejected: " + e.Message);
            }
        }
    }
}

class Order
{
    public string Id { get; private set; }
    public string Address { get; private set; }
    public List<double> Items { get; private set; }

    public Order(string id, string address, List<double> items)
    {
        Id = id;
        Address = address;
        Items = items;
    }
}

class PricingEngine
{
    public double CalculateShipping(Order order)
    {
        return 50.0;
    }
}

class DiscountCalculator
{
    public double ApplyDiscounts(Order order, double shipping)
    {
        double subtotal = 0.0;
        foreach (double price in order.Items) subtotal += price;
        return subtotal * 0.9 + shipping;
    }
}

class OrderRepository
{
    public void Save(Order order, double total)
    {
        Console.WriteLine("Saved order " + order.Id + " with total " + total.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class OrderValidator
{
    public void Validate(Order order)
    {
        if (order.Address == null)
            throw new ArgumentException("Order " + order.Id + " is missing a shipping address");

        if (order.Items.Count == 0)
            throw new ArgumentException("Order " + order.Id + " has no items");
    }
}

class OrderService
{
    private readonly OrderValidator validator = new OrderValidator();
    private readonly PricingEngine pricing = new PricingEngine();
    private readonly DiscountCalculator discounts = new DiscountCalculator();
    private readonly OrderRepository repository = new OrderRepository();

    public void PlaceOrder(Order order)
    {
        validator.Validate(order);   // checked FIRST, before pricing ever sees this order
        double shipping = pricing.CalculateShipping(order);

        double total = discounts.ApplyDiscounts(order, shipping);
        repository.Save(order, total);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Order struct {
	id         string
	address    string
	hasAddress bool
	items      []float64
}

func NewOrder(id string, address string, hasAddress bool, items []float64) *Order {
	return &Order{id: id, address: address, hasAddress: hasAddress, items: items}
}

func (o *Order) GetID() string       { return o.id }
func (o *Order) HasAddress() bool    { return o.hasAddress }
func (o *Order) GetAddress() string  { return o.address }
func (o *Order) GetItems() []float64 { return o.items }

type PricingEngine struct{}

func (p *PricingEngine) CalculateShipping(order *Order) float64 {
	return 50.0
}

type DiscountCalculator struct{}

func (d *DiscountCalculator) ApplyDiscounts(order *Order, shipping float64) float64 {
	subtotal := 0.0
	for _, price := range order.GetItems() {
		subtotal += price
	}
	return subtotal*0.9 + shipping
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order, total float64) {
	fmt.Printf("Saved order %s with total %.1f\n", order.GetID(), total)
}

type OrderValidator struct{}

func (v *OrderValidator) Validate(order *Order) error {

	if !order.HasAddress() {
		return errors.New("Order " + order.GetID() + " is missing a shipping address")
	}

	if len(order.GetItems()) == 0 {
		return errors.New("Order " + order.GetID() + " has no items")
	}
	return nil
}

type OrderService struct {
	validator  *OrderValidator
	pricing    *PricingEngine
	discounts  *DiscountCalculator
	repository *OrderRepository
}

func NewOrderService() *OrderService {
	return &OrderService{
		validator:  &OrderValidator{},
		pricing:    &PricingEngine{},
		discounts:  &DiscountCalculator{},
		repository: &OrderRepository{},
	}
}

func (s *OrderService) PlaceOrder(order *Order) error {

	if err := s.validator.Validate(order); err != nil { // checked FIRST, before pricing ever sees this order
		return err
	}
	shipping := s.pricing.CalculateShipping(order)

	total := s.discounts.ApplyDiscounts(order, shipping)
	s.repository.Save(order, total)
	return nil
}

func main() {
	service := NewOrderService()
	items := []float64{100.0, 100.0}

	orders := []*Order{
		NewOrder("ORD-1", "12 MG Road, Pune", true, items),
		NewOrder("ORD-2", "", false, items),
		NewOrder("ORD-3", "7 Park Street, Kolkata", true, []float64{}),
	}

	for _, order := range orders {
		if err := service.PlaceOrder(order); err != nil {
			fmt.Println("Rejected: " + err.Error())
		}
	}
}
```

The validation rule itself did not change. The system always had enough information to detect a missing address.

What changed was **when** the check happened and **how** the system reacted.

In the original design, the error was ignored and allowed to flow through multiple systems. The missing address eventually appeared as a completely different problem a $0 order total discovered much later.

In the fail-fast design, the first component that sees the invalid order rejects it immediately. The system stops at the source of the problem and reports the real cause directly.

The result is simpler debugging, faster fixes, and no opportunity for bad data to spread through the rest of the pipeline.

---

## 5. Where to Apply Fail Fast

Fail-fast does not apply everywhere. Knowing where to stop immediately and where to recover gracefully is what makes the principle effective.

#### 1. Apply Fail Fast

**Validate inputs at system boundaries: **Reject invalid requests before they enter the rest of the system.

**Check invariants in constructors: **If an object can never be valid in a certain state, prevent it from being created.

**Use assertions for impossible conditions: **If a core assumption is violated, fail immediately and surface the bug.

#### 2. Don't Apply Fail Fast

**Don't fail on expected, recoverable failures: **Temporary network issues, service timeouts, and transient errors are normal operational problems. These should be handled with retries, fallbacks, or circuit breakers instead of crashing the system.

---

## 6. Common Mistakes

- Defaulting Instead of Rejecting: **Replacing missing data with defaults such as `0`, empty strings, or `null` hides the real problem and allows invalid data to spread through the system.
- Swallowing Exceptions: **Catching an exception and simply logging it or ignoring it defeats the purpose of fail fast. If the error cannot be recovered from, let it fail loudly.
- Validating Too Late: **Validation should happen before any processing begins. The later a problem is detected, the more work is wasted and the harder it becomes to trace the cause.
- Failing on Recoverable Errors: **Fail fast is for invalid state and broken assumptions, not for temporary issues such as network timeouts or transient service failures.

---

## 7. Quick Reference

1. Fail Fast: **Detect and report errors immediately when they occur.
2. Smoke Detector Analogy: **A loud early warning is better than a silent late disaster.
3. Failure at a Distance: **The error appears far from its real cause because earlier systems ignored it.
4. Apply It To: **Input validation, constructor invariants, and assertions.
5. Don't Apply It To: **Expected recoverable failures such as temporary network issues.
