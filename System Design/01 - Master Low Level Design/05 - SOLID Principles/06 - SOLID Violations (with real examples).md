# SOLID Violations (with real examples)

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/solid-violations

You open a file to fix one tiny bug. Two hours later you are still reading it, and somehow you have touched six other things you never meant to.

That feeling has a name. It is the feeling of code that violates **SOLID**.

![From messy code to maintainable code through SOLID](../images/solid-violations/1782846003677-24760697.png)

SOLID is not about memorising five letters. It is about learning to recognise the smell of code that fights back every time you try to change it.

In this lesson we walk through all five principles, but from the other side. Instead of the rule, we look at the **violation**: what broken code actually looks like, why it hurts, and the smell that gives it away.

---

## 1. Violating SRP: the class that does everything

The Single Responsibility Principle says a class should have **one reason to change**. The most common violation is the God Class, a single object that quietly collects unrelated jobs until nobody dares to touch it.

**javascript**

```javascript
class OrderService {

    public void placeOrder(Order order) {
        // 1. validate the order
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }

        // 2. save it to the database
        Connection conn = DriverManager.getConnection(DB_URL);
        // ... raw SQL insert ...

        // 3. send a confirmation email
        String body = "<h1>Thanks for your order</h1>";
        emailServer.send(order.getCustomerEmail(), body);

        // 4. generate the invoice PDF
        PdfWriter pdf = new PdfWriter("invoice.pdf");
        // ... draw invoice layout ...
    }
}
```

**python**

```python
class Order:
    def __init__(self, items, customer_email):
        self.items = items
        self.customer_email = customer_email


class OrderService:
    def place_order(self, order):
        # 1. validate the order
        if not order.items:
            raise ValueError("Order is empty")

        # 2. save it to the database
        print("Saving order to the database (raw SQL insert)...")

        # 3. send a confirmation email
        body = "<h1>Thanks for your order</h1>"
        print(f"Emailing {order.customer_email}: {body}")

        # 4. generate the invoice PDF
        print("Generating invoice.pdf layout...")


if __name__ == "__main__":
    service = OrderService()
    order = Order(["Keyboard", "Mouse"], "buyer@example.com")
    service.place_order(order)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        Order order = new Order(java.util.List.of("Keyboard", "Mouse"), "buyer@example.com");
        service.placeOrder(order);
    }
}

class Order {
    private final java.util.List<String> items;
    private final String customerEmail;

    Order(java.util.List<String> items, String customerEmail) {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    java.util.List<String> getItems() { return items; }
    String getCustomerEmail() { return customerEmail; }
}

class OrderService {

    public void placeOrder(Order order) {
        // 1. validate the order
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }

        // 2. save it to the database
        System.out.println("Saving order to the database (raw SQL insert)...");

        // 3. send a confirmation email
        String body = "<h1>Thanks for your order</h1>";
        System.out.println("Emailing " + order.getCustomerEmail() + ": " + body);

        // 4. generate the invoice PDF
        System.out.println("Generating invoice.pdf layout...");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <stdexcept>

class Order {
public:
    Order(std::vector<std::string> items, std::string customerEmail)
        : items_(std::move(items)), customerEmail_(std::move(customerEmail)) {}

    const std::vector<std::string>& getItems() const { return items_; }
    const std::string& getCustomerEmail() const { return customerEmail_; }

private:
    std::vector<std::string> items_;
    std::string customerEmail_;
};

class OrderService {
public:
    void placeOrder(const Order& order) {
        // 1. validate the order
        if (order.getItems().empty()) {
            throw std::runtime_error("Order is empty");
        }

        // 2. save it to the database
        std::cout << "Saving order to the database (raw SQL insert)...\n";

        // 3. send a confirmation email
        std::string body = "<h1>Thanks for your order</h1>";
        std::cout << "Emailing " << order.getCustomerEmail() << ": " << body << "\n";

        // 4. generate the invoice PDF
        std::cout << "Generating invoice.pdf layout...\n";
    }
};

int main() {
    OrderService service;
    Order order({"Keyboard", "Mouse"}, "buyer@example.com");
    service.placeOrder(order);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        Order order = new Order(new List<string> { "Keyboard", "Mouse" }, "buyer@example.com");
        service.PlaceOrder(order);
    }
}

class Order
{
    private readonly List<string> items;
    private readonly string customerEmail;

    public Order(List<string> items, string customerEmail)
    {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    public List<string> GetItems() { return items; }
    public string GetCustomerEmail() { return customerEmail; }
}

class OrderService
{
    public void PlaceOrder(Order order)
    {
        if (order.GetItems().Count == 0)
        {
            throw new InvalidOperationException("Order is empty");
        }

        Console.WriteLine("Saving order to the database (raw SQL insert)...");

        string body = "<h1>Thanks for your order</h1>";
        Console.WriteLine("Emailing " + order.GetCustomerEmail() + ": " + body);

        Console.WriteLine("Generating invoice.pdf layout...");
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	items         []string
	customerEmail string
}

func NewOrder(items []string, customerEmail string) *Order {
	return &Order{items: items, customerEmail: customerEmail}
}

func (o *Order) GetItems() []string       { return o.items }
func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type OrderService struct{}

func (s *OrderService) PlaceOrder(order *Order) {
	if len(order.GetItems()) == 0 {
		panic("Order is empty")
	}

	fmt.Println("Saving order to the database (raw SQL insert)...")

	body := "<h1>Thanks for your order</h1>"
	fmt.Println("Emailing " + order.GetCustomerEmail() + ": " + body)

	fmt.Println("Generating invoice.pdf layout...")
}

func main() {
	service := &OrderService{}
	order := NewOrder([]string{"Keyboard", "Mouse"}, "buyer@example.com")
	service.PlaceOrder(order)
}

```

