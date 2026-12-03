# Refactoring to SOLID

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/refactoring-to-solid

Knowing the five principles is the easy part. Taking a real tangled class and cleaning it up **without breaking anything** is the part that actually pays your salary.

Good refactoring is not a heroic rewrite. It is a series of small, safe, boring moves, each one leaving the code working.

> *"Refactoring is changing the structure of code without changing what it does."*

In this lesson we take one messy class and walk it toward SOLID step by step. We will not change what it does. We will only change how it is shaped.

---

## 1. The starting point

Here is our patient. It works in production, and it is also a nightmare to change.

**javascript**

```javascript
class OrderService {

    public void placeOrder(Order order, String paymentType) {
        // validate
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }

        // take payment
        if (paymentType.equals("CREDIT_CARD")) {
            // charge the card
        } else if (paymentType.equals("PAYPAL")) {
            // call PayPal
        }

        // save with a hard wired database
        MySqlOrderStore store = new MySqlOrderStore();
        store.save(order);

        // email the customer
        emailServer.send(order.getCustomerEmail(), "Order confirmed");
    }
}
```

**python**

```python
class Order:
    def __init__(self, items, customer_email):
        self.items = items
        self.customer_email = customer_email


class MySqlOrderStore:
    def save(self, order):
        print(f"Saved order to MySQL for {order.customer_email}")


class OrderService:
    def __init__(self):
        self.store = MySqlOrderStore()

    def place_order(self, order, payment_type):
        # validate
        if not order.items:
            raise ValueError("Order is empty")

        # take payment
        if payment_type == "CREDIT_CARD":
            print("Charging credit card")
        elif payment_type == "PAYPAL":
            print("Calling PayPal")

        # save with a hard wired database
        self.store.save(order)

        # email the customer
        print(f"Email to {order.customer_email}: Order confirmed")


if __name__ == "__main__":
    service = OrderService()
    order = Order(["Book", "Pen"], "customer@example.com")
    service.place_order(order, "CREDIT_CARD")
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        Order order = new Order(List.of("Book", "Pen"), "customer@example.com");
        service.placeOrder(order, "CREDIT_CARD");
    }
}

class Order {
    private final List<String> items;
    private final String customerEmail;

    public Order(List<String> items, String customerEmail) {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    public List<String> getItems() { return items; }
    public String getCustomerEmail() { return customerEmail; }
}

class MySqlOrderStore {
    public void save(Order order) {
        System.out.println("Saved order to MySQL for " + order.getCustomerEmail());
    }
}

class OrderService {

    private MySqlOrderStore store = new MySqlOrderStore();

    public void placeOrder(Order order, String paymentType) {
        // validate
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }

        // take payment
        if (paymentType.equals("CREDIT_CARD")) {
            System.out.println("Charging credit card");
        } else if (paymentType.equals("PAYPAL")) {
            System.out.println("Calling PayPal");
        }

        // save with a hard wired database
        store.save(order);

        // email the customer
        System.out.println("Email to " + order.getCustomerEmail() + ": Order confirmed");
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

class MySqlOrderStore {
public:
    void save(const Order& order) {
        std::cout << "Saved order to MySQL for " << order.getCustomerEmail() << std::endl;
    }
};

class OrderService {
public:
    void placeOrder(const Order& order, const std::string& paymentType) {
        // validate
        if (order.getItems().empty()) {
            throw std::runtime_error("Order is empty");
        }

        // take payment
        if (paymentType == "CREDIT_CARD") {
            std::cout << "Charging credit card" << std::endl;
        } else if (paymentType == "PAYPAL") {
            std::cout << "Calling PayPal" << std::endl;
        }

        // save with a hard wired database
        store_.save(order);

        // email the customer
        std::cout << "Email to " << order.getCustomerEmail() << ": Order confirmed" << std::endl;
    }

private:
    MySqlOrderStore store_;
};

int main() {
    OrderService service;
    Order order({"Book", "Pen"}, "customer@example.com");
    service.placeOrder(order, "CREDIT_CARD");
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
        OrderService service = new OrderService();
        Order order = new Order(new List<string> { "Book", "Pen" }, "customer@example.com");
        service.PlaceOrder(order, "CREDIT_CARD");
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

class MySqlOrderStore
{
    public void Save(Order order)
    {
        Console.WriteLine("Saved order to MySQL for " + order.GetCustomerEmail());
    }
}

class OrderService
{
    private MySqlOrderStore store = new MySqlOrderStore();

    public void PlaceOrder(Order order, string paymentType)
    {
        if (order.GetItems().Count == 0)
        {
            throw new Exception("Order is empty");
        }

        if (paymentType == "CREDIT_CARD")
        {
            Console.WriteLine("Charging credit card");
        }
        else if (paymentType == "PAYPAL")
        {
            Console.WriteLine("Calling PayPal");
        }

        store.Save(order);

        Console.WriteLine("Email to " + order.GetCustomerEmail() + ": Order confirmed");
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

func (o *Order) GetItems() []string { return o.items }

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type MySqlOrderStore struct{}

func (s *MySqlOrderStore) Save(order *Order) {
	fmt.Println("Saved order to MySQL for " + order.GetCustomerEmail())
}

type OrderService struct {
	store *MySqlOrderStore
}

func NewOrderService() *OrderService {
	return &OrderService{store: &MySqlOrderStore{}}
}

func (s *OrderService) PlaceOrder(order *Order, paymentType string) {
	if len(order.GetItems()) == 0 {
		panic("Order is empty")
	}

	if paymentType == "CREDIT_CARD" {
		fmt.Println("Charging credit card")
	} else if paymentType == "PAYPAL" {
		fmt.Println("Calling PayPal")
	}

	s.store.Save(order)

	fmt.Println("Email to " + order.GetCustomerEmail() + ": Order confirmed")
}

func main() {
	service := NewOrderService()
	order := NewOrder([]string{"Book", "Pen"}, "customer@example.com")
	service.PlaceOrder(order, "CREDIT_CARD")
}

```

