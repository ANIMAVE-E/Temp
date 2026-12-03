# Facade

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/facade

Have you ever booked a flight online?

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245780338-7f3293d4.png

You do not call each of those systems yourself. You just click one button. That button is the **Facade**.

> A design pattern that hides the complexity of a system and provides a single, simple interface to the client.

This is exactly what the **Facade Pattern** does in code.

Imagine your app needs to place an order. Without a facade, your client code has to do all of this itself:

**javascript**

```javascript
// Without Facade - client coordinates everything
inventoryService.checkStock(productId);
paymentService.processPayment(amount);
invoiceService.generateInvoice(orderId);
emailService.sendConfirmation(userId);
shippingService.scheduleDelivery(address);
```

**python**

```python
class InventoryService:
    def check_stock(self, product_id):
        print(f"Checking stock for {product_id}")


class PaymentService:
    def process_payment(self, amount):
        print(f"Processing payment of ${amount}")


class InvoiceService:
    def generate_invoice(self, order_id):
        print(f"Generating invoice for order {order_id}")


class EmailService:
    def send_confirmation(self, user_id):
        print(f"Sending confirmation to {user_id}")


class ShippingService:
    def schedule_delivery(self, address):
        print(f"Scheduling delivery to {address}")


if __name__ == "__main__":
    inventory_service = InventoryService()
    payment_service = PaymentService()
    invoice_service = InvoiceService()
    email_service = EmailService()
    shipping_service = ShippingService()

    product_id = "PRD-42"
    amount = 149.99
    order_id = "ORD-001"
    user_id = "USR-001"
    address = "221B Baker Street"

    # Without Facade - client coordinates everything
    inventory_service.check_stock(product_id)
    payment_service.process_payment(amount)
    invoice_service.generate_invoice(order_id)
    email_service.send_confirmation(user_id)
    shipping_service.schedule_delivery(address)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        InventoryService inventoryService = new InventoryService();
        PaymentService paymentService = new PaymentService();
        InvoiceService invoiceService = new InvoiceService();
        EmailService emailService = new EmailService();
        ShippingService shippingService = new ShippingService();

        String productId = "PRD-42";
        double amount = 149.99;
        String orderId = "ORD-001";
        String userId = "USR-001";
        String address = "221B Baker Street";

        // Without Facade - client coordinates everything
        inventoryService.checkStock(productId);
        paymentService.processPayment(amount);
        invoiceService.generateInvoice(orderId);
        emailService.sendConfirmation(userId);
        shippingService.scheduleDelivery(address);
    }
}

class InventoryService {
    public void checkStock(String productId) {
        System.out.println("Checking stock for " + productId);
    }
}

class PaymentService {
    public void processPayment(double amount) {
        System.out.println("Processing payment of $" + amount);
    }
}

class InvoiceService {
    public void generateInvoice(String orderId) {
        System.out.println("Generating invoice for order " + orderId);
    }
}

class EmailService {
    public void sendConfirmation(String userId) {
        System.out.println("Sending confirmation to " + userId);
    }
}

class ShippingService {
    public void scheduleDelivery(String address) {
        System.out.println("Scheduling delivery to " + address);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class InventoryService {
public:
    void checkStock(const string& productId) {
        cout << "Checking stock for " << productId << endl;
    }
};

class PaymentService {
public:
    void processPayment(double amount) {
        cout << "Processing payment of $" << amount << endl;
    }
};

class InvoiceService {
public:
    void generateInvoice(const string& orderId) {
        cout << "Generating invoice for order " << orderId << endl;
    }
};

class EmailService {
public:
    void sendConfirmation(const string& userId) {
        cout << "Sending confirmation to " << userId << endl;
    }
};

class ShippingService {
public:
    void scheduleDelivery(const string& address) {
        cout << "Scheduling delivery to " << address << endl;
    }
};

int main() {
    InventoryService inventoryService;
    PaymentService paymentService;
    InvoiceService invoiceService;
    EmailService emailService;
    ShippingService shippingService;

    string productId = "PRD-42";
    double amount = 149.99;
    string orderId = "ORD-001";
    string userId = "USR-001";
    string address = "221B Baker Street";

    // Without Facade - client coordinates everything
    inventoryService.checkStock(productId);
    paymentService.processPayment(amount);
    invoiceService.generateInvoice(orderId);
    emailService.sendConfirmation(userId);
    shippingService.scheduleDelivery(address);
    return 0;
}
```

**csharp**

```csharp
using System;

class InventoryService
{
    public void CheckStock(string productId)
    {
        Console.WriteLine("Checking stock for " + productId);
    }
}

class PaymentService
{
    public void ProcessPayment(double amount)
    {
        Console.WriteLine("Processing payment of $" + amount);
    }
}

class InvoiceService
{
    public void GenerateInvoice(string orderId)
    {
        Console.WriteLine("Generating invoice for order " + orderId);
    }
}

class EmailService
{
    public void SendConfirmation(string userId)
    {
        Console.WriteLine("Sending confirmation to " + userId);
    }
}

class ShippingService
{
    public void ScheduleDelivery(string address)
    {
        Console.WriteLine("Scheduling delivery to " + address);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        InventoryService inventoryService = new InventoryService();
        PaymentService paymentService = new PaymentService();
        InvoiceService invoiceService = new InvoiceService();
        EmailService emailService = new EmailService();
        ShippingService shippingService = new ShippingService();

        string productId = "PRD-42";
        double amount = 149.99;
        string orderId = "ORD-001";
        string userId = "USR-001";
        string address = "221B Baker Street";

        // Without Facade - client coordinates everything
        inventoryService.CheckStock(productId);
        paymentService.ProcessPayment(amount);
        invoiceService.GenerateInvoice(orderId);
        emailService.SendConfirmation(userId);
        shippingService.ScheduleDelivery(address);
    }
}
```

**go**

```go
package main

import "fmt"

type InventoryService struct{}

func (s *InventoryService) checkStock(productID string) {
	fmt.Println("Checking stock for " + productID)
}

type PaymentService struct{}

func (s *PaymentService) processPayment(amount float64) {
	fmt.Printf("Processing payment of $%v\n", amount)
}

type InvoiceService struct{}

func (s *InvoiceService) generateInvoice(orderID string) {
	fmt.Println("Generating invoice for order " + orderID)
}

type EmailService struct{}

func (s *EmailService) sendConfirmation(userID string) {
	fmt.Println("Sending confirmation to " + userID)
}

type ShippingService struct{}

func (s *ShippingService) scheduleDelivery(address string) {
	fmt.Println("Scheduling delivery to " + address)
}

func main() {
	inventoryService := &InventoryService{}
	paymentService := &PaymentService{}
	invoiceService := &InvoiceService{}
	emailService := &EmailService{}
	shippingService := &ShippingService{}

	productID := "PRD-42"
	amount := 149.99
	orderID := "ORD-001"
	userID := "USR-001"
	address := "221B Baker Street"

	// Without Facade - client coordinates everything
	inventoryService.checkStock(productID)
	paymentService.processPayment(amount)
	invoiceService.generateInvoice(orderID)
	emailService.sendConfirmation(userID)
	shippingService.scheduleDelivery(address)
}
```

Five different subsystems.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245780579-de2c11a8.png

Now add a Facade:

**javascript**

```javascript
// With Facade - client calls one thing
orderFacade.placeOrder(productId, userId, address);
```

**python**

```python
class InventoryService:
    def check_stock(self, product_id):
        print(f"Checking stock for {product_id}")


class PaymentService:
    def process_payment(self, amount):
        print(f"Processing payment of ${amount}")


class InvoiceService:
    def generate_invoice(self, order_id):
        print(f"Generating invoice for order {order_id}")


class EmailService:
    def send_confirmation(self, user_id):
        print(f"Sending confirmation to {user_id}")


class ShippingService:
    def schedule_delivery(self, address):
        print(f"Scheduling delivery to {address}")


class OrderFacade:
    def __init__(self):
        self.inventory_service = InventoryService()
        self.payment_service = PaymentService()
        self.invoice_service = InvoiceService()
        self.email_service = EmailService()
        self.shipping_service = ShippingService()

    def place_order(self, product_id, user_id, address):
        self.inventory_service.check_stock(product_id)
        self.payment_service.process_payment(149.99)
        self.invoice_service.generate_invoice("ORD-001")
        self.email_service.send_confirmation(user_id)
        self.shipping_service.schedule_delivery(address)


if __name__ == "__main__":
    order_facade = OrderFacade()

    # With Facade - client calls one thing
    order_facade.place_order("PRD-42", "USR-001", "221B Baker Street")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderFacade orderFacade = new OrderFacade();

        // With Facade - client calls one thing
        orderFacade.placeOrder("PRD-42", "USR-001", "221B Baker Street");
    }
}

class InventoryService {
    public void checkStock(String productId) {
        System.out.println("Checking stock for " + productId);
    }
}

class PaymentService {
    public void processPayment(double amount) {
        System.out.println("Processing payment of $" + amount);
    }
}

class InvoiceService {
    public void generateInvoice(String orderId) {
        System.out.println("Generating invoice for order " + orderId);
    }
}

class EmailService {
    public void sendConfirmation(String userId) {
        System.out.println("Sending confirmation to " + userId);
    }
}

class ShippingService {
    public void scheduleDelivery(String address) {
        System.out.println("Scheduling delivery to " + address);
    }
}

class OrderFacade {
    private InventoryService inventoryService = new InventoryService();
    private PaymentService paymentService = new PaymentService();
    private InvoiceService invoiceService = new InvoiceService();
    private EmailService emailService = new EmailService();
    private ShippingService shippingService = new ShippingService();

    public void placeOrder(String productId, String userId, String address) {
        inventoryService.checkStock(productId);
        paymentService.processPayment(149.99);
        invoiceService.generateInvoice("ORD-001");
        emailService.sendConfirmation(userId);
        shippingService.scheduleDelivery(address);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class InventoryService {
public:
    void checkStock(const string& productId) {
        cout << "Checking stock for " << productId << endl;
    }
};

class PaymentService {
public:
    void processPayment(double amount) {
        cout << "Processing payment of $" << amount << endl;
    }
};

class InvoiceService {
public:
    void generateInvoice(const string& orderId) {
        cout << "Generating invoice for order " << orderId << endl;
    }
};

class EmailService {
public:
    void sendConfirmation(const string& userId) {
        cout << "Sending confirmation to " << userId << endl;
    }
};

class ShippingService {
public:
    void scheduleDelivery(const string& address) {
        cout << "Scheduling delivery to " << address << endl;
    }
};

class OrderFacade {
    InventoryService inventoryService;
    PaymentService paymentService;
    InvoiceService invoiceService;
    EmailService emailService;
    ShippingService shippingService;
public:
    void placeOrder(const string& productId, const string& userId, const string& address) {
        inventoryService.checkStock(productId);
        paymentService.processPayment(149.99);
        invoiceService.generateInvoice("ORD-001");
        emailService.sendConfirmation(userId);
        shippingService.scheduleDelivery(address);
    }
};

int main() {
    OrderFacade orderFacade;

    // With Facade - client calls one thing
    orderFacade.placeOrder("PRD-42", "USR-001", "221B Baker Street");
    return 0;
}
```

**csharp**

```csharp
using System;

class InventoryService
{
    public void CheckStock(string productId)
    {
        Console.WriteLine("Checking stock for " + productId);
    }
}

class PaymentService
{
    public void ProcessPayment(double amount)
    {
        Console.WriteLine("Processing payment of $" + amount);
    }
}

class InvoiceService
{
    public void GenerateInvoice(string orderId)
    {
        Console.WriteLine("Generating invoice for order " + orderId);
    }
}

class EmailService
{
    public void SendConfirmation(string userId)
    {
        Console.WriteLine("Sending confirmation to " + userId);
    }
}

class ShippingService
{
    public void ScheduleDelivery(string address)
    {
        Console.WriteLine("Scheduling delivery to " + address);
    }
}

class OrderFacade
{
    private InventoryService inventoryService = new InventoryService();
    private PaymentService paymentService = new PaymentService();
    private InvoiceService invoiceService = new InvoiceService();
    private EmailService emailService = new EmailService();
    private ShippingService shippingService = new ShippingService();

    public void PlaceOrder(string productId, string userId, string address)
    {
        inventoryService.CheckStock(productId);
        paymentService.ProcessPayment(149.99);
        invoiceService.GenerateInvoice("ORD-001");
        emailService.SendConfirmation(userId);
        shippingService.ScheduleDelivery(address);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        OrderFacade orderFacade = new OrderFacade();

        // With Facade - client calls one thing
        orderFacade.PlaceOrder("PRD-42", "USR-001", "221B Baker Street");
    }
}
```

