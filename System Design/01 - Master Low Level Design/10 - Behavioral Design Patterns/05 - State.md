# State

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/state

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245810315-813bf9c1.png

Have you ever noticed how a traffic light** behaves completely differently depending on its current state?

When it is **Red** cars stop. When it is **Green** cars go. When it is **Yellow** cars slow down. Same object. Completely different behavior. All based on its current state.

Now imagine writing this without a pattern:

**javascript**

```javascript
public void signal() {
    if (state.equals("RED")) {
        System.out.println("Stop!");
    } else if (state.equals("GREEN")) {
        System.out.println("Go!");
    } else if (state.equals("YELLOW")) {
        System.out.println("Slow down!");
    }
}
```

**python**

```python
class TrafficLight:
    def __init__(self):
        self.state = "RED"

    def signal(self):
        if self.state == "RED":
            print("Stop!")
        elif self.state == "GREEN":
            print("Go!")
        elif self.state == "YELLOW":
            print("Slow down!")


if __name__ == "__main__":
    traffic_light = TrafficLight()
    traffic_light.signal()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TrafficLight trafficLight = new TrafficLight();
        trafficLight.signal();
    }
}

class TrafficLight {
    private String state = "RED";

    public void signal() {
        if (state.equals("RED")) {
            System.out.println("Stop!");
        } else if (state.equals("GREEN")) {
            System.out.println("Go!");
        } else if (state.equals("YELLOW")) {
            System.out.println("Slow down!");
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class TrafficLight {
    string state = "RED";
public:
    void signal() {
        if (state == "RED") {
            cout << "Stop!" << endl;
        } else if (state == "GREEN") {
            cout << "Go!" << endl;
        } else if (state == "YELLOW") {
            cout << "Slow down!" << endl;
        }
    }
};

int main() {
    TrafficLight trafficLight;
    trafficLight.signal();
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
        TrafficLight trafficLight = new TrafficLight();
        trafficLight.Signal();
    }
}

class TrafficLight
{
    private string state = "RED";

    public void Signal()
    {
        if (state == "RED")
        {
            Console.WriteLine("Stop!");
        }
        else if (state == "GREEN")
        {
            Console.WriteLine("Go!");
        }
        else if (state == "YELLOW")
        {
            Console.WriteLine("Slow down!");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type TrafficLight struct {
	state string
}

func NewTrafficLight() *TrafficLight {
	return &TrafficLight{state: "RED"}
}

func (t *TrafficLight) signal() {
	if t.state == "RED" {
		fmt.Println("Stop!")
	} else if t.state == "GREEN" {
		fmt.Println("Go!")
	} else if t.state == "YELLOW" {
		fmt.Println("Slow down!")
	}
}

func main() {
	trafficLight := NewTrafficLight()
	trafficLight.signal()
}

```

This works for three states. But what about a vending machine with five states? An order system with eight states? An ATM with ten states?

Every method ends up with the same giant `if-else` block. Add a new state and you crack open every single method and add another branch. Forget one and you have a bug.

This is exactly what the **State Pattern** solves.

Instead of one object with a giant `if-else`, you create a separate class for each state. Each state class knows exactly how to behave. The object simply delegates to whatever state it is currently in.

**javascript**

```javascript
// No if-else anywhere
trafficLight.signal(); // delegates to current state
trafficLight.next();   // switches to next state automatically
```

**python**

```python
from abc import ABC, abstractmethod


class LightState(ABC):
    @abstractmethod
    def signal(self):
        pass

    @abstractmethod
    def next(self, light):
        pass


class RedLightState(LightState):
    def signal(self):
        print("Stop!")

    def next(self, light):
        light.set_state(GreenLightState())


class GreenLightState(LightState):
    def signal(self):
        print("Go!")

    def next(self, light):
        light.set_state(RedLightState())


class TrafficLight:
    def __init__(self):
        self.state = RedLightState()

    def set_state(self, state):
        self.state = state

    def signal(self):
        self.state.signal()

    def next(self):
        self.state.next(self)


if __name__ == "__main__":
    traffic_light = TrafficLight()

    traffic_light.signal()
    traffic_light.next()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TrafficLight trafficLight = new TrafficLight();

        trafficLight.signal();
        trafficLight.next();
    }
}

interface LightState {
    void signal();
    void next(TrafficLight light);
}

class RedLightState implements LightState {
    @Override
    public void signal() { System.out.println("Stop!"); }

    @Override
    public void next(TrafficLight light) { light.setState(new GreenLightState()); }
}

class GreenLightState implements LightState {
    @Override
    public void signal() { System.out.println("Go!"); }

    @Override
    public void next(TrafficLight light) { light.setState(new RedLightState()); }
}

class TrafficLight {
    private LightState state = new RedLightState();

    public void setState(LightState state) { this.state = state; }

    public void signal() { state.signal(); }
    public void next() { state.next(this); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class TrafficLight;

class LightState {
public:
    virtual void signal() = 0;
    virtual void next(TrafficLight& light) = 0;
    virtual ~LightState() = default;
};

class TrafficLight {
    shared_ptr<LightState> state;
public:
    TrafficLight();

    void setState(shared_ptr<LightState> newState) { state = newState; }

    void signal() { state->signal(); }
    void next() { shared_ptr<LightState> current = state; current->next(*this); }
};

class RedLightState : public LightState {
public:
    void signal() override { cout << "Stop!" << endl; }
    void next(TrafficLight& light) override;
};

class GreenLightState : public LightState {
public:
    void signal() override { cout << "Go!" << endl; }
    void next(TrafficLight& light) override { light.setState(make_shared<RedLightState>()); }
};

void RedLightState::next(TrafficLight& light) { light.setState(make_shared<GreenLightState>()); }

TrafficLight::TrafficLight() : state(make_shared<RedLightState>()) {}

int main() {
    TrafficLight trafficLight;

    trafficLight.signal();
    trafficLight.next();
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
        TrafficLight trafficLight = new TrafficLight();

        trafficLight.Signal();
        trafficLight.Next();
    }
}

interface LightState
{
    void Signal();
    void Next(TrafficLight light);
}

class RedLightState : LightState
{
    public void Signal() { Console.WriteLine("Stop!"); }

    public void Next(TrafficLight light) { light.SetState(new GreenLightState()); }
}

class GreenLightState : LightState
{
    public void Signal() { Console.WriteLine("Go!"); }

    public void Next(TrafficLight light) { light.SetState(new RedLightState()); }
}

class TrafficLight
{
    private LightState state = new RedLightState();

    public void SetState(LightState state) { this.state = state; }

    public void Signal() { state.Signal(); }
    public void Next() { state.Next(this); }
}

```

**go**