This one method validates, takes payment, persists, and notifies. It violates SRP, OCP, and DIP all at once. We will fix it in order, one principle per step.

---

## 2. Rule zero: lock the behaviour first

Before you move a single line, write tests that capture what the code does today. Refactoring is safe only when you can prove the behaviour did not change.

- Write tests for the current happy path and the obvious edge cases.
- Run them and watch them pass against the messy code.
- Refactor in small steps, running the tests after each one.

> If you cannot tell whether a change broke something, you are not refactoring. You are gambling.

---

## 3. Step one: separate the jobs (SRP)

The first move is to give each responsibility its own home. We pull the four jobs out into focused classes.

**javascript**

```javascript
class OrderValidator {
    public void validate(Order order) {
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }
    }
}

class OrderRepository {
    public void save(Order order) {
        // persistence lives here now
    }
}

class EmailNotifier {
    public void sendConfirmation(Order order) {
        emailServer.send(order.getCustomerEmail(), "Order confirmed");
    }
}
```

**python**

```python
class Order:
    def __init__(self, items, customer_email):
        self.items = items
        self.customer_email = customer_email


class OrderValidator:
    def validate(self, order):
        if not order.items:
            raise ValueError("Order is empty")


class OrderRepository:
    def save(self, order):
        # persistence lives here now
        print(f"Order saved for {order.customer_email}")


class EmailNotifier:
    def send_confirmation(self, order):
        print(f"Email to {order.customer_email}: Order confirmed")


if __name__ == "__main__":
    order = Order(["Book"], "buyer@example.com")
    OrderValidator().validate(order)
    OrderRepository().save(order)
    EmailNotifier().send_confirmation(order)
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Order order = new Order(List.of("Book"), "buyer@example.com");
        new OrderValidator().validate(order);
        new OrderRepository().save(order);
        new EmailNotifier().sendConfirmation(order);
    }
}

class Order {
    private final List<String> items;
    private final String customerEmail;

    public Order(List<String> items, String customerEmail) {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    public List<String> getItems() { return items; }
    public String getCustomerEmail() { return customerEmail; }
}

class OrderValidator {
    public void validate(Order order) {
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }
    }
}

class OrderRepository {
    public void save(Order order) {
        // persistence lives here now
        System.out.println("Order saved for " + order.getCustomerEmail());
    }
}

class EmailNotifier {
    public void sendConfirmation(Order order) {
        System.out.println("Email to " + order.getCustomerEmail() + ": Order confirmed");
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

class OrderValidator {
public:
    void validate(const Order& order) {
        if (order.getItems().empty()) {
            throw std::runtime_error("Order is empty");
        }
    }
};

class OrderRepository {
public:
    void save(const Order& order) {
        // persistence lives here now
        std::cout << "Order saved for " << order.getCustomerEmail() << std::endl;
    }
};

class EmailNotifier {
public:
    void sendConfirmation(const Order& order) {
        std::cout << "Email to " << order.getCustomerEmail() << ": Order confirmed" << std::endl;
    }
};

int main() {
    Order order({"Book"}, "buyer@example.com");
    OrderValidator().validate(order);
    OrderRepository().save(order);
    EmailNotifier().sendConfirmation(order);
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
        Order order = new Order(new List<string> { "Book" }, "buyer@example.com");
        new OrderValidator().Validate(order);
        new OrderRepository().Save(order);
        new EmailNotifier().SendConfirmation(order);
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

class OrderValidator
{
    public void Validate(Order order)
    {
        if (order.GetItems().Count == 0)
        {
            throw new Exception("Order is empty");
        }
    }
}

class OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved for " + order.GetCustomerEmail());
    }
}

class EmailNotifier
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("Email to " + order.GetCustomerEmail() + ": Order confirmed");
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

func (o *Order) GetItems() []string { return o.items }

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type OrderValidator struct{}

func (v *OrderValidator) Validate(order *Order) {
	if len(order.GetItems()) == 0 {
		panic("Order is empty")
	}
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("Order saved for " + order.GetCustomerEmail())
}

type EmailNotifier struct{}

func (n *EmailNotifier) SendConfirmation(order *Order) {
	fmt.Println("Email to " + order.GetCustomerEmail() + ": Order confirmed")
}

func main() {
	order := NewOrder([]string{"Book"}, "buyer@example.com")
	(&OrderValidator{}).Validate(order)
	(&OrderRepository{}).Save(order)
	(&EmailNotifier{}).SendConfirmation(order)
}

```

Now OrderService stops doing the work itself and starts **coordinating** the specialists:

**javascript**

