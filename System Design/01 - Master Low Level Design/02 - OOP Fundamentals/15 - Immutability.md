# Immutability

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/immutability

An immutable object is one whose state **cannot change after it is created**. Once built, it stays exactly as it was for its entire life. This sounds like a small thing but it eliminates entire categories of bugs, makes code dramatically easier to reason about, and is the foundation of safe multithreading.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/55f9b83d-a4ce-496f-a047-ef0ec8dceb4c.png

---

## 1. What Does Immutable Mean?

An object is immutable if, from the moment it is created, **none of its fields can ever change**. You can read from it as many times as you like but you can never modify it.

If you want a "changed" version, you don't modify the original. You create a *new* object with the updated values and leave the original untouched.

> **Note**
> 
> **ANALOGY: A PRINTED RECEIPT**
> 
> When you buy something, the cashier prints a receipt. That receipt is immutable nobody can go back and change the items or price on it. If there's an error, the store issues a *new* corrected receipt. The original stays as it was. Your receipt is a snapshot of that transaction, frozen in time.

#### 1. Mutable

A mutable object can be changed after it is created. When you update a value, the original object itself is modified.

![mermaid-diagram-25.png](../images/immutability/7380fe3b-a496-4592-ae22-bca2416242aa.png)

**Example:** Person name changes from "Alice" to "Bob" in the same object.

#### 2. Immutable

An immutable object cannot be changed after it is created. When you update a value, a new object is created while the original object remains unchanged.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/1dfa198a-c051-454b-bb1f-2323890d2c57.png

**Example:** Original Person still has "Alice", and a new Person object is created with "Bob".

---

## 2. Mutable vs Immutable

Let's see both approaches with real code. Same concept a `Money` value built two ways.

#### Mutable version (risky)

**javascript**

```javascript
public class MutableMoney {
    private String currency;
    private double amount;

    public MutableMoney(String currency, double amount) {
        this.currency = currency;
        this.amount = amount;
    }

    public void setAmount(double amount) { this.amount = amount; } // ← danger
    public double getAmount() { return amount; }
}

MutableMoney price = new MutableMoney("USD", 100.0);
cart.add(price);
price.setAmount(0.0);  // ← silently corrupts the cart!
```

**python**

```python
class MutableMoney:
    def __init__(self, currency, amount):
        self.currency = currency
        self.amount = amount  # danger: public, mutable


def main():
    cart = []
    price = MutableMoney("USD", 100.0)
    cart.append(price)
    print("Before mutation:", cart[0].amount)
    price.amount = 0.0  # danger: silently corrupts the cart!
    print("After mutation:", cart[0].amount)


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.List<MutableMoney> cart = new java.util.ArrayList<>();
        MutableMoney price = new MutableMoney("USD", 100.0);
        cart.add(price);
        System.out.println("Before mutation: " + cart.get(0).getAmount());
        price.setAmount(0.0);  // danger: silently corrupts the cart!
        System.out.println("After mutation: " + cart.get(0).getAmount());
    }
}

class MutableMoney {
    private String currency;
    private double amount;

    public MutableMoney(String currency, double amount) {
        this.currency = currency;
        this.amount = amount;
    }

    public void setAmount(double amount) { this.amount = amount; } // danger
    public double getAmount() { return amount; }
    public String getCurrency() { return currency; }
}
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

std::string formatDouble(double v) {
    std::ostringstream os;
    if (v == std::floor(v)) {
        os << std::fixed << std::setprecision(1) << v;
    } else {
        os << v;
    }
    return os.str();
}

class MutableMoney {
public:
    MutableMoney(std::string currency, double amount)
        : currency_(std::move(currency)), amount_(amount) {}

    void setAmount(double amount) { amount_ = amount; } // danger
    double getAmount() const { return amount_; }
    std::string getCurrency() const { return currency_; }

private:
    std::string currency_;
    double amount_;
};

int main() {
    std::vector<std::shared_ptr<MutableMoney>> cart;
    auto price = std::make_shared<MutableMoney>("USD", 100.0);
    cart.push_back(price);
    std::cout << "Before mutation: " << formatDouble(cart[0]->getAmount()) << std::endl;
    price->setAmount(0.0);  // danger: silently corrupts the cart!
    std::cout << "After mutation: " << formatDouble(cart[0]->getAmount()) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class MutableMoney
{
    private string currency;
    private double amount;

    public MutableMoney(string currency, double amount)
    {
        this.currency = currency;
        this.amount = amount;
    }

    public void SetAmount(double amount) { this.amount = amount; } // danger
    public double GetAmount() { return amount; }
    public string GetCurrency() { return currency; }
}

public class Program
{
    static string FormatDouble(double v)
    {
        if (v == Math.Floor(v))
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString(CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        List<MutableMoney> cart = new List<MutableMoney>();
        MutableMoney price = new MutableMoney("USD", 100.0);
        cart.Add(price);
        Console.WriteLine("Before mutation: " + FormatDouble(cart[0].GetAmount()));
        price.SetAmount(0.0);  // danger: silently corrupts the cart!
        Console.WriteLine("After mutation: " + FormatDouble(cart[0].GetAmount()));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(v float64) string {
	if v == math.Trunc(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type MutableMoney struct {
	currency string
	amount   float64
}

func NewMutableMoney(currency string, amount float64) *MutableMoney {
	return &MutableMoney{currency: currency, amount: amount}
}

func (m *MutableMoney) SetAmount(amount float64) { m.amount = amount } // danger

func (m *MutableMoney) GetAmount() float64 { return m.amount }

func (m *MutableMoney) GetCurrency() string { return m.currency }

func main() {
	var cart []*MutableMoney
	price := NewMutableMoney("USD", 100.0)
	cart = append(cart, price)
	fmt.Println("Before mutation: " + formatDouble(cart[0].GetAmount()))
	price.SetAmount(0.0) // danger: silently corrupts the cart!
	fmt.Println("After mutation: " + formatDouble(cart[0].GetAmount()))
}
```

The cart now contains a price of $0. Nobody told the cart this happened it has no idea the object it holds has been mutated underneath it.

#### Immutable version (safe)

**javascript**

```javascript
public final class Money {
    private final String currency;
    private final double amount;

    public Money(String currency, double amount) {
        this.currency = currency;
        this.amount = amount;
    }

    public Money add(double extra) {
        return new Money(currency, amount + extra); // new object, original unchanged
    }

    public double getAmount() { return amount; }
    public String getCurrency() { return currency; }
}

Money price = new Money("USD", 100.0);
Money discounted = price.add(-10.0);   // new object
System.out.println(price.getAmount()); // still 100.0 — untouched
```

**python**

