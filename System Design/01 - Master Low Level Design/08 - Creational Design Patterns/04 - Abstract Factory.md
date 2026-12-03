# Abstract Factory

*Master Low Level Design › Creational Design Patterns*

Source: https://algorithmxlr8.io/lld/abstract-factory

Imagine you are building an app that needs to run on two different cloud platforms AWS and Azure.

Each platform has its own set of services. AWS has S3 for storage, RDS for database, and EC2 for computing. Azure has Blob Storage, Cosmos DB, and Virtual Machines.

The rule is simple **everything must come from the same platform.** You cannot mix AWS storage with Azure database. That would break everything.

Now imagine doing this without a pattern:

**javascript**

```javascript
if (platform.equals("AWS")) {
    storage  = new AWSS3();
    database = new AWSDatabase();
    compute  = new AWSEC2();
} else if (platform.equals("Azure")) {
    storage  = new AzureBlob();
    database = new AzureCosmos();
    compute  = new AzureVM();
}
```

**python**

```python
class AWSS3:
    pass


class AWSDatabase:
    pass


class AWSEC2:
    pass


class AzureBlob:
    pass


class AzureCosmos:
    pass


class AzureVM:
    pass


if __name__ == "__main__":
    platform = "AWS"

    if platform == "AWS":
        storage = AWSS3()
        database = AWSDatabase()
        compute = AWSEC2()
    elif platform == "Azure":
        storage = AzureBlob()
        database = AzureCosmos()
        compute = AzureVM()

    print(f"Provisioned for {platform}: "
          f"{type(storage).__name__}, {type(database).__name__}, {type(compute).__name__}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String platform = "AWS";
        Object storage = null;
        Object database = null;
        Object compute = null;

        if (platform.equals("AWS")) {
            storage  = new AWSS3();
            database = new AWSDatabase();
            compute  = new AWSEC2();
        } else if (platform.equals("Azure")) {
            storage  = new AzureBlob();
            database = new AzureCosmos();
            compute  = new AzureVM();
        }

        System.out.println("Provisioned for " + platform + ": " +
                storage.getClass().getSimpleName() + ", " +
                database.getClass().getSimpleName() + ", " +
                compute.getClass().getSimpleName());
    }
}

class AWSS3 {}
class AWSDatabase {}
class AWSEC2 {}
class AzureBlob {}
class AzureCosmos {}
class AzureVM {}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class AWSS3 {};
class AWSDatabase {};
class AWSEC2 {};
class AzureBlob {};
class AzureCosmos {};
class AzureVM {};

int main() {
    string platform = "AWS";
    string storageName, databaseName, computeName;

    if (platform == "AWS") {
        storageName = "AWSS3";
        databaseName = "AWSDatabase";
        computeName = "AWSEC2";
    } else if (platform == "Azure") {
        storageName = "AzureBlob";
        databaseName = "AzureCosmos";
        computeName = "AzureVM";
    }

    cout << "Provisioned for " << platform << ": "
         << storageName << ", " << databaseName << ", " << computeName << endl;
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
        string platform = "AWS";
        object storage = null;
        object database = null;
        object compute = null;

        if (platform == "AWS")
        {
            storage = new AWSS3();
            database = new AWSDatabase();
            compute = new AWSEC2();
        }
        else if (platform == "Azure")
        {
            storage = new AzureBlob();
            database = new AzureCosmos();
            compute = new AzureVM();
        }

        Console.WriteLine("Provisioned for " + platform + ": " +
                storage.GetType().Name + ", " +
                database.GetType().Name + ", " +
                compute.GetType().Name);
    }
}

class AWSS3 { }
class AWSDatabase { }
class AWSEC2 { }
class AzureBlob { }
class AzureCosmos { }
class AzureVM { }

```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

type AWSS3 struct{}
type AWSDatabase struct{}
type AWSEC2 struct{}
type AzureBlob struct{}
type AzureCosmos struct{}
type AzureVM struct{}

func typeName(v interface{}) string {
	return reflect.TypeOf(v).Name()
}

func main() {
	platform := "AWS"
	var storage, database, compute interface{}

	if platform == "AWS" {
		storage = AWSS3{}
		database = AWSDatabase{}
		compute = AWSEC2{}
	} else if platform == "Azure" {
		storage = AzureBlob{}
		database = AzureCosmos{}
		compute = AzureVM{}
	}

	fmt.Println("Provisioned for " + platform + ": " +
		typeName(storage) + ", " +
		typeName(database) + ", " +
		typeName(compute))
}

```

This works for two platforms. But what happens when you add GCP? Or Oracle Cloud? You keep adding more `if-else`blocks. Every change risks breaking existing code.

This is the problem **Abstract Factory** solves.

Instead of scattered `if-else` blocks, you create one factory per platform. Each factory is responsible for creating its own complete, consistent set of services.

> **One factory. One platform. Everything consistent.**

It is useful when:

- Objects must always belong to the same family.
- You need to support multiple environments or configurations.
- You want to add new families without touching existing code.

Let's build it step by step.

---

## 1. The Problem: Delivery System

Imagine you are building an app that supports two delivery types **Standard** and **Express**.

Each delivery type has its own Packaging, Shipping, and Invoice. Everything must match. Standard packaging with Express shipping would cause billing errors and wrong delivery times.

---

#### Naive Implementation

**Standard Delivery Components**

**javascript**

```javascript
class StandardPackaging {
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping {
    public void ship() {
        System.out.println("Shipping via standard postal service — 5 to 7 days");
    }
}

class StandardInvoice {
    public void generate() {
        System.out.println("Generating standard invoice — base delivery charge");
    }
}
```

**python**

```python
class StandardPackaging:
    def pack(self):
        print("Packing in standard brown box")


class StandardShipping:
    def ship(self):
        print("Shipping via standard postal service - 5 to 7 days")


class StandardInvoice:
    def generate(self):
        print("Generating standard invoice - base delivery charge")


if __name__ == "__main__":
    pkg = StandardPackaging()
    ship = StandardShipping()
    inv = StandardInvoice()
    pkg.pack()
    ship.ship()
    inv.generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        StandardPackaging pkg = new StandardPackaging();
        StandardShipping ship = new StandardShipping();
        StandardInvoice inv = new StandardInvoice();
        pkg.pack();
        ship.ship();
        inv.generate();
    }
}

class StandardPackaging {
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping {
    public void ship() {
        System.out.println("Shipping via standard postal service - 5 to 7 days");
    }
}

class StandardInvoice {
    public void generate() {
        System.out.println("Generating standard invoice - base delivery charge");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class StandardPackaging {
public:
    void pack() { cout << "Packing in standard brown box" << endl; }
};

class StandardShipping {
public:
    void ship() { cout << "Shipping via standard postal service - 5 to 7 days" << endl; }
};

class StandardInvoice {
public:
    void generate() { cout << "Generating standard invoice - base delivery charge" << endl; }
};

int main() {
    StandardPackaging pkg;
    StandardShipping ship;
    StandardInvoice inv;
    pkg.pack();
    ship.ship();
    inv.generate();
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
        StandardPackaging pkg = new StandardPackaging();
        StandardShipping ship = new StandardShipping();
        StandardInvoice inv = new StandardInvoice();
        pkg.Pack();
        ship.Ship();
        inv.Generate();
    }
}

class StandardPackaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in standard brown box");
    }
}

class StandardShipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via standard postal service - 5 to 7 days");
    }
}

class StandardInvoice
{
    public void Generate()
    {
        Console.WriteLine("Generating standard invoice - base delivery charge");
    }
}

```

**go**

```go
package main

import "fmt"

type StandardPackaging struct{}

func (p *StandardPackaging) Pack() {
	fmt.Println("Packing in standard brown box")
}

type StandardShipping struct{}

func (p *StandardShipping) Ship() {
	fmt.Println("Shipping via standard postal service - 5 to 7 days")
}

type StandardInvoice struct{}

func (p *StandardInvoice) Generate() {
	fmt.Println("Generating standard invoice - base delivery charge")
}

func main() {
	pkg := &StandardPackaging{}
	ship := &StandardShipping{}
	inv := &StandardInvoice{}
	pkg.Pack()
	ship.Ship()
	inv.Generate()
}

```

**Express Delivery Components**

**javascript**

```javascript
class ExpressPackaging {
    public void pack() {
        System.out.println("Packing in secure express courier bag");
    }
}

class ExpressShipping {
    public void ship() {
        System.out.println("Shipping via express courier — same day delivery");
    }
}

class ExpressInvoice {
    public void generate() {
        System.out.println("Generating express invoice — premium delivery charge");
    }
}
```

**python**

```python
class ExpressPackaging:
    def pack(self):
        print("Packing in secure express courier bag")


class ExpressShipping:
    def ship(self):
        print("Shipping via express courier - same day delivery")


class ExpressInvoice:
    def generate(self):
        print("Generating express invoice - premium delivery charge")


if __name__ == "__main__":
    pkg = ExpressPackaging()
    ship = ExpressShipping()
    inv = ExpressInvoice()
    pkg.pack()
    ship.ship()
    inv.generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ExpressPackaging pkg = new ExpressPackaging();
        ExpressShipping ship = new ExpressShipping();
        ExpressInvoice inv = new ExpressInvoice();
        pkg.pack();
        ship.ship();
        inv.generate();
    }
}

class ExpressPackaging {
    public void pack() {
        System.out.println("Packing in secure express courier bag");
    }
}

class ExpressShipping {
    public void ship() {
        System.out.println("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice {
    public void generate() {
        System.out.println("Generating express invoice - premium delivery charge");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class ExpressPackaging {
public:
    void pack() { cout << "Packing in secure express courier bag" << endl; }
};

class ExpressShipping {
public:
    void ship() { cout << "Shipping via express courier - same day delivery" << endl; }
};

class ExpressInvoice {
public:
    void generate() { cout << "Generating express invoice - premium delivery charge" << endl; }
};

int main() {
    ExpressPackaging pkg;
    ExpressShipping ship;
    ExpressInvoice inv;
    pkg.pack();
    ship.ship();
    inv.generate();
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
        ExpressPackaging pkg = new ExpressPackaging();
        ExpressShipping ship = new ExpressShipping();
        ExpressInvoice inv = new ExpressInvoice();
        pkg.Pack();
        ship.Ship();
        inv.Generate();
    }
}

class ExpressPackaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in secure express courier bag");
    }
}

class ExpressShipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice
{
    public void Generate()
    {
        Console.WriteLine("Generating express invoice - premium delivery charge");
    }
}

```

**go**

```go
package main

import "fmt"

type ExpressPackaging struct{}

func (p *ExpressPackaging) Pack() {
	fmt.Println("Packing in secure express courier bag")
}

type ExpressShipping struct{}

func (p *ExpressShipping) Ship() {
	fmt.Println("Shipping via express courier - same day delivery")
}

type ExpressInvoice struct{}

func (p *ExpressInvoice) Generate() {
	fmt.Println("Generating express invoice - premium delivery charge")
}

func main() {
	pkg := &ExpressPackaging{}
	ship := &ExpressShipping{}
	inv := &ExpressInvoice{}
	pkg.Pack()
	ship.Ship()
	inv.Generate()
}

```

**Conditional Client Code**

**javascript**

```javascript
public class App {
    public static void main(String[] args) {
        String deliveryType = "Express"; // comes from order

        if (deliveryType.equals("Standard")) {
            StandardPackaging pkg = new StandardPackaging();
            StandardShipping ship = new StandardShipping();
            StandardInvoice inv = new StandardInvoice();
            pkg.pack();
            ship.ship();
            inv.generate();
        } else if (deliveryType.equals("Express")) {
            ExpressPackaging pkg = new ExpressPackaging();
            ExpressShipping ship = new ExpressShipping();
            ExpressInvoice inv = new ExpressInvoice();
            pkg.pack();
            ship.ship();
            inv.generate();
        }
    }
}
```

**python**

```python
class StandardPackaging:
    def pack(self):
        print("Packing in standard brown box")


class StandardShipping:
    def ship(self):
        print("Shipping via standard postal service - 5 to 7 days")


class StandardInvoice:
    def generate(self):
        print("Generating standard invoice - base delivery charge")


class ExpressPackaging:
    def pack(self):
        print("Packing in secure express courier bag")


class ExpressShipping:
    def ship(self):
        print("Shipping via express courier - same day delivery")


class ExpressInvoice:
    def generate(self):
        print("Generating express invoice - premium delivery charge")


if __name__ == "__main__":
    delivery_type = "Express"

    if delivery_type == "Standard":
        pkg = StandardPackaging()
        ship = StandardShipping()
        inv = StandardInvoice()
        pkg.pack()
        ship.ship()
        inv.generate()
    elif delivery_type == "Express":
        pkg = ExpressPackaging()
        ship = ExpressShipping()
        inv = ExpressInvoice()
        pkg.pack()
        ship.ship()
        inv.generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String deliveryType = "Express";

        if (deliveryType.equals("Standard")) {
            StandardPackaging pkg = new StandardPackaging();
            StandardShipping ship = new StandardShipping();
            StandardInvoice inv = new StandardInvoice();
            pkg.pack();
            ship.ship();
            inv.generate();
        } else if (deliveryType.equals("Express")) {
            ExpressPackaging pkg = new ExpressPackaging();
            ExpressShipping ship = new ExpressShipping();
            ExpressInvoice inv = new ExpressInvoice();
            pkg.pack();
            ship.ship();
            inv.generate();
        }
    }
}