```go
package main

import "fmt"

type LightState interface {
	signal()
	next(light *TrafficLight)
}

type RedLightState struct{}

func (s *RedLightState) signal() { fmt.Println("Stop!") }

func (s *RedLightState) next(light *TrafficLight) { light.setState(&GreenLightState{}) }

type GreenLightState struct{}

func (s *GreenLightState) signal() { fmt.Println("Go!") }

func (s *GreenLightState) next(light *TrafficLight) { light.setState(&RedLightState{}) }

type TrafficLight struct {
	state LightState
}

func NewTrafficLight() *TrafficLight {
	return &TrafficLight{state: &RedLightState{}}
}

func (t *TrafficLight) setState(state LightState) { t.state = state }

func (t *TrafficLight) signal() { t.state.signal() }
func (t *TrafficLight) next()   { t.state.next(t) }

func main() {
	trafficLight := NewTrafficLight()

	trafficLight.signal()
	trafficLight.next()
}

```

It is useful when:

- An object behaves differently depending on which state it is in.
- You have growing `if-else` or `switch` blocks checking state everywhere.
- States need to transition automatically based on actions or events.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Managing Order States

Imagine you are building an online order management system. On the surface it seems simple place an order, ship it, deliver it.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245810404-6ccbda57.png

---

But the tricky part is that the order's behavior must change depending on what is happening right now. An order can be in only one state at a time:

- **PendingState** Order placed, waiting for confirmation
- **ProcessingState** Order confirmed, being prepared
- **ShippedState** Order dispatched, out for delivery
- **DeliveredState** Order successfully delivered

The system supports these operations:

- `confirm()` Confirm and start processing the order
- `ship()` Dispatch the order for delivery
- `deliver()` Mark the order as delivered
- `cancel()` Cancel the order

Each operation should behave differently based on the current state.

- Calling `ship()` on a PendingState** order should show an error.
- Calling `cancel()` on a DeliveredState** order should be rejected.
- Calling `confirm()` on an already ShippedState** order makes no sense.

---

### The Naive Approach

A common but flawed approach is to manage all state transitions inside one monolithic `Order` class using `if-else` blocks.

**javascript**

```javascript
class Order {
    private enum State {
        PENDING, PROCESSING, SHIPPED, DELIVERED
    }

    private State currentState = State.PENDING;
    private String orderId;

    public Order(String orderId) {
        this.orderId = orderId;
    }

    public void confirm() {
        switch (currentState) {
            case PENDING:
                System.out.println("Order " + orderId + " confirmed. Now processing.");
                currentState = State.PROCESSING;
                break;
            case PROCESSING:
                System.out.println("Order already being processed.");
                break;
            case SHIPPED:
                System.out.println("Order already shipped. Cannot confirm.");
                break;
            case DELIVERED:
                System.out.println("Order already delivered. Cannot confirm.");
                break;
        }
    }

    public void ship() {
        switch (currentState) {
            case PENDING:
                System.out.println("Cannot ship. Order not confirmed yet.");
                break;
            case PROCESSING:
                System.out.println("Order " + orderId + " shipped!");
                currentState = State.SHIPPED;
                break;
            case SHIPPED:
                System.out.println("Order already shipped.");
                break;
            case DELIVERED:
                System.out.println("Order already delivered. Cannot ship.");
                break;
        }
    }

    public void deliver() {
        switch (currentState) {
            case PENDING:
                System.out.println("Cannot deliver. Order not confirmed.");
                break;
            case PROCESSING:
                System.out.println("Cannot deliver. Order not shipped yet.");
                break;
            case SHIPPED:
                System.out.println("Order " + orderId + " delivered!");
                currentState = State.DELIVERED;
                break;
            case DELIVERED:
                System.out.println("Order already delivered.");
                break;
        }
    }

    public void cancel() {
        switch (currentState) {
            case PENDING:
            case PROCESSING:
                System.out.println("Order " + orderId + " cancelled.");
                currentState = State.PENDING;
                break;
            case SHIPPED:
                System.out.println("Cannot cancel. Order already shipped.");
                break;
            case DELIVERED:
                System.out.println("Cannot cancel. Order already delivered.");
                break;
        }
    }
}

public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.ship();      // Cannot ship yet
        order.confirm();   // Confirmed
        order.ship();      // Shipped
        order.cancel();    // Cannot cancel
        order.deliver();   // Delivered
    }
}
```

**python**

