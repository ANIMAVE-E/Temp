# Record Structs

*C# › Structs, Records and Enums*

Source: https://algorithmxlr8.io/languages/csharp/module-13-structs-records-and-enums/csharp-record-structs

A record struct is a struct that gets the same helpers as a record. The compiler writes value equality and the `==` operator and a readable `ToString` for you. It arrived in C# 10 for small values that should not live on the heap.

![A record class lives on the heap and copies share one object while a record struct is copied as a value and both get value equality and ToString and with](../images/csharp-record-structs/overview.png)

*Record class and record struct compared*

This lesson shows how to declare record structs and how their copies behave. You will learn the difference between the plain and the readonly form and see a demo that prints every result.

---

## 1. The Problem Record Structs Solve

Plain structs are cheap but awkward to compare and print.

### 1.1 A story from Munger

> 💡 **Step by Step**
> 
> - Kavita manages a grain godown in Munger with numbered rows and columns of shelves.
> - Her stock app stored each shelf position as a plain struct with a row and a column.
> - Her developer Sunil could not write `a == b` on that struct and the default Equals was slow because it used reflection.
> - He changed one keyword to `record struct` and got a fast `==` and clean log lines for free.

### 1.2 A value with good manners

> 💡 **Think of It Like This**
> 
> Think of a shelf label printed on a sticker. You can stick a copy anywhere and the copy is independent. Anyone can read it and anyone can tell when two labels say the same thing.
> 
> **The sticker is the struct value that is copied around. Being able to read it is the generated ToString. Telling two labels apart by their text is value equality.**

---

## 2. Declaring Record Structs

There are two forms and they differ in whether the properties can change.

```csharp
record struct Shelf(int Row, int Column);
readonly record struct Reading(string Station, int Celsius);
```

### 2.1 Plain and readonly forms

The positional properties of a plain record struct are mutable. That surprises many people because a positional record class gives init only properties.

| Form | Positional properties | Copy behaviour |
|---|---|---|
| record class | get and init | Shares one object |
| record struct | get and set | Copies every field |
| readonly record struct | get and init | Copies every field |

### 2.2 What you get compared to a plain struct

A plain struct already has value equality through `ValueType.Equals` but it may use reflection and it has no `==` operator. A record struct generates a typed `Equals` and both equality operators and `ToString` and `GetHashCode`. You can still add methods and implement interfaces as usual.

---

## 3. Choosing the Right Record

Size and mutability decide which form fits best.

![A decision path that picks record class for large data and readonly record struct for small immutable data and plain record struct for small data that must change](../images/csharp-record-structs/choose.png)

*Picking between record class and record struct*

1. A record class fits large data or data shared across many places.
2. Small immutable values like a coordinate or a money amount fit a readonly record struct.
3. A plain record struct is useful when a hot loop updates a field in place.

Size matters because every assignment and every method call copies the whole struct. Two ints cost eight bytes to copy which is cheaper than allocating an object. A struct with ten strings and dates costs far more to copy than passing one reference.

Most teams default to `readonly record struct` for small values because immutable copies are easy to reason about.

---

## 4. Full Demo Program

This program compares and copies record struct values. Run it with .NET 10 or newer.

```csharp
var s1 = new Shelf(3, 7);
var s2 = new Shelf(3, 7);
Console.WriteLine(s1 == s2);
Console.WriteLine(s1);

var s3 = s1;
s3.Row = 5;
Console.WriteLine(s1.Row);
Console.WriteLine(s3.Row);

var r1 = new Reading("Munger", 31);
var r2 = r1 with { Celsius = 33 };
Console.WriteLine(r1);
Console.WriteLine(r2);
Console.WriteLine(r1.Equals(r2));

record struct Shelf(int Row, int Column);
readonly record struct Reading(string Station, int Celsius);
```

Save it as shelves.cs and run `dotnet run shelves.cs` to see this output.

```plaintext
True
Shelf { Row = 3, Column = 7 }
3
5
Reading { Station = Munger, Celsius = 31 }
Reading { Station = Munger, Celsius = 33 }
False
```

1. `s1 == s2` is True because the generated operator compares Row and Column.
2. Printing a record struct shows the type name and its properties.
3. `var s3 = s1` copies the value so setting `s3.Row` to 5 leaves `s1.Row` at 3.
4. Reading is readonly so the `with` expression is the way to get a changed value.
5. The two readings differ in Celsius so `Equals` returns False.

Try these changes yourself.

- Write `r1.Celsius = 40` and read the compiler error for the readonly form.
- Remove the word `record` from Shelf and see which line stops compiling.
- Use Shelf as a key in a `Dictionary` and look up a shelf with a fresh value.

---

## 5. Common Mistakes

These mistakes come from mixing up the two kinds of record.

- Assuming record struct properties are init only when only the readonly form makes them so.
- Changing a mutable record struct stored inside a list and expecting the list item to change.
- Using a record struct for large data and paying for a full copy on every call.
- Using a mutable record struct as a dictionary key and then changing its fields.

> **Golden Rule**
> 
> Write `readonly record struct` unless you have a clear reason to change fields in place.

---

## 6. Interview Questions

Expect these when an interviewer checks modern C# features.

| Question | Short answer |
|---|---|
| What is a record struct? | A value type struct with compiler generated equality and ToString and with support |
| How is it different from a record class? | It is copied by value and does not live as a separate heap object |
| Are positional properties of a record struct immutable? | Only in a readonly record struct |
| Why not just use a plain struct? | A plain struct has no == operator and its default Equals can use reflection |
| Which C# version added record structs? | C# 10 |

---

## 7. Quick Revision

Remember these points.

- `record struct` combines struct copying with record helpers.
- Plain record struct properties are mutable.
- `readonly record struct` makes the properties init only.
- You get a fast typed Equals and `==` and ToString.
- Keep record structs small just like any struct.

The next lesson **Enums** covers named constants that make code easier to read.

