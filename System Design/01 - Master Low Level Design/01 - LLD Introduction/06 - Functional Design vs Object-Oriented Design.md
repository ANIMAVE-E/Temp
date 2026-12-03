# Functional Design vs Object-Oriented Design

*Master Low Level Design › LLD Introduction*

Source: https://algorithmxlr8.io/lld/functional-vs-oop-design

Two fundamentally different ways of thinking about code. One organises the world around ***functions and data transformations***. The other organises it around *objects and their behaviour*. Knowing when to use which and why is what separates a senior engineer from a junior one.

---

## 1. The core

Imagine you're building a system that processes orders. Here's the same problem through two completely different lenses.

### FUNCTIONAL DESIGN (FD)

##### "What transformations does data go through?"

You think in **pipelines**. Data flows in, gets transformed by pure functions, flows out. No objects, no state hidden inside classes. Everything is explicit you can trace exactly what changed, when, and why.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/2aef6e09-8e79-44a7-8706-90925d086b4f.png

> **The world is:** **input → function → output.** Functions don't remember anything between calls.

---

### OBJECT-ORIENTED DESIGN (OOD)

##### "What entities exist and what can they do?"

You think in objects. Each object bundles its data and the methods that operate on it. Objects hold state, communicate with each other, and model real-world concepts directly.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/dd659e7b-a340-4ccb-b957-9b5c0ad3d190.png

**The world is:** **objects with identity, state, and behaviour.**

---

## 2. How each one thinks about the same concepts

![Diagram comparing the core unit of each paradigm, a pure function transforming input into output versus an object that owns its own state and methods](../images/functional-vs-oop-design/1783512618122-682357259.png)

| Concept | Functional Design | Object-Oriented Design |
|---|---|---|
| Core unit | Pure function: same input, always same output | Object: bundles data and behaviour together |
| State | Avoided: functions are stateless, data is immutable | Embraced: objects own and manage their own state |
| How code is organised | Pipelines of functions transforming data | Collaborating objects sending messages to each other |
| Side effects | Explicitly isolated and minimised | Managed through encapsulation and methods |
| Testing | Very easy: pure functions need no setup or mocks | Requires mocking dependencies and setting up state |
| Best for | Data processing, transformations, pipelines, ML | Business logic, real-world entity modelling, large teams |

---

## 3. Same feature, two implementations

Let's apply a discount to an order. See how differently each paradigm approaches the exact same task.

![Diagram showing where the discount logic lives, a separate pure function returning a new Order versus a method inside Order that mutates it in place](../images/functional-vs-oop-design/1783512620211-194870250.png)

#### FUNCTIONAL APPROACH

Data and logic are separate. The function takes an order in and returns a new order out it never modifies the original.

**javascript**

```javascript
 // Represents an order object
class Order {

    // Stores the total amount
    double total;

    // Constructor to initialize total
    Order(double total) {
        this.total = total;
    }
}

public class FunctionalExample {

    // Pure function:
    // Takes an order and returns a NEW order with discount applied
    static Order applyDiscount(Order order, double percent) {

        // Create and return a new Order object
        return new Order(

            // Formula to calculate discounted total
            order.total * (1 - percent / 100)
        );
    }

    // Pure function to apply tax
    static Order applyTax(Order order) {

        // Return new object instead of modifying existing one
        return new Order(

            // Add 18% tax
            order.total * 1.18
        );
    }

    // Validation function
    static Order validate(Order order) {

        // Validation logic can be added here

        // Return same order after validation
        return order;
    }

    public static void main(String[] args) {

        // Raw order with total = 1000
        Order rawOrder = new Order(1000);

        // Functional pipeline:
        // validate -> applyTax -> applyDiscount
        Order finalOrder =
            applyDiscount(
                applyTax(
                    validate(rawOrder)
                ),
                10 // 10% discount
            );

        // Print final total
        System.out.println(finalOrder.total);
    }
}
```

**python**

```python
from dataclasses import dataclass


# Represents an order
@dataclass(frozen=True)
class Order:
    total: float


# Pure function: takes an order and returns a NEW order with discount applied
def apply_discount(order: Order, percent: float) -> Order:
    return Order(order.total * (1 - percent / 100))


# Pure function to apply tax
def apply_tax(order: Order) -> Order:
    return Order(order.total * 1.18)


# Validation function
def validate(order: Order) -> Order:
    # Validation logic can be added here
    return order


if __name__ == "__main__":
    # Raw order with total = 1000
    raw_order = Order(1000)

    # Functional pipeline: validate -> apply_tax -> apply_discount
    final_order = apply_discount(
        apply_tax(
            validate(raw_order)
        ),
        10,  # 10% discount
    )

    print(final_order.total)
```