```python
from enum import Enum


class State(Enum):
    PENDING = 1
    PROCESSING = 2
    SHIPPED = 3
    DELIVERED = 4


class Order:
    def __init__(self, order_id):
        self.current_state = State.PENDING
        self.order_id = order_id

    def confirm(self):
        if self.current_state == State.PENDING:
            print(f"Order {self.order_id} confirmed. Now processing.")
            self.current_state = State.PROCESSING
        elif self.current_state == State.PROCESSING:
            print("Order already being processed.")
        elif self.current_state == State.SHIPPED:
            print("Order already shipped. Cannot confirm.")
        elif self.current_state == State.DELIVERED:
            print("Order already delivered. Cannot confirm.")

    def ship(self):
        if self.current_state == State.PENDING:
            print("Cannot ship. Order not confirmed yet.")
        elif self.current_state == State.PROCESSING:
            print(f"Order {self.order_id} shipped!")
            self.current_state = State.SHIPPED
        elif self.current_state == State.SHIPPED:
            print("Order already shipped.")
        elif self.current_state == State.DELIVERED:
            print("Order already delivered. Cannot ship.")

    def deliver(self):
        if self.current_state == State.PENDING:
            print("Cannot deliver. Order not confirmed.")
        elif self.current_state == State.PROCESSING:
            print("Cannot deliver. Order not shipped yet.")
        elif self.current_state == State.SHIPPED:
            print(f"Order {self.order_id} delivered!")
            self.current_state = State.DELIVERED
        elif self.current_state == State.DELIVERED:
            print("Order already delivered.")

    def cancel(self):
        if self.current_state in (State.PENDING, State.PROCESSING):
            print(f"Order {self.order_id} cancelled.")
            self.current_state = State.PENDING
        elif self.current_state == State.SHIPPED:
            print("Cannot cancel. Order already shipped.")
        elif self.current_state == State.DELIVERED:
            print("Cannot cancel. Order already delivered.")


if __name__ == "__main__":
    order = Order("ORD-001")
    order.ship()
    order.confirm()
    order.ship()
    order.cancel()
    order.deliver()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.ship();
        order.confirm();
        order.ship();
        order.cancel();
        order.deliver();
    }
}

class Order {
    private enum State {
        PENDING, PROCESSING, SHIPPED, DELIVERED
    }

    private State currentState = State.PENDING;
    private String orderId;

    public Order(String orderId) {
        this.orderId = orderId;
    }

    public void confirm() {
        switch (currentState) {
            case PENDING:
                System.out.println("Order " + orderId + " confirmed. Now processing.");
                currentState = State.PROCESSING;
                break;
            case PROCESSING:
                System.out.println("Order already being processed.");
                break;
            case SHIPPED:
                System.out.println("Order already shipped. Cannot confirm.");
                break;
            case DELIVERED:
                System.out.println("Order already delivered. Cannot confirm.");
                break;
        }
    }

    public void ship() {
        switch (currentState) {
            case PENDING:
                System.out.println("Cannot ship. Order not confirmed yet.");
                break;
            case PROCESSING:
                System.out.println("Order " + orderId + " shipped!");
                currentState = State.SHIPPED;
                break;
            case SHIPPED:
                System.out.println("Order already shipped.");
                break;
            case DELIVERED:
                System.out.println("Order already delivered. Cannot ship.");
                break;
        }
    }

    public void deliver() {
        switch (currentState) {
            case PENDING:
                System.out.println("Cannot deliver. Order not confirmed.");
                break;
            case PROCESSING:
                System.out.println("Cannot deliver. Order not shipped yet.");
                break;
            case SHIPPED:
                System.out.println("Order " + orderId + " delivered!");
                currentState = State.DELIVERED;
                break;
            case DELIVERED:
                System.out.println("Order already delivered.");
                break;
        }
    }

    public void cancel() {
        switch (currentState) {
            case PENDING:
            case PROCESSING:
                System.out.println("Order " + orderId + " cancelled.");
                currentState = State.PENDING;
                break;
            case SHIPPED:
                System.out.println("Cannot cancel. Order already shipped.");
                break;
            case DELIVERED:
                System.out.println("Cannot cancel. Order already delivered.");
                break;
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

enum class State { PENDING, PROCESSING, SHIPPED, DELIVERED };

class Order {
    State currentState = State::PENDING;
    string orderId;
public:
    Order(string orderId) : orderId(orderId) {}

    void confirm() {
        switch (currentState) {
            case State::PENDING:
                cout << "Order " << orderId << " confirmed. Now processing." << endl;
                currentState = State::PROCESSING;
                break;
            case State::PROCESSING:
                cout << "Order already being processed." << endl;
                break;
            case State::SHIPPED:
                cout << "Order already shipped. Cannot confirm." << endl;
                break;
            case State::DELIVERED:
                cout << "Order already delivered. Cannot confirm." << endl;
                break;
        }
    }

    void ship() {
        switch (currentState) {
            case State::PENDING:
                cout << "Cannot ship. Order not confirmed yet." << endl;
                break;
            case State::PROCESSING:
                cout << "Order " << orderId << " shipped!" << endl;
                currentState = State::SHIPPED;
                break;
            case State::SHIPPED:
                cout << "Order already shipped." << endl;
                break;
            case State::DELIVERED:
                cout << "Order already delivered. Cannot ship." << endl;
                break;
        }
    }

    void deliver() {
        switch (currentState) {
            case State::PENDING:
                cout << "Cannot deliver. Order not confirmed." << endl;
                break;
            case State::PROCESSING:
                cout << "Cannot deliver. Order not shipped yet." << endl;
                break;
            case State::SHIPPED:
                cout << "Order " << orderId << " delivered!" << endl;
                currentState = State::DELIVERED;
                break;
            case State::DELIVERED:
                cout << "Order already delivered." << endl;
                break;
        }
    }

    void cancel() {
        switch (currentState) {
            case State::PENDING:
            case State::PROCESSING:
                cout << "Order " << orderId << " cancelled." << endl;
                currentState = State::PENDING;
                break;
            case State::SHIPPED:
                cout << "Cannot cancel. Order already shipped." << endl;
                break;
            case State::DELIVERED:
                cout << "Cannot cancel. Order already delivered." << endl;
                break;
        }
    }
};

int main() {
    Order order("ORD-001");
    order.ship();
    order.confirm();
    order.ship();
    order.cancel();
    order.deliver();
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
        Order order = new Order("ORD-001");
        order.Ship();
        order.Confirm();
        order.Ship();
        order.Cancel();
        order.Deliver();
    }
}

class Order
{
    private enum State
    {
        PENDING, PROCESSING, SHIPPED, DELIVERED
    }

    private State currentState = State.PENDING;
    private string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
    }

    public void Confirm()
    {
        switch (currentState)
        {
            case State.PENDING:
                Console.WriteLine("Order " + orderId + " confirmed. Now processing.");
                currentState = State.PROCESSING;
                break;
            case State.PROCESSING:
                Console.WriteLine("Order already being processed.");
                break;
            case State.SHIPPED:
                Console.WriteLine("Order already shipped. Cannot confirm.");
                break;
            case State.DELIVERED:
                Console.WriteLine("Order already delivered. Cannot confirm.");
                break;
        }
    }

    public void Ship()
    {
        switch (currentState)
        {
            case State.PENDING:
                Console.WriteLine("Cannot ship. Order not confirmed yet.");
                break;
            case State.PROCESSING:
                Console.WriteLine("Order " + orderId + " shipped!");
                currentState = State.SHIPPED;
                break;
            case State.SHIPPED:
                Console.WriteLine("Order already shipped.");
                break;
            case State.DELIVERED:
                Console.WriteLine("Order already delivered. Cannot ship.");
                break;
        }
    }

    public void Deliver()
    {
        switch (currentState)
        {
            case State.PENDING:
                Console.WriteLine("Cannot deliver. Order not confirmed.");
                break;
            case State.PROCESSING:
                Console.WriteLine("Cannot deliver. Order not shipped yet.");
                break;
            case State.SHIPPED:
                Console.WriteLine("Order " + orderId + " delivered!");
                currentState = State.DELIVERED;
                break;
            case State.DELIVERED:
                Console.WriteLine("Order already delivered.");
                break;
        }
    }

    public void Cancel()
    {
        switch (currentState)
        {
            case State.PENDING:
            case State.PROCESSING:
                Console.WriteLine("Order " + orderId + " cancelled.");
                currentState = State.PENDING;
                break;
            case State.SHIPPED:
                Console.WriteLine("Cannot cancel. Order already shipped.");
                break;
            case State.DELIVERED:
                Console.WriteLine("Cannot cancel. Order already delivered.");
                break;
        }
    }
}

```

**go**