```python
class Money:
    def __init__(self, currency, amount):
        self._currency = currency
        self._amount = amount

    def add(self, extra):
        return Money(self._currency, self._amount + extra)  # new object, original unchanged

    @property
    def amount(self):
        return self._amount

    @property
    def currency(self):
        return self._currency


if __name__ == "__main__":
    price = Money("USD", 100.0)
    discounted = price.add(-10.0)  # new object
    print(price.amount)       # still 100.0 -- untouched
    print(discounted.amount)  # 90.0
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money price = new Money("USD", 100.0);
        Money discounted = price.add(-10.0);   // new object
        System.out.println(price.getAmount());      // still 100.0 -- untouched
        System.out.println(discounted.getAmount()); // 90.0
    }
}

final class Money {
    private final String currency;
    private final double amount;

    public Money(String currency, double amount) {
        this.currency = currency;
        this.amount = amount;
    }

    public Money add(double extra) {
        return new Money(currency, amount + extra); // new object, original unchanged
    }

    public double getAmount() { return amount; }
    public String getCurrency() { return currency; }
}
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

std::string formatDouble(double v) {
    std::ostringstream os;
    if (v == std::floor(v)) {
        os << std::fixed << std::setprecision(1) << v;
    } else {
        os << v;
    }
    return os.str();
}

class Money {
public:
    Money(std::string currency, double amount)
        : currency_(std::move(currency)), amount_(amount) {}

    Money add(double extra) const {
        return Money(currency_, amount_ + extra); // new object, original unchanged
    }

    double getAmount() const { return amount_; }
    std::string getCurrency() const { return currency_; }

private:
    const std::string currency_;
    const double amount_;
};

int main() {
    Money price("USD", 100.0);
    Money discounted = price.add(-10.0);   // new object
    std::cout << formatDouble(price.getAmount()) << std::endl;      // still 100.0 -- untouched
    std::cout << formatDouble(discounted.getAmount()) << std::endl; // 90.0
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public sealed class Money
{
    private readonly string currency;
    private readonly double amount;

    public Money(string currency, double amount)
    {
        this.currency = currency;
        this.amount = amount;
    }

    public Money Add(double extra)
    {
        return new Money(currency, amount + extra); // new object, original unchanged
    }

    public double GetAmount() { return amount; }
    public string GetCurrency() { return currency; }
}

public class Program
{
    static string FormatDouble(double v)
    {
        if (v == Math.Floor(v))
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString(CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        Money price = new Money("USD", 100.0);
        Money discounted = price.Add(-10.0);   // new object
        Console.WriteLine(FormatDouble(price.GetAmount()));      // still 100.0 -- untouched
        Console.WriteLine(FormatDouble(discounted.GetAmount())); // 90.0
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(v float64) string {
	if v == math.Trunc(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type Money struct {
	currency string
	amount   float64
}

func NewMoney(currency string, amount float64) Money {
	return Money{currency: currency, amount: amount}
}

func (m Money) Add(extra float64) Money {
	return NewMoney(m.currency, m.amount+extra) // new object, original unchanged
}

func (m Money) GetAmount() float64 { return m.amount }

func (m Money) GetCurrency() string { return m.currency }

func main() {
	price := NewMoney("USD", 100.0)
	discounted := price.Add(-10.0)                    // new object
	fmt.Println(formatDouble(price.GetAmount()))      // still 100.0 -- untouched
	fmt.Println(formatDouble(discounted.GetAmount())) // 90.0
}
```

**WHY THIS MATTERS IN PRACTICE**

Imagine passing a `Money` object to a discount service, a tax service, and a reporting service all running concurrently. With a mutable object, each service might be changing the same object at the same time.

With an immutable one, each service gets its own frozen value, reads it safely, and creates a new one if it needs a modified version. No coordination needed. No bugs.

---

## 3. How to Build an Immutable (Java)

An **immutable class** is a class whose objects **cannot be changed after they are created**. To make a class truly immutable, follow these five rules:

#### 1. Declare the Class `final`

Making the class `final` prevents inheritance. Otherwise, a subclass could add mutable fields or override methods and break immutability.

#### 2. Make All Fields `private` and `final`

`private` ensures fields cannot be accessed directly from outside the class, while `final` ensures they are assigned only once during object creation.

#### 3. Never Provide Setters

A setter's purpose is to modify state. Since immutable objects should never change after creation, setters must not exist.

#### 4. Create Defensive Copies of Mutable Fields

If your class contains mutable objects such as Lists, Arrays, Maps, or Dates, store copies in the constructor and return copies in getters. This prevents external code from modifying the object's internal state.

#### 5. Return New Objects for Updates

Instead of changing the current object, create and return a new object with the updated value. Methods like `withName()`, `withPrice()`, or `withAddress()` follow this pattern.

**javascript**

