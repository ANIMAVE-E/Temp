# Unit Testing and Testability

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/unit-testing-and-testability

A well layered request pipeline, middleware, request context, thin controllers, a business logic layer, buys you something concrete: every piece of it can be tested on its own, without the rest of the system running.

That property has a name: **testability**. It does not happen automatically just because code works correctly. It is a design choice, and this topic is about what that choice actually looks like in practice.

---

## 1. The Problem: Code That Resists Testing

Here is a method that generates an invoice. It works fine in production. Writing a test for it is a different story.

**java**

```java
import java.time.LocalDate;

public class Main {
    public static void main(String[] args) {
        Order order = new Order("o1", 100.0, "customer@example.com");
        InvoiceService service = new InvoiceService();
        service.generateInvoice(order);
    }
}

class InvoiceService {

    void generateInvoice(Order order) {
        double total = order.getSubtotal() * 1.18; // tax baked in here

        LocalDate issuedOn = LocalDate.now();       // hidden dependency: wall clock

        EmailService emailService = new EmailService(); // hidden dependency: created internally
        emailService.send(order.getCustomerEmail(),
            "Invoice for " + total + ", issued " + issuedOn);

        FileUtils.writeToDisk("/invoices/" + order.getId() + ".pdf", total); // static, side effect
    }
}

class Order {
    private final String id;
    private final double subtotal;
    private final String customerEmail;

    Order(String id, double subtotal, String customerEmail) {
        this.id = id;
        this.subtotal = subtotal;
        this.customerEmail = customerEmail;
    }

    String getId() { return id; }
    double getSubtotal() { return subtotal; }
    String getCustomerEmail() { return customerEmail; }
}

class EmailService {
    void send(String to, String body) {
        System.out.println("EmailService: real email sent to " + to);
    }
}

class FileUtils {
    static void writeToDisk(String path, double total) {
        System.out.println("FileUtils: real file written to " + path + " with total " + total);
    }
}

```

**python**

```python
from datetime import date


class Order:
    def __init__(self, id, subtotal, customer_email):
        self.id = id
        self.subtotal = subtotal
        self.customer_email = customer_email


class EmailService:
    def send(self, to, body):
        print(f"EmailService: real email sent to {to}")


class FileUtils:
    @staticmethod
    def write_to_disk(path, total):
        print(f"FileUtils: real file written to {path} with total {total}")


class InvoiceService:

    def generate_invoice(self, order):
        total = order.subtotal * 1.18          # tax baked in here

        issued_on = date.today()               # hidden dependency: wall clock

        email_service = EmailService()         # hidden dependency: created internally
        email_service.send(
            order.customer_email,
            f"Invoice for {total}, issued {issued_on}",
        )

        FileUtils.write_to_disk(f"/invoices/{order.id}.pdf", total)  # static, side effect


def main():
    order = Order("o1", 100.0, "customer@example.com")
    service = InvoiceService()
    service.generate_invoice(order)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <chrono>
#include <ctime>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << std::setprecision(15) << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) text += ".0";
    return text;
}

std::string formatDate(std::chrono::system_clock::time_point point) {
    std::time_t raw = std::chrono::system_clock::to_time_t(point);
    char buffer[16];
    std::strftime(buffer, sizeof(buffer), "%Y-%m-%d", std::localtime(&raw));
    return buffer;
}

class Order {
    std::string id_;
    double subtotal_;
    std::string customerEmail_;

public:
    Order(std::string id, double subtotal, std::string customerEmail)
        : id_(std::move(id)), subtotal_(subtotal), customerEmail_(std::move(customerEmail)) {}

    const std::string& id() const { return id_; }
    double subtotal() const { return subtotal_; }
    const std::string& customerEmail() const { return customerEmail_; }
};

class EmailService {
public:
    void send(const std::string& to, const std::string& body) {
        std::cout << "EmailService: real email sent to " << to << "\n";
    }
};

class FileUtils {
public:
    static void writeToDisk(const std::string& path, double total) {
        std::cout << "FileUtils: real file written to " << path << " with total " << formatDouble(total) << "\n";
    }
};

class InvoiceService {
public:
    void generateInvoice(const Order& order) {
        double total = order.subtotal() * 1.18;      // tax baked in here

        auto issuedOn = std::chrono::system_clock::now();  // hidden dependency: wall clock

        EmailService emailService;                   // hidden dependency: created internally
        emailService.send(order.customerEmail(),
            "Invoice for " + formatDouble(total) + ", issued " + formatDate(issuedOn));

        FileUtils::writeToDisk("/invoices/" + order.id() + ".pdf", total); // static, side effect
    }
};

int main() {
    Order order("o1", 100.0, "customer@example.com");
    InvoiceService service;
    service.generateInvoice(order);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E")) text += ".0";
        return text;
    }

    static void Main(string[] args)
    {
        Order order = new Order("o1", 100.0, "customer@example.com");
        InvoiceService service = new InvoiceService();
        service.GenerateInvoice(order);
    }
}

class InvoiceService
{
    public void GenerateInvoice(Order order)
    {
        double total = order.Subtotal * 1.18; // tax baked in here

        DateTime issuedOn = DateTime.Today;    // hidden dependency: wall clock

        EmailService emailService = new EmailService(); // hidden dependency: created internally
        emailService.Send(order.CustomerEmail,
            "Invoice for " + Program.FormatDouble(total) + ", issued " + issuedOn.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture));

        FileUtils.WriteToDisk("/invoices/" + order.Id + ".pdf", total); // static, side effect
    }
}

class Order
{
    public string Id { get; private set; }
    public double Subtotal { get; private set; }
    public string CustomerEmail { get; private set; }

    public Order(string id, double subtotal, string customerEmail)
    {
        Id = id;
        Subtotal = subtotal;
        CustomerEmail = customerEmail;
    }
}

class EmailService
{
    public void Send(string to, string body)
    {
        Console.WriteLine("EmailService: real email sent to " + to);
    }
}

static class FileUtils
{
    public static void WriteToDisk(string path, double total)
    {
        Console.WriteLine("FileUtils: real file written to " + path + " with total " + Program.FormatDouble(total));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"time"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Order struct {
	id            string
	subtotal      float64
	customerEmail string
}

func NewOrder(id string, subtotal float64, customerEmail string) Order {
	return Order{id: id, subtotal: subtotal, customerEmail: customerEmail}
}

func (o Order) ID() string            { return o.id }
func (o Order) Subtotal() float64     { return o.subtotal }
func (o Order) CustomerEmail() string { return o.customerEmail }

type EmailService struct{}

func (e *EmailService) Send(to string, body string) {
	fmt.Println("EmailService: real email sent to " + to)
}

type fileUtils struct{}

var FileUtils fileUtils

func (fileUtils) WriteToDisk(path string, total float64) {
	fmt.Println("FileUtils: real file written to " + path + " with total " + formatDouble(total))
}

type InvoiceService struct{}

func (s *InvoiceService) GenerateInvoice(order Order) {
	total := order.Subtotal() * 1.18 // tax baked in here

	issuedOn := time.Now().Format("2006-01-02") // hidden dependency: wall clock

	emailService := &EmailService{} // hidden dependency: created internally
	emailService.Send(order.CustomerEmail(),
		"Invoice for "+formatDouble(total)+", issued "+issuedOn)

	FileUtils.WriteToDisk("/invoices/"+order.ID()+".pdf", total) // static, side effect
}

func main() {
	order := NewOrder("o1", 100.0, "customer@example.com")
	service := &InvoiceService{}
	service.GenerateInvoice(order)
}

```

To test this method's tax calculation, a single number, you would also need to fake the system clock, intercept a real email being sent by a freshly constructed `EmailService`, and stop a PDF from actually being written to disk. All three are hidden dependencies the method creates for itself, invisible from its signature.

- The wall clock is read directly inside the method, so the test's expected output depends on what day it happens to run.
- `new EmailService()` is created inside the method, so a test cannot substitute a fake without editing the method itself.
- A static `FileUtils` call performs a real disk write, a side effect a test has no way to intercept.

---

## 2. What Makes Code Hard to Test

Every problem in the example above is one instance of a general pattern.

- **Hidden dependencies**: objects created with `new` inside a method, or reached through a static singleton, cannot be substituted from outside.
- **Static and global mutable state**: shared state that tests cannot isolate from each other, one test's changes can leak into the next.
- **Side effects buried inside logic**: a method that looks like a calculation but also sends an email or writes a file, forcing every test of the calculation to also handle the side effect.
- **Doing too much in one function**: more responsibilities means more setup required just to reach the one behavior a test actually cares about.
- **Tight coupling to frameworks or infrastructure**: code that only runs inside a live servlet container or against a real database connection cannot run in a fast, isolated test.

**java**

```java
public class Main {
    public static void main(String[] args) {
        PricingEngine engine = new PricingEngine();
        System.out.println("applyDiscount(100.0) = " + engine.applyDiscount(100.0));

        DiscountConfig.getInstance().setFlatDiscount(25.0);
        System.out.println("After another test changes the singleton: " + engine.applyDiscount(100.0));
    }
}

class PricingEngine {
    double applyDiscount(double amount) {
        // A static singleton, invisible in the method signature,
        // impossible to substitute without changing global state
        return amount - DiscountConfig.getInstance().getFlatDiscount();
    }
}

class DiscountConfig {
    private static final DiscountConfig INSTANCE = new DiscountConfig();
    private double flatDiscount = 10.0;

    private DiscountConfig() {}

    static DiscountConfig getInstance() { return INSTANCE; }

    double getFlatDiscount() { return flatDiscount; }

    void setFlatDiscount(double flatDiscount) { this.flatDiscount = flatDiscount; }
}

```

**python**

