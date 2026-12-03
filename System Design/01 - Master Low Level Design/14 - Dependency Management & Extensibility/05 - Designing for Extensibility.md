# Designing for Extensibility

*Master Low Level Design › Dependency Management & Extensibility*

Source: https://algorithmxlr8.io/lld/designing-for-extensibility

A design that only works for today's requirements is fragile the moment a new requirement shows up next month.

Extensibility is the property of a design that lets new behavior get added without reopening and re-testing code that already worked.

This lesson looks at what extensibility actually means in practice, concrete ways to build it in, and the honest balance against overengineering that this course covered earlier.

> An extensible design lets you add new behavior by writing new code, not by editing code that already worked.

## 1. What Extensibility Actually Means

A useful test is imagining a new requirement arriving tomorrow, then asking how many existing files would need to change to satisfy it.

Extensibility is often described vaguely as flexible or easy to change. A more precise definition helps.

A design is extensible for a specific kind of change if that change can be made by adding new code alongside the existing code, rather than editing the existing code.

#### Extensible for what, specifically

No design is extensible for every possible future change. A good design is deliberately extensible for the changes that are actually likely, and accepts that unlikely changes may need real rework.

- A payment system is usually extensible for new payment methods, since new ones appear regularly.
- That same system is rarely designed to be extensible for switching its entire currency model, since that almost never happens.

> **Extensibility is always scoped**
> 
> Asking "extensible for what change" is more useful than asking "is this extensible" as a yes or no question.

#### Extensibility versus flexibility

Flexibility is a vague feeling, extensibility is a concrete, checkable property of a specific extension point.

You can point at exactly which class or interface a new payment method needs to implement, and confirm nothing else needs touching.

## 2. A Rigid Design That Resists Change

It helps to see what rigidity looks like concretely before looking at the fix, since the fix only makes sense once the pain is visible.

The most common rigid shape is a long if-else or switch chain that branches on some kind of type field.

![A rigid charge method branching on payment method type, where adding a new type means editing the shared method](../images/designing-for-extensibility/1783512480128-290878333.png)

**javascript**

```javascript
// Rigid: every new payment method means editing this method
class PaymentProcessor {
  charge(order) {
    if (order.method === 'card') {
      return this.chargeCard(order);
    } else if (order.method === 'paypal') {
      return this.chargePaypal(order);
    } else if (order.method === 'bank_transfer') {
      return this.chargeBankTransfer(order);
    }
    throw new Error('Unknown payment method');
  }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, method):
        self.id = order_id
        self.method = method


class Receipt:
    def __init__(self, success, order_id):
        self.success = success
        self.order_id = order_id

    def __repr__(self):
        return "Receipt{success=" + str(self.success).lower() + ", orderId=" + self.order_id + "}"


# Rigid: every new payment method means editing this method
class PaymentProcessor:
    def charge(self, order):
        if order.method == "card":
            return self._charge_card(order)
        elif order.method == "paypal":
            return self._charge_paypal(order)
        elif order.method == "bank_transfer":
            return self._charge_bank_transfer(order)
        raise ValueError("Unknown payment method")

    def _charge_card(self, order):
        return Receipt(True, order.id)

    def _charge_paypal(self, order):
        return Receipt(True, order.id)

    def _charge_bank_transfer(self, order):
        return Receipt(True, order.id)


if __name__ == "__main__":
    processor = PaymentProcessor()
    order = Order("order-1", "paypal")
    receipt = processor.charge(order)
    print(receipt)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor();
        Order order = new Order("order-1", "paypal");
        Receipt receipt = processor.charge(order);
        System.out.println(receipt);
    }
}

class Order {
    private final String id;
    private final String method;
    Order(String id, String method) { this.id = id; this.method = method; }
    String getId() { return id; }
    String getMethod() { return method; }
}

class Receipt {
    private final boolean success;
    private final String orderId;
    Receipt(boolean success, String orderId) { this.success = success; this.orderId = orderId; }
    public String toString() { return "Receipt{success=" + success + ", orderId=" + orderId + "}"; }
}

// Rigid: every new payment method means editing this method
class PaymentProcessor {
    Receipt charge(Order order) {
        switch (order.getMethod()) {
            case "card": return chargeCard(order);
            case "paypal": return chargePaypal(order);
            case "bank_transfer": return chargeBankTransfer(order);
            default: throw new IllegalArgumentException("Unknown payment method");
        }
    }

    private Receipt chargeCard(Order order) { return new Receipt(true, order.getId()); }
    private Receipt chargePaypal(Order order) { return new Receipt(true, order.getId()); }
    private Receipt chargeBankTransfer(Order order) { return new Receipt(true, order.getId()); }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class Order {
public:
    Order(std::string id, std::string method) : id_(std::move(id)), method_(std::move(method)) {}
    const std::string& getId() const { return id_; }
    const std::string& getMethod() const { return method_; }

private:
    std::string id_;
    std::string method_;
};

class Receipt {
public:
    Receipt(bool success, std::string orderId) : success_(success), orderId_(std::move(orderId)) {}
    bool isSuccess() const { return success_; }
    const std::string& getOrderId() const { return orderId_; }

private:
    bool success_;
    std::string orderId_;
};

// Rigid: every new payment method means editing this method
class PaymentProcessor {
public:
    Receipt charge(const Order& order) {
        if (order.getMethod() == "card") return chargeCard(order);
        if (order.getMethod() == "paypal") return chargePaypal(order);
        if (order.getMethod() == "bank_transfer") return chargeBankTransfer(order);
        throw std::invalid_argument("Unknown payment method");
    }

private:
    Receipt chargeCard(const Order& order) { return Receipt(true, order.getId()); }
    Receipt chargePaypal(const Order& order) { return Receipt(true, order.getId()); }
    Receipt chargeBankTransfer(const Order& order) { return Receipt(true, order.getId()); }
};

int main() {
    PaymentProcessor processor;
    Order order("order-1", "paypal");
    Receipt receipt = processor.charge(order);
    std::cout << "Receipt{success=" << (receipt.isSuccess() ? "true" : "false")
              << ", orderId=" << receipt.getOrderId() << "}" << std::endl;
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
        PaymentProcessor processor = new PaymentProcessor();
        Order order = new Order("order-1", "paypal");
        Receipt receipt = processor.Charge(order);
        Console.WriteLine(receipt);
    }
}

class Order
{
    public string Id { get; private set; }
    public string Method { get; private set; }

    public Order(string id, string method)
    {
        Id = id;
        Method = method;
    }
}

class Receipt
{
    private readonly bool success;
    private readonly string orderId;

    public Receipt(bool success, string orderId)
    {
        this.success = success;
        this.orderId = orderId;
    }

    public override string ToString()
    {
        return "Receipt{success=" + (success ? "true" : "false") + ", orderId=" + orderId + "}";
    }
}

class PaymentProcessor
{
    public Receipt Charge(Order order)
    {
        switch (order.Method)
        {
            case "card": return ChargeCard(order);
            case "paypal": return ChargePaypal(order);
            case "bank_transfer": return ChargeBankTransfer(order);
            default: throw new ArgumentException("Unknown payment method");
        }
    }

    private Receipt ChargeCard(Order order) { return new Receipt(true, order.Id); }
    private Receipt ChargePaypal(Order order) { return new Receipt(true, order.Id); }
    private Receipt ChargeBankTransfer(Order order) { return new Receipt(true, order.Id); }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Order struct {
	id     string
	method string
}

func NewOrder(id, method string) Order {
	return Order{id: id, method: method}
}

func (o Order) GetID() string     { return o.id }
func (o Order) GetMethod() string { return o.method }

type Receipt struct {
	success bool
	orderID string
}

func NewReceipt(success bool, orderID string) Receipt {
	return Receipt{success: success, orderID: orderID}
}

func (r Receipt) String() string {
	return fmt.Sprintf("Receipt{success=%t, orderId=%s}", r.success, r.orderID)
}

type PaymentProcessor struct{}

func (p PaymentProcessor) Charge(order Order) (Receipt, error) {
	switch order.GetMethod() {
	case "card":
		return p.chargeCard(order), nil
	case "paypal":
		return p.chargePaypal(order), nil
	case "bank_transfer":
		return p.chargeBankTransfer(order), nil
	default:
		return Receipt{}, errors.New("Unknown payment method")
	}
}

func (p PaymentProcessor) chargeCard(order Order) Receipt   { return NewReceipt(true, order.GetID()) }
func (p PaymentProcessor) chargePaypal(order Order) Receipt { return NewReceipt(true, order.GetID()) }
func (p PaymentProcessor) chargeBankTransfer(order Order) Receipt {
	return NewReceipt(true, order.GetID())
}

func main() {
	processor := PaymentProcessor{}
	order := NewOrder("order-1", "paypal")
	receipt, err := processor.Charge(order)
	if err != nil {
		panic(err)
	}
	fmt.Println(receipt)
}

```

