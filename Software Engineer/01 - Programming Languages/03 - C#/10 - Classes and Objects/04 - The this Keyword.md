# The this Keyword

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-the-this-keyword

Inside an instance method the keyword `this` means the object the method was called on. It lets code inside a class name its own object clearly. You use it to tell fields from parameters and to pass or return the current object.

![Calling order.Add runs Add with this set to the Table 4 object while other.Summary runs with this set to the Table 7 object](../images/csharp-the-this-keyword/overview.png)

*this is the object the method was called on*

This lesson covers the five common uses of `this`. You will fix a field and parameter name clash and build a fluent chain of calls. You will also write an indexer and pass the current object to another type.

---

## 1. Why this Exists

Methods are shared by every object so they need a way to know which one they are working on.

### 1.1 A story from Karaikudi

> 💡 **Step by Step**
> 
> - Priya runs a Chettinad restaurant in Karaikudi and Muthu writes the table order app.
> - His constructor had a parameter named `guests` and a field with the same name.
> - Every order showed zero guests because the parameter was being assigned to itself.
> - Writing `this.guests = guests` fixed it by naming the field of the current object.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a waiter who serves many tables using the same steps. When the waiter says my table it means whichever table he is serving right now. The steps never change but my table points to a different table each time.
> 
> **The serving steps are the method. My table is the keyword `this`. Each real table is an object that the method is called on.**

---

## 2. Five Uses of this

You will meet `this` in these places.

| Use | Example | Purpose |
|---|---|---|
| Name a field | `this.guests = guests` | Tell a field from a parameter with the same name |
| Return the object | `return this;` | Allow fluent chains of calls |
| Pass the object | `k.Receive(this)` | Hand the current object to another object |
| Chain constructors | `: this(table, 1)` | Reuse another constructor |
| Declare an indexer | `this[int index]` | Let callers use square brackets on the object |

### 2.1 The name clash bug

This code compiles but does nothing useful.

```csharp
class Table
{
    private int guests;

    public Table(int guests)
    {
        guests = guests;
    }
}
```

Inside the constructor the name `guests` means the parameter. The line assigns the parameter to itself and the field stays 0. The compiler warns about it and `this.guests` fixes it. Some teams avoid the clash by naming private fields with a leading `_` so the keyword is rarely needed.

### 2.2 Where this is not allowed

Static methods belong to the type and not to any object. They have no `this` and cannot use it. The next lesson covers static members.

---

## 3. Fluent Chains

A method that returns `this` lets the caller keep calling methods on the same object.

![Three Add calls in one statement each return this so every call works on the same Order which ends with three items worth Rs 450](../images/csharp-the-this-keyword/fluent.png)

*Returning this lets calls chain on one object*

1. `order.Add("Chettinad Chicken", 320)` adds an item and returns the same order.
2. The next `.Add` is called on that returned reference which is still order.
3. No new object is ever created so all three items land in one list.
4. StringBuilder and many builder style APIs work the same way.

---

## 4. Full Demo Program

This program takes a restaurant order and sends it to the kitchen. It needs .NET 10 or newer to run with `dotnet run order.cs`.

```csharp
var order = new Order("Table 4");
order.Add("Chettinad Chicken", 320).Add("Kuzhi Paniyaram", 90).Add("Filter Coffee", 40);
Console.WriteLine(order.Summary());
Console.WriteLine(order[1]);

var kitchen = new Kitchen();
order.SendTo(kitchen);

var other = new Order("Table 7", 2);
Console.WriteLine(other.Summary());

class Order
{
    private readonly List<string> items = [];
    private readonly string table;
    private readonly int guests;
    private int total;

    public Order(string table) : this(table, 1) { }

    public Order(string table, int guests)
    {
        this.table = table;
        this.guests = guests;
    }

    public Order Add(string item, int price)
    {
        items.Add(item);
        this.total += price;
        return this;
    }

    public string this[int index] => items[index];

    public void SendTo(Kitchen k) => k.Receive(this);

    public string Summary() => $"{table} for {guests}: {items.Count} items Rs {total}";
}

class Kitchen
{
    public void Receive(Order o) => Console.WriteLine($"Kitchen got {o.Summary()}");
}
```

The output is below.

```plaintext
Table 4 for 1: 3 items Rs 450
Kuzhi Paniyaram
Kitchen got Table 4 for 1: 3 items Rs 450
Table 7 for 2: 0 items Rs 0
```

1. The one parameter constructor chains with `this(table, 1)` so Table 4 has one guest.
2. The two parameter constructor uses `this.table` and `this.guests` to fill the fields.
3. Three chained Add calls give 3 items and a total of 450.
4. The indexer `this[int index]` lets `order[1]` return Kuzhi Paniyaram.
5. `SendTo` passes `this` so the kitchen receives the very same order.
6. Table 7 is a separate object with its own empty list.

Try these changes yourself.

- Remove `this.` from the guests line and predict the summary.
- Add a `Discount` method that returns `this` and chain it after Add.
- Try to use `this` inside a static method and read the error.

---

## 5. Common Mistakes

These are easy to miss.

- Assigning a parameter to itself when a field has the same name.
- Writing `this` before every member when there is no clash which only adds noise.
- Expecting `this` to exist inside a static method.
- Returning a new object from a fluent method and losing earlier changes.

> **Golden Rule**
> 
> Use this when a field and a parameter share a name or when you need to hand over the current object. Leave it out in other places because it only adds noise.

---

## 6. Interview Questions

Short and common questions.

| Question | Short answer |
|---|---|
| What does this refer to? | The current instance the member was called on |
| Can you use this in a static method? | No. Static methods have no instance |
| Why return this from a method? | To allow fluent method chaining |
| What does : this(...) after a constructor do? | Calls another constructor of the same class first |
| How do you declare an indexer? | With a member named this and square bracket parameters |

---

## 7. Quick Revision

Remember these points.

- `this` is the object the current method runs on.
- Use it to tell a field from a parameter with the same name.
- Return it for fluent chains and pass it to hand the object over.
- Constructor chaining and indexers also use the keyword.
- Static members have no `this`.

The next lesson **Static Members** shows data and methods that belong to the type itself instead of to any one object.