```go
package main

import "fmt"

type State int

const (
	PENDING State = iota
	PROCESSING
	SHIPPED
	DELIVERED
)

type Order struct {
	currentState State
	orderID      string
}

func NewOrder(orderID string) *Order {
	return &Order{currentState: PENDING, orderID: orderID}
}

func (o *Order) confirm() {
	switch o.currentState {
	case PENDING:
		fmt.Println("Order " + o.orderID + " confirmed. Now processing.")
		o.currentState = PROCESSING
	case PROCESSING:
		fmt.Println("Order already being processed.")
	case SHIPPED:
		fmt.Println("Order already shipped. Cannot confirm.")
	case DELIVERED:
		fmt.Println("Order already delivered. Cannot confirm.")
	}
}

func (o *Order) ship() {
	switch o.currentState {
	case PENDING:
		fmt.Println("Cannot ship. Order not confirmed yet.")
	case PROCESSING:
		fmt.Println("Order " + o.orderID + " shipped!")
		o.currentState = SHIPPED
	case SHIPPED:
		fmt.Println("Order already shipped.")
	case DELIVERED:
		fmt.Println("Order already delivered. Cannot ship.")
	}
}

func (o *Order) deliver() {
	switch o.currentState {
	case PENDING:
		fmt.Println("Cannot deliver. Order not confirmed.")
	case PROCESSING:
		fmt.Println("Cannot deliver. Order not shipped yet.")
	case SHIPPED:
		fmt.Println("Order " + o.orderID + " delivered!")
		o.currentState = DELIVERED
	case DELIVERED:
		fmt.Println("Order already delivered.")
	}
}

func (o *Order) cancel() {
	switch o.currentState {
	case PENDING, PROCESSING:
		fmt.Println("Order " + o.orderID + " cancelled.")
		o.currentState = PENDING
	case SHIPPED:
		fmt.Println("Cannot cancel. Order already shipped.")
	case DELIVERED:
		fmt.Println("Cannot cancel. Order already delivered.")
	}
}

func main() {
	order := NewOrder("ORD-001")
	order.ship()
	order.confirm()
	order.ship()
	order.cancel()
	order.deliver()
}

```

---

#### What's Wrong With This Approach?

**1. Cluttered Code** All state logic is stuffed into one class. Every method has its own `switch` block checking the same states over and over. Hard to read, hard to reason about, and easy to break.

**2. Hard to Extend** Want to add a `RefundedState` or a `ReturnRequestedState`? You must open every `switch` block in every method and add new cases. Every change risks breaking existing logic a direct violation of the Open/Closed Principle.

**3. Violates Single Responsibility** `Order` is now responsible for managing state transitions, implementing business rules, and executing state-specific logic all at once. One class doing everything is impossible to test and maintain.

**4. Duplicate Logic** The same state checks appear in every method. If a rule changes for `SHIPPED` state, you have to find and update it in four different places.

---

#### What We Really Need

We need to encapsulate the behavior of each state into its own class so the `Order` can simply delegate to its current state object instead of managing everything internally. This would let us avoid `switch` madness, add new states without touching existing code, and keep each state's logic isolated and independently testable.

This is exactly what the **State Pattern** enables.

---

## 2. The State Pattern

The State Pattern allows an object the **Context** to alter its behavior when its internal state changes. The object appears to change its class because its behavior is now delegated to a different state object.

Two characteristics define it:

**1. Encapsulation of state-specific behavior** Each state gets its own class. All the logic for "what happens when an order is pending and someone tries to ship it" lives in the `PendingState` class not buried in a `switch` statement somewhere.

**2. State-driven transitions** State objects themselves decide when and how to move to the next state. The context does not manage transitions through conditionals. It just delegates to the current state and the state handles the rest.

> **Note**
> 
> **Real-World Analogy**
> 
> Think about a traffic light.
> 
> Red means stop. Yellow means slow down. 
> 
> **Green** means go. Each state knows exactly what it does and when to hand off to the next one. 
> 
> **Red** knows it becomes green. 
> 
> **Green** knows it becomes yellow. The traffic light itself just follows whichever state is currently active.
> 
> That is exactly how the State Pattern works the context delegates to the current state, and each state manages its own behavior and transitions.

---

![image.png](../images/state/1778245810721-d32983fd.png)

---

#### The Three Participants

**State Interface `OrderState`** Declares the methods that correspond to every action the context supports `confirm()`, `ship()`, `deliver()`, `cancel()`. Every concrete state must implement all of them. The interface passes the `Order` context as a parameter so states can trigger transitions by calling `order.setState()`.

**Concrete States `PendingState`, `ProcessingState`, `ShippedState`, `DeliveredState`** Each implements `OrderState` with behavior specific to that state. When an action should move the order forward, the concrete state creates the next state and sets it on the context. No `switch` blocks. No `if-else` chains.

**Context `Order`** The class clients interact with. It holds a reference to the current `OrderState` object and delegates every operation to it. It never checks which state it is in it just passes the call through and trusts the state to handle it.

---

## 3. How It Works

The State workflow follows a delegation and transition cycle:

![image.png](../images/state/1778245811019-60f0a527.png)

**Step 1** The context starts with an initial state `PendingState`.

**Step 2** The client calls an action on the context `order.confirm()`.

**Step 3** The context delegates the call to the current state `currentState.confirm(this)`.

**Step 4** The state performs its logic. If the action triggers a transition, the state creates a new state object and calls `order.setState(newState)`.

**Step 5** The next time the client calls an action, the context delegates to the new state which behaves completely differently.

---

## 4. Implementing State Pattern

Instead of hardcoding state transitions into one monolithic class, we apply the State Pattern to separate concerns and make the order system easy to manage and extend.

---

**State Diagram**

![image.png](../images/state/1778245811753-2418cd86.png)

---

#### Step 1: Define the State Interface

**javascript**

```javascript
interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class Order:
    def __init__(self):
        self.order_id = None

    def get_order_id(self):
        return self.order_id

    def set_state(self, state):
        pass


if __name__ == "__main__":
    print("OrderState interface defined.")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("OrderState interface defined.");
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class Order {
    private String orderId;
    public String getOrderId() { return orderId; }
    public void setState(OrderState state) {}
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    string orderId;
public:
    string getOrderId() { return orderId; }
    void setState(OrderState* state) {}
};

int main() {
    cout << "OrderState interface defined." << endl;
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
        Console.WriteLine("OrderState interface defined.");
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class Order
{
    private string orderId;
    public string GetOrderId() { return orderId; }
    public void SetState(OrderState state) { }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type Order struct {
	orderID string
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) setState(state OrderState) {}

func main() {
	fmt.Println("OrderState interface defined.")
}

```

Every method takes the `Order` context as a parameter. This allows each state to read order data and trigger transitions by calling `order.setState(...)`.

---

#### Step 2: Implement Concrete State Classes

**PendingState** Order is placed and waiting for confirmation. Only `confirm()` and `cancel()` are valid here.

**javascript**

```javascript
class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")
    order.confirm()
    order.cancel()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.confirm();
        order.cancel();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");
    order.confirm();
    order.cancel();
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
        Order order = new Order("ORD-001");
        order.Confirm();
        order.Cancel();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")
	order.confirm()
	order.cancel()
}

```

**ProcessingState **Order confirmed and being prepared. Can be shipped or cancelled.

**javascript**

