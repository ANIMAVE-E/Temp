# Controllers, Handlers and Services

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/controllers-handlers-and-services

Every request that reaches your application, whether it is an HTTP call, a Lambda invocation, or a message off a queue, needs a place to land first. This lesson looks at how that landing spot should relate to the code that actually does the work behind it.

---

## 1. Introduction & Why It Matters

When an app is small, it is tempting to put everything inside the one function that handles a request: parse the input, check the rules, hit the database, and format a response, all in the same place. That works fine for a weekend project.

It stops working the moment that same logic needs to run somewhere else too, a background job, a CLI script, a second endpoint, or a unit test that has no business starting a web server. Untangling the business logic from the code that receives the request is exactly the problem a **controller** and a **service** split solves.

---

## 2. Real-Life Analogy

![Hotel receptionist relaying a check in request to the back office instead of doing the work herself](../images/controllers-handlers-and-services/1784889900280-587460460.png)

Think about walking up to a hotel front desk and saying **I would like to check in**. The receptionist does not personally go clean a room, look up which rooms are free, or manage the housekeeping schedule. Behind the counter, a back office handles inventory and housekeeping. The receptionist just takes your request, waits for the real work to happen, and hands you back a key and a room number.

![Call center agent forwarding an account change to a specialized back office team](../images/controllers-handlers-and-services/1784889902163-910999685.png)

A customer service call is built the same way. The agent who picks up your call cannot personally change your account balance or update your billing address on the spot. They note down what you need, pass it to a specialized back office team authorized to make the actual change, then relay the confirmation back to you once it is done. The agent is the **controller**, the back office team is the **service**.

---

## 3. Problem It Solves & Definition

![A fat handler mixing routing and business logic compared to a thin controller delegating to a service](../images/controllers-handlers-and-services/1784889903620-651350480.png)

As soon as an application grows past a toy example, a single function that reads the request, checks business rules, talks to the database, and formats the response becomes impossible to reuse or test in isolation. You cannot call the pricing logic from a scheduled job without dragging along parsing code that has nothing to do with pricing.

The fix is to draw a firm line between the code that receives a request and the code that decides what to do about it. Everything on the receiving side becomes a **controller** or **handler**, everything that makes decisions and touches data becomes a **service**, and the controller only ever calls into the service, never the other way around.

> **Definition**
> 
> A controller, or handler, is the entry point that accepts an incoming request, handles routing and transport level concerns, and immediately delegates to a service. A service is the class that owns the actual business logic, the calculations, validations and rules the controller has no opinion about.

---

## 4. Key Terminology

- **Controller:** the entry point that receives an incoming request and decides which service to call, without performing the business logic itself.
- **Handler:** the term many frameworks use in place of controller, such as an AWS Lambda handler or an Express route handler, functionally the same role.
- **Service:** the class that holds the actual business logic, the rules, calculations and decisions the application exists to make.
- **Delegation:** the act of a controller handing off work to a service instead of performing that work inline.
- **Thin controller:** a controller that only parses the request, validates its shape, and delegates, considered the healthy default.
- **Fat controller:** an anti pattern where business logic leaks into the controller, making it hard to test and reuse.

---

## 5. Visual Diagram

![A request flowing from client through controller to service to repository and back](../images/controllers-handlers-and-services/1784889905173-764961070.png)

Every request flows in the same direction: in through the controller, straight to the service, out through whatever data layer the service depends on. The result then flows back along the exact same path in reverse. The controller only ever talks to the service, it never reaches past it into the database or any other layer directly.

---

## 6. Syntax & Code Example

The shape is always the same regardless of language or framework: a controller method receives a request, immediately calls exactly one service method, and returns whatever that method gives back. Nothing resembling a business rule appears inside the controller body.

**java**

```java
public class Main {
    public static void main(String[] args) {
        GreetingController controller = new GreetingController();
        System.out.println(controller.handleGreet("Asha"));
    }
}

class GreetingService {
    // business logic lives here, not in the controller
    String buildGreeting(String name) {
        return "Hello, " + name + "!";
    }
}

class GreetingController {
    private final GreetingService greetingService = new GreetingService();

    String handleGreet(String name) {
        // controller just forwards the call and returns the result
        return greetingService.buildGreeting(name);
    }
}
```

**python**