**java**

```java
public class Main {
    public static void main(String[] args) {

        // Raw order with total = 1000
        Order rawOrder = new Order(1000);

        // Functional pipeline:
        // validate -> applyTax -> applyDiscount
        Order finalOrder =
            FunctionalExample.applyDiscount(
                FunctionalExample.applyTax(
                    FunctionalExample.validate(rawOrder)
                ),
                10 // 10% discount
            );

        // Print final total
        System.out.println(finalOrder.total);
    }
}

// Represents an order object
class Order {

    // Stores the total amount
    double total;

    // Constructor to initialize total
    Order(double total) {
        this.total = total;
    }
}

class FunctionalExample {

    // Pure function:
    // Takes an order and returns a NEW order with discount applied
    static Order applyDiscount(Order order, double percent) {

        // Create and return a new Order object
        return new Order(

            // Formula to calculate discounted total
            order.total * (1 - percent / 100)
        );
    }

    // Pure function to apply tax
    static Order applyTax(Order order) {

        // Return new object instead of modifying existing one
        return new Order(

            // Add 18% tax
            order.total * 1.18
        );
    }

    // Validation function
    static Order validate(Order order) {

        // Validation logic can be added here

        // Return same order after validation
        return order;
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>

// Represents an order
struct Order {
    double total;
};

// Pure function: takes an order and returns a NEW order with discount applied
Order applyDiscount(const Order& order, double percent) {
    return Order{ order.total * (1 - percent / 100) };
}

// Pure function to apply tax
Order applyTax(const Order& order) {
    return Order{ order.total * 1.18 };
}

// Validation function
Order validate(const Order& order) {
    // Validation logic can be added here
    return order;
}

int main() {
    // Raw order with total = 1000
    Order rawOrder{1000};

    // Functional pipeline: validate -> applyTax -> applyDiscount
    Order finalOrder = applyDiscount(applyTax(validate(rawOrder)), 10);

    std::cout << std::fixed << std::setprecision(1) << finalOrder.total << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        Order rawOrder = new Order(1000);

        Order finalOrder =
            FunctionalExample.ApplyDiscount(
                FunctionalExample.ApplyTax(
                    FunctionalExample.Validate(rawOrder)
                ),
                10
            );

        Console.WriteLine(finalOrder.Total.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Order
{
    public double Total { get; private set; }

    public Order(double total)
    {
        Total = total;
    }
}

static class FunctionalExample
{
    public static Order ApplyDiscount(Order order, double percent)
    {
        return new Order(order.Total * (1 - percent / 100));
    }

    public static Order ApplyTax(Order order)
    {
        return new Order(order.Total * 1.18);
    }

    public static Order Validate(Order order)
    {
        return order;
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	total float64
}

func NewOrder(total float64) Order {
	return Order{total: total}
}

func applyDiscount(order Order, percent float64) Order {
	return NewOrder(order.total * (1 - percent/100))
}

func applyTax(order Order) Order {
	return NewOrder(order.total * 1.18)
}

func validate(order Order) Order {
	return order
}

func main() {
	rawOrder := NewOrder(1000)

	finalOrder := applyDiscount(
		applyTax(
			validate(rawOrder),
		),
		10,
	)

	fmt.Printf("%.1f\n", finalOrder.total)
}

```

---

#### OOP APPROACH

The Order object owns its own discount logic. It knows its items and can apply a discount to itself.

**javascript**

```javascript
 // Order class
class Order {

    // Private variable to protect data
    private double total;

    // Constructor to initialize total
    Order(double total) {
        this.total = total;
    }

    // Method inside object:
    // Object changes its own state
    void applyDiscount(double percent) {

        // Update existing total directly
        this.total =
            this.total * (1 - percent / 100);
    }

    // Method to apply tax
    void applyTax() {

        // Modify object's own data
        this.total = this.total * 1.18;
    }

    // Validation method
    void validate() {

        // Validation logic here
    }

    // Getter method to access private total
    double getTotal() {
        return total;
    }
}

public class OOPExample {

    public static void main(String[] args) {

        // Create order object
        Order order = new Order(1000);

        // Object performs actions on itself
        order.validate();

        // Tax applied
        order.applyTax();

        // Discount applied
        order.applyDiscount(10);

        // Print final total
        System.out.println(order.getTotal());
    }
}
```

**python**

