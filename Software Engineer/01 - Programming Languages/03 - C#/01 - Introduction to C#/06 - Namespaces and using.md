# Namespaces and using

*C# › Introduction to C#*

Source: https://algorithmxlr8.io/languages/csharp/module-1-introduction-to-csharp/csharp-namespaces-and-using

Big programs have thousands of types. Two teams will sooner or later both want a class named `Item` or `Order`. C# keeps these apart with namespaces which work like folders for type names.

![A namespace named Shop holds Shop.Stock and Shop.Billing and each of those has its own Item type without any clash](../images/csharp-namespaces-and-using/overview.png)

*Two types with the same name in different namespaces*

This lesson shows how to declare a namespace and how the `using` directive saves you from typing long names. You will also meet aliases and static imports and the global usings that every modern project gets for free.

---

## 1. Why Names Need Folders

Name clashes appear the moment two parts of a program grow on their own.

### 1.1 A story from Aizawl

> 💡 **Step by Step**
> 
> - Lalremruata runs a stationery shop near the main market in Aizawl.
> - His developer Zothansangi built a stock module with an Item type that tracks the count on the shelf.
> - Later she built a billing module and also wanted an Item type for each line on a bill.
> - She placed them in Shop.Stock and Shop.Billing so both could keep the natural name.

### 1.2 What a namespace is

A namespace is a named group of types. The full name of a type is its namespace plus its own name. So the two types are really `Shop.Stock.Item` and `Shop.Billing.Item` and the compiler never mixes them up.

> 💡 **Think of It Like This**
> 
> Think of postal addresses. Many towns have a Main Road. A letter still reaches the right house because the address also names the town and the state.
> 
> **The type name is the street name. The namespace is the town and state. A using directive is like telling the postman that every letter today is for one town so he can skip writing it each time.**

---

## 2. Declaring a Namespace

C# has two ways to declare one.

### 2.1 Block style

```csharp
namespace Shop.Stock
{
    class Shelf { }
}
```

### 2.2 File scoped style

Since C# 10 a single line at the top applies to the whole file. It saves one level of indentation and is the common choice today.

```csharp
namespace Shop.Stock;

class Shelf { }
```

Dots in a namespace name build a hierarchy. By convention the name follows the company or project then the feature such as Shop.Billing.

---

## 3. The using Directive

A using directive at the top of a file lets you write short type names.

| Form | Example | Effect |
|---|---|---|
| Plain using | using System.Text; | Write StringBuilder in place of System.Text.StringBuilder |
| Alias | using StockItem = Shop.Stock.Item; | Gives a type or namespace a new short name |
| Static using | using static System.Math; | Call Max and Sqrt without writing Math first |
| Global using | global using System.Text.Json; | Applies to every file in the project |

### 3.1 Implicit usings

New projects turn on implicit usings. The SDK adds global usings for System and System.IO and System.Linq and System.Collections.Generic and System.Threading.Tasks and a few more. That is why `Console` and `List` work without any using line.

---

## 4. How the Compiler Finds a Name

When you write a short name the compiler searches in a fixed order.

![The compiler looks for Item in the current namespace then in using directives and aliases then in global usings and reports CS0246 if nothing matches or CS0104 if two namespaces match](../images/csharp-namespaces-and-using/resolve.png)

*How a short type name is resolved*

If two imported namespaces both contain `Item` the short name is ambiguous. Fix it with an alias or by writing the full name.

---

## 5. A Demo with Two Item Types

This program declares two records with the same name in different namespaces. It needs .NET 10 or newer to run as a single file.

```csharp
using static System.Math;
using StockItem = Shop.Stock.Item;

var pen = new StockItem("Pen", 12);
var sale = new Shop.Billing.Item("Pen", 3);
Console.WriteLine(pen.Name + " in stock " + pen.Count);
Console.WriteLine(sale.Name + " sold " + sale.Quantity);
Console.WriteLine("Larger number: " + Max(pen.Count, sale.Quantity));
Console.WriteLine(typeof(StockItem).FullName);
Console.WriteLine(typeof(Shop.Billing.Item).FullName);

namespace Shop.Stock
{
    record Item(string Name, int Count);
}

namespace Shop.Billing
{
    record Item(string Name, int Quantity);
}
```

Save it as shop.cs and run `dotnet run shop.cs`. The output is below.

```plaintext
Pen in stock 12
Pen sold 3
Larger number: 12
Shop.Stock.Item
Shop.Billing.Item
```

1. `using static System.Math` lets the code call `Max` directly.
2. The alias `StockItem` points to `Shop.Stock.Item`.
3. The billing record is reached by its full name `Shop.Billing.Item`.
4. `Max(12, 3)` returns 12.
5. `FullName` prints the namespace and the type name so you can see they are different types.
6. The namespace blocks sit below the top level statements as the rules require.

Try these changes yourself.

- Add `using Shop.Stock;` and `using Shop.Billing;` then write plain `Item` and read the CS0104 error.
- Replace `Max` with `Min` and predict the new line.
- Remove the alias line and fix the code with the full stock name.

---

## 6. Common Mistakes

Watch out for these.

- Thinking using loads a library. It only shortens names. The package or project reference must already exist.
- Naming a class the same as its namespace such as Shop.Shop which makes lookups confusing.
- Adding many global usings so nobody can tell where a type comes from.
- Mixing up the using directive with the using statement that disposes objects. They share a keyword only.

> **Golden Rule**
> 
> Match namespaces to your folder structure and keep each one focused on a single feature.

---

## 7. Interview Questions

Common questions on this topic.

| Question | Answer |
|---|---|
| What is a namespace? | A named group of types that prevents name clashes |
| What is a file scoped namespace? | A one line namespace from C# 10 that covers the whole file |
| How do you resolve an ambiguous name? | Use an alias or write the fully qualified name |
| What does using static do? | Imports the static members of a class so you call them without the class name |
| What are implicit usings? | Global usings that the SDK adds for common namespaces |

---

## 8. Quick Revision

Lock in these points.

- A namespace groups types and becomes part of the full type name.
- File scoped namespaces save one level of indentation.
- A using directive shortens names and never loads code.
- Aliases and using static make long names shorter still.
- Implicit usings bring in System and other common namespaces.

The next lesson **Comments and Naming Conventions** covers how to write code that other people can read.

