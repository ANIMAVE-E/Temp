# Value Objects vs Entities

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/value-objects-vs-entities

Every object in your system answers a fundamental question:*does this thing have an identity, or is it just a value? *Getting this distinction right is one of the most impactful design decisions you can make. It affects equality, mutability, lifecycle, and how you model your domain.

---

## 1. The Core Distinction

Before writing a single line of code, ask yourself one question about every object in your system:

**THE ONE QUESTION**

**"Do two instances with the same data represent the same thing or could they be different things?"**

- If same data = same thing → Value Object**
- If same data ≠ necessarily same thing → Entity**

![image.png](../images/value-objects-vs-entities/3465c281-8999-462f-ac24-243cc40f52f8.png)

This comes from**Domain-Driven Design (DDD) **by Eric Evans one of the most important concepts for modelling real-world systems in code. Choosing the wrong type leads to subtle, hard-to-find bugs.

---

## 2. What is an Entity?

An entity is an object that has a **unique identity** that persists across time and state changes. Even if all its attributes change, it is still the same thing because it has an ID that never changes.

Think about a bank account. You can change the balance, the owner, the account type but it is still *the same account*. What makes it "that account" is not its current balance. It's the unique account number.

> **Note**
> 
> **ANALOGY: A PERSON**
> 
> You were born, you had a name, a height, a weight. All of those changed over the years different name (married), different weight, different address. But you are still *you*. Your identity is not your attributes it's something deeper: your existence as a continuous thread through time. Entities work the same way.

Key characteristics of an **entity**:

![image.png](../images/value-objects-vs-entities/f1487e34-bc0d-49d7-8403-b569a474c14b.png)

Examples:`User`,`Order`,`Product`,`BankAccount`,`Customer`,`Invoice`,`Employee`

****

**

---

### Lifecycle of a single order.

![mermaid-diagram-39.png](../images/value-objects-vs-entities/ae3237d1-ac89-4b21-99a7-36d473125d86.png)

When the order is first created, it receives the ID ORD-001**. This ID becomes the permanent identity of that order.

As the order progresses through different stages, more information is added and its status changes:

- First, the order is created.
- Then items are added to it.
- Later the order is shipped.
- Finally it is delivered.

Although the order keeps changing throughout its journey, it is still the **same order**. That is why every box in the diagram continues to show **id = ORD-001**.

The key message of the diagram is that there is a difference between an object's **identity** and its **state**.

The **identity** is the Order ID. It remains fixed forever.

The **state** is everything else about the order whether items have been added, whether it has been shipped, whether it has been delivered, and any other details. These can change many times during the order's lifetime.

The black box on the right summarizes this idea:

> **"ID never changes, everything else can."**

In other words, the order evolves from one state to another, but the system always recognizes it as the same order because its ID remains constant. This allows every service, database record, log entry, payment record, and tracking update to refer to the same business entity throughout its entire lifecycle.

---

## 3. What is a Value Object?

A value object has **no identity of its own**. It is entirely defined by its attributes. Two value objects with the same attributes are completely interchangeable there is no difference between them.

Think of a ₹500 note. You don't care *which specific ₹500 note* you have any ₹500 note is the same as any other. The note has no identity that matters. What matters is the value it represents.

> **Note**
> 
> **ANALOGY: A CURRENCY NOTE VS A PASSPORT**
> 
> A ₹500 note is a value object swap it for any other ₹500 note and nothing changes. A passport is an entity even if two people have the same name, age, and nationality, their passports are different because each has a unique passport number. One is defined by its value; the other by its identity.

Key **characteristics** of a value object:

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/4a7a2d57-927b-4c0f-9b2d-8e54c4b8e6fb.png

Examples:`Money`,`Address`,`EmailAddress`,`PhoneNumber`,`DateRange`,`Coordinates`,`Colour`,`Temperature`

## 

How Value Objects are compared using their attribute values rather than an identity**. Money A and Money B both have an amount of 100 **and a currency of USD**. 

When all their attributes are compared, they contain exactly the same values, so they are considered equal. For a value object like Money, there is no need to check an ID because identity does not matter. It does not matter when the objects were created, where they are stored, or whether they came from different parts of the system.

What matters is only the value they represent. Since both objects represent the same monetary value of **100 USD**, they are treated as equal and interchangeable. This is different from an Entity, where identity is important. 

In a Value Object, **same values mean the same object**, which is why the diagram concludes: **"Equal → Same Values = Same Value Object" **and **"No Identity Check Needed, Only Attribute Values Matter."**

## 4. Identity vs Value Equality

The most practical difference shows up in how you implement `equals()`. This determines what "same" means for each type.

![mermaid-diagram-42.png](../images/value-objects-vs-entities/58647e95-6b39-4efa-a850-2b8fe40d453b.png)

**Entities are compared using their identity (ID), not their current data**. User A and User B have different ages (30 and 31), which means some information about the user has changed over time.

However, both users have the same ID, **U-001**. Since the ID is the same, the system considers them to be the**same entity**.

In** Domain-Driven Design**, an entity's attributes can change, but its identity remains constant.

That's why the diagram concludes:**"Same ID = Same Entity."**

![mermaid-diagram-43.png](../images/value-objects-vs-entities/ced14630-4726-41a3-9f3e-14f0537a658d.png)

**Value Objects are compared**. Address A and Address B have exactly the same street, city, and PIN code.

Since all their attribute values are identical, they are considered equal. Unlike entities, value objects do not have an identity (ID) that needs to be checked. The only thing that matters is the data they contain.

Therefore, because every attribute matches, both addresses represent the same value object,

which is why the diagram concludes:**"Same Values = Same Value Object."**

---

## 5. Value Objects in Code

A value object should be immutable, have no ID, and implement equality based on all its fields. Here's a proper `Money` value object:

**javascript**