```javascript
public final class Order {                       // rule 1: final class
    private final String  orderId;               // rule 2: private final
    private final String  customerId;
    private final double  totalAmount;
    private final List<String> items;

    public Order(String orderId, String customerId,
                 double totalAmount, List<String> items) {
        this.orderId     = orderId;
        this.customerId  = customerId;
        this.totalAmount = totalAmount;
        this.items = List.copyOf(items);  // rule 4: defensive copy on the way IN
    }

    // rule 3: no setters anywhere

    public String  getOrderId()     { return orderId; }
    public String  getCustomerId()  { return customerId; }
    public double  getTotalAmount() { return totalAmount; }
    public List<String> getItems()  { return items; } // List.copyOf is already unmodifiable

    // rule 5: "with" method — returns new object
    public Order withTotalAmount(double newTotal) {
        return new Order(orderId, customerId, newTotal, items);
    }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, customer_id, total_amount, items):
        self._order_id = order_id
        self._customer_id = customer_id
        self._total_amount = total_amount
        self._items = tuple(items)  # rule 4: defensive copy on the way in, immutable tuple

    # rule 3: no setters anywhere

    @property
    def order_id(self):
        return self._order_id

    @property
    def customer_id(self):
        return self._customer_id

    @property
    def total_amount(self):
        return self._total_amount

    @property
    def items(self):
        return self._items  # tuple is already unmodifiable

    def with_total_amount(self, new_total):  # rule 5: "with" method -- returns new object
        return Order(self._order_id, self._customer_id, new_total, self._items)


if __name__ == "__main__":
    order = Order("O-1", "C-1", 250.0, ["Laptop", "Mouse"])
    updated = order.with_total_amount(199.0)
    print(order.total_amount)    # 250.0 -- unchanged
    print(updated.total_amount)  # 199.0
    print("[" + ", ".join(order.items) + "]")  # [Laptop, Mouse]
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("O-1", "C-1", 250.0, java.util.List.of("Laptop", "Mouse"));
        Order updated = order.withTotalAmount(199.0);
        System.out.println(order.getTotalAmount());   // 250.0 -- unchanged
        System.out.println(updated.getTotalAmount());  // 199.0
        System.out.println(order.getItems());          // [Laptop, Mouse]
    }
}

final class Order {                       // rule 1: final class
    private final String  orderId;               // rule 2: private final
    private final String  customerId;
    private final double  totalAmount;
    private final java.util.List<String> items;

    public Order(String orderId, String customerId,
                 double totalAmount, java.util.List<String> items) {
        this.orderId     = orderId;
        this.customerId  = customerId;
        this.totalAmount = totalAmount;
        this.items = java.util.List.copyOf(items);  // rule 4: defensive copy on the way IN
    }

    // rule 3: no setters anywhere

    public String  getOrderId()     { return orderId; }
    public String  getCustomerId()  { return customerId; }
    public double  getTotalAmount() { return totalAmount; }
    public java.util.List<String> getItems()  { return items; } // List.copyOf is already unmodifiable

    // rule 5: "with" method -- returns new object
    public Order withTotalAmount(double newTotal) {
        return new Order(orderId, customerId, newTotal, items);
    }
}
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

std::string formatDouble(double v) {
    std::ostringstream os;
    if (v == std::floor(v)) {
        os << std::fixed << std::setprecision(1) << v;
    } else {
        os << v;
    }
    return os.str();
}

std::string formatList(const std::vector<std::string>& items) {
    std::string out = "[";
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) {
            out += ", ";
        }
        out += items[i];
    }
    return out + "]";
}

class Order {                                  // rule 1: effectively immutable class
public:
    Order(std::string orderId, std::string customerId,
          double totalAmount, std::vector<std::string> items)
        : orderId_(std::move(orderId)), customerId_(std::move(customerId)),
          totalAmount_(totalAmount), items_(std::move(items)) {}  // rule 4: copy on the way in

    // rule 3: no setters anywhere

    const std::string& getOrderId() const { return orderId_; }
    const std::string& getCustomerId() const { return customerId_; }
    double getTotalAmount() const { return totalAmount_; }
    std::vector<std::string> getItems() const { return items_; } // returns a copy

    // rule 5: "with" method -- returns new object
    Order withTotalAmount(double newTotal) const {
        return Order(orderId_, customerId_, newTotal, items_);
    }

private:
    const std::string orderId_;
    const std::string customerId_;
    const double totalAmount_;
    const std::vector<std::string> items_;
};

int main() {
    Order order("O-1", "C-1", 250.0, {"Laptop", "Mouse"});
    Order updated = order.withTotalAmount(199.0);
    std::cout << formatDouble(order.getTotalAmount()) << std::endl;    // 250.0 -- unchanged
    std::cout << formatDouble(updated.getTotalAmount()) << std::endl;  // 199.0
    std::cout << formatList(order.getItems()) << std::endl;            // [Laptop, Mouse]
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public sealed class Order                         // rule 1: sealed class
{
    private readonly string orderId;              // rule 2: private readonly
    private readonly string customerId;
    private readonly double totalAmount;
    private readonly IReadOnlyList<string> items;

    public Order(string orderId, string customerId,
                 double totalAmount, IEnumerable<string> items)
    {
        this.orderId = orderId;
        this.customerId = customerId;
        this.totalAmount = totalAmount;
        this.items = new List<string>(items).AsReadOnly();  // rule 4: defensive copy on the way IN
    }

    // rule 3: no setters anywhere

    public string OrderId { get { return orderId; } }
    public string CustomerId { get { return customerId; } }
    public double TotalAmount { get { return totalAmount; } }
    public IReadOnlyList<string> Items { get { return items; } } // AsReadOnly is already unmodifiable

    // rule 5: "with" method -- returns new object
    public Order WithTotalAmount(double newTotal)
    {
        return new Order(orderId, customerId, newTotal, items);
    }
}

public class Program
{
    static string FormatDouble(double v)
    {
        if (v == Math.Floor(v))
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString(CultureInfo.InvariantCulture);
    }

    public static void Main(string[] args)
    {
        Order order = new Order("O-1", "C-1", 250.0, new List<string> { "Laptop", "Mouse" });
        Order updated = order.WithTotalAmount(199.0);
        Console.WriteLine(FormatDouble(order.TotalAmount));    // 250.0 -- unchanged
        Console.WriteLine(FormatDouble(updated.TotalAmount));  // 199.0
        Console.WriteLine("[" + string.Join(", ", order.Items) + "]");  // [Laptop, Mouse]
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	if v == math.Trunc(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type Order struct { // rule 1: unexported fields, no way to change them from outside
	orderID     string // rule 2: private fields
	customerID  string
	totalAmount float64
	items       []string
}

func NewOrder(orderID, customerID string, totalAmount float64, items []string) Order {
	copied := make([]string, len(items))
	copy(copied, items) // rule 4: defensive copy on the way IN
	return Order{orderID: orderID, customerID: customerID, totalAmount: totalAmount, items: copied}
}

// rule 3: no setters anywhere

func (o Order) OrderID() string { return o.orderID }

func (o Order) CustomerID() string { return o.customerID }

func (o Order) TotalAmount() float64 { return o.totalAmount }

func (o Order) Items() []string {
	copied := make([]string, len(o.items))
	copy(copied, o.items)
	return copied
}

// rule 5: "with" method -- returns new object
func (o Order) WithTotalAmount(newTotal float64) Order {
	return NewOrder(o.orderID, o.customerID, newTotal, o.items)
}

func main() {
	order := NewOrder("O-1", "C-1", 250.0, []string{"Laptop", "Mouse"})
	updated := order.WithTotalAmount(199.0)
	fmt.Println(formatDouble(order.TotalAmount()))             // 250.0 -- unchanged
	fmt.Println(formatDouble(updated.TotalAmount()))           // 199.0
	fmt.Println("[" + strings.Join(order.Items(), ", ") + "]") // [Laptop, Mouse]
}
```

**Note: **The concept of immutability is not specific to Java. Most modern languages support it in some form. In C++, immutability is achieved using`const`, private members, and by avoiding setters. In Python, frozen dataclasses and read-only attributes are commonly used. Languages such as Kotlin and C# provide built-in support through data classes and records. Regardless of the language, the core idea remains the same: **once an object is created, its state should not change; any update should create a new object instead of modifying the existing one.**

## 4. The Defensive Copy Rule

This is the rule most developers forget. Even if your fields are `private final`, if one of them is a mutable object (like a `List`, `Date`, or array), someone outside can still mutate your "**immutable**" class through the reference they passed in or the reference you hand back.

### 1. The attack from the outside: constructor

**BROKEN**: THE CALLER MUTATES THE LIST AFTER CONSTRUCTION

**javascript**

```javascript
List<String> items = new ArrayList<>(List.of("Laptop", "Mouse"));

Order order = new Order("O-1", items);  // Order stores this reference

items.add("FREE iPhone");               // ← caller mutates the list!

// order.getItems() now contains "FREE iPhone" — immutability broken
```

**python**