class StandardPackaging {
    public void pack() { System.out.println("Packing in standard brown box"); }
}
class StandardShipping {
    public void ship() { System.out.println("Shipping via standard postal service - 5 to 7 days"); }
}
class StandardInvoice {
    public void generate() { System.out.println("Generating standard invoice - base delivery charge"); }
}
class ExpressPackaging {
    public void pack() { System.out.println("Packing in secure express courier bag"); }
}
class ExpressShipping {
    public void ship() { System.out.println("Shipping via express courier - same day delivery"); }
}
class ExpressInvoice {
    public void generate() { System.out.println("Generating express invoice - premium delivery charge"); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class StandardPackaging {
public:
    void pack() { cout << "Packing in standard brown box" << endl; }
};
class StandardShipping {
public:
    void ship() { cout << "Shipping via standard postal service - 5 to 7 days" << endl; }
};
class StandardInvoice {
public:
    void generate() { cout << "Generating standard invoice - base delivery charge" << endl; }
};
class ExpressPackaging {
public:
    void pack() { cout << "Packing in secure express courier bag" << endl; }
};
class ExpressShipping {
public:
    void ship() { cout << "Shipping via express courier - same day delivery" << endl; }
};
class ExpressInvoice {
public:
    void generate() { cout << "Generating express invoice - premium delivery charge" << endl; }
};

int main() {
    string deliveryType = "Express";

    if (deliveryType == "Standard") {
        StandardPackaging pkg;
        StandardShipping ship;
        StandardInvoice inv;
        pkg.pack();
        ship.ship();
        inv.generate();
    } else if (deliveryType == "Express") {
        ExpressPackaging pkg;
        ExpressShipping ship;
        ExpressInvoice inv;
        pkg.pack();
        ship.ship();
        inv.generate();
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
        string deliveryType = "Express";

        if (deliveryType == "Standard")
        {
            StandardPackaging pkg = new StandardPackaging();
            StandardShipping ship = new StandardShipping();
            StandardInvoice inv = new StandardInvoice();
            pkg.Pack();
            ship.Ship();
            inv.Generate();
        }
        else if (deliveryType == "Express")
        {
            ExpressPackaging pkg = new ExpressPackaging();
            ExpressShipping ship = new ExpressShipping();
            ExpressInvoice inv = new ExpressInvoice();
            pkg.Pack();
            ship.Ship();
            inv.Generate();
        }
    }
}

class StandardPackaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in standard brown box");
    }
}

class StandardShipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via standard postal service - 5 to 7 days");
    }
}

class StandardInvoice
{
    public void Generate()
    {
        Console.WriteLine("Generating standard invoice - base delivery charge");
    }
}

class ExpressPackaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in secure express courier bag");
    }
}

class ExpressShipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice
{
    public void Generate()
    {
        Console.WriteLine("Generating express invoice - premium delivery charge");
    }
}

```

**go**

```go
package main

import "fmt"

type StandardPackaging struct{}

func (p *StandardPackaging) Pack() {
	fmt.Println("Packing in standard brown box")
}

type StandardShipping struct{}

func (p *StandardShipping) Ship() {
	fmt.Println("Shipping via standard postal service - 5 to 7 days")
}

type StandardInvoice struct{}

func (p *StandardInvoice) Generate() {
	fmt.Println("Generating standard invoice - base delivery charge")
}

type ExpressPackaging struct{}

func (p *ExpressPackaging) Pack() {
	fmt.Println("Packing in secure express courier bag")
}

type ExpressShipping struct{}

func (p *ExpressShipping) Ship() {
	fmt.Println("Shipping via express courier - same day delivery")
}

type ExpressInvoice struct{}

func (p *ExpressInvoice) Generate() {
	fmt.Println("Generating express invoice - premium delivery charge")
}

func main() {
	deliveryType := "Express"

	if deliveryType == "Standard" {
		pkg := &StandardPackaging{}
		ship := &StandardShipping{}
		inv := &StandardInvoice{}
		pkg.Pack()
		ship.Ship()
		inv.Generate()
	} else if deliveryType == "Express" {
		pkg := &ExpressPackaging{}
		ship := &ExpressShipping{}
		inv := &ExpressInvoice{}
		pkg.Pack()
		ship.Ship()
		inv.Generate()
	}
}

```

#### Why This Breaks Down

**1. No consistency guarantee** Nothing stops a developer from writing `new StandardPackaging()` with `new ExpressShipping()`. It compiles fine but the customer gets charged express rates with standard delivery speed.

**2. Tight coupling** Every file that processes orders needs its own delivery-checking `if-else` block. Add a new delivery type and you hunt through the entire codebase.

**3. No shared interface** There is no `Packaging` type that both `StandardPackaging` and `ExpressPackaging` implement. You cannot write a method that accepts "any packaging."

**4. Hard to grow** Want to add Overnight delivery? Create new classes AND update every `if-else` block everywhere in the codebase.

**5. Violates Open/Closed Principle** Every new delivery type forces you to modify existing working code.

---

#### What We Really Need

- Group related components by delivery type all Standard components together, all Express components together.  

- One place where delivery type selection happens not scattered everywhere.  

- Shared interfaces so the client works with `Packaging`, `Shipping`, and `Invoice` never with `StandardPackaging` or `ExpressShipping` directly.  

- A guarantee that mixing delivery types is impossible.

This is exactly what the **Abstract Factory Pattern** provides.

---

## 2. What is the Abstract Factory Pattern?

The Abstract Factory Pattern provides an interface for creating families of related or dependent objects without specifying their concrete classes.

The key word is **families**. Factory Method deals with creating one product at a time. Abstract Factory deals with creating multiple products that must work together. A delivery factory does not just create packaging. It creates packaging, shipping, and invoice that all belong to the same delivery type.

![image.png](../images/abstract-factory/1778245777056-d498e1e2.png)

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245777350-4fa01cfe.png

#### The Five Participants

In the Abstract Factory pattern, these five participants collaborate to create families of related objects without exposing their concrete classes.

**1. Abstract Factory**

** `DeliveryFactory`** Defines the interface for creating a complete family of related products. Clients only ever talk to this interface never to concrete factories.

**2. Concrete Factory **

**`StandardFactory`, `ExpressFactory`** Each implements the abstract factory and creates its own consistent set of products. Standard factory only creates standard components. Express factory only creates express components. Mixing is impossible.

**3. Abstract Product **

**`Packaging`, `Shipping`, `Invoice`** Define the interfaces for each component type. All concrete products implement these so the client never knows which specific type it is using.

**4. Concrete Product**

**`StandardPackaging`, `ExpressShipping`, etc.** The actual implementations. Each one contains its own specific logic for packing, shipping, or invoicing.

**5. Client**

**`OrderService`** Works only with abstract factory and abstract product interfaces. Has absolutely no idea which concrete classes it is using. Switch from Standard to Express by changing one thing the factory.

---

## 3. How It Works

Here is the Abstract Factory workflow step by step:

![image.png](../images/abstract-factory/1778245777489-633217b7.png)

**Step 1: Configuration determines the factory** At application startup, a configuration value or user selection determines which concrete factory to instantiate. This is the only place in the entire codebase that references a concrete factory class.

**Step 2: The factory is injected into the client** The client receives the factory through its constructor and stores it as the abstract `DeliveryFactory` type never as `StandardFactory` or `ExpressFactory` directly.

**Step 3: The client calls factory methods to create products** When the client needs packaging it calls `factory.createPackaging()`. When it needs shipping it calls `factory.createShipping()`. The client has absolutely no idea which concrete classes are being instantiated behind the scenes.

**Step 4: The factory returns compatible products** Because the factory is a `StandardFactory`, every product it returns is a Standard product. There is zero possibility of accidentally getting an Express invoice from a Standard factory.

**Step 5: The client uses products through abstract interfaces** The client calls `packaging.pack()`, `shipping.ship()`, and `invoice.generate()`. It does not know and does not care whether these are Standard or Express components. The behavior is entirely determined by which factory was injected in Step 2.

---

## 4. Implementing Abstract Factory

Let's implement the Abstract Factory pattern step by step using our Delivery System example.

##### Step 1: Define Abstract Product Interfaces

These are the contracts every delivery component must fulfill. The client only ever works with these interfaces.

**javascript**

```javascript
interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


if __name__ == "__main__":
    print("Packaging, Shipping and Invoice interfaces defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Packaging, Shipping and Invoice interfaces defined.");
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

int main() {
    cout << "Packaging, Shipping and Invoice interfaces defined." << endl;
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
        Console.WriteLine("Packaging, Shipping and Invoice interfaces defined.");
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

func main() {
	fmt.Println("Packaging, Shipping and Invoice interfaces defined.")
}

```

##### Step 2: Create Concrete Products

Each delivery type provides its own implementation of every product interface.

**Standard Products**

**javascript**

```javascript
class StandardPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via postal service — 5 to 7 days");
    }
}

class StandardInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating standard invoice — base delivery charge");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class StandardPackaging(Packaging):
    def pack(self):
        print("Packing in standard brown box")


class StandardShipping(Shipping):
    def ship(self):
        print("Shipping via postal service - 5 to 7 days")


class StandardInvoice(Invoice):
    def generate(self):
        print("Generating standard invoice - base delivery charge")


if __name__ == "__main__":
    pkg = StandardPackaging()
    ship = StandardShipping()
    inv = StandardInvoice()
    pkg.pack()
    ship.ship()
    inv.generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Packaging pkg = new StandardPackaging();
        Shipping ship = new StandardShipping();
        Invoice inv = new StandardInvoice();
        pkg.pack();
        ship.ship();
        inv.generate();
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

class StandardPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating standard invoice - base delivery charge");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class StandardPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in standard brown box" << endl; }
};

class StandardShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via postal service - 5 to 7 days" << endl; }
};

class StandardInvoice : public Invoice {
public:
    void generate() override { cout << "Generating standard invoice - base delivery charge" << endl; }
};

int main() {
    unique_ptr<Packaging> pkg = make_unique<StandardPackaging>();
    unique_ptr<Shipping> ship = make_unique<StandardShipping>();
    unique_ptr<Invoice> inv = make_unique<StandardInvoice>();
    pkg->pack();
    ship->ship();
    inv->generate();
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
        Packaging pkg = new StandardPackaging();
        Shipping ship = new StandardShipping();
        Invoice inv = new StandardInvoice();
        pkg.Pack();
        ship.Ship();
        inv.Generate();
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

class StandardPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in standard brown box");
    }
}

class StandardShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating standard invoice - base delivery charge");
    }
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type StandardPackaging struct{}

func (p *StandardPackaging) Pack() {
	fmt.Println("Packing in standard brown box")
}

type StandardShipping struct{}

func (p *StandardShipping) Ship() {
	fmt.Println("Shipping via postal service - 5 to 7 days")
}

type StandardInvoice struct{}

func (p *StandardInvoice) Generate() {
	fmt.Println("Generating standard invoice - base delivery charge")
}

func main() {
	var pkg Packaging = &StandardPackaging{}
	var ship Shipping = &StandardShipping{}
	var inv Invoice = &StandardInvoice{}
	pkg.Pack()
	ship.Ship()
	inv.Generate()
}

```

**Express Products**

**javascript**

```javascript
class ExpressPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in secure express courier bag");
    }
}

class ExpressShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via express courier — same day delivery");
    }
}

class ExpressInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating express invoice — premium delivery charge");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class ExpressPackaging(Packaging):
    def pack(self):
        print("Packing in secure express courier bag")


class ExpressShipping(Shipping):
    def ship(self):
        print("Shipping via express courier - same day delivery")


class ExpressInvoice(Invoice):
    def generate(self):
        print("Generating express invoice - premium delivery charge")


if __name__ == "__main__":
    pkg = ExpressPackaging()
    ship = ExpressShipping()
    inv = ExpressInvoice()
    pkg.pack()
    ship.ship()
    inv.generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Packaging pkg = new ExpressPackaging();
        Shipping ship = new ExpressShipping();
        Invoice inv = new ExpressInvoice();
        pkg.pack();
        ship.ship();
        inv.generate();
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

class ExpressPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in secure express courier bag");
    }
}

class ExpressShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating express invoice - premium delivery charge");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class ExpressPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in secure express courier bag" << endl; }
};

class ExpressShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via express courier - same day delivery" << endl; }
};

class ExpressInvoice : public Invoice {
public:
    void generate() override { cout << "Generating express invoice - premium delivery charge" << endl; }
};

int main() {
    unique_ptr<Packaging> pkg = make_unique<ExpressPackaging>();
    unique_ptr<Shipping> ship = make_unique<ExpressShipping>();
    unique_ptr<Invoice> inv = make_unique<ExpressInvoice>();
    pkg->pack();
    ship->ship();
    inv->generate();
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
        Packaging pkg = new ExpressPackaging();
        Shipping ship = new ExpressShipping();
        Invoice inv = new ExpressInvoice();
        pkg.Pack();
        ship.Ship();
        inv.Generate();
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

class ExpressPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in secure express courier bag");
    }
}

class ExpressShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating express invoice - premium delivery charge");
    }
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type ExpressPackaging struct{}

func (p *ExpressPackaging) Pack() {
	fmt.Println("Packing in secure express courier bag")
}

type ExpressShipping struct{}

func (p *ExpressShipping) Ship() {
	fmt.Println("Shipping via express courier - same day delivery")
}

type ExpressInvoice struct{}

func (p *ExpressInvoice) Generate() {
	fmt.Println("Generating express invoice - premium delivery charge")
}

func main() {
	var pkg Packaging = &ExpressPackaging{}
	var ship Shipping = &ExpressShipping{}
	var inv Invoice = &ExpressInvoice{}
	pkg.Pack()
	ship.Ship()
	inv.Generate()
}

```

##### Step 3: Define the Abstract Factory

One creation method per product type. Every concrete factory must implement all of them.

**javascript**

```javascript
interface DeliveryFactory {
    Packaging createPackaging();
    Shipping  createShipping();
    Invoice   createInvoice();
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class DeliveryFactory(ABC):
    @abstractmethod
    def create_packaging(self):
        pass

    @abstractmethod
    def create_shipping(self):
        pass

    @abstractmethod
    def create_invoice(self):
        pass


if __name__ == "__main__":
    print("DeliveryFactory interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("DeliveryFactory interface defined.");
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

interface DeliveryFactory {
    Packaging createPackaging();
    Shipping  createShipping();
    Invoice   createInvoice();
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class DeliveryFactory {
public:
    virtual unique_ptr<Packaging> createPackaging() = 0;
    virtual unique_ptr<Shipping> createShipping() = 0;
    virtual unique_ptr<Invoice> createInvoice() = 0;
    virtual ~DeliveryFactory() = default;
};

int main() {
    cout << "DeliveryFactory interface defined." << endl;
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
        Console.WriteLine("DeliveryFactory interface defined.");
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

interface DeliveryFactory
{
    Packaging CreatePackaging();
    Shipping CreateShipping();
    Invoice CreateInvoice();
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type DeliveryFactory interface {
	CreatePackaging() Packaging
	CreateShipping() Shipping
	CreateInvoice() Invoice
}

func main() {
	fmt.Println("DeliveryFactory interface defined.")
}

```

##### Step 4: Implement Concrete Factories

Each factory produces a complete, consistent set of products for its delivery type.

**StandardFactory**

**javascript**

```javascript
class StandardFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new StandardPackaging(); }

    @Override
    public Shipping createShipping()   { return new StandardShipping();  }

    @Override
    public Invoice createInvoice()     { return new StandardInvoice();   }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class StandardPackaging(Packaging):
    def pack(self):
        print("Packing in standard brown box")


class StandardShipping(Shipping):
    def ship(self):
        print("Shipping via postal service - 5 to 7 days")


class StandardInvoice(Invoice):
    def generate(self):
        print("Generating standard invoice - base delivery charge")


class DeliveryFactory(ABC):
    @abstractmethod
    def create_packaging(self):
        pass

    @abstractmethod
    def create_shipping(self):
        pass

    @abstractmethod
    def create_invoice(self):
        pass


class StandardFactory(DeliveryFactory):
    def create_packaging(self):
        return StandardPackaging()

    def create_shipping(self):
        return StandardShipping()

    def create_invoice(self):
        return StandardInvoice()


if __name__ == "__main__":
    factory = StandardFactory()
    factory.create_packaging().pack()
    factory.create_shipping().ship()
    factory.create_invoice().generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        DeliveryFactory factory = new StandardFactory();
        factory.createPackaging().pack();
        factory.createShipping().ship();
        factory.createInvoice().generate();
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

class StandardPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating standard invoice - base delivery charge");
    }
}

interface DeliveryFactory {
    Packaging createPackaging();
    Shipping  createShipping();
    Invoice   createInvoice();
}

class StandardFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new StandardPackaging(); }

    @Override
    public Shipping createShipping()   { return new StandardShipping();  }

    @Override
    public Invoice createInvoice()     { return new StandardInvoice();   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class StandardPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in standard brown box" << endl; }
};

class StandardShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via postal service - 5 to 7 days" << endl; }
};

class StandardInvoice : public Invoice {
public:
    void generate() override { cout << "Generating standard invoice - base delivery charge" << endl; }
};

class DeliveryFactory {
public:
    virtual unique_ptr<Packaging> createPackaging() = 0;
    virtual unique_ptr<Shipping> createShipping() = 0;
    virtual unique_ptr<Invoice> createInvoice() = 0;
    virtual ~DeliveryFactory() = default;
};

class StandardFactory : public DeliveryFactory {
public:
    unique_ptr<Packaging> createPackaging() override { return make_unique<StandardPackaging>(); }
    unique_ptr<Shipping> createShipping() override { return make_unique<StandardShipping>(); }
    unique_ptr<Invoice> createInvoice() override { return make_unique<StandardInvoice>(); }
};

int main() {
    unique_ptr<DeliveryFactory> factory = make_unique<StandardFactory>();
    factory->createPackaging()->pack();
    factory->createShipping()->ship();
    factory->createInvoice()->generate();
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
        DeliveryFactory factory = new StandardFactory();
        factory.CreatePackaging().Pack();
        factory.CreateShipping().Ship();
        factory.CreateInvoice().Generate();
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

class StandardPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in standard brown box");
    }
}

class StandardShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating standard invoice - base delivery charge");
    }
}

interface DeliveryFactory
{
    Packaging CreatePackaging();
    Shipping CreateShipping();
    Invoice CreateInvoice();
}

class StandardFactory : DeliveryFactory
{
    public Packaging CreatePackaging() { return new StandardPackaging(); }

    public Shipping CreateShipping() { return new StandardShipping(); }

    public Invoice CreateInvoice() { return new StandardInvoice(); }
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type StandardPackaging struct{}

func (p *StandardPackaging) Pack() {
	fmt.Println("Packing in standard brown box")
}

type StandardShipping struct{}

func (p *StandardShipping) Ship() {
	fmt.Println("Shipping via postal service - 5 to 7 days")
}

type StandardInvoice struct{}

func (p *StandardInvoice) Generate() {
	fmt.Println("Generating standard invoice - base delivery charge")
}

type DeliveryFactory interface {
	CreatePackaging() Packaging
	CreateShipping() Shipping
	CreateInvoice() Invoice
}

type StandardFactory struct{}

func (f *StandardFactory) CreatePackaging() Packaging { return &StandardPackaging{} }

func (f *StandardFactory) CreateShipping() Shipping { return &StandardShipping{} }

func (f *StandardFactory) CreateInvoice() Invoice { return &StandardInvoice{} }

func main() {
	var factory DeliveryFactory = &StandardFactory{}
	factory.CreatePackaging().Pack()
	factory.CreateShipping().Ship()
	factory.CreateInvoice().Generate()
}

```

**ExpressFactory**

**javascript**

```javascript
class ExpressFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new ExpressPackaging(); }

    @Override
    public Shipping createShipping()   { return new ExpressShipping();  }

    @Override
    public Invoice createInvoice()     { return new ExpressInvoice();   }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class ExpressPackaging(Packaging):
    def pack(self):
        print("Packing in secure express courier bag")


class ExpressShipping(Shipping):
    def ship(self):
        print("Shipping via express courier - same day delivery")


class ExpressInvoice(Invoice):
    def generate(self):
        print("Generating express invoice - premium delivery charge")


class DeliveryFactory(ABC):
    @abstractmethod
    def create_packaging(self):
        pass

    @abstractmethod
    def create_shipping(self):
        pass

    @abstractmethod
    def create_invoice(self):
        pass


class ExpressFactory(DeliveryFactory):
    def create_packaging(self):
        return ExpressPackaging()

    def create_shipping(self):
        return ExpressShipping()

    def create_invoice(self):
        return ExpressInvoice()


if __name__ == "__main__":
    factory = ExpressFactory()
    factory.create_packaging().pack()
    factory.create_shipping().ship()
    factory.create_invoice().generate()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        DeliveryFactory factory = new ExpressFactory();
        factory.createPackaging().pack();
        factory.createShipping().ship();
        factory.createInvoice().generate();
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

class ExpressPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in secure express courier bag");
    }
}

class ExpressShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating express invoice - premium delivery charge");
    }
}

interface DeliveryFactory {
    Packaging createPackaging();
    Shipping  createShipping();
    Invoice   createInvoice();
}

class ExpressFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new ExpressPackaging(); }

    @Override
    public Shipping createShipping()   { return new ExpressShipping();  }

    @Override
    public Invoice createInvoice()     { return new ExpressInvoice();   }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class ExpressPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in secure express courier bag" << endl; }
};

class ExpressShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via express courier - same day delivery" << endl; }
};

class ExpressInvoice : public Invoice {
public:
    void generate() override { cout << "Generating express invoice - premium delivery charge" << endl; }
};

class DeliveryFactory {
public:
    virtual unique_ptr<Packaging> createPackaging() = 0;
    virtual unique_ptr<Shipping> createShipping() = 0;
    virtual unique_ptr<Invoice> createInvoice() = 0;
    virtual ~DeliveryFactory() = default;
};

class ExpressFactory : public DeliveryFactory {
public:
    unique_ptr<Packaging> createPackaging() override { return make_unique<ExpressPackaging>(); }
    unique_ptr<Shipping> createShipping() override { return make_unique<ExpressShipping>(); }
    unique_ptr<Invoice> createInvoice() override { return make_unique<ExpressInvoice>(); }
};

int main() {
    unique_ptr<DeliveryFactory> factory = make_unique<ExpressFactory>();
    factory->createPackaging()->pack();
    factory->createShipping()->ship();
    factory->createInvoice()->generate();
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
        DeliveryFactory factory = new ExpressFactory();
        factory.CreatePackaging().Pack();
        factory.CreateShipping().Ship();
        factory.CreateInvoice().Generate();
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

class ExpressPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in secure express courier bag");
    }
}

class ExpressShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating express invoice - premium delivery charge");
    }
}

interface DeliveryFactory
{
    Packaging CreatePackaging();
    Shipping CreateShipping();
    Invoice CreateInvoice();
}

class ExpressFactory : DeliveryFactory
{
    public Packaging CreatePackaging() { return new ExpressPackaging(); }

    public Shipping CreateShipping() { return new ExpressShipping(); }

    public Invoice CreateInvoice() { return new ExpressInvoice(); }
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type ExpressPackaging struct{}

func (p *ExpressPackaging) Pack() {
	fmt.Println("Packing in secure express courier bag")
}

type ExpressShipping struct{}

func (p *ExpressShipping) Ship() {
	fmt.Println("Shipping via express courier - same day delivery")
}

type ExpressInvoice struct{}

func (p *ExpressInvoice) Generate() {
	fmt.Println("Generating express invoice - premium delivery charge")
}

type DeliveryFactory interface {
	CreatePackaging() Packaging
	CreateShipping() Shipping
	CreateInvoice() Invoice
}

type ExpressFactory struct{}

func (f *ExpressFactory) CreatePackaging() Packaging { return &ExpressPackaging{} }

func (f *ExpressFactory) CreateShipping() Shipping { return &ExpressShipping{} }

func (f *ExpressFactory) CreateInvoice() Invoice { return &ExpressInvoice{} }

func main() {
	var factory DeliveryFactory = &ExpressFactory{}
	factory.CreatePackaging().Pack()
	factory.CreateShipping().Ship()
	factory.CreateInvoice().Generate()
}

```

##### Step 5: Client Code

The client receives a factory through its constructor and only uses abstract interfaces. It never touches a concrete class.

**javascript**

```javascript
class OrderService {
    private final Packaging packaging;
    private final Shipping  shipping;
    private final Invoice   invoice;

    public OrderService(DeliveryFactory factory) {
        this.packaging = factory.createPackaging();
        this.shipping  = factory.createShipping();
        this.invoice   = factory.createInvoice();
    }

    public void processOrder() {
        System.out.println("--- Processing Order ---");
        packaging.pack();
        shipping.ship();
        invoice.generate();
        System.out.println("Order Processed!\n");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class StandardPackaging(Packaging):
    def pack(self):
        print("Packing in standard brown box")


class StandardShipping(Shipping):
    def ship(self):
        print("Shipping via postal service - 5 to 7 days")


class StandardInvoice(Invoice):
    def generate(self):
        print("Generating standard invoice - base delivery charge")


class DeliveryFactory(ABC):
    @abstractmethod
    def create_packaging(self):
        pass

    @abstractmethod
    def create_shipping(self):
        pass

    @abstractmethod
    def create_invoice(self):
        pass


class StandardFactory(DeliveryFactory):
    def create_packaging(self):
        return StandardPackaging()

    def create_shipping(self):
        return StandardShipping()

    def create_invoice(self):
        return StandardInvoice()


class OrderService:
    def __init__(self, factory):
        self.packaging = factory.create_packaging()
        self.shipping = factory.create_shipping()
        self.invoice = factory.create_invoice()

    def process_order(self):
        print("--- Processing Order ---")
        self.packaging.pack()
        self.shipping.ship()
        self.invoice.generate()
        print("Order Processed!\n")


if __name__ == "__main__":
    order = OrderService(StandardFactory())
    order.process_order()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService order = new OrderService(new StandardFactory());
        order.processOrder();
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

class StandardPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating standard invoice - base delivery charge");
    }
}

interface DeliveryFactory {
    Packaging createPackaging();
    Shipping  createShipping();
    Invoice   createInvoice();
}

class StandardFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new StandardPackaging(); }

    @Override
    public Shipping createShipping()   { return new StandardShipping();  }

    @Override
    public Invoice createInvoice()     { return new StandardInvoice();   }
}

