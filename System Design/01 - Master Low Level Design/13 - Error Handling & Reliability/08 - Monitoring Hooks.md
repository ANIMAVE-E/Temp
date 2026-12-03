# Monitoring Hooks

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/monitoring-hooks

Every production class eventually needs to be watched. Someone wants to know how often a payment succeeds, how long a database call takes, or how many times a retry loop fires before giving up.

The tempting shortcut is to reach into the class and call the metrics library directly, right there next to the business logic. It works on day one and becomes a liability by day thirty.

Monitoring hooks solve this by giving a class a small set of named extension points, places where it announces that something happened, without ever naming who is listening.

This lesson walks through why hardcoded monitoring calls are a design smell, how to design a hook based extension point, and how to wire up a payment processor that a metrics collector and a logger can both observe without either of them being baked into the processor.

> A monitoring hook is a named extension point a class exposes so external code can react to its internal events without the class knowing what that code is or does.

## 1. The Problem of Hardcoded Monitoring Calls

Imagine a class that processes payments and, somewhere in the middle of its logic, calls out to a specific metrics library to record a counter.

That single line quietly does several bad things at once.

![Hardcoded monitoring call flowing directly from business logic to a specific metrics vendor, showing the tight coupling and test dependency this creates](../images/monitoring-hooks/1783512297838-579599559.png)

#### What goes wrong

- The business class now depends on a concrete monitoring library, not just its own domain logic.
- Swapping metrics providers means editing every class that reports anything.
- Unit tests for the business logic must now stub out or tolerate a monitoring call that has nothing to do with the behavior under test.
- Adding a second observer, say a logger alongside the metrics client, means adding a second hardcoded call at the same spot.
- The class violates the dependency inversion principle: a high level policy class now depends on a low level, volatile detail.

None of this is visible from the outside at first. The class still compiles, still processes payments, still looks clean in a code review that only skims the happy path.

#### The bad example

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor(new PaymentGateway());
        ChargeResult result = processor.charge(new Order("order-1", 500, "card-4242"));
        System.out.println("charged order-1, transaction " + result.getTransactionId());
        try {
            processor.charge(new Order("order-2", 700, "card-0000"));
        } catch (RuntimeException err) {
            System.out.println("order-2 failed: " + err.getMessage());
        }
    }
}

// BAD: business logic reaches directly into a specific metrics library
class PaymentProcessor {
    private final StatsdClient statsd = new StatsdClient();
    private final PaymentGateway gateway;

    PaymentProcessor(PaymentGateway gateway) {
        this.gateway = gateway;
    }

    public ChargeResult charge(Order order) {
        try {
            ChargeResult result = gateway.charge(order.getAmount(), order.getCard());
            statsd.increment("payment.success"); // hardcoded, concrete dependency
            return result;
        } catch (RuntimeException err) {
            statsd.increment("payment.failure"); // same problem, different line
            throw err;
        }
    }
}

class StatsdClient {
    void increment(String metric) {
        System.out.println("statsd increment " + metric);
    }
}