```python
class BrokenOrder:
    def __init__(self, order_id, items):
        self.order_id = order_id
        self.items = items  # BROKEN: stores the caller's reference directly


if __name__ == "__main__":
    items = ["Laptop", "Mouse"]

    order = BrokenOrder("O-1", items)  # Order stores this reference

    items.append("FREE iPhone")  # caller mutates the list!

    print("[" + ", ".join(order.items) + "]")  # contains "FREE iPhone" -- immutability broken
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.List<String> items = new java.util.ArrayList<>(java.util.List.of("Laptop", "Mouse"));

        BrokenOrder order = new BrokenOrder("O-1", items);  // Order stores this reference

        items.add("FREE iPhone");               // caller mutates the list!

        System.out.println(order.getItems());   // contains "FREE iPhone" -- immutability broken
    }
}

class BrokenOrder {
    private final String orderId;
    private final java.util.List<String> items;

    public BrokenOrder(String orderId, java.util.List<String> items) {
        this.orderId = orderId;
        this.items = items;  // BROKEN: stores the caller's reference directly
    }

    public java.util.List<String> getItems() { return items; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

std::string formatList(const std::vector<std::string>& items) {
    std::string out = "[";
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) {
            out += ", ";
        }
        out += items[i];
    }
    return out + "]";
}

class BrokenOrder {
public:
    BrokenOrder(std::string orderId, std::vector<std::string>& items)
        : orderId_(std::move(orderId)), items_(items) {}  // BROKEN: stores a reference

    const std::vector<std::string>& getItems() const { return items_; }

private:
    std::string orderId_;
    std::vector<std::string>& items_;
};

int main() {
    std::vector<std::string> items = {"Laptop", "Mouse"};

    BrokenOrder order("O-1", items);  // Order stores this reference

    items.push_back("FREE iPhone");   // caller mutates the vector!

    std::cout << formatList(order.getItems()) << std::endl;  // includes "FREE iPhone" -- immutability broken
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class BrokenOrder
{
    private readonly string orderId;
    private readonly List<string> items;

    public BrokenOrder(string orderId, List<string> items)
    {
        this.orderId = orderId;
        this.items = items;  // BROKEN: stores the caller's reference directly
    }

    public List<string> GetItems() { return items; }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<string> items = new List<string> { "Laptop", "Mouse" };

        BrokenOrder order = new BrokenOrder("O-1", items);  // Order stores this reference

        items.Add("FREE iPhone");               // caller mutates the list!

        Console.WriteLine("[" + string.Join(", ", order.GetItems()) + "]");  // contains "FREE iPhone" -- immutability broken
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type BrokenOrder struct {
	orderID string
	items   *[]string
}

func NewBrokenOrder(orderID string, items *[]string) *BrokenOrder {
	return &BrokenOrder{orderID: orderID, items: items} // BROKEN: stores the caller's reference directly
}

func (o *BrokenOrder) GetItems() []string { return *o.items }

func main() {
	items := []string{"Laptop", "Mouse"}

	order := NewBrokenOrder("O-1", &items) // Order stores this reference

	items = append(items, "FREE iPhone") // caller mutates the list!

	fmt.Println("[" + strings.Join(order.GetItems(), ", ") + "]") // contains "FREE iPhone" -- immutability broken
}
```

**FIX**: COPY ON THE WAY IN

**javascript**

```javascript
this.items = List.copyOf(items);  // unmodifiable snapshot taken at construction

// caller's list can change freely — Order is unaffected
```

**python**

```python
class FixedOrder:
    def __init__(self, order_id, items):
        self.order_id = order_id
        self.items = tuple(items)  # unmodifiable snapshot taken at construction


if __name__ == "__main__":
    items = ["Laptop", "Mouse"]

    order = FixedOrder("O-1", items)

    items.append("FREE iPhone")  # caller's list can change freely -- Order is unaffected

    print("[" + ", ".join(order.items) + "]")  # [Laptop, Mouse] -- unaffected
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.List<String> items = new java.util.ArrayList<>(java.util.List.of("Laptop", "Mouse"));

        FixedOrder order = new FixedOrder("O-1", items);

        items.add("FREE iPhone");  // caller's list can change freely -- Order is unaffected

        System.out.println(order.getItems());  // [Laptop, Mouse] -- unaffected
    }
}

class FixedOrder {
    private final String orderId;
    private final java.util.List<String> items;

    public FixedOrder(String orderId, java.util.List<String> items) {
        this.orderId = orderId;
        this.items = java.util.List.copyOf(items);  // unmodifiable snapshot taken at construction
    }

    public java.util.List<String> getItems() { return items; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

std::string formatList(const std::vector<std::string>& items) {
    std::string out = "[";
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) {
            out += ", ";
        }
        out += items[i];
    }
    return out + "]";
}

class FixedOrder {
public:
    FixedOrder(std::string orderId, const std::vector<std::string>& items)
        : orderId_(std::move(orderId)), items_(items) {}  // copy taken at construction

    const std::vector<std::string>& getItems() const { return items_; }

private:
    std::string orderId_;
    const std::vector<std::string> items_;
};

int main() {
    std::vector<std::string> items = {"Laptop", "Mouse"};

    FixedOrder order("O-1", items);

    items.push_back("FREE iPhone");  // caller's vector can change freely -- Order is unaffected

    std::cout << formatList(order.getItems()) << std::endl;  // [Laptop, Mouse] -- unaffected
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class FixedOrder
{
    private readonly string orderId;
    private readonly IReadOnlyList<string> items;

    public FixedOrder(string orderId, List<string> items)
    {
        this.orderId = orderId;
        this.items = new List<string>(items).AsReadOnly();  // unmodifiable snapshot taken at construction
    }

    public IReadOnlyList<string> GetItems() { return items; }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<string> items = new List<string> { "Laptop", "Mouse" };

        FixedOrder order = new FixedOrder("O-1", items);

        items.Add("FREE iPhone");  // caller's list can change freely -- Order is unaffected

        Console.WriteLine("[" + string.Join(", ", order.GetItems()) + "]");  // [Laptop, Mouse] -- unaffected
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type FixedOrder struct {
	orderID string
	items   []string
}

func NewFixedOrder(orderID string, items []string) *FixedOrder {
	snapshot := make([]string, len(items))
	copy(snapshot, items) // unmodifiable snapshot taken at construction
	return &FixedOrder{orderID: orderID, items: snapshot}
}

func (o *FixedOrder) GetItems() []string {
	copied := make([]string, len(o.items))
	copy(copied, o.items)
	return copied
}

func main() {
	items := []string{"Laptop", "Mouse"}

	order := NewFixedOrder("O-1", items)

	items = append(items, "FREE iPhone") // caller's list can change freely -- Order is unaffected

	fmt.Println("[" + strings.Join(order.GetItems(), ", ") + "]") // [Laptop, Mouse] -- unaffected
}
```

---

### 2. The attack from the outside: getter

**BROKEN**: GETTER RETURNS THE INTERNAL REFERENCE

**javascript**

```javascript
List<String> stolen = order.getItems();  // caller gets direct reference

stolen.add("FREE iPhone");               // ← mutates the internal list!
```

**python**