**go**

```go
package main

import "fmt"

type InventoryService struct{}

func (s *InventoryService) checkStock(productID string) {
	fmt.Println("Checking stock for " + productID)
}

type PaymentService struct{}

func (s *PaymentService) processPayment(amount float64) {
	fmt.Printf("Processing payment of $%v\n", amount)
}

type InvoiceService struct{}

func (s *InvoiceService) generateInvoice(orderID string) {
	fmt.Println("Generating invoice for order " + orderID)
}

type EmailService struct{}

func (s *EmailService) sendConfirmation(userID string) {
	fmt.Println("Sending confirmation to " + userID)
}

type ShippingService struct{}

func (s *ShippingService) scheduleDelivery(address string) {
	fmt.Println("Scheduling delivery to " + address)
}

type OrderFacade struct {
	inventoryService InventoryService
	paymentService   PaymentService
	invoiceService   InvoiceService
	emailService     EmailService
	shippingService  ShippingService
}

func (f *OrderFacade) placeOrder(productID, userID, address string) {
	f.inventoryService.checkStock(productID)
	f.paymentService.processPayment(149.99)
	f.invoiceService.generateInvoice("ORD-001")
	f.emailService.sendConfirmation(userID)
	f.shippingService.scheduleDelivery(address)
}

func main() {
	orderFacade := &OrderFacade{}

	// With Facade - client calls one thing
	orderFacade.placeOrder("PRD-42", "USR-001", "221B Baker Street")
}
```

One call. Everything handled. The client does not need to know what happens inside.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245780792-4fd5a419.png

- Your system has many interdependent components that need to work together.  

- Clients should not need to understand internal complexity.  

- You want one clean entry point instead of scattered subsystem calls.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Online Order Complexity

Let's say you are building an online shopping app.

On the surface, placing an order seems simple. But behind the scenes it involves a sequence of coordinated steps:

- Check if the product is in stock
- Process the customer's payment
- Generate an invoice
- Send a confirmation email

Each of these steps is handled by a separate class with its own API.

#### Order Subsystems

****

**1. Inventory Service**

**javascript**

```javascript
class InventoryService {
    public boolean checkStock(String productId) {
        System.out.println("Inventory: Checking stock for product " + productId);
        System.out.println("Inventory: Product is available.");
        return true;
    }

    public void reserveItem(String productId) {
        System.out.println("Inventory: Reserving item " + productId);
        System.out.println("Inventory: Item reserved successfully.");
    }
}
```

**python**

```python
class InventoryService:
    def check_stock(self, product_id):
        print(f"Inventory: Checking stock for product {product_id}")
        print("Inventory: Product is available.")
        return True

    def reserve_item(self, product_id):
        print(f"Inventory: Reserving item {product_id}")
        print("Inventory: Item reserved successfully.")


if __name__ == "__main__":
    inventory = InventoryService()
    inventory.check_stock("PRD-42")
    inventory.reserve_item("PRD-42")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        InventoryService inventory = new InventoryService();
        inventory.checkStock("PRD-42");
        inventory.reserveItem("PRD-42");
    }
}

class InventoryService {
    public boolean checkStock(String productId) {
        System.out.println("Inventory: Checking stock for product " + productId);
        System.out.println("Inventory: Product is available.");
        return true;
    }

    public void reserveItem(String productId) {
        System.out.println("Inventory: Reserving item " + productId);
        System.out.println("Inventory: Item reserved successfully.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class InventoryService {
public:
    bool checkStock(const string& productId) {
        cout << "Inventory: Checking stock for product " << productId << endl;
        cout << "Inventory: Product is available." << endl;
        return true;
    }

    void reserveItem(const string& productId) {
        cout << "Inventory: Reserving item " << productId << endl;
        cout << "Inventory: Item reserved successfully." << endl;
    }
};

int main() {
    InventoryService inventory;
    inventory.checkStock("PRD-42");
    inventory.reserveItem("PRD-42");
    return 0;
}
```

**csharp**

```csharp
using System;

class InventoryService
{
    public bool CheckStock(string productId)
    {
        Console.WriteLine("Inventory: Checking stock for product " + productId);
        Console.WriteLine("Inventory: Product is available.");
        return true;
    }

    public void ReserveItem(string productId)
    {
        Console.WriteLine("Inventory: Reserving item " + productId);
        Console.WriteLine("Inventory: Item reserved successfully.");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        InventoryService inventory = new InventoryService();
        inventory.CheckStock("PRD-42");
        inventory.ReserveItem("PRD-42");
    }
}
```

**go**

```go
package main

import "fmt"

type InventoryService struct{}

func (s *InventoryService) checkStock(productID string) bool {
	fmt.Println("Inventory: Checking stock for product " + productID)
	fmt.Println("Inventory: Product is available.")
	return true
}

func (s *InventoryService) reserveItem(productID string) {
	fmt.Println("Inventory: Reserving item " + productID)
	fmt.Println("Inventory: Item reserved successfully.")
}

func main() {
	inventory := &InventoryService{}
	inventory.checkStock("PRD-42")
	inventory.reserveItem("PRD-42")
}
```

**2. Payment Service**

**javascript**

```javascript
class PaymentService {
    public boolean processPayment(String userId, double amount) {
        System.out.println("Payment: Processing $" + amount + " for user " + userId);
        System.out.println("Payment: Payment approved.");
        return true;
    }
}
```

**python**

```python
class PaymentService:
    def process_payment(self, user_id, amount):
        print(f"Payment: Processing ${amount} for user {user_id}")
        print("Payment: Payment approved.")
        return True


if __name__ == "__main__":
    payment = PaymentService()
    payment.process_payment("USR-001", 149.99)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentService payment = new PaymentService();
        payment.processPayment("USR-001", 149.99);
    }
}

class PaymentService {
    public boolean processPayment(String userId, double amount) {
        System.out.println("Payment: Processing $" + amount + " for user " + userId);
        System.out.println("Payment: Payment approved.");
        return true;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class PaymentService {
public:
    bool processPayment(const string& userId, double amount) {
        cout << "Payment: Processing $" << amount << " for user " << userId << endl;
        cout << "Payment: Payment approved." << endl;
        return true;
    }
};

int main() {
    PaymentService payment;
    payment.processPayment("USR-001", 149.99);
    return 0;
}
```

**csharp**

```csharp
using System;

class PaymentService
{
    public bool ProcessPayment(string userId, double amount)
    {
        Console.WriteLine("Payment: Processing $" + amount + " for user " + userId);
        Console.WriteLine("Payment: Payment approved.");
        return true;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        PaymentService payment = new PaymentService();
        payment.ProcessPayment("USR-001", 149.99);
    }
}
```

**go**

```go
package main

import "fmt"

type PaymentService struct{}

func (s *PaymentService) processPayment(userID string, amount float64) bool {
	fmt.Printf("Payment: Processing $%v for user %s\n", amount, userID)
	fmt.Println("Payment: Payment approved.")
	return true
}

func main() {
	payment := &PaymentService{}
	payment.processPayment("USR-001", 149.99)
}
```

**3. Invoice Service**

**javascript**

```javascript
class InvoiceService {
    public String generateInvoice(String userId, String productId, double amount) {
        String invoiceId = "INV-" + System.currentTimeMillis();
        System.out.println("Invoice: Generating invoice " + invoiceId);
        System.out.println("Invoice: Invoice created for $" + amount);
        return invoiceId;
    }
}
```

**python**

```python
class InvoiceService:
    def __init__(self):
        self.next_invoice_number = 1001

    def generate_invoice(self, user_id, product_id, amount):
        invoice_id = f"INV-{self.next_invoice_number}"
        self.next_invoice_number += 1
        print(f"Invoice: Generating invoice {invoice_id}")
        print(f"Invoice: Invoice created for ${amount}")
        return invoice_id


if __name__ == "__main__":
    invoice = InvoiceService()
    invoice.generate_invoice("USR-001", "PRD-42", 149.99)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        InvoiceService invoice = new InvoiceService();
        invoice.generateInvoice("USR-001", "PRD-42", 149.99);
    }
}

class InvoiceService {
    private int nextInvoiceNumber = 1001;

    public String generateInvoice(String userId, String productId, double amount) {
        String invoiceId = "INV-" + nextInvoiceNumber++;
        System.out.println("Invoice: Generating invoice " + invoiceId);
        System.out.println("Invoice: Invoice created for $" + amount);
        return invoiceId;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class InvoiceService {
    int nextInvoiceNumber = 1001;
public:
    string generateInvoice(const string& userId, const string& productId, double amount) {
        string invoiceId = "INV-" + to_string(nextInvoiceNumber++);
        cout << "Invoice: Generating invoice " << invoiceId << endl;
        cout << "Invoice: Invoice created for $" << amount << endl;
        return invoiceId;
    }
};

int main() {
    InvoiceService invoice;
    invoice.generateInvoice("USR-001", "PRD-42", 149.99);
    return 0;
}
```

**csharp**

```csharp
using System;

class InvoiceService
{
    private int nextInvoiceNumber = 1001;

    public string GenerateInvoice(string userId, string productId, double amount)
    {
        string invoiceId = "INV-" + nextInvoiceNumber++;
        Console.WriteLine("Invoice: Generating invoice " + invoiceId);
        Console.WriteLine("Invoice: Invoice created for $" + amount);
        return invoiceId;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        InvoiceService invoice = new InvoiceService();
        invoice.GenerateInvoice("USR-001", "PRD-42", 149.99);
    }
}
```

**go**

```go
package main

import "fmt"

type InvoiceService struct {
	nextInvoiceNumber int
}

func NewInvoiceService() *InvoiceService {
	return &InvoiceService{nextInvoiceNumber: 1001}
}

func (s *InvoiceService) generateInvoice(userID, productID string, amount float64) string {
	invoiceID := fmt.Sprintf("INV-%d", s.nextInvoiceNumber)
	s.nextInvoiceNumber++
	fmt.Println("Invoice: Generating invoice " + invoiceID)
	fmt.Printf("Invoice: Invoice created for $%v\n", amount)
	return invoiceID
}

func main() {
	invoice := NewInvoiceService()
	invoice.generateInvoice("USR-001", "PRD-42", 149.99)
}
```

**4. Email Service**

**javascript**

```javascript
class EmailService {
    public void sendConfirmation(String userId, String invoiceId) {
        System.out.println("Email: Sending confirmation to user " + userId);
        System.out.println("Email: Confirmation sent. Invoice: " + invoiceId);
    }
}
```

**python**

```python
class EmailService:
    def send_confirmation(self, user_id, invoice_id):
        print(f"Email: Sending confirmation to user {user_id}")
        print(f"Email: Confirmation sent. Invoice: {invoice_id}")


if __name__ == "__main__":
    email = EmailService()
    email.send_confirmation("USR-001", "INV-123456")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        EmailService email = new EmailService();
        email.sendConfirmation("USR-001", "INV-123456");
    }
}

class EmailService {
    public void sendConfirmation(String userId, String invoiceId) {
        System.out.println("Email: Sending confirmation to user " + userId);
        System.out.println("Email: Confirmation sent. Invoice: " + invoiceId);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class EmailService {
public:
    void sendConfirmation(const string& userId, const string& invoiceId) {
        cout << "Email: Sending confirmation to user " << userId << endl;
        cout << "Email: Confirmation sent. Invoice: " << invoiceId << endl;
    }
};

int main() {
    EmailService email;
    email.sendConfirmation("USR-001", "INV-123456");
    return 0;
}
```

**csharp**

```csharp
using System;

class EmailService
{
    public void SendConfirmation(string userId, string invoiceId)
    {
        Console.WriteLine("Email: Sending confirmation to user " + userId);
        Console.WriteLine("Email: Confirmation sent. Invoice: " + invoiceId);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        EmailService email = new EmailService();
        email.SendConfirmation("USR-001", "INV-123456");
    }
}
```

**go**

```go
package main

import "fmt"

type EmailService struct{}

func (s *EmailService) sendConfirmation(userID, invoiceID string) {
	fmt.Println("Email: Sending confirmation to user " + userID)
	fmt.Println("Email: Confirmation sent. Invoice: " + invoiceID)
}

func main() {
	email := &EmailService{}
	email.sendConfirmation("USR-001", "INV-123456")
}
```

#### 

#### Client Code Without Facade