```javascript
class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")
    order.confirm()
    order.ship()
    order.cancel()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.confirm();
        order.ship();
        order.cancel();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");
    order.confirm();
    order.ship();
    order.cancel();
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
        Order order = new Order("ORD-001");
        order.Confirm();
        order.Ship();
        order.Cancel();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")
	order.confirm()
	order.ship()
	order.cancel()
}

```

**ShippedState **Order dispatched. Can only be delivered. Cannot be cancelled.

**javascript**

```javascript
class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")
    order.confirm()
    order.ship()
    order.confirm()
    order.cancel()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.confirm();
        order.ship();
        order.confirm();
        order.cancel();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");
    order.confirm();
    order.ship();
    order.confirm();
    order.cancel();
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
        Order order = new Order("ORD-001");
        order.Confirm();
        order.Ship();
        order.Confirm();
        order.Cancel();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")
	order.confirm()
	order.ship()
	order.confirm()
	order.cancel()
}

```

**DeliveredState **Order complete. No further actions allowed.

**javascript**

```javascript
class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")
    order.confirm()
    order.ship()
    order.deliver()
    order.confirm()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.confirm();
        order.ship();
        order.deliver();
        order.confirm();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");
    order.confirm();
    order.ship();
    order.deliver();
    order.confirm();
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
        Order order = new Order("ORD-001");
        order.Confirm();
        order.Ship();
        order.Deliver();
        order.Confirm();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")
	order.confirm()
	order.ship()
	order.deliver()
	order.confirm()
}

```

**CancelledState **Order cancelled. No further actions allowed.

**javascript**

```javascript
class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")
    order.confirm()
    order.cancel()
    order.ship()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.confirm();
        order.cancel();
        order.ship();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");
    order.confirm();
    order.cancel();
    order.ship();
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
        Order order = new Order("ORD-001");
        order.Confirm();
        order.Cancel();
        order.Ship();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")
	order.confirm()
	order.cancel()
	order.ship()
}

```

#### Step 3: Implement the Context

`Order` holds a reference to the current state and delegates every operation to it.

**javascript**

```javascript
class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")
    order.confirm()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");
        order.confirm();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");
    order.confirm();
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
        Order order = new Order("ORD-001");
        order.Confirm();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")
	order.confirm()
}

```

#### Step 4: Client Code

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");

        System.out.println("\n--- Normal Flow ---");
        order.ship();      // Rejected: not confirmed
        order.confirm();   // Pending → Processing
        order.ship();      // Processing → Shipped
        order.cancel();    // Rejected: already shipped
        order.deliver();   // Shipped → Delivered
        order.cancel();    // Rejected: already delivered

        System.out.println("\n--- Cancel Flow ---");
        Order order2 = new Order("ORD-002");
        order2.confirm();  // Pending → Processing
        order2.cancel();   // Processing → Cancelled
        order2.ship();     // Rejected: cancelled
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrderState(ABC):
    @abstractmethod
    def confirm(self, order):
        pass

    @abstractmethod
    def ship(self, order):
        pass

    @abstractmethod
    def deliver(self, order):
        pass

    @abstractmethod
    def cancel(self, order):
        pass


class PendingState(OrderState):
    def confirm(self, order):
        print(f"Order {order.get_order_id()} confirmed. Now processing.")
        order.set_state(ProcessingState())

    def ship(self, order):
        print("Cannot ship. Order not confirmed yet.")

    def deliver(self, order):
        print("Cannot deliver. Order not confirmed yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled.")
        order.set_state(CancelledState())


class ProcessingState(OrderState):
    def confirm(self, order):
        print("Order already being processed.")

    def ship(self, order):
        print(f"Order {order.get_order_id()} shipped!")
        order.set_state(ShippedState())

    def deliver(self, order):
        print("Cannot deliver. Order not shipped yet.")

    def cancel(self, order):
        print(f"Order {order.get_order_id()} cancelled during processing.")
        order.set_state(CancelledState())


class ShippedState(OrderState):
    def confirm(self, order):
        print("Order already shipped.")

    def ship(self, order):
        print("Order already shipped.")

    def deliver(self, order):
        print(f"Order {order.get_order_id()} delivered successfully!")
        order.set_state(DeliveredState())

    def cancel(self, order):
        print("Cannot cancel. Order already shipped.")


class DeliveredState(OrderState):
    def confirm(self, order):
        print("Order already delivered.")

    def ship(self, order):
        print("Order already delivered.")

    def deliver(self, order):
        print("Order already delivered.")

    def cancel(self, order):
        print("Cannot cancel. Order already delivered.")


class CancelledState(OrderState):
    def confirm(self, order):
        print("Order is cancelled. Cannot confirm.")

    def ship(self, order):
        print("Order is cancelled. Cannot ship.")

    def deliver(self, order):
        print("Order is cancelled. Cannot deliver.")

    def cancel(self, order):
        print("Order is already cancelled.")


class Order:
    def __init__(self, order_id):
        self.order_id = order_id
        self.current_state = PendingState()
        print(f"Order {order_id} created. State: Pending")

    def set_state(self, state):
        self.current_state = state

    def get_order_id(self):
        return self.order_id

    def confirm(self):
        self.current_state.confirm(self)

    def ship(self):
        self.current_state.ship(self)

    def deliver(self):
        self.current_state.deliver(self)

    def cancel(self):
        self.current_state.cancel(self)


def main():
    order = Order("ORD-001")

    print("\n--- Normal Flow ---")
    order.ship()
    order.confirm()
    order.ship()
    order.cancel()
    order.deliver()
    order.cancel()

    print("\n--- Cancel Flow ---")
    order2 = Order("ORD-002")
    order2.confirm()
    order2.cancel()
    order2.ship()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("ORD-001");

        System.out.println("\n--- Normal Flow ---");
        order.ship();
        order.confirm();
        order.ship();
        order.cancel();
        order.deliver();
        order.cancel();

        System.out.println("\n--- Cancel Flow ---");
        Order order2 = new Order("ORD-002");
        order2.confirm();
        order2.cancel();
        order2.ship();
    }
}

interface OrderState {
    void confirm(Order order);
    void ship(Order order);
    void deliver(Order order);
    void cancel(Order order);
}

class PendingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " confirmed. Now processing.");
        order.setState(new ProcessingState());
    }

    @Override
    public void ship(Order order) {
        System.out.println("Cannot ship. Order not confirmed yet.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not confirmed yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() + " cancelled.");
        order.setState(new CancelledState());
    }
}

class ProcessingState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already being processed.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " shipped!");
        order.setState(new ShippedState());
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Cannot deliver. Order not shipped yet.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " cancelled during processing.");
        order.setState(new CancelledState());
    }
}

