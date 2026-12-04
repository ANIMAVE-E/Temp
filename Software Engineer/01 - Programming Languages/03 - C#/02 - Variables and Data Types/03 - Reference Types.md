# Reference Types

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-reference-types

A reference type variable does not hold the object itself. It holds a reference that tells the runtime where the object lives on the managed heap. Copying the variable copies only that reference so two variables can point to the same object. Classes and arrays and strings and interfaces and delegates are all reference types.

![Two variables first and second on the stack both hold references that point to the same Bag object on the managed heap](../images/csharp-reference-types/overview.png)

*Two variables sharing one object*

This lesson explains how references work and how they differ from the value types you saw in the last lesson. You will learn what null means and how equality works for classes. You will also see when the garbage collector frees an object.

---

## 1. The Problem References Solve

Some data is big or must be shared by many parts of a program.

### 1.1 A story from Azamgarh

> 💡 **Step by Step**
> 
> - Imran runs a sari weaving unit in Azamgarh with twelve looms.
> - His billing screen and his dispatch screen both needed the same order details.
> - His developer Nazia passed one Order object to both screens instead of making copies.
> - When dispatch marked the order as shipped the billing screen saw it at once because both held a reference to the same object.

### 1.2 Sharing without copying

Copying a large object every time you pass it around would waste memory and time. A reference is small and cheap to copy. Many variables can point to one object and all of them see the same changes.

> 💡 **Think of It Like This**
> 
> Think of a shared online spreadsheet link sent in a family group. Everyone gets the same link. When your cousin edits a cell you see the edit too because there is only one sheet.
> 
> **The sheet is the object on the heap. The link is the reference. Each person holding the link is a variable. Sending the link to someone new copies the link and not the sheet.**

---

## 2. Value Copy and Reference Copy

The same line of code behaves differently depending on the kind of type.

![Assigning a to b copies the data when a is a struct so changes stay separate but copies only the reference when a is a class so changes show through both names](../images/csharp-reference-types/compare.png)

*What assignment copies for each kind of type*

| Point | Value type | Reference type |
|---|---|---|
| Variable holds | The data itself | A reference to an object |
| Assignment copies | All the data | Only the reference |
| Can be null | No unless marked nullable | Yes |
| Examples | int and bool and structs | classes and arrays and string |
| Freed by | Going out of scope | The garbage collector |

---

## 3. null and Equality

Two ideas follow directly from references.

### 3.1 null means no object

A reference variable can hold `null` which means it points to nothing. Reading a member through a null reference throws a NullReferenceException. Modern projects turn on nullable reference types so the compiler warns you when a variable might point to nothing. You mark a variable that may be null with a question mark such as `Bag?`.

### 3.2 == compares references for classes

For an ordinary class `==` asks whether two variables point to the same object. Two separate objects with the same field values are not equal. Records and string change this rule and compare their contents instead.

---

## 4. A Demo of Shared Objects

This program is the struct demo from the last lesson with Bag turned into a class type. It needs .NET 10 or newer to run as a single file.

```csharp
Bag first = new Bag { Kilos = 25 };
Bag second = first;
second.Kilos = 40;
Console.WriteLine("first: " + first.Kilos);
Console.WriteLine("second: " + second.Kilos);
Console.WriteLine(ReferenceEquals(first, second));

Bag third = new Bag { Kilos = 40 };
Console.WriteLine(second == third);

int[] rates = [10, 20, 30];
int[] alias = rates;
alias[0] = 99;
Console.WriteLine(rates[0]);

Bag? missing = null;
Console.WriteLine(missing == null);

class Bag
{
    public int Kilos;
}
```

Save it as share.cs and run `dotnet run share.cs`. The output is below.

```plaintext
first: 40
second: 40
True
False
99
True
```

1. `second = first` copies the reference so both names point at one Bag.
2. Setting `second.Kilos` to 40 changes that one object so first also shows 40.
3. `ReferenceEquals` returns True because both point to the same object.
4. `third` is a new object with the same value. `second == third` is False because they are different objects.
5. Arrays are reference types too so writing through `alias` changes `rates[0]` to 99.
6. `missing` holds null so the comparison prints True.

Try these changes yourself.

- Print `missing.Kilos` and read the warning and then the exception.
- Change Bag into a record with `record Bag(int Kilos)` and compare two equal records.
- Use `rates.Clone()` to make a real copy of the array.

---

## 5. When Objects Are Freed

You never free heap memory by hand in C#.

![When new Bag runs the object goes on the heap and stays alive while any variable points to it and the garbage collector frees it when nothing does](../images/csharp-reference-types/gc.png)

*How the garbage collector decides what to free*

Once no variable or other object refers to an object it becomes unreachable. The collector reclaims its memory at some later moment that you do not control.

---

## 6. Common Mistakes

These bugs are common in real projects.

- Thinking assignment copies an object. It only copies the reference.
- Passing a list to a method and being surprised that the method changed it.
- Comparing two class objects with == and expecting their fields to be compared.
- Ignoring nullable warnings and hitting NullReferenceException in production.

> **Golden Rule**
> 
> When you assign or pass a class instance you share it. Make an explicit copy when you need an independent one.

---

## 7. Interview Questions

These questions test whether you really understand memory in .NET.

| Question | Answer |
|---|---|
| Where do class objects live? | On the managed heap and variables hold references to them |
| What does assigning one class variable to another copy? | Only the reference so both point to one object |
| What does == do for two class instances? | Checks if they are the same object unless the type overrides it |
| Is string a value type? | No. It is a reference type that compares by content |
| Who frees heap objects? | The garbage collector once they are unreachable |

---

## 8. Quick Revision

Keep these in mind.

- Reference type variables hold a reference to an object on the heap.
- Assignment shares the object and does not copy it.
- null means the variable points to nothing.
- == on ordinary classes compares identity.
- Objects that nothing points to get cleaned up by the runtime.

The next lesson **Strings** looks at the most used reference type and why it behaves so much like a value.