```python
class DiscountConfig:
    _instance = None

    def __init__(self):
        self.flat_discount = 10.0

    @classmethod
    def get_instance(cls):
        if cls._instance is None:
            cls._instance = cls()
        return cls._instance


class PricingEngine:
    def apply_discount(self, amount):
        # A module level singleton, invisible in the method signature,
        # impossible to substitute without changing global state
        return amount - DiscountConfig.get_instance().flat_discount


def main():
    engine = PricingEngine()
    print(f"applyDiscount(100.0) = {engine.apply_discount(100.0)}")

    DiscountConfig.get_instance().flat_discount = 25.0
    print(f"After another test changes the singleton: {engine.apply_discount(100.0)}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << std::setprecision(15) << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) text += ".0";
    return text;
}

class DiscountConfig {
    double flatDiscount_ = 10.0;

    DiscountConfig() {}

public:
    static DiscountConfig& getInstance() {
        static DiscountConfig instance;
        return instance;
    }

    double flatDiscount() const { return flatDiscount_; }

    void setFlatDiscount(double flatDiscount) { flatDiscount_ = flatDiscount; }
};

class PricingEngine {
public:
    double applyDiscount(double amount) {
        // A static singleton, invisible in the method signature,
        // impossible to substitute without changing global state
        return amount - DiscountConfig::getInstance().flatDiscount();
    }
};

int main() {
    PricingEngine engine;
    std::cout << "applyDiscount(100.0) = " << formatDouble(engine.applyDiscount(100.0)) << "\n";

    DiscountConfig::getInstance().setFlatDiscount(25.0);
    std::cout << "After another test changes the singleton: " << formatDouble(engine.applyDiscount(100.0)) << "\n";
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E")) text += ".0";
        return text;
    }

    static void Main(string[] args)
    {
        PricingEngine engine = new PricingEngine();
        Console.WriteLine("applyDiscount(100.0) = " + FormatDouble(engine.ApplyDiscount(100.0)));

        DiscountConfig.GetInstance().FlatDiscount = 25.0;
        Console.WriteLine("After another test changes the singleton: " + FormatDouble(engine.ApplyDiscount(100.0)));
    }
}

class PricingEngine
{
    public double ApplyDiscount(double amount)
    {
        // A static singleton, invisible in the method signature,
        // impossible to substitute without changing global state
        return amount - DiscountConfig.GetInstance().FlatDiscount;
    }
}

class DiscountConfig
{
    private static readonly DiscountConfig Instance = new DiscountConfig();

    public double FlatDiscount { get; set; }

    private DiscountConfig()
    {
        FlatDiscount = 10.0;
    }

    public static DiscountConfig GetInstance()
    {
        return Instance;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type DiscountConfig struct {
	flatDiscount float64
}

var discountConfigInstance = &DiscountConfig{flatDiscount: 10.0}

func GetInstance() *DiscountConfig { return discountConfigInstance }

func (c *DiscountConfig) FlatDiscount() float64 { return c.flatDiscount }

func (c *DiscountConfig) SetFlatDiscount(flatDiscount float64) { c.flatDiscount = flatDiscount }

type PricingEngine struct{}

func (p *PricingEngine) ApplyDiscount(amount float64) float64 {
	// A static singleton, invisible in the method signature,
	// impossible to substitute without changing global state
	return amount - GetInstance().FlatDiscount()
}

func main() {
	engine := &PricingEngine{}
	fmt.Println("applyDiscount(100.0) = " + formatDouble(engine.ApplyDiscount(100.0)))

	GetInstance().SetFlatDiscount(25.0)
	fmt.Println("After another test changes the singleton: " + formatDouble(engine.ApplyDiscount(100.0)))
}

```

`DiscountConfig.getInstance()` is invisible to anyone reading the method's signature, and invisible to a test trying to control it.

---

## 3. What Makes Code Easy to Test

The fixes mirror the problems directly, and they are not new ideas introduced just for testing. They are the same layering principles this series has been building toward all along.

##### Dependency Injection

Dependencies arrive as constructor or method parameters instead of being created internally. A test passes in a fake. Production code passes in the real thing. Neither the class nor its logic has to change.

##### Pure Functions Where Possible

A function with no side effects and no hidden inputs is the easiest thing in the codebase to test, call it, check the return value, nothing else to set up.

**java**

```java
public class Main {
    public static void main(String[] args) {
        PricingEngine engine = new PricingEngine();

        // Trivial to test: no setup beyond the two numbers being passed in
        assertEquals(90.0, engine.applyDiscount(100.0, 0.10));
        System.out.println("PASS applyDiscount(100.0, 0.10) returned 90.0");
    }

    static void assertEquals(double expected, double actual) {
        if (Math.abs(expected - actual) > 1e-9) {
            throw new AssertionError("expected " + expected + " but was " + actual);
        }
    }
}

// Same input always produces the same output, no side effects at all
class PricingEngine {
    double applyDiscount(double amount, double discountRate) {
        return amount - (amount * discountRate);
    }
}

```

**python**

```python
# Same input always produces the same output, no side effects at all
class PricingEngine:
    def apply_discount(self, amount, discount_rate):
        return amount - (amount * discount_rate)


def main():
    engine = PricingEngine()

    # Trivial to test: no setup beyond the two numbers being passed in
    assert engine.apply_discount(100.0, 0.10) == 90.0
    print("PASS applyDiscount(100.0, 0.10) returned 90.0")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <cmath>
#include <iostream>
#include <stdexcept>
#include <string>

void EXPECT_DOUBLE_EQ(double expected, double actual) {
    if (std::fabs(expected - actual) > 1e-9) {
        throw std::runtime_error("expected " + std::to_string(expected) + " but was " + std::to_string(actual));
    }
}

// Same input always produces the same output, no side effects at all
class PricingEngine {
public:
    double applyDiscount(double amount, double discountRate) const {
        return amount - (amount * discountRate);
    }
};

int main() {
    PricingEngine engine;

    // Trivial to test: no setup beyond the two numbers being passed in
    EXPECT_DOUBLE_EQ(90.0, engine.applyDiscount(100.0, 0.10));
    std::cout << "PASS applyDiscount(100.0, 0.10) returned 90.0\n";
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
        PricingEngine engine = new PricingEngine();

        // Trivial to test: no setup beyond the two numbers being passed in
        AssertEquals(90.0, engine.ApplyDiscount(100.0, 0.10));
        Console.WriteLine("PASS applyDiscount(100.0, 0.10) returned 90.0");
    }

    static void AssertEquals(double expected, double actual)
    {
        if (Math.Abs(expected - actual) > 1e-9)
        {
            throw new Exception("expected " + expected + " but was " + actual);
        }
    }
}

// Same input always produces the same output, no side effects at all
class PricingEngine
{
    public double ApplyDiscount(double amount, double discountRate)
    {
        return amount - (amount * discountRate);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

// Same input always produces the same output, no side effects at all
type PricingEngine struct{}

func (p *PricingEngine) ApplyDiscount(amount float64, discountRate float64) float64 {
	return amount - (amount * discountRate)
}

func assertEquals(expected float64, actual float64) {
	if math.Abs(expected-actual) > 1e-9 {
		panic(fmt.Sprintf("expected %v but was %v", expected, actual))
	}
}

func main() {
	engine := &PricingEngine{}

	// Trivial to test: no setup beyond the two numbers being passed in
	assertEquals(90.0, engine.ApplyDiscount(100.0, 0.10))
	fmt.Println("PASS applyDiscount(100.0, 0.10) returned 90.0")
}

```

##### Small, Single-Responsibility Units

A method that does one thing has exactly one thing a test needs to verify. This is the same payoff the Controllers, Handlers and Services topic described: business logic separated from HTTP concerns means testing business logic never requires a running web server.

##### Seams for Substituting Fakes

An interface at an integration point, a repository, an email sender, a payment gateway, gives tests a place to plug in a fake without touching the class under test at all.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        EmailSender production = new SmtpEmailSender();
        production.send("a@b.com", "Your invoice is ready");
        System.out.println("Production sender used, nothing to inspect");

        FakeEmailSender fake = new FakeEmailSender();
        fake.send("a@b.com", "Your invoice is ready");
        fake.send("c@d.com", "Payment received");
        System.out.println("Fake sender captured " + fake.sentMessages.size() + " messages");
        for (String message : fake.sentMessages) {
            System.out.println("  " + message);
        }
    }
}

interface EmailSender {
    void send(String to, String body);
}

class SmtpEmailSender implements EmailSender {
    public void send(String to, String body) { /* real network call */ }
}

class FakeEmailSender implements EmailSender {
    List<String> sentMessages = new ArrayList<>();
    public void send(String to, String body) { sentMessages.add(to + ": " + body); }
}

```

**python**

```python
from abc import ABC, abstractmethod


class EmailSender(ABC):
    @abstractmethod
    def send(self, to, body): ...


class SmtpEmailSender(EmailSender):
    def send(self, to, body):
        pass  # real network call


class FakeEmailSender(EmailSender):
    def __init__(self):
        self.sent_messages = []

    def send(self, to, body):
        self.sent_messages.append(f"{to}: {body}")


def main():
    production = SmtpEmailSender()
    production.send("a@b.com", "Your invoice is ready")
    print("Production sender used, nothing to inspect")

    fake = FakeEmailSender()
    fake.send("a@b.com", "Your invoice is ready")
    fake.send("c@d.com", "Payment received")
    print(f"Fake sender captured {len(fake.sent_messages)} messages")
    for message in fake.sent_messages:
        print(f"  {message}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class EmailSender {
public:
    virtual ~EmailSender() = default;
    virtual void send(const std::string& to, const std::string& body) = 0;
};

class SmtpEmailSender : public EmailSender {
public:
    void send(const std::string& to, const std::string& body) override { /* real network call */ }
};

class FakeEmailSender : public EmailSender {
public:
    std::vector<std::string> sentMessages;
    void send(const std::string& to, const std::string& body) override {
        sentMessages.push_back(to + ": " + body);
    }
};

int main() {
    std::unique_ptr<EmailSender> production = std::make_unique<SmtpEmailSender>();
    production->send("a@b.com", "Your invoice is ready");
    std::cout << "Production sender used, nothing to inspect\n";

    FakeEmailSender fake;
    fake.send("a@b.com", "Your invoice is ready");
    fake.send("c@d.com", "Payment received");
    std::cout << "Fake sender captured " << fake.sentMessages.size() << " messages\n";
    for (const std::string& message : fake.sentMessages) {
        std::cout << "  " << message << "\n";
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
        EmailSender production = new SmtpEmailSender();
        production.Send("a@b.com", "Your invoice is ready");
        Console.WriteLine("Production sender used, nothing to inspect");

        FakeEmailSender fake = new FakeEmailSender();
        fake.Send("a@b.com", "Your invoice is ready");
        fake.Send("c@d.com", "Payment received");
        Console.WriteLine("Fake sender captured " + fake.SentMessages.Count + " messages");
        foreach (string message in fake.SentMessages)
        {
            Console.WriteLine("  " + message);
        }
    }
}

