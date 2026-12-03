# Domain Models

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/domain-models

A domain model is the code representation of how your business actually works the real-world concepts, rules, and relationships that matter to the people using your system. Get the domain model right and everything else becomes easier. Get it wrong and you spend years fighting your own code.

---

## 1. What is a Domain Model?

The **domain** is the real-world subject area your software works in banking, e-commerce, healthcare, logistics. The **domain model** is the structured representation of that world in code: the objects, their properties, their relationships, and the rules governing them.

It's not about how data is stored. It's not about what an API endpoint looks like. It's purely about capturing the meaning* of your business in code.

> **Note**
> 
> **ANALOGY: ARCHITECTURAL BLUEPRINTS**
> 
> An architect doesn't start by thinking about what materials are available or how much things cost. They start by understanding what the building needs to *do* how people move through it, what each room is for, how spaces relate to each other. 
> 
> The blueprint captures the intent. The domain model is that blueprint for your software the intent, before any implementation detail enters the picture.

---

![image.png](../images/domain-models/1780727527188-680660289.png)

This diagram illustrates a **Domain Model**, which is the core business representation used in **Domain-Driven Design (DDD)**.

> The **gray circle in the center (Domain Model)** represents the business domain and contains all the important business concepts and rules of the application. Instead of thinking about databases, APIs, or infrastructure, the focus is on modeling real-world business entities and their relationships.

The **Customer** entity represents a user of the system and is connected to **Identity** and **Profile**, which store customer-specific information.

The **Order** entity represents a customer's order and contains important attributes such as **Items**, **Status**, and **Total**. These define what an order consists of and its current state.

The **Payment** entity handles payment-related information and is associated with concepts like **Money** and **Transaction**. This part of the model represents how payments are processed and tracked.

The **Shipping** entity manages delivery information and is connected to **Address** and **Delivery**, representing where and how an order is delivered.

The **Domain Events** section represents important business events that occur within the system. Events such as **OrderPlaced** and **PaymentReceived** capture significant business actions. These events can trigger workflows, notifications, or updates in other parts of the system.

The key idea of a Domain Model is that it captures the **business language and business rules** directly in code. Instead of having generic database tables and CRUD operations, the system is organized around real business concepts like Customer, Order, Payment, Shipping, and Domain Events.

> In simple terms, a **Domain Model is a blueprint of the business itself**, showing the main entities, their relationships, and the important events that occur within the business domain.

**ORIGIN: DOMAIN-DRIVEN DESIGN (DDD)**

Domain modelling comes from Eric Evans' book *Domain-Driven Design* (2003). **The core idea:** the domain model should be the heart of the system, and everything else the database, the UI, the API should be implementation details around it. The model should speak the same language as the business.

---

## 2. Domain Model vs Data Model vs DTO

These three things are often confused but serve completely different purposes. Mixing them up is one of the most common design mistakes.

![image.png](../images/domain-models/1780727527475-890731809.png)

ANALOGY: A HOSPITAL**

The domain model is the doctor's understanding of the patient symptoms, diagnosis, treatment plan, rules about what drugs interact.

The data model is the hospital's database schema patient records table, appointments table, prescriptions table.

The DTO is the printed discharge summary handed to the patient a trimmed, readable version of what they need to know. Three representations of the same reality, each designed for a different purpose.

---

## 3. Building Blocks of a Domain Model

DDD defines a set of standard building blocks for expressing domain models. Each one has a specific role and specific rules about how it behaves.

![image.png](../images/domain-models/1780727527887-111318390.png)

- Entity** is a business object with a unique identity that remains the same even if its data changes. Examples are Customer, Order, and Product.
- Value Object** has no identity and is defined only by its values. Examples are Address, Money, and Email.
- Aggregate** is a group of related objects managed as a single unit through one root object. For example, an Order and its OrderItems.
- Domain Service** contains business logic that doesn't belong to a single object. For example, a PricingService that calculates discounts.
- Domain Event** represents something important that happened in the system, such as OrderPlaced or PaymentReceived.
- Repository** is responsible for loading and saving domain objects while hiding database details from the business logic.

---

## 4. Entities in the Domain

An entity represents a **distinct thing that has identity** something you track over time because *which specific one* matters. It has a unique ID that never changes, even as its attributes do.

The critical question: does it matter *which specific one* it is, or just what it is? If it matters which specific one it's an entity.

> **Note**
> 
> **ANALOGY: A PARCEL IN A DELIVERY SYSTEM**
> 
> Two parcels can be identical in weight, size, and contents but they're going to different addresses. Which specific parcel matters enormously. Each parcel has a tracking ID, a history of locations, and a recipient. It is an entity. The weight printed on the label? That's just a value.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order first = new Order(new OrderId("ORD-1"), new CustomerId("CUST-7"), new Money(500, "INR"));
        Order sameId = new Order(new OrderId("ORD-1"), new CustomerId("CUST-9"), new Money(900, "INR"));
        System.out.println("Same order: " + first.equals(sameId));

        first.cancel();
        System.out.println("ORD-1 status: " + first.getStatus());

        Order second = new Order(new OrderId("ORD-2"), new CustomerId("CUST-7"), new Money(1200, "INR"));
        second.ship();
        try {
            second.cancel();
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }
        System.out.println("ORD-2 complete: " + second.isComplete());
        second.deliver();
        System.out.println("ORD-2 complete: " + second.isComplete());
    }
}

enum OrderStatus { PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

class OrderId {
    private final String value;

    public OrderId(String value) { this.value = value; }

    public String value() { return value; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof OrderId)) return false;
        return value.equals(((OrderId) o).value);
    }

    @Override public int hashCode() { return value.hashCode(); }
}

class CustomerId {
    private final String value;

    public CustomerId(String value) { this.value = value; }

    public String value() { return value; }
}

class Money {
    private final long amount;
    private final String currency;

    public Money(long amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    @Override public String toString() { return amount + " " + currency; }
}

class Order {
    private final OrderId  id;         // never changes
    private       OrderStatus status;   // changes through lifecycle
    private       CustomerId customerId;
    private       Money      total;     // Value Object inside Entity

    public Order(OrderId id, CustomerId customerId, Money total) {
        this.id = id;
        this.customerId = customerId;
        this.total = total;
        this.status = OrderStatus.PLACED;
    }

    // Business rules live here — not in a service
    public void cancel() {
        if (status == OrderStatus.SHIPPED)
            throw new DomainException("Cannot cancel a shipped order");
        this.status = OrderStatus.CANCELLED;
    }

    public void ship() {
        this.status = OrderStatus.SHIPPED;
    }

    public void deliver() {
        this.status = OrderStatus.DELIVERED;
    }

    public boolean isComplete() {
        return status == OrderStatus.DELIVERED;
    }

    public OrderStatus getStatus() {
        return status;
    }

    // Equality by ID — not by attributes
    @Override public boolean equals(Object o) {
        if (!(o instanceof Order)) return false;
        Order other = (Order) o;
        return id.equals(other.id);
    }

    @Override public int hashCode() {
        return id.hashCode();
    }
}
```

**python**

```python
from dataclasses import dataclass
from enum import Enum


class OrderStatus(Enum):
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    DELIVERED = "DELIVERED"
    CANCELLED = "CANCELLED"


class DomainException(Exception):
    pass


@dataclass(frozen=True)
class OrderId:
    value: str


@dataclass(frozen=True)
class CustomerId:
    value: str


@dataclass(frozen=True)
class Money:
    amount: int
    currency: str

    def __str__(self):
        return f"{self.amount} {self.currency}"


class Order:
    def __init__(self, order_id, customer_id, total):
        self._id = order_id
        self._status = OrderStatus.PLACED
        self._customer_id = customer_id
        self._total = total

    def cancel(self):
        if self._status == OrderStatus.SHIPPED:
            raise DomainException("Cannot cancel a shipped order")
        self._status = OrderStatus.CANCELLED

    def ship(self):
        self._status = OrderStatus.SHIPPED

    def deliver(self):
        self._status = OrderStatus.DELIVERED

    def is_complete(self):
        return self._status == OrderStatus.DELIVERED

    def get_status(self):
        return self._status

    def __eq__(self, other):
        if not isinstance(other, Order):
            return False
        return self._id == other._id

    def __hash__(self):
        return hash(self._id)


def flag(value):
    return "true" if value else "false"


def main():
    first = Order(OrderId("ORD-1"), CustomerId("CUST-7"), Money(500, "INR"))
    same_id = Order(OrderId("ORD-1"), CustomerId("CUST-9"), Money(900, "INR"))
    print("Same order: " + flag(first == same_id))

    first.cancel()
    print("ORD-1 status: " + first.get_status().name)

