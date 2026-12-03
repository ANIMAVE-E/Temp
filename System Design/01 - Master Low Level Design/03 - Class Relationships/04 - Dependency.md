# Dependency

*Master Low Level Design › Class Relationships*

Source: https://algorithmxlr8.io/lld/dependency

Every class needs help from other classes. The question is: should a class find its own helpers, or should those helpers be handed to it? Dependency Injection is the principle of *handing them in *and it's one of the single biggest improvements you can make to how you write code.

---

## 1. What is a Dependency?

A dependency** is any object your class needs to do its work. If `OrderService` needs a database connection, an email sender, and a logger those are its dependencies.

**javascript**

```javascript
public class OrderService {

    // These are dependencies:
    private OrderRepository  repository;   // needs to load/save orders
    private EmailService     emailService; // needs to send confirmation
    private Logger           logger;       // needs to log operations
}
```

**python**

```python
class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class Logger:
    def log(self, message):
        pass


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderService:
    def __init__(self):
        # These are dependencies:
        self.repository = None    # needs to load/save orders
        self.email_service = None  # needs to send confirmation
        self.logger = None         # needs to log operations


if __name__ == "__main__":
    service = OrderService()
    print("OrderService created with 3 dependency fields.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        System.out.println("OrderService created with 3 dependency fields.");
    }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }
interface Logger { void log(String message); }

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

class OrderService {

    // These are dependencies:
    private OrderRepository  repository;   // needs to load/save orders
    private EmailService     emailService; // needs to send confirmation
    private Logger           logger;       // needs to log operations
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order;

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class Logger {
public:
    virtual void log(const string& message) = 0;
    virtual ~Logger() = default;
};

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderService {
    // These are dependencies:
    OrderRepository* repository = nullptr;   // needs to load/save orders
    EmailService* emailService = nullptr;    // needs to send confirmation
    Logger* logger = nullptr;                // needs to log operations
};

int main() {
    OrderService service;
    cout << "OrderService created with 3 dependency fields." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        Console.WriteLine("OrderService created with 3 dependency fields.");
    }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }
interface Logger { void Log(string message); }

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

class OrderService
{
    // These are dependencies:
    private OrderRepository repository;   // needs to load/save orders
    private EmailService emailService;    // needs to send confirmation
    private Logger logger;                // needs to log operations
}
```

**go**

```go
package main

import "fmt"

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type Logger interface {
	Log(message string)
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
	// These are dependencies:
	repository   OrderRepository // needs to load/save orders
	emailService EmailService    // needs to send confirmation
	logger       Logger          // needs to log operations
}

func main() {
	service := &OrderService{}
	_ = service
	fmt.Println("OrderService created with 3 dependency fields.")
}
```

**Without Dependency Injection (DI):** The class creates its own dependencies using `new`. This makes the class tightly coupled to specific implementations, making testing and replacing dependencies difficult.

**With Dependency Injection (DI):** Dependencies are provided from outside (through constructor, setter, or framework). This keeps the class loosely coupled, making it easier to test, maintain, and swap implementations.

---

## 2. The Problem: Creating Your Own Dependencies

When a class creates its own dependencies, it becomes tightly coupled to those specific implementations. It's impossible to test in isolation or swap to a different implementation without changing the class itself.

##### OrderService Creates Its Own Dependencies

**javascript**

```javascript
public class OrderService {

    private final OrderRepository repo;
    private final EmailService    emailService;

    public OrderService() {
        // Creates specific implementations — tightly coupled
        this.repo         = new MySQLOrderRepository();   // locked to MySQL
        this.emailService = new SmtpEmailService();       // locked to SMTP
    }

    public void placeOrder(Order order) {
        repo.save(order);
        emailService.sendConfirmation(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"SQL INSERT for order {order.get_id()}")


class SmtpEmailService(EmailService):
    def send_confirmation(self, order):
        print(f"Sending email confirmation for order {order.get_id()}")


class OrderService:
    def __init__(self):
        # Creates specific implementations - tightly coupled
        self.repo = MySQLOrderRepository()          # locked to MySQL
        self.email_service = SmtpEmailService()     # locked to SMTP

    def place_order(self, order):
        self.repo.save(order)
        self.email_service.send_confirmation(order)


if __name__ == "__main__":
    service = OrderService()
    service.place_order(Order("O-1"))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        service.placeOrder(new Order("O-1"));
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class MySQLOrderRepository implements OrderRepository {
    @Override
    public void save(Order order) {
        System.out.println("SQL INSERT for order " + order.getId());
    }
}

class SmtpEmailService implements EmailService {
    @Override
    public void sendConfirmation(Order order) {
        System.out.println("Sending email confirmation for order " + order.getId());
    }
}

class OrderService {

    private final OrderRepository repo;
    private final EmailService    emailService;

    public OrderService() {
        // Creates specific implementations - tightly coupled
        this.repo         = new MySQLOrderRepository();   // locked to MySQL
        this.emailService = new SmtpEmailService();       // locked to SMTP
    }

    public void placeOrder(Order order) {
        repo.save(order);
        emailService.sendConfirmation(order);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override {
        cout << "SQL INSERT for order " << order.getId() << endl;
    }
};

class SmtpEmailService : public EmailService {
public:
    void sendConfirmation(Order& order) override {
        cout << "Sending email confirmation for order " << order.getId() << endl;
    }
};

class OrderService {
    unique_ptr<OrderRepository> repo;
    unique_ptr<EmailService> emailService;
public:
    OrderService() {
        // Creates specific implementations - tightly coupled
        repo = make_unique<MySQLOrderRepository>();       // locked to MySQL
        emailService = make_unique<SmtpEmailService>();    // locked to SMTP
    }

    void placeOrder(Order& order) {
        repo->save(order);
        emailService->sendConfirmation(order);
    }
};

int main() {
    OrderService service;
    Order order("O-1");
    service.placeOrder(order);
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        service.PlaceOrder(new Order("O-1"));
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("SQL INSERT for order " + order.GetId());
    }
}

class SmtpEmailService : EmailService
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("Sending email confirmation for order " + order.GetId());
    }
}

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService emailService;

    public OrderService()
    {
        // Creates specific implementations - tightly coupled
        this.repo = new MySQLOrderRepository();          // locked to MySQL
        this.emailService = new SmtpEmailService();      // locked to SMTP
    }

    public void PlaceOrder(Order order)
    {
        repo.Save(order);
        emailService.SendConfirmation(order);
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("SQL INSERT for order " + order.GetID())
}

type SmtpEmailService struct{}

func (s *SmtpEmailService) SendConfirmation(order *Order) {
	fmt.Println("Sending email confirmation for order " + order.GetID())
}

type OrderService struct {
	repo         OrderRepository
	emailService EmailService
}

func NewOrderService() *OrderService {
	// Creates specific implementations - tightly coupled
	return &OrderService{
		repo:         &MySQLOrderRepository{}, // locked to MySQL
		emailService: &SmtpEmailService{},     // locked to SMTP
	}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.repo.Save(order)
	s.emailService.SendConfirmation(order)
}

func main() {
	service := NewOrderService()
	service.PlaceOrder(NewOrder("O-1"))
}
```

---

Three serious problems appear immediately:

Problem 1: Hard to Test**

`OrderService` creates a real database connection and email service itself. Any test will use real external systems, making tests slow, unreliable, and potentially causing unwanted side effects.

**Problem 2: Hard to Replace Dependencies**

If you want to switch from MySQL to PostgreSQL or from SMTP to SendGrid, you must modify `OrderService`. The class becomes dependent on specific implementations.

**Problem 3: Hidden Dependencies**

By looking at the constructor, you cannot tell what `OrderService` actually needs. The dependencies are created internally, making the class harder to understand and use.

**Problem 4: Violates Single Responsibility Principle**

`OrderService` should only handle order processing. By also creating database and email objects, it takes on multiple responsibilities and has more than one reason to change.

> **Note**
> 
> **ANALOGY: A CHEF WHO GROWS THEIR OWN VEGETABLES**
> 
> Imagine a chef who, before cooking each meal, goes outside to plant, grow, and harvest every ingredient themselves. That chef is coupled to their specific garden. 
> 
> They can't cook if the soil changes. They can't use imported ingredients. They can't be moved to a different kitchen. A real chef receives ingredients from a supplier they focus on cooking, not farming. That's dependency injection.

---

## 3. What is Dependency Injection?

Dependency Injection (DI) is a design technique where a class's dependencies are **provided from outside** by a caller, a framework, or a container rather than created inside the class.

The class declares what it needs. Someone else decides what to provide.

> One Line Definition: Dependency Injection = **don't call `new` on your dependencies; have them handed to you.**

---

### 1. Without DI (Dependency Injection)

In the left diagram, `OrderService` creates its own dependencies:

**javascript**

```javascript
class OrderService {
    private OrderRepository repo = new MySQLRepo();
    private EmailService email = new SmtpEmail();
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class MySQLRepo(OrderRepository):
    def save(self, order):
        print(f"MySQL saving order {order.get_id()}")


class SmtpEmail(EmailService):
    def send_confirmation(self, order):
        print(f"SMTP sending confirmation for order {order.get_id()}")


class OrderService:
    def __init__(self):
        self.repo = MySQLRepo()
        self.email = SmtpEmail()


if __name__ == "__main__":
    service = OrderService()
    print("OrderService created with hardcoded field-initialized dependencies.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        System.out.println("OrderService created with hardcoded field-initialized dependencies.");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class MySQLRepo implements OrderRepository {
    @Override
    public void save(Order order) {
        System.out.println("MySQL saving order " + order.getId());
    }
}

class SmtpEmail implements EmailService {
    @Override
    public void sendConfirmation(Order order) {
        System.out.println("SMTP sending confirmation for order " + order.getId());
    }
}

class OrderService {
    private OrderRepository repo = new MySQLRepo();
    private EmailService email = new SmtpEmail();
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class MySQLRepo : public OrderRepository {
public:
    void save(Order& order) override {
        cout << "MySQL saving order " << order.getId() << endl;
    }
};

class SmtpEmail : public EmailService {
public:
    void sendConfirmation(Order& order) override {
        cout << "SMTP sending confirmation for order " << order.getId() << endl;
    }
};

class OrderService {
    unique_ptr<OrderRepository> repo = make_unique<MySQLRepo>();
    unique_ptr<EmailService> email = make_unique<SmtpEmail>();
};

int main() {
    OrderService service;
    cout << "OrderService created with hardcoded field-initialized dependencies." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        Console.WriteLine("OrderService created with hardcoded field-initialized dependencies.");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class MySQLRepo : OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("MySQL saving order " + order.GetId());
    }
}

class SmtpEmail : EmailService
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("SMTP sending confirmation for order " + order.GetId());
    }
}

class OrderService
{
    private OrderRepository repo = new MySQLRepo();
    private EmailService email = new SmtpEmail();
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type MySQLRepo struct{}

func (r *MySQLRepo) Save(order *Order) {
	fmt.Println("MySQL saving order " + order.GetID())
}

type SmtpEmail struct{}

func (s *SmtpEmail) SendConfirmation(order *Order) {
	fmt.Println("SMTP sending confirmation for order " + order.GetID())
}

type OrderService struct {
	repo  OrderRepository
	email EmailService
}

func NewOrderService() *OrderService {
	return &OrderService{repo: &MySQLRepo{}, email: &SmtpEmail{}}
}

func main() {
	service := NewOrderService()
	_ = service
	fmt.Println("OrderService created with hardcoded field-initialized dependencies.")
}
```