interface EmailSender
{
    void Send(string to, string body);
}

class SmtpEmailSender : EmailSender
{
    public void Send(string to, string body) { /* real network call */ }
}

class FakeEmailSender : EmailSender
{
    public List<string> SentMessages = new List<string>();
    public void Send(string to, string body) { SentMessages.Add(to + ": " + body); }
}

```

**go**

```go
package main

import "fmt"

type EmailSender interface {
	Send(to string, body string)
}

type SmtpEmailSender struct{}

func (s *SmtpEmailSender) Send(to string, body string) { /* real network call */ }

type FakeEmailSender struct {
	SentMessages []string
}

func (f *FakeEmailSender) Send(to string, body string) {
	f.SentMessages = append(f.SentMessages, to+": "+body)
}

func main() {
	var production EmailSender = &SmtpEmailSender{}
	production.Send("a@b.com", "Your invoice is ready")
	fmt.Println("Production sender used, nothing to inspect")

	fake := &FakeEmailSender{}
	fake.Send("a@b.com", "Your invoice is ready")
	fake.Send("c@d.com", "Payment received")
	fmt.Printf("Fake sender captured %d messages\n", len(fake.SentMessages))
	for _, message := range fake.SentMessages {
		fmt.Println("  " + message)
	}
}

```

**A seam: production and test can each plug in their own implementation**

![A service depending on a repository interface, satisfied by a real implementation or a test fake](../images/unit-testing-and-testability/1784621790346-201707989.png)

---

## 4. Unit Tests vs Other Kinds of Tests

A **unit test** verifies one small piece of behavior, usually a single method or class, in isolation, with its dependencies faked. It runs in milliseconds and touches no network, database, or filesystem. Just enough context to place it among its neighbors:

| Test Type | Scope | Typical Speed |
|---|---|---|
| Unit | One class or method, dependencies faked | Milliseconds |
| Integration | A class plus a real collaborator, like an actual database | Seconds |
| End to end | The whole system, through its real entry point | Seconds to minutes |

**Scope grows, speed drops**

![Unit tests cover one class, integration tests add real infrastructure, end to end tests cover everything](../images/unit-testing-and-testability/1784621786259-850596297.png)

This topic is about the first one specifically, and about the design choices that make the first one possible at all.

---

## 5. Mocking, Stubbing, and the Risk of Over-Mocking

A **stub** is a fake that returns canned data when asked. A **mock** is a fake a test later asks, did you get called correctly. Both let a test isolate the one unit it actually cares about from everything that unit depends on.

**java**

```java
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        new InvoiceServiceTest().invoice_appliesTaxCorrectly();
        System.out.println("PASS invoice_appliesTaxCorrectly");
    }
}

@interface Test {}

class InvoiceServiceTest {

    @Test
    void invoice_appliesTaxCorrectly() {
        MockOrderRepository repo = new MockOrderRepository();
        repo.stubFindById("o1", new Order("o1", 100.0)); // stub: returns canned data

        MockEmailSender emailSender = new MockEmailSender();

        InvoiceService service = new InvoiceService(repo, emailSender, Clock.systemUTC());
        service.generateInvoice("o1");

        emailSender.verifySend("customer@example.com", "118.0"); // mock: verifies interaction
    }
}

class MockOrderRepository implements OrderRepository {
    private final Map<String, Order> stubs = new HashMap<>();

    void stubFindById(String orderId, Order order) { stubs.put(orderId, order); }

    public Order findById(String orderId) {
        if (!stubs.containsKey(orderId)) throw new AssertionError("unexpected findById(" + orderId + ")");
        return stubs.get(orderId);
    }
}

class MockEmailSender implements EmailSender {
    private final List<String[]> calls = new ArrayList<>();

    public void send(String to, String body) { calls.add(new String[] { to, body }); }

    void verifySend(String expectedTo, String expectedText) {
        for (String[] call : calls) {
            if (call[0].equals(expectedTo) && call[1].contains(expectedText)) {
                System.out.println("verified: send to " + expectedTo + " with \"" + expectedText + "\" in the body");
                return;
            }
        }
        throw new AssertionError("send(" + expectedTo + ", ..." + expectedText + "...) was never called");
    }
}

class InvoiceService {
    private final OrderRepository orderRepository;
    private final EmailSender emailSender;
    private final Clock clock;

    InvoiceService(OrderRepository orderRepository, EmailSender emailSender, Clock clock) {
        this.orderRepository = orderRepository;
        this.emailSender = emailSender;
        this.clock = clock;
    }

    void generateInvoice(String orderId) {
        Order order = orderRepository.findById(orderId);
        double total = calculateTotal(order.getSubtotal());
        LocalDate issuedOn = LocalDate.now(clock);

        emailSender.send(order.getCustomerEmail(),
            "Invoice for " + total + ", issued " + issuedOn);
    }

    double calculateTotal(double subtotal) {
        return subtotal * 1.18;
    }
}

class Order {
    private final String id;
    private final double subtotal;
    private final String customerEmail;

    Order(String id, double subtotal) {
        this(id, subtotal, "customer@example.com");
    }

    Order(String id, double subtotal, String customerEmail) {
        this.id = id;
        this.subtotal = subtotal;
        this.customerEmail = customerEmail;
    }

    String getId() { return id; }
    double getSubtotal() { return subtotal; }
    String getCustomerEmail() { return customerEmail; }
}

interface OrderRepository {
    Order findById(String orderId);
}

interface EmailSender {
    void send(String to, String body);
}

```

**python**

```python
from abc import ABC, abstractmethod
from datetime import date


class Order:
    def __init__(self, id, subtotal, customer_email="customer@example.com"):
        self.id = id
        self.subtotal = subtotal
        self.customer_email = customer_email


class OrderRepository(ABC):
    @abstractmethod
    def find_by_id(self, order_id): ...


class EmailSender(ABC):
    @abstractmethod
    def send(self, to, body): ...


class Clock(ABC):
    @abstractmethod
    def today(self): ...


class SystemClock(Clock):
    def today(self):
        return date.today()


class FixedClock(Clock):
    def __init__(self, fixed_date):
        self.fixed_date = fixed_date

    def today(self):
        return self.fixed_date


class MockOrderRepository(OrderRepository):
    def __init__(self):
        self.stubs = {}

    def stub_find_by_id(self, order_id, order):
        self.stubs[order_id] = order

    def find_by_id(self, order_id):
        if order_id not in self.stubs:
            raise AssertionError(f"unexpected find_by_id({order_id})")
        return self.stubs[order_id]


class MockEmailSender(EmailSender):
    def __init__(self):
        self.calls = []

    def send(self, to, body):
        self.calls.append((to, body))

    def verify_send(self, expected_to, expected_text):
        for to, body in self.calls:
            if to == expected_to and expected_text in body:
                print(f'verified: send to {expected_to} with "{expected_text}" in the body')
                return
        raise AssertionError(f"send({expected_to}, ...{expected_text}...) was never called")


class InvoiceService:

    def __init__(self, order_repository, email_sender, clock):
        self.order_repository = order_repository
        self.email_sender = email_sender
        self.clock = clock

    def generate_invoice(self, order_id):
        order = self.order_repository.find_by_id(order_id)
        total = self.calculate_total(order.subtotal)
        issued_on = self.clock.today()

        self.email_sender.send(
            order.customer_email,
            f"Invoice for {total}, issued {issued_on}",
        )

    def calculate_total(self, subtotal):
        return subtotal * 1.18


def test_invoice_applies_tax_correctly():
    repo = MockOrderRepository()
    repo.stub_find_by_id("o1", Order("o1", 100.0))      # stub: returns canned data

    email_sender = MockEmailSender()

    service = InvoiceService(repo, email_sender, SystemClock())
    service.generate_invoice("o1")

    email_sender.verify_send("customer@example.com", "118.0")  # mock: verifies interaction


def main():
    test_invoice_applies_tax_correctly()
    print("PASS invoice_appliesTaxCorrectly")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <ctime>
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

#define TEST(suite, name) void suite##_##name()

std::string formatDouble(double value) {
    std::ostringstream out;
    out << std::setprecision(15) << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) text += ".0";
    return text;
}

class Order {
    std::string id_;
    double subtotal_;
    std::string customerEmail_;

public:
    Order(std::string id, double subtotal, std::string customerEmail = "customer@example.com")
        : id_(std::move(id)), subtotal_(subtotal), customerEmail_(std::move(customerEmail)) {}

    const std::string& id() const { return id_; }
    double subtotal() const { return subtotal_; }
    const std::string& customerEmail() const { return customerEmail_; }
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual Order findById(const std::string& orderId) = 0;
};

class EmailSender {
public:
    virtual ~EmailSender() = default;
    virtual void send(const std::string& to, const std::string& body) = 0;
};

class Clock {
public:
    virtual ~Clock() = default;
    virtual std::string today() = 0;
};

class SystemClock : public Clock {
public:
    std::string today() override {
        std::time_t raw = std::time(nullptr);
        char buffer[16];
        std::strftime(buffer, sizeof(buffer), "%Y-%m-%d", std::gmtime(&raw));
        return buffer;
    }
};

class FixedClock : public Clock {
    std::string date_;

public:
    explicit FixedClock(std::string date) : date_(std::move(date)) {}
    std::string today() override { return date_; }
};

class MockOrderRepository : public OrderRepository {
    std::map<std::string, Order> stubs_;

public:
    void stubFindById(const std::string& orderId, const Order& order) {
        stubs_.erase(orderId);
        stubs_.emplace(orderId, order);
    }

    Order findById(const std::string& orderId) override {
        auto it = stubs_.find(orderId);
        if (it == stubs_.end()) throw std::runtime_error("unexpected findById(" + orderId + ")");
        return it->second;
    }
};