```javascript
class OrderService {

    private OrderValidator validator = new OrderValidator();
    private OrderRepository repository = new OrderRepository();
    private EmailNotifier notifier = new EmailNotifier();

    public void placeOrder(Order order) {
        validator.validate(order);
        repository.save(order);
        notifier.sendConfirmation(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, items, customer_email):
        self.items = items
        self.customer_email = customer_email


class OrderValidator:
    def validate(self, order):
        if not order.items:
            raise ValueError("Order is empty")


class OrderRepository:
    def save(self, order):
        print(f"Order saved for {order.customer_email}")


class EmailNotifier:
    def send_confirmation(self, order):
        print(f"Email to {order.customer_email}: Order confirmed")


class OrderService:
    def __init__(self):
        self.validator = OrderValidator()
        self.repository = OrderRepository()
        self.notifier = EmailNotifier()

    def place_order(self, order):
        self.validator.validate(order)
        self.repository.save(order)
        self.notifier.send_confirmation(order)


if __name__ == "__main__":
    service = OrderService()
    order = Order(["Book", "Pen"], "buyer@example.com")
    service.place_order(order)
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        Order order = new Order(List.of("Book", "Pen"), "buyer@example.com");
        service.placeOrder(order);
    }
}

class Order {
    private final List<String> items;
    private final String customerEmail;

    public Order(List<String> items, String customerEmail) {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    public List<String> getItems() { return items; }
    public String getCustomerEmail() { return customerEmail; }
}

class OrderValidator {
    public void validate(Order order) {
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }
    }
}

class OrderRepository {
    public void save(Order order) {
        System.out.println("Order saved for " + order.getCustomerEmail());
    }
}

class EmailNotifier {
    public void sendConfirmation(Order order) {
        System.out.println("Email to " + order.getCustomerEmail() + ": Order confirmed");
    }
}

class OrderService {

    private OrderValidator validator = new OrderValidator();
    private OrderRepository repository = new OrderRepository();
    private EmailNotifier notifier = new EmailNotifier();

    public void placeOrder(Order order) {
        validator.validate(order);
        repository.save(order);
        notifier.sendConfirmation(order);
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

class OrderValidator {
public:
    void validate(const Order& order) {
        if (order.getItems().empty()) {
            throw std::runtime_error("Order is empty");
        }
    }
};

class OrderRepository {
public:
    void save(const Order& order) {
        std::cout << "Order saved for " << order.getCustomerEmail() << std::endl;
    }
};

class EmailNotifier {
public:
    void sendConfirmation(const Order& order) {
        std::cout << "Email to " << order.getCustomerEmail() << ": Order confirmed" << std::endl;
    }
};

class OrderService {
public:
    void placeOrder(const Order& order) {
        validator_.validate(order);
        repository_.save(order);
        notifier_.sendConfirmation(order);
    }

private:
    OrderValidator validator_;
    OrderRepository repository_;
    EmailNotifier notifier_;
};

int main() {
    OrderService service;
    Order order({"Book", "Pen"}, "buyer@example.com");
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
    public static void Main(string[] args)
    {
        OrderService service = new OrderService();
        Order order = new Order(new List<string> { "Book", "Pen" }, "buyer@example.com");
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

class OrderValidator
{
    public void Validate(Order order)
    {
        if (order.GetItems().Count == 0)
        {
            throw new Exception("Order is empty");
        }
    }
}

class OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved for " + order.GetCustomerEmail());
    }
}

class EmailNotifier
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("Email to " + order.GetCustomerEmail() + ": Order confirmed");
    }
}

class OrderService
{
    private OrderValidator validator = new OrderValidator();
    private OrderRepository repository = new OrderRepository();
    private EmailNotifier notifier = new EmailNotifier();

    public void PlaceOrder(Order order)
    {
        validator.Validate(order);
        repository.Save(order);
        notifier.SendConfirmation(order);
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

func (o *Order) GetItems() []string { return o.items }

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type OrderValidator struct{}

func (v *OrderValidator) Validate(order *Order) {
	if len(order.GetItems()) == 0 {
		panic("Order is empty")
	}
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("Order saved for " + order.GetCustomerEmail())
}

type EmailNotifier struct{}

func (n *EmailNotifier) SendConfirmation(order *Order) {
	fmt.Println("Email to " + order.GetCustomerEmail() + ": Order confirmed")
}

type OrderService struct {
	validator  *OrderValidator
	repository *OrderRepository
	notifier   *EmailNotifier
}

func NewOrderService() *OrderService {
	return &OrderService{
		validator:  &OrderValidator{},
		repository: &OrderRepository{},
		notifier:   &EmailNotifier{},
	}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.validator.Validate(order)
	s.repository.Save(order)
	s.notifier.SendConfirmation(order)
}

func main() {
	service := NewOrderService()
	order := NewOrder([]string{"Book", "Pen"}, "buyer@example.com")
	service.PlaceOrder(order)
}

```

Each class now has one reason to change. A new email template never touches validation. This already reads far better, but notice OrderService still builds its own dependencies with `new`. We fix that next.

---

## 4. Step two: depend on abstractions (DIP)

Right now OrderService is glued to concrete classes. We introduce interfaces and pass the real implementations in through the constructor. This is dependency injection.

**javascript**

