# Coupling and Cohesion

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/coupling-and-cohesion

One of the easiest ways to recognize a poorly designed system is by observing how difficult it is to make changes.

You update a single class, and suddenly several other files need modifications. Fixing one bug unexpectedly breaks another feature. Understanding one module requires reading through multiple unrelated modules first.

These are often signs of **high coupling** and **low cohesion**.

Coupling and cohesion describe the quality of a design from two different perspectives.

- Coupling** measures how strongly different modules depend on each other.
- Cohesion** measures how closely related the responsibilities inside a single module are.

A good software design aims for **low coupling** and **high cohesion**. When modules are loosely connected and internally focused on a single responsibility, the system becomes easier to understand, maintain, test, and extend.

---

## 1. Understanding Coupling and Its Types

Coupling describes how much one module depends on another module.

Two modules are considered coupled when a change in one module forces a change in the other, or when understanding one module requires understanding the internals of another.

The tighter the coupling, the harder it becomes to modify, replace, or test modules independently. **In extreme cases**, modules become so interconnected that they effectively behave like a single large module rather than separate components.

---

### Note
A Simple Analogy
Imagine a stereo system.

In a tightly coupled design, the amplifier is permanently soldered to the speakers. If the amplifier breaks, replacing it requires replacing the speakers as well.

Upgrading one component forces changes to another.

In a loosely coupled design, the amplifier and speakers communicate through standard connectors. You can replace either component independently because neither one depends on the internal implementation of the other.

Software modules work best in the same way.

A module should know only what it needs to interact with another module, not how that module works internally.

---

### High Coupling

High coupling occurs when modules depend heavily on each other's implementation details.

A small change in one module creates a ripple effect across multiple modules. As the system grows, these dependencies make maintenance increasingly difficult.

**Example**

**javascript**

```javascript
public class OrderService {

    private final MySQLDatabase database = new MySQLDatabase();

    public void save(Order order) {
        database.insert(order);
    }
}
```

**python**

```python
class MySQLDatabase:
    def insert(self, order):
        print(f"Order inserted into MySQL: {order.get_id()}")


class Order:
    def __init__(self, order_id):
        self._id = order_id

    def get_id(self):
        return self._id


class OrderService:
    def __init__(self):
        self.database = MySQLDatabase()

    def save(self, order):
        self.database.insert(order)


if __name__ == "__main__":
    service = OrderService()
    order = Order("ORD-1001")
    service.save(order)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        Order order = new Order("ORD-1001");
        service.save(order);
    }
}

class MySQLDatabase {
    public void insert(Order order) {
        System.out.println("Order inserted into MySQL: " + order.getId());
    }
}

class Order {
    private final String id;

    public Order(String id) {
        this.id = id;
    }

    public String getId() {
        return id;
    }
}

class OrderService {

    private final MySQLDatabase database = new MySQLDatabase();

    public void save(Order order) {
        database.insert(order);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class Order {
public:
    explicit Order(const std::string& id) : id_(id) {}
    std::string getId() const { return id_; }

private:
    std::string id_;
};

class MySQLDatabase {
public:
    void insert(const Order& order) {
        std::cout << "Order inserted into MySQL: " << order.getId() << std::endl;
    }
};

class OrderService {
public:
    void save(const Order& order) {
        database_.insert(order);
    }

private:
    MySQLDatabase database_;
};

int main() {
    OrderService service;
    Order order("ORD-1001");
    service.save(order);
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
        OrderService service = new OrderService();
        Order order = new Order("ORD-1001");
        service.Save(order);
    }
}

class MySQLDatabase
{
    public void Insert(Order order)
    {
        Console.WriteLine("Order inserted into MySQL: " + order.GetId());
    }
}

class Order
{
    private readonly string id;

    public Order(string id)
    {
        this.id = id;
    }

    public string GetId()
    {
        return id;
    }
}

class OrderService
{
    private readonly MySQLDatabase database = new MySQLDatabase();

    public void Save(Order order)
    {
        database.Insert(order);
    }
}

```

**go**

```go
package main

import "fmt"

type MySQLDatabase struct{}

func (d *MySQLDatabase) Insert(order *Order) {
	fmt.Println("Order inserted into MySQL: " + order.GetID())
}

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderService struct {
	database *MySQLDatabase
}

func NewOrderService() *OrderService {
	return &OrderService{database: &MySQLDatabase{}}
}

func (s *OrderService) Save(order *Order) {
	s.database.Insert(order)
}

func main() {
	service := NewOrderService()
	order := NewOrder("ORD-1001")
	service.Save(order)
}

```

Here, `OrderService` is tightly coupled to `MySQLDatabase`.

If the database changes to PostgreSQL, MongoDB, or an external API, the service class must also change. The two modules are strongly connected.

---

### Low Coupling

Low coupling occurs when modules interact through abstractions rather than concrete implementations.

Each module depends only on a contract, making it easier to replace or modify individual components.

**Example**

**javascript**

```javascript
public interface OrderRepository {
    void save(Order order);
}

public class OrderService {

    private final OrderRepository repository;

    public OrderService(OrderRepository repository) {
        this.repository = repository;
    }

    public void save(Order order) {
        repository.save(order);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order):
        ...


class Order:
    def __init__(self, order_id):
        self._id = order_id

    def get_id(self):
        return self._id


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"Order saved to MySQL: {order.get_id()}")


class OrderService:
    def __init__(self, repository):
        self.repository = repository

    def save(self, order):
        self.repository.save(order)


if __name__ == "__main__":
    repository = MySQLOrderRepository()
    service = OrderService(repository)
    service.save(Order("ORD-2002"))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderRepository repository = new MySQLOrderRepository();
        OrderService service = new OrderService(repository);
        service.save(new Order("ORD-2002"));
    }
}

interface OrderRepository {
    void save(Order order);
}

class Order {
    private final String id;

    public Order(String id) {
        this.id = id;
    }

    public String getId() {
        return id;
    }
}

class MySQLOrderRepository implements OrderRepository {
    @Override
    public void save(Order order) {
        System.out.println("Order saved to MySQL: " + order.getId());
    }
}

class OrderService {

    private final OrderRepository repository;

    public OrderService(OrderRepository repository) {
        this.repository = repository;
    }

    public void save(Order order) {
        repository.save(order);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>

class Order {
public:
    explicit Order(const std::string& id) : id_(id) {}
    std::string getId() const { return id_; }

private:
    std::string id_;
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual void save(const Order& order) = 0;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(const Order& order) override {
        std::cout << "Order saved to MySQL: " << order.getId() << std::endl;
    }
};

class OrderService {
public:
    explicit OrderService(std::shared_ptr<OrderRepository> repository)
        : repository_(std::move(repository)) {}

    void save(const Order& order) {
        repository_->save(order);
    }

private:
    std::shared_ptr<OrderRepository> repository_;
};

int main() {
    auto repository = std::make_shared<MySQLOrderRepository>();
    OrderService service(repository);
    service.save(Order("ORD-2002"));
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
        OrderRepository repository = new MySQLOrderRepository();
        OrderService service = new OrderService(repository);
        service.Save(new Order("ORD-2002"));
    }
}

interface OrderRepository
{
    void Save(Order order);
}

class Order
{
    private readonly string id;

    public Order(string id)
    {
        this.id = id;
    }

    public string GetId()
    {
        return id;
    }
}

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved to MySQL: " + order.GetId());
    }
}

class OrderService
{
    private readonly OrderRepository repository;

    public OrderService(OrderRepository repository)
    {
        this.repository = repository;
    }

    public void Save(Order order)
    {
        repository.Save(order);
    }
}

```