At first glance it feels convenient. Everything about an order lives in one place. But look at what this class actually owns:

- Business validation rules
- Database persistence and raw SQL
- Email formatting and delivery
- PDF invoice layout and generation

Four completely unrelated reasons to change now live in one method. A change to your email template forces you to reopen the same file that holds your tax and SQL logic. One mistake there can break billing.

#### The smell

You try to describe the class and you need the word **and**. "It validates the order **and** saves it **and** emails the customer **and** builds the invoice." Every **and** is a hidden responsibility waiting to bite you.

---

## 2. Violating OCP: the switch that never stops growing

The Open Closed Principle says code should be **open for extension but closed for modification**. You should be able to add new behaviour without editing code that already works. The classic violation is a long chain of if else or a switch that you must reopen for every new case.

**javascript**

```javascript
class PaymentProcessor {

    public void pay(String type, double amount) {
        if (type.equals("CREDIT_CARD")) {
            // charge the card
        } else if (type.equals("PAYPAL")) {
            // call the PayPal API
        } else if (type.equals("UPI")) {
            // call the UPI gateway
        }
        // tomorrow you add CRYPTO, so you open this method again...
        // and again, and again
    }
}
```

**python**

```python
class PaymentProcessor:
    def pay(self, payment_type, amount):
        if payment_type == "CREDIT_CARD":
            print(f"Charging card for ${amount}")
        elif payment_type == "PAYPAL":
            print(f"Calling the PayPal API for ${amount}")
        elif payment_type == "UPI":
            print(f"Calling the UPI gateway for ${amount}")
        else:
            raise ValueError(f"Unknown payment type: {payment_type}")
        # tomorrow you add CRYPTO, so you open this method again...
        # and again, and again


if __name__ == "__main__":
    processor = PaymentProcessor()
    processor.pay("CREDIT_CARD", 49.99)
    processor.pay("UPI", 12.50)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor();
        processor.pay("CREDIT_CARD", 49.99);
        processor.pay("UPI", 12.50);
    }
}

class PaymentProcessor {

    public void pay(String type, double amount) {
        if (type.equals("CREDIT_CARD")) {
            System.out.println("Charging card for $" + amount);
        } else if (type.equals("PAYPAL")) {
            System.out.println("Calling the PayPal API for $" + amount);
        } else if (type.equals("UPI")) {
            System.out.println("Calling the UPI gateway for $" + amount);
        } else {
            throw new IllegalArgumentException("Unknown payment type: " + type);
        }
        // tomorrow you add CRYPTO, so you open this method again...
        // and again, and again
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class PaymentProcessor {
public:
    void pay(const std::string& type, double amount) {
        if (type == "CREDIT_CARD") {
            std::cout << "Charging card for $" << amount << "\n";
        } else if (type == "PAYPAL") {
            std::cout << "Calling the PayPal API for $" << amount << "\n";
        } else if (type == "UPI") {
            std::cout << "Calling the UPI gateway for $" << amount << "\n";
        } else {
            throw std::invalid_argument("Unknown payment type: " + type);
        }
        // tomorrow you add CRYPTO, so you open this method again...
        // and again, and again
    }
};

int main() {
    PaymentProcessor processor;
    processor.pay("CREDIT_CARD", 49.99);
    processor.pay("UPI", 12.50);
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
        PaymentProcessor processor = new PaymentProcessor();
        processor.Pay("CREDIT_CARD", 49.99);
        processor.Pay("UPI", 12.50);
    }
}

class PaymentProcessor
{
    public void Pay(string type, double amount)
    {
        string money = amount.ToString(CultureInfo.InvariantCulture);
        if (type == "CREDIT_CARD")
        {
            Console.WriteLine("Charging card for $" + money);
        }
        else if (type == "PAYPAL")
        {
            Console.WriteLine("Calling the PayPal API for $" + money);
        }
        else if (type == "UPI")
        {
            Console.WriteLine("Calling the UPI gateway for $" + money);
        }
        else
        {
            throw new ArgumentException("Unknown payment type: " + type);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type PaymentProcessor struct{}

func (p *PaymentProcessor) Pay(paymentType string, amount float64) {
	if paymentType == "CREDIT_CARD" {
		fmt.Printf("Charging card for $%v\n", amount)
	} else if paymentType == "PAYPAL" {
		fmt.Printf("Calling the PayPal API for $%v\n", amount)
	} else if paymentType == "UPI" {
		fmt.Printf("Calling the UPI gateway for $%v\n", amount)
	} else {
		panic("Unknown payment type: " + paymentType)
	}
}

func main() {
	processor := &PaymentProcessor{}
	processor.Pay("CREDIT_CARD", 49.99)
	processor.Pay("UPI", 12.50)
}

```