```javascript
interface OrderRepository {
    void save(Order order);
}

interface Notifier {
    void sendConfirmation(Order order);
}

class OrderService {

    private final OrderValidator validator;
    private final OrderRepository repository;
    private final Notifier notifier;

    public OrderService(OrderValidator validator,
                        OrderRepository repository,
                        Notifier notifier) {
        this.validator = validator;
        this.repository = repository;
        this.notifier = notifier;
    }

    public void placeOrder(Order order) {
        validator.validate(order);
        repository.save(order);
        notifier.sendConfirmation(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, items, customer_email):
        self.items = items
        self.customer_email = customer_email


class OrderValidator:
    def validate(self, order):
        if not order.items:
            raise ValueError("Order is empty")


class OrderRepository:
    def save(self, order):
        raise NotImplementedError


class Notifier:
    def send_confirmation(self, order):
        raise NotImplementedError


class InMemoryOrderRepository(OrderRepository):
    def save(self, order):
        print(f"Order saved for {order.customer_email}")


class ConsoleNotifier(Notifier):
    def send_confirmation(self, order):
        print(f"Email to {order.customer_email}: Order confirmed")


class OrderService:
    def __init__(self, validator, repository, notifier):
        self.validator = validator
        self.repository = repository
        self.notifier = notifier

    def place_order(self, order):
        self.validator.validate(order)
        self.repository.save(order)
        self.notifier.send_confirmation(order)


if __name__ == "__main__":
    service = OrderService(OrderValidator(), InMemoryOrderRepository(), ConsoleNotifier())
    order = Order(["Book", "Pen"], "buyer@example.com")
    service.place_order(order)
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(
                new OrderValidator(),
                new InMemoryOrderRepository(),
                new ConsoleNotifier());
        Order order = new Order(List.of("Book", "Pen"), "buyer@example.com");
        service.placeOrder(order);
    }
}

class Order {
    private final List<String> items;
    private final String customerEmail;

    public Order(List<String> items, String customerEmail) {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    public List<String> getItems() { return items; }
    public String getCustomerEmail() { return customerEmail; }
}

class OrderValidator {
    public void validate(Order order) {
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }
    }
}

interface OrderRepository {
    void save(Order order);
}

interface Notifier {
    void sendConfirmation(Order order);
}

class InMemoryOrderRepository implements OrderRepository {
    public void save(Order order) {
        System.out.println("Order saved for " + order.getCustomerEmail());
    }
}

class ConsoleNotifier implements Notifier {
    public void sendConfirmation(Order order) {
        System.out.println("Email to " + order.getCustomerEmail() + ": Order confirmed");
    }
}

class OrderService {

    private final OrderValidator validator;
    private final OrderRepository repository;
    private final Notifier notifier;

    public OrderService(OrderValidator validator,
                        OrderRepository repository,
                        Notifier notifier) {
        this.validator = validator;
        this.repository = repository;
        this.notifier = notifier;
    }

    public void placeOrder(Order order) {
        validator.validate(order);
        repository.save(order);
        notifier.sendConfirmation(order);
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

class OrderValidator {
public:
    void validate(const Order& order) {
        if (order.getItems().empty()) {
            throw std::runtime_error("Order is empty");
        }
    }
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual void save(const Order& order) = 0;
};

class Notifier {
public:
    virtual ~Notifier() = default;
    virtual void sendConfirmation(const Order& order) = 0;
};

class InMemoryOrderRepository : public OrderRepository {
public:
    void save(const Order& order) override {
        std::cout << "Order saved for " << order.getCustomerEmail() << std::endl;
    }
};

class ConsoleNotifier : public Notifier {
public:
    void sendConfirmation(const Order& order) override {
        std::cout << "Email to " << order.getCustomerEmail() << ": Order confirmed" << std::endl;
    }
};

class OrderService {
public:
    OrderService(OrderValidator validator, OrderRepository& repository, Notifier& notifier)
        : validator_(std::move(validator)), repository_(repository), notifier_(notifier) {}

    void placeOrder(const Order& order) {
        validator_.validate(order);
        repository_.save(order);
        notifier_.sendConfirmation(order);
    }

private:
    OrderValidator validator_;
    OrderRepository& repository_;
    Notifier& notifier_;
};

int main() {
    InMemoryOrderRepository repository;
    ConsoleNotifier notifier;
    OrderService service(OrderValidator(), repository, notifier);
    Order order({"Book", "Pen"}, "buyer@example.com");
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
    public static void Main(string[] args)
    {
        OrderService service = new OrderService(
                new OrderValidator(),
                new InMemoryOrderRepository(),
                new ConsoleNotifier());
        Order order = new Order(new List<string> { "Book", "Pen" }, "buyer@example.com");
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

class OrderValidator
{
    public void Validate(Order order)
    {
        if (order.GetItems().Count == 0)
        {
            throw new Exception("Order is empty");
        }
    }
}

interface OrderRepository
{
    void Save(Order order);
}

interface Notifier
{
    void SendConfirmation(Order order);
}

class InMemoryOrderRepository : OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved for " + order.GetCustomerEmail());
    }
}

class ConsoleNotifier : Notifier
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("Email to " + order.GetCustomerEmail() + ": Order confirmed");
    }
}

class OrderService
{
    private readonly OrderValidator validator;
    private readonly OrderRepository repository;
    private readonly Notifier notifier;

    public OrderService(OrderValidator validator,
                        OrderRepository repository,
                        Notifier notifier)
    {
        this.validator = validator;
        this.repository = repository;
        this.notifier = notifier;
    }

    public void PlaceOrder(Order order)
    {
        validator.Validate(order);
        repository.Save(order);
        notifier.SendConfirmation(order);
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

func (o *Order) GetItems() []string { return o.items }

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type OrderValidator struct{}

func (v *OrderValidator) Validate(order *Order) {
	if len(order.GetItems()) == 0 {
		panic("Order is empty")
	}
}

type OrderRepository interface {
	Save(order *Order)
}

type Notifier interface {
	SendConfirmation(order *Order)
}

type InMemoryOrderRepository struct{}

func (r *InMemoryOrderRepository) Save(order *Order) {
	fmt.Println("Order saved for " + order.GetCustomerEmail())
}

type ConsoleNotifier struct{}

func (n *ConsoleNotifier) SendConfirmation(order *Order) {
	fmt.Println("Email to " + order.GetCustomerEmail() + ": Order confirmed")
}

type OrderService struct {
	validator  *OrderValidator
	repository OrderRepository
	notifier   Notifier
}

func NewOrderService(validator *OrderValidator, repository OrderRepository, notifier Notifier) *OrderService {
	return &OrderService{validator: validator, repository: repository, notifier: notifier}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.validator.Validate(order)
	s.repository.Save(order)
	s.notifier.SendConfirmation(order)
}

func main() {
	service := NewOrderService(
		&OrderValidator{},
		&InMemoryOrderRepository{},
		&ConsoleNotifier{})
	order := NewOrder([]string{"Book", "Pen"}, "buyer@example.com")
	service.PlaceOrder(order)
}

```

