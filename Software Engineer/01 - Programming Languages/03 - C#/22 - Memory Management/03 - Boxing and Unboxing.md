# Boxing and Unboxing

*C# › Memory Management*

Source: https://algorithmxlr8.io/languages/csharp/module-22-memory-management/csharp-boxing-and-unboxing

Boxing is what happens when a value type such as an int is stored in a variable of type `object` or of an interface type. The runtime creates a small object on the heap and copies the value into it. Unboxing copies the value back out with an explicit cast.

![The stack holds sacks with 55 and boxed with a reference to a box on the heap that kept the old int value 40](../images/csharp-boxing-and-unboxing/overview.png)

*Boxing copies a value into a new heap object*

This lesson shows exactly what boxing copies and what the unboxing cast must match. You will see where boxing hides in everyday code and how generics avoid it.

---

## 1. Why Boxing Exists

Every type in C# can be treated as an object even when it is a plain number.

### 1.1 A story from Villupuram

> 💡 **Step by Step**
> 
> - Kalpana runs a rice mill in Villupuram and her stock tool was written long ago with an ArrayList.
> - Every sack count added to the list became a separate heap object.
> - During the harvest season the tool slowed down as the garbage collector cleaned up millions of tiny boxes.
> - Arul switched the ArrayList to `List<int>` and the boxes and the slowdown both disappeared.

### 1.2 The unified type system

An int must fit wherever an object is expected. Since an object variable holds a reference the int needs a home on the heap first. Boxing builds that home automatically.

> 💡 **Think of It Like This**
> 
> Think of a godown that only accepts sealed cartons. A loose sack has to be packed into a carton before it is allowed in. To use the rice again you open the carton and take the sack back out.
> 
> **The loose sack is a value type. The carton is the box on the heap. Packing it is boxing. Opening it with the right label is unboxing.**

---

## 2. Boxing and Unboxing in Code

Boxing is implicit while unboxing needs a cast.

### 2.1 The two operations

| Code | What happens |
|---|---|
| `object boxed = sacks;` | A box is allocated and the int is copied into it |
| `int back = (int)boxed;` | The value is checked and copied back out |
| `(long)boxed` on a boxed int | InvalidCastException because the type must match exactly |
| `(long)(int)boxed` | Unbox as int first and then widen to long |

### 2.2 Unboxing must match

The cast must name the exact type inside the box. Numeric conversions happen only after the value is out.

![A boxed int 40 unboxes with a cast to int and can then widen to long while a direct cast to long throws InvalidCastException](../images/csharp-boxing-and-unboxing/unbox.png)

*Unboxing needs the exact type*

---

## 3. The Box Is a Copy

A box holds its own copy of the value made at the moment of boxing.

1. Changing the original variable later does not change the box.
2. Two boxes of the same number are two different objects.
3. `==` on two object variables compares references and not values.
4. `Equals` on boxed ints compares the numbers inside.
5. Calling a method through an interface on a boxed struct changes the box and not the original.

---

## 4. Where Boxing Hides

You rarely write object casts but boxing still sneaks in.

![An int in an object variable and a struct used through an interface and an int added to an ArrayList each allocate a box and add work for the garbage collector](../images/csharp-boxing-and-unboxing/hidden.png)

*Common places where boxing happens without notice*

Generic collections like `List<int>` store ints directly with no boxing. Generic methods with a constraint such as `where T : IComparable<T>` call interface methods on structs without boxing too. Modern string interpolation also avoids boxing for common types.

---

## 5. A Full Demo Program

This program boxes a sack count and unboxes it and compares boxes and calls a struct through an interface variable. Run it with `dotnet run sacks.cs` on .NET 10 or newer.

```csharp
int sacks = 40;
object boxed = sacks;
sacks = 55;
Console.WriteLine($"sacks = {sacks} and boxed = {boxed}");

int back = (int)boxed;
Console.WriteLine($"Unboxed: {back}");

try
{
    long wrong = (long)boxed;
    Console.WriteLine(wrong);
}
catch (InvalidCastException)
{
    Console.WriteLine("Cannot unbox an int as a long");
}
long widened = (int)boxed;
Console.WriteLine($"Unbox then widen: {widened}");

object first = 7;
object second = 7;
Console.WriteLine($"Same box: {ReferenceEquals(first, second)}");
Console.WriteLine($"Equal values: {first.Equals(second)}");
Console.WriteLine($"== on object variables: {first == second}");

var counter = new Counter();
IIncrement viaInterface = counter;
viaInterface.Increment();
Console.WriteLine($"Original struct: {counter.Value}");
Console.WriteLine($"Boxed copy: {((Counter)viaInterface).Value}");

interface IIncrement
{
    void Increment();
}

struct Counter : IIncrement
{
    public int Value;

    public void Increment() => Value++;
}
```

The output is fixed.

```plaintext
sacks = 55 and boxed = 40
Unboxed: 40
Cannot unbox an int as a long
Unbox then widen: 40
Same box: False
Equal values: True
== on object variables: False
Original struct: 0
Boxed copy: 1
```

1. The box keeps 40 even after sacks changes to 55.
2. Unboxing with an int cast returns 40.
3. A direct long cast fails and the catch block prints the message.
4. Unboxing as int and then assigning to a long works.
5. Two boxes of 7 are different objects yet Equals sees the same value.
6. The interface call increments the boxed copy so the original struct still shows 0.

Try these changes yourself.

- Change Counter to a class and predict both counter lines.
- Box a double and try to unbox it with an int cast.
- Replace an ArrayList of ints with `List<int>` and remove the casts.

---

## 6. Common Mistakes

These cause surprise bugs and slow code.

- Unboxing to a different numeric type than the one boxed.
- Comparing boxed values with == and getting a surprise result.
- Using ArrayList or Hashtable in new code instead of generic collections.
- Calling a mutating method on a struct through an interface variable.
- Boxing inside a hot loop and creating garbage on every pass.

> **Golden Rule**
> 
> Prefer generics over object so value types stay unboxed. When you must unbox cast to the exact type that was boxed.

---

## 7. Interview Questions

Boxing is a favourite question for .NET roles.

| Question | Short answer |
|---|---|
| What is boxing? | Wrapping a value type in a heap object so it can be used as object |
| Is unboxing implicit? | No. It needs an explicit cast to the exact type |
| Why is boxing costly? | Each box is a heap allocation that the GC must clean up |
| Does List of int box? | No. Generic collections store value types directly |
| What happens if you unbox to the wrong type? | InvalidCastException is thrown |

---

## 8. Quick Revision

Remember these points.

- Boxing copies a value type into a fresh box on the heap.
- Unboxing needs a cast to the exact boxed type.
- A box is an independent copy of the value.
- Interfaces on structs and object variables and ArrayList cause boxing.
- Generics avoid boxing entirely.

The next lesson **Span and Memory** shows how to work with slices of memory without copying or allocating.