class ShippedState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already shipped.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order " + order.getOrderId() +
                           " delivered successfully!");
        order.setState(new DeliveredState());
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order already delivered.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Cannot cancel. Order already delivered.");
    }
}

class CancelledState implements OrderState {
    @Override
    public void confirm(Order order) {
        System.out.println("Order is cancelled. Cannot confirm.");
    }

    @Override
    public void ship(Order order) {
        System.out.println("Order is cancelled. Cannot ship.");
    }

    @Override
    public void deliver(Order order) {
        System.out.println("Order is cancelled. Cannot deliver.");
    }

    @Override
    public void cancel(Order order) {
        System.out.println("Order is already cancelled.");
    }
}

class Order {
    private OrderState currentState;
    private final String orderId;

    public Order(String orderId) {
        this.orderId      = orderId;
        this.currentState = new PendingState();
        System.out.println("Order " + orderId + " created. State: Pending");
    }

    public void setState(OrderState state) {
        this.currentState = state;
    }

    public String getOrderId() { return orderId; }

    public void confirm()  { currentState.confirm(this);  }
    public void ship()     { currentState.ship(this);     }
    public void deliver()  { currentState.deliver(this);  }
    public void cancel()   { currentState.cancel(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Order;

class OrderState {
public:
    virtual void confirm(Order& order) = 0;
    virtual void ship(Order& order) = 0;
    virtual void deliver(Order& order) = 0;
    virtual void cancel(Order& order) = 0;
    virtual ~OrderState() = default;
};

class Order {
    shared_ptr<OrderState> currentState;
    const string orderId;
public:
    Order(const string& orderId);

    void setState(shared_ptr<OrderState> state) {
        currentState = state;
    }

    string getOrderId() const { return orderId; }

    void confirm() { shared_ptr<OrderState> state = currentState; state->confirm(*this); }
    void ship()    { shared_ptr<OrderState> state = currentState; state->ship(*this); }
    void deliver() { shared_ptr<OrderState> state = currentState; state->deliver(*this); }
    void cancel()  { shared_ptr<OrderState> state = currentState; state->cancel(*this); }
};

class DeliveredState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order already delivered." << endl;
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already delivered." << endl;
    }
};

class CancelledState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order is cancelled. Cannot confirm." << endl;
    }

    void ship(Order& order) override {
        cout << "Order is cancelled. Cannot ship." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order is cancelled. Cannot deliver." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order is already cancelled." << endl;
    }
};

class ShippedState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void ship(Order& order) override {
        cout << "Order already shipped." << endl;
    }

    void deliver(Order& order) override {
        cout << "Order " << order.getOrderId() << " delivered successfully!" << endl;
        order.setState(make_shared<DeliveredState>());
    }

    void cancel(Order& order) override {
        cout << "Cannot cancel. Order already shipped." << endl;
    }
};

class ProcessingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order already being processed." << endl;
    }

    void ship(Order& order) override {
        cout << "Order " << order.getOrderId() << " shipped!" << endl;
        order.setState(make_shared<ShippedState>());
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not shipped yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled during processing." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

class PendingState : public OrderState {
public:
    void confirm(Order& order) override {
        cout << "Order " << order.getOrderId() << " confirmed. Now processing." << endl;
        order.setState(make_shared<ProcessingState>());
    }

    void ship(Order& order) override {
        cout << "Cannot ship. Order not confirmed yet." << endl;
    }

    void deliver(Order& order) override {
        cout << "Cannot deliver. Order not confirmed yet." << endl;
    }

    void cancel(Order& order) override {
        cout << "Order " << order.getOrderId() << " cancelled." << endl;
        order.setState(make_shared<CancelledState>());
    }
};

Order::Order(const string& orderId) : currentState(make_shared<PendingState>()), orderId(orderId) {
    cout << "Order " << orderId << " created. State: Pending" << endl;
}

int main() {
    Order order("ORD-001");

    cout << "\n--- Normal Flow ---" << endl;
    order.ship();
    order.confirm();
    order.ship();
    order.cancel();
    order.deliver();
    order.cancel();

    cout << "\n--- Cancel Flow ---" << endl;
    Order order2("ORD-002");
    order2.confirm();
    order2.cancel();
    order2.ship();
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
        Order order = new Order("ORD-001");

        Console.WriteLine("\n--- Normal Flow ---");
        order.Ship();
        order.Confirm();
        order.Ship();
        order.Cancel();
        order.Deliver();
        order.Cancel();

        Console.WriteLine("\n--- Cancel Flow ---");
        Order order2 = new Order("ORD-002");
        order2.Confirm();
        order2.Cancel();
        order2.Ship();
    }
}

interface OrderState
{
    void Confirm(Order order);
    void Ship(Order order);
    void Deliver(Order order);
    void Cancel(Order order);
}

class PendingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " confirmed. Now processing.");
        order.SetState(new ProcessingState());
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Cannot ship. Order not confirmed yet.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not confirmed yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled.");
        order.SetState(new CancelledState());
    }
}

class ProcessingState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already being processed.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " shipped!");
        order.SetState(new ShippedState());
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Cannot deliver. Order not shipped yet.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " cancelled during processing.");
        order.SetState(new CancelledState());
    }
}

class ShippedState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already shipped.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " delivered successfully!");
        order.SetState(new DeliveredState());
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already shipped.");
    }
}

class DeliveredState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order already delivered.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Cannot cancel. Order already delivered.");
    }
}

class CancelledState : OrderState
{
    public void Confirm(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot confirm.");
    }

    public void Ship(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot ship.");
    }

    public void Deliver(Order order)
    {
        Console.WriteLine("Order is cancelled. Cannot deliver.");
    }

    public void Cancel(Order order)
    {
        Console.WriteLine("Order is already cancelled.");
    }
}

class Order
{
    private OrderState currentState;
    private readonly string orderId;

    public Order(string orderId)
    {
        this.orderId = orderId;
        this.currentState = new PendingState();
        Console.WriteLine("Order " + orderId + " created. State: Pending");
    }

    public void SetState(OrderState state)
    {
        this.currentState = state;
    }

    public string GetOrderId() { return orderId; }

    public void Confirm() { currentState.Confirm(this); }
    public void Ship() { currentState.Ship(this); }
    public void Deliver() { currentState.Deliver(this); }
    public void Cancel() { currentState.Cancel(this); }
}

```

**go**

```go
package main

import "fmt"

type OrderState interface {
	confirm(order *Order)
	ship(order *Order)
	deliver(order *Order)
	cancel(order *Order)
}

type PendingState struct{}

func (s *PendingState) confirm(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " confirmed. Now processing.")
	order.setState(&ProcessingState{})
}

func (s *PendingState) ship(order *Order) {
	fmt.Println("Cannot ship. Order not confirmed yet.")
}

func (s *PendingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not confirmed yet.")
}

func (s *PendingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled.")
	order.setState(&CancelledState{})
}

