# Class Size and Responsibilities

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/class-size-responsibilities

Most developers learn that a class should be small, but "**small**" is a surprisingly vague rule.

- Is a 50-line class small?
- What about 500 lines?

In practice, class size alone tells us very little about whether a design is good or bad. Some tiny classes are responsible for several unrelated concerns, while some larger classes remain focused on a single well-defined job.

The real measure of a healthy class is not the number of methods or lines of code it contains**. The real measure is responsibility. A well-designed class has a clear purpose, a clear reason to exist, and a clear reason to change. When that focus is lost, complexity starts to grow. The class becomes harder to understand, harder to test, and harder to modify without accidentally breaking something else.

---

### 1. Why Class Size Matters

Every class is a container, and like any container, it can hold the right amount, too little, or too much. The goal is not to make classes as small as possible, but to ensure they contain a single, well-defined responsibility.

The challenge is that classes rarely become large because someone planned them that way. Instead, they grow gradually. A new feature is added, then another, then a small utility method, and eventually the class starts doing several unrelated jobs. This process is so gradual that the problem often goes unnoticed.

A developer who understands class design should be able to look at any class and quickly determine whether it has a healthy scope or whether it has started accumulating responsibilities that belong elsewhere.

### 

## 2. What "Responsibility" Actually Means

Before discussing class size, we need to understand what a responsibility is. A responsibility is simply a reason for a class to change.

**Good Example: One Responsibility**

For example, a PricingEngine class is responsible for pricing logic. If the business changes how prices are calculated, this class must change. That is one responsibility and one reason to modify the class.

**Bad Example: Multiple Responsibilities**

****

**Problems begin when a class has multiple unrelated reasons to change. Imagine a class that calculates prices, sends emails, and stores data in a database. Now a change in pricing rules, a change in the email provider, or a change in the database schema could all require modifications to the same class.  
**

Those are unrelated concerns, which means the class has multiple responsibilities.

### 

## 3. The Stakeholder Test

A practical way to identify responsibilities is to think about stakeholders.

Every responsibility usually belongs to a different person, team, or business area. Pricing rules might belong to the finance team. Email templates might belong to marketing. Database structure might belong to the infrastructure team.

> **Now look at a class and ask:** How many different stakeholders would have a valid reason to request changes to this class?

1. If only one stakeholder would request changes, the class likely has a single responsibility.
2. If multiple unrelated stakeholders could request changes, the class is probably doing too much.

This test works even when the class is small. A class can be only a few dozen lines long and still violate the Single Responsibility Principle if it serves multiple unrelated concerns.

---

## 4. How Classes Become God Objects

A God Object rarely appears overnight. Almost no developer intentionally creates a class that handles everything. Instead, it usually begins as a small, focused class with a clear responsibility.

Consider an `OrderService` that initially contains only order-processing logic. A new requirement arrives, and adding the code to the existing class seems convenient because all the necessary data is already available. Later, another related feature is added for the same reason. Then another. And another.

Each individual change appears reasonable when viewed in isolation. The problem is that these small additions accumulate over time. What started as a focused class gradually becomes responsible for pricing, discounts, database operations, email notifications, invoice generation, auditing, and more.

The result is a class that knows too much and does too much. Such classes are commonly called **God Objects** because they end up controlling many unrelated parts of the system.

The dangerous part is that there is rarely a single moment when the design suddenly becomes bad. The class grows through dozens of small decisions, each of which seems harmless at the time. By the time the problem becomes obvious, the class has already become difficult to understand, difficult to test, and difficult to modify safely.

A useful warning sign is when a class starts attracting methods that belong to different domains. If a single class is responsible for business rules, persistence, notifications, reporting, and auditing, it is no longer serving one responsibility. It has become a collection of many responsibilities that happened to accumulate in the same place.

---

## 5. Size Is a Symptom

A class should be judged by the number of responsibilities it has, not by the number of lines it contains. Line count can be a useful warning sign, but it does not determine whether a class is well designed.

- Count responsibilities, not lines: **A 400-line class with one responsibility can be healthy, while a 60-line class with multiple responsibilities can be poorly designed.
- Count reasons to change: **The real measure of class size is how many independent reasons the class might need to change.
- Count stakeholders: **Ask who would request changes to the class. If finance, compliance, and infrastructure teams can all independently request changes, the class likely has multiple responsibilities.
- Watch the dependency list: **A class importing database, email, PDF, and HTTP libraries is often handling several unrelated concerns.
- Look for unrelated methods: **Methods dealing with persistence, notifications, reporting, and business rules in the same class are a strong sign of responsibility creep.
- Use line count as a warning signal: **Large classes deserve inspection, but size alone does not prove a design problem.
- Small classes can still be bad: **A class can be short and still violate the Single Responsibility Principle if it mixes unrelated concerns.
- Large classes can still be good: **A class may contain hundreds of lines yet remain healthy if everything serves the same responsibility.

---

## 6. Recognizing an Overgrown Class

A class rarely announces that it has become too large or taken on too many responsibilities. Instead, it leaves behind warning signs. Learning to recognize these signals helps catch design problems before they become difficult to fix.

#### 1. The Constructor Needs Too Many Dependencies