Adding cryptocurrency support means finding this method, adding another branch, and retesting the entire method, including the branches that had nothing to do with the change.

#### Why this gets worse over time

Every new payment method adds one more branch, and the method grows a little riskier to touch each time.

Eventually a small addition, like a sixth payment method, carries the same review burden as a change to the whole class.

#### The specific risk of editing shared code

Every edit to this one method risks a typo or a logic slip that affects every payment method, not just the new one being added.

A test suite covering all six branches has to pass again after every single addition, even though five of those branches did not change at all.

## 3. Extension Points Through Interfaces

This is the single most common technique for extensibility across nearly every mainstream language.

An extension point is a well defined seam in the design where new behavior can be plugged in without touching what already exists.

The classic way to create one is an interface, or an abstract class, that new behavior implements.

![A PaymentMethod interface as the extension point, with CardPayment and PaypalPayment implementing it and a new CryptoPayment added alongside](../images/designing-for-extensibility/1783512482096-762211559.png)

**javascript**

```javascript
// The extension point: any payment method implements this shape
class PaymentMethod {
  charge(order) { throw new Error('not implemented'); }
}

class CardPayment extends PaymentMethod {
  charge(order) { /* card specific logic */ }
}

class PaypalPayment extends PaymentMethod {
  charge(order) { /* paypal specific logic */ }
}
```

**python**

