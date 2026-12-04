# ref, out and in Parameters

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-ref-out-and-in-parameters

By default a method gets a copy of each argument. The keywords `ref` and `out` and `in` change that and pass the variable itself. The method then works directly on the caller's storage instead of a copy.

![ref lets the method read and change the caller variable while in only reads it and out must write a value back](../images/csharp-ref-out-and-in-parameters/overview.png)

*The three ways to pass a variable by reference*

This lesson explains each keyword and the rules the compiler enforces. You will write a swap method and use the TryParse pattern with `out`. You will also see when `in` helps with large structs.

---

## 1. Why Pass by Reference

Sometimes a method must change the caller's variable or hand back an extra result.

### 1.1 A story from Hardoi

> 💡 **Step by Step**
> 
> - Pooja runs a mobile recharge shop in Hardoi and Shivam writes her wallet app.
> - His `AddCash` method changed a copy so the shop balance never went up.
> - He also needed a withdraw method that says yes or no and reports the balance left.
> - Using `ref` for the top up and `out` for the leftover solved both problems.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of three ways to share a shop ledger with an accountant. You can hand over the real ledger to edit. You can show it across the counter so she can read but not write. Or you can give her an empty page that she must fill and hand back.
> 
> **Handing over the real ledger is ref. Showing it across the counter is in. The empty page she must fill is out.**

---

## 2. The Three Keywords

Each keyword is written in the method header and also at the call site.

| Keyword | Must be set before the call | Method may change it | Typical use |
|---|---|---|---|
| `ref` | Yes | Yes | Update the caller variable |
| `out` | No | Must assign before returning | Return an extra result |
| `in` | Yes | No. It is read only | Pass a large struct without copying |

### 2.1 ref in action

A swap method is the classic example. Without `ref` it would swap only its own copies.

```csharp
static void Swap(ref int a, ref int b)
{
    (a, b) = (b, a);
}

int x = 1;
int y = 2;
Swap(ref x, ref y);
Console.WriteLine($"{x} {y}");
```

This prints `2 1` because `a` and `b` are other names for `x` and `y`.

### 2.2 out and the Try pattern

The .NET library uses `out` for methods named TryX. `int.TryParse` returns a bool for success and gives the parsed number through an `out` parameter. When parsing fails the out value is set to 0. You can declare the variable inline with `out int amount`.

### 2.3 in for read only access

The `in` keyword passes a reference that the method cannot write to. It helps when a struct is large and copying it on every call would cost time. For small types like `int` a plain copy is just as fast.

---

## 3. How It Works Inside

A ref parameter does not hold a value. It holds the address of the caller's variable.

![The AddCash frame holds a ref that points at the balance slot in the caller frame so adding cash changes 500 into 700](../images/csharp-ref-out-and-in-parameters/alias.png)

*A ref parameter points at the caller's storage*

1. The caller passes the location of `balance` instead of its value.
2. Inside `AddCash` the name `balance` is an alias for that location.
3. Writing `balance += cash` updates the slot in the caller frame directly.
4. When the method returns the caller already sees 700.

The compiler checks definite assignment for you. A `ref` argument must already hold a value. An `out` parameter must be assigned on every path before the method returns.

---

## 4. Full Demo Program

This wallet program uses all three keywords and the TryParse pattern. It needs .NET 10 or newer to run with `dotnet run wallet.cs`.

```csharp
int balance = 500;
Wallet.AddCash(ref balance, 200);
Console.WriteLine($"Balance: {balance}");

if (Wallet.TryWithdraw(balance, 900, out int left))
{
    Console.WriteLine($"Withdrawn. Left: {left}");
}
else
{
    Console.WriteLine($"Not enough. Left: {left}");
}

if (Wallet.TryWithdraw(balance, 300, out left))
{
    Console.WriteLine($"Withdrawn. Left: {left}");
}

Console.WriteLine(int.TryParse("250", out int amount) ? $"Parsed {amount}" : "Bad input");
Console.WriteLine(int.TryParse("2x0", out amount) ? $"Parsed {amount}" : $"Bad input {amount}");

Point p = new(3, 4);
Console.WriteLine($"Distance: {Wallet.Length(in p)}");

static class Wallet
{
    public static void AddCash(ref int balance, int cash)
    {
        balance += cash;
    }

    public static bool TryWithdraw(int balance, int amount, out int left)
    {
        if (amount > balance)
        {
            left = balance;
            return false;
        }
        left = balance - amount;
        return true;
    }

    public static double Length(in Point p) => Math.Sqrt(p.X * p.X + p.Y * p.Y);
}

readonly record struct Point(int X, int Y);
```

The program prints these lines.

```plaintext
Balance: 700
Not enough. Left: 700
Withdrawn. Left: 400
Parsed 250
Bad input 0
Distance: 5
```

1. `AddCash` receives balance by `ref` so 500 becomes 700 in the caller.
2. Withdrawing 900 fails so the method sets `left` to the full 700 and returns `false`.
3. Withdrawing 300 succeeds and reuses the same `left` variable which now holds 400.
4. Parsing the text 250 works while 2x0 fails and leaves `amount` at 0.
5. `Length` takes the point by `in` and returns 5 for the sides 3 and 4.

Try these changes yourself.

- Remove `ref` from `AddCash` in both places and predict the balance.
- Delete the line `left = balance;` and read the compiler error.
- Try to assign `p = new(0, 0)` inside `Length` and see why `in` refuses.

---

## 5. Common Mistakes

These trip up many developers.

- Forgetting the keyword at the call site. C# requires `ref` or `out` in both places.
- Passing an unassigned variable with `ref` which gives a compile error.
- Returning from an `out` method on some path without assigning the parameter.
- Using `ref` just to return a value when a normal return or a tuple is clearer.
- Passing a property or a constant by `ref`. Only variables and fields and array elements work.

> **Golden Rule**
> 
> Reach for a normal return value first. Use ref when the variable in the caller truly must change and out for the Try pattern.

---

## 6. Interview Questions

These are common in C# interviews.

| Question | Short answer |
|---|---|
| What is the difference between ref and out? | ref needs a value before the call and out must be assigned inside the method |
| When would you use in? | To pass a large struct by reference while keeping it read only |
| Why does TryParse use out? | It returns success as a bool and the number through out |
| Can you pass a property with ref? | No. A property is a method call and has no storage location |
| Is passing a class object with ref different from without? | Yes. With ref the method can make the caller point at a new object |

---

## 7. Quick Revision

Keep these points handy.

- `ref` passes a variable that the method can read and change.
- `out` needs no starting value but the method must assign it.
- `in` passes by reference and stays read only.
- Write the keyword in the header and at the call site.
- The Try pattern returns a bool and sends the result through `out`.

The next lesson **The params Keyword** shows how a method can accept any number of arguments of the same type.