When a class requires a database connection, an email service, a PDF generator, a cache, and a logger just to be created, it is often a sign that the class is handling multiple jobs.

Each dependency usually represents a separate concern. The more unrelated dependencies a class needs, the more likely it is accumulating responsibilities that belong elsewhere.

---

#### 2. Method Names Stop Sharing a Common Vocabulary

In a healthy class, method names usually revolve around the same concept.

An `Order` class might contain methods such as `addItem`, `removeItem`, `calculateTotal`, and `applyDiscount`. All of these methods belong to the same domain and speak the same language.

Problems appear when method names start belonging to completely different domains. A class containing `calculateTotal`, `sendEmail`, `generatePdf`, and `writeAuditLog` is serving multiple responsibilities. The mixed vocabulary is often a clear signal that the class has outgrown its original purpose.

---

#### 3. Only Part of the Class Changes for a Feature

When a new feature request arrives, notice how much of the class is actually involved.

If adding a new payment provider consistently affects only three methods while the remaining nine methods are untouched, those methods may not belong in the same class. The class is behaving like several smaller classes that happen to share a file.

A well-focused class tends to change as a whole because its methods support the same responsibility.

#### 

#### 4. Tests Require Excessive Setup

Test complexity is often a reflection of design complexity.

If testing a simple calculation requires mocking a database, an email service, a PDF generator, and several other dependencies, the calculation logic is trapped inside a class carrying many unrelated responsibilities.

Well-designed classes are easier to test because they contain fewer concerns and require fewer collaborators.

---

## 7. Measuring Responsibility More Formally

The ideas in this lesson are not just opinions. Software engineering has formal metrics that measure the same thing.

**Most of these metrics focus on cohesion and try to answer a simple question:** Does this class have one responsibility, or several unrelated ones?

When a tool reports low cohesion, it is often a sign that the class has accumulated too many responsibilities.

![image.png](../images/class-size-responsibilities/1782030222012-142963490.png)

These tools exist because "does this feel like too much**" is a judgment call that benefits from a second, numeric opinion but the underlying question they're all measuring is the same one this lesson opened with: how many genuinely separate reasons does this class have to change?

---

## 8. Walking Through an Extraction

Finding an oversized class is only half the job. The real challenge is breaking it apart without changing its behavior. Fortunately, this is usually a mechanical process rather than a creative one.

Consider the following `OrderService`. Over time, it has accumulated multiple responsibilities including pricing, persistence, notifications, invoice generation, and auditing.

**javascript**

