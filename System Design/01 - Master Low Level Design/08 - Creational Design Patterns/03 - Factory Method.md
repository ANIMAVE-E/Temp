# Factory Method

*Master Low Level Design › Creational Design Patterns*

Source: https://algorithmxlr8.io/lld/factory-method

Have you ever written a block of`if-else`statements just to decide which object to create?

**javascript**

```javascript
if (type.equals("Dog")) {
    animal = new Dog();
} else if (type.equals("Cat")) {
    animal = new Cat();
} else if (type.equals("Bird")) {
    animal = new Bird();
}
```

**python**

```python
class Dog:
    pass


class Cat:
    pass


class Bird:
    pass


def create_animal(type_):
    animal = None
    if type_ == "Dog":
        animal = Dog()
    elif type_ == "Cat":
        animal = Cat()
    elif type_ == "Bird":
        animal = Bird()
    return animal


if __name__ == "__main__":
    animal = create_animal("Cat")
    print(f"Created: {type(animal).__name__}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Object animal = AnimalFactory.createAnimal("Cat");
        System.out.println("Created: " + animal.getClass().getSimpleName());
    }
}

class Dog {}
class Cat {}
class Bird {}

class AnimalFactory {
    public static Object createAnimal(String type) {
        Object animal = null;
        if (type.equals("Dog")) {
            animal = new Dog();
        } else if (type.equals("Cat")) {
            animal = new Cat();
        } else if (type.equals("Bird")) {
            animal = new Bird();
        }
        return animal;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Dog {};
class Cat {};
class Bird {};

int main() {
    string type = "Cat";
    string createdName;

    if (type == "Dog") {
        Dog animal;
        createdName = "Dog";
    } else if (type == "Cat") {
        Cat animal;
        createdName = "Cat";
    } else if (type == "Bird") {
        Bird animal;
        createdName = "Bird";
    }

    cout << "Created: " << createdName << endl;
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
        object animal = AnimalFactory.CreateAnimal("Cat");
        Console.WriteLine("Created: " + animal.GetType().Name);
    }
}

class Dog { }
class Cat { }
class Bird { }

class AnimalFactory
{
    public static object CreateAnimal(string type)
    {
        object animal = null;
        if (type == "Dog")
        {
            animal = new Dog();
        }
        else if (type == "Cat")
        {
            animal = new Cat();
        }
        else if (type == "Bird")
        {
            animal = new Bird();
        }
        return animal;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

type Dog struct{}
type Cat struct{}
type Bird struct{}

type AnimalFactory struct{}

func (f AnimalFactory) createAnimal(animalType string) interface{} {
	var animal interface{}
	if animalType == "Dog" {
		animal = &Dog{}
	} else if animalType == "Cat" {
		animal = &Cat{}
	} else if animalType == "Bird" {
		animal = &Bird{}
	}
	return animal
}

func main() {
	animal := AnimalFactory{}.createAnimal("Cat")
	fmt.Println("Created: " + reflect.TypeOf(animal).Elem().Name())
}

```

It works. Until you add more types. Until the same block appears in five places. Until every new type means editing existing code.

This is exactly what the **Factory Method Pattern** fixes.

Instead of scattering `new` keywords everywhere, the Factory Method gives you one clean place to create objects without hardwiring your code to specific classes.

It is useful when:

- The exact type needed is not known until runtime.
- Object creation logic is complex or repetitive.
- You want new types without touching existing code.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Processing Payments

Imagine you are building an e-commerce app that processes payments. At first, it is simple. You only support credit card payments.

A single class takes care of that.

**javascript**

```javascript
class CreditCardPayment {
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}
```

**python**

```python
class CreditCardPayment:
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


if __name__ == "__main__":
    payment = CreditCardPayment()
    payment.process("$100")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CreditCardPayment payment = new CreditCardPayment();
        payment.process("$100");
    }
}

class CreditCardPayment {
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class CreditCardPayment {
public:
    void process(const string& amount) {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

int main() {
    CreditCardPayment payment;
    payment.process("$100");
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
        CreditCardPayment payment = new CreditCardPayment();
        payment.Process("$100");
    }
}

class CreditCardPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

```

**go**

```go
package main

import "fmt"

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

func main() {
	payment := &CreditCardPayment{}
	payment.process("$100")
}

```

To use it in our service, we create the payment object and call the`process()`method.

**javascript**

```javascript
class PaymentService {
    public void processPayment(String amount) {
        CreditCardPayment payment = new CreditCardPayment();
        payment.process(amount);
    }
}
```

**python**

```python
class CreditCardPayment:
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PaymentService:
    def process_payment(self, amount):
        payment = CreditCardPayment()
        payment.process(amount)


if __name__ == "__main__":
    service = PaymentService()
    service.process_payment("$100")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        service.processPayment("$100");
    }
}

class CreditCardPayment {
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PaymentService {
    public void processPayment(String amount) {
        CreditCardPayment payment = new CreditCardPayment();
        payment.process(amount);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class CreditCardPayment {
public:
    void process(const string& amount) {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PaymentService {
public:
    void processPayment(const string& amount) {
        CreditCardPayment payment;
        payment.process(amount);
    }
};

int main() {
    PaymentService service;
    service.processPayment("$100");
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
        PaymentService service = new PaymentService();
        service.ProcessPayment("$100");
    }
}

class CreditCardPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PaymentService
{
    public void ProcessPayment(string amount)
    {
        CreditCardPayment payment = new CreditCardPayment();
        payment.Process(amount);
    }
}

```

**go**

```go
package main

import "fmt"

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PaymentService struct{}

func (s *PaymentService) processPayment(amount string) {
	payment := &CreditCardPayment{}
	payment.process(amount)
}

func main() {
	service := &PaymentService{}
	service.processPayment("$100")
}

```

All good. But then comes a new requirement: support PayPal payments.

So you add a new class and update `PaymentService` with a new `if` block.

**javascript**

```javascript
class PaymentService {
    public void processPayment(String type, String amount) {
        if (type.equals("CREDIT_CARD")) {
            CreditCardPayment payment = new CreditCardPayment();
            payment.process(amount);
        } else if (type.equals("PAYPAL")) {
            PayPalPayment payment = new PayPalPayment();
            payment.process(amount);
        }
    }
}
```

**python**

```python
class CreditCardPayment:
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment:
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class PaymentService:
    def process_payment(self, type_, amount):
        if type_ == "CREDIT_CARD":
            payment = CreditCardPayment()
            payment.process(amount)
        elif type_ == "PAYPAL":
            payment = PayPalPayment()
            payment.process(amount)


if __name__ == "__main__":
    service = PaymentService()
    service.process_payment("CREDIT_CARD", "$100")
    service.process_payment("PAYPAL", "$250")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        service.processPayment("CREDIT_CARD", "$100");
        service.processPayment("PAYPAL", "$250");
    }
}

class CreditCardPayment {
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment {
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class PaymentService {
    public void processPayment(String type, String amount) {
        if (type.equals("CREDIT_CARD")) {
            CreditCardPayment payment = new CreditCardPayment();
            payment.process(amount);
        } else if (type.equals("PAYPAL")) {
            PayPalPayment payment = new PayPalPayment();
            payment.process(amount);
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class CreditCardPayment {
public:
    void process(const string& amount) {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment {
public:
    void process(const string& amount) {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class PaymentService {
public:
    void processPayment(const string& type, const string& amount) {
        if (type == "CREDIT_CARD") {
            CreditCardPayment payment;
            payment.process(amount);
        } else if (type == "PAYPAL") {
            PayPalPayment payment;
            payment.process(amount);
        }
    }
};

int main() {
    PaymentService service;
    service.processPayment("CREDIT_CARD", "$100");
    service.processPayment("PAYPAL", "$250");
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
        PaymentService service = new PaymentService();
        service.ProcessPayment("CREDIT_CARD", "$100");
        service.ProcessPayment("PAYPAL", "$250");
    }
}

class CreditCardPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class PaymentService
{
    public void ProcessPayment(string type, string amount)
    {
        if (type == "CREDIT_CARD")
        {
            CreditCardPayment payment = new CreditCardPayment();
            payment.Process(amount);
        }
        else if (type == "PAYPAL")
        {
            PayPalPayment payment = new PayPalPayment();
            payment.Process(amount);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type PaymentService struct{}

func (s *PaymentService) processPayment(paymentType string, amount string) {
	if paymentType == "CREDIT_CARD" {
		payment := &CreditCardPayment{}
		payment.process(amount)
	} else if paymentType == "PAYPAL" {
		payment := &PayPalPayment{}
		payment.process(amount)
	}
}

func main() {
	service := &PaymentService{}
	service.processPayment("CREDIT_CARD", "$100")
	service.processPayment("PAYPAL", "$250")
}

```

Slightly more complex but still manageable. Then the business wants crypto payments. Then bank transfers. Then Apple Pay.

Each one adds another branch:

**javascript**

```javascript
class PaymentService {
    public void processPayment(String type, String amount) {
        if (type.equals("CREDIT_CARD")) {
            CreditCardPayment payment = new CreditCardPayment();
            payment.process(amount);
        } else if (type.equals("PAYPAL")) {
            PayPalPayment payment = new PayPalPayment();
            payment.process(amount);
        } else if (type.equals("CRYPTO")) {
            CryptoPayment payment = new CryptoPayment();
            payment.process(amount);
        } else if (type.equals("BANK_TRANSFER")) {
            BankTransferPayment payment = new BankTransferPayment();
            payment.process(amount);
        } else if (type.equals("APPLE_PAY")) {
            ApplePayPayment payment = new ApplePayPayment();
            payment.process(amount);
        }
    }
}

```

**python**