Every new payment type means editing this exact method. Each edit risks breaking the cases that already shipped and were already tested. The blast radius of a new feature is the entire class.

#### The smell

Adding a feature means changing old code instead of adding new code. When you find yourself typing `else if` for the tenth time, OCP is being violated.

---

## 3. Violating LSP: the subclass that breaks the promise

The Liskov Substitution Principle says a subclass should be usable anywhere its parent is expected, without surprises. The violation is a child that cannot honour the contract its parent advertises.

**javascript**

```javascript
class Bird {
    public void fly() {
        // move through the air
    }
}

class Ostrich extends Bird {
    @Override
    public void fly() {
        throw new UnsupportedOperationException("Ostriches cannot fly");
    }
}
```

**python**

```python
class Bird:
    def fly(self):
        print("Flying through the air")


class Ostrich(Bird):
    def fly(self):
        raise NotImplementedError("Ostriches cannot fly")


if __name__ == "__main__":
    bird = Bird()
    bird.fly()

    ostrich = Ostrich()
    try:
        ostrich.fly()
    except NotImplementedError as e:
        print(f"Caught: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Bird bird = new Bird();
        bird.fly();

        Bird ostrich = new Ostrich();
        try {
            ostrich.fly();
        } catch (UnsupportedOperationException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

class Bird {
    public void fly() {
        System.out.println("Flying through the air");
    }
}

class Ostrich extends Bird {
    @Override
    public void fly() {
        throw new UnsupportedOperationException("Ostriches cannot fly");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>

class Bird {
public:
    virtual void fly() {
        std::cout << "Flying through the air\n";
    }
    virtual ~Bird() = default;
};

class Ostrich : public Bird {
public:
    void fly() override {
        throw std::logic_error("Ostriches cannot fly");
    }
};

int main() {
    Bird bird;
    bird.fly();

    Ostrich ostrich;
    try {
        ostrich.fly();
    } catch (const std::logic_error& e) {
        std::cout << "Caught: " << e.what() << "\n";
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Bird bird = new Bird();
        bird.Fly();

        Bird ostrich = new Ostrich();
        try
        {
            ostrich.Fly();
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }
    }
}

class Bird
{
    public virtual void Fly()
    {
        Console.WriteLine("Flying through the air");
    }
}

class Ostrich : Bird
{
    public override void Fly()
    {
        throw new NotSupportedException("Ostriches cannot fly");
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

type Flyer interface {
	Fly() error
}

type Bird struct{}

func (b *Bird) Fly() error {
	fmt.Println("Flying through the air")
	return nil
}

type Ostrich struct {
	Bird
}

func (o *Ostrich) Fly() error {
	return errors.New("Ostriches cannot fly")
}

func main() {
	var bird Flyer = &Bird{}
	bird.Fly()

	var ostrich Flyer = &Ostrich{}
	if err := ostrich.Fly(); err != nil {
		fmt.Println("Caught: " + err.Error())
	}
}

```

