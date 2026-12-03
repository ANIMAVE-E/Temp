# Separation of Concerns

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/separation-of-concerns

Imagine a restaurant where a single employee takes orders, cooks the food, serves customers, manages billing, cleans tables, and handles inventory. Initially, this might work when there are only a few customers. However, as the restaurant grows, the employee becomes overwhelmed. A problem in one task affects all the others, changes become difficult to make, and mistakes become more common. 

A much better approach is to assign each responsibility to a dedicated role a waiter takes orders, a chef cooks, a cashier handles payments, and a manager oversees operations. This separation allows each person to focus on a specific job, making the restaurant easier to manage, scale, and maintain. Software systems face the same challenge. 

When a single class or module handles multiple unrelated responsibilities, the code becomes difficult to understand, test, modify, and extend.

## 1. What is Separation of concerns

Separation of concerns means every unit of code a class, a function, a module should own exactly one responsibility, and the rest of the system should reach that responsibility only through a clean boundary.

A class that validates input, talks to a database, formats a response, and sends an email is not one cohesive unit; it is four unrelated jobs wearing one name tag.

Change the email provider and you risk breaking validation. Test the validation logic and you are forced to mock a database connection you don't care about.

> **This lesson covers: **identifying a concern, the symptoms of mixed concerns, a full before/after refactor, the layers a typical application separates into, how this principle relates to single responsibility and coupling, and the mistakes that come from separating either too little or too much.

---

## 2. What counts as a concern

A concern is a distinct area of responsibility a reason the code might need to change.

**Useful concerns to recognise:** business logic (the rules that make your domain what it is), data access (how and where state is persisted), presentation (how data is shown or formatted for a consumer), validation (is the input acceptable), and cross-cutting concerns like logging, security, and caching that touch many parts of the system but are not themselves the point of any of them.

##### Before: `OrderProcessor` (One Class, Four Jobs)

##### 1. Validate Input

The class checks whether the incoming order data is valid. For example, it verifies that the customer ID exists, the product list is not empty, and the quantity is greater than zero.

##### 2. Apply Business Rules

After validation, the class applies business logic such as calculating discounts, checking inventory availability, applying taxes, and determining the final order amount.

##### 3. Save to Database

The same class is also responsible for storing the order in the database by executing insert or update operations.

##### 4. Send Confirmation Email

Once the order is saved, the class sends a confirmation email to the customer.

> **Problem:** One class has four different responsibilities. A change in validation, database logic, or email functionality can affect the same class, making it harder to maintain, test, and extend.

---

##### After: `OrderValidator`

The `OrderValidator` class is responsible only for validating incoming order data. If validation rules change, only this class needs to be modified.

---

##### After: `OrderService`

The `OrderService` class contains the core business logic. It processes orders, applies discounts, calculates totals, and coordinates the overall order workflow.

---

##### After: `OrderRepository`

The `OrderRepository` class handles all database interactions. Its only responsibility is to save, retrieve, update, or delete order data from the database.

---

##### After: `NotificationService`

The `NotificationService` class is responsible for sending notifications such as confirmation emails, SMS messages, or push notifications.

---

## 3. Before: one class, four jobs

This is what mixed concerns look like in real code. Notice every method touches a different layer HTTP style validation, business rules, raw SQL, and an SMTP call all inside the same class, all sharing the same fields, all impossible to test independently.

**javascript**

```javascript
class OrderProcessor {
    private Connection dbConnection;
    private Properties smtpConfig;

    void processOrder(String customerEmail, double amount, int quantity) {

        // concern 1: validation

        if (amount <= 0 || quantity <= 0)
            throw new IllegalArgumentException("Invalid order");
        if (!customerEmail.contains("@"))
            throw new IllegalArgumentException("Invalid email");

        // concern 2: business logic

        double discount = quantity > 10 ? 0.1 : 0.0;
        double total = amount * quantity * (1 - discount);
        double tax = total * 0.08;
        double finalAmount = total + tax;

        // concern 3: persistence

        try {
            PreparedStatement stmt = dbConnection.prepareStatement(
                "INSERT INTO orders (email, amount, qty, total) VALUES (?,?,?,?)");
            stmt.setString(1, customerEmail);
            stmt.setDouble(2, amount);
            stmt.setInt(3, quantity);
            stmt.setDouble(4, finalAmount);
            stmt.executeUpdate();
        } catch (SQLException e) { throw new RuntimeException(e); }

        // concern 4: notification

        try {
            Session session = Session.getInstance(smtpConfig);
            Message msg = new MimeMessage(session);
            msg.setRecipients(Message.RecipientType.TO, customerEmail);
            msg.setSubject("Order confirmed");
            msg.setText("Your total: $" + finalAmount);
            Transport.send(msg);
        } catch (MessagingException e) { throw new RuntimeException(e); }
    }
}
```