class MockEmailSender : public EmailSender {
    std::vector<std::pair<std::string, std::string>> calls_;

public:
    void send(const std::string& to, const std::string& body) override {
        calls_.emplace_back(to, body);
    }

    void verifySend(const std::string& expectedTo, const std::string& expectedText) {
        for (const auto& call : calls_) {
            if (call.first == expectedTo && call.second.find(expectedText) != std::string::npos) {
                std::cout << "verified: send to " << expectedTo << " with \"" << expectedText << "\" in the body\n";
                return;
            }
        }
        throw std::runtime_error("send(" + expectedTo + ", ..." + expectedText + "...) was never called");
    }
};

class InvoiceService {
    OrderRepository& orderRepository;
    EmailSender& emailSender;
    Clock& clock;

public:
    InvoiceService(OrderRepository& orderRepository, EmailSender& emailSender, Clock& clock)
        : orderRepository(orderRepository),
          emailSender(emailSender),
          clock(clock) {}

    void generateInvoice(const std::string& orderId) {
        Order order = orderRepository.findById(orderId);
        double total = calculateTotal(order.subtotal());
        std::string issuedOn = clock.today();

        emailSender.send(order.customerEmail(),
            "Invoice for " + formatDouble(total) + ", issued " + issuedOn);
    }

    double calculateTotal(double subtotal) const {
        return subtotal * 1.18;
    }
};

TEST(InvoiceServiceTest, AppliesTaxCorrectly) {
    MockOrderRepository repo;
    repo.stubFindById("o1", Order("o1", 100.0));           // stub: returns canned data

    MockEmailSender emailSender;

    SystemClock systemClock;
    InvoiceService service(repo, emailSender, systemClock);
    service.generateInvoice("o1");

    emailSender.verifySend("customer@example.com", "118.0");  // mock: verifies interaction
}

int main() {
    InvoiceServiceTest_AppliesTaxCorrectly();
    std::cout << "PASS invoice_appliesTaxCorrectly\n";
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
    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E")) text += ".0";
        return text;
    }

    static void Main(string[] args)
    {
        new InvoiceServiceTest().InvoiceAppliesTaxCorrectly();
        Console.WriteLine("PASS invoice_appliesTaxCorrectly");
    }
}

class InvoiceServiceTest
{
    [Test]
    public void InvoiceAppliesTaxCorrectly()
    {
        MockOrderRepository repo = new MockOrderRepository();
        repo.StubFindById("o1", new Order("o1", 100.0)); // stub: returns canned data

        MockEmailSender emailSender = new MockEmailSender();

        InvoiceService service = new InvoiceService(repo, emailSender, new SystemClock());
        service.GenerateInvoice("o1");

        emailSender.VerifySend("customer@example.com", "118.0"); // mock: verifies interaction
    }
}

class SystemClock : Clock
{
    public string Today()
    {
        return DateTime.UtcNow.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
    }
}

class TestAttribute : Attribute
{
}

class Order
{
    public string Id { get; private set; }
    public double Subtotal { get; private set; }
    public string CustomerEmail { get; private set; }

    public Order(string id, double subtotal) : this(id, subtotal, "customer@example.com")
    {
    }

    public Order(string id, double subtotal, string customerEmail)
    {
        Id = id;
        Subtotal = subtotal;
        CustomerEmail = customerEmail;
    }
}

interface OrderRepository
{
    Order FindById(string orderId);
}

interface EmailSender
{
    void Send(string to, string body);
}

interface Clock
{
    string Today();
}

class MockOrderRepository : OrderRepository
{
    private readonly Dictionary<string, Order> stubs = new Dictionary<string, Order>();

    public void StubFindById(string orderId, Order order)
    {
        stubs[orderId] = order;
    }

    public Order FindById(string orderId)
    {
        if (!stubs.ContainsKey(orderId)) throw new Exception("unexpected FindById(" + orderId + ")");
        return stubs[orderId];
    }
}

class MockEmailSender : EmailSender
{
    private readonly List<KeyValuePair<string, string>> calls = new List<KeyValuePair<string, string>>();

    public void Send(string to, string body)
    {
        calls.Add(new KeyValuePair<string, string>(to, body));
    }

    public void VerifySend(string expectedTo, string expectedText)
    {
        foreach (KeyValuePair<string, string> call in calls)
        {
            if (call.Key == expectedTo && call.Value.Contains(expectedText))
            {
                Console.WriteLine("verified: send to " + expectedTo + " with \"" + expectedText + "\" in the body");
                return;
            }
        }
        throw new Exception("send(" + expectedTo + ", ..." + expectedText + "...) was never called");
    }
}

class InvoiceService
{
    private readonly OrderRepository orderRepository;
    private readonly EmailSender emailSender;
    private readonly Clock clock;

    public InvoiceService(OrderRepository orderRepository, EmailSender emailSender, Clock clock)
    {
        this.orderRepository = orderRepository;
        this.emailSender = emailSender;
        this.clock = clock;
    }

    public void GenerateInvoice(string orderId)
    {
        Order order = orderRepository.FindById(orderId);
        double total = CalculateTotal(order.Subtotal);
        string issuedOn = clock.Today();

        emailSender.Send(order.CustomerEmail,
            "Invoice for " + Program.FormatDouble(total) + ", issued " + issuedOn);
    }

    public double CalculateTotal(double subtotal)
    {
        return subtotal * 1.18;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"time"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Order struct {
	id            string
	subtotal      float64
	customerEmail string
}

func (o Order) ID() string            { return o.id }
func (o Order) Subtotal() float64     { return o.subtotal }
func (o Order) CustomerEmail() string { return o.customerEmail }

type OrderRepository interface {
	FindByID(orderID string) Order
}

type EmailSender interface {
	Send(to string, body string)
}

type Clock interface {
	Today() string
}

type MockOrderRepository struct {
	stubs map[string]Order
}

func NewMockOrderRepository() *MockOrderRepository {
	return &MockOrderRepository{stubs: map[string]Order{}}
}

func (r *MockOrderRepository) StubFindByID(orderID string, order Order) {
	r.stubs[orderID] = order
}

func (r *MockOrderRepository) FindByID(orderID string) Order {
	order, ok := r.stubs[orderID]
	if !ok {
		panic("unexpected FindByID(" + orderID + ")")
	}
	return order
}

type sendCall struct {
	to   string
	body string
}

type MockEmailSender struct {
	calls []sendCall
}

func (m *MockEmailSender) Send(to string, body string) {
	m.calls = append(m.calls, sendCall{to: to, body: body})
}

func (m *MockEmailSender) VerifySend(expectedTo string, expectedText string) {
	for _, call := range m.calls {
		if call.to == expectedTo && strings.Contains(call.body, expectedText) {
			fmt.Println("verified: send to " + expectedTo + " with \"" + expectedText + "\" in the body")
			return
		}
	}
	panic("send(" + expectedTo + ", ..." + expectedText + "...) was never called")
}

type InvoiceService struct {
	orderRepository OrderRepository
	emailSender     EmailSender
	clock           Clock
}

func NewInvoiceService(orderRepository OrderRepository, emailSender EmailSender, clock Clock) *InvoiceService {
	return &InvoiceService{orderRepository: orderRepository, emailSender: emailSender, clock: clock}
}

func (s *InvoiceService) GenerateInvoice(orderID string) {
	order := s.orderRepository.FindByID(orderID)
	total := s.CalculateTotal(order.Subtotal())
	issuedOn := s.clock.Today()

	s.emailSender.Send(order.CustomerEmail(),
		"Invoice for "+formatDouble(total)+", issued "+issuedOn)
}

func (s *InvoiceService) CalculateTotal(subtotal float64) float64 {
	return subtotal * 1.18
}

type SystemClock struct{}

func (SystemClock) Today() string { return time.Now().UTC().Format("2006-01-02") }

func NewOrder(id string, subtotal float64) Order {
	return Order{id: id, subtotal: subtotal, customerEmail: "customer@example.com"}
}

func TestInvoiceAppliesTaxCorrectly() {
	repo := NewMockOrderRepository()
	repo.StubFindByID("o1", NewOrder("o1", 100.0)) // stub: returns canned data

	emailSender := &MockEmailSender{}

	service := NewInvoiceService(repo, emailSender, SystemClock{})
	service.GenerateInvoice("o1")

	emailSender.VerifySend("customer@example.com", "118.0") // mock: verifies interaction
}

func main() {
	TestInvoiceAppliesTaxCorrectly()
	fmt.Println("PASS invoice_appliesTaxCorrectly")
}

```

The risk shows up when mocking goes further than the seams that actually need it. A test that mocks a plain value object, or every single collaborator down to the smallest detail, stops verifying real behavior and starts verifying that the mocks return exactly what the test configured them to return.

**java**

```java
public class Main {
    public static void main(String[] args) {
        new MoneyTest().badTest_provesNothingReal();
        System.out.println("PASS badTest_provesNothingReal, yet no real Money code ran");
    }
}

@interface Test {}

class MoneyTest {

    // Over-mocked: this test only checks that mocks return what was configured
    @Test
    void badTest_provesNothingReal() {
        MockMoney money = new MockMoney();         // a plain value object, no reason to mock
        money.stubAmount(100.0);
        money.stubCurrency("USD");

        // The test now verifies the mock's own setup, not the real
        // behavior of Money, which could be replaced with a real object
        // in two lines and test something meaningful instead.
        assertEquals(100.0, money.getAmount());
    }

    private static void assertEquals(double expected, double actual) {
        if (Math.abs(expected - actual) > 1e-9) {
            throw new AssertionError("expected " + expected + " but was " + actual);
        }
    }
}

class Money {
    private final double amount;
    private final String currency;

    Money(double amount, String currency) {
        this.amount = amount;
        this.currency = currency;
    }

    double getAmount() { return amount; }
    String getCurrency() { return currency; }
}

class MockMoney extends Money {
    private double stubbedAmount;
    private String stubbedCurrency;

    MockMoney() { super(0.0, ""); }

    void stubAmount(double amount) { stubbedAmount = amount; }
    void stubCurrency(String currency) { stubbedCurrency = currency; }

    @Override
    double getAmount() { return stubbedAmount; }

    @Override
    String getCurrency() { return stubbedCurrency; }
}

```

**python**

```python
class Money:
    def __init__(self, amount, currency):
        self._amount = amount
        self._currency = currency

    @property
    def amount(self):
        return self._amount

    @property
    def currency(self):
        return self._currency


class MockMoney(Money):
    def __init__(self):
        super().__init__(0.0, "")
        self._stubbed_amount = 0.0
        self._stubbed_currency = None

    def stub_amount(self, amount):
        self._stubbed_amount = amount

    def stub_currency(self, currency):
        self._stubbed_currency = currency

    @property
    def amount(self):
        return self._stubbed_amount

    @property
    def currency(self):
        return self._stubbed_currency


# Over-mocked: this test only checks that mocks return what was configured
def test_bad_test_proves_nothing_real():
    money = MockMoney()                   # a plain value object, no reason to mock
    money.stub_amount(100.0)
    money.stub_currency("USD")

    # The test now verifies the mock's own setup, not the real
    # behavior of Money, which could be replaced with a real object
    # in two lines and test something meaningful instead.
    assert money.amount == 100.0


def main():
    test_bad_test_proves_nothing_real()
    print("PASS badTest_provesNothingReal, yet no real Money code ran")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <cmath>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>

#define TEST(suite, name) void suite##_##name()

void EXPECT_DOUBLE_EQ(double expected, double actual) {
    if (std::fabs(expected - actual) > 1e-9) {
        throw std::runtime_error("expected " + std::to_string(expected) + " but was " + std::to_string(actual));
    }
}

class Money {
    double amount_;
    std::string currency_;

public:
    Money(double amount, std::string currency) : amount_(amount), currency_(std::move(currency)) {}
    virtual ~Money() = default;

    virtual double amount() const { return amount_; }
    virtual std::string currency() const { return currency_; }
};

class MockMoney : public Money {
    double stubbedAmount_ = 0.0;
    std::string stubbedCurrency_;

public:
    MockMoney() : Money(0.0, "") {}

    void stubAmount(double amount) { stubbedAmount_ = amount; }
    void stubCurrency(const std::string& currency) { stubbedCurrency_ = currency; }

    double amount() const override { return stubbedAmount_; }
    std::string currency() const override { return stubbedCurrency_; }
};

// Over-mocked: this test only checks that mocks return what was configured
TEST(MoneyTest, BadTestProvesNothingReal) {
    MockMoney money;                       // a plain value object, no reason to mock
    money.stubAmount(100.0);
    money.stubCurrency("USD");

    // The test now verifies the mock's own setup, not the real
    // behavior of Money, which could be replaced with a real object
    // in two lines and test something meaningful instead.
    EXPECT_DOUBLE_EQ(100.0, money.amount());
}

int main() {
    MoneyTest_BadTestProvesNothingReal();
    std::cout << "PASS badTest_provesNothingReal, yet no real Money code ran\n";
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
        new MoneyTest().BadTestProvesNothingReal();
        Console.WriteLine("PASS badTest_provesNothingReal, yet no real Money code ran");
    }
}

class TestAttribute : Attribute
{
}

class MoneyTest
{
    // Over-mocked: this test only checks that mocks return what was configured
    [Test]
    public void BadTestProvesNothingReal()
    {
        MockMoney money = new MockMoney();         // a plain value object, no reason to mock
        money.StubAmount(100.0);
        money.StubCurrency("USD");

        // The test now verifies the mock's own setup, not the real
        // behavior of Money, which could be replaced with a real object
        // in two lines and test something meaningful instead.
        AssertEquals(100.0, money.GetAmount());
    }

