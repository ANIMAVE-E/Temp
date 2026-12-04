# Parameters and Return Values

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-parameters-and-return-values

Parameters are the inputs a method asks for and the return value is the single result it hands back. Together they form the contract between a method and its caller. Getting this contract right makes methods easy to test and easy to reuse.

![The arguments 50 and 20 are copied into the parameters stock and qty and the method returns 70 to the caller](../images/csharp-parameters-and-return-values/overview.png)

*Arguments go in as parameters and one value comes back*

This lesson explains the difference between parameters and arguments. You will see what pass by value means for an `int` and for an array. You will also learn how `return` works and how to send back more than one value with a tuple.

---

## 1. Why Parameters and Return Values Matter

A method that reads and writes outside variables is hard to trust.

### 1.1 A story from Guna

> 💡 **Step by Step**
> 
> - Kavita runs a seed and fertiliser shop in Guna and Mohan maintains her stock tool.
> - Mohan wrote `TryAdd(stock, 20)` to raise the stock after a delivery.
> - The screen still showed 50 bags because the method changed only its own copy.
> - He rewrote it as `Add` which returns the new count and the caller saves it.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of giving a photocopy of your marksheet to a college office. The clerk can scribble on the photocopy but your original stays clean. When the clerk wants to tell you something the office sends back a letter.
> 
> **The photocopy is the parameter. Your original marksheet is the argument held by the caller. The letter from the office is the return value.**

---

## 2. Parameters and Arguments

People often mix up these two words so it helps to see them side by side.

```csharp
static int Add(int stock, int qty)
{
    return stock + qty;
}

int result = Add(50, 20);
```

| Term | Where it appears | In the example |
|---|---|---|
| Parameter | In the method header | `int stock` and `int qty` |
| Argument | In the call | `50` and `20` |
| Return type | Before the method name | `int` |
| Return value | After the keyword `return` | `stock + qty` |

Arguments are matched to parameters by position. The first argument goes to the first parameter and so on. Each argument must convert to the parameter type or the code does not compile.

---

## 3. Pass by Value

By default C# passes every argument by value which means the method gets a copy.

![For an int the parameter gets a copy of the number while for an array the parameter gets a copy of the reference that points to the same heap array](../images/csharp-parameters-and-return-values/copies.png)

*A copy of an int and a copy of an array reference*

### 3.1 Value types

For an `int` or a `double` the method gets its own copy of the number. Changing the parameter never touches the caller variable.

### 3.2 Reference types

For an array or a class object the copy is a copy of the reference. Both references point to the same object on the heap. Changing an element through the parameter is visible to the caller. Pointing the parameter at a brand new array is not visible because only the copy moved.

---

## 4. Return Values

The `return` statement ends the method and hands a value back.

- A method can have many `return` statements and the first one reached wins.
- Returning early from a guard check keeps the main logic flat and readable.
- The returned value must convert to the declared return type.
- A `void` method may use a bare `return;` to stop early.

### 4.1 Returning more than one value

A method returns exactly one value. When you need two results you can return a tuple with named parts. Tuples get a full lesson later in the course.

```csharp
static (int Min, int Max) PriceRange(int[] prices)
{
    return (prices.Min(), prices.Max());
}

var r = PriceRange([40, 15, 90]);
Console.WriteLine($"{r.Min} to {r.Max}");
```

This prints `15 to 90` because the tuple carries both the minimum and the maximum.

---

## 5. Full Demo Program

This program shows a lost update and a shared array and a guard return in one place. It needs .NET 10 or newer to run as a single file.

```csharp
int stock = 50;
Store.TryAdd(stock, 20);
Console.WriteLine($"stock after TryAdd: {stock}");

int[] bags = [10, 20, 30];
Store.DoubleFirst(bags);
Console.WriteLine($"bags[0] after DoubleFirst: {bags[0]}");
Store.Replace(bags);
Console.WriteLine($"bags[0] after Replace: {bags[0]}");

int updated = Store.Add(stock, 20);
Console.WriteLine($"updated stock: {updated}");
Console.WriteLine(Store.Level(updated));
Console.WriteLine(Store.Level(8));

static class Store
{
    public static void TryAdd(int stock, int qty)
    {
        stock += qty;
    }

    public static int Add(int stock, int qty) => stock + qty;

    public static void DoubleFirst(int[] bags)
    {
        bags[0] *= 2;
    }

    public static void Replace(int[] bags)
    {
        bags = [99, 99, 99];
    }

    public static string Level(int stock)
    {
        if (stock < 10)
        {
            return "Low stock";
        }
        return "Stock OK";
    }
}
```

Save it as store.cs and run `dotnet run store.cs` to see this output.

```plaintext
stock after TryAdd: 50
bags[0] after DoubleFirst: 20
bags[0] after Replace: 20
updated stock: 70
Stock OK
Low stock
```

1. `TryAdd` adds 20 to its copy of stock so the caller still prints 50.
2. `DoubleFirst` changes element zero through the shared reference so the caller sees 20.
3. `Replace` points its own copy at a new array so the caller array still starts with 20.
4. `Add` returns 70 and the caller stores it in `updated`.
5. `Level` returns early with Low stock when the count is under 10.

Try these changes yourself.

- Make `DoubleFirst` return the new first value and print it.
- Write `Level` as one expression with the conditional operator.
- Return a tuple from a method that gives both the total and the average of an array.

---

## 6. Common Mistakes

Most bugs in this area come from forgetting that parameters are copies.

- Expecting a change to an `int` parameter to update the caller variable.
- Calling a method that returns a value and ignoring the result.
- Assuming that assigning a new array to a parameter replaces the caller array.
- Passing arguments in the wrong order when two parameters share the same type.

> **Golden Rule**
> 
> Prefer methods that take inputs and return a result over methods that quietly change shared state. The caller then decides what to do with the value.

---

## 7. Interview Questions

These questions test whether you really understand copies.

| Question | Short answer |
|---|---|
| What is the difference between a parameter and an argument? | A parameter is declared in the header and an argument is the value passed in the call |
| Does C# pass objects by reference? | No. It passes the reference by value unless you use ref |
| Can a method change an array the caller owns? | Yes. It can change elements through the copied reference |
| How can a method return two values? | Return a tuple or a small type that holds both |
| What does a bare return do in a void method? | It ends the method early without a value |

---

## 8. Quick Revision

Lock these in before moving on.

- Parameters live in the header and arguments live in the call.
- Arguments are matched by position and passed by value unless you say otherwise.
- A copy of a reference still points at the same heap object.
- `return` ends the method and sends one value back.
- Use a tuple when a method must hand back more than one result.

The next lesson **Optional and Named Arguments** shows how to give parameters default values and pass arguments by name.