class OrderService {
    private final Packaging packaging;
    private final Shipping  shipping;
    private final Invoice   invoice;

    public OrderService(DeliveryFactory factory) {
        this.packaging = factory.createPackaging();
        this.shipping  = factory.createShipping();
        this.invoice   = factory.createInvoice();
    }

    public void processOrder() {
        System.out.println("--- Processing Order ---");
        packaging.pack();
        shipping.ship();
        invoice.generate();
        System.out.println("Order Processed!\n");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class StandardPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in standard brown box" << endl; }
};

class StandardShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via postal service - 5 to 7 days" << endl; }
};

class StandardInvoice : public Invoice {
public:
    void generate() override { cout << "Generating standard invoice - base delivery charge" << endl; }
};

class DeliveryFactory {
public:
    virtual unique_ptr<Packaging> createPackaging() = 0;
    virtual unique_ptr<Shipping> createShipping() = 0;
    virtual unique_ptr<Invoice> createInvoice() = 0;
    virtual ~DeliveryFactory() = default;
};

class StandardFactory : public DeliveryFactory {
public:
    unique_ptr<Packaging> createPackaging() override { return make_unique<StandardPackaging>(); }
    unique_ptr<Shipping> createShipping() override { return make_unique<StandardShipping>(); }
    unique_ptr<Invoice> createInvoice() override { return make_unique<StandardInvoice>(); }
};

class OrderService {
public:
    OrderService(DeliveryFactory& factory)
        : packaging(factory.createPackaging()), shipping(factory.createShipping()), invoice(factory.createInvoice()) {}

    void processOrder() {
        cout << "--- Processing Order ---" << endl;
        packaging->pack();
        shipping->ship();
        invoice->generate();
        cout << "Order Processed!" << endl << endl;
    }

private:
    unique_ptr<Packaging> packaging;
    unique_ptr<Shipping> shipping;
    unique_ptr<Invoice> invoice;
};

int main() {
    StandardFactory factory;
    OrderService order(factory);
    order.processOrder();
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
        OrderService order = new OrderService(new StandardFactory());
        order.ProcessOrder();
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

class StandardPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in standard brown box");
    }
}

class StandardShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating standard invoice - base delivery charge");
    }
}

interface DeliveryFactory
{
    Packaging CreatePackaging();
    Shipping CreateShipping();
    Invoice CreateInvoice();
}

class StandardFactory : DeliveryFactory
{
    public Packaging CreatePackaging() { return new StandardPackaging(); }

    public Shipping CreateShipping() { return new StandardShipping(); }

    public Invoice CreateInvoice() { return new StandardInvoice(); }
}

class OrderService
{
    private readonly Packaging packaging;
    private readonly Shipping shipping;
    private readonly Invoice invoice;

    public OrderService(DeliveryFactory factory)
    {
        this.packaging = factory.CreatePackaging();
        this.shipping = factory.CreateShipping();
        this.invoice = factory.CreateInvoice();
    }