**python**

```python
class OrderProcessor:
    def process_order(self, customer_email, amount, quantity):
        # concern 1: validation
        if amount <= 0 or quantity <= 0:
            raise ValueError("Invalid order")
        if "@" not in customer_email:
            raise ValueError("Invalid email")

        # concern 2: business logic
        discount = 0.1 if quantity > 10 else 0.0
        total = amount * quantity * (1 - discount)
        tax = total * 0.08
        final_amount = total + tax

        # concern 3: persistence (simulated, no real database in this demo)
        print(f"INSERT INTO orders (email, amount, qty, total) VALUES ({customer_email}, {amount}, {quantity}, {final_amount})")

        # concern 4: notification (simulated, no real email server in this demo)
        print(f"Emailing {customer_email}: Order confirmed, total ${final_amount}")


if __name__ == "__main__":
    OrderProcessor().process_order("customer@example.com", 20.0, 15)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new OrderProcessor().processOrder("customer@example.com", 20.0, 15);
    }
}

class OrderProcessor {
    void processOrder(String customerEmail, double amount, int quantity) {

        // concern 1: validation
        if (amount <= 0 || quantity <= 0)
            throw new IllegalArgumentException("Invalid order");
        if (!customerEmail.contains("@"))
            throw new IllegalArgumentException("Invalid email");

        // concern 2: business logic
        double discount = quantity > 10 ? 0.1 : 0.0;
        double total = amount * quantity * (1 - discount);
        double tax = total * 0.08;
        double finalAmount = total + tax;

        // concern 3: persistence (simulated, no real database in this demo)
        System.out.println("INSERT INTO orders (email, amount, qty, total) VALUES ("
            + customerEmail + ", " + amount + ", " + quantity + ", " + finalAmount + ")");

        // concern 4: notification (simulated, no real email server in this demo)
        System.out.println("Emailing " + customerEmail + ": Order confirmed, total $" + finalAmount);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <string>
#include <cstdlib>
#include <stdexcept>
using namespace std;

string fmt(double d) {
    string s;
    for (int p = 0; p <= 17; p++) {
        ostringstream os;
        os << fixed << setprecision(p) << d;
        s = os.str();
        if (strtod(s.c_str(), nullptr) == d) break;
    }
    if (s.find('.') == string::npos) s += ".0";
    return s;
}

class OrderProcessor {
public:
    void processOrder(const string& customerEmail, double amount, int quantity) {
        // concern 1: validation
        if (amount <= 0 || quantity <= 0)
            throw invalid_argument("Invalid order");
        if (customerEmail.find('@') == string::npos)
            throw invalid_argument("Invalid email");

        // concern 2: business logic
        double discount = quantity > 10 ? 0.1 : 0.0;
        double total = amount * quantity * (1 - discount);
        double tax = total * 0.08;
        double finalAmount = total + tax;

        // concern 3: persistence (simulated, no real database in this demo)
        cout << "INSERT INTO orders (email, amount, qty, total) VALUES ("
             << customerEmail << ", " << fmt(amount) << ", " << quantity << ", " << fmt(finalAmount) << ")" << endl;

        // concern 4: notification (simulated, no real email server in this demo)
        cout << "Emailing " << customerEmail << ": Order confirmed, total $" << fmt(finalAmount) << endl;
    }
};

int main() {
    OrderProcessor().processOrder("customer@example.com", 20.0, 15);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class OrderProcessor
{
    public void ProcessOrder(string customerEmail, double amount, int quantity)
    {
        if (amount <= 0 || quantity <= 0)
            throw new ArgumentException("Invalid order");
        if (!customerEmail.Contains("@"))
            throw new ArgumentException("Invalid email");

        double discount = quantity > 10 ? 0.1 : 0.0;
        double total = amount * quantity * (1 - discount);
        double tax = total * 0.08;
        double finalAmount = total + tax;

        Console.WriteLine("INSERT INTO orders (email, amount, qty, total) VALUES ("
            + customerEmail + ", " + Fmt(amount) + ", " + quantity + ", " + Fmt(finalAmount) + ")");

        Console.WriteLine("Emailing " + customerEmail + ": Order confirmed, total $" + Fmt(finalAmount));
    }

    public static string Fmt(double d)
    {
        string s = d.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0) s += ".0";
        return s;
    }
}

class Program
{
    static void Main(string[] args)
    {
        new OrderProcessor().ProcessOrder("customer@example.com", 20.0, 15);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strconv"
	"strings"
)

func fmtFloat(d float64) string {
	s := strconv.FormatFloat(d, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type OrderProcessor struct{}

func (p *OrderProcessor) processOrder(customerEmail string, amount float64, quantity int) error {
	if amount <= 0 || quantity <= 0 {
		return errors.New("Invalid order")
	}
	if !strings.Contains(customerEmail, "@") {
		return errors.New("Invalid email")
	}

	discount := 0.0
	if quantity > 10 {
		discount = 0.1
	}
	total := amount * float64(quantity) * (1 - discount)
	tax := total * 0.08
	finalAmount := total + tax

	fmt.Println("INSERT INTO orders (email, amount, qty, total) VALUES (" +
		customerEmail + ", " + fmtFloat(amount) + ", " + strconv.Itoa(quantity) + ", " + fmtFloat(finalAmount) + ")")

	fmt.Println("Emailing " + customerEmail + ": Order confirmed, total $" + fmtFloat(finalAmount))
	return nil
}

func main() {
	p := &OrderProcessor{}
	if err := p.processOrder("customer@example.com", 20.0, 15); err != nil {
		fmt.Println(err)
	}
}
```