```javascript
class OrderService {

    private Connection db;
    private SmtpClient smtp;
    private PdfGenerator pdfGen;
    private AuditLogger auditLogger;   // four unrelated collaborators — a red flag on its own

    double calculateTotal(Order order) { /* pricing math */ }
    double applyDiscount(double total, int qty) { /* pricing math */ }
    void saveToDatabase(Order order) { db.execute("INSERT..."); }
    void sendConfirmation(String email) { smtp.send(email, "..."); }
    byte[] generateInvoicePdf(Order order) { return pdfGen.render(order); }
    void logAuditTrail(Order order) { auditLogger.record(order); }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, email, amount, quantity):
        self.order_id = order_id
        self.email = email
        self.amount = amount
        self.quantity = quantity


class Connection:
    def execute(self, sql):
        print(f"DB: {sql}")


class SmtpClient:
    def send(self, email, message):
        print(f"EMAIL to {email}: {message}")


class PdfGenerator:
    def render(self, order):
        print(f"PDF: generated invoice for order {order.order_id}")
        return b""


class AuditLogger:
    def record(self, order):
        print(f"AUDIT: order {order.order_id} recorded")


class OrderService:
    def __init__(self):
        self.db = Connection()
        self.smtp = SmtpClient()
        self.pdf_gen = PdfGenerator()
        self.audit_logger = AuditLogger()  # four unrelated collaborators - a red flag on its own

    def calculate_total(self, order):
        return order.amount * order.quantity

    def apply_discount(self, total, qty):
        return total * 0.9 if qty >= 10 else total

    def save_to_database(self, order):
        self.db.execute(f"INSERT order {order.order_id}")

    def send_confirmation(self, email):
        self.smtp.send(email, "Your order is confirmed")

    def generate_invoice_pdf(self, order):
        return self.pdf_gen.render(order)

    def log_audit_trail(self, order):
        self.audit_logger.record(order)


if __name__ == "__main__":
    order = Order("ORD-1", "ana@example.com", 50.0, 12)
    service = OrderService()

    total = service.calculate_total(order)
    total = service.apply_discount(total, order.quantity)
    service.save_to_database(order)
    service.send_confirmation(order.email)
    service.generate_invoice_pdf(order)
    service.log_audit_trail(order)

    print(f"Total after discount: {total}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-1", "ana@example.com", 50.0, 12);
        OrderService service = new OrderService();

        double total = service.calculateTotal(order);
        total = service.applyDiscount(total, order.quantity());
        service.saveToDatabase(order);
        service.sendConfirmation(order.email());
        service.generateInvoicePdf(order);
        service.logAuditTrail(order);

        System.out.println("Total after discount: " + total);
    }
}

class Order {
    private final String id;
    private final String email;
    private final double amount;
    private final int quantity;

    Order(String id, String email, double amount, int quantity) {
        this.id = id;
        this.email = email;
        this.amount = amount;
        this.quantity = quantity;
    }

    String id() { return id; }
    String email() { return email; }
    double amount() { return amount; }
    int quantity() { return quantity; }
}

class Connection {
    void execute(String sql) { System.out.println("DB: " + sql); }
}

class SmtpClient {
    void send(String email, String message) { System.out.println("EMAIL to " + email + ": " + message); }
}

class PdfGenerator {
    byte[] render(Order order) {
        System.out.println("PDF: generated invoice for order " + order.id());
        return new byte[0];
    }
}

class AuditLogger {
    void record(Order order) { System.out.println("AUDIT: order " + order.id() + " recorded"); }
}

class OrderService {

    private Connection db = new Connection();
    private SmtpClient smtp = new SmtpClient();
    private PdfGenerator pdfGen = new PdfGenerator();
    private AuditLogger auditLogger = new AuditLogger();   // four unrelated collaborators - a red flag on its own

    double calculateTotal(Order order) { return order.amount() * order.quantity(); }
    double applyDiscount(double total, int qty) { return qty >= 10 ? total * 0.9 : total; }
    void saveToDatabase(Order order) { db.execute("INSERT order " + order.id()); }
    void sendConfirmation(String email) { smtp.send(email, "Your order is confirmed"); }
    byte[] generateInvoicePdf(Order order) { return pdfGen.render(order); }
    void logAuditTrail(Order order) { auditLogger.record(order); }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

class Order {
public:
    Order(std::string id, std::string email, double amount, int quantity)
        : id(std::move(id)), email(std::move(email)), amount(amount), quantity(quantity) {}

    std::string getId() const { return id; }
    std::string getEmail() const { return email; }
    double getAmount() const { return amount; }
    int getQuantity() const { return quantity; }

private:
    std::string id;
    std::string email;
    double amount;
    int quantity;
};

class Connection {
public:
    void execute(const std::string& sql) { std::cout << "DB: " << sql << std::endl; }
};

class SmtpClient {
public:
    void send(const std::string& email, const std::string& message) {
        std::cout << "EMAIL to " << email << ": " << message << std::endl;
    }
};

class PdfGenerator {
public:
    std::vector<char> render(const Order& order) {
        std::cout << "PDF: generated invoice for order " << order.getId() << std::endl;
        return {};
    }
};

class AuditLogger {
public:
    void record(const Order& order) {
        std::cout << "AUDIT: order " << order.getId() << " recorded" << std::endl;
    }
};

class OrderService {
public:
    double calculateTotal(const Order& order) { return order.getAmount() * order.getQuantity(); }
    double applyDiscount(double total, int qty) { return qty >= 10 ? total * 0.9 : total; }
    void saveToDatabase(const Order& order) { db.execute("INSERT order " + order.getId()); }
    void sendConfirmation(const std::string& email) { smtp.send(email, "Your order is confirmed"); }
    std::vector<char> generateInvoicePdf(const Order& order) { return pdfGen.render(order); }
    void logAuditTrail(const Order& order) { auditLogger.record(order); }

private:
    Connection db;
    SmtpClient smtp;
    PdfGenerator pdfGen;
    AuditLogger auditLogger;   // four unrelated collaborators - a red flag on its own
};

int main() {
    Order order("ORD-1", "ana@example.com", 50.0, 12);
    OrderService service;

    double total = service.calculateTotal(order);
    total = service.applyDiscount(total, order.getQuantity());
    service.saveToDatabase(order);
    service.sendConfirmation(order.getEmail());
    service.generateInvoicePdf(order);
    service.logAuditTrail(order);

    std::cout << "Total after discount: " << std::fixed << std::setprecision(1) << total << std::endl;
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
        Order order = new Order("ORD-1", "ana@example.com", 50.0, 12);
        OrderService service = new OrderService();

        double total = service.CalculateTotal(order);
        total = service.ApplyDiscount(total, order.Quantity());
        service.SaveToDatabase(order);
        service.SendConfirmation(order.Email());
        service.GenerateInvoicePdf(order);
        service.LogAuditTrail(order);

        Console.WriteLine("Total after discount: " + total.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Order
{
    private readonly string id;
    private readonly string email;
    private readonly double amount;
    private readonly int quantity;

    public Order(string id, string email, double amount, int quantity)
    {
        this.id = id;
        this.email = email;
        this.amount = amount;
        this.quantity = quantity;
    }

    public string Id() { return id; }
    public string Email() { return email; }
    public double Amount() { return amount; }
    public int Quantity() { return quantity; }
}

class Connection
{
    public void Execute(string sql) { Console.WriteLine("DB: " + sql); }
}

class SmtpClient
{
    public void Send(string email, string message) { Console.WriteLine("EMAIL to " + email + ": " + message); }
}

class PdfGenerator
{
    public byte[] Render(Order order)
    {
        Console.WriteLine("PDF: generated invoice for order " + order.Id());
        return new byte[0];
    }
}

class AuditLogger
{
    public void Record(Order order) { Console.WriteLine("AUDIT: order " + order.Id() + " recorded"); }
}

class OrderService
{
    private Connection db = new Connection();
    private SmtpClient smtp = new SmtpClient();
    private PdfGenerator pdfGen = new PdfGenerator();
    private AuditLogger auditLogger = new AuditLogger();

    public double CalculateTotal(Order order) { return order.Amount() * order.Quantity(); }
    public double ApplyDiscount(double total, int qty) { return qty >= 10 ? total * 0.9 : total; }
    public void SaveToDatabase(Order order) { db.Execute("INSERT order " + order.Id()); }
    public void SendConfirmation(string email) { smtp.Send(email, "Your order is confirmed"); }
    public byte[] GenerateInvoicePdf(Order order) { return pdfGen.Render(order); }
    public void LogAuditTrail(Order order) { auditLogger.Record(order); }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id       string
	email    string
	amount   float64
	quantity int
}

func NewOrder(id, email string, amount float64, quantity int) *Order {
	return &Order{id: id, email: email, amount: amount, quantity: quantity}
}

func (o *Order) ID() string      { return o.id }
func (o *Order) Email() string   { return o.email }
func (o *Order) Amount() float64 { return o.amount }
func (o *Order) Quantity() int   { return o.quantity }

type Connection struct{}

func (c *Connection) Execute(sql string) {
	fmt.Println("DB: " + sql)
}

type SmtpClient struct{}

func (s *SmtpClient) Send(email, message string) {
	fmt.Println("EMAIL to " + email + ": " + message)
}

type PdfGenerator struct{}

func (p *PdfGenerator) Render(order *Order) []byte {
	fmt.Println("PDF: generated invoice for order " + order.ID())
	return []byte{}
}

type AuditLogger struct{}

func (a *AuditLogger) Record(order *Order) {
	fmt.Println("AUDIT: order " + order.ID() + " recorded")
}

type OrderService struct {
	db          *Connection
	smtp        *SmtpClient
	pdfGen      *PdfGenerator
	auditLogger *AuditLogger
}

func NewOrderService() *OrderService {
	return &OrderService{
		db:          &Connection{},
		smtp:        &SmtpClient{},
		pdfGen:      &PdfGenerator{},
		auditLogger: &AuditLogger{},
	}
}

func (s *OrderService) CalculateTotal(order *Order) float64 {
	return order.Amount() * float64(order.Quantity())
}

func (s *OrderService) ApplyDiscount(total float64, qty int) float64 {
	if qty >= 10 {
		return total * 0.9
	}
	return total
}

func (s *OrderService) SaveToDatabase(order *Order) {
	s.db.Execute("INSERT order " + order.ID())
}

func (s *OrderService) SendConfirmation(email string) {
	s.smtp.Send(email, "Your order is confirmed")
}

func (s *OrderService) GenerateInvoicePdf(order *Order) []byte {
	return s.pdfGen.Render(order)
}

func (s *OrderService) LogAuditTrail(order *Order) {
	s.auditLogger.Record(order)
}

func main() {
	order := NewOrder("ORD-1", "ana@example.com", 50.0, 12)
	service := NewOrderService()

	total := service.CalculateTotal(order)
	total = service.ApplyDiscount(total, order.Quantity())
	service.SaveToDatabase(order)
	service.SendConfirmation(order.Email())
	service.GenerateInvoicePdf(order)
	service.LogAuditTrail(order)

	fmt.Printf("Total after discount: %.1f\n", total)
}

```