**go**

```go
package main

import "fmt"

type OrderRepository interface {
	Save(order *Order)
}

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("Order saved to MySQL: " + order.GetID())
}

type OrderService struct {
	repository OrderRepository
}

func NewOrderService(repository OrderRepository) *OrderService {
	return &OrderService{repository: repository}
}

func (s *OrderService) Save(order *Order) {
	s.repository.Save(order)
}

func main() {
	var repository OrderRepository = &MySQLOrderRepository{}
	service := NewOrderService(repository)
	service.Save(NewOrder("ORD-2002"))
}

```

Now `OrderService` depends only on the `OrderRepository` interface.

The underlying implementation can change without affecting the service. This is an example of loose coupling.

---

## 2. Types of coupling

Not all coupling is equally damaging. These categories describe progressively less harmful forms of dependency.

---

## 3. Cohesion

While coupling focuses on the relationship between different modules, cohesion focuses on what is happening inside a single module.

Cohesion measures how closely related the responsibilities within a class, module, or component are.

A highly cohesive module has one clear purpose, and everything inside it exists to support that purpose. Every method, field, and piece of logic contributes directly to a single responsibility.

A low cohesive module, on the other hand, contains unrelated responsibilities that happen to be grouped together. Over time, it becomes a dumping ground for miscellaneous functionality, making it difficult to understand, maintain, and extend.

---

### A Simple Test for Cohesion

A practical way to evaluate cohesion is to describe a class in a single sentence. If you can explain its responsibility without using the word "and"**, the class is likely cohesive.

For example:

> This class processes customer payments.

This describes a single responsibility.

Now consider:

> This class processes payments and sends emails and generates reports and validates users.

The repeated use of "and" is a warning sign that the class is handling multiple responsibilities.

As responsibilities accumulate, cohesion decreases.

### 

## 4. The Swiss Army Knife Problem

**Imagine** a Swiss Army knife.

It contains a blade, scissors, a corkscrew, a file, and a can opener all packed into a single object. It can perform many tasks, but none of those tools are its primary responsibility. If you want a better blade, you often need to redesign the entire knife because everything is tightly packed together. This is similar to a low-cohesion class.

Now imagine a well-organized kitchen drawer. One tool is a knife. Another is a corkscrew. Another is a pair of scissors. Each tool has a single purpose and performs it well. You can replace or improve one tool without affecting the others. This is what high cohesion looks like in software design.

---

### High Cohesion

A highly cohesive class focuses on one responsibility. Everything inside the class contributes directly to that responsibility.

**Example**

**javascript**

```javascript
public class PlaceOrder {

    private final EmailValidator emailValidator = new EmailValidator();
    private final PricingEngine pricingEngine = new PricingEngine();
    private final OrderRepository orderRepository = new OrderRepository();
    private final NotificationService notificationService = new NotificationService();

    public void place(Order order) {

        if (!emailValidator.validate(order.getCustomerEmail())) {
            throw new IllegalArgumentException("Invalid email");
        }

        double finalPrice =
                pricingEngine.calculateFinalPrice(order.getPrice(), 10);

        order.setPrice(finalPrice);

        orderRepository.save(order);

        notificationService.sendConfirmation(
                order.getCustomerEmail());
    }
}

class EmailValidator {

    public boolean validate(String email) {
        return email != null && email.contains("@");
    }
}

class PricingEngine {

    public double calculateFinalPrice(
            double price,
            double discountPercentage) {

        return price - (price * discountPercentage / 100);
    }
}

class OrderRepository {

    public void save(Order order) {
        System.out.println("Order saved successfully");
    }
}

class NotificationService {

    public void sendConfirmation(String email) {
        System.out.println(
                "Confirmation email sent to " + email);
    }
}
```

**python**