- **Step 1:** The class validates the order details to ensure the amount, quantity, and email are valid.
- **Step 2:** The class applies business rules by calculating discounts, taxes, and the final order amount.
- **Step 3:** The class saves the order information to the database.
- **Step 4:** The class sends a confirmation email to the customer.

The problem is that a single class is handling validation, business logic, database operations, and notifications.

Since these are four different responsibilities, any change in one area can force changes to the same class, making it harder to maintain and test.

**Four problems **in this one class: testing the discount logic requires a live or mocked database connection and an SMTP server.

Changing the email template risks breaking the SQL. Adding a second persistence backend means duplicating validation and business logic.

And the class has four separate reasons to change it violates single responsibility as a direct consequence of mixing concerns.

---

## 4. After: one job per class

The fix is mechanical once the concerns are named: extract each one into its own class with a narrow, well-named interface. The orchestrating class becomes thin it coordinates, but does not implement, any of the individual concerns.

**javascript**

```javascript
// concern 1 — validation, fully isolated

class OrderValidator {
    void validate(String email, double amount, int qty) {
        if (amount <= 0 || qty <= 0)
            throw new IllegalArgumentException("Invalid order");
        if (!email.contains("@")))
            throw new IllegalArgumentException("Invalid email");
    }
}

// concern 2 — business rules, no I/O at all, trivially unit-testable

class PricingEngine {
    double calculateTotal(double amount, int qty) {
        double discount = qty > 10 ? 0.1 : 0.0;
        double total = amount * qty * (1 - discount);
        return total * 1.08;
    }
}

// concern 3 — persistence, swappable backend

class OrderRepository {
    private final Connection db;
    void save(Order order) {
        try (PreparedStatement stmt = db.prepareStatement(
                "INSERT INTO orders (email, amount, qty, total) VALUES (?,?,?,?)")) {
            stmt.setString(1, order.email());
            stmt.setDouble(2, order.amount());
            stmt.setInt(3, order.qty());
            stmt.setDouble(4, order.total());
            stmt.executeUpdate();
        } catch (SQLException e) { throw new DataAccessException(e); }
    }
}

// concern 4 — notification, fully decoupled from order logic

class NotificationService {
    void sendOrderConfirmation(String email, double total) {
        emailClient.send(email, "Order confirmed", "Total: $" + total);
    }
}

// orchestrator — coordinates, implements nothing itself

class OrderService {

    private final OrderValidator validator;
    private final PricingEngine pricing;
    private final OrderRepository repository;
    private final NotificationService notifier;

    void processOrder(String email, double amount, int qty) {
        validator.validate(email, amount, qty);
        double total = pricing.calculateTotal(amount, qty);
        repository.save(new Order(email, amount, qty, total));
        notifier.sendOrderConfirmation(email, total);
    }
}
```