```python
class GreetingService:
    def build_greeting(self, name):
        # business logic lives here, not in the controller
        return f"Hello, {name}!"


class GreetingController:
    def __init__(self):
        self.greeting_service = GreetingService()

    def handle_greet(self, name):
        # controller just forwards the call and returns the result
        return self.greeting_service.build_greeting(name)


if __name__ == "__main__":
    controller = GreetingController()
    print(controller.handle_greet("Asha"))
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class GreetingService {
public:
    string buildGreeting(const string& name) {
        // business logic lives here, not in the controller
        return "Hello, " + name + "!";
    }
};

class GreetingController {
    GreetingService greetingService;
public:
    string handleGreet(const string& name) {
        // controller just forwards the call and returns the result
        return greetingService.buildGreeting(name);
    }
};

int main() {
    GreetingController controller;
    cout << controller.handleGreet("Asha") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class GreetingService
{
    public string BuildGreeting(string name)
    {
        return "Hello, " + name + "!";
    }
}

class GreetingController
{
    private readonly GreetingService greetingService = new GreetingService();

    public string HandleGreet(string name)
    {
        return greetingService.BuildGreeting(name);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        GreetingController controller = new GreetingController();
        Console.WriteLine(controller.HandleGreet("Asha"));
    }
}
```

**go**

```go
package main

import "fmt"

type GreetingService struct{}

func (s *GreetingService) BuildGreeting(name string) string {
	return "Hello, " + name + "!"
}

type GreetingController struct {
	greetingService *GreetingService
}

func NewGreetingController() *GreetingController {
	return &GreetingController{greetingService: &GreetingService{}}
}

func (c *GreetingController) HandleGreet(name string) string {
	return c.greetingService.BuildGreeting(name)
}

func main() {
	controller := NewGreetingController()
	fmt.Println(controller.HandleGreet("Asha"))
}
```

Now apply that same shape to something closer to a real application. **OrderController.placeOrder** receives the request and delegates immediately to **OrderService.processOrder**, which is where stock is checked and the total is actually calculated:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrderController controller = new OrderController();

        List<OrderItem> items = new ArrayList<>();
        items.add(new OrderItem("SKU-1", 2, 19.99));

        OrderRequest request = new OrderRequest("cust-42", items);
        OrderResult result = controller.placeOrder(request);

        System.out.println(result.message + ", total=" + result.total);
    }
}

class OrderItem {
    String productId;
    int quantity;
    double unitPrice;

    OrderItem(String productId, int quantity, double unitPrice) {
        this.productId = productId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }
}

class OrderRequest {
    String customerId;
    List<OrderItem> items;

    OrderRequest(String customerId, List<OrderItem> items) {
        this.customerId = customerId;
        this.items = items;
    }
}

class OrderResult {
    boolean success;
    String message;
    double total;

    OrderResult(boolean success, String message, double total) {
        this.success = success;
        this.message = message;
        this.total = total;
    }
}

// service holds the actual business logic
class OrderService {
    private final Map<String, Integer> stockByProduct = new HashMap<>();

    OrderService() {
        // seed some stock for the demo
        stockByProduct.put("SKU-1", 5);
        stockByProduct.put("SKU-2", 0);
    }

    OrderResult processOrder(OrderRequest request) {
        // 1. check stock for every item first, before touching anything else
        for (OrderItem item : request.items) {
            int available = stockByProduct.getOrDefault(item.productId, 0);
            if (available < item.quantity) {
                return new OrderResult(false, "Insufficient stock for " + item.productId, 0.0);
            }
        }

        // 2. calculate the order total, this is the real business rule
        double total = 0.0;
        for (OrderItem item : request.items) {
            total += item.quantity * item.unitPrice;
        }

        // 3. deduct stock only now that the order is confirmed
        for (OrderItem item : request.items) {
            stockByProduct.put(item.productId, stockByProduct.get(item.productId) - item.quantity);
        }

        return new OrderResult(true, "Order placed successfully", total);
    }
}

// controller stays thin, it only receives the request and delegates
class OrderController {
    private final OrderService orderService = new OrderService();

    OrderResult placeOrder(OrderRequest request) {
        // no business logic here at all, just forward to the service
        return orderService.processOrder(request);
    }
}
```

**python**

```python
class OrderItem:
    def __init__(self, product_id, quantity, unit_price):
        self.product_id = product_id
        self.quantity = quantity
        self.unit_price = unit_price


