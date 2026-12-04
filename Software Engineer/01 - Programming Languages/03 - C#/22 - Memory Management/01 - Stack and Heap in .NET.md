# Stack and Heap in .NET

*C# › Memory Management*

Source: https://algorithmxlr8.io/languages/csharp/module-22-memory-management/csharp-stack-and-heap-in-dotnet

Every running .NET program uses two main areas of memory. The stack holds method frames with local variables and it grows and shrinks as methods are called and finish. The managed heap holds objects created with `new` for classes and they stay until the garbage collector removes them.

![The stack frame of Main holds a and b as numbers and first and second as references that both point to one Estate object on the managed heap](../images/csharp-stack-and-heap-in-dotnet/overview.png)

*Locals live in a stack frame and objects live on the heap*

This lesson explains what goes on the stack and what goes on the heap. You will see why copying a struct and copying a class behave so differently. You will also trace what happens to memory when a method is called.

---

## 1. Why This Matters

Many puzzling bugs come from not knowing whether a variable holds data or a reference to data.

### 1.1 A story from Valparai

> 💡 **Step by Step**
> 
> - Shalini manages harvest records for a tea estate in Valparai with several divisions.
> - Her report copied one division record into a new variable and changed the tonnes for a what if forecast.
> - The original record changed too and the real harvest figure in the report was wrong.
> - Rajan explained that the record was a class so both variables pointed at the same object on the heap.

### 1.2 Two kinds of types

Value types such as int and double and structs hold their data directly. Reference types such as classes and arrays and strings hold a reference to an object on the heap. The kind of type decides what a copy means.

> 💡 **Think of It Like This**
> 
> Think of a tea estate office. A sticky note on your desk with a number written on it is yours alone. A shared register in the godown is one book that many people can point to by its shelf number.
> 
> **The desk is the stack. The sticky note is a value type. The godown is the heap. The shelf number is a reference. Two people with the same shelf number edit the same register.**

---

## 2. Where Things Live

A simple rule covers most cases.

### 2.1 Placement table

| Item | Where it lives |
|---|---|
| Local int or bool or struct | In the stack frame of the method |
| Local variable of a class type | The reference is in the frame and the object is on the heap |
| Field inside a class object | On the heap as part of that object even if it is an int |
| Array of any type | The array object is on the heap |
| String | On the heap because string is a class |

### 2.2 The precise rule

Value types live wherever they are declared. A local int sits in the stack frame. The same int declared as a field of a class lives inside that object on the heap. So it is more accurate to say value types are stored inline and reference types are stored on the heap.

---

## 3. Copying Values and References

Assignment always copies the contents of the variable.

![Copying a struct copies all its fields so plotB is separate data while copying a class copies only the reference so first and second share one Estate object](../images/csharp-stack-and-heap-in-dotnet/copy.png)

*A struct copy duplicates data while a class copy shares one object*

1. For a struct the contents are the fields so the whole value is duplicated.
2. For a class the contents are a reference so both variables now point at one object.
3. A change through either class variable is seen through the other.
4. A change to the struct copy never touches the original.

---

## 4. Stack Frames and Method Calls

Each call pushes a new frame and each return pops it.

![Main calls AddTonnes which gets a frame holding the estate reference and changes Tonnes on the heap object and when it returns the frame is popped while the object stays on the heap](../images/csharp-stack-and-heap-in-dotnet/frames.png)

*A method frame comes and goes while the heap object stays*

Popping a frame is very cheap because the runtime only moves a pointer. Heap objects outlive the frame that created them as long as something still refers to them. Very deep recursion fills the stack and ends with a StackOverflowException that cannot be caught.

---

## 5. A Full Demo Program

This program copies ints and classes and structs and passes them to methods. Run it with `dotnet run estates.cs` on .NET 10 or newer.

```csharp
int a = 10;
int b = a;
b += 5;
Console.WriteLine($"a = {a} and b = {b}");

var first = new Estate { Name = "Upper Division", Tonnes = 40 };
var second = first;
second.Tonnes = 55;
Console.WriteLine($"first.Tonnes = {first.Tonnes}");
Console.WriteLine($"Same object: {ReferenceEquals(first, second)}");

var plotA = new Plot(3, 4);
var plotB = plotA;
plotB.Rows = 9;
Console.WriteLine($"plotA.Rows = {plotA.Rows} and plotB.Rows = {plotB.Rows}");

AddBonus(a);
Console.WriteLine($"After AddBonus a = {a}");
AddTonnes(first);
Console.WriteLine($"After AddTonnes first.Tonnes = {first.Tonnes}");

static void AddBonus(int value) => value += 100;

static void AddTonnes(Estate estate) => estate.Tonnes += 10;

class Estate
{
    public string Name { get; set; } = "";
    public int Tonnes { get; set; }
}

struct Plot
{
    public int Rows;
    public int Cols;

    public Plot(int rows, int cols)
    {
        Rows = rows;
        Cols = cols;
    }
}
```

The output is fixed.

```plaintext
a = 10 and b = 15
first.Tonnes = 55
Same object: True
plotA.Rows = 3 and plotB.Rows = 9
After AddBonus a = 10
After AddTonnes first.Tonnes = 65
```

1. b gets its own copy of 10 so adding 5 leaves a unchanged.
2. second copies the reference from first so setting Tonnes to 55 changes the one shared object.
3. ReferenceEquals confirms that both variables point at the same object.
4. plotB is a full copy of the struct so plotA still has 3 rows.
5. AddBonus receives a copy of a so the caller still sees 10.
6. AddTonnes receives a copy of the reference and changes the shared object to 65 tonnes.

Try these changes yourself.

- Change Plot from a struct to a class and predict the plot line.
- Pass a with the `ref` keyword to AddBonus and see the new value.
- Set `estate = new Estate()` inside AddTonnes and check what the caller sees.

---

## 6. Common Mistakes

These ideas trip up even experienced developers.

- Saying value types always live on the stack.
- Expecting a class copy to be independent of the original.
- Expecting a method to change an int argument without ref.
- Building huge structs that are slow to copy on every call.
- Writing deep recursion that overflows the stack.

> **Golden Rule**
> 
> Ask what a variable holds. A value type holds the data itself and a reference type holds the address of shared data on the heap.

---

## 7. Interview Questions

These are classic .NET memory questions.

| Question | Short answer |
|---|---|
| Where do value types live? | Inline where they are declared which is the stack for locals |
| Where do class objects live? | On the managed heap |
| What does assigning a class variable copy? | Only the reference so both point to one object |
| Why is stack allocation cheap? | Frames are pushed and popped by moving one pointer |
| Is string a value type? | No. It is a reference type that is immutable |

---

## 8. Quick Revision

Remember these points.

- The stack holds method frames and the heap holds objects.
- Value types hold data and reference types hold a reference.
- Copying a struct duplicates it and copying a class shares it.
- Fields of a class live on the heap inside the object.
- Frames vanish on return while heap objects live on while referenced.

The next lesson **Garbage Collection** explains how the runtime frees heap objects that nobody uses any more.

