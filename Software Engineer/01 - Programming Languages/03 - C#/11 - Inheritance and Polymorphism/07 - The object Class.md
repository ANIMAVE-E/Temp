# The object Class

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-the-object-class

Every type in C# inherits from `System.Object` either directly or through other types. The keyword `object` is simply an alias for it. That is why every value has methods like `ToString` and `Equals` even when you never wrote them.

![System.Object with ToString and Equals and GetHashCode and GetType is the root of string and your own classes and of ValueType which is the base of int and other structs](../images/csharp-the-object-class/overview.png)

*object sits at the root of every type*

This lesson covers the members that every type gets from object. You will override ToString and Equals and GetHashCode for a class of your own. You will also see what happens when a number is stored in an object variable.

---

## 1. Why the object Class Matters

Its default behaviour is often not what your type needs. Knowing the defaults helps you decide what to override.

### 1.1 A story from Lalitpur

> 💡 **Step by Step**
> 
> - Nidhi runs a medical store in Lalitpur and Raghav writes the stock app for medicine batches.
> - His logs printed lines like Batch instead of the batch code and quantity.
> - Two batch objects with the same code and quantity were also treated as different in his HashSet of batches.
> - He overrode ToString and Equals and GetHashCode and both problems went away.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of the basic rules every shop in a market must follow such as showing a name board and giving a receipt. Each shop follows them in its own style. A shop that never paints its board still has a plain default one.
> 
> **The market rules are the members of object. Each shop is a type. Painting your own board is overriding ToString and the plain default board is the inherited version.**

---

## 2. Members Every Type Inherits

These come from object for free.

| Member | Default behaviour | Usually override? |
|---|---|---|
| `ToString()` | Returns the full type name | Yes for readable output |
| `Equals(object)` | Reference equality for classes | Yes for value like types |
| `GetHashCode()` | Based on the object identity | Yes whenever Equals is overridden |
| `GetType()` | Returns the real run time type | Cannot be overridden |
| `ReferenceEquals(a, b)` | Static check for the same object | Cannot be overridden |
| `MemberwiseClone()` | Protected shallow copy | Used inside your own clone method |

`Console.WriteLine` and string interpolation call ToString for you. So a good ToString improves every log line at once. GetType is different because it is not virtual. It always reports the real type of the object even when the variable type is a base class or object itself.

---

## 3. Equality and Hash Codes

Equality for classes needs care because two separate objects can hold the same data. Records which come in a later module write these members for you. For ordinary classes you write them yourself.

![Two Batch objects with the same code and quantity are not equal with == which checks references but are equal with the overridden Equals which HashSet uses together with GetHashCode](../images/csharp-the-object-class/equality.png)

*== checks identity while Equals can check data*

1. For classes `==` compares references unless the class overloads the operator.
2. Overriding `Equals` lets you compare data such as Code and Qty.
3. Equal objects must return the same hash code or collections like HashSet give wrong answers.
4. `HashCode.Combine` builds a good hash from several fields.

### 3.1 Boxing

Assigning a value type like `int` to an `object` variable copies it into a new heap object. This is called boxing. Reading it back with a cast is unboxing. Boxing in hot loops costs memory and time. Generic collections like `List<int>` avoid boxing because they store the numbers directly.

---

## 4. Full Demo Program

This program compares medicine batches and stores them in a HashSet. It needs .NET 10 or newer to run with `dotnet run batch.cs`.

```csharp
var a = new Batch("PCM500", 120);
var b = new Batch("PCM500", 120);
var c = a;
var plain = new Plain();

Console.WriteLine(a);
Console.WriteLine(plain);
Console.WriteLine(a == b);
Console.WriteLine(a.Equals(b));
Console.WriteLine(ReferenceEquals(a, c));
Console.WriteLine(a.GetHashCode() == b.GetHashCode());
Console.WriteLine(a.GetType().Name);

object boxed = 42;
Console.WriteLine($"{boxed} is {boxed.GetType().Name}");

var set = new HashSet<Batch> { a, b };
Console.WriteLine($"Unique batches: {set.Count}");

class Batch(string code, int qty)
{
    public string Code { get; } = code;
    public int Qty { get; } = qty;

    public override string ToString() => $"Batch {Code} x {Qty}";

    public override bool Equals(object? obj) => obj is Batch other && other.Code == Code && other.Qty == Qty;

    public override int GetHashCode() => HashCode.Combine(Code, Qty);
}

class Plain { }
```

The output is below.

```plaintext
Batch PCM500 x 120
Plain
False
True
True
True
Batch
42 is Int32
Unique batches: 1
```

1. Batch overrides ToString so it prints its code and quantity.
2. Plain does not override it so the default prints the type name.
3. `a == b` is False because they are two objects.
4. `a.Equals(b)` is True because the data matches and the hash codes match too.
5. c is the same object as a so ReferenceEquals is True.
6. The boxed 42 reports its real type Int32.
7. The set keeps one batch because Equals and GetHashCode agree.

Try these changes yourself.

- Remove the GetHashCode override and see the compiler warning.
- Remove the Equals override and check the set count.
- Print `plain.GetType().FullName` and compare it with ToString.

---

## 5. Common Mistakes

These cause subtle bugs.

- Overriding Equals without GetHashCode.
- Expecting `==` to call your Equals override on classes.
- Using fields that can change inside GetHashCode for objects stored in a HashSet.
- Boxing many numbers by storing them in object lists.

> **Golden Rule**
> 
> Override ToString for every type you log. When you override Equals always override GetHashCode with the same fields.

---

## 6. Interview Questions

These are classic .NET questions.

| Question | Short answer |
|---|---|
| What is the root of all C# types? | System.Object |
| Why override GetHashCode with Equals? | Equal objects must have equal hash codes for collections |
| What does the default ToString return? | The full name of the type |
| What is boxing? | Wrapping a value type in a heap object |
| Does == call Equals for classes? | No. It compares references unless overloaded |

---

## 7. Quick Revision

Remember these points.

- Every type inherits from System.Object.
- Override ToString for readable output.
- Override Equals and GetHashCode together.
- GetType returns the real run time type.
- Storing a value type in object boxes it.

This completes Module 11. The next lesson **Defining Interfaces** starts Module 12 and shows how to describe abilities that any type can promise.

