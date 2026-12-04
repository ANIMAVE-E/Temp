# Constructors

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-constructors

A constructor is a special method that runs when you create an object with `new`. It has the same name as the class and no return type. Its job is to give the new object a valid starting state so it is ready to use.

![Calling new Saree sets memory to zeros then runs field initialisers then the constructor body before returning a reference to a ready object](../images/csharp-constructors/overview.png)

*What happens when you call new*

This lesson shows how to write constructors and how to overload and chain them. You will see the default constructor and the order in which an object is set up. You will also meet primary constructors from C# 12.

---

## 1. Why Constructors Exist

An object that can exist in a half filled state invites bugs.

### 1.1 A story from Kanchipuram

> 💡 **Step by Step**
> 
> - Divya sells handloom silk sarees in Kanchipuram and Karthik builds her catalogue app.
> - He created sarees with `new Saree()` and set the design and price on later lines.
> - Sometimes a line was forgotten and a saree reached the catalogue with no price.
> - He added a constructor that demands the design and price up front and rejects a bad price.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a weaver starting a new saree on the loom. Before the first thread is woven the warp must be set and the design chosen. The loom will not start without them.
> 
> **Setting the warp and design is the constructor. The loom refusing to start is the constructor throwing an error. The finished saree is the ready object.**

---

## 2. Writing a Constructor

A constructor looks like a method named after the class with nothing before the name.

| Point | Detail |
|---|---|
| Name | Same as the class |
| Return type | None at all and not even void |
| Default constructor | The compiler adds an empty one only when you write none |
| Overloads | A class can have several with different parameters |
| Validation | Throw an exception to stop a bad object being created |

Once you write any constructor the free parameterless one disappears. If you still want `new Saree()` to work you must write it yourself.

---

## 3. How Object Creation Works

Creating an object runs a fixed sequence of steps.

1. The runtime allocates memory on the heap and sets every field to its default value.
2. Field and property initialisers such as `Fabric = "Silk"` run in the order written.
3. The constructor body runs and can read those initial values.
4. `new` returns the reference to the ready object.

Get only properties like `Price { get; }` can be assigned only inside the constructor. This makes objects that cannot change after creation.

---

## 4. Constructor Chaining

Overloads often repeat the same checks. Chaining lets one constructor call another.

![The empty Saree constructor calls the one that takes a design which calls the main constructor with a default price of 6000](../images/csharp-constructors/chain.png)

*Short constructors chain into one main constructor*

Writing `: this(design, 6000)` after the parameter list calls the other constructor first. Put all checks in one main constructor and let the others pass default values to it. The next lessons look at the `this` keyword in more detail.

### 4.1 Primary constructors

Since C# 12 a class can declare parameters right after its name as in `class Weaver(string name, int years)`. Those parameters are visible in every member of the type. They suit small classes that mainly store what they are given.

---

## 5. Full Demo Program

This program creates sarees in several ways. It needs .NET 10 or newer to run with `dotnet run saree.cs`. The try and catch block catches the error from a bad price and gets its own module later.

```csharp
var s1 = new Saree("Peacock", 8500);
var s2 = new Saree("Temple Border");
var s3 = new Saree();
Console.WriteLine(s1.Info());
Console.WriteLine(s2.Info());
Console.WriteLine(s3.Info());

try
{
    var bad = new Saree("Mango", -10);
}
catch (ArgumentException e)
{
    Console.WriteLine($"Rejected: {e.Message}");
}

var w = new Weaver("Selvi", 12);
Console.WriteLine(w.Describe());

class Saree
{
    public string Design { get; }
    public int Price { get; }
    public string Fabric { get; } = "Silk";

    public Saree(string design, int price)
    {
        if (price <= 0)
        {
            throw new ArgumentException("price must be positive");
        }
        Design = design;
        Price = price;
        Console.WriteLine($"Made {design}");
    }

    public Saree(string design) : this(design, 6000) { }

    public Saree() : this("Plain") { }

    public string Info() => $"{Fabric} {Design} Rs {Price}";
}

class Weaver(string name, int years)
{
    public string Describe() => $"{name} has woven for {years} years";
}
```

Here is the output.

```plaintext
Made Peacock
Made Temple Border
Made Plain
Silk Peacock Rs 8500
Silk Temple Border Rs 6000
Silk Plain Rs 6000
Rejected: price must be positive
Selvi has woven for 12 years
```

1. Each object prints Made from the main constructor because every overload chains into it.
2. Temple Border and Plain get the default price of 6000 through chaining.
3. `Fabric` is Silk for every saree because its initialiser runs before the constructor.
4. A price of minus 10 makes the main constructor throw so no object is created.
5. `Weaver` uses a primary constructor and reads its parameters inside Describe.

Try these changes yourself.

- Delete the empty constructor and see the error on `new Saree()`.
- Add a constructor that also takes a fabric such as Cotton.
- Try to assign `s1.Price = 100` from outside and read the error.

---

## 6. Common Mistakes

These are common when learning constructors.

- Adding a return type such as void which turns it into a normal method.
- Copying the same validation into every overload instead of chaining.
- Expecting the default constructor to exist after writing a custom one.
- Doing slow work like network calls inside a constructor.

> **Golden Rule**
> 
> Every object should be valid the moment new returns. Put checks in one main constructor and chain the rest to it.

---

## 7. Interview Questions

Constructor questions come up in most OOP rounds.

| Question | Short answer |
|---|---|
| Does a constructor have a return type? | No. Not even void |
| When does the compiler add a default constructor? | Only when the class declares no constructor |
| What is constructor chaining? | One constructor calling another with : this(...) |
| Which runs first field initialisers or the constructor body? | Field initialisers |
| What is a primary constructor? | Parameters declared after the class name in C# 12 and later |

---

## 8. Quick Revision

Keep these points ready.

- A constructor shares the class name and returns nothing.
- It runs on `new` after field initialisers.
- Writing any constructor removes the free empty one.
- Chain overloads into one main constructor with `: this(...)`.
- Primary constructors put parameters right after the class name.

The next lesson **The this Keyword** explains how an object refers to itself and how this helps in constructors.