Here, `OrderService` directly calls `new MySQLRepo()` and `new SmtpEmail()`. This means it is tightly coupled to those specific implementations.

If tomorrow you want to use `PostgreSQLRepo` instead of `MySQLRepo`, or `SendGridEmail` instead of `SmtpEmail`, you must modify the `OrderService` code itself. The service is responsible for both processing orders and creating dependencies, which is not ideal.

---

### 2. With DI (Dependency Injection)

In the right diagram, an Injector** (caller, framework, or container) creates the dependencies and passes them to `OrderService`.

**javascript**

```javascript
OrderRepository repo = new MySQLRepo();
EmailService email = new SmtpEmail();

OrderService service = new OrderService(repo, email);
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class MySQLRepo(OrderRepository):
    def save(self, order):
        print(f"MySQL saving order {order.get_id()}")


class SmtpEmail(EmailService):
    def send_confirmation(self, order):
        print(f"SMTP sending confirmation for order {order.get_id()}")


class OrderService:
    def __init__(self, repo, email):
        self.repo = repo
        self.email = email


if __name__ == "__main__":
    repo = MySQLRepo()
    email = SmtpEmail()

    service = OrderService(repo, email)
    print("OrderService constructed with injected dependencies.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderRepository repo = new MySQLRepo();
        EmailService email = new SmtpEmail();

        OrderService service = new OrderService(repo, email);
        System.out.println("OrderService constructed with injected dependencies.");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class MySQLRepo implements OrderRepository {
    @Override
    public void save(Order order) {
        System.out.println("MySQL saving order " + order.getId());
    }
}

class SmtpEmail implements EmailService {
    @Override
    public void sendConfirmation(Order order) {
        System.out.println("SMTP sending confirmation for order " + order.getId());
    }
}

class OrderService {
    private final OrderRepository repo;
    private final EmailService email;

    public OrderService(OrderRepository repo, EmailService email) {
        this.repo = repo;
        this.email = email;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class MySQLRepo : public OrderRepository {
public:
    void save(Order& order) override {
        cout << "MySQL saving order " << order.getId() << endl;
    }
};

class SmtpEmail : public EmailService {
public:
    void sendConfirmation(Order& order) override {
        cout << "SMTP sending confirmation for order " << order.getId() << endl;
    }
};

class OrderService {
    OrderRepository& repo;
    EmailService& email;
public:
    OrderService(OrderRepository& repo, EmailService& email) : repo(repo), email(email) {}
};

int main() {
    MySQLRepo repo;
    SmtpEmail email;

    OrderService service(repo, email);
    cout << "OrderService constructed with injected dependencies." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderRepository repo = new MySQLRepo();
        EmailService email = new SmtpEmail();

        OrderService service = new OrderService(repo, email);
        Console.WriteLine("OrderService constructed with injected dependencies.");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class MySQLRepo : OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("MySQL saving order " + order.GetId());
    }
}

class SmtpEmail : EmailService
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("SMTP sending confirmation for order " + order.GetId());
    }
}

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService email;

    public OrderService(OrderRepository repo, EmailService email)
    {
        this.repo = repo;
        this.email = email;
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type MySQLRepo struct{}

func (r *MySQLRepo) Save(order *Order) {
	fmt.Println("MySQL saving order " + order.GetID())
}

type SmtpEmail struct{}

func (s *SmtpEmail) SendConfirmation(order *Order) {
	fmt.Println("SMTP sending confirmation for order " + order.GetID())
}

type OrderService struct {
	repo  OrderRepository
	email EmailService
}

func NewOrderService(repo OrderRepository, email EmailService) *OrderService {
	return &OrderService{repo: repo, email: email}
}

func main() {
	var repo OrderRepository = &MySQLRepo{}
	var email EmailService = &SmtpEmail{}

	service := NewOrderService(repo, email)
	_ = service
	fmt.Println("OrderService constructed with injected dependencies.")
}
```

Now `OrderService` does not know or care which implementation it receives. It only knows it needs an `OrderRepository` and an `EmailService`.

If you later switch to `PostgreSQLRepo` or `SendGridEmail`, only the injector code changes. `OrderService` remains untouched.

- Without DI:**

OrderService

"I'll create my own dependencies."

- With DI:**

OrderService

"Tell me what dependencies to use, and I'll use them."

That's why DI gives **loose coupling**, **easy testing**, and **easy replacement of implementations**.

---

#### **With Dependency Injection: Dependencies Are Received, Not Created**

**javascript**

```javascript
public class OrderService {

    private final OrderRepository repo;
    private final EmailService    emailService;

    // Dependencies injected via constructor
    public OrderService(OrderRepository repo, EmailService emailService) {
        this.repo         = repo;
        this.emailService = emailService;
    }

    public void placeOrder(Order order) {
        repo.save(order);
        emailService.sendConfirmation(order);
    }
}

// Caller decides which implementations to use

OrderService service = new OrderService(
    new MySQLOrderRepository(),
    new SmtpEmailService()
);
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"SQL INSERT for order {order.get_id()}")


class SmtpEmailService(EmailService):
    def send_confirmation(self, order):
        print(f"Sending email confirmation for order {order.get_id()}")


class OrderService:
    # Dependencies injected via constructor
    def __init__(self, repo, email_service):
        self.repo = repo
        self.email_service = email_service

    def place_order(self, order):
        self.repo.save(order)
        self.email_service.send_confirmation(order)


if __name__ == "__main__":
    # Caller decides which implementations to use
    service = OrderService(MySQLOrderRepository(), SmtpEmailService())

    service.place_order(Order("O-1"))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Caller decides which implementations to use
        OrderService service = new OrderService(
            new MySQLOrderRepository(),
            new SmtpEmailService()
        );

        service.placeOrder(new Order("O-1"));
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class MySQLOrderRepository implements OrderRepository {
    @Override
    public void save(Order order) {
        System.out.println("SQL INSERT for order " + order.getId());
    }
}

class SmtpEmailService implements EmailService {
    @Override
    public void sendConfirmation(Order order) {
        System.out.println("Sending email confirmation for order " + order.getId());
    }
}

class OrderService {

    private final OrderRepository repo;
    private final EmailService    emailService;

    // Dependencies injected via constructor
    public OrderService(OrderRepository repo, EmailService emailService) {
        this.repo         = repo;
        this.emailService = emailService;
    }

    public void placeOrder(Order order) {
        repo.save(order);
        emailService.sendConfirmation(order);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override {
        cout << "SQL INSERT for order " << order.getId() << endl;
    }
};

class SmtpEmailService : public EmailService {
public:
    void sendConfirmation(Order& order) override {
        cout << "Sending email confirmation for order " << order.getId() << endl;
    }
};

class OrderService {
    OrderRepository& repo;
    EmailService& emailService;
public:
    // Dependencies injected via constructor
    OrderService(OrderRepository& repo, EmailService& emailService) : repo(repo), emailService(emailService) {}

    void placeOrder(Order& order) {
        repo.save(order);
        emailService.sendConfirmation(order);
    }
};

int main() {
    // Caller decides which implementations to use
    MySQLOrderRepository repo;
    SmtpEmailService email;
    OrderService service(repo, email);

    Order order("O-1");
    service.placeOrder(order);
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        // Caller decides which implementations to use
        OrderService service = new OrderService(
            new MySQLOrderRepository(),
            new SmtpEmailService()
        );

        service.PlaceOrder(new Order("O-1"));
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order)
    {
        Console.WriteLine("SQL INSERT for order " + order.GetId());
    }
}

class SmtpEmailService : EmailService
{
    public void SendConfirmation(Order order)
    {
        Console.WriteLine("Sending email confirmation for order " + order.GetId());
    }
}

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService emailService;

    // Dependencies injected via constructor
    public OrderService(OrderRepository repo, EmailService emailService)
    {
        this.repo = repo;
        this.emailService = emailService;
    }

    public void PlaceOrder(Order order)
    {
        repo.Save(order);
        emailService.SendConfirmation(order);
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("SQL INSERT for order " + order.GetID())
}

type SmtpEmailService struct{}

func (s *SmtpEmailService) SendConfirmation(order *Order) {
	fmt.Println("Sending email confirmation for order " + order.GetID())
}

type OrderService struct {
	repo         OrderRepository
	emailService EmailService
}

// Dependencies injected via constructor
func NewOrderService(repo OrderRepository, emailService EmailService) *OrderService {
	return &OrderService{repo: repo, emailService: emailService}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.repo.Save(order)
	s.emailService.SendConfirmation(order)
}

func main() {
	// Caller decides which implementations to use
	service := NewOrderService(
		&MySQLOrderRepository{},
		&SmtpEmailService{},
	)

	service.PlaceOrder(NewOrder("O-1"))
}
```

In this example, **OrderService no longer creates its own dependencies**. Instead, it simply says:

> "To work properly, I need an OrderRepository and an EmailService."

When the application starts, some other code creates those objects and hands them to `OrderService`.

Because of this, `OrderService` focuses only on its actual job: **processing orders**. It doesn't need to know whether orders are stored in MySQL, PostgreSQL, MongoDB, or anywhere else. It also doesn't care whether emails are sent using SMTP, SendGrid, or another provider.

This makes the class **loosely coupled** because it depends on abstractions, not specific implementations. If you want to change the database or email provider later, you can do so without modifying `OrderService`.