class PaymentGateway {
    ChargeResult charge(int amount, String card) {
        if (card.equals("card-0000")) {
            throw new IllegalStateException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order {
    private final String id;
    private final int amount;
    private final String card;

    Order(String id, int amount, String card) {
        this.id = id;
        this.amount = amount;
        this.card = card;
    }

    String getId() { return id; }
    int getAmount() { return amount; }
    String getCard() { return card; }
}

class ChargeResult {
    private final String transactionId;

    ChargeResult(String transactionId) {
        this.transactionId = transactionId;
    }

    String getTransactionId() { return transactionId; }
}
```

**python**

```python
class SpecificMetricsClient:
    def increment(self, metric):
        print("statsd increment " + metric)


statsd = SpecificMetricsClient()


class PaymentGateway:
    def charge(self, amount, card):
        if card == "card-0000":
            raise RuntimeError("card declined")
        return ChargeResult("txn-" + str(amount))


class Order:
    def __init__(self, id, amount, card):
        self.id = id
        self.amount = amount
        self.card = card


class ChargeResult:
    def __init__(self, transaction_id):
        self.transaction_id = transaction_id


# BAD: business logic reaches directly into a specific metrics library
class PaymentProcessor:
    def __init__(self, gateway):
        self.gateway = gateway

    def charge(self, order):
        try:
            result = self.gateway.charge(order.amount, order.card)
            statsd.increment("payment.success")  # hardcoded, concrete dependency
            return result
        except Exception:
            statsd.increment("payment.failure")  # same problem, different line
            raise


def main():
    processor = PaymentProcessor(PaymentGateway())
    result = processor.charge(Order("order-1", 500, "card-4242"))
    print("charged order-1, transaction " + result.transaction_id)
    try:
        processor.charge(Order("order-2", 700, "card-0000"))
    except Exception as err:
        print("order-2 failed: " + str(err))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>

class StatsdClient {
public:
    void increment(const std::string& metric) {
        std::cout << "statsd increment " << metric << std::endl;
    }
};

class ChargeResult {
    std::string transactionId_;

public:
    explicit ChargeResult(std::string transactionId) : transactionId_(std::move(transactionId)) {}
    const std::string& transactionId() const { return transactionId_; }
};

class Order {
    std::string id_;
    int amount_;
    std::string card_;

public:
    Order(std::string id, int amount, std::string card)
        : id_(std::move(id)), amount_(amount), card_(std::move(card)) {}
    const std::string& id() const { return id_; }
    int amount() const { return amount_; }
    const std::string& card() const { return card_; }
};

class PaymentGateway {
public:
    ChargeResult charge(int amount, const std::string& card) {
        if (card == "card-0000") {
            throw std::runtime_error("card declined");
        }
        return ChargeResult("txn-" + std::to_string(amount));
    }
};

// BAD: business logic reaches directly into a specific metrics library
class PaymentProcessor {
    StatsdClient statsd;                     // hardcoded, concrete dependency
    PaymentGateway& gateway;

public:
    explicit PaymentProcessor(PaymentGateway& gateway) : gateway(gateway) {}

    ChargeResult charge(const Order& order) {
        try {
            ChargeResult result = gateway.charge(order.amount(), order.card());
            statsd.increment("payment.success");
            return result;
        } catch (const std::exception& err) {
            statsd.increment("payment.failure");   // same problem, different line
            throw;
        }
    }
};

int main() {
    PaymentGateway gateway;
    PaymentProcessor processor(gateway);
    ChargeResult result = processor.charge(Order("order-1", 500, "card-4242"));
    std::cout << "charged order-1, transaction " << result.transactionId() << std::endl;
    try {
        processor.charge(Order("order-2", 700, "card-0000"));
    } catch (const std::exception& err) {
        std::cout << "order-2 failed: " << err.what() << std::endl;
    }
    return 0;
}
```

**javascript**

```javascript
// BAD: business logic reaches directly into a specific metrics library
const statsd = require('specific-metrics-client');

class PaymentProcessor {
  charge(order) {
    try {
      const result = this.gateway.charge(order.amount, order.card);
      statsd.increment('payment.success'); // hardcoded, concrete dependency
      return result;
    } catch (err) {
      statsd.increment('payment.failure'); // same problem, different line
      throw err;
    }
  }
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessor processor = new PaymentProcessor(new PaymentGateway());
        ChargeResult result = processor.Charge(new Order("order-1", 500, "card-4242"));
        Console.WriteLine("charged order-1, transaction " + result.TransactionId);
        try
        {
            processor.Charge(new Order("order-2", 700, "card-0000"));
        }
        catch (Exception err)
        {
            Console.WriteLine("order-2 failed: " + err.Message);
        }
    }
}

class PaymentProcessor
{
    private readonly StatsdClient statsd = new StatsdClient();
    private readonly PaymentGateway gateway;

    public PaymentProcessor(PaymentGateway gateway)
    {
        this.gateway = gateway;
    }

    public ChargeResult Charge(Order order)
    {
        try
        {
            ChargeResult result = gateway.Charge(order.Amount, order.Card);
            statsd.Increment("payment.success");
            return result;
        }
        catch (Exception)
        {
            statsd.Increment("payment.failure");
            throw;
        }
    }
}

class StatsdClient
{
    public void Increment(string metric)
    {
        Console.WriteLine("statsd increment " + metric);
    }
}

class PaymentGateway
{
    public ChargeResult Charge(int amount, string card)
    {
        if (card == "card-0000")
        {
            throw new InvalidOperationException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order
{
    public string Id { get; private set; }
    public int Amount { get; private set; }
    public string Card { get; private set; }

    public Order(string id, int amount, string card)
    {
        Id = id;
        Amount = amount;
        Card = card;
    }
}

class ChargeResult
{
    public string TransactionId { get; private set; }

    public ChargeResult(string transactionId)
    {
        TransactionId = transactionId;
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

type StatsdClient struct{}

func (s *StatsdClient) Increment(metric string) {
	fmt.Println("statsd increment " + metric)
}

type Order struct {
	ID     string
	Amount int
	Card   string
}

type ChargeResult struct {
	TransactionID string
}

type PaymentGateway struct{}

func (g *PaymentGateway) Charge(amount int, card string) (ChargeResult, error) {
	if card == "card-0000" {
		return ChargeResult{}, errors.New("card declined")
	}
	return ChargeResult{TransactionID: fmt.Sprintf("txn-%d", amount)}, nil
}

type PaymentProcessor struct {
	statsd  *StatsdClient
	gateway *PaymentGateway
}

func NewPaymentProcessor(gateway *PaymentGateway) *PaymentProcessor {
	return &PaymentProcessor{statsd: &StatsdClient{}, gateway: gateway}
}

func (p *PaymentProcessor) Charge(order Order) (ChargeResult, error) {
	result, err := p.gateway.Charge(order.Amount, order.Card)
	if err != nil {
		p.statsd.Increment("payment.failure")
		return ChargeResult{}, err
	}
	p.statsd.Increment("payment.success")
	return result, nil
}

func main() {
	processor := NewPaymentProcessor(&PaymentGateway{})
	result, _ := processor.Charge(Order{ID: "order-1", Amount: 500, Card: "card-4242"})
	fmt.Println("charged order-1, transaction " + result.TransactionID)
	if _, err := processor.Charge(Order{ID: "order-2", Amount: 700, Card: "card-0000"}); err != nil {
		fmt.Println("order-2 failed: " + err.Error())
	}
}
```

> **Design smell**
> 
> If a class needs to import a specific monitoring vendor SDK to do its job, that is a sign the monitoring concern has leaked into a place it does not belong.

The fix is not to remove the observability, teams genuinely need these signals, the fix is to decouple who is being told from what actually happened.

## 2. Hooks as an Extension Point

A hook is just a named slot on a class where outside code can register interest.

Instead of the class calling a metrics library, it calls its own hook, and whatever is attached to that hook decides what to do next.

#### The shape of a hook

A hook usually has three parts: a name that describes the moment it fires, a payload that carries whatever context is relevant, and a registration method that lets other code attach a callback.

- onSuccess, fired when the operation completed as expected
- onFailure, fired when the operation raised an error
- onRetry, fired each time the operation is attempted again after a transient failure

None of these names mention metrics, logging, or alerting. They describe what happened inside the class, not who cares about it.

That naming discipline is the whole trick, once a hook name leaks a specific consumer, the decoupling starts to erode.

#### Two common styles

| Style | How it works | When it fits |
|---|---|---|
| Callback hooks | Class accepts named callback functions, usually via a constructor or setter | A small, fixed set of well known events |
| Observer interface | Class keeps a list of objects implementing an interface with methods like onSuccess | Multiple listeners, or listeners that need to be added and removed at runtime |
| Event emitter | Class emits named events onto a shared bus, listeners subscribe by name | Many event types, or listeners that live far from the emitting class |

## 3. Designing an Event Style Interface

Before writing any code, it helps to write down the events a class can realistically produce, and what payload each one should carry.

#### Step 1, list the events

For a payment processor, the natural events are a successful charge, a failed charge, and a retry attempt after a transient gateway error.

#### Step 2, decide the payload

- onSuccess should carry the order id, the amount charged, and how long the call took
- onFailure should carry the order id, the error, and whether it is considered retryable
- onRetry should carry the order id, the attempt number, and the delay before the next try

#### Step 3, define an observer interface

An observer interface is just a contract that any listener must satisfy so the class does not need to know their concrete type.

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentObserver alert = new FailureAlert();
        PaymentEvent charged = new PaymentEvent("order-1", 500, 12);
        PaymentEvent failed = new PaymentEvent("order-2", new IllegalStateException("card declined"));
        alert.onSuccess(charged);
        alert.onRetry(charged);
        alert.onFailure(failed);
        System.out.println("success and retry fell back to the empty default methods");
    }
}

interface PaymentObserver {
    default void onSuccess(PaymentEvent event) {}
    default void onFailure(PaymentEvent event) {}
    default void onRetry(PaymentEvent event) {}
}

class PaymentEvent {
    private final String orderId;
    private final int amount;
    private final long durationMs;
    private final String error;

    PaymentEvent(String orderId, int amount, long durationMs) {
        this.orderId = orderId;
        this.amount = amount;
        this.durationMs = durationMs;
        this.error = null;
    }

    PaymentEvent(String orderId, RuntimeException error) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.error = error.getMessage();
    }

    String getOrderId() { return orderId; }
    int getAmount() { return amount; }
    long getDurationMs() { return durationMs; }
    String getError() { return error; }
}

class FailureAlert implements PaymentObserver {
    public void onFailure(PaymentEvent event) {
        System.out.println("alert: " + event.getOrderId() + " failed, " + event.getError());
    }
}
```

**python**

```python
from abc import ABC

class PaymentObserver(ABC):
    def on_success(self, event):
        pass

    def on_failure(self, event):
        pass

    def on_retry(self, event):
        pass


class FailureAlert(PaymentObserver):
    def on_failure(self, event):
        print("alert: " + event["order_id"] + " failed, " + str(event["error"]))


def main():
    alert = FailureAlert()
    charged = {"order_id": "order-1", "amount": 500, "duration_ms": 12}
    failed = {"order_id": "order-2", "error": RuntimeError("card declined")}
    alert.on_success(charged)
    alert.on_retry(charged)
    alert.on_failure(failed)
    print("success and retry fell back to the empty default methods")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

class PaymentEvent {
    std::string orderId_;
    int amount_;
    long long durationMs_;
    std::string error_;

public:
    PaymentEvent(std::string orderId, int amount, long long durationMs)
        : orderId_(std::move(orderId)), amount_(amount), durationMs_(durationMs) {}
    PaymentEvent(std::string orderId, std::string error)
        : orderId_(std::move(orderId)), amount_(0), durationMs_(0), error_(std::move(error)) {}
    const std::string& orderId() const { return orderId_; }
    int amount() const { return amount_; }
    long long durationMs() const { return durationMs_; }
    const std::string& error() const { return error_; }
};

class PaymentObserver {
public:
    virtual ~PaymentObserver() = default;
    virtual void onSuccess(const PaymentEvent&) {}
    virtual void onFailure(const PaymentEvent&) {}
    virtual void onRetry(const PaymentEvent&) {}
};

class FailureAlert : public PaymentObserver {
public:
    void onFailure(const PaymentEvent& event) override {
        std::cout << "alert: " << event.orderId() << " failed, " << event.error() << std::endl;
    }
};

int main() {
    FailureAlert failureAlert;
    PaymentObserver& alert = failureAlert;
    PaymentEvent charged("order-1", 500, 12);
    PaymentEvent failed("order-2", std::string("card declined"));
    alert.onSuccess(charged);
    alert.onRetry(charged);
    alert.onFailure(failed);
    std::cout << "success and retry fell back to the empty default methods" << std::endl;
    return 0;
}
```

**javascript**

```javascript
// A plain interface expressed as a shape, enforced by convention in JS
// Any observer object may implement any subset of these methods.
class PaymentObserver {
  onSuccess(event) {}
  onFailure(event) {}
  onRetry(event) {}
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentObserver alert = new FailureAlert();
        PaymentEvent charged = new PaymentEvent("order-1", 500, 12);
        PaymentEvent failed = new PaymentEvent("order-2", new InvalidOperationException("card declined"));
        alert.OnSuccess(charged);
        alert.OnRetry(charged);
        alert.OnFailure(failed);
        Console.WriteLine("success and retry fell back to the empty default methods");
    }
}

abstract class PaymentObserver
{
    public virtual void OnSuccess(PaymentEvent paymentEvent) { }
    public virtual void OnFailure(PaymentEvent paymentEvent) { }
    public virtual void OnRetry(PaymentEvent paymentEvent) { }
}

class PaymentEvent
{
    public string OrderId { get; private set; }
    public int Amount { get; private set; }
    public long DurationMs { get; private set; }
    public string Error { get; private set; }

    public PaymentEvent(string orderId, int amount, long durationMs)
    {
        OrderId = orderId;
        Amount = amount;
        DurationMs = durationMs;
        Error = null;
    }

    public PaymentEvent(string orderId, Exception error)
    {
        OrderId = orderId;
        Amount = 0;
        DurationMs = 0;
        Error = error.Message;
    }
}

class FailureAlert : PaymentObserver
{
    public override void OnFailure(PaymentEvent paymentEvent)
    {
        Console.WriteLine("alert: " + paymentEvent.OrderId + " failed, " + paymentEvent.Error);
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

type PaymentEvent struct {
	OrderID    string
	Amount     int
	DurationMs int64
	Err        error
}

type PaymentObserver interface {
	OnSuccess(event PaymentEvent)
	OnFailure(event PaymentEvent)
	OnRetry(event PaymentEvent)
}

type BaseObserver struct{}

func (BaseObserver) OnSuccess(event PaymentEvent) {}
func (BaseObserver) OnFailure(event PaymentEvent) {}
func (BaseObserver) OnRetry(event PaymentEvent)   {}

type FailureAlert struct {
	BaseObserver
}

func (FailureAlert) OnFailure(event PaymentEvent) {
	fmt.Println("alert: " + event.OrderID + " failed, " + event.Err.Error())
}

func main() {
	var alert PaymentObserver = FailureAlert{}
	charged := PaymentEvent{OrderID: "order-1", Amount: 500, DurationMs: 12}
	failed := PaymentEvent{OrderID: "order-2", Err: errors.New("card declined")}
	alert.OnSuccess(charged)
	alert.OnRetry(charged)
	alert.OnFailure(failed)
	fmt.Println("success and retry fell back to the empty default methods")
}
```

> **Keep payloads plain**
> 
> Pass simple data objects into hooks, not the internal state of the class itself. Observers should never be able to mutate what they were only meant to watch.

Notice every method above is optional to implement, an observer that only cares about failures can simply skip onSuccess and onRetry entirely.

## 4. Implementing Hooks in a Class

Now the payment processor can be rewritten so it never mentions a specific monitoring library.

It keeps a list of observers, and at each meaningful moment it loops over that list and calls the matching method.

![Payment processor calling its own notify hook, which forwards the event to a decoupled list of independent observers](../images/monitoring-hooks/1783512301942-715986988.png)

#### The refactored class

**java**

```java
// GOOD: the processor only knows about an observer interface, not a vendor
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor(new PaymentGateway());
        processor.addObserver(new ConsoleObserver());
        ChargeResult result = processor.charge(new Order("order-1", 500, "card-4242"));
        System.out.println("charged order-1, transaction " + result.getTransactionId());
        try {
            processor.charge(new Order("order-2", 700, "card-0000"));
        } catch (RuntimeException err) {
            System.out.println("order-2 failed: " + err.getMessage());
        }
    }
}

class PaymentProcessor {
    private final PaymentGateway gateway;
    private final List<PaymentObserver> observers = new ArrayList<>();

    public PaymentProcessor(PaymentGateway gateway) {
        this.gateway = gateway;
    }

    public void addObserver(PaymentObserver observer) {
        observers.add(observer);
    }

    public ChargeResult charge(Order order) {
        long startedAt = System.currentTimeMillis();
        try {
            ChargeResult result = gateway.charge(order.getAmount(), order.getCard());
            long duration = System.currentTimeMillis() - startedAt;
            PaymentEvent event = new PaymentEvent(order.getId(), order.getAmount(), duration);
            for (PaymentObserver observer : observers) {
                observer.onSuccess(event);
            }
            return result;
        } catch (RuntimeException err) {
            PaymentEvent event = new PaymentEvent(order.getId(), err);
            for (PaymentObserver observer : observers) {
                observer.onFailure(event);
            }
            throw err;
        }
    }
}

interface PaymentObserver {
    default void onSuccess(PaymentEvent event) {}
    default void onFailure(PaymentEvent event) {}
    default void onRetry(PaymentEvent event) {}
}

class ConsoleObserver implements PaymentObserver {
    public void onSuccess(PaymentEvent event) {
        System.out.println("observer saw success for " + event.getOrderId() + ", amount " + event.getAmount());
    }

    public void onFailure(PaymentEvent event) {
        System.out.println("observer saw failure for " + event.getOrderId() + ", error " + event.getError());
    }
}

class PaymentEvent {
    private final String orderId;
    private final int amount;
    private final long durationMs;
    private final String error;

    PaymentEvent(String orderId, int amount, long durationMs) {
        this.orderId = orderId;
        this.amount = amount;
        this.durationMs = durationMs;
        this.error = null;
    }

    PaymentEvent(String orderId, RuntimeException error) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.error = error.getMessage();
    }

    String getOrderId() { return orderId; }
    int getAmount() { return amount; }
    long getDurationMs() { return durationMs; }
    String getError() { return error; }
}

class PaymentGateway {
    ChargeResult charge(int amount, String card) {
        if (card.equals("card-0000")) {
            throw new IllegalStateException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order {
    private final String id;
    private final int amount;
    private final String card;

    Order(String id, int amount, String card) {
        this.id = id;
        this.amount = amount;
        this.card = card;
    }

    String getId() { return id; }
    int getAmount() { return amount; }
    String getCard() { return card; }
}

class ChargeResult {
    private final String transactionId;

    ChargeResult(String transactionId) {
        this.transactionId = transactionId;
    }

    String getTransactionId() { return transactionId; }
}
```

**python**

```python
# GOOD: the processor only knows about an observer interface, not a vendor
import time

class PaymentProcessor:
    def __init__(self, gateway):
        self.gateway = gateway
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def notify(self, hook_name, event):
        for observer in self.observers:
            method = getattr(observer, hook_name, None)
            if callable(method):
                method(event)

    def charge(self, order):
        started_at = time.time()
        try:
            result = self.gateway.charge(order.amount, order.card)
            self.notify("on_success", {
                "order_id": order.id,
                "amount": order.amount,
                "duration_ms": (time.time() - started_at) * 1000
            })
            return result
        except Exception as err:
            self.notify("on_failure", {"order_id": order.id, "error": err})
            raise


class ConsoleObserver:
    def on_success(self, event):
        print("observer saw success for " + event["order_id"] + ", amount " + str(event["amount"]))

    def on_failure(self, event):
        print("observer saw failure for " + event["order_id"] + ", error " + str(event["error"]))


class PaymentGateway:
    def charge(self, amount, card):
        if card == "card-0000":
            raise RuntimeError("card declined")
        return ChargeResult("txn-" + str(amount))


class Order:
    def __init__(self, id, amount, card):
        self.id = id
        self.amount = amount
        self.card = card


class ChargeResult:
    def __init__(self, transaction_id):
        self.transaction_id = transaction_id


def main():
    processor = PaymentProcessor(PaymentGateway())
    processor.add_observer(ConsoleObserver())
    result = processor.charge(Order("order-1", 500, "card-4242"))
    print("charged order-1, transaction " + result.transaction_id)
    try:
        processor.charge(Order("order-2", 700, "card-0000"))
    except Exception as err:
        print("order-2 failed: " + str(err))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
// GOOD: the processor only knows about an observer interface, not a vendor
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

class PaymentEvent {
    std::string orderId_;
    int amount_;
    long long durationMs_;
    std::string error_;

public:
    PaymentEvent(std::string orderId, int amount, long long durationMs)
        : orderId_(std::move(orderId)), amount_(amount), durationMs_(durationMs) {}
    PaymentEvent(std::string orderId, std::string error)
        : orderId_(std::move(orderId)), amount_(0), durationMs_(0), error_(std::move(error)) {}
    const std::string& orderId() const { return orderId_; }
    int amount() const { return amount_; }
    long long durationMs() const { return durationMs_; }
    const std::string& error() const { return error_; }
};

class PaymentObserver {
public:
    virtual ~PaymentObserver() = default;
    virtual void onSuccess(const PaymentEvent&) {}
    virtual void onFailure(const PaymentEvent&) {}
    virtual void onRetry(const PaymentEvent&) {}
};

class ChargeResult {
    std::string transactionId_;

public:
    explicit ChargeResult(std::string transactionId) : transactionId_(std::move(transactionId)) {}
    const std::string& transactionId() const { return transactionId_; }
};

class Order {
    std::string id_;
    int amount_;
    std::string card_;

public:
    Order(std::string id, int amount, std::string card)
        : id_(std::move(id)), amount_(amount), card_(std::move(card)) {}
    const std::string& id() const { return id_; }
    int amount() const { return amount_; }
    const std::string& card() const { return card_; }
};

class PaymentGateway {
public:
    ChargeResult charge(int amount, const std::string& card) {
        if (card == "card-0000") {
            throw std::runtime_error("card declined");
        }
        return ChargeResult("txn-" + std::to_string(amount));
    }
};

class PaymentProcessor {
    PaymentGateway& gateway;
    std::vector<std::shared_ptr<PaymentObserver>> observers;

public:
    explicit PaymentProcessor(PaymentGateway& gateway) : gateway(gateway) {}

    void addObserver(std::shared_ptr<PaymentObserver> observer) {
        observers.push_back(std::move(observer));
    }

    ChargeResult charge(const Order& order) {
        auto startedAt = std::chrono::steady_clock::now();
        try {
            ChargeResult result = gateway.charge(order.amount(), order.card());
            auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(
                std::chrono::steady_clock::now() - startedAt).count();
            PaymentEvent event(order.id(), order.amount(), duration);
            for (const auto& observer : observers) {
                observer->onSuccess(event);
            }
            return result;
        } catch (const std::exception& err) {
            PaymentEvent event(order.id(), std::string(err.what()));
            for (const auto& observer : observers) {
                observer->onFailure(event);
            }
            throw;
        }
    }
};

class ConsoleObserver : public PaymentObserver {
public:
    void onSuccess(const PaymentEvent& event) override {
        std::cout << "observer saw success for " << event.orderId() << ", amount " << event.amount() << std::endl;
    }
    void onFailure(const PaymentEvent& event) override {
        std::cout << "observer saw failure for " << event.orderId() << ", error " << event.error() << std::endl;
    }
};

int main() {
    PaymentGateway gateway;
    PaymentProcessor processor(gateway);
    processor.addObserver(std::make_shared<ConsoleObserver>());
    ChargeResult result = processor.charge(Order("order-1", 500, "card-4242"));
    std::cout << "charged order-1, transaction " << result.transactionId() << std::endl;
    try {
        processor.charge(Order("order-2", 700, "card-0000"));
    } catch (const std::exception& err) {
        std::cout << "order-2 failed: " << err.what() << std::endl;
    }
    return 0;
}
```

**javascript**

```javascript
// GOOD: the processor only knows about an observer interface, not a vendor
class PaymentProcessor {
  constructor(gateway) {
    this.gateway = gateway;
    this.observers = [];
  }

  addObserver(observer) {
    this.observers.push(observer);
  }

  notify(hookName, event) {
    for (const observer of this.observers) {
      if (typeof observer[hookName] === 'function') {
        observer[hookName](event);
      }
    }
  }

  charge(order) {
    const startedAt = Date.now();
    try {
      const result = this.gateway.charge(order.amount, order.card);
      this.notify('onSuccess', {
        orderId: order.id,
        amount: order.amount,
        durationMs: Date.now() - startedAt
      });
      return result;
    } catch (err) {
      this.notify('onFailure', { orderId: order.id, error: err, retryable: err.retryable });
      throw err;
    }
  }
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessor processor = new PaymentProcessor(new PaymentGateway());
        processor.AddObserver(new ConsoleObserver());
        ChargeResult result = processor.Charge(new Order("order-1", 500, "card-4242"));
        Console.WriteLine("charged order-1, transaction " + result.TransactionId);
        try
        {
            processor.Charge(new Order("order-2", 700, "card-0000"));
        }
        catch (Exception err)
        {
            Console.WriteLine("order-2 failed: " + err.Message);
        }
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;
    private readonly List<PaymentObserver> observers = new List<PaymentObserver>();

    public PaymentProcessor(PaymentGateway gateway)
    {
        this.gateway = gateway;
    }

    public void AddObserver(PaymentObserver observer)
    {
        observers.Add(observer);
    }

    public ChargeResult Charge(Order order)
    {
        Stopwatch stopwatch = Stopwatch.StartNew();
        try
        {
            ChargeResult result = gateway.Charge(order.Amount, order.Card);
            long duration = stopwatch.ElapsedMilliseconds;
            PaymentEvent paymentEvent = new PaymentEvent(order.Id, order.Amount, duration);
            foreach (PaymentObserver observer in observers)
            {
                observer.OnSuccess(paymentEvent);
            }
            return result;
        }
        catch (Exception err)
        {
            PaymentEvent paymentEvent = new PaymentEvent(order.Id, err);
            foreach (PaymentObserver observer in observers)
            {
                observer.OnFailure(paymentEvent);
            }
            throw;
        }
    }
}

abstract class PaymentObserver
{
    public virtual void OnSuccess(PaymentEvent paymentEvent) { }
    public virtual void OnFailure(PaymentEvent paymentEvent) { }
    public virtual void OnRetry(PaymentEvent paymentEvent) { }
}

class ConsoleObserver : PaymentObserver
{
    public override void OnSuccess(PaymentEvent paymentEvent)
    {
        Console.WriteLine("observer saw success for " + paymentEvent.OrderId + ", amount " + paymentEvent.Amount);
    }

    public override void OnFailure(PaymentEvent paymentEvent)
    {
        Console.WriteLine("observer saw failure for " + paymentEvent.OrderId + ", error " + paymentEvent.Error);
    }
}

class PaymentEvent
{
    public string OrderId { get; private set; }
    public int Amount { get; private set; }
    public long DurationMs { get; private set; }
    public string Error { get; private set; }

    public PaymentEvent(string orderId, int amount, long durationMs)
    {
        OrderId = orderId;
        Amount = amount;
        DurationMs = durationMs;
        Error = null;
    }

    public PaymentEvent(string orderId, Exception error)
    {
        OrderId = orderId;
        Amount = 0;
        DurationMs = 0;
        Error = error.Message;
    }
}

class PaymentGateway
{
    public ChargeResult Charge(int amount, string card)
    {
        if (card == "card-0000")
        {
            throw new InvalidOperationException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order
{
    public string Id { get; private set; }
    public int Amount { get; private set; }
    public string Card { get; private set; }

    public Order(string id, int amount, string card)
    {
        Id = id;
        Amount = amount;
        Card = card;
    }
}

class ChargeResult
{
    public string TransactionId { get; private set; }

    public ChargeResult(string transactionId)
    {
        TransactionId = transactionId;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type PaymentEvent struct {
	OrderID    string
	Amount     int
	DurationMs int64
	Err        error
}

type PaymentObserver interface {
	OnSuccess(event PaymentEvent)
	OnFailure(event PaymentEvent)
	OnRetry(event PaymentEvent)
}

type BaseObserver struct{}

func (BaseObserver) OnSuccess(event PaymentEvent) {}
func (BaseObserver) OnFailure(event PaymentEvent) {}
func (BaseObserver) OnRetry(event PaymentEvent)   {}

type Order struct {
	ID     string
	Amount int
	Card   string
}

type ChargeResult struct {
	TransactionID string
}

type PaymentGateway struct{}

func (g *PaymentGateway) Charge(amount int, card string) (ChargeResult, error) {
	if card == "card-0000" {
		return ChargeResult{}, errors.New("card declined")
	}
	return ChargeResult{TransactionID: fmt.Sprintf("txn-%d", amount)}, nil
}

type PaymentProcessor struct {
	gateway   *PaymentGateway
	observers []PaymentObserver
}

func NewPaymentProcessor(gateway *PaymentGateway) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway}
}

func (p *PaymentProcessor) AddObserver(observer PaymentObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PaymentProcessor) Charge(order Order) (ChargeResult, error) {
	startedAt := time.Now()
	result, err := p.gateway.Charge(order.Amount, order.Card)
	if err != nil {
		event := PaymentEvent{OrderID: order.ID, Err: err}
		for _, observer := range p.observers {
			observer.OnFailure(event)
		}
		return ChargeResult{}, err
	}
	duration := time.Since(startedAt).Milliseconds()
	event := PaymentEvent{OrderID: order.ID, Amount: order.Amount, DurationMs: duration}
	for _, observer := range p.observers {
		observer.OnSuccess(event)
	}
	return result, nil
}

type ConsoleObserver struct {
	BaseObserver
}

func (ConsoleObserver) OnSuccess(event PaymentEvent) {
	fmt.Printf("observer saw success for %s, amount %d\n", event.OrderID, event.Amount)
}

func (ConsoleObserver) OnFailure(event PaymentEvent) {
	fmt.Printf("observer saw failure for %s, error %s\n", event.OrderID, event.Err.Error())
}

func main() {
	processor := NewPaymentProcessor(&PaymentGateway{})
	processor.AddObserver(ConsoleObserver{})
	result, _ := processor.Charge(Order{ID: "order-1", Amount: 500, Card: "card-4242"})
	fmt.Println("charged order-1, transaction " + result.TransactionID)
	if _, err := processor.Charge(Order{ID: "order-2", Amount: 700, Card: "card-0000"}); err != nil {
		fmt.Println("order-2 failed: " + err.Error())
	}
}
```

Notice that the word metrics never appears inside PaymentProcessor. It only knows that certain things happened.

## 5. Attaching Multiple Observers to the Same Hooks

The whole point of a hook is that more than one thing can listen to it at once.

A metrics collector and a logger can both attach to the same processor, and neither has to know the other exists.

#### Registering two observers

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PaymentGateway gateway = new PaymentGateway();
        StatsClient statsClient = new StatsClient();
        Logger logger = new Logger();

        PaymentProcessor processor = new PaymentProcessor(gateway);

        PaymentObserver metricsCollector = new PaymentObserver() {
            public void onSuccess(PaymentEvent event) {
                statsClient.increment("payment.success");
                statsClient.timing("payment.duration", event.getDurationMs());
            }
            public void onFailure(PaymentEvent event) {
                statsClient.increment("payment.failure");
            }
        };

        PaymentObserver auditLogger = new PaymentObserver() {
            public void onSuccess(PaymentEvent event) {
                logger.info("payment charged, orderId=" + event.getOrderId());
            }
            public void onFailure(PaymentEvent event) {
                logger.error("payment failed, orderId=" + event.getOrderId());
            }
        };

        processor.addObserver(metricsCollector);
        processor.addObserver(auditLogger);

        ChargeResult result = processor.charge(new Order("order-1", 500, "card-4242"));
        System.out.println("charged order-1, transaction " + result.getTransactionId());
        try {
            processor.charge(new Order("order-2", 700, "card-0000"));
        } catch (RuntimeException err) {
            System.out.println("order-2 failed: " + err.getMessage());
        }
    }
}

class StatsClient {
    void increment(String metric) {
        System.out.println("stats increment " + metric);
    }

    void timing(String metric, long durationMs) {
        System.out.println("stats timing " + metric);
    }
}

class Logger {
    void info(String message) {
        System.out.println("INFO " + message);
    }

    void error(String message) {
        System.out.println("ERROR " + message);
    }
}

class PaymentProcessor {
    private final PaymentGateway gateway;
    private final List<PaymentObserver> observers = new ArrayList<>();

    public PaymentProcessor(PaymentGateway gateway) {
        this.gateway = gateway;
    }

    public void addObserver(PaymentObserver observer) {
        observers.add(observer);
    }

    public ChargeResult charge(Order order) {
        long startedAt = System.currentTimeMillis();
        try {
            ChargeResult result = gateway.charge(order.getAmount(), order.getCard());
            long duration = System.currentTimeMillis() - startedAt;
            PaymentEvent event = new PaymentEvent(order.getId(), order.getAmount(), duration);
            for (PaymentObserver observer : observers) {
                observer.onSuccess(event);
            }
            return result;
        } catch (RuntimeException err) {
            PaymentEvent event = new PaymentEvent(order.getId(), err);
            for (PaymentObserver observer : observers) {
                observer.onFailure(event);
            }
            throw err;
        }
    }
}

interface PaymentObserver {
    default void onSuccess(PaymentEvent event) {}
    default void onFailure(PaymentEvent event) {}
    default void onRetry(PaymentEvent event) {}
}

class PaymentEvent {
    private final String orderId;
    private final int amount;
    private final long durationMs;
    private final String error;

    PaymentEvent(String orderId, int amount, long durationMs) {
        this.orderId = orderId;
        this.amount = amount;
        this.durationMs = durationMs;
        this.error = null;
    }

    PaymentEvent(String orderId, RuntimeException error) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.error = error.getMessage();
    }

    String getOrderId() { return orderId; }
    int getAmount() { return amount; }
    long getDurationMs() { return durationMs; }
    String getError() { return error; }
}

class PaymentGateway {
    ChargeResult charge(int amount, String card) {
        if (card.equals("card-0000")) {
            throw new IllegalStateException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order {
    private final String id;
    private final int amount;
    private final String card;

    Order(String id, int amount, String card) {
        this.id = id;
        this.amount = amount;
        this.card = card;
    }

    String getId() { return id; }
    int getAmount() { return amount; }
    String getCard() { return card; }
}

class ChargeResult {
    private final String transactionId;

    ChargeResult(String transactionId) {
        this.transactionId = transactionId;
    }

    String getTransactionId() { return transactionId; }
}
```

**python**

```python
import time


class PaymentProcessor:
    def __init__(self, gateway):
        self.gateway = gateway
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def notify(self, hook_name, event):
        for observer in self.observers:
            method = getattr(observer, hook_name, None)
            if callable(method):
                method(event)

    def charge(self, order):
        started_at = time.time()
        try:
            result = self.gateway.charge(order.amount, order.card)
            self.notify("on_success", {
                "order_id": order.id,
                "amount": order.amount,
                "duration_ms": (time.time() - started_at) * 1000
            })
            return result
        except Exception as err:
            self.notify("on_failure", {"order_id": order.id, "error": err})
            raise


class StatsClient:
    def increment(self, metric):
        print("stats increment " + metric)

    def timing(self, metric, duration_ms):
        print("stats timing " + metric)


class Logger:
    def info(self, message):
        print("INFO " + message)

    def error(self, message):
        print("ERROR " + message)


class PaymentGateway:
    def charge(self, amount, card):
        if card == "card-0000":
            raise RuntimeError("card declined")
        return ChargeResult("txn-" + str(amount))


class Order:
    def __init__(self, id, amount, card):
        self.id = id
        self.amount = amount
        self.card = card


class ChargeResult:
    def __init__(self, transaction_id):
        self.transaction_id = transaction_id


stats_client = StatsClient()
logger = Logger()
gateway = PaymentGateway()


class MetricsCollector:
    def on_success(self, event):
        stats_client.increment("payment.success")
        stats_client.timing("payment.duration", event["duration_ms"])

    def on_failure(self, event):
        stats_client.increment("payment.failure")


class AuditLogger:
    def on_success(self, event):
        logger.info("payment charged, orderId=" + event["order_id"])

    def on_failure(self, event):
        logger.error("payment failed, orderId=" + event["order_id"])


def main():
    processor = PaymentProcessor(gateway)
    processor.add_observer(MetricsCollector())
    processor.add_observer(AuditLogger())

    result = processor.charge(Order("order-1", 500, "card-4242"))
    print("charged order-1, transaction " + result.transaction_id)
    try:
        processor.charge(Order("order-2", 700, "card-0000"))
    except Exception as err:
        print("order-2 failed: " + str(err))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

class PaymentEvent {
    std::string orderId_;
    int amount_;
    long long durationMs_;
    std::string error_;

public:
    PaymentEvent(std::string orderId, int amount, long long durationMs)
        : orderId_(std::move(orderId)), amount_(amount), durationMs_(durationMs) {}
    PaymentEvent(std::string orderId, std::string error)
        : orderId_(std::move(orderId)), amount_(0), durationMs_(0), error_(std::move(error)) {}
    const std::string& orderId() const { return orderId_; }
    int amount() const { return amount_; }
    long long durationMs() const { return durationMs_; }
    const std::string& error() const { return error_; }
};

class PaymentObserver {
public:
    virtual ~PaymentObserver() = default;
    virtual void onSuccess(const PaymentEvent&) {}
    virtual void onFailure(const PaymentEvent&) {}
    virtual void onRetry(const PaymentEvent&) {}
};

class ChargeResult {
    std::string transactionId_;

public:
    explicit ChargeResult(std::string transactionId) : transactionId_(std::move(transactionId)) {}
    const std::string& transactionId() const { return transactionId_; }
};

class Order {
    std::string id_;
    int amount_;
    std::string card_;

public:
    Order(std::string id, int amount, std::string card)
        : id_(std::move(id)), amount_(amount), card_(std::move(card)) {}
    const std::string& id() const { return id_; }
    int amount() const { return amount_; }
    const std::string& card() const { return card_; }
};

class PaymentGateway {
public:
    ChargeResult charge(int amount, const std::string& card) {
        if (card == "card-0000") {
            throw std::runtime_error("card declined");
        }
        return ChargeResult("txn-" + std::to_string(amount));
    }
};

class PaymentProcessor {
    PaymentGateway& gateway;
    std::vector<std::shared_ptr<PaymentObserver>> observers;

public:
    explicit PaymentProcessor(PaymentGateway& gateway) : gateway(gateway) {}

    void addObserver(std::shared_ptr<PaymentObserver> observer) {
        observers.push_back(std::move(observer));
    }

    ChargeResult charge(const Order& order) {
        auto startedAt = std::chrono::steady_clock::now();
        try {
            ChargeResult result = gateway.charge(order.amount(), order.card());
            auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(
                std::chrono::steady_clock::now() - startedAt).count();
            PaymentEvent event(order.id(), order.amount(), duration);
            for (const auto& observer : observers) {
                observer->onSuccess(event);
            }
            return result;
        } catch (const std::exception& err) {
            PaymentEvent event(order.id(), std::string(err.what()));
            for (const auto& observer : observers) {
                observer->onFailure(event);
            }
            throw;
        }
    }
};

class StatsClient {
public:
    void increment(const std::string& metric) {
        std::cout << "stats increment " << metric << std::endl;
    }
    void timing(const std::string& metric, long long) {
        std::cout << "stats timing " << metric << std::endl;
    }
};

class Logger {
public:
    void info(const std::string& message) {
        std::cout << "INFO " << message << std::endl;
    }
    void error(const std::string& message) {
        std::cout << "ERROR " << message << std::endl;
    }
};

class MetricsCollector : public PaymentObserver {
    StatsClient& statsClient;
public:
    explicit MetricsCollector(StatsClient& statsClient) : statsClient(statsClient) {}
    void onSuccess(const PaymentEvent& event) override {
        statsClient.increment("payment.success");
        statsClient.timing("payment.duration", event.durationMs());
    }
    void onFailure(const PaymentEvent&) override {
        statsClient.increment("payment.failure");
    }
};

class AuditLogger : public PaymentObserver {
    Logger& logger;
public:
    explicit AuditLogger(Logger& logger) : logger(logger) {}
    void onSuccess(const PaymentEvent& event) override {
        logger.info("payment charged, orderId=" + event.orderId());
    }
    void onFailure(const PaymentEvent& event) override {
        logger.error("payment failed, orderId=" + event.orderId());
    }
};

int main() {
    PaymentGateway gateway;
    StatsClient statsClient;
    Logger logger;

    PaymentProcessor processor(gateway);
    processor.addObserver(std::make_shared<MetricsCollector>(statsClient));
    processor.addObserver(std::make_shared<AuditLogger>(logger));

    ChargeResult result = processor.charge(Order("order-1", 500, "card-4242"));
    std::cout << "charged order-1, transaction " << result.transactionId() << std::endl;
    try {
        processor.charge(Order("order-2", 700, "card-0000"));
    } catch (const std::exception& err) {
        std::cout << "order-2 failed: " << err.what() << std::endl;
    }
    return 0;
}
```

**javascript**

```javascript
const processor = new PaymentProcessor(gateway);

const metricsCollector = {
  onSuccess(event) { statsClient.increment('payment.success'); statsClient.timing('payment.duration', event.durationMs); },
  onFailure(event) { statsClient.increment('payment.failure'); }
};

const auditLogger = {
  onSuccess(event) { logger.info('payment charged', { orderId: event.orderId }); },
  onFailure(event) { logger.error('payment failed', { orderId: event.orderId, error: event.error.message }); }
};

processor.addObserver(metricsCollector);
processor.addObserver(auditLogger);
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentGateway gateway = new PaymentGateway();
        StatsClient statsClient = new StatsClient();
        Logger logger = new Logger();

        PaymentProcessor processor = new PaymentProcessor(gateway);
        processor.AddObserver(new MetricsCollector(statsClient));
        processor.AddObserver(new AuditLogger(logger));

        ChargeResult result = processor.Charge(new Order("order-1", 500, "card-4242"));
        Console.WriteLine("charged order-1, transaction " + result.TransactionId);
        try
        {
            processor.Charge(new Order("order-2", 700, "card-0000"));
        }
        catch (Exception err)
        {
            Console.WriteLine("order-2 failed: " + err.Message);
        }
    }
}

class MetricsCollector : PaymentObserver
{
    private readonly StatsClient statsClient;

    public MetricsCollector(StatsClient statsClient)
    {
        this.statsClient = statsClient;
    }

    public override void OnSuccess(PaymentEvent paymentEvent)
    {
        statsClient.Increment("payment.success");
        statsClient.Timing("payment.duration", paymentEvent.DurationMs);
    }

    public override void OnFailure(PaymentEvent paymentEvent)
    {
        statsClient.Increment("payment.failure");
    }
}

class AuditLogger : PaymentObserver
{
    private readonly Logger logger;

    public AuditLogger(Logger logger)
    {
        this.logger = logger;
    }

    public override void OnSuccess(PaymentEvent paymentEvent)
    {
        logger.Info("payment charged, orderId=" + paymentEvent.OrderId);
    }

    public override void OnFailure(PaymentEvent paymentEvent)
    {
        logger.Error("payment failed, orderId=" + paymentEvent.OrderId);
    }
}

class StatsClient
{
    public void Increment(string metric)
    {
        Console.WriteLine("stats increment " + metric);
    }

    public void Timing(string metric, long durationMs)
    {
        Console.WriteLine("stats timing " + metric);
    }
}

class Logger
{
    public void Info(string message)
    {
        Console.WriteLine("INFO " + message);
    }

    public void Error(string message)
    {
        Console.WriteLine("ERROR " + message);
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;
    private readonly List<PaymentObserver> observers = new List<PaymentObserver>();

    public PaymentProcessor(PaymentGateway gateway)
    {
        this.gateway = gateway;
    }

    public void AddObserver(PaymentObserver observer)
    {
        observers.Add(observer);
    }

    public ChargeResult Charge(Order order)
    {
        Stopwatch stopwatch = Stopwatch.StartNew();
        try
        {
            ChargeResult result = gateway.Charge(order.Amount, order.Card);
            long duration = stopwatch.ElapsedMilliseconds;
            PaymentEvent paymentEvent = new PaymentEvent(order.Id, order.Amount, duration);
            foreach (PaymentObserver observer in observers)
            {
                observer.OnSuccess(paymentEvent);
            }
            return result;
        }
        catch (Exception err)
        {
            PaymentEvent paymentEvent = new PaymentEvent(order.Id, err);
            foreach (PaymentObserver observer in observers)
            {
                observer.OnFailure(paymentEvent);
            }
            throw;
        }
    }
}

abstract class PaymentObserver
{
    public virtual void OnSuccess(PaymentEvent paymentEvent) { }
    public virtual void OnFailure(PaymentEvent paymentEvent) { }
    public virtual void OnRetry(PaymentEvent paymentEvent) { }
}

class PaymentEvent
{
    public string OrderId { get; private set; }
    public int Amount { get; private set; }
    public long DurationMs { get; private set; }
    public string Error { get; private set; }

    public PaymentEvent(string orderId, int amount, long durationMs)
    {
        OrderId = orderId;
        Amount = amount;
        DurationMs = durationMs;
        Error = null;
    }

    public PaymentEvent(string orderId, Exception error)
    {
        OrderId = orderId;
        Amount = 0;
        DurationMs = 0;
        Error = error.Message;
    }
}

class PaymentGateway
{
    public ChargeResult Charge(int amount, string card)
    {
        if (card == "card-0000")
        {
            throw new InvalidOperationException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order
{
    public string Id { get; private set; }
    public int Amount { get; private set; }
    public string Card { get; private set; }

    public Order(string id, int amount, string card)
    {
        Id = id;
        Amount = amount;
        Card = card;
    }
}

class ChargeResult
{
    public string TransactionId { get; private set; }

    public ChargeResult(string transactionId)
    {
        TransactionId = transactionId;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type PaymentEvent struct {
	OrderID    string
	Amount     int
	DurationMs int64
	Err        error
}

type PaymentObserver interface {
	OnSuccess(event PaymentEvent)
	OnFailure(event PaymentEvent)
	OnRetry(event PaymentEvent)
}

type BaseObserver struct{}

func (BaseObserver) OnSuccess(event PaymentEvent) {}
func (BaseObserver) OnFailure(event PaymentEvent) {}
func (BaseObserver) OnRetry(event PaymentEvent)   {}

type Order struct {
	ID     string
	Amount int
	Card   string
}

type ChargeResult struct {
	TransactionID string
}

type PaymentGateway struct{}

func (g *PaymentGateway) Charge(amount int, card string) (ChargeResult, error) {
	if card == "card-0000" {
		return ChargeResult{}, errors.New("card declined")
	}
	return ChargeResult{TransactionID: fmt.Sprintf("txn-%d", amount)}, nil
}

type PaymentProcessor struct {
	gateway   *PaymentGateway
	observers []PaymentObserver
}

func NewPaymentProcessor(gateway *PaymentGateway) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway}
}

func (p *PaymentProcessor) AddObserver(observer PaymentObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PaymentProcessor) Charge(order Order) (ChargeResult, error) {
	startedAt := time.Now()
	result, err := p.gateway.Charge(order.Amount, order.Card)
	if err != nil {
		event := PaymentEvent{OrderID: order.ID, Err: err}
		for _, observer := range p.observers {
			observer.OnFailure(event)
		}
		return ChargeResult{}, err
	}
	duration := time.Since(startedAt).Milliseconds()
	event := PaymentEvent{OrderID: order.ID, Amount: order.Amount, DurationMs: duration}
	for _, observer := range p.observers {
		observer.OnSuccess(event)
	}
	return result, nil
}

type StatsClient struct{}

func (s *StatsClient) Increment(metric string) {
	fmt.Println("stats increment " + metric)
}

func (s *StatsClient) Timing(metric string, durationMs int64) {
	fmt.Println("stats timing " + metric)
}

type Logger struct{}

func (l *Logger) Info(message string) {
	fmt.Println("INFO " + message)
}

func (l *Logger) Error(message string) {
	fmt.Println("ERROR " + message)
}

type MetricsCollector struct {
	BaseObserver
	statsClient *StatsClient
}

func (m MetricsCollector) OnSuccess(event PaymentEvent) {
	m.statsClient.Increment("payment.success")
	m.statsClient.Timing("payment.duration", event.DurationMs)
}

func (m MetricsCollector) OnFailure(event PaymentEvent) {
	m.statsClient.Increment("payment.failure")
}

type AuditLogger struct {
	BaseObserver
	logger *Logger
}

func (a AuditLogger) OnSuccess(event PaymentEvent) {
	a.logger.Info("payment charged, orderId=" + event.OrderID)
}

func (a AuditLogger) OnFailure(event PaymentEvent) {
	a.logger.Error("payment failed, orderId=" + event.OrderID)
}

func main() {
	gateway := &PaymentGateway{}
	statsClient := &StatsClient{}
	logger := &Logger{}

	processor := NewPaymentProcessor(gateway)
	processor.AddObserver(MetricsCollector{statsClient: statsClient})
	processor.AddObserver(AuditLogger{logger: logger})

	result, _ := processor.Charge(Order{ID: "order-1", Amount: 500, Card: "card-4242"})
	fmt.Println("charged order-1, transaction " + result.TransactionID)
	if _, err := processor.Charge(Order{ID: "order-2", Amount: 700, Card: "card-0000"}); err != nil {
		fmt.Println("order-2 failed: " + err.Error())
	}
}
```

If a third observer, say a fraud alert system, needs to watch the same events later, it attaches the same way. PaymentProcessor never changes.

This is the exact benefit that hardcoded monitoring calls could never offer, growth in observers costs nothing to the class being observed.

## 6. How Events Flow From Class to Observers

The diagram below shows the shape of this design: a core class emits its hooks, and any number of independent observers, like a metrics collector and a logger, attach to the same stream of events.

![Payment processor emitting onSuccess, onFailure, and onRetry hooks to a hook registry, which forwards events to a metrics collector, a logger, and a fraud alert observer](../images/monitoring-hooks/1783495735331-104276920.png)

The processor sits on the left, unaware of how many observers exist or what they do with the events it emits.

Every arrow on the right is optional, removing an observer never requires touching the processor.

## 7. A Worked Payment Processing Example With Retries

Real payment processors often retry a charge when the gateway reports a transient error, and that retry itself is worth observing.

Watching retries specifically often surfaces a flaky downstream dependency long before it turns into a real outage.

![Charge attempt flow showing a retryable gateway error firing onRetry and looping back, versus a terminal result firing onSuccess or onFailure](../images/monitoring-hooks/1783512303759-7645862.png)

#### Adding the onRetry hook

The processor below retries up to three times on a retryable error, firing onRetry before each additional attempt, then onSuccess or onFailure at the end.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StatsClient statsClient = new StatsClient();

        PaymentProcessor processor = new PaymentProcessor(new FlakyGateway(1), 3);
        processor.addObserver(new MetricsCollector(statsClient));
        ChargeResult result = processor.charge(new Order("order-1", 500, "card-4242"));
        System.out.println("charged order-1, transaction " + result.getTransactionId());

        PaymentProcessor downProcessor = new PaymentProcessor(new FlakyGateway(5), 3);
        downProcessor.addObserver(new MetricsCollector(statsClient));
        try {
            downProcessor.charge(new Order("order-2", 700, "card-4242"));
        } catch (RetryableException err) {
            System.out.println("order-2 failed after 3 attempts: " + err.getMessage());
        }
    }
}

class PaymentProcessor {
    private final PaymentGateway gateway;
    private final int maxAttempts;
    private final List<PaymentObserver> observers = new ArrayList<>();

    public PaymentProcessor(PaymentGateway gateway, int maxAttempts) {
        this.gateway = gateway;
        this.maxAttempts = maxAttempts;
    }

    public void addObserver(PaymentObserver observer) { observers.add(observer); }

    public ChargeResult charge(Order order) {
        int attempt = 1;
        long startedAt = System.currentTimeMillis();
        while (true) {
            try {
                ChargeResult result = gateway.charge(order.getAmount(), order.getCard());
                long duration = System.currentTimeMillis() - startedAt;
                PaymentEvent event = new PaymentEvent(order.getId(), order.getAmount(), duration, attempt);
                for (PaymentObserver observer : observers) observer.onSuccess(event);
                return result;
            } catch (RetryableException err) {
                if (attempt < maxAttempts) {
                    PaymentEvent event = new PaymentEvent(order.getId(), attempt, attempt * 200L);
                    for (PaymentObserver observer : observers) observer.onRetry(event);
                    attempt++;
                    continue;
                }
                PaymentEvent event = new PaymentEvent(order.getId(), err, attempt);
                for (PaymentObserver observer : observers) observer.onFailure(event);
                throw err;
            }
        }
    }
}

class MetricsCollector implements PaymentObserver {
    private final StatsClient statsClient;
    public MetricsCollector(StatsClient statsClient) { this.statsClient = statsClient; }
    public void onSuccess(PaymentEvent event) {
        statsClient.increment("payment.success");
        statsClient.timing("payment.duration", event.getDurationMs());
    }
    public void onFailure(PaymentEvent event) { statsClient.increment("payment.failure"); }
    public void onRetry(PaymentEvent event) { statsClient.increment("payment.retry"); }
}

interface PaymentObserver {
    default void onSuccess(PaymentEvent event) {}
    default void onFailure(PaymentEvent event) {}
    default void onRetry(PaymentEvent event) {}
}

class PaymentEvent {
    private final String orderId;
    private final int amount;
    private final long durationMs;
    private final int attempt;
    private final long delayMs;
    private final String error;

    PaymentEvent(String orderId, int amount, long durationMs, int attempt) {
        this.orderId = orderId;
        this.amount = amount;
        this.durationMs = durationMs;
        this.attempt = attempt;
        this.delayMs = 0;
        this.error = null;
    }

    PaymentEvent(String orderId, int attempt, long delayMs) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.attempt = attempt;
        this.delayMs = delayMs;
        this.error = null;
    }

    PaymentEvent(String orderId, RuntimeException error, int attempt) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.attempt = attempt;
        this.delayMs = 0;
        this.error = error.getMessage();
    }

    String getOrderId() { return orderId; }
    int getAmount() { return amount; }
    long getDurationMs() { return durationMs; }
    int getAttempt() { return attempt; }
    long getDelayMs() { return delayMs; }
    String getError() { return error; }
}

class RetryableException extends RuntimeException {
    RetryableException(String message) {
        super(message);
    }
}

interface PaymentGateway {
    ChargeResult charge(int amount, String card);
}

class FlakyGateway implements PaymentGateway {
    private int failuresLeft;

    FlakyGateway(int failuresLeft) {
        this.failuresLeft = failuresLeft;
    }

    public ChargeResult charge(int amount, String card) {
        if (failuresLeft > 0) {
            failuresLeft--;
            throw new RetryableException("gateway timeout");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class StatsClient {
    void increment(String metric) {
        System.out.println("stats increment " + metric);
    }

    void timing(String metric, long durationMs) {
        System.out.println("stats timing " + metric);
    }
}

class Order {
    private final String id;
    private final int amount;
    private final String card;

    Order(String id, int amount, String card) {
        this.id = id;
        this.amount = amount;
        this.card = card;
    }

    String getId() { return id; }
    int getAmount() { return amount; }
    String getCard() { return card; }
}

class ChargeResult {
    private final String transactionId;

    ChargeResult(String transactionId) {
        this.transactionId = transactionId;
    }

    String getTransactionId() { return transactionId; }
}
```

**python**

```python
import time


class RetryableError(Exception):
    pass


class PaymentProcessor:
    def __init__(self, gateway, max_attempts=3):
        self.gateway = gateway
        self.max_attempts = max_attempts
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def notify(self, hook_name, event):
        for observer in self.observers:
            method = getattr(observer, hook_name, None)
            if callable(method):
                method(event)

    def charge(self, order):
        attempt = 1
        started_at = time.time()
        while True:
            try:
                result = self.gateway.charge(order.amount, order.card)
                self.notify("on_success", {
                    "order_id": order.id, "amount": order.amount,
                    "duration_ms": (time.time() - started_at) * 1000, "attempt": attempt
                })
                return result
            except RetryableError as err:
                if attempt < self.max_attempts:
                    self.notify("on_retry", {"order_id": order.id, "attempt": attempt, "delay_ms": attempt * 200})
                    attempt += 1
                    continue
                self.notify("on_failure", {"order_id": order.id, "error": err, "attempt": attempt})
                raise


class MetricsCollector:
    def __init__(self, stats_client):
        self.stats_client = stats_client

    def on_success(self, event):
        self.stats_client.increment("payment.success")
        self.stats_client.timing("payment.duration", event["duration_ms"])

    def on_failure(self, event):
        self.stats_client.increment("payment.failure")

    def on_retry(self, event):
        self.stats_client.increment("payment.retry")


class FlakyGateway:
    def __init__(self, failures_left):
        self.failures_left = failures_left

    def charge(self, amount, card):
        if self.failures_left > 0:
            self.failures_left -= 1
            raise RetryableError("gateway timeout")
        return ChargeResult("txn-" + str(amount))


class StatsClient:
    def increment(self, metric):
        print("stats increment " + metric)

    def timing(self, metric, duration_ms):
        print("stats timing " + metric)


class Order:
    def __init__(self, id, amount, card):
        self.id = id
        self.amount = amount
        self.card = card


class ChargeResult:
    def __init__(self, transaction_id):
        self.transaction_id = transaction_id


def main():
    stats_client = StatsClient()

    gateway = FlakyGateway(1)
    processor = PaymentProcessor(gateway)
    processor.add_observer(MetricsCollector(stats_client))
    result = processor.charge(Order("order-1", 500, "card-4242"))
    print("charged order-1, transaction " + result.transaction_id)

    down_processor = PaymentProcessor(FlakyGateway(5), 3)
    down_processor.add_observer(MetricsCollector(stats_client))
    try:
        down_processor.charge(Order("order-2", 700, "card-4242"))
    except RetryableError as err:
        print("order-2 failed after 3 attempts: " + str(err))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

class PaymentEvent {
    std::string orderId_;
    int amount_ = 0;
    long long durationMs_ = 0;
    int attempt_ = 0;
    long long delayMs_ = 0;
    std::string error_;

public:
    PaymentEvent(std::string orderId, int amount, long long durationMs, int attempt)
        : orderId_(std::move(orderId)), amount_(amount), durationMs_(durationMs), attempt_(attempt) {}
    PaymentEvent(std::string orderId, int attempt, long delayMs)
        : orderId_(std::move(orderId)), attempt_(attempt), delayMs_(delayMs) {}
    PaymentEvent(std::string orderId, std::string error, int attempt)
        : orderId_(std::move(orderId)), attempt_(attempt), error_(std::move(error)) {}
    const std::string& orderId() const { return orderId_; }
    int amount() const { return amount_; }
    long long durationMs() const { return durationMs_; }
    int attempt() const { return attempt_; }
    long long delayMs() const { return delayMs_; }
    const std::string& error() const { return error_; }
};

class PaymentObserver {
public:
    virtual ~PaymentObserver() = default;
    virtual void onSuccess(const PaymentEvent&) {}
    virtual void onFailure(const PaymentEvent&) {}
    virtual void onRetry(const PaymentEvent&) {}
};

class RetryableException : public std::runtime_error {
public:
    explicit RetryableException(const std::string& message) : std::runtime_error(message) {}
};

class ChargeResult {
    std::string transactionId_;

public:
    explicit ChargeResult(std::string transactionId) : transactionId_(std::move(transactionId)) {}
    const std::string& transactionId() const { return transactionId_; }
};

class Order {
    std::string id_;
    int amount_;
    std::string card_;

public:
    Order(std::string id, int amount, std::string card)
        : id_(std::move(id)), amount_(amount), card_(std::move(card)) {}
    const std::string& id() const { return id_; }
    int amount() const { return amount_; }
    const std::string& card() const { return card_; }
};

class PaymentGateway {
public:
    virtual ~PaymentGateway() = default;
    virtual ChargeResult charge(int amount, const std::string& card) = 0;
};

class FlakyGateway : public PaymentGateway {
    int failuresLeft;

public:
    explicit FlakyGateway(int failuresLeft) : failuresLeft(failuresLeft) {}
    ChargeResult charge(int amount, const std::string&) override {
        if (failuresLeft > 0) {
            failuresLeft--;
            throw RetryableException("gateway timeout");
        }
        return ChargeResult("txn-" + std::to_string(amount));
    }
};

class StatsClient {
public:
    void increment(const std::string& metric) {
        std::cout << "stats increment " << metric << std::endl;
    }
    void timing(const std::string& metric, long long) {
        std::cout << "stats timing " << metric << std::endl;
    }
};

class PaymentProcessor {
    PaymentGateway& gateway;
    int maxAttempts;
    std::vector<std::shared_ptr<PaymentObserver>> observers;

public:
    PaymentProcessor(PaymentGateway& gateway, int maxAttempts)
        : gateway(gateway), maxAttempts(maxAttempts) {}

    void addObserver(std::shared_ptr<PaymentObserver> observer) {
        observers.push_back(std::move(observer));
    }

    ChargeResult charge(const Order& order) {
        int attempt = 1;
        auto startedAt = std::chrono::steady_clock::now();
        while (true) {
            try {
                ChargeResult result = gateway.charge(order.amount(), order.card());
                auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(
                    std::chrono::steady_clock::now() - startedAt).count();
                PaymentEvent event(order.id(), order.amount(), duration, attempt);
                for (const auto& observer : observers) observer->onSuccess(event);
                return result;
            } catch (const RetryableException& err) {
                if (attempt < maxAttempts) {
                    PaymentEvent event(order.id(), attempt, attempt * 200L);
                    for (const auto& observer : observers) observer->onRetry(event);
                    attempt++;
                    continue;
                }
                PaymentEvent event(order.id(), std::string(err.what()), attempt);
                for (const auto& observer : observers) observer->onFailure(event);
                throw;
            }
        }
    }
};

class MetricsCollector : public PaymentObserver {
    StatsClient& statsClient;
public:
    explicit MetricsCollector(StatsClient& statsClient) : statsClient(statsClient) {}
    void onSuccess(const PaymentEvent& event) override {
        statsClient.increment("payment.success");
        statsClient.timing("payment.duration", event.durationMs());
    }
    void onFailure(const PaymentEvent&) override { statsClient.increment("payment.failure"); }
    void onRetry(const PaymentEvent&) override { statsClient.increment("payment.retry"); }
};

int main() {
    StatsClient statsClient;

    FlakyGateway gateway(1);
    PaymentProcessor processor(gateway, 3);
    processor.addObserver(std::make_shared<MetricsCollector>(statsClient));
    ChargeResult result = processor.charge(Order("order-1", 500, "card-4242"));
    std::cout << "charged order-1, transaction " << result.transactionId() << std::endl;

    FlakyGateway downGateway(5);
    PaymentProcessor downProcessor(downGateway, 3);
    downProcessor.addObserver(std::make_shared<MetricsCollector>(statsClient));
    try {
        downProcessor.charge(Order("order-2", 700, "card-4242"));
    } catch (const RetryableException& err) {
        std::cout << "order-2 failed after 3 attempts: " << err.what() << std::endl;
    }
    return 0;
}
```

**javascript**

```javascript
class PaymentProcessor {
  constructor(gateway, maxAttempts = 3) {
    this.gateway = gateway;
    this.maxAttempts = maxAttempts;
    this.observers = [];
  }

  addObserver(observer) { this.observers.push(observer); }

  notify(hookName, event) {
    for (const observer of this.observers) {
      if (typeof observer[hookName] === 'function') observer[hookName](event);
    }
  }

  charge(order) {
    let attempt = 1;
    const startedAt = Date.now();
    while (true) {
      try {
        const result = this.gateway.charge(order.amount, order.card);
        this.notify('onSuccess', { orderId: order.id, amount: order.amount, durationMs: Date.now() - startedAt, attempt });
        return result;
      } catch (err) {
        if (err.retryable && attempt < this.maxAttempts) {
          this.notify('onRetry', { orderId: order.id, attempt, delayMs: attempt * 200 });
          attempt++;
          continue;
        }
        this.notify('onFailure', { orderId: order.id, error: err, attempt });
        throw err;
      }
    }
  }
}

// A metrics collector attached purely through the hook interface
class MetricsCollector {
  constructor(statsClient) { this.statsClient = statsClient; }
  onSuccess(event) {
    this.statsClient.increment('payment.success');
    this.statsClient.timing('payment.duration', event.durationMs);
  }
  onFailure(event) { this.statsClient.increment('payment.failure'); }
  onRetry(event) { this.statsClient.increment('payment.retry'); }
}

const processor = new PaymentProcessor(gateway);
processor.addObserver(new MetricsCollector(statsClient));
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;

public class Program
{
    public static void Main(string[] args)
    {
        StatsClient statsClient = new StatsClient();

        PaymentProcessor processor = new PaymentProcessor(new FlakyGateway(1), 3);
        processor.AddObserver(new MetricsCollector(statsClient));
        ChargeResult result = processor.Charge(new Order("order-1", 500, "card-4242"));
        Console.WriteLine("charged order-1, transaction " + result.TransactionId);

        PaymentProcessor downProcessor = new PaymentProcessor(new FlakyGateway(5), 3);
        downProcessor.AddObserver(new MetricsCollector(statsClient));
        try
        {
            downProcessor.Charge(new Order("order-2", 700, "card-4242"));
        }
        catch (RetryableException err)
        {
            Console.WriteLine("order-2 failed after 3 attempts: " + err.Message);
        }
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;
    private readonly int maxAttempts;
    private readonly List<PaymentObserver> observers = new List<PaymentObserver>();

    public PaymentProcessor(PaymentGateway gateway, int maxAttempts)
    {
        this.gateway = gateway;
        this.maxAttempts = maxAttempts;
    }

    public void AddObserver(PaymentObserver observer)
    {
        observers.Add(observer);
    }

    public ChargeResult Charge(Order order)
    {
        int attempt = 1;
        Stopwatch stopwatch = Stopwatch.StartNew();
        while (true)
        {
            try
            {
                ChargeResult result = gateway.Charge(order.Amount, order.Card);
                long duration = stopwatch.ElapsedMilliseconds;
                PaymentEvent successEvent = new PaymentEvent(order.Id, order.Amount, duration, attempt);
                foreach (PaymentObserver observer in observers) observer.OnSuccess(successEvent);
                return result;
            }
            catch (RetryableException err)
            {
                if (attempt < maxAttempts)
                {
                    PaymentEvent retryEvent = new PaymentEvent(order.Id, attempt, attempt * 200L);
                    foreach (PaymentObserver observer in observers) observer.OnRetry(retryEvent);
                    attempt++;
                    continue;
                }
                PaymentEvent failureEvent = new PaymentEvent(order.Id, err, attempt);
                foreach (PaymentObserver observer in observers) observer.OnFailure(failureEvent);
                throw;
            }
        }
    }
}

class MetricsCollector : PaymentObserver
{
    private readonly StatsClient statsClient;

    public MetricsCollector(StatsClient statsClient)
    {
        this.statsClient = statsClient;
    }

    public override void OnSuccess(PaymentEvent paymentEvent)
    {
        statsClient.Increment("payment.success");
        statsClient.Timing("payment.duration", paymentEvent.DurationMs);
    }

    public override void OnFailure(PaymentEvent paymentEvent)
    {
        statsClient.Increment("payment.failure");
    }

    public override void OnRetry(PaymentEvent paymentEvent)
    {
        statsClient.Increment("payment.retry");
    }
}

abstract class PaymentObserver
{
    public virtual void OnSuccess(PaymentEvent paymentEvent) { }
    public virtual void OnFailure(PaymentEvent paymentEvent) { }
    public virtual void OnRetry(PaymentEvent paymentEvent) { }
}

class PaymentEvent
{
    public string OrderId { get; private set; }
    public int Amount { get; private set; }
    public long DurationMs { get; private set; }
    public int Attempt { get; private set; }
    public long DelayMs { get; private set; }
    public string Error { get; private set; }

    public PaymentEvent(string orderId, int amount, long durationMs, int attempt)
    {
        OrderId = orderId;
        Amount = amount;
        DurationMs = durationMs;
        Attempt = attempt;
    }

    public PaymentEvent(string orderId, int attempt, long delayMs)
    {
        OrderId = orderId;
        Attempt = attempt;
        DelayMs = delayMs;
    }

    public PaymentEvent(string orderId, Exception error, int attempt)
    {
        OrderId = orderId;
        Attempt = attempt;
        Error = error.Message;
    }
}

class RetryableException : Exception
{
    public RetryableException(string message) : base(message)
    {
    }
}

interface PaymentGateway
{
    ChargeResult Charge(int amount, string card);
}

class FlakyGateway : PaymentGateway
{
    private int failuresLeft;

    public FlakyGateway(int failuresLeft)
    {
        this.failuresLeft = failuresLeft;
    }

    public ChargeResult Charge(int amount, string card)
    {
        if (failuresLeft > 0)
        {
            failuresLeft--;
            throw new RetryableException("gateway timeout");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class StatsClient
{
    public void Increment(string metric)
    {
        Console.WriteLine("stats increment " + metric);
    }

    public void Timing(string metric, long durationMs)
    {
        Console.WriteLine("stats timing " + metric);
    }
}

class Order
{
    public string Id { get; private set; }
    public int Amount { get; private set; }
    public string Card { get; private set; }

    public Order(string id, int amount, string card)
    {
        Id = id;
        Amount = amount;
        Card = card;
    }
}

class ChargeResult
{
    public string TransactionId { get; private set; }

    public ChargeResult(string transactionId)
    {
        TransactionId = transactionId;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type PaymentEvent struct {
	OrderID    string
	Amount     int
	DurationMs int64
	Attempt    int
	DelayMs    int64
	Err        error
}

type PaymentObserver interface {
	OnSuccess(event PaymentEvent)
	OnFailure(event PaymentEvent)
	OnRetry(event PaymentEvent)
}

type BaseObserver struct{}

func (BaseObserver) OnSuccess(event PaymentEvent) {}
func (BaseObserver) OnFailure(event PaymentEvent) {}
func (BaseObserver) OnRetry(event PaymentEvent)   {}

type RetryableError struct {
	Message string
}

func (e *RetryableError) Error() string {
	return e.Message
}

type Order struct {
	ID     string
	Amount int
	Card   string
}

type ChargeResult struct {
	TransactionID string
}

type PaymentGateway interface {
	Charge(amount int, card string) (ChargeResult, error)
}

type FlakyGateway struct {
	failuresLeft int
}

func (g *FlakyGateway) Charge(amount int, card string) (ChargeResult, error) {
	if g.failuresLeft > 0 {
		g.failuresLeft--
		return ChargeResult{}, &RetryableError{Message: "gateway timeout"}
	}
	return ChargeResult{TransactionID: fmt.Sprintf("txn-%d", amount)}, nil
}

type StatsClient struct{}

func (s *StatsClient) Increment(metric string) {
	fmt.Println("stats increment " + metric)
}

func (s *StatsClient) Timing(metric string, durationMs int64) {
	fmt.Println("stats timing " + metric)
}

type PaymentProcessor struct {
	gateway     PaymentGateway
	maxAttempts int
	observers   []PaymentObserver
}

func NewPaymentProcessor(gateway PaymentGateway, maxAttempts int) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway, maxAttempts: maxAttempts}
}

func (p *PaymentProcessor) AddObserver(observer PaymentObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PaymentProcessor) Charge(order Order) (ChargeResult, error) {
	attempt := 1
	startedAt := time.Now()
	for {
		result, err := p.gateway.Charge(order.Amount, order.Card)
		if err == nil {
			duration := time.Since(startedAt).Milliseconds()
			event := PaymentEvent{OrderID: order.ID, Amount: order.Amount, DurationMs: duration, Attempt: attempt}
			for _, observer := range p.observers {
				observer.OnSuccess(event)
			}
			return result, nil
		}
		var retryable *RetryableError
		if !errors.As(err, &retryable) {
			return ChargeResult{}, err
		}
		if attempt < p.maxAttempts {
			event := PaymentEvent{OrderID: order.ID, Attempt: attempt, DelayMs: int64(attempt) * 200}
			for _, observer := range p.observers {
				observer.OnRetry(event)
			}
			attempt++
			continue
		}
		event := PaymentEvent{OrderID: order.ID, Err: err, Attempt: attempt}
		for _, observer := range p.observers {
			observer.OnFailure(event)
		}
		return ChargeResult{}, err
	}
}

type MetricsCollector struct {
	statsClient *StatsClient
}

func (m MetricsCollector) OnSuccess(event PaymentEvent) {
	m.statsClient.Increment("payment.success")
	m.statsClient.Timing("payment.duration", event.DurationMs)
}

func (m MetricsCollector) OnFailure(event PaymentEvent) {
	m.statsClient.Increment("payment.failure")
}

func (m MetricsCollector) OnRetry(event PaymentEvent) {
	m.statsClient.Increment("payment.retry")
}

func main() {
	statsClient := &StatsClient{}

	processor := NewPaymentProcessor(&FlakyGateway{failuresLeft: 1}, 3)
	processor.AddObserver(MetricsCollector{statsClient: statsClient})
	result, _ := processor.Charge(Order{ID: "order-1", Amount: 500, Card: "card-4242"})
	fmt.Println("charged order-1, transaction " + result.TransactionID)

	downProcessor := NewPaymentProcessor(&FlakyGateway{failuresLeft: 5}, 3)
	downProcessor.AddObserver(MetricsCollector{statsClient: statsClient})
	if _, err := downProcessor.Charge(Order{ID: "order-2", Amount: 700, Card: "card-4242"}); err != nil {
		fmt.Println("order-2 failed after 3 attempts: " + err.Error())
	}
}
```

> 🧪 **Attaching a second observer later**
> 
> A month after launch, the team wants dashboards showing retry rates per gateway. They write a GatewayHealthTracker class implementing onRetry and onFailure, then call processor.addObserver(new GatewayHealthTracker()) at startup. PaymentProcessor is never touched.

That single line addition, with zero changes anywhere else, is the entire payoff of this design.

Compare that to the hardcoded version from the very first section, where the same change meant editing the processor directly.

## 8. Testing Code That Has Hooks

Hooks make the business logic easier to test, because a test can attach a small recording observer instead of a real metrics client.

No mocking framework is needed, a recording observer is just a plain object collecting what it saw.

Assertions then read naturally, checking exactly which events fired and in what order.

![Test case attaching a recording observer to the processor, capturing emitted events for direct assertions instead of mocking a metrics library](../images/monitoring-hooks/1783512305716-275601618.png)

#### A recording observer for tests

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PaymentProcessorTest test = new PaymentProcessorTest();
        test.chargeFiresOnSuccessWithCorrectOrderId();
        System.out.println("PASS chargeFiresOnSuccessWithCorrectOrderId");
    }
}

@interface Test {}

class RecordingObserver implements PaymentObserver {
    List<PaymentEvent> successEvents = new ArrayList<>();
    List<PaymentEvent> failureEvents = new ArrayList<>();

    public void onSuccess(PaymentEvent event) { successEvents.add(event); }
    public void onFailure(PaymentEvent event) { failureEvents.add(event); }
}

class PaymentProcessorTest {
    private final PaymentGateway fakeGateway = new FakeGateway();
    private final String fakeCard = "card-4242";

    @Test
    void chargeFiresOnSuccessWithCorrectOrderId() {
        RecordingObserver recorder = new RecordingObserver();
        PaymentProcessor processor = new PaymentProcessor(fakeGateway, 3);
        processor.addObserver(recorder);

        processor.charge(new Order("order-1", 500, fakeCard));

        assertEquals("order-1", recorder.successEvents.get(0).getOrderId());
        System.out.println("success events recorded: " + recorder.successEvents.size());
    }

    static void assertEquals(Object expected, Object actual) {
        if (!expected.equals(actual)) {
            throw new AssertionError("expected " + expected + " but was " + actual);
        }
    }
}

class PaymentProcessor {
    private final PaymentGateway gateway;
    private final int maxAttempts;
    private final List<PaymentObserver> observers = new ArrayList<>();

    public PaymentProcessor(PaymentGateway gateway, int maxAttempts) {
        this.gateway = gateway;
        this.maxAttempts = maxAttempts;
    }

    public void addObserver(PaymentObserver observer) { observers.add(observer); }

    public ChargeResult charge(Order order) {
        int attempt = 1;
        long startedAt = System.currentTimeMillis();
        while (true) {
            try {
                ChargeResult result = gateway.charge(order.getAmount(), order.getCard());
                long duration = System.currentTimeMillis() - startedAt;
                PaymentEvent event = new PaymentEvent(order.getId(), order.getAmount(), duration, attempt);
                for (PaymentObserver observer : observers) observer.onSuccess(event);
                return result;
            } catch (RetryableException err) {
                if (attempt < maxAttempts) {
                    PaymentEvent event = new PaymentEvent(order.getId(), attempt, attempt * 200L);
                    for (PaymentObserver observer : observers) observer.onRetry(event);
                    attempt++;
                    continue;
                }
                PaymentEvent event = new PaymentEvent(order.getId(), err, attempt);
                for (PaymentObserver observer : observers) observer.onFailure(event);
                throw err;
            }
        }
    }
}

interface PaymentObserver {
    default void onSuccess(PaymentEvent event) {}
    default void onFailure(PaymentEvent event) {}
    default void onRetry(PaymentEvent event) {}
}

class PaymentEvent {
    private final String orderId;
    private final int amount;
    private final long durationMs;
    private final int attempt;
    private final long delayMs;
    private final String error;

    PaymentEvent(String orderId, int amount, long durationMs, int attempt) {
        this.orderId = orderId;
        this.amount = amount;
        this.durationMs = durationMs;
        this.attempt = attempt;
        this.delayMs = 0;
        this.error = null;
    }

    PaymentEvent(String orderId, int attempt, long delayMs) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.attempt = attempt;
        this.delayMs = delayMs;
        this.error = null;
    }

    PaymentEvent(String orderId, RuntimeException error, int attempt) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.attempt = attempt;
        this.delayMs = 0;
        this.error = error.getMessage();
    }

    String getOrderId() { return orderId; }
    int getAmount() { return amount; }
    long getDurationMs() { return durationMs; }
    int getAttempt() { return attempt; }
    long getDelayMs() { return delayMs; }
    String getError() { return error; }
}

class RetryableException extends RuntimeException {
    RetryableException(String message) {
        super(message);
    }
}

interface PaymentGateway {
    ChargeResult charge(int amount, String card);
}

class FakeGateway implements PaymentGateway {
    public ChargeResult charge(int amount, String card) {
        return new ChargeResult("txn-" + amount);
    }
}

class Order {
    private final String id;
    private final int amount;
    private final String card;

    Order(String id, int amount, String card) {
        this.id = id;
        this.amount = amount;
        this.card = card;
    }

    String getId() { return id; }
    int getAmount() { return amount; }
    String getCard() { return card; }
}

class ChargeResult {
    private final String transactionId;

    ChargeResult(String transactionId) {
        this.transactionId = transactionId;
    }

    String getTransactionId() { return transactionId; }
}
```

**python**

```python
import time


class RetryableError(Exception):
    pass


class PaymentProcessor:
    def __init__(self, gateway, max_attempts=3):
        self.gateway = gateway
        self.max_attempts = max_attempts
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def notify(self, hook_name, event):
        for observer in self.observers:
            method = getattr(observer, hook_name, None)
            if callable(method):
                method(event)

    def charge(self, order):
        attempt = 1
        started_at = time.time()
        while True:
            try:
                result = self.gateway.charge(order.amount, order.card)
                self.notify("on_success", {
                    "order_id": order.id, "amount": order.amount,
                    "duration_ms": (time.time() - started_at) * 1000, "attempt": attempt
                })
                return result
            except RetryableError as err:
                if attempt < self.max_attempts:
                    self.notify("on_retry", {"order_id": order.id, "attempt": attempt, "delay_ms": attempt * 200})
                    attempt += 1
                    continue
                self.notify("on_failure", {"order_id": order.id, "error": err, "attempt": attempt})
                raise


class FakeGateway:
    def charge(self, amount, card):
        return ChargeResult("txn-" + str(amount))


class Order:
    def __init__(self, id, amount, card):
        self.id = id
        self.amount = amount
        self.card = card


class ChargeResult:
    def __init__(self, transaction_id):
        self.transaction_id = transaction_id


class RecordingObserver:
    def __init__(self):
        self.success_events = []
        self.failure_events = []

    def on_success(self, event):
        self.success_events.append(event)

    def on_failure(self, event):
        self.failure_events.append(event)


fake_gateway = FakeGateway()
fake_card = "card-4242"


def test_charge_fires_on_success_with_correct_order_id():
    recorder = RecordingObserver()
    processor = PaymentProcessor(fake_gateway)
    processor.add_observer(recorder)

    processor.charge(Order(id="order-1", amount=500, card=fake_card))

    assert recorder.success_events[0]["order_id"] == "order-1"
    print("success events recorded: " + str(len(recorder.success_events)))


def main():
    test_charge_fires_on_success_with_correct_order_id()
    print("PASS chargeFiresOnSuccessWithCorrectOrderId")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

class PaymentEvent {
    std::string orderId_;
    int amount_ = 0;
    long long durationMs_ = 0;
    int attempt_ = 0;
    long long delayMs_ = 0;
    std::string error_;

public:
    PaymentEvent(std::string orderId, int amount, long long durationMs, int attempt)
        : orderId_(std::move(orderId)), amount_(amount), durationMs_(durationMs), attempt_(attempt) {}
    PaymentEvent(std::string orderId, int attempt, long delayMs)
        : orderId_(std::move(orderId)), attempt_(attempt), delayMs_(delayMs) {}
    PaymentEvent(std::string orderId, std::string error, int attempt)
        : orderId_(std::move(orderId)), attempt_(attempt), error_(std::move(error)) {}
    const std::string& orderId() const { return orderId_; }
    int amount() const { return amount_; }
    long long durationMs() const { return durationMs_; }
    int attempt() const { return attempt_; }
    long long delayMs() const { return delayMs_; }
    const std::string& error() const { return error_; }
};

class PaymentObserver {
public:
    virtual ~PaymentObserver() = default;
    virtual void onSuccess(const PaymentEvent&) {}
    virtual void onFailure(const PaymentEvent&) {}
    virtual void onRetry(const PaymentEvent&) {}
};

class RetryableException : public std::runtime_error {
public:
    explicit RetryableException(const std::string& message) : std::runtime_error(message) {}
};

class ChargeResult {
    std::string transactionId_;

public:
    explicit ChargeResult(std::string transactionId) : transactionId_(std::move(transactionId)) {}
    const std::string& transactionId() const { return transactionId_; }
};

class Order {
    std::string id_;
    int amount_;
    std::string card_;

public:
    Order(std::string id, int amount, std::string card)
        : id_(std::move(id)), amount_(amount), card_(std::move(card)) {}
    const std::string& id() const { return id_; }
    int amount() const { return amount_; }
    const std::string& card() const { return card_; }
};

class PaymentGateway {
public:
    virtual ~PaymentGateway() = default;
    virtual ChargeResult charge(int amount, const std::string& card) = 0;
};

class FakeGateway : public PaymentGateway {
public:
    ChargeResult charge(int amount, const std::string&) override {
        return ChargeResult("txn-" + std::to_string(amount));
    }
};

class PaymentProcessor {
    PaymentGateway& gateway;
    int maxAttempts;
    std::vector<std::shared_ptr<PaymentObserver>> observers;

public:
    PaymentProcessor(PaymentGateway& gateway, int maxAttempts)
        : gateway(gateway), maxAttempts(maxAttempts) {}

    void addObserver(std::shared_ptr<PaymentObserver> observer) {
        observers.push_back(std::move(observer));
    }

    ChargeResult charge(const Order& order) {
        int attempt = 1;
        auto startedAt = std::chrono::steady_clock::now();
        while (true) {
            try {
                ChargeResult result = gateway.charge(order.amount(), order.card());
                auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(
                    std::chrono::steady_clock::now() - startedAt).count();
                PaymentEvent event(order.id(), order.amount(), duration, attempt);
                for (const auto& observer : observers) observer->onSuccess(event);
                return result;
            } catch (const RetryableException& err) {
                if (attempt < maxAttempts) {
                    PaymentEvent event(order.id(), attempt, attempt * 200L);
                    for (const auto& observer : observers) observer->onRetry(event);
                    attempt++;
                    continue;
                }
                PaymentEvent event(order.id(), std::string(err.what()), attempt);
                for (const auto& observer : observers) observer->onFailure(event);
                throw;
            }
        }
    }
};

class RecordingObserver : public PaymentObserver {
public:
    std::vector<PaymentEvent> successEvents;
    std::vector<PaymentEvent> failureEvents;

    void onSuccess(const PaymentEvent& event) override { successEvents.push_back(event); }
    void onFailure(const PaymentEvent& event) override { failureEvents.push_back(event); }
};

void assertEquals(const std::string& expected, const std::string& actual) {
    if (expected != actual) {
        throw std::runtime_error("expected " + expected + " but was " + actual);
    }
}

FakeGateway fakeGateway;
const std::string fakeCard = "card-4242";

void chargeFiresOnSuccessWithCorrectOrderId() {
    auto recorder = std::make_shared<RecordingObserver>();
    PaymentProcessor processor(fakeGateway, 3);
    processor.addObserver(recorder);

    processor.charge(Order("order-1", 500, fakeCard));

    assertEquals("order-1", recorder->successEvents.at(0).orderId());
    std::cout << "success events recorded: " << recorder->successEvents.size() << std::endl;
}

int main() {
    chargeFiresOnSuccessWithCorrectOrderId();
    std::cout << "PASS chargeFiresOnSuccessWithCorrectOrderId" << std::endl;
    return 0;
}
```

**javascript**

```javascript
class RecordingObserver {
  constructor() { this.events = []; }
  onSuccess(event) { this.events.push(['success', event]); }
  onFailure(event) { this.events.push(['failure', event]); }
  onRetry(event) { this.events.push(['retry', event]); }
}

test('charge fires onSuccess with the correct order id', () => {
  const recorder = new RecordingObserver();
  const processor = new PaymentProcessor(fakeGateway);
  processor.addObserver(recorder);

  processor.charge({ id: 'order-1', amount: 500, card: fakeCard });

  expect(recorder.events[0][0]).toBe('success');
  expect(recorder.events[0][1].orderId).toBe('order-1');
});
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessorTest test = new PaymentProcessorTest();
        test.ChargeFiresOnSuccessWithCorrectOrderId();
        Console.WriteLine("PASS chargeFiresOnSuccessWithCorrectOrderId");
    }
}

class TestAttribute : Attribute
{
}

class RecordingObserver : PaymentObserver
{
    public List<PaymentEvent> SuccessEvents = new List<PaymentEvent>();
    public List<PaymentEvent> FailureEvents = new List<PaymentEvent>();

    public override void OnSuccess(PaymentEvent paymentEvent) { SuccessEvents.Add(paymentEvent); }
    public override void OnFailure(PaymentEvent paymentEvent) { FailureEvents.Add(paymentEvent); }
}

class PaymentProcessorTest
{
    private readonly PaymentGateway fakeGateway = new FakeGateway();
    private readonly string fakeCard = "card-4242";

    [Test]
    public void ChargeFiresOnSuccessWithCorrectOrderId()
    {
        RecordingObserver recorder = new RecordingObserver();
        PaymentProcessor processor = new PaymentProcessor(fakeGateway, 3);
        processor.AddObserver(recorder);

        processor.Charge(new Order("order-1", 500, fakeCard));

        AssertEquals("order-1", recorder.SuccessEvents[0].OrderId);
        Console.WriteLine("success events recorded: " + recorder.SuccessEvents.Count);
    }

    private static void AssertEquals(object expected, object actual)
    {
        if (!expected.Equals(actual))
        {
            throw new Exception("expected " + expected + " but was " + actual);
        }
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;
    private readonly int maxAttempts;
    private readonly List<PaymentObserver> observers = new List<PaymentObserver>();

    public PaymentProcessor(PaymentGateway gateway, int maxAttempts)
    {
        this.gateway = gateway;
        this.maxAttempts = maxAttempts;
    }

    public void AddObserver(PaymentObserver observer)
    {
        observers.Add(observer);
    }

    public ChargeResult Charge(Order order)
    {
        int attempt = 1;
        Stopwatch stopwatch = Stopwatch.StartNew();
        while (true)
        {
            try
            {
                ChargeResult result = gateway.Charge(order.Amount, order.Card);
                long duration = stopwatch.ElapsedMilliseconds;
                PaymentEvent successEvent = new PaymentEvent(order.Id, order.Amount, duration, attempt);
                foreach (PaymentObserver observer in observers) observer.OnSuccess(successEvent);
                return result;
            }
            catch (RetryableException err)
            {
                if (attempt < maxAttempts)
                {
                    PaymentEvent retryEvent = new PaymentEvent(order.Id, attempt, attempt * 200L);
                    foreach (PaymentObserver observer in observers) observer.OnRetry(retryEvent);
                    attempt++;
                    continue;
                }
                PaymentEvent failureEvent = new PaymentEvent(order.Id, err, attempt);
                foreach (PaymentObserver observer in observers) observer.OnFailure(failureEvent);
                throw;
            }
        }
    }
}

abstract class PaymentObserver
{
    public virtual void OnSuccess(PaymentEvent paymentEvent) { }
    public virtual void OnFailure(PaymentEvent paymentEvent) { }
    public virtual void OnRetry(PaymentEvent paymentEvent) { }
}

class PaymentEvent
{
    public string OrderId { get; private set; }
    public int Amount { get; private set; }
    public long DurationMs { get; private set; }
    public int Attempt { get; private set; }
    public long DelayMs { get; private set; }
    public string Error { get; private set; }

    public PaymentEvent(string orderId, int amount, long durationMs, int attempt)
    {
        OrderId = orderId;
        Amount = amount;
        DurationMs = durationMs;
        Attempt = attempt;
    }

    public PaymentEvent(string orderId, int attempt, long delayMs)
    {
        OrderId = orderId;
        Attempt = attempt;
        DelayMs = delayMs;
    }

    public PaymentEvent(string orderId, Exception error, int attempt)
    {
        OrderId = orderId;
        Attempt = attempt;
        Error = error.Message;
    }
}

class RetryableException : Exception
{
    public RetryableException(string message) : base(message)
    {
    }
}

interface PaymentGateway
{
    ChargeResult Charge(int amount, string card);
}

class FakeGateway : PaymentGateway
{
    public ChargeResult Charge(int amount, string card)
    {
        return new ChargeResult("txn-" + amount);
    }
}

class Order
{
    public string Id { get; private set; }
    public int Amount { get; private set; }
    public string Card { get; private set; }

    public Order(string id, int amount, string card)
    {
        Id = id;
        Amount = amount;
        Card = card;
    }
}

class ChargeResult
{
    public string TransactionId { get; private set; }

    public ChargeResult(string transactionId)
    {
        TransactionId = transactionId;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type PaymentEvent struct {
	OrderID    string
	Amount     int
	DurationMs int64
	Attempt    int
	DelayMs    int64
	Err        error
}

type PaymentObserver interface {
	OnSuccess(event PaymentEvent)
	OnFailure(event PaymentEvent)
	OnRetry(event PaymentEvent)
}

type BaseObserver struct{}

func (BaseObserver) OnSuccess(event PaymentEvent) {}
func (BaseObserver) OnFailure(event PaymentEvent) {}
func (BaseObserver) OnRetry(event PaymentEvent)   {}

type RetryableError struct {
	Message string
}

func (e *RetryableError) Error() string {
	return e.Message
}

type Order struct {
	ID     string
	Amount int
	Card   string
}

type ChargeResult struct {
	TransactionID string
}

type PaymentGateway interface {
	Charge(amount int, card string) (ChargeResult, error)
}

type FakeGateway struct{}

func (g *FakeGateway) Charge(amount int, card string) (ChargeResult, error) {
	return ChargeResult{TransactionID: fmt.Sprintf("txn-%d", amount)}, nil
}

type PaymentProcessor struct {
	gateway     PaymentGateway
	maxAttempts int
	observers   []PaymentObserver
}

func NewPaymentProcessor(gateway PaymentGateway, maxAttempts int) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway, maxAttempts: maxAttempts}
}

func (p *PaymentProcessor) AddObserver(observer PaymentObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PaymentProcessor) Charge(order Order) (ChargeResult, error) {
	attempt := 1
	startedAt := time.Now()
	for {
		result, err := p.gateway.Charge(order.Amount, order.Card)
		if err == nil {
			duration := time.Since(startedAt).Milliseconds()
			event := PaymentEvent{OrderID: order.ID, Amount: order.Amount, DurationMs: duration, Attempt: attempt}
			for _, observer := range p.observers {
				observer.OnSuccess(event)
			}
			return result, nil
		}
		var retryable *RetryableError
		if !errors.As(err, &retryable) {
			return ChargeResult{}, err
		}
		if attempt < p.maxAttempts {
			event := PaymentEvent{OrderID: order.ID, Attempt: attempt, DelayMs: int64(attempt) * 200}
			for _, observer := range p.observers {
				observer.OnRetry(event)
			}
			attempt++
			continue
		}
		event := PaymentEvent{OrderID: order.ID, Err: err, Attempt: attempt}
		for _, observer := range p.observers {
			observer.OnFailure(event)
		}
		return ChargeResult{}, err
	}
}

type RecordingObserver struct {
	BaseObserver
	successEvents []PaymentEvent
	failureEvents []PaymentEvent
}

func (r *RecordingObserver) OnSuccess(event PaymentEvent) {
	r.successEvents = append(r.successEvents, event)
}

func (r *RecordingObserver) OnFailure(event PaymentEvent) {
	r.failureEvents = append(r.failureEvents, event)
}

func assertEquals(expected, actual string) {
	if expected != actual {
		panic("expected " + expected + " but was " + actual)
	}
}

var fakeGateway = &FakeGateway{}
var fakeCard = "card-4242"

func chargeFiresOnSuccessWithCorrectOrderId() {
	recorder := &RecordingObserver{}
	processor := NewPaymentProcessor(fakeGateway, 3)
	processor.AddObserver(recorder)

	processor.Charge(Order{ID: "order-1", Amount: 500, Card: fakeCard})

	assertEquals("order-1", recorder.successEvents[0].OrderID)
	fmt.Printf("success events recorded: %d\n", len(recorder.successEvents))
}

func main() {
	chargeFiresOnSuccessWithCorrectOrderId()
	fmt.Println("PASS chargeFiresOnSuccessWithCorrectOrderId")
}
```

No mocking library needs to know about a specific metrics vendor. The test only asserts on the domain event, which is exactly what the business logic is responsible for producing.

> **Assert on events, not side effects**
> 
> Testing that the right hook fired with the right payload is usually a better signal than trying to verify a metrics counter incremented somewhere.

## 9. Trade-offs of Hooks Versus Direct Injection

Hooks are not the only way to decouple monitoring. A class could instead take a single MetricsPort interface through its constructor, the same dependency inversion technique used for logging or storage.

Both approaches remove the concrete vendor dependency. The difference is in how many listeners are expected and how loosely they are coupled.

![Comparison of a single injected metrics port for one listener against a hooks based observer list for many independent listeners](../images/monitoring-hooks/1783512307835-503118966.png)

Neither one is wrong, picking between them is mostly about how many independent parties actually need to react.

It is easy to migrate from one to the other later if the number of listeners changes.

Do not over think this choice upfront, it rarely blocks real progress either way.

**✅ Pros**

- Multiple independent listeners can attach without the class knowing how many exist
- New observers can be added later without changing the class at all
- Tests can attach a plain recording observer instead of a mock library
- The class stays focused on domain events, not on any single downstream concern

**❌ Cons**

- A dynamic list of observers can make execution order and error handling less obvious
- If an observer throws, the class must decide whether to swallow it or let it propagate
- Too many hook names on one class can turn into its own kind of clutter
- Slightly more ceremony than a single injected dependency when only one listener will ever exist

A useful rule of thumb: reach for a single injected port when there is exactly one thing that will ever care, and reach for hooks or an observer list when several independent parties need to watch the same moments.

Neither option is inherently better, they solve slightly different shapes of the same underlying problem.

Most teams start with a single injected dependency and only move to a full observer list once a second listener genuinely shows up.

## 10. Common Pitfalls When Adding Hooks

#### Letting an observer crash the caller

If a metrics collector throws inside onSuccess and that exception is not caught, it can take down a payment that already succeeded.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor(new PaymentGateway());
        processor.addObserver(new BrokenMetricsCollector());
        processor.addObserver(new AuditLogger());
        ChargeResult result = processor.charge(new Order("order-1", 500, "card-4242"));
        System.out.println("charged order-1, transaction " + result.getTransactionId());
    }
}

class PaymentProcessor {
    private final PaymentGateway gateway;
    private final List<PaymentObserver> observers = new ArrayList<>();
    private final InternalLogger internalLogger = new InternalLogger();

    public PaymentProcessor(PaymentGateway gateway) {
        this.gateway = gateway;
    }

    public void addObserver(PaymentObserver observer) {
        observers.add(observer);
    }

    public ChargeResult charge(Order order) {
        long startedAt = System.currentTimeMillis();
        try {
            ChargeResult result = gateway.charge(order.getAmount(), order.getCard());
            long duration = System.currentTimeMillis() - startedAt;
            notify("onSuccess", new PaymentEvent(order.getId(), order.getAmount(), duration));
            return result;
        } catch (RuntimeException err) {
            notify("onFailure", new PaymentEvent(order.getId(), err));
            throw err;
        }
    }

    void notify(String hookName, PaymentEvent event) {
        for (PaymentObserver observer : observers) {
            try {
                switch (hookName) {
                    case "onSuccess" -> observer.onSuccess(event);
                    case "onFailure" -> observer.onFailure(event);
                    case "onRetry"   -> observer.onRetry(event);
                    default -> { }
                }
            } catch (RuntimeException observerError) {
                // an observer failing must never break the operation it is watching
                internalLogger.warn("observer failed, hook=" + hookName, observerError);
            }
        }
    }
}

class InternalLogger {
    void warn(String message, Throwable error) {
        System.out.println("WARN " + message + ", error=" + error.getMessage());
    }
}

interface PaymentObserver {
    default void onSuccess(PaymentEvent event) {}
    default void onFailure(PaymentEvent event) {}
    default void onRetry(PaymentEvent event) {}
}

class BrokenMetricsCollector implements PaymentObserver {
    public void onSuccess(PaymentEvent event) {
        throw new IllegalStateException("metrics backend down");
    }
}

class AuditLogger implements PaymentObserver {
    public void onSuccess(PaymentEvent event) {
        System.out.println("INFO payment charged, orderId=" + event.getOrderId());
    }

    public void onFailure(PaymentEvent event) {
        System.out.println("ERROR payment failed, orderId=" + event.getOrderId());
    }
}

class PaymentEvent {
    private final String orderId;
    private final int amount;
    private final long durationMs;
    private final String error;

    PaymentEvent(String orderId, int amount, long durationMs) {
        this.orderId = orderId;
        this.amount = amount;
        this.durationMs = durationMs;
        this.error = null;
    }

    PaymentEvent(String orderId, RuntimeException error) {
        this.orderId = orderId;
        this.amount = 0;
        this.durationMs = 0;
        this.error = error.getMessage();
    }

    String getOrderId() { return orderId; }
    int getAmount() { return amount; }
    long getDurationMs() { return durationMs; }
    String getError() { return error; }
}

class PaymentGateway {
    ChargeResult charge(int amount, String card) {
        if (card.equals("card-0000")) {
            throw new IllegalStateException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order {
    private final String id;
    private final int amount;
    private final String card;

    Order(String id, int amount, String card) {
        this.id = id;
        this.amount = amount;
        this.card = card;
    }

    String getId() { return id; }
    int getAmount() { return amount; }
    String getCard() { return card; }
}

class ChargeResult {
    private final String transactionId;

    ChargeResult(String transactionId) {
        this.transactionId = transactionId;
    }

    String getTransactionId() { return transactionId; }
}
```

**python**

```python
import time


class InternalLogger:
    def warning(self, message, extra):
        print("WARN " + message + ", hook=" + extra["hook"] + ", error=" + str(extra["error"]))


class PaymentProcessor:
    def __init__(self, gateway):
        self.gateway = gateway
        self.observers = []
        self.internal_logger = InternalLogger()

    def add_observer(self, observer):
        self.observers.append(observer)

    def charge(self, order):
        started_at = time.time()
        try:
            result = self.gateway.charge(order.amount, order.card)
            self.notify("on_success", {
                "order_id": order.id,
                "amount": order.amount,
                "duration_ms": (time.time() - started_at) * 1000
            })
            return result
        except Exception as err:
            self.notify("on_failure", {"order_id": order.id, "error": err})
            raise

    def notify(self, hook_name, event):
        for observer in self.observers:
            try:
                hook = getattr(observer, hook_name, None)
                if callable(hook):
                    hook(event)
            except Exception as observer_error:
                # an observer failing must never break the operation it is watching
                self.internal_logger.warning(
                    "observer failed", extra={"hook": hook_name, "error": observer_error}
                )


class BrokenMetricsCollector:
    def on_success(self, event):
        raise RuntimeError("metrics backend down")


class AuditLogger:
    def on_success(self, event):
        print("INFO payment charged, orderId=" + event["order_id"])

    def on_failure(self, event):
        print("ERROR payment failed, orderId=" + event["order_id"])


class PaymentGateway:
    def charge(self, amount, card):
        if card == "card-0000":
            raise RuntimeError("card declined")
        return ChargeResult("txn-" + str(amount))


class Order:
    def __init__(self, id, amount, card):
        self.id = id
        self.amount = amount
        self.card = card


class ChargeResult:
    def __init__(self, transaction_id):
        self.transaction_id = transaction_id


def main():
    processor = PaymentProcessor(PaymentGateway())
    processor.add_observer(BrokenMetricsCollector())
    processor.add_observer(AuditLogger())
    result = processor.charge(Order("order-1", 500, "card-4242"))
    print("charged order-1, transaction " + result.transaction_id)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

class PaymentEvent {
    std::string orderId_;
    int amount_;
    long long durationMs_;
    std::string error_;

public:
    PaymentEvent(std::string orderId, int amount, long long durationMs)
        : orderId_(std::move(orderId)), amount_(amount), durationMs_(durationMs) {}
    PaymentEvent(std::string orderId, std::string error)
        : orderId_(std::move(orderId)), amount_(0), durationMs_(0), error_(std::move(error)) {}
    const std::string& orderId() const { return orderId_; }
    int amount() const { return amount_; }
    long long durationMs() const { return durationMs_; }
    const std::string& error() const { return error_; }
};

class PaymentObserver {
public:
    virtual ~PaymentObserver() = default;
    virtual void onSuccess(const PaymentEvent&) {}
    virtual void onFailure(const PaymentEvent&) {}
    virtual void onRetry(const PaymentEvent&) {}
};

class ChargeResult {
    std::string transactionId_;

public:
    explicit ChargeResult(std::string transactionId) : transactionId_(std::move(transactionId)) {}
    const std::string& transactionId() const { return transactionId_; }
};

class Order {
    std::string id_;
    int amount_;
    std::string card_;

public:
    Order(std::string id, int amount, std::string card)
        : id_(std::move(id)), amount_(amount), card_(std::move(card)) {}
    const std::string& id() const { return id_; }
    int amount() const { return amount_; }
    const std::string& card() const { return card_; }
};

class PaymentGateway {
public:
    ChargeResult charge(int amount, const std::string& card) {
        if (card == "card-0000") {
            throw std::runtime_error("card declined");
        }
        return ChargeResult("txn-" + std::to_string(amount));
    }
};

class InternalLogger {
public:
    void warn(const std::string& message) {
        std::cout << "WARN " << message << std::endl;
    }
};

class PaymentProcessor {
    PaymentGateway& gateway;
    std::vector<std::shared_ptr<PaymentObserver>> observers;
    InternalLogger internalLogger;

public:
    explicit PaymentProcessor(PaymentGateway& gateway) : gateway(gateway) {}

    void addObserver(std::shared_ptr<PaymentObserver> observer) {
        observers.push_back(std::move(observer));
    }

    ChargeResult charge(const Order& order) {
        auto startedAt = std::chrono::steady_clock::now();
        try {
            ChargeResult result = gateway.charge(order.amount(), order.card());
            auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(
                std::chrono::steady_clock::now() - startedAt).count();
            notify("onSuccess", PaymentEvent(order.id(), order.amount(), duration));
            return result;
        } catch (const std::exception& err) {
            notify("onFailure", PaymentEvent(order.id(), std::string(err.what())));
            throw;
        }
    }

    void notify(const std::string& hookName, const PaymentEvent& event) {
        for (const auto& observer : observers) {
            try {
                if (hookName == "onSuccess")      observer->onSuccess(event);
                else if (hookName == "onFailure") observer->onFailure(event);
                else if (hookName == "onRetry")   observer->onRetry(event);
            } catch (const std::exception& observerError) {
                // an observer failing must never break the operation it is watching
                internalLogger.warn("observer failed, hook=" + hookName + ", error=" + observerError.what());
            }
        }
    }
};

class BrokenMetricsCollector : public PaymentObserver {
public:
    void onSuccess(const PaymentEvent&) override {
        throw std::runtime_error("metrics backend down");
    }
};

class AuditLogger : public PaymentObserver {
public:
    void onSuccess(const PaymentEvent& event) override {
        std::cout << "INFO payment charged, orderId=" << event.orderId() << std::endl;
    }
    void onFailure(const PaymentEvent& event) override {
        std::cout << "ERROR payment failed, orderId=" << event.orderId() << std::endl;
    }
};

int main() {
    PaymentGateway gateway;
    PaymentProcessor processor(gateway);
    processor.addObserver(std::make_shared<BrokenMetricsCollector>());
    processor.addObserver(std::make_shared<AuditLogger>());
    ChargeResult result = processor.charge(Order("order-1", 500, "card-4242"));
    std::cout << "charged order-1, transaction " << result.transactionId() << std::endl;
    return 0;
}
```

**javascript**

```javascript
notify(hookName, event) {
  for (const observer of this.observers) {
    try {
      if (typeof observer[hookName] === 'function') observer[hookName](event);
    } catch (observerError) {
      // an observer failing must never break the operation it is watching
      this.internalLogger.warn('observer failed', { hookName, observerError });
    }
  }
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessor processor = new PaymentProcessor(new PaymentGateway());
        processor.AddObserver(new BrokenMetricsCollector());
        processor.AddObserver(new AuditLogger());
        ChargeResult result = processor.Charge(new Order("order-1", 500, "card-4242"));
        Console.WriteLine("charged order-1, transaction " + result.TransactionId);
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;
    private readonly List<PaymentObserver> observers = new List<PaymentObserver>();
    private readonly InternalLogger internalLogger = new InternalLogger();

    public PaymentProcessor(PaymentGateway gateway)
    {
        this.gateway = gateway;
    }

    public void AddObserver(PaymentObserver observer)
    {
        observers.Add(observer);
    }

    public ChargeResult Charge(Order order)
    {
        Stopwatch stopwatch = Stopwatch.StartNew();
        try
        {
            ChargeResult result = gateway.Charge(order.Amount, order.Card);
            long duration = stopwatch.ElapsedMilliseconds;
            Notify("onSuccess", new PaymentEvent(order.Id, order.Amount, duration));
            return result;
        }
        catch (Exception err)
        {
            Notify("onFailure", new PaymentEvent(order.Id, err));
            throw;
        }
    }

    void Notify(string hookName, PaymentEvent paymentEvent)
    {
        foreach (PaymentObserver observer in observers)
        {
            try
            {
                switch (hookName)
                {
                    case "onSuccess":
                        observer.OnSuccess(paymentEvent);
                        break;
                    case "onFailure":
                        observer.OnFailure(paymentEvent);
                        break;
                    case "onRetry":
                        observer.OnRetry(paymentEvent);
                        break;
                    default:
                        break;
                }
            }
            catch (Exception observerError)
            {
                internalLogger.Warn("observer failed, hook=" + hookName, observerError);
            }
        }
    }
}

class InternalLogger
{
    public void Warn(string message, Exception error)
    {
        Console.WriteLine("WARN " + message + ", error=" + error.Message);
    }
}

abstract class PaymentObserver
{
    public virtual void OnSuccess(PaymentEvent paymentEvent) { }
    public virtual void OnFailure(PaymentEvent paymentEvent) { }
    public virtual void OnRetry(PaymentEvent paymentEvent) { }
}

class BrokenMetricsCollector : PaymentObserver
{
    public override void OnSuccess(PaymentEvent paymentEvent)
    {
        throw new InvalidOperationException("metrics backend down");
    }
}

class AuditLogger : PaymentObserver
{
    public override void OnSuccess(PaymentEvent paymentEvent)
    {
        Console.WriteLine("INFO payment charged, orderId=" + paymentEvent.OrderId);
    }

    public override void OnFailure(PaymentEvent paymentEvent)
    {
        Console.WriteLine("ERROR payment failed, orderId=" + paymentEvent.OrderId);
    }
}

class PaymentEvent
{
    public string OrderId { get; private set; }
    public int Amount { get; private set; }
    public long DurationMs { get; private set; }
    public string Error { get; private set; }

    public PaymentEvent(string orderId, int amount, long durationMs)
    {
        OrderId = orderId;
        Amount = amount;
        DurationMs = durationMs;
        Error = null;
    }

    public PaymentEvent(string orderId, Exception error)
    {
        OrderId = orderId;
        Amount = 0;
        DurationMs = 0;
        Error = error.Message;
    }
}

class PaymentGateway
{
    public ChargeResult Charge(int amount, string card)
    {
        if (card == "card-0000")
        {
            throw new InvalidOperationException("card declined");
        }
        return new ChargeResult("txn-" + amount);
    }
}

class Order
{
    public string Id { get; private set; }
    public int Amount { get; private set; }
    public string Card { get; private set; }

    public Order(string id, int amount, string card)
    {
        Id = id;
        Amount = amount;
        Card = card;
    }
}

class ChargeResult
{
    public string TransactionId { get; private set; }

    public ChargeResult(string transactionId)
    {
        TransactionId = transactionId;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type PaymentEvent struct {
	OrderID    string
	Amount     int
	DurationMs int64
	Err        error
}

type PaymentObserver interface {
	OnSuccess(event PaymentEvent)
	OnFailure(event PaymentEvent)
	OnRetry(event PaymentEvent)
}

type BaseObserver struct{}

func (BaseObserver) OnSuccess(event PaymentEvent) {}
func (BaseObserver) OnFailure(event PaymentEvent) {}
func (BaseObserver) OnRetry(event PaymentEvent)   {}

type Order struct {
	ID     string
	Amount int
	Card   string
}

type ChargeResult struct {
	TransactionID string
}

type PaymentGateway struct{}

func (g *PaymentGateway) Charge(amount int, card string) (ChargeResult, error) {
	if card == "card-0000" {
		return ChargeResult{}, errors.New("card declined")
	}
	return ChargeResult{TransactionID: fmt.Sprintf("txn-%d", amount)}, nil
}

type InternalLogger struct{}

func (l *InternalLogger) Warn(message string, err error) {
	fmt.Println("WARN " + message + ", error=" + err.Error())
}

type PaymentProcessor struct {
	gateway        *PaymentGateway
	observers      []PaymentObserver
	internalLogger *InternalLogger
}

func NewPaymentProcessor(gateway *PaymentGateway) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway, internalLogger: &InternalLogger{}}
}

func (p *PaymentProcessor) AddObserver(observer PaymentObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PaymentProcessor) Charge(order Order) (ChargeResult, error) {
	startedAt := time.Now()
	result, err := p.gateway.Charge(order.Amount, order.Card)
	if err != nil {
		p.notify("onFailure", PaymentEvent{OrderID: order.ID, Err: err})
		return ChargeResult{}, err
	}
	duration := time.Since(startedAt).Milliseconds()
	p.notify("onSuccess", PaymentEvent{OrderID: order.ID, Amount: order.Amount, DurationMs: duration})
	return result, nil
}

func (p *PaymentProcessor) notify(hookName string, event PaymentEvent) {
	for _, observer := range p.observers {
		func() {
			defer func() {
				if r := recover(); r != nil {
					p.internalLogger.Warn("observer failed, hook="+hookName, fmt.Errorf("%v", r))
				}
			}()
			switch hookName {
			case "onSuccess":
				observer.OnSuccess(event)
			case "onFailure":
				observer.OnFailure(event)
			case "onRetry":
				observer.OnRetry(event)
			}
		}()
	}
}

type BrokenMetricsCollector struct {
	BaseObserver
}

func (BrokenMetricsCollector) OnSuccess(event PaymentEvent) {
	panic(errors.New("metrics backend down"))
}

type AuditLogger struct {
	BaseObserver
}

func (AuditLogger) OnSuccess(event PaymentEvent) {
	fmt.Println("INFO payment charged, orderId=" + event.OrderID)
}

func (AuditLogger) OnFailure(event PaymentEvent) {
	fmt.Println("ERROR payment failed, orderId=" + event.OrderID)
}

func main() {
	processor := NewPaymentProcessor(&PaymentGateway{})
	processor.AddObserver(BrokenMetricsCollector{})
	processor.AddObserver(AuditLogger{})
	result, _ := processor.Charge(Order{ID: "order-1", Amount: 500, Card: "card-4242"})
	fmt.Println("charged order-1, transaction " + result.TransactionID)
}
```

#### Passing internal state instead of a payload

Handing an observer the live order object, rather than a small event payload, lets it accidentally mutate state it was only supposed to read.

#### Too many hook names

A class with fifteen different hook names is usually a sign it is doing too many distinct things. Group related events or split the class instead.

A good sanity check is asking whether a new teammate could guess most of the hook names just from reading the class purpose.

- Wrap each observer call so one bad listener cannot break the core operation
- Pass immutable, minimal event payloads rather than live internal objects
- Keep the hook vocabulary small and tied to genuinely distinct moments
- Document what each hook fires and when, since the class no longer tells the whole story on its own

## 11. Hooks, Observer, and Dependency Inversion, Tied Together

Monitoring hooks are really just a focused application of the Observer pattern, aimed specifically at cross cutting concerns like metrics, logging, and alerting.

The core class plays the subject, the metrics collector and logger play observers, and the hook names, onSuccess, onFailure, onRetry, are the vocabulary they agree on in advance.

This is the same dependency inversion principle from earlier lessons, applied at the level of individual events rather than a single injected interface: the payment processor depends on an abstraction it defines, and every concrete observer depends on that same abstraction.

Once a class exposes its important moments as hooks instead of hardcoded calls, adding a new kind of observability, a dashboard, an alert, an audit trail, becomes a matter of writing a new observer, not editing the class that everyone depends on.

That single shift, from the class deciding who gets notified to the class simply announcing what happened, is worth remembering well beyond monitoring specifically.

It shows up any time core logic needs to stay stable while the outside world keeps needing new ways to react to it.

---

> Let the class announce what happened. Let everyone else decide what that means.