```python
class LeakyOrder:
    def __init__(self, items):
        self.items_internal = list(items)

    def get_items(self):
        return self.items_internal  # BROKEN: returns internal reference


if __name__ == "__main__":
    order = LeakyOrder(["Laptop", "Mouse"])

    stolen = order.get_items()  # caller gets direct reference

    stolen.append("FREE iPhone")  # mutates the internal list!

    print("[" + ", ".join(order.get_items()) + "]")  # contains "FREE iPhone" -- broken
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        LeakyOrder order = new LeakyOrder(java.util.List.of("Laptop", "Mouse"));

        java.util.List<String> stolen = order.getItems();  // caller gets direct reference

        stolen.add("FREE iPhone");               // mutates the internal list!

        System.out.println(order.getItems());    // contains "FREE iPhone" -- broken
    }
}

class LeakyOrder {
    private final java.util.List<String> items;

    public LeakyOrder(java.util.List<String> items) {
        this.items = new java.util.ArrayList<>(items);
    }

    public java.util.List<String> getItems() { return items; }  // BROKEN: returns internal reference
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

std::string formatList(const std::vector<std::string>& items) {
    std::string out = "[";
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) {
            out += ", ";
        }
        out += items[i];
    }
    return out + "]";
}

class LeakyOrder {
public:
    explicit LeakyOrder(std::vector<std::string> items) : items_(std::move(items)) {}

    std::vector<std::string>& getItems() { return items_; }  // BROKEN: returns internal reference

private:
    std::vector<std::string> items_;
};

int main() {
    LeakyOrder order({"Laptop", "Mouse"});

    std::vector<std::string>& stolen = order.getItems();  // caller gets direct reference

    stolen.push_back("FREE iPhone");   // mutates the internal vector!

    std::cout << formatList(order.getItems()) << std::endl;  // includes "FREE iPhone" -- broken
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class LeakyOrder
{
    private readonly List<string> items;

    public LeakyOrder(List<string> items)
    {
        this.items = new List<string>(items);
    }

    public List<string> GetItems() { return items; }  // BROKEN: returns internal reference
}

public class Program
{
    public static void Main(string[] args)
    {
        LeakyOrder order = new LeakyOrder(new List<string> { "Laptop", "Mouse" });

        List<string> stolen = order.GetItems();  // caller gets direct reference

        stolen.Add("FREE iPhone");               // mutates the internal list!

        Console.WriteLine("[" + string.Join(", ", order.GetItems()) + "]");  // contains "FREE iPhone" -- broken
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type LeakyOrder struct {
	items []string
}

func NewLeakyOrder(items []string) *LeakyOrder {
	copied := make([]string, len(items))
	copy(copied, items)
	return &LeakyOrder{items: copied}
}

func (o *LeakyOrder) GetItems() *[]string { return &o.items } // BROKEN: returns internal reference

func main() {
	order := NewLeakyOrder([]string{"Laptop", "Mouse"})

	stolen := order.GetItems() // caller gets direct reference

	*stolen = append(*stolen, "FREE iPhone") // mutates the internal list!

	fmt.Println("[" + strings.Join(*order.GetItems(), ", ") + "]") // contains "FREE iPhone" -- broken
}
```

**FIX**: RETURN AN UNMODIFIABLE COPY FROM THE GETTER

**javascript**

```javascript
public List<String> getItems() {
    return List.copyOf(items);   // caller gets a snapshot, can't modify original
}
```

**python**

```python
class SafeOrder:
    def __init__(self, items):
        self._items = list(items)

    def get_items(self):
        return tuple(self._items)  # caller gets a snapshot, can't modify original


if __name__ == "__main__":
    order = SafeOrder(["Laptop", "Mouse"])

    copy = order.get_items()
    print("[" + ", ".join(copy) + "]")  # [Laptop, Mouse]

    try:
        copy.append("FREE iPhone")  # tuples have no append -- mutation blocked
    except AttributeError:
        print("Mutation blocked: getter returned an unmodifiable snapshot")

    print("[" + ", ".join(order.get_items()) + "]")  # still [Laptop, Mouse] -- untouched
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        SafeOrder order = new SafeOrder(java.util.List.of("Laptop", "Mouse"));

        java.util.List<String> copy = order.getItems();
        System.out.println(copy);  // [Laptop, Mouse]

        try {
            copy.add("FREE iPhone");  // caller gets a snapshot, can't modify original
        } catch (UnsupportedOperationException e) {
            System.out.println("Mutation blocked: getter returned an unmodifiable snapshot");
        }

        System.out.println(order.getItems());  // still [Laptop, Mouse] -- untouched
    }
}

class SafeOrder {
    private final java.util.List<String> items;

    public SafeOrder(java.util.List<String> items) {
        this.items = new java.util.ArrayList<>(items);
    }

    public java.util.List<String> getItems() {
        return java.util.List.copyOf(items);   // caller gets a snapshot, can't modify original
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

class UnmodifiableList {
public:
    explicit UnmodifiableList(std::vector<std::string> items) : items_(std::move(items)) {}

    void add(const std::string&) {
        throw std::logic_error("unsupported operation");
    }

    std::string toString() const {
        std::string out = "[";
        for (size_t i = 0; i < items_.size(); i++) {
            if (i > 0) {
                out += ", ";
            }
            out += items_[i];
        }
        return out + "]";
    }

private:
    const std::vector<std::string> items_;
};

class SafeOrder {
public:
    explicit SafeOrder(std::vector<std::string> items) : items_(std::move(items)) {}

    UnmodifiableList getItems() const {
        return UnmodifiableList(items_);   // caller gets a snapshot, can't modify original
    }

private:
    std::vector<std::string> items_;
};

int main() {
    SafeOrder order({"Laptop", "Mouse"});

    UnmodifiableList copy = order.getItems();
    std::cout << copy.toString() << std::endl;  // [Laptop, Mouse]

    try {
        copy.add("FREE iPhone");  // caller gets a snapshot, can't modify original
    } catch (const std::logic_error&) {
        std::cout << "Mutation blocked: getter returned an unmodifiable snapshot" << std::endl;
    }

    std::cout << order.getItems().toString() << std::endl;  // still [Laptop, Mouse] -- untouched
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class SafeOrder
{
    private readonly List<string> items;

    public SafeOrder(List<string> items)
    {
        this.items = new List<string>(items);
    }

    public IList<string> GetItems()
    {
        return new List<string>(items).AsReadOnly();   // caller gets a snapshot, can't modify original
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        SafeOrder order = new SafeOrder(new List<string> { "Laptop", "Mouse" });

        IList<string> copy = order.GetItems();
        Console.WriteLine("[" + string.Join(", ", copy) + "]");  // [Laptop, Mouse]

        try
        {
            copy.Add("FREE iPhone");  // caller gets a snapshot, can't modify original
        }
        catch (NotSupportedException)
        {
            Console.WriteLine("Mutation blocked: getter returned an unmodifiable snapshot");
        }

        Console.WriteLine("[" + string.Join(", ", order.GetItems()) + "]");  // still [Laptop, Mouse] -- untouched
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strings"
)

type UnmodifiableList struct {
	items []string
}

func (l UnmodifiableList) Add(item string) error {
	return errors.New("unsupported operation")
}

func (l UnmodifiableList) String() string {
	return "[" + strings.Join(l.items, ", ") + "]"
}

type SafeOrder struct {
	items []string
}

func NewSafeOrder(items []string) *SafeOrder {
	copied := make([]string, len(items))
	copy(copied, items)
	return &SafeOrder{items: copied}
}

func (o *SafeOrder) GetItems() UnmodifiableList {
	snapshot := make([]string, len(o.items))
	copy(snapshot, o.items)
	return UnmodifiableList{items: snapshot} // caller gets a snapshot, can't modify original
}

func main() {
	order := NewSafeOrder([]string{"Laptop", "Mouse"})

	snapshot := order.GetItems()
	fmt.Println(snapshot) // [Laptop, Mouse]

	if err := snapshot.Add("FREE iPhone"); err != nil { // caller gets a snapshot, can't modify original
		fmt.Println("Mutation blocked: getter returned an unmodifiable snapshot")
	}

	fmt.Println(order.GetItems()) // still [Laptop, Mouse] -- untouched
}
```