**python**

```python
class Order:
    def __init__(self, email, amount, qty, total):
        self.email = email
        self.amount = amount
        self.qty = qty
        self.total = total


# concern 1, validation, fully isolated
class OrderValidator:
    def validate(self, email, amount, qty):
        if amount <= 0 or qty <= 0:
            raise ValueError("Invalid order")
        if "@" not in email:
            raise ValueError("Invalid email")


# concern 2, business rules, no I/O at all, trivially unit-testable
class PricingEngine:
    def calculate_total(self, amount, qty):
        discount = 0.1 if qty > 10 else 0.0
        total = amount * qty * (1 - discount)
        return total * 1.08


# concern 3, persistence, swappable backend (simulated here, no real database)
class OrderRepository:
    def save(self, order):
        print(f"INSERT INTO orders (email, amount, qty, total) VALUES ({order.email}, {order.amount}, {order.qty}, {order.total})")


# concern 4, notification, fully decoupled from order logic (simulated here)
class NotificationService:
    def send_order_confirmation(self, email, total):
        print(f"Emailing {email}: Order confirmed, total ${total}")


# orchestrator, coordinates, implements nothing itself
class OrderService:
    def __init__(self):
        self.validator = OrderValidator()
        self.pricing = PricingEngine()
        self.repository = OrderRepository()
        self.notifier = NotificationService()

    def process_order(self, email, amount, qty):
        self.validator.validate(email, amount, qty)
        total = self.pricing.calculate_total(amount, qty)
        self.repository.save(Order(email, amount, qty, total))
        self.notifier.send_order_confirmation(email, total)


if __name__ == "__main__":
    OrderService().process_order("customer@example.com", 20.0, 15)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new OrderService().processOrder("customer@example.com", 20.0, 15);
    }
}

class Order {
    String email;
    double amount;
    int qty;
    double total;
    Order(String email, double amount, int qty, double total) {
        this.email = email;
        this.amount = amount;
        this.qty = qty;
        this.total = total;
    }
}

// concern 1, validation, fully isolated
class OrderValidator {
    void validate(String email, double amount, int qty) {
        if (amount <= 0 || qty <= 0)
            throw new IllegalArgumentException("Invalid order");
        if (!email.contains("@"))
            throw new IllegalArgumentException("Invalid email");
    }
}

// concern 2, business rules, no I/O at all, trivially unit-testable
class PricingEngine {
    double calculateTotal(double amount, int qty) {
        double discount = qty > 10 ? 0.1 : 0.0;
        double total = amount * qty * (1 - discount);
        return total * 1.08;
    }
}

// concern 3, persistence, swappable backend (simulated here, no real database)
class OrderRepository {
    void save(Order order) {
        System.out.println("INSERT INTO orders (email, amount, qty, total) VALUES ("
            + order.email + ", " + order.amount + ", " + order.qty + ", " + order.total + ")");
    }
}

// concern 4, notification, fully decoupled from order logic (simulated here)
class NotificationService {
    void sendOrderConfirmation(String email, double total) {
        System.out.println("Emailing " + email + ": Order confirmed, total $" + total);
    }
}

// orchestrator, coordinates, implements nothing itself
class OrderService {
    private final OrderValidator validator = new OrderValidator();
    private final PricingEngine pricing = new PricingEngine();
    private final OrderRepository repository = new OrderRepository();
    private final NotificationService notifier = new NotificationService();

    void processOrder(String email, double amount, int qty) {
        validator.validate(email, amount, qty);
        double total = pricing.calculateTotal(amount, qty);
        repository.save(new Order(email, amount, qty, total));
        notifier.sendOrderConfirmation(email, total);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <string>
#include <cstdlib>
#include <stdexcept>
using namespace std;

string fmt(double d) {
    string s;
    for (int p = 0; p <= 17; p++) {
        ostringstream os;
        os << fixed << setprecision(p) << d;
        s = os.str();
        if (strtod(s.c_str(), nullptr) == d) break;
    }
    if (s.find('.') == string::npos) s += ".0";
    return s;
}

struct Order {
    string email;
    double amount;
    int qty;
    double total;
};

// concern 1, validation, fully isolated
class OrderValidator {
public:
    void validate(const string& email, double amount, int qty) {
        if (amount <= 0 || qty <= 0)
            throw invalid_argument("Invalid order");
        if (email.find('@') == string::npos)
            throw invalid_argument("Invalid email");
    }
};

// concern 2, business rules, no I/O at all, trivially unit-testable
class PricingEngine {
public:
    double calculateTotal(double amount, int qty) {
        double discount = qty > 10 ? 0.1 : 0.0;
        double total = amount * qty * (1 - discount);
        return total * 1.08;
    }
};

// concern 3, persistence, swappable backend (simulated here, no real database)
class OrderRepository {
public:
    void save(const Order& order) {
        cout << "INSERT INTO orders (email, amount, qty, total) VALUES ("
             << order.email << ", " << fmt(order.amount) << ", " << order.qty << ", " << fmt(order.total) << ")" << endl;
    }
};

// concern 4, notification, fully decoupled from order logic (simulated here)
class NotificationService {
public:
    void sendOrderConfirmation(const string& email, double total) {
        cout << "Emailing " << email << ": Order confirmed, total $" << fmt(total) << endl;
    }
};

// orchestrator, coordinates, implements nothing itself
class OrderService {
    OrderValidator validator;
    PricingEngine pricing;
    OrderRepository repository;
    NotificationService notifier;
public:
    void processOrder(const string& email, double amount, int qty) {
        validator.validate(email, amount, qty);
        double total = pricing.calculateTotal(amount, qty);
        repository.save({email, amount, qty, total});
        notifier.sendOrderConfirmation(email, total);
    }
};

int main() {
    OrderService().processOrder("customer@example.com", 20.0, 15);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Order
{
    public string Email;
    public double Amount;
    public int Qty;
    public double Total;

    public Order(string email, double amount, int qty, double total)
    {
        Email = email;
        Amount = amount;
        Qty = qty;
        Total = total;
    }
}

class OrderValidator
{
    public void Validate(string email, double amount, int qty)
    {
        if (amount <= 0 || qty <= 0)
            throw new ArgumentException("Invalid order");
        if (!email.Contains("@"))
            throw new ArgumentException("Invalid email");
    }
}

class PricingEngine
{
    public double CalculateTotal(double amount, int qty)
    {
        double discount = qty > 10 ? 0.1 : 0.0;
        double total = amount * qty * (1 - discount);
        return total * 1.08;
    }
}

class OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("INSERT INTO orders (email, amount, qty, total) VALUES ("
            + order.Email + ", " + Fmt.Num(order.Amount) + ", " + order.Qty + ", " + Fmt.Num(order.Total) + ")");
    }
}

class NotificationService
{
    public void SendOrderConfirmation(string email, double total)
    {
        Console.WriteLine("Emailing " + email + ": Order confirmed, total $" + Fmt.Num(total));
    }
}

class OrderService
{
    private readonly OrderValidator validator = new OrderValidator();
    private readonly PricingEngine pricing = new PricingEngine();
    private readonly OrderRepository repository = new OrderRepository();
    private readonly NotificationService notifier = new NotificationService();

    public void ProcessOrder(string email, double amount, int qty)
    {
        validator.Validate(email, amount, qty);
        double total = pricing.CalculateTotal(amount, qty);
        repository.Save(new Order(email, amount, qty, total));
        notifier.SendOrderConfirmation(email, total);
    }
}

static class Fmt
{
    public static string Num(double d)
    {
        string s = d.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0) s += ".0";
        return s;
    }
}

class Program
{
    static void Main(string[] args)
    {
        new OrderService().ProcessOrder("customer@example.com", 20.0, 15);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strconv"
	"strings"
)

func fmtFloat(d float64) string {
	s := strconv.FormatFloat(d, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type Order struct {
	email  string
	amount float64
	qty    int
	total  float64
}

type OrderValidator struct{}

func (v *OrderValidator) validate(email string, amount float64, qty int) error {
	if amount <= 0 || qty <= 0 {
		return errors.New("Invalid order")
	}
	if !strings.Contains(email, "@") {
		return errors.New("Invalid email")
	}
	return nil
}

type PricingEngine struct{}

func (p *PricingEngine) calculateTotal(amount float64, qty int) float64 {
	discount := 0.0
	if qty > 10 {
		discount = 0.1
	}
	total := amount * float64(qty) * (1 - discount)
	return total * 1.08
}

type OrderRepository struct{}

func (r *OrderRepository) save(order Order) {
	fmt.Println("INSERT INTO orders (email, amount, qty, total) VALUES (" +
		order.email + ", " + fmtFloat(order.amount) + ", " + strconv.Itoa(order.qty) + ", " + fmtFloat(order.total) + ")")
}

type NotificationService struct{}

func (n *NotificationService) sendOrderConfirmation(email string, total float64) {
	fmt.Println("Emailing " + email + ": Order confirmed, total $" + fmtFloat(total))
}

type OrderService struct {
	validator  *OrderValidator
	pricing    *PricingEngine
	repository *OrderRepository
	notifier   *NotificationService
}

func NewOrderService() *OrderService {
	return &OrderService{
		validator:  &OrderValidator{},
		pricing:    &PricingEngine{},
		repository: &OrderRepository{},
		notifier:   &NotificationService{},
	}
}

func (s *OrderService) processOrder(email string, amount float64, qty int) error {
	if err := s.validator.validate(email, amount, qty); err != nil {
		return err
	}
	total := s.pricing.calculateTotal(amount, qty)
	s.repository.save(Order{email, amount, qty, total})
	s.notifier.sendOrderConfirmation(email, total)
	return nil
}

func main() {
	if err := NewOrderService().processOrder("customer@example.com", 20.0, 15); err != nil {
		fmt.Println(err)
	}
}
```