The main idea is:

> **OrderService declares what it needs, but someone else provides it.**

That's **Dependency Injection.**

---

## 3. Three Types of Injection

There are three ways to inject a dependency into a class. Each has trade-offs.

### 1. Constructor Injection: Recommended

Dependencies are passed through the constructor. The object is ready to use from the moment it's created. Makes dependencies explicit and visible you can see everything the class needs just by reading its constructor signature.

**javascript**

```javascript
public class OrderService {
    private final OrderRepository repo;
    private final EmailService    emailService;

    // All dependencies visible, required, and final — immutable after construction
    public OrderService(OrderRepository repo, EmailService emailService) {
        this.repo         = Objects.requireNonNull(repo);
        this.emailService = Objects.requireNonNull(emailService);
    }
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class OrderService:
    # All dependencies visible, required, and immutable after construction
    def __init__(self, repo, email_service):
        if repo is None:
            raise ValueError("repo must not be None")
        if email_service is None:
            raise ValueError("email_service must not be None")
        self.repo = repo
        self.email_service = email_service


if __name__ == "__main__":
    print("OrderService requires non-null dependencies.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("OrderService requires non-null dependencies.");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class OrderService {
    private final OrderRepository repo;
    private final EmailService    emailService;

    // All dependencies visible, required, and final - immutable after construction
    public OrderService(OrderRepository repo, EmailService emailService) {
        this.repo         = java.util.Objects.requireNonNull(repo);
        this.emailService = java.util.Objects.requireNonNull(emailService);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class OrderService {
    OrderRepository& repo;
    EmailService& emailService;
public:
    // All dependencies visible, required, and immutable after construction (references cannot be null)
    OrderService(OrderRepository& repo, EmailService& emailService) : repo(repo), emailService(emailService) {}
};

int main() {
    cout << "OrderService requires non-null dependencies." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("OrderService requires non-null dependencies.");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService emailService;

    // All dependencies visible, required, and readonly - immutable after construction
    public OrderService(OrderRepository repo, EmailService emailService)
    {
        if (repo == null) throw new ArgumentNullException("repo");
        if (emailService == null) throw new ArgumentNullException("emailService");
        this.repo = repo;
        this.emailService = emailService;
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type OrderService struct {
	repo         OrderRepository
	emailService EmailService
}

// All dependencies visible, required, and set once - immutable after construction
func NewOrderService(repo OrderRepository, emailService EmailService) *OrderService {
	if repo == nil {
		panic("repo must not be nil")
	}
	if emailService == nil {
		panic("emailService must not be nil")
	}
	return &OrderService{repo: repo, emailService: emailService}
}

func main() {
	fmt.Println("OrderService requires non-null dependencies.")
}
```

Constructor injection is almost always the best choice. Dependencies are`final`, the object is always fully initialised, and you can never call a method on a half-built object.

If a class has more than 3–4 constructor parameters, that's a smell that it has too many responsibilities  not a reason to switch to another injection type.

---

### 2. Setter Injection: Use sparingly

Dependencies are injected through setter methods after construction. Useful for optional dependencies or when you need to change a dependency at runtime.

**javascript**

```javascript
public class OrderService {
    private OrderRepository repo;
    private EmailService    emailService;  // optional — might be null

    public void setRepository(OrderRepository repo) {
        this.repo = repo;
    }
    public void setEmailService(EmailService emailService) {
        this.emailService = emailService;
    }
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class OrderService:
    def __init__(self):
        self.repo = None
        self.email_service = None  # optional - might be None

    def set_repository(self, repo):
        self.repo = repo

    def set_email_service(self, email_service):
        self.email_service = email_service


if __name__ == "__main__":
    service = OrderService()
    service.set_repository(None)
    print("OrderService dependencies set via setters.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        service.setRepository(null);
        System.out.println("OrderService dependencies set via setters.");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class OrderService {
    private OrderRepository repo;
    private EmailService    emailService;  // optional - might be null

    public void setRepository(OrderRepository repo) {
        this.repo = repo;
    }
    public void setEmailService(EmailService emailService) {
        this.emailService = emailService;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class OrderService {
    OrderRepository* repo = nullptr;
    EmailService* emailService = nullptr;  // optional - might be null
public:
    void setRepository(OrderRepository* repo) {
        this->repo = repo;
    }
    void setEmailService(EmailService* emailService) {
        this->emailService = emailService;
    }
};

int main() {
    OrderService service;
    service.setRepository(nullptr);
    cout << "OrderService dependencies set via setters." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        service.SetRepository(null);
        Console.WriteLine("OrderService dependencies set via setters.");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class OrderService
{
    private OrderRepository repo;
    private EmailService emailService;  // optional - might be null

    public void SetRepository(OrderRepository repo)
    {
        this.repo = repo;
    }
    public void SetEmailService(EmailService emailService)
    {
        this.emailService = emailService;
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type OrderService struct {
	repo         OrderRepository
	emailService EmailService // optional - might be nil
}

func (s *OrderService) SetRepository(repo OrderRepository) {
	s.repo = repo
}

func (s *OrderService) SetEmailService(emailService EmailService) {
	s.emailService = emailService
}

func main() {
	service := &OrderService{}
	service.SetRepository(nil)
	fmt.Println("OrderService dependencies set via setters.")
}
```

Setter injection allows a partially constructed object to be used before all dependencies are set.

If someone calls`placeOrder()`before`setRepository()`, you get a`NullPointerException`at runtime. Prefer constructor injection for required dependencies.

---

### 3. Interface (Method) Injection: Rarely used

The dependency is passed directly as a method parameter. Good for one-off uses where the dependency is only needed for that one call.

**javascript**

```javascript
public class OrderService {

    // Dependency passed per method call — useful for one-time use
    public void placeOrder(Order order, EmailService emailService) {
        repo.save(order);
        emailService.sendConfirmation(order);   // only used here
    }
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


class OrderService:
    def __init__(self):
        self.repo = None

    # Dependency passed per method call - useful for one-time use
    def place_order(self, order, email_service):
        self.repo.save(order)
        email_service.send_confirmation(order)  # only used here


if __name__ == "__main__":
    print("EmailService passed directly into placeOrder().")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("EmailService passed directly into placeOrder().");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

class OrderService {

    private OrderRepository repo;

    // Dependency passed per method call - useful for one-time use
    public void placeOrder(Order order, EmailService emailService) {
        repo.save(order);
        emailService.sendConfirmation(order);   // only used here
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class OrderService {
    OrderRepository* repo = nullptr;
public:
    // Dependency passed per method call - useful for one-time use
    void placeOrder(Order& order, EmailService& emailService) {
        repo->save(order);
        emailService.sendConfirmation(order);   // only used here
    }
};

int main() {
    cout << "EmailService passed directly into placeOrder()." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("EmailService passed directly into placeOrder().");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

class OrderService
{
    private OrderRepository repo;

    // Dependency passed per method call - useful for one-time use
    public void PlaceOrder(Order order, EmailService emailService)
    {
        repo.Save(order);
        emailService.SendConfirmation(order);   // only used here
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type OrderService struct {
	repo OrderRepository
}

// Dependency passed per method call - useful for one-time use
func (s *OrderService) PlaceOrder(order *Order, emailService EmailService) {
	s.repo.Save(order)
	emailService.SendConfirmation(order) // only used here
}

func main() {
	fmt.Println("EmailService passed directly into placeOrder().")
}
```

---

##### Constructor vs. Setter vs. Interface (Method) Injection

![image.png](../images/dependency/1781159345822-273376441.png)

---

## 4. Dependency Inversion Principle: The Why

DI is closely related to the **Dependency Inversion Principle (DIP)** the "D" in SOLID. It states:

**Dependency Inversion Principle (DIP)**

- High-level modules should not depend on low-level modules. Both should depend on abstractions.
- Abstractions should not depend on details. Details (implementations) should depend on abstractions.

In plain English: **depend on interfaces, not on concrete classes.**

---

### 1. Without DIP (Dependency Inversion Principle)

In the left side, **OrderService directly depends on MySQLOrderRepository**.

`OrderService → MySQLOrderRepository`

This means the high-level business logic (`OrderService`) is tightly connected to a specific database implementation (`MySQLOrderRepository`).

The problem is that if you later decide to switch from MySQL to PostgreSQL, you must modify `OrderService` itself because it knows too much about the concrete class it is using.

In simple words:

> OrderService says: "I specifically want MySQL."

This creates tight coupling and makes the code harder to maintain.

---

### 2. With DIP (Dependency Inversion Principle)

In the right side, **OrderService depends on the OrderRepository interface**, not on any specific implementation.

`OrderService → OrderRepository (interface)`

Now both `MySQLRepo` and `PostgresRepo` implement the same interface.

`OrderService` only knows:

> "I need something that behaves like an OrderRepository."

It doesn't care whether that repository is MySQL, PostgreSQL, MongoDB, or anything else.

Because of this, you can freely swap implementations without touching `OrderService`.

In simple words:

> OrderService says: "Give me any repository that follows the OrderRepository contract."

This creates loose coupling and makes the system flexible and easy to extend.

---

> **Note**
> 
> **ANALOGY: AN ELECTRICAL SOCKET**
> 
> Your phone charger plugs into a standard socket. The phone doesn't know if the electricity comes from coal, solar, or wind. 
> 
> It depends on the *interface* (socket standard) not the *implementation* (power source). Change the power source phone works fine. That's the Dependency Inversion Principle. The socket is your interface.

---

## 5. DI in Practice: Full Example

Let's build a complete example of an order service with proper DI from scratch interfaces, implementations, injection, and wiring.

**Step 1: Define interfaces (abstractions)**

**javascript**

```javascript
public interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(String id);
}

public interface EmailService {
    void sendConfirmation(Order order);
}

public interface Logger {
    void log(String message);
}
```

**python**

```python
from abc import ABC, abstractmethod


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order):
        pass

    @abstractmethod
    def find_by_id(self, id_):
        pass


class EmailService(ABC):
    @abstractmethod
    def send_confirmation(self, order):
        pass


class Logger(ABC):
    @abstractmethod
    def log(self, message):
        pass


if __name__ == "__main__":
    print("OrderRepository, EmailService, Logger interfaces defined.")
```

**java**