```python
class CreditCardPayment:
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment:
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class CryptoPayment:
    def process(self, amount):
        print(f"Processing crypto payment of {amount}")


class BankTransferPayment:
    def process(self, amount):
        print(f"Processing bank transfer of {amount}")


class ApplePayPayment:
    def process(self, amount):
        print(f"Processing Apple Pay payment of {amount}")


class PaymentService:
    def process_payment(self, type_, amount):
        if type_ == "CREDIT_CARD":
            payment = CreditCardPayment()
            payment.process(amount)
        elif type_ == "PAYPAL":
            payment = PayPalPayment()
            payment.process(amount)
        elif type_ == "CRYPTO":
            payment = CryptoPayment()
            payment.process(amount)
        elif type_ == "BANK_TRANSFER":
            payment = BankTransferPayment()
            payment.process(amount)
        elif type_ == "APPLE_PAY":
            payment = ApplePayPayment()
            payment.process(amount)


if __name__ == "__main__":
    service = PaymentService()
    service.process_payment("CREDIT_CARD", "$100")
    service.process_payment("PAYPAL", "$250")
    service.process_payment("CRYPTO", "$500")
    service.process_payment("BANK_TRANSFER", "$1000")
    service.process_payment("APPLE_PAY", "$75")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        service.processPayment("CREDIT_CARD", "$100");
        service.processPayment("PAYPAL", "$250");
        service.processPayment("CRYPTO", "$500");
        service.processPayment("BANK_TRANSFER", "$1000");
        service.processPayment("APPLE_PAY", "$75");
    }
}

class CreditCardPayment {
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment {
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment {
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment {
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}

class ApplePayPayment {
    public void process(String amount) {
        System.out.println("Processing Apple Pay payment of " + amount);
    }
}

class PaymentService {
    public void processPayment(String type, String amount) {
        if (type.equals("CREDIT_CARD")) {
            CreditCardPayment payment = new CreditCardPayment();
            payment.process(amount);
        } else if (type.equals("PAYPAL")) {
            PayPalPayment payment = new PayPalPayment();
            payment.process(amount);
        } else if (type.equals("CRYPTO")) {
            CryptoPayment payment = new CryptoPayment();
            payment.process(amount);
        } else if (type.equals("BANK_TRANSFER")) {
            BankTransferPayment payment = new BankTransferPayment();
            payment.process(amount);
        } else if (type.equals("APPLE_PAY")) {
            ApplePayPayment payment = new ApplePayPayment();
            payment.process(amount);
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class CreditCardPayment {
public:
    void process(const string& amount) {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment {
public:
    void process(const string& amount) {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class CryptoPayment {
public:
    void process(const string& amount) {
        cout << "Processing crypto payment of " << amount << endl;
    }
};

class BankTransferPayment {
public:
    void process(const string& amount) {
        cout << "Processing bank transfer of " << amount << endl;
    }
};

class ApplePayPayment {
public:
    void process(const string& amount) {
        cout << "Processing Apple Pay payment of " << amount << endl;
    }
};

class PaymentService {
public:
    void processPayment(const string& type, const string& amount) {
        if (type == "CREDIT_CARD") {
            CreditCardPayment payment;
            payment.process(amount);
        } else if (type == "PAYPAL") {
            PayPalPayment payment;
            payment.process(amount);
        } else if (type == "CRYPTO") {
            CryptoPayment payment;
            payment.process(amount);
        } else if (type == "BANK_TRANSFER") {
            BankTransferPayment payment;
            payment.process(amount);
        } else if (type == "APPLE_PAY") {
            ApplePayPayment payment;
            payment.process(amount);
        }
    }
};

int main() {
    PaymentService service;
    service.processPayment("CREDIT_CARD", "$100");
    service.processPayment("PAYPAL", "$250");
    service.processPayment("CRYPTO", "$500");
    service.processPayment("BANK_TRANSFER", "$1000");
    service.processPayment("APPLE_PAY", "$75");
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
        PaymentService service = new PaymentService();
        service.ProcessPayment("CREDIT_CARD", "$100");
        service.ProcessPayment("PAYPAL", "$250");
        service.ProcessPayment("CRYPTO", "$500");
        service.ProcessPayment("BANK_TRANSFER", "$1000");
        service.ProcessPayment("APPLE_PAY", "$75");
    }
}

class CreditCardPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing bank transfer of " + amount);
    }
}

class ApplePayPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing Apple Pay payment of " + amount);
    }
}

class PaymentService
{
    public void ProcessPayment(string type, string amount)
    {
        if (type == "CREDIT_CARD")
        {
            CreditCardPayment payment = new CreditCardPayment();
            payment.Process(amount);
        }
        else if (type == "PAYPAL")
        {
            PayPalPayment payment = new PayPalPayment();
            payment.Process(amount);
        }
        else if (type == "CRYPTO")
        {
            CryptoPayment payment = new CryptoPayment();
            payment.Process(amount);
        }
        else if (type == "BANK_TRANSFER")
        {
            BankTransferPayment payment = new BankTransferPayment();
            payment.Process(amount);
        }
        else if (type == "APPLE_PAY")
        {
            ApplePayPayment payment = new ApplePayPayment();
            payment.Process(amount);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type CryptoPayment struct{}

func (p *CryptoPayment) process(amount string) {
	fmt.Println("Processing crypto payment of " + amount)
}

type BankTransferPayment struct{}

func (p *BankTransferPayment) process(amount string) {
	fmt.Println("Processing bank transfer of " + amount)
}

type ApplePayPayment struct{}

func (p *ApplePayPayment) process(amount string) {
	fmt.Println("Processing Apple Pay payment of " + amount)
}

type PaymentService struct{}

func (s *PaymentService) processPayment(paymentType string, amount string) {
	if paymentType == "CREDIT_CARD" {
		payment := &CreditCardPayment{}
		payment.process(amount)
	} else if paymentType == "PAYPAL" {
		payment := &PayPalPayment{}
		payment.process(amount)
	} else if paymentType == "CRYPTO" {
		payment := &CryptoPayment{}
		payment.process(amount)
	} else if paymentType == "BANK_TRANSFER" {
		payment := &BankTransferPayment{}
		payment.process(amount)
	} else if paymentType == "APPLE_PAY" {
		payment := &ApplePayPayment{}
		payment.process(amount)
	}
}

func main() {
	service := &PaymentService{}
	service.processPayment("CREDIT_CARD", "$100")
	service.processPayment("PAYPAL", "$250")
	service.processPayment("CRYPTO", "$500")
	service.processPayment("BANK_TRANSFER", "$1000")
	service.processPayment("APPLE_PAY", "$75")
}

```

Now, `PaymentService` has become a giant control tower. It creates every type of payment, knows how each one works, and decides which one to use all in a single place.

Here’s what the dependency structure looks like:

![The problem - PaymentService depends on every payment type](../images/factory-method/1784838129884-536829892.png)

Adding a sixth payment method means modifying `PaymentService` yet again.

This becomes a nightmare to maintain:

- Every new payment method forces you to modify the same core class.
- Testing is painful because object creation is tangled with business logic.
- It violates the Open/Closed Principle the class cannot be extended without modification.

---

## 2. Simple Factory: A First Attempt

Before jumping to the full Factory Method pattern, there is a common intermediate step: extract the creation logic into a separate class.

This is called the **Simple Factory.** It is not a formal Gang of Four pattern, but it is one of the most practical refactoring techniques in real-world codebases.

The idea is straightforward: create a separate class whose only job is to centralize object creation. The payment service no longer needs to know which concrete class to instantiate. It asks the factory.

**javascript**

```javascript
class SimplePaymentFactory {
    public static Payment createPayment(String type) {
        return switch (type) {
            case "CREDIT_CARD"   -> new CreditCardPayment();
            case "PAYPAL"        -> new PayPalPayment();
            case "CRYPTO"        -> new CryptoPayment();
            case "BANK_TRANSFER" -> new BankTransferPayment();
            case "APPLE_PAY"     -> new ApplePayPayment();
            default -> throw new IllegalArgumentException("Unknown payment type: " + type);
        };
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment(Payment):
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class CryptoPayment(Payment):
    def process(self, amount):
        print(f"Processing crypto payment of {amount}")


class BankTransferPayment(Payment):
    def process(self, amount):
        print(f"Processing bank transfer of {amount}")


class ApplePayPayment(Payment):
    def process(self, amount):
        print(f"Processing Apple Pay payment of {amount}")


class SimplePaymentFactory:
    @staticmethod
    def create_payment(type_):
        payments = {
            "CREDIT_CARD": CreditCardPayment,
            "PAYPAL": PayPalPayment,
            "CRYPTO": CryptoPayment,
            "BANK_TRANSFER": BankTransferPayment,
            "APPLE_PAY": ApplePayPayment,
        }
        if type_ not in payments:
            raise ValueError(f"Unknown payment type: {type_}")
        return payments[type_]()


if __name__ == "__main__":
    payment = SimplePaymentFactory.create_payment("PAYPAL")
    payment.process("$250")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Payment payment = SimplePaymentFactory.createPayment("PAYPAL");
        payment.process("$250");
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}

class ApplePayPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing Apple Pay payment of " + amount);
    }
}

class SimplePaymentFactory {
    public static Payment createPayment(String type) {
        return switch (type) {
            case "CREDIT_CARD"   -> new CreditCardPayment();
            case "PAYPAL"        -> new PayPalPayment();
            case "CRYPTO"        -> new CryptoPayment();
            case "BANK_TRANSFER" -> new BankTransferPayment();
            case "APPLE_PAY"     -> new ApplePayPayment();
            default -> throw new IllegalArgumentException("Unknown payment type: " + type);
        };
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class CryptoPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing crypto payment of " << amount << endl;
    }
};

class BankTransferPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing bank transfer of " << amount << endl;
    }
};

class ApplePayPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing Apple Pay payment of " << amount << endl;
    }
};

class SimplePaymentFactory {
public:
    static unique_ptr<Payment> createPayment(const string& type) {
        if (type == "CREDIT_CARD") return make_unique<CreditCardPayment>();
        if (type == "PAYPAL") return make_unique<PayPalPayment>();
        if (type == "CRYPTO") return make_unique<CryptoPayment>();
        if (type == "BANK_TRANSFER") return make_unique<BankTransferPayment>();
        if (type == "APPLE_PAY") return make_unique<ApplePayPayment>();
        throw invalid_argument("Unknown payment type: " + type);
    }
};

int main() {
    auto payment = SimplePaymentFactory::createPayment("PAYPAL");
    payment->process("$250");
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
        IPayment payment = SimplePaymentFactory.CreatePayment("PAYPAL");
        payment.Process("$250");
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing bank transfer of " + amount);
    }
}

class ApplePayPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing Apple Pay payment of " + amount);
    }
}

class SimplePaymentFactory
{
    public static IPayment CreatePayment(string type)
    {
        switch (type)
        {
            case "CREDIT_CARD":
                return new CreditCardPayment();
            case "PAYPAL":
                return new PayPalPayment();
            case "CRYPTO":
                return new CryptoPayment();
            case "BANK_TRANSFER":
                return new BankTransferPayment();
            case "APPLE_PAY":
                return new ApplePayPayment();
            default:
                throw new ArgumentException("Unknown payment type: " + type);
        }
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

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type CryptoPayment struct{}

func (p *CryptoPayment) process(amount string) {
	fmt.Println("Processing crypto payment of " + amount)
}

type BankTransferPayment struct{}

func (p *BankTransferPayment) process(amount string) {
	fmt.Println("Processing bank transfer of " + amount)
}

type ApplePayPayment struct{}

func (p *ApplePayPayment) process(amount string) {
	fmt.Println("Processing Apple Pay payment of " + amount)
}

type SimplePaymentFactory struct{}

func (f SimplePaymentFactory) createPayment(paymentType string) (Payment, error) {
	switch paymentType {
	case "CREDIT_CARD":
		return &CreditCardPayment{}, nil
	case "PAYPAL":
		return &PayPalPayment{}, nil
	case "CRYPTO":
		return &CryptoPayment{}, nil
	case "BANK_TRANSFER":
		return &BankTransferPayment{}, nil
	case "APPLE_PAY":
		return &ApplePayPayment{}, nil
	default:
		return nil, errors.New("Unknown payment type: " + paymentType)
	}
}

func main() {
	payment, err := SimplePaymentFactory{}.createPayment("PAYPAL")
	if err != nil {
		fmt.Println(err)
		return
	}
	payment.process("$250")
}

```

All creation logic is now in one place.`PaymentService`is now much cleaner:

**javascript**

