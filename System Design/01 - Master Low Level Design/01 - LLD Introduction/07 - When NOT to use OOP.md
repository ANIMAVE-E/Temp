# When NOT to use OOP

*Master Low Level Design › LLD Introduction*

Source: https://algorithmxlr8.io/lld/when-not-to-use-oop

OOP is powerful but it is not always the right tool. Forcing everything into classes and objects when the problem doesn't call for it creates unnecessary complexity, harder-to-read code, and bugs that wouldn't exist otherwise.

---

## 1. The Trap most developers fall into

When you learn OOP well, everything starts to look like a candidate for a class. A utility function becomes a `UtilityManager`.

A config file becomes a `ConfigurationService`. A simple data record becomes an object with a dozen methods it doesn't need.

This is sometimes called **overengineering** and it's one of the most common mistakes in software design.

The question is never "***can I use OOP here?***" the answer to that is almost always yes. The question is "does OOP make this *simpler or more complex*?"

> **THE RULE OF THUMB:** If adding a class requires more explanation than the problem itself, you don't need the class. Complexity you introduce must earn its keep by making the overall system cleaner not just more "**structured-looking.**"

---

## 2. The 6 situations where OOP hurts more than it helps

OOP is a powerful tool but like every tool in software engineering, using it everywhere often creates more complexity than clarity.

#### 1. Simple data transformations and pipelines

When all you're doing is taking some data in, transforming it, and sending it out there are no entities, no shared state, no identity. A class would just be a wrapper around one or two functions that don't belong together.

- OOP UNNECESSARY CLASS**

A `TaxCalculator` class with one method that takes a number and returns a number. You never store state. You never extend it. The class adds zero value.

- BETTER PURE FUNCTION**

Just write `calculateTax(amount, rate)`. One line, instantly testable, no instantiation, no boilerplate, no confusion about which instance to use.

**javascript**

```javascript
// Simple and clear
public class Main {

    static double calculateTax(double amount, double rate) {
        return amount * rate;
    }

    public static void main(String[] args) {
        double result = calculateTax(100, 0.18);
        System.out.println(result);
    }
}
```

**python**

```python
# Simple and clear
def calculate_tax(amount: float, rate: float) -> float:
    return amount * rate


if __name__ == "__main__":
    result = calculate_tax(100, 0.18)
    print(result)
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>

// Simple and clear
double calculateTax(double amount, double rate) {
    return amount * rate;
}

int main() {
    double result = calculateTax(100, 0.18);
    std::cout << std::fixed << std::setprecision(1) << result << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static double CalculateTax(double amount, double rate)
    {
        return amount * rate;
    }

    static void Main(string[] args)
    {
        double result = CalculateTax(100, 0.18);
        Console.WriteLine(result.ToString("0.0", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

func calculateTax(amount float64, rate float64) float64 {
	return amount * rate
}

func main() {
	result := calculateTax(100, 0.18)
	fmt.Printf("%.1f\n", result)
}
```

---

#### 2: Scripts and one-off automation tasks

A script that runs once, does a job, and exits doesn't need a class hierarchy. Renaming 500 files, migrating a database, generating a report — these are sequential steps, not entities with state and behaviour. OOP adds ceremony without benefit.

> **THE TELL: **If your class is instantiated exactly once, used immediately, and never referenced again it's a function wearing a costume. Remove the class, keep the logic.

---

3. Highly concurrent and parallel systems

OOP objects hold mutable state. When multiple threads access and modify that state simultaneously, you get race conditions, deadlocks, and bugs that only appear on production under load the worst kind.

Functional approaches that avoid shared mutable state are dramatically safer in concurrent systems. Immutable data can be read by 1000 threads simultaneously without any locking.

- OOP RISK**

Two threads call `order.updateStatus()`simultaneously. Without careful locking, both read the old status, both write, and one write is silently lost.

- FUNCTIONAL SAFETY**

Instead of mutating the order, return a new order with the updated status. Neither thread touches shared memory no race, no lock needed.

---

4. Data-heavy ML and scientific computing

Machine learning pipelines, signal processing, numerical computations these are overwhelmingly about applying mathematical transformations to arrays of numbers. The "entities" are matrices and tensors, not objects with rich behaviour.

Libraries like NumPy, Pandas, and TensorFlow are designed around functional-style operations precisely because that's what the problem domain calls for.

Wrapping these in OOP abstractions usually just gets in the way.

> **Note**
> 
> **REAL WORLD EXAMPLE**
> 
> **A Python ML pipeline: **load data → normalise → train → evaluate. These are transformations, not objects. The most readable version is a sequence of function calls not a `DataLoader`, `Normaliser`, `Trainer` class hierarchy.

---

5. Premature abstraction, designing for imaginary future requirements