```java
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        System.out.println("OrderRepository, EmailService, Logger interfaces defined.");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(String id);
}

interface EmailService {
    void sendConfirmation(Order order);
}

interface Logger {
    void log(String message);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual Order* findById(const string& id) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class Logger {
public:
    virtual void log(const string& message) = 0;
    virtual ~Logger() = default;
};

int main() {
    cout << "OrderRepository, EmailService, Logger interfaces defined." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("OrderRepository, EmailService, Logger interfaces defined.");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository
{
    void Save(Order order);
    Order FindById(string id);
}

interface EmailService
{
    void SendConfirmation(Order order);
}

interface Logger
{
    void Log(string message);
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
	FindByID(id string) *Order
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type Logger interface {
	Log(message string)
}

func main() {
	fmt.Println("OrderRepository, EmailService, Logger interfaces defined.")
}
```

---

**Step 2: Concrete implementations**

**java**

```java
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        OrderRepository repo  = new MySQLOrderRepository();
        EmailService    email = new SmtpEmailService();
        Order order = new Order("O-1");
        repo.save(order);
        email.sendConfirmation(order);
        System.out.println("Order " + order.getId() + " saved and confirmed");
        System.out.println("findById returned a value: " + repo.findById("O-1").isPresent());
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(String id);
}

interface EmailService {
    void sendConfirmation(Order order);
}

interface Logger {
    void log(String message);
}

class MySQLOrderRepository implements OrderRepository {

    @Override public void save(Order order) { /* SQL INSERT */ }
    @Override public Optional<Order> findById(String id) { /* SQL SELECT */ return Optional.empty(); }
}

class SmtpEmailService implements EmailService {
    @Override public void sendConfirmation(Order order) { /* send email */ }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order):
        pass

    @abstractmethod
    def find_by_id(self, id_):
        pass


class EmailService(ABC):
    @abstractmethod
    def send_confirmation(self, order):
        pass


class Logger(ABC):
    @abstractmethod
    def log(self, message):
        pass


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        pass  # SQL INSERT

    def find_by_id(self, id_):
        return None  # SQL SELECT


class SmtpEmailService(EmailService):
    def send_confirmation(self, order):
        pass  # send email


def main():
    repo = MySQLOrderRepository()
    email = SmtpEmailService()
    order = Order("O-1")
    repo.save(order)
    email.send_confirmation(order)
    print(f"Order {order.get_id()} saved and confirmed")
    found = repo.find_by_id("O-1") is not None
    print(f"findById returned a value: {'true' if found else 'false'}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual Order* findById(const string& id) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { /* SQL INSERT */ }
    Order* findById(const string& id) override { /* SQL SELECT */ return nullptr; }
};

class SmtpEmailService : public EmailService {
public:
    void sendConfirmation(Order& order) override { /* send email */ }
};

int main() {
    MySQLOrderRepository mysqlRepo;
    SmtpEmailService smtpEmail;
    OrderRepository& repo = mysqlRepo;
    EmailService& email = smtpEmail;
    Order order("O-1");
    repo.save(order);
    email.sendConfirmation(order);
    cout << "Order " << order.getId() << " saved and confirmed" << endl;
    cout << "findById returned a value: " << (repo.findById("O-1") != nullptr ? "true" : "false") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderRepository repo = new MySQLOrderRepository();
        EmailService email = new SmtpEmailService();
        Order order = new Order("O-1");
        repo.Save(order);
        email.SendConfirmation(order);
        Console.WriteLine("Order " + order.GetId() + " saved and confirmed");
        Console.WriteLine("findById returned a value: " + (repo.FindById("O-1") != null ? "true" : "false"));
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository
{
    void Save(Order order);
    Order FindById(string id);
}

interface EmailService
{
    void SendConfirmation(Order order);
}

interface Logger
{
    void Log(string message);
}

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order) { /* SQL INSERT */ }
    public Order FindById(string id) { /* SQL SELECT */ return null; }
}

class SmtpEmailService : EmailService
{
    public void SendConfirmation(Order order) { /* send email */ }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
	FindByID(id string) *Order
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type Logger interface {
	Log(message string)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) { /* SQL INSERT */ }

func (r *MySQLOrderRepository) FindByID(id string) *Order { /* SQL SELECT */ return nil }

type SmtpEmailService struct{}

func (s *SmtpEmailService) SendConfirmation(order *Order) { /* send email */ }

func main() {
	var repo OrderRepository = &MySQLOrderRepository{}
	var email EmailService = &SmtpEmailService{}
	order := NewOrder("O-1")
	repo.Save(order)
	email.SendConfirmation(order)
	fmt.Println("Order " + order.GetID() + " saved and confirmed")
	fmt.Printf("findById returned a value: %t\n", repo.FindByID("O-1") != nil)
}
```

---

**Step 3: Service depends on interfaces, not implementations**

**java**

```java
import java.util.Objects;
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new MySQLOrderRepository(), new SmtpEmailService(), new ConsoleLogger());
        service.placeOrder(new Order("O-1"));
    }
}

class OrderService {

    private final OrderRepository repo;
    private final EmailService    email;
    private final Logger          logger;

    // Constructor injection — all three are required
    public OrderService(OrderRepository repo, EmailService email, Logger logger) {
        this.repo   = Objects.requireNonNull(repo,   "repo required");
        this.email  = Objects.requireNonNull(email,  "email required");
        this.logger = Objects.requireNonNull(logger, "logger required");
    }

    public void placeOrder(Order order) {
        logger.log("Placing order: " + order.getId());
        repo.save(order);
        email.sendConfirmation(order);
        logger.log("Order placed successfully");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(String id);
}

interface EmailService {
    void sendConfirmation(Order order);
}

interface Logger {
    void log(String message);
}

class MySQLOrderRepository implements OrderRepository {
    @Override public void save(Order order) { System.out.println("SQL INSERT for order " + order.getId()); }
    @Override public Optional<Order> findById(String id) { return Optional.empty(); }
}

class SmtpEmailService implements EmailService {
    @Override public void sendConfirmation(Order order) { System.out.println("Sending email confirmation for order " + order.getId()); }
}

class ConsoleLogger implements Logger {
    @Override public void log(String message) { System.out.println("LOG: " + message); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order):
        pass

    @abstractmethod
    def find_by_id(self, id_):
        pass


class EmailService(ABC):
    @abstractmethod
    def send_confirmation(self, order):
        pass


class Logger(ABC):
    @abstractmethod
    def log(self, message):
        pass


class OrderService:
    # Constructor injection - all three are required
    def __init__(self, repo, email, logger):
        if repo is None:
            raise ValueError("repo required")
        if email is None:
            raise ValueError("email required")
        if logger is None:
            raise ValueError("logger required")
        self.repo = repo
        self.email = email
        self.logger = logger

    def place_order(self, order):
        self.logger.log(f"Placing order: {order.get_id()}")
        self.repo.save(order)
        self.email.send_confirmation(order)
        self.logger.log("Order placed successfully")


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"SQL INSERT for order {order.get_id()}")

    def find_by_id(self, id_):
        return None


class SmtpEmailService(EmailService):
    def send_confirmation(self, order):
        print(f"Sending email confirmation for order {order.get_id()}")


class ConsoleLogger(Logger):
    def log(self, message):
        print(f"LOG: {message}")


def main():
    service = OrderService(MySQLOrderRepository(), SmtpEmailService(), ConsoleLogger())
    service.place_order(Order("O-1"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual Order* findById(const string& id) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class Logger {
public:
    virtual void log(const string& message) = 0;
    virtual ~Logger() = default;
};

class OrderService {
    OrderRepository& repo;
    EmailService& email;
    Logger& logger;
public:
    // Constructor injection - all three are required (references cannot be null)
    OrderService(OrderRepository& repo, EmailService& email, Logger& logger)
        : repo(repo), email(email), logger(logger) {}

    void placeOrder(Order& order) {
        logger.log("Placing order: " + order.getId());
        repo.save(order);
        email.sendConfirmation(order);
        logger.log("Order placed successfully");
    }
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "SQL INSERT for order " << order.getId() << endl; }
    Order* findById(const string& id) override { return nullptr; }
};

class SmtpEmailService : public EmailService {
public:
    void sendConfirmation(Order& order) override { cout << "Sending email confirmation for order " << order.getId() << endl; }
};

class ConsoleLogger : public Logger {
public:
    void log(const string& message) override { cout << "LOG: " << message << endl; }
};

int main() {
    MySQLOrderRepository repo;
    SmtpEmailService email;
    ConsoleLogger logger;
    OrderService service(repo, email, logger);
    Order order("O-1");
    service.placeOrder(order);
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new MySQLOrderRepository(), new SmtpEmailService(), new ConsoleLogger());
        service.PlaceOrder(new Order("O-1"));
    }
}

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService email;
    private readonly Logger logger;

    // Constructor injection - all three are required
    public OrderService(OrderRepository repo, EmailService email, Logger logger)
    {
        if (repo == null) throw new ArgumentNullException("repo", "repo required");
        if (email == null) throw new ArgumentNullException("email", "email required");
        if (logger == null) throw new ArgumentNullException("logger", "logger required");
        this.repo = repo;
        this.email = email;
        this.logger = logger;
    }

    public void PlaceOrder(Order order)
    {
        logger.Log("Placing order: " + order.GetId());
        repo.Save(order);
        email.SendConfirmation(order);
        logger.Log("Order placed successfully");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository
{
    void Save(Order order);
    Order FindById(string id);
}

interface EmailService
{
    void SendConfirmation(Order order);
}

interface Logger
{
    void Log(string message);
}

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order) { Console.WriteLine("SQL INSERT for order " + order.GetId()); }
    public Order FindById(string id) { return null; }
}

class SmtpEmailService : EmailService
{
    public void SendConfirmation(Order order) { Console.WriteLine("Sending email confirmation for order " + order.GetId()); }
}

class ConsoleLogger : Logger
{
    public void Log(string message) { Console.WriteLine("LOG: " + message); }
}
```

**go**