OrderService no longer knows or cares whether storage is MySQL or Postgres, or whether notifications go by email or SMS. The wins are immediate:

- You can swap the database by passing a different implementation.
- You can test OrderService with fake in memory versions, no real database needed.
- High level policy no longer depends on low level details.

---

## 5. Step three: open for extension (OCP)

The payment logic is still a growing if else chain. We replace it with a strategy: one interface, one implementation per payment type.

**javascript**

```javascript
interface PaymentMethod {
    void pay(Order order);
}

class CreditCardPayment implements PaymentMethod {
    public void pay(Order order) {
        // charge the card
    }
}

class PayPalPayment implements PaymentMethod {
    public void pay(Order order) {
        // call PayPal
    }
}
```

**python**

```python
class Order:
    def __init__(self, customer_email):
        self.customer_email = customer_email


class PaymentMethod:
    def pay(self, order):
        raise NotImplementedError


class CreditCardPayment(PaymentMethod):
    def pay(self, order):
        print(f"Charging credit card for {order.customer_email}")


class PayPalPayment(PaymentMethod):
    def pay(self, order):
        print(f"Calling PayPal for {order.customer_email}")


if __name__ == "__main__":
    order = Order("buyer@example.com")
    payment = CreditCardPayment()
    payment.pay(order)
    payment = PayPalPayment()
    payment.pay(order)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("buyer@example.com");
        PaymentMethod payment = new CreditCardPayment();
        payment.pay(order);
        payment = new PayPalPayment();
        payment.pay(order);
    }
}

class Order {
    private final String customerEmail;

    public Order(String customerEmail) {
        this.customerEmail = customerEmail;
    }

    public String getCustomerEmail() { return customerEmail; }
}

interface PaymentMethod {
    void pay(Order order);
}

class CreditCardPayment implements PaymentMethod {
    public void pay(Order order) {
        System.out.println("Charging credit card for " + order.getCustomerEmail());
    }
}

class PayPalPayment implements PaymentMethod {
    public void pay(Order order) {
        System.out.println("Calling PayPal for " + order.getCustomerEmail());
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Order {
public:
    explicit Order(std::string customerEmail) : customerEmail_(std::move(customerEmail)) {}
    const std::string& getCustomerEmail() const { return customerEmail_; }

private:
    std::string customerEmail_;
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual void pay(const Order& order) = 0;
};

class CreditCardPayment : public PaymentMethod {
public:
    void pay(const Order& order) override {
        std::cout << "Charging credit card for " << order.getCustomerEmail() << std::endl;
    }
};

class PayPalPayment : public PaymentMethod {
public:
    void pay(const Order& order) override {
        std::cout << "Calling PayPal for " << order.getCustomerEmail() << std::endl;
    }
};

int main() {
    Order order("buyer@example.com");
    std::unique_ptr<PaymentMethod> payment = std::make_unique<CreditCardPayment>();
    payment->pay(order);
    payment = std::make_unique<PayPalPayment>();
    payment->pay(order);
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
        Order order = new Order("buyer@example.com");
        PaymentMethod payment = new CreditCardPayment();
        payment.Pay(order);
        payment = new PayPalPayment();
        payment.Pay(order);
    }
}

class Order
{
    private readonly string customerEmail;

    public Order(string customerEmail)
    {
        this.customerEmail = customerEmail;
    }

    public string GetCustomerEmail() { return customerEmail; }
}

interface PaymentMethod
{
    void Pay(Order order);
}

class CreditCardPayment : PaymentMethod
{
    public void Pay(Order order)
    {
        Console.WriteLine("Charging credit card for " + order.GetCustomerEmail());
    }
}

class PayPalPayment : PaymentMethod
{
    public void Pay(Order order)
    {
        Console.WriteLine("Calling PayPal for " + order.GetCustomerEmail());
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	customerEmail string
}

func NewOrder(customerEmail string) *Order {
	return &Order{customerEmail: customerEmail}
}

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type PaymentMethod interface {
	Pay(order *Order)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) Pay(order *Order) {
	fmt.Println("Charging credit card for " + order.GetCustomerEmail())
}

type PayPalPayment struct{}

func (p *PayPalPayment) Pay(order *Order) {
	fmt.Println("Calling PayPal for " + order.GetCustomerEmail())
}

func main() {
	order := NewOrder("buyer@example.com")
	var payment PaymentMethod = &CreditCardPayment{}
	payment.Pay(order)
	payment = &PayPalPayment{}
	payment.Pay(order)
}

```

OrderService now accepts whatever payment method it is handed:

**javascript**

```javascript
public void placeOrder(Order order, PaymentMethod payment) {
    validator.validate(order);
    payment.pay(order);
    repository.save(order);
    notifier.sendConfirmation(order);
}
```

**python**