The first step is to identify methods that naturally belong together.`calculateTotal()`and`applyDiscount()`are both pricing-related methods.

They share the same purpose and change for the same reasons, so they can be extracted into a dedicated`PricingEngine`.

**javascript**

```javascript
class PricingEngine {

    double calculateTotal(Order order) {
        /* pricing math */
    }

    double applyDiscount(double total, int qty) {
        /* pricing math */
    }
}
```

**python**

```python
class Order:
    def __init__(self, amount, quantity):
        self.amount = amount
        self.quantity = quantity


class PricingEngine:
    def calculate_total(self, order):
        return order.amount * order.quantity

    def apply_discount(self, total, qty):
        return total * 0.9 if qty >= 10 else total


if __name__ == "__main__":
    order = Order(50.0, 12)
    pricing = PricingEngine()

    total = pricing.calculate_total(order)
    total = pricing.apply_discount(total, order.quantity)

    print(f"Total after discount: {total}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order(50.0, 12);
        PricingEngine pricing = new PricingEngine();

        double total = pricing.calculateTotal(order);
        total = pricing.applyDiscount(total, order.quantity());

        System.out.println("Total after discount: " + total);
    }
}

class Order {
    private final double amount;
    private final int quantity;

    Order(double amount, int quantity) {
        this.amount = amount;
        this.quantity = quantity;
    }

    double amount() { return amount; }
    int quantity() { return quantity; }
}

class PricingEngine {

    double calculateTotal(Order order) {
        return order.amount() * order.quantity();
    }

    double applyDiscount(double total, int qty) {
        return qty >= 10 ? total * 0.9 : total;
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>

class Order {
public:
    Order(double amount, int quantity) : amount(amount), quantity(quantity) {}

    double getAmount() const { return amount; }
    int getQuantity() const { return quantity; }

private:
    double amount;
    int quantity;
};

class PricingEngine {
public:
    double calculateTotal(const Order& order) {
        return order.getAmount() * order.getQuantity();
    }

    double applyDiscount(double total, int qty) {
        return qty >= 10 ? total * 0.9 : total;
    }
};

int main() {
    Order order(50.0, 12);
    PricingEngine pricing;

    double total = pricing.calculateTotal(order);
    total = pricing.applyDiscount(total, order.getQuantity());

    std::cout << "Total after discount: " << std::fixed << std::setprecision(1) << total << std::endl;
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
        Order order = new Order(50.0, 12);
        PricingEngine pricing = new PricingEngine();

        double total = pricing.CalculateTotal(order);
        total = pricing.ApplyDiscount(total, order.Quantity());

        Console.WriteLine("Total after discount: " + total.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Order
{
    private readonly double amount;
    private readonly int quantity;

    public Order(double amount, int quantity)
    {
        this.amount = amount;
        this.quantity = quantity;
    }

    public double Amount() { return amount; }
    public int Quantity() { return quantity; }
}

class PricingEngine
{
    public double CalculateTotal(Order order)
    {
        return order.Amount() * order.Quantity();
    }

    public double ApplyDiscount(double total, int qty)
    {
        return qty >= 10 ? total * 0.9 : total;
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	amount   float64
	quantity int
}

func NewOrder(amount float64, quantity int) *Order {
	return &Order{amount: amount, quantity: quantity}
}

func (o *Order) Amount() float64 { return o.amount }
func (o *Order) Quantity() int   { return o.quantity }

type PricingEngine struct{}

func (p *PricingEngine) CalculateTotal(order *Order) float64 {
	return order.Amount() * float64(order.Quantity())
}

func (p *PricingEngine) ApplyDiscount(total float64, qty int) float64 {
	if qty >= 10 {
		return total * 0.9
	}
	return total
}

func main() {
	order := NewOrder(50.0, 12)
	pricing := &PricingEngine{}

	total := pricing.CalculateTotal(order)
	total = pricing.ApplyDiscount(total, order.Quantity())

	fmt.Printf("Total after discount: %.1f\n", total)
}

```