- Step 1:** `OrderValidator` validates the order details and ensures the email, amount, and quantity are valid.
- **Step 2:** `PricingEngine` calculates the final order amount by applying discounts and taxes.
- **Step 3:** `OrderRepository` stores the order in the database.
- **Step 4:** `NotificationService` sends a confirmation email to the customer.
- **Step 5:** `OrderService` coordinates the entire workflow by calling each component in the correct order.
- **Step 6:** If validation rules change, only `OrderValidator` needs to be modified.
- **Step 7:** If pricing rules change, only `PricingEngine` needs to be modified.
- **Step 8:** If the database changes, only `OrderRepository` needs to be modified.
- **Step 9:** If the notification provider changes, only `NotificationService` needs to be modified.
- **Step 10:** Each class has a single responsibility, making the system easier to maintain, test, and extend.

---

Now `PricingEngine` can be unit-tested with zero mocks it is pure logic with no I/O. `OrderRepository` can be swapped for a different database without touching pricing or notification.

`NotificationService` can switch from email to SMS without anyone reading `OrderService` twice. Each class has exactly one reason to change.

---

## 5. The layered architecture

Separation of concerns at the class level is the same principle applied at the application level. Most backend systems converge on a similar set of layers, each owning one concern and exposing a narrow interface to the layer above it.

