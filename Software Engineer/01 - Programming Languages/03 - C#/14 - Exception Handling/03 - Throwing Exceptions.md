# Throwing Exceptions

*C# › Exception Handling*

Source: https://algorithmxlr8.io/languages/csharp/module-14-exception-handling/csharp-throwing-exceptions

Your own methods throw exceptions when they cannot do what they promise. A deposit of minus 50 rupees or a withdrawal larger than the balance should not quietly carry on. The `throw` statement stops the method and hands an exception object to whoever called it.

![A withdraw of 900 against a balance of 500 breaks the rule so the method throws an InvalidOperationException which the caller catches](../images/csharp-throwing-exceptions/overview.png)

*A method throws when its rule is broken*

This lesson shows how to throw the right built in exception with a clear message. You will use guard helpers and throw expressions. You will also learn the difference between rethrowing and wrapping an exception.

---

## 1. Why Methods Should Throw

Returning a quiet default on bad input hides bugs until much later.

### 1.1 A story from Nandurbar

> 💡 **Step by Step**
> 
> - Manisha runs a farmer savings group in Nandurbar where members keep money in small digital wallets.
> - The first wallet code simply returned when a withdrawal was too large and printed nothing.
> - Members thought money had been paid out and the cash book did not match at month end.
> - Her developer Dilip made the wallet throw an exception with a clear message and the counter screen now shows the problem at once.

### 1.2 Raising a flag

> 💡 **Think of It Like This**
> 
> Think of a ticket checker on a train who finds a passenger without a ticket. He does not ignore it. He writes a challan that states what is wrong and hands it up to the station office.
> 
> **The checker is your method. Writing the challan is creating the exception object. Handing it up is the throw statement and the station office is the caller's catch block.**

---

## 2. Throwing the Right Exception

Use `throw new` with the built in type that best describes the problem.

```csharp
if (amount > Balance)
    throw new InvalidOperationException($"only {Balance} available");
```

### 2.1 Picking a type

These built in types cover most situations so a custom type is rarely needed.

| Type | Throw it when |
|---|---|
| ArgumentNullException | A required argument is null |
| ArgumentOutOfRangeException | A number is outside the allowed range |
| ArgumentException | An argument is wrong in some other way |
| InvalidOperationException | The object is not in a state that allows the call |
| NotSupportedException | The operation is never supported by this type |

### 2.2 Guard helpers and throw expressions

Modern .NET has static helpers that check and throw in one line. They also fill in the parameter name for you through a compiler feature called caller argument expression. That keeps the check and the error message in sync even after you rename a parameter.

```csharp
ArgumentNullException.ThrowIfNull(customer);
ArgumentOutOfRangeException.ThrowIfNegativeOrZero(amount);
ArgumentException.ThrowIfNullOrWhiteSpace(name);
Owner = owner ?? throw new ArgumentNullException(nameof(owner));
```

The last line is a throw expression. It lets you throw inside `??` and the conditional operator and expression bodied members.

---

## 3. Rethrowing and Wrapping

Sometimes a catch block needs to pass the error on after doing some work.

![From a catch block plain throw keeps the stack trace while throw ex resets it and throwing a new exception with the original as inner keeps both](../images/csharp-throwing-exceptions/rethrow.png)

*Three ways to pass an exception on*

1. `throw;` on its own rethrows the same exception and keeps the original stack trace.
2. `throw ex;` also rethrows but resets the stack trace to the current line which hides where the error began.
3. `throw new InvalidOperationException("settlement failed", ex)` adds context and keeps the original as `InnerException`.

---

## 4. Full Demo Program

This program builds a wallet that guards its rules with exceptions. It needs .NET 10 or newer.

```csharp
var wallet = new Wallet("Manisha");
wallet.Deposit(500);
Console.WriteLine(wallet.Balance);

try
{
    wallet.Deposit(-50);
}
catch (ArgumentOutOfRangeException ex)
{
    Console.WriteLine($"{ex.GetType().Name} for {ex.ParamName}");
}

try
{
    wallet.Withdraw(900);
}
catch (InvalidOperationException ex)
{
    Console.WriteLine(ex.Message);
}

try
{
    Settle(wallet, 100);
}
catch (InvalidOperationException ex)
{
    Console.WriteLine($"{ex.Message} because {ex.InnerException?.Message}");
}

try
{
    new Wallet(null!);
}
catch (ArgumentNullException ex)
{
    Console.WriteLine($"missing {ex.ParamName}");
}

static void Settle(Wallet w, int amount)
{
    try
    {
        w.Withdraw(amount * 10);
    }
    catch (InvalidOperationException ex)
    {
        throw new InvalidOperationException("settlement failed", ex);
    }
}

class Wallet(string owner)
{
    public string Owner { get; } = owner ?? throw new ArgumentNullException(nameof(owner));
    public int Balance { get; private set; }

    public void Deposit(int amount)
    {
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(amount);
        Balance += amount;
    }

    public void Withdraw(int amount)
    {
        if (amount > Balance)
            throw new InvalidOperationException($"only {Balance} available");
        Balance -= amount;
    }
}
```

Save it as wallet.cs and run `dotnet run wallet.cs` to see this output.

```plaintext
500
ArgumentOutOfRangeException for amount
only 500 available
settlement failed because only 500 available
missing owner
```

1. A deposit of 500 passes the guard and the balance becomes 500.
2. A deposit of minus 50 fails `ThrowIfNegativeOrZero` and the exception names the parameter amount.
3. Withdrawing 900 breaks the balance rule so the message says only 500 is available.
4. `Settle` catches the inner error and wraps it in a new exception that keeps the cause.
5. Passing null as the owner triggers the throw expression in the property initializer.

Try these changes yourself.

- Replace the wrap in Settle with a plain `throw;` and see which message the caller prints.
- Use `ArgumentException.ThrowIfNullOrWhiteSpace` for the owner and pass an empty string.
- Print `ex.StackTrace` in the outer catch with `throw;` and then with `throw ex;` and compare.

---

## 5. Common Mistakes

These habits make errors harder to trace.

- Writing `throw ex;` and losing the line where the error began.
- Throwing the base `Exception` type which forces callers to catch everything.
- Using vague messages like error occurred that say nothing about the cause.
- Wrapping an exception without passing the original as the inner exception.

> **Golden Rule**
> 
> Throw the most specific built in type with a message that says what went wrong. Rethrow with `throw;` and wrap only when you add useful context.

---

## 6. Interview Questions

Interviewers often ask about rethrowing.

| Question | Short answer |
|---|---|
| What is the difference between throw and throw ex? | throw keeps the original stack trace while throw ex resets it |
| What is a throw expression? | A throw used inside an expression such as after ?? or in a lambda |
| What is InnerException for? | Keeping the original error when you wrap it in a new one |
| Which exception fits a bad argument value? | ArgumentException or one of its subclasses |
| What does ThrowIfNull do? | Throws ArgumentNullException with the parameter name when the value is null |

---

## 7. Quick Revision

Remember these points.

- Throw when a method cannot keep its promise.
- Prefer specific built in exception types.
- Guard helpers like ThrowIfNull keep checks short.
- Use `throw;` to rethrow and keep the stack trace.
- Wrap with a new exception and pass the original as inner.

The next lesson **Custom Exceptions** shows when and how to define exception types of your own.