```python
class Order:
    def __init__(self, customer_email, price):
        self.customer_email = customer_email
        self.price = price

    def get_customer_email(self):
        return self.customer_email

    def get_price(self):
        return self.price

    def set_price(self, price):
        self.price = price


class EmailValidator:
    def validate(self, email):
        return email is not None and "@" in email


class PricingEngine:
    def calculate_final_price(self, price, discount_percentage):
        return price - (price * discount_percentage / 100)


class OrderRepository:
    def save(self, order):
        print("Order saved successfully")


class NotificationService:
    def send_confirmation(self, email):
        print(f"Confirmation email sent to {email}")


class PlaceOrder:
    def __init__(self):
        self.email_validator = EmailValidator()
        self.pricing_engine = PricingEngine()
        self.order_repository = OrderRepository()
        self.notification_service = NotificationService()

    def place(self, order):
        if not self.email_validator.validate(order.get_customer_email()):
            raise ValueError("Invalid email")

        final_price = self.pricing_engine.calculate_final_price(order.get_price(), 10)
        order.set_price(final_price)

        self.order_repository.save(order)
        self.notification_service.send_confirmation(order.get_customer_email())


if __name__ == "__main__":
    order = Order("customer@example.com", 200.0)
    place_order = PlaceOrder()
    place_order.place(order)
    print(f"Final price charged: {order.get_price()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("customer@example.com", 200.0);
        PlaceOrder placeOrder = new PlaceOrder();
        placeOrder.place(order);
        System.out.println("Final price charged: " + order.getPrice());
    }
}

class Order {
    private String customerEmail;
    private double price;

    public Order(String customerEmail, double price) {
        this.customerEmail = customerEmail;
        this.price = price;
    }

    public String getCustomerEmail() {
        return customerEmail;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }
}

class PlaceOrder {

    private final EmailValidator emailValidator = new EmailValidator();
    private final PricingEngine pricingEngine = new PricingEngine();
    private final OrderRepository orderRepository = new OrderRepository();
    private final NotificationService notificationService = new NotificationService();

    public void place(Order order) {

        if (!emailValidator.validate(order.getCustomerEmail())) {
            throw new IllegalArgumentException("Invalid email");
        }

        double finalPrice =
                pricingEngine.calculateFinalPrice(order.getPrice(), 10);

        order.setPrice(finalPrice);

        orderRepository.save(order);

        notificationService.sendConfirmation(
                order.getCustomerEmail());
    }
}

class EmailValidator {

    public boolean validate(String email) {
        return email != null && email.contains("@");
    }
}

class PricingEngine {

    public double calculateFinalPrice(
            double price,
            double discountPercentage) {

        return price - (price * discountPercentage / 100);
    }
}

class OrderRepository {

    public void save(Order order) {
        System.out.println("Order saved successfully");
    }
}

class NotificationService {

    public void sendConfirmation(String email) {
        System.out.println(
                "Confirmation email sent to " + email);
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <stdexcept>

std::string formatDouble(double value) {
    for (int precision = 0; precision <= 17; ++precision) {
        std::ostringstream out;
        out << std::fixed << std::setprecision(precision) << value;
        if (std::stod(out.str()) == value) {
            std::string text = out.str();
            if (text.find('.') == std::string::npos) {
                text += ".0";
            }
            return text;
        }
    }
    std::ostringstream out;
    out << std::setprecision(17) << value;
    return out.str();
}

class Order {
public:
    Order(std::string customerEmail, double price)
        : customerEmail_(std::move(customerEmail)), price_(price) {}

    std::string getCustomerEmail() const { return customerEmail_; }
    double getPrice() const { return price_; }
    void setPrice(double price) { price_ = price; }

private:
    std::string customerEmail_;
    double price_;
};

class EmailValidator {
public:
    bool validate(const std::string& email) const {
        return !email.empty() && email.find('@') != std::string::npos;
    }
};

class PricingEngine {
public:
    double calculateFinalPrice(double price, double discountPercentage) const {
        return price - (price * discountPercentage / 100);
    }
};

class OrderRepository {
public:
    void save(const Order&) {
        std::cout << "Order saved successfully" << std::endl;
    }
};

class NotificationService {
public:
    void sendConfirmation(const std::string& email) {
        std::cout << "Confirmation email sent to " << email << std::endl;
    }
};

class PlaceOrder {
public:
    void place(Order& order) {
        if (!emailValidator_.validate(order.getCustomerEmail())) {
            throw std::invalid_argument("Invalid email");
        }

        double finalPrice = pricingEngine_.calculateFinalPrice(order.getPrice(), 10);
        order.setPrice(finalPrice);

        orderRepository_.save(order);
        notificationService_.sendConfirmation(order.getCustomerEmail());
    }

private:
    EmailValidator emailValidator_;
    PricingEngine pricingEngine_;
    OrderRepository orderRepository_;
    NotificationService notificationService_;
};

int main() {
    Order order("customer@example.com", 200.0);
    PlaceOrder placeOrder;
    placeOrder.place(order);
    std::cout << "Final price charged: " << formatDouble(order.getPrice()) << std::endl;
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
        Order order = new Order("customer@example.com", 200.0);
        PlaceOrder placeOrder = new PlaceOrder();
        placeOrder.Place(order);
        Console.WriteLine("Final price charged: " + FormatDouble(order.GetPrice()));
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E"))
        {
            text += ".0";
        }
        return text;
    }
}

class Order
{
    private string customerEmail;
    private double price;

    public Order(string customerEmail, double price)
    {
        this.customerEmail = customerEmail;
        this.price = price;
    }

    public string GetCustomerEmail()
    {
        return customerEmail;
    }

    public double GetPrice()
    {
        return price;
    }

    public void SetPrice(double price)
    {
        this.price = price;
    }
}

class PlaceOrder
{
    private readonly EmailValidator emailValidator = new EmailValidator();
    private readonly PricingEngine pricingEngine = new PricingEngine();
    private readonly OrderRepository orderRepository = new OrderRepository();
    private readonly NotificationService notificationService = new NotificationService();

    public void Place(Order order)
    {
        if (!emailValidator.Validate(order.GetCustomerEmail()))
        {
            throw new ArgumentException("Invalid email");
        }

        double finalPrice = pricingEngine.CalculateFinalPrice(order.GetPrice(), 10);

        order.SetPrice(finalPrice);

        orderRepository.Save(order);

        notificationService.SendConfirmation(order.GetCustomerEmail());
    }
}

class EmailValidator
{
    public bool Validate(string email)
    {
        return email != null && email.Contains("@");
    }
}

class PricingEngine
{
    public double CalculateFinalPrice(double price, double discountPercentage)
    {
        return price - (price * discountPercentage / 100);
    }
}

class OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved successfully");
    }
}

class NotificationService
{
    public void SendConfirmation(string email)
    {
        Console.WriteLine("Confirmation email sent to " + email);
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

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Order struct {
	customerEmail string
	price         float64
}

func NewOrder(customerEmail string, price float64) *Order {
	return &Order{customerEmail: customerEmail, price: price}
}

func (o *Order) GetCustomerEmail() string {
	return o.customerEmail
}

func (o *Order) GetPrice() float64 {
	return o.price
}

func (o *Order) SetPrice(price float64) {
	o.price = price
}

type PlaceOrder struct {
	emailValidator      *EmailValidator
	pricingEngine       *PricingEngine
	orderRepository     *OrderRepository
	notificationService *NotificationService
}

func NewPlaceOrder() *PlaceOrder {
	return &PlaceOrder{
		emailValidator:      &EmailValidator{},
		pricingEngine:       &PricingEngine{},
		orderRepository:     &OrderRepository{},
		notificationService: &NotificationService{},
	}
}

func (p *PlaceOrder) Place(order *Order) error {
	if !p.emailValidator.Validate(order.GetCustomerEmail()) {
		return errors.New("Invalid email")
	}

	finalPrice := p.pricingEngine.CalculateFinalPrice(order.GetPrice(), 10)

	order.SetPrice(finalPrice)

	p.orderRepository.Save(order)

	p.notificationService.SendConfirmation(order.GetCustomerEmail())
	return nil
}

type EmailValidator struct{}

func (v *EmailValidator) Validate(email string) bool {
	return email != "" && strings.Contains(email, "@")
}

type PricingEngine struct{}

func (e *PricingEngine) CalculateFinalPrice(price float64, discountPercentage float64) float64 {
	return price - (price * discountPercentage / 100)
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("Order saved successfully")
}

type NotificationService struct{}

func (n *NotificationService) SendConfirmation(email string) {
	fmt.Println("Confirmation email sent to " + email)
}

func main() {
	order := NewOrder("customer@example.com", 200.0)
	placeOrder := NewPlaceOrder()
	if err := placeOrder.Place(order); err != nil {
		fmt.Println(err)
		return
	}
	fmt.Println("Final price charged: " + formatDouble(order.GetPrice()))
}

```

