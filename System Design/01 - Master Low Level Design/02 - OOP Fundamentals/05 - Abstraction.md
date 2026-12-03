# Abstraction

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/abstraction

**Encapsulation** (the previous topic) hides an object’s raw data behind validated methods. **Abstraction** is a different, related idea: hiding **implementation complexity** and exposing only the essential "what," not the messy "how."

These two are constantly confused because good classes use both together, but they solve different problems, and interviewers love asking candidates to tell them apart precisely.

---

## 1. Introduction & Why It Matters

**Abstraction** means exposing only the essential features of something, and hiding the complicated details behind a simple interface. The person using it only needs to know WHAT it does, never HOW it does it internally.

Without abstraction, every piece of code that wanted to accept a payment would need to know the exact details of credit card networks, UPI handle resolution, and bank APIs, and that code would break every time any of those details changed. Abstraction lets client code depend on a stable, simple "shape" (process a payment) while the messy specifics stay hidden and swappable underneath.

---

## 2. Real-Life Analogy

![A driver turning a steering wheel without knowing the hydraulic mechanism hidden underneath](../images/abstraction/1784884617353-295935338.png)

When you drive a car, you turn the steering wheel and the car turns. You do not need to understand the hydraulic rack-and-pinion mechanism translating that turn into wheel movement, the wheel gives you a simple interface to a genuinely complex system.

![Pressing a TV remote power button without knowing the infrared signal encoding hidden underneath](../images/abstraction/1784884619246-562192025.png)

A TV remote works the same way: you press "power," you do not need to know the infrared signal protocol being encoded and transmitted. The button is the abstraction, the signal encoding is the hidden implementation detail.

---

## 3. Problem It Solves & Definition

Abstraction solves the problem of **overwhelming complexity**. If every piece of code that used a payment system had to understand every payment method’s internal details, the codebase would become impossible to change safely, adding a new payment method would risk breaking every place that already used the old ones.

> **Definition**
> 
> Abstraction is the practice of exposing only the essential behavior of a component through a simple, stable interface, while hiding the complexity of how that behavior is actually implemented. In simple terms: show what something does, hide how it does it.

---

## 4. Key Terminology

- **Abstraction:** exposing essential behavior while hiding implementation complexity.
- **Interface:** a contract describing WHAT methods exist, with no implementation at all.
- **Abstract class:** a class that can define some shared behavior but leaves other methods unimplemented for subclasses to fill in.
- **Implementation detail:** the specific, hidden logic behind an abstraction, free to change without affecting callers.
- **Abstraction layer:** a boundary in a system where callers depend only on a simple interface, never on what is underneath it.

---

## 5. Visual Diagram

![Client code depending only on the PaymentProcessor interface, with two hidden implementations underneath](../images/abstraction/1784884620801-778077842.png)

Client code only ever talks to the PaymentProcessor interface. It has no idea whether it is really talking to a CreditCardPayment or a UpiPayment, and it does not need to, that is the entire point.

![Abstraction hiding complexity and encapsulation hiding data, both feeding into one well-designed class](../images/abstraction/1784884622594-713571548.png)

Here is the cleanest way to keep the two ideas apart: **abstraction hides complexity** (what happens inside process()), while **encapsulation hides data** (like the private balance field from the last topic). A well-designed class typically uses both at once.

---

## 6. Syntax & Code Example

An abstraction is usually written as an interface (no implementation at all) or an abstract class (some shared implementation, some left blank):

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentProcessor processor = new CardPayment();
        processor.process(100);
    }
}

interface PaymentProcessor {
    void process(double amount); // no body: just the WHAT
}