The remaining methods each represent a separate responsibility. Saving orders belongs in a repository, sending emails belongs in a notification service, generating invoices belongs in an invoice generator, and audit logging belongs in an audit service.

**javascript**

```javascript
class OrderRepository {
    void save(Order order) { /* db.execute */ }
}

class NotificationService {
    void sendConfirmation(String email) { /* smtp.send */ }
}

class InvoiceGenerator {
    byte[] generate(Order order) { /* pdfGen.render */ }
}

class AuditTrail {
    void record(Order order) { /* auditLogger.record */ }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, email):
        self.order_id = order_id
        self.email = email


class OrderRepository:
    def save(self, order):
        print(f"DB: saved order {order.order_id}")


class NotificationService:
    def send_confirmation(self, email):
        print(f"EMAIL to {email}: order confirmed")


class InvoiceGenerator:
    def generate(self, order):
        print(f"PDF: generated invoice for order {order.order_id}")
        return b""


class AuditTrail:
    def record(self, order):
        print(f"AUDIT: order {order.order_id} recorded")


if __name__ == "__main__":
    order = Order("ORD-1", "ana@example.com")

    OrderRepository().save(order)
    NotificationService().send_confirmation(order.email)
    InvoiceGenerator().generate(order)
    AuditTrail().record(order)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-1", "ana@example.com");

        new OrderRepository().save(order);
        new NotificationService().sendConfirmation(order.email());
        new InvoiceGenerator().generate(order);
        new AuditTrail().record(order);
    }
}

class Order {
    private final String id;
    private final String email;

    Order(String id, String email) {
        this.id = id;
        this.email = email;
    }

    String id() { return id; }
    String email() { return email; }
}

class OrderRepository {
    void save(Order order) { System.out.println("DB: saved order " + order.id()); }
}

class NotificationService {
    void sendConfirmation(String email) { System.out.println("EMAIL to " + email + ": order confirmed"); }
}

class InvoiceGenerator {
    byte[] generate(Order order) {
        System.out.println("PDF: generated invoice for order " + order.id());
        return new byte[0];
    }
}

class AuditTrail {
    void record(Order order) { System.out.println("AUDIT: order " + order.id() + " recorded"); }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

class Order {
public:
    Order(std::string id, std::string email) : id(std::move(id)), email(std::move(email)) {}

    std::string getId() const { return id; }
    std::string getEmail() const { return email; }

private:
    std::string id;
    std::string email;
};

class OrderRepository {
public:
    void save(const Order& order) { std::cout << "DB: saved order " << order.getId() << std::endl; }
};

class NotificationService {
public:
    void sendConfirmation(const std::string& email) {
        std::cout << "EMAIL to " << email << ": order confirmed" << std::endl;
    }
};

class InvoiceGenerator {
public:
    std::vector<char> generate(const Order& order) {
        std::cout << "PDF: generated invoice for order " << order.getId() << std::endl;
        return {};
    }
};

class AuditTrail {
public:
    void record(const Order& order) {
        std::cout << "AUDIT: order " << order.getId() << " recorded" << std::endl;
    }
};

int main() {
    Order order("ORD-1", "ana@example.com");

    OrderRepository repository;
    repository.save(order);

    NotificationService notifier;
    notifier.sendConfirmation(order.getEmail());

    InvoiceGenerator invoices;
    invoices.generate(order);

    AuditTrail audit;
    audit.record(order);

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
        Order order = new Order("ORD-1", "ana@example.com");

        new OrderRepository().Save(order);
        new NotificationService().SendConfirmation(order.Email());
        new InvoiceGenerator().Generate(order);
        new AuditTrail().Record(order);
    }
}

class Order
{
    private readonly string id;
    private readonly string email;

    public Order(string id, string email)
    {
        this.id = id;
        this.email = email;
    }

    public string Id() { return id; }
    public string Email() { return email; }
}

class OrderRepository
{
    public void Save(Order order) { Console.WriteLine("DB: saved order " + order.Id()); }
}

class NotificationService
{
    public void SendConfirmation(string email) { Console.WriteLine("EMAIL to " + email + ": order confirmed"); }
}

class InvoiceGenerator
{
    public byte[] Generate(Order order)
    {
        Console.WriteLine("PDF: generated invoice for order " + order.Id());
        return new byte[0];
    }
}

class AuditTrail
{
    public void Record(Order order) { Console.WriteLine("AUDIT: order " + order.Id() + " recorded"); }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id    string
	email string
}

func NewOrder(id, email string) *Order {
	return &Order{id: id, email: email}
}

func (o *Order) ID() string    { return o.id }
func (o *Order) Email() string { return o.email }

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("DB: saved order " + order.ID())
}

type NotificationService struct{}

func (n *NotificationService) SendConfirmation(email string) {
	fmt.Println("EMAIL to " + email + ": order confirmed")
}

type InvoiceGenerator struct{}

func (g *InvoiceGenerator) Generate(order *Order) []byte {
	fmt.Println("PDF: generated invoice for order " + order.ID())
	return []byte{}
}

type AuditTrail struct{}

func (a *AuditTrail) Record(order *Order) {
	fmt.Println("AUDIT: order " + order.ID() + " recorded")
}

func main() {
	order := NewOrder("ORD-1", "ana@example.com")

	(&OrderRepository{}).Save(order)
	(&NotificationService{}).SendConfirmation(order.Email())
	(&InvoiceGenerator{}).Generate(order)
	(&AuditTrail{}).Record(order)
}

```