```python
class Order:
    def __init__(self, items, customer_email):
        self.items = items
        self.customer_email = customer_email


class OrderValidator:
    def validate(self, order):
        if not order.items:
            raise ValueError("Order is empty")


class OrderRepository:
    def save(self, order):
        print(f"Order saved for {order.customer_email}")


class EmailNotifier:
    def send_confirmation(self, order):
        print(f"Email to {order.customer_email}: Order confirmed")


class PaymentMethod:
    def pay(self, order):
        raise NotImplementedError


class CreditCardPayment(PaymentMethod):
    def pay(self, order):
        print("Charging credit card")


class OrderService:
    def __init__(self):
        self.validator = OrderValidator()
        self.repository = OrderRepository()
        self.notifier = EmailNotifier()

    def place_order(self, order, payment):
        self.validator.validate(order)
        payment.pay(order)
        self.repository.save(order)
        self.notifier.send_confirmation(order)


if __name__ == "__main__":
    service = OrderService()
    order = Order(["Book", "Pen"], "buyer@example.com")
    service.place_order(order, CreditCardPayment())
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        Order order = new Order(List.of("Book", "Pen"), "buyer@example.com");
        service.placeOrder(order, new CreditCardPayment());
    }
}

class Order {
    private final List<String> items;
    private final String customerEmail;

    public Order(List<String> items, String customerEmail) {
        this.items = items;
        this.customerEmail = customerEmail;
    }

    public List<String> getItems() { return items; }
    public String getCustomerEmail() { return customerEmail; }
}

class OrderValidator {
    public void validate(Order order) {
        if (order.getItems().isEmpty()) {
            throw new RuntimeException("Order is empty");
        }
    }
}

class OrderRepository {
    public void save(Order order) {
        System.out.println("Order saved for " + order.getCustomerEmail());
    }
}

class EmailNotifier {
    public void sendConfirmation(Order order) {
        System.out.println("Email to " + order.getCustomerEmail() + ": Order confirmed");
    }
}

interface PaymentMethod {
    void pay(Order order);
}

class CreditCardPayment implements PaymentMethod {
    public void pay(Order order) {
        System.out.println("Charging credit card");
    }
}

class OrderService {

    private OrderValidator validator = new OrderValidator();
    private OrderRepository repository = new OrderRepository();
    private EmailNotifier notifier = new EmailNotifier();

    public void placeOrder(Order order, PaymentMethod payment) {
        validator.validate(order);
        payment.pay(order);
        repository.save(order);
        notifier.sendConfirmation(order);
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

class OrderValidator {
public:
    void validate(const Order& order) {
        if (order.getItems().empty()) {
            throw std::runtime_error("Order is empty");
        }
    }
};

class OrderRepository {
public:
    void save(const Order& order) {
        std::cout << "Order saved for " << order.getCustomerEmail() << std::endl;
    }
};

class EmailNotifier {
public:
    void sendConfirmation(const Order& order) {
        std::cout << "Email to " << order.getCustomerEmail() << ": Order confirmed" << std::endl;
    }
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual void pay(const Order& order) = 0;
};

class CreditCardPayment : public PaymentMethod {
public:
    void pay(const Order& order) override {
        std::cout << "Charging credit card" << std::endl;
    }
};

class OrderService {
public:
    void placeOrder(const Order& order, PaymentMethod& payment) {
        validator_.validate(order);
        payment.pay(order);
        repository_.save(order);
        notifier_.sendConfirmation(order);
    }

private:
    OrderValidator validator_;
    OrderRepository repository_;
    EmailNotifier notifier_;
};

int main() {
    OrderService service;
    Order order({"Book", "Pen"}, "buyer@example.com");
    CreditCardPayment payment;
    service.placeOrder(order, payment);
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
        OrderService service = new OrderService();
        Order order = new Order(new List<string> { "Book", "Pen" }, "buyer@example.com");
        service.PlaceOrder(order, new CreditCardPayment());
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

class OrderValidator
{
    public void Validate(Order order)
    {
        if (order.GetItems().Count == 0)
        {
            throw new Exception("Order is empty");
        }
    }
}

class OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("Order saved for " + order.GetCustomerEmail());
    }
}

class EmailNotifier
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("Email to " + order.GetCustomerEmail() + ": Order confirmed");
    }
}

interface PaymentMethod
{
    void Pay(Order order);
}

class CreditCardPayment : PaymentMethod
{
    public void Pay(Order order)
    {
        Console.WriteLine("Charging credit card");
    }
}

class OrderService
{
    private OrderValidator validator = new OrderValidator();
    private OrderRepository repository = new OrderRepository();
    private EmailNotifier notifier = new EmailNotifier();

    public void PlaceOrder(Order order, PaymentMethod payment)
    {
        validator.Validate(order);
        payment.Pay(order);
        repository.Save(order);
        notifier.SendConfirmation(order);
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

func (o *Order) GetItems() []string { return o.items }

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type OrderValidator struct{}

func (v *OrderValidator) Validate(order *Order) {
	if len(order.GetItems()) == 0 {
		panic("Order is empty")
	}
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) {
	fmt.Println("Order saved for " + order.GetCustomerEmail())
}

type EmailNotifier struct{}

func (n *EmailNotifier) SendConfirmation(order *Order) {
	fmt.Println("Email to " + order.GetCustomerEmail() + ": Order confirmed")
}

type PaymentMethod interface {
	Pay(order *Order)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) Pay(order *Order) {
	fmt.Println("Charging credit card")
}

type OrderService struct {
	validator  *OrderValidator
	repository *OrderRepository
	notifier   *EmailNotifier
}

func NewOrderService() *OrderService {
	return &OrderService{
		validator:  &OrderValidator{},
		repository: &OrderRepository{},
		notifier:   &EmailNotifier{},
	}
}

func (s *OrderService) PlaceOrder(order *Order, payment PaymentMethod) {
	s.validator.Validate(order)
	payment.Pay(order)
	s.repository.Save(order)
	s.notifier.SendConfirmation(order)
}

func main() {
	service := NewOrderService()
	order := NewOrder([]string{"Book", "Pen"}, "buyer@example.com")
	service.PlaceOrder(order, &CreditCardPayment{})
}

```