```python
class Order:
    def __init__(self, total: float):
        # Private attribute to protect data
        self._total = total

    def apply_discount(self, percent: float) -> None:
        # Update existing total directly
        self._total = self._total * (1 - percent / 100)

    def apply_tax(self) -> None:
        # Modify object's own data
        self._total = self._total * 1.18

    def validate(self) -> None:
        # Validation logic here
        pass

    def get_total(self) -> float:
        return self._total


if __name__ == "__main__":
    # Create order object
    order = Order(1000)

    # Object performs actions on itself
    order.validate()

    # Tax applied
    order.apply_tax()

    # Discount applied
    order.apply_discount(10)

    print(order.get_total())
```

**java**

```java
public class Main {
    public static void main(String[] args) {

        // Create order object
        Order order = new Order(1000);

        // Object performs actions on itself
        order.validate();

        // Tax applied
        order.applyTax();

        // Discount applied
        order.applyDiscount(10);

        // Print final total
        System.out.println(order.getTotal());
    }
}

// Order class
class Order {

    // Private variable to protect data
    private double total;

    // Constructor to initialize total
    Order(double total) {
        this.total = total;
    }

    // Method inside object:
    // Object changes its own state
    void applyDiscount(double percent) {

        // Update existing total directly
        this.total =
            this.total * (1 - percent / 100);
    }

    // Method to apply tax
    void applyTax() {

        // Modify object's own data
        this.total = this.total * 1.18;
    }

    // Validation method
    void validate() {

        // Validation logic here
    }

    // Getter method to access private total
    double getTotal() {
        return total;
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>

class Order {
public:
    explicit Order(double total) : total_(total) {}

    // Object changes its own state
    void applyDiscount(double percent) {
        total_ = total_ * (1 - percent / 100);
    }

    void applyTax() {
        total_ = total_ * 1.18;
    }

    void validate() {
        // Validation logic here
    }

    double getTotal() const {
        return total_;
    }

private:
    double total_;
};

int main() {
    Order order(1000);

    order.validate();
    order.applyTax();
    order.applyDiscount(10);

    std::cout << std::fixed << std::setprecision(1) << order.getTotal() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        Order order = new Order(1000);

        order.Validate();
        order.ApplyTax();
        order.ApplyDiscount(10);

        Console.WriteLine(order.GetTotal().ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Order
{
    private double total;

    public Order(double total)
    {
        this.total = total;
    }

    public void ApplyDiscount(double percent)
    {
        total = total * (1 - percent / 100);
    }

    public void ApplyTax()
    {
        total = total * 1.18;
    }

    public void Validate()
    {
    }

    public double GetTotal()
    {
        return total;
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	total float64
}

func NewOrder(total float64) *Order {
	return &Order{total: total}
}

func (o *Order) ApplyDiscount(percent float64) {
	o.total = o.total * (1 - percent/100)
}

func (o *Order) ApplyTax() {
	o.total = o.total * 1.18
}

func (o *Order) Validate() {
}

func (o *Order) GetTotal() float64 {
	return o.total
}

func main() {
	order := NewOrder(1000)

	order.Validate()
	order.ApplyTax()
	order.ApplyDiscount(10)

	fmt.Printf("%.1f\n", order.GetTotal())
}

```

##### NOTICE THE KEY DIFFERENCE

The **functional version never mutates the original order** it returns a brand new one. The OOP version modifies `this.total` **directly**. Neither is wrong they're just different philosophies about how state should be managed.

---

## 4. Strengths and weaknesses of each

Both paradigms have trade-offs. ***Functional design ***excels at predictability and scalability, while ***object-oriented design*** is better for modelling complex real-world systems and organizing large codebases.

![Diagram mapping the main strengths of each paradigm, predictability and safe concurrency for functional design against modelling real entities and scaling across teams for object oriented design](../images/functional-vs-oop-design/1783512621823-927475625.png)

### Functional Design

1. Predictability.** Pure functions always return the same output for the same input. No hidden state, no surprises. This makes debugging dramatically easier you can test each function in total isolation.
2. Concurrency.** Immutable data means no two threads can corrupt shared state. Functional code scales to parallel execution naturally no locks, no race conditions.
3. Where it struggles.** When you're modelling things that naturally have identity and changing state over time a user's account, an ongoing order, a game character functional code gets awkward. You end up threading state manually through every function.

### Object-Oriented Design