Once these responsibilities have been extracted, the original`OrderService`no longer performs all the work itself. Instead, it coordinates the specialized classes.

**javascript**

```javascript
class OrderService {

    private final PricingEngine pricing;
    private final OrderRepository repository;
    private final NotificationService notifier;
    private final InvoiceGenerator invoices;
    private final AuditTrail audit;

    void placeOrder(Order order) {
        double total = pricing.calculateTotal(order);
        repository.save(order);
        notifier.sendConfirmation(order.email());
        invoices.generate(order);
        audit.record(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, email, amount, quantity):
        self.order_id = order_id
        self.email = email
        self.amount = amount
        self.quantity = quantity


class PricingEngine:
    def calculate_total(self, order):
        return order.amount * order.quantity

    def apply_discount(self, total, qty):
        return total * 0.9 if qty >= 10 else total


class OrderRepository:
    def save(self, order):
        print(f"DB: saved order {order.order_id}")


class NotificationService:
    def send_confirmation(self, email):
        print(f"EMAIL to {email}: order confirmed")


class InvoiceGenerator:
    def generate(self, order):
        print(f"PDF: generated invoice for order {order.order_id}")
        return b""


class AuditTrail:
    def record(self, order):
        print(f"AUDIT: order {order.order_id} recorded")


class OrderService:
    def __init__(self):
        self.pricing = PricingEngine()
        self.repository = OrderRepository()
        self.notifier = NotificationService()
        self.invoices = InvoiceGenerator()
        self.audit = AuditTrail()

    def place_order(self, order):
        total = self.pricing.calculate_total(order)
        total = self.pricing.apply_discount(total, order.quantity)
        self.repository.save(order)
        self.notifier.send_confirmation(order.email)
        self.invoices.generate(order)
        self.audit.record(order)
        print(f"Total after discount: {total}")


if __name__ == "__main__":
    order = Order("ORD-1", "ana@example.com", 50.0, 12)
    OrderService().place_order(order)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-1", "ana@example.com", 50.0, 12);
        new OrderService().placeOrder(order);
    }
}

class Order {
    private final String id;
    private final String email;
    private final double amount;
    private final int quantity;

    Order(String id, String email, double amount, int quantity) {
        this.id = id;
        this.email = email;
        this.amount = amount;
        this.quantity = quantity;
    }

    String id() { return id; }
    String email() { return email; }
    double amount() { return amount; }
    int quantity() { return quantity; }
}

class PricingEngine {
    double calculateTotal(Order order) { return order.amount() * order.quantity(); }
    double applyDiscount(double total, int qty) { return qty >= 10 ? total * 0.9 : total; }
}

class OrderRepository {
    void save(Order order) { System.out.println("DB: saved order " + order.id()); }
}

class NotificationService {
    void sendConfirmation(String email) { System.out.println("EMAIL to " + email + ": order confirmed"); }
}

class InvoiceGenerator {
    byte[] generate(Order order) {
        System.out.println("PDF: generated invoice for order " + order.id());
        return new byte[0];
    }
}

class AuditTrail {
    void record(Order order) { System.out.println("AUDIT: order " + order.id() + " recorded"); }
}

class OrderService {

    private final PricingEngine pricing = new PricingEngine();
    private final OrderRepository repository = new OrderRepository();
    private final NotificationService notifier = new NotificationService();
    private final InvoiceGenerator invoices = new InvoiceGenerator();
    private final AuditTrail audit = new AuditTrail();

    void placeOrder(Order order) {
        double total = pricing.calculateTotal(order);
        total = pricing.applyDiscount(total, order.quantity());
        repository.save(order);
        notifier.sendConfirmation(order.email());
        invoices.generate(order);
        audit.record(order);
        System.out.println("Total after discount: " + total);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

class Order {
public:
    Order(std::string id, std::string email, double amount, int quantity)
        : id(std::move(id)), email(std::move(email)), amount(amount), quantity(quantity) {}

    std::string getId() const { return id; }
    std::string getEmail() const { return email; }
    double getAmount() const { return amount; }
    int getQuantity() const { return quantity; }

private:
    std::string id;
    std::string email;
    double amount;
    int quantity;
};

class PricingEngine {
public:
    double calculateTotal(const Order& order) { return order.getAmount() * order.getQuantity(); }
    double applyDiscount(double total, int qty) { return qty >= 10 ? total * 0.9 : total; }
};

class OrderRepository {
public:
    void save(const Order& order) { std::cout << "DB: saved order " << order.getId() << std::endl; }
};

class NotificationService {
public:
    void sendConfirmation(const std::string& email) {
        std::cout << "EMAIL to " << email << ": order confirmed" << std::endl;
    }
};

class InvoiceGenerator {
public:
    std::vector<char> generate(const Order& order) {
        std::cout << "PDF: generated invoice for order " << order.getId() << std::endl;
        return {};
    }
};

class AuditTrail {
public:
    void record(const Order& order) {
        std::cout << "AUDIT: order " << order.getId() << " recorded" << std::endl;
    }
};

class OrderService {
public:
    void placeOrder(const Order& order) {
        double total = pricing.calculateTotal(order);
        total = pricing.applyDiscount(total, order.getQuantity());
        repository.save(order);
        notifier.sendConfirmation(order.getEmail());
        invoices.generate(order);
        audit.record(order);
        std::cout << "Total after discount: " << std::fixed << std::setprecision(1) << total << std::endl;
    }

private:
    PricingEngine pricing;
    OrderRepository repository;
    NotificationService notifier;
    InvoiceGenerator invoices;
    AuditTrail audit;
};

int main() {
    Order order("ORD-1", "ana@example.com", 50.0, 12);
    OrderService service;
    service.placeOrder(order);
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
        Order order = new Order("ORD-1", "ana@example.com", 50.0, 12);
        new OrderService().PlaceOrder(order);
    }
}

class Order
{
    private readonly string id;
    private readonly string email;
    private readonly double amount;
    private readonly int quantity;

    public Order(string id, string email, double amount, int quantity)
    {
        this.id = id;
        this.email = email;
        this.amount = amount;
        this.quantity = quantity;
    }

    public string Id() { return id; }
    public string Email() { return email; }
    public double Amount() { return amount; }
    public int Quantity() { return quantity; }
}

class PricingEngine
{
    public double CalculateTotal(Order order)
    {
        return order.Amount() * order.Quantity();
    }

    public double ApplyDiscount(double total, int qty)
    {
        return qty >= 10 ? total * 0.9 : total;
    }
}

class OrderRepository
{
    public void Save(Order order) { Console.WriteLine("DB: saved order " + order.Id()); }
}

class NotificationService
{
    public void SendConfirmation(string email) { Console.WriteLine("EMAIL to " + email + ": order confirmed"); }
}

class InvoiceGenerator
{
    public byte[] Generate(Order order)
    {
        Console.WriteLine("PDF: generated invoice for order " + order.Id());
        return new byte[0];
    }
}

class AuditTrail
{
    public void Record(Order order) { Console.WriteLine("AUDIT: order " + order.Id() + " recorded"); }
}

class OrderService
{
    private readonly PricingEngine pricing = new PricingEngine();
    private readonly OrderRepository repository = new OrderRepository();
    private readonly NotificationService notifier = new NotificationService();
    private readonly InvoiceGenerator invoices = new InvoiceGenerator();
    private readonly AuditTrail audit = new AuditTrail();

    public void PlaceOrder(Order order)
    {
        double total = pricing.CalculateTotal(order);
        total = pricing.ApplyDiscount(total, order.Quantity());
        repository.Save(order);
        notifier.SendConfirmation(order.Email());
        invoices.Generate(order);
        audit.Record(order);
        Console.WriteLine("Total after discount: " + total.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id       string
	email    string
	amount   float64
	quantity int
}

func NewOrder(id, email string, amount float64, quantity int) *Order {
	return &Order{id: id, email: email, amount: amount, quantity: quantity}
}

func (o *Order) ID() string      { return o.id }
func (o *Order) Email() string   { return o.email }
func (o *Order) Amount() float64 { return o.amount }
func (o *Order) Quantity() int   { return o.quantity }

type PricingEngine struct{}

func (p *PricingEngine) CalculateTotal(order *Order) float64 {
	return order.Amount() * float64(order.Quantity())
}

func (p *PricingEngine) ApplyDiscount(total float64, qty int) float64 {
	if qty >= 10 {
		return total * 0.9
	}
	return total
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("DB: saved order " + order.ID())
}

type NotificationService struct{}

func (n *NotificationService) SendConfirmation(email string) {
	fmt.Println("EMAIL to " + email + ": order confirmed")
}

type InvoiceGenerator struct{}

func (g *InvoiceGenerator) Generate(order *Order) []byte {
	fmt.Println("PDF: generated invoice for order " + order.ID())
	return []byte{}
}

type AuditTrail struct{}

func (a *AuditTrail) Record(order *Order) {
	fmt.Println("AUDIT: order " + order.ID() + " recorded")
}

type OrderService struct {
	pricing    *PricingEngine
	repository *OrderRepository
	notifier   *NotificationService
	invoices   *InvoiceGenerator
	audit      *AuditTrail
}

func NewOrderService() *OrderService {
	return &OrderService{
		pricing:    &PricingEngine{},
		repository: &OrderRepository{},
		notifier:   &NotificationService{},
		invoices:   &InvoiceGenerator{},
		audit:      &AuditTrail{},
	}
}

func (s *OrderService) PlaceOrder(order *Order) {
	total := s.pricing.CalculateTotal(order)
	total = s.pricing.ApplyDiscount(total, order.Quantity())
	s.repository.Save(order)
	s.notifier.SendConfirmation(order.Email())
	s.invoices.Generate(order)
	s.audit.Record(order)
	fmt.Printf("Total after discount: %.1f\n", total)
}

func main() {
	order := NewOrder("ORD-1", "ana@example.com", 50.0, 12)
	NewOrderService().PlaceOrder(order)
}

```