    private static void AssertEquals(double expected, double actual)
    {
        if (Math.Abs(expected - actual) > 1e-9)
        {
            throw new Exception("expected " + expected + " but was " + actual);
        }
    }
}

class Money
{
    private readonly double amount;
    private readonly string currency;

    public Money(double amount, string currency)
    {
        this.amount = amount;
        this.currency = currency;
    }

    public virtual double GetAmount() { return amount; }
    public virtual string GetCurrency() { return currency; }
}

class MockMoney : Money
{
    private double stubbedAmount;
    private string stubbedCurrency;

    public MockMoney() : base(0.0, "")
    {
    }

    public void StubAmount(double amount) { stubbedAmount = amount; }
    public void StubCurrency(string currency) { stubbedCurrency = currency; }

    public override double GetAmount() { return stubbedAmount; }
    public override string GetCurrency() { return stubbedCurrency; }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type Money struct {
	amount   float64
	currency string
}

func NewMoney(amount float64, currency string) Money {
	return Money{amount: amount, currency: currency}
}

func (m Money) Amount() float64  { return m.amount }
func (m Money) Currency() string { return m.currency }

type MockMoney struct {
	Money
	stubbedAmount   float64
	stubbedCurrency string
}

func (m *MockMoney) StubAmount(amount float64)    { m.stubbedAmount = amount }
func (m *MockMoney) StubCurrency(currency string) { m.stubbedCurrency = currency }

func (m *MockMoney) Amount() float64  { return m.stubbedAmount }
func (m *MockMoney) Currency() string { return m.stubbedCurrency }

func assertEquals(expected float64, actual float64) {
	if math.Abs(expected-actual) > 1e-9 {
		panic(fmt.Sprintf("expected %v but was %v", expected, actual))
	}
}

// Over-mocked: this test only checks that mocks return what was configured
func TestBadTestProvesNothingReal() {
	money := &MockMoney{} // a plain value object, no reason to mock
	money.StubAmount(100.0)
	money.StubCurrency("USD")

	// The test now verifies the mock's own setup, not the real
	// behavior of Money, which could be replaced with a real object
	// in two lines and test something meaningful instead.
	assertEquals(100.0, money.Amount())
}

func main() {
	TestBadTestProvesNothingReal()
	fmt.Println("PASS badTest_provesNothingReal, yet no real Money code ran")
}

```

A test like that can stay green through a genuine regression, and can break on a harmless refactor that changed nothing a user would notice. Mock at real integration boundaries, not at every object a method happens to touch.

---

## 6. Test-Driven Development as One Way to Force Testable Design

**Test-driven development** reverses the usual order: write a failing test first, write just enough code to make it pass, then refactor with the test as a safety net. The cycle is often shortened to red, green, refactor.

**java**

```java
public class Main {
    public static void main(String[] args) {
        new PricingEngineTest().applyDiscount_tenPercentOffOneHundred_returnsNinety();
        System.out.println("PASS applyDiscount_tenPercentOffOneHundred_returnsNinety");
    }
}

@interface Test {}

class PricingEngineTest {

    // Step 1: write the test first, it fails, there is no implementation yet
    @Test
    void applyDiscount_tenPercentOffOneHundred_returnsNinety() {
        PricingEngine engine = new PricingEngine();
        assertEquals(90.0, engine.applyDiscount(100.0, 0.10));
    }

    private static void assertEquals(double expected, double actual) {
        if (Math.abs(expected - actual) > 1e-9) {
            throw new AssertionError("expected " + expected + " but was " + actual);
        }
    }
}

// Step 2: write just enough code to make it pass
class PricingEngine {
    double applyDiscount(double amount, double rate) {
        return amount - (amount * rate);
    }
}

// Step 3: refactor with the test as a safety net, behavior unchanged

```

**python**

```python
# Step 1: write the test first, it fails, there is no implementation yet
def test_apply_discount_ten_percent_off_one_hundred_returns_ninety():
    engine = PricingEngine()
    assert engine.apply_discount(100.0, 0.10) == 90.0


# Step 2: write just enough code to make it pass
class PricingEngine:
    def apply_discount(self, amount, rate):
        return amount - (amount * rate)


# Step 3: refactor with the test as a safety net, behavior unchanged


def main():
    test_apply_discount_ten_percent_off_one_hundred_returns_ninety()
    print("PASS applyDiscount_tenPercentOffOneHundred_returnsNinety")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <cmath>
#include <iostream>
#include <stdexcept>
#include <string>

#define TEST(suite, name) void suite##_##name()

void EXPECT_DOUBLE_EQ(double expected, double actual) {
    if (std::fabs(expected - actual) > 1e-9) {
        throw std::runtime_error("expected " + std::to_string(expected) + " but was " + std::to_string(actual));
    }
}

// Step 2: write just enough code to make it pass
class PricingEngine {
public:
    double applyDiscount(double amount, double rate) const {
        return amount - (amount * rate);
    }
};

// Step 1: write the test first, it fails, there is no implementation yet
TEST(PricingEngineTest, ApplyDiscountTenPercentOffOneHundredReturnsNinety) {
    PricingEngine engine;
    EXPECT_DOUBLE_EQ(90.0, engine.applyDiscount(100.0, 0.10));
}

// Step 3: refactor with the test as a safety net, behavior unchanged

int main() {
    PricingEngineTest_ApplyDiscountTenPercentOffOneHundredReturnsNinety();
    std::cout << "PASS applyDiscount_tenPercentOffOneHundred_returnsNinety\n";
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
        new PricingEngineTest().ApplyDiscountTenPercentOffOneHundredReturnsNinety();
        Console.WriteLine("PASS applyDiscount_tenPercentOffOneHundred_returnsNinety");
    }
}

class TestAttribute : Attribute
{
}

class PricingEngineTest
{
    // Step 1: write the test first, it fails, there is no implementation yet
    [Test]
    public void ApplyDiscountTenPercentOffOneHundredReturnsNinety()
    {
        PricingEngine engine = new PricingEngine();
        AssertEquals(90.0, engine.ApplyDiscount(100.0, 0.10));
    }