    public void ProcessOrder()
    {
        Console.WriteLine("--- Processing Order ---");
        packaging.Pack();
        shipping.Ship();
        invoice.Generate();
        Console.WriteLine("Order Processed!\n");
    }
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type StandardPackaging struct{}

func (p *StandardPackaging) Pack() {
	fmt.Println("Packing in standard brown box")
}

type StandardShipping struct{}

func (p *StandardShipping) Ship() {
	fmt.Println("Shipping via postal service - 5 to 7 days")
}

type StandardInvoice struct{}

func (p *StandardInvoice) Generate() {
	fmt.Println("Generating standard invoice - base delivery charge")
}

type DeliveryFactory interface {
	CreatePackaging() Packaging
	CreateShipping() Shipping
	CreateInvoice() Invoice
}

type StandardFactory struct{}

func (f *StandardFactory) CreatePackaging() Packaging { return &StandardPackaging{} }

func (f *StandardFactory) CreateShipping() Shipping { return &StandardShipping{} }

func (f *StandardFactory) CreateInvoice() Invoice { return &StandardInvoice{} }

type OrderService struct {
	packaging Packaging
	shipping  Shipping
	invoice   Invoice
}

func NewOrderService(factory DeliveryFactory) *OrderService {
	return &OrderService{
		packaging: factory.CreatePackaging(),
		shipping:  factory.CreateShipping(),
		invoice:   factory.CreateInvoice(),
	}
}

func (o *OrderService) ProcessOrder() {
	fmt.Println("--- Processing Order ---")
	o.packaging.Pack()
	o.shipping.Ship()
	o.invoice.Generate()
	fmt.Println("Order Processed!\n")
}

func main() {
	order := NewOrderService(&StandardFactory{})
	order.ProcessOrder()
}

```

##### Step 6: Wire Everything Together

The entry point is the only place that references concrete factories. It reads the delivery type, picks the right factory, and injects it into the client.

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        String deliveryType = "Express"; // comes from order config

        DeliveryFactory factory;

        if (deliveryType.equals("Standard")) {
            factory = new StandardFactory();
        } else {
            factory = new ExpressFactory();
        }

        OrderService order = new OrderService(factory);
        order.processOrder();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Packaging(ABC):
    @abstractmethod
    def pack(self):
        pass


class Shipping(ABC):
    @abstractmethod
    def ship(self):
        pass


class Invoice(ABC):
    @abstractmethod
    def generate(self):
        pass


class StandardPackaging(Packaging):
    def pack(self):
        print("Packing in standard brown box")


class StandardShipping(Shipping):
    def ship(self):
        print("Shipping via postal service - 5 to 7 days")


class StandardInvoice(Invoice):
    def generate(self):
        print("Generating standard invoice - base delivery charge")


class ExpressPackaging(Packaging):
    def pack(self):
        print("Packing in secure express courier bag")


class ExpressShipping(Shipping):
    def ship(self):
        print("Shipping via express courier - same day delivery")


class ExpressInvoice(Invoice):
    def generate(self):
        print("Generating express invoice - premium delivery charge")


class DeliveryFactory(ABC):
    @abstractmethod
    def create_packaging(self):
        pass

    @abstractmethod
    def create_shipping(self):
        pass

    @abstractmethod
    def create_invoice(self):
        pass


class StandardFactory(DeliveryFactory):
    def create_packaging(self):
        return StandardPackaging()

    def create_shipping(self):
        return StandardShipping()

    def create_invoice(self):
        return StandardInvoice()


class ExpressFactory(DeliveryFactory):
    def create_packaging(self):
        return ExpressPackaging()

    def create_shipping(self):
        return ExpressShipping()

    def create_invoice(self):
        return ExpressInvoice()


class OrderService:
    def __init__(self, factory):
        self.packaging = factory.create_packaging()
        self.shipping = factory.create_shipping()
        self.invoice = factory.create_invoice()

    def process_order(self):
        print("--- Processing Order ---")
        self.packaging.pack()
        self.shipping.ship()
        self.invoice.generate()
        print("Order Processed!\n")


if __name__ == "__main__":
    delivery_type = "Express"

    if delivery_type == "Standard":
        factory = StandardFactory()
    else:
        factory = ExpressFactory()

    order = OrderService(factory)
    order.process_order()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String deliveryType = "Express";

        DeliveryFactory factory;

        if (deliveryType.equals("Standard")) {
            factory = new StandardFactory();
        } else {
            factory = new ExpressFactory();
        }

        OrderService order = new OrderService(factory);
        order.processOrder();
    }
}

interface Packaging {
    void pack();
}

interface Shipping {
    void ship();
}

interface Invoice {
    void generate();
}

class StandardPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in standard brown box");
    }
}

class StandardShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating standard invoice - base delivery charge");
    }
}

class ExpressPackaging implements Packaging {
    @Override
    public void pack() {
        System.out.println("Packing in secure express courier bag");
    }
}

class ExpressShipping implements Shipping {
    @Override
    public void ship() {
        System.out.println("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice implements Invoice {
    @Override
    public void generate() {
        System.out.println("Generating express invoice - premium delivery charge");
    }
}

interface DeliveryFactory {
    Packaging createPackaging();
    Shipping  createShipping();
    Invoice   createInvoice();
}

class StandardFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new StandardPackaging(); }

    @Override
    public Shipping createShipping()   { return new StandardShipping();  }

    @Override
    public Invoice createInvoice()     { return new StandardInvoice();   }
}

class ExpressFactory implements DeliveryFactory {
    @Override
    public Packaging createPackaging() { return new ExpressPackaging(); }

    @Override
    public Shipping createShipping()   { return new ExpressShipping();  }

    @Override
    public Invoice createInvoice()     { return new ExpressInvoice();   }
}

class OrderService {
    private final Packaging packaging;
    private final Shipping  shipping;
    private final Invoice   invoice;

    public OrderService(DeliveryFactory factory) {
        this.packaging = factory.createPackaging();
        this.shipping  = factory.createShipping();
        this.invoice   = factory.createInvoice();
    }

    public void processOrder() {
        System.out.println("--- Processing Order ---");
        packaging.pack();
        shipping.ship();
        invoice.generate();
        System.out.println("Order Processed!\n");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Packaging {
public:
    virtual void pack() = 0;
    virtual ~Packaging() = default;
};

class Shipping {
public:
    virtual void ship() = 0;
    virtual ~Shipping() = default;
};

class Invoice {
public:
    virtual void generate() = 0;
    virtual ~Invoice() = default;
};

class StandardPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in standard brown box" << endl; }
};

class StandardShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via postal service - 5 to 7 days" << endl; }
};

class StandardInvoice : public Invoice {
public:
    void generate() override { cout << "Generating standard invoice - base delivery charge" << endl; }
};

class ExpressPackaging : public Packaging {
public:
    void pack() override { cout << "Packing in secure express courier bag" << endl; }
};

class ExpressShipping : public Shipping {
public:
    void ship() override { cout << "Shipping via express courier - same day delivery" << endl; }
};

class ExpressInvoice : public Invoice {
public:
    void generate() override { cout << "Generating express invoice - premium delivery charge" << endl; }
};

class DeliveryFactory {
public:
    virtual unique_ptr<Packaging> createPackaging() = 0;
    virtual unique_ptr<Shipping> createShipping() = 0;
    virtual unique_ptr<Invoice> createInvoice() = 0;
    virtual ~DeliveryFactory() = default;
};

class StandardFactory : public DeliveryFactory {
public:
    unique_ptr<Packaging> createPackaging() override { return make_unique<StandardPackaging>(); }
    unique_ptr<Shipping> createShipping() override { return make_unique<StandardShipping>(); }
    unique_ptr<Invoice> createInvoice() override { return make_unique<StandardInvoice>(); }
};

class ExpressFactory : public DeliveryFactory {
public:
    unique_ptr<Packaging> createPackaging() override { return make_unique<ExpressPackaging>(); }
    unique_ptr<Shipping> createShipping() override { return make_unique<ExpressShipping>(); }
    unique_ptr<Invoice> createInvoice() override { return make_unique<ExpressInvoice>(); }
};

class OrderService {
public:
    OrderService(DeliveryFactory& factory)
        : packaging(factory.createPackaging()), shipping(factory.createShipping()), invoice(factory.createInvoice()) {}

    void processOrder() {
        cout << "--- Processing Order ---" << endl;
        packaging->pack();
        shipping->ship();
        invoice->generate();
        cout << "Order Processed!" << endl << endl;
    }

private:
    unique_ptr<Packaging> packaging;
    unique_ptr<Shipping> shipping;
    unique_ptr<Invoice> invoice;
};

int main() {
    string deliveryType = "Express";

    unique_ptr<DeliveryFactory> factory;

    if (deliveryType == "Standard") {
        factory = make_unique<StandardFactory>();
    } else {
        factory = make_unique<ExpressFactory>();
    }

    OrderService order(*factory);
    order.processOrder();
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
        string deliveryType = "Express";

        DeliveryFactory factory;

        if (deliveryType == "Standard")
        {
            factory = new StandardFactory();
        }
        else
        {
            factory = new ExpressFactory();
        }

        OrderService order = new OrderService(factory);
        order.ProcessOrder();
    }
}

interface Packaging
{
    void Pack();
}

interface Shipping
{
    void Ship();
}

interface Invoice
{
    void Generate();
}

class StandardPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in standard brown box");
    }
}

class StandardShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via postal service - 5 to 7 days");
    }
}

class StandardInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating standard invoice - base delivery charge");
    }
}

class ExpressPackaging : Packaging
{
    public void Pack()
    {
        Console.WriteLine("Packing in secure express courier bag");
    }
}

class ExpressShipping : Shipping
{
    public void Ship()
    {
        Console.WriteLine("Shipping via express courier - same day delivery");
    }
}

class ExpressInvoice : Invoice
{
    public void Generate()
    {
        Console.WriteLine("Generating express invoice - premium delivery charge");
    }
}

interface DeliveryFactory
{
    Packaging CreatePackaging();
    Shipping CreateShipping();
    Invoice CreateInvoice();
}

class StandardFactory : DeliveryFactory
{
    public Packaging CreatePackaging() { return new StandardPackaging(); }

    public Shipping CreateShipping() { return new StandardShipping(); }

    public Invoice CreateInvoice() { return new StandardInvoice(); }
}

class ExpressFactory : DeliveryFactory
{
    public Packaging CreatePackaging() { return new ExpressPackaging(); }

    public Shipping CreateShipping() { return new ExpressShipping(); }

    public Invoice CreateInvoice() { return new ExpressInvoice(); }
}

class OrderService
{
    private readonly Packaging packaging;
    private readonly Shipping shipping;
    private readonly Invoice invoice;

    public OrderService(DeliveryFactory factory)
    {
        this.packaging = factory.CreatePackaging();
        this.shipping = factory.CreateShipping();
        this.invoice = factory.CreateInvoice();
    }

    public void ProcessOrder()
    {
        Console.WriteLine("--- Processing Order ---");
        packaging.Pack();
        shipping.Ship();
        invoice.Generate();
        Console.WriteLine("Order Processed!\n");
    }
}

```

**go**

```go
package main

import "fmt"

type Packaging interface {
	Pack()
}

type Shipping interface {
	Ship()
}

type Invoice interface {
	Generate()
}

type StandardPackaging struct{}

func (p *StandardPackaging) Pack() {
	fmt.Println("Packing in standard brown box")
}

type StandardShipping struct{}

func (p *StandardShipping) Ship() {
	fmt.Println("Shipping via postal service - 5 to 7 days")
}

type StandardInvoice struct{}

func (p *StandardInvoice) Generate() {
	fmt.Println("Generating standard invoice - base delivery charge")
}

type ExpressPackaging struct{}

func (p *ExpressPackaging) Pack() {
	fmt.Println("Packing in secure express courier bag")
}

type ExpressShipping struct{}

func (p *ExpressShipping) Ship() {
	fmt.Println("Shipping via express courier - same day delivery")
}

type ExpressInvoice struct{}

func (p *ExpressInvoice) Generate() {
	fmt.Println("Generating express invoice - premium delivery charge")
}

type DeliveryFactory interface {
	CreatePackaging() Packaging
	CreateShipping() Shipping
	CreateInvoice() Invoice
}

type StandardFactory struct{}

func (f *StandardFactory) CreatePackaging() Packaging { return &StandardPackaging{} }

func (f *StandardFactory) CreateShipping() Shipping { return &StandardShipping{} }

func (f *StandardFactory) CreateInvoice() Invoice { return &StandardInvoice{} }

type ExpressFactory struct{}

func (f *ExpressFactory) CreatePackaging() Packaging { return &ExpressPackaging{} }

func (f *ExpressFactory) CreateShipping() Shipping { return &ExpressShipping{} }

func (f *ExpressFactory) CreateInvoice() Invoice { return &ExpressInvoice{} }

type OrderService struct {
	packaging Packaging
	shipping  Shipping
	invoice   Invoice
}

func NewOrderService(factory DeliveryFactory) *OrderService {
	return &OrderService{
		packaging: factory.CreatePackaging(),
		shipping:  factory.CreateShipping(),
		invoice:   factory.CreateInvoice(),
	}
}

func (o *OrderService) ProcessOrder() {
	fmt.Println("--- Processing Order ---")
	o.packaging.Pack()
	o.shipping.Ship()
	o.invoice.Generate()
	fmt.Println("Order Processed!\n")
}

func main() {
	deliveryType := "Express"

	var factory DeliveryFactory

	if deliveryType == "Standard" {
		factory = &StandardFactory{}
	} else {
		factory = &ExpressFactory{}
	}

	order := NewOrderService(factory)
	order.ProcessOrder()
}

```

**Output (Standard)**

**java**

```java
--- Processing Order ---
Packing in standard brown box
Shipping via postal service - 5 to 7 days
Generating standard invoice - base delivery charge
Order Processed!
```

**Output (Express)**

**java**

```java
--- Processing Order ---
Packing in secure express courier bag
Shipping via express courier - same day delivery
Generating express invoice - premium delivery charge
Order Processed!
```

#### What We Achieved

- Delivery independence** `OrderService` never references Standard or Express classes directly.  

- Consistency** packaging, shipping, and invoice always match the selected delivery type.  

- Open/Closed Principle** add Overnight or International delivery without modifying existing factories.  

- Easy to test** swap any factory with a mock factory in tests without changing a single line of client code.

## 5. Practical Example: Payment Processing System

Let's build a payment processing system that supports Credit Card and PayPal payments. Each payment method produces two related objects: a `PaymentForm` and a `PaymentProcessor`. Mixing a credit card form with a PayPal processor would break the entire transaction.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245777763-a0748e47.png

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245778215-aadaf732.png

---

##### Step 1: Define Abstract Product Interfaces

These are the contracts every payment component must fulfill.

**javascript**

```javascript
interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


if __name__ == "__main__":
    print("PaymentForm and PaymentProcessor interfaces defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("PaymentForm and PaymentProcessor interfaces defined.");
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

int main() {
    cout << "PaymentForm and PaymentProcessor interfaces defined." << endl;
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
        Console.WriteLine("PaymentForm and PaymentProcessor interfaces defined.");
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

func main() {
	fmt.Println("PaymentForm and PaymentProcessor interfaces defined.")
}

```

##### Step 2: Create Credit Card Products

**javascript**

```javascript
class CreditCardForm implements PaymentForm {
    private String cardNumber = "4111-1111-1111-1111";
    private String expiry = "12/26";

    @Override
    public void collectDetails() {
        System.out.println("Collecting credit card details...");
        System.out.println("Card Number: " + cardNumber);
        System.out.println("Expiry: " + expiry);
    }

    @Override
    public String getSummary() {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via Visa/Mastercard network...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("Transaction approved!");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class CreditCardForm(PaymentForm):
    def __init__(self):
        self.card_number = "4111-1111-1111-1111"
        self.expiry = "12/26"

    def collect_details(self):
        print("Collecting credit card details...")
        print(f"Card Number: {self.card_number}")
        print(f"Expiry: {self.expiry}")

    def get_summary(self):
        return "CreditCard ending in 1111"


class CreditCardProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via Visa/Mastercard network...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("Transaction approved!")


if __name__ == "__main__":
    form = CreditCardForm()
    processor = CreditCardProcessor()
    form.collect_details()
    processor.process("$149.99", form)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentForm form = new CreditCardForm();
        PaymentProcessor processor = new CreditCardProcessor();
        form.collectDetails();
        processor.process("$149.99", form);
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

class CreditCardForm implements PaymentForm {
    private String cardNumber = "4111-1111-1111-1111";
    private String expiry = "12/26";

    @Override
    public void collectDetails() {
        System.out.println("Collecting credit card details...");
        System.out.println("Card Number: " + cardNumber);
        System.out.println("Expiry: " + expiry);
    }

    @Override
    public String getSummary() {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via Visa/Mastercard network...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("Transaction approved!");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class CreditCardForm : public PaymentForm {
    string cardNumber = "4111-1111-1111-1111";
    string expiry = "12/26";
public:
    void collectDetails() override {
        cout << "Collecting credit card details..." << endl;
        cout << "Card Number: " << cardNumber << endl;
        cout << "Expiry: " << expiry << endl;
    }

    string getSummary() override { return "CreditCard ending in 1111"; }
};

class CreditCardProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via Visa/Mastercard network..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "Transaction approved!" << endl;
    }
};

int main() {
    CreditCardForm form;
    CreditCardProcessor processor;
    form.collectDetails();
    processor.process("$149.99", form);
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
        PaymentForm form = new CreditCardForm();
        PaymentProcessor processor = new CreditCardProcessor();
        form.CollectDetails();
        processor.Process("$149.99", form);
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

class CreditCardForm : PaymentForm
{
    private string cardNumber = "4111-1111-1111-1111";
    private string expiry = "12/26";

    public void CollectDetails()
    {
        Console.WriteLine("Collecting credit card details...");
        Console.WriteLine("Card Number: " + cardNumber);
        Console.WriteLine("Expiry: " + expiry);
    }

    public string GetSummary()
    {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via Visa/Mastercard network...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("Transaction approved!");
    }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type CreditCardForm struct {
	cardNumber string
	expiry     string
}

func NewCreditCardForm() *CreditCardForm {
	return &CreditCardForm{cardNumber: "4111-1111-1111-1111", expiry: "12/26"}
}

func (f *CreditCardForm) CollectDetails() {
	fmt.Println("Collecting credit card details...")
	fmt.Println("Card Number: " + f.cardNumber)
	fmt.Println("Expiry: " + f.expiry)
}

func (f *CreditCardForm) GetSummary() string {
	return "CreditCard ending in 1111"
}

type CreditCardProcessor struct{}

func (p *CreditCardProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via Visa/Mastercard network...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("Transaction approved!")
}

func main() {
	var form PaymentForm = NewCreditCardForm()
	var processor PaymentProcessor = &CreditCardProcessor{}
	form.CollectDetails()
	processor.Process("$149.99", form)
}

```

##### Step 3: Create PayPal Products

**javascript**

```javascript
class PayPalForm implements PaymentForm {
    private String email = "user@paypal.com";

    @Override
    public void collectDetails() {
        System.out.println("Redirecting to PayPal login...");
        System.out.println("PayPal Account: " + email);
    }

    @Override
    public String getSummary() {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via PayPal API...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("PayPal payment confirmed!");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class PayPalForm(PaymentForm):
    def __init__(self):
        self.email = "user@paypal.com"

    def collect_details(self):
        print("Redirecting to PayPal login...")
        print(f"PayPal Account: {self.email}")

    def get_summary(self):
        return f"PayPal account: {self.email}"


class PayPalProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via PayPal API...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("PayPal payment confirmed!")


if __name__ == "__main__":
    form = PayPalForm()
    processor = PayPalProcessor()
    form.collect_details()
    processor.process("$149.99", form)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentForm form = new PayPalForm();
        PaymentProcessor processor = new PayPalProcessor();
        form.collectDetails();
        processor.process("$149.99", form);
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

class PayPalForm implements PaymentForm {
    private String email = "user@paypal.com";

    @Override
    public void collectDetails() {
        System.out.println("Redirecting to PayPal login...");
        System.out.println("PayPal Account: " + email);
    }

    @Override
    public String getSummary() {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via PayPal API...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("PayPal payment confirmed!");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class PayPalForm : public PaymentForm {
    string email = "user@paypal.com";
public:
    void collectDetails() override {
        cout << "Redirecting to PayPal login..." << endl;
        cout << "PayPal Account: " << email << endl;
    }

    string getSummary() override { return "PayPal account: " + email; }
};

class PayPalProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via PayPal API..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "PayPal payment confirmed!" << endl;
    }
};

int main() {
    PayPalForm form;
    PayPalProcessor processor;
    form.collectDetails();
    processor.process("$149.99", form);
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
        PaymentForm form = new PayPalForm();
        PaymentProcessor processor = new PayPalProcessor();
        form.CollectDetails();
        processor.Process("$149.99", form);
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

class PayPalForm : PaymentForm
{
    private string email = "user@paypal.com";

    public void CollectDetails()
    {
        Console.WriteLine("Redirecting to PayPal login...");
        Console.WriteLine("PayPal Account: " + email);
    }

    public string GetSummary()
    {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via PayPal API...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("PayPal payment confirmed!");
    }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type PayPalForm struct {
	email string
}

func NewPayPalForm() *PayPalForm {
	return &PayPalForm{email: "user@paypal.com"}
}

func (f *PayPalForm) CollectDetails() {
	fmt.Println("Redirecting to PayPal login...")
	fmt.Println("PayPal Account: " + f.email)
}

func (f *PayPalForm) GetSummary() string {
	return "PayPal account: " + f.email
}

type PayPalProcessor struct{}

func (p *PayPalProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via PayPal API...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("PayPal payment confirmed!")
}

func main() {
	var form PaymentForm = NewPayPalForm()
	var processor PaymentProcessor = &PayPalProcessor{}
	form.CollectDetails()
	processor.Process("$149.99", form)
}

```

**Step 4: Define the Abstract Factory**

One creation method per product type. Every concrete factory must implement all of them.

**javascript**

```javascript
interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class PaymentFactory(ABC):
    @abstractmethod
    def create_form(self):
        pass

    @abstractmethod
    def create_processor(self):
        pass


if __name__ == "__main__":
    print("PaymentFactory interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("PaymentFactory interface defined.");
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class PaymentFactory {
public:
    virtual unique_ptr<PaymentForm> createForm() = 0;
    virtual unique_ptr<PaymentProcessor> createProcessor() = 0;
    virtual ~PaymentFactory() = default;
};

int main() {
    cout << "PaymentFactory interface defined." << endl;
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
        Console.WriteLine("PaymentFactory interface defined.");
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

interface PaymentFactory
{
    PaymentForm CreateForm();
    PaymentProcessor CreateProcessor();
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type PaymentFactory interface {
	CreateForm() PaymentForm
	CreateProcessor() PaymentProcessor
}

func main() {
	fmt.Println("PaymentFactory interface defined.")
}

```

**Step 5: Implement Concrete Factories**

Each factory produces a complete consistent set of products for its payment method.

**javascript**

```javascript
class CreditCardFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CreditCardForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CreditCardProcessor(); }
}

class PayPalFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new PayPalForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new PayPalProcessor(); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class CreditCardForm(PaymentForm):
    def __init__(self):
        self.card_number = "4111-1111-1111-1111"
        self.expiry = "12/26"

    def collect_details(self):
        print("Collecting credit card details...")
        print(f"Card Number: {self.card_number}")
        print(f"Expiry: {self.expiry}")

    def get_summary(self):
        return "CreditCard ending in 1111"


class CreditCardProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via Visa/Mastercard network...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("Transaction approved!")


class PayPalForm(PaymentForm):
    def __init__(self):
        self.email = "user@paypal.com"

    def collect_details(self):
        print("Redirecting to PayPal login...")
        print(f"PayPal Account: {self.email}")

    def get_summary(self):
        return f"PayPal account: {self.email}"


class PayPalProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via PayPal API...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("PayPal payment confirmed!")


class PaymentFactory(ABC):
    @abstractmethod
    def create_form(self):
        pass

    @abstractmethod
    def create_processor(self):
        pass


class CreditCardFactory(PaymentFactory):
    def create_form(self):
        return CreditCardForm()

    def create_processor(self):
        return CreditCardProcessor()


class PayPalFactory(PaymentFactory):
    def create_form(self):
        return PayPalForm()

    def create_processor(self):
        return PayPalProcessor()


if __name__ == "__main__":
    factory = PayPalFactory()
    form = factory.create_form()
    processor = factory.create_processor()
    form.collect_details()
    processor.process("$149.99", form)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentFactory factory = new PayPalFactory();
        PaymentForm form = factory.createForm();
        PaymentProcessor processor = factory.createProcessor();
        form.collectDetails();
        processor.process("$149.99", form);
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

class CreditCardForm implements PaymentForm {
    private String cardNumber = "4111-1111-1111-1111";
    private String expiry = "12/26";

    @Override
    public void collectDetails() {
        System.out.println("Collecting credit card details...");
        System.out.println("Card Number: " + cardNumber);
        System.out.println("Expiry: " + expiry);
    }

    @Override
    public String getSummary() {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via Visa/Mastercard network...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("Transaction approved!");
    }
}

class PayPalForm implements PaymentForm {
    private String email = "user@paypal.com";

    @Override
    public void collectDetails() {
        System.out.println("Redirecting to PayPal login...");
        System.out.println("PayPal Account: " + email);
    }

    @Override
    public String getSummary() {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via PayPal API...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("PayPal payment confirmed!");
    }
}

interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}

class CreditCardFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CreditCardForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CreditCardProcessor(); }
}

class PayPalFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new PayPalForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new PayPalProcessor(); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class CreditCardForm : public PaymentForm {
    string cardNumber = "4111-1111-1111-1111";
    string expiry = "12/26";
public:
    void collectDetails() override {
        cout << "Collecting credit card details..." << endl;
        cout << "Card Number: " << cardNumber << endl;
        cout << "Expiry: " << expiry << endl;
    }

    string getSummary() override { return "CreditCard ending in 1111"; }
};

class CreditCardProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via Visa/Mastercard network..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "Transaction approved!" << endl;
    }
};

class PayPalForm : public PaymentForm {
    string email = "user@paypal.com";
public:
    void collectDetails() override {
        cout << "Redirecting to PayPal login..." << endl;
        cout << "PayPal Account: " << email << endl;
    }

    string getSummary() override { return "PayPal account: " + email; }
};

class PayPalProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via PayPal API..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "PayPal payment confirmed!" << endl;
    }
};

class PaymentFactory {
public:
    virtual unique_ptr<PaymentForm> createForm() = 0;
    virtual unique_ptr<PaymentProcessor> createProcessor() = 0;
    virtual ~PaymentFactory() = default;
};

class CreditCardFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<CreditCardForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<CreditCardProcessor>(); }
};

class PayPalFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<PayPalForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<PayPalProcessor>(); }
};

int main() {
    unique_ptr<PaymentFactory> factory = make_unique<PayPalFactory>();
    auto form = factory->createForm();
    auto processor = factory->createProcessor();
    form->collectDetails();
    processor->process("$149.99", *form);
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
        PaymentFactory factory = new PayPalFactory();
        PaymentForm form = factory.CreateForm();
        PaymentProcessor processor = factory.CreateProcessor();
        form.CollectDetails();
        processor.Process("$149.99", form);
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

class CreditCardForm : PaymentForm
{
    private string cardNumber = "4111-1111-1111-1111";
    private string expiry = "12/26";

    public void CollectDetails()
    {
        Console.WriteLine("Collecting credit card details...");
        Console.WriteLine("Card Number: " + cardNumber);
        Console.WriteLine("Expiry: " + expiry);
    }

    public string GetSummary()
    {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via Visa/Mastercard network...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("Transaction approved!");
    }
}

class PayPalForm : PaymentForm
{
    private string email = "user@paypal.com";

    public void CollectDetails()
    {
        Console.WriteLine("Redirecting to PayPal login...");
        Console.WriteLine("PayPal Account: " + email);
    }

    public string GetSummary()
    {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via PayPal API...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("PayPal payment confirmed!");
    }
}

interface PaymentFactory
{
    PaymentForm CreateForm();
    PaymentProcessor CreateProcessor();
}

class CreditCardFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new CreditCardForm(); }

    public PaymentProcessor CreateProcessor() { return new CreditCardProcessor(); }
}

class PayPalFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new PayPalForm(); }

    public PaymentProcessor CreateProcessor() { return new PayPalProcessor(); }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type CreditCardForm struct {
	cardNumber string
	expiry     string
}

func NewCreditCardForm() *CreditCardForm {
	return &CreditCardForm{cardNumber: "4111-1111-1111-1111", expiry: "12/26"}
}

func (f *CreditCardForm) CollectDetails() {
	fmt.Println("Collecting credit card details...")
	fmt.Println("Card Number: " + f.cardNumber)
	fmt.Println("Expiry: " + f.expiry)
}

func (f *CreditCardForm) GetSummary() string {
	return "CreditCard ending in 1111"
}

type CreditCardProcessor struct{}

func (p *CreditCardProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via Visa/Mastercard network...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("Transaction approved!")
}

type PayPalForm struct {
	email string
}

func NewPayPalForm() *PayPalForm {
	return &PayPalForm{email: "user@paypal.com"}
}

func (f *PayPalForm) CollectDetails() {
	fmt.Println("Redirecting to PayPal login...")
	fmt.Println("PayPal Account: " + f.email)
}

func (f *PayPalForm) GetSummary() string {
	return "PayPal account: " + f.email
}

type PayPalProcessor struct{}

func (p *PayPalProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via PayPal API...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("PayPal payment confirmed!")
}

type PaymentFactory interface {
	CreateForm() PaymentForm
	CreateProcessor() PaymentProcessor
}

type CreditCardFactory struct{}

func (f *CreditCardFactory) CreateForm() PaymentForm { return NewCreditCardForm() }

func (f *CreditCardFactory) CreateProcessor() PaymentProcessor { return &CreditCardProcessor{} }

type PayPalFactory struct{}

func (f *PayPalFactory) CreateForm() PaymentForm { return NewPayPalForm() }

func (f *PayPalFactory) CreateProcessor() PaymentProcessor { return &PayPalProcessor{} }

func main() {
	var factory PaymentFactory = &PayPalFactory{}
	form := factory.CreateForm()
	processor := factory.CreateProcessor()
	form.CollectDetails()
	processor.Process("$149.99", form)
}

```

**Step 6: Create the Client**

The client receives a factory through its constructor and only uses abstract interfaces. It never touches a concrete class.

**javascript**

```javascript
class CheckoutService {
    private final PaymentFactory factory;

    public CheckoutService(PaymentFactory factory) {
        this.factory = factory;
    }

    public void checkout(String amount) {
        PaymentForm form           = factory.createForm();
        PaymentProcessor processor = factory.createProcessor();

        form.collectDetails();
        processor.process(amount, form);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class PaymentFactory(ABC):
    @abstractmethod
    def create_form(self):
        pass

    @abstractmethod
    def create_processor(self):
        pass


class CheckoutService:
    def __init__(self, factory):
        self.factory = factory

    def checkout(self, amount):
        form = self.factory.create_form()
        processor = self.factory.create_processor()

        form.collect_details()
        processor.process(amount, form)


class CreditCardForm(PaymentForm):
    def __init__(self):
        self.card_number = "4111-1111-1111-1111"
        self.expiry = "12/26"

    def collect_details(self):
        print("Collecting credit card details...")
        print(f"Card Number: {self.card_number}")
        print(f"Expiry: {self.expiry}")

    def get_summary(self):
        return "CreditCard ending in 1111"


class CreditCardProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via Visa/Mastercard network...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("Transaction approved!")


class CreditCardFactory(PaymentFactory):
    def create_form(self):
        return CreditCardForm()

    def create_processor(self):
        return CreditCardProcessor()


if __name__ == "__main__":
    checkout = CheckoutService(CreditCardFactory())
    checkout.checkout("$149.99")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CheckoutService checkout = new CheckoutService(new CreditCardFactory());
        checkout.checkout("$149.99");
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}

class CheckoutService {
    private final PaymentFactory factory;

    public CheckoutService(PaymentFactory factory) {
        this.factory = factory;
    }

    public void checkout(String amount) {
        PaymentForm form           = factory.createForm();
        PaymentProcessor processor = factory.createProcessor();

        form.collectDetails();
        processor.process(amount, form);
    }
}

class CreditCardForm implements PaymentForm {
    private String cardNumber = "4111-1111-1111-1111";
    private String expiry = "12/26";

    @Override
    public void collectDetails() {
        System.out.println("Collecting credit card details...");
        System.out.println("Card Number: " + cardNumber);
        System.out.println("Expiry: " + expiry);
    }

    @Override
    public String getSummary() {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via Visa/Mastercard network...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("Transaction approved!");
    }
}

class CreditCardFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CreditCardForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CreditCardProcessor(); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class PaymentFactory {
public:
    virtual unique_ptr<PaymentForm> createForm() = 0;
    virtual unique_ptr<PaymentProcessor> createProcessor() = 0;
    virtual ~PaymentFactory() = default;
};

class CheckoutService {
public:
    CheckoutService(PaymentFactory& factory) : factory(factory) {}

    void checkout(const string& amount) {
        auto form = factory.createForm();
        auto processor = factory.createProcessor();

        form->collectDetails();
        processor->process(amount, *form);
    }

private:
    PaymentFactory& factory;
};

class CreditCardForm : public PaymentForm {
    string cardNumber = "4111-1111-1111-1111";
    string expiry = "12/26";
public:
    void collectDetails() override {
        cout << "Collecting credit card details..." << endl;
        cout << "Card Number: " << cardNumber << endl;
        cout << "Expiry: " << expiry << endl;
    }

    string getSummary() override { return "CreditCard ending in 1111"; }
};

class CreditCardProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via Visa/Mastercard network..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "Transaction approved!" << endl;
    }
};

class CreditCardFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<CreditCardForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<CreditCardProcessor>(); }
};

int main() {
    CreditCardFactory factory;
    CheckoutService checkout(factory);
    checkout.checkout("$149.99");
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
        CheckoutService checkout = new CheckoutService(new CreditCardFactory());
        checkout.Checkout("$149.99");
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

interface PaymentFactory
{
    PaymentForm CreateForm();
    PaymentProcessor CreateProcessor();
}

class CheckoutService
{
    private readonly PaymentFactory factory;

    public CheckoutService(PaymentFactory factory)
    {
        this.factory = factory;
    }

    public void Checkout(string amount)
    {
        PaymentForm form = factory.CreateForm();
        PaymentProcessor processor = factory.CreateProcessor();

        form.CollectDetails();
        processor.Process(amount, form);
    }
}

class CreditCardForm : PaymentForm
{
    private string cardNumber = "4111-1111-1111-1111";
    private string expiry = "12/26";

    public void CollectDetails()
    {
        Console.WriteLine("Collecting credit card details...");
        Console.WriteLine("Card Number: " + cardNumber);
        Console.WriteLine("Expiry: " + expiry);
    }

    public string GetSummary()
    {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via Visa/Mastercard network...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("Transaction approved!");
    }
}

class CreditCardFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new CreditCardForm(); }

    public PaymentProcessor CreateProcessor() { return new CreditCardProcessor(); }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type PaymentFactory interface {
	CreateForm() PaymentForm
	CreateProcessor() PaymentProcessor
}

type CheckoutService struct {
	factory PaymentFactory
}

func NewCheckoutService(factory PaymentFactory) *CheckoutService {
	return &CheckoutService{factory: factory}
}

func (c *CheckoutService) Checkout(amount string) {
	form := c.factory.CreateForm()
	processor := c.factory.CreateProcessor()

	form.CollectDetails()
	processor.Process(amount, form)
}

type CreditCardForm struct {
	cardNumber string
	expiry     string
}

func NewCreditCardForm() *CreditCardForm {
	return &CreditCardForm{cardNumber: "4111-1111-1111-1111", expiry: "12/26"}
}

func (f *CreditCardForm) CollectDetails() {
	fmt.Println("Collecting credit card details...")
	fmt.Println("Card Number: " + f.cardNumber)
	fmt.Println("Expiry: " + f.expiry)
}

func (f *CreditCardForm) GetSummary() string {
	return "CreditCard ending in 1111"
}

type CreditCardProcessor struct{}

func (p *CreditCardProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via Visa/Mastercard network...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("Transaction approved!")
}

type CreditCardFactory struct{}

func (f *CreditCardFactory) CreateForm() PaymentForm { return NewCreditCardForm() }

func (f *CreditCardFactory) CreateProcessor() PaymentProcessor { return &CreditCardProcessor{} }

func main() {
	checkout := NewCheckoutService(&CreditCardFactory{})
	checkout.Checkout("$149.99")
}

```

**Step 7: Wire Everything Together**

The entry point is the only place that references concrete factories.

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        System.out.println("=== Credit Card Checkout ===");
        CheckoutService creditCard = new CheckoutService(new CreditCardFactory());
        creditCard.checkout("$149.99");