Notice what changed. The original class was responsible for five different jobs. The final version has only one responsibility:

> Coordinating the order workflow.

This is the general extraction process:

1. Find methods that share the same responsibility.
2. Move them into a dedicated class.
3. Extract remaining responsibilities one by one.
4. Leave only orchestration logic behind.

The goal is not to create more classes. The goal is to ensure that every class has a single, clear responsibility and a single reason to change.

---

## 9. Classes That Are Too Small

Most design problems come from classes that do too much, but it is also possible to go too far in the opposite direction. Splitting every tiny piece of logic into its own class can create unnecessary complexity, making the code harder to navigate and understand.

#### 1. Signs a Class Is Too Small

The class contains only one simple method.

- It is used from only one place in the codebase.
- It always changes together with another specific class.
- It cannot be understood without immediately opening another class.
- It exists only because "everything should be a class" was followed as a rule.

#### 2. When to Merge Classes

- Two classes always change together for the same reason.
- The abstraction provides no real testing, flexibility, or reuse benefits.
- Understanding one concept always requires opening multiple files.
- The split adds indirection but no additional clarity.

---

## 10. How Big Is Too Big?

There is no fixed line-count rule for class size. Instead, use these checks:

- One Noun, One Purpose: **Can the class be described with a single noun, and do all methods support that purpose? If every method belongs to the same concept, size alone is not a problem.
- One Reason to Change: **Would different teams modify this class for different reasons? If unrelated teams can independently request changes, the class likely has multiple responsibilities.
- Easy to Test: **Can a feature be tested without mocking unrelated dependencies? If testing pricing requires mocking email or database code, responsibilities are probably tangled.
- Then Look at Size: **Only after the previous checks pass should you worry about line count. A large class with one responsibility may be acceptable. A small class with multiple responsibilities is not.