```python
class Order:
    def __init__(self, order_id):
        self.id = order_id


class Receipt:
    def __init__(self, success, order_id):
        self.success = success
        self.order_id = order_id

    def __repr__(self):
        return "Receipt{success=" + str(self.success).lower() + ", orderId=" + self.order_id + "}"


# The extension point: any payment method implements this shape
class PaymentMethod:
    def charge(self, order):
        raise NotImplementedError


class CardPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)  # card specific logic


class PaypalPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)  # paypal specific logic


if __name__ == "__main__":
    order = Order("order-2")
    method = PaypalPayment()
    print(method.charge(order))

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("order-2");
        PaymentMethod method = new PaypalPayment();
        System.out.println(method.charge(order));
    }
}

class Order {
    private final String id;
    Order(String id) { this.id = id; }
    String getId() { return id; }
}

class Receipt {
    private final boolean success;
    private final String orderId;
    Receipt(boolean success, String orderId) { this.success = success; this.orderId = orderId; }
    public String toString() { return "Receipt{success=" + success + ", orderId=" + orderId + "}"; }
}

// The extension point: any payment method implements this shape
interface PaymentMethod {
    Receipt charge(Order order);
}

class CardPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); } // card specific logic
}

class PaypalPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); } // paypal specific logic
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Order {
public:
    explicit Order(std::string id) : id_(std::move(id)) {}
    const std::string& getId() const { return id_; }

private:
    std::string id_;
};

class Receipt {
public:
    Receipt(bool success, std::string orderId) : success_(success), orderId_(std::move(orderId)) {}
    bool isSuccess() const { return success_; }
    const std::string& getOrderId() const { return orderId_; }

private:
    bool success_;
    std::string orderId_;
};

// The extension point: any payment method implements this shape
class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual Receipt charge(const Order& order) = 0;
};

class CardPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); } // card specific logic
};

class PaypalPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); } // paypal specific logic
};

int main() {
    Order order("order-2");
    std::unique_ptr<PaymentMethod> method = std::make_unique<PaypalPayment>();
    Receipt receipt = method->charge(order);
    std::cout << "Receipt{success=" << (receipt.isSuccess() ? "true" : "false")
              << ", orderId=" << receipt.getOrderId() << "}" << std::endl;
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
        Order order = new Order("order-2");
        PaymentMethod method = new PaypalPayment();
        Console.WriteLine(method.Charge(order));
    }
}

class Order
{
    public string Id { get; private set; }

    public Order(string id)
    {
        Id = id;
    }
}

class Receipt
{
    private readonly bool success;
    private readonly string orderId;

    public Receipt(bool success, string orderId)
    {
        this.success = success;
        this.orderId = orderId;
    }

    public override string ToString()
    {
        return "Receipt{success=" + (success ? "true" : "false") + ", orderId=" + orderId + "}";
    }
}

interface PaymentMethod
{
    Receipt Charge(Order order);
}

class CardPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

class PaypalPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) Order {
	return Order{id: id}
}

func (o Order) GetID() string { return o.id }

type Receipt struct {
	success bool
	orderID string
}

func NewReceipt(success bool, orderID string) Receipt {
	return Receipt{success: success, orderID: orderID}
}

func (r Receipt) String() string {
	return fmt.Sprintf("Receipt{success=%t, orderId=%s}", r.success, r.orderID)
}

type PaymentMethod interface {
	Charge(order Order) Receipt
}

type CardPayment struct{}

func (CardPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

type PaypalPayment struct{}

func (PaypalPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

func main() {
	order := NewOrder("order-2")
	var method PaymentMethod = PaypalPayment{}
	fmt.Println(method.Charge(order))
}

```

#### The processor no longer branches

**javascript**

```javascript
class PaymentProcessor {
  constructor(methodsByName) {
    this.methods = methodsByName; // e.g. { card: new CardPayment(), paypal: new PaypalPayment() }
  }
  charge(order) {
    const method = this.methods[order.method];
    if (!method) throw new Error('Unknown payment method');
    return method.charge(order);
  }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, method):
        self.id = order_id
        self.method = method


class Receipt:
    def __init__(self, success, order_id):
        self.success = success
        self.order_id = order_id

    def __repr__(self):
        return "Receipt{success=" + str(self.success).lower() + ", orderId=" + self.order_id + "}"


class PaymentMethod:
    def charge(self, order):
        raise NotImplementedError


class CardPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)


class PaypalPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)


class PaymentProcessor:
    def __init__(self, methods_by_name):
        self.methods = methods_by_name  # e.g. {"card": CardPayment(), "paypal": PaypalPayment()}

    def charge(self, order):
        method = self.methods.get(order.method)
        if method is None:
            raise ValueError("Unknown payment method")
        return method.charge(order)


if __name__ == "__main__":
    methods = {"card": CardPayment(), "paypal": PaypalPayment()}
    processor = PaymentProcessor(methods)
    receipt = processor.charge(Order("order-3", "paypal"))
    print(receipt)

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Map<String, PaymentMethod> methods = new HashMap<>();
        methods.put("card", new CardPayment());
        methods.put("paypal", new PaypalPayment());

        PaymentProcessor processor = new PaymentProcessor(methods);
        Receipt receipt = processor.charge(new Order("order-3", "paypal"));
        System.out.println(receipt);
    }
}

class Order {
    private final String id;
    private final String method;
    Order(String id, String method) { this.id = id; this.method = method; }
    String getId() { return id; }
    String getMethod() { return method; }
}

class Receipt {
    private final boolean success;
    private final String orderId;
    Receipt(boolean success, String orderId) { this.success = success; this.orderId = orderId; }
    public String toString() { return "Receipt{success=" + success + ", orderId=" + orderId + "}"; }
}

interface PaymentMethod {
    Receipt charge(Order order);
}

class CardPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); }
}

class PaypalPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); }
}

class PaymentProcessor {
    private final Map<String, PaymentMethod> methods;

    PaymentProcessor(Map<String, PaymentMethod> methods) {
        this.methods = methods;
    }

    Receipt charge(Order order) {
        PaymentMethod method = methods.get(order.getMethod());
        if (method == null) throw new IllegalArgumentException("Unknown payment method");
        return method.charge(order);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>
#include <stdexcept>

class Order {
public:
    Order(std::string id, std::string method) : id_(std::move(id)), method_(std::move(method)) {}
    const std::string& getId() const { return id_; }
    const std::string& getMethod() const { return method_; }

private:
    std::string id_;
    std::string method_;
};

class Receipt {
public:
    Receipt(bool success, std::string orderId) : success_(success), orderId_(std::move(orderId)) {}
    bool isSuccess() const { return success_; }
    const std::string& getOrderId() const { return orderId_; }

private:
    bool success_;
    std::string orderId_;
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual Receipt charge(const Order& order) = 0;
};

class CardPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); }
};

class PaypalPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); }
};

class PaymentProcessor {
public:
    explicit PaymentProcessor(std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods)
        : methods_(std::move(methods)) {}

    Receipt charge(const Order& order) {
        auto it = methods_.find(order.getMethod());
        if (it == methods_.end()) throw std::invalid_argument("Unknown payment method");
        return it->second->charge(order);
    }

private:
    std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods_;
};

int main() {
    std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods;
    methods["card"] = std::make_shared<CardPayment>();
    methods["paypal"] = std::make_shared<PaypalPayment>();

    PaymentProcessor processor(methods);
    Receipt receipt = processor.charge(Order("order-3", "paypal"));
    std::cout << "Receipt{success=" << (receipt.isSuccess() ? "true" : "false")
              << ", orderId=" << receipt.getOrderId() << "}" << std::endl;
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
        Dictionary<string, PaymentMethod> methods = new Dictionary<string, PaymentMethod>();
        methods["card"] = new CardPayment();
        methods["paypal"] = new PaypalPayment();

        PaymentProcessor processor = new PaymentProcessor(methods);
        Receipt receipt = processor.Charge(new Order("order-3", "paypal"));
        Console.WriteLine(receipt);
    }
}

class Order
{
    public string Id { get; private set; }
    public string Method { get; private set; }

    public Order(string id, string method)
    {
        Id = id;
        Method = method;
    }
}

class Receipt
{
    private readonly bool success;
    private readonly string orderId;

    public Receipt(bool success, string orderId)
    {
        this.success = success;
        this.orderId = orderId;
    }

    public override string ToString()
    {
        return "Receipt{success=" + (success ? "true" : "false") + ", orderId=" + orderId + "}";
    }
}

interface PaymentMethod
{
    Receipt Charge(Order order);
}

class CardPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

class PaypalPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

class PaymentProcessor
{
    private readonly Dictionary<string, PaymentMethod> methods;

    public PaymentProcessor(Dictionary<string, PaymentMethod> methods)
    {
        this.methods = methods;
    }

    public Receipt Charge(Order order)
    {
        PaymentMethod method;
        if (!methods.TryGetValue(order.Method, out method))
        {
            throw new ArgumentException("Unknown payment method");
        }
        return method.Charge(order);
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

type Order struct {
	id     string
	method string
}

func NewOrder(id, method string) Order {
	return Order{id: id, method: method}
}

func (o Order) GetID() string     { return o.id }
func (o Order) GetMethod() string { return o.method }

type Receipt struct {
	success bool
	orderID string
}

func NewReceipt(success bool, orderID string) Receipt {
	return Receipt{success: success, orderID: orderID}
}

func (r Receipt) String() string {
	return fmt.Sprintf("Receipt{success=%t, orderId=%s}", r.success, r.orderID)
}

type PaymentMethod interface {
	Charge(order Order) Receipt
}

type CardPayment struct{}

func (CardPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

type PaypalPayment struct{}

func (PaypalPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

type PaymentProcessor struct {
	methods map[string]PaymentMethod
}

func NewPaymentProcessor(methods map[string]PaymentMethod) *PaymentProcessor {
	return &PaymentProcessor{methods: methods}
}

func (p *PaymentProcessor) Charge(order Order) (Receipt, error) {
	method, ok := p.methods[order.GetMethod()]
	if !ok {
		return Receipt{}, errors.New("Unknown payment method")
	}
	return method.Charge(order), nil
}

func main() {
	methods := map[string]PaymentMethod{}
	methods["card"] = CardPayment{}
	methods["paypal"] = PaypalPayment{}

	processor := NewPaymentProcessor(methods)
	receipt, err := processor.Charge(NewOrder("order-3", "paypal"))
	if err != nil {
		panic(err)
	}
	fmt.Println(receipt)
}

```