        System.out.println();

        System.out.println("=== PayPal Checkout ===");
        CheckoutService paypal = new CheckoutService(new PayPalFactory());
        paypal.checkout("$149.99");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class PaymentFactory(ABC):
    @abstractmethod
    def create_form(self):
        pass

    @abstractmethod
    def create_processor(self):
        pass


class CheckoutService:
    def __init__(self, factory):
        self.factory = factory

    def checkout(self, amount):
        form = self.factory.create_form()
        processor = self.factory.create_processor()

        form.collect_details()
        processor.process(amount, form)


class CreditCardForm(PaymentForm):
    def __init__(self):
        self.card_number = "4111-1111-1111-1111"
        self.expiry = "12/26"

    def collect_details(self):
        print("Collecting credit card details...")
        print(f"Card Number: {self.card_number}")
        print(f"Expiry: {self.expiry}")

    def get_summary(self):
        return "CreditCard ending in 1111"


class CreditCardProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via Visa/Mastercard network...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("Transaction approved!")


class PayPalForm(PaymentForm):
    def __init__(self):
        self.email = "user@paypal.com"

    def collect_details(self):
        print("Redirecting to PayPal login...")
        print(f"PayPal Account: {self.email}")

    def get_summary(self):
        return f"PayPal account: {self.email}"


class PayPalProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via PayPal API...")
        print(f"Charging {amount} to {form.get_summary()}")
        print("PayPal payment confirmed!")


class CreditCardFactory(PaymentFactory):
    def create_form(self):
        return CreditCardForm()