Adding crypto payments tomorrow means writing one new class. You never reopen OrderService, so you can never break the payment types that already work. The code is now open for extension and closed for modification.

---

## 6. Step four: keep substitution honest (LSP)

Strategies and interfaces only help if every implementation truly behaves like the type it claims to be. Watch out for the half implementation:

**javascript**

```javascript
// a trap: this lies about being a real payment method
class GiftCardPayment implements PaymentMethod {
    public void pay(Order order) {
        throw new UnsupportedOperationException("not ready yet");
    }
}
```

**python**

```python
class Order:
    def __init__(self, customer_email):
        self.customer_email = customer_email


class PaymentMethod:
    def pay(self, order):
        raise NotImplementedError


# a trap: this lies about being a real payment method
class GiftCardPayment(PaymentMethod):
    def pay(self, order):
        raise NotImplementedError("not ready yet")


if __name__ == "__main__":
    payment = GiftCardPayment()
    order = Order("buyer@example.com")
    try:
        payment.pay(order)
    except NotImplementedError as e:
        print(f"LSP violation caught: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentMethod payment = new GiftCardPayment();
        Order order = new Order("buyer@example.com");
        try {
            payment.pay(order);
        } catch (UnsupportedOperationException e) {
            System.out.println("LSP violation caught: " + e.getMessage());
        }
    }
}

class Order {
    private final String customerEmail;

    public Order(String customerEmail) {
        this.customerEmail = customerEmail;
    }

    public String getCustomerEmail() { return customerEmail; }
}

interface PaymentMethod {
    void pay(Order order);
}

// a trap: this lies about being a real payment method
class GiftCardPayment implements PaymentMethod {
    public void pay(Order order) {
        throw new UnsupportedOperationException("not ready yet");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class Order {
public:
    explicit Order(std::string customerEmail) : customerEmail_(std::move(customerEmail)) {}
    const std::string& getCustomerEmail() const { return customerEmail_; }

private:
    std::string customerEmail_;
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual void pay(const Order& order) = 0;
};

// a trap: this lies about being a real payment method
class GiftCardPayment : public PaymentMethod {
public:
    void pay(const Order& order) override {
        throw std::logic_error("not ready yet");
    }
};

int main() {
    GiftCardPayment payment;
    Order order("buyer@example.com");
    try {
        payment.pay(order);
    } catch (const std::logic_error& e) {
        std::cout << "LSP violation caught: " << e.what() << std::endl;
    }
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
        PaymentMethod payment = new GiftCardPayment();
        Order order = new Order("buyer@example.com");
        try
        {
            payment.Pay(order);
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("LSP violation caught: " + e.Message);
        }
    }
}

class Order
{
    private readonly string customerEmail;

    public Order(string customerEmail)
    {
        this.customerEmail = customerEmail;
    }

    public string GetCustomerEmail() { return customerEmail; }
}

interface PaymentMethod
{
    void Pay(Order order);
}

class GiftCardPayment : PaymentMethod
{
    public void Pay(Order order)
    {
        throw new NotSupportedException("not ready yet");
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	customerEmail string
}

func NewOrder(customerEmail string) *Order {
	return &Order{customerEmail: customerEmail}
}

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type PaymentMethod interface {
	Pay(order *Order)
}

type GiftCardPayment struct{}

func (p *GiftCardPayment) Pay(order *Order) {
	panic("not ready yet")
}

func main() {
	var payment PaymentMethod = &GiftCardPayment{}
	order := NewOrder("buyer@example.com")
	func() {
		defer func() {
			if r := recover(); r != nil {
				fmt.Println("LSP violation caught: " + fmt.Sprint(r))
			}
		}()
		payment.Pay(order)
	}()
}

```

If a gift card cannot really pay yet, do not ship a class that throws when called. That reintroduces an LSP violation through the back door. Either implement it fully or do not register it as a usable PaymentMethod. Every implementation must honour the contract its interface promises.

---

## 7. Step five: keep interfaces lean (ISP)

As you extract interfaces, resist the urge to make one big interface that does everything. Keep each one focused on a single client need.

**javascript**

```javascript
// good: small, focused, easy to implement honestly
interface OrderRepository {
    void save(Order order);
}

interface OrderReader {
    Order findById(String id);
}
```

**python**