The processor now only knows about the PaymentMethod shape, never about any specific concrete method.

#### Where the branch went

The branching logic did not disappear, it moved into a lookup on a map, which is data rather than code.

Adding a new entry to that lookup is a much smaller, safer change than adding a new branch to a growing conditional.

## 4. Plugin Style Registration

An extension point alone is only half the picture, the system also needs a way to discover and use whatever implements it.

Once new behavior lives behind an interface, it needs to be registered somewhere so the system knows it exists.

![A registration list mapping payment method names to implementations, where adding crypto is a single new line](../images/designing-for-extensibility/1783512483626-825384182.png)

#### A simple registry

**javascript**

```javascript
const methods = {};
function registerPaymentMethod(name, implementation) {
  methods[name] = implementation;
}

registerPaymentMethod('card', new CardPayment());
registerPaymentMethod('paypal', new PaypalPayment());
// adding crypto later needs only this one new line, nowhere else
registerPaymentMethod('crypto', new CryptoPayment());
```

**python**

```python
class Order:
    def __init__(self, order_id, method):
        self.id = order_id
        self.method = method


class Receipt:
    def __init__(self, success, order_id):
        self.success = success
        self.order_id = order_id

    def __repr__(self):
        return "Receipt{success=" + str(self.success).lower() + ", orderId=" + self.order_id + "}"


class PaymentMethod:
    def charge(self, order):
        raise NotImplementedError


class CardPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)


class PaypalPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)


class CryptoPayment(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)


def main():
    methods = {}
    methods["card"] = CardPayment()
    methods["paypal"] = PaypalPayment()
    # adding crypto later needs only this one new line, nowhere else
    methods["crypto"] = CryptoPayment()

    order = Order("order-4", "crypto")
    print(methods[order.method].charge(order))


if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Map<String, PaymentMethod> methods = new HashMap<>();
        methods.put("card", new CardPayment());
        methods.put("paypal", new PaypalPayment());
        // adding crypto later needs only this one new line, nowhere else
        methods.put("crypto", new CryptoPayment());

        Order order = new Order("order-4", "crypto");
        System.out.println(methods.get(order.getMethod()).charge(order));
    }
}

class Order {
    private final String id;
    private final String method;
    Order(String id, String method) { this.id = id; this.method = method; }
    String getId() { return id; }
    String getMethod() { return method; }
}

class Receipt {
    private final boolean success;
    private final String orderId;
    Receipt(boolean success, String orderId) { this.success = success; this.orderId = orderId; }
    public String toString() { return "Receipt{success=" + success + ", orderId=" + orderId + "}"; }
}

interface PaymentMethod {
    Receipt charge(Order order);
}

class CardPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); }
}

class PaypalPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); }
}

class CryptoPayment implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>

class Order {
public:
    Order(std::string id, std::string method) : id_(std::move(id)), method_(std::move(method)) {}
    const std::string& getId() const { return id_; }
    const std::string& getMethod() const { return method_; }

private:
    std::string id_;
    std::string method_;
};

class Receipt {
public:
    Receipt(bool success, std::string orderId) : success_(success), orderId_(std::move(orderId)) {}
    bool isSuccess() const { return success_; }
    const std::string& getOrderId() const { return orderId_; }

private:
    bool success_;
    std::string orderId_;
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual Receipt charge(const Order& order) = 0;
};

class CardPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); }
};

class PaypalPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); }
};

class CryptoPayment : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); }
};

int main() {
    std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods;
    methods["card"] = std::make_shared<CardPayment>();
    methods["paypal"] = std::make_shared<PaypalPayment>();
    // adding crypto later needs only this one new line, nowhere else
    methods["crypto"] = std::make_shared<CryptoPayment>();

    Order order("order-4", "crypto");
    Receipt receipt = methods[order.getMethod()]->charge(order);
    std::cout << "Receipt{success=" << (receipt.isSuccess() ? "true" : "false")
              << ", orderId=" << receipt.getOrderId() << "}" << std::endl;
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
        Dictionary<string, PaymentMethod> methods = new Dictionary<string, PaymentMethod>();
        methods["card"] = new CardPayment();
        methods["paypal"] = new PaypalPayment();
        methods["crypto"] = new CryptoPayment();

        Order order = new Order("order-4", "crypto");
        Console.WriteLine(methods[order.Method].Charge(order));
    }
}

class Order
{
    public string Id { get; private set; }
    public string Method { get; private set; }

    public Order(string id, string method)
    {
        Id = id;
        Method = method;
    }
}

class Receipt
{
    private readonly bool success;
    private readonly string orderId;

    public Receipt(bool success, string orderId)
    {
        this.success = success;
        this.orderId = orderId;
    }

    public override string ToString()
    {
        return "Receipt{success=" + (success ? "true" : "false") + ", orderId=" + orderId + "}";
    }
}

interface PaymentMethod
{
    Receipt Charge(Order order);
}

class CardPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

class PaypalPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

class CryptoPayment : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id     string
	method string
}

func NewOrder(id, method string) Order {
	return Order{id: id, method: method}
}

func (o Order) GetID() string     { return o.id }
func (o Order) GetMethod() string { return o.method }

type Receipt struct {
	success bool
	orderID string
}

func NewReceipt(success bool, orderID string) Receipt {
	return Receipt{success: success, orderID: orderID}
}

func (r Receipt) String() string {
	return fmt.Sprintf("Receipt{success=%t, orderId=%s}", r.success, r.orderID)
}

type PaymentMethod interface {
	Charge(order Order) Receipt
}

type CardPayment struct{}

func (CardPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

type PaypalPayment struct{}

func (PaypalPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

type CryptoPayment struct{}

func (CryptoPayment) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

func main() {
	methods := map[string]PaymentMethod{}
	methods["card"] = CardPayment{}
	methods["paypal"] = PaypalPayment{}
	methods["crypto"] = CryptoPayment{}

	order := NewOrder("order-4", "crypto")
	fmt.Println(methods[order.GetMethod()].Charge(order))
}

```