    private static void AssertEquals(double expected, double actual)
    {
        if (Math.Abs(expected - actual) > 1e-9)
        {
            throw new Exception("expected " + expected + " but was " + actual);
        }
    }
}

// Step 2: write just enough code to make it pass
class PricingEngine
{
    public double ApplyDiscount(double amount, double rate)
    {
        return amount - (amount * rate);
    }
}

// Step 3: refactor with the test as a safety net, behavior unchanged

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func assertEquals(expected float64, actual float64) {
	if math.Abs(expected-actual) > 1e-9 {
		panic(fmt.Sprintf("expected %v but was %v", expected, actual))
	}
}

// Step 1: write the test first, it fails, there is no implementation yet
func TestApplyDiscountTenPercentOffOneHundredReturnsNinety() {
	engine := &PricingEngine{}
	assertEquals(90.0, engine.ApplyDiscount(100.0, 0.10))
}

// Step 2: write just enough code to make it pass
type PricingEngine struct{}

func (p *PricingEngine) ApplyDiscount(amount float64, rate float64) float64 {
	return amount - (amount * rate)
}

// Step 3: refactor with the test as a safety net, behavior unchanged

func main() {
	TestApplyDiscountTenPercentOffOneHundredReturnsNinety()
	fmt.Println("PASS applyDiscount_tenPercentOffOneHundred_returnsNinety")
}

```

**The TDD cycle**

![Write a failing test, make it pass, refactor, repeat](../images/unit-testing-and-testability/1784621793455-778627536.png)

Writing the test first forces a decision about dependencies and seams before the implementation exists, which tends to produce injectable, decoupled code as a side effect. It is not the only route to testable design, though, disciplined refactoring toward the same principles after the fact gets you there just as well.

---

## 7. Refactor: From Hard to Test to Easily Testable

Back to `InvoiceService` from section one. Every hidden dependency becomes an injected one, and the calculation is pulled out as its own pure method.

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        InMemoryOrderRepository repo = new InMemoryOrderRepository();
        repo.save(new Order("o1", 100.0, "a@b.com"));
        EmailSender emailSender = new ConsoleEmailSender();
        Clock fixedClock = Clock.fixed(Instant.parse("2026-01-01T00:00:00Z"), ZoneOffset.UTC);

        InvoiceService service = new InvoiceService(repo, emailSender, fixedClock);
        System.out.println("calculateTotal(100.0) = " + service.calculateTotal(100.0));
        service.generateInvoice("o1");
    }
}

class InvoiceService {

    private final OrderRepository orderRepository;
    private final EmailSender emailSender;
    private final Clock clock;

    InvoiceService(OrderRepository orderRepository, EmailSender emailSender, Clock clock) {
        this.orderRepository = orderRepository;
        this.emailSender = emailSender;
        this.clock = clock; // injected, not called statically
    }

    void generateInvoice(String orderId) {
        Order order = orderRepository.findById(orderId);
        double total = calculateTotal(order.getSubtotal());
        LocalDate issuedOn = LocalDate.now(clock); // deterministic in tests

        emailSender.send(order.getCustomerEmail(),
            "Invoice for " + total + ", issued " + issuedOn);
    }

    double calculateTotal(double subtotal) {
        return subtotal * 1.18; // pure, tested on its own
    }
}

class Order {
    private final String id;
    private final double subtotal;
    private final String customerEmail;

    Order(String id, double subtotal, String customerEmail) {
        this.id = id;
        this.subtotal = subtotal;
        this.customerEmail = customerEmail;
    }

    String getId() { return id; }
    double getSubtotal() { return subtotal; }
    String getCustomerEmail() { return customerEmail; }
}

interface OrderRepository {
    Order findById(String orderId);
}

interface EmailSender {
    void send(String to, String body);
}

class InMemoryOrderRepository implements OrderRepository {
    private final Map<String, Order> orders = new HashMap<>();

    void save(Order order) { orders.put(order.getId(), order); }

    public Order findById(String orderId) { return orders.get(orderId); }
}

class ConsoleEmailSender implements EmailSender {
    public void send(String to, String body) {
        System.out.println("Email to " + to + ": " + body);
    }
}

```

**python**

```python
from abc import ABC, abstractmethod
from datetime import date


class Order:
    def __init__(self, id, subtotal, customer_email):
        self.id = id
        self.subtotal = subtotal
        self.customer_email = customer_email


class OrderRepository(ABC):
    @abstractmethod
    def find_by_id(self, order_id): ...


class EmailSender(ABC):
    @abstractmethod
    def send(self, to, body): ...


class Clock(ABC):
    @abstractmethod
    def today(self): ...


class FixedClock(Clock):
    def __init__(self, fixed_date):
        self.fixed_date = fixed_date

    def today(self):
        return self.fixed_date


class InMemoryOrderRepository(OrderRepository):
    def __init__(self):
        self.orders = {}

    def save(self, order):
        self.orders[order.id] = order

    def find_by_id(self, order_id):
        return self.orders.get(order_id)


class ConsoleEmailSender(EmailSender):
    def send(self, to, body):
        print(f"Email to {to}: {body}")


class InvoiceService:

    def __init__(self, order_repository, email_sender, clock):
        self.order_repository = order_repository
        self.email_sender = email_sender
        self.clock = clock              # injected, not called statically

    def generate_invoice(self, order_id):
        order = self.order_repository.find_by_id(order_id)
        total = self.calculate_total(order.subtotal)
        issued_on = self.clock.today()  # deterministic in tests

        self.email_sender.send(
            order.customer_email,
            f"Invoice for {total}, issued {issued_on}",
        )

    def calculate_total(self, subtotal):
        return subtotal * 1.18          # pure, tested on its own


def main():
    repo = InMemoryOrderRepository()
    repo.save(Order("o1", 100.0, "a@b.com"))
    email_sender = ConsoleEmailSender()
    fixed_clock = FixedClock(date(2026, 1, 1))

    service = InvoiceService(repo, email_sender, fixed_clock)
    print(f"calculateTotal(100.0) = {service.calculate_total(100.0)}")
    service.generate_invoice("o1")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <string>
#include <utility>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << std::setprecision(15) << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) text += ".0";
    return text;
}

class Order {
    std::string id_;
    double subtotal_;
    std::string customerEmail_;

public:
    Order(std::string id, double subtotal, std::string customerEmail)
        : id_(std::move(id)), subtotal_(subtotal), customerEmail_(std::move(customerEmail)) {}

    const std::string& id() const { return id_; }
    double subtotal() const { return subtotal_; }
    const std::string& customerEmail() const { return customerEmail_; }
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual Order findById(const std::string& orderId) = 0;
};

class EmailSender {
public:
    virtual ~EmailSender() = default;
    virtual void send(const std::string& to, const std::string& body) = 0;
};

class Clock {
public:
    virtual ~Clock() = default;
    virtual std::string today() = 0;
};

class FixedClock : public Clock {
    std::string date_;

public:
    explicit FixedClock(std::string date) : date_(std::move(date)) {}
    std::string today() override { return date_; }
};

class InMemoryOrderRepository : public OrderRepository {
    std::map<std::string, Order> orders_;

public:
    void save(const Order& order) {
        orders_.erase(order.id());
        orders_.emplace(order.id(), order);
    }

    Order findById(const std::string& orderId) override { return orders_.at(orderId); }
};

class ConsoleEmailSender : public EmailSender {
public:
    void send(const std::string& to, const std::string& body) override {
        std::cout << "Email to " << to << ": " << body << "\n";
    }
};

class InvoiceService {
    OrderRepository& orderRepository;
    EmailSender& emailSender;
    Clock& clock;

public:
    InvoiceService(OrderRepository& orderRepository, EmailSender& emailSender, Clock& clock)
        : orderRepository(orderRepository),
          emailSender(emailSender),
          clock(clock) {}               // injected, not called statically

    void generateInvoice(const std::string& orderId) {
        Order order = orderRepository.findById(orderId);
        double total = calculateTotal(order.subtotal());
        std::string issuedOn = clock.today();   // deterministic in tests

        emailSender.send(order.customerEmail(),
            "Invoice for " + formatDouble(total) + ", issued " + issuedOn);
    }

    double calculateTotal(double subtotal) const {
        return subtotal * 1.18;         // pure, tested on its own
    }
};

int main() {
    InMemoryOrderRepository repo;
    repo.save(Order("o1", 100.0, "a@b.com"));
    ConsoleEmailSender emailSender;
    FixedClock fixedClock("2026-01-01");

    InvoiceService service(repo, emailSender, fixedClock);
    std::cout << "calculateTotal(100.0) = " << formatDouble(service.calculateTotal(100.0)) << "\n";
    service.generateInvoice("o1");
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
    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E")) text += ".0";
        return text;
    }

    static void Main(string[] args)
    {
        InMemoryOrderRepository repo = new InMemoryOrderRepository();
        repo.Save(new Order("o1", 100.0, "a@b.com"));
        EmailSender emailSender = new ConsoleEmailSender();
        Clock fixedClock = new FixedClock(new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc));

        InvoiceService service = new InvoiceService(repo, emailSender, fixedClock);
        Console.WriteLine("calculateTotal(100.0) = " + FormatDouble(service.CalculateTotal(100.0)));
        service.GenerateInvoice("o1");
    }
}

class InvoiceService
{
    private readonly OrderRepository orderRepository;
    private readonly EmailSender emailSender;
    private readonly Clock clock;

    public InvoiceService(OrderRepository orderRepository, EmailSender emailSender, Clock clock)
    {
        this.orderRepository = orderRepository;
        this.emailSender = emailSender;
        this.clock = clock; // injected, not called statically
    }

    public void GenerateInvoice(string orderId)
    {
        Order order = orderRepository.FindById(orderId);
        double total = CalculateTotal(order.Subtotal);
        string issuedOn = clock.Today(); // deterministic in tests

        emailSender.Send(order.CustomerEmail,
            "Invoice for " + Program.FormatDouble(total) + ", issued " + issuedOn);
    }

    public double CalculateTotal(double subtotal)
    {
        return subtotal * 1.18; // pure, tested on its own
    }
}

class Order
{
    public string Id { get; private set; }
    public double Subtotal { get; private set; }
    public string CustomerEmail { get; private set; }

    public Order(string id, double subtotal, string customerEmail)
    {
        Id = id;
        Subtotal = subtotal;
        CustomerEmail = customerEmail;
    }
}

interface OrderRepository
{
    Order FindById(string orderId);
}

interface EmailSender
{
    void Send(string to, string body);
}

interface Clock
{
    string Today();
}

class FixedClock : Clock
{
    private readonly DateTime instant;

    public FixedClock(DateTime instant)
    {
        this.instant = instant;
    }

    public string Today()
    {
        return instant.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
    }
}

class InMemoryOrderRepository : OrderRepository
{
    private readonly Dictionary<string, Order> orders = new Dictionary<string, Order>();

    public void Save(Order order)
    {
        orders[order.Id] = order;
    }

    public Order FindById(string orderId)
    {
        return orders[orderId];
    }
}

class ConsoleEmailSender : EmailSender
{
    public void Send(string to, string body)
    {
        Console.WriteLine("Email to " + to + ": " + body);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"time"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Order struct {
	id            string
	subtotal      float64
	customerEmail string
}

func NewOrder(id string, subtotal float64, customerEmail string) Order {
	return Order{id: id, subtotal: subtotal, customerEmail: customerEmail}
}

func (o Order) ID() string            { return o.id }
func (o Order) Subtotal() float64     { return o.subtotal }
func (o Order) CustomerEmail() string { return o.customerEmail }

type OrderRepository interface {
	FindByID(orderID string) Order
}

type EmailSender interface {
	Send(to string, body string)
}

type Clock interface {
	Today() string
}

type FixedClock struct {
	instant time.Time
}

func (c FixedClock) Today() string { return c.instant.Format("2006-01-02") }

type InMemoryOrderRepository struct {
	orders map[string]Order
}

func NewInMemoryOrderRepository() *InMemoryOrderRepository {
	return &InMemoryOrderRepository{orders: map[string]Order{}}
}

func (r *InMemoryOrderRepository) Save(order Order) { r.orders[order.ID()] = order }

func (r *InMemoryOrderRepository) FindByID(orderID string) Order { return r.orders[orderID] }

type ConsoleEmailSender struct{}

func (ConsoleEmailSender) Send(to string, body string) {
	fmt.Println("Email to " + to + ": " + body)
}

type InvoiceService struct {
	orderRepository OrderRepository
	emailSender     EmailSender
	clock           Clock
}

func NewInvoiceService(orderRepository OrderRepository, emailSender EmailSender, clock Clock) *InvoiceService {
	return &InvoiceService{
		orderRepository: orderRepository,
		emailSender:     emailSender,
		clock:           clock, // injected, not called statically
	}
}

func (s *InvoiceService) GenerateInvoice(orderID string) {
	order := s.orderRepository.FindByID(orderID)
	total := s.CalculateTotal(order.Subtotal())
	issuedOn := s.clock.Today() // deterministic in tests

	s.emailSender.Send(order.CustomerEmail(),
		"Invoice for "+formatDouble(total)+", issued "+issuedOn)
}

func (s *InvoiceService) CalculateTotal(subtotal float64) float64 {
	return subtotal * 1.18 // pure, tested on its own
}

func main() {
	repo := NewInMemoryOrderRepository()
	repo.Save(NewOrder("o1", 100.0, "a@b.com"))
	emailSender := ConsoleEmailSender{}
	fixedClock := FixedClock{instant: time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)}

	service := NewInvoiceService(repo, emailSender, fixedClock)
	fmt.Println("calculateTotal(100.0) = " + formatDouble(service.CalculateTotal(100.0)))
	service.GenerateInvoice("o1")
}

```

Nothing here is created with `new` inside a method, nothing reaches for a static singleton, and the tax calculation can be tested entirely on its own. The full method can now be tested too, with a fixed clock and a fake email sender standing in for their real counterparts:

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        new InvoiceServiceTest().generateInvoice_sendsEmailWithCorrectTotalAndFixedDate();
        System.out.println("PASS generateInvoice_sendsEmailWithCorrectTotalAndFixedDate");
    }
}