The responsibility of this class is clear:

> Validate orders.

Every method and piece of logic supports that single purpose. This is high cohesion.

---

### Low Cohesion

A low-cohesion class mixes unrelated responsibilities together.

**Example**

**javascript**

```javascript
public class OrderManager {

    // Validation Logic
    public boolean validateEmail(String email) {
        return email != null && email.contains("@");
    }

    // Pricing Logic
    public double calculateDiscount(double price) {
        return price * 0.10; // 10% discount
    }

    // Persistence Logic
    public void saveToDatabase(Order order) {
        System.out.println("Saving order to database...");
    }

    // Messaging Logic
    public void sendNotification(String message) {
        System.out.println("Sending notification: " + message);
    }
}
```

**python**

```python
class Order:
    # placeholder representing an order to persist
    pass


class OrderManager:
    # Validation Logic
    def validate_email(self, email):
        return email is not None and "@" in email

    # Pricing Logic
    def calculate_discount(self, price):
        return price * 0.10  # 10% discount

    # Persistence Logic
    def save_to_database(self, order):
        print("Saving order to database...")

    # Messaging Logic
    def send_notification(self, message):
        print(f"Sending notification: {message}")


if __name__ == "__main__":
    manager = OrderManager()

    is_valid = manager.validate_email("customer@example.com")
    discount = manager.calculate_discount(200.0)

    print(f"Email valid: {str(is_valid).lower()}")
    print(f"Discount: {discount}")

    manager.save_to_database(Order())
    manager.send_notification("Your order has been placed")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderManager manager = new OrderManager();

        boolean isValid = manager.validateEmail("customer@example.com");
        double discount = manager.calculateDiscount(200.0);

        System.out.println("Email valid: " + isValid);
        System.out.println("Discount: " + discount);

        manager.saveToDatabase(new Order());
        manager.sendNotification("Your order has been placed");
    }
}

class Order {
    // placeholder class representing an order to persist
}

class OrderManager {

    // Validation Logic
    public boolean validateEmail(String email) {
        return email != null && email.contains("@");
    }

    // Pricing Logic
    public double calculateDiscount(double price) {
        return price * 0.10; // 10% discount
    }

    // Persistence Logic
    public void saveToDatabase(Order order) {
        System.out.println("Saving order to database...");
    }

    // Messaging Logic
    public void sendNotification(String message) {
        System.out.println("Sending notification: " + message);
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

std::string formatDouble(double value) {
    for (int precision = 0; precision <= 17; ++precision) {
        std::ostringstream out;
        out << std::fixed << std::setprecision(precision) << value;
        if (std::stod(out.str()) == value) {
            std::string text = out.str();
            if (text.find('.') == std::string::npos) {
                text += ".0";
            }
            return text;
        }
    }
    std::ostringstream out;
    out << std::setprecision(17) << value;
    return out.str();
}

class Order {
    // placeholder representing an order to persist
};

class OrderManager {
public:
    // Validation Logic
    bool validateEmail(const std::string& email) const {
        return !email.empty() && email.find('@') != std::string::npos;
    }

    // Pricing Logic
    double calculateDiscount(double price) const {
        return price * 0.10; // 10% discount
    }

    // Persistence Logic
    void saveToDatabase(const Order&) {
        std::cout << "Saving order to database..." << std::endl;
    }

    // Messaging Logic
    void sendNotification(const std::string& message) {
        std::cout << "Sending notification: " << message << std::endl;
    }
};

int main() {
    OrderManager manager;

    bool isValid = manager.validateEmail("customer@example.com");
    double discount = manager.calculateDiscount(200.0);

    std::cout << "Email valid: " << (isValid ? "true" : "false") << std::endl;
    std::cout << "Discount: " << formatDouble(discount) << std::endl;

    manager.saveToDatabase(Order());
    manager.sendNotification("Your order has been placed");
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
        OrderManager manager = new OrderManager();

        bool isValid = manager.ValidateEmail("customer@example.com");
        double discount = manager.CalculateDiscount(200.0);

        Console.WriteLine("Email valid: " + (isValid ? "true" : "false"));
        Console.WriteLine("Discount: " + FormatDouble(discount));

        manager.SaveToDatabase(new Order());
        manager.SendNotification("Your order has been placed");
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E"))
        {
            text += ".0";
        }
        return text;
    }
}

class Order
{
}

class OrderManager
{
    public bool ValidateEmail(string email)
    {
        return email != null && email.Contains("@");
    }

    public double CalculateDiscount(double price)
    {
        return price * 0.10;
    }

    public void SaveToDatabase(Order order)
    {
        Console.WriteLine("Saving order to database...");
    }

    public void SendNotification(string message)
    {
        Console.WriteLine("Sending notification: " + message);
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

type Order struct{}

type OrderManager struct{}

func (m *OrderManager) ValidateEmail(email string) bool {
	return email != "" && strings.Contains(email, "@")
}

func (m *OrderManager) CalculateDiscount(price float64) float64 {
	return price * 0.10
}

func (m *OrderManager) SaveToDatabase(order *Order) {
	fmt.Println("Saving order to database...")
}

func (m *OrderManager) SendNotification(message string) {
	fmt.Println("Sending notification: " + message)
}

func main() {
	manager := &OrderManager{}

	isValid := manager.ValidateEmail("customer@example.com")
	discount := manager.CalculateDiscount(200.0)

	fmt.Println("Email valid: " + strconv.FormatBool(isValid))
	fmt.Println("Discount: " + formatDouble(discount))

	manager.SaveToDatabase(&Order{})
	manager.SendNotification("Your order has been placed")
}

```

What does this class do? A reasonable answer might be:

> This class validates orders and sends emails and formats prices and generates reports.

The class has multiple responsibilities. Its purpose is unclear. This is low cohesion.

---

## 5. Before: High Coupling, Low Cohesion

A bad design often suffers from both problems at the same time.

- High Coupling:** The class depends directly on concrete implementations.
- Low Cohesion:** The class performs multiple unrelated responsibilities.

**javascript**