This registry is exactly the composition root idea from the Inversion of Control lesson, one place allowed to know about every concrete implementation.

#### Framework level plugin systems

Many real frameworks take this further, scanning a folder or a package for anything matching an extension point and registering it automatically, no manual list required.

#### Manual registration is still perfectly valid

A small to medium codebase does not need automatic discovery, an explicit list of registrations is easier to read and reason about.

Automatic discovery earns its complexity once the number of extensions grows large enough that a manual list becomes tedious to maintain.

## 5. Composition Over Inheritance for Extensibility

There is a second, closely related technique worth knowing alongside interfaces and registries.

Inheritance can also provide extension points, but it locks a subclass into one fixed parent, which itself can only be swapped by changing the class definition.

Composition, handing in a collaborator object rather than extending a base class, keeps the door open to change that collaborator at runtime.

![Inheritance locking a class to one fixed parent compared with composition holding a swappable collaborator](../images/designing-for-extensibility/1783512485401-283712786.png)

**✅ Pros**

- Behavior can be swapped at runtime, not just at compile time
- A class can combine multiple independent behaviors instead of being locked into one inheritance chain
- Testing is easier since a fake collaborator can be substituted freely

**❌ Cons**

- Slightly more indirection to trace than a straightforward subclass
- Requires defining a clear interface upfront for the collaborator

| Approach | How new behavior is added | Flexibility |
|---|---|---|
| Inheritance | Create a new subclass | Fixed at compile time, one parent only |
| Composition | Create a new object implementing the collaborator interface | Swappable at runtime, can combine independently |

#### A quick example of the difference

A ReportGenerator that extends a base ReportFormatter class can only ever format reports one way, whatever its parent defines.

The same ReportGenerator holding a formatter object passed in through its constructor can format differently for every instance, chosen at construction time.

## 6. Balancing Extensibility Against Overengineering

Everything so far has been about how to build extensibility. This section is about when it is actually worth building.

This course already covered overengineering in depth, and it applies directly here.

Every extension point is a small amount of permanent complexity, paid whether or not the extension ever actually gets used.

![A rigid design where new behavior forces editing existing code, risking what already worked](../images/designing-for-extensibility/1783496492082-811739855.png)

![An extensible design where new behavior is added as a new class registered alongside existing ones, leaving existing code untouched](../images/designing-for-extensibility/1783496494003-211461008.png)

#### A practical filter

1. Has this kind of change already happened more than once in this codebase.
2. Is a second variant already known to be coming, not just hypothetically possible.
3. Would the extension point actually be simpler than the if-else chain it replaces.

If none of these are true yet, a plain if-else chain is completely reasonable until the pattern of change actually shows up.

> **Extensibility is earned, not assumed**
> 
> Build the extension point once you have seen the variation happen at least once, not in anticipation of variation that might never come.

#### The cost side of the ledger