OOP encourages thinking about extension points and polymorphism. That's valuable when you actually need them. The trap is building elaborate class hierarchies for requirements you don't have yet and may never have.

You build a `NotificationStrategy` interface, three implementations, a factory, and an abstract base class for a system that currently sends exactly one type of email. That's six files for one `sendEmail()` call.

- THE IMAGINARY EXTENSIBILITY TRAP**

"***We might need to support SMS someday.***" So you build the entire Strategy pattern now. Someday doesn't come. The code rotts and confuses every new engineer who reads it.

- THE RIGHT APPROACH**

Build for what you need now. Refactor when the requirement actually arrives. Clean, simple code is far easier to extend later than over-abstracted code added prematurely.

> **YAGNI: YOU AIN'T GONNA NEED IT: **One of the most important principles in software. Don't add complexity for requirements you don't have. The cost of wrong abstractions is higher than the cost of refactoring when the time comes.

---

6. Configuration and plain data records

A config object database URL, API keys, port numbers is just data. It doesn't have behaviour, it doesn't have identity, it doesn't change over time. Wrapping it in a class with getters and setters adds lines of code without adding clarity.

**javascript**

```javascript
// OOP overkill for config
class DatabaseConfig {
    private String host;
    private int port;

    public DatabaseConfig(String host, int port) {
        this.host = host;
        this.port = port;
    }

    public String getHost() {
        return host;
    }

    public int getPort() {
        return port;
    }
}

public class Main {
    public static void main(String[] args) {
        DatabaseConfig config = new DatabaseConfig("localhost", 5432);

        System.out.println(config.getHost());
        System.out.println(config.getPort());
    }
}
```

**python**

```python
# OOP overkill for config
class DatabaseConfig:
    def __init__(self, host: str, port: int):
        self.host = host
        self.port = port


if __name__ == "__main__":
    config = DatabaseConfig("localhost", 5432)

    print(config.host)
    print(config.port)
```

**java**

```java
// OOP overkill for config
public class Main {
    public static void main(String[] args) {
        DatabaseConfig config = new DatabaseConfig("localhost", 5432);

        System.out.println(config.getHost());
        System.out.println(config.getPort());
    }
}

class DatabaseConfig {
    private String host;
    private int port;

    public DatabaseConfig(String host, int port) {
        this.host = host;
        this.port = port;
    }

    public String getHost() {
        return host;
    }

    public int getPort() {
        return port;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>

// OOP overkill for config
class DatabaseConfig {
public:
    DatabaseConfig(std::string host, int port)
        : host_(std::move(host)), port_(port) {}

    std::string getHost() const { return host_; }
    int getPort() const { return port_; }

private:
    std::string host_;
    int port_;
};

int main() {
    DatabaseConfig config("localhost", 5432);

    std::cout << config.getHost() << std::endl;
    std::cout << config.getPort() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

class DatabaseConfig
{
    private string host;
    private int port;

    public DatabaseConfig(string host, int port)
    {
        this.host = host;
        this.port = port;
    }

    public string GetHost()
    {
        return host;
    }

    public int GetPort()
    {
        return port;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        DatabaseConfig config = new DatabaseConfig("localhost", 5432);

        Console.WriteLine(config.GetHost());
        Console.WriteLine(config.GetPort());
    }
}
```

**go**

```go
package main

import "fmt"

type DatabaseConfig struct {
	host string
	port int
}

func NewDatabaseConfig(host string, port int) *DatabaseConfig {
	return &DatabaseConfig{host: host, port: port}
}

func (c *DatabaseConfig) GetHost() string {
	return c.host
}

func (c *DatabaseConfig) GetPort() int {
	return c.port
}

func main() {
	config := NewDatabaseConfig("localhost", 5432)

	fmt.Println(config.GetHost())
	fmt.Println(config.GetPort())
}
```

---

## 3. The decision diagram

Before reaching for a class, run through this quick check.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/7f804b09-a0d5-455a-b08a-e119818ac859.png

The bottom line

OOP shines when your problem has real-world entities with identity, state, and behaviour orders, users, payments, drivers. It struggles when the problem is just a sequence of transformations, a config record, or a one-time script.

- USE OOP WHEN**

The problem has entities with identity and changing state. Multiple parts of the codebase need to interact with the same concept. The system will grow and be maintained by a team.

- SKIP OOP WHEN**

You're transforming data without storing state. The logic runs once and exits. You're in a concurrent system where shared mutable state is dangerous. The abstraction would outlive its usefulness.

> **THE EXPERT INSTINCT:** Senior engineers default to the simplest thing that works. They reach for a class when the problem genuinely calls for one not because they know OOP, but because they know when not to use it. That discernment is what separates a good engineer from a great one.