    def create_processor(self):
        return CreditCardProcessor()


class PayPalFactory(PaymentFactory):
    def create_form(self):
        return PayPalForm()

    def create_processor(self):
        return PayPalProcessor()


if __name__ == "__main__":
    print("=== Credit Card Checkout ===")
    credit_card = CheckoutService(CreditCardFactory())
    credit_card.checkout("$149.99")

    print()

    print("=== PayPal Checkout ===")
    paypal = CheckoutService(PayPalFactory())
    paypal.checkout("$149.99")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("=== Credit Card Checkout ===");
        CheckoutService creditCard = new CheckoutService(new CreditCardFactory());
        creditCard.checkout("$149.99");

        System.out.println();

        System.out.println("=== PayPal Checkout ===");
        CheckoutService paypal = new CheckoutService(new PayPalFactory());
        paypal.checkout("$149.99");
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}

class CheckoutService {
    private final PaymentFactory factory;

    public CheckoutService(PaymentFactory factory) {
        this.factory = factory;
    }

    public void checkout(String amount) {
        PaymentForm form           = factory.createForm();
        PaymentProcessor processor = factory.createProcessor();

        form.collectDetails();
        processor.process(amount, form);
    }
}

class CreditCardForm implements PaymentForm {
    private String cardNumber = "4111-1111-1111-1111";
    private String expiry = "12/26";

    @Override
    public void collectDetails() {
        System.out.println("Collecting credit card details...");
        System.out.println("Card Number: " + cardNumber);
        System.out.println("Expiry: " + expiry);
    }

    @Override
    public String getSummary() {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via Visa/Mastercard network...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("Transaction approved!");
    }
}

class PayPalForm implements PaymentForm {
    private String email = "user@paypal.com";

    @Override
    public void collectDetails() {
        System.out.println("Redirecting to PayPal login...");
        System.out.println("PayPal Account: " + email);
    }

    @Override
    public String getSummary() {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via PayPal API...");
        System.out.println("Charging " + amount + " to " + form.getSummary());
        System.out.println("PayPal payment confirmed!");
    }
}

class CreditCardFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CreditCardForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CreditCardProcessor(); }
}

class PayPalFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new PayPalForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new PayPalProcessor(); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class PaymentFactory {
public:
    virtual unique_ptr<PaymentForm> createForm() = 0;
    virtual unique_ptr<PaymentProcessor> createProcessor() = 0;
    virtual ~PaymentFactory() = default;
};

class CheckoutService {
public:
    CheckoutService(PaymentFactory& factory) : factory(factory) {}

    void checkout(const string& amount) {
        auto form = factory.createForm();
        auto processor = factory.createProcessor();

        form->collectDetails();
        processor->process(amount, *form);
    }

private:
    PaymentFactory& factory;
};

class CreditCardForm : public PaymentForm {
    string cardNumber = "4111-1111-1111-1111";
    string expiry = "12/26";
public:
    void collectDetails() override {
        cout << "Collecting credit card details..." << endl;
        cout << "Card Number: " << cardNumber << endl;
        cout << "Expiry: " << expiry << endl;
    }

    string getSummary() override { return "CreditCard ending in 1111"; }
};

class CreditCardProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via Visa/Mastercard network..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "Transaction approved!" << endl;
    }
};

class PayPalForm : public PaymentForm {
    string email = "user@paypal.com";
public:
    void collectDetails() override {
        cout << "Redirecting to PayPal login..." << endl;
        cout << "PayPal Account: " << email << endl;
    }

    string getSummary() override { return "PayPal account: " + email; }
};

class PayPalProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via PayPal API..." << endl;
        cout << "Charging " << amount << " to " << form.getSummary() << endl;
        cout << "PayPal payment confirmed!" << endl;
    }
};

class CreditCardFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<CreditCardForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<CreditCardProcessor>(); }
};

class PayPalFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<PayPalForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<PayPalProcessor>(); }
};

int main() {
    cout << "=== Credit Card Checkout ===" << endl;
    CreditCardFactory ccFactory;
    CheckoutService creditCard(ccFactory);
    creditCard.checkout("$149.99");

    cout << endl;

    cout << "=== PayPal Checkout ===" << endl;
    PayPalFactory ppFactory;
    CheckoutService paypal(ppFactory);
    paypal.checkout("$149.99");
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
        Console.WriteLine("=== Credit Card Checkout ===");
        CheckoutService creditCard = new CheckoutService(new CreditCardFactory());
        creditCard.Checkout("$149.99");

        Console.WriteLine();

        Console.WriteLine("=== PayPal Checkout ===");
        CheckoutService paypal = new CheckoutService(new PayPalFactory());
        paypal.Checkout("$149.99");
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

interface PaymentFactory
{
    PaymentForm CreateForm();
    PaymentProcessor CreateProcessor();
}

class CheckoutService
{
    private readonly PaymentFactory factory;

    public CheckoutService(PaymentFactory factory)
    {
        this.factory = factory;
    }

    public void Checkout(string amount)
    {
        PaymentForm form = factory.CreateForm();
        PaymentProcessor processor = factory.CreateProcessor();

        form.CollectDetails();
        processor.Process(amount, form);
    }
}

class CreditCardForm : PaymentForm
{
    private string cardNumber = "4111-1111-1111-1111";
    private string expiry = "12/26";

    public void CollectDetails()
    {
        Console.WriteLine("Collecting credit card details...");
        Console.WriteLine("Card Number: " + cardNumber);
        Console.WriteLine("Expiry: " + expiry);
    }

    public string GetSummary()
    {
        return "CreditCard ending in 1111";
    }
}

class CreditCardProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via Visa/Mastercard network...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("Transaction approved!");
    }
}

class PayPalForm : PaymentForm
{
    private string email = "user@paypal.com";

    public void CollectDetails()
    {
        Console.WriteLine("Redirecting to PayPal login...");
        Console.WriteLine("PayPal Account: " + email);
    }

    public string GetSummary()
    {
        return "PayPal account: " + email;
    }
}

class PayPalProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via PayPal API...");
        Console.WriteLine("Charging " + amount + " to " + form.GetSummary());
        Console.WriteLine("PayPal payment confirmed!");
    }
}

class CreditCardFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new CreditCardForm(); }

    public PaymentProcessor CreateProcessor() { return new CreditCardProcessor(); }
}

class PayPalFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new PayPalForm(); }

    public PaymentProcessor CreateProcessor() { return new PayPalProcessor(); }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type PaymentFactory interface {
	CreateForm() PaymentForm
	CreateProcessor() PaymentProcessor
}

type CheckoutService struct {
	factory PaymentFactory
}

func NewCheckoutService(factory PaymentFactory) *CheckoutService {
	return &CheckoutService{factory: factory}
}

func (c *CheckoutService) Checkout(amount string) {
	form := c.factory.CreateForm()
	processor := c.factory.CreateProcessor()

	form.CollectDetails()
	processor.Process(amount, form)
}

type CreditCardForm struct {
	cardNumber string
	expiry     string
}

func NewCreditCardForm() *CreditCardForm {
	return &CreditCardForm{cardNumber: "4111-1111-1111-1111", expiry: "12/26"}
}

func (f *CreditCardForm) CollectDetails() {
	fmt.Println("Collecting credit card details...")
	fmt.Println("Card Number: " + f.cardNumber)
	fmt.Println("Expiry: " + f.expiry)
}

func (f *CreditCardForm) GetSummary() string {
	return "CreditCard ending in 1111"
}

type CreditCardProcessor struct{}

func (p *CreditCardProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via Visa/Mastercard network...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("Transaction approved!")
}

type PayPalForm struct {
	email string
}

func NewPayPalForm() *PayPalForm {
	return &PayPalForm{email: "user@paypal.com"}
}

func (f *PayPalForm) CollectDetails() {
	fmt.Println("Redirecting to PayPal login...")
	fmt.Println("PayPal Account: " + f.email)
}

func (f *PayPalForm) GetSummary() string {
	return "PayPal account: " + f.email
}

type PayPalProcessor struct{}

func (p *PayPalProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via PayPal API...")
	fmt.Println("Charging " + amount + " to " + form.GetSummary())
	fmt.Println("PayPal payment confirmed!")
}

type CreditCardFactory struct{}

func (f *CreditCardFactory) CreateForm() PaymentForm { return NewCreditCardForm() }

func (f *CreditCardFactory) CreateProcessor() PaymentProcessor { return &CreditCardProcessor{} }

type PayPalFactory struct{}

func (f *PayPalFactory) CreateForm() PaymentForm { return NewPayPalForm() }

func (f *PayPalFactory) CreateProcessor() PaymentProcessor { return &PayPalProcessor{} }

func main() {
	fmt.Println("=== Credit Card Checkout ===")
	creditCard := NewCheckoutService(&CreditCardFactory{})
	creditCard.Checkout("$149.99")

	fmt.Println()

	fmt.Println("=== PayPal Checkout ===")
	paypal := NewCheckoutService(&PayPalFactory{})
	paypal.Checkout("$149.99")
}

```

Output

**java**

```java
=== Credit Card Checkout ===
Collecting credit card details...
Card Number: 4111-1111-1111-1111
Expiry: 12/26
Processing via Visa/Mastercard network...
Charging $149.99 to CreditCard ending in 1111
Transaction approved!

=== PayPal Checkout ===
Redirecting to PayPal login...
PayPal Account: user@paypal.com
Processing via PayPal API...
Charging $149.99 to PayPal account: user@paypal.com
PayPal payment confirmed!
```

**Step 8: Adding a New Payment Method**

Want to add Crypto payments? Two new product classes and one new factory. Zero existing code changes.

**javascript**

```javascript
class CryptoForm implements PaymentForm {
    @Override
    public void collectDetails() {
        System.out.println("Scanning crypto wallet QR code...");
    }

    @Override
    public String getSummary() {
        return "Crypto wallet: 0x742d...";
    }
}

class CryptoProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via blockchain network...");
        System.out.println("Transferring " + amount + " to " + form.getSummary());
        System.out.println("Transaction confirmed on blockchain!");
    }
}

class CryptoFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CryptoForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CryptoProcessor(); }
}
```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class PaymentFactory(ABC):
    @abstractmethod
    def create_form(self):
        pass

    @abstractmethod
    def create_processor(self):
        pass


class CheckoutService:
    def __init__(self, factory):
        self.factory = factory

    def checkout(self, amount):
        form = self.factory.create_form()
        processor = self.factory.create_processor()

        form.collect_details()
        processor.process(amount, form)


class CryptoForm(PaymentForm):
    def collect_details(self):
        print("Scanning crypto wallet QR code...")

    def get_summary(self):
        return "Crypto wallet: 0x742d..."


class CryptoProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via blockchain network...")
        print(f"Transferring {amount} to {form.get_summary()}")
        print("Transaction confirmed on blockchain!")


class CryptoFactory(PaymentFactory):
    def create_form(self):
        return CryptoForm()

    def create_processor(self):
        return CryptoProcessor()


if __name__ == "__main__":
    crypto = CheckoutService(CryptoFactory())
    crypto.checkout("$149.99")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CheckoutService crypto = new CheckoutService(new CryptoFactory());
        crypto.checkout("$149.99");
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}

class CheckoutService {
    private final PaymentFactory factory;

    public CheckoutService(PaymentFactory factory) {
        this.factory = factory;
    }

    public void checkout(String amount) {
        PaymentForm form           = factory.createForm();
        PaymentProcessor processor = factory.createProcessor();

        form.collectDetails();
        processor.process(amount, form);
    }
}

class CryptoForm implements PaymentForm {
    @Override
    public void collectDetails() {
        System.out.println("Scanning crypto wallet QR code...");
    }

    @Override
    public String getSummary() {
        return "Crypto wallet: 0x742d...";
    }
}

class CryptoProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via blockchain network...");
        System.out.println("Transferring " + amount + " to " + form.getSummary());
        System.out.println("Transaction confirmed on blockchain!");
    }
}

class CryptoFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CryptoForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CryptoProcessor(); }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class PaymentFactory {
public:
    virtual unique_ptr<PaymentForm> createForm() = 0;
    virtual unique_ptr<PaymentProcessor> createProcessor() = 0;
    virtual ~PaymentFactory() = default;
};

class CheckoutService {
public:
    CheckoutService(PaymentFactory& factory) : factory(factory) {}

    void checkout(const string& amount) {
        auto form = factory.createForm();
        auto processor = factory.createProcessor();

        form->collectDetails();
        processor->process(amount, *form);
    }

private:
    PaymentFactory& factory;
};

class CryptoForm : public PaymentForm {
public:
    void collectDetails() override {
        cout << "Scanning crypto wallet QR code..." << endl;
    }

    string getSummary() override { return "Crypto wallet: 0x742d..."; }
};

class CryptoProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via blockchain network..." << endl;
        cout << "Transferring " << amount << " to " << form.getSummary() << endl;
        cout << "Transaction confirmed on blockchain!" << endl;
    }
};

class CryptoFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<CryptoForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<CryptoProcessor>(); }
};

int main() {
    CryptoFactory factory;
    CheckoutService crypto(factory);
    crypto.checkout("$149.99");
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
        CheckoutService crypto = new CheckoutService(new CryptoFactory());
        crypto.Checkout("$149.99");
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

interface PaymentFactory
{
    PaymentForm CreateForm();
    PaymentProcessor CreateProcessor();
}

class CheckoutService
{
    private readonly PaymentFactory factory;

    public CheckoutService(PaymentFactory factory)
    {
        this.factory = factory;
    }

    public void Checkout(string amount)
    {
        PaymentForm form = factory.CreateForm();
        PaymentProcessor processor = factory.CreateProcessor();

        form.CollectDetails();
        processor.Process(amount, form);
    }
}

class CryptoForm : PaymentForm
{
    public void CollectDetails()
    {
        Console.WriteLine("Scanning crypto wallet QR code...");
    }

    public string GetSummary()
    {
        return "Crypto wallet: 0x742d...";
    }
}

class CryptoProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via blockchain network...");
        Console.WriteLine("Transferring " + amount + " to " + form.GetSummary());
        Console.WriteLine("Transaction confirmed on blockchain!");
    }
}

class CryptoFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new CryptoForm(); }

    public PaymentProcessor CreateProcessor() { return new CryptoProcessor(); }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type PaymentFactory interface {
	CreateForm() PaymentForm
	CreateProcessor() PaymentProcessor
}

type CheckoutService struct {
	factory PaymentFactory
}

func NewCheckoutService(factory PaymentFactory) *CheckoutService {
	return &CheckoutService{factory: factory}
}

func (c *CheckoutService) Checkout(amount string) {
	form := c.factory.CreateForm()
	processor := c.factory.CreateProcessor()

	form.CollectDetails()
	processor.Process(amount, form)
}

type CryptoForm struct{}

func (f *CryptoForm) CollectDetails() {
	fmt.Println("Scanning crypto wallet QR code...")
}

func (f *CryptoForm) GetSummary() string {
	return "Crypto wallet: 0x742d..."
}

type CryptoProcessor struct{}

func (p *CryptoProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via blockchain network...")
	fmt.Println("Transferring " + amount + " to " + form.GetSummary())
	fmt.Println("Transaction confirmed on blockchain!")
}

type CryptoFactory struct{}

func (f *CryptoFactory) CreateForm() PaymentForm { return &CryptoForm{} }

func (f *CryptoFactory) CreateProcessor() PaymentProcessor { return &CryptoProcessor{} }

func main() {
	crypto := NewCheckoutService(&CryptoFactory{})
	crypto.Checkout("$149.99")
}

```

Plug it in. Nothing else changes.

**java**

```java
public class Main {
    public static void main(String[] args) {
        CheckoutService crypto = new CheckoutService(new CryptoFactory());
        crypto.checkout("$149.99");
    }
}

interface PaymentForm {
    void collectDetails();
    String getSummary();
}

interface PaymentProcessor {
    void process(String amount, PaymentForm form);
}

interface PaymentFactory {
    PaymentForm      createForm();
    PaymentProcessor createProcessor();
}

class CheckoutService {
    private final PaymentFactory factory;

    public CheckoutService(PaymentFactory factory) {
        this.factory = factory;
    }

    public void checkout(String amount) {
        PaymentForm form           = factory.createForm();
        PaymentProcessor processor = factory.createProcessor();

        form.collectDetails();
        processor.process(amount, form);
    }
}

class CryptoForm implements PaymentForm {
    @Override
    public void collectDetails() {
        System.out.println("Scanning crypto wallet QR code...");
    }

    @Override
    public String getSummary() {
        return "Crypto wallet: 0x742d...";
    }
}

class CryptoProcessor implements PaymentProcessor {
    @Override
    public void process(String amount, PaymentForm form) {
        System.out.println("Processing via blockchain network...");
        System.out.println("Transferring " + amount + " to " + form.getSummary());
        System.out.println("Transaction confirmed on blockchain!");
    }
}

class CryptoFactory implements PaymentFactory {
    @Override
    public PaymentForm createForm()           { return new CryptoForm();      }

    @Override
    public PaymentProcessor createProcessor() { return new CryptoProcessor(); }
}

```

**python**

```python
from abc import ABC, abstractmethod


class PaymentForm(ABC):
    @abstractmethod
    def collect_details(self):
        pass

    @abstractmethod
    def get_summary(self):
        pass


class PaymentProcessor(ABC):
    @abstractmethod
    def process(self, amount, form):
        pass


class PaymentFactory(ABC):
    @abstractmethod
    def create_form(self):
        pass

    @abstractmethod
    def create_processor(self):
        pass


class CheckoutService:
    def __init__(self, factory):
        self.factory = factory

    def checkout(self, amount):
        form = self.factory.create_form()
        processor = self.factory.create_processor()

        form.collect_details()
        processor.process(amount, form)


class CryptoForm(PaymentForm):
    def collect_details(self):
        print("Scanning crypto wallet QR code...")

    def get_summary(self):
        return "Crypto wallet: 0x742d..."


class CryptoProcessor(PaymentProcessor):
    def process(self, amount, form):
        print("Processing via blockchain network...")
        print(f"Transferring {amount} to {form.get_summary()}")
        print("Transaction confirmed on blockchain!")


class CryptoFactory(PaymentFactory):
    def create_form(self):
        return CryptoForm()

    def create_processor(self):
        return CryptoProcessor()


if __name__ == "__main__":
    crypto = CheckoutService(CryptoFactory())
    crypto.checkout("$149.99")
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class PaymentForm {
public:
    virtual void collectDetails() = 0;
    virtual string getSummary() = 0;
    virtual ~PaymentForm() = default;
};

class PaymentProcessor {
public:
    virtual void process(const string& amount, PaymentForm& form) = 0;
    virtual ~PaymentProcessor() = default;
};

class PaymentFactory {
public:
    virtual unique_ptr<PaymentForm> createForm() = 0;
    virtual unique_ptr<PaymentProcessor> createProcessor() = 0;
    virtual ~PaymentFactory() = default;
};

class CheckoutService {
public:
    CheckoutService(PaymentFactory& factory) : factory(factory) {}

    void checkout(const string& amount) {
        auto form = factory.createForm();
        auto processor = factory.createProcessor();

        form->collectDetails();
        processor->process(amount, *form);
    }

private:
    PaymentFactory& factory;
};

class CryptoForm : public PaymentForm {
public:
    void collectDetails() override {
        cout << "Scanning crypto wallet QR code..." << endl;
    }

    string getSummary() override { return "Crypto wallet: 0x742d..."; }
};

class CryptoProcessor : public PaymentProcessor {
public:
    void process(const string& amount, PaymentForm& form) override {
        cout << "Processing via blockchain network..." << endl;
        cout << "Transferring " << amount << " to " << form.getSummary() << endl;
        cout << "Transaction confirmed on blockchain!" << endl;
    }
};

class CryptoFactory : public PaymentFactory {
public:
    unique_ptr<PaymentForm> createForm() override { return make_unique<CryptoForm>(); }
    unique_ptr<PaymentProcessor> createProcessor() override { return make_unique<CryptoProcessor>(); }
};

int main() {
    CryptoFactory factory;
    CheckoutService crypto(factory);
    crypto.checkout("$149.99");
    return 0;
}
```

**javascript**

```javascript
CheckoutService crypto = new CheckoutService(new CryptoFactory());
crypto.checkout("$149.99");
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        CheckoutService crypto = new CheckoutService(new CryptoFactory());
        crypto.Checkout("$149.99");
    }
}

interface PaymentForm
{
    void CollectDetails();
    string GetSummary();
}

interface PaymentProcessor
{
    void Process(string amount, PaymentForm form);
}

interface PaymentFactory
{
    PaymentForm CreateForm();
    PaymentProcessor CreateProcessor();
}

class CheckoutService
{
    private readonly PaymentFactory factory;

    public CheckoutService(PaymentFactory factory)
    {
        this.factory = factory;
    }

    public void Checkout(string amount)
    {
        PaymentForm form = factory.CreateForm();
        PaymentProcessor processor = factory.CreateProcessor();

        form.CollectDetails();
        processor.Process(amount, form);
    }
}

class CryptoForm : PaymentForm
{
    public void CollectDetails()
    {
        Console.WriteLine("Scanning crypto wallet QR code...");
    }

    public string GetSummary()
    {
        return "Crypto wallet: 0x742d...";
    }
}

class CryptoProcessor : PaymentProcessor
{
    public void Process(string amount, PaymentForm form)
    {
        Console.WriteLine("Processing via blockchain network...");
        Console.WriteLine("Transferring " + amount + " to " + form.GetSummary());
        Console.WriteLine("Transaction confirmed on blockchain!");
    }
}

class CryptoFactory : PaymentFactory
{
    public PaymentForm CreateForm() { return new CryptoForm(); }

    public PaymentProcessor CreateProcessor() { return new CryptoProcessor(); }
}

```

**go**

```go
package main

import "fmt"

type PaymentForm interface {
	CollectDetails()
	GetSummary() string
}

type PaymentProcessor interface {
	Process(amount string, form PaymentForm)
}

type PaymentFactory interface {
	CreateForm() PaymentForm
	CreateProcessor() PaymentProcessor
}

type CheckoutService struct {
	factory PaymentFactory
}

func NewCheckoutService(factory PaymentFactory) *CheckoutService {
	return &CheckoutService{factory: factory}
}

func (c *CheckoutService) Checkout(amount string) {
	form := c.factory.CreateForm()
	processor := c.factory.CreateProcessor()

	form.CollectDetails()
	processor.Process(amount, form)
}

type CryptoForm struct{}

func (f *CryptoForm) CollectDetails() {
	fmt.Println("Scanning crypto wallet QR code...")
}

func (f *CryptoForm) GetSummary() string {
	return "Crypto wallet: 0x742d..."
}

type CryptoProcessor struct{}

func (p *CryptoProcessor) Process(amount string, form PaymentForm) {
	fmt.Println("Processing via blockchain network...")
	fmt.Println("Transferring " + amount + " to " + form.GetSummary())
	fmt.Println("Transaction confirmed on blockchain!")
}

type CryptoFactory struct{}

func (f *CryptoFactory) CreateForm() PaymentForm { return &CryptoForm{} }

func (f *CryptoFactory) CreateProcessor() PaymentProcessor { return &CryptoProcessor{} }

func main() {
	crypto := NewCheckoutService(&CryptoFactory{})
	crypto.Checkout("$149.99")
}

```

**What We Achieved**

- Zero mixing risk** `CreditCardFactory` can only produce credit card objects. Pairing a credit card form with a PayPal processor is impossible.  

- Open/Closed Principle** new payment method means new classes only. Nothing existing is touched.  

- Clean client** `CheckoutService` never knows which payment method it is using. Swap the factory and the entire behavior changes.  

- Easy to test** inject a mock factory in tests without changing a single line of client code.