@interface Test {}

class InvoiceServiceTest {

    @Test
    void generateInvoice_sendsEmailWithCorrectTotalAndFixedDate() {
        MockOrderRepository repo = new MockOrderRepository();
        repo.stubFindById("o1", new Order("o1", 100.0, "a@b.com"));

        MockEmailSender emailSender = new MockEmailSender();
        Clock fixedClock = Clock.fixed(Instant.parse("2026-01-01T00:00:00Z"), ZoneOffset.UTC);

        InvoiceService service = new InvoiceService(repo, emailSender, fixedClock);
        service.generateInvoice("o1");

        emailSender.verifySend("a@b.com", "2026-01-01");
    }
}

class MockOrderRepository implements OrderRepository {
    private final Map<String, Order> stubs = new HashMap<>();

    void stubFindById(String orderId, Order order) { stubs.put(orderId, order); }

    public Order findById(String orderId) {
        if (!stubs.containsKey(orderId)) throw new AssertionError("unexpected findById(" + orderId + ")");
        return stubs.get(orderId);
    }
}

class MockEmailSender implements EmailSender {
    private final List<String[]> calls = new ArrayList<>();

    public void send(String to, String body) { calls.add(new String[] { to, body }); }

    void verifySend(String expectedTo, String expectedText) {
        for (String[] call : calls) {
            if (call[0].equals(expectedTo) && call[1].contains(expectedText)) {
                System.out.println("verified: send to " + expectedTo + " with \"" + expectedText + "\" in the body");
                return;
            }
        }
        throw new AssertionError("send(" + expectedTo + ", ..." + expectedText + "...) was never called");
    }
}

class InvoiceService {
    private final OrderRepository orderRepository;
    private final EmailSender emailSender;
    private final Clock clock;

    InvoiceService(OrderRepository orderRepository, EmailSender emailSender, Clock clock) {
        this.orderRepository = orderRepository;
        this.emailSender = emailSender;
        this.clock = clock;
    }

    void generateInvoice(String orderId) {
        Order order = orderRepository.findById(orderId);
        double total = calculateTotal(order.getSubtotal());
        LocalDate issuedOn = LocalDate.now(clock);

        emailSender.send(order.getCustomerEmail(),
            "Invoice for " + total + ", issued " + issuedOn);
    }

    double calculateTotal(double subtotal) {
        return subtotal * 1.18;
    }
}

class Order {
    private final String id;
    private final double subtotal;
    private final String customerEmail;

    Order(String id, double subtotal, String customerEmail) {
        this.id = id;
        this.subtotal = subtotal;
        this.customerEmail = customerEmail;
    }

    String getId() { return id; }
    double getSubtotal() { return subtotal; }
    String getCustomerEmail() { return customerEmail; }
}

interface OrderRepository {
    Order findById(String orderId);
}

interface EmailSender {
    void send(String to, String body);
}

```

**python**

```python
from abc import ABC, abstractmethod
from datetime import date


class Order:
    def __init__(self, id, subtotal, customer_email):
        self.id = id
        self.subtotal = subtotal
        self.customer_email = customer_email


class OrderRepository(ABC):
    @abstractmethod
    def find_by_id(self, order_id): ...


class EmailSender(ABC):
    @abstractmethod
    def send(self, to, body): ...


class Clock(ABC):
    @abstractmethod
    def today(self): ...


class FixedClock(Clock):
    def __init__(self, fixed_date):
        self.fixed_date = fixed_date

    def today(self):
        return self.fixed_date


class MockOrderRepository(OrderRepository):
    def __init__(self):
        self.stubs = {}

    def stub_find_by_id(self, order_id, order):
        self.stubs[order_id] = order

    def find_by_id(self, order_id):
        if order_id not in self.stubs:
            raise AssertionError(f"unexpected find_by_id({order_id})")
        return self.stubs[order_id]


class MockEmailSender(EmailSender):
    def __init__(self):
        self.calls = []

    def send(self, to, body):
        self.calls.append((to, body))

    def verify_send(self, expected_to, expected_text):
        for to, body in self.calls:
            if to == expected_to and expected_text in body:
                print(f'verified: send to {expected_to} with "{expected_text}" in the body')
                return
        raise AssertionError(f"send({expected_to}, ...{expected_text}...) was never called")


class InvoiceService:

    def __init__(self, order_repository, email_sender, clock):
        self.order_repository = order_repository
        self.email_sender = email_sender
        self.clock = clock

    def generate_invoice(self, order_id):
        order = self.order_repository.find_by_id(order_id)
        total = self.calculate_total(order.subtotal)
        issued_on = self.clock.today()

        self.email_sender.send(
            order.customer_email,
            f"Invoice for {total}, issued {issued_on}",
        )

    def calculate_total(self, subtotal):
        return subtotal * 1.18


def test_generate_invoice_sends_email_with_correct_total_and_fixed_date():
    repo = MockOrderRepository()
    repo.stub_find_by_id("o1", Order("o1", 100.0, "a@b.com"))

    email_sender = MockEmailSender()
    fixed_clock = FixedClock(date(2026, 1, 1))

    service = InvoiceService(repo, email_sender, fixed_clock)
    service.generate_invoice("o1")

    email_sender.verify_send("a@b.com", "2026-01-01")


def main():
    test_generate_invoice_sends_email_with_correct_total_and_fixed_date()
    print("PASS generateInvoice_sendsEmailWithCorrectTotalAndFixedDate")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

#define TEST(suite, name) void suite##_##name()

std::string formatDouble(double value) {
    std::ostringstream out;
    out << std::setprecision(15) << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) text += ".0";
    return text;
}

class Order {
    std::string id_;
    double subtotal_;
    std::string customerEmail_;

public:
    Order(std::string id, double subtotal, std::string customerEmail)
        : id_(std::move(id)), subtotal_(subtotal), customerEmail_(std::move(customerEmail)) {}

    const std::string& id() const { return id_; }
    double subtotal() const { return subtotal_; }
    const std::string& customerEmail() const { return customerEmail_; }
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual Order findById(const std::string& orderId) = 0;
};

class EmailSender {
public:
    virtual ~EmailSender() = default;
    virtual void send(const std::string& to, const std::string& body) = 0;
};

class Clock {
public:
    virtual ~Clock() = default;
    virtual std::string today() = 0;
};

class FixedClock : public Clock {
    std::string date_;

public:
    explicit FixedClock(std::string date) : date_(std::move(date)) {}
    std::string today() override { return date_; }
};

class MockOrderRepository : public OrderRepository {
    std::map<std::string, Order> stubs_;

public:
    void stubFindById(const std::string& orderId, const Order& order) {
        stubs_.erase(orderId);
        stubs_.emplace(orderId, order);
    }