class CardPayment implements PaymentProcessor {
    public void process(double amount) {
        System.out.println("Processing $" + amount + " via card");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount):
        pass  # no body: just the WHAT


class CardPayment(PaymentProcessor):
    def process(self, amount):
        print(f"Processing ${float(amount)} via card")


if __name__ == "__main__":
    processor = CardPayment()
    processor.process(100)
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
using namespace std;

class PaymentProcessor {
public:
    virtual void process(double amount) = 0; // no body: just the WHAT
    virtual ~PaymentProcessor() {}
};

class CardPayment : public PaymentProcessor {
public:
    void process(double amount) override {
        cout << fixed << setprecision(1) << "Processing $" << amount << " via card" << endl;
    }
};

int main() {
    PaymentProcessor* processor = new CardPayment();
    processor->process(100);
    delete processor;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface PaymentProcessor
{
    void Process(double amount); // no body: just the WHAT
}

class CardPayment : PaymentProcessor
{
    public void Process(double amount)
    {
        Console.WriteLine("Processing $" + amount.ToString("0.0", CultureInfo.InvariantCulture) + " via card");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessor processor = new CardPayment();
        processor.Process(100);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type PaymentProcessor interface {
	Process(amount float64) // no body: just the WHAT
}

type CardPayment struct{}

func (c CardPayment) Process(amount float64) {
	fmt.Println("Processing $" + strconv.FormatFloat(amount, 'f', 1, 64) + " via card")
}

func main() {
	var processor PaymentProcessor = CardPayment{}
	processor.Process(100)
}
```

This example defines one PaymentProcessor abstraction with two completely different implementations, and a checkout() function that works with either one without ever knowing which:

**java**

```java
public class Main {
    // This method knows NOTHING about CreditCardPayment or UpiPayment specifically
    static void checkout(PaymentProcessor processor, double amount) {
        processor.process(amount);
    }

    public static void main(String[] args) {
        PaymentProcessor processor1 = new CreditCardPayment(); // client only knows the interface
        PaymentProcessor processor2 = new UpiPayment();

        checkout(processor1, 250.0);
        checkout(processor2, 99.0);
    }
}

interface PaymentProcessor {
    void process(double amount); // WHAT every processor can do, not HOW
}

// Hidden complexity lives inside each implementation, not in the interface
class CreditCardPayment implements PaymentProcessor {
    @Override
    public void process(double amount) {
        // card validation, bank network calls, fraud checks all hidden here
        System.out.println("Processing $" + amount + " via Credit Card");
    }
}

class UpiPayment implements PaymentProcessor {
    @Override
    public void process(double amount) {
        // UPI handle resolution, bank server round-trip all hidden here
        System.out.println("Processing $" + amount + " via UPI");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount):
        pass  # WHAT every processor can do, not HOW


# Hidden complexity lives inside each implementation, not in the interface
class CreditCardPayment(PaymentProcessor):
    def process(self, amount):
        # card validation, bank network calls, fraud checks all hidden here
        print(f"Processing ${float(amount)} via Credit Card")


class UpiPayment(PaymentProcessor):
    def process(self, amount):
        # UPI handle resolution, bank server round-trip all hidden here
        print(f"Processing ${float(amount)} via UPI")


def checkout(processor, amount):
    # This function knows NOTHING about CreditCardPayment or UpiPayment specifically
    processor.process(amount)


if __name__ == "__main__":
    processor1 = CreditCardPayment()  # client only knows the interface
    processor2 = UpiPayment()

    checkout(processor1, 250.0)
    checkout(processor2, 99.0)
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
using namespace std;

class PaymentProcessor {
public:
    virtual void process(double amount) = 0; // pure virtual: WHAT, not HOW
    virtual ~PaymentProcessor() {}
};

// Hidden complexity lives inside each implementation, not in the interface
class CreditCardPayment : public PaymentProcessor {
public:
    void process(double amount) override {
        // card validation, bank network calls, fraud checks all hidden here
        cout << fixed << setprecision(1) << "Processing $" << amount << " via Credit Card" << endl;
    }
};

class UpiPayment : public PaymentProcessor {
public:
    void process(double amount) override {
        // UPI handle resolution, bank server round-trip all hidden here
        cout << fixed << setprecision(1) << "Processing $" << amount << " via UPI" << endl;
    }
};

// This function knows NOTHING about CreditCardPayment or UpiPayment specifically
void checkout(PaymentProcessor* processor, double amount) {
    processor->process(amount);
}

int main() {
    PaymentProcessor* processor1 = new CreditCardPayment(); // client only knows the interface
    PaymentProcessor* processor2 = new UpiPayment();

    checkout(processor1, 250.0);
    checkout(processor2, 99.0);

    delete processor1;
    delete processor2;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface PaymentProcessor
{
    void Process(double amount); // WHAT every processor can do, not HOW
}

// Hidden complexity lives inside each implementation, not in the interface
class CreditCardPayment : PaymentProcessor
{
    public void Process(double amount)
    {
        // card validation, bank network calls, fraud checks all hidden here
        Console.WriteLine("Processing $" + amount.ToString("0.0", CultureInfo.InvariantCulture) + " via Credit Card");
    }
}

class UpiPayment : PaymentProcessor
{
    public void Process(double amount)
    {
        // UPI handle resolution, bank server round-trip all hidden here
        Console.WriteLine("Processing $" + amount.ToString("0.0", CultureInfo.InvariantCulture) + " via UPI");
    }
}

public class Program
{
    // This method knows NOTHING about CreditCardPayment or UpiPayment specifically
    static void Checkout(PaymentProcessor processor, double amount)
    {
        processor.Process(amount);
    }

    public static void Main(string[] args)
    {
        PaymentProcessor processor1 = new CreditCardPayment(); // client only knows the interface
        PaymentProcessor processor2 = new UpiPayment();

        Checkout(processor1, 250.0);
        Checkout(processor2, 99.0);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type PaymentProcessor interface {
	Process(amount float64) // WHAT every processor can do, not HOW
}

// Hidden complexity lives inside each implementation, not in the interface
type CreditCardPayment struct{}

func (c CreditCardPayment) Process(amount float64) {
	// card validation, bank network calls, fraud checks all hidden here
	fmt.Println("Processing $" + strconv.FormatFloat(amount, 'f', 1, 64) + " via Credit Card")
}

type UpiPayment struct{}

func (u UpiPayment) Process(amount float64) {
	// UPI handle resolution, bank server round-trip all hidden here
	fmt.Println("Processing $" + strconv.FormatFloat(amount, 'f', 1, 64) + " via UPI")
}

// This function knows NOTHING about CreditCardPayment or UpiPayment specifically
func checkout(processor PaymentProcessor, amount float64) {
	processor.Process(amount)
}

func main() {
	var processor1 PaymentProcessor = CreditCardPayment{} // client only knows the interface
	var processor2 PaymentProcessor = UpiPayment{}

	checkout(processor1, 250.0)
	checkout(processor2, 99.0)
}
```

---

## 7. Code Breakdown

- **interface PaymentProcessor { void process(double amount); }** declares WHAT every payment processor can do, with zero implementation details.
- **CreditCardPayment** and **UpiPayment** each implement process() completely differently, all of that complexity is hidden inside the class, never visible to callers.
- **checkout(PaymentProcessor processor, double amount)** is written entirely against the interface type, this method would not need to change even if a third payment method were added tomorrow.
- **PaymentProcessor processor1 = new CreditCardPayment();** the variable’s declared type is the abstraction, only its actual runtime value is the concrete implementation.

---

## 8. Dry Run & Runtime Behavior

![Two checkout calls, each resolving to a different implementation’s process method](../images/abstraction/1784884624134-376249083.png)

Here is exactly which method actually runs for each call:

| Step | Call | What actually runs |
|---|---|---|
| 1 | checkout(processor1, 250.0) | processor1 is really a CreditCardPayment, so CreditCardPayment.process(250.0) runs |
| 2 | checkout(processor2, 99.0) | processor2 is really a UpiPayment, so UpiPayment.process(99.0) runs |

checkout() itself never branches on which type it received, the correct behavior is selected automatically based on what object actually got passed in.

---

## 9. Behind the Scenes (Dynamic Dispatch)

![The runtime checking the object’s real class to decide which process method to actually call](../images/abstraction/1784884625652-735220720.png)

When checkout() calls processor.process(amount), the compiler only knows processor’s declared type is PaymentProcessor. At runtime, the JVM looks at the object’s **actual** class (CreditCardPayment or UpiPayment) and calls that specific class’s version of process(). This mechanism is called **dynamic dispatch**, and it is precisely what makes abstraction possible: the same line of calling code can trigger genuinely different behavior depending on what object is actually behind the reference.

---

## 10. Real-World Use Cases & Industry Examples

![Abstraction hiding implementation complexity across e-commerce, banking, social and gaming domains](../images/abstraction/1784884627375-511660262.png)

- **E-commerce:** a PaymentProcessor abstraction hides whether a purchase is really going through a card, a wallet, or UPI.
- **Banking:** a NotificationSender abstraction hides whether an alert is really sent by SMS, email, or a push notification.
- **Social Media:** a FeedRanker abstraction hides the actual ranking algorithm, which can be swapped or A/B tested without touching the code that displays the feed.
- **Gaming:** a Renderer abstraction hides whether a scene is actually drawn with 2D sprites or a full 3D engine.

This same principle underlies entire platform-level APIs, not just single interfaces:

![Application code using the JDBC interface without knowing whether MySQL or Postgres is running underneath](../images/abstraction/1784884628875-656282853.png)

**JDBC** is a textbook abstraction: application code writes SQL against the same JDBC interface regardless of whether the real database underneath is MySQL, Postgres, or something else entirely, the driver-specific complexity is completely hidden behind that one interface.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| New implementations can be added without changing any code that depends on the abstraction. | An overly generic abstraction can hide details callers actually needed to know, like performance characteristics. |
| Client code stays simple, small, and stable even as underlying complexity grows. | Too many abstraction layers can make a codebase harder to trace and debug. |
| Different implementations can be swapped or tested independently behind the same interface. | Designing the right abstraction upfront is hard, a poorly chosen interface can force awkward workarounds later. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Confusing abstraction with encapsulation, remember: abstraction hides complexity/implementation, encapsulation hides data.
- Writing an interface with too many methods, forcing every implementation to provide behavior it does not naturally need.
- Letting implementation details leak through the abstraction, like a method name that only makes sense for one specific implementation.
- Creating an abstraction before there are at least two real implementations that need it, premature abstraction is often worse than no abstraction.

### 12.2 Best Practices

- Design interfaces around what callers actually need to do, not around how any one implementation happens to work.
- Keep abstractions small and focused, a PaymentProcessor should process payments, not also send receipts or update inventory.
- Name interface methods in terms of intent (process, notify) rather than implementation mechanics (sendHttpRequestToBank).
- Introduce an abstraction once a second real implementation appears, not speculatively before one exists.

---

## 13. Key Takeaways & Cheat Sheet

- Abstraction hides implementation complexity and exposes only essential behavior through a simple interface.
- It is distinct from encapsulation: abstraction hides HOW something works, encapsulation hides an object’s raw DATA.
- Interfaces and abstract classes are the usual tools for building an abstraction in Java.
- Dynamic dispatch is what lets the same calling code correctly trigger different behavior depending on the real object behind an interface reference.
- Good abstractions let new implementations be added without touching any code that depends on the interface.

| Term | One-line meaning |
|---|---|
| Abstraction | Hiding complexity, exposing only essential behavior |
| Interface | A pure contract: WHAT, with no implementation |
| Abstract class | Partly implemented, leaves the rest for subclasses |
| Dynamic dispatch | Runtime selection of which implementation actually runs |

> **Interview tip**
> 
> If asked "what is the difference between abstraction and encapsulation," the fastest correct answer is: abstraction hides implementation complexity behind a simple interface (the what, not the how), while encapsulation hides an object’s internal data behind validated access methods, they are complementary, not the same thing.