1. Modelling reality.** The real world has entities customers, orders, drivers, payments and OOP maps directly to these concepts. It makes large complex systems easier to reason about at a human level.
2. Team scale.** Clear class boundaries mean large teams can work on different parts of the same system without constant collisions. Interfaces create contracts between teams, not just between classes.
3. Where it struggles.** When overused, OOP creates unnecessary complexity. Forcing everything into a class even simple data transformations adds boilerplate without benefit. Mutable shared state also makes concurrency tricky.

---

## 5. What you need to know In LLD interviews

LLD interviews are almost always OOP-focused. Companies ask you to design classes, define relationships, apply patterns all of which are OOP concepts. But knowing functional ideas makes your OOP design better.

- WHAT Functional Design TEACHES YOUR OOP**

Keep methods small and side-effect-free wherever possible. A method that only reads and returns is easier to test than one that modifies state. Immutability where it makes sense reduces bugs drastically.

- WHAT OOP DOES THAT Functional Design CAN'T EASILY**

Model systems where entities have identity, lifecycle, and evolving state. An `Order` that goes from PLACED to DELIVERED is naturally an object not a series of pure functions.

**THE MODERN REALITY:** Most production systems blend both. Java and Python classes with functional-style helper methods. React components (OOP-ish) using hooks that borrow from functional thinking. The best engineers reach for whichever tool fits the problem not the one they know best.

## 6. Worked example, calculating a shopping cart total

A shopping cart total is a small enough problem to hold in your head, yet it touches everything that matters here: a list of items, a discount, a tax rate, and one final number. Solving it both ways makes the contrast between the two paradigms concrete instead of abstract.

![Diagram contrasting the shopping cart worked example, a functional pipeline turning the items list into a total versus an object accumulating state through addItem, applyDiscount and applyTax calls](../images/functional-vs-oop-design/1783512623476-391178813.png)

#### THE PROBLEM

Given a list of cart items, each with a price and a quantity, calculate the final total after applying a discount percentage and then a tax percentage. Simple on paper, but the two paradigms reach for completely different building blocks to solve it.

---

#### FUNCTIONAL APPROACH

There is no cart object here at all, only plain data and a chain of pure functions. Each function takes a number in, returns a new number out, and never touches anything outside its own arguments.

**javascript**

```javascript
// Pure functions only, no shared state, no classes with behaviour
const calculateItemTotal = (item) => item.price * item.quantity;

const calculateSubtotal = (items) =>
  items.reduce((sum, item) => sum + calculateItemTotal(item), 0);

const applyDiscount = (amount, discountPercent) =>
  amount * (1 - discountPercent / 100);

const applyTax = (amount, taxPercent) =>
  amount * (1 + taxPercent / 100);

// Composition: the cart total is just a pipeline of pure functions
const calculateCartTotal = (items, discountPercent, taxPercent) =>
  applyTax(applyDiscount(calculateSubtotal(items), discountPercent), taxPercent);

const cart = [
  { name: "Keyboard", price: 2000, quantity: 1 },
  { name: "Mouse", price: 500, quantity: 2 }
];

const total = calculateCartTotal(cart, 10, 18);
console.log(total.toFixed(2));

```

**python**