```javascript
public final class Money {          // final — no subclassing
    private final String currency;   // immutable fields
    private final double amount;

    public Money(String currency, double amount) {
        if (amount < 0) throw new IllegalArgumentException("Amount cannot be negative");
        this.currency = currency;
        this.amount   = amount;
    }

    // "modification" returns a NEW Money — original unchanged
    public Money add(Money other) {
        if (!currency.equals(other.currency))
            throw new IllegalArgumentException("Currency mismatch");
        return new Money(currency, amount + other.amount);
    }

    // Equality by VALUE — no ID involved
    @Override public boolean equals(Object o) {
        if (!(o instanceof Money m)) return false;
        return currency.equals(m.currency) && amount == m.amount;
    }

    @Override public int hashCode() {
        return Objects.hash(currency, amount);
    }

    // No setters — ever
}


// Usage
Money price    = new Money("USD", 100.0);
Money shipping = new Money("USD", 10.0);
Money total    = price.add(shipping);   // new Money("USD", 110.0)

Money copy = new Money("USD", 100.0);
System.out.println(price.equals(copy)); // true — same value = equal
```

**python**

```python
class Money:
    def __init__(self, currency, amount):
        if amount < 0:
            raise ValueError("Amount cannot be negative")
        self._currency = currency
        self._amount = amount

    def add(self, other):  # "modification" returns a NEW Money -- original unchanged
        if self._currency != other._currency:
            raise ValueError("Currency mismatch")
        return Money(self._currency, self._amount + other._amount)

    @property
    def amount(self):
        return self._amount

    @property
    def currency(self):
        return self._currency

    def __eq__(self, other):  # equality by VALUE -- no ID involved
        if not isinstance(other, Money):
            return False
        return self._currency == other._currency and self._amount == other._amount

    def __hash__(self):
        return hash((self._currency, self._amount))

    # no setters -- ever


if __name__ == "__main__":
    price = Money("USD", 100.0)
    shipping = Money("USD", 10.0)
    total = price.add(shipping)  # new Money("USD", 110.0)
    print(total.amount)  # 110.0

    copy = Money("USD", 100.0)
    print(str(price == copy).lower())  # true -- same value = equal

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money price    = new Money("USD", 100.0);
        Money shipping = new Money("USD", 10.0);
        Money total    = price.add(shipping);   // new Money("USD", 110.0)
        System.out.println(total.getAmount());  // 110.0

        Money copy = new Money("USD", 100.0);
        System.out.println(price.equals(copy)); // true -- same value = equal
    }
}

final class Money {          // final -- no subclassing
    private final String currency;   // immutable fields
    private final double amount;

    public Money(String currency, double amount) {
        if (amount < 0) throw new IllegalArgumentException("Amount cannot be negative");
        this.currency = currency;
        this.amount   = amount;
    }

    // "modification" returns a NEW Money -- original unchanged
    public Money add(Money other) {
        if (!currency.equals(other.currency))
            throw new IllegalArgumentException("Currency mismatch");
        return new Money(currency, amount + other.amount);
    }

    public double getAmount() { return amount; }
    public String getCurrency() { return currency; }

    // Equality by VALUE -- no ID involved
    @Override public boolean equals(Object o) {
        if (!(o instanceof Money)) return false;
        Money m = (Money) o;
        return currency.equals(m.currency) && amount == m.amount;
    }

    @Override public int hashCode() {
        return java.util.Objects.hash(currency, amount);
    }

    // No setters -- ever
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>

class Money {  // no subclassing needed -- value type
public:
    Money(std::string currency, double amount) : currency_(std::move(currency)), amount_(amount) {
        if (amount < 0) throw std::invalid_argument("Amount cannot be negative");
    }

    Money add(const Money& other) const {  // "modification" returns a NEW Money -- original unchanged
        if (currency_ != other.currency_) throw std::invalid_argument("Currency mismatch");
        return Money(currency_, amount_ + other.amount_);
    }

    double getAmount() const { return amount_; }
    const std::string& getCurrency() const { return currency_; }

    bool operator==(const Money& other) const {  // equality by VALUE -- no ID involved
        return currency_ == other.currency_ && amount_ == other.amount_;
    }

    // no setters -- ever

private:
    const std::string currency_;
    const double amount_;
};

int main() {
    std::cout << std::fixed << std::setprecision(1) << std::boolalpha;
    Money price("USD", 100.0);
    Money shipping("USD", 10.0);
    Money total = price.add(shipping);   // new Money("USD", 110.0)
    std::cout << total.getAmount() << std::endl;  // 110.0

    Money copy("USD", 100.0);
    std::cout << (price == copy) << std::endl;  // true -- same value = equal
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
    public static void Main(string[] args)
    {
        Money price = new Money("USD", 100.0);
        Money shipping = new Money("USD", 10.0);
        Money total = price.Add(shipping);
        Console.WriteLine(total.GetAmount().ToString("0.0", CultureInfo.InvariantCulture));

        Money copy = new Money("USD", 100.0);
        Console.WriteLine(price.Equals(copy) ? "true" : "false");
    }
}

public sealed class Money
{
    private readonly string currency;
    private readonly double amount;

    public Money(string currency, double amount)
    {
        if (amount < 0) throw new ArgumentException("Amount cannot be negative");
        this.currency = currency;
        this.amount = amount;
    }

    public Money Add(Money other)
    {
        if (currency != other.currency)
            throw new ArgumentException("Currency mismatch");
        return new Money(currency, amount + other.amount);
    }

    public double GetAmount() { return amount; }
    public string GetCurrency() { return currency; }

    public override bool Equals(object o)
    {
        Money m = o as Money;
        if (m == null) return false;
        return currency == m.currency && amount == m.amount;
    }

    public override int GetHashCode()
    {
        return currency.GetHashCode() * 31 + amount.GetHashCode();
    }
}

```

**go**

```go
package main

import "fmt"

type Money struct {
	currency string
	amount   float64
}

func NewMoney(currency string, amount float64) Money {
	if amount < 0 {
		panic("Amount cannot be negative")
	}
	return Money{currency: currency, amount: amount}
}

func (m Money) Add(other Money) Money {
	if m.currency != other.currency {
		panic("Currency mismatch")
	}
	return NewMoney(m.currency, m.amount+other.amount)
}

func (m Money) GetAmount() float64 { return m.amount }

func (m Money) GetCurrency() string { return m.currency }

func (m Money) Equals(other Money) bool {
	return m.currency == other.currency && m.amount == other.amount
}

func main() {
	price := NewMoney("USD", 100.0)
	shipping := NewMoney("USD", 10.0)
	total := price.Add(shipping)
	fmt.Printf("%.1f\n", total.GetAmount())

	copyMoney := NewMoney("USD", 100.0)
	fmt.Println(price.Equals(copyMoney))
}

```