```go
package main

import "fmt"

type OrderService struct {
	repo   OrderRepository
	email  EmailService
	logger Logger
}

// Constructor injection - all three are required
func NewOrderService(repo OrderRepository, email EmailService, logger Logger) *OrderService {
	if repo == nil {
		panic("repo required")
	}
	if email == nil {
		panic("email required")
	}
	if logger == nil {
		panic("logger required")
	}
	return &OrderService{repo: repo, email: email, logger: logger}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.logger.Log("Placing order: " + order.GetID())
	s.repo.Save(order)
	s.email.SendConfirmation(order)
	s.logger.Log("Order placed successfully")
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

type OrderRepository interface {
	Save(order *Order)
	FindByID(id string) *Order
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type Logger interface {
	Log(message string)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("SQL INSERT for order " + order.GetID())
}

func (r *MySQLOrderRepository) FindByID(id string) *Order {
	return nil
}

type SmtpEmailService struct{}

func (s *SmtpEmailService) SendConfirmation(order *Order) {
	fmt.Println("Sending email confirmation for order " + order.GetID())
}

type ConsoleLogger struct{}

func (l *ConsoleLogger) Log(message string) {
	fmt.Println("LOG: " + message)
}

func main() {
	service := NewOrderService(&MySQLOrderRepository{}, &SmtpEmailService{}, &ConsoleLogger{})
	service.PlaceOrder(NewOrder("O-1"))
}
```

---

**Step 4: Wire everything together (manual DI / composition root)**

**java**

```java
import java.util.Objects;
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        Application.main(args);
    }
}

class Application {

    public static void main(String[] args) {

        // Create dependencies
        OrderRepository repo   = new MySQLOrderRepository();
        EmailService    email  = new SmtpEmailService();
        Logger          logger = new ConsoleLogger();

        // Inject them
        OrderService service = new OrderService(repo, email, logger);

        // Use the service
        Order someOrder = new Order("O-1");
        service.placeOrder(someOrder);
    }
}

class OrderService {

    private final OrderRepository repo;
    private final EmailService    email;
    private final Logger          logger;

    // Constructor injection — all three are required
    public OrderService(OrderRepository repo, EmailService email, Logger logger) {
        this.repo   = Objects.requireNonNull(repo,   "repo required");
        this.email  = Objects.requireNonNull(email,  "email required");
        this.logger = Objects.requireNonNull(logger, "logger required");
    }

    public void placeOrder(Order order) {
        logger.log("Placing order: " + order.getId());
        repo.save(order);
        email.sendConfirmation(order);
        logger.log("Order placed successfully");
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(String id);
}

interface EmailService {
    void sendConfirmation(Order order);
}

interface Logger {
    void log(String message);
}

class MySQLOrderRepository implements OrderRepository {
    @Override public void save(Order order) { System.out.println("SQL INSERT for order " + order.getId()); }
    @Override public Optional<Order> findById(String id) { return Optional.empty(); }
}

class SmtpEmailService implements EmailService {
    @Override public void sendConfirmation(Order order) { System.out.println("Sending email confirmation for order " + order.getId()); }
}

class ConsoleLogger implements Logger {
    @Override public void log(String message) { System.out.println("LOG: " + message); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order):
        pass

    @abstractmethod
    def find_by_id(self, id_):
        pass


class EmailService(ABC):
    @abstractmethod
    def send_confirmation(self, order):
        pass


class Logger(ABC):
    @abstractmethod
    def log(self, message):
        pass


class OrderService:
    # Constructor injection - all three are required
    def __init__(self, repo, email, logger):
        if repo is None:
            raise ValueError("repo required")
        if email is None:
            raise ValueError("email required")
        if logger is None:
            raise ValueError("logger required")
        self.repo = repo
        self.email = email
        self.logger = logger

    def place_order(self, order):
        self.logger.log(f"Placing order: {order.get_id()}")
        self.repo.save(order)
        self.email.send_confirmation(order)
        self.logger.log("Order placed successfully")


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"SQL INSERT for order {order.get_id()}")

    def find_by_id(self, id_):
        return None


class SmtpEmailService(EmailService):
    def send_confirmation(self, order):
        print(f"Sending email confirmation for order {order.get_id()}")


class ConsoleLogger(Logger):
    def log(self, message):
        print(f"LOG: {message}")


def main():
    # Create dependencies
    repo = MySQLOrderRepository()
    email = SmtpEmailService()
    logger = ConsoleLogger()

    # Inject them
    service = OrderService(repo, email, logger)

    # Use the service
    some_order = Order("O-1")
    service.place_order(some_order)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual Order* findById(const string& id) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class Logger {
public:
    virtual void log(const string& message) = 0;
    virtual ~Logger() = default;
};

class OrderService {
    OrderRepository& repo;
    EmailService& email;
    Logger& logger;
public:
    // Constructor injection - all three are required (references cannot be null)
    OrderService(OrderRepository& repo, EmailService& email, Logger& logger)
        : repo(repo), email(email), logger(logger) {}

    void placeOrder(Order& order) {
        logger.log("Placing order: " + order.getId());
        repo.save(order);
        email.sendConfirmation(order);
        logger.log("Order placed successfully");
    }
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "SQL INSERT for order " << order.getId() << endl; }
    Order* findById(const string& id) override { return nullptr; }
};

class SmtpEmailService : public EmailService {
public:
    void sendConfirmation(Order& order) override { cout << "Sending email confirmation for order " << order.getId() << endl; }
};

class ConsoleLogger : public Logger {
public:
    void log(const string& message) override { cout << "LOG: " << message << endl; }
};

int main() {

    // Create dependencies
    MySQLOrderRepository repo;
    SmtpEmailService email;
    ConsoleLogger logger;

    // Inject them
    OrderService service(repo, email, logger);

    // Use the service
    Order someOrder("O-1");
    service.placeOrder(someOrder);
    return 0;
}
```

**csharp**

```csharp
using System;

class Application
{
    public static void Main(string[] args)
    {
        // Create dependencies
        OrderRepository repo = new MySQLOrderRepository();
        EmailService email = new SmtpEmailService();
        Logger logger = new ConsoleLogger();

        // Inject them
        OrderService service = new OrderService(repo, email, logger);

        // Use the service
        Order someOrder = new Order("O-1");
        service.PlaceOrder(someOrder);
    }
}

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService email;
    private readonly Logger logger;

    // Constructor injection - all three are required
    public OrderService(OrderRepository repo, EmailService email, Logger logger)
    {
        if (repo == null) throw new ArgumentNullException("repo", "repo required");
        if (email == null) throw new ArgumentNullException("email", "email required");
        if (logger == null) throw new ArgumentNullException("logger", "logger required");
        this.repo = repo;
        this.email = email;
        this.logger = logger;
    }

    public void PlaceOrder(Order order)
    {
        logger.Log("Placing order: " + order.GetId());
        repo.Save(order);
        email.SendConfirmation(order);
        logger.Log("Order placed successfully");
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository
{
    void Save(Order order);
    Order FindById(string id);
}

interface EmailService
{
    void SendConfirmation(Order order);
}

interface Logger
{
    void Log(string message);
}

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order) { Console.WriteLine("SQL INSERT for order " + order.GetId()); }
    public Order FindById(string id) { return null; }
}

class SmtpEmailService : EmailService
{
    public void SendConfirmation(Order order) { Console.WriteLine("Sending email confirmation for order " + order.GetId()); }
}

class ConsoleLogger : Logger
{
    public void Log(string message) { Console.WriteLine("LOG: " + message); }
}
```

**go**

```go
package main

import "fmt"

type OrderService struct {
	repo   OrderRepository
	email  EmailService
	logger Logger
}

// Constructor injection - all three are required
func NewOrderService(repo OrderRepository, email EmailService, logger Logger) *OrderService {
	if repo == nil {
		panic("repo required")
	}
	if email == nil {
		panic("email required")
	}
	if logger == nil {
		panic("logger required")
	}
	return &OrderService{repo: repo, email: email, logger: logger}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.logger.Log("Placing order: " + order.GetID())
	s.repo.Save(order)
	s.email.SendConfirmation(order)
	s.logger.Log("Order placed successfully")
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

type OrderRepository interface {
	Save(order *Order)
	FindByID(id string) *Order
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type Logger interface {
	Log(message string)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("SQL INSERT for order " + order.GetID())
}

func (r *MySQLOrderRepository) FindByID(id string) *Order {
	return nil
}

type SmtpEmailService struct{}

func (s *SmtpEmailService) SendConfirmation(order *Order) {
	fmt.Println("Sending email confirmation for order " + order.GetID())
}

type ConsoleLogger struct{}

func (l *ConsoleLogger) Log(message string) {
	fmt.Println("LOG: " + message)
}

func main() {
	// Create dependencies
	var repo OrderRepository = &MySQLOrderRepository{}
	var email EmailService = &SmtpEmailService{}
	var logger Logger = &ConsoleLogger{}

	// Inject them
	service := NewOrderService(repo, email, logger)

	// Use the service
	someOrder := NewOrder("O-1")
	service.PlaceOrder(someOrder)
}
```

Notice: `OrderService` has zero `new` keywords. It doesn't know or care where its dependencies come from. Swap MySQL for Postgres, SMTP for SendGrid, ConsoleLogger for a file logger `OrderService`is untouched.

---

## 6. DI Containers: Spring and Beyond

Manually wiring up every dependency works fine for small applications. But a large system might have hundreds of classes manually managing all those connections becomes tedious and error-prone. This is where a **DI container** (also called an IoC container) helps.

A DI container is a framework that automatically creates objects, figures out their dependencies, and injects them you just declare what you need.

> **Note**
> 
> **ANALOGY: A WIRING SERVICE**
> 
> Manual DI is like wiring every appliance in your house yourself you plug each thing into the right socket. 
> 
> A DI container is like an electrician who looks at the blueprint, figures out which socket each appliance needs, and wires it all up for you. You just describe what each room needs.

**Spring Boot: the most common Java DI container**

**java**

```java
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        Application.main(args);
    }
}

@interface Repository {}
@interface Service {}
@interface SpringBootApplication {}

class SpringApplication {
    static void run(Class<?> appClass, String[] args) {
        OrderRepository repo  = new MySQLOrderRepository();
        EmailService    email = new SmtpEmailService();
        OrderService service = new OrderService(repo, email);
        System.out.println("Container wired OrderService with MySQLOrderRepository and SmtpEmailService");
        service.placeOrder(new Order("O-1"));
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }
interface EmailService { void sendConfirmation(Order order); }

@Repository
class MySQLOrderRepository implements OrderRepository {
    // Spring creates this and registers it
    @Override public void save(Order order) { System.out.println("SQL INSERT for order " + order.getId()); }
}

@Service
class SmtpEmailService implements EmailService {
    @Override public void sendConfirmation(Order order) { System.out.println("Sending email confirmation for order " + order.getId()); }
}

@Service
class OrderService {
    private final OrderRepository repo;
    private final EmailService    email;

    // Spring sees this constructor and injects automatically
    public OrderService(OrderRepository repo, EmailService email) {
        this.repo  = repo;
        this.email = email;
    }

    public void placeOrder(Order order) {
        repo.save(order);
        email.sendConfirmation(order);
    }
}

// Spring wires it all up — no manual new() anywhere in your code
@SpringBootApplication
class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```