![Vehicle Parking Process Flow-2026-06-17-072539.png](../images/separation-of-concerns/inline-1.png)

### How this relates to other principles

- Single responsibility **SRP is the class-level instance of separation of concerns one class, one reason to change. SoC is the broader principle that applies at every scale: functions, classes, modules, layers, services.
- Low coupling **A direct consequence of separating concerns. When each piece owns one job and exposes it through a narrow interface, the pieces depend on each other less, and changing one rarely breaks another.
- High cohesion **The flip side of the same coin. Code inside a well-separated concern is highly related every line in`PricingEngine`is about pricing, nothing else sneaks in.
- Dependency inversion **Often used together:`OrderService`depends on an interface like`Repository`, not the concrete`OrderRepository`, so the persistence concern can be swapped without touching the orchestrator.

---

## 6. Cross-cutting concerns

Some concerns logging, authentication, caching, metrics do not fit neatly into one layer because they touch every layer.

These are handled differently: instead of duplicating the logic in every class, they are pulled out into decorators, middleware, or aspect-oriented constructs that wrap the call without the wrapped code knowing about them.

**javascript**

```javascript
// Logging as a cross-cutting concern — Spring AOP-style decorator

@Aspect
class LoggingAspect {
    @Around("execution(* OrderService.*(..))")
    Object logExecution(ProceedingJoinPoint pjp) throws Throwable {
        log.info("Calling {}", pjp.getSignature());
        try {
            return pjp.proceed();
        } finally {
            log.info("Finished {}", pjp.getSignature());
        }
    }
}
// OrderService itself never imports a logging class — the concern is external
```