**Java 16+ record: zero boilerplate**

Java `record`s are perfect for value objects. They're immutable by default and auto-generate `equals()`, `hashCode()`, and `toString()` based on all fields:

**javascript**

```javascript
public record Address(String street, String city, String pinCode) {
    // Compact constructor for validation
    public Address {
        if (pinCode == null || pinCode.isBlank())
            throw new IllegalArgumentException("Pin code required");
    }
}

Address a1 = new Address("12 MG Rd", "Bangalore", "560001");
Address a2 = new Address("12 MG Rd", "Bangalore", "560001");
System.out.println(a1.equals(a2));  // true — Java record compares by value
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Address:
    street: str
    city: str
    pin_code: str

    def __post_init__(self):  # compact-constructor-style validation
        if not self.pin_code or not self.pin_code.strip():
            raise ValueError("Pin code required")


if __name__ == "__main__":
    a1 = Address("12 MG Rd", "Bangalore", "560001")
    a2 = Address("12 MG Rd", "Bangalore", "560001")
    print(str(a1 == a2).lower())  # true -- dataclass compares by value

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Address a1 = new Address("12 MG Rd", "Bangalore", "560001");
        Address a2 = new Address("12 MG Rd", "Bangalore", "560001");
        System.out.println(a1.equals(a2));  // true -- compares by value
    }
}

final class Address {
    private final String street;
    private final String city;
    private final String pinCode;

    public Address(String street, String city, String pinCode) {
        if (pinCode == null || pinCode.isBlank())
            throw new IllegalArgumentException("Pin code required");
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }

    public String street() { return street; }
    public String city() { return city; }
    public String pinCode() { return pinCode; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof Address)) return false;
        Address a = (Address) o;
        return street.equals(a.street) && city.equals(a.city) && pinCode.equals(a.pinCode);
    }

    @Override public int hashCode() {
        return java.util.Objects.hash(street, city, pinCode);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>

struct Address {  // value type -- compares by value
    Address(std::string street, std::string city, std::string pinCode)
        : street(std::move(street)), city(std::move(city)), pinCode(std::move(pinCode)) {
        if (this->pinCode.find_first_not_of(" \t\n\r") == std::string::npos)
            throw std::invalid_argument("Pin code required");  // compact-constructor-style validation
    }

    const std::string street;
    const std::string city;
    const std::string pinCode;

    bool operator==(const Address& other) const {
        return street == other.street && city == other.city && pinCode == other.pinCode;
    }
};

int main() {
    Address a1("12 MG Rd", "Bangalore", "560001");
    Address a2("12 MG Rd", "Bangalore", "560001");
    std::cout << std::boolalpha << (a1 == a2) << std::endl;  // true -- compares by value
    return 0;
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
        Address a1 = new Address("12 MG Rd", "Bangalore", "560001");
        Address a2 = new Address("12 MG Rd", "Bangalore", "560001");
        Console.WriteLine(a1.Equals(a2) ? "true" : "false");
    }
}

public sealed class Address
{
    private readonly string street;
    private readonly string city;
    private readonly string pinCode;

    public Address(string street, string city, string pinCode)
    {
        if (string.IsNullOrWhiteSpace(pinCode))
            throw new ArgumentException("Pin code required");
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }

    public string Street { get { return street; } }
    public string City { get { return city; } }
    public string PinCode { get { return pinCode; } }

    public override bool Equals(object o)
    {
        Address a = o as Address;
        if (a == null) return false;
        return street == a.street && city == a.city && pinCode == a.pinCode;
    }

    public override int GetHashCode()
    {
        int hash = 17;
        hash = hash * 31 + street.GetHashCode();
        hash = hash * 31 + city.GetHashCode();
        hash = hash * 31 + pinCode.GetHashCode();
        return hash;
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

type Address struct {
	street  string
	city    string
	pinCode string
}

func NewAddress(street, city, pinCode string) Address {
	if strings.TrimSpace(pinCode) == "" {
		panic("Pin code required")
	}
	return Address{street: street, city: city, pinCode: pinCode}
}

func (a Address) Street() string { return a.street }

func (a Address) City() string { return a.city }

func (a Address) PinCode() string { return a.pinCode }

func (a Address) Equals(other Address) bool {
	return a == other
}

func main() {
	a1 := NewAddress("12 MG Rd", "Bangalore", "560001")
	a2 := NewAddress("12 MG Rd", "Bangalore", "560001")
	fmt.Println(a1.Equals(a2))
}

```

Value objects are great for wrapping primitives with domain meaning. Instead of`String email`floating around, use`EmailAddress email` it validates format on construction, is self-documenting, and prevents passing a phone number where an email is expected.

---

## 6. Entities in Code

An entity has an ID that is set at creation and never changes. Equality is based solely on that ID not on any other field.

**javascript**

```javascript
public class User {
    private final String id;        // set once — never changes
    private       String name;      // can change
    private       String email;     // can change
    private       Address address;  // Value Object — immutable

    public User(String id, String name, String email) {
        this.id    = id;
        this.name  = name;
        this.email = email;
    }

    // Mutation is fine — the ID stays the same
    public void changeName(String newName)      { this.name    = newName; }
    public void changeEmail(String newEmail)    { this.email   = newEmail; }
    public void moveAddress(Address newAddress) { this.address = newAddress; }

    // Equality by ID ONLY — not by name or email
    @Override public boolean equals(Object o) {
        if (!(o instanceof User u)) return false;
        return id.equals(u.id);
    }

    @Override public int hashCode() {
        return Objects.hash(id);
    }
}

// Two User objects — same ID = same person
User u1 = new User("U-001", "Alice", "alice@x.com");
User u2 = new User("U-001", "Alice Chen", "new@x.com"); // name/email changed
System.out.println(u1.equals(u2));  // true — same ID = same person

User u3 = new User("U-002", "Alice", "alice@x.com"); // different ID
System.out.println(u1.equals(u3));  // false — different person
```

**python**