type ProcessingState struct{}

func (s *ProcessingState) confirm(order *Order) {
	fmt.Println("Order already being processed.")
}

func (s *ProcessingState) ship(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " shipped!")
	order.setState(&ShippedState{})
}

func (s *ProcessingState) deliver(order *Order) {
	fmt.Println("Cannot deliver. Order not shipped yet.")
}

func (s *ProcessingState) cancel(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " cancelled during processing.")
	order.setState(&CancelledState{})
}

type ShippedState struct{}

func (s *ShippedState) confirm(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) ship(order *Order) {
	fmt.Println("Order already shipped.")
}

func (s *ShippedState) deliver(order *Order) {
	fmt.Println("Order " + order.getOrderID() + " delivered successfully!")
	order.setState(&DeliveredState{})
}

func (s *ShippedState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already shipped.")
}

type DeliveredState struct{}

func (s *DeliveredState) confirm(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) ship(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) deliver(order *Order) {
	fmt.Println("Order already delivered.")
}

func (s *DeliveredState) cancel(order *Order) {
	fmt.Println("Cannot cancel. Order already delivered.")
}

type CancelledState struct{}

func (s *CancelledState) confirm(order *Order) {
	fmt.Println("Order is cancelled. Cannot confirm.")
}

func (s *CancelledState) ship(order *Order) {
	fmt.Println("Order is cancelled. Cannot ship.")
}

func (s *CancelledState) deliver(order *Order) {
	fmt.Println("Order is cancelled. Cannot deliver.")
}

func (s *CancelledState) cancel(order *Order) {
	fmt.Println("Order is already cancelled.")
}

type Order struct {
	currentState OrderState
	orderID      string
}

func NewOrder(orderID string) *Order {
	o := &Order{currentState: &PendingState{}, orderID: orderID}
	fmt.Println("Order " + orderID + " created. State: Pending")
	return o
}

func (o *Order) setState(state OrderState) {
	o.currentState = state
}

func (o *Order) getOrderID() string { return o.orderID }

func (o *Order) confirm() { o.currentState.confirm(o) }
func (o *Order) ship()    { o.currentState.ship(o) }
func (o *Order) deliver() { o.currentState.deliver(o) }
func (o *Order) cancel()  { o.currentState.cancel(o) }

func main() {
	order := NewOrder("ORD-001")

	fmt.Println("\n--- Normal Flow ---")
	order.ship()
	order.confirm()
	order.ship()
	order.cancel()
	order.deliver()
	order.cancel()

	fmt.Println("\n--- Cancel Flow ---")
	order2 := NewOrder("ORD-002")
	order2.confirm()
	order2.cancel()
	order2.ship()
}

```

**Output**

**java**

```java
Order ORD-001 created. State: Pending

--- Normal Flow ---
Cannot ship. Order not confirmed yet.
Order ORD-001 confirmed. Now processing.
Order ORD-001 shipped!
Cannot cancel. Order already shipped.
Order ORD-001 delivered successfully!
Cannot cancel. Order already delivered.

--- Cancel Flow ---
Order ORD-002 created. State: Pending
Order ORD-002 confirmed. Now processing.
Order ORD-002 cancelled during processing.
Order is cancelled. Cannot ship.
```

By using the State Pattern we transformed a rigid condition-heavy implementation into a clean flexible architecture. Each state class knows exactly what it allows and what it rejects. Adding a new state like `ReturnRequestedState` means creating one new class that implements `OrderState` no existing state classes or the `Order` context need to change.

---

## 5. Practical Example: Traffic Light System

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245811887-099212da.png

Let's reinforce the pattern with a different domain. A traffic light moves through three states Red**, Yellow**, and Green** each with different behavior and its own transition logic.

**javascript**

```javascript
// State Interface
interface TrafficLightState {
    void signal(TrafficLight light);
    void next(TrafficLight light);
}

// Concrete States
class RedState implements TrafficLightState {
    @Override
    public void signal(TrafficLight light) {
        System.out.println("RED — Stop! Do not cross.");
    }

    @Override
    public void next(TrafficLight light) {
        System.out.println("Switching RED → GREEN");
        light.setState(new GreenState());
    }
}

class GreenState implements TrafficLightState {
    @Override
    public void signal(TrafficLight light) {
        System.out.println("GREEN — Go! Safe to cross.");
    }

    @Override
    public void next(TrafficLight light) {
        System.out.println("Switching GREEN → YELLOW");
        light.setState(new YellowState());
    }
}

class YellowState implements TrafficLightState {
    @Override
    public void signal(TrafficLight light) {
        System.out.println("YELLOW — Slow down. Prepare to stop.");
    }

    @Override
    public void next(TrafficLight light) {
        System.out.println("Switching YELLOW → RED");
        light.setState(new RedState());
    }
}

// Context
class TrafficLight {
    private TrafficLightState currentState;

    public TrafficLight() {
        this.currentState = new RedState();
    }

    public void setState(TrafficLightState state) {
        this.currentState = state;
    }

    public void signal() { currentState.signal(this); }
    public void next()   { currentState.next(this);   }
}

// Client
public class Main {
    public static void main(String[] args) {
        TrafficLight light = new TrafficLight();

        for (int i = 0; i < 6; i++) {
            light.signal();
            light.next();
            System.out.println();
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class TrafficLightState(ABC):
    @abstractmethod
    def signal(self, light):
        pass

    @abstractmethod
    def next(self, light):
        pass


class RedState(TrafficLightState):
    def signal(self, light):
        print("RED - Stop! Do not cross.")

    def next(self, light):
        print("Switching RED -> GREEN")
        light.set_state(GreenState())


class GreenState(TrafficLightState):
    def signal(self, light):
        print("GREEN - Go! Safe to cross.")

    def next(self, light):
        print("Switching GREEN -> YELLOW")
        light.set_state(YellowState())


class YellowState(TrafficLightState):
    def signal(self, light):
        print("YELLOW - Slow down. Prepare to stop.")

    def next(self, light):
        print("Switching YELLOW -> RED")
        light.set_state(RedState())


class TrafficLight:
    def __init__(self):
        self.current_state = RedState()

    def set_state(self, state):
        self.current_state = state

    def signal(self):
        self.current_state.signal(self)

    def next(self):
        self.current_state.next(self)


def main():
    light = TrafficLight()

    for i in range(6):
        light.signal()
        light.next()
        print()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TrafficLight light = new TrafficLight();

        for (int i = 0; i < 6; i++) {
            light.signal();
            light.next();
            System.out.println();
        }
    }
}

interface TrafficLightState {
    void signal(TrafficLight light);
    void next(TrafficLight light);
}

class RedState implements TrafficLightState {
    @Override
    public void signal(TrafficLight light) {
        System.out.println("RED - Stop! Do not cross.");
    }