**python**

```python
def repository(cls):
    return cls


def service(cls):
    return cls


def spring_boot_application(cls):
    return cls


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class EmailService:
    def send_confirmation(self, order):
        pass


@repository
class MySQLOrderRepository(OrderRepository):
    # Spring creates this and registers it
    def save(self, order):
        print(f"SQL INSERT for order {order.get_id()}")


@service
class SmtpEmailService(EmailService):
    def send_confirmation(self, order):
        print(f"Sending email confirmation for order {order.get_id()}")


@service
class OrderService:
    # Spring sees this constructor and injects automatically
    def __init__(self, repo, email):
        self.repo = repo
        self.email = email

    def place_order(self, order):
        self.repo.save(order)
        self.email.send_confirmation(order)


class SpringApplication:
    @staticmethod
    def run(app_class):
        repo = MySQLOrderRepository()
        email = SmtpEmailService()
        order_service = OrderService(repo, email)
        print("Container wired OrderService with MySQLOrderRepository and SmtpEmailService")
        order_service.place_order(Order("O-1"))


# Spring wires it all up - no manual new() anywhere in your code
@spring_boot_application
class Application:
    @staticmethod
    def main():
        SpringApplication.run(Application)


if __name__ == "__main__":
    Application.main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

// @Repository (a container would create this and register it automatically)
class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "SQL INSERT for order " << order.getId() << endl; }
};

class SmtpEmailService : public EmailService {
public:
    void sendConfirmation(Order& order) override { cout << "Sending email confirmation for order " << order.getId() << endl; }
};

// @Service (a container would see this constructor and inject automatically)
class OrderService {
    OrderRepository& repo;
    EmailService& email;
public:
    OrderService(OrderRepository& repo, EmailService& email)
        : repo(repo), email(email) {}

    void placeOrder(Order& order) {
        repo.save(order);
        email.sendConfirmation(order);
    }
};

// A container wires it all up - C++ has no built-in equivalent, so this
// composition root still constructs everything by hand
class SpringApplication {
public:
    static void run() {
        MySQLOrderRepository repo;
        SmtpEmailService email;
        OrderService service(repo, email);
        cout << "Container wired OrderService with MySQLOrderRepository and SmtpEmailService" << endl;
        Order order("O-1");
        service.placeOrder(order);
    }
};

int main() {
    SpringApplication::run();
    return 0;
}
```

**csharp**

```csharp
using System;

class RepositoryAttribute : Attribute { }
class ServiceAttribute : Attribute { }
class SpringBootApplicationAttribute : Attribute { }

class SpringApplication
{
    public static void Run(Type appClass, string[] args)
    {
        OrderRepository repo = new MySQLOrderRepository();
        EmailService email = new SmtpEmailService();
        OrderService service = new OrderService(repo, email);
        Console.WriteLine("Container wired OrderService with MySQLOrderRepository and SmtpEmailService");
        service.PlaceOrder(new Order("O-1"));
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }
interface EmailService { void SendConfirmation(Order order); }

[Repository]
class MySQLOrderRepository : OrderRepository
{
    // Spring creates this and registers it
    public void Save(Order order) { Console.WriteLine("SQL INSERT for order " + order.GetId()); }
}

[Service]
class SmtpEmailService : EmailService
{
    public void SendConfirmation(Order order) { Console.WriteLine("Sending email confirmation for order " + order.GetId()); }
}

[Service]
class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService email;

    // Spring sees this constructor and injects automatically
    public OrderService(OrderRepository repo, EmailService email)
    {
        this.repo = repo;
        this.email = email;
    }

    public void PlaceOrder(Order order)
    {
        repo.Save(order);
        email.SendConfirmation(order);
    }
}

// Spring wires it all up - no manual new() anywhere in your code
[SpringBootApplication]
class Application
{
    public static void Main(string[] args)
    {
        SpringApplication.Run(typeof(Application), args);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"os"
)

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("SQL INSERT for order " + order.GetID())
}

type SmtpEmailService struct{}

func (s *SmtpEmailService) SendConfirmation(order *Order) {
	fmt.Println("Sending email confirmation for order " + order.GetID())
}

type OrderService struct {
	repo  OrderRepository
	email EmailService
}

func NewOrderService(repo OrderRepository, email EmailService) *OrderService {
	return &OrderService{repo: repo, email: email}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.repo.Save(order)
	s.email.SendConfirmation(order)
}

type Application struct{}

func RunSpringApplication(app interface{}, args []string) {
	var repo OrderRepository = &MySQLOrderRepository{}
	var email EmailService = &SmtpEmailService{}
	service := NewOrderService(repo, email)
	fmt.Println("Container wired OrderService with MySQLOrderRepository and SmtpEmailService")
	service.PlaceOrder(NewOrder("O-1"))
}

func main() {
	RunSpringApplication(Application{}, os.Args)
}
```

##### How This Works

`MySQLOrderRepository` is marked with `@Repository`, so Spring automatically creates its object and stores it in the Spring container.

`OrderService` is marked with `@Service`, so Spring also creates an `OrderService` object.

When Spring sees the constructor requiring `OrderRepository` and `EmailService`, it automatically finds those objects and injects them.

As a result, `OrderService` receives all its dependencies without creating them itself. The class only focuses on business logic (`placeOrder()`), while Spring handles object creation and wiring.

**Key idea:**

> You never write `new MySQLOrderRepository()` or `new OrderService()` yourself. Spring creates the objects and injects dependencies automatically.

---

**IOC: INVERSION OF CONTROL**

DI containers implement a principle called **Inversion of Control (IoC)**. Normally your code calls a library.

With IoC, the framework calls your code it controls when objects are created, how they're wired, and when they're destroyed.

You give up control of the object lifecycle; the container manages it. This is the "Hollywood principle": *don't call us, we'll call you.*

---

## 7. Testing With DI:  The Biggest Win

The single most practical benefit of DI is testability. When dependencies are injected, you can swap real implementations for test doubles fakes, stubs, or mocks without changing any production code.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        new OrderServiceTest().placeOrder_savesOrderAndSendsEmail();
        System.out.println("placeOrder_savesOrderAndSendsEmail passed");
    }
}

@interface Test {}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository {
    void            save(Order order);
    Optional<Order> findById(String id);
}

interface EmailService {
    void sendConfirmation(Order order);
}

interface Logger {
    void log(String message);
}

class ConsoleLogger implements Logger {
    @Override public void log(String message) { System.out.println("LOG: " + message); }
}

class OrderService {

    private final OrderRepository repo;
    private final EmailService    email;
    private final Logger          logger;

    // Constructor injection — all three are required
    public OrderService(OrderRepository repo, EmailService email, Logger logger) {
        this.repo   = Objects.requireNonNull(repo,   "repo required");
        this.email  = Objects.requireNonNull(email,  "email required");
        this.logger = Objects.requireNonNull(logger, "logger required");
    }

    public void placeOrder(Order order) {
        logger.log("Placing order: " + order.getId());
        repo.save(order);
        email.sendConfirmation(order);
        logger.log("Order placed successfully");
    }
}

// Test doubles — implementations for testing only
class InMemoryOrderRepository implements OrderRepository {
    private final Map<String, Order> store = new HashMap<>();

    @Override public void save(Order order)          { store.put(order.getId(), order); }
    @Override public Optional<Order> findById(String id) { return Optional.ofNullable(store.get(id)); }
}

class FakeEmailService implements EmailService {
    public List<Order> sentConfirmations = new ArrayList<>();

    @Override public void sendConfirmation(Order order) {
        sentConfirmations.add(order);  // record it — no real email sent
    }
}

// Pure unit test — no database, no email, no network
class OrderServiceTest {

    @Test
    void placeOrder_savesOrderAndSendsEmail() {
        // Inject fakes instead of real implementations
        InMemoryOrderRepository fakeRepo  = new InMemoryOrderRepository();
        FakeEmailService        fakeEmail = new FakeEmailService();
        OrderService            service   = new OrderService(fakeRepo, fakeEmail, new ConsoleLogger());

        Order order = new Order("O-1");
        service.placeOrder(order);

        // Assert against the fake — no DB, no email server needed
        assertTrue(fakeRepo.findById("O-1").isPresent());
        assertEquals(1, fakeEmail.sentConfirmations.size());
    }

    static void assertTrue(boolean condition) {
        if (!condition) throw new AssertionError("expected true");
    }

    static void assertEquals(int expected, int actual) {
        if (expected != actual) throw new AssertionError("expected " + expected + " but was " + actual);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order):
        pass

    @abstractmethod
    def find_by_id(self, id_):
        pass


class EmailService(ABC):
    @abstractmethod
    def send_confirmation(self, order):
        pass


class Logger(ABC):
    @abstractmethod
    def log(self, message):
        pass


class ConsoleLogger(Logger):
    def log(self, message):
        print(f"LOG: {message}")


class OrderService:
    # Constructor injection - all three are required
    def __init__(self, repo, email, logger):
        if repo is None:
            raise ValueError("repo required")
        if email is None:
            raise ValueError("email required")
        if logger is None:
            raise ValueError("logger required")
        self.repo = repo
        self.email = email
        self.logger = logger

    def place_order(self, order):
        self.logger.log(f"Placing order: {order.get_id()}")
        self.repo.save(order)
        self.email.send_confirmation(order)
        self.logger.log("Order placed successfully")


# Test doubles - implementations for testing only
class InMemoryOrderRepository(OrderRepository):
    def __init__(self):
        self.store = {}

    def save(self, order):
        self.store[order.get_id()] = order

    def find_by_id(self, id_):
        return self.store.get(id_)


class FakeEmailService(EmailService):
    def __init__(self):
        self.sent_confirmations = []

    def send_confirmation(self, order):
        self.sent_confirmations.append(order)  # record it - no real email sent


# Pure unit test - no database, no email, no network
class OrderServiceTest:
    def place_order_saves_order_and_sends_email(self):
        # Inject fakes instead of real implementations
        fake_repo = InMemoryOrderRepository()
        fake_email = FakeEmailService()
        service = OrderService(fake_repo, fake_email, ConsoleLogger())