```javascript
class PaymentService {
    public void processPayment(String type, String amount) {
        Payment payment = SimplePaymentFactory.createPayment(type);
        payment.process(amount);
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment(Payment):
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class CryptoPayment(Payment):
    def process(self, amount):
        print(f"Processing crypto payment of {amount}")


class BankTransferPayment(Payment):
    def process(self, amount):
        print(f"Processing bank transfer of {amount}")


class ApplePayPayment(Payment):
    def process(self, amount):
        print(f"Processing Apple Pay payment of {amount}")


class SimplePaymentFactory:
    @staticmethod
    def create_payment(type_):
        payments = {
            "CREDIT_CARD": CreditCardPayment,
            "PAYPAL": PayPalPayment,
            "CRYPTO": CryptoPayment,
            "BANK_TRANSFER": BankTransferPayment,
            "APPLE_PAY": ApplePayPayment,
        }
        if type_ not in payments:
            raise ValueError(f"Unknown payment type: {type_}")
        return payments[type_]()


class PaymentService:
    def process_payment(self, type_, amount):
        payment = SimplePaymentFactory.create_payment(type_)
        payment.process(amount)


if __name__ == "__main__":
    service = PaymentService()
    service.process_payment("CREDIT_CARD", "$100")
    service.process_payment("CRYPTO", "$500")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        service.processPayment("CREDIT_CARD", "$100");
        service.processPayment("CRYPTO", "$500");
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}

class ApplePayPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing Apple Pay payment of " + amount);
    }
}

class SimplePaymentFactory {
    public static Payment createPayment(String type) {
        return switch (type) {
            case "CREDIT_CARD"   -> new CreditCardPayment();
            case "PAYPAL"        -> new PayPalPayment();
            case "CRYPTO"        -> new CryptoPayment();
            case "BANK_TRANSFER" -> new BankTransferPayment();
            case "APPLE_PAY"     -> new ApplePayPayment();
            default -> throw new IllegalArgumentException("Unknown payment type: " + type);
        };
    }
}

class PaymentService {
    public void processPayment(String type, String amount) {
        Payment payment = SimplePaymentFactory.createPayment(type);
        payment.process(amount);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class CryptoPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing crypto payment of " << amount << endl;
    }
};

class BankTransferPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing bank transfer of " << amount << endl;
    }
};

class ApplePayPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing Apple Pay payment of " << amount << endl;
    }
};

class SimplePaymentFactory {
public:
    static unique_ptr<Payment> createPayment(const string& type) {
        if (type == "CREDIT_CARD") return make_unique<CreditCardPayment>();
        if (type == "PAYPAL") return make_unique<PayPalPayment>();
        if (type == "CRYPTO") return make_unique<CryptoPayment>();
        if (type == "BANK_TRANSFER") return make_unique<BankTransferPayment>();
        if (type == "APPLE_PAY") return make_unique<ApplePayPayment>();
        throw invalid_argument("Unknown payment type: " + type);
    }
};

class PaymentService {
public:
    void processPayment(const string& type, const string& amount) {
        auto payment = SimplePaymentFactory::createPayment(type);
        payment->process(amount);
    }
};

int main() {
    PaymentService service;
    service.processPayment("CREDIT_CARD", "$100");
    service.processPayment("CRYPTO", "$500");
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
        PaymentService service = new PaymentService();
        service.ProcessPayment("CREDIT_CARD", "$100");
        service.ProcessPayment("CRYPTO", "$500");
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing bank transfer of " + amount);
    }
}

class ApplePayPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing Apple Pay payment of " + amount);
    }
}

class SimplePaymentFactory
{
    public static IPayment CreatePayment(string type)
    {
        switch (type)
        {
            case "CREDIT_CARD":
                return new CreditCardPayment();
            case "PAYPAL":
                return new PayPalPayment();
            case "CRYPTO":
                return new CryptoPayment();
            case "BANK_TRANSFER":
                return new BankTransferPayment();
            case "APPLE_PAY":
                return new ApplePayPayment();
            default:
                throw new ArgumentException("Unknown payment type: " + type);
        }
    }
}

class PaymentService
{
    public void ProcessPayment(string type, string amount)
    {
        IPayment payment = SimplePaymentFactory.CreatePayment(type);
        payment.Process(amount);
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

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type CryptoPayment struct{}

func (p *CryptoPayment) process(amount string) {
	fmt.Println("Processing crypto payment of " + amount)
}

type BankTransferPayment struct{}

func (p *BankTransferPayment) process(amount string) {
	fmt.Println("Processing bank transfer of " + amount)
}

type ApplePayPayment struct{}

func (p *ApplePayPayment) process(amount string) {
	fmt.Println("Processing Apple Pay payment of " + amount)
}

type SimplePaymentFactory struct{}

func (f SimplePaymentFactory) createPayment(paymentType string) (Payment, error) {
	switch paymentType {
	case "CREDIT_CARD":
		return &CreditCardPayment{}, nil
	case "PAYPAL":
		return &PayPalPayment{}, nil
	case "CRYPTO":
		return &CryptoPayment{}, nil
	case "BANK_TRANSFER":
		return &BankTransferPayment{}, nil
	case "APPLE_PAY":
		return &ApplePayPayment{}, nil
	default:
		return nil, errors.New("Unknown payment type: " + paymentType)
	}
}

type PaymentService struct{}

func (s *PaymentService) processPayment(paymentType string, amount string) {
	payment, err := SimplePaymentFactory{}.createPayment(paymentType)
	if err != nil {
		fmt.Println(err)
		return
	}
	payment.process(amount)
}

func main() {
	service := &PaymentService{}
	service.processPayment("CREDIT_CARD", "$100")
	service.processPayment("CRYPTO", "$500")
}

```

This is much better. The service only *uses* the payment object it does not construct it.

Adding new types becomes easier because you only modify the factory, not every service that depends on payments.

But as your product grows and you continue adding new payment methods, something starts to feel off again. Your `SimplePaymentFactory` is beginning to look eerily similar to the bloated code you just refactored away from.

Every time you introduce a new payment method cryptocurrency, BNPL, gift cards you’re right back to modifying the same `switch` statement.

That’s not very Open/Closed, is it?

![Simple Factory - centralized creation, must edit for new types](../images/factory-method/1784838130285-397853065.png)

Your system is better but it is still not open to extension without modification. You are still hardcoding the decision logic and centralizing creation in one place. Every new payment method means reopening this class and editing it.

You need each payment type to take responsibility for its own creation instead of one factory knowing about all of them.

And that is exactly the problem the **Factory Method Pattern** was designed to solve.

---

## 3. What is the Factory Method Pattern?

The Factory Method Pattern takes object creation and hands it off to subclasses. Instead of one central factory deciding what to create, you delegate that responsibility to specialized classes that each know exactly what they need to produce.

In simpler terms:

- Each subclass defines its own way of creating an object.
- The base class defines a common interface for creation but never decides what the object actually is.
- The base class defines the workflow subclasses fill in the details.

So instead of:

**java**

```java
public class Main {
    static Payment createPayment(String type) {
        if (type.equals("CREDIT_CARD")) return new CreditCardPayment();
        if (type.equals("PAYPAL")) return new PayPalPayment();
        throw new IllegalArgumentException("Unknown payment type: " + type);
    }

    public static void main(String[] args) {
        createPayment("CREDIT_CARD").process("$100");
        createPayment("PAYPAL").process("$250");
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment(Payment):
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


def create_payment(type_):
    if type_ == "CREDIT_CARD":
        return CreditCardPayment()
    if type_ == "PAYPAL":
        return PayPalPayment()
    raise ValueError(f"Unknown payment type: {type_}")


def main():
    create_payment("CREDIT_CARD").process("$100")
    create_payment("PAYPAL").process("$250")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

unique_ptr<Payment> createPayment(const string& type) {
    if (type == "CREDIT_CARD") return make_unique<CreditCardPayment>();
    if (type == "PAYPAL") return make_unique<PayPalPayment>();
    throw invalid_argument("Unknown payment type: " + type);
}

int main() {
    createPayment("CREDIT_CARD")->process("$100");
    createPayment("PAYPAL")->process("$250");
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static IPayment CreatePayment(string type)
    {
        if (type == "CREDIT_CARD") return new CreditCardPayment();
        if (type == "PAYPAL") return new PayPalPayment();
        throw new ArgumentException("Unknown payment type: " + type);
    }

    public static void Main(string[] args)
    {
        CreatePayment("CREDIT_CARD").Process("$100");
        CreatePayment("PAYPAL").Process("$250");
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

func createPayment(paymentType string) Payment {
	if paymentType == "CREDIT_CARD" {
		return &CreditCardPayment{}
	}
	if paymentType == "PAYPAL" {
		return &PayPalPayment{}
	}
	panic("Unknown payment type: " + paymentType)
}

func main() {
	createPayment("CREDIT_CARD").process("$100")
	createPayment("PAYPAL").process("$250")
}

```

- **// CreditCardPaymentCreator** knows it should return new CreditCardPayment()
- **// PayPalPaymentCreator **knows it should return new PayPalPayment()

Creationlogic isdecentralized.Eachtype owns its own creation.

#### Real-World Analogy

Think of a car manufacturing company.

If the system works like a **Simple Factory**, there is one central factory floor that decides whether to build a sedan, an SUV, or a truck. All construction logic lives in that single place.

With the **Factory Method**, things are organized differently. Each specialized plant the Sedan Plant, the SUV Plant, the Truck Plant knows exactly how to build its own vehicle.

The company headquarters doesn’t worry about *how* each vehicle is built. It simply tells the appropriate plant to start production.

![Factory Method pattern - UML class diagram](../images/factory-method/1784837815182-717880169.png)

#### The Four Participants

The Factory Method pattern is built around four core roles. Each one has a clear responsibility, and together they decouple object creation from object usage.

**1. Product `Payment`**

The interface that defines the contract for all payment objects. Every concrete payment implements `process()`. The rest of the system only ever talks to this interface never to `CreditCardPayment` or `PayPalPayment` directly.

**2. ConcreteProduct `CreditCardPayment`, `PayPalPayment`, `CryptoPayment`**

The actual classes that implement the `Payment`interface. Each one handles its own processing logic internally. They all share the same `process()` signature but do completely different things behind the scenes.

**3. Creator `PaymentCreator`**

An abstract class that declares the factory method `createPayment()` which subclasses must implement. It also contains shared logic the `processPayment()` method calls `createPayment()` to get the right payment object and then uses it. The Creator defines the workflow. Subclasses fill in the details.

**4. ConcreteCreator `CreditCardPaymentCreator`, `PayPalPaymentCreator`**

Subclasses of `PaymentCreator` that override the factory method to return their specific payment type. Each creator is paired with exactly one product.

- `CreditCardPaymentCreator` returns `new CreditCardPayment()`
- `PayPalPaymentCreator` returns `new PayPalPayment()`

---

## 4. How It Works

Here is the Factory Method workflow step by step:

![Factory Method pattern - sequence diagram](../images/factory-method/1784837815679-386819389.png)

**Step 1: Client selects a Creator** The client decides which ConcreteCreator to use based on configuration or business logic. If the user pays by credit card, the client instantiates `CreditCardPaymentCreator`.

**Step 2: Client calls a method on the Creator** The client calls `processPayment("$100")`. This method lives in the abstract `PaymentCreator` class not in the concrete subclass.

