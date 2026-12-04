# Defining Methods

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-defining-methods

A method is a named block of code that does one job. You write it once and call it by name whenever you need that job done. Every C# program you have run so far already used methods like `Console.WriteLine`.

![A caller passes two values into the method Amount whose body multiplies them and returns 60 back to the caller](../images/csharp-defining-methods/overview.png)

*A method takes values in and sends a result back*

This lesson shows how to write your own methods in C#. You will learn each part of a method header and how a call moves through the call stack. You will also see void methods and short expression bodied methods in a small billing program.

---

## 1. Why Methods Exist

Methods stop you from writing the same lines again and again.

### 1.1 A story from Gudivada

> 💡 **Step by Step**
> 
> - Sravani runs a tiffin centre in Gudivada and her nephew Ravi Teja writes her billing tool.
> - His first version copied the line that multiplies quantity by price into twelve places.
> - When GST rules changed he had to fix twelve copies and he missed two of them.
> - He moved the logic into one method called `Amount` and every bill now calls it.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of the dosa counter in a busy tiffin centre. The waiter shouts the order and the cook makes the dosa and hands back a plate. Nobody else needs to know how the batter is spread.
> 
> **The cook is the method. Each order the waiter shouts is the argument list. A plate that comes back is the return value. The waiter is the caller who waits until the plate arrives.**

---

## 2. Anatomy of a Method

Every method has a header and a body. Here is a method that works out the amount for one line of a bill.

```csharp
public static int Amount(int qty, int price)
{
    int amount = qty * price;
    return amount;
}
```

Each word of the header has a job.

| Part | Meaning |
|---|---|
| `public` | Access modifier that says who may call it |
| `static` | The method belongs to the type and needs no object |
| `int` | Return type which is the kind of value sent back |
| `Amount` | Method name written in PascalCase |
| `(int qty, int price)` | Parameter list with a type and a name for each input |
| `{ ... }` | Body that holds the statements |

The name plus the parameter types form the signature. The compiler uses the signature to find the right method when you call it. Parameters and return values get a full lesson of their own next.

---

## 3. How a Call Works Inside

Calling a method pauses the caller and runs the method body.

![Top level code calls PrintLine which pushes a frame and calls Amount which returns the amount before PrintLine prints and its frame is removed](../images/csharp-defining-methods/stack.png)

*Each call gets its own frame on the call stack*

1. The caller evaluates the arguments and jumps into the method.
2. A new stack frame is pushed to hold the parameters and local variables.
3. The body runs from top to bottom until it reaches a `return` statement or the closing brace.
4. The frame is popped and control goes back to the line right after the call.

Local variables live only inside their frame. A variable named `amount` inside one method never clashes with a variable of the same name in another method.

---

## 4. Void and Expression Bodied Methods

Not every method needs to send a value back.

### 4.1 Methods that return nothing

A method with the return type `void` only does work such as printing or saving. It cannot be used inside an expression like `int x = Greet()` because there is no value to store.

### 4.2 One line methods

When the body is a single expression you can use the arrow syntax. The compiler treats `=> n * n` as a body that returns `n * n`.

```csharp
static class Shop
{
    public static void Greet(string name)
    {
        Console.WriteLine($"Welcome {name}");
    }

    public static int Square(int n) => n * n;
}
```

### 4.3 Where methods live

In C# every method belongs to a type such as a class or a struct. Here we use a `static class` so we can call methods as `Shop.Greet` without creating an object. Methods on objects come later in the classes module.

---

## 5. Full Demo Program

This program prints a small bill for a tiffin centre using three methods. It needs .NET 10 or newer so you can run it as a single file.

```csharp
Console.WriteLine("Sravani Tiffins bill");
Bill.PrintLine("Idli", 2, 30);
Bill.PrintLine("Pesarattu", 1, 80);
Bill.PrintLine("Filter Coffee", 3, 20);
int total = Bill.Amount(2, 30) + Bill.Amount(1, 80) + Bill.Amount(3, 20);
Console.WriteLine($"Total = Rs {total}");
Console.WriteLine($"With GST = Rs {Bill.WithGst(total)}");

static class Bill
{
    public static int Amount(int qty, int price) => qty * price;

    public static void PrintLine(string item, int qty, int price)
    {
        int amount = Amount(qty, price);
        Console.WriteLine($"{item} x {qty} = Rs {amount}");
    }

    public static int WithGst(int total)
    {
        int tax = total * 5 / 100;
        return total + tax;
    }
}
```

Save it as bill.cs and run `dotnet run bill.cs` in a terminal. The output is below.

```plaintext
Sravani Tiffins bill
Idli x 2 = Rs 60
Pesarattu x 1 = Rs 80
Filter Coffee x 3 = Rs 60
Total = Rs 200
With GST = Rs 210
```

1. `Amount` uses the arrow syntax to multiply quantity by price.
2. `PrintLine` is a void method that calls `Amount` and prints one line of the bill.
3. The top level code adds three amounts to get 200.
4. `WithGst` uses integer maths so 5 percent of 200 is 10 and the method returns 210.
5. The class sits below the top level statements because a file based program must put its statements first.

Try these changes yourself.

- Add a method `Discount` that takes off 20 rupees from any bill above 150.
- Change `WithGst` into an expression bodied method in one line.
- Call `PrintLine` for a fourth item and update the total line.

---

## 6. Common Mistakes

These errors show up often in the first week of writing methods.

- Leaving out the return type. Every method needs one even if it is `void`.
- Forgetting a `return` on some path of a method that promises an `int` which gives error CS0161.
- Writing method names in camelCase. The C# convention is PascalCase like `PrintLine`.
- Trying to use the result of a void method in an expression.
- Putting top level statements below a class in a file based program which fails to compile.

> **Golden Rule**
> 
> Give each method one clear job and a name that is a verb. If you cannot name it in two or three words it is probably doing too much.

---

## 7. Interview Questions

Interviewers often open the methods topic with these.

| Question | Short answer |
|---|---|
| What is a method signature in C#? | The method name plus the number and types of its parameters |
| Is the return type part of the signature? | No. Two methods cannot differ only by return type |
| What does void mean? | The method does its work and returns no value |
| What is an expression bodied method? | A method whose body is one expression written after => |
| Where are local variables of a method stored? | In the stack frame of that call and they vanish when it returns |

---

## 8. Quick Revision

Keep these points in mind.

- A method is a named reusable block with a header and a body.
- The header holds the access modifier and the return type and the name and the parameters.
- Each call pushes a stack frame and returns to the line after the call.
- Use `void` when nothing comes back and `=>` for one expression bodies.
- Method names use PascalCase and describe an action.

The next lesson **Parameters and Return Values** looks closely at how data flows into a method and how results flow back out.