```python
# Pure functions operating on plain data, nothing hidden inside a class
def item_total(item: dict) -> float:
    return item["price"] * item["quantity"]


def subtotal(items: list) -> float:
    return sum(item_total(item) for item in items)


def apply_discount(amount: float, percent: float) -> float:
    return amount * (1 - percent / 100)


def apply_tax(amount: float, percent: float) -> float:
    return amount * (1 + percent / 100)


# Composition: pipe the raw items through a chain of pure functions
def cart_total(items: list, discount_percent: float, tax_percent: float) -> float:
    return apply_tax(apply_discount(subtotal(items), discount_percent), tax_percent)


if __name__ == "__main__":
    cart = [
        {"name": "Keyboard", "price": 2000, "quantity": 1},
        {"name": "Mouse", "price": 500, "quantity": 2},
    ]

    print(cart_total(cart, 10, 18))
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<CartItem> cart = List.of(
            new CartItem("Keyboard", 2000, 1),
            new CartItem("Mouse", 500, 2)
        );

        System.out.println(FunctionalCart.cartTotal(cart, 10, 18));
    }
}

// Immutable class: just data, no behaviour attached to it
class CartItem {
    private final String name;
    private final double price;
    private final int quantity;

    CartItem(String name, double price, int quantity) {
        this.name = name;
        this.price = price;
        this.quantity = quantity;
    }

    String name() {
        return name;
    }

    double price() {
        return price;
    }

    int quantity() {
        return quantity;
    }
}

class FunctionalCart {

    // Pure function: reads an item, returns a number, changes nothing
    static double itemTotal(CartItem item) {
        return item.price() * item.quantity();
    }

    // Pure function: folds a list of items into one number
    static double subtotal(List<CartItem> items) {
        return items.stream().mapToDouble(FunctionalCart::itemTotal).sum();
    }

    // Pure function: takes an amount, returns a new discounted amount
    static double applyDiscount(double amount, double percent) {
        return amount * (1 - percent / 100);
    }

    // Pure function: takes an amount, returns a new taxed amount
    static double applyTax(double amount, double percent) {
        return amount * (1 + percent / 100);
    }

    // Composition: pipes the cart through a chain of pure functions
    static double cartTotal(List<CartItem> items, double discountPercent, double taxPercent) {
        double sub = subtotal(items);
        double discounted = applyDiscount(sub, discountPercent);
        return applyTax(discounted, taxPercent);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <vector>
#include <string>

struct CartItem {
    std::string name;
    double price;
    int quantity;
};

// Pure function: reads an item, returns a number, changes nothing
double itemTotal(const CartItem& item) {
    return item.price * item.quantity;
}

// Pure function: folds a list of items into one number
double subtotal(const std::vector<CartItem>& items) {
    double sum = 0;
    for (const auto& item : items) {
        sum += itemTotal(item);
    }
    return sum;
}

// Pure function: takes an amount, returns a new discounted amount
double applyDiscount(double amount, double percent) {
    return amount * (1 - percent / 100);
}

// Pure function: takes an amount, returns a new taxed amount
double applyTax(double amount, double percent) {
    return amount * (1 + percent / 100);
}

// Composition: pipes the cart through a chain of pure functions
double cartTotal(const std::vector<CartItem>& items, double discountPercent, double taxPercent) {
    double sub = subtotal(items);
    double discounted = applyDiscount(sub, discountPercent);
    return applyTax(discounted, taxPercent);
}

int main() {
    std::vector<CartItem> cart = {
        {"Keyboard", 2000, 1},
        {"Mouse", 500, 2}
    };

    std::cout << std::fixed << std::setprecision(1) << cartTotal(cart, 10, 18) << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        List<CartItem> cart = new List<CartItem>
        {
            new CartItem("Keyboard", 2000, 1),
            new CartItem("Mouse", 500, 2)
        };

        Console.WriteLine(FunctionalCart.CartTotal(cart, 10, 18).ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class CartItem
{
    public string Name { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }

    public CartItem(string name, double price, int quantity)
    {
        Name = name;
        Price = price;
        Quantity = quantity;
    }
}

static class FunctionalCart
{
    public static double ItemTotal(CartItem item)
    {
        return item.Price * item.Quantity;
    }

    public static double Subtotal(List<CartItem> items)
    {
        return items.Sum(item => ItemTotal(item));
    }

    public static double ApplyDiscount(double amount, double percent)
    {
        return amount * (1 - percent / 100);
    }

    public static double ApplyTax(double amount, double percent)
    {
        return amount * (1 + percent / 100);
    }

    public static double CartTotal(List<CartItem> items, double discountPercent, double taxPercent)
    {
        double sub = Subtotal(items);
        double discounted = ApplyDiscount(sub, discountPercent);
        return ApplyTax(discounted, taxPercent);
    }
}

```

**go**

```go
package main

import "fmt"

type CartItem struct {
	name     string
	price    float64
	quantity int
}

func itemTotal(item CartItem) float64 {
	return item.price * float64(item.quantity)
}

func subtotal(items []CartItem) float64 {
	sum := 0.0
	for _, item := range items {
		sum += itemTotal(item)
	}
	return sum
}

func applyDiscount(amount, percent float64) float64 {
	return amount * (1 - percent/100)
}

func applyTax(amount, percent float64) float64 {
	return amount * (1 + percent/100)
}

func cartTotal(items []CartItem, discountPercent, taxPercent float64) float64 {
	sub := subtotal(items)
	discounted := applyDiscount(sub, discountPercent)
	return applyTax(discounted, taxPercent)
}

func main() {
	cart := []CartItem{
		{"Keyboard", 2000, 1},
		{"Mouse", 500, 2},
	}

	fmt.Printf("%.1f\n", cartTotal(cart, 10, 18))
}

```

Notice that the cart itself is just a list, and the total emerges from composing small functions together, subtotal, then discount, then tax. Nothing anywhere holds on to intermediate state.

---

#### OBJECT-ORIENTED APPROACH

Here the cart is a real object. It owns its list of items and its own discount and tax settings, and it knows how to compute its own total on request.

**javascript**