**Step 3: Creator calls the factory method** Inside `processPayment()`, the Creator calls `createPayment()`. Since the Creator is abstract, this call is dispatched to the ConcreteCreator's override.

**Step 4: ConcreteCreator returns a ConcreteProduct** `CreditCardPaymentCreator.createPayment()` returns a `new CreditCardPayment()`. The Creator receives it as the `Payment` interface type it never knows the concrete class.

**Step 5: Creator uses the product** The Creator calls `payment.process("$100")` on the object it just received. The correct concrete payment behavior executes.

Here's a fresh version using the Payment example:

---

## 5. Implementing Factory Method

Let's implement the Factory Method pattern for our payment system step by step.

##### Step 1: Define the Product Interface

This is the contract that all payment types must follow. Any code that works with payments only depends on this interface.

**javascript**

```javascript
interface Payment {
    void process(String amount);
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


if __name__ == "__main__":
    print("Payment interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Payment interface defined.");
    }
}

interface Payment {
    void process(String amount);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

int main() {
    cout << "Payment interface defined." << endl;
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
        Console.WriteLine("Payment interface defined.");
    }
}

interface IPayment
{
    void Process(string amount);
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

func main() {
	fmt.Println("Payment interface defined.")
}

```

##### Step 2: Define Concrete Products

Each payment type implements the interface with its own behavior.

**javascript**

```javascript
class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment(Payment):
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class CryptoPayment(Payment):
    def process(self, amount):
        print(f"Processing crypto payment of {amount}")


class BankTransferPayment(Payment):
    def process(self, amount):
        print(f"Processing bank transfer of {amount}")


if __name__ == "__main__":
    payments = [CreditCardPayment(), PayPalPayment(), CryptoPayment(), BankTransferPayment()]
    for payment in payments:
        payment.process("$100")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Payment[] payments = {
            new CreditCardPayment(),
            new PayPalPayment(),
            new CryptoPayment(),
            new BankTransferPayment()
        };
        for (Payment payment : payments) {
            payment.process("$100");
        }
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class CryptoPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing crypto payment of " << amount << endl;
    }
};

class BankTransferPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing bank transfer of " << amount << endl;
    }
};

int main() {
    vector<unique_ptr<Payment>> payments;
    payments.push_back(make_unique<CreditCardPayment>());
    payments.push_back(make_unique<PayPalPayment>());
    payments.push_back(make_unique<CryptoPayment>());
    payments.push_back(make_unique<BankTransferPayment>());

    for (auto& payment : payments) {
        payment->process("$100");
    }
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
        IPayment[] payments =
        {
            new CreditCardPayment(),
            new PayPalPayment(),
            new CryptoPayment(),
            new BankTransferPayment()
        };
        foreach (IPayment payment in payments)
        {
            payment.Process("$100");
        }
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing bank transfer of " + amount);
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type CryptoPayment struct{}

func (p *CryptoPayment) process(amount string) {
	fmt.Println("Processing crypto payment of " + amount)
}

type BankTransferPayment struct{}

func (p *BankTransferPayment) process(amount string) {
	fmt.Println("Processing bank transfer of " + amount)
}

func main() {
	payments := []Payment{
		&CreditCardPayment{},
		&PayPalPayment{},
		&CryptoPayment{},
		&BankTransferPayment{},
	}
	for _, payment := range payments {
		payment.process("$100")
	}
}

```

##### Step 3: Define an Abstract Creator

We create an abstract class that declares the factory method `createPayment()` and includes shared behavior like `processPayment()` that defines the high-level logic.

The Creator defines the flow. Subclasses fill in the details.

**javascript**

```javascript
abstract class PaymentCreator {
    // Factory Method - subclasses decide what to create
    public abstract Payment createPayment();

    // Shared logic that uses the factory method
    public void processPayment(String amount) {
        Payment payment = createPayment();
        payment.process(amount);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class PaymentCreator(ABC):
    @abstractmethod
    def create_payment(self):
        pass

    def process_payment(self, amount):
        payment = self.create_payment()
        payment.process(amount)


if __name__ == "__main__":
    print("PaymentCreator abstract class defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("PaymentCreator abstract class defined.");
    }
}

interface Payment {
    void process(String amount);
}

abstract class PaymentCreator {
    // Factory Method - subclasses decide what to create
    public abstract Payment createPayment();

    // Shared logic that uses the factory method
    public void processPayment(String amount) {
        Payment payment = createPayment();
        payment.process(amount);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class PaymentCreator {
public:
    // Factory Method - subclasses decide what to create
    virtual unique_ptr<Payment> createPayment() = 0;

    // Shared logic that uses the factory method
    void processPayment(const string& amount) {
        auto payment = createPayment();
        payment->process(amount);
    }

    virtual ~PaymentCreator() = default;
};

int main() {
    cout << "PaymentCreator abstract class defined." << endl;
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
        Console.WriteLine("PaymentCreator abstract class defined.");
    }
}

interface IPayment
{
    void Process(string amount);
}

abstract class PaymentCreator
{
    public abstract IPayment CreatePayment();

    public void ProcessPayment(string amount)
    {
        IPayment payment = CreatePayment();
        payment.Process(amount);
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type PaymentCreator interface {
	createPayment() Payment
}

func processPayment(creator PaymentCreator, amount string) {
	payment := creator.createPayment()
	payment.process(amount)
}

func main() {
	fmt.Println("PaymentCreator abstract class defined.")
}

```

This class does not know what payment it is processing but it knows how to process it. It defers the choice of payment type entirely to its subclasses.

##### Step 4: Define Concrete Creators

Each concrete creator extends the abstract creator and overrides the factory method to return its specific product.

**javascript**

```javascript
class CreditCardPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CreditCardPayment();
    }
}

class PayPalPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new PayPalPayment();
    }
}

class CryptoPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CryptoPayment();
    }
}

class BankTransferPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new BankTransferPayment();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment(Payment):
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class CryptoPayment(Payment):
    def process(self, amount):
        print(f"Processing crypto payment of {amount}")


class BankTransferPayment(Payment):
    def process(self, amount):
        print(f"Processing bank transfer of {amount}")


class PaymentCreator(ABC):
    @abstractmethod
    def create_payment(self):
        pass

    def process_payment(self, amount):
        payment = self.create_payment()
        payment.process(amount)


class CreditCardPaymentCreator(PaymentCreator):
    def create_payment(self):
        return CreditCardPayment()


class PayPalPaymentCreator(PaymentCreator):
    def create_payment(self):
        return PayPalPayment()


class CryptoPaymentCreator(PaymentCreator):
    def create_payment(self):
        return CryptoPayment()


class BankTransferPaymentCreator(PaymentCreator):
    def create_payment(self):
        return BankTransferPayment()


if __name__ == "__main__":
    creator = PayPalPaymentCreator()
    creator.process_payment("$250")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentCreator creator = new PayPalPaymentCreator();
        creator.processPayment("$250");
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}

abstract class PaymentCreator {
    public abstract Payment createPayment();

    public void processPayment(String amount) {
        Payment payment = createPayment();
        payment.process(amount);
    }
}

class CreditCardPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CreditCardPayment();
    }
}

class PayPalPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new PayPalPayment();
    }
}

class CryptoPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CryptoPayment();
    }
}

class BankTransferPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new BankTransferPayment();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class CryptoPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing crypto payment of " << amount << endl;
    }
};

class BankTransferPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing bank transfer of " << amount << endl;
    }
};

class PaymentCreator {
public:
    virtual unique_ptr<Payment> createPayment() = 0;

    void processPayment(const string& amount) {
        auto payment = createPayment();
        payment->process(amount);
    }

    virtual ~PaymentCreator() = default;
};

class CreditCardPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<CreditCardPayment>(); }
};

class PayPalPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<PayPalPayment>(); }
};

class CryptoPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<CryptoPayment>(); }
};

class BankTransferPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<BankTransferPayment>(); }
};

int main() {
    unique_ptr<PaymentCreator> creator = make_unique<PayPalPaymentCreator>();
    creator->processPayment("$250");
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
        PaymentCreator creator = new PayPalPaymentCreator();
        creator.ProcessPayment("$250");
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing bank transfer of " + amount);
    }
}

abstract class PaymentCreator
{
    public abstract IPayment CreatePayment();

    public void ProcessPayment(string amount)
    {
        IPayment payment = CreatePayment();
        payment.Process(amount);
    }
}

class CreditCardPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new CreditCardPayment();
    }
}

class PayPalPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new PayPalPayment();
    }
}

class CryptoPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new CryptoPayment();
    }
}

class BankTransferPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new BankTransferPayment();
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type CryptoPayment struct{}

func (p *CryptoPayment) process(amount string) {
	fmt.Println("Processing crypto payment of " + amount)
}

type BankTransferPayment struct{}

func (p *BankTransferPayment) process(amount string) {
	fmt.Println("Processing bank transfer of " + amount)
}

type PaymentCreator interface {
	createPayment() Payment
}

func processPayment(creator PaymentCreator, amount string) {
	payment := creator.createPayment()
	payment.process(amount)
}

type CreditCardPaymentCreator struct{}

func (c *CreditCardPaymentCreator) createPayment() Payment {
	return &CreditCardPayment{}
}

type PayPalPaymentCreator struct{}

func (c *PayPalPaymentCreator) createPayment() Payment {
	return &PayPalPayment{}
}

type CryptoPaymentCreator struct{}

func (c *CryptoPaymentCreator) createPayment() Payment {
	return &CryptoPayment{}
}

type BankTransferPaymentCreator struct{}

func (c *BankTransferPaymentCreator) createPayment() Payment {
	return &BankTransferPayment{}
}

func main() {
	var creator PaymentCreator = &PayPalPaymentCreator{}
	processPayment(creator, "$250")
}

```

No conditionals. No switch statements. Each class knows exactly what it creates and nothing else.

##### Step 5: Client Code

Here is how your application uses this architecture:

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        PaymentCreator creator;

        // Credit Card Payment
        creator = new CreditCardPaymentCreator();
        creator.processPayment("$100");

        // PayPal Payment
        creator = new PayPalPaymentCreator();
        creator.processPayment("$250");

        // Crypto Payment
        creator = new CryptoPaymentCreator();
        creator.processPayment("$500");

        // Bank Transfer
        creator = new BankTransferPaymentCreator();
        creator.processPayment("$1000");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class PayPalPayment(Payment):
    def process(self, amount):
        print(f"Processing PayPal payment of {amount}")


class CryptoPayment(Payment):
    def process(self, amount):
        print(f"Processing crypto payment of {amount}")


class BankTransferPayment(Payment):
    def process(self, amount):
        print(f"Processing bank transfer of {amount}")


class PaymentCreator(ABC):
    @abstractmethod
    def create_payment(self):
        pass

    def process_payment(self, amount):
        payment = self.create_payment()
        payment.process(amount)


class CreditCardPaymentCreator(PaymentCreator):
    def create_payment(self):
        return CreditCardPayment()


class PayPalPaymentCreator(PaymentCreator):
    def create_payment(self):
        return PayPalPayment()


class CryptoPaymentCreator(PaymentCreator):
    def create_payment(self):
        return CryptoPayment()


class BankTransferPaymentCreator(PaymentCreator):
    def create_payment(self):
        return BankTransferPayment()