An extension point that never gets a second implementation is pure overhead, an interface and a registry serving exactly one concrete class forever.

That overhead is small for one extension point, but it adds up quickly across a codebase full of extension points built speculatively.

## 7. A Worked Payment Method Refactor

Seeing the whole arc, from rigid to extensible to actually being extended, makes the earlier sections concrete.

Picture a payment system that started with just card and PayPal support, using the rigid if-else version.

> 🧪 **The trigger for refactoring**
> 
> The team is asked to add bank transfer support, and two weeks later, cryptocurrency support. That is the pattern of repeated variation that justifies extracting an extension point.

After the refactor shown earlier in this lesson, adding cryptocurrency support means writing one new CryptoPayment class and one registration line.

**javascript**

```javascript
class CryptoPayment extends PaymentMethod {
  charge(order) {
    return this.walletGateway.transfer(order.walletAddress, order.amount);
  }
}
registerPaymentMethod('crypto', new CryptoPayment(walletGateway));
// PaymentProcessor itself was never touched
```

**python**

```python
class Order:
    def __init__(self, order_id, wallet_address, amount):
        self.id = order_id
        self.wallet_address = wallet_address
        self.amount = amount


class Receipt:
    def __init__(self, success, order_id):
        self.success = success
        self.order_id = order_id

    def __repr__(self):
        return "Receipt{success=" + str(self.success).lower() + ", orderId=" + self.order_id + "}"


class PaymentMethod:
    def charge(self, order):
        raise NotImplementedError


class WalletGateway:
    def transfer(self, wallet_address, amount):
        # pretend network call to a crypto wallet provider
        return True


class CryptoPayment(PaymentMethod):
    def __init__(self, wallet_gateway):
        self.wallet_gateway = wallet_gateway

    def charge(self, order):
        success = self.wallet_gateway.transfer(order.wallet_address, order.amount)
        return Receipt(success, order.id)


if __name__ == "__main__":
    wallet_gateway = WalletGateway()
    methods = {"crypto": CryptoPayment(wallet_gateway)}
    # PaymentProcessor itself was never touched

    order = Order("order-5", "0xABC123", 25.0)
    print(methods["crypto"].charge(order))

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        WalletGateway walletGateway = new WalletGateway();
        Map<String, PaymentMethod> methods = new HashMap<>();
        methods.put("crypto", new CryptoPayment(walletGateway));
        // PaymentProcessor itself was never touched

        Order order = new Order("order-5", "0xABC123", 25.0);
        System.out.println(methods.get("crypto").charge(order));
    }
}

class Order {
    private final String id;
    private final String walletAddress;
    private final double amount;
    Order(String id, String walletAddress, double amount) {
        this.id = id; this.walletAddress = walletAddress; this.amount = amount;
    }
    String getId() { return id; }
    String getWalletAddress() { return walletAddress; }
    double getAmount() { return amount; }
}

class Receipt {
    private final boolean success;
    private final String orderId;
    Receipt(boolean success, String orderId) { this.success = success; this.orderId = orderId; }
    public String toString() { return "Receipt{success=" + success + ", orderId=" + orderId + "}"; }
}

interface PaymentMethod {
    Receipt charge(Order order);
}

class WalletGateway {
    boolean transfer(String walletAddress, double amount) {
        // pretend network call to a crypto wallet provider
        return true;
    }
}

class CryptoPayment implements PaymentMethod {
    private final WalletGateway walletGateway;
    CryptoPayment(WalletGateway gateway) { this.walletGateway = gateway; }
    public Receipt charge(Order order) {
        boolean success = walletGateway.transfer(order.getWalletAddress(), order.getAmount());
        return new Receipt(success, order.getId());
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>

class Order {
public:
    Order(std::string id, std::string walletAddress, double amount)
        : id_(std::move(id)), walletAddress_(std::move(walletAddress)), amount_(amount) {}
    const std::string& getId() const { return id_; }
    const std::string& getWalletAddress() const { return walletAddress_; }
    double getAmount() const { return amount_; }

private:
    std::string id_;
    std::string walletAddress_;
    double amount_;
};

class Receipt {
public:
    Receipt(bool success, std::string orderId) : success_(success), orderId_(std::move(orderId)) {}
    bool isSuccess() const { return success_; }
    const std::string& getOrderId() const { return orderId_; }

private:
    bool success_;
    std::string orderId_;
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual Receipt charge(const Order& order) = 0;
};

class WalletGateway {
public:
    bool transfer(const std::string& walletAddress, double amount) {
        // pretend network call to a crypto wallet provider
        return true;
    }
};

class CryptoPayment : public PaymentMethod {
public:
    explicit CryptoPayment(std::shared_ptr<WalletGateway> gateway) : walletGateway_(std::move(gateway)) {}
    Receipt charge(const Order& order) override {
        bool success = walletGateway_->transfer(order.getWalletAddress(), order.getAmount());
        return Receipt(success, order.getId());
    }

private:
    std::shared_ptr<WalletGateway> walletGateway_;
};

int main() {
    auto walletGateway = std::make_shared<WalletGateway>();
    std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods;
    methods["crypto"] = std::make_shared<CryptoPayment>(walletGateway);
    // PaymentProcessor itself was never touched

    Order order("order-5", "0xABC123", 25.0);
    Receipt receipt = methods["crypto"]->charge(order);
    std::cout << "Receipt{success=" << (receipt.isSuccess() ? "true" : "false")
              << ", orderId=" << receipt.getOrderId() << "}" << std::endl;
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
        WalletGateway walletGateway = new WalletGateway();
        Dictionary<string, PaymentMethod> methods = new Dictionary<string, PaymentMethod>();
        methods["crypto"] = new CryptoPayment(walletGateway);

        Order order = new Order("order-5", "0xABC123", 25.0);
        Console.WriteLine(methods["crypto"].Charge(order));
    }
}

class Order
{
    public string Id { get; private set; }
    public string WalletAddress { get; private set; }
    public double Amount { get; private set; }

    public Order(string id, string walletAddress, double amount)
    {
        Id = id;
        WalletAddress = walletAddress;
        Amount = amount;
    }
}

class Receipt
{
    private readonly bool success;
    private readonly string orderId;

    public Receipt(bool success, string orderId)
    {
        this.success = success;
        this.orderId = orderId;
    }

    public override string ToString()
    {
        return "Receipt{success=" + (success ? "true" : "false") + ", orderId=" + orderId + "}";
    }
}

interface PaymentMethod
{
    Receipt Charge(Order order);
}

class WalletGateway
{
    public bool Transfer(string walletAddress, double amount)
    {
        return true;
    }
}

class CryptoPayment : PaymentMethod
{
    private readonly WalletGateway walletGateway;

    public CryptoPayment(WalletGateway gateway)
    {
        walletGateway = gateway;
    }

    public Receipt Charge(Order order)
    {
        bool success = walletGateway.Transfer(order.WalletAddress, order.Amount);
        return new Receipt(success, order.Id);
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	id            string
	walletAddress string
	amount        float64
}

func NewOrder(id, walletAddress string, amount float64) Order {
	return Order{id: id, walletAddress: walletAddress, amount: amount}
}

func (o Order) GetID() string            { return o.id }
func (o Order) GetWalletAddress() string { return o.walletAddress }
func (o Order) GetAmount() float64       { return o.amount }

type Receipt struct {
	success bool
	orderID string
}

func NewReceipt(success bool, orderID string) Receipt {
	return Receipt{success: success, orderID: orderID}
}

func (r Receipt) String() string {
	return fmt.Sprintf("Receipt{success=%t, orderId=%s}", r.success, r.orderID)
}

type PaymentMethod interface {
	Charge(order Order) Receipt
}

type WalletGateway struct{}

func (g *WalletGateway) Transfer(walletAddress string, amount float64) bool {
	return true
}

type CryptoPayment struct {
	walletGateway *WalletGateway
}

func NewCryptoPayment(gateway *WalletGateway) *CryptoPayment {
	return &CryptoPayment{walletGateway: gateway}
}

func (c *CryptoPayment) Charge(order Order) Receipt {
	success := c.walletGateway.Transfer(order.GetWalletAddress(), order.GetAmount())
	return NewReceipt(success, order.GetID())
}

func main() {
	walletGateway := &WalletGateway{}
	methods := map[string]PaymentMethod{}
	methods["crypto"] = NewCryptoPayment(walletGateway)

	order := NewOrder("order-5", "0xABC123", 25.0)
	fmt.Println(methods["crypto"].Charge(order))
}

```