        order = Order("O-1")
        service.place_order(order)

        # Assert against the fake - no DB, no email server needed
        assert fake_repo.find_by_id("O-1") is not None
        assert len(fake_email.sent_confirmations) == 1


def main():
    OrderServiceTest().place_order_saves_order_and_sends_email()
    print("placeOrder_savesOrderAndSendsEmail passed")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>
#include <cassert>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual Order* findById(const string& id) = 0;
    virtual ~OrderRepository() = default;
};

class EmailService {
public:
    virtual void sendConfirmation(Order& order) = 0;
    virtual ~EmailService() = default;
};

class Logger {
public:
    virtual void log(const string& message) = 0;
    virtual ~Logger() = default;
};

class ConsoleLogger : public Logger {
public:
    void log(const string& message) override { cout << "LOG: " << message << endl; }
};

class OrderService {
    OrderRepository& repo;
    EmailService& email;
    Logger& logger;
public:
    // Constructor injection - all three are required (references cannot be null)
    OrderService(OrderRepository& repo, EmailService& email, Logger& logger)
        : repo(repo), email(email), logger(logger) {}

    void placeOrder(Order& order) {
        logger.log("Placing order: " + order.getId());
        repo.save(order);
        email.sendConfirmation(order);
        logger.log("Order placed successfully");
    }
};

// Test doubles - implementations for testing only
class InMemoryOrderRepository : public OrderRepository {
    unordered_map<string, Order> store;
public:
    void save(Order& order) override { store.insert_or_assign(order.getId(), order); }
    Order* findById(const string& id) override {
        auto it = store.find(id);
        return it != store.end() ? &it->second : nullptr;
    }
};

class FakeEmailService : public EmailService {
public:
    vector<Order> sentConfirmations;

    void sendConfirmation(Order& order) override {
        sentConfirmations.push_back(order);  // record it - no real email sent
    }
};

// Pure unit test - no database, no email, no network
void placeOrder_savesOrderAndSendsEmail() {
    // Inject fakes instead of real implementations
    InMemoryOrderRepository fakeRepo;
    FakeEmailService fakeEmail;
    ConsoleLogger consoleLogger;
    OrderService service(fakeRepo, fakeEmail, consoleLogger);

    Order order("O-1");
    service.placeOrder(order);

    // Assert against the fake - no DB, no email server needed
    assert(fakeRepo.findById("O-1") != nullptr);
    assert(fakeEmail.sentConfirmations.size() == 1);
}

int main() {
    placeOrder_savesOrderAndSendsEmail();
    cout << "placeOrder_savesOrderAndSendsEmail passed" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        new OrderServiceTest().PlaceOrder_SavesOrderAndSendsEmail();
        Console.WriteLine("placeOrder_savesOrderAndSendsEmail passed");
    }
}

class TestAttribute : Attribute { }

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository
{
    void Save(Order order);
    Order FindById(string id);
}

interface EmailService
{
    void SendConfirmation(Order order);
}

interface Logger
{
    void Log(string message);
}

class ConsoleLogger : Logger
{
    public void Log(string message) { Console.WriteLine("LOG: " + message); }
}

class OrderService
{
    private readonly OrderRepository repo;
    private readonly EmailService email;
    private readonly Logger logger;

    // Constructor injection - all three are required
    public OrderService(OrderRepository repo, EmailService email, Logger logger)
    {
        if (repo == null) throw new ArgumentNullException("repo", "repo required");
        if (email == null) throw new ArgumentNullException("email", "email required");
        if (logger == null) throw new ArgumentNullException("logger", "logger required");
        this.repo = repo;
        this.email = email;
        this.logger = logger;
    }

    public void PlaceOrder(Order order)
    {
        logger.Log("Placing order: " + order.GetId());
        repo.Save(order);
        email.SendConfirmation(order);
        logger.Log("Order placed successfully");
    }
}

// Test doubles - implementations for testing only
class InMemoryOrderRepository : OrderRepository
{
    private readonly Dictionary<string, Order> store = new Dictionary<string, Order>();

    public void Save(Order order) { store[order.GetId()] = order; }
    public Order FindById(string id)
    {
        Order order;
        return store.TryGetValue(id, out order) ? order : null;
    }
}

class FakeEmailService : EmailService
{
    public List<Order> SentConfirmations = new List<Order>();

    public void SendConfirmation(Order order)
    {
        SentConfirmations.Add(order);  // record it - no real email sent
    }
}

// Pure unit test - no database, no email, no network
class OrderServiceTest
{
    [Test]
    public void PlaceOrder_SavesOrderAndSendsEmail()
    {
        // Inject fakes instead of real implementations
        InMemoryOrderRepository fakeRepo = new InMemoryOrderRepository();
        FakeEmailService fakeEmail = new FakeEmailService();
        OrderService service = new OrderService(fakeRepo, fakeEmail, new ConsoleLogger());

        Order order = new Order("O-1");
        service.PlaceOrder(order);

        // Assert against the fake - no DB, no email server needed
        AssertTrue(fakeRepo.FindById("O-1") != null);
        AssertEquals(1, fakeEmail.SentConfirmations.Count);
    }

    static void AssertTrue(bool condition)
    {
        if (!condition) throw new Exception("expected true");
    }

    static void AssertEquals(int expected, int actual)
    {
        if (expected != actual) throw new Exception("expected " + expected + " but was " + actual);
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
	FindByID(id string) *Order
}

type EmailService interface {
	SendConfirmation(order *Order)
}

type Logger interface {
	Log(message string)
}

type ConsoleLogger struct{}

func (l *ConsoleLogger) Log(message string) {
	fmt.Println("LOG: " + message)
}

type OrderService struct {
	repo   OrderRepository
	email  EmailService
	logger Logger
}

// Constructor injection - all three are required
func NewOrderService(repo OrderRepository, email EmailService, logger Logger) *OrderService {
	if repo == nil {
		panic("repo required")
	}
	if email == nil {
		panic("email required")
	}
	if logger == nil {
		panic("logger required")
	}
	return &OrderService{repo: repo, email: email, logger: logger}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.logger.Log("Placing order: " + order.GetID())
	s.repo.Save(order)
	s.email.SendConfirmation(order)
	s.logger.Log("Order placed successfully")
}

// Test doubles - implementations for testing only
type InMemoryOrderRepository struct {
	store map[string]*Order
}

func NewInMemoryOrderRepository() *InMemoryOrderRepository {
	return &InMemoryOrderRepository{store: make(map[string]*Order)}
}

func (r *InMemoryOrderRepository) Save(order *Order) {
	r.store[order.GetID()] = order
}

func (r *InMemoryOrderRepository) FindByID(id string) *Order {
	return r.store[id]
}

type FakeEmailService struct {
	SentConfirmations []*Order
}

func (e *FakeEmailService) SendConfirmation(order *Order) {
	e.SentConfirmations = append(e.SentConfirmations, order) // record it - no real email sent
}

// Pure unit test - no database, no email, no network
type OrderServiceTest struct{}

func (t OrderServiceTest) PlaceOrderSavesOrderAndSendsEmail() {
	// Inject fakes instead of real implementations
	fakeRepo := NewInMemoryOrderRepository()
	fakeEmail := &FakeEmailService{}
	service := NewOrderService(fakeRepo, fakeEmail, &ConsoleLogger{})

	order := NewOrder("O-1")
	service.PlaceOrder(order)

	// Assert against the fake - no DB, no email server needed
	assertTrue(fakeRepo.FindByID("O-1") != nil)
	assertEquals(1, len(fakeEmail.SentConfirmations))
}

func assertTrue(condition bool) {
	if !condition {
		panic("expected true")
	}
}

func assertEquals(expected, actual int) {
	if expected != actual {
		panic(fmt.Sprintf("expected %d but was %d", expected, actual))
	}
}

func main() {
	OrderServiceTest{}.PlaceOrderSavesOrderAndSendsEmail()
	fmt.Println("placeOrder_savesOrderAndSendsEmail passed")
}
```

This example shows one of the biggest benefits of **Dependency Injection: easy testing.**

Instead of using a real database and a real email service, the test creates **fake implementations** and injects them into `OrderService`.

**InMemoryOrderRepository** acts like a database but stores orders in memory using a HashMap. Nothing is written to MySQL or PostgreSQL.

**FakeEmailService** acts like an email service but doesn't send any real emails. It simply records which orders would have received a confirmation email.

During the test:

1. Create the fake repository and fake email service.
2. Inject them into `OrderService`.
3. Call `placeOrder()`.
4. Verify that the order was saved in the fake repository.
5. Verify that a confirmation email was recorded by the fake email service.

Because of DI, `OrderService` doesn't care whether it receives real implementations or fake ones. It just uses the interfaces provided to it.

- With DI**

The test becomes a true **unit test**. It runs entirely in memory without any external systems. Tests execute in milliseconds, have no side effects, and thousands of tests can run quickly and reliably.

- Without DI**

The test is forced to become an **integration test**. `OrderService` creates a real database connection and real email service internally. Every test needs a database, network access, and cleanup. Tests become slower, more fragile, and harder to run in parallel.

**Key idea:**

> Dependency Injection makes classes easy to test because you can replace real dependencies with fake ones, allowing fast and isolated unit tests.

---

## 8. Common Mistakes

**Mistake 1: Injecting a concrete class instead of an interface**

The dependency is injected but it's still a concrete class you lose the ability to swap implementations.

**INJECTING CONCRETE: STILL TIGHTLY COUPLED**

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new MySQLOrderRepository());
        service.placeOrder(new Order("O-1"));
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }

class MySQLOrderRepository implements OrderRepository {
    @Override public void save(Order order) { System.out.println("MySQL INSERT for order " + order.getId()); }
}

class OrderService {
    private final MySQLOrderRepository repo;

    public OrderService(MySQLOrderRepository repo) {  // tied to MySQL
        this.repo = repo;
    }

    public void placeOrder(Order order) {
        repo.save(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"MySQL INSERT for order {order.get_id()}")


class OrderService:
    def __init__(self, repo: MySQLOrderRepository):  # tied to MySQL
        self.repo = repo

    def place_order(self, order):
        self.repo.save(order)


def main():
    service = OrderService(MySQLOrderRepository())
    service.place_order(Order("O-1"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "MySQL INSERT for order " << order.getId() << endl; }
};

class OrderService {
    MySQLOrderRepository& repo;
public:
    OrderService(MySQLOrderRepository& repo) : repo(repo) {  // tied to MySQL
    }

    void placeOrder(Order& order) {
        repo.save(order);
    }
};

int main() {
    MySQLOrderRepository repo;
    OrderService service(repo);
    Order order("O-1");
    service.placeOrder(order);
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new MySQLOrderRepository());
        service.PlaceOrder(new Order("O-1"));
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order) { Console.WriteLine("MySQL INSERT for order " + order.GetId()); }
}

class OrderService
{
    private readonly MySQLOrderRepository repo;

    public OrderService(MySQLOrderRepository repo)  // tied to MySQL
    {
        this.repo = repo;
    }

    public void PlaceOrder(Order order)
    {
        repo.Save(order);
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("MySQL INSERT for order " + order.GetID())
}

type OrderService struct {
	repo *MySQLOrderRepository
}

func NewOrderService(repo *MySQLOrderRepository) *OrderService { // tied to MySQL
	return &OrderService{repo: repo}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.repo.Save(order)
}

func main() {
	service := NewOrderService(&MySQLOrderRepository{})
	service.PlaceOrder(NewOrder("O-1"))
}
```

**INJECT THE INTERFACE: SWAPPABLE**

**java**

```java
public class Main {
    public static void main(String[] args) {
        new OrderService(new MySQLOrderRepository()).placeOrder(new Order("O-1"));
        new OrderService(new PostgresOrderRepository()).placeOrder(new Order("O-2"));
    }
}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }

class MySQLOrderRepository implements OrderRepository {
    @Override public void save(Order order) { System.out.println("MySQL INSERT for order " + order.getId()); }
}

class PostgresOrderRepository implements OrderRepository {
    @Override public void save(Order order) { System.out.println("Postgres INSERT for order " + order.getId()); }
}

class OrderService {
    private final OrderRepository repo;

    public OrderService(OrderRepository repo) {  // any impl works
        this.repo = repo;
    }

    public void placeOrder(Order order) {
        repo.save(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"MySQL INSERT for order {order.get_id()}")


class PostgresOrderRepository(OrderRepository):
    def save(self, order):
        print(f"Postgres INSERT for order {order.get_id()}")


class OrderService:
    def __init__(self, repo: OrderRepository):  # any impl works
        self.repo = repo

    def place_order(self, order):
        self.repo.save(order)


def main():
    OrderService(MySQLOrderRepository()).place_order(Order("O-1"))
    OrderService(PostgresOrderRepository()).place_order(Order("O-2"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "MySQL INSERT for order " << order.getId() << endl; }
};

class PostgresOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "Postgres INSERT for order " << order.getId() << endl; }
};

class OrderService {
    OrderRepository& repo;
public:
    OrderService(OrderRepository& repo) : repo(repo) {  // any impl works
    }

    void placeOrder(Order& order) {
        repo.save(order);
    }
};

int main() {
    MySQLOrderRepository mysql;
    PostgresOrderRepository postgres;
    Order first("O-1");
    Order second("O-2");
    OrderService(mysql).placeOrder(first);
    OrderService(postgres).placeOrder(second);
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        new OrderService(new MySQLOrderRepository()).PlaceOrder(new Order("O-1"));
        new OrderService(new PostgresOrderRepository()).PlaceOrder(new Order("O-2"));
    }
}

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order) { Console.WriteLine("MySQL INSERT for order " + order.GetId()); }
}

class PostgresOrderRepository : OrderRepository
{
    public void Save(Order order) { Console.WriteLine("Postgres INSERT for order " + order.GetId()); }
}

class OrderService
{
    private readonly OrderRepository repo;

    public OrderService(OrderRepository repo)  // any impl works
    {
        this.repo = repo;
    }

    public void PlaceOrder(Order order)
    {
        repo.Save(order);
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("MySQL INSERT for order " + order.GetID())
}

type PostgresOrderRepository struct{}

func (r *PostgresOrderRepository) Save(order *Order) {
	fmt.Println("Postgres INSERT for order " + order.GetID())
}

type OrderService struct {
	repo OrderRepository
}

func NewOrderService(repo OrderRepository) *OrderService { // any impl works
	return &OrderService{repo: repo}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.repo.Save(order)
}

func main() {
	NewOrderService(&MySQLOrderRepository{}).PlaceOrder(NewOrder("O-1"))
	NewOrderService(&PostgresOrderRepository{}).PlaceOrder(NewOrder("O-2"))
}
```

---

**Mistake 2: Using field injection with @Autowired**

Spring's `@Autowired` on a field works but it hides dependencies (you can't see them without reading the class body), makes fields mutable, and makes the class untestable without a Spring context.