**python**

```python
import functools


# Logging as a cross-cutting concern, added externally via a decorator,
# the same spirit as Spring AOP's @Around advice
def log_execution(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        print(f"Calling {func.__name__}")
        try:
            return func(*args, **kwargs)
        finally:
            print(f"Finished {func.__name__}")
    return wrapper


class OrderService:
    @log_execution
    def processOrder(self, email, amount):
        print(f"Processing order for {email}, amount ${amount}")


# OrderService's own logic never imports a logging module, the concern is external

if __name__ == "__main__":
    OrderService().processOrder("customer@example.com", 199.99)
```

**java**

```java
import java.lang.reflect.*;

public class Main {
    public static void main(String[] args) {
        OrderService service = LoggingProxy.wrap(new OrderServiceImpl());
        service.processOrder("customer@example.com", 199.99);
    }
}

interface OrderService {
    void processOrder(String email, double amount);
}

class OrderServiceImpl implements OrderService {
    public void processOrder(String email, double amount) {
        System.out.println("Processing order for " + email + ", amount $" + amount);
    }
}

// Logging as a cross-cutting concern, added externally via a dynamic proxy,
// the same spirit as Spring AOP's @Around advice, without needing a Spring container
class LoggingProxy implements InvocationHandler {
    private final Object target;
    LoggingProxy(Object target) { this.target = target; }

    public Object invoke(Object proxy, Method method, Object[] args) throws Throwable {
        System.out.println("Calling " + method.getName());
        try {
            return method.invoke(target, args);
        } finally {
            System.out.println("Finished " + method.getName());
        }
    }

    static OrderService wrap(OrderService target) {
        return (OrderService) Proxy.newProxyInstance(
            OrderService.class.getClassLoader(),
            new Class<?>[]{OrderService.class},
            new LoggingProxy(target)
        );
    }
}
// OrderServiceImpl itself never imports a logging class, the concern is external
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <string>
#include <cstdlib>
using namespace std;

string fmt(double d) {
    string s;
    for (int p = 0; p <= 17; p++) {
        ostringstream os;
        os << fixed << setprecision(p) << d;
        s = os.str();
        if (strtod(s.c_str(), nullptr) == d) break;
    }
    if (s.find('.') == string::npos) s += ".0";
    return s;
}

class OrderService {
public:
    void processOrder(const string& email, double amount) {
        cout << "Processing order for " << email << ", amount $" << fmt(amount) << endl;
    }
};

// Logging as a cross-cutting concern, added externally via a wrapping function,
// the same spirit as Spring AOP's @Around advice (C++ has no reflection-based AOP,
// so a simple wrapper function is the idiomatic equivalent here)
template <typename Func>
void logExecution(const string& name, Func action) {
    cout << "Calling " << name << endl;
    action();
    cout << "Finished " << name << endl;
}
// OrderService itself never includes any logging code, the concern is external

int main() {
    OrderService service;
    logExecution("processOrder", [&]() {
        service.processOrder("customer@example.com", 199.99);
    });
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface OrderService
{
    void ProcessOrder(string email, double amount);
}

class OrderServiceImpl : OrderService
{
    public void ProcessOrder(string email, double amount)
    {
        string s = amount.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0) s += ".0";
        Console.WriteLine("Processing order for " + email + ", amount $" + s);
    }
}

class LoggingProxy : OrderService
{
    private readonly OrderService target;

    public LoggingProxy(OrderService target)
    {
        this.target = target;
    }

    private void Invoke(string methodName, Action call)
    {
        Console.WriteLine("Calling " + methodName);
        try
        {
            call();
        }
        finally
        {
            Console.WriteLine("Finished " + methodName);
        }
    }

    public void ProcessOrder(string email, double amount)
    {
        Invoke("processOrder", () => target.ProcessOrder(email, amount));
    }

    public static OrderService Wrap(OrderService target)
    {
        return new LoggingProxy(target);
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = LoggingProxy.Wrap(new OrderServiceImpl());
        service.ProcessOrder("customer@example.com", 199.99);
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

func fmtFloat(d float64) string {
	s := strconv.FormatFloat(d, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type OrderService interface {
	processOrder(email string, amount float64)
}

type OrderServiceImpl struct{}

func (o *OrderServiceImpl) processOrder(email string, amount float64) {
	fmt.Println("Processing order for " + email + ", amount $" + fmtFloat(amount))
}

type LoggingProxy struct {
	target OrderService
}

func (p *LoggingProxy) invoke(methodName string, call func()) {
	fmt.Println("Calling " + methodName)
	defer fmt.Println("Finished " + methodName)
	call()
}

func (p *LoggingProxy) processOrder(email string, amount float64) {
	p.invoke("processOrder", func() {
		p.target.processOrder(email, amount)
	})
}

func wrap(target OrderService) OrderService {
	return &LoggingProxy{target: target}
}

func main() {
	service := wrap(&OrderServiceImpl{})
	service.processOrder("customer@example.com", 199.99)
}
```