#### 1. Defensive Copy on Input

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/cefb765b-3488-4bc2-a80a-f278de319426.png

When a list is passed to an immutable class, `List.copyOf()` creates a separate copy before storing it. This ensures that changes made to the caller's original list do not affect the object's internal data.

#### 2. Defensive Copy on Output

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/07431a50-18f1-4ea5-9340-c9143fbe7dbf.png

When the list is returned through a getter, `List.copyOf()` returns a safe copy instead of the actual internal list. This prevents external code from modifying the object's internal state and preserves immutability.

![image.png](../images/immutability/c07bb4a9-88e5-40e9-b6ed-d77553e24041.png)

> **Note**
> 
> **NOTE ON DATE**
> 
> `java.util.Date` is mutable. If your immutable class has a 
> 
> `Date` field, always copy it:** `this.createdAt = new Date(date.getTime())` on the way in, and return `new Date(createdAt.getTime())` from the getter. 
> 
> Better yet use `java.time.LocalDate` or `Instant`, which are already immutable.

---

## 5. Why Immutability Matters

Immutability is not just style it solves real, concrete problems that mutable state creates.

### 1. Thread safety for free

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/58c175be-d06a-4dbd-9123-1390d069dc13.png

In a multithreaded** system, two threads reading or writing the same mutable object at the same time can corrupt data. You need locks, synchronisation, careful coordination.

With an **immutable object, **there's nothing to synchronise the object never changes, so two threads reading it simultaneously always get the correct value.

### 2. Safe sharing across the codebase

You can pass an immutable object anywhere to a method, a thread, a cache, an API response and never worry that the receiver will mutate it out from under you. The object you passed in is the same object when you look at it again later.

### 3. Easy to cache and reuse

Since immutable objects never change, it's safe to cache them indefinitely. The Java String pool does exactly this identical string literals are stored once and shared, because no caller can mutate the shared copy.

### 4. Simpler to reason about

When debugging, you never need to ask "**who changed this value and when?**" An immutable object's value is set at construction and is the same everywhere, for the object's whole life. That's one entire class of bugs that simply doesn't exist.

1. No Defensive Programming: **With immutable objects, you never have to worry about a caller modifying the data after passing it to your method. Since the object's state cannot change, inputs remain safe and predictable.
2. Natural Value Equality: **With immutable objects, equality depends on the values stored inside the object rather than its memory location. Two objects containing the same data are naturally considered equal, making comparisons simple and reliable.
3. Safe as HashMap Keys: **With immutable objects, the hash code remains constant because the object's state never changes. This makes them ideal HashMap keys, eliminating the risk of keys becoming lost after insertion.
4. Works Well with Streams and Lambdas: **With immutable objects, every transformation creates a new object instead of modifying an existing one. This fits naturally with streams and functional programming, resulting in cleaner and less error-prone code.

---

## 6. Immutability in the JDK

Java's standard library is full of immutable classes. Recognising them helps you understand why they work the way they do.

![image.png](../images/immutability/b552dd55-c3af-48d7-bc9c-3cb2d738d12d.png)

**String** is the best example

**javascript**

```javascript
String name = "alice";

String upper = name.toUpperCase();   // returns NEW String — "ALICE"

System.out.println(name);            // still "alice" — completely untouched
```

**python**

```python
if __name__ == "__main__":
    name = "alice"

    upper = name.upper()  # returns NEW string -- "ALICE"

    print(name)   # still "alice" -- completely untouched
    print(upper)  # "ALICE"
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String name = "alice";

        String upper = name.toUpperCase();   // returns NEW String -- "ALICE"

        System.out.println(name);            // still "alice" -- completely untouched
        System.out.println(upper);            // "ALICE"
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <algorithm>
#include <cctype>

std::string toUpper(const std::string& s) {
    std::string result = s;  // work on a copy -- original untouched
    std::transform(result.begin(), result.end(), result.begin(),
                   [](unsigned char c) { return std::toupper(c); });
    return result;
}

int main() {
    std::string name = "alice";

    std::string upper = toUpper(name);  // returns a NEW string -- "ALICE"

    std::cout << name << std::endl;    // still "alice" -- completely untouched
    std::cout << upper << std::endl;   // "ALICE"
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        string name = "alice";

        string upper = name.ToUpper();   // returns NEW String -- "ALICE"

        Console.WriteLine(name);            // still "alice" -- completely untouched
        Console.WriteLine(upper);           // "ALICE"
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func main() {
	name := "alice"

	upper := strings.ToUpper(name) // returns NEW String -- "ALICE"

	fmt.Println(name)  // still "alice" -- completely untouched
	fmt.Println(upper) // "ALICE"
}
```

Every String method that looks like it "**changes**" the string`toUpperCase()`,`replace()`,`trim()`,`substring(` actually returns a brand new String.

The original is never touched. This is the immutable pattern in action.

**javascript**

```javascript
LocalDate today = LocalDate.of(2024, 1, 15);

LocalDate tomorrow = today.plusDays(1);   // new object

System.out.println(today);               // 2024-01-15 — unchanged

System.out.println(tomorrow);            // 2024-01-16
```

**python**

```python
from datetime import date, timedelta

if __name__ == "__main__":
    today = date(2024, 1, 15)

    tomorrow = today + timedelta(days=1)  # new object

    print(today)     # 2024-01-15 -- unchanged
    print(tomorrow)   # 2024-01-16
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.time.LocalDate today = java.time.LocalDate.of(2024, 1, 15);

        java.time.LocalDate tomorrow = today.plusDays(1);   // new object

        System.out.println(today);               // 2024-01-15 -- unchanged
        System.out.println(tomorrow);             // 2024-01-16
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

class Date {
public:
    Date(int year, int month, int day) : year_(year), month_(month), day_(day) {}

    Date plusDays(int n) const {
        // simplified for this demo: assumes no month/year rollover
        return Date(year_, month_, day_ + n);
    }

    int year() const { return year_; }
    int month() const { return month_; }
    int day() const { return day_; }

    std::string toString() const {
        std::ostringstream os;
        os << year_ << "-" << std::setw(2) << std::setfill('0') << month_
           << "-" << std::setw(2) << std::setfill('0') << day_;
        return os.str();
    }

private:
    const int year_;
    const int month_;
    const int day_;
};

int main() {
    Date today(2024, 1, 15);

    Date tomorrow = today.plusDays(1);   // new object

    std::cout << today.toString() << std::endl;      // 2024-01-15 -- unchanged
    std::cout << tomorrow.toString() << std::endl;   // 2024-01-16
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        DateTime today = new DateTime(2024, 1, 15);

        DateTime tomorrow = today.AddDays(1);   // new object

        Console.WriteLine(today.ToString("yyyy-MM-dd"));      // 2024-01-15 -- unchanged
        Console.WriteLine(tomorrow.ToString("yyyy-MM-dd"));   // 2024-01-16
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

func main() {
	today := time.Date(2024, time.January, 15, 0, 0, 0, 0, time.UTC)

	tomorrow := today.AddDate(0, 0, 1) // new object

	fmt.Println(today.Format("2006-01-02"))    // 2024-01-15 -- unchanged
	fmt.Println(tomorrow.Format("2006-01-02")) // 2024-01-16
}
```