```javascript
// Objects own their data and the behaviour that changes it
class CartItem {
  constructor(name, price, quantity) {
    this.name = name;
    this.price = price;
    this.quantity = quantity;
  }

  getTotal() {
    return this.price * this.quantity;
  }
}

class ShoppingCart {
  constructor() {
    this.items = [];
    this.discountPercent = 0;
    this.taxPercent = 0;
  }

  addItem(item) {
    this.items.push(item);
  }

  applyDiscount(percent) {
    this.discountPercent = percent;
  }

  applyTax(percent) {
    this.taxPercent = percent;
  }

  getTotal() {
    const subtotal = this.items.reduce((sum, item) => sum + item.getTotal(), 0);
    const discounted = subtotal * (1 - this.discountPercent / 100);
    return discounted * (1 + this.taxPercent / 100);
  }
}

const cart = new ShoppingCart();
cart.addItem(new CartItem("Keyboard", 2000, 1));
cart.addItem(new CartItem("Mouse", 500, 2));
cart.applyDiscount(10);
cart.applyTax(18);

console.log(cart.getTotal().toFixed(2));

```

**python**

```python
class CartItem:
    def __init__(self, name: str, price: float, quantity: int):
        self.name = name
        self.price = price
        self.quantity = quantity

    def get_total(self) -> float:
        return self.price * self.quantity


class ShoppingCart:
    def __init__(self):
        self.items = []
        self.discount_percent = 0
        self.tax_percent = 0

    def add_item(self, item: CartItem) -> None:
        self.items.append(item)

    def apply_discount(self, percent: float) -> None:
        self.discount_percent = percent

    def apply_tax(self, percent: float) -> None:
        self.tax_percent = percent

    def get_total(self) -> float:
        subtotal = sum(item.get_total() for item in self.items)
        discounted = subtotal * (1 - self.discount_percent / 100)
        return discounted * (1 + self.tax_percent / 100)


if __name__ == "__main__":
    cart = ShoppingCart()
    cart.add_item(CartItem("Keyboard", 2000, 1))
    cart.add_item(CartItem("Mouse", 500, 2))
    cart.apply_discount(10)
    cart.apply_tax(18)

    print(cart.get_total())
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ShoppingCart cart = new ShoppingCart();
        cart.addItem(new CartItem("Keyboard", 2000, 1));
        cart.addItem(new CartItem("Mouse", 500, 2));
        cart.applyDiscount(10);
        cart.applyTax(18);

        System.out.println(cart.getTotal());
    }
}

// Object bundles its data and the methods that operate on it
class CartItem {
    private final String name;
    private final double price;
    private final int quantity;

    CartItem(String name, double price, int quantity) {
        this.name = name;
        this.price = price;
        this.quantity = quantity;
    }

    double getTotal() {
        return price * quantity;
    }
}

class ShoppingCart {
    private final List<CartItem> items = new ArrayList<>();
    private double discountPercent = 0;
    private double taxPercent = 0;

    void addItem(CartItem item) {
        items.add(item);
    }

    void applyDiscount(double percent) {
        this.discountPercent = percent;
    }

    void applyTax(double percent) {
        this.taxPercent = percent;
    }

    double getTotal() {
        double subtotal = 0;
        for (CartItem item : items) {
            subtotal += item.getTotal();
        }
        double discounted = subtotal * (1 - discountPercent / 100);
        return discounted * (1 + taxPercent / 100);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <vector>
#include <string>
#include <utility>

// Object bundles its data and the methods that operate on it
class CartItem {
public:
    CartItem(std::string name, double price, int quantity)
        : name_(std::move(name)), price_(price), quantity_(quantity) {}

    double getTotal() const {
        return price_ * quantity_;
    }

private:
    std::string name_;
    double price_;
    int quantity_;
};

class ShoppingCart {
public:
    void addItem(const CartItem& item) {
        items_.push_back(item);
    }

    void applyDiscount(double percent) {
        discountPercent_ = percent;
    }

    void applyTax(double percent) {
        taxPercent_ = percent;
    }

    double getTotal() const {
        double subtotal = 0;
        for (const auto& item : items_) {
            subtotal += item.getTotal();
        }
        double discounted = subtotal * (1 - discountPercent_ / 100);
        return discounted * (1 + taxPercent_ / 100);
    }

private:
    std::vector<CartItem> items_;
    double discountPercent_ = 0;
    double taxPercent_ = 0;
};

int main() {
    ShoppingCart cart;
    cart.addItem(CartItem("Keyboard", 2000, 1));
    cart.addItem(CartItem("Mouse", 500, 2));
    cart.applyDiscount(10);
    cart.applyTax(18);

    std::cout << std::fixed << std::setprecision(1) << cart.getTotal() << std::endl;

    return 0;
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
        ShoppingCart cart = new ShoppingCart();
        cart.AddItem(new CartItem("Keyboard", 2000, 1));
        cart.AddItem(new CartItem("Mouse", 500, 2));
        cart.ApplyDiscount(10);
        cart.ApplyTax(18);

        Console.WriteLine(cart.GetTotal().ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class CartItem
{
    private readonly string name;
    private readonly double price;
    private readonly int quantity;

    public CartItem(string name, double price, int quantity)
    {
        this.name = name;
        this.price = price;
        this.quantity = quantity;
    }

    public double GetTotal()
    {
        return price * quantity;
    }
}

class ShoppingCart
{
    private readonly List<CartItem> items = new List<CartItem>();
    private double discountPercent = 0;
    private double taxPercent = 0;

    public void AddItem(CartItem item)
    {
        items.Add(item);
    }

    public void ApplyDiscount(double percent)
    {
        discountPercent = percent;
    }

    public void ApplyTax(double percent)
    {
        taxPercent = percent;
    }

    public double GetTotal()
    {
        double subtotal = 0;
        foreach (CartItem item in items)
        {
            subtotal += item.GetTotal();
        }
        double discounted = subtotal * (1 - discountPercent / 100);
        return discounted * (1 + taxPercent / 100);
    }
}

```