if __name__ == "__main__":
    # Credit Card Payment
    creator = CreditCardPaymentCreator()
    creator.process_payment("$100")

    # PayPal Payment
    creator = PayPalPaymentCreator()
    creator.process_payment("$250")

    # Crypto Payment
    creator = CryptoPaymentCreator()
    creator.process_payment("$500")

    # Bank Transfer
    creator = BankTransferPaymentCreator()
    creator.process_payment("$1000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentCreator creator;

        // Credit Card Payment
        creator = new CreditCardPaymentCreator();
        creator.processPayment("$100");

        // PayPal Payment
        creator = new PayPalPaymentCreator();
        creator.processPayment("$250");

        // Crypto Payment
        creator = new CryptoPaymentCreator();
        creator.processPayment("$500");

        // Bank Transfer
        creator = new BankTransferPaymentCreator();
        creator.processPayment("$1000");
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class PayPalPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing bank transfer of " + amount);
    }
}

abstract class PaymentCreator {
    public abstract Payment createPayment();

    public void processPayment(String amount) {
        Payment payment = createPayment();
        payment.process(amount);
    }
}

class CreditCardPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CreditCardPayment();
    }
}

class PayPalPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new PayPalPayment();
    }
}

class CryptoPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CryptoPayment();
    }
}

class BankTransferPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new BankTransferPayment();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class PayPalPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing PayPal payment of " << amount << endl;
    }
};

class CryptoPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing crypto payment of " << amount << endl;
    }
};

class BankTransferPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing bank transfer of " << amount << endl;
    }
};

class PaymentCreator {
public:
    virtual unique_ptr<Payment> createPayment() = 0;

    void processPayment(const string& amount) {
        auto payment = createPayment();
        payment->process(amount);
    }

    virtual ~PaymentCreator() = default;
};

class CreditCardPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<CreditCardPayment>(); }
};

class PayPalPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<PayPalPayment>(); }
};

class CryptoPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<CryptoPayment>(); }
};

class BankTransferPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<BankTransferPayment>(); }
};

int main() {
    unique_ptr<PaymentCreator> creator;

    // Credit Card Payment
    creator = make_unique<CreditCardPaymentCreator>();
    creator->processPayment("$100");

    // PayPal Payment
    creator = make_unique<PayPalPaymentCreator>();
    creator->processPayment("$250");

    // Crypto Payment
    creator = make_unique<CryptoPaymentCreator>();
    creator->processPayment("$500");

    // Bank Transfer
    creator = make_unique<BankTransferPaymentCreator>();
    creator->processPayment("$1000");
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
        PaymentCreator creator;

        creator = new CreditCardPaymentCreator();
        creator.ProcessPayment("$100");

        creator = new PayPalPaymentCreator();
        creator.ProcessPayment("$250");

        creator = new CryptoPaymentCreator();
        creator.ProcessPayment("$500");

        creator = new BankTransferPaymentCreator();
        creator.ProcessPayment("$1000");
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class PayPalPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing PayPal payment of " + amount);
    }
}

class CryptoPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing crypto payment of " + amount);
    }
}

class BankTransferPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing bank transfer of " + amount);
    }
}

abstract class PaymentCreator
{
    public abstract IPayment CreatePayment();

    public void ProcessPayment(string amount)
    {
        IPayment payment = CreatePayment();
        payment.Process(amount);
    }
}

class CreditCardPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new CreditCardPayment();
    }
}

class PayPalPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new PayPalPayment();
    }
}

class CryptoPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new CryptoPayment();
    }
}

class BankTransferPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new BankTransferPayment();
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type PayPalPayment struct{}

func (p *PayPalPayment) process(amount string) {
	fmt.Println("Processing PayPal payment of " + amount)
}

type CryptoPayment struct{}

func (p *CryptoPayment) process(amount string) {
	fmt.Println("Processing crypto payment of " + amount)
}

type BankTransferPayment struct{}

func (p *BankTransferPayment) process(amount string) {
	fmt.Println("Processing bank transfer of " + amount)
}

type PaymentCreator interface {
	createPayment() Payment
}

func processPayment(creator PaymentCreator, amount string) {
	payment := creator.createPayment()
	payment.process(amount)
}

type CreditCardPaymentCreator struct{}

func (c *CreditCardPaymentCreator) createPayment() Payment {
	return &CreditCardPayment{}
}

type PayPalPaymentCreator struct{}

func (c *PayPalPaymentCreator) createPayment() Payment {
	return &PayPalPayment{}
}

type CryptoPaymentCreator struct{}

func (c *CryptoPaymentCreator) createPayment() Payment {
	return &CryptoPayment{}
}

type BankTransferPaymentCreator struct{}

func (c *BankTransferPaymentCreator) createPayment() Payment {
	return &BankTransferPayment{}
}

func main() {
	var creator PaymentCreator

	creator = &CreditCardPaymentCreator{}
	processPayment(creator, "$100")

	creator = &PayPalPaymentCreator{}
	processPayment(creator, "$250")

	creator = &CryptoPaymentCreator{}
	processPayment(creator, "$500")

	creator = &BankTransferPaymentCreator{}
	processPayment(creator, "$1000")
}

```

##### Step 6: Adding a New Payment Type

This is where the pattern pays off. Say you want to add Apple Pay. With the old approach you would crack open an existing class, add another branch, and risk breaking everything around it.

With Factory Method, you simply create two new classes:

**javascript**

```javascript
class ApplePayPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing Apple Pay payment of " + amount);
    }
}

class ApplePayPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new ApplePayPayment();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class PaymentCreator(ABC):
    @abstractmethod
    def create_payment(self):
        pass

    def process_payment(self, amount):
        payment = self.create_payment()
        payment.process(amount)


class ApplePayPayment(Payment):
    def process(self, amount):
        print(f"Processing Apple Pay payment of {amount}")


class ApplePayPaymentCreator(PaymentCreator):
    def create_payment(self):
        return ApplePayPayment()


if __name__ == "__main__":
    creator = ApplePayPaymentCreator()
    creator.process_payment("$75")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentCreator creator = new ApplePayPaymentCreator();
        creator.processPayment("$75");
    }
}

interface Payment {
    void process(String amount);
}

abstract class PaymentCreator {
    public abstract Payment createPayment();

    public void processPayment(String amount) {
        Payment payment = createPayment();
        payment.process(amount);
    }
}

class ApplePayPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing Apple Pay payment of " + amount);
    }
}

class ApplePayPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new ApplePayPayment();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class PaymentCreator {
public:
    virtual unique_ptr<Payment> createPayment() = 0;

    void processPayment(const string& amount) {
        auto payment = createPayment();
        payment->process(amount);
    }

    virtual ~PaymentCreator() = default;
};

class ApplePayPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing Apple Pay payment of " << amount << endl;
    }
};

class ApplePayPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override { return make_unique<ApplePayPayment>(); }
};

int main() {
    unique_ptr<PaymentCreator> creator = make_unique<ApplePayPaymentCreator>();
    creator->processPayment("$75");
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
        PaymentCreator creator = new ApplePayPaymentCreator();
        creator.ProcessPayment("$75");
    }
}

interface IPayment
{
    void Process(string amount);
}

abstract class PaymentCreator
{
    public abstract IPayment CreatePayment();

    public void ProcessPayment(string amount)
    {
        IPayment payment = CreatePayment();
        payment.Process(amount);
    }
}

class ApplePayPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing Apple Pay payment of " + amount);
    }
}

class ApplePayPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new ApplePayPayment();
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type PaymentCreator interface {
	createPayment() Payment
}

func processPayment(creator PaymentCreator, amount string) {
	payment := creator.createPayment()
	payment.process(amount)
}

type ApplePayPayment struct{}

func (p *ApplePayPayment) process(amount string) {
	fmt.Println("Processing Apple Pay payment of " + amount)
}

type ApplePayPaymentCreator struct{}

func (c *ApplePayPaymentCreator) createPayment() Payment {
	return &ApplePayPayment{}
}

func main() {
	var creator PaymentCreator = &ApplePayPaymentCreator{}
	processPayment(creator, "$75")
}

```

Done. Zero modifications to existing code. Zero regression risk. Zero coupling. Just plug the new creator in wherever it is needed:

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentCreator creator = new CreditCardPaymentCreator();
        creator.processPayment("$100");

        creator = new ApplePayPaymentCreator();
        creator.processPayment("$75");
    }
}

interface Payment {
    void process(String amount);
}

class CreditCardPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing credit card payment of " + amount);
    }
}

class ApplePayPayment implements Payment {
    @Override
    public void process(String amount) {
        System.out.println("Processing Apple Pay payment of " + amount);
    }
}

abstract class PaymentCreator {
    public abstract Payment createPayment();

    public void processPayment(String amount) {
        Payment payment = createPayment();
        payment.process(amount);
    }
}

class CreditCardPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new CreditCardPayment();
    }
}

class ApplePayPaymentCreator extends PaymentCreator {
    @Override
    public Payment createPayment() {
        return new ApplePayPayment();
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class Payment(ABC):
    @abstractmethod
    def process(self, amount):
        pass


class CreditCardPayment(Payment):
    def process(self, amount):
        print(f"Processing credit card payment of {amount}")


class ApplePayPayment(Payment):
    def process(self, amount):
        print(f"Processing Apple Pay payment of {amount}")


class PaymentCreator(ABC):
    @abstractmethod
    def create_payment(self):
        pass

    def process_payment(self, amount):
        payment = self.create_payment()
        payment.process(amount)


class CreditCardPaymentCreator(PaymentCreator):
    def create_payment(self):
        return CreditCardPayment()


class ApplePayPaymentCreator(PaymentCreator):
    def create_payment(self):
        return ApplePayPayment()


def main():
    creator = CreditCardPaymentCreator()
    creator.process_payment("$100")

    creator = ApplePayPaymentCreator()
    creator.process_payment("$75")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Payment {
public:
    virtual void process(const string& amount) = 0;
    virtual ~Payment() = default;
};

class CreditCardPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing credit card payment of " << amount << endl;
    }
};

class ApplePayPayment : public Payment {
public:
    void process(const string& amount) override {
        cout << "Processing Apple Pay payment of " << amount << endl;
    }
};

class PaymentCreator {
public:
    virtual unique_ptr<Payment> createPayment() = 0;
    virtual ~PaymentCreator() = default;

    void processPayment(const string& amount) {
        unique_ptr<Payment> payment = createPayment();
        payment->process(amount);
    }
};

class CreditCardPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override {
        return make_unique<CreditCardPayment>();
    }
};

class ApplePayPaymentCreator : public PaymentCreator {
public:
    unique_ptr<Payment> createPayment() override {
        return make_unique<ApplePayPayment>();
    }
};

int main() {
    unique_ptr<PaymentCreator> creator = make_unique<CreditCardPaymentCreator>();
    creator->processPayment("$100");

    creator = make_unique<ApplePayPaymentCreator>();
    creator->processPayment("$75");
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
        PaymentCreator creator = new CreditCardPaymentCreator();
        creator.ProcessPayment("$100");

        creator = new ApplePayPaymentCreator();
        creator.ProcessPayment("$75");
    }
}

interface IPayment
{
    void Process(string amount);
}

class CreditCardPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing credit card payment of " + amount);
    }
}

class ApplePayPayment : IPayment
{
    public void Process(string amount)
    {
        Console.WriteLine("Processing Apple Pay payment of " + amount);
    }
}

abstract class PaymentCreator
{
    public abstract IPayment CreatePayment();

    public void ProcessPayment(string amount)
    {
        IPayment payment = CreatePayment();
        payment.Process(amount);
    }
}

class CreditCardPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new CreditCardPayment();
    }
}

class ApplePayPaymentCreator : PaymentCreator
{
    public override IPayment CreatePayment()
    {
        return new ApplePayPayment();
    }
}

```