```python
class Order:
    def __init__(self, order_id, customer_email):
        self.order_id = order_id
        self.customer_email = customer_email


# good: small, focused, easy to implement honestly
class OrderRepository:
    def save(self, order):
        raise NotImplementedError


class OrderReader:
    def find_by_id(self, order_id):
        raise NotImplementedError


class InMemoryOrderStore(OrderRepository, OrderReader):
    def __init__(self):
        self.orders = {}

    def save(self, order):
        self.orders[order.order_id] = order

    def find_by_id(self, order_id):
        return self.orders.get(order_id)


if __name__ == "__main__":
    store = InMemoryOrderStore()
    store.save(Order("o1", "buyer@example.com"))
    found = store.find_by_id("o1")
    print(f"Found order for {found.customer_email}")
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        InMemoryOrderStore store = new InMemoryOrderStore();
        store.save(new Order("o1", "buyer@example.com"));
        Order found = store.findById("o1");
        System.out.println("Found order for " + found.getCustomerEmail());
    }
}

class Order {
    private final String id;
    private final String customerEmail;

    public Order(String id, String customerEmail) {
        this.id = id;
        this.customerEmail = customerEmail;
    }

    public String getId() { return id; }
    public String getCustomerEmail() { return customerEmail; }
}

// good: small, focused, easy to implement honestly
interface OrderRepository {
    void save(Order order);
}

interface OrderReader {
    Order findById(String id);
}

class InMemoryOrderStore implements OrderRepository, OrderReader {
    private final Map<String, Order> orders = new HashMap<>();

    public void save(Order order) {
        orders.put(order.getId(), order);
    }

    public Order findById(String id) {
        return orders.get(id);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>

class Order {
public:
    Order(std::string id, std::string customerEmail)
        : id_(std::move(id)), customerEmail_(std::move(customerEmail)) {}

    const std::string& getId() const { return id_; }
    const std::string& getCustomerEmail() const { return customerEmail_; }

private:
    std::string id_;
    std::string customerEmail_;
};

// good: small, focused, easy to implement honestly
class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual void save(const Order& order) = 0;
};

class OrderReader {
public:
    virtual ~OrderReader() = default;
    virtual Order findById(const std::string& id) = 0;
};

class InMemoryOrderStore : public OrderRepository, public OrderReader {
public:
    void save(const Order& order) override {
        orders_.insert_or_assign(order.getId(), order);
    }

    Order findById(const std::string& id) override {
        return orders_.at(id);
    }

private:
    std::unordered_map<std::string, Order> orders_;
};

int main() {
    InMemoryOrderStore store;
    store.save(Order("o1", "buyer@example.com"));
    Order found = store.findById("o1");
    std::cout << "Found order for " << found.getCustomerEmail() << std::endl;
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
        InMemoryOrderStore store = new InMemoryOrderStore();
        store.Save(new Order("o1", "buyer@example.com"));
        Order found = store.FindById("o1");
        Console.WriteLine("Found order for " + found.GetCustomerEmail());
    }
}

class Order
{
    private readonly string id;
    private readonly string customerEmail;

    public Order(string id, string customerEmail)
    {
        this.id = id;
        this.customerEmail = customerEmail;
    }

    public string GetId() { return id; }
    public string GetCustomerEmail() { return customerEmail; }
}

interface OrderRepository
{
    void Save(Order order);
}

interface OrderReader
{
    Order FindById(string id);
}

class InMemoryOrderStore : OrderRepository, OrderReader
{
    private readonly Dictionary<string, Order> orders = new Dictionary<string, Order>();

    public void Save(Order order)
    {
        orders[order.GetId()] = order;
    }

    public Order FindById(string id)
    {
        Order order;
        return orders.TryGetValue(id, out order) ? order : null;
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id            string
	customerEmail string
}

func NewOrder(id string, customerEmail string) *Order {
	return &Order{id: id, customerEmail: customerEmail}
}

func (o *Order) GetId() string { return o.id }

func (o *Order) GetCustomerEmail() string { return o.customerEmail }

type OrderRepository interface {
	Save(order *Order)
}

type OrderReader interface {
	FindById(id string) *Order
}

type InMemoryOrderStore struct {
	orders map[string]*Order
}

func NewInMemoryOrderStore() *InMemoryOrderStore {
	return &InMemoryOrderStore{orders: make(map[string]*Order)}
}

func (s *InMemoryOrderStore) Save(order *Order) {
	s.orders[order.GetId()] = order
}

func (s *InMemoryOrderStore) FindById(id string) *Order {
	return s.orders[id]
}

func main() {
	store := NewInMemoryOrderStore()
	store.Save(NewOrder("o1", "buyer@example.com"))
	found := store.FindById("o1")
	fmt.Println("Found order for " + found.GetCustomerEmail())
}

```

A class that only needs to save orders should not be forced to implement a search method it never uses. Small interfaces are easier to implement fully, which keeps LSP healthy too.

---

## 8. Before and after

We never changed what the code does. A customer still places an order and gets a confirmation. But the shape is completely different:

- **Before**: one class, one giant method, four hidden jobs, impossible to test in isolation.
- **After**: small focused classes behind interfaces, wired together from the outside, each one testable and replaceable on its own.

> Refactoring did not make the code do more. It made the code easier to change. That is the whole point.

---

## 9. Common pitfalls

#### 1. Refactoring without tests

This is how refactoring turns into rewriting bugs. If you cannot prove behaviour stayed the same, stop and write the tests first.

#### 2. Doing it all in one giant commit

A huge "cleaned everything" change is impossible to review and terrifying to merge. Make one small move at a time, commit, and keep the code green throughout.

#### 3. Over refactoring

You can absolutely go too far. Five interfaces and three factories to send one email is not clean, it is noise. Apply SOLID where the code actually changes, not everywhere out of habit.

#### 4. Chasing principles instead of pain

Do not refactor code just because it breaks a rule on paper. Refactor the parts that are genuinely hard to change. The goal is working software that is easy to evolve, not a perfect score.

---

## 10. Common questions

**Where do I even start with a messy class?** - Start with SRP. Pull the most obviously separate job into its own class first. Once responsibilities are split, DIP and OCP become much easier to apply.

**Do I need every principle in every class?** - No. SOLID is a toolbox, not a checklist. Reach for the principle that solves the pain you actually feel in that spot. Forcing all five everywhere just adds complexity.

**How do I refactor code I am afraid to touch?** - Wrap it in tests first, even rough ones that just pin the current output. Those tests become your safety net, and suddenly the scary code is safe to clean.

**When should I stop refactoring?** - Stop when the code is easy to change for the work in front of you. You are done when the next feature feels simple, not when the code is theoretically perfect.

---

You now have both halves of the skill. You can spot a SOLID violation by its smell, and you can refactor it away one safe step at a time. The same moves you used on OrderService work on any tangled class you will ever meet.