```python
class Address:
    def __init__(self, street, city, pin_code):
        self.street = street
        self.city = city
        self.pin_code = pin_code


class User:
    def __init__(self, user_id, name, email):
        self._id = user_id       # set once -- never changes
        self.name = name         # can change
        self.email = email       # can change
        self.address = None      # Value Object -- immutable

    # mutation is fine -- the ID stays the same
    def change_name(self, new_name):
        self.name = new_name

    def change_email(self, new_email):
        self.email = new_email

    def move_address(self, new_address):
        self.address = new_address

    def __eq__(self, other):  # equality by ID ONLY -- not by name or email
        if not isinstance(other, User):
            return False
        return self._id == other._id

    def __hash__(self):
        return hash(self._id)


if __name__ == "__main__":
    # two User objects -- same ID = same person
    u1 = User("U-001", "Alice", "alice@x.com")
    u2 = User("U-001", "Alice Chen", "new@x.com")  # name/email changed
    print(str(u1 == u2).lower())  # true -- same ID = same person

    u3 = User("U-002", "Alice", "alice@x.com")  # different ID
    print(str(u1 == u3).lower())  # false -- different person

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Two User objects -- same ID = same person
        User u1 = new User("U-001", "Alice", "alice@x.com");
        User u2 = new User("U-001", "Alice Chen", "new@x.com"); // name/email changed
        System.out.println(u1.equals(u2));  // true -- same ID = same person

        User u3 = new User("U-002", "Alice", "alice@x.com"); // different ID
        System.out.println(u1.equals(u3));  // false -- different person
    }
}

class Address {
    private final String street, city, pinCode;
    public Address(String street, String city, String pinCode) {
        this.street = street; this.city = city; this.pinCode = pinCode;
    }
}

class User {
    private final String id;        // set once -- never changes
    private       String name;      // can change
    private       String email;     // can change
    private       Address address;  // Value Object -- immutable

    public User(String id, String name, String email) {
        this.id    = id;
        this.name  = name;
        this.email = email;
    }

    // Mutation is fine -- the ID stays the same
    public void changeName(String newName)      { this.name    = newName; }
    public void changeEmail(String newEmail)    { this.email   = newEmail; }
    public void moveAddress(Address newAddress) { this.address = newAddress; }

    // Equality by ID ONLY -- not by name or email
    @Override public boolean equals(Object o) {
        if (!(o instanceof User)) return false;
        User u = (User) o;
        return id.equals(u.id);
    }

    @Override public int hashCode() {
        return java.util.Objects.hash(id);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>

class Address {
public:
    Address(std::string street, std::string city, std::string pinCode)
        : street_(std::move(street)), city_(std::move(city)), pinCode_(std::move(pinCode)) {}
private:
    std::string street_, city_, pinCode_;
};

class User {
public:
    User(std::string id, std::string name, std::string email)
        : id_(std::move(id)), name_(std::move(name)), email_(std::move(email)),
          address_("", "", "") {}  // id_ set once -- never changes

    // mutation is fine -- the ID stays the same
    void changeName(const std::string& newName) { name_ = newName; }
    void changeEmail(const std::string& newEmail) { email_ = newEmail; }
    void moveAddress(const Address& newAddress) { address_ = newAddress; }

    bool operator==(const User& other) const {  // equality by ID ONLY -- not by name or email
        return id_ == other.id_;
    }

private:
    const std::string id_;
    std::string name_;
    std::string email_;
    Address address_;  // Value Object -- immutable
};

int main() {
    std::cout << std::boolalpha;
    // two User objects -- same ID = same person
    User u1("U-001", "Alice", "alice@x.com");
    User u2("U-001", "Alice Chen", "new@x.com");  // name/email changed
    std::cout << (u1 == u2) << std::endl;  // true -- same ID = same person

    User u3("U-002", "Alice", "alice@x.com");  // different ID
    std::cout << (u1 == u3) << std::endl;  // false -- different person
    return 0;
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
        User u1 = new User("U-001", "Alice", "alice@x.com");
        User u2 = new User("U-001", "Alice Chen", "new@x.com");
        Console.WriteLine(u1.Equals(u2) ? "true" : "false");

        User u3 = new User("U-002", "Alice", "alice@x.com");
        Console.WriteLine(u1.Equals(u3) ? "true" : "false");
    }
}

public class Address
{
    private readonly string street;
    private readonly string city;
    private readonly string pinCode;

    public Address(string street, string city, string pinCode)
    {
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }
}

public class User
{
    private readonly string id;
    private string name;
    private string email;
    private Address address;

    public User(string id, string name, string email)
    {
        this.id = id;
        this.name = name;
        this.email = email;
    }

    public void ChangeName(string newName) { this.name = newName; }
    public void ChangeEmail(string newEmail) { this.email = newEmail; }
    public void MoveAddress(Address newAddress) { this.address = newAddress; }

    public override bool Equals(object o)
    {
        User u = o as User;
        if (u == null) return false;
        return id == u.id;
    }

    public override int GetHashCode()
    {
        return id.GetHashCode();
    }
}

```

**go**

```go
package main

import "fmt"

type Address struct {
	street  string
	city    string
	pinCode string
}

func NewAddress(street, city, pinCode string) Address {
	return Address{street: street, city: city, pinCode: pinCode}
}

type User struct {
	id      string
	name    string
	email   string
	address Address
}

func NewUser(id, name, email string) *User {
	return &User{id: id, name: name, email: email}
}

func (u *User) ChangeName(newName string) { u.name = newName }

func (u *User) ChangeEmail(newEmail string) { u.email = newEmail }

func (u *User) MoveAddress(newAddress Address) { u.address = newAddress }

func (u *User) Equals(other *User) bool {
	if other == nil {
		return false
	}
	return u.id == other.id
}

func main() {
	u1 := NewUser("U-001", "Alice", "alice@x.com")
	u2 := NewUser("U-001", "Alice Chen", "new@x.com")
	fmt.Println(u1.Equals(u2))

	u3 := NewUser("U-002", "Alice", "alice@x.com")
	fmt.Println(u1.Equals(u3))
}

```

**NOTICE THE MIX**