**go**

```go
package main

import "fmt"

type Payment interface {
	process(amount string)
}

type CreditCardPayment struct{}

func (p *CreditCardPayment) process(amount string) {
	fmt.Println("Processing credit card payment of " + amount)
}

type ApplePayPayment struct{}

func (p *ApplePayPayment) process(amount string) {
	fmt.Println("Processing Apple Pay payment of " + amount)
}

type PaymentCreator interface {
	createPayment() Payment
}

func processPayment(creator PaymentCreator, amount string) {
	payment := creator.createPayment()
	payment.process(amount)
}

type CreditCardPaymentCreator struct{}

func (c *CreditCardPaymentCreator) createPayment() Payment {
	return &CreditCardPayment{}
}

type ApplePayPaymentCreator struct{}

func (c *ApplePayPaymentCreator) createPayment() Payment {
	return &ApplePayPayment{}
}

func main() {
	var creator PaymentCreator = &CreditCardPaymentCreator{}
	processPayment(creator, "$100")

	creator = &ApplePayPaymentCreator{}
	processPayment(creator, "$75")
}

```

## 

## 6. Practical Example: Food Order System

Let's build a complete example in a different domain. We will create a food ordering system that prepares meals from different cuisines Italian, Chinese, and Mexican.

#### Problem

A food delivery app needs to prepare meals from different restaurant types. Each cuisine has its own preparation style, ingredients, and plating. New cuisines may be added in the future.

##### Step 1: Define the Product Interface

The contract every meal must follow. All client code works through this interface only.

**javascript**

```javascript
interface Meal {
    void prepare();
    String getDescription();
}
```

**python**

```python
from abc import ABC, abstractmethod


class Meal(ABC):
    @abstractmethod
    def prepare(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


if __name__ == "__main__":
    print("Meal interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Meal interface defined.");
    }
}

interface Meal {
    void prepare();
    String getDescription();
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Meal {
public:
    virtual void prepare() = 0;
    virtual string getDescription() = 0;
    virtual ~Meal() = default;
};

int main() {
    cout << "Meal interface defined." << endl;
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
        Console.WriteLine("Meal interface defined.");
    }
}

interface IMeal
{
    void Prepare();
    string GetDescription();
}

```

**go**

```go
package main

import "fmt"

type Meal interface {
	prepare()
	getDescription() string
}

func main() {
	fmt.Println("Meal interface defined.")
}

```

---

****

##### Step 2: Define Concrete Products

Each cuisine implements the interface with its own preparation logic.

**javascript**

```javascript
class ItalianMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Preparing pasta with marinara sauce...");
        System.out.println("Adding fresh basil and parmesan...");
    }

    @Override
    public String getDescription() {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Stir frying vegetables and noodles...");
        System.out.println("Adding soy sauce and sesame oil...");
    }

    @Override
    public String getDescription() {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Grilling chicken and warming tortillas...");
        System.out.println("Adding salsa, guacamole and cheese...");
    }

    @Override
    public String getDescription() {
        return "Mexican Chicken Tacos";
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Meal(ABC):
    @abstractmethod
    def prepare(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


class ItalianMeal(Meal):
    def prepare(self):
        print("Preparing pasta with marinara sauce...")
        print("Adding fresh basil and parmesan...")

    def get_description(self):
        return "Italian Pasta with Marinara"


class ChineseMeal(Meal):
    def prepare(self):
        print("Stir frying vegetables and noodles...")
        print("Adding soy sauce and sesame oil...")

    def get_description(self):
        return "Chinese Stir Fry Noodles"


class MexicanMeal(Meal):
    def prepare(self):
        print("Grilling chicken and warming tortillas...")
        print("Adding salsa, guacamole and cheese...")

    def get_description(self):
        return "Mexican Chicken Tacos"


if __name__ == "__main__":
    meals = [ItalianMeal(), ChineseMeal(), MexicanMeal()]
    for meal in meals:
        print(meal.get_description())
        meal.prepare()
        print()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Meal[] meals = { new ItalianMeal(), new ChineseMeal(), new MexicanMeal() };
        for (Meal meal : meals) {
            System.out.println(meal.getDescription());
            meal.prepare();
            System.out.println();
        }
    }
}

interface Meal {
    void prepare();
    String getDescription();
}

class ItalianMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Preparing pasta with marinara sauce...");
        System.out.println("Adding fresh basil and parmesan...");
    }

    @Override
    public String getDescription() {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Stir frying vegetables and noodles...");
        System.out.println("Adding soy sauce and sesame oil...");
    }

    @Override
    public String getDescription() {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Grilling chicken and warming tortillas...");
        System.out.println("Adding salsa, guacamole and cheese...");
    }

    @Override
    public String getDescription() {
        return "Mexican Chicken Tacos";
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Meal {
public:
    virtual void prepare() = 0;
    virtual string getDescription() = 0;
    virtual ~Meal() = default;
};

class ItalianMeal : public Meal {
public:
    void prepare() override {
        cout << "Preparing pasta with marinara sauce..." << endl;
        cout << "Adding fresh basil and parmesan..." << endl;
    }

    string getDescription() override { return "Italian Pasta with Marinara"; }
};

class ChineseMeal : public Meal {
public:
    void prepare() override {
        cout << "Stir frying vegetables and noodles..." << endl;
        cout << "Adding soy sauce and sesame oil..." << endl;
    }

    string getDescription() override { return "Chinese Stir Fry Noodles"; }
};

class MexicanMeal : public Meal {
public:
    void prepare() override {
        cout << "Grilling chicken and warming tortillas..." << endl;
        cout << "Adding salsa, guacamole and cheese..." << endl;
    }

    string getDescription() override { return "Mexican Chicken Tacos"; }
};

int main() {
    vector<unique_ptr<Meal>> meals;
    meals.push_back(make_unique<ItalianMeal>());
    meals.push_back(make_unique<ChineseMeal>());
    meals.push_back(make_unique<MexicanMeal>());

    for (auto& meal : meals) {
        cout << meal->getDescription() << endl;
        meal->prepare();
        cout << endl;
    }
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
        IMeal[] meals = { new ItalianMeal(), new ChineseMeal(), new MexicanMeal() };
        foreach (IMeal meal in meals)
        {
            Console.WriteLine(meal.GetDescription());
            meal.Prepare();
            Console.WriteLine();
        }
    }
}

interface IMeal
{
    void Prepare();
    string GetDescription();
}

class ItalianMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Preparing pasta with marinara sauce...");
        Console.WriteLine("Adding fresh basil and parmesan...");
    }

    public string GetDescription()
    {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Stir frying vegetables and noodles...");
        Console.WriteLine("Adding soy sauce and sesame oil...");
    }

    public string GetDescription()
    {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Grilling chicken and warming tortillas...");
        Console.WriteLine("Adding salsa, guacamole and cheese...");
    }

    public string GetDescription()
    {
        return "Mexican Chicken Tacos";
    }
}

```

**go**

```go
package main

import "fmt"

type Meal interface {
	prepare()
	getDescription() string
}

type ItalianMeal struct{}

func (m *ItalianMeal) prepare() {
	fmt.Println("Preparing pasta with marinara sauce...")
	fmt.Println("Adding fresh basil and parmesan...")
}

func (m *ItalianMeal) getDescription() string {
	return "Italian Pasta with Marinara"
}

type ChineseMeal struct{}

func (m *ChineseMeal) prepare() {
	fmt.Println("Stir frying vegetables and noodles...")
	fmt.Println("Adding soy sauce and sesame oil...")
}

func (m *ChineseMeal) getDescription() string {
	return "Chinese Stir Fry Noodles"
}

type MexicanMeal struct{}

func (m *MexicanMeal) prepare() {
	fmt.Println("Grilling chicken and warming tortillas...")
	fmt.Println("Adding salsa, guacamole and cheese...")
}

func (m *MexicanMeal) getDescription() string {
	return "Mexican Chicken Tacos"
}

func main() {
	meals := []Meal{&ItalianMeal{}, &ChineseMeal{}, &MexicanMeal{}}
	for _, meal := range meals {
		fmt.Println(meal.getDescription())
		meal.prepare()
		fmt.Println()
	}
}

```

##### Step 3: Define the Abstract Creator

Declares the factory method and contains shared order logic. The Creator defines the workflow subclasses fill in the product.

**javascript**

```javascript
abstract class RestaurantCreator {
    // Factory Method
    public abstract Meal createMeal();

    // Shared order logic
    public void orderMeal() {
        Meal meal = createMeal();
        System.out.println("Order received: " + meal.getDescription());
        meal.prepare();
        System.out.println("Meal ready! Enjoy your " + meal.getDescription());
        System.out.println();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Meal(ABC):
    @abstractmethod
    def prepare(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


class RestaurantCreator(ABC):
    # Factory Method
    @abstractmethod
    def create_meal(self):
        pass

    # Shared order logic
    def order_meal(self):
        meal = self.create_meal()
        print(f"Order received: {meal.get_description()}")
        meal.prepare()
        print(f"Meal ready! Enjoy your {meal.get_description()}")
        print()


if __name__ == "__main__":
    print("RestaurantCreator abstract class defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("RestaurantCreator abstract class defined.");
    }
}

interface Meal {
    void prepare();
    String getDescription();
}

abstract class RestaurantCreator {
    // Factory Method
    public abstract Meal createMeal();

    // Shared order logic
    public void orderMeal() {
        Meal meal = createMeal();
        System.out.println("Order received: " + meal.getDescription());
        meal.prepare();
        System.out.println("Meal ready! Enjoy your " + meal.getDescription());
        System.out.println();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Meal {
public:
    virtual void prepare() = 0;
    virtual string getDescription() = 0;
    virtual ~Meal() = default;
};

class RestaurantCreator {
public:
    // Factory Method
    virtual unique_ptr<Meal> createMeal() = 0;

    // Shared order logic
    void orderMeal() {
        auto meal = createMeal();
        cout << "Order received: " << meal->getDescription() << endl;
        meal->prepare();
        cout << "Meal ready! Enjoy your " << meal->getDescription() << endl;
        cout << endl;
    }

    virtual ~RestaurantCreator() = default;
};

int main() {
    cout << "RestaurantCreator abstract class defined." << endl;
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
        Console.WriteLine("RestaurantCreator abstract class defined.");
    }
}

interface IMeal
{
    void Prepare();
    string GetDescription();
}

abstract class RestaurantCreator
{
    public abstract IMeal CreateMeal();

    public void OrderMeal()
    {
        IMeal meal = CreateMeal();
        Console.WriteLine("Order received: " + meal.GetDescription());
        meal.Prepare();
        Console.WriteLine("Meal ready! Enjoy your " + meal.GetDescription());
        Console.WriteLine();
    }
}

```