No existing test for card or PayPal payments needed to be rerun because of this change, since nothing they depend on was modified.

#### What the code review looked like

The pull request for cryptocurrency support contained exactly one new file and one new line in the registration list.

A reviewer could focus entirely on whether CryptoPayment itself was correct, without needing to re-verify card or PayPal behavior at all.

## 8. Testing Extensible Designs

Testing turns out to be where extensibility quietly pays off the most, beyond the original goal of adding new behavior easily.

An unexpected benefit of extension points is that each implementation can be tested completely in isolation.

A test for CryptoPayment never needs to construct or mock CardPayment or PaypalPayment, since they live in entirely separate classes.

- Each extension implementation gets its own focused test suite.
- The processor itself only needs a test confirming it dispatches to the right registered implementation.
- A fake implementation of the extension point makes testing the processor trivial, no real payment gateway needed.

**javascript**

```javascript
class FakePaymentMethod {
  charge(order) { return { success: true, orderId: order.id }; }
}
const processor = new PaymentProcessor({ fake: new FakePaymentMethod() });
// test dispatch logic with zero real payment infrastructure involved
```

**python**

```python
class Order:
    def __init__(self, order_id, method):
        self.id = order_id
        self.method = method


class Receipt:
    def __init__(self, success, order_id):
        self.success = success
        self.order_id = order_id

    def __repr__(self):
        return "Receipt{success=" + str(self.success).lower() + ", orderId=" + self.order_id + "}"


class PaymentMethod:
    def charge(self, order):
        raise NotImplementedError


class PaymentProcessor:
    def __init__(self, methods_by_name):
        self.methods = methods_by_name

    def charge(self, order):
        method = self.methods.get(order.method)
        if method is None:
            raise ValueError("Unknown payment method")
        return method.charge(order)


class FakePaymentMethod(PaymentMethod):
    def charge(self, order):
        return Receipt(True, order.id)


if __name__ == "__main__":
    processor = PaymentProcessor({"fake": FakePaymentMethod()})
    # test dispatch logic with zero real payment infrastructure involved
    print(processor.charge(Order("order-6", "fake")))

```

**java**