---

## 7. Immutability in System Design (HLD)

Immutability isn't just an OOP concept it shows up at the architecture level too, and for the same reasons: safety, predictability, and no accidental mutation.

#### 1. Immutable messages in event-driven systems

In a system using Kafka, SQS, or any event queue, messages should be **immutable events**. Once an `OrderPlaced` event is published, it should never change. Consumers read the event, process it, and publish their own new events. Nobody mutates the original.

**ANALOGY: A COURT TRANSCRIPT**

In a courtroom, everything said is transcribed and sealed. Nobody can go back and edit what was said. If a correction is needed, a new entry is added: "**Witness corrects previous statement.**" The original is immutable. Event logs work the same way.

![image.png](../images/immutability/542ecae4-9b47-479e-bf14-193903e6f8fe.png)

This diagram shows how **immutability is applied to events in a distributed system**.

The **Order Service** creates an order and publishes an **OrderPlaced Event**. Once this event is published, it becomes a permanent record of what happened at that moment. The event is never edited, updated, or deleted.

Multiple services, such as the **Payment Service** and **Inventory Service**, consume the same event independently. Each service reads the event and performs its own work, but none of them can modify the original event.

This approach ensures that the event is **published once and read by many services**. Since every consumer sees exactly the same data, the system remains consistent and predictable.

If new information needs to be communicated later, the system does not update the existing event. Instead, it publishes a **new event** (for example, PaymentCompleted or InventoryReserved), preserving the original event forever.

### Why This Is Useful

- Consistency:** Every service sees the exact same version of the event.
- Auditability:** The original event acts as a permanent historical record of what happened.
- Reliability:** Services cannot accidentally change data that other services depend on.
- Scalability:** Many consumers can process the same event simultaneously without interfering with each other.

#### 2. Append-only / immutable logs

Event sourcing, audit logs, and database write-ahead logs (WAL) are all built on immutability. Records are only ever appended never modified in place. The log is the source of truth.

Current state is derived by replaying the log. This gives you full history, easy debugging, and safe concurrent reads.

![image.png](../images/immutability/45cf3fa0-3b2a-4236-8032-c999a8fcc658.png)

---

## 8. Downsides and When Not to Use It

Immutability is powerful but not free. There are real costs and real cases where it's the wrong tool.

**Object Churn: **With immutable objects, every update creates a new object instead of modifying the existing one. For frequently changing data, this can result in thousands of short-lived objects being created, increasing allocation and garbage collection overhead.

**Memory Pressure:** With large objects that change frequently, creating a new copy for every update can consume significant memory and CPU resources. In such cases, carefully managed mutable state is often more efficient.

**Not Ideal for Accumulated State: **Some objects are naturally designed to grow over time, such as shopping carts, buffers, or collections that continuously receive new data. Making these immutable can lead to unnecessary object creation and reduced performance.

**Not Ideal for Lifecycle-Based Entities: **Objects whose state naturally changes throughout their lifetime, such as users, orders, or subscriptions, are often better represented as mutable objects with controlled updates through well-defined methods.

### The builder pattern

When you need to construct a complex immutable object step by step (without a massive constructor), use a **builder**. The builder is mutable while you're assembling the final `.build()`produces the immutable result.

**javascript**

```javascript
public final class Config {
    private final String host;
    private final int    port;
    private final int    timeout;

    private Config(Builder b) {
        this.host    = b.host;
        this.port    = b.port;
        this.timeout = b.timeout;
    }

    public static class Builder {
        private String host    = "localhost";
        private int    port    = 8080;
        private int    timeout = 30;

        public Builder host(String h)    { this.host = h;    return this; }
        public Builder port(int p)       { this.port = p;    return this; }
        public Builder timeout(int t)    { this.timeout = t; return this; }
        public Config build()            { return new Config(this); }
    }
}

Config cfg = new Config.Builder()
    .host("api.example.com")
    .port(443)
    .timeout(60)
    .build();  // cfg is now fully immutable
```

**python**

```python
class Config:
    def __init__(self, builder):
        self._host = builder.host
        self._port = builder.port
        self._timeout = builder.timeout

    @property
    def host(self):
        return self._host

    @property
    def port(self):
        return self._port

    @property
    def timeout(self):
        return self._timeout

    class Builder:
        def __init__(self):
            self.host = "localhost"
            self.port = 8080
            self.timeout = 30

        def with_host(self, h):
            self.host = h
            return self

        def with_port(self, p):
            self.port = p
            return self

        def with_timeout(self, t):
            self.timeout = t
            return self

        def build(self):
            return Config(self)


if __name__ == "__main__":
    cfg = (
        Config.Builder()
        .with_host("api.example.com")
        .with_port(443)
        .with_timeout(60)
        .build()
    )  # cfg is now fully immutable

    print(f"{cfg.host}:{cfg.port} timeout={cfg.timeout}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Config cfg = new Config.Builder()
            .host("api.example.com")
            .port(443)
            .timeout(60)
            .build();  // cfg is now fully immutable

        System.out.println(cfg.getHost() + ":" + cfg.getPort() + " timeout=" + cfg.getTimeout());
    }
}

final class Config {
    private final String host;
    private final int    port;
    private final int    timeout;

    private Config(Builder b) {
        this.host    = b.host;
        this.port    = b.port;
        this.timeout = b.timeout;
    }

    public String getHost() { return host; }
    public int getPort() { return port; }
    public int getTimeout() { return timeout; }

    public static class Builder {
        private String host    = "localhost";
        private int    port    = 8080;
        private int    timeout = 30;

        public Builder host(String h)    { this.host = h;    return this; }
        public Builder port(int p)       { this.port = p;    return this; }
        public Builder timeout(int t)    { this.timeout = t; return this; }
        public Config build()            { return new Config(this); }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Config {
public:
    class Builder {
    public:
        Builder& host(const std::string& h) { host_ = h; return *this; }
        Builder& port(int p) { port_ = p; return *this; }
        Builder& timeout(int t) { timeout_ = t; return *this; }
        Config build() const { return Config(host_, port_, timeout_); }

    private:
        std::string host_ = "localhost";
        int port_ = 8080;
        int timeout_ = 30;
    };

    const std::string& getHost() const { return host_; }
    int getPort() const { return port_; }
    int getTimeout() const { return timeout_; }

private:
    Config(std::string host, int port, int timeout)
        : host_(std::move(host)), port_(port), timeout_(timeout) {}

    const std::string host_;
    const int port_;
    const int timeout_;
};

int main() {
    Config cfg = Config::Builder()
        .host("api.example.com")
        .port(443)
        .timeout(60)
        .build();  // cfg is now fully immutable

    std::cout << cfg.getHost() << ":" << cfg.getPort()
              << " timeout=" << cfg.getTimeout() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public sealed class Config
{
    private readonly string host;
    private readonly int port;
    private readonly int timeout;

    private Config(Builder b)
    {
        this.host = b.host;
        this.port = b.port;
        this.timeout = b.timeout;
    }

    public string GetHost() { return host; }
    public int GetPort() { return port; }
    public int GetTimeout() { return timeout; }

    public class Builder
    {
        internal string host = "localhost";
        internal int port = 8080;
        internal int timeout = 30;

        public Builder Host(string h) { this.host = h; return this; }
        public Builder Port(int p) { this.port = p; return this; }
        public Builder Timeout(int t) { this.timeout = t; return this; }
        public Config Build() { return new Config(this); }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Config cfg = new Config.Builder()
            .Host("api.example.com")
            .Port(443)
            .Timeout(60)
            .Build();  // cfg is now fully immutable

        Console.WriteLine(cfg.GetHost() + ":" + cfg.GetPort() + " timeout=" + cfg.GetTimeout());
    }
}
```