**go**

```go
package main

import "fmt"

type Meal interface {
	prepare()
	getDescription() string
}

type RestaurantCreator interface {
	createMeal() Meal
}

func orderMeal(restaurant RestaurantCreator) {
	meal := restaurant.createMeal()
	fmt.Println("Order received: " + meal.getDescription())
	meal.prepare()
	fmt.Println("Meal ready! Enjoy your " + meal.getDescription())
	fmt.Println()
}

func main() {
	fmt.Println("RestaurantCreator abstract class defined.")
}

```

##### Step 4: Define Concrete Creators

Each restaurant extends the abstract creator and returns its specific meal type.

**javascript**

```javascript
class ItalianRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new ItalianMeal();
    }
}

class ChineseRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new ChineseMeal();
    }
}

class MexicanRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new MexicanMeal();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Meal(ABC):
    @abstractmethod
    def prepare(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


class ItalianMeal(Meal):
    def prepare(self):
        print("Preparing pasta with marinara sauce...")
        print("Adding fresh basil and parmesan...")

    def get_description(self):
        return "Italian Pasta with Marinara"


class ChineseMeal(Meal):
    def prepare(self):
        print("Stir frying vegetables and noodles...")
        print("Adding soy sauce and sesame oil...")

    def get_description(self):
        return "Chinese Stir Fry Noodles"


class MexicanMeal(Meal):
    def prepare(self):
        print("Grilling chicken and warming tortillas...")
        print("Adding salsa, guacamole and cheese...")

    def get_description(self):
        return "Mexican Chicken Tacos"


class RestaurantCreator(ABC):
    @abstractmethod
    def create_meal(self):
        pass

    def order_meal(self):
        meal = self.create_meal()
        print(f"Order received: {meal.get_description()}")
        meal.prepare()
        print(f"Meal ready! Enjoy your {meal.get_description()}")
        print()


class ItalianRestaurant(RestaurantCreator):
    def create_meal(self):
        return ItalianMeal()


class ChineseRestaurant(RestaurantCreator):
    def create_meal(self):
        return ChineseMeal()


class MexicanRestaurant(RestaurantCreator):
    def create_meal(self):
        return MexicanMeal()


if __name__ == "__main__":
    restaurant = ItalianRestaurant()
    restaurant.order_meal()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        RestaurantCreator restaurant = new ItalianRestaurant();
        restaurant.orderMeal();
    }
}

interface Meal {
    void prepare();
    String getDescription();
}

class ItalianMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Preparing pasta with marinara sauce...");
        System.out.println("Adding fresh basil and parmesan...");
    }

    @Override
    public String getDescription() {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Stir frying vegetables and noodles...");
        System.out.println("Adding soy sauce and sesame oil...");
    }

    @Override
    public String getDescription() {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Grilling chicken and warming tortillas...");
        System.out.println("Adding salsa, guacamole and cheese...");
    }

    @Override
    public String getDescription() {
        return "Mexican Chicken Tacos";
    }
}

abstract class RestaurantCreator {
    public abstract Meal createMeal();

    public void orderMeal() {
        Meal meal = createMeal();
        System.out.println("Order received: " + meal.getDescription());
        meal.prepare();
        System.out.println("Meal ready! Enjoy your " + meal.getDescription());
        System.out.println();
    }
}

class ItalianRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new ItalianMeal();
    }
}

class ChineseRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new ChineseMeal();
    }
}

class MexicanRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new MexicanMeal();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Meal {
public:
    virtual void prepare() = 0;
    virtual string getDescription() = 0;
    virtual ~Meal() = default;
};

class ItalianMeal : public Meal {
public:
    void prepare() override {
        cout << "Preparing pasta with marinara sauce..." << endl;
        cout << "Adding fresh basil and parmesan..." << endl;
    }

    string getDescription() override { return "Italian Pasta with Marinara"; }
};

class ChineseMeal : public Meal {
public:
    void prepare() override {
        cout << "Stir frying vegetables and noodles..." << endl;
        cout << "Adding soy sauce and sesame oil..." << endl;
    }

    string getDescription() override { return "Chinese Stir Fry Noodles"; }
};

class MexicanMeal : public Meal {
public:
    void prepare() override {
        cout << "Grilling chicken and warming tortillas..." << endl;
        cout << "Adding salsa, guacamole and cheese..." << endl;
    }

    string getDescription() override { return "Mexican Chicken Tacos"; }
};

class RestaurantCreator {
public:
    virtual unique_ptr<Meal> createMeal() = 0;

    void orderMeal() {
        auto meal = createMeal();
        cout << "Order received: " << meal->getDescription() << endl;
        meal->prepare();
        cout << "Meal ready! Enjoy your " << meal->getDescription() << endl;
        cout << endl;
    }

    virtual ~RestaurantCreator() = default;
};

class ItalianRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<ItalianMeal>(); }
};

class ChineseRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<ChineseMeal>(); }
};

class MexicanRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<MexicanMeal>(); }
};

int main() {
    unique_ptr<RestaurantCreator> restaurant = make_unique<ItalianRestaurant>();
    restaurant->orderMeal();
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
        RestaurantCreator restaurant = new ItalianRestaurant();
        restaurant.OrderMeal();
    }
}

interface IMeal
{
    void Prepare();
    string GetDescription();
}

class ItalianMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Preparing pasta with marinara sauce...");
        Console.WriteLine("Adding fresh basil and parmesan...");
    }

    public string GetDescription()
    {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Stir frying vegetables and noodles...");
        Console.WriteLine("Adding soy sauce and sesame oil...");
    }

    public string GetDescription()
    {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Grilling chicken and warming tortillas...");
        Console.WriteLine("Adding salsa, guacamole and cheese...");
    }

    public string GetDescription()
    {
        return "Mexican Chicken Tacos";
    }
}

abstract class RestaurantCreator
{
    public abstract IMeal CreateMeal();

    public void OrderMeal()
    {
        IMeal meal = CreateMeal();
        Console.WriteLine("Order received: " + meal.GetDescription());
        meal.Prepare();
        Console.WriteLine("Meal ready! Enjoy your " + meal.GetDescription());
        Console.WriteLine();
    }
}

class ItalianRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new ItalianMeal();
    }
}

class ChineseRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new ChineseMeal();
    }
}

class MexicanRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new MexicanMeal();
    }
}

```

**go**

```go
package main

import "fmt"

type Meal interface {
	prepare()
	getDescription() string
}

type ItalianMeal struct{}

func (m *ItalianMeal) prepare() {
	fmt.Println("Preparing pasta with marinara sauce...")
	fmt.Println("Adding fresh basil and parmesan...")
}

func (m *ItalianMeal) getDescription() string {
	return "Italian Pasta with Marinara"
}

type ChineseMeal struct{}

func (m *ChineseMeal) prepare() {
	fmt.Println("Stir frying vegetables and noodles...")
	fmt.Println("Adding soy sauce and sesame oil...")
}

func (m *ChineseMeal) getDescription() string {
	return "Chinese Stir Fry Noodles"
}

type MexicanMeal struct{}

func (m *MexicanMeal) prepare() {
	fmt.Println("Grilling chicken and warming tortillas...")
	fmt.Println("Adding salsa, guacamole and cheese...")
}

func (m *MexicanMeal) getDescription() string {
	return "Mexican Chicken Tacos"
}

type RestaurantCreator interface {
	createMeal() Meal
}

func orderMeal(restaurant RestaurantCreator) {
	meal := restaurant.createMeal()
	fmt.Println("Order received: " + meal.getDescription())
	meal.prepare()
	fmt.Println("Meal ready! Enjoy your " + meal.getDescription())
	fmt.Println()
}

type ItalianRestaurant struct{}

func (r *ItalianRestaurant) createMeal() Meal {
	return &ItalianMeal{}
}

type ChineseRestaurant struct{}

func (r *ChineseRestaurant) createMeal() Meal {
	return &ChineseMeal{}
}

type MexicanRestaurant struct{}

func (r *MexicanRestaurant) createMeal() Meal {
	return &MexicanMeal{}
}

func main() {
	var restaurant RestaurantCreator = &ItalianRestaurant{}
	orderMeal(restaurant)
}

```

##### Step 5: Client Code

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        RestaurantCreator restaurant;

        restaurant = new ItalianRestaurant();
        restaurant.orderMeal();

        restaurant = new ChineseRestaurant();
        restaurant.orderMeal();

        restaurant = new MexicanRestaurant();
        restaurant.orderMeal();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Meal(ABC):
    @abstractmethod
    def prepare(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


class ItalianMeal(Meal):
    def prepare(self):
        print("Preparing pasta with marinara sauce...")
        print("Adding fresh basil and parmesan...")

    def get_description(self):
        return "Italian Pasta with Marinara"


class ChineseMeal(Meal):
    def prepare(self):
        print("Stir frying vegetables and noodles...")
        print("Adding soy sauce and sesame oil...")

    def get_description(self):
        return "Chinese Stir Fry Noodles"


class MexicanMeal(Meal):
    def prepare(self):
        print("Grilling chicken and warming tortillas...")
        print("Adding salsa, guacamole and cheese...")

    def get_description(self):
        return "Mexican Chicken Tacos"


class RestaurantCreator(ABC):
    @abstractmethod
    def create_meal(self):
        pass

    def order_meal(self):
        meal = self.create_meal()
        print(f"Order received: {meal.get_description()}")
        meal.prepare()
        print(f"Meal ready! Enjoy your {meal.get_description()}")
        print()


class ItalianRestaurant(RestaurantCreator):
    def create_meal(self):
        return ItalianMeal()


class ChineseRestaurant(RestaurantCreator):
    def create_meal(self):
        return ChineseMeal()


class MexicanRestaurant(RestaurantCreator):
    def create_meal(self):
        return MexicanMeal()


if __name__ == "__main__":
    restaurant = ItalianRestaurant()
    restaurant.order_meal()

    restaurant = ChineseRestaurant()
    restaurant.order_meal()

    restaurant = MexicanRestaurant()
    restaurant.order_meal()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        RestaurantCreator restaurant;

        restaurant = new ItalianRestaurant();
        restaurant.orderMeal();

        restaurant = new ChineseRestaurant();
        restaurant.orderMeal();

        restaurant = new MexicanRestaurant();
        restaurant.orderMeal();
    }
}

interface Meal {
    void prepare();
    String getDescription();
}

class ItalianMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Preparing pasta with marinara sauce...");
        System.out.println("Adding fresh basil and parmesan...");
    }

    @Override
    public String getDescription() {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Stir frying vegetables and noodles...");
        System.out.println("Adding soy sauce and sesame oil...");
    }

    @Override
    public String getDescription() {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Grilling chicken and warming tortillas...");
        System.out.println("Adding salsa, guacamole and cheese...");
    }

    @Override
    public String getDescription() {
        return "Mexican Chicken Tacos";
    }
}

abstract class RestaurantCreator {
    public abstract Meal createMeal();

    public void orderMeal() {
        Meal meal = createMeal();
        System.out.println("Order received: " + meal.getDescription());
        meal.prepare();
        System.out.println("Meal ready! Enjoy your " + meal.getDescription());
        System.out.println();
    }
}

class ItalianRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new ItalianMeal();
    }
}

class ChineseRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new ChineseMeal();
    }
}

class MexicanRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new MexicanMeal();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Meal {
public:
    virtual void prepare() = 0;
    virtual string getDescription() = 0;
    virtual ~Meal() = default;
};

class ItalianMeal : public Meal {
public:
    void prepare() override {
        cout << "Preparing pasta with marinara sauce..." << endl;
        cout << "Adding fresh basil and parmesan..." << endl;
    }

    string getDescription() override { return "Italian Pasta with Marinara"; }
};

class ChineseMeal : public Meal {
public:
    void prepare() override {
        cout << "Stir frying vegetables and noodles..." << endl;
        cout << "Adding soy sauce and sesame oil..." << endl;
    }

    string getDescription() override { return "Chinese Stir Fry Noodles"; }
};

class MexicanMeal : public Meal {
public:
    void prepare() override {
        cout << "Grilling chicken and warming tortillas..." << endl;
        cout << "Adding salsa, guacamole and cheese..." << endl;
    }

    string getDescription() override { return "Mexican Chicken Tacos"; }
};

class RestaurantCreator {
public:
    virtual unique_ptr<Meal> createMeal() = 0;

    void orderMeal() {
        auto meal = createMeal();
        cout << "Order received: " << meal->getDescription() << endl;
        meal->prepare();
        cout << "Meal ready! Enjoy your " << meal->getDescription() << endl;
        cout << endl;
    }

    virtual ~RestaurantCreator() = default;
};

class ItalianRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<ItalianMeal>(); }
};

class ChineseRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<ChineseMeal>(); }
};

class MexicanRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<MexicanMeal>(); }
};

int main() {
    unique_ptr<RestaurantCreator> restaurant;

    restaurant = make_unique<ItalianRestaurant>();
    restaurant->orderMeal();

    restaurant = make_unique<ChineseRestaurant>();
    restaurant->orderMeal();

    restaurant = make_unique<MexicanRestaurant>();
    restaurant->orderMeal();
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
        RestaurantCreator restaurant;

        restaurant = new ItalianRestaurant();
        restaurant.OrderMeal();

        restaurant = new ChineseRestaurant();
        restaurant.OrderMeal();

        restaurant = new MexicanRestaurant();
        restaurant.OrderMeal();
    }
}

interface IMeal
{
    void Prepare();
    string GetDescription();
}

class ItalianMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Preparing pasta with marinara sauce...");
        Console.WriteLine("Adding fresh basil and parmesan...");
    }

    public string GetDescription()
    {
        return "Italian Pasta with Marinara";
    }
}

class ChineseMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Stir frying vegetables and noodles...");
        Console.WriteLine("Adding soy sauce and sesame oil...");
    }

    public string GetDescription()
    {
        return "Chinese Stir Fry Noodles";
    }
}

class MexicanMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Grilling chicken and warming tortillas...");
        Console.WriteLine("Adding salsa, guacamole and cheese...");
    }

    public string GetDescription()
    {
        return "Mexican Chicken Tacos";
    }
}

abstract class RestaurantCreator
{
    public abstract IMeal CreateMeal();

    public void OrderMeal()
    {
        IMeal meal = CreateMeal();
        Console.WriteLine("Order received: " + meal.GetDescription());
        meal.Prepare();
        Console.WriteLine("Meal ready! Enjoy your " + meal.GetDescription());
        Console.WriteLine();
    }
}

class ItalianRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new ItalianMeal();
    }
}

class ChineseRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new ChineseMeal();
    }
}

class MexicanRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new MexicanMeal();
    }
}

```

**go**

```go
package main

import "fmt"

type Meal interface {
	prepare()
	getDescription() string
}

type ItalianMeal struct{}

func (m *ItalianMeal) prepare() {
	fmt.Println("Preparing pasta with marinara sauce...")
	fmt.Println("Adding fresh basil and parmesan...")
}

func (m *ItalianMeal) getDescription() string {
	return "Italian Pasta with Marinara"
}

type ChineseMeal struct{}

func (m *ChineseMeal) prepare() {
	fmt.Println("Stir frying vegetables and noodles...")
	fmt.Println("Adding soy sauce and sesame oil...")
}

func (m *ChineseMeal) getDescription() string {
	return "Chinese Stir Fry Noodles"
}

type MexicanMeal struct{}

func (m *MexicanMeal) prepare() {
	fmt.Println("Grilling chicken and warming tortillas...")
	fmt.Println("Adding salsa, guacamole and cheese...")
}

func (m *MexicanMeal) getDescription() string {
	return "Mexican Chicken Tacos"
}

type RestaurantCreator interface {
	createMeal() Meal
}

func orderMeal(restaurant RestaurantCreator) {
	meal := restaurant.createMeal()
	fmt.Println("Order received: " + meal.getDescription())
	meal.prepare()
	fmt.Println("Meal ready! Enjoy your " + meal.getDescription())
	fmt.Println()
}

type ItalianRestaurant struct{}

func (r *ItalianRestaurant) createMeal() Meal {
	return &ItalianMeal{}
}

type ChineseRestaurant struct{}

func (r *ChineseRestaurant) createMeal() Meal {
	return &ChineseMeal{}
}

type MexicanRestaurant struct{}

func (r *MexicanRestaurant) createMeal() Meal {
	return &MexicanMeal{}
}

func main() {
	var restaurant RestaurantCreator

	restaurant = &ItalianRestaurant{}
	orderMeal(restaurant)

	restaurant = &ChineseRestaurant{}
	orderMeal(restaurant)

	restaurant = &MexicanRestaurant{}
	orderMeal(restaurant)
}

```

##### Step 6: Adding a New Cuisine

Want to add Japanese food? Two new classes. Zero existing code touched.

**javascript**

```javascript
class JapaneseMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Preparing sushi rice and slicing fresh fish...");
        System.out.println("Rolling maki and plating nigiri...");
    }

    @Override
    public String getDescription() {
        return "Japanese Sushi Platter";
    }
}

class JapaneseRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new JapaneseMeal();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Meal(ABC):
    @abstractmethod
    def prepare(self):
        pass

    @abstractmethod
    def get_description(self):
        pass


class RestaurantCreator(ABC):
    @abstractmethod
    def create_meal(self):
        pass

    def order_meal(self):
        meal = self.create_meal()
        print(f"Order received: {meal.get_description()}")
        meal.prepare()
        print(f"Meal ready! Enjoy your {meal.get_description()}")
        print()


class JapaneseMeal(Meal):
    def prepare(self):
        print("Preparing sushi rice and slicing fresh fish...")
        print("Rolling maki and plating nigiri...")

    def get_description(self):
        return "Japanese Sushi Platter"


class JapaneseRestaurant(RestaurantCreator):
    def create_meal(self):
        return JapaneseMeal()


if __name__ == "__main__":
    restaurant = JapaneseRestaurant()
    restaurant.order_meal()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        RestaurantCreator restaurant = new JapaneseRestaurant();
        restaurant.orderMeal();
    }
}

interface Meal {
    void prepare();
    String getDescription();
}

abstract class RestaurantCreator {
    public abstract Meal createMeal();

    public void orderMeal() {
        Meal meal = createMeal();
        System.out.println("Order received: " + meal.getDescription());
        meal.prepare();
        System.out.println("Meal ready! Enjoy your " + meal.getDescription());
        System.out.println();
    }
}

class JapaneseMeal implements Meal {
    @Override
    public void prepare() {
        System.out.println("Preparing sushi rice and slicing fresh fish...");
        System.out.println("Rolling maki and plating nigiri...");
    }

    @Override
    public String getDescription() {
        return "Japanese Sushi Platter";
    }
}

class JapaneseRestaurant extends RestaurantCreator {
    @Override
    public Meal createMeal() {
        return new JapaneseMeal();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
using namespace std;

class Meal {
public:
    virtual void prepare() = 0;
    virtual string getDescription() = 0;
    virtual ~Meal() = default;
};

class RestaurantCreator {
public:
    virtual unique_ptr<Meal> createMeal() = 0;

    void orderMeal() {
        auto meal = createMeal();
        cout << "Order received: " << meal->getDescription() << endl;
        meal->prepare();
        cout << "Meal ready! Enjoy your " << meal->getDescription() << endl;
        cout << endl;
    }

    virtual ~RestaurantCreator() = default;
};

class JapaneseMeal : public Meal {
public:
    void prepare() override {
        cout << "Preparing sushi rice and slicing fresh fish..." << endl;
        cout << "Rolling maki and plating nigiri..." << endl;
    }

    string getDescription() override { return "Japanese Sushi Platter"; }
};

class JapaneseRestaurant : public RestaurantCreator {
public:
    unique_ptr<Meal> createMeal() override { return make_unique<JapaneseMeal>(); }
};

int main() {
    unique_ptr<RestaurantCreator> restaurant = make_unique<JapaneseRestaurant>();
    restaurant->orderMeal();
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
        RestaurantCreator restaurant = new JapaneseRestaurant();
        restaurant.OrderMeal();
    }
}

interface IMeal
{
    void Prepare();
    string GetDescription();
}

abstract class RestaurantCreator
{
    public abstract IMeal CreateMeal();

    public void OrderMeal()
    {
        IMeal meal = CreateMeal();
        Console.WriteLine("Order received: " + meal.GetDescription());
        meal.Prepare();
        Console.WriteLine("Meal ready! Enjoy your " + meal.GetDescription());
        Console.WriteLine();
    }
}

class JapaneseMeal : IMeal
{
    public void Prepare()
    {
        Console.WriteLine("Preparing sushi rice and slicing fresh fish...");
        Console.WriteLine("Rolling maki and plating nigiri...");
    }

    public string GetDescription()
    {
        return "Japanese Sushi Platter";
    }
}

class JapaneseRestaurant : RestaurantCreator
{
    public override IMeal CreateMeal()
    {
        return new JapaneseMeal();
    }
}

```

**go**

```go
package main

import "fmt"

type Meal interface {
	prepare()
	getDescription() string
}

type RestaurantCreator interface {
	createMeal() Meal
}

func orderMeal(restaurant RestaurantCreator) {
	meal := restaurant.createMeal()
	fmt.Println("Order received: " + meal.getDescription())
	meal.prepare()
	fmt.Println("Meal ready! Enjoy your " + meal.getDescription())
	fmt.Println()
}

type JapaneseMeal struct{}

func (m *JapaneseMeal) prepare() {
	fmt.Println("Preparing sushi rice and slicing fresh fish...")
	fmt.Println("Rolling maki and plating nigiri...")
}

func (m *JapaneseMeal) getDescription() string {
	return "Japanese Sushi Platter"
}

type JapaneseRestaurant struct{}

func (r *JapaneseRestaurant) createMeal() Meal {
	return &JapaneseMeal{}
}

func main() {
	var restaurant RestaurantCreator = &JapaneseRestaurant{}
	orderMeal(restaurant)
}

```

## 

## What We Achieved

- Open/Closed Principle** new cuisine means two new classes. Nothing existing changes.
- Single Responsibility** each meal handles only its own preparation logic.
- Shared workflow** `orderMeal()` defines the common sequence once for all restaurants.
- Easy testing** each meal type can be tested completely independently.