    second = Order(OrderId("ORD-2"), CustomerId("CUST-7"), Money(1200, "INR"))
    second.ship()
    try:
        second.cancel()
    except DomainException as e:
        print("Error: " + str(e))
    print("ORD-2 complete: " + flag(second.is_complete()))
    second.deliver()
    print("ORD-2 complete: " + flag(second.is_complete()))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

enum class OrderStatus { PLACED, SHIPPED, DELIVERED, CANCELLED };

string statusName(OrderStatus s) {
    switch (s) {
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::SHIPPED: return "SHIPPED";
        case OrderStatus::DELIVERED: return "DELIVERED";
        default: return "CANCELLED";
    }
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class OrderId {
private:
    string id;

public:
    explicit OrderId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
    bool operator==(const OrderId& other) const { return id == other.id; }
};

class CustomerId {
private:
    string id;

public:
    explicit CustomerId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
};

class Money {
private:
    long long amount;
    string currency;

public:
    Money(long long amount, string currency) : amount(amount), currency(std::move(currency)) {}
    string toString() const { return to_string(amount) + " " + currency; }
};

class Order {
private:
    const OrderId id;                  // never changes
    OrderStatus status;                // changes through lifecycle
    CustomerId customerId;
    Money total;                       // Value Object inside Entity

public:
    Order(OrderId id, CustomerId customerId, Money total)
        : id(std::move(id)), status(OrderStatus::PLACED), customerId(std::move(customerId)), total(std::move(total)) {}

    // Business rules live here — not in a service
    void cancel() {
        if (status == OrderStatus::SHIPPED)
            throw DomainException("Cannot cancel a shipped order");
        status = OrderStatus::CANCELLED;
    }

    void ship() {
        status = OrderStatus::SHIPPED;
    }

    void deliver() {
        status = OrderStatus::DELIVERED;
    }

    bool isComplete() const {
        return status == OrderStatus::DELIVERED;
    }

    OrderStatus getStatus() const {
        return status;
    }

    // Equality by ID — not by attributes
    bool operator==(const Order& other) const {
        return id == other.id;
    }
};

int main() {
    Order first(OrderId("ORD-1"), CustomerId("CUST-7"), Money(500, "INR"));
    Order sameId(OrderId("ORD-1"), CustomerId("CUST-9"), Money(900, "INR"));
    cout << boolalpha;
    cout << "Same order: " << (first == sameId) << endl;

    first.cancel();
    cout << "ORD-1 status: " << statusName(first.getStatus()) << endl;

    Order second(OrderId("ORD-2"), CustomerId("CUST-7"), Money(1200, "INR"));
    second.ship();
    try {
        second.cancel();
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }
    cout << "ORD-2 complete: " << second.isComplete() << endl;
    second.deliver();
    cout << "ORD-2 complete: " << second.isComplete() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

enum OrderStatus { PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

class OrderId
{
    private readonly string value;

    public OrderId(string value) { this.value = value; }

    public string Value { get { return value; } }

    public override bool Equals(object o)
    {
        OrderId other = o as OrderId;
        if (other == null) return false;
        return value == other.value;
    }

    public override int GetHashCode() { return value.GetHashCode(); }
}

class CustomerId
{
    private readonly string value;

    public CustomerId(string value) { this.value = value; }

    public string Value { get { return value; } }
}

class Money
{
    private readonly long amount;
    private readonly string currency;

    public Money(long amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public override string ToString() { return amount + " " + currency; }
}

class Order
{
    private readonly OrderId id;
    private OrderStatus status;
    private CustomerId customerId;
    private Money total;

    public Order(OrderId id, CustomerId customerId, Money total)
    {
        this.id = id;
        this.customerId = customerId;
        this.total = total;
        this.status = OrderStatus.PLACED;
    }

    public void Cancel()
    {
        if (status == OrderStatus.SHIPPED)
            throw new DomainException("Cannot cancel a shipped order");
        status = OrderStatus.CANCELLED;
    }

    public void Ship()
    {
        status = OrderStatus.SHIPPED;
    }

    public void Deliver()
    {
        status = OrderStatus.DELIVERED;
    }

    public bool IsComplete()
    {
        return status == OrderStatus.DELIVERED;
    }

    public OrderStatus GetStatus()
    {
        return status;
    }

    public override bool Equals(object o)
    {
        Order other = o as Order;
        if (other == null) return false;
        return id.Equals(other.id);
    }

    public override int GetHashCode()
    {
        return id.GetHashCode();
    }
}

class Program
{
    static string Flag(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        Order first = new Order(new OrderId("ORD-1"), new CustomerId("CUST-7"), new Money(500, "INR"));
        Order sameId = new Order(new OrderId("ORD-1"), new CustomerId("CUST-9"), new Money(900, "INR"));
        Console.WriteLine("Same order: " + Flag(first.Equals(sameId)));

        first.Cancel();
        Console.WriteLine("ORD-1 status: " + first.GetStatus());

        Order second = new Order(new OrderId("ORD-2"), new CustomerId("CUST-7"), new Money(1200, "INR"));
        second.Ship();
        try
        {
            second.Cancel();
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
        Console.WriteLine("ORD-2 complete: " + Flag(second.IsComplete()));
        second.Deliver();
        Console.WriteLine("ORD-2 complete: " + Flag(second.IsComplete()));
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

type OrderStatus int

const (
	Placed OrderStatus = iota
	Shipped
	Delivered
	Cancelled
)

func (s OrderStatus) String() string {
	switch s {
	case Placed:
		return "PLACED"
	case Shipped:
		return "SHIPPED"
	case Delivered:
		return "DELIVERED"
	default:
		return "CANCELLED"
	}
}

type OrderId struct {
	value string
}

type CustomerId struct {
	value string
}

type Money struct {
	amount   int64
	currency string
}

func (m Money) String() string {
	return fmt.Sprintf("%d %s", m.amount, m.currency)
}

type Order struct {
	id         OrderId
	status     OrderStatus
	customerId CustomerId
	total      Money
}

func NewOrder(id OrderId, customerId CustomerId, total Money) *Order {
	return &Order{id: id, status: Placed, customerId: customerId, total: total}
}

func (o *Order) Cancel() error {
	if o.status == Shipped {
		return errors.New("Cannot cancel a shipped order")
	}
	o.status = Cancelled
	return nil
}

func (o *Order) Ship() {
	o.status = Shipped
}

func (o *Order) Deliver() {
	o.status = Delivered
}

func (o *Order) IsComplete() bool {
	return o.status == Delivered
}

func (o *Order) Status() OrderStatus {
	return o.status
}

func (o *Order) Equals(other *Order) bool {
	if other == nil {
		return false
	}
	return o.id == other.id
}

func main() {
	first := NewOrder(OrderId{"ORD-1"}, CustomerId{"CUST-7"}, Money{500, "INR"})
	sameId := NewOrder(OrderId{"ORD-1"}, CustomerId{"CUST-9"}, Money{900, "INR"})
	fmt.Println("Same order:", first.Equals(sameId))

	first.Cancel()
	fmt.Println("ORD-1 status:", first.Status())

	second := NewOrder(OrderId{"ORD-2"}, CustomerId{"CUST-7"}, Money{1200, "INR"})
	second.Ship()
	if err := second.Cancel(); err != nil {
		fmt.Println("Error: " + err.Error())
	}
	fmt.Println("ORD-2 complete:", second.IsComplete())
	second.Deliver()
	fmt.Println("ORD-2 complete:", second.IsComplete())
}
```

**KEY POINT: BUSINESS RULES BELONG TO THE ENTITY**

Notice that `cancel()` is a method on `Order`, not in an `OrderService`. The rule "**a shipped order can't be cancelled**" is a domain rule it belongs in the domain model, not scattered across services. This is what makes a *rich domain model* vs an *anemic domain model* (covered in S11).

---

## 5. Value Objects in the Domain

A value object represents a **descriptive aspect of the domain with no conceptual identity**. Two value objects with the same attributes are identical and interchangeable. They are always immutable.

Value objects are not just for wrapping primitives they carry domain meaning and enforce domain rules. A `Money` object knows it can't be negative. An `EmailAddress` knows what a valid email looks like. These rules belong in the value object, not in a validator elsewhere.

**java**

```java
import java.math.BigDecimal;

public class Main {
    public static void main(String[] args) {
        Money price = new Money(new BigDecimal("250.00"), "INR");
        Money threeItems = price.multiply(3);
        System.out.println("Price: " + price);
        System.out.println("Three items: " + threeItems);
        System.out.println("Price unchanged: " + price);

        Money withShipping = threeItems.add(new Money(new BigDecimal("40.00"), "INR"));
        System.out.println("With shipping: " + withShipping);
        System.out.println("Greater than 500.00: " + withShipping.isGreaterThan(new Money(new BigDecimal("500.00"), "INR")));
        System.out.println("Same value: " + price.equals(new Money(new BigDecimal("250.00"), "INR")));

        try {
            new Money(new BigDecimal("-5.00"), "INR");
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }
        try {
            price.add(new Money(new BigDecimal("10.00"), "USD"));
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }

        EmailAddress email = new EmailAddress("asha@example.com");
        System.out.println("Email: " + email.value());
        try {
            new EmailAddress("asha.example.com");
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

final class Money {
    private final BigDecimal amount;
    private final String currency;

    // Domain rule: money can't be negative
    public Money(BigDecimal amount, String currency) {
        if (amount.compareTo(BigDecimal.ZERO) < 0)
            throw new DomainException("Money cannot be negative");
        if (currency == null || currency.isBlank())
            throw new DomainException("Currency required");
        this.amount = amount;
        this.currency = currency;
    }

    public BigDecimal amount() { return amount; }
    public String currency() { return currency; }

    // Operations return new instances — immutable
    public Money add(Money other) {
        if (!currency.equals(other.currency))
            throw new DomainException("Cannot add different currencies");
        return new Money(amount.add(other.amount), currency);
    }

    public Money multiply(int factor) {
        return new Money(amount.multiply(BigDecimal.valueOf(factor)), currency);
    }

    public boolean isGreaterThan(Money other) {
        return amount.compareTo(other.amount) > 0;
    }

    @Override public boolean equals(Object o) {
        if (!(o instanceof Money)) return false;
        Money other = (Money) o;
        return amount.equals(other.amount) && currency.equals(other.currency);
    }

    @Override public int hashCode() { return amount.hashCode() * 31 + currency.hashCode(); }

    @Override public String toString() { return amount.toPlainString() + " " + currency; }
}

final class EmailAddress {
    private final String value;

    public EmailAddress(String value) {
        if (!value.matches("^[^@]+@[^@]+\\.[^@]+"))
            throw new DomainException("Invalid email: " + value);
        this.value = value;
    }

    public String value() { return value; }
}
```

**python**

```python
import re
from dataclasses import dataclass
from decimal import Decimal


class DomainException(Exception):
    pass


@dataclass(frozen=True)
class Money:
    amount: Decimal
    currency: str

    def __post_init__(self):
        if self.amount < 0:
            raise DomainException("Money cannot be negative")
        if self.currency is None or not self.currency.strip():
            raise DomainException("Currency required")

    def add(self, other):
        if self.currency != other.currency:
            raise DomainException("Cannot add different currencies")
        return Money(self.amount + other.amount, self.currency)

    def multiply(self, factor):
        return Money(self.amount * factor, self.currency)

    def is_greater_than(self, other):
        return self.amount > other.amount

    def __str__(self):
        return f"{self.amount} {self.currency}"


@dataclass(frozen=True)
class EmailAddress:
    value: str

    def __post_init__(self):
        if not re.fullmatch(r"[^@]+@[^@]+\.[^@]+", self.value):
            raise DomainException("Invalid email: " + self.value)


def flag(value):
    return "true" if value else "false"


def main():
    price = Money(Decimal("250.00"), "INR")
    three_items = price.multiply(3)
    print(f"Price: {price}")
    print(f"Three items: {three_items}")
    print(f"Price unchanged: {price}")

    with_shipping = three_items.add(Money(Decimal("40.00"), "INR"))
    print(f"With shipping: {with_shipping}")
    print("Greater than 500.00: " + flag(with_shipping.is_greater_than(Money(Decimal("500.00"), "INR"))))
    print("Same value: " + flag(price == Money(Decimal("250.00"), "INR")))

    try:
        Money(Decimal("-5.00"), "INR")
    except DomainException as e:
        print("Error: " + str(e))
    try:
        price.add(Money(Decimal("10.00"), "USD"))
    except DomainException as e:
        print("Error: " + str(e))

    email = EmailAddress("asha@example.com")
    print("Email: " + email.value)
    try:
        EmailAddress("asha.example.com")
    except DomainException as e:
        print("Error: " + str(e))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <regex>
#include <sstream>
#include <stdexcept>
#include <string>
using namespace std;

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class Money {
private:
    double amount;
    string currency;

public:
    // Domain rule: money can't be negative
    Money(double amount, string currency) : amount(amount), currency(std::move(currency)) {
        if (amount < 0)
            throw DomainException("Money cannot be negative");
        if (this->currency.empty())
            throw DomainException("Currency required");
    }

    // Operations return new instances — immutable
    Money add(const Money& other) const {
        if (currency != other.currency)
            throw DomainException("Cannot add different currencies");
        return Money(amount + other.amount, currency);
    }

    Money multiply(int factor) const {
        return Money(amount * factor, currency);
    }

    bool isGreaterThan(const Money& other) const {
        return amount > other.amount;
    }

    bool operator==(const Money& other) const {
        return amount == other.amount && currency == other.currency;
    }

    string toString() const {
        ostringstream out;
        out << fixed << setprecision(2) << amount << " " << currency;
        return out.str();
    }
};

class EmailAddress {
private:
    string address;

public:
    explicit EmailAddress(string value) : address(std::move(value)) {
        regex pattern("^[^@]+@[^@]+\\.[^@]+$");
        if (!regex_match(address, pattern))
            throw DomainException("Invalid email: " + address);
    }

    const string& value() const { return address; }
};

int main() {
    cout << boolalpha;
    Money price(250.00, "INR");
    Money threeItems = price.multiply(3);
    cout << "Price: " << price.toString() << endl;
    cout << "Three items: " << threeItems.toString() << endl;
    cout << "Price unchanged: " << price.toString() << endl;

    Money withShipping = threeItems.add(Money(40.00, "INR"));
    cout << "With shipping: " << withShipping.toString() << endl;
    cout << "Greater than 500.00: " << withShipping.isGreaterThan(Money(500.00, "INR")) << endl;
    cout << "Same value: " << (price == Money(250.00, "INR")) << endl;

    try {
        Money(-5.00, "INR");
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }
    try {
        price.add(Money(10.00, "USD"));
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }

    EmailAddress email("asha@example.com");
    cout << "Email: " << email.value() << endl;
    try {
        EmailAddress invalid("asha.example.com");
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;
using System.Text.RegularExpressions;

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

sealed class Money
{
    private readonly decimal amount;
    private readonly string currency;

    public Money(decimal amount, string currency)
    {
        if (amount < 0m)
            throw new DomainException("Money cannot be negative");
        if (string.IsNullOrWhiteSpace(currency))
            throw new DomainException("Currency required");
        this.amount = amount;
        this.currency = currency;
    }

    public decimal Amount { get { return amount; } }
    public string Currency { get { return currency; } }

    public Money Add(Money other)
    {
        if (currency != other.currency)
            throw new DomainException("Cannot add different currencies");
        return new Money(amount + other.amount, currency);
    }

    public Money Multiply(int factor)
    {
        return new Money(amount * factor, currency);
    }

    public bool IsGreaterThan(Money other)
    {
        return amount > other.amount;
    }

    public override bool Equals(object o)
    {
        Money other = o as Money;
        if (other == null) return false;
        return amount == other.amount && currency == other.currency;
    }

    public override int GetHashCode()
    {
        return amount.GetHashCode() * 31 + currency.GetHashCode();
    }

    public override string ToString()
    {
        return amount.ToString("0.00", CultureInfo.InvariantCulture) + " " + currency;
    }
}

sealed class EmailAddress
{
    private readonly string value;

    public EmailAddress(string value)
    {
        if (!Regex.IsMatch(value, "^[^@]+@[^@]+\\.[^@]+$"))
            throw new DomainException("Invalid email: " + value);
        this.value = value;
    }

    public string Value { get { return value; } }
}

class Program
{
    static string Flag(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        Money price = new Money(250.00m, "INR");
        Money threeItems = price.Multiply(3);
        Console.WriteLine("Price: " + price);
        Console.WriteLine("Three items: " + threeItems);
        Console.WriteLine("Price unchanged: " + price);

        Money withShipping = threeItems.Add(new Money(40.00m, "INR"));
        Console.WriteLine("With shipping: " + withShipping);
        Console.WriteLine("Greater than 500.00: " + Flag(withShipping.IsGreaterThan(new Money(500.00m, "INR"))));
        Console.WriteLine("Same value: " + Flag(price.Equals(new Money(250.00m, "INR"))));

        try
        {
            new Money(-5.00m, "INR");
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
        try
        {
            price.Add(new Money(10.00m, "USD"));
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }

        EmailAddress email = new EmailAddress("asha@example.com");
        Console.WriteLine("Email: " + email.Value);
        try
        {
            new EmailAddress("asha.example.com");
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"regexp"
	"strings"
)

type Money struct {
	amount   float64
	currency string
}

func NewMoney(amount float64, currency string) (Money, error) {
	if amount < 0 {
		return Money{}, errors.New("Money cannot be negative")
	}
	if strings.TrimSpace(currency) == "" {
		return Money{}, errors.New("Currency required")
	}
	return Money{amount: amount, currency: currency}, nil
}

func mustMoney(amount float64, currency string) Money {
	m, err := NewMoney(amount, currency)
	if err != nil {
		panic(err)
	}
	return m
}

func (m Money) Add(other Money) (Money, error) {
	if m.currency != other.currency {
		return Money{}, errors.New("Cannot add different currencies")
	}
	return NewMoney(m.amount+other.amount, m.currency)
}

func (m Money) Multiply(factor int) Money {
	return mustMoney(m.amount*float64(factor), m.currency)
}

func (m Money) IsGreaterThan(other Money) bool {
	return m.amount > other.amount
}

func (m Money) String() string {
	return fmt.Sprintf("%.2f %s", m.amount, m.currency)
}

type EmailAddress struct {
	value string
}

var emailPattern = regexp.MustCompile(`^[^@]+@[^@]+\.[^@]+$`)

func NewEmailAddress(value string) (EmailAddress, error) {
	if !emailPattern.MatchString(value) {
		return EmailAddress{}, errors.New("Invalid email: " + value)
	}
	return EmailAddress{value: value}, nil
}

func (e EmailAddress) Value() string {
	return e.value
}

func main() {
	price := mustMoney(250.00, "INR")
	threeItems := price.Multiply(3)
	fmt.Println("Price:", price)
	fmt.Println("Three items:", threeItems)
	fmt.Println("Price unchanged:", price)

	withShipping, _ := threeItems.Add(mustMoney(40.00, "INR"))
	fmt.Println("With shipping:", withShipping)
	fmt.Println("Greater than 500.00:", withShipping.IsGreaterThan(mustMoney(500.00, "INR")))
	fmt.Println("Same value:", price == mustMoney(250.00, "INR"))

	if _, err := NewMoney(-5.00, "INR"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
	if _, err := price.Add(mustMoney(10.00, "USD")); err != nil {
		fmt.Println("Error: " + err.Error())
	}

	email, _ := NewEmailAddress("asha@example.com")
	fmt.Println("Email: " + email.Value())
	if _, err := NewEmailAddress("asha.example.com"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
```

`Money` and `EmailAddress` are **Value Objects** because they represent a value, not a business entity.

`Money` stores an amount and currency, validates business rules (like no negative money), and is immutable. Operations such as `add()` return a new `Money` object instead of changing the existing one.

`EmailAddress` stores an email value and ensures only valid email addresses can be created.

They are Value Objects because they:

- Have **no ID**
- Are defined by their values
- Are immutable
- Contain domain validation rules

**Easy rule:**

`Customer`, `Order` → **Entity** (has identity)  
`Money`, `EmailAddress`, `Address` → **Value Object** (represents a value)

> Using`Money`instead of`double`or`BigDecimal `prevents a whole class of bugs: you can never accidentally add USD to INR, you can never store a negative price, and the domain intent is self-documenting. **Replace primitives with value objects wherever a domain concept exists.**

---

## 6. Aggregates: Grouping Related Objects

An aggregate is a **cluster of related entities and value objects** treated as a single unit. One entity in the cluster is designated the **Aggregate Root** the only entry point into the aggregate from outside.

The aggregate root enforces all invariants (rules that must always be true) for the entire cluster. You never directly access or modify an object inside an aggregate you always go through the root.

> **Note**
> 
> **ANALOGY: A COMPANY AND ITS DEPARTMENTS**
> 
> You don't walk directly into the Finance department and reorganise it. You go through the CEO. 
> 
> The CEO (aggregate root) coordinates all changes to the company's internal structure (entities and value objects inside the aggregate). Direct access to internal components bypasses the rules the CEO is responsible for enforcing.

---

![image.png](../images/domain-models/1780727528005-735579761.png)

This diagram shows an **Aggregate** in Domain-Driven Design.

The **Order Aggregate** is the boundary that groups related objects together. Inside it, the **Order Root** is the **Aggregate Root**, which acts as the main entry point.

The **OrderItem Entity** and **ShippingAddress Value Object** belong to the Order Aggregate, but external code cannot access them directly.

The **External** system must interact only with the **Order Root**. The Order Root then manages and validates changes to OrderItems and ShippingAddress.

For example, instead of directly adding an OrderItem:

> External → OrderItem

You do:

> External → Order Root → OrderItem

This ensures all business rules are enforced in one place.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Order order = new Order();
        order.addItem(new ProductId("P-1"), 2, new Money(300, "INR"));
        order.addItem(new ProductId("P-2"), 1, new Money(150, "INR"));
        System.out.println("Items: " + order.itemCount());
        System.out.println("Total: " + order.getTotal());

        try {
            order.addItem(new ProductId("P-3"), 0, new Money(99, "INR"));
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }

        order.place();
        try {
            order.addItem(new ProductId("P-4"), 1, new Money(50, "INR"));
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }
        System.out.println("Total: " + order.getTotal());
    }
}

enum OrderStatus { DRAFT, PLACED }

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

final class Money {
    public static final Money ZERO_INR = new Money(0, "INR");

    private final long amount;
    private final String currency;

    public Money(long amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    public Money add(Money other) {
        if (!currency.equals(other.currency))
            throw new DomainException("Cannot add different currencies");
        return new Money(amount + other.amount, currency);
    }

    public Money multiply(int factor) {
        return new Money(amount * factor, currency);
    }

    @Override public String toString() { return amount + " " + currency; }
}

final class ProductId {
    private final String value;

    public ProductId(String value) { this.value = value; }

    public String value() { return value; }
}

class OrderItem {
    private final ProductId productId;
    private final int quantity;
    private final Money unitPrice;

    OrderItem(ProductId productId, int quantity, Money unitPrice) {
        this.productId = productId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }

    public ProductId getProductId() { return productId; }
    public int getQuantity() { return quantity; }
    public Money getUnitPrice() { return unitPrice; }
}

class Order {  // Aggregate Root
    private final List<OrderItem> items = new ArrayList<>();
    private       Money total = Money.ZERO_INR;
    private       OrderStatus status = OrderStatus.DRAFT;

    // Only way to add an item — root controls and validates
    public void addItem(ProductId productId, int quantity, Money unitPrice) {
        if (status != OrderStatus.DRAFT)
            throw new DomainException("Cannot add items to a non-draft order");
        if (quantity <= 0)
            throw new DomainException("Quantity must be positive");

        items.add(new OrderItem(productId, quantity, unitPrice));
        recalculateTotal();   // keeps invariant: total = sum of items
    }

    public void place() {
        this.status = OrderStatus.PLACED;
    }

    public int itemCount() {
        return items.size();
    }

    public Money getTotal() {
        return total;
    }

    // Invariant: total always equals sum of item prices
    private void recalculateTotal() {
        total = items.stream()
                     .map(i -> i.getUnitPrice().multiply(i.getQuantity()))
                     .reduce(Money.ZERO_INR, Money::add);
    }
}
```

**python**

```python
from dataclasses import dataclass
from enum import Enum
from functools import reduce


class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"


class DomainException(Exception):
    pass


@dataclass(frozen=True)
class Money:
    amount: int
    currency: str

    def add(self, other):
        if self.currency != other.currency:
            raise DomainException("Cannot add different currencies")
        return Money(self.amount + other.amount, self.currency)

    def multiply(self, factor):
        return Money(self.amount * factor, self.currency)

    def __str__(self):
        return f"{self.amount} {self.currency}"


Money.ZERO_INR = Money(0, "INR")


@dataclass(frozen=True)
class ProductId:
    value: str


class OrderItem:
    def __init__(self, product_id, quantity, unit_price):
        self._product_id = product_id
        self._quantity = quantity
        self._unit_price = unit_price

    def get_product_id(self):
        return self._product_id

    def get_quantity(self):
        return self._quantity

    def get_unit_price(self):
        return self._unit_price


class Order:
    def __init__(self):
        self._items = []
        self._total = Money.ZERO_INR
        self._status = OrderStatus.DRAFT

    def add_item(self, product_id, quantity, unit_price):
        if self._status != OrderStatus.DRAFT:
            raise DomainException("Cannot add items to a non-draft order")
        if quantity <= 0:
            raise DomainException("Quantity must be positive")

        self._items.append(OrderItem(product_id, quantity, unit_price))
        self._recalculate_total()

    def place(self):
        self._status = OrderStatus.PLACED

    def item_count(self):
        return len(self._items)

    def get_total(self):
        return self._total

    def _recalculate_total(self):
        prices = [i.get_unit_price().multiply(i.get_quantity()) for i in self._items]
        self._total = reduce(Money.add, prices, Money.ZERO_INR)


def main():
    order = Order()
    order.add_item(ProductId("P-1"), 2, Money(300, "INR"))
    order.add_item(ProductId("P-2"), 1, Money(150, "INR"))
    print(f"Items: {order.item_count()}")
    print(f"Total: {order.get_total()}")

    try:
        order.add_item(ProductId("P-3"), 0, Money(99, "INR"))
    except DomainException as e:
        print("Error: " + str(e))

    order.place()
    try:
        order.add_item(ProductId("P-4"), 1, Money(50, "INR"))
    except DomainException as e:
        print("Error: " + str(e))
    print(f"Total: {order.get_total()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

enum class OrderStatus { DRAFT, PLACED };

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class Money {
private:
    long long amount;
    string currency;

public:
    static const Money ZERO_INR;

    Money(long long amount, string currency) : amount(amount), currency(std::move(currency)) {}

    Money add(const Money& other) const {
        if (currency != other.currency)
            throw DomainException("Cannot add different currencies");
        return Money(amount + other.amount, currency);
    }

    Money multiply(int factor) const {
        return Money(amount * factor, currency);
    }

    string toString() const { return to_string(amount) + " " + currency; }
};

const Money Money::ZERO_INR = Money(0, "INR");

class ProductId {
private:
    string id;

public:
    explicit ProductId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
};

class OrderItem {
private:
    ProductId productId;
    int quantity;
    Money unitPrice;

public:
    OrderItem(ProductId productId, int quantity, Money unitPrice)
        : productId(std::move(productId)), quantity(quantity), unitPrice(std::move(unitPrice)) {}

    const ProductId& getProductId() const { return productId; }
    int getQuantity() const { return quantity; }
    const Money& getUnitPrice() const { return unitPrice; }
};

class Order {  // Aggregate Root
private:
    vector<OrderItem> items;
    Money total = Money::ZERO_INR;
    OrderStatus status = OrderStatus::DRAFT;

public:
    // Only way to add an item — root controls and validates
    void addItem(ProductId productId, int quantity, Money unitPrice) {
        if (status != OrderStatus::DRAFT)
            throw DomainException("Cannot add items to a non-draft order");
        if (quantity <= 0)
            throw DomainException("Quantity must be positive");

        items.emplace_back(productId, quantity, unitPrice);
        recalculateTotal();   // keeps invariant: total = sum of items
    }

    void place() {
        status = OrderStatus::PLACED;
    }

    size_t itemCount() const {
        return items.size();
    }

    const Money& getTotal() const {
        return total;
    }

private:
    // Invariant: total always equals sum of item prices
    void recalculateTotal() {
        total = Money::ZERO_INR;
        for (const auto& item : items) {
            total = total.add(item.getUnitPrice().multiply(item.getQuantity()));
        }
    }
};

int main() {
    Order order;
    order.addItem(ProductId("P-1"), 2, Money(300, "INR"));
    order.addItem(ProductId("P-2"), 1, Money(150, "INR"));
    cout << "Items: " << order.itemCount() << endl;
    cout << "Total: " << order.getTotal().toString() << endl;

    try {
        order.addItem(ProductId("P-3"), 0, Money(99, "INR"));
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }

    order.place();
    try {
        order.addItem(ProductId("P-4"), 1, Money(50, "INR"));
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }
    cout << "Total: " << order.getTotal().toString() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

enum OrderStatus { DRAFT, PLACED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

sealed class Money
{
    public static readonly Money ZERO_INR = new Money(0, "INR");

    private readonly long amount;
    private readonly string currency;

    public Money(long amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public Money Add(Money other)
    {
        if (currency != other.currency)
            throw new DomainException("Cannot add different currencies");
        return new Money(amount + other.amount, currency);
    }

    public Money Multiply(int factor)
    {
        return new Money(amount * factor, currency);
    }

    public override string ToString() { return amount + " " + currency; }
}

sealed class ProductId
{
    private readonly string value;

    public ProductId(string value) { this.value = value; }

    public string Value { get { return value; } }
}

class OrderItem
{
    private readonly ProductId productId;
    private readonly int quantity;
    private readonly Money unitPrice;

    public OrderItem(ProductId productId, int quantity, Money unitPrice)
    {
        this.productId = productId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }

    public ProductId GetProductId() { return productId; }
    public int GetQuantity() { return quantity; }
    public Money GetUnitPrice() { return unitPrice; }
}

class Order
{
    private readonly List<OrderItem> items = new List<OrderItem>();
    private Money total = Money.ZERO_INR;
    private OrderStatus status = OrderStatus.DRAFT;

    public void AddItem(ProductId productId, int quantity, Money unitPrice)
    {
        if (status != OrderStatus.DRAFT)
            throw new DomainException("Cannot add items to a non-draft order");
        if (quantity <= 0)
            throw new DomainException("Quantity must be positive");

        items.Add(new OrderItem(productId, quantity, unitPrice));
        RecalculateTotal();
    }

    public void Place()
    {
        status = OrderStatus.PLACED;
    }

    public int ItemCount()
    {
        return items.Count;
    }

    public Money GetTotal()
    {
        return total;
    }

    private void RecalculateTotal()
    {
        total = items
            .Select(i => i.GetUnitPrice().Multiply(i.GetQuantity()))
            .Aggregate(Money.ZERO_INR, (sum, price) => sum.Add(price));
    }
}

class Program
{
    static void Main(string[] args)
    {
        Order order = new Order();
        order.AddItem(new ProductId("P-1"), 2, new Money(300, "INR"));
        order.AddItem(new ProductId("P-2"), 1, new Money(150, "INR"));
        Console.WriteLine("Items: " + order.ItemCount());
        Console.WriteLine("Total: " + order.GetTotal());

        try
        {
            order.AddItem(new ProductId("P-3"), 0, new Money(99, "INR"));
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }

        order.Place();
        try
        {
            order.AddItem(new ProductId("P-4"), 1, new Money(50, "INR"));
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
        Console.WriteLine("Total: " + order.GetTotal());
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

type OrderStatus int

const (
	Draft OrderStatus = iota
	Placed
)

type Money struct {
	amount   int64
	currency string
}

var ZeroINR = Money{0, "INR"}

func (m Money) Add(other Money) Money {
	if m.currency != other.currency {
		panic("Cannot add different currencies")
	}
	return Money{m.amount + other.amount, m.currency}
}

func (m Money) Multiply(factor int) Money {
	return Money{m.amount * int64(factor), m.currency}
}

func (m Money) String() string {
	return fmt.Sprintf("%d %s", m.amount, m.currency)
}

type ProductId struct {
	value string
}

type OrderItem struct {
	productId ProductId
	quantity  int
	unitPrice Money
}

func (i OrderItem) ProductId() ProductId {
	return i.productId
}

func (i OrderItem) Quantity() int {
	return i.quantity
}

func (i OrderItem) UnitPrice() Money {
	return i.unitPrice
}

type Order struct {
	items  []OrderItem
	total  Money
	status OrderStatus
}

func NewOrder() *Order {
	return &Order{total: ZeroINR, status: Draft}
}

func (o *Order) AddItem(productId ProductId, quantity int, unitPrice Money) error {
	if o.status != Draft {
		return errors.New("Cannot add items to a non-draft order")
	}
	if quantity <= 0 {
		return errors.New("Quantity must be positive")
	}

	o.items = append(o.items, OrderItem{productId, quantity, unitPrice})
	o.recalculateTotal()
	return nil
}

func (o *Order) Place() {
	o.status = Placed
}

func (o *Order) ItemCount() int {
	return len(o.items)
}

func (o *Order) Total() Money {
	return o.total
}

func (o *Order) recalculateTotal() {
	total := ZeroINR
	for _, i := range o.items {
		total = total.Add(i.UnitPrice().Multiply(i.Quantity()))
	}
	o.total = total
}

func main() {
	order := NewOrder()
	order.AddItem(ProductId{"P-1"}, 2, Money{300, "INR"})
	order.AddItem(ProductId{"P-2"}, 1, Money{150, "INR"})
	fmt.Println("Items:", order.ItemCount())
	fmt.Println("Total:", order.Total())

	if err := order.AddItem(ProductId{"P-3"}, 0, Money{99, "INR"}); err != nil {
		fmt.Println("Error: " + err.Error())
	}

	order.Place()
	if err := order.AddItem(ProductId{"P-4"}, 1, Money{50, "INR"}); err != nil {
		fmt.Println("Error: " + err.Error())
	}
	fmt.Println("Total:", order.Total())
}
```

**AGGREGATE RULES**

1. Only the aggregate root has a global identity (ID stored in the DB). Internal entities may have local IDs only meaningful within the aggregate.
2. Nothing outside the aggregate boundary holds a reference to an internal entity only to the root.
3. A single transaction should only modify one aggregate. Cross-aggregate changes happen through domain events.

---

## 7. Domain Services

Some domain logic doesn't naturally belong to a single entity or value object it involves multiple objects or represents a standalone operation in the domain. This is where **domain services** come in.

A domain service is not an application service (which orchestrates use cases). It's a piece of business logic* that has no natural home in an entity or value object.

> **Note**
> 
> **ANALOGY: A CURRENCY EXCHANGE COUNTER**
> 
> Converting USD to INR doesn't belong to the USD note it's not an operation that a single currency object can perform on its own. It requires exchange rate knowledge and involves two currencies.
> 
> A currency exchange counter (domain service) performs the operation. The domain service is the counter a stateless process that takes inputs from multiple objects and produces a result.

**java**

```java
import java.util.Locale;

public class Main {
    public static void main(String[] args) {
        Product laptop = new Product("Laptop", new Money(50000, "INR"));
        Customer asha = new Customer("Asha", true);
        Customer ravi = new Customer("Ravi", false);
        PromoCode promo = new PromoCode("SAVE500", new Money(500, "INR"), true);

        PricingService pricing = new PricingService();
        System.out.println(asha.getName() + " pays: " + pricing.calculateFinalPrice(laptop, asha, promo));
        System.out.println(ravi.getName() + " pays: " + pricing.calculateFinalPrice(laptop, ravi, null));

        BankAccount from = new BankAccount("ACC-1", new Money(10000, "INR"));
        BankAccount to = new BankAccount("ACC-2", new Money(2000, "INR"));
        MoneyTransferService transfers = new MoneyTransferService();
        transfers.transfer(from, to, new Money(3000, "INR"));
        System.out.println(from.getId() + " balance: " + from.getBalance());
        System.out.println(to.getId() + " balance: " + to.getBalance());

        try {
            transfers.transfer(from, to, new Money(20000, "INR"));
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

final class Money {
    private final double amount;
    private final String currency;

    public Money(double amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    public Money add(Money other) { return new Money(amount + other.amount, currency); }
    public Money subtract(Money other) { return new Money(amount - other.amount, currency); }
    public Money multiply(double factor) { return new Money(amount * factor, currency); }
    public boolean isLessThan(Money other) { return amount < other.amount; }

    @Override public String toString() { return String.format(Locale.ROOT, "%.2f %s", amount, currency); }
}

class Product {
    private final String name;
    private final Money basePrice;

    Product(String name, Money basePrice) {
        this.name = name;
        this.basePrice = basePrice;
    }

    public String getName() { return name; }
    public Money getBasePrice() { return basePrice; }
}

class Customer {
    private final String name;
    private final boolean loyaltyMember;

    Customer(String name, boolean loyaltyMember) {
        this.name = name;
        this.loyaltyMember = loyaltyMember;
    }

    public String getName() { return name; }
    public boolean isLoyaltyMember() { return loyaltyMember; }
}

class PromoCode {
    private final String code;
    private final Money discount;
    private final boolean active;

    PromoCode(String code, Money discount, boolean active) {
        this.code = code;
        this.discount = discount;
        this.active = active;
    }

    public boolean isValid() { return active; }
    public Money apply(Money price) { return price.subtract(discount); }
}

class BankAccount {
    private final String id;
    private Money balance;

    BankAccount(String id, Money balance) {
        this.id = id;
        this.balance = balance;
    }

    public String getId() { return id; }
    public Money getBalance() { return balance; }
    public boolean hasSufficientFunds(Money amount) { return !balance.isLessThan(amount); }
    public void debit(Money amount) { balance = balance.subtract(amount); }
    public void credit(Money amount) { balance = balance.add(amount); }
}

// Domain Service — stateless, contains business logic
class PricingService {

    public Money calculateFinalPrice(Product product, Customer customer,
                                      PromoCode promoCode) {
        Money base = product.getBasePrice();

        // Domain rule: loyalty customers get 10% discount
        if (customer.isLoyaltyMember()) {
            base = base.multiply(0.90);
        }

        // Domain rule: promo codes apply after loyalty discount
        if (promoCode != null && promoCode.isValid()) {
            base = promoCode.apply(base);
        }

        return base;
    }
}

// Domain Service — transferring money between accounts
class MoneyTransferService {

    public void transfer(BankAccount from, BankAccount to, Money amount) {
        if (!from.hasSufficientFunds(amount))
            throw new DomainException("Insufficient funds");

        from.debit(amount);
        to.credit(amount);
    }
}
```

**python**

```python
from dataclasses import dataclass


class DomainException(Exception):
    pass


@dataclass(frozen=True)
class Money:
    amount: float
    currency: str

    def add(self, other):
        return Money(self.amount + other.amount, self.currency)

    def subtract(self, other):
        return Money(self.amount - other.amount, self.currency)

    def multiply(self, factor):
        return Money(self.amount * factor, self.currency)

    def is_less_than(self, other):
        return self.amount < other.amount

    def __str__(self):
        return f"{self.amount:.2f} {self.currency}"


class Product:
    def __init__(self, name, base_price):
        self._name = name
        self._base_price = base_price

    def get_name(self):
        return self._name

    def get_base_price(self):
        return self._base_price


class Customer:
    def __init__(self, name, loyalty_member):
        self._name = name
        self._loyalty_member = loyalty_member

    def get_name(self):
        return self._name

    def is_loyalty_member(self):
        return self._loyalty_member


class PromoCode:
    def __init__(self, code, discount, active):
        self._code = code
        self._discount = discount
        self._active = active

    def is_valid(self):
        return self._active

    def apply(self, price):
        return price.subtract(self._discount)


class BankAccount:
    def __init__(self, account_id, balance):
        self._id = account_id
        self._balance = balance

    def get_id(self):
        return self._id

    def get_balance(self):
        return self._balance

    def has_sufficient_funds(self, amount):
        return not self._balance.is_less_than(amount)

    def debit(self, amount):
        self._balance = self._balance.subtract(amount)

    def credit(self, amount):
        self._balance = self._balance.add(amount)


class PricingService:
    def calculate_final_price(self, product, customer, promo_code):
        base = product.get_base_price()

        if customer.is_loyalty_member():
            base = base.multiply(0.90)

        if promo_code is not None and promo_code.is_valid():
            base = promo_code.apply(base)

        return base


class MoneyTransferService:
    def transfer(self, source, target, amount):
        if not source.has_sufficient_funds(amount):
            raise DomainException("Insufficient funds")

        source.debit(amount)
        target.credit(amount)


def main():
    laptop = Product("Laptop", Money(50000, "INR"))
    asha = Customer("Asha", True)
    ravi = Customer("Ravi", False)
    promo = PromoCode("SAVE500", Money(500, "INR"), True)

    pricing = PricingService()
    print(f"{asha.get_name()} pays: {pricing.calculate_final_price(laptop, asha, promo)}")
    print(f"{ravi.get_name()} pays: {pricing.calculate_final_price(laptop, ravi, None)}")

    source = BankAccount("ACC-1", Money(10000, "INR"))
    target = BankAccount("ACC-2", Money(2000, "INR"))
    transfers = MoneyTransferService()
    transfers.transfer(source, target, Money(3000, "INR"))
    print(f"{source.get_id()} balance: {source.get_balance()}")
    print(f"{target.get_id()} balance: {target.get_balance()}")

    try:
        transfers.transfer(source, target, Money(20000, "INR"))
    except DomainException as e:
        print("Error: " + str(e))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
using namespace std;

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class Money {
private:
    double amount;
    string currency;

public:
    Money(double amount, string currency) : amount(amount), currency(std::move(currency)) {}

    Money add(const Money& other) const { return Money(amount + other.amount, currency); }
    Money subtract(const Money& other) const { return Money(amount - other.amount, currency); }
    Money multiply(double factor) const { return Money(amount * factor, currency); }
    bool isLessThan(const Money& other) const { return amount < other.amount; }

    string toString() const {
        ostringstream out;
        out << fixed << setprecision(2) << amount << " " << currency;
        return out.str();
    }
};

class Product {
private:
    string name;
    Money basePrice;

public:
    Product(string name, Money basePrice) : name(std::move(name)), basePrice(std::move(basePrice)) {}
    const string& getName() const { return name; }
    Money getBasePrice() const { return basePrice; }
};

class Customer {
private:
    string name;
    bool loyaltyMember;

public:
    Customer(string name, bool loyaltyMember) : name(std::move(name)), loyaltyMember(loyaltyMember) {}
    const string& getName() const { return name; }
    bool isLoyaltyMember() const { return loyaltyMember; }
};

class PromoCode {
private:
    string code;
    Money discount;
    bool active;

public:
    PromoCode(string code, Money discount, bool active)
        : code(std::move(code)), discount(std::move(discount)), active(active) {}
    bool isValid() const { return active; }
    Money apply(const Money& price) const { return price.subtract(discount); }
};

class BankAccount {
private:
    string id;
    Money balance;

public:
    BankAccount(string id, Money balance) : id(std::move(id)), balance(std::move(balance)) {}
    const string& getId() const { return id; }
    const Money& getBalance() const { return balance; }
    bool hasSufficientFunds(const Money& amount) const { return !balance.isLessThan(amount); }
    void debit(const Money& amount) { balance = balance.subtract(amount); }
    void credit(const Money& amount) { balance = balance.add(amount); }
};

// Domain Service — stateless, contains business logic
class PricingService {
public:
    Money calculateFinalPrice(const Product& product, const Customer& customer,
                               const PromoCode* promoCode) {
        Money base = product.getBasePrice();

        // Domain rule: loyalty customers get 10% discount
        if (customer.isLoyaltyMember()) {
            base = base.multiply(0.90);
        }

        // Domain rule: promo codes apply after loyalty discount
        if (promoCode != nullptr && promoCode->isValid()) {
            base = promoCode->apply(base);
        }

        return base;
    }
};

// Domain Service — transferring money between accounts
class MoneyTransferService {
public:
    void transfer(BankAccount& from, BankAccount& to, const Money& amount) {
        if (!from.hasSufficientFunds(amount))
            throw DomainException("Insufficient funds");

        from.debit(amount);
        to.credit(amount);
    }
};

int main() {
    Product laptop("Laptop", Money(50000, "INR"));
    Customer asha("Asha", true);
    Customer ravi("Ravi", false);
    PromoCode promo("SAVE500", Money(500, "INR"), true);

    PricingService pricing;
    cout << asha.getName() << " pays: " << pricing.calculateFinalPrice(laptop, asha, &promo).toString() << endl;
    cout << ravi.getName() << " pays: " << pricing.calculateFinalPrice(laptop, ravi, nullptr).toString() << endl;

    BankAccount from("ACC-1", Money(10000, "INR"));
    BankAccount to("ACC-2", Money(2000, "INR"));
    MoneyTransferService transfers;
    transfers.transfer(from, to, Money(3000, "INR"));
    cout << from.getId() << " balance: " << from.getBalance().toString() << endl;
    cout << to.getId() << " balance: " << to.getBalance().toString() << endl;

    try {
        transfers.transfer(from, to, Money(20000, "INR"));
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

sealed class Money
{
    private readonly double amount;
    private readonly string currency;

    public Money(double amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public Money Add(Money other) { return new Money(amount + other.amount, currency); }
    public Money Subtract(Money other) { return new Money(amount - other.amount, currency); }
    public Money Multiply(double factor) { return new Money(amount * factor, currency); }
    public bool IsLessThan(Money other) { return amount < other.amount; }

    public override string ToString()
    {
        return amount.ToString("F2", CultureInfo.InvariantCulture) + " " + currency;
    }
}

class Product
{
    private readonly string name;
    private readonly Money basePrice;

    public Product(string name, Money basePrice)
    {
        this.name = name;
        this.basePrice = basePrice;
    }

    public string GetName() { return name; }
    public Money GetBasePrice() { return basePrice; }
}

class Customer
{
    private readonly string name;
    private readonly bool loyaltyMember;

    public Customer(string name, bool loyaltyMember)
    {
        this.name = name;
        this.loyaltyMember = loyaltyMember;
    }

    public string GetName() { return name; }
    public bool IsLoyaltyMember() { return loyaltyMember; }
}

class PromoCode
{
    private readonly string code;
    private readonly Money discount;
    private readonly bool active;

    public PromoCode(string code, Money discount, bool active)
    {
        this.code = code;
        this.discount = discount;
        this.active = active;
    }

    public bool IsValid() { return active; }
    public Money Apply(Money price) { return price.Subtract(discount); }
}

class BankAccount
{
    private readonly string id;
    private Money balance;

    public BankAccount(string id, Money balance)
    {
        this.id = id;
        this.balance = balance;
    }

    public string GetId() { return id; }
    public Money GetBalance() { return balance; }
    public bool HasSufficientFunds(Money amount) { return !balance.IsLessThan(amount); }
    public void Debit(Money amount) { balance = balance.Subtract(amount); }
    public void Credit(Money amount) { balance = balance.Add(amount); }
}

class PricingService
{
    public Money CalculateFinalPrice(Product product, Customer customer, PromoCode promoCode)
    {
        Money basePrice = product.GetBasePrice();

        if (customer.IsLoyaltyMember())
        {
            basePrice = basePrice.Multiply(0.90);
        }

        if (promoCode != null && promoCode.IsValid())
        {
            basePrice = promoCode.Apply(basePrice);
        }

        return basePrice;
    }
}

class MoneyTransferService
{
    public void Transfer(BankAccount source, BankAccount target, Money amount)
    {
        if (!source.HasSufficientFunds(amount))
            throw new DomainException("Insufficient funds");

        source.Debit(amount);
        target.Credit(amount);
    }
}

class Program
{
    static void Main(string[] args)
    {
        Product laptop = new Product("Laptop", new Money(50000, "INR"));
        Customer asha = new Customer("Asha", true);
        Customer ravi = new Customer("Ravi", false);
        PromoCode promo = new PromoCode("SAVE500", new Money(500, "INR"), true);

        PricingService pricing = new PricingService();
        Console.WriteLine(asha.GetName() + " pays: " + pricing.CalculateFinalPrice(laptop, asha, promo));
        Console.WriteLine(ravi.GetName() + " pays: " + pricing.CalculateFinalPrice(laptop, ravi, null));

        BankAccount source = new BankAccount("ACC-1", new Money(10000, "INR"));
        BankAccount target = new BankAccount("ACC-2", new Money(2000, "INR"));
        MoneyTransferService transfers = new MoneyTransferService();
        transfers.Transfer(source, target, new Money(3000, "INR"));
        Console.WriteLine(source.GetId() + " balance: " + source.GetBalance());
        Console.WriteLine(target.GetId() + " balance: " + target.GetBalance());

        try
        {
            transfers.Transfer(source, target, new Money(20000, "INR"));
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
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

type Money struct {
	amount   float64
	currency string
}

func (m Money) Add(other Money) Money {
	return Money{m.amount + other.amount, m.currency}
}

func (m Money) Subtract(other Money) Money {
	return Money{m.amount - other.amount, m.currency}
}

func (m Money) Multiply(factor float64) Money {
	return Money{m.amount * factor, m.currency}
}

func (m Money) IsLessThan(other Money) bool {
	return m.amount < other.amount
}

func (m Money) String() string {
	return fmt.Sprintf("%.2f %s", m.amount, m.currency)
}

type Product struct {
	name      string
	basePrice Money
}

func (p *Product) Name() string {
	return p.name
}

func (p *Product) BasePrice() Money {
	return p.basePrice
}

type Customer struct {
	name          string
	loyaltyMember bool
}

func (c *Customer) Name() string {
	return c.name
}

func (c *Customer) IsLoyaltyMember() bool {
	return c.loyaltyMember
}

type PromoCode struct {
	code     string
	discount Money
	active   bool
}

func (p *PromoCode) IsValid() bool {
	return p.active
}

func (p *PromoCode) Apply(price Money) Money {
	return price.Subtract(p.discount)
}

type BankAccount struct {
	id      string
	balance Money
}

func (a *BankAccount) Id() string {
	return a.id
}

func (a *BankAccount) Balance() Money {
	return a.balance
}

func (a *BankAccount) HasSufficientFunds(amount Money) bool {
	return !a.balance.IsLessThan(amount)
}

func (a *BankAccount) Debit(amount Money) {
	a.balance = a.balance.Subtract(amount)
}

func (a *BankAccount) Credit(amount Money) {
	a.balance = a.balance.Add(amount)
}

type PricingService struct{}

func (PricingService) CalculateFinalPrice(product *Product, customer *Customer, promoCode *PromoCode) Money {
	base := product.BasePrice()

	if customer.IsLoyaltyMember() {
		base = base.Multiply(0.90)
	}

	if promoCode != nil && promoCode.IsValid() {
		base = promoCode.Apply(base)
	}

	return base
}

type MoneyTransferService struct{}

func (MoneyTransferService) Transfer(from, to *BankAccount, amount Money) error {
	if !from.HasSufficientFunds(amount) {
		return errors.New("Insufficient funds")
	}

	from.Debit(amount)
	to.Credit(amount)
	return nil
}

func main() {
	laptop := &Product{"Laptop", Money{50000, "INR"}}
	asha := &Customer{"Asha", true}
	ravi := &Customer{"Ravi", false}
	promo := &PromoCode{"SAVE500", Money{500, "INR"}, true}

	pricing := PricingService{}
	fmt.Println(asha.Name()+" pays:", pricing.CalculateFinalPrice(laptop, asha, promo))
	fmt.Println(ravi.Name()+" pays:", pricing.CalculateFinalPrice(laptop, ravi, nil))

	from := &BankAccount{"ACC-1", Money{10000, "INR"}}
	to := &BankAccount{"ACC-2", Money{2000, "INR"}}
	transfers := MoneyTransferService{}
	transfers.Transfer(from, to, Money{3000, "INR"})
	fmt.Println(from.Id()+" balance:", from.Balance())
	fmt.Println(to.Id()+" balance:", to.Balance())

	if err := transfers.Transfer(from, to, Money{20000, "INR"}); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
```

> **Domain service vs Application service: **A domain service contains pure business logic it has no idea about HTTP, databases, or external systems. An application service orchestrates: it calls repositories, calls domain services, and coordinates the flow. If your "**domain service**" calls a repository or sends an email, it's actually an application service.

---

## 8. Domain Events

A domain event represents **something significant that happened in the domain** a fact that is immutable and in the past. Events are named in past tense: `OrderPlaced`, `PaymentFailed`, `ItemShipped`.

They decouple aggregates from each other. Instead of Order directly calling the Inventory service, Order fires an `OrderPlaced` event. Anyone who cares about that Inventory, Notifications, Analytics subscribes and reacts independently.

> **Note**
> 
> **ANALOGY: A NEWSPAPER**
> 
> When a company goes public, it doesn't call every investor individually. It publishes the news in a newspaper (fires the event). Anyone who subscribed reads it and takes their own action. Some buy shares, some update spreadsheets, some write articles. The company doesn't know or care who is listening it just publishes the fact.

---

![image.png](../images/domain-models/1780727528224-527992626.png)

A **Domain Event** is simply a record that says **"something important happened in the business."**

In this diagram, **OrderPlaced** is the event.

When an order is placed, the system announces:

> "An order has been placed."

Other parts of the system listen to this event and take action:

- Send Email
- Update Inventory
- Create Shipment

The order service doesn't need to know about these actions. It just publishes the event, and other services react to it.

**Easy way to remember:**

**OrderPlaced = What happened?**  
**Send Email, Update Inventory, Create Shipment = What should happen next?**

So, a **Domain Event is a business notification that something important has already happened.**

**java**

```java
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Order order = new Order(new OrderId("ORD-42"), new CustomerId("CUST-7"));
        try {
            order.place();
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }

        order.addItem("Keyboard", new Money(1500, "INR"));
        order.addItem("Mouse", new Money(700, "INR"));
        order.place();
        System.out.println("Status: " + order.getStatus());

        List<DomainEvent> events = order.pullEvents();
        System.out.println("Events pulled: " + events.size());
        for (DomainEvent event : events) {
            if (event instanceof OrderPlaced) {
                OrderPlaced placed = (OrderPlaced) event;
                System.out.println("OrderPlaced " + placed.orderId().value()
                        + " for " + placed.customerId().value()
                        + " total " + placed.total());
            }
        }
        System.out.println("Events left: " + order.pullEvents().size());
    }
}

interface DomainEvent {}

enum OrderStatus { DRAFT, PLACED }

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

final class OrderId {
    private final String value;
    OrderId(String value) { this.value = value; }
    public String value() { return value; }
}

final class CustomerId {
    private final String value;
    CustomerId(String value) { this.value = value; }
    public String value() { return value; }
}

final class Money {
    private final long amount;
    private final String currency;

    Money(long amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    public Money add(Money other) { return new Money(amount + other.amount, currency); }

    @Override public String toString() { return amount + " " + currency; }
}

// Domain Event — immutable, past-tense name
final class OrderPlaced implements DomainEvent {
    private final OrderId    orderId;
    private final CustomerId customerId;
    private final Money      total;
    private final Instant    occurredAt;

    OrderPlaced(OrderId orderId, CustomerId customerId, Money total, Instant occurredAt) {
        this.orderId = orderId;
        this.customerId = customerId;
        this.total = total;
        this.occurredAt = occurredAt;
    }

    public OrderId orderId() { return orderId; }
    public CustomerId customerId() { return customerId; }
    public Money total() { return total; }
    public Instant occurredAt() { return occurredAt; }
}

// Aggregate fires the event when something significant happens
class Order {
    private final List<DomainEvent> events = new ArrayList<>();
    private final List<String> items = new ArrayList<>();
    private final OrderId id;
    private final CustomerId customerId;
    private Money total = new Money(0, "INR");
    private OrderStatus status = OrderStatus.DRAFT;

    Order(OrderId id, CustomerId customerId) {
        this.id = id;
        this.customerId = customerId;
    }

    public void addItem(String name, Money price) {
        items.add(name);
        total = total.add(price);
    }

    public void place() {
        if (items.isEmpty())
            throw new DomainException("Cannot place an empty order");
        this.status = OrderStatus.PLACED;
        events.add(new OrderPlaced(id, customerId, total, Instant.now()));
    }

    public OrderStatus getStatus() {
        return status;
    }

    public List<DomainEvent> pullEvents() {
        var result = List.copyOf(events);
        events.clear();
        return result;
    }
}
```

**python**

```python
from dataclasses import dataclass
from datetime import datetime, timezone
from enum import Enum


class DomainEvent:
    pass


class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"


class DomainException(Exception):
    pass


@dataclass(frozen=True)
class OrderId:
    value: str


@dataclass(frozen=True)
class CustomerId:
    value: str


@dataclass(frozen=True)
class Money:
    amount: int
    currency: str

    def add(self, other):
        return Money(self.amount + other.amount, self.currency)

    def __str__(self):
        return f"{self.amount} {self.currency}"


@dataclass(frozen=True)
class OrderPlaced(DomainEvent):
    order_id: OrderId
    customer_id: CustomerId
    total: Money
    occurred_at: datetime


class Order:
    def __init__(self, order_id, customer_id):
        self._events = []
        self._items = []
        self._id = order_id
        self._customer_id = customer_id
        self._total = Money(0, "INR")
        self._status = OrderStatus.DRAFT

    def add_item(self, name, price):
        self._items.append(name)
        self._total = self._total.add(price)

    def place(self):
        if not self._items:
            raise DomainException("Cannot place an empty order")
        self._status = OrderStatus.PLACED
        self._events.append(OrderPlaced(self._id, self._customer_id, self._total, datetime.now(timezone.utc)))

    def get_status(self):
        return self._status

    def pull_events(self):
        result = list(self._events)
        self._events.clear()
        return result


def main():
    order = Order(OrderId("ORD-42"), CustomerId("CUST-7"))
    try:
        order.place()
    except DomainException as e:
        print("Error: " + str(e))

    order.add_item("Keyboard", Money(1500, "INR"))
    order.add_item("Mouse", Money(700, "INR"))
    order.place()
    print("Status: " + order.get_status().name)

    events = order.pull_events()
    print(f"Events pulled: {len(events)}")
    for event in events:
        if isinstance(event, OrderPlaced):
            print(f"OrderPlaced {event.order_id.value} for {event.customer_id.value} total {event.total}")
    print(f"Events left: {len(order.pull_events())}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class DomainEvent {
public:
    virtual ~DomainEvent() = default;
};

enum class OrderStatus { DRAFT, PLACED };

string statusName(OrderStatus s) {
    return s == OrderStatus::DRAFT ? "DRAFT" : "PLACED";
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class OrderId {
private:
    string id;

public:
    explicit OrderId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
};

class CustomerId {
private:
    string id;

public:
    explicit CustomerId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
};

class Money {
private:
    long long amount;
    string currency;

public:
    Money(long long amount, string currency) : amount(amount), currency(std::move(currency)) {}
    Money add(const Money& other) const { return Money(amount + other.amount, currency); }
    string toString() const { return to_string(amount) + " " + currency; }
};

// Domain Event — immutable, past-tense name
class OrderPlaced : public DomainEvent {
public:
    const OrderId orderId;
    const CustomerId customerId;
    const Money total;
    const chrono::system_clock::time_point occurredAt;

    OrderPlaced(OrderId orderId, CustomerId customerId, Money total,
                chrono::system_clock::time_point occurredAt)
        : orderId(orderId), customerId(customerId), total(total), occurredAt(occurredAt) {}
};

// Aggregate fires the event when something significant happens
class Order {
private:
    vector<shared_ptr<DomainEvent>> events;
    vector<string> items;
    OrderId id;
    CustomerId customerId;
    Money total = Money(0, "INR");
    OrderStatus status = OrderStatus::DRAFT;

public:
    Order(OrderId id, CustomerId customerId) : id(std::move(id)), customerId(std::move(customerId)) {}

    void addItem(const string& name, const Money& price) {
        items.push_back(name);
        total = total.add(price);
    }

    void place() {
        if (items.empty())
            throw DomainException("Cannot place an empty order");
        status = OrderStatus::PLACED;
        events.push_back(make_shared<OrderPlaced>(id, customerId, total, chrono::system_clock::now()));
    }

    OrderStatus getStatus() const {
        return status;
    }

    vector<shared_ptr<DomainEvent>> pullEvents() {
        vector<shared_ptr<DomainEvent>> result = events;
        events.clear();
        return result;
    }
};

int main() {
    Order order(OrderId("ORD-42"), CustomerId("CUST-7"));
    try {
        order.place();
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }

    order.addItem("Keyboard", Money(1500, "INR"));
    order.addItem("Mouse", Money(700, "INR"));
    order.place();
    cout << "Status: " << statusName(order.getStatus()) << endl;

    vector<shared_ptr<DomainEvent>> events = order.pullEvents();
    cout << "Events pulled: " << events.size() << endl;
    for (const auto& event : events) {
        auto placed = dynamic_pointer_cast<OrderPlaced>(event);
        if (placed) {
            cout << "OrderPlaced " << placed->orderId.value()
                 << " for " << placed->customerId.value()
                 << " total " << placed->total.toString() << endl;
        }
    }
    cout << "Events left: " << order.pullEvents().size() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface DomainEvent { }

enum OrderStatus { DRAFT, PLACED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

sealed class OrderId
{
    private readonly string value;
    public OrderId(string value) { this.value = value; }
    public string Value { get { return value; } }
}

sealed class CustomerId
{
    private readonly string value;
    public CustomerId(string value) { this.value = value; }
    public string Value { get { return value; } }
}

sealed class Money
{
    private readonly long amount;
    private readonly string currency;

    public Money(long amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public Money Add(Money other) { return new Money(amount + other.amount, currency); }

    public override string ToString() { return amount + " " + currency; }
}

sealed class OrderPlaced : DomainEvent
{
    public OrderId OrderId { get; private set; }
    public CustomerId CustomerId { get; private set; }
    public Money Total { get; private set; }
    public DateTime OccurredAt { get; private set; }

    public OrderPlaced(OrderId orderId, CustomerId customerId, Money total, DateTime occurredAt)
    {
        OrderId = orderId;
        CustomerId = customerId;
        Total = total;
        OccurredAt = occurredAt;
    }
}

class Order
{
    private readonly List<DomainEvent> events = new List<DomainEvent>();
    private readonly List<string> items = new List<string>();
    private readonly OrderId id;
    private readonly CustomerId customerId;
    private Money total = new Money(0, "INR");
    private OrderStatus status = OrderStatus.DRAFT;

    public Order(OrderId id, CustomerId customerId)
    {
        this.id = id;
        this.customerId = customerId;
    }

    public void AddItem(string name, Money price)
    {
        items.Add(name);
        total = total.Add(price);
    }

    public void Place()
    {
        if (items.Count == 0)
            throw new DomainException("Cannot place an empty order");
        status = OrderStatus.PLACED;
        events.Add(new OrderPlaced(id, customerId, total, DateTime.UtcNow));
    }

    public OrderStatus GetStatus()
    {
        return status;
    }

    public List<DomainEvent> PullEvents()
    {
        List<DomainEvent> result = new List<DomainEvent>(events);
        events.Clear();
        return result;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Order order = new Order(new OrderId("ORD-42"), new CustomerId("CUST-7"));
        try
        {
            order.Place();
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }

        order.AddItem("Keyboard", new Money(1500, "INR"));
        order.AddItem("Mouse", new Money(700, "INR"));
        order.Place();
        Console.WriteLine("Status: " + order.GetStatus());

        List<DomainEvent> events = order.PullEvents();
        Console.WriteLine("Events pulled: " + events.Count);
        foreach (DomainEvent domainEvent in events)
        {
            OrderPlaced placed = domainEvent as OrderPlaced;
            if (placed != null)
            {
                Console.WriteLine("OrderPlaced " + placed.OrderId.Value
                    + " for " + placed.CustomerId.Value
                    + " total " + placed.Total);
            }
        }
        Console.WriteLine("Events left: " + order.PullEvents().Count);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type DomainEvent interface{}

type OrderStatus int

const (
	Draft OrderStatus = iota
	Placed
)

func (s OrderStatus) String() string {
	if s == Draft {
		return "DRAFT"
	}
	return "PLACED"
}

type OrderId struct {
	value string
}

type CustomerId struct {
	value string
}

type Money struct {
	amount   int64
	currency string
}

func (m Money) Add(other Money) Money {
	return Money{m.amount + other.amount, m.currency}
}

func (m Money) String() string {
	return fmt.Sprintf("%d %s", m.amount, m.currency)
}

type OrderPlaced struct {
	OrderId    OrderId
	CustomerId CustomerId
	Total      Money
	OccurredAt time.Time
}

type Order struct {
	events     []DomainEvent
	items      []string
	id         OrderId
	customerId CustomerId
	total      Money
	status     OrderStatus
}

func NewOrder(id OrderId, customerId CustomerId) *Order {
	return &Order{id: id, customerId: customerId, total: Money{0, "INR"}, status: Draft}
}

func (o *Order) AddItem(name string, price Money) {
	o.items = append(o.items, name)
	o.total = o.total.Add(price)
}

func (o *Order) Place() error {
	if len(o.items) == 0 {
		return errors.New("Cannot place an empty order")
	}
	o.status = Placed
	o.events = append(o.events, OrderPlaced{o.id, o.customerId, o.total, time.Now()})
	return nil
}

func (o *Order) Status() OrderStatus {
	return o.status
}

func (o *Order) PullEvents() []DomainEvent {
	result := make([]DomainEvent, len(o.events))
	copy(result, o.events)
	o.events = nil
	return result
}

func main() {
	order := NewOrder(OrderId{"ORD-42"}, CustomerId{"CUST-7"})
	if err := order.Place(); err != nil {
		fmt.Println("Error: " + err.Error())
	}

	order.AddItem("Keyboard", Money{1500, "INR"})
	order.AddItem("Mouse", Money{700, "INR"})
	order.Place()
	fmt.Println("Status:", order.Status())

	events := order.PullEvents()
	fmt.Println("Events pulled:", len(events))
	for _, event := range events {
		if placed, ok := event.(OrderPlaced); ok {
			fmt.Printf("OrderPlaced %s for %s total %s\n", placed.OrderId.value, placed.CustomerId.value, placed.Total)
		}
	}
	fmt.Println("Events left:", len(order.PullEvents()))
}
```

---

## 9. Repositories: Accessing the Domain

A repository provides the illusion that you have an **in-memory collection of domain objects**. It hides all the database details SQL, JPA, network calls from the domain model. The domain only sees a clean collection interface.

> **Note**
> 
> **ANALOGY: A LIBRARY CATALOGUE**
> 
> When you ask a librarian "do you have any books on distributed systems?", you don't need to know which shelf they're on, which database they use, or how the catalogue is organised. 
> 
> You get the books. The repository is the librarian an interface that gives your domain objects without exposing how or where they're stored.

---

![image.png](../images/domain-models/1780727528317-547469747.png)

A **Repository** acts as a bridge between the **Domain Model** and the **Database**. The domain model does not directly interact with database tables or SQL queries. Instead, it communicates with the repository.

When the application needs to save or retrieve an object such as an Order or Customer, it asks the Repository. The Repository then handles all database operations behind the scenes.

For example, instead of writing:

> SELECT * FROM orders WHERE id = 1

inside business logic, you simply call:

> orderRepository.findById(1)

The Repository fetches the data from the database and returns a domain object.

The Repository hides database details so the domain focuses only on business rules.

**java**

```java
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

public class Main {
    public static void main(String[] args) {
        OrderRepository repository = new JpaOrderRepository(new OrderJpaRepository());
        repository.save(new Order(new OrderId("ORD-1"), new CustomerId("CUST-7"), 1200));
        repository.save(new Order(new OrderId("ORD-2"), new CustomerId("CUST-7"), 800));
        repository.save(new Order(new OrderId("ORD-3"), new CustomerId("CUST-9"), 450));

        Optional<Order> found = repository.findById(new OrderId("ORD-2"));
        System.out.println("Found: " + found.map(Order::describe).orElse("none"));

        List<Order> orders = repository.findByCustomer(new CustomerId("CUST-7"));
        System.out.println("CUST-7 orders: " + orders.size());
        for (Order order : orders) {
            System.out.println("  " + order.describe());
        }

        repository.delete(new OrderId("ORD-1"));
        System.out.println("ORD-1 after delete: " + repository.findById(new OrderId("ORD-1")).map(Order::describe).orElse("none"));
    }
}

final class OrderId {
    private final String value;
    OrderId(String value) { this.value = value; }
    public String value() { return value; }
}

final class CustomerId {
    private final String value;
    CustomerId(String value) { this.value = value; }
    public String value() { return value; }
}

class Order {
    private final OrderId id;
    private final CustomerId customerId;
    private final long total;

    Order(OrderId id, CustomerId customerId, long total) {
        this.id = id;
        this.customerId = customerId;
        this.total = total;
    }

    public OrderId getId() { return id; }
    public CustomerId getCustomerId() { return customerId; }
    public long getTotal() { return total; }

    public String describe() {
        return id.value() + " for " + customerId.value() + " total " + total + " INR";
    }
}

class OrderEntity {
    String id;
    String customerId;
    long totalAmount;
}

class OrderMapper {
    static OrderEntity toEntity(Order order) {
        OrderEntity entity = new OrderEntity();
        entity.id = order.getId().value();
        entity.customerId = order.getCustomerId().value();
        entity.totalAmount = order.getTotal();
        return entity;
    }

    static Order toDomain(OrderEntity entity) {
        return new Order(new OrderId(entity.id), new CustomerId(entity.customerId), entity.totalAmount);
    }
}

class OrderJpaRepository {
    private final Map<String, OrderEntity> table = new LinkedHashMap<>();

    public void save(OrderEntity entity) {
        table.put(entity.id, entity);
        System.out.println("DB row saved: " + entity.id);
    }

    public Optional<OrderEntity> findById(String id) {
        return Optional.ofNullable(table.get(id));
    }

    public List<OrderEntity> findAllByCustomerId(String customerId) {
        List<OrderEntity> rows = new ArrayList<>();
        for (OrderEntity entity : table.values()) {
            if (entity.customerId.equals(customerId)) rows.add(entity);
        }
        return rows;
    }

    public void deleteById(String id) {
        table.remove(id);
        System.out.println("DB row deleted: " + id);
    }
}

// Repository interface — lives in the domain layer
interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(OrderId id);
    List<Order>     findByCustomer(CustomerId customerId);
    void            delete(OrderId id);
}

// Implementation — lives in the infrastructure layer (hides DB details)
class JpaOrderRepository implements OrderRepository {
    private final OrderJpaRepository jpaRepo;  // Spring Data JPA

    JpaOrderRepository(OrderJpaRepository jpaRepo) {
        this.jpaRepo = jpaRepo;
    }

    @Override
    public void save(Order order) {
        OrderEntity entity = OrderMapper.toEntity(order);  // map domain → DB
        jpaRepo.save(entity);
    }

    @Override
    public Optional<Order> findById(OrderId id) {
        return jpaRepo.findById(id.value())
                      .map(OrderMapper::toDomain);  // map DB → domain
    }

    @Override
    public List<Order> findByCustomer(CustomerId customerId) {
        return jpaRepo.findAllByCustomerId(customerId.value()).stream()
                      .map(OrderMapper::toDomain)
                      .collect(Collectors.toCollection(ArrayList::new));
    }

    @Override
    public void delete(OrderId id) {
        jpaRepo.deleteById(id.value());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import List, Optional


@dataclass(frozen=True)
class OrderId:
    value: str


@dataclass(frozen=True)
class CustomerId:
    value: str


class Order:
    def __init__(self, order_id, customer_id, total):
        self._id = order_id
        self._customer_id = customer_id
        self._total = total

    def get_id(self):
        return self._id

    def get_customer_id(self):
        return self._customer_id

    def get_total(self):
        return self._total

    def describe(self):
        return f"{self._id.value} for {self._customer_id.value} total {self._total} INR"


@dataclass
class OrderEntity:
    id: str
    customer_id: str
    total_amount: int


class OrderMapper:
    @staticmethod
    def to_entity(order):
        return OrderEntity(order.get_id().value, order.get_customer_id().value, order.get_total())

    @staticmethod
    def to_domain(entity):
        return Order(OrderId(entity.id), CustomerId(entity.customer_id), entity.total_amount)


class OrderJpaRepository:
    def __init__(self):
        self._table = {}

    def save(self, entity):
        self._table[entity.id] = entity
        print(f"DB row saved: {entity.id}")

    def find_by_id(self, row_id):
        return self._table.get(row_id)

    def find_all_by_customer_id(self, customer_id):
        return [row for row in self._table.values() if row.customer_id == customer_id]

    def delete_by_id(self, row_id):
        self._table.pop(row_id, None)
        print(f"DB row deleted: {row_id}")


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order: Order) -> None:
        pass

    @abstractmethod
    def find_by_id(self, order_id: OrderId) -> Optional[Order]:
        pass

    @abstractmethod
    def find_by_customer(self, customer_id: CustomerId) -> List[Order]:
        pass

    @abstractmethod
    def delete(self, order_id: OrderId) -> None:
        pass


class JpaOrderRepository(OrderRepository):
    def __init__(self, jpa_repo):
        self._jpa_repo = jpa_repo

    def save(self, order):
        entity = OrderMapper.to_entity(order)
        self._jpa_repo.save(entity)

    def find_by_id(self, order_id):
        entity = self._jpa_repo.find_by_id(order_id.value)
        return None if entity is None else OrderMapper.to_domain(entity)

    def find_by_customer(self, customer_id):
        return [OrderMapper.to_domain(e) for e in self._jpa_repo.find_all_by_customer_id(customer_id.value)]

    def delete(self, order_id):
        self._jpa_repo.delete_by_id(order_id.value)


def describe_or_none(order):
    return "none" if order is None else order.describe()


def main():
    repository = JpaOrderRepository(OrderJpaRepository())
    repository.save(Order(OrderId("ORD-1"), CustomerId("CUST-7"), 1200))
    repository.save(Order(OrderId("ORD-2"), CustomerId("CUST-7"), 800))
    repository.save(Order(OrderId("ORD-3"), CustomerId("CUST-9"), 450))

    print("Found: " + describe_or_none(repository.find_by_id(OrderId("ORD-2"))))

    orders = repository.find_by_customer(CustomerId("CUST-7"))
    print(f"CUST-7 orders: {len(orders)}")
    for order in orders:
        print("  " + order.describe())

    repository.delete(OrderId("ORD-1"))
    print("ORD-1 after delete: " + describe_or_none(repository.find_by_id(OrderId("ORD-1"))))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <optional>
#include <string>
#include <vector>
using namespace std;

class OrderId {
private:
    string id;

public:
    explicit OrderId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
};

class CustomerId {
private:
    string id;

public:
    explicit CustomerId(string value) : id(std::move(value)) {}
    const string& value() const { return id; }
};

class Order {
private:
    OrderId id;
    CustomerId customerId;
    long long total;

public:
    Order(OrderId id, CustomerId customerId, long long total)
        : id(std::move(id)), customerId(std::move(customerId)), total(total) {}

    const OrderId& getId() const { return id; }
    const CustomerId& getCustomerId() const { return customerId; }
    long long getTotal() const { return total; }

    string describe() const {
        return id.value() + " for " + customerId.value() + " total " + to_string(total) + " INR";
    }
};

struct OrderEntity {
    string id;
    string customerId;
    long long totalAmount;
};

class OrderMapper {
public:
    static OrderEntity toEntity(const Order& order) {
        return OrderEntity{order.getId().value(), order.getCustomerId().value(), order.getTotal()};
    }

    static Order toDomain(const OrderEntity& entity) {
        return Order(OrderId(entity.id), CustomerId(entity.customerId), entity.totalAmount);
    }
};

class OrderJpaRepository {
private:
    vector<OrderEntity> table;

public:
    void save(const OrderEntity& entity) {
        for (auto& row : table) {
            if (row.id == entity.id) {
                row = entity;
                cout << "DB row saved: " << entity.id << endl;
                return;
            }
        }
        table.push_back(entity);
        cout << "DB row saved: " << entity.id << endl;
    }

    optional<OrderEntity> findById(const string& id) const {
        for (const auto& row : table) {
            if (row.id == id) return row;
        }
        return nullopt;
    }

    vector<OrderEntity> findAllByCustomerId(const string& customerId) const {
        vector<OrderEntity> rows;
        for (const auto& row : table) {
            if (row.customerId == customerId) rows.push_back(row);
        }
        return rows;
    }

    void deleteById(const string& id) {
        for (auto it = table.begin(); it != table.end(); ++it) {
            if (it->id == id) {
                table.erase(it);
                break;
            }
        }
        cout << "DB row deleted: " << id << endl;
    }
};

// Repository interface — lives in the domain layer
class OrderRepository {
public:
    virtual void save(const Order& order) = 0;
    virtual optional<Order> findById(const OrderId& id) = 0;
    virtual vector<Order> findByCustomer(const CustomerId& customerId) = 0;
    virtual void deleteById(const OrderId& id) = 0;
    virtual ~OrderRepository() = default;
};

// Implementation — lives in the infrastructure layer (hides DB details)
class JpaOrderRepository : public OrderRepository {
private:
    OrderJpaRepository& jpaRepo;  // ORM-backed repository

public:
    explicit JpaOrderRepository(OrderJpaRepository& jpaRepo) : jpaRepo(jpaRepo) {}

    void save(const Order& order) override {
        OrderEntity entity = OrderMapper::toEntity(order);  // map domain → DB
        jpaRepo.save(entity);
    }

    optional<Order> findById(const OrderId& id) override {
        auto entity = jpaRepo.findById(id.value());
        if (!entity.has_value()) return nullopt;
        return OrderMapper::toDomain(entity.value());  // map DB → domain
    }

    vector<Order> findByCustomer(const CustomerId& customerId) override {
        vector<Order> orders;
        for (const auto& entity : jpaRepo.findAllByCustomerId(customerId.value())) {
            orders.push_back(OrderMapper::toDomain(entity));
        }
        return orders;
    }

    void deleteById(const OrderId& id) override {
        jpaRepo.deleteById(id.value());
    }
};

string describeOrNone(const optional<Order>& order) {
    return order.has_value() ? order->describe() : "none";
}

int main() {
    OrderJpaRepository jpaRepo;
    JpaOrderRepository jpaRepository(jpaRepo);
    OrderRepository& repository = jpaRepository;
    repository.save(Order(OrderId("ORD-1"), CustomerId("CUST-7"), 1200));
    repository.save(Order(OrderId("ORD-2"), CustomerId("CUST-7"), 800));
    repository.save(Order(OrderId("ORD-3"), CustomerId("CUST-9"), 450));

    cout << "Found: " << describeOrNone(repository.findById(OrderId("ORD-2"))) << endl;

    vector<Order> orders = repository.findByCustomer(CustomerId("CUST-7"));
    cout << "CUST-7 orders: " << orders.size() << endl;
    for (const auto& order : orders) {
        cout << "  " << order.describe() << endl;
    }

    repository.deleteById(OrderId("ORD-1"));
    cout << "ORD-1 after delete: " << describeOrNone(repository.findById(OrderId("ORD-1"))) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

sealed class OrderId
{
    private readonly string value;
    public OrderId(string value) { this.value = value; }
    public string Value { get { return value; } }
}

sealed class CustomerId
{
    private readonly string value;
    public CustomerId(string value) { this.value = value; }
    public string Value { get { return value; } }
}

class Order
{
    private readonly OrderId id;
    private readonly CustomerId customerId;
    private readonly long total;

    public Order(OrderId id, CustomerId customerId, long total)
    {
        this.id = id;
        this.customerId = customerId;
        this.total = total;
    }

    public OrderId GetId() { return id; }
    public CustomerId GetCustomerId() { return customerId; }
    public long GetTotal() { return total; }

    public string Describe()
    {
        return id.Value + " for " + customerId.Value + " total " + total + " INR";
    }
}

class OrderEntity
{
    public string Id;
    public string CustomerId;
    public long TotalAmount;
}

static class OrderMapper
{
    public static OrderEntity ToEntity(Order order)
    {
        OrderEntity entity = new OrderEntity();
        entity.Id = order.GetId().Value;
        entity.CustomerId = order.GetCustomerId().Value;
        entity.TotalAmount = order.GetTotal();
        return entity;
    }

    public static Order ToDomain(OrderEntity entity)
    {
        return new Order(new OrderId(entity.Id), new CustomerId(entity.CustomerId), entity.TotalAmount);
    }
}

class OrderJpaRepository
{
    private readonly List<OrderEntity> table = new List<OrderEntity>();

    public void Save(OrderEntity entity)
    {
        int index = table.FindIndex(row => row.Id == entity.Id);
        if (index >= 0) table[index] = entity;
        else table.Add(entity);
        Console.WriteLine("DB row saved: " + entity.Id);
    }

    public OrderEntity FindById(string id)
    {
        return table.FirstOrDefault(row => row.Id == id);
    }

    public List<OrderEntity> FindAllByCustomerId(string customerId)
    {
        return table.Where(row => row.CustomerId == customerId).ToList();
    }

    public void DeleteById(string id)
    {
        table.RemoveAll(row => row.Id == id);
        Console.WriteLine("DB row deleted: " + id);
    }
}

interface OrderRepository
{
    void Save(Order order);
    Order FindById(OrderId id);
    List<Order> FindByCustomer(CustomerId customerId);
    void Delete(OrderId id);
}

class JpaOrderRepository : OrderRepository
{
    private readonly OrderJpaRepository jpaRepo;

    public JpaOrderRepository(OrderJpaRepository jpaRepo)
    {
        this.jpaRepo = jpaRepo;
    }

    public void Save(Order order)
    {
        OrderEntity entity = OrderMapper.ToEntity(order);
        jpaRepo.Save(entity);
    }

    public Order FindById(OrderId id)
    {
        OrderEntity entity = jpaRepo.FindById(id.Value);
        return entity == null ? null : OrderMapper.ToDomain(entity);
    }

    public List<Order> FindByCustomer(CustomerId customerId)
    {
        return jpaRepo.FindAllByCustomerId(customerId.Value)
            .Select(e => OrderMapper.ToDomain(e))
            .ToList();
    }

    public void Delete(OrderId id)
    {
        jpaRepo.DeleteById(id.Value);
    }
}

class Program
{
    static string DescribeOrNone(Order order)
    {
        return order == null ? "none" : order.Describe();
    }

    static void Main(string[] args)
    {
        OrderRepository repository = new JpaOrderRepository(new OrderJpaRepository());
        repository.Save(new Order(new OrderId("ORD-1"), new CustomerId("CUST-7"), 1200));
        repository.Save(new Order(new OrderId("ORD-2"), new CustomerId("CUST-7"), 800));
        repository.Save(new Order(new OrderId("ORD-3"), new CustomerId("CUST-9"), 450));

        Console.WriteLine("Found: " + DescribeOrNone(repository.FindById(new OrderId("ORD-2"))));

        List<Order> orders = repository.FindByCustomer(new CustomerId("CUST-7"));
        Console.WriteLine("CUST-7 orders: " + orders.Count);
        foreach (Order order in orders)
        {
            Console.WriteLine("  " + order.Describe());
        }

        repository.Delete(new OrderId("ORD-1"));
        Console.WriteLine("ORD-1 after delete: " + DescribeOrNone(repository.FindById(new OrderId("ORD-1"))));
    }
}
```

**go**

```go
package main

import "fmt"

type OrderId struct {
	value string
}

type CustomerId struct {
	value string
}

type Order struct {
	id         OrderId
	customerId CustomerId
	total      int64
}

func (o *Order) Id() OrderId {
	return o.id
}

func (o *Order) CustomerId() CustomerId {
	return o.customerId
}

func (o *Order) Total() int64 {
	return o.total
}

func (o *Order) Describe() string {
	return fmt.Sprintf("%s for %s total %d INR", o.id.value, o.customerId.value, o.total)
}

type OrderEntity struct {
	Id          string
	CustomerId  string
	TotalAmount int64
}

func ToEntity(order *Order) OrderEntity {
	return OrderEntity{order.Id().value, order.CustomerId().value, order.Total()}
}

func ToDomain(entity OrderEntity) *Order {
	return &Order{OrderId{entity.Id}, CustomerId{entity.CustomerId}, entity.TotalAmount}
}

type OrderJpaRepository struct {
	table []OrderEntity
}

func (r *OrderJpaRepository) Save(entity OrderEntity) {
	replaced := false
	for i, row := range r.table {
		if row.Id == entity.Id {
			r.table[i] = entity
			replaced = true
		}
	}
	if !replaced {
		r.table = append(r.table, entity)
	}
	fmt.Println("DB row saved: " + entity.Id)
}

func (r *OrderJpaRepository) FindById(id string) (OrderEntity, bool) {
	for _, row := range r.table {
		if row.Id == id {
			return row, true
		}
	}
	return OrderEntity{}, false
}

func (r *OrderJpaRepository) FindAllByCustomerId(customerId string) []OrderEntity {
	var rows []OrderEntity
	for _, row := range r.table {
		if row.CustomerId == customerId {
			rows = append(rows, row)
		}
	}
	return rows
}

func (r *OrderJpaRepository) DeleteById(id string) {
	kept := r.table[:0]
	for _, row := range r.table {
		if row.Id != id {
			kept = append(kept, row)
		}
	}
	r.table = kept
	fmt.Println("DB row deleted: " + id)
}

type OrderRepository interface {
	Save(order *Order)
	FindById(id OrderId) *Order
	FindByCustomer(customerId CustomerId) []*Order
	Delete(id OrderId)
}

type JpaOrderRepository struct {
	jpaRepo *OrderJpaRepository
}

func (r *JpaOrderRepository) Save(order *Order) {
	entity := ToEntity(order)
	r.jpaRepo.Save(entity)
}

func (r *JpaOrderRepository) FindById(id OrderId) *Order {
	entity, ok := r.jpaRepo.FindById(id.value)
	if !ok {
		return nil
	}
	return ToDomain(entity)
}

func (r *JpaOrderRepository) FindByCustomer(customerId CustomerId) []*Order {
	var orders []*Order
	for _, entity := range r.jpaRepo.FindAllByCustomerId(customerId.value) {
		orders = append(orders, ToDomain(entity))
	}
	return orders
}

func (r *JpaOrderRepository) Delete(id OrderId) {
	r.jpaRepo.DeleteById(id.value)
}

func describeOrNone(order *Order) string {
	if order == nil {
		return "none"
	}
	return order.Describe()
}

func main() {
	var repository OrderRepository = &JpaOrderRepository{&OrderJpaRepository{}}
	repository.Save(&Order{OrderId{"ORD-1"}, CustomerId{"CUST-7"}, 1200})
	repository.Save(&Order{OrderId{"ORD-2"}, CustomerId{"CUST-7"}, 800})
	repository.Save(&Order{OrderId{"ORD-3"}, CustomerId{"CUST-9"}, 450})

	fmt.Println("Found: " + describeOrNone(repository.FindById(OrderId{"ORD-2"})))

	orders := repository.FindByCustomer(CustomerId{"CUST-7"})
	fmt.Println("CUST-7 orders:", len(orders))
	for _, order := range orders {
		fmt.Println("  " + order.Describe())
	}

	repository.Delete(OrderId{"ORD-1"})
	fmt.Println("ORD-1 after delete: " + describeOrNone(repository.FindById(OrderId{"ORD-1"})))
}
```

**ONE REPOSITORY PER AGGREGATE ROOT**

You create a repository for the aggregate root not for every entity inside the aggregate. There's an `OrderRepository`, not an `OrderItemRepository`. OrderItems are accessed through their root Order. This enforces aggregate boundaries at the persistence level too.

---

## 10. A Complete Example: E-Commerce Order Domain

Putting it all together. Here's what a well-modelled e-commerce order domain looks like, using all six building blocks.

![image.png](../images/domain-models/1780727528416-376297285.png)

This diagram shows how **all Domain-Driven Design (DDD) building blocks work together** in a real-world **E-Commerce Order System**.

At the center is the **Order Aggregate Root**, which is the main business object. Whenever someone places an order, all changes must go through the Order Aggregate Root. It acts as the gatekeeper of the entire Order Aggregate.

The **Customer Entity** represents the customer placing the order. It is an Entity because it has a unique identity (Customer ID) that remains the same even if customer details change.

- The OrderItem Entity** represents products inside the order. Each order item has its own identity and belongs to the Order Aggregate.
- The Money Value Object** represents prices and amounts. It has no identity and is defined only by its value, such as ₹500 or $20.
- The ShippingAddress Value Object** represents where the order should be delivered. Since an address is just a value and has no identity, it is modeled as a Value Object.
- The Pricing Service (Domain Service)** contains business logic that doesn't naturally belong to a single object. For example, calculating discounts, taxes, coupon codes, or final pricing. Instead of putting this logic inside Order or Customer, it is placed in a Domain Service.
- The Order Repository** is responsible for saving and loading Order Aggregates from the database. The Order Aggregate never talks directly to the database. It uses the Repository.

When the order is successfully created, an **OrderPlaced Domain Event** is generated. This event tells the rest of the system:

> "An order has been placed."

Other services can then react to this event, such as:

- Sending a confirmation email
- Updating inventory
- Creating a shipment
- Generating an invoice

**So the complete flow is:**

Customer places an order → Pricing Service calculates price → Order Aggregate creates and validates the order → Repository saves the order → OrderPlaced event is published → Other systems react to the event.

This diagram combines all six DDD building blocks:

- **Entity** → Customer, OrderItem
- **Value Object** → Money, ShippingAddress
- **Aggregate** → Order Aggregate
- **Domain Service** → Pricing Service
- **Repository** → Order Repository
- **Domain Event** → OrderPlaced

**In one sentence:**

> The Order Aggregate sits at the center of the domain, uses Value Objects and Entities to represent business data, Domain Services for business logic, Repositories for persistence, and Domain Events to notify the rest of the system when something important happens.

---

## 11. Common Mistakes

Even with the right DDD concepts, a few common mistakes can make the domain model difficult to maintain, scale, and evolve.

### Mistake 1: Anemic Domain Model

The most common and most damaging mistake. Classes have only fields and getters/setters all the logic lives in services. The domain model is a dumb data bag. This is essentially procedural programming dressed up as OOP.

**ANEMIC: ORDER HAS NO BEHAVIOUR, LOGIC IS SCATTERED IN SERVICES**

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();

        Order placed = new Order();
        placed.setStatus("PLACED");
        service.cancelOrder(placed);
        System.out.println("Placed order after cancel: " + placed.getStatus());

        Order shipped = new Order();
        shipped.setStatus("SHIPPED");
        service.cancelOrder(shipped);
        System.out.println("Shipped order after cancel: " + shipped.getStatus());

        shipped.setStatus("CANCELLED");
        System.out.println("Setter skips the rule: " + shipped.getStatus());
    }
}

class Order {
    private String status;
    public String getStatus() { return status; }
    public void   setStatus(String s) { status = s; }  // no rules!
}

class OrderService {
    public void cancelOrder(Order order) {
        // Business rule buried in a service, not the model
        if (!order.getStatus().equals("SHIPPED"))
            order.setStatus("CANCELLED");
    }
}
```

**python**

```python
class Order:
    def __init__(self):
        self._status = None

    def get_status(self):
        return self._status

    def set_status(self, s):
        self._status = s


class OrderService:
    def cancel_order(self, order):
        if order.get_status() != "SHIPPED":
            order.set_status("CANCELLED")


def main():
    service = OrderService()

    placed = Order()
    placed.set_status("PLACED")
    service.cancel_order(placed)
    print("Placed order after cancel: " + placed.get_status())

    shipped = Order()
    shipped.set_status("SHIPPED")
    service.cancel_order(shipped)
    print("Shipped order after cancel: " + shipped.get_status())

    shipped.set_status("CANCELLED")
    print("Setter skips the rule: " + shipped.get_status())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Order {
private:
    string status;
public:
    string getStatus() { return status; }
    void   setStatus(string s) { status = s; }  // no rules!
};

class OrderService {
public:
    void cancelOrder(Order& order) {
        // Business rule buried in a service, not the model
        if (order.getStatus() != "SHIPPED")
            order.setStatus("CANCELLED");
    }
};

int main() {
    OrderService service;

    Order placed;
    placed.setStatus("PLACED");
    service.cancelOrder(placed);
    cout << "Placed order after cancel: " << placed.getStatus() << endl;

    Order shipped;
    shipped.setStatus("SHIPPED");
    service.cancelOrder(shipped);
    cout << "Shipped order after cancel: " << shipped.getStatus() << endl;

    shipped.setStatus("CANCELLED");
    cout << "Setter skips the rule: " << shipped.getStatus() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Order
{
    private string status;
    public string GetStatus() { return status; }
    public void SetStatus(string s) { status = s; }
}

class OrderService
{
    public void CancelOrder(Order order)
    {
        if (order.GetStatus() != "SHIPPED")
            order.SetStatus("CANCELLED");
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();

        Order placed = new Order();
        placed.SetStatus("PLACED");
        service.CancelOrder(placed);
        Console.WriteLine("Placed order after cancel: " + placed.GetStatus());

        Order shipped = new Order();
        shipped.SetStatus("SHIPPED");
        service.CancelOrder(shipped);
        Console.WriteLine("Shipped order after cancel: " + shipped.GetStatus());

        shipped.SetStatus("CANCELLED");
        Console.WriteLine("Setter skips the rule: " + shipped.GetStatus());
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	status string
}

func (o *Order) Status() string {
	return o.status
}

func (o *Order) SetStatus(s string) {
	o.status = s
}

type OrderService struct{}

func (OrderService) CancelOrder(order *Order) {
	if order.Status() != "SHIPPED" {
		order.SetStatus("CANCELLED")
	}
}

func main() {
	service := OrderService{}

	placed := &Order{}
	placed.SetStatus("PLACED")
	service.CancelOrder(placed)
	fmt.Println("Placed order after cancel: " + placed.Status())

	shipped := &Order{}
	shipped.SetStatus("SHIPPED")
	service.CancelOrder(shipped)
	fmt.Println("Shipped order after cancel: " + shipped.Status())

	shipped.SetStatus("CANCELLED")
	fmt.Println("Setter skips the rule: " + shipped.Status())
}
```

**RICH DOMAIN MODEL: RULES LIVE IN THE OBJECT**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order placed = new Order(OrderStatus.PLACED);
        placed.cancel();
        System.out.println("Placed order after cancel: " + placed.getStatus());

        Order shipped = new Order(OrderStatus.SHIPPED);
        try {
            shipped.cancel();
        } catch (DomainException e) {
            System.out.println("Error: " + e.getMessage());
        }
        System.out.println("Shipped order status: " + shipped.getStatus());
    }
}

enum OrderStatus { PLACED, SHIPPED, CANCELLED }

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

class Order {
    private OrderStatus status;

    public Order(OrderStatus status) {
        this.status = status;
    }

    public void cancel() {
        if (status == OrderStatus.SHIPPED)
            throw new DomainException("Cannot cancel a shipped order");
        this.status = OrderStatus.CANCELLED;
    }

    public OrderStatus getStatus() {
        return status;
    }
}
```

**python**

```python
from enum import Enum


class OrderStatus(Enum):
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    CANCELLED = "CANCELLED"


class DomainException(Exception):
    pass


class Order:
    def __init__(self, status):
        self._status = status

    def cancel(self):
        if self._status == OrderStatus.SHIPPED:
            raise DomainException("Cannot cancel a shipped order")
        self._status = OrderStatus.CANCELLED

    def get_status(self):
        return self._status


def main():
    placed = Order(OrderStatus.PLACED)
    placed.cancel()
    print("Placed order after cancel: " + placed.get_status().name)

    shipped = Order(OrderStatus.SHIPPED)
    try:
        shipped.cancel()
    except DomainException as e:
        print("Error: " + str(e))
    print("Shipped order status: " + shipped.get_status().name)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

enum class OrderStatus { PLACED, SHIPPED, CANCELLED };

string statusName(OrderStatus s) {
    switch (s) {
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::SHIPPED: return "SHIPPED";
        default: return "CANCELLED";
    }
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class Order {
private:
    OrderStatus status;

public:
    explicit Order(OrderStatus status) : status(status) {}

    void cancel() {
        if (status == OrderStatus::SHIPPED)
            throw DomainException("Cannot cancel a shipped order");
        status = OrderStatus::CANCELLED;
    }

    OrderStatus getStatus() const {
        return status;
    }
};

int main() {
    Order placed(OrderStatus::PLACED);
    placed.cancel();
    cout << "Placed order after cancel: " << statusName(placed.getStatus()) << endl;

    Order shipped(OrderStatus::SHIPPED);
    try {
        shipped.cancel();
    } catch (const DomainException& e) {
        cout << "Error: " << e.what() << endl;
    }
    cout << "Shipped order status: " << statusName(shipped.getStatus()) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

enum OrderStatus { PLACED, SHIPPED, CANCELLED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

class Order
{
    private OrderStatus status;

    public Order(OrderStatus status)
    {
        this.status = status;
    }

    public void Cancel()
    {
        if (status == OrderStatus.SHIPPED)
            throw new DomainException("Cannot cancel a shipped order");
        status = OrderStatus.CANCELLED;
    }

    public OrderStatus GetStatus()
    {
        return status;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Order placed = new Order(OrderStatus.PLACED);
        placed.Cancel();
        Console.WriteLine("Placed order after cancel: " + placed.GetStatus());

        Order shipped = new Order(OrderStatus.SHIPPED);
        try
        {
            shipped.Cancel();
        }
        catch (DomainException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
        Console.WriteLine("Shipped order status: " + shipped.GetStatus());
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

type OrderStatus int

const (
	Placed OrderStatus = iota
	Shipped
	Cancelled
)

func (s OrderStatus) String() string {
	switch s {
	case Placed:
		return "PLACED"
	case Shipped:
		return "SHIPPED"
	default:
		return "CANCELLED"
	}
}

type Order struct {
	status OrderStatus
}

func NewOrder(status OrderStatus) *Order {
	return &Order{status: status}
}

func (o *Order) Cancel() error {
	if o.status == Shipped {
		return errors.New("Cannot cancel a shipped order")
	}
	o.status = Cancelled
	return nil
}

func (o *Order) Status() OrderStatus {
	return o.status
}

func main() {
	placed := NewOrder(Placed)
	placed.Cancel()
	fmt.Println("Placed order after cancel:", placed.Status())

	shipped := NewOrder(Shipped)
	if err := shipped.Cancel(); err != nil {
		fmt.Println("Error: " + err.Error())
	}
	fmt.Println("Shipped order status:", shipped.Status())
}
```

---

### Mistake 2: Domain model aware of persistence

Adding JPA annotations (`@Entity`, `@Column`) directly on domain objects couples your business model to the database.

A change in the DB schema forces a change in the domain object, and vice versa. Keep them separate use a dedicated persistence model.

---

### Mistake 3: Crossing aggregate boundaries directly

Holding a direct object reference to an entity inside another aggregate instead of referencing it by ID breaks aggregate isolation. The second aggregate can now bypass the first aggregate's rules by modifying its internal entities directly.

**WRONG: ORDER HOLDS A DIRECT REFERENCE TO CUSTOMER'S ADDRESS**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Customer customer = new Customer("Asha", new Address("12 MG Road", "Pune"));
        Order order = new Order(customer.getAddress());
        System.out.println("Customer lives at: " + customer.getAddress());

        order.changeShippingCity("Kolkata");
        System.out.println("Order ships to: " + order.getAddress());
        System.out.println("Customer lives at: " + customer.getAddress());
    }
}

class Address {
    private String street;
    private String city;

    Address(String street, String city) {
        this.street = street;
        this.city = city;
    }

    public void setCity(String city) { this.city = city; }

    @Override public String toString() { return street + ", " + city; }
}

class Customer {
    private final String name;
    private final Address address;

    Customer(String name, Address address) {
        this.name = name;
        this.address = address;
    }

    public Address getAddress() { return address; }
}

class Order {
    private Address address;  // direct ref to Customer's internal VO — wrong

    Order(Address address) {
        this.address = address;
    }

    public void changeShippingCity(String city) {
        address.setCity(city);
    }

    public Address getAddress() { return address; }
}
```

**python**

```python
class Address:
    def __init__(self, street, city):
        self._street = street
        self._city = city

    def set_city(self, city):
        self._city = city

    def __str__(self):
        return f"{self._street}, {self._city}"


class Customer:
    def __init__(self, name, address):
        self._name = name
        self._address = address

    def get_address(self):
        return self._address


class Order:
    def __init__(self, address):
        self._address = address

    def change_shipping_city(self, city):
        self._address.set_city(city)

    def get_address(self):
        return self._address


def main():
    customer = Customer("Asha", Address("12 MG Road", "Pune"))
    order = Order(customer.get_address())
    print(f"Customer lives at: {customer.get_address()}")

    order.change_shipping_city("Kolkata")
    print(f"Order ships to: {order.get_address()}")
    print(f"Customer lives at: {customer.get_address()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Address {
private:
    string street;
    string city;

public:
    Address(string street, string city) : street(std::move(street)), city(std::move(city)) {}
    void setCity(const string& newCity) { city = newCity; }
    string toString() const { return street + ", " + city; }
};

class Customer {
private:
    string name;
    shared_ptr<Address> address;

public:
    Customer(string name, shared_ptr<Address> address) : name(std::move(name)), address(std::move(address)) {}
    shared_ptr<Address> getAddress() const { return address; }
};

class Order {
private:
    shared_ptr<Address> address;  // direct ref to Customer's internal VO — wrong

public:
    explicit Order(shared_ptr<Address> address) : address(std::move(address)) {}
    void changeShippingCity(const string& city) { address->setCity(city); }
    shared_ptr<Address> getAddress() const { return address; }
};

int main() {
    Customer customer("Asha", make_shared<Address>("12 MG Road", "Pune"));
    Order order(customer.getAddress());
    cout << "Customer lives at: " << customer.getAddress()->toString() << endl;

    order.changeShippingCity("Kolkata");
    cout << "Order ships to: " << order.getAddress()->toString() << endl;
    cout << "Customer lives at: " << customer.getAddress()->toString() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Address
{
    private string street;
    private string city;

    public Address(string street, string city)
    {
        this.street = street;
        this.city = city;
    }

    public void SetCity(string city) { this.city = city; }

    public override string ToString() { return street + ", " + city; }
}

class Customer
{
    private readonly string name;
    private readonly Address address;

    public Customer(string name, Address address)
    {
        this.name = name;
        this.address = address;
    }

    public Address GetAddress() { return address; }
}

class Order
{
    private Address address;

    public Order(Address address)
    {
        this.address = address;
    }

    public void ChangeShippingCity(string city)
    {
        address.SetCity(city);
    }

    public Address GetAddress() { return address; }
}

class Program
{
    static void Main(string[] args)
    {
        Customer customer = new Customer("Asha", new Address("12 MG Road", "Pune"));
        Order order = new Order(customer.GetAddress());
        Console.WriteLine("Customer lives at: " + customer.GetAddress());

        order.ChangeShippingCity("Kolkata");
        Console.WriteLine("Order ships to: " + order.GetAddress());
        Console.WriteLine("Customer lives at: " + customer.GetAddress());
    }
}
```

**go**

```go
package main

import "fmt"

type Address struct {
	street string
	city   string
}

func (a *Address) SetCity(city string) {
	a.city = city
}

func (a *Address) String() string {
	return a.street + ", " + a.city
}

type Customer struct {
	name    string
	address *Address
}

func (c *Customer) Address() *Address {
	return c.address
}

type Order struct {
	address *Address
}

func (o *Order) ChangeShippingCity(city string) {
	o.address.SetCity(city)
}

func (o *Order) Address() *Address {
	return o.address
}

func main() {
	customer := &Customer{"Asha", &Address{"12 MG Road", "Pune"}}
	order := &Order{customer.Address()}
	fmt.Println("Customer lives at:", customer.Address())

	order.ChangeShippingCity("Kolkata")
	fmt.Println("Order ships to:", order.Address())
	fmt.Println("Customer lives at:", customer.Address())
}
```

**CORRECT: COPY THE ADDRESS VALUE INTO THE ORDER**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Customer customer = new Customer("Asha", new Address("12 MG Road", "Pune"));
        Order order = new Order(ShippingAddress.from(customer.getAddress()));
        System.out.println("Order ships to: " + order.getAddress());

        customer.moveTo(new Address("8 Park Street", "Kolkata"));
        System.out.println("Customer lives at: " + customer.getAddress());
        System.out.println("Order ships to: " + order.getAddress());
    }
}

final class Address {
    private final String street;
    private final String city;

    Address(String street, String city) {
        this.street = street;
        this.city = city;
    }

    public String getStreet() { return street; }
    public String getCity() { return city; }

    @Override public String toString() { return street + ", " + city; }
}

final class ShippingAddress {
    private final String street;
    private final String city;

    ShippingAddress(String street, String city) {
        this.street = street;
        this.city = city;
    }

    static ShippingAddress from(Address address) {
        return new ShippingAddress(address.getStreet(), address.getCity());
    }

    @Override public String toString() { return street + ", " + city; }
}

class Customer {
    private final String name;
    private Address address;

    Customer(String name, Address address) {
        this.name = name;
        this.address = address;
    }

    public void moveTo(Address newAddress) { this.address = newAddress; }

    public Address getAddress() { return address; }
}

class Order {
    private ShippingAddress address;  // own copy — decoupled from Customer

    Order(ShippingAddress address) {
        this.address = address;
    }

    public ShippingAddress getAddress() { return address; }
}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Address:
    street: str
    city: str

    def __str__(self):
        return f"{self.street}, {self.city}"


@dataclass(frozen=True)
class ShippingAddress:
    street: str
    city: str

    @staticmethod
    def from_address(address):
        return ShippingAddress(address.street, address.city)

    def __str__(self):
        return f"{self.street}, {self.city}"


class Customer:
    def __init__(self, name, address):
        self._name = name
        self._address = address

    def move_to(self, new_address):
        self._address = new_address

    def get_address(self):
        return self._address


class Order:
    def __init__(self, address):
        self._address = address

    def get_address(self):
        return self._address


def main():
    customer = Customer("Asha", Address("12 MG Road", "Pune"))
    order = Order(ShippingAddress.from_address(customer.get_address()))
    print(f"Order ships to: {order.get_address()}")

    customer.move_to(Address("8 Park Street", "Kolkata"))
    print(f"Customer lives at: {customer.get_address()}")
    print(f"Order ships to: {order.get_address()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Address {
private:
    string street;
    string city;

public:
    Address(string street, string city) : street(std::move(street)), city(std::move(city)) {}
    const string& getStreet() const { return street; }
    const string& getCity() const { return city; }
    string toString() const { return street + ", " + city; }
};

class ShippingAddress {
private:
    string street;
    string city;

public:
    ShippingAddress(string street, string city) : street(std::move(street)), city(std::move(city)) {}

    static ShippingAddress from(const Address& address) {
        return ShippingAddress(address.getStreet(), address.getCity());
    }

    string toString() const { return street + ", " + city; }
};

class Customer {
private:
    string name;
    Address address;

public:
    Customer(string name, Address address) : name(std::move(name)), address(std::move(address)) {}
    void moveTo(const Address& newAddress) { address = newAddress; }
    const Address& getAddress() const { return address; }
};

class Order {
private:
    ShippingAddress address;  // own copy — decoupled from Customer

public:
    explicit Order(ShippingAddress address) : address(std::move(address)) {}
    const ShippingAddress& getAddress() const { return address; }
};

int main() {
    Customer customer("Asha", Address("12 MG Road", "Pune"));
    Order order(ShippingAddress::from(customer.getAddress()));
    cout << "Order ships to: " << order.getAddress().toString() << endl;

    customer.moveTo(Address("8 Park Street", "Kolkata"));
    cout << "Customer lives at: " << customer.getAddress().toString() << endl;
    cout << "Order ships to: " << order.getAddress().toString() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

sealed class Address
{
    private readonly string street;
    private readonly string city;

    public Address(string street, string city)
    {
        this.street = street;
        this.city = city;
    }

    public string Street { get { return street; } }
    public string City { get { return city; } }

    public override string ToString() { return street + ", " + city; }
}

sealed class ShippingAddress
{
    private readonly string street;
    private readonly string city;

    public ShippingAddress(string street, string city)
    {
        this.street = street;
        this.city = city;
    }

    public static ShippingAddress From(Address address)
    {
        return new ShippingAddress(address.Street, address.City);
    }

    public override string ToString() { return street + ", " + city; }
}

class Customer
{
    private readonly string name;
    private Address address;

    public Customer(string name, Address address)
    {
        this.name = name;
        this.address = address;
    }

    public void MoveTo(Address newAddress) { address = newAddress; }

    public Address GetAddress() { return address; }
}

class Order
{
    private ShippingAddress address;

    public Order(ShippingAddress address)
    {
        this.address = address;
    }

    public ShippingAddress GetAddress() { return address; }
}

class Program
{
    static void Main(string[] args)
    {
        Customer customer = new Customer("Asha", new Address("12 MG Road", "Pune"));
        Order order = new Order(ShippingAddress.From(customer.GetAddress()));
        Console.WriteLine("Order ships to: " + order.GetAddress());

        customer.MoveTo(new Address("8 Park Street", "Kolkata"));
        Console.WriteLine("Customer lives at: " + customer.GetAddress());
        Console.WriteLine("Order ships to: " + order.GetAddress());
    }
}
```

**go**

```go
package main

import "fmt"

type Address struct {
	street string
	city   string
}

func (a Address) Street() string {
	return a.street
}

func (a Address) City() string {
	return a.city
}

func (a Address) String() string {
	return a.street + ", " + a.city
}

type ShippingAddress struct {
	street string
	city   string
}

func ShippingAddressFrom(address Address) ShippingAddress {
	return ShippingAddress{address.Street(), address.City()}
}

func (s ShippingAddress) String() string {
	return s.street + ", " + s.city
}

type Customer struct {
	name    string
	address Address
}

func (c *Customer) MoveTo(newAddress Address) {
	c.address = newAddress
}

func (c *Customer) Address() Address {
	return c.address
}

type Order struct {
	address ShippingAddress
}

func (o *Order) Address() ShippingAddress {
	return o.address
}

func main() {
	customer := &Customer{"Asha", Address{"12 MG Road", "Pune"}}
	order := &Order{ShippingAddressFrom(customer.Address())}
	fmt.Println("Order ships to:", order.Address())

	customer.MoveTo(Address{"8 Park Street", "Kolkata"})
	fmt.Println("Customer lives at:", customer.Address())
	fmt.Println("Order ships to:", order.Address())
}
```

---

### Mistake 4: One giant aggregate

Putting everything into one large aggregate

**(Customer + Order + Product + Inventory all in one)** creates a massive lock contention problem.

Every write to any part of the aggregate locks the whole thing. Keep aggregates small only group objects that truly need to be consistent together.

---

## 12. Summary

- **A domain model is a code representation of business concepts, rules, and relationships not about storage or APIs, purely about meaning.
- ****Entity:** has a unique ID, identity persists through changes, equality by ID. Business rules live as methods on the entity not in services.
- ****Value Object:** no ID, defined by attributes, immutable. Enforces domain rules at construction. Use records in Java. Replace raw primitives with meaningful VOs.
- ****Aggregate:** cluster of related objects with one root. All access goes through the root. Root enforces all invariants. One repository per aggregate root. Keep aggregates small.
- ****Domain Service:** stateless logic that doesn't fit in one entity or value object. Contains business logic only no DB calls, no HTTP.
- ****Domain Event:** an immutable fact that something happened in the domain, named in past tense. Decouples aggregates from each other.
- ****Repository:** hides persistence details from the domain. Domain sees a clean collection interface. One repository per aggregate root. Interface in domain layer; implementation in infrastructure layer.
- **Avoid the **anemic domain model** classes should have behaviour (methods encoding business rules), not just fields and setters.
- **Keep aggregates small, cross-aggregate references by ID only, and use domain events to coordinate across aggregate boundaries.
- **The domain model must not know about databases, HTTP, or external systems those are implementation details that live outside the domain layer.