**go**

```go
package main

import "fmt"

type CartItem struct {
	name     string
	price    float64
	quantity int
}

func NewCartItem(name string, price float64, quantity int) CartItem {
	return CartItem{name: name, price: price, quantity: quantity}
}

func (c CartItem) GetTotal() float64 {
	return c.price * float64(c.quantity)
}

type ShoppingCart struct {
	items           []CartItem
	discountPercent float64
	taxPercent      float64
}

func NewShoppingCart() *ShoppingCart {
	return &ShoppingCart{}
}

func (s *ShoppingCart) AddItem(item CartItem) {
	s.items = append(s.items, item)
}

func (s *ShoppingCart) ApplyDiscount(percent float64) {
	s.discountPercent = percent
}

func (s *ShoppingCart) ApplyTax(percent float64) {
	s.taxPercent = percent
}

func (s *ShoppingCart) GetTotal() float64 {
	subtotal := 0.0
	for _, item := range s.items {
		subtotal += item.GetTotal()
	}
	discounted := subtotal * (1 - s.discountPercent/100)
	return discounted * (1 + s.taxPercent/100)
}

func main() {
	cart := NewShoppingCart()
	cart.AddItem(NewCartItem("Keyboard", 2000, 1))
	cart.AddItem(NewCartItem("Mouse", 500, 2))
	cart.ApplyDiscount(10)
	cart.ApplyTax(18)

	fmt.Printf("%.1f\n", cart.GetTotal())
}

```

The state lives inside the ShoppingCart instance between calls. You build it up step by step, addItem, applyDiscount, applyTax, and getTotal reads whatever the object currently holds.

---

##### WHAT CHANGED BETWEEN THE TWO

The functional version never creates a cart object at all, the cart is just an array and the total is the return value of one function call with three inputs. The OOP version keeps a long lived cart that accumulates items and settings over multiple calls, and the total depends on whatever mutations have happened to it so far. Both arrive at the same number, they just disagree about where that number should live in between steps.

| Aspect | Functional cart | OOP cart |
|---|---|---|
| Where the total lives | Nowhere until computed, it is the return value of a function | Inside the cart object, recomputed on demand from its own fields |
| How discount and tax are tracked | Passed as plain arguments through the pipeline | Stored as fields on the cart, set once and reused across calls |
| Adding a new item | Build a new list, the original list is untouched | Call addItem, the same cart object grows in place |
| Extending with a coupon rule | Add one more pure function to the pipeline | Add one more method or field to ShoppingCart |
| Safety under concurrent access | Safe by default, nothing is shared or mutated | Needs explicit synchronisation if two threads touch the same cart |

---

#### TESTING THE TWO VERSIONS

This is where the functional style shows its biggest practical advantage. Testing cartTotal means calling it with a hardcoded list and two numbers, then asserting on the return value, there is nothing to set up and nothing to tear down. Testing ShoppingCart means constructing an instance, calling addItem twice, calling applyDiscount, calling applyTax, and only then asserting on getTotal, the test has to recreate the exact sequence of state changes a real caller would perform.

