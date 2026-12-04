# Optional and Named Arguments

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-optional-and-named-arguments

Optional parameters let a method supply a default value when the caller leaves an argument out. Named arguments let the caller say which parameter receives each value. Together they make long parameter lists much easier to call and to read.

![The call Book with Pinky and a named coach Deluxe is completed by the compiler which uses the default 1 for seats](../images/csharp-optional-and-named-arguments/overview.png)

*The compiler fills in missing arguments with defaults*

This lesson shows how to declare default values and the rules they must follow. You will call methods with names in any order and mix them with positional values. You will also learn why changing a default in a shared library can surprise older apps.

---

## 1. Why Optional and Named Arguments Exist

Many methods have a few inputs that almost always take the same value.

### 1.1 A story from Hamirpur

> 💡 **Step by Step**
> 
> - Neha runs a small bus booking counter in Hamirpur and Ankush builds her booking tool.
> - Most travellers book one seat in the ordinary coach and only some ask for more.
> - His first method needed all three values on every call so staff typed 1 and Ordinary hundreds of times.
> - He gave seats and coach default values and now a booking needs only the passenger name.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of ordering tea at a hill station stall. If you say nothing more the owner gives you one cup with sugar. You can still ask for two cups or say no sugar by naming the change you want.
> 
> **One cup with sugar is the default value of the parameter. Saying no sugar by name is a named argument. The owner filling in what you skipped is the compiler stepping in for you.**

---

## 2. Optional Parameters

You make a parameter optional by giving it a value with the equals sign in the header.

```csharp
static string Book(string name, int seats = 1, string coach = "Ordinary")
{
    return $"{name} {seats} {coach}";
}

Book("Neha");
Book("Neha", 2);
Book("Neha", 2, "AC");
```

All three calls compile. The first uses both defaults and the second overrides seats only. Defaults must follow a few rules.

| Rule | Why |
|---|---|
| Optional parameters come after all required ones | Otherwise a positional call could not tell which value goes where |
| The default must be a compile time constant | The value is copied into the caller when it compiles |
| Allowed defaults include numbers and strings and null | Also `default(T)` and new on a struct type |
| You cannot skip a middle value by position | Use a named argument to jump over it |

---

## 3. Named Arguments

A named argument writes the parameter name and a colon before the value.

```csharp
Book("Neha", coach: "AC");
Book(coach: "AC", name: "Neha");
Book("Neha", seats: 2, "AC");
```

1. The first call skips seats by naming coach directly.
2. The second call passes both values by name in a different order from the header.
3. The third call mixes styles and still compiles because each named value sits in its own position.

Named arguments also make calls self explaining. A call like `Send(msg, retry: true)` tells the reader what that boolean means without opening the method.

### 3.1 Calls that do not compile

Each line below has an error that the compiler reports.

```csharp
static void Bad1(int seats = 1, string name) { }
static void Bad2(DateTime when = DateTime.Now) { }
Book(coach: "AC", 2);
```

- `Bad1` puts an optional parameter before a required one.
- `Bad2` uses `DateTime.Now` which is not a compile time constant.
- The last call names coach in the first slot and then adds a positional value after it.

---

## 4. How It Works Inside

Defaults are resolved by the compiler at the call site and not by the method at run time.

![An app compiled against library version 1 stores the default 1 in its own call and keeps sending 1 even after the library changes the default to 2](../images/csharp-optional-and-named-arguments/baked.png)

*Default values are copied into the calling code*

When you call `Book("Neha")` the compiler writes `Book("Neha", 1, "Ordinary")` into your compiled code. If a shared library later changes its default an app that was not rebuilt still passes the old value. This is why library authors treat defaults as part of their public contract.

---

## 5. Full Demo Program

This program books bus seats with every style of call. It needs .NET 10 or newer to run with `dotnet run bus.cs`.

```csharp
Console.WriteLine(Bus.Book("Neha"));
Console.WriteLine(Bus.Book("Ankush", 3));
Console.WriteLine(Bus.Book("Tenzin", seats: 2, coach: "AC"));
Console.WriteLine(Bus.Book("Pinky", coach: "Deluxe"));
Console.WriteLine(Bus.Book(seats: 4, name: "Kiran"));

static class Bus
{
    public static string Book(string name, int seats = 1, string coach = "Ordinary")
    {
        int fare = coach == "AC" ? 900 : coach == "Deluxe" ? 400 : 150;
        return $"{name} | {coach} | seats {seats} | Rs {seats * fare}";
    }
}
```

Running the file prints these five lines.

```plaintext
Neha | Ordinary | seats 1 | Rs 150
Ankush | Ordinary | seats 3 | Rs 450
Tenzin | AC | seats 2 | Rs 1800
Pinky | Deluxe | seats 1 | Rs 400
Kiran | Ordinary | seats 4 | Rs 600
```

1. Neha passes only the name so seats is 1 and coach is Ordinary at 150 rupees.
2. Ankush passes 3 by position so three ordinary seats cost 450.
3. Tenzin names both optional values and two AC seats cost 1800.
4. Pinky names only coach and keeps the default of one seat.
5. Kiran passes every value by name in a new order and gets four ordinary seats.

Try these changes yourself.

- Add a fourth optional parameter `bool meal = false` that adds 80 rupees per seat.
- Call `Book` with only the name and the meal flag by name.
- Change the default coach to Deluxe and predict every line before running.

---

## 6. Common Mistakes

Watch for these when you start using defaults.

- Putting an optional parameter before a required one.
- Using a value like `DateTime.Now` or a new list as a default value.
- Renaming a parameter in a public method which breaks callers that use its name.
- Changing a default in a shared library and expecting old apps to pick it up.
- Adding so many optional values that callers cannot tell what a call does.

> **Golden Rule**
> 
> Use optional parameters for values that are almost always the same. Use named arguments whenever a bare literal like true or 0 would leave the reader guessing.

---

## 7. Interview Questions

These questions check that you know the rules and the hidden cost.

| Question | Short answer |
|---|---|
| Where must optional parameters appear? | After every required parameter in the list |
| What values can be used as defaults? | Compile time constants and default(T) and new on a struct |
| Who fills in a default value? | The compiler at the call site |
| Why is changing a default risky in a library? | Old callers keep the value baked in until they are rebuilt |
| Is a parameter name part of the public API? | Yes. Callers may use it in named arguments |

---

## 8. Quick Revision

Remember these points.

- Write `= value` in the header to make a parameter optional.
- Defaults must be constants and must come after required parameters.
- Named arguments use `name: value` and can skip optional values.
- Positional values can follow named ones only when each sits in its own position.
- The compiler copies defaults into the caller at build time.

The next lesson **ref, out and in Parameters** shows how to pass variables by reference so a method can change them or read them without copying.