On paper an Ostrich *is a* Bird, so inheritance feels right. But now any code that trusts the parent breaks:

**javascript**

```javascript
void sendAllBirdsHome(List<Bird> birds) {
    for (Bird b : birds) {
        b.fly();   // explodes the moment an Ostrich is in the list
    }
}
```

**python**

```python
class Bird:
    def fly(self):
        print("Flying through the air")


class Ostrich(Bird):
    def fly(self):
        raise NotImplementedError("Ostriches cannot fly")


class BirdSanctuary:
    def send_all_birds_home(self, birds):
        for bird in birds:
            bird.fly()  # explodes the moment an Ostrich is in the list


if __name__ == "__main__":
    sanctuary = BirdSanctuary()
    birds = [Bird(), Ostrich()]
    try:
        sanctuary.send_all_birds_home(birds)
    except NotImplementedError as e:
        print(f"Crashed on: {e}")

```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        BirdSanctuary sanctuary = new BirdSanctuary();
        List<Bird> birds = List.of(new Bird(), new Ostrich());
        try {
            sanctuary.sendAllBirdsHome(birds);
        } catch (UnsupportedOperationException e) {
            System.out.println("Crashed on: " + e.getMessage());
        }
    }
}

class Bird {
    public void fly() {
        System.out.println("Flying through the air");
    }
}

class Ostrich extends Bird {
    @Override
    public void fly() {
        throw new UnsupportedOperationException("Ostriches cannot fly");
    }
}