```javascript
class OrderProcessor {



    private MySQLDatabase db;

    private SmtpEmailClient emailClient;



    public void process(String email, double amount) {



        // Validation

        if (!email.contains("@")) {

            throw new RuntimeException("Invalid Email");

        }



        // Pricing

        double total = amount * 1.08;



        // Save Order

        db.save(total);



        // Send Email

        emailClient.send(email, "Order Placed");

    }

}

```

**python**

```python
class MySQLDatabase:
    def save(self, total):
        print(f"Saved order total to MySQL: {total}")


class SmtpEmailClient:
    def send(self, email, message):
        print(f"Emailing {email}: {message}")


class OrderProcessor:
    def __init__(self):
        self.db = MySQLDatabase()
        self.email_client = SmtpEmailClient()

    def process(self, email, amount):
        # Validation
        if "@" not in email:
            raise RuntimeError("Invalid Email")

        # Pricing
        total = amount * 1.08

        # Save Order
        self.db.save(total)

        # Send Email
        self.email_client.send(email, "Order Placed")


if __name__ == "__main__":
    processor = OrderProcessor()
    processor.process("customer@example.com", 100.0)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderProcessor processor = new OrderProcessor();
        processor.process("customer@example.com", 100.0);
    }
}

class MySQLDatabase {
    void save(double total) {
        System.out.println("Saved order total to MySQL: " + total);
    }
}

class SmtpEmailClient {
    void send(String email, String message) {
        System.out.println("Emailing " + email + ": " + message);
    }
}

class OrderProcessor {

    private MySQLDatabase db = new MySQLDatabase();

    private SmtpEmailClient emailClient = new SmtpEmailClient();

    public void process(String email, double amount) {

        // Validation
        if (!email.contains("@")) {
            throw new RuntimeException("Invalid Email");
        }

        // Pricing
        double total = amount * 1.08;

        // Save Order
        db.save(total);

        // Send Email
        emailClient.send(email, "Order Placed");
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <stdexcept>

std::string formatDouble(double value) {
    for (int precision = 0; precision <= 17; ++precision) {
        std::ostringstream out;
        out << std::fixed << std::setprecision(precision) << value;
        if (std::stod(out.str()) == value) {
            std::string text = out.str();
            if (text.find('.') == std::string::npos) {
                text += ".0";
            }
            return text;
        }
    }
    std::ostringstream out;
    out << std::setprecision(17) << value;
    return out.str();
}

class MySQLDatabase {
public:
    void save(double total) {
        std::cout << "Saved order total to MySQL: " << formatDouble(total) << std::endl;
    }
};

class SmtpEmailClient {
public:
    void send(const std::string& email, const std::string& message) {
        std::cout << "Emailing " << email << ": " << message << std::endl;
    }
};

class OrderProcessor {
public:
    void process(const std::string& email, double amount) {
        // Validation
        if (email.find('@') == std::string::npos) {
            throw std::runtime_error("Invalid Email");
        }

        // Pricing
        double total = amount * 1.08;

        // Save Order
        db_.save(total);

        // Send Email
        emailClient_.send(email, "Order Placed");
    }

private:
    MySQLDatabase db_;
    SmtpEmailClient emailClient_;
};

int main() {
    OrderProcessor processor;
    processor.process("customer@example.com", 100.0);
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
        OrderProcessor processor = new OrderProcessor();
        processor.Process("customer@example.com", 100.0);
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E"))
        {
            text += ".0";
        }
        return text;
    }
}

class MySQLDatabase
{
    public void Save(double total)
    {
        Console.WriteLine("Saved order total to MySQL: " + Program.FormatDouble(total));
    }
}

class SmtpEmailClient
{
    public void Send(string email, string message)
    {
        Console.WriteLine("Emailing " + email + ": " + message);
    }
}

class OrderProcessor
{
    private MySQLDatabase db = new MySQLDatabase();

    private SmtpEmailClient emailClient = new SmtpEmailClient();

    public void Process(string email, double amount)
    {
        if (!email.Contains("@"))
        {
            throw new Exception("Invalid Email");
        }

        double total = amount * 1.08;

        db.Save(total);

        emailClient.Send(email, "Order Placed");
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

type MySQLDatabase struct{}

func (d *MySQLDatabase) Save(total float64) {
	fmt.Println("Saved order total to MySQL: " + formatDouble(total))
}

type SmtpEmailClient struct{}

func (c *SmtpEmailClient) Send(email string, message string) {
	fmt.Println("Emailing " + email + ": " + message)
}

type OrderProcessor struct {
	db          *MySQLDatabase
	emailClient *SmtpEmailClient
}

func NewOrderProcessor() *OrderProcessor {
	return &OrderProcessor{db: &MySQLDatabase{}, emailClient: &SmtpEmailClient{}}
}

func (p *OrderProcessor) Process(email string, amount float64) {
	if !strings.Contains(email, "@") {
		panic("Invalid Email")
	}

	total := amount * 1.08

	p.db.Save(total)

	p.emailClient.Send(email, "Order Placed")
}

func main() {
	processor := NewOrderProcessor()
	processor.Process("customer@example.com", 100.0)
}

```

**Problems**

- Validates email
- Calculates price
- Saves data
- Sends notifications

Too many responsibilities → **Low Cohesion, **Depends directly on MySQL and SMTP → High Coupling**

---

## 6. After: Low Coupling, High Cohesion

Split responsibilities into dedicated classes and depend on abstractions.

**javascript**