### 

## 7. Common mistakes

**Mistake 1: under-separating: the god class **The before example in this lesson. One class doing validation, business logic, persistence, and notification. Symptoms: the class imports an SQL driver, an SMTP library, and a validation framework all at once; tests for it require setting up a database and a mail server just to check a discount calculation.

**Mistake 2: over-separating: anemic indirection **Splitting a 5-line method into three classes connected by interfaces nobody else implements adds navigation overhead without adding flexibility. Separation of concerns is about distinct responsibilities, not about minimizing the line count of any single class. If two pieces of logic always change together and are never reused independently, they may belong in the same place.

**Mistake 3: leaking a concern across a boundary **A repository method that returns a raw SQL`ResultSet`to the service layer has not actually separated persistence from business logic it has just moved the SQL-shaped data one hop further before the leak becomes visible. The boundary should return domain objects, not driver-specific types.

**Mistake 4: validation scattered across layers **Checking`amount > 0`in the controller, again in the service, and again in the repository duplicates the same concern three times with three chances to drift out of sync. Validation belongs in one place typically as close to the entry point as practical and downstream layers trust that input once validated.

**Mistake 5: business logic inside the controller **Calculating a discount or tax rate directly inside an HTTP handler couples a pure calculation to a specific transport mechanism. The same logic becomes unreachable from a CLI tool, a background job, or a test that doesn't want to spin up a web server.

---

## 8. Quick reference

1. Concern **A distinct area of responsibility a reason the code might need to change. Validation, business rules, persistence, presentation, and cross-cutting concerns like logging.
2. Symptom of mixing **A class imports libraries from unrelated domains (SQL driver + SMTP client + validation framework) and testing one piece requires mocking the others.
3. The fix **Extract each concern into its own class with a narrow interface. The orchestrator coordinates; it does not implement any concern itself.
4. Layered architecture **Presentation → application → domain → persistence → infrastructure. Each layer owns one concern, calls only the layer below.
5. Cross-cutting concerns**Logging, auth, caching handled via decorators, middleware, or aspects so the wrapped code stays unaware of them.
6. Balance**Separate distinct responsibilities, not every line of code. Things that always change together can stay together.