    @Override
    public void next(TrafficLight light) {
        System.out.println("Switching RED -> GREEN");
        light.setState(new GreenState());
    }
}

class GreenState implements TrafficLightState {
    @Override
    public void signal(TrafficLight light) {
        System.out.println("GREEN - Go! Safe to cross.");
    }

    @Override
    public void next(TrafficLight light) {
        System.out.println("Switching GREEN -> YELLOW");
        light.setState(new YellowState());
    }
}

class YellowState implements TrafficLightState {
    @Override
    public void signal(TrafficLight light) {
        System.out.println("YELLOW - Slow down. Prepare to stop.");
    }

    @Override
    public void next(TrafficLight light) {
        System.out.println("Switching YELLOW -> RED");
        light.setState(new RedState());
    }
}

class TrafficLight {
    private TrafficLightState currentState;

    public TrafficLight() {
        this.currentState = new RedState();
    }

    public void setState(TrafficLightState state) {
        this.currentState = state;
    }

    public void signal() { currentState.signal(this); }
    public void next()   { currentState.next(this);   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class TrafficLight;

class TrafficLightState {
public:
    virtual void signal(TrafficLight& light) = 0;
    virtual void next(TrafficLight& light) = 0;
    virtual ~TrafficLightState() = default;
};

class TrafficLight {
    shared_ptr<TrafficLightState> currentState;
public:
    TrafficLight();

    void setState(shared_ptr<TrafficLightState> state) {
        currentState = state;
    }

    void signal() { shared_ptr<TrafficLightState> state = currentState; state->signal(*this); }
    void next()   { shared_ptr<TrafficLightState> state = currentState; state->next(*this); }
};

class RedState : public TrafficLightState {
public:
    void signal(TrafficLight& light) override {
        cout << "RED - Stop! Do not cross." << endl;
    }

    void next(TrafficLight& light) override;
};

class GreenState : public TrafficLightState {
public:
    void signal(TrafficLight& light) override {
        cout << "GREEN - Go! Safe to cross." << endl;
    }

    void next(TrafficLight& light) override;
};

class YellowState : public TrafficLightState {
public:
    void signal(TrafficLight& light) override {
        cout << "YELLOW - Slow down. Prepare to stop." << endl;
    }

    void next(TrafficLight& light) override;
};

void RedState::next(TrafficLight& light) {
    cout << "Switching RED -> GREEN" << endl;
    light.setState(make_shared<GreenState>());
}

void GreenState::next(TrafficLight& light) {
    cout << "Switching GREEN -> YELLOW" << endl;
    light.setState(make_shared<YellowState>());
}

void YellowState::next(TrafficLight& light) {
    cout << "Switching YELLOW -> RED" << endl;
    light.setState(make_shared<RedState>());
}

TrafficLight::TrafficLight() : currentState(make_shared<RedState>()) {}

int main() {
    TrafficLight light;

    for (int i = 0; i < 6; i++) {
        light.signal();
        light.next();
        cout << endl;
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
        TrafficLight light = new TrafficLight();

        for (int i = 0; i < 6; i++)
        {
            light.Signal();
            light.Next();
            Console.WriteLine();
        }
    }
}

interface TrafficLightState
{
    void Signal(TrafficLight light);
    void Next(TrafficLight light);
}

class RedState : TrafficLightState
{
    public void Signal(TrafficLight light)
    {
        Console.WriteLine("RED - Stop! Do not cross.");
    }

    public void Next(TrafficLight light)
    {
        Console.WriteLine("Switching RED -> GREEN");
        light.SetState(new GreenState());
    }
}

class GreenState : TrafficLightState
{
    public void Signal(TrafficLight light)
    {
        Console.WriteLine("GREEN - Go! Safe to cross.");
    }

    public void Next(TrafficLight light)
    {
        Console.WriteLine("Switching GREEN -> YELLOW");
        light.SetState(new YellowState());
    }
}

class YellowState : TrafficLightState
{
    public void Signal(TrafficLight light)
    {
        Console.WriteLine("YELLOW - Slow down. Prepare to stop.");
    }

    public void Next(TrafficLight light)
    {
        Console.WriteLine("Switching YELLOW -> RED");
        light.SetState(new RedState());
    }
}

class TrafficLight
{
    private TrafficLightState currentState;

    public TrafficLight()
    {
        this.currentState = new RedState();
    }

    public void SetState(TrafficLightState state)
    {
        this.currentState = state;
    }

    public void Signal() { currentState.Signal(this); }
    public void Next() { currentState.Next(this); }
}

```

**go**

```go
package main

import "fmt"

type TrafficLightState interface {
	signal(light *TrafficLight)
	next(light *TrafficLight)
}

type RedState struct{}

func (s *RedState) signal(light *TrafficLight) {
	fmt.Println("RED - Stop! Do not cross.")
}

func (s *RedState) next(light *TrafficLight) {
	fmt.Println("Switching RED -> GREEN")
	light.setState(&GreenState{})
}

type GreenState struct{}

func (s *GreenState) signal(light *TrafficLight) {
	fmt.Println("GREEN - Go! Safe to cross.")
}

func (s *GreenState) next(light *TrafficLight) {
	fmt.Println("Switching GREEN -> YELLOW")
	light.setState(&YellowState{})
}

type YellowState struct{}

func (s *YellowState) signal(light *TrafficLight) {
	fmt.Println("YELLOW - Slow down. Prepare to stop.")
}

func (s *YellowState) next(light *TrafficLight) {
	fmt.Println("Switching YELLOW -> RED")
	light.setState(&RedState{})
}

type TrafficLight struct {
	currentState TrafficLightState
}

func NewTrafficLight() *TrafficLight {
	return &TrafficLight{currentState: &RedState{}}
}

func (t *TrafficLight) setState(state TrafficLightState) {
	t.currentState = state
}

func (t *TrafficLight) signal() { t.currentState.signal(t) }
func (t *TrafficLight) next()   { t.currentState.next(t) }

func main() {
	light := NewTrafficLight()

	for i := 0; i < 6; i++ {
		light.signal()
		light.next()
		fmt.Println()
	}
}

```

**Output**

**java**

```java
RED - Stop! Do not cross.
Switching RED -> GREEN

GREEN - Go! Safe to cross.
Switching GREEN -> YELLOW

YELLOW - Slow down. Prepare to stop.
Switching YELLOW -> RED

RED - Stop! Do not cross.
Switching RED -> GREEN

GREEN - Go! Safe to cross.
Switching GREEN -> YELLOW

YELLOW - Slow down. Prepare to stop.
Switching YELLOW -> RED
```

Each state knows exactly what it does and when to hand off to the next one. The`TrafficLight`context never checks which state it is in it just delegates. Adding a`FlashingRedState`for emergencies means one new class nothing existing changes.