    Order findById(const std::string& orderId) override {
        auto it = stubs_.find(orderId);
        if (it == stubs_.end()) throw std::runtime_error("unexpected findById(" + orderId + ")");
        return it->second;
    }
};

class MockEmailSender : public EmailSender {
    std::vector<std::pair<std::string, std::string>> calls_;

public:
    void send(const std::string& to, const std::string& body) override {
        calls_.emplace_back(to, body);
    }

    void verifySend(const std::string& expectedTo, const std::string& expectedText) {
        for (const auto& call : calls_) {
            if (call.first == expectedTo && call.second.find(expectedText) != std::string::npos) {
                std::cout << "verified: send to " << expectedTo << " with \"" << expectedText << "\" in the body\n";
                return;
            }
        }
        throw std::runtime_error("send(" + expectedTo + ", ..." + expectedText + "...) was never called");
    }
};

class InvoiceService {
    OrderRepository& orderRepository;
    EmailSender& emailSender;
    Clock& clock;

public:
    InvoiceService(OrderRepository& orderRepository, EmailSender& emailSender, Clock& clock)
        : orderRepository(orderRepository),
          emailSender(emailSender),
          clock(clock) {}

    void generateInvoice(const std::string& orderId) {
        Order order = orderRepository.findById(orderId);
        double total = calculateTotal(order.subtotal());
        std::string issuedOn = clock.today();

        emailSender.send(order.customerEmail(),
            "Invoice for " + formatDouble(total) + ", issued " + issuedOn);
    }

    double calculateTotal(double subtotal) const {
        return subtotal * 1.18;
    }
};

TEST(InvoiceServiceTest, GenerateInvoiceSendsEmailWithCorrectTotalAndFixedDate) {
    MockOrderRepository repo;
    repo.stubFindById("o1", Order("o1", 100.0, "a@b.com"));

    MockEmailSender emailSender;
    FixedClock fixedClock("2026-01-01");

    InvoiceService service(repo, emailSender, fixedClock);
    service.generateInvoice("o1");

    emailSender.verifySend("a@b.com", "2026-01-01");
}

int main() {
    InvoiceServiceTest_GenerateInvoiceSendsEmailWithCorrectTotalAndFixedDate();
    std::cout << "PASS generateInvoice_sendsEmailWithCorrectTotalAndFixedDate\n";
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
    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E")) text += ".0";
        return text;
    }

    static void Main(string[] args)
    {
        new InvoiceServiceTest().GenerateInvoiceSendsEmailWithCorrectTotalAndFixedDate();
        Console.WriteLine("PASS generateInvoice_sendsEmailWithCorrectTotalAndFixedDate");
    }
}

class InvoiceServiceTest
{
    [Test]
    public void GenerateInvoiceSendsEmailWithCorrectTotalAndFixedDate()
    {
        MockOrderRepository repo = new MockOrderRepository();
        repo.StubFindById("o1", new Order("o1", 100.0, "a@b.com"));

        MockEmailSender emailSender = new MockEmailSender();
        Clock fixedClock = new FixedClock(new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc));

        InvoiceService service = new InvoiceService(repo, emailSender, fixedClock);
        service.GenerateInvoice("o1");

        emailSender.VerifySend("a@b.com", "2026-01-01");
    }
}

class FixedClock : Clock
{
    private readonly DateTime instant;

    public FixedClock(DateTime instant)
    {
        this.instant = instant;
    }

    public string Today()
    {
        return instant.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
    }
}

class TestAttribute : Attribute
{
}

class Order
{
    public string Id { get; private set; }
    public double Subtotal { get; private set; }
    public string CustomerEmail { get; private set; }

    public Order(string id, double subtotal, string customerEmail)
    {
        Id = id;
        Subtotal = subtotal;
        CustomerEmail = customerEmail;
    }
}

interface OrderRepository
{
    Order FindById(string orderId);
}

interface EmailSender
{
    void Send(string to, string body);
}

interface Clock
{
    string Today();
}

class MockOrderRepository : OrderRepository
{
    private readonly Dictionary<string, Order> stubs = new Dictionary<string, Order>();

    public void StubFindById(string orderId, Order order)
    {
        stubs[orderId] = order;
    }

    public Order FindById(string orderId)
    {
        if (!stubs.ContainsKey(orderId)) throw new Exception("unexpected FindById(" + orderId + ")");
        return stubs[orderId];
    }
}

class MockEmailSender : EmailSender
{
    private readonly List<KeyValuePair<string, string>> calls = new List<KeyValuePair<string, string>>();

    public void Send(string to, string body)
    {
        calls.Add(new KeyValuePair<string, string>(to, body));
    }

    public void VerifySend(string expectedTo, string expectedText)
    {
        foreach (KeyValuePair<string, string> call in calls)
        {
            if (call.Key == expectedTo && call.Value.Contains(expectedText))
            {
                Console.WriteLine("verified: send to " + expectedTo + " with \"" + expectedText + "\" in the body");
                return;
            }
        }
        throw new Exception("send(" + expectedTo + ", ..." + expectedText + "...) was never called");
    }
}

class InvoiceService
{
    private readonly OrderRepository orderRepository;
    private readonly EmailSender emailSender;
    private readonly Clock clock;

    public InvoiceService(OrderRepository orderRepository, EmailSender emailSender, Clock clock)
    {
        this.orderRepository = orderRepository;
        this.emailSender = emailSender;
        this.clock = clock;
    }

    public void GenerateInvoice(string orderId)
    {
        Order order = orderRepository.FindById(orderId);
        double total = CalculateTotal(order.Subtotal);
        string issuedOn = clock.Today();

        emailSender.Send(order.CustomerEmail,
            "Invoice for " + Program.FormatDouble(total) + ", issued " + issuedOn);
    }

    public double CalculateTotal(double subtotal)
    {
        return subtotal * 1.18;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"time"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Order struct {
	id            string
	subtotal      float64
	customerEmail string
}

func (o Order) ID() string            { return o.id }
func (o Order) Subtotal() float64     { return o.subtotal }
func (o Order) CustomerEmail() string { return o.customerEmail }

type OrderRepository interface {
	FindByID(orderID string) Order
}

type EmailSender interface {
	Send(to string, body string)
}

type Clock interface {
	Today() string
}

type MockOrderRepository struct {
	stubs map[string]Order
}

func NewMockOrderRepository() *MockOrderRepository {
	return &MockOrderRepository{stubs: map[string]Order{}}
}

func (r *MockOrderRepository) StubFindByID(orderID string, order Order) {
	r.stubs[orderID] = order
}

func (r *MockOrderRepository) FindByID(orderID string) Order {
	order, ok := r.stubs[orderID]
	if !ok {
		panic("unexpected FindByID(" + orderID + ")")
	}
	return order
}

type sendCall struct {
	to   string
	body string
}

type MockEmailSender struct {
	calls []sendCall
}

func (m *MockEmailSender) Send(to string, body string) {
	m.calls = append(m.calls, sendCall{to: to, body: body})
}

func (m *MockEmailSender) VerifySend(expectedTo string, expectedText string) {
	for _, call := range m.calls {
		if call.to == expectedTo && strings.Contains(call.body, expectedText) {
			fmt.Println("verified: send to " + expectedTo + " with \"" + expectedText + "\" in the body")
			return
		}
	}
	panic("send(" + expectedTo + ", ..." + expectedText + "...) was never called")
}

type InvoiceService struct {
	orderRepository OrderRepository
	emailSender     EmailSender
	clock           Clock
}

func NewInvoiceService(orderRepository OrderRepository, emailSender EmailSender, clock Clock) *InvoiceService {
	return &InvoiceService{orderRepository: orderRepository, emailSender: emailSender, clock: clock}
}

func (s *InvoiceService) GenerateInvoice(orderID string) {
	order := s.orderRepository.FindByID(orderID)
	total := s.CalculateTotal(order.Subtotal())
	issuedOn := s.clock.Today()

	s.emailSender.Send(order.CustomerEmail(),
		"Invoice for "+formatDouble(total)+", issued "+issuedOn)
}

func (s *InvoiceService) CalculateTotal(subtotal float64) float64 {
	return subtotal * 1.18
}

type FixedClock struct {
	instant time.Time
}

func (c FixedClock) Today() string { return c.instant.Format("2006-01-02") }

func NewOrder(id string, subtotal float64, customerEmail string) Order {
	return Order{id: id, subtotal: subtotal, customerEmail: customerEmail}
}

func TestGenerateInvoiceSendsEmailWithCorrectTotalAndFixedDate() {
	repo := NewMockOrderRepository()
	repo.StubFindByID("o1", NewOrder("o1", 100.0, "a@b.com"))

	emailSender := &MockEmailSender{}
	fixedClock := FixedClock{instant: time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)}

	service := NewInvoiceService(repo, emailSender, fixedClock)
	service.GenerateInvoice("o1")

	emailSender.VerifySend("a@b.com", "2026-01-01")
}

func main() {
	TestGenerateInvoiceSendsEmailWithCorrectTotalAndFixedDate()
	fmt.Println("PASS generateInvoice_sendsEmailWithCorrectTotalAndFixedDate")
}

```

Same behavior as the original method, now verifiable in milliseconds, with no real clock, no real network call, and no file ever touching disk.

---

## 8. Common Questions About Testability

##### "Doesn't dependency injection just move the complexity into constructors?"

It moves the complexity somewhere visible and explicit, which is the point. A long constructor is easy to spot and easy to reason about. A hidden dependency buried three lines into a method body is neither.

##### "Is mocking every dependency of a service always the right approach?"

No. Mock at genuine integration boundaries, a network call, a database, a third-party API. Real, cheap, side-effect-free objects like value objects or simple data classes are usually better left real in a test, not mocked.

##### "Do I need a DI framework like Spring to get these benefits?"

No. Dependency injection is a design principle, pass dependencies in rather than create them internally, not a specific framework feature. Plain constructor parameters, wired up by hand or by a framework, both satisfy it equally.

##### "How do I know if I am over-mocking?"

A good signal: if a test would still pass after the real implementation was rewritten to do something completely different but behaviorally equivalent, the test was checking implementation details through its mocks, not real behavior.