```javascript
class EmailValidator {
    void validate(String email) {
        if (!email.contains("@")) {
            throw new RuntimeException("Invalid Email");
        }
    }
}

class PricingEngine {
    double calculate(double amount) {
        return amount * 1.08;
    }
}

interface OrderRepository {
    void save(double total);
}

interface Notifier {
    void send(String email, String message);
}
class OrderService {

    private EmailValidator validator;
    private PricingEngine pricing;
    private OrderRepository repository;
    private Notifier notifier;

    void process(String email, double amount) {

        validator.validate(email);

        double total = pricing.calculate(amount);

        repository.save(total);

        notifier.send(email, "Order Placed");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class EmailValidator:
    def validate(self, email):
        if "@" not in email:
            raise RuntimeError("Invalid Email")


class PricingEngine:
    def calculate(self, amount):
        return amount * 1.08


class OrderRepository(ABC):
    @abstractmethod
    def save(self, total):
        ...


class Notifier(ABC):
    @abstractmethod
    def send(self, email, message):
        ...


class MySQLOrderRepository(OrderRepository):
    def save(self, total):
        print(f"Saved order total: {total}")


class EmailNotifier(Notifier):
    def send(self, email, message):
        print(f"Emailing {email}: {message}")


class OrderService:
    def __init__(self, validator, pricing, repository, notifier):
        self.validator = validator
        self.pricing = pricing
        self.repository = repository
        self.notifier = notifier

    def process(self, email, amount):
        self.validator.validate(email)

        total = self.pricing.calculate(amount)

        self.repository.save(total)

        self.notifier.send(email, "Order Placed")


if __name__ == "__main__":
    service = OrderService(
        EmailValidator(),
        PricingEngine(),
        MySQLOrderRepository(),
        EmailNotifier(),
    )

    service.process("customer@example.com", 100.0)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(
                new EmailValidator(),
                new PricingEngine(),
                new MySQLOrderRepository(),
                new EmailNotifier());

        service.process("customer@example.com", 100.0);
    }
}

class EmailValidator {
    void validate(String email) {
        if (!email.contains("@")) {
            throw new RuntimeException("Invalid Email");
        }
    }
}

class PricingEngine {
    double calculate(double amount) {
        return amount * 1.08;
    }
}

interface OrderRepository {
    void save(double total);
}

interface Notifier {
    void send(String email, String message);
}

class MySQLOrderRepository implements OrderRepository {
    public void save(double total) {
        System.out.println("Saved order total: " + total);
    }
}

class EmailNotifier implements Notifier {
    public void send(String email, String message) {
        System.out.println("Emailing " + email + ": " + message);
    }
}

class OrderService {

    private EmailValidator validator;
    private PricingEngine pricing;
    private OrderRepository repository;
    private Notifier notifier;

    OrderService(EmailValidator validator, PricingEngine pricing,
                 OrderRepository repository, Notifier notifier) {
        this.validator = validator;
        this.pricing = pricing;
        this.repository = repository;
        this.notifier = notifier;
    }

    void process(String email, double amount) {

        validator.validate(email);

        double total = pricing.calculate(amount);

        repository.save(total);

        notifier.send(email, "Order Placed");
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <memory>
#include <string>
#include <stdexcept>

std::string formatDouble(double value) {
    for (int precision = 0; precision <= 17; ++precision) {
        std::ostringstream out;
        out << std::fixed << std::setprecision(precision) << value;
        if (std::stod(out.str()) == value) {
            std::string text = out.str();
            if (text.find('.') == std::string::npos) {
                text += ".0";
            }
            return text;
        }
    }
    std::ostringstream out;
    out << std::setprecision(17) << value;
    return out.str();
}

class EmailValidator {
public:
    void validate(const std::string& email) const {
        if (email.find('@') == std::string::npos) {
            throw std::runtime_error("Invalid Email");
        }
    }
};

class PricingEngine {
public:
    double calculate(double amount) const {
        return amount * 1.08;
    }
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual void save(double total) = 0;
};

class Notifier {
public:
    virtual ~Notifier() = default;
    virtual void send(const std::string& email, const std::string& message) = 0;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(double total) override {
        std::cout << "Saved order total: " << formatDouble(total) << std::endl;
    }
};

class EmailNotifier : public Notifier {
public:
    void send(const std::string& email, const std::string& message) override {
        std::cout << "Emailing " << email << ": " << message << std::endl;
    }
};

class OrderService {
public:
    OrderService(EmailValidator validator, PricingEngine pricing,
                 std::shared_ptr<OrderRepository> repository,
                 std::shared_ptr<Notifier> notifier)
        : validator_(validator), pricing_(pricing),
          repository_(std::move(repository)), notifier_(std::move(notifier)) {}

    void process(const std::string& email, double amount) {
        validator_.validate(email);

        double total = pricing_.calculate(amount);

        repository_->save(total);

        notifier_->send(email, "Order Placed");
    }

private:
    EmailValidator validator_;
    PricingEngine pricing_;
    std::shared_ptr<OrderRepository> repository_;
    std::shared_ptr<Notifier> notifier_;
};

int main() {
    OrderService service(
        EmailValidator(),
        PricingEngine(),
        std::make_shared<MySQLOrderRepository>(),
        std::make_shared<EmailNotifier>());

    service.process("customer@example.com", 100.0);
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
        OrderService service = new OrderService(
            new EmailValidator(),
            new PricingEngine(),
            new MySQLOrderRepository(),
            new EmailNotifier());

        service.Process("customer@example.com", 100.0);
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E"))
        {
            text += ".0";
        }
        return text;
    }
}

class EmailValidator
{
    public void Validate(string email)
    {
        if (!email.Contains("@"))
        {
            throw new Exception("Invalid Email");
        }
    }
}

class PricingEngine
{
    public double Calculate(double amount)
    {
        return amount * 1.08;
    }
}

interface OrderRepository
{
    void Save(double total);
}

interface Notifier
{
    void Send(string email, string message);
}

class MySQLOrderRepository : OrderRepository
{
    public void Save(double total)
    {
        Console.WriteLine("Saved order total: " + Program.FormatDouble(total));
    }
}

class EmailNotifier : Notifier
{
    public void Send(string email, string message)
    {
        Console.WriteLine("Emailing " + email + ": " + message);
    }
}

class OrderService
{
    private EmailValidator validator;
    private PricingEngine pricing;
    private OrderRepository repository;
    private Notifier notifier;

    public OrderService(EmailValidator validator, PricingEngine pricing,
                        OrderRepository repository, Notifier notifier)
    {
        this.validator = validator;
        this.pricing = pricing;
        this.repository = repository;
        this.notifier = notifier;
    }

    public void Process(string email, double amount)
    {
        validator.Validate(email);

        double total = pricing.Calculate(amount);

        repository.Save(total);

        notifier.Send(email, "Order Placed");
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

type EmailValidator struct{}

func (v *EmailValidator) Validate(email string) {
	if !strings.Contains(email, "@") {
		panic("Invalid Email")
	}
}

type PricingEngine struct{}

func (p *PricingEngine) Calculate(amount float64) float64 {
	return amount * 1.08
}

type OrderRepository interface {
	Save(total float64)
}

type Notifier interface {
	Send(email string, message string)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(total float64) {
	fmt.Println("Saved order total: " + formatDouble(total))
}

type EmailNotifier struct{}

func (n *EmailNotifier) Send(email string, message string) {
	fmt.Println("Emailing " + email + ": " + message)
}

type OrderService struct {
	validator  *EmailValidator
	pricing    *PricingEngine
	repository OrderRepository
	notifier   Notifier
}

func NewOrderService(validator *EmailValidator, pricing *PricingEngine,
	repository OrderRepository, notifier Notifier) *OrderService {
	return &OrderService{
		validator:  validator,
		pricing:    pricing,
		repository: repository,
		notifier:   notifier,
	}
}

func (s *OrderService) Process(email string, amount float64) {
	s.validator.Validate(email)

	total := s.pricing.Calculate(amount)

	s.repository.Save(total)

	s.notifier.Send(email, "Order Placed")
}

func main() {
	service := NewOrderService(
		&EmailValidator{},
		&PricingEngine{},
		&MySQLOrderRepository{},
		&EmailNotifier{})

	service.Process("customer@example.com", 100.0)
}

```