**FIELD INJECTION: HIDDEN DEPENDENCY, HARD TO TEST**

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        System.out.println("OrderService created without Spring: repo is hidden and never set.");
    }
}

@interface Service {}
@interface Autowired {}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }

@Service
class OrderService {
    @Autowired
    private OrderRepository repo;  // Spring sets this via reflection — not visible
}
```

**python**

```python
def service(cls):
    return cls


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


@service
class OrderService:
    def __init__(self):
        self._repo = None  # Spring sets this via reflection - not visible


def main():
    order_service = OrderService()
    print("OrderService created without Spring: repo is hidden and never set.")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

// @Service
class OrderService {
    OrderRepository* repo = nullptr;  // a container would set this via reflection - not visible
};

int main() {
    OrderService service;
    cout << "OrderService created without Spring: repo is hidden and never set." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        Console.WriteLine("OrderService created without Spring: repo is hidden and never set.");
    }
}

class ServiceAttribute : Attribute { }
class AutowiredAttribute : Attribute { }

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }

[Service]
class OrderService
{
    [Autowired]
    private OrderRepository repo;  // Spring sets this via reflection - not visible
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type OrderService struct {
	repo OrderRepository // a container would set this via reflection - not visible
}

func main() {
	service := &OrderService{}
	_ = service
	fmt.Println("OrderService created without Spring: repo is hidden and never set.")
}
```

**CONSTRUCTOR INJECTION: VISIBLE, FINAL, TESTABLE**

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new MySQLOrderRepository());
        System.out.println("OrderService created with repo passed in the constructor.");
    }
}

@interface Service {}

class Order {
    private String id;
    public Order(String id) { this.id = id; }
    public String getId() { return id; }
}

interface OrderRepository { void save(Order order); }

class MySQLOrderRepository implements OrderRepository {
    @Override public void save(Order order) { System.out.println("MySQL INSERT for order " + order.getId()); }
}

@Service
class OrderService {
    private final OrderRepository repo;

    public OrderService(OrderRepository repo) {  // Spring injects via constructor
        this.repo = repo;
    }
}
```

**python**

```python
def service(cls):
    return cls


class Order:
    def __init__(self, id_):
        self.id = id_

    def get_id(self):
        return self.id


class OrderRepository:
    def save(self, order):
        pass


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"MySQL INSERT for order {order.get_id()}")


@service
class OrderService:
    def __init__(self, repo):  # Spring injects via constructor
        self._repo = repo


def main():
    order_service = OrderService(MySQLOrderRepository())
    print("OrderService created with repo passed in the constructor.")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
    string id;
public:
    Order(string id) : id(id) {}
    string getId() { return id; }
};

class OrderRepository {
public:
    virtual void save(Order& order) = 0;
    virtual ~OrderRepository() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(Order& order) override { cout << "MySQL INSERT for order " << order.getId() << endl; }
};

// @Service
class OrderService {
    OrderRepository& repo;
public:
    OrderService(OrderRepository& repo) : repo(repo) {}  // a container injects this via the constructor
};

int main() {
    MySQLOrderRepository repo;
    OrderService service(repo);
    cout << "OrderService created with repo passed in the constructor." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new MySQLOrderRepository());
        Console.WriteLine("OrderService created with repo passed in the constructor.");
    }
}

class ServiceAttribute : Attribute { }

class Order
{
    private string id;
    public Order(string id) { this.id = id; }
    public string GetId() { return id; }
}

interface OrderRepository { void Save(Order order); }

class MySQLOrderRepository : OrderRepository
{
    public void Save(Order order) { Console.WriteLine("MySQL INSERT for order " + order.GetId()); }
}

[Service]
class OrderService
{
    private readonly OrderRepository repo;

    public OrderService(OrderRepository repo)  // Spring injects via constructor
    {
        this.repo = repo;
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type OrderRepository interface {
	Save(order *Order)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order *Order) {
	fmt.Println("MySQL INSERT for order " + order.GetID())
}

type OrderService struct {
	repo OrderRepository
}

func NewOrderService(repo OrderRepository) *OrderService { // a container injects this via the constructor
	return &OrderService{repo: repo}
}

func main() {
	service := NewOrderService(&MySQLOrderRepository{})
	_ = service
	fmt.Println("OrderService created with repo passed in the constructor.")
}
```

---

**Mistake 3: Too many dependencies (constructor bloat)**

If a class needs 8 injected dependencies, it's a signal the class has too many responsibilities not a reason to switch injection type. Split it into smaller, more focused classes.

**Mistake 4: Creating dependencies inside a method**

DI is for the class level dependencies that the class needs throughout its life. Creating a dependency inside a method with `new` is fine for objects that are created fresh per call (value objects, DTOs).

It's a problem only when it's a service, repository, or other long-lived collaborator.

---

## 9. Summary

- **A dependency is any object your class needs. DI means receiving those dependencies from outside rather than creating them inside.
- **Without DI, classes are tightly coupled to specific implementations hard to test, hard to swap, hard to maintain.
- **With DI, classes depend on interfaces loose coupling. Swap MySQL for Postgres, SMTP for SendGrid, without touching the service class.
- ****Constructor injection** is the best default dependencies are visible, `final`, and the object is fully built from the start.
- ****Setter injection** for optional dependencies. **Method injection** when a dependency is only needed for one call.
- **The Dependency Inversion Principle: high-level modules depend on abstractions (interfaces), not concrete implementations.
- **DI containers (Spring, Guice) automate the wiring you declare what you need, the container creates and injects it.
- **The biggest practical benefit: testability. Inject fakes/mocks in tests, real implementations in production zero code changes.
- **Always inject interfaces, not concrete classes. Avoid field injection with `@Autowired` prefer constructor injection. Too many deps = class doing too much.