class OrderRequest:
    def __init__(self, customer_id, items):
        self.customer_id = customer_id
        self.items = items


class OrderResult:
    def __init__(self, success, message, total):
        self.success = success
        self.message = message
        self.total = total


# service holds the actual business logic
class OrderService:
    def __init__(self):
        # seed some stock for the demo
        self.stock_by_product = {"SKU-1": 5, "SKU-2": 0}

    def process_order(self, request):
        # 1. check stock for every item first, before touching anything else
        for item in request.items:
            available = self.stock_by_product.get(item.product_id, 0)
            if available < item.quantity:
                return OrderResult(False, f"Insufficient stock for {item.product_id}", 0.0)

        # 2. calculate the order total, this is the real business rule
        total = sum(item.quantity * item.unit_price for item in request.items)

        # 3. deduct stock only now that the order is confirmed
        for item in request.items:
            self.stock_by_product[item.product_id] -= item.quantity

        return OrderResult(True, "Order placed successfully", total)


# controller stays thin, it only receives the request and delegates
class OrderController:
    def __init__(self):
        self.order_service = OrderService()

    def place_order(self, request):
        # no business logic here at all, just forward to the service
        return self.order_service.process_order(request)


if __name__ == "__main__":
    controller = OrderController()

    items = [OrderItem("SKU-1", 2, 19.99)]
    request = OrderRequest("cust-42", items)
    result = controller.place_order(request)

    print(f"{result.message}, total={result.total}")
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;

struct OrderItem {
    string productId;
    int quantity;
    double unitPrice;
};

struct OrderRequest {
    string customerId;
    vector<OrderItem> items;
};

struct OrderResult {
    bool success;
    string message;
    double total;
};

// service holds the actual business logic
class OrderService {
    unordered_map<string, int> stockByProduct;
public:
    OrderService() {
        // seed some stock for the demo
        stockByProduct["SKU-1"] = 5;
        stockByProduct["SKU-2"] = 0;
    }

    OrderResult processOrder(const OrderRequest& request) {
        // 1. check stock for every item first, before touching anything else
        for (const auto& item : request.items) {
            int available = stockByProduct.count(item.productId) ? stockByProduct[item.productId] : 0;
            if (available < item.quantity) {
                return {false, "Insufficient stock for " + item.productId, 0.0};
            }
        }

        // 2. calculate the order total, this is the real business rule
        double total = 0.0;
        for (const auto& item : request.items) {
            total += item.quantity * item.unitPrice;
        }

        // 3. deduct stock only now that the order is confirmed
        for (const auto& item : request.items) {
            stockByProduct[item.productId] -= item.quantity;
        }

        return {true, "Order placed successfully", total};
    }
};

// controller stays thin, it only receives the request and delegates
class OrderController {
    OrderService orderService;
public:
    OrderResult placeOrder(const OrderRequest& request) {
        // no business logic here at all, just forward to the service
        return orderService.processOrder(request);
    }
};