> 🧪 **A quick mental test**
> 
> If you can describe the correct behaviour of a piece of logic using only the words input and output, a pure function will probably be simpler to write and test. If your description needs the words before and after, or first and then, you are describing state changes, and an object is probably the more natural fit.

---

## 7. Choosing between them, and why most real systems mix both

Neither paradigm wins outright. The honest answer, the one that actually holds up in production codebases, is that most systems use both at once, just in different layers.

![Decision diagram for choosing a paradigm based on whether you are building a data pipeline or calculation versus modelling an entity with identity and lifecycle](../images/functional-vs-oop-design/1783512625394-354070405.png)

### WHEN FUNCTIONAL DESIGN WINS

1. Data pipelines and ETL jobs, where the whole job is a series of transformations applied to records.
2. Calculating derived values from inputs that never change once they arrive, pricing, totals, aggregates, and reports.
3. Anything that needs to run safely across multiple threads or machines at once, since immutable data cannot be corrupted by concurrent access.
4. Code where correctness and testability matter more than anything else, since pure functions are the easiest kind of code to prove correct.

These are all situations where there is no meaningful identity to track, only values flowing through a chain of steps.

### WHEN OBJECT-ORIENTED DESIGN WINS

1. Entities with a real lifecycle, an order that moves from placed to shipped to delivered, a user session that opens and eventually closes.
2. Systems with a lot of shared state that many parts of the codebase need to read and update consistently, an inventory count, a bank balance.
3. Large codebases built by large teams, where class boundaries and interfaces let different groups work independently without stepping on each other.
4. Domains that map naturally onto real world nouns, customers, drivers, vehicles, rooms, where thinking in objects matches how humans already think about the problem.

---

#### THE HYBRID PATTERN, FUNCTIONAL CORE, IMPERATIVE SHELL

This is the pattern most mature codebases converge on whether or not anyone names it explicitly. The core business rules, pricing, discount calculations, validation, are written as small pure functions with no side effects. A thin shell of stateful objects sits around that core and handles everything the core deliberately avoids, database reads and writes, network calls, tracking what has already happened. The shell calls the pure core, the core never calls back into the shell.

![Diagram of the functional core, imperative shell hybrid pattern, the shell handles input and output while a pure functional core sits in the middle](../images/functional-vs-oop-design/1783512627070-843114008.png)

- React function components paired with hooks, the rendering logic is a pure function of props and state, while hooks manage the messier stateful parts underneath.
- Redux and similar state containers, reducers are pure functions, but the store itself is a stateful object that holds the current state between dispatches.
- Java services that use the Streams API for calculations inside otherwise ordinary stateful classes and repositories.
- Python codebases that pair small stateless module level functions for calculations with classes and dataclasses for anything that needs identity or persistence.

> Keep the core pure and the shell thin. Most bugs live in the shell, not the core, so the smaller you can make the shell, the fewer places bugs have to hide.

**✅ Pros**

- Business rules stay pure and easy to test, even while the surrounding system is full of state, databases, and network calls.
- Teams can review and reason about the calculation logic in isolation, separate from the messier stateful classes that invoke it.
- Adoption can be incremental, a team can introduce pure functions inside an existing OOP codebase one method at a time, without a rewrite.

**❌ Cons**

- Mixing styles without a shared convention creates inconsistency, some classes are pure, some are not, and new engineers cannot tell which is which just by reading the class name.
- Over applying functional purity inside a language and team that thinks in mutation adds ceremony, wrapper types and extra copying, for no real benefit.
- It requires discipline, the team needs an explicit rule for which layer owns state and which layer must stay pure, otherwise the codebase slowly drifts back into a mutable mess.

---

#### HONEST GUIDANCE

Nobody ships a large production system built entirely in one paradigm. The backend that processes payments almost certainly has objects representing accounts and transactions, and pure functions computing interest, fees, and totals inside them. Treat functional and object-oriented design as tools in the same toolbox, not as a religion you have to pick a side in. Reach for a pure function when the question is what does this produce, and reach for an object when the question is what is this and what can it become over time.

> **Rule of thumb**
> 
> If you find yourself asking what does this do, given these inputs, reach for a function. If you find yourself asking what is this, and what can it become, reach for an object. Most real features need a bit of both, and that is fine.

Back in an LLD interview, this is worth saying out loud if it comes up: your class diagram will be OOP, and it should be, but the methods inside those classes are free to be small, pure, and side-effect-free wherever the logic allows it. That combination, OOP structure with functional discipline inside it, is usually what separates a design that merely works from one that is easy to extend and easy to test.