Without a facade, the client must talk to every subsystem directly knowing exactly which methods to call and in what order.

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        String userId    = "USR-001";
        String productId = "PRD-42";
        double amount    = 149.99;

        // Client must create and manage all subsystems
        InventoryService inventory = new InventoryService();
        PaymentService   payment   = new PaymentService();
        InvoiceService   invoice   = new InvoiceService();
        EmailService     email     = new EmailService();

        System.out.println("--- Placing Order ---");

        // Step 1: Check stock
        if (!inventory.checkStock(productId)) {
            System.out.println("Order failed: Product out of stock.");
            return;
        }

        // Step 2: Process payment
        if (!payment.processPayment(userId, amount)) {
            System.out.println("Order failed: Payment declined.");
            return;
        }

        // Step 3: Reserve the item
        inventory.reserveItem(productId);

        // Step 4: Generate invoice
        String invoiceId = invoice.generateInvoice(userId, productId, amount);

        // Step 5: Send confirmation
        email.sendConfirmation(userId, invoiceId);

        System.out.println("Order placed successfully!");
    }
}
```

**python**

```python
class InventoryService:
    def check_stock(self, product_id):
        print(f"Inventory: Checking stock for product {product_id}")
        print("Inventory: Product is available.")
        return True

    def reserve_item(self, product_id):
        print(f"Inventory: Reserving item {product_id}")
        print("Inventory: Item reserved successfully.")


class PaymentService:
    def process_payment(self, user_id, amount):
        print(f"Payment: Processing ${amount} for user {user_id}")
        print("Payment: Payment approved.")
        return True


class InvoiceService:
    def __init__(self):
        self.next_invoice_number = 1001

    def generate_invoice(self, user_id, product_id, amount):
        invoice_id = f"INV-{self.next_invoice_number}"
        self.next_invoice_number += 1
        print(f"Invoice: Generating invoice {invoice_id}")
        print(f"Invoice: Invoice created for ${amount}")
        return invoice_id


class EmailService:
    def send_confirmation(self, user_id, invoice_id):
        print(f"Email: Sending confirmation to user {user_id}")
        print(f"Email: Confirmation sent. Invoice: {invoice_id}")


def main():
    user_id = "USR-001"
    product_id = "PRD-42"
    amount = 149.99

    # Client must create and manage all subsystems
    inventory = InventoryService()
    payment = PaymentService()
    invoice = InvoiceService()
    email = EmailService()

    print("--- Placing Order ---")

    # Step 1: Check stock
    if not inventory.check_stock(product_id):
        print("Order failed: Product out of stock.")
        return

    # Step 2: Process payment
    if not payment.process_payment(user_id, amount):
        print("Order failed: Payment declined.")
        return

    # Step 3: Reserve the item
    inventory.reserve_item(product_id)

    # Step 4: Generate invoice
    invoice_id = invoice.generate_invoice(user_id, product_id, amount)

    # Step 5: Send confirmation
    email.send_confirmation(user_id, invoice_id)

    print("Order placed successfully!")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String userId    = "USR-001";
        String productId = "PRD-42";
        double amount    = 149.99;

        // Client must create and manage all subsystems
        InventoryService inventory = new InventoryService();
        PaymentService   payment   = new PaymentService();
        InvoiceService   invoice   = new InvoiceService();
        EmailService     email     = new EmailService();

        System.out.println("--- Placing Order ---");

        // Step 1: Check stock
        if (!inventory.checkStock(productId)) {
            System.out.println("Order failed: Product out of stock.");
            return;
        }

        // Step 2: Process payment
        if (!payment.processPayment(userId, amount)) {
            System.out.println("Order failed: Payment declined.");
            return;
        }

        // Step 3: Reserve the item
        inventory.reserveItem(productId);

        // Step 4: Generate invoice
        String invoiceId = invoice.generateInvoice(userId, productId, amount);

        // Step 5: Send confirmation
        email.sendConfirmation(userId, invoiceId);

        System.out.println("Order placed successfully!");
    }
}

class InventoryService {
    public boolean checkStock(String productId) {
        System.out.println("Inventory: Checking stock for product " + productId);
        System.out.println("Inventory: Product is available.");
        return true;
    }

    public void reserveItem(String productId) {
        System.out.println("Inventory: Reserving item " + productId);
        System.out.println("Inventory: Item reserved successfully.");
    }
}

class PaymentService {
    public boolean processPayment(String userId, double amount) {
        System.out.println("Payment: Processing $" + amount + " for user " + userId);
        System.out.println("Payment: Payment approved.");
        return true;
    }
}

class InvoiceService {
    private int nextInvoiceNumber = 1001;

    public String generateInvoice(String userId, String productId, double amount) {
        String invoiceId = "INV-" + nextInvoiceNumber++;
        System.out.println("Invoice: Generating invoice " + invoiceId);
        System.out.println("Invoice: Invoice created for $" + amount);
        return invoiceId;
    }
}