The `User` entity *contains* an `Address` value object. This is the normal pattern entities own and use value objects as their attributes. The `address` field is immutable (it's a value object), but the entity can replace it with a new address via `moveAddress()`.

---

## 7. When the Same Concept Can Be Both

This is where it gets interesting. Whether something is a value object or an entity depends on **your domain** not on the thing itself. The same real-world concept can be one or the other in different contexts.

> **Note**
> 
> **ANALOGY: A SEAT ON A PLANE**
> 
> For a budget airline, seat "12A" is a value any 12A is the same. For a premium airline that tracks seat history, repairs, cleaning, and assigns specific seats to passengers, seat "12A" might be an entity with its own ID and maintenance history. The seat hasn't changed the context has.

![ChatGPT Image Jun 4, 2026 at 06_06_32 PM.png](../images/value-objects-vs-entities/4cd00885-8811-44dd-8a41-efd8540395f6.png)

#### THE RULE

Ask: **does your domain need to track the history or identity of this thing individually?**

If yes → Entity. If you only care about its current value and two instances with the same value are interchangeable → Value Object.

---

## 8. Common Mistakes

Understanding the difference between Entities and Value Objects is simple in theory, but developers often make a few common mistakes that lead to unnecessary complexity and subtle bugs.

### Mistake 1: Treating everything as an Entity

The most common mistake. Developers give every class a database ID, even when identity doesn't matter. This leads to unnecessary complexity IDs to manage, joins to write, IDs to pass around everywhere.

**WRONG: ADDRESS DOESN'T NEED ITS OWN ID**

**javascript**

```javascript
public class Address {
    private Long id;           // unnecessary — address has no identity
    private String street;
    private String city;
    private String pinCode;
    // equals() compares by id — wrong
}
```

**python**

```python
class Address:
    def __init__(self, id_, street, city, pin_code):
        self.id = id_  # unnecessary -- address has no identity
        self.street = street
        self.city = city
        self.pin_code = pin_code

    def __eq__(self, other):  # equals compares by id -- wrong
        if not isinstance(other, Address):
            return False
        return self.id == other.id

    def __hash__(self):
        return hash(self.id)


if __name__ == "__main__":
    a1 = Address(1, "12 MG Rd", "Bangalore", "560001")
    a2 = Address(2, "12 MG Rd", "Bangalore", "560001")  # same fields, different id
    print(str(a1 == a2).lower())  # false -- wrong! identical addresses treated as different

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Address a1 = new Address(1L, "12 MG Rd", "Bangalore", "560001");
        Address a2 = new Address(2L, "12 MG Rd", "Bangalore", "560001"); // same fields, different id
        System.out.println(a1.equals(a2));  // false -- wrong! identical addresses treated as different
    }
}

class Address {
    private Long id;           // unnecessary -- address has no identity
    private String street;
    private String city;
    private String pinCode;

    public Address(Long id, String street, String city, String pinCode) {
        this.id = id;
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }

    @Override public boolean equals(Object o) {  // equals() compares by id -- wrong
        if (!(o instanceof Address)) return false;
        Address a = (Address) o;
        return id.equals(a.id);
    }

    @Override public int hashCode() {
        return id.hashCode();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>

class Address {
public:
    Address(long id, std::string street, std::string city, std::string pinCode)
        : id_(id), street_(std::move(street)), city_(std::move(city)), pinCode_(std::move(pinCode)) {}
        // id_ is unnecessary -- address has no identity

    bool operator==(const Address& other) const {  // compares by id -- wrong
        return id_ == other.id_;
    }

private:
    long id_;
    std::string street_, city_, pinCode_;
};

int main() {
    Address a1(1, "12 MG Rd", "Bangalore", "560001");
    Address a2(2, "12 MG Rd", "Bangalore", "560001");  // same fields, different id
    std::cout << std::boolalpha << (a1 == a2) << std::endl;  // false -- wrong! identical addresses treated as different
    return 0;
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
        Address a1 = new Address(1L, "12 MG Rd", "Bangalore", "560001");
        Address a2 = new Address(2L, "12 MG Rd", "Bangalore", "560001");
        Console.WriteLine(a1.Equals(a2) ? "true" : "false");
    }
}

public class Address
{
    private long id;
    private string street;
    private string city;
    private string pinCode;

    public Address(long id, string street, string city, string pinCode)
    {
        this.id = id;
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }

    public override bool Equals(object o)
    {
        Address a = o as Address;
        if (a == null) return false;
        return id == a.id;
    }

    public override int GetHashCode()
    {
        return id.GetHashCode();
    }
}

```

**go**

```go
package main

import "fmt"

type Address struct {
	id      int64
	street  string
	city    string
	pinCode string
}

func NewAddress(id int64, street, city, pinCode string) *Address {
	return &Address{id: id, street: street, city: city, pinCode: pinCode}
}

func (a *Address) Equals(other *Address) bool {
	if other == nil {
		return false
	}
	return a.id == other.id
}

func main() {
	a1 := NewAddress(1, "12 MG Rd", "Bangalore", "560001")
	a2 := NewAddress(2, "12 MG Rd", "Bangalore", "560001")
	fmt.Println(a1.Equals(a2))
}

```

**CORRECT: ADDRESS IS A VALUE OBJECT**

**javascript**

```javascript
public record Address(String street, String city, String pinCode) {}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Address:
    street: str
    city: str
    pin_code: str


if __name__ == "__main__":
    a1 = Address("12 MG Rd", "Bangalore", "560001")
    a2 = Address("12 MG Rd", "Bangalore", "560001")
    print(str(a1 == a2).lower())  # true -- correct, compares by value

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Address a1 = new Address("12 MG Rd", "Bangalore", "560001");
        Address a2 = new Address("12 MG Rd", "Bangalore", "560001");
        System.out.println(a1.equals(a2));  // true -- correct, compares by value
    }
}

final class Address {
    private final String street;
    private final String city;
    private final String pinCode;

    public Address(String street, String city, String pinCode) {
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }

    public String street() { return street; }
    public String city() { return city; }
    public String pinCode() { return pinCode; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof Address)) return false;
        Address a = (Address) o;
        return street.equals(a.street) && city.equals(a.city) && pinCode.equals(a.pinCode);
    }

    @Override public int hashCode() {
        return java.util.Objects.hash(street, city, pinCode);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

struct Address {
    std::string street, city, pinCode;

    bool operator==(const Address& other) const {
        return street == other.street && city == other.city && pinCode == other.pinCode;
    }
};

int main() {
    Address a1{"12 MG Rd", "Bangalore", "560001"};
    Address a2{"12 MG Rd", "Bangalore", "560001"};
    std::cout << std::boolalpha << (a1 == a2) << std::endl;  // true -- correct, compares by value
    return 0;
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
        Address a1 = new Address("12 MG Rd", "Bangalore", "560001");
        Address a2 = new Address("12 MG Rd", "Bangalore", "560001");
        Console.WriteLine(a1.Equals(a2) ? "true" : "false");
    }
}

public sealed class Address
{
    private readonly string street;
    private readonly string city;
    private readonly string pinCode;

    public Address(string street, string city, string pinCode)
    {
        this.street = street;
        this.city = city;
        this.pinCode = pinCode;
    }

    public string Street { get { return street; } }
    public string City { get { return city; } }
    public string PinCode { get { return pinCode; } }

    public override bool Equals(object o)
    {
        Address a = o as Address;
        if (a == null) return false;
        return street == a.street && city == a.city && pinCode == a.pinCode;
    }

    public override int GetHashCode()
    {
        int hash = 17;
        hash = hash * 31 + street.GetHashCode();
        hash = hash * 31 + city.GetHashCode();
        hash = hash * 31 + pinCode.GetHashCode();
        return hash;
    }
}

```

**go**

```go
package main

import "fmt"

type Address struct {
	street  string
	city    string
	pinCode string
}

func (a Address) Equals(other Address) bool {
	return a == other
}

func main() {
	a1 := Address{street: "12 MG Rd", city: "Bangalore", pinCode: "560001"}
	a2 := Address{street: "12 MG Rd", city: "Bangalore", pinCode: "560001"}
	fmt.Println(a1.Equals(a2))
}

```

---

### Mistake 2: Using reference equality (==) for entities

In Java, `==` checks reference equality whether two variables point to the same object in memory. Two entity objects loaded from a database at different times will be different Java objects (`==` is false) but the same entity (`equals()` should be true).

**WRONG: USING == FOR ENTITY COMPARISON**

**javascript**

```javascript
User a = userRepo.findById("U-001");
User b = userRepo.findById("U-001"); // same DB row, different Java object
if (a == b) { ... }                  // false — different objects in memory!
```

**python**

```python
class User:
    def __init__(self, user_id):
        self.id = user_id

    def get_id(self):
        return self.id

    def __eq__(self, other):
        if not isinstance(other, User):
            return False
        return self.id == other.id

    def __hash__(self):
        return hash(self.id)


class UserRepo:  # stand-in repository returning a fresh object each time
    def find_by_id(self, user_id):
        return User(user_id)


if __name__ == "__main__":
    user_repo = UserRepo()
    a = user_repo.find_by_id("U-001")
    b = user_repo.find_by_id("U-001")  # same DB row, different Python object
    print(str(a is b).lower())  # false -- different objects in memory!

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        UserRepo userRepo = new UserRepo();
        User a = userRepo.findById("U-001");
        User b = userRepo.findById("U-001"); // same DB row, different Java object
        System.out.println(a == b);          // false -- different objects in memory!
    }
}

class User {
    private final String id;
    public User(String id) { this.id = id; }
    public String getId() { return id; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof User)) return false;
        User u = (User) o;
        return id.equals(u.id);
    }

    @Override public int hashCode() {
        return id.hashCode();
    }
}

class UserRepo {  // stand-in repository returning a fresh object each time, as a real DB would
    public User findById(String id) { return new User(id); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <utility>

class User {
public:
    explicit User(std::string id) : id_(std::move(id)) {}
    const std::string& getId() const { return id_; }

    bool operator==(const User& other) const { return id_ == other.id_; }

private:
    std::string id_;
};

class UserRepo {  // stand-in repository returning a fresh object each time
public:
    std::shared_ptr<User> findById(const std::string& id) {
        return std::make_shared<User>(id);
    }
};

int main() {
    UserRepo userRepo;
    auto a = userRepo.findById("U-001");
    auto b = userRepo.findById("U-001");  // same DB row, different object
    std::cout << std::boolalpha << (a.get() == b.get()) << std::endl;  // false -- different objects in memory!
    return 0;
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
        UserRepo userRepo = new UserRepo();
        User a = userRepo.FindById("U-001");
        User b = userRepo.FindById("U-001");
        Console.WriteLine(a == b ? "true" : "false");
    }
}

public class User
{
    private readonly string id;

    public User(string id) { this.id = id; }

    public string GetId() { return id; }

    public override bool Equals(object o)
    {
        User u = o as User;
        if (u == null) return false;
        return id == u.id;
    }

    public override int GetHashCode()
    {
        return id.GetHashCode();
    }
}

public class UserRepo
{
    public User FindById(string id) { return new User(id); }
}

```

**go**

```go
package main

import "fmt"

type User struct {
	id string
}

func NewUser(id string) *User {
	return &User{id: id}
}

func (u *User) GetID() string { return u.id }

func (u *User) Equals(other *User) bool {
	if other == nil {
		return false
	}
	return u.id == other.id
}

type UserRepo struct{}

func (r *UserRepo) FindByID(id string) *User {
	return NewUser(id)
}

func main() {
	userRepo := &UserRepo{}
	a := userRepo.FindByID("U-001")
	b := userRepo.FindByID("U-001")
	fmt.Println(a == b)
}

```

**CORRECT: USE EQUALS() WHICH COMPARES BY ID**

**javascript**

```javascript
if (a.equals(b)) { ... }  // true — same ID = same entity
```

**python**

```python
class User:
    def __init__(self, user_id):
        self.id = user_id

    def __eq__(self, other):
        if not isinstance(other, User):
            return False
        return self.id == other.id


if __name__ == "__main__":
    a = User("U-001")
    b = User("U-001")  # same DB row, different Python object

    if a == b:
        print("same entity")  # True -- same ID = same entity
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        User a = new User("U-001");
        User b = new User("U-001"); // same DB row, different Java object

        if (a.equals(b)) {
            System.out.println("same entity");  // true -- same ID = same entity
        }
    }
}

class User {
    private final String id;
    public User(String id) { this.id = id; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof User)) return false;
        User u = (User) o;
        return id.equals(u.id);
    }

    @Override public int hashCode() {
        return id.hashCode();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class User {
public:
    explicit User(std::string id) : id_(std::move(id)) {}
    bool operator==(const User& other) const { return id_ == other.id_; }

private:
    std::string id_;
};

int main() {
    User a("U-001");
    User b("U-001");  // same DB row, different object

    if (a == b) {
        std::cout << "same entity" << std::endl;  // true -- same ID = same entity
    }
    return 0;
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
        User a = new User("U-001");
        User b = new User("U-001");

        if (a.Equals(b))
        {
            Console.WriteLine("same entity");
        }
    }
}

public class User
{
    private readonly string id;

    public User(string id) { this.id = id; }

    public override bool Equals(object o)
    {
        User u = o as User;
        if (u == null) return false;
        return id == u.id;
    }

    public override int GetHashCode()
    {
        return id.GetHashCode();
    }
}

```

**go**

```go
package main

import "fmt"

type User struct {
	id string
}

func NewUser(id string) *User {
	return &User{id: id}
}

func (u *User) Equals(other *User) bool {
	if other == nil {
		return false
	}
	return u.id == other.id
}

func main() {
	a := NewUser("U-001")
	b := NewUser("U-001")

	if a.Equals(b) {
		fmt.Println("same entity")
	}
}

```

---

### Mistake 3: Mutable value objects

If a value object is mutable, you get subtle bugs. Two parts of the code share a reference to the same `Money` object. One modifies it the other sees a changed value without knowing why.

**WRONG: MUTABLE VALUE OBJECT CAUSES SHARED-STATE BUG**

**javascript**

```javascript
Money price = new MutableMoney("USD", 100);
order.setPrice(price);
price.setAmount(0);               // order.price silently becomes $0!
```

**python**

```python
class MutableMoney:
    def __init__(self, currency, amount):
        self.currency = currency
        self.amount = float(amount)

    def set_amount(self, amount):
        self.amount = float(amount)

    def get_amount(self):
        return self.amount


class Order:
    def __init__(self):
        self.price = None

    def set_price(self, price):
        self.price = price

    def get_price(self):
        return self.price


if __name__ == "__main__":
    order = Order()
    price = MutableMoney("USD", 100)
    order.set_price(price)
    price.set_amount(0)  # order.price silently becomes $0!
    print(order.get_price().get_amount())  # 0.0 -- corrupted!

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order();
        MutableMoney price = new MutableMoney("USD", 100);
        order.setPrice(price);
        price.setAmount(0);               // order.price silently becomes $0!
        System.out.println(order.getPrice().getAmount());  // 0.0 -- corrupted!
    }
}

class MutableMoney {
    private String currency;
    private double amount;
    public MutableMoney(String currency, double amount) { this.currency = currency; this.amount = amount; }
    public void setAmount(double amount) { this.amount = amount; }
    public double getAmount() { return amount; }
}

class Order {
    private MutableMoney price;
    public void setPrice(MutableMoney price) { this.price = price; }
    public MutableMoney getPrice() { return price; }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <memory>
#include <string>
#include <utility>

class MutableMoney {
public:
    MutableMoney(std::string currency, double amount) : currency_(std::move(currency)), amount_(amount) {}
    void setAmount(double amount) { amount_ = amount; }
    double getAmount() const { return amount_; }

private:
    std::string currency_;
    double amount_;
};

class Order {
public:
    void setPrice(std::shared_ptr<MutableMoney> price) { price_ = price; }
    std::shared_ptr<MutableMoney> getPrice() const { return price_; }

private:
    std::shared_ptr<MutableMoney> price_;
};

int main() {
    Order order;
    auto price = std::make_shared<MutableMoney>("USD", 100);
    order.setPrice(price);
    price->setAmount(0);   // order.price silently becomes $0!
    std::cout << std::fixed << std::setprecision(1) << order.getPrice()->getAmount() << std::endl;  // 0.0 -- corrupted!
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
    public static void Main(string[] args)
    {
        Order order = new Order();
        MutableMoney price = new MutableMoney("USD", 100);
        order.SetPrice(price);
        price.SetAmount(0);
        Console.WriteLine(order.GetPrice().GetAmount().ToString("0.0", CultureInfo.InvariantCulture));
    }
}

public class MutableMoney
{
    private string currency;
    private double amount;

    public MutableMoney(string currency, double amount)
    {
        this.currency = currency;
        this.amount = amount;
    }

    public void SetAmount(double amount) { this.amount = amount; }
    public double GetAmount() { return amount; }
}

public class Order
{
    private MutableMoney price;

    public void SetPrice(MutableMoney price) { this.price = price; }
    public MutableMoney GetPrice() { return price; }
}

```

**go**

```go
package main

import "fmt"

type MutableMoney struct {
	currency string
	amount   float64
}

func NewMutableMoney(currency string, amount float64) *MutableMoney {
	return &MutableMoney{currency: currency, amount: amount}
}

func (m *MutableMoney) SetAmount(amount float64) { m.amount = amount }

func (m *MutableMoney) GetAmount() float64 { return m.amount }

type Order struct {
	price *MutableMoney
}

func (o *Order) SetPrice(price *MutableMoney) { o.price = price }

func (o *Order) GetPrice() *MutableMoney { return o.price }

func main() {
	order := &Order{}
	price := NewMutableMoney("USD", 100)
	order.SetPrice(price)
	price.SetAmount(0)
	fmt.Printf("%.1f\n", order.GetPrice().GetAmount())
}

```

---

### Mistake 4: Comparing value objects with ==

Value Objects should be compared using their attribute values. Two Value Objects with identical values should be considered equal, even if they are different objects in memory.

**WRONG: == ON VALUE OBJECTS**

**javascript**

```javascript
Money price = new MutableMoney("USD", 100);
order.setPrice(price);
price.setAmount(0);               // order.price silently becomes $0
```

**python**

```python
class Money:
    def __init__(self, currency, amount):
        self.currency = currency
        self.amount = amount

    def __eq__(self, other):
        if not isinstance(other, Money):
            return False
        return self.currency == other.currency and self.amount == other.amount

    def __hash__(self):
        return hash((self.currency, self.amount))


if __name__ == "__main__":
    a = Money("USD", 100)
    b = Money("USD", 100)
    print(str(a is b).lower())  # false -- different objects in memory, even though values are equal!

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money a = new Money("USD", 100);
        Money b = new Money("USD", 100);
        System.out.println(a == b);  // false -- different objects in memory, even though values are equal!
    }
}

class Money {
    private final String currency;
    private final double amount;
    public Money(String currency, double amount) { this.currency = currency; this.amount = amount; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof Money)) return false;
        Money m = (Money) o;
        return currency.equals(m.currency) && amount == m.amount;
    }

    @Override public int hashCode() {
        return java.util.Objects.hash(currency, amount);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>

class Money {
public:
    Money(std::string currency, double amount) : currency_(std::move(currency)), amount_(amount) {}
    bool operator==(const Money& other) const {
        return currency_ == other.currency_ && amount_ == other.amount_;
    }

private:
    std::string currency_;
    double amount_;
};

int main() {
    Money a("USD", 100);
    Money b("USD", 100);
    std::cout << std::boolalpha << (&a == &b) << std::endl;  // false -- different objects in memory, even though values are equal!
    return 0;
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
        Money a = new Money("USD", 100);
        Money b = new Money("USD", 100);
        Console.WriteLine(a == b ? "true" : "false");
    }
}

public class Money
{
    private readonly string currency;
    private readonly double amount;

    public Money(string currency, double amount)
    {
        this.currency = currency;
        this.amount = amount;
    }

    public override bool Equals(object o)
    {
        Money m = o as Money;
        if (m == null) return false;
        return currency == m.currency && amount == m.amount;
    }

    public override int GetHashCode()
    {
        return currency.GetHashCode() * 31 + amount.GetHashCode();
    }
}

```

**go**

```go
package main

import "fmt"

type Money struct {
	currency string
	amount   float64
}

func NewMoney(currency string, amount float64) *Money {
	return &Money{currency: currency, amount: amount}
}

func (m *Money) Equals(other *Money) bool {
	if other == nil {
		return false
	}
	return m.currency == other.currency && m.amount == other.amount
}

func main() {
	a := NewMoney("USD", 100)
	b := NewMoney("USD", 100)
	fmt.Println(a == b)
}

```

**CORRECT: USE EQUALS() WHICH COMPARES BY VALUE**

**javascript**

```javascript
if (a.equals(b)) { ... }  // true — same attributes = equal
```

**python**

```python
class Money:
    def __init__(self, currency, amount):
        self.currency = currency
        self.amount = amount

    def __eq__(self, other):
        if not isinstance(other, Money):
            return False
        return self.currency == other.currency and self.amount == other.amount


if __name__ == "__main__":
    a = Money("USD", 100)
    b = Money("USD", 100)

    if a == b:
        print("equal")  # True -- same attributes = equal
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money a = new Money("USD", 100);
        Money b = new Money("USD", 100);

        if (a.equals(b)) {
            System.out.println("equal");  // true -- same attributes = equal
        }
    }
}

class Money {
    private final String currency;
    private final double amount;
    public Money(String currency, double amount) { this.currency = currency; this.amount = amount; }

    @Override public boolean equals(Object o) {
        if (!(o instanceof Money)) return false;
        Money m = (Money) o;
        return currency.equals(m.currency) && amount == m.amount;
    }

    @Override public int hashCode() {
        return java.util.Objects.hash(currency, amount);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class Money {
public:
    Money(std::string currency, double amount) : currency_(std::move(currency)), amount_(amount) {}
    bool operator==(const Money& other) const {
        return currency_ == other.currency_ && amount_ == other.amount_;
    }

private:
    std::string currency_;
    double amount_;
};

int main() {
    Money a("USD", 100);
    Money b("USD", 100);

    if (a == b) {
        std::cout << "equal" << std::endl;  // true -- same attributes = equal
    }
    return 0;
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
        Money a = new Money("USD", 100);
        Money b = new Money("USD", 100);

        if (a.Equals(b))
        {
            Console.WriteLine("equal");
        }
    }
}

public class Money
{
    private readonly string currency;
    private readonly double amount;

    public Money(string currency, double amount)
    {
        this.currency = currency;
        this.amount = amount;
    }

    public override bool Equals(object o)
    {
        Money m = o as Money;
        if (m == null) return false;
        return currency == m.currency && amount == m.amount;
    }

    public override int GetHashCode()
    {
        return currency.GetHashCode() * 31 + amount.GetHashCode();
    }
}

```

**go**

```go
package main

import "fmt"

type Money struct {
	currency string
	amount   float64
}

func NewMoney(currency string, amount float64) *Money {
	return &Money{currency: currency, amount: amount}
}

func (m *Money) Equals(other *Money) bool {
	if other == nil {
		return false
	}
	return m.currency == other.currency && m.amount == other.amount
}

func main() {
	a := NewMoney("USD", 100)
	b := NewMoney("USD", 100)

	if a.Equals(b) {
		fmt.Println("equal")
	}
}

```

---

## 9. Side-by-Side Comparison

|  | VALUE OBJECT | ENTITY |
|---|---|---|
| Has ID? | No | Yes, unique, never changes |
| Equality | By all attribute values | By ID only |
| Mutability | Immutable, always | Mutable, attributes change over time |
| Lifecycle | No lifecycle, just a value | Created, modified, deleted |
| Interchangeable? | Yes, same value = same thing | No, even if all attributes match, ID matters |
| Stored in DB? | Usually embedded in entity rows | Has its own table / document |
| Examples | Money, Address, Email, PhoneNumber, Colour | User, Order, Product, Account, Invoice |
| In Java | record or final class with value-based equals | Class with final ID and ID-based equals |

---

## 10. Summary

- ****The one question:** "Do two instances with the same data represent the same thing?" Yes → Value Object. Not necessarily → Entity.
- ****Entity** = defined by identity (ID). Same ID = same entity, even if all attributes changed. Has a lifecycle, is mutable.
- ****Value Object** = defined by its attributes. Same values = same thing. No ID. Immutable. Interchangeable.
- **Entity equality → implement `equals()` based on ID only. Value object equality → implement `equals()`based on all fields.
- **Never use `==` to compare entities or value objects in Java always use `equals()`.
- **Value objects must be immutable. "Changing" one means creating a new instance with the updated value.
- **Entities can and should contain value objects as attributes. The entity is mutable; the value objects inside it are not.
- **The same concept (Address, Money) can be a VO or an Entity depending on whether your domain needs to track its individual identity and history.
- **Use Java `record` for value objects immutable, equals/hashCode auto-generated from all fields, zero boilerplate.
- **Prefer value objects wherever you can they're simpler, safer, thread-safe, and easier to test.
