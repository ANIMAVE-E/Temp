# Defining Interfaces

*C# › Interfaces*

Source: https://algorithmxlr8.io/languages/csharp/module-12-interfaces/csharp-defining-interfaces

An interface is a contract that lists members a type promises to provide. It says what can be done and leaves how it is done to each type that implements it. Code that depends on an interface can then work with any type that keeps the promise.

![OrderService depends only on the INotifier interface which SmsNotifier and EmailNotifier both implement](../images/csharp-defining-interfaces/overview.png)

*Code depends on the contract and not on a concrete type*

This lesson shows how to declare an interface and implement it in your own type. You will pass different implementations into one service without changing it. You will also learn the naming rules and the limits that interfaces have.

---

## 1. Why Interfaces Exist

Code that is tied to one concrete type is hard to change and hard to test.

### 1.1 A story from Madhubani

> 💡 **Step by Step**
> 
> - Archana sells Madhubani paintings online and Sunil writes the order system.
> - The order code created an SMS sender inside itself so every order sent an SMS.
> - Buyers abroad wanted email and changing the sender meant editing the order code each time.
> - He defined an `INotifier` interface and passed in any sender that implements it.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a wall socket in an Indian home. Any appliance with the right plug can be used whether it is a fan or a phone charger. The socket does not care what is inside the appliance.
> 
> **The socket shape is the interface type. Each appliance is a class that implements it. The house wiring that only knows about the socket is code that depends on the interface contract.**

---

## 2. Declaring an Interface

Use the `interface` keyword and list the members without bodies.

| Rule | Detail |
|---|---|
| Name | Starts with I by convention like `INotifier` |
| Members | Methods and properties and events and indexers |
| Bodies | Normally none so each member ends with a semicolon |
| Access | Members are public by default |
| Fields | Not allowed because an interface holds no state |
| Creating | `new INotifier()` is not allowed |

C# 8 added default method bodies and static members to interfaces. Those get a later lesson in this module. For now treat an interface as a pure list of promises.

### 2.1 Implementing an interface

A class lists the interface after a colon and must provide every member as `public`. If anything is missing the class does not compile. A class can derive from one base class and still implement interfaces in the same list.

---

## 3. How a Call Works

A variable of interface type can hold any object that implements it.

![order.Place calls notifier.Send through INotifier and the real object decides whether the SMS or the Email version runs](../images/csharp-defining-interfaces/call.png)

*The real object answers a call made through the interface*

1. OrderService stores a field of type `INotifier` and knows nothing else about it.
2. When Place runs it calls `notifier.Send`.
3. The runtime looks up the method in the real object and runs SmsNotifier.Send or EmailNotifier.Send.
4. Swapping the sender needs only a different object at creation time.

Passing the dependency in through the constructor is called dependency injection. ASP.NET Core is built around it and interfaces make it possible. Tests benefit too. A test can pass a fake notifier that records messages in a list so no real SMS is ever sent while the order logic is checked.

---

## 4. Full Demo Program

This program confirms painting orders by SMS and by email through one shared contract. It needs .NET 10 or newer to run with `dotnet run notify.cs`.

```csharp
var order = new OrderService(new SmsNotifier("9876500011"));
order.Place("Fish motif painting", 2400);
order = new OrderService(new EmailNotifier("buyer@mail.in"));
order.Place("Tree of life painting", 3100);

INotifier n = new SmsNotifier("9000000000");
Console.WriteLine($"{n.Channel} | sent so far {n.Sent}");
Console.WriteLine(n is INotifier);

interface INotifier
{
    string Channel { get; }
    int Sent { get; }
    void Send(string message);
}

class SmsNotifier(string phone) : INotifier
{
    public string Channel => "SMS";
    public int Sent { get; private set; }

    public void Send(string message)
    {
        Sent++;
        Console.WriteLine($"SMS to {phone}: {message}");
    }
}

class EmailNotifier(string address) : INotifier
{
    public string Channel => "Email";
    public int Sent { get; private set; }

    public void Send(string message)
    {
        Sent++;
        Console.WriteLine($"Email to {address}: {message}");
    }
}

class OrderService(INotifier notifier)
{
    public void Place(string item, int price)
    {
        Console.WriteLine($"Order placed for {item} at Rs {price}");
        notifier.Send($"Your {item} is confirmed");
    }
}
```

The output is below.

```plaintext
Order placed for Fish motif painting at Rs 2400
SMS to 9876500011: Your Fish motif painting is confirmed
Order placed for Tree of life painting at Rs 3100
Email to buyer@mail.in: Your Tree of life painting is confirmed
SMS | sent so far 0
True
```

1. The first service gets an SMS notifier so the confirmation goes by SMS.
2. The second gets an email notifier and the same Place code sends an email.
3. A fresh SMS notifier in an INotifier variable reports SMS and zero messages sent.
4. `n is INotifier` is True because the class implements that contract.

Try these changes yourself.

- Add a `WhatsAppNotifier` and pass it to a new OrderService.
- Remove the Channel property from EmailNotifier and read the error.
- Write a fake notifier for tests that only counts calls and prints nothing.

---

## 5. Common Mistakes

These are common with first interfaces.

- Making implementing members private which does not satisfy the contract.
- Putting too many members in one interface so every class must write unused code.
- Creating a concrete object inside a service instead of receiving the contract from outside.
- Naming interfaces without the I prefix which confuses readers.

> **Golden Rule**
> 
> Depend on interfaces and keep each one small. A caller should need only the members it actually uses.

---

## 6. Interview Questions

Interface questions appear in almost every C# interview.

| Question | Short answer |
|---|---|
| What is an interface? | A contract of members that implementing types must provide |
| Can an interface have fields? | No. Only members such as methods and properties |
| Can you create an object of an interface? | No. Only of a class or struct that implements it |
| Why use interfaces? | To decouple code and allow swapping and testing |
| What is dependency injection? | Passing dependencies in from outside usually as interfaces |

---

## 7. Quick Revision

Remember these points.

- An interface lists members without saying how they work.
- Names start with I and members are public unless marked otherwise.
- Implementing types must provide every member.
- Interface variables can hold any implementing object.
- Depending on interfaces keeps code easy to change and test.

The next lesson **Implementing Multiple Interfaces** shows one class keeping several contracts at once.