class EmailService {
    public void sendConfirmation(String userId, String invoiceId) {
        System.out.println("Email: Sending confirmation to user " + userId);
        System.out.println("Email: Confirmation sent. Invoice: " + invoiceId);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class InventoryService {
public:
    bool checkStock(const string& productId) {
        cout << "Inventory: Checking stock for product " << productId << endl;
        cout << "Inventory: Product is available." << endl;
        return true;
    }

    void reserveItem(const string& productId) {
        cout << "Inventory: Reserving item " << productId << endl;
        cout << "Inventory: Item reserved successfully." << endl;
    }
};

class PaymentService {
public:
    bool processPayment(const string& userId, double amount) {
        cout << "Payment: Processing $" << amount << " for user " << userId << endl;
        cout << "Payment: Payment approved." << endl;
        return true;
    }
};

class InvoiceService {
    int nextInvoiceNumber = 1001;
public:
    string generateInvoice(const string& userId, const string& productId, double amount) {
        string invoiceId = "INV-" + to_string(nextInvoiceNumber++);
        cout << "Invoice: Generating invoice " << invoiceId << endl;
        cout << "Invoice: Invoice created for $" << amount << endl;
        return invoiceId;
    }
};

class EmailService {
public:
    void sendConfirmation(const string& userId, const string& invoiceId) {
        cout << "Email: Sending confirmation to user " << userId << endl;
        cout << "Email: Confirmation sent. Invoice: " << invoiceId << endl;
    }
};

int main() {
    string userId = "USR-001";
    string productId = "PRD-42";
    double amount = 149.99;

    // Client must create and manage all subsystems
    InventoryService inventory;
    PaymentService payment;
    InvoiceService invoice;
    EmailService email;

    cout << "--- Placing Order ---" << endl;

    // Step 1: Check stock
    if (!inventory.checkStock(productId)) {
        cout << "Order failed: Product out of stock." << endl;
        return 0;
    }

    // Step 2: Process payment
    if (!payment.processPayment(userId, amount)) {
        cout << "Order failed: Payment declined." << endl;
        return 0;
    }

    // Step 3: Reserve the item
    inventory.reserveItem(productId);

    // Step 4: Generate invoice
    string invoiceId = invoice.generateInvoice(userId, productId, amount);

    // Step 5: Send confirmation
    email.sendConfirmation(userId, invoiceId);

    cout << "Order placed successfully!" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class InventoryService
{
    public bool CheckStock(string productId)
    {
        Console.WriteLine("Inventory: Checking stock for product " + productId);
        Console.WriteLine("Inventory: Product is available.");
        return true;
    }

    public void ReserveItem(string productId)
    {
        Console.WriteLine("Inventory: Reserving item " + productId);
        Console.WriteLine("Inventory: Item reserved successfully.");
    }
}

class PaymentService
{
    public bool ProcessPayment(string userId, double amount)
    {
        Console.WriteLine("Payment: Processing $" + amount + " for user " + userId);
        Console.WriteLine("Payment: Payment approved.");
        return true;
    }
}

class InvoiceService
{
    private int nextInvoiceNumber = 1001;

    public string GenerateInvoice(string userId, string productId, double amount)
    {
        string invoiceId = "INV-" + nextInvoiceNumber++;
        Console.WriteLine("Invoice: Generating invoice " + invoiceId);
        Console.WriteLine("Invoice: Invoice created for $" + amount);
        return invoiceId;
    }
}

class EmailService
{
    public void SendConfirmation(string userId, string invoiceId)
    {
        Console.WriteLine("Email: Sending confirmation to user " + userId);
        Console.WriteLine("Email: Confirmation sent. Invoice: " + invoiceId);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        string userId    = "USR-001";
        string productId = "PRD-42";
        double amount    = 149.99;

        // Client must create and manage all subsystems
        InventoryService inventory = new InventoryService();
        PaymentService   payment   = new PaymentService();
        InvoiceService   invoice   = new InvoiceService();
        EmailService     email     = new EmailService();

        Console.WriteLine("--- Placing Order ---");

        // Step 1: Check stock
        if (!inventory.CheckStock(productId))
        {
            Console.WriteLine("Order failed: Product out of stock.");
            return;
        }

        // Step 2: Process payment
        if (!payment.ProcessPayment(userId, amount))
        {
            Console.WriteLine("Order failed: Payment declined.");
            return;
        }

        // Step 3: Reserve the item
        inventory.ReserveItem(productId);

        // Step 4: Generate invoice
        string invoiceId = invoice.GenerateInvoice(userId, productId, amount);

        // Step 5: Send confirmation
        email.SendConfirmation(userId, invoiceId);

        Console.WriteLine("Order placed successfully!");
    }
}
```

**go**

```go
package main

import "fmt"

type InventoryService struct{}

func (s *InventoryService) checkStock(productID string) bool {
	fmt.Println("Inventory: Checking stock for product " + productID)
	fmt.Println("Inventory: Product is available.")
	return true
}

func (s *InventoryService) reserveItem(productID string) {
	fmt.Println("Inventory: Reserving item " + productID)
	fmt.Println("Inventory: Item reserved successfully.")
}

type PaymentService struct{}

func (s *PaymentService) processPayment(userID string, amount float64) bool {
	fmt.Printf("Payment: Processing $%v for user %s\n", amount, userID)
	fmt.Println("Payment: Payment approved.")
	return true
}

type InvoiceService struct {
	nextInvoiceNumber int
}

func NewInvoiceService() *InvoiceService {
	return &InvoiceService{nextInvoiceNumber: 1001}
}

func (s *InvoiceService) generateInvoice(userID, productID string, amount float64) string {
	invoiceID := fmt.Sprintf("INV-%d", s.nextInvoiceNumber)
	s.nextInvoiceNumber++
	fmt.Println("Invoice: Generating invoice " + invoiceID)
	fmt.Printf("Invoice: Invoice created for $%v\n", amount)
	return invoiceID
}

type EmailService struct{}

func (s *EmailService) sendConfirmation(userID, invoiceID string) {
	fmt.Println("Email: Sending confirmation to user " + userID)
	fmt.Println("Email: Confirmation sent. Invoice: " + invoiceID)
}

func main() {
	userID := "USR-001"
	productID := "PRD-42"
	amount := 149.99

	// Client must create and manage all subsystems
	inventory := &InventoryService{}
	payment := &PaymentService{}
	invoice := NewInvoiceService()
	email := &EmailService{}

	fmt.Println("--- Placing Order ---")

	// Step 1: Check stock
	if !inventory.checkStock(productID) {
		fmt.Println("Order failed: Product out of stock.")
		return
	}

	// Step 2: Process payment
	if !payment.processPayment(userID, amount) {
		fmt.Println("Order failed: Payment declined.")
		return
	}

	// Step 3: Reserve the item
	inventory.reserveItem(productID)

	// Step 4: Generate invoice
	invoiceID := invoice.generateInvoice(userID, productID, amount)

	// Step 5: Send confirmation
	email.sendConfirmation(userID, invoiceID)

	fmt.Println("Order placed successfully!")
}
```

Now imagine placing an order from three different places a web controller, a mobile API, and a scheduled retry job. You would have to duplicate this entire sequence every single time.

---

#### What's Wrong With This Design?

The client is directly interacting with multiple subsystems, making the system complex, tightly coupled, and hard to maintain.

**1. High Client Complexity**

The client must know every subsystem, every method, the correct order, and every failure condition. This is way too much responsibility for a client class.

**2. Tight Coupling**

The client directly depends on all four services. Change one method signature anywhere and every client that places orders breaks.

**3. Poor Maintainability**

Want to add a loyalty points system? A fraud check? A SMS notification? You have to update every single place that places orders duplicating logic and introducing inconsistency.

**4. Difficult Testing**

Testing the client means mocking four different subsystems and setting up the entire sequence for every single test case.

---

#### What We Need

- Hide the complexity of all four subsystems behind one simple interface.  

- Let the client place an order with a single method call.  

- Keep all orchestration logic in one place so changes only happen once.  

- Make the system easy to test, extend, and maintain.

This is exactly where the **Facade Pattern** fits in.

---

## 2. The Facade Design Pattern

The **Facade Pattern** provides a **single, simplified interface** to a complex system that contains multiple subsystems. Instead of the client dealing with many different classes and method calls, it interacts with **one high-level object (the Facade)** which internally coordinates everything.

---

#### Real-World Analogy

Imagine staying at a **luxury hotel**. As a guest (the client), you could call housekeeping for extra towels, the restaurant to book a table, and valet service to bring your car.

But instead of contacting each department separately, you simply call the **Front Desk Concierge (the Facade)**.

You might say:

> *"Please arrange dinner for me at 8 PM and have my car ready afterwards."*

The concierge then communicates with the **restaurant, valet, and other hotel services (subsystems)** to complete your request.

From the guest’s perspective, everything happens through **one simple point of contact**, while the internal coordination remains hidden.

![image.png](../images/facade/1778245781601-4b8c3856.png)

## Components in the Facade Pattern

The Facade pattern consists of three main components that together simplify interaction with complex subsystems while keeping the system modular and maintainable.

##### 1. Facade (Example: DeploymentFacade)

The **Facade** understands which subsystem classes are required and the correct sequence in which they should be used.

It exposes a **simple method for the client** while internally delegating work to different subsystems.

##### 2. Subsystem Classes (Example: VersionControlSystem, BuildSystem)

Subsystem classes contain the **actual implementation and business logic** for individual tasks.

They operate independently and **do not depend on the facade**, meaning they can still be used directly if needed.

##### 3. Client (Example: Main Application or Script)

The **client interacts only with the Facade** instead of calling each subsystem individually.

This greatly simplifies the client code and reduces dependency on internal system details.

---

## 3. Implementing the Facade

The `CoffeeMachineFacade` class serves as a single, unified interface to everything involved in making a cup of coffee.

Internally it holds references to four simple components:

- `Grinder` Grinds the coffee beans
- `Heater` Heats the water to the right temperature
- `Brewer` Brews the coffee
- `Cup` Pours the final drink

Instead of forcing the client to call each of these in the right order, the facade wraps it all into one method: `makeCoffee()`.

#### How It Works

![image.png](../images/facade/1778245781804-e5c5529e.png)

The client makes one call. The facade handles every step inside. If heating fails, it stops early. The client never knows which part went wrong.

![image.png](../images/facade/1778245782066-c97e6097.png)

##### The Facade Class

**javascript**

```javascript
class CoffeeMachineFacade {
    private Grinder grinder = new Grinder();
    private Heater  heater  = new Heater();
    private Brewer  brewer  = new Brewer();
    private Cup     cup     = new Cup();

    public boolean makeCoffee() {
        System.out.println("\nFACADE: --- Starting coffee preparation ---");

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                System.err.println("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.brewCoffee()) {
                System.err.println("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.pourIntoCup();

            System.out.println("FACADE: Your coffee is ready! Enjoy!");

        } catch (Exception e) {
            System.err.println("FACADE: Something went wrong: " + e.getMessage());
            return false;
        }

        return true;
    }
}
```

**python**

```python
import sys


class Grinder:
    def grind_beans(self):
        print("Grinding coffee beans...")


class Heater:
    def heat_water(self):
        print("Heating water...")
        return True


class Brewer:
    def brew_coffee(self):
        print("Brewing coffee...")
        return True


class Cup:
    def pour_into_cup(self):
        print("Pouring into cup...")


class CoffeeMachineFacade:
    def __init__(self):
        self.grinder = Grinder()
        self.heater = Heater()
        self.brewer = Brewer()
        self.cup = Cup()

    def make_coffee(self):
        print("\nFACADE: --- Starting coffee preparation ---")

        try:
            self.grinder.grind_beans()

            if not self.heater.heat_water():
                print("FACADE: FAILED - Water could not be heated.", file=sys.stderr)
                return False

            if not self.brewer.brew_coffee():
                print("FACADE: FAILED - Brewing did not complete.", file=sys.stderr)
                return False

            self.cup.pour_into_cup()

            print("FACADE: Your coffee is ready! Enjoy!")

        except Exception as e:
            print(f"FACADE: Something went wrong: {e}", file=sys.stderr)
            return False

        return True


if __name__ == "__main__":
    machine = CoffeeMachineFacade()
    machine.make_coffee()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();
        machine.makeCoffee();
    }
}

class Grinder {
    public void grindBeans() {
        System.out.println("Grinding coffee beans...");
    }
}

class Heater {
    public boolean heatWater() {
        System.out.println("Heating water...");
        return true;
    }
}

class Brewer {
    public boolean brewCoffee() {
        System.out.println("Brewing coffee...");
        return true;
    }
}

class Cup {
    public void pourIntoCup() {
        System.out.println("Pouring into cup...");
    }
}

class CoffeeMachineFacade {
    private Grinder grinder = new Grinder();
    private Heater  heater  = new Heater();
    private Brewer  brewer  = new Brewer();
    private Cup     cup     = new Cup();

    public boolean makeCoffee() {
        System.out.println("\nFACADE: --- Starting coffee preparation ---");

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                System.err.println("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.brewCoffee()) {
                System.err.println("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.pourIntoCup();

            System.out.println("FACADE: Your coffee is ready! Enjoy!");

        } catch (Exception e) {
            System.err.println("FACADE: Something went wrong: " + e.getMessage());
            return false;
        }

        return true;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <exception>
using namespace std;

class Grinder {
public:
    void grindBeans() { cout << "Grinding coffee beans..." << endl; }
};

class Heater {
public:
    bool heatWater() {
        cout << "Heating water..." << endl;
        return true;
    }
};

class Brewer {
public:
    bool brewCoffee() {
        cout << "Brewing coffee..." << endl;
        return true;
    }
};

class Cup {
public:
    void pourIntoCup() { cout << "Pouring into cup..." << endl; }
};

class CoffeeMachineFacade {
    Grinder grinder;
    Heater heater;
    Brewer brewer;
    Cup cup;
public:
    bool makeCoffee() {
        cout << endl << "FACADE: --- Starting coffee preparation ---" << endl;

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                cerr << "FACADE: FAILED - Water could not be heated." << endl;
                return false;
            }

            if (!brewer.brewCoffee()) {
                cerr << "FACADE: FAILED - Brewing did not complete." << endl;
                return false;
            }

            cup.pourIntoCup();

            cout << "FACADE: Your coffee is ready! Enjoy!" << endl;

        } catch (const exception& e) {
            cerr << "FACADE: Something went wrong: " << e.what() << endl;
            return false;
        }

        return true;
    }
};

int main() {
    CoffeeMachineFacade machine;
    machine.makeCoffee();
    return 0;
}
```

**csharp**

```csharp
using System;

class Grinder
{
    public void GrindBeans()
    {
        Console.WriteLine("Grinding coffee beans...");
    }
}

class Heater
{
    public bool HeatWater()
    {
        Console.WriteLine("Heating water...");
        return true;
    }
}

class Brewer
{
    public bool BrewCoffee()
    {
        Console.WriteLine("Brewing coffee...");
        return true;
    }
}

class Cup
{
    public void PourIntoCup()
    {
        Console.WriteLine("Pouring into cup...");
    }
}

class CoffeeMachineFacade
{
    private Grinder grinder = new Grinder();
    private Heater  heater  = new Heater();
    private Brewer  brewer  = new Brewer();
    private Cup     cup     = new Cup();

    public bool MakeCoffee()
    {
        Console.WriteLine("\nFACADE: --- Starting coffee preparation ---");

        try
        {
            grinder.GrindBeans();

            if (!heater.HeatWater())
            {
                Console.Error.WriteLine("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.BrewCoffee())
            {
                Console.Error.WriteLine("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.PourIntoCup();

            Console.WriteLine("FACADE: Your coffee is ready! Enjoy!");
        }
        catch (Exception e)
        {
            Console.Error.WriteLine("FACADE: Something went wrong: " + e.Message);
            return false;
        }

        return true;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();
        machine.MakeCoffee();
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

type Grinder struct{}

func (g *Grinder) grindBeans() {
	fmt.Println("Grinding coffee beans...")
}

type Heater struct{}

func (h *Heater) heatWater() bool {
	fmt.Println("Heating water...")
	return true
}

type Brewer struct{}

func (b *Brewer) brewCoffee() bool {
	fmt.Println("Brewing coffee...")
	return true
}

type Cup struct{}

func (c *Cup) pourIntoCup() {
	fmt.Println("Pouring into cup...")
}

type CoffeeMachineFacade struct {
	grinder Grinder
	heater  Heater
	brewer  Brewer
	cup     Cup
}

func (f *CoffeeMachineFacade) makeCoffee() bool {
	fmt.Println("\nFACADE: --- Starting coffee preparation ---")

	f.grinder.grindBeans()

	if !f.heater.heatWater() {
		fmt.Fprintln(os.Stderr, "FACADE: FAILED - Water could not be heated.")
		return false
	}

	if !f.brewer.brewCoffee() {
		fmt.Fprintln(os.Stderr, "FACADE: FAILED - Brewing did not complete.")
		return false
	}

	f.cup.pourIntoCup()

	fmt.Println("FACADE: Your coffee is ready! Enjoy!")

	return true
}

func main() {
	machine := &CoffeeMachineFacade{}
	machine.makeCoffee()
}
```

The client does not touch`Grinder`,`Heater`,`Brewer`, or`Cup`directly. It simply calls`makeCoffee()`and gets coffee.

#### Using the Facade from the Client

**javascript**

```javascript
public class CoffeeApp {
    public static void main(String[] args) {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();

        // Morning coffee
        machine.makeCoffee();

        // Another one after lunch
        System.out.println("\n--- Second cup ---");
        machine.makeCoffee();
    }
}
```

**python**

```python
import sys


class Grinder:
    def grind_beans(self):
        print("Grinding coffee beans...")


class Heater:
    def heat_water(self):
        print("Heating water...")
        return True


class Brewer:
    def brew_coffee(self):
        print("Brewing coffee...")
        return True


class Cup:
    def pour_into_cup(self):
        print("Pouring into cup...")


class CoffeeMachineFacade:
    def __init__(self):
        self.grinder = Grinder()
        self.heater = Heater()
        self.brewer = Brewer()
        self.cup = Cup()

    def make_coffee(self):
        print("\nFACADE: --- Starting coffee preparation ---")

        try:
            self.grinder.grind_beans()

            if not self.heater.heat_water():
                print("FACADE: FAILED - Water could not be heated.", file=sys.stderr)
                return False

            if not self.brewer.brew_coffee():
                print("FACADE: FAILED - Brewing did not complete.", file=sys.stderr)
                return False

            self.cup.pour_into_cup()

            print("FACADE: Your coffee is ready! Enjoy!")

        except Exception as e:
            print(f"FACADE: Something went wrong: {e}", file=sys.stderr)
            return False

        return True


if __name__ == "__main__":
    machine = CoffeeMachineFacade()

    # Morning coffee
    machine.make_coffee()

    # Another one after lunch
    print("\n--- Second cup ---")
    machine.make_coffee()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();

        // Morning coffee
        machine.makeCoffee();

        // Another one after lunch
        System.out.println("\n--- Second cup ---");
        machine.makeCoffee();
    }
}

class Grinder {
    public void grindBeans() {
        System.out.println("Grinding coffee beans...");
    }
}

class Heater {
    public boolean heatWater() {
        System.out.println("Heating water...");
        return true;
    }
}

class Brewer {
    public boolean brewCoffee() {
        System.out.println("Brewing coffee...");
        return true;
    }
}

class Cup {
    public void pourIntoCup() {
        System.out.println("Pouring into cup...");
    }
}

class CoffeeMachineFacade {
    private Grinder grinder = new Grinder();
    private Heater  heater  = new Heater();
    private Brewer  brewer  = new Brewer();
    private Cup     cup     = new Cup();

    public boolean makeCoffee() {
        System.out.println("\nFACADE: --- Starting coffee preparation ---");

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                System.err.println("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.brewCoffee()) {
                System.err.println("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.pourIntoCup();

            System.out.println("FACADE: Your coffee is ready! Enjoy!");

        } catch (Exception e) {
            System.err.println("FACADE: Something went wrong: " + e.getMessage());
            return false;
        }

        return true;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <exception>
using namespace std;

class Grinder {
public:
    void grindBeans() { cout << "Grinding coffee beans..." << endl; }
};

class Heater {
public:
    bool heatWater() {
        cout << "Heating water..." << endl;
        return true;
    }
};

class Brewer {
public:
    bool brewCoffee() {
        cout << "Brewing coffee..." << endl;
        return true;
    }
};

class Cup {
public:
    void pourIntoCup() { cout << "Pouring into cup..." << endl; }
};

class CoffeeMachineFacade {
    Grinder grinder;
    Heater heater;
    Brewer brewer;
    Cup cup;
public:
    bool makeCoffee() {
        cout << endl << "FACADE: --- Starting coffee preparation ---" << endl;

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                cerr << "FACADE: FAILED - Water could not be heated." << endl;
                return false;
            }

            if (!brewer.brewCoffee()) {
                cerr << "FACADE: FAILED - Brewing did not complete." << endl;
                return false;
            }

            cup.pourIntoCup();

            cout << "FACADE: Your coffee is ready! Enjoy!" << endl;

        } catch (const exception& e) {
            cerr << "FACADE: Something went wrong: " << e.what() << endl;
            return false;
        }

        return true;
    }
};

int main() {
    CoffeeMachineFacade machine;

    // Morning coffee
    machine.makeCoffee();

    // Another one after lunch
    cout << endl << "--- Second cup ---" << endl;
    machine.makeCoffee();
    return 0;
}
```

**csharp**

```csharp
using System;

class Grinder
{
    public void GrindBeans()
    {
        Console.WriteLine("Grinding coffee beans...");
    }
}

class Heater
{
    public bool HeatWater()
    {
        Console.WriteLine("Heating water...");
        return true;
    }
}

class Brewer
{
    public bool BrewCoffee()
    {
        Console.WriteLine("Brewing coffee...");
        return true;
    }
}

class Cup
{
    public void PourIntoCup()
    {
        Console.WriteLine("Pouring into cup...");
    }
}

class CoffeeMachineFacade
{
    private Grinder grinder = new Grinder();
    private Heater  heater  = new Heater();
    private Brewer  brewer  = new Brewer();
    private Cup     cup     = new Cup();

    public bool MakeCoffee()
    {
        Console.WriteLine("\nFACADE: --- Starting coffee preparation ---");

        try
        {
            grinder.GrindBeans();

            if (!heater.HeatWater())
            {
                Console.Error.WriteLine("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.BrewCoffee())
            {
                Console.Error.WriteLine("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.PourIntoCup();

            Console.WriteLine("FACADE: Your coffee is ready! Enjoy!");
        }
        catch (Exception e)
        {
            Console.Error.WriteLine("FACADE: Something went wrong: " + e.Message);
            return false;
        }

        return true;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();

        // Morning coffee
        machine.MakeCoffee();

        // Another one after lunch
        Console.WriteLine("\n--- Second cup ---");
        machine.MakeCoffee();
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

type Grinder struct{}

func (g *Grinder) grindBeans() {
	fmt.Println("Grinding coffee beans...")
}

type Heater struct{}

func (h *Heater) heatWater() bool {
	fmt.Println("Heating water...")
	return true
}

type Brewer struct{}

func (b *Brewer) brewCoffee() bool {
	fmt.Println("Brewing coffee...")
	return true
}

type Cup struct{}

func (c *Cup) pourIntoCup() {
	fmt.Println("Pouring into cup...")
}

type CoffeeMachineFacade struct {
	grinder Grinder
	heater  Heater
	brewer  Brewer
	cup     Cup
}

func (f *CoffeeMachineFacade) makeCoffee() bool {
	fmt.Println("\nFACADE: --- Starting coffee preparation ---")

	f.grinder.grindBeans()

	if !f.heater.heatWater() {
		fmt.Fprintln(os.Stderr, "FACADE: FAILED - Water could not be heated.")
		return false
	}

	if !f.brewer.brewCoffee() {
		fmt.Fprintln(os.Stderr, "FACADE: FAILED - Brewing did not complete.")
		return false
	}

	f.cup.pourIntoCup()

	fmt.Println("FACADE: Your coffee is ready! Enjoy!")

	return true
}

func main() {
	machine := &CoffeeMachineFacade{}

	// Morning coffee
	machine.makeCoffee()

	// Another one after lunch
	fmt.Println("\n--- Second cup ---")
	machine.makeCoffee()
}
```

**Simple, clean, and easy to use. **The client doesn’t need to know how many steps happen internally it simply calls one method and gets the result, just like pressing a button on a coffee machine and getting coffee.

#### Output:

**java**

```java
FACADE: --- Starting coffee preparation ---
Grinding coffee beans...
Heating water...
Brewing coffee...
Pouring into cup...
FACADE: Your coffee is ready! Enjoy!

--- Second cup ---

FACADE: --- Starting coffee preparation ---
Grinding coffee beans...
Heating water...
Brewing coffee...
Pouring into cup...
FACADE: Your coffee is ready! Enjoy!
```

## 

## Growing the System Without Touching the Client

Tomorrow the machine gets new features:

- `makeLatte(milkType)` brew with steamed milk
- `makeIcedCoffee()` brew over ice
- `cleanMachine()` run a cleaning cycle

You just add new classes behind the scenes `MilkSteamer`, `IceTray`, `CleaningCycle` and expose them as new methods on the facade.

**java**

```java
public class Main {
    public static void main(String[] args) {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();

        machine.makeLatte("oat");
        machine.makeIcedCoffee();
        machine.cleanMachine();
    }
}

class Grinder {
    public void grindBeans() {
        System.out.println("Grinding coffee beans...");
    }
}

class Heater {
    public boolean heatWater() {
        System.out.println("Heating water...");
        return true;
    }
}

class Brewer {
    public boolean brewCoffee() {
        System.out.println("Brewing coffee...");
        return true;
    }
}

class Cup {
    public void pourIntoCup() {
        System.out.println("Pouring into cup...");
    }
}

class MilkSteamer {
    public void steamMilk(String milkType) {
        System.out.println("Steaming " + milkType + " milk...");
    }
}

class IceTray {
    public void addIce() {
        System.out.println("Adding ice...");
    }
}

class CleaningCycle {
    public void runCleaning() {
        System.out.println("Running cleaning cycle...");
    }
}

class CoffeeMachineFacade {
    private Grinder       grinder       = new Grinder();
    private Heater        heater        = new Heater();
    private Brewer        brewer        = new Brewer();
    private Cup           cup           = new Cup();
    private MilkSteamer   milkSteamer   = new MilkSteamer();
    private IceTray       iceTray       = new IceTray();
    private CleaningCycle cleaningCycle = new CleaningCycle();

    public boolean makeCoffee() {
        System.out.println("\nFACADE: --- Starting coffee preparation ---");

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                System.err.println("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.brewCoffee()) {
                System.err.println("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.pourIntoCup();

            System.out.println("FACADE: Your coffee is ready! Enjoy!");

        } catch (Exception e) {
            System.err.println("FACADE: Something went wrong: " + e.getMessage());
            return false;
        }

        return true;
    }

    public void makeLatte(String milkType) {
        System.out.println("\nFACADE: --- Starting latte with " + milkType + " milk ---");
        grinder.grindBeans();
        heater.heatWater();
        brewer.brewCoffee();
        milkSteamer.steamMilk(milkType);
        cup.pourIntoCup();
        System.out.println("FACADE: Your latte is ready!");
    }

    public void makeIcedCoffee() {
        System.out.println("\nFACADE: --- Starting iced coffee ---");
        grinder.grindBeans();
        heater.heatWater();
        brewer.brewCoffee();
        iceTray.addIce();
        cup.pourIntoCup();
        System.out.println("FACADE: Your iced coffee is ready!");
    }

    public void cleanMachine() {
        System.out.println("\nFACADE: --- Cleaning the machine ---");
        cleaningCycle.runCleaning();
        System.out.println("FACADE: Machine is clean.");
    }
}
```

**python**

```python
import sys


class Grinder:
    def grind_beans(self):
        print("Grinding coffee beans...")


class Heater:
    def heat_water(self):
        print("Heating water...")
        return True


class Brewer:
    def brew_coffee(self):
        print("Brewing coffee...")
        return True


class Cup:
    def pour_into_cup(self):
        print("Pouring into cup...")


class MilkSteamer:
    def steam_milk(self, milk_type):
        print(f"Steaming {milk_type} milk...")


class IceTray:
    def add_ice(self):
        print("Adding ice...")


class CleaningCycle:
    def run_cleaning(self):
        print("Running cleaning cycle...")


class CoffeeMachineFacade:
    def __init__(self):
        self.grinder = Grinder()
        self.heater = Heater()
        self.brewer = Brewer()
        self.cup = Cup()
        self.milk_steamer = MilkSteamer()
        self.ice_tray = IceTray()
        self.cleaning_cycle = CleaningCycle()

    def make_coffee(self):
        print("\nFACADE: --- Starting coffee preparation ---")

        try:
            self.grinder.grind_beans()

            if not self.heater.heat_water():
                print("FACADE: FAILED - Water could not be heated.", file=sys.stderr)
                return False

            if not self.brewer.brew_coffee():
                print("FACADE: FAILED - Brewing did not complete.", file=sys.stderr)
                return False

            self.cup.pour_into_cup()

            print("FACADE: Your coffee is ready! Enjoy!")

        except Exception as e:
            print(f"FACADE: Something went wrong: {e}", file=sys.stderr)
            return False

        return True

    def make_latte(self, milk_type):
        print(f"\nFACADE: --- Starting latte with {milk_type} milk ---")
        self.grinder.grind_beans()
        self.heater.heat_water()
        self.brewer.brew_coffee()
        self.milk_steamer.steam_milk(milk_type)
        self.cup.pour_into_cup()
        print("FACADE: Your latte is ready!")

    def make_iced_coffee(self):
        print("\nFACADE: --- Starting iced coffee ---")
        self.grinder.grind_beans()
        self.heater.heat_water()
        self.brewer.brew_coffee()
        self.ice_tray.add_ice()
        self.cup.pour_into_cup()
        print("FACADE: Your iced coffee is ready!")

    def clean_machine(self):
        print("\nFACADE: --- Cleaning the machine ---")
        self.cleaning_cycle.run_cleaning()
        print("FACADE: Machine is clean.")


if __name__ == "__main__":
    machine = CoffeeMachineFacade()

    machine.make_latte("oat")
    machine.make_iced_coffee()
    machine.clean_machine()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <exception>
using namespace std;

class Grinder {
public:
    void grindBeans() { cout << "Grinding coffee beans..." << endl; }
};

class Heater {
public:
    bool heatWater() {
        cout << "Heating water..." << endl;
        return true;
    }
};

class Brewer {
public:
    bool brewCoffee() {
        cout << "Brewing coffee..." << endl;
        return true;
    }
};

class Cup {
public:
    void pourIntoCup() { cout << "Pouring into cup..." << endl; }
};

class MilkSteamer {
public:
    void steamMilk(const string& milkType) { cout << "Steaming " << milkType << " milk..." << endl; }
};

class IceTray {
public:
    void addIce() { cout << "Adding ice..." << endl; }
};

class CleaningCycle {
public:
    void runCleaning() { cout << "Running cleaning cycle..." << endl; }
};

class CoffeeMachineFacade {
    Grinder grinder;
    Heater heater;
    Brewer brewer;
    Cup cup;
    MilkSteamer milkSteamer;
    IceTray iceTray;
    CleaningCycle cleaningCycle;
public:
    bool makeCoffee() {
        cout << endl << "FACADE: --- Starting coffee preparation ---" << endl;

        try {
            grinder.grindBeans();

            if (!heater.heatWater()) {
                cerr << "FACADE: FAILED - Water could not be heated." << endl;
                return false;
            }

            if (!brewer.brewCoffee()) {
                cerr << "FACADE: FAILED - Brewing did not complete." << endl;
                return false;
            }

            cup.pourIntoCup();

            cout << "FACADE: Your coffee is ready! Enjoy!" << endl;

        } catch (const exception& e) {
            cerr << "FACADE: Something went wrong: " << e.what() << endl;
            return false;
        }

        return true;
    }

    void makeLatte(const string& milkType) {
        cout << endl << "FACADE: --- Starting latte with " << milkType << " milk ---" << endl;
        grinder.grindBeans();
        heater.heatWater();
        brewer.brewCoffee();
        milkSteamer.steamMilk(milkType);
        cup.pourIntoCup();
        cout << "FACADE: Your latte is ready!" << endl;
    }

    void makeIcedCoffee() {
        cout << endl << "FACADE: --- Starting iced coffee ---" << endl;
        grinder.grindBeans();
        heater.heatWater();
        brewer.brewCoffee();
        iceTray.addIce();
        cup.pourIntoCup();
        cout << "FACADE: Your iced coffee is ready!" << endl;
    }

    void cleanMachine() {
        cout << endl << "FACADE: --- Cleaning the machine ---" << endl;
        cleaningCycle.runCleaning();
        cout << "FACADE: Machine is clean." << endl;
    }
};

int main() {
    CoffeeMachineFacade machine;

    machine.makeLatte("oat");
    machine.makeIcedCoffee();
    machine.cleanMachine();
    return 0;
}
```

**csharp**

```csharp
using System;

class Grinder
{
    public void GrindBeans()
    {
        Console.WriteLine("Grinding coffee beans...");
    }
}

class Heater
{
    public bool HeatWater()
    {
        Console.WriteLine("Heating water...");
        return true;
    }
}

class Brewer
{
    public bool BrewCoffee()
    {
        Console.WriteLine("Brewing coffee...");
        return true;
    }
}

class Cup
{
    public void PourIntoCup()
    {
        Console.WriteLine("Pouring into cup...");
    }
}

class MilkSteamer
{
    public void SteamMilk(string milkType)
    {
        Console.WriteLine("Steaming " + milkType + " milk...");
    }
}

class IceTray
{
    public void AddIce()
    {
        Console.WriteLine("Adding ice...");
    }
}

class CleaningCycle
{
    public void RunCleaning()
    {
        Console.WriteLine("Running cleaning cycle...");
    }
}

class CoffeeMachineFacade
{
    private Grinder       grinder       = new Grinder();
    private Heater        heater        = new Heater();
    private Brewer        brewer        = new Brewer();
    private Cup           cup           = new Cup();
    private MilkSteamer   milkSteamer   = new MilkSteamer();
    private IceTray       iceTray       = new IceTray();
    private CleaningCycle cleaningCycle = new CleaningCycle();

    public bool MakeCoffee()
    {
        Console.WriteLine("\nFACADE: --- Starting coffee preparation ---");

        try
        {
            grinder.GrindBeans();

            if (!heater.HeatWater())
            {
                Console.Error.WriteLine("FACADE: FAILED - Water could not be heated.");
                return false;
            }

            if (!brewer.BrewCoffee())
            {
                Console.Error.WriteLine("FACADE: FAILED - Brewing did not complete.");
                return false;
            }

            cup.PourIntoCup();

            Console.WriteLine("FACADE: Your coffee is ready! Enjoy!");
        }
        catch (Exception e)
        {
            Console.Error.WriteLine("FACADE: Something went wrong: " + e.Message);
            return false;
        }

        return true;
    }

    public void MakeLatte(string milkType)
    {
        Console.WriteLine("\nFACADE: --- Starting latte with " + milkType + " milk ---");
        grinder.GrindBeans();
        heater.HeatWater();
        brewer.BrewCoffee();
        milkSteamer.SteamMilk(milkType);
        cup.PourIntoCup();
        Console.WriteLine("FACADE: Your latte is ready!");
    }

    public void MakeIcedCoffee()
    {
        Console.WriteLine("\nFACADE: --- Starting iced coffee ---");
        grinder.GrindBeans();
        heater.HeatWater();
        brewer.BrewCoffee();
        iceTray.AddIce();
        cup.PourIntoCup();
        Console.WriteLine("FACADE: Your iced coffee is ready!");
    }

    public void CleanMachine()
    {
        Console.WriteLine("\nFACADE: --- Cleaning the machine ---");
        cleaningCycle.RunCleaning();
        Console.WriteLine("FACADE: Machine is clean.");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CoffeeMachineFacade machine = new CoffeeMachineFacade();

        machine.MakeLatte("oat");
        machine.MakeIcedCoffee();
        machine.CleanMachine();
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

type Grinder struct{}

func (g *Grinder) grindBeans() {
	fmt.Println("Grinding coffee beans...")
}

type Heater struct{}

func (h *Heater) heatWater() bool {
	fmt.Println("Heating water...")
	return true
}

type Brewer struct{}

func (b *Brewer) brewCoffee() bool {
	fmt.Println("Brewing coffee...")
	return true
}

type Cup struct{}

func (c *Cup) pourIntoCup() {
	fmt.Println("Pouring into cup...")
}

type MilkSteamer struct{}

func (m *MilkSteamer) steamMilk(milkType string) {
	fmt.Println("Steaming " + milkType + " milk...")
}

type IceTray struct{}

func (i *IceTray) addIce() {
	fmt.Println("Adding ice...")
}

type CleaningCycle struct{}

func (c *CleaningCycle) runCleaning() {
	fmt.Println("Running cleaning cycle...")
}

type CoffeeMachineFacade struct {
	grinder       Grinder
	heater        Heater
	brewer        Brewer
	cup           Cup
	milkSteamer   MilkSteamer
	iceTray       IceTray
	cleaningCycle CleaningCycle
}

func (f *CoffeeMachineFacade) makeCoffee() bool {
	fmt.Println("\nFACADE: --- Starting coffee preparation ---")

	f.grinder.grindBeans()

	if !f.heater.heatWater() {
		fmt.Fprintln(os.Stderr, "FACADE: FAILED - Water could not be heated.")
		return false
	}

	if !f.brewer.brewCoffee() {
		fmt.Fprintln(os.Stderr, "FACADE: FAILED - Brewing did not complete.")
		return false
	}

	f.cup.pourIntoCup()

	fmt.Println("FACADE: Your coffee is ready! Enjoy!")

	return true
}

func (f *CoffeeMachineFacade) makeLatte(milkType string) {
	fmt.Println("\nFACADE: --- Starting latte with " + milkType + " milk ---")
	f.grinder.grindBeans()
	f.heater.heatWater()
	f.brewer.brewCoffee()
	f.milkSteamer.steamMilk(milkType)
	f.cup.pourIntoCup()
	fmt.Println("FACADE: Your latte is ready!")
}

func (f *CoffeeMachineFacade) makeIcedCoffee() {
	fmt.Println("\nFACADE: --- Starting iced coffee ---")
	f.grinder.grindBeans()
	f.heater.heatWater()
	f.brewer.brewCoffee()
	f.iceTray.addIce()
	f.cup.pourIntoCup()
	fmt.Println("FACADE: Your iced coffee is ready!")
}

func (f *CoffeeMachineFacade) cleanMachine() {
	fmt.Println("\nFACADE: --- Cleaning the machine ---")
	f.cleaningCycle.runCleaning()
	fmt.Println("FACADE: Machine is clean.")
}

func main() {
	machine := &CoffeeMachineFacade{}

	machine.makeLatte("oat")
	machine.makeIcedCoffee()
	machine.cleanMachine()
}
```

Clients that only want basic coffee keep calling`makeCoffee()`and never see the new parts. Clients that want lattes get a clean new method. The machine can grow as complex as it needs to the facade keeps the outside simple and stable.

---

## 4. Practical Example: Restaurant Order System

Imagine you walk into a restaurant and tell the waiter *"I'd like pasta please."*

Behind the scenes the waiter tells the chef to cook it, the kitchen manages inventory, the billing system calculates the price, and the delivery staff brings it to your table.

Without a facade, every part of your app the table app, the waiter's handheld device, the online order portal needs to coordinate all of those steps manually. A `RestaurantFacade` wraps it all into `placeOrder()` and `closeTable()`.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245782237-6dd27fb1.png

**javascript**

```javascript
// --- Subsystems ---

class Chef {
    public void cookDish(String dish) { System.out.println("Chef: Cooking " + dish + "."); }
    public void stopCooking()         { System.out.println("Chef: Kitchen cleared."); }
}

class Inventory {
    public boolean checkIngredients(String dish) {
        System.out.println("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void deductIngredients(String dish) {
        System.out.println("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem {
    public double calculateBill(String dish) {
        System.out.println("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void processPayment(double amount) {
        System.out.println("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService {
    public void serveToTable(String dish, int tableNumber) {
        System.out.println("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void clearTable(int tableNumber) {
        System.out.println("Waiter: Table " + tableNumber + " cleared.");
    }
}
```

**python**

```python
# --- Subsystems ---

class Chef:
    def cook_dish(self, dish):
        print(f"Chef: Cooking {dish}.")

    def stop_cooking(self):
        print("Chef: Kitchen cleared.")


class Inventory:
    def check_ingredients(self, dish):
        print(f"Inventory: Checking ingredients for {dish}.")
        return True

    def deduct_ingredients(self, dish):
        print(f"Inventory: Ingredients deducted for {dish}.")


class BillingSystem:
    def calculate_bill(self, dish):
        print(f"Billing: Calculating total for {dish}.")
        return 12.99

    def process_payment(self, amount):
        print(f"Billing: Payment of ${amount} processed.")


class WaiterService:
    def serve_to_table(self, dish, table_number):
        print(f"Waiter: Serving {dish} to table {table_number}.")

    def clear_table(self, table_number):
        print(f"Waiter: Table {table_number} cleared.")


if __name__ == "__main__":
    chef = Chef()
    inventory = Inventory()
    billing = BillingSystem()
    waiter = WaiterService()

    inventory.check_ingredients("Pasta")
    chef.cook_dish("Pasta")
    waiter.serve_to_table("Pasta", 5)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Chef chef = new Chef();
        Inventory inventory = new Inventory();
        BillingSystem billing = new BillingSystem();
        WaiterService waiter = new WaiterService();

        inventory.checkIngredients("Pasta");
        chef.cookDish("Pasta");
        waiter.serveToTable("Pasta", 5);
    }
}

// --- Subsystems ---

class Chef {
    public void cookDish(String dish) { System.out.println("Chef: Cooking " + dish + "."); }
    public void stopCooking()         { System.out.println("Chef: Kitchen cleared."); }
}

class Inventory {
    public boolean checkIngredients(String dish) {
        System.out.println("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void deductIngredients(String dish) {
        System.out.println("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem {
    public double calculateBill(String dish) {
        System.out.println("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void processPayment(double amount) {
        System.out.println("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService {
    public void serveToTable(String dish, int tableNumber) {
        System.out.println("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void clearTable(int tableNumber) {
        System.out.println("Waiter: Table " + tableNumber + " cleared.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// --- Subsystems ---

class Chef {
public:
    void cookDish(const string& dish) { cout << "Chef: Cooking " << dish << "." << endl; }
    void stopCooking() { cout << "Chef: Kitchen cleared." << endl; }
};

class Inventory {
public:
    bool checkIngredients(const string& dish) {
        cout << "Inventory: Checking ingredients for " << dish << "." << endl;
        return true;
    }
    void deductIngredients(const string& dish) {
        cout << "Inventory: Ingredients deducted for " << dish << "." << endl;
    }
};

class BillingSystem {
public:
    double calculateBill(const string& dish) {
        cout << "Billing: Calculating total for " << dish << "." << endl;
        return 12.99;
    }
    void processPayment(double amount) {
        cout << "Billing: Payment of $" << amount << " processed." << endl;
    }
};

class WaiterService {
public:
    void serveToTable(const string& dish, int tableNumber) {
        cout << "Waiter: Serving " << dish << " to table " << tableNumber << "." << endl;
    }
    void clearTable(int tableNumber) {
        cout << "Waiter: Table " << tableNumber << " cleared." << endl;
    }
};

int main() {
    Chef chef;
    Inventory inventory;
    BillingSystem billing;
    WaiterService waiter;

    inventory.checkIngredients("Pasta");
    chef.cookDish("Pasta");
    waiter.serveToTable("Pasta", 5);
    return 0;
}
```

**csharp**

```csharp
using System;

// --- Subsystems ---

class Chef
{
    public void CookDish(string dish) { Console.WriteLine("Chef: Cooking " + dish + "."); }
    public void StopCooking()         { Console.WriteLine("Chef: Kitchen cleared."); }
}

class Inventory
{
    public bool CheckIngredients(string dish)
    {
        Console.WriteLine("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void DeductIngredients(string dish)
    {
        Console.WriteLine("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem
{
    public double CalculateBill(string dish)
    {
        Console.WriteLine("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void ProcessPayment(double amount)
    {
        Console.WriteLine("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService
{
    public void ServeToTable(string dish, int tableNumber)
    {
        Console.WriteLine("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void ClearTable(int tableNumber)
    {
        Console.WriteLine("Waiter: Table " + tableNumber + " cleared.");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Chef chef = new Chef();
        Inventory inventory = new Inventory();
        BillingSystem billing = new BillingSystem();
        WaiterService waiter = new WaiterService();

        inventory.CheckIngredients("Pasta");
        chef.CookDish("Pasta");
        waiter.ServeToTable("Pasta", 5);
    }
}
```

**go**

```go
package main

import "fmt"

// --- Subsystems ---

type Chef struct{}

func (c *Chef) cookDish(dish string) { fmt.Println("Chef: Cooking " + dish + ".") }
func (c *Chef) stopCooking()         { fmt.Println("Chef: Kitchen cleared.") }

type Inventory struct{}

func (i *Inventory) checkIngredients(dish string) bool {
	fmt.Println("Inventory: Checking ingredients for " + dish + ".")
	return true
}

func (i *Inventory) deductIngredients(dish string) {
	fmt.Println("Inventory: Ingredients deducted for " + dish + ".")
}

type BillingSystem struct{}

func (b *BillingSystem) calculateBill(dish string) float64 {
	fmt.Println("Billing: Calculating total for " + dish + ".")
	return 12.99
}

func (b *BillingSystem) processPayment(amount float64) {
	fmt.Printf("Billing: Payment of $%v processed.\n", amount)
}

type WaiterService struct{}

func (w *WaiterService) serveToTable(dish string, tableNumber int) {
	fmt.Printf("Waiter: Serving %s to table %d.\n", dish, tableNumber)
}

func (w *WaiterService) clearTable(tableNumber int) {
	fmt.Printf("Waiter: Table %d cleared.\n", tableNumber)
}

func main() {
	chef := &Chef{}
	inventory := &Inventory{}
	billing := &BillingSystem{}
	waiter := &WaiterService{}
	_ = billing

	inventory.checkIngredients("Pasta")
	chef.cookDish("Pasta")
	waiter.serveToTable("Pasta", 5)
}
```

#### Facade

**javascript**

```javascript
// --- Facade ---

class RestaurantFacade {
    private Chef          chef      = new Chef();
    private Inventory     inventory = new Inventory();
    private BillingSystem billing   = new BillingSystem();
    private WaiterService waiter    = new WaiterService();

    public void placeOrder(String dish, int tableNumber) {
        System.out.println("\n--- Taking order: " + dish + " for table " + tableNumber + " ---");
        if (!inventory.checkIngredients(dish)) {
            System.out.println("Sorry, " + dish + " is not available today.");
            return;
        }
        inventory.deductIngredients(dish);
        chef.cookDish(dish);
        waiter.serveToTable(dish, tableNumber);
        System.out.println("--- Order served! Enjoy your meal ---\n");
    }

    public void closeTable(String dish, int tableNumber) {
        System.out.println("\n--- Closing table " + tableNumber + " ---");
        double total = billing.calculateBill(dish);
        billing.processPayment(total);
        chef.stopCooking();
        waiter.clearTable(tableNumber);
        System.out.println("--- Thank you, have a great day! ---\n");
    }
}

```

**python**

```python
# --- Subsystems ---

class Chef:
    def cook_dish(self, dish):
        print(f"Chef: Cooking {dish}.")

    def stop_cooking(self):
        print("Chef: Kitchen cleared.")


class Inventory:
    def check_ingredients(self, dish):
        print(f"Inventory: Checking ingredients for {dish}.")
        return True

    def deduct_ingredients(self, dish):
        print(f"Inventory: Ingredients deducted for {dish}.")


class BillingSystem:
    def calculate_bill(self, dish):
        print(f"Billing: Calculating total for {dish}.")
        return 12.99

    def process_payment(self, amount):
        print(f"Billing: Payment of ${amount} processed.")


class WaiterService:
    def serve_to_table(self, dish, table_number):
        print(f"Waiter: Serving {dish} to table {table_number}.")

    def clear_table(self, table_number):
        print(f"Waiter: Table {table_number} cleared.")


# --- Facade ---

class RestaurantFacade:
    def __init__(self):
        self.chef = Chef()
        self.inventory = Inventory()
        self.billing = BillingSystem()
        self.waiter = WaiterService()

    def place_order(self, dish, table_number):
        print(f"\n--- Taking order: {dish} for table {table_number} ---")
        if not self.inventory.check_ingredients(dish):
            print(f"Sorry, {dish} is not available today.")
            return
        self.inventory.deduct_ingredients(dish)
        self.chef.cook_dish(dish)
        self.waiter.serve_to_table(dish, table_number)
        print("--- Order served! Enjoy your meal ---\n")

    def close_table(self, dish, table_number):
        print(f"\n--- Closing table {table_number} ---")
        total = self.billing.calculate_bill(dish)
        self.billing.process_payment(total)
        self.chef.stop_cooking()
        self.waiter.clear_table(table_number)
        print("--- Thank you, have a great day! ---\n")


if __name__ == "__main__":
    restaurant = RestaurantFacade()
    restaurant.place_order("Pasta", 5)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        RestaurantFacade restaurant = new RestaurantFacade();
        restaurant.placeOrder("Pasta", 5);
    }
}

// --- Subsystems ---

class Chef {
    public void cookDish(String dish) { System.out.println("Chef: Cooking " + dish + "."); }
    public void stopCooking()         { System.out.println("Chef: Kitchen cleared."); }
}

class Inventory {
    public boolean checkIngredients(String dish) {
        System.out.println("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void deductIngredients(String dish) {
        System.out.println("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem {
    public double calculateBill(String dish) {
        System.out.println("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void processPayment(double amount) {
        System.out.println("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService {
    public void serveToTable(String dish, int tableNumber) {
        System.out.println("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void clearTable(int tableNumber) {
        System.out.println("Waiter: Table " + tableNumber + " cleared.");
    }
}

// --- Facade ---

class RestaurantFacade {
    private Chef          chef      = new Chef();
    private Inventory     inventory = new Inventory();
    private BillingSystem billing   = new BillingSystem();
    private WaiterService waiter    = new WaiterService();

    public void placeOrder(String dish, int tableNumber) {
        System.out.println("\n--- Taking order: " + dish + " for table " + tableNumber + " ---");
        if (!inventory.checkIngredients(dish)) {
            System.out.println("Sorry, " + dish + " is not available today.");
            return;
        }
        inventory.deductIngredients(dish);
        chef.cookDish(dish);
        waiter.serveToTable(dish, tableNumber);
        System.out.println("--- Order served! Enjoy your meal ---\n");
    }

    public void closeTable(String dish, int tableNumber) {
        System.out.println("\n--- Closing table " + tableNumber + " ---");
        double total = billing.calculateBill(dish);
        billing.processPayment(total);
        chef.stopCooking();
        waiter.clearTable(tableNumber);
        System.out.println("--- Thank you, have a great day! ---\n");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// --- Subsystems ---

class Chef {
public:
    void cookDish(const string& dish) { cout << "Chef: Cooking " << dish << "." << endl; }
    void stopCooking() { cout << "Chef: Kitchen cleared." << endl; }
};

class Inventory {
public:
    bool checkIngredients(const string& dish) {
        cout << "Inventory: Checking ingredients for " << dish << "." << endl;
        return true;
    }
    void deductIngredients(const string& dish) {
        cout << "Inventory: Ingredients deducted for " << dish << "." << endl;
    }
};

class BillingSystem {
public:
    double calculateBill(const string& dish) {
        cout << "Billing: Calculating total for " << dish << "." << endl;
        return 12.99;
    }
    void processPayment(double amount) {
        cout << "Billing: Payment of $" << amount << " processed." << endl;
    }
};

class WaiterService {
public:
    void serveToTable(const string& dish, int tableNumber) {
        cout << "Waiter: Serving " << dish << " to table " << tableNumber << "." << endl;
    }
    void clearTable(int tableNumber) {
        cout << "Waiter: Table " << tableNumber << " cleared." << endl;
    }
};

// --- Facade ---

class RestaurantFacade {
    Chef chef;
    Inventory inventory;
    BillingSystem billing;
    WaiterService waiter;
public:
    void placeOrder(const string& dish, int tableNumber) {
        cout << endl << "--- Taking order: " << dish << " for table " << tableNumber << " ---" << endl;
        if (!inventory.checkIngredients(dish)) {
            cout << "Sorry, " << dish << " is not available today." << endl;
            return;
        }
        inventory.deductIngredients(dish);
        chef.cookDish(dish);
        waiter.serveToTable(dish, tableNumber);
        cout << "--- Order served! Enjoy your meal ---" << endl << endl;
    }

    void closeTable(const string& dish, int tableNumber) {
        cout << endl << "--- Closing table " << tableNumber << " ---" << endl;
        double total = billing.calculateBill(dish);
        billing.processPayment(total);
        chef.stopCooking();
        waiter.clearTable(tableNumber);
        cout << "--- Thank you, have a great day! ---" << endl << endl;
    }
};

int main() {
    RestaurantFacade restaurant;
    restaurant.placeOrder("Pasta", 5);
    return 0;
}
```

**csharp**

```csharp
using System;

// --- Subsystems ---

class Chef
{
    public void CookDish(string dish) { Console.WriteLine("Chef: Cooking " + dish + "."); }
    public void StopCooking()         { Console.WriteLine("Chef: Kitchen cleared."); }
}

class Inventory
{
    public bool CheckIngredients(string dish)
    {
        Console.WriteLine("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void DeductIngredients(string dish)
    {
        Console.WriteLine("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem
{
    public double CalculateBill(string dish)
    {
        Console.WriteLine("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void ProcessPayment(double amount)
    {
        Console.WriteLine("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService
{
    public void ServeToTable(string dish, int tableNumber)
    {
        Console.WriteLine("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void ClearTable(int tableNumber)
    {
        Console.WriteLine("Waiter: Table " + tableNumber + " cleared.");
    }
}

// --- Facade ---

class RestaurantFacade
{
    private Chef          chef      = new Chef();
    private Inventory     inventory = new Inventory();
    private BillingSystem billing   = new BillingSystem();
    private WaiterService waiter    = new WaiterService();

    public void PlaceOrder(string dish, int tableNumber)
    {
        Console.WriteLine("\n--- Taking order: " + dish + " for table " + tableNumber + " ---");
        if (!inventory.CheckIngredients(dish))
        {
            Console.WriteLine("Sorry, " + dish + " is " + "not available today.");
            return;
        }
        inventory.DeductIngredients(dish);
        chef.CookDish(dish);
        waiter.ServeToTable(dish, tableNumber);
        Console.WriteLine("--- Order served! Enjoy your meal ---\n");
    }

    public void CloseTable(string dish, int tableNumber)
    {
        Console.WriteLine("\n--- Closing table " + tableNumber + " ---");
        double total = billing.CalculateBill(dish);
        billing.ProcessPayment(total);
        chef.StopCooking();
        waiter.ClearTable(tableNumber);
        Console.WriteLine("--- Thank you, have a great day! ---\n");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        RestaurantFacade restaurant = new RestaurantFacade();
        restaurant.PlaceOrder("Pasta", 5);
    }
}
```

**go**

```go
package main

import "fmt"

// --- Subsystems ---

type Chef struct{}

func (c *Chef) cookDish(dish string) { fmt.Println("Chef: Cooking " + dish + ".") }
func (c *Chef) stopCooking()         { fmt.Println("Chef: Kitchen cleared.") }

type Inventory struct{}

func (i *Inventory) checkIngredients(dish string) bool {
	fmt.Println("Inventory: Checking ingredients for " + dish + ".")
	return true
}

func (i *Inventory) deductIngredients(dish string) {
	fmt.Println("Inventory: Ingredients deducted for " + dish + ".")
}

type BillingSystem struct{}

func (b *BillingSystem) calculateBill(dish string) float64 {
	fmt.Println("Billing: Calculating total for " + dish + ".")
	return 12.99
}

func (b *BillingSystem) processPayment(amount float64) {
	fmt.Printf("Billing: Payment of $%v processed.\n", amount)
}

type WaiterService struct{}

func (w *WaiterService) serveToTable(dish string, tableNumber int) {
	fmt.Printf("Waiter: Serving %s to table %d.\n", dish, tableNumber)
}

func (w *WaiterService) clearTable(tableNumber int) {
	fmt.Printf("Waiter: Table %d cleared.\n", tableNumber)
}

// --- Facade ---

type RestaurantFacade struct {
	chef      Chef
	inventory Inventory
	billing   BillingSystem
	waiter    WaiterService
}

func (r *RestaurantFacade) placeOrder(dish string, tableNumber int) {
	fmt.Printf("\n--- Taking order: %s for table %d ---\n", dish, tableNumber)
	if !r.inventory.checkIngredients(dish) {
		fmt.Println("Sorry, " + dish + " is not available today.")
		return
	}
	r.inventory.deductIngredients(dish)
	r.chef.cookDish(dish)
	r.waiter.serveToTable(dish, tableNumber)
	fmt.Print("--- Order served! Enjoy your meal ---\n\n")
}

func (r *RestaurantFacade) closeTable(dish string, tableNumber int) {
	fmt.Printf("\n--- Closing table %d ---\n", tableNumber)
	total := r.billing.calculateBill(dish)
	r.billing.processPayment(total)
	r.chef.stopCooking()
	r.waiter.clearTable(tableNumber)
	fmt.Print("--- Thank you, have a great day! ---\n\n")
}

func main() {
	restaurant := &RestaurantFacade{}
	restaurant.placeOrder("Pasta", 5)
}
```

#### Client

**javascript**

```javascript
// --- Client ---

public class RestaurantApp {
    public static void main(String[] args) {
        RestaurantFacade restaurant = new RestaurantFacade();

        restaurant.placeOrder("Pasta", 5);
        restaurant.closeTable("Pasta", 5);
    }
}
```

**python**

```python
# --- Subsystems ---

class Chef:
    def cook_dish(self, dish):
        print(f"Chef: Cooking {dish}.")

    def stop_cooking(self):
        print("Chef: Kitchen cleared.")


class Inventory:
    def check_ingredients(self, dish):
        print(f"Inventory: Checking ingredients for {dish}.")
        return True

    def deduct_ingredients(self, dish):
        print(f"Inventory: Ingredients deducted for {dish}.")


class BillingSystem:
    def calculate_bill(self, dish):
        print(f"Billing: Calculating total for {dish}.")
        return 12.99

    def process_payment(self, amount):
        print(f"Billing: Payment of ${amount} processed.")


class WaiterService:
    def serve_to_table(self, dish, table_number):
        print(f"Waiter: Serving {dish} to table {table_number}.")

    def clear_table(self, table_number):
        print(f"Waiter: Table {table_number} cleared.")


# --- Facade ---

class RestaurantFacade:
    def __init__(self):
        self.chef = Chef()
        self.inventory = Inventory()
        self.billing = BillingSystem()
        self.waiter = WaiterService()

    def place_order(self, dish, table_number):
        print(f"\n--- Taking order: {dish} for table {table_number} ---")
        if not self.inventory.check_ingredients(dish):
            print(f"Sorry, {dish} is not available today.")
            return
        self.inventory.deduct_ingredients(dish)
        self.chef.cook_dish(dish)
        self.waiter.serve_to_table(dish, table_number)
        print("--- Order served! Enjoy your meal ---\n")

    def close_table(self, dish, table_number):
        print(f"\n--- Closing table {table_number} ---")
        total = self.billing.calculate_bill(dish)
        self.billing.process_payment(total)
        self.chef.stop_cooking()
        self.waiter.clear_table(table_number)
        print("--- Thank you, have a great day! ---\n")


# --- Client ---

if __name__ == "__main__":
    restaurant = RestaurantFacade()

    restaurant.place_order("Pasta", 5)
    restaurant.close_table("Pasta", 5)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        RestaurantFacade restaurant = new RestaurantFacade();

        restaurant.placeOrder("Pasta", 5);
        restaurant.closeTable("Pasta", 5);
    }
}

// --- Subsystems ---

class Chef {
    public void cookDish(String dish) { System.out.println("Chef: Cooking " + dish + "."); }
    public void stopCooking()         { System.out.println("Chef: Kitchen cleared."); }
}

class Inventory {
    public boolean checkIngredients(String dish) {
        System.out.println("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void deductIngredients(String dish) {
        System.out.println("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem {
    public double calculateBill(String dish) {
        System.out.println("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void processPayment(double amount) {
        System.out.println("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService {
    public void serveToTable(String dish, int tableNumber) {
        System.out.println("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void clearTable(int tableNumber) {
        System.out.println("Waiter: Table " + tableNumber + " cleared.");
    }
}

// --- Facade ---

class RestaurantFacade {
    private Chef          chef      = new Chef();
    private Inventory     inventory = new Inventory();
    private BillingSystem billing   = new BillingSystem();
    private WaiterService waiter    = new WaiterService();

    public void placeOrder(String dish, int tableNumber) {
        System.out.println("\n--- Taking order: " + dish + " for table " + tableNumber + " ---");
        if (!inventory.checkIngredients(dish)) {
            System.out.println("Sorry, " + dish + " is not available today.");
            return;
        }
        inventory.deductIngredients(dish);
        chef.cookDish(dish);
        waiter.serveToTable(dish, tableNumber);
        System.out.println("--- Order served! Enjoy your meal ---\n");
    }

    public void closeTable(String dish, int tableNumber) {
        System.out.println("\n--- Closing table " + tableNumber + " ---");
        double total = billing.calculateBill(dish);
        billing.processPayment(total);
        chef.stopCooking();
        waiter.clearTable(tableNumber);
        System.out.println("--- Thank you, have a great day! ---\n");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// --- Subsystems ---

class Chef {
public:
    void cookDish(const string& dish) { cout << "Chef: Cooking " << dish << "." << endl; }
    void stopCooking() { cout << "Chef: Kitchen cleared." << endl; }
};

class Inventory {
public:
    bool checkIngredients(const string& dish) {
        cout << "Inventory: Checking ingredients for " << dish << "." << endl;
        return true;
    }
    void deductIngredients(const string& dish) {
        cout << "Inventory: Ingredients deducted for " << dish << "." << endl;
    }
};

class BillingSystem {
public:
    double calculateBill(const string& dish) {
        cout << "Billing: Calculating total for " << dish << "." << endl;
        return 12.99;
    }
    void processPayment(double amount) {
        cout << "Billing: Payment of $" << amount << " processed." << endl;
    }
};

class WaiterService {
public:
    void serveToTable(const string& dish, int tableNumber) {
        cout << "Waiter: Serving " << dish << " to table " << tableNumber << "." << endl;
    }
    void clearTable(int tableNumber) {
        cout << "Waiter: Table " << tableNumber << " cleared." << endl;
    }
};

// --- Facade ---

class RestaurantFacade {
    Chef chef;
    Inventory inventory;
    BillingSystem billing;
    WaiterService waiter;
public:
    void placeOrder(const string& dish, int tableNumber) {
        cout << endl << "--- Taking order: " << dish << " for table " << tableNumber << " ---" << endl;
        if (!inventory.checkIngredients(dish)) {
            cout << "Sorry, " << dish << " is not available today." << endl;
            return;
        }
        inventory.deductIngredients(dish);
        chef.cookDish(dish);
        waiter.serveToTable(dish, tableNumber);
        cout << "--- Order served! Enjoy your meal ---" << endl << endl;
    }

    void closeTable(const string& dish, int tableNumber) {
        cout << endl << "--- Closing table " << tableNumber << " ---" << endl;
        double total = billing.calculateBill(dish);
        billing.processPayment(total);
        chef.stopCooking();
        waiter.clearTable(tableNumber);
        cout << "--- Thank you, have a great day! ---" << endl << endl;
    }
};

// --- Client ---

int main() {
    RestaurantFacade restaurant;

    restaurant.placeOrder("Pasta", 5);
    restaurant.closeTable("Pasta", 5);
    return 0;
}
```

**csharp**

```csharp
using System;

// --- Subsystems ---

class Chef
{
    public void CookDish(string dish) { Console.WriteLine("Chef: Cooking " + dish + "."); }
    public void StopCooking()         { Console.WriteLine("Chef: Kitchen cleared."); }
}

class Inventory
{
    public bool CheckIngredients(string dish)
    {
        Console.WriteLine("Inventory: Checking ingredients for " + dish + ".");
        return true;
    }
    public void DeductIngredients(string dish)
    {
        Console.WriteLine("Inventory: Ingredients deducted for " + dish + ".");
    }
}

class BillingSystem
{
    public double CalculateBill(string dish)
    {
        Console.WriteLine("Billing: Calculating total for " + dish + ".");
        return 12.99;
    }
    public void ProcessPayment(double amount)
    {
        Console.WriteLine("Billing: Payment of $" + amount + " processed.");
    }
}

class WaiterService
{
    public void ServeToTable(string dish, int tableNumber)
    {
        Console.WriteLine("Waiter: Serving " + dish + " to table " + tableNumber + ".");
    }
    public void ClearTable(int tableNumber)
    {
        Console.WriteLine("Waiter: Table " + tableNumber + " cleared.");
    }
}

// --- Facade ---

class RestaurantFacade
{
    private Chef          chef      = new Chef();
    private Inventory     inventory = new Inventory();
    private BillingSystem billing   = new BillingSystem();
    private WaiterService waiter    = new WaiterService();

    public void PlaceOrder(string dish, int tableNumber)
    {
        Console.WriteLine("\n--- Taking order: " + dish + " for table " + tableNumber + " ---");
        if (!inventory.CheckIngredients(dish))
        {
            Console.WriteLine("Sorry, " + dish + " is " + "not available today.");
            return;
        }
        inventory.DeductIngredients(dish);
        chef.CookDish(dish);
        waiter.ServeToTable(dish, tableNumber);
        Console.WriteLine("--- Order served! Enjoy your meal ---\n");
    }

    public void CloseTable(string dish, int tableNumber)
    {
        Console.WriteLine("\n--- Closing table " + tableNumber + " ---");
        double total = billing.CalculateBill(dish);
        billing.ProcessPayment(total);
        chef.StopCooking();
        waiter.ClearTable(tableNumber);
        Console.WriteLine("--- Thank you, have a great day! ---\n");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        RestaurantFacade restaurant = new RestaurantFacade();

        restaurant.PlaceOrder("Pasta", 5);
        restaurant.CloseTable("Pasta", 5);
    }
}
```

**go**

```go
package main

import "fmt"

// --- Subsystems ---

type Chef struct{}

func (c *Chef) cookDish(dish string) { fmt.Println("Chef: Cooking " + dish + ".") }
func (c *Chef) stopCooking()         { fmt.Println("Chef: Kitchen cleared.") }

type Inventory struct{}

func (i *Inventory) checkIngredients(dish string) bool {
	fmt.Println("Inventory: Checking ingredients for " + dish + ".")
	return true
}

func (i *Inventory) deductIngredients(dish string) {
	fmt.Println("Inventory: Ingredients deducted for " + dish + ".")
}

type BillingSystem struct{}

func (b *BillingSystem) calculateBill(dish string) float64 {
	fmt.Println("Billing: Calculating total for " + dish + ".")
	return 12.99
}

func (b *BillingSystem) processPayment(amount float64) {
	fmt.Printf("Billing: Payment of $%v processed.\n", amount)
}

type WaiterService struct{}

func (w *WaiterService) serveToTable(dish string, tableNumber int) {
	fmt.Printf("Waiter: Serving %s to table %d.\n", dish, tableNumber)
}

func (w *WaiterService) clearTable(tableNumber int) {
	fmt.Printf("Waiter: Table %d cleared.\n", tableNumber)
}

// --- Facade ---

type RestaurantFacade struct {
	chef      Chef
	inventory Inventory
	billing   BillingSystem
	waiter    WaiterService
}

func (r *RestaurantFacade) placeOrder(dish string, tableNumber int) {
	fmt.Printf("\n--- Taking order: %s for table %d ---\n", dish, tableNumber)
	if !r.inventory.checkIngredients(dish) {
		fmt.Println("Sorry, " + dish + " is not available today.")
		return
	}
	r.inventory.deductIngredients(dish)
	r.chef.cookDish(dish)
	r.waiter.serveToTable(dish, tableNumber)
	fmt.Print("--- Order served! Enjoy your meal ---\n\n")
}

func (r *RestaurantFacade) closeTable(dish string, tableNumber int) {
	fmt.Printf("\n--- Closing table %d ---\n", tableNumber)
	total := r.billing.calculateBill(dish)
	r.billing.processPayment(total)
	r.chef.stopCooking()
	r.waiter.clearTable(tableNumber)
	fmt.Print("--- Thank you, have a great day! ---\n\n")
}

func main() {
	restaurant := &RestaurantFacade{}

	restaurant.placeOrder("Pasta", 5)
	restaurant.closeTable("Pasta", 5)
}
```

The client does not know who cooked the food, how inventory was managed, or how billing works. It just places the order and closes the table. If you later add a loyalty points system or a kitchen display screen, you update the facade every client gets the new behaviour automatically.