class BirdSanctuary {
    void sendAllBirdsHome(List<Bird> birds) {
        for (Bird b : birds) {
            b.fly();   // explodes the moment an Ostrich is in the list
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <memory>
#include <stdexcept>

class Bird {
public:
    virtual void fly() {
        std::cout << "Flying through the air\n";
    }
    virtual ~Bird() = default;
};

class Ostrich : public Bird {
public:
    void fly() override {
        throw std::logic_error("Ostriches cannot fly");
    }
};

class BirdSanctuary {
public:
    void sendAllBirdsHome(const std::vector<std::shared_ptr<Bird>>& birds) {
        for (const auto& b : birds) {
            b->fly();   // explodes the moment an Ostrich is in the list
        }
    }
};

int main() {
    BirdSanctuary sanctuary;
    std::vector<std::shared_ptr<Bird>> birds = {
        std::make_shared<Bird>(), std::make_shared<Ostrich>()
    };
    try {
        sanctuary.sendAllBirdsHome(birds);
    } catch (const std::logic_error& e) {
        std::cout << "Crashed on: " << e.what() << "\n";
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
    static void Main(string[] args)
    {
        BirdSanctuary sanctuary = new BirdSanctuary();
        List<Bird> birds = new List<Bird> { new Bird(), new Ostrich() };
        try
        {
            sanctuary.SendAllBirdsHome(birds);
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Crashed on: " + e.Message);
        }
    }
}

class Bird
{
    public virtual void Fly()
    {
        Console.WriteLine("Flying through the air");
    }
}

class Ostrich : Bird
{
    public override void Fly()
    {
        throw new NotSupportedException("Ostriches cannot fly");
    }
}

class BirdSanctuary
{
    public void SendAllBirdsHome(List<Bird> birds)
    {
        foreach (Bird b in birds)
        {
            b.Fly();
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

type Flyer interface {
	Fly() error
}

type Bird struct{}

func (b *Bird) Fly() error {
	fmt.Println("Flying through the air")
	return nil
}

type Ostrich struct {
	Bird
}

func (o *Ostrich) Fly() error {
	return errors.New("Ostriches cannot fly")
}

type BirdSanctuary struct{}

func (s *BirdSanctuary) SendAllBirdsHome(birds []Flyer) error {
	for _, b := range birds {
		if err := b.Fly(); err != nil {
			return err
		}
	}
	return nil
}

func main() {
	sanctuary := &BirdSanctuary{}
	birds := []Flyer{&Bird{}, &Ostrich{}}
	if err := sanctuary.SendAllBirdsHome(birds); err != nil {
		fmt.Println("Crashed on: " + err.Error())
	}
}

```

The caller did everything correctly. It was promised a Bird that can fly, and the subclass quietly broke that promise. The bug shows up far away from the Ostrich class, which makes it painful to trace.

#### The smell

A subclass throws `UnsupportedOperationException`, returns null where the parent never would, or leaves an inherited method empty. If a child has to disable part of its parent, the inheritance is wrong.

---

## 4. Violating ISP: the fat interface

The Interface Segregation Principle says no class should be forced to depend on methods it does not use. The violation is one bloated interface that lumps unrelated capabilities together.

**javascript**

```javascript
interface Machine {
    void print(Document d);
    void scan(Document d);
    void fax(Document d);
}

class OldPrinter implements Machine {

    public void print(Document d) {
        // this is all it can actually do
    }

    public void scan(Document d) {
        throw new UnsupportedOperationException();
    }

    public void fax(Document d) {
        throw new UnsupportedOperationException();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Machine(ABC):
    @abstractmethod
    def print(self, document):
        ...

    @abstractmethod
    def scan(self, document):
        ...

    @abstractmethod
    def fax(self, document):
        ...


class OldPrinter(Machine):
    def print(self, document):
        print(f"Printing: {document}")

    def scan(self, document):
        raise NotImplementedError("OldPrinter cannot scan")

    def fax(self, document):
        raise NotImplementedError("OldPrinter cannot fax")


if __name__ == "__main__":
    printer = OldPrinter()
    printer.print("invoice.txt")
    try:
        printer.scan("invoice.txt")
    except NotImplementedError as e:
        print(f"Caught: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Machine printer = new OldPrinter();
        printer.print("invoice.txt");
        try {
            printer.scan("invoice.txt");
        } catch (UnsupportedOperationException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

interface Machine {
    void print(String document);
    void scan(String document);
    void fax(String document);
}

class OldPrinter implements Machine {

    public void print(String document) {
        System.out.println("Printing: " + document);
    }

    public void scan(String document) {
        throw new UnsupportedOperationException("OldPrinter cannot scan");
    }

    public void fax(String document) {
        throw new UnsupportedOperationException("OldPrinter cannot fax");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class Machine {
public:
    virtual void print(const std::string& document) = 0;
    virtual void scan(const std::string& document) = 0;
    virtual void fax(const std::string& document) = 0;
    virtual ~Machine() = default;
};

class OldPrinter : public Machine {
public:
    void print(const std::string& document) override {
        std::cout << "Printing: " << document << "\n";
    }

    void scan(const std::string& document) override {
        throw std::logic_error("OldPrinter cannot scan");
    }

    void fax(const std::string& document) override {
        throw std::logic_error("OldPrinter cannot fax");
    }
};

int main() {
    OldPrinter printer;
    printer.print("invoice.txt");
    try {
        printer.scan("invoice.txt");
    } catch (const std::logic_error& e) {
        std::cout << "Caught: " << e.what() << "\n";
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        IMachine printer = new OldPrinter();
        printer.Print("invoice.txt");
        try
        {
            printer.Scan("invoice.txt");
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }
    }
}

interface IMachine
{
    void Print(string document);
    void Scan(string document);
    void Fax(string document);
}

class OldPrinter : IMachine
{
    public void Print(string document)
    {
        Console.WriteLine("Printing: " + document);
    }

    public void Scan(string document)
    {
        throw new NotSupportedException("OldPrinter cannot scan");
    }

    public void Fax(string document)
    {
        throw new NotSupportedException("OldPrinter cannot fax");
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

type Machine interface {
	Print(document string) error
	Scan(document string) error
	Fax(document string) error
}

type OldPrinter struct{}

func (p *OldPrinter) Print(document string) error {
	fmt.Println("Printing: " + document)
	return nil
}

func (p *OldPrinter) Scan(document string) error {
	return errors.New("OldPrinter cannot scan")
}

func (p *OldPrinter) Fax(document string) error {
	return errors.New("OldPrinter cannot fax")
}

func main() {
	var printer Machine = &OldPrinter{}
	printer.Print("invoice.txt")
	if err := printer.Scan("invoice.txt"); err != nil {
		fmt.Println("Caught: " + err.Error())
	}
}

```

The OldPrinter only prints, but the `Machine` interface forces it to pretend it can scan and fax. It is dragged into changes it has nothing to do with. The day someone adds a `staple` method to the interface, every printer in the codebase stops compiling.

#### The smell

A class implements an interface but fills half the methods with empty bodies or exceptions. The interface is asking for more than any single client actually needs.

---

## 5. Violating DIP: welded to the details

The Dependency Inversion Principle says high level code should depend on abstractions, not on concrete details. The violation is a high level class that reaches out and builds its own low level dependency with `new`.

**javascript**

```javascript
class MySqlOrderStore {
    public void save(Order order) {
        // raw MySQL specific code
    }
}

class OrderService {
    // hard wired to one concrete database
    private MySqlOrderStore store = new MySqlOrderStore();

    public void place(Order order) {
        store.save(order);
    }
}
```

**python**

```python
class MySqlOrderStore:
    def save(self, order):
        print(f"Saving '{order}' with raw MySQL-specific code")


class OrderService:
    def __init__(self):
        # hard wired to one concrete database
        self.store = MySqlOrderStore()

    def place(self, order):
        self.store.save(order)


if __name__ == "__main__":
    service = OrderService()
    service.place("Order #1001")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        service.place("Order #1001");
    }
}

class MySqlOrderStore {
    public void save(String order) {
        System.out.println("Saving '" + order + "' with raw MySQL-specific code");
    }
}

class OrderService {
    // hard wired to one concrete database
    private MySqlOrderStore store = new MySqlOrderStore();

    public void place(String order) {
        store.save(order);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class MySqlOrderStore {
public:
    void save(const std::string& order) {
        std::cout << "Saving '" << order << "' with raw MySQL-specific code\n";
    }
};

class OrderService {
public:
    // hard wired to one concrete database
    void place(const std::string& order) {
        store_.save(order);
    }

private:
    MySqlOrderStore store_;
};

int main() {
    OrderService service;
    service.place("Order #1001");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        service.Place("Order #1001");
    }
}

class MySqlOrderStore
{
    public void Save(string order)
    {
        Console.WriteLine("Saving '" + order + "' with raw MySQL-specific code");
    }
}

class OrderService
{
    private MySqlOrderStore store = new MySqlOrderStore();

    public void Place(string order)
    {
        store.Save(order);
    }
}

```

**go**

```go
package main

import "fmt"

type MySqlOrderStore struct{}

func (m *MySqlOrderStore) Save(order string) {
	fmt.Println("Saving '" + order + "' with raw MySQL-specific code")
}

type OrderService struct {
	store *MySqlOrderStore
}

func NewOrderService() *OrderService {
	return &OrderService{store: &MySqlOrderStore{}}
}

func (s *OrderService) Place(order string) {
	s.store.Save(order)
}

func main() {
	service := NewOrderService()
	service.Place("Order #1001")
}

```

OrderService is now welded to MySQL. The consequences pile up:

- You cannot swap MySQL for Postgres without editing OrderService.
- You cannot unit test placing an order without a real database running.
- High level policy and low level storage are stuck in the same blob of code.

#### The smell

A business class uses `new` to create a database, an email client, or an API client directly. The important code knows the brand name of its tools instead of just their job.

---

## 6. A quick smell checklist

You do not need to memorise five definitions. When something feels off, run through these questions:

- **SRP**: do I need the word "and" to describe this class?
- **OCP**: to add a feature, am I editing old code instead of adding new code?
- **LSP**: does any subclass throw, return null, or do nothing where the parent would not?
- **ISP**: is a class forced to implement methods it leaves empty?
- **DIP**: does my important logic build its own tools with "new"?

> A violation is rarely one big mistake. It is a small shortcut that nobody cleaned up, repeated until the code became hard to change.

---

## 7. Common questions

**Is every God Class a violation?** - Almost always, yes, once it grows. A tiny script can hold a few jobs and stay readable. But the moment unrelated reasons to change share a file, SRP is already cracking. Watch the trend, not just the snapshot.

**Is one if else statement an OCP violation?** - No. A single branch is fine. The violation is the **pattern**: a growing chain that you must reopen for every new type. If new cases keep arriving, that is your signal to switch to extension.

**How do I spot an LSP violation early?** - Read the subclass and ask: does it weaken any promise the parent made? A narrower return, a new exception, or a stricter input are all red flags. If a subclass surprises a caller, it is breaking substitution.

**Do these violations always need fixing right now?** - No. A violation is a cost, not a crime. If the code is stable and rarely touched, leave it. Fix violations in the places that change often, because that is where they actually hurt you.

---

Spotting violations is the first half of the skill. Once you can name the smell, the next step is turning that messy code into something clean, one safe move at a time. That is exactly what we do in **Refactoring to SOLID**.
