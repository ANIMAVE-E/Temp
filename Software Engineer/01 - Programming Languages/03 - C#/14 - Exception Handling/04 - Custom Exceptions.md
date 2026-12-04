# Custom Exceptions

*C# › Exception Handling*

Source: https://algorithmxlr8.io/languages/csharp/module-14-exception-handling/csharp-custom-exceptions

A custom exception is a class you write that derives from `Exception`. It lets your code report a problem that belongs to your business rules with a clear name and extra data. Callers can then catch exactly that problem and handle it on purpose.

![System Exception is the parent of MillException which is the parent of OutOfStockException with ShortByKg and UnknownProductException with Product](../images/csharp-custom-exceptions/overview.png)

*A small family of custom exceptions*

This lesson shows when a custom exception is worth writing and how to write one properly. You will build a small hierarchy with a shared base type and see how catch blocks pick from it.

---

## 1. When Built in Types Are Not Enough

Built in exceptions describe technical problems but not business ones.

### 1.1 A story from Narsinghpur

> 💡 **Step by Step**
> 
> - Rashmi owns a toor dal mill in Narsinghpur that ships sacks to grocers across the district.
> - Her dispatch code threw InvalidOperationException for both low stock and unknown products.
> - The order screen could not tell the two apart and had to read the message text to decide what to show.
> - Her developer Vikas added OutOfStockException with a ShortByKg property and the screen now offers a partial order.

### 1.2 Labelled complaint forms

> 💡 **Think of It Like This**
> 
> Think of a bank with different complaint forms for a lost card and a failed transfer and a wrong charge. Each form has boxes for the details that matter for that problem.
> 
> **Each form is a custom exception type. The boxes on it are the extra properties. The desk that sorts forms by type is the set of catch blocks.**

---

## 2. Writing a Custom Exception

Derive from `Exception` and end the name with Exception.

```csharp
class MillException : Exception
{
    public MillException() { }
    public MillException(string message) : base(message) { }
    public MillException(string message, Exception inner) : base(message, inner) { }
}
```

These three constructors are the standard set that other developers expect. The third one lets callers wrap a lower level error as the inner exception.

### 2.1 Adding useful data

A custom exception earns its place when it carries data a caller can act on.

```csharp
class OutOfStockException(int shortByKg) : MillException("not enough toor dal")
{
    public int ShortByKg { get; } = shortByKg;
}
```

### 2.2 Should you write one

Use this checklist before adding a new type.

| Situation | Choice |
|---|---|
| A bad argument value | Use ArgumentException or a subclass |
| The object is in the wrong state | Use InvalidOperationException |
| A business rule that callers handle differently | Create your own type |
| Callers need extra data such as an amount | Create your own type with properties |
| Many related errors in one library | Add a shared base exception for them |

---

## 3. Catching a Hierarchy

A shared base type lets callers choose how specific they want to be. Low level code can throw the precise type while a top level handler catches only the base type and shows a friendly message. This keeps the error handling close to the code that knows how to respond.

![An exception from Dispatch is first tested against the OutOfStockException catch and if it does not match it falls to the MillException catch](../images/csharp-custom-exceptions/catch.png)

*How catch blocks pick from the hierarchy*

1. The most specific catch for OutOfStockException comes first and reads ShortByKg.
2. The base catch for MillException handles every other mill problem.
3. Exceptions from outside the mill such as a FormatException pass through both and go to the caller.

---

## 4. Full Demo Program

This program dispatches three dal orders and two of them fail in different ways. It needs .NET 10 or newer.

```csharp
var mill = new DalMill(stockKg: 300);

string[] orders = ["Toor:120", "Moong:50", "Toor:500"];
foreach (var order in orders)
{
    try
    {
        mill.Dispatch(order);
    }
    catch (OutOfStockException ex)
    {
        Console.WriteLine($"short by {ex.ShortByKg} kg: {ex.Message}");
    }
    catch (MillException ex)
    {
        Console.WriteLine($"{ex.GetType().Name}: {ex.Message}");
    }
}

class DalMill(int stockKg)
{
    private int stock = stockKg;

    public void Dispatch(string order)
    {
        var parts = order.Split(':');
        if (parts[0] != "Toor")
            throw new UnknownProductException(parts[0]);
        int kg = int.Parse(parts[1]);
        if (kg > stock)
            throw new OutOfStockException(kg - stock);
        stock -= kg;
        Console.WriteLine($"sent {kg} kg, left {stock} kg");
    }
}

class MillException : Exception
{
    public MillException() { }
    public MillException(string message) : base(message) { }
    public MillException(string message, Exception inner) : base(message, inner) { }
}

class OutOfStockException(int shortByKg) : MillException("not enough toor dal")
{
    public int ShortByKg { get; } = shortByKg;
}

class UnknownProductException(string product) : MillException($"we do not mill {product}")
{
    public string Product { get; } = product;
}
```

Save it as mill.cs and run `dotnet run mill.cs` to see this output.

```plaintext
sent 120 kg, left 180 kg
UnknownProductException: we do not mill Moong
short by 320 kg: not enough toor dal
```

1. The first order takes 120 kg from 300 and leaves 180 kg.
2. Moong is not a product of this mill so UnknownProductException is thrown and the base catch prints its type name and message.
3. The order of 500 kg is 320 kg more than the 180 kg left so OutOfStockException carries 320 to the first catch block.
4. Both custom types pass their message to the base constructor through the primary constructor syntax.

Try these changes yourself.

- Add an order with the text Toor:abc and see which catch handles it.
- Swap the order of the two catch blocks and read the compiler error.
- Make the screen print `ex.Product` for the unknown product error.

---

## 5. Common Mistakes

These make custom exceptions more noise than help.

- Creating a new type for every error even when a built in type says the same thing.
- Deriving from `ApplicationException` which adds nothing and is no longer recommended.
- Leaving out the constructor that accepts an inner exception.
- Forgetting the Exception suffix so the type name does not show it is an error.

> **Golden Rule**
> 
> Write a custom exception only when a caller will catch it and act differently. Give it the standard constructors and the data that caller needs.

---

## 6. Interview Questions

These questions test design sense more than syntax.

| Question | Short answer |
|---|---|
| Which class should a custom exception derive from? | Exception or a more specific built in exception |
| Which constructors should it have? | No arguments and a message and a message with an inner exception |
| Why add a base exception for a library? | So callers can catch every error of that library in one block |
| Should you derive from ApplicationException? | No because it adds no value |
| When is a custom exception worth it? | When callers need to handle that case differently or need extra data |

---

## 7. Quick Revision

Remember these points.

- A custom exception is a class that derives from Exception.
- Name it with the Exception suffix.
- Provide the three standard constructors.
- Add properties that help the caller act.
- One common parent lets callers catch the whole family in one place.

The next lesson **Exception Filters** shows how to catch an exception only when a condition holds.