High cohesion means that a class has a single, well-defined responsibility.

In our example, `EmailValidator` is responsible only for validating emails, `PricingEngine` handles only price calculations, and `OrderService` coordinates the overall order placement workflow. Since each class focuses on one specific task, the code becomes easier to understand, maintain, test, and modify.

Low coupling means that classes are not tightly dependent on specific implementations. Instead, they rely on abstractions such as `OrderRepository` and `Notifier`.

This allows implementations to be replaced without affecting the business logic. For example, you can switch from MySQL to PostgreSQL or replace email notifications with SMS notifications without making changes to `OrderService`. This improves flexibility, extensibility, and testability.

> A simple rule to remember is: **High Cohesion means one class should have one clear responsibility, while Low Coupling means classes should depend on abstractions rather than concrete implementations.** Together, high cohesion and low coupling lead to clean, maintainable, and scalable software designs.

---

## 7. How Coupling and Cohesion Are Related

Coupling and cohesion are two sides of the same design goal.

A class with **low cohesion** usually performs multiple responsibilities. Because it does many things, it needs many dependencies, which naturally increases coupling.

Similarly, a class with **high cohesion** focuses on a single responsibility. Since it only does one thing, it needs fewer dependencies, which naturally reduces coupling.

In practice, improving one often improves the other.

#### Low Cohesion Leads to High Coupling

**javascript**

```javascript
public class OrderManager {

    private final PricingEngine pricing;
    private final MySQLDatabase database;
    private final EmailService emailService;

    public OrderManager(
            PricingEngine pricing,
            MySQLDatabase database,
            EmailService emailService) {

        this.pricing = pricing;
        this.database = database;
        this.emailService = emailService;
    }

    public void processOrder(Order order) {

        pricing.calculate(order);

        database.save(order);

        emailService.send(order);
    }
}
```

**python**

```python
class PricingEngine:
    def calculate(self, order):
        return order.get_amount() * 1.08


class MySQLDatabase:
    def save(self, order):
        print("Order saved to MySQL")


class EmailService:
    def send(self, order):
        print("Confirmation email sent")


class Order:
    def __init__(self, amount):
        self.amount = amount

    def get_amount(self):
        return self.amount


class OrderManager:
    def __init__(self, pricing, database, email_service):
        self.pricing = pricing
        self.database = database
        self.email_service = email_service

    def process_order(self, order):
        self.pricing.calculate(order)
        self.database.save(order)
        self.email_service.send(order)


if __name__ == "__main__":
    manager = OrderManager(PricingEngine(), MySQLDatabase(), EmailService())
    manager.process_order(Order(150.0))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderManager manager = new OrderManager(
                new PricingEngine(), new MySQLDatabase(), new EmailService());

        manager.processOrder(new Order(150.0));
    }
}

class PricingEngine {
    double calculate(Order order) {
        return order.getAmount() * 1.08;
    }
}

class MySQLDatabase {
    void save(Order order) {
        System.out.println("Order saved to MySQL");
    }
}

class EmailService {
    void send(Order order) {
        System.out.println("Confirmation email sent");
    }
}

class Order {
    private double amount;

    Order(double amount) {
        this.amount = amount;
    }

    double getAmount() {
        return amount;
    }
}

class OrderManager {

    private final PricingEngine pricing;
    private final MySQLDatabase database;
    private final EmailService emailService;

    public OrderManager(
            PricingEngine pricing,
            MySQLDatabase database,
            EmailService emailService) {

        this.pricing = pricing;
        this.database = database;
        this.emailService = emailService;
    }

    public void processOrder(Order order) {

        pricing.calculate(order);

        database.save(order);

        emailService.send(order);
    }
}

```

**cpp**

```cpp
#include <iostream>

class Order {
public:
    explicit Order(double amount) : amount_(amount) {}
    double getAmount() const { return amount_; }

private:
    double amount_;
};

class PricingEngine {
public:
    double calculate(const Order& order) const {
        return order.getAmount() * 1.08;
    }
};

class MySQLDatabase {
public:
    void save(const Order&) {
        std::cout << "Order saved to MySQL" << std::endl;
    }
};

class EmailService {
public:
    void send(const Order&) {
        std::cout << "Confirmation email sent" << std::endl;
    }
};

class OrderManager {
public:
    OrderManager(PricingEngine pricing, MySQLDatabase database, EmailService emailService)
        : pricing_(pricing), database_(database), emailService_(emailService) {}

    void processOrder(const Order& order) {
        pricing_.calculate(order);
        database_.save(order);
        emailService_.send(order);
    }

private:
    PricingEngine pricing_;
    MySQLDatabase database_;
    EmailService emailService_;
};

int main() {
    OrderManager manager(PricingEngine{}, MySQLDatabase{}, EmailService{});
    manager.processOrder(Order(150.0));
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
        OrderManager manager = new OrderManager(
            new PricingEngine(), new MySQLDatabase(), new EmailService());

        manager.ProcessOrder(new Order(150.0));
    }
}

class PricingEngine
{
    public double Calculate(Order order)
    {
        return order.GetAmount() * 1.08;
    }
}

class MySQLDatabase
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved to MySQL");
    }
}

class EmailService
{
    public void Send(Order order)
    {
        Console.WriteLine("Confirmation email sent");
    }
}

class Order
{
    private double amount;

    public Order(double amount)
    {
        this.amount = amount;
    }

    public double GetAmount()
    {
        return amount;
    }
}

class OrderManager
{
    private readonly PricingEngine pricing;
    private readonly MySQLDatabase database;
    private readonly EmailService emailService;

    public OrderManager(
        PricingEngine pricing,
        MySQLDatabase database,
        EmailService emailService)
    {
        this.pricing = pricing;
        this.database = database;
        this.emailService = emailService;
    }

    public void ProcessOrder(Order order)
    {
        pricing.Calculate(order);

        database.Save(order);

        emailService.Send(order);
    }
}

```

**go**