---

## 11. Common Mistakes

**Splitting by Size Instead of Responsibility: **Don't split a class simply because it has too many lines. Split it based on responsibility boundaries. Two smaller classes with mixed responsibilities are no better than one large class.

**Adding Methods Without Re-evaluating Responsibility: **A new method may seem harmless, but if it introduces a new dependency or concern, it may belong in a different class.

**Misunderstanding the Orchestrator: **After extraction, the original class often becomes an orchestrator. Its job is coordinating other classes, not implementing their logic. Avoid moving responsibilities back into it.

**Over-Extracting Tiny Classes: **Not every method deserves its own class. Creating one-method classes without a clear responsibility adds complexity and navigation overhead.

**Trusting Metrics Blindly: **Metrics such as LCOM can help identify design problems, but they are only indicators. Good metrics do not guarantee good design.

---

## 12. Quick Reference

1. Responsibility: **A reason for a class to change.
2. God Object: **A class that has accumulated many unrelated responsibilities.
3. Real Measure of Size: **Count responsibilities, not lines of code.
4. Signs a Class Is Too Big: **Too many dependencies, mixed method vocabulary, difficult testing, and unrelated feature changes.
5. Signs a Class Is Too Small: **Always changes with another class, provides no independent value, and exists only to satisfy a rule.
6. Extraction Strategy: **Group related methods, extract each responsibility, and leave orchestration behind.
7. Rule of Thumb: **A class should have one clear responsibility and one reason to change.