int main() {
    OrderController controller;

    vector<OrderItem> items = { {"SKU-1", 2, 19.99} };
    OrderRequest request{"cust-42", items};
    OrderResult result = controller.placeOrder(request);

    cout << result.message << ", total=" << result.total << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class OrderItem
{
    public string ProductId;
    public int Quantity;
    public double UnitPrice;

    public OrderItem(string productId, int quantity, double unitPrice)
    {
        ProductId = productId;
        Quantity = quantity;
        UnitPrice = unitPrice;
    }
}

class OrderRequest
{
    public string CustomerId;
    public List<OrderItem> Items;

    public OrderRequest(string customerId, List<OrderItem> items)
    {
        CustomerId = customerId;
        Items = items;
    }
}

class OrderResult
{
    public bool Success;
    public string Message;
    public double Total;

    public OrderResult(bool success, string message, double total)
    {
        Success = success;
        Message = message;
        Total = total;
    }
}

class OrderService
{
    private readonly Dictionary<string, int> stockByProduct = new Dictionary<string, int>();

    public OrderService()
    {
        stockByProduct["SKU-1"] = 5;
        stockByProduct["SKU-2"] = 0;
    }

    public OrderResult ProcessOrder(OrderRequest request)
    {
        foreach (OrderItem item in request.Items)
        {
            int available;
            if (!stockByProduct.TryGetValue(item.ProductId, out available))
            {
                available = 0;
            }
            if (available < item.Quantity)
            {
                return new OrderResult(false, "Insufficient stock for " + item.ProductId, 0.0);
            }
        }

        double total = 0.0;
        foreach (OrderItem item in request.Items)
        {
            total += item.Quantity * item.UnitPrice;
        }

        foreach (OrderItem item in request.Items)
        {
            stockByProduct[item.ProductId] = stockByProduct[item.ProductId] - item.Quantity;
        }

        return new OrderResult(true, "Order placed successfully", total);
    }
}

class OrderController
{
    private readonly OrderService orderService = new OrderService();

    public OrderResult PlaceOrder(OrderRequest request)
    {
        return orderService.ProcessOrder(request);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        OrderController controller = new OrderController();

        List<OrderItem> items = new List<OrderItem>();
        items.Add(new OrderItem("SKU-1", 2, 19.99));

        OrderRequest request = new OrderRequest("cust-42", items);
        OrderResult result = controller.PlaceOrder(request);

        Console.WriteLine(result.Message + ", total=" + result.Total);
    }
}
```

**go**

```go
package main

import "fmt"

type OrderItem struct {
	productID string
	quantity  int
	unitPrice float64
}

type OrderRequest struct {
	customerID string
	items      []OrderItem
}

type OrderResult struct {
	success bool
	message string
	total   float64
}

type OrderService struct {
	stockByProduct map[string]int
}

func NewOrderService() *OrderService {
	stock := map[string]int{}
	stock["SKU-1"] = 5
	stock["SKU-2"] = 0
	return &OrderService{stockByProduct: stock}
}

func (s *OrderService) ProcessOrder(request OrderRequest) OrderResult {
	for _, item := range request.items {
		available := s.stockByProduct[item.productID]
		if available < item.quantity {
			return OrderResult{false, "Insufficient stock for " + item.productID, 0.0}
		}
	}

	total := 0.0
	for _, item := range request.items {
		total += float64(item.quantity) * item.unitPrice
	}

	for _, item := range request.items {
		s.stockByProduct[item.productID] -= item.quantity
	}

	return OrderResult{true, "Order placed successfully", total}
}

type OrderController struct {
	orderService *OrderService
}

func NewOrderController() *OrderController {
	return &OrderController{orderService: NewOrderService()}
}

func (c *OrderController) PlaceOrder(request OrderRequest) OrderResult {
	return c.orderService.ProcessOrder(request)
}

func main() {
	controller := NewOrderController()

	items := []OrderItem{{"SKU-1", 2, 19.99}}
	request := OrderRequest{"cust-42", items}
	result := controller.PlaceOrder(request)

	fmt.Printf("%s, total=%v\n", result.message, result.total)
}
```

---

## 7. Code Breakdown

- **OrderController.placeOrder(request):** receives the request and does nothing but forward it to orderService.processOrder(request), the entire method body is one line of delegation.
- **Stock check loop:** OrderService walks every item against stockByProduct before touching anything else, so an order with insufficient stock fails fast with no side effects.
- **Total calculation:** sums quantity times unitPrice across every item, this is the actual business rule for pricing an order.
- **Stock deduction:** only runs after both the stock check and the total calculation succeed, so a rejected order never mutates any state.
- **OrderResult:** a plain data object that flows from the service back through the controller and out to the caller, it carries no framework specific baggage at all.

---

## 8. Dry Run & Request Walkthrough

![A placeOrder call flowing from controller to service to a stock check to a total calculation and back](../images/controllers-handlers-and-services/1784889907268-299255748.png)

Trace what actually happens when a client calls placeOrder for two units of SKU-1, using the worked example above.

| Step | Call | Result |
|---|---|---|
| 1 | controller.placeOrder(request) | Controller receives the request and immediately calls orderService.processOrder(request) |
| 2 | stockByProduct.get(SKU-1) | Finds 5 units available, 2 requested, the stock check passes |
| 3 | total = quantity * unitPrice | 2 times 19.99 gives a total of 39.98 |
| 4 | stockByProduct update | SKU-1 stock drops from 5 down to 3 |
| 5 | return new OrderResult(...) | Controller returns the result unchanged straight to the caller |

---

## 9. Behind the Scenes (Routing and Dependency Injection)

### 9.1 How a Router Finds Your Handler

![A router matching an incoming URL and method to a registered handler method](../images/controllers-handlers-and-services/1784889909757-733903313.png)

Frameworks maintain a routing table that maps an incoming URL and HTTP method to exactly one handler function. When a request for a path like POST orders arrives, the router looks up that combination, finds the function registered as OrderController.placeOrder, and invokes it directly. This lookup step is exactly why the entry point is often literally called a handler.

### 9.2 How the Service Gets Wired Into the Controller

The controller does not usually build its own service with new. A dependency injection container constructs the service once, then hands, or injects, that ready made instance into every controller that asks for it. This is why controllers so often receive their service through a constructor parameter instead of creating one manually, the framework wires the two layers together and keeps the controller decoupled from how the service itself gets built.

---

## 10. Real-World Use Cases & Industry Examples

![The controller service split applied across e-commerce, banking, social media and gaming request flows](../images/controllers-handlers-and-services/1784889912060-432821703.png)

- **E-commerce:** an OrderController receives a checkout request and delegates to an OrderService for stock checks and pricing, exactly like the worked example above.
- **Banking:** a TransferController accepts a transfer request and hands it to a TransferService, which enforces balance checks and ledger rules.
- **Social Media:** a PostController takes a new post request and delegates moderation, feed distribution, and storage to a PostService.
- **Gaming:** a MatchController receives a join request and delegates the actual matchmaking rules to a MatchService.

This split is not a theoretical ideal, it is baked directly into the most widely used frameworks in the industry.

![A Spring MVC RestController annotated class delegating to a Service annotated class which uses a Repository bean](../images/controllers-handlers-and-services/1784889914494-726869873.png)

In Spring MVC, a class annotated **@RestController** handles the HTTP request, binds the incoming JSON into a request object, and calls straight into a class annotated **@Service**, which is where the actual business logic and repository calls live. AWS Lambda follows the identical shape at a smaller scale: the handler function receives the event and immediately calls out to a service class that does the real work, the handler itself stays a thin, replaceable adapter.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Business logic can be unit tested directly against the service, with no HTTP framework involved at all. | Introduces an extra layer and an extra class for even the simplest operations. |
| The same service can be called from a REST controller, a message queue consumer, or a scheduled job without duplicating logic. | An overly thin controller can turn into pointless pass through boilerplate if the service is never reused anywhere else. |
| Swapping frameworks, such as moving a handler from Express to a Lambda function, only touches the controller layer, not the business rules. | Without discipline, business logic quietly creeps back into the controller and the separation stops being real. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Putting validation, calculations, or database calls directly inside the controller method instead of the service.
- Letting the controller construct its own service with new instead of receiving it through dependency injection, which makes testing much harder.
- Returning framework specific objects straight out of the service, coupling business logic to a transport layer it should know nothing about.
- Creating a service that does nothing but wrap a single repository call, which just moves the fat controller problem into a fat, meaningless service.

### 12.2 Best Practices

- Keep the controller method to a handful of lines: parse the request, call one service method, shape the response.
- Let the service accept and return plain data objects, never framework specific request or response types.
- Inject the service through the constructor so tests can substitute a fake or mock version without touching the controller at all.
- Name methods on the service after the business action they perform, like processOrder, not after the HTTP verb that happened to trigger them.

---

## 13. Key Takeaways & Cheat Sheet

- A controller, or handler, is the entry point that receives a request and handles transport level concerns like routing and status codes.
- A service holds the actual business logic and gets called by the controller, never the other way around.
- Handler and controller describe the same role, different frameworks such as AWS Lambda, Express, and Spring just prefer different names for it.
- A thin controller that only delegates is the goal, business logic creeping into it is the anti pattern to watch for.
- Dependency injection is what lets a controller receive a ready made service instance instead of constructing one itself.

| Term | One-line meaning |
|---|---|
| Controller / Handler | Entry point that receives a request and delegates, holds no business logic |
| Service | Holds the actual business logic the controller calls into |
| Thin controller | Controller that only routes, validates shape, and delegates |
| Fat controller | Anti pattern where business logic leaks into the controller |

> **Interview tip**
> 
> If asked to explain the difference between a controller and a service, lead with the direction of the call: the controller calls the service, and the service never calls back into the controller or knows anything about HTTP. That one sentence covers the entire responsibility split.