```go
package main

import "fmt"

type PricingEngine struct{}

func (p *PricingEngine) Calculate(order *Order) float64 {
	return order.GetAmount() * 1.08
}

type MySQLDatabase struct{}

func (d *MySQLDatabase) Save(order *Order) {
	fmt.Println("Order saved to MySQL")
}

type EmailService struct{}

func (e *EmailService) Send(order *Order) {
	fmt.Println("Confirmation email sent")
}

type Order struct {
	amount float64
}

func NewOrder(amount float64) *Order {
	return &Order{amount: amount}
}

func (o *Order) GetAmount() float64 {
	return o.amount
}

type OrderManager struct {
	pricing      *PricingEngine
	database     *MySQLDatabase
	emailService *EmailService
}

func NewOrderManager(pricing *PricingEngine, database *MySQLDatabase, emailService *EmailService) *OrderManager {
	return &OrderManager{pricing: pricing, database: database, emailService: emailService}
}

func (m *OrderManager) ProcessOrder(order *Order) {
	m.pricing.Calculate(order)

	m.database.Save(order)

	m.emailService.Send(order)
}

func main() {
	manager := NewOrderManager(&PricingEngine{}, &MySQLDatabase{}, &EmailService{})

	manager.ProcessOrder(NewOrder(150.0))
}

```

This class handles pricing, persistence, and notifications. Because it performs multiple jobs, it depends on multiple external systems.

**More responsibilities → More dependencies → Higher coupling.**

---

#### High Cohesion Enables Low Coupling

**javascript**

```javascript
public class PricingService {

    public double calculate(Order order) {
        return order.getAmount() * 1.08;
    }
}
```

**python**

```python
class Order:
    def __init__(self, amount):
        self.amount = amount

    def get_amount(self):
        return self.amount


class PricingService:
    def calculate(self, order):
        return order.get_amount() * 1.08


if __name__ == "__main__":
    service = PricingService()
    order = Order(100.0)
    print(f"Final price: {service.calculate(order)}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PricingService service = new PricingService();
        Order order = new Order(100.0);
        System.out.println("Final price: " + service.calculate(order));
    }
}

class Order {
    private double amount;

    Order(double amount) {
        this.amount = amount;
    }

    double getAmount() {
        return amount;
    }
}

class PricingService {

    public double calculate(Order order) {
        return order.getAmount() * 1.08;
    }
}

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

std::string formatDouble(double value) {
    for (int precision = 0; precision <= 17; ++precision) {
        std::ostringstream out;
        out << std::fixed << std::setprecision(precision) << value;
        if (std::stod(out.str()) == value) {
            std::string text = out.str();
            if (text.find('.') == std::string::npos) {
                text += ".0";
            }
            return text;
        }
    }
    std::ostringstream out;
    out << std::setprecision(17) << value;
    return out.str();
}

class Order {
public:
    explicit Order(double amount) : amount_(amount) {}
    double getAmount() const { return amount_; }

private:
    double amount_;
};

class PricingService {
public:
    double calculate(const Order& order) const {
        return order.getAmount() * 1.08;
    }
};

int main() {
    PricingService service;
    Order order(100.0);
    std::cout << "Final price: " << formatDouble(service.calculate(order)) << std::endl;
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
        PricingService service = new PricingService();
        Order order = new Order(100.0);
        Console.WriteLine("Final price: " + FormatDouble(service.Calculate(order)));
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (!text.Contains(".") && !text.Contains("E"))
        {
            text += ".0";
        }
        return text;
    }
}

class Order
{
    private double amount;

    public Order(double amount)
    {
        this.amount = amount;
    }

    public double GetAmount()
    {
        return amount;
    }
}

class PricingService
{
    public double Calculate(Order order)
    {
        return order.GetAmount() * 1.08;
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

type Order struct {
	amount float64
}

func NewOrder(amount float64) *Order {
	return &Order{amount: amount}
}

func (o *Order) GetAmount() float64 {
	return o.amount
}

type PricingService struct{}

func (s *PricingService) Calculate(order *Order) float64 {
	return order.GetAmount() * 1.08
}

func main() {
	service := &PricingService{}
	order := NewOrder(100.0)
	fmt.Println("Final price: " + formatDouble(service.Calculate(order)))
}

```

This class has only one responsibility: pricing.

It only needs pricing-related logic and no database or email dependencies.

**One responsibility → Fewer dependencies → Lower coupling.**

---

## 8. Practical Techniques to Improve Cohesion and Coupling

- Depend on interfaces, not concrete classes: **Use interfaces like `OrderRepository` instead of directly using `MySQLDatabase`. This makes it easy to swap implementations later.
- Pass only the data you need: **If a method needs only an email address, pass the email instead of the entire `User` object.
- Give each class one responsibility: **A class should do one job and do it well. If you describe its purpose using "and", it may need to be split.
- Use Dependency Injection: **Pass dependencies through constructors instead of creating them with `new` inside the class.
- Keep dependencies minimal: **If a class depends on many other classes, it may be too tightly coupled. Try to reduce unnecessary dependencies.
- Prefer composition over large utility classes: **Break large classes into smaller focused classes that work together.
- Hide implementation details: **Expose only what other classes need to know. Keep internal logic private.
- Review imports regularly: **Too many imports can indicate that a class is taking on too many responsibilities.
- Write small, focused methods: **Each method should perform a single task, making the class easier to understand and maintain.
- Program for change: **Design classes so that future changes require minimal modifications to existing code.

---

## 9. Common Mistakes

- Creating many small but tightly coupled classes: **Splitting a large class into smaller classes is not enough. If those classes depend heavily on each other, the system remains difficult to maintain.
- Passing entire objects when only a few fields are needed: **If a method only needs `orderAmount`, pass that value instead of the whole `Order` object. This reduces unnecessary dependencies.
- Confusing package structure with cohesion: **Putting classes in the same package does not make them cohesive. Cohesion depends on responsibilities, not folder structure.
- Adding unnecessary interfaces and abstractions: **Don't create interfaces just for the sake of following patterns. Create abstractions only when you need multiple implementations or future flexibility.

---

## 10. Quick Reference

1. Coupling: **Coupling measures how much one class depends on another. Lower coupling is better because changes in one class have less impact on others.
2. Cohesion: **Cohesion measures how closely related the responsibilities inside a class are. Higher cohesion is better because the class has a clear and focused purpose.
3. Relationship Between Them: **High cohesion often leads to low coupling. Classes with clear responsibilities usually have fewer dependencies on other classes.
4. Depend on Abstractions: **Use interfaces instead of concrete implementations whenever possible. This is one of the most effective ways to reduce coupling.
5. Pass Only What Is Needed: **Pass specific values instead of entire objects when possible. This minimizes dependencies and makes methods easier to understand.
6. Import List Check: **A class with many imports may be doing too much and may be highly coupled. A focused class usually has fewer imports and a clearer responsibility.