```java
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor(Map.of("fake", new FakePaymentMethod()));
        // test dispatch logic with zero real payment infrastructure involved
        System.out.println(processor.charge(new Order("order-6", "fake")));
    }
}

class Order {
    private final String id;
    private final String method;
    Order(String id, String method) { this.id = id; this.method = method; }
    String getId() { return id; }
    String getMethod() { return method; }
}

class Receipt {
    private final boolean success;
    private final String orderId;
    Receipt(boolean success, String orderId) { this.success = success; this.orderId = orderId; }
    public String toString() { return "Receipt{success=" + success + ", orderId=" + orderId + "}"; }
}

interface PaymentMethod {
    Receipt charge(Order order);
}

class PaymentProcessor {
    private final Map<String, PaymentMethod> methods;
    PaymentProcessor(Map<String, PaymentMethod> methods) { this.methods = methods; }
    Receipt charge(Order order) {
        PaymentMethod method = methods.get(order.getMethod());
        if (method == null) throw new IllegalArgumentException("Unknown payment method");
        return method.charge(order);
    }
}

class FakePaymentMethod implements PaymentMethod {
    public Receipt charge(Order order) { return new Receipt(true, order.getId()); }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>
#include <stdexcept>

class Order {
public:
    Order(std::string id, std::string method) : id_(std::move(id)), method_(std::move(method)) {}
    const std::string& getId() const { return id_; }
    const std::string& getMethod() const { return method_; }

private:
    std::string id_;
    std::string method_;
};

class Receipt {
public:
    Receipt(bool success, std::string orderId) : success_(success), orderId_(std::move(orderId)) {}
    bool isSuccess() const { return success_; }
    const std::string& getOrderId() const { return orderId_; }

private:
    bool success_;
    std::string orderId_;
};

class PaymentMethod {
public:
    virtual ~PaymentMethod() = default;
    virtual Receipt charge(const Order& order) = 0;
};

class PaymentProcessor {
public:
    explicit PaymentProcessor(std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods)
        : methods_(std::move(methods)) {}

    Receipt charge(const Order& order) {
        auto it = methods_.find(order.getMethod());
        if (it == methods_.end()) throw std::invalid_argument("Unknown payment method");
        return it->second->charge(order);
    }

private:
    std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods_;
};

class FakePaymentMethod : public PaymentMethod {
public:
    Receipt charge(const Order& order) override { return Receipt(true, order.getId()); }
};

int main() {
    std::unordered_map<std::string, std::shared_ptr<PaymentMethod>> methods;
    methods["fake"] = std::make_shared<FakePaymentMethod>();
    PaymentProcessor processor(methods);
    // test dispatch logic with zero real payment infrastructure involved
    Receipt receipt = processor.charge(Order("order-6", "fake"));
    std::cout << "Receipt{success=" << (receipt.isSuccess() ? "true" : "false")
              << ", orderId=" << receipt.getOrderId() << "}" << std::endl;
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
        Dictionary<string, PaymentMethod> methods = new Dictionary<string, PaymentMethod>();
        methods["fake"] = new FakePaymentMethod();
        PaymentProcessor processor = new PaymentProcessor(methods);
        Console.WriteLine(processor.Charge(new Order("order-6", "fake")));
    }
}

class Order
{
    public string Id { get; private set; }
    public string Method { get; private set; }

    public Order(string id, string method)
    {
        Id = id;
        Method = method;
    }
}

class Receipt
{
    private readonly bool success;
    private readonly string orderId;

    public Receipt(bool success, string orderId)
    {
        this.success = success;
        this.orderId = orderId;
    }

    public override string ToString()
    {
        return "Receipt{success=" + (success ? "true" : "false") + ", orderId=" + orderId + "}";
    }
}

interface PaymentMethod
{
    Receipt Charge(Order order);
}

class PaymentProcessor
{
    private readonly Dictionary<string, PaymentMethod> methods;

    public PaymentProcessor(Dictionary<string, PaymentMethod> methods)
    {
        this.methods = methods;
    }

    public Receipt Charge(Order order)
    {
        PaymentMethod method;
        if (!methods.TryGetValue(order.Method, out method))
        {
            throw new ArgumentException("Unknown payment method");
        }
        return method.Charge(order);
    }
}

class FakePaymentMethod : PaymentMethod
{
    public Receipt Charge(Order order) { return new Receipt(true, order.Id); }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Order struct {
	id     string
	method string
}

func NewOrder(id, method string) Order {
	return Order{id: id, method: method}
}

func (o Order) GetID() string     { return o.id }
func (o Order) GetMethod() string { return o.method }

type Receipt struct {
	success bool
	orderID string
}

func NewReceipt(success bool, orderID string) Receipt {
	return Receipt{success: success, orderID: orderID}
}

func (r Receipt) String() string {
	return fmt.Sprintf("Receipt{success=%t, orderId=%s}", r.success, r.orderID)
}

type PaymentMethod interface {
	Charge(order Order) Receipt
}

type PaymentProcessor struct {
	methods map[string]PaymentMethod
}

func NewPaymentProcessor(methods map[string]PaymentMethod) *PaymentProcessor {
	return &PaymentProcessor{methods: methods}
}

func (p *PaymentProcessor) Charge(order Order) (Receipt, error) {
	method, ok := p.methods[order.GetMethod()]
	if !ok {
		return Receipt{}, errors.New("Unknown payment method")
	}
	return method.Charge(order), nil
}

type FakePaymentMethod struct{}

func (FakePaymentMethod) Charge(order Order) Receipt { return NewReceipt(true, order.GetID()) }

func main() {
	processor := NewPaymentProcessor(map[string]PaymentMethod{"fake": FakePaymentMethod{}})
	receipt, err := processor.Charge(NewOrder("order-6", "fake"))
	if err != nil {
		panic(err)
	}
	fmt.Println(receipt)
}

```

---

## 9. Closing: Extensibility Is a Deliberate Choice

Extensibility is not a property you get by trying hard to write flexible code from day one.

It is a property that shows up when a specific, well scoped seam has been deliberately placed exactly where real variation actually occurs.

It comes from noticing where change actually happens repeatedly, and deliberately carving out an extension point right there, while leaving the rest of the system as simple and direct as it can be.

#### A short checklist to carry forward

1. Has this exact kind of change already happened more than once here.
2. Would a new extension point replace something more complex than it adds.
3. Can the extension be tested completely on its own, without touching existing tests.
4. Is there exactly one place responsible for wiring new extensions in.

Answering these honestly, case by case, keeps a codebase extensible where it matters and simple everywhere else.

> 🧪 **A closing contrast**
> 
> Team A adds an interface and a registry the moment they write their second payment method. Team B waits for a third payment method request before refactoring. Team B usually ships faster and ends up with a design shaped by real requirements instead of guesses.

The next topic looks at the Open/Closed Principle specifically, the formal name for exactly this idea, open for extension, closed for modification.

Carry the checklist above with you, it applies just as well there as it does here.

Good design here is less about clever abstractions and more about noticing patterns of real change before reacting to them.

That habit of noticing is worth more than any specific pattern covered in this lesson.

> Build the seam where change actually happens, not where you imagine it might.