**go**

```go
package main

import "fmt"

type Config struct {
	host    string
	port    int
	timeout int
}

func newConfig(b *ConfigBuilder) Config {
	return Config{host: b.host, port: b.port, timeout: b.timeout}
}

func (c Config) GetHost() string { return c.host }

func (c Config) GetPort() int { return c.port }

func (c Config) GetTimeout() int { return c.timeout }

type ConfigBuilder struct {
	host    string
	port    int
	timeout int
}

func NewConfigBuilder() *ConfigBuilder {
	return &ConfigBuilder{host: "localhost", port: 8080, timeout: 30}
}

func (b *ConfigBuilder) Host(h string) *ConfigBuilder { b.host = h; return b }

func (b *ConfigBuilder) Port(p int) *ConfigBuilder { b.port = p; return b }

func (b *ConfigBuilder) Timeout(t int) *ConfigBuilder { b.timeout = t; return b }

func (b *ConfigBuilder) Build() Config { return newConfig(b) }

func main() {
	cfg := NewConfigBuilder().
		Host("api.example.com").
		Port(443).
		Timeout(60).
		Build() // cfg is now fully immutable

	fmt.Printf("%s:%d timeout=%d\n", cfg.GetHost(), cfg.GetPort(), cfg.GetTimeout())
}
```

Java 16+`record`types give you immutability for free. Declare`public record Money(String currency, double amount) {}`and Java auto-generates a constructor, getters,`equals()`,`hashCode()`, and`toString()` all immutable by default.

**javascript**

```javascript
// Java 16+ record — immutable by default, no boilerplate
public record Money(String currency, double amount) {}

Money price = new Money("USD", 100.0);

Money discounted = new Money(price.currency(), price.amount() - 10);

System.out.println(price);  // Money[currency=USD, amount=100.0] — untouched
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Money:
    currency: str
    amount: float

    def __str__(self):
        return f"Money[currency={self.currency}, amount={self.amount}]"


if __name__ == "__main__":
    price = Money("USD", 100.0)

    discounted = Money(price.currency, price.amount - 10)

    print(price)       # Money[currency=USD, amount=100.0] -- untouched
    print(discounted)  # Money[currency=USD, amount=90.0]
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money price = new Money("USD", 100.0);

        Money discounted = new Money(price.currency(), price.amount() - 10);

        System.out.println(price);       // Money[currency=USD, amount=100.0] -- untouched
        System.out.println(discounted);  // Money[currency=USD, amount=90.0]
    }
}

final class Money {
    private final String currency;
    private final double amount;

    Money(String currency, double amount) {
        this.currency = currency;
        this.amount = amount;
    }

    public String currency() { return currency; }
    public double amount() { return amount; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Money)) return false;
        Money other = (Money) o;
        return currency.equals(other.currency) && Double.compare(amount, other.amount) == 0;
    }

    @Override
    public int hashCode() { return java.util.Objects.hash(currency, amount); }

    @Override
    public String toString() { return "Money[currency=" + currency + ", amount=" + amount + "]"; }
}
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

std::string formatDouble(double v) {
    std::ostringstream os;
    if (v == std::floor(v)) {
        os << std::fixed << std::setprecision(1) << v;
    } else {
        os << v;
    }
    return os.str();
}

struct Money {  // aggregate value type -- immutable by convention (const members)
    const std::string currency;
    const double amount;
};

std::ostream& operator<<(std::ostream& os, const Money& m) {
    return os << "Money[currency=" << m.currency << ", amount=" << formatDouble(m.amount) << "]";
}

int main() {
    Money price{"USD", 100.0};

    Money discounted{price.currency, price.amount - 10};

    std::cout << price << std::endl;       // Money[currency=USD, amount=100.0] -- untouched
    std::cout << discounted << std::endl;  // Money[currency=USD, amount=90.0]
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public sealed class Money
{
    private readonly string currency;
    private readonly double amount;

    public Money(string currency, double amount)
    {
        this.currency = currency;
        this.amount = amount;
    }

    public string Currency { get { return currency; } }
    public double Amount { get { return amount; } }

    public override bool Equals(object obj)
    {
        Money other = obj as Money;
        if (other == null) return false;
        return currency == other.currency && amount.Equals(other.amount);
    }

    public override int GetHashCode()
    {
        return currency.GetHashCode() * 31 + amount.GetHashCode();
    }

    public override string ToString()
    {
        string text = amount == Math.Floor(amount)
            ? amount.ToString("0.0", CultureInfo.InvariantCulture)
            : amount.ToString(CultureInfo.InvariantCulture);
        return "Money[currency=" + currency + ", amount=" + text + "]";
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Money price = new Money("USD", 100.0);

        Money discounted = new Money(price.Currency, price.Amount - 10);

        Console.WriteLine(price);       // Money[currency=USD, amount=100.0] -- untouched
        Console.WriteLine(discounted);  // Money[currency=USD, amount=90.0]
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(v float64) string {
	if v == math.Trunc(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type Money struct {
	currency string
	amount   float64
}

func NewMoney(currency string, amount float64) Money {
	return Money{currency: currency, amount: amount}
}

func (m Money) Currency() string { return m.currency }

func (m Money) Amount() float64 { return m.amount }

func (m Money) String() string {
	return "Money[currency=" + m.currency + ", amount=" + formatDouble(m.amount) + "]"
}

func main() {
	price := NewMoney("USD", 100.0)

	discounted := NewMoney(price.Currency(), price.Amount()-10)

	fmt.Println(price)      // Money[currency=USD, amount=100.0] -- untouched
	fmt.Println(discounted) // Money[currency=USD, amount=90.0]
}
```

---

## 9. Summary

- ****An immutable object's **state is set at construction and never changes. Any "modification" returns a new object.
- **Five rules: `final` class, `private final` fields, no setters, defensive copies for mutable fields, "**with**" methods that return new objects.
- **Defensive copies are the most missed step. Copy mutable objects on the way in (constructor) AND on the way out (getter).
- **Thread safety for free multiple threads can read an immutable object simultaneously with zero synchronisation needed.
- **Safe to share, safe to cache, safe as HashMap keys because the value never changes underneath you.
- **The JDK is full of immutable classes: `String`, `Integer`, `LocalDate`, `BigDecimal`, `List.of()`.
- ****In HLD: **immutable events (Kafka), append-only logs (event sourcing), and CDN-cached responses all apply the same idea at architecture scale.
- **Use the builder pattern when constructing complex immutable objects step by step. Use Java `record`s for simple value objects with zero boilerplate.
- **Not always the right tool mutable state is better for entity objects with a lifecycle, accumulators, and high-frequency state updates.
