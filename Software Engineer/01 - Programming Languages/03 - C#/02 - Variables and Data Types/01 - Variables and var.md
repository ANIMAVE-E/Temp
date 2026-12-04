# Variables and var

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-variables-and-var

A variable is a named place in memory that holds a value your program can read and change. In C# every variable has a type that is fixed when the code compiles. The `var` keyword lets the compiler work out that type for you without making the language any less strict.

![Declaring int packets as 40 makes the compiler fix the type and create a slot holding 40 that can later hold 17 while assigning text gives a compile error](../images/csharp-variables-and-var/overview.png)

*A variable is a typed slot that can change its value*

This lesson shows how to declare and assign variables and the rules the compiler checks. You will learn exactly what `var` does and when it makes code clearer or harder to read.

---

## 1. Why Programs Need Variables

Real programs track values that change while they run.

### 1.1 A story from Anand

> 💡 **Step by Step**
> 
> - Hetal runs a seed shop in Anand that sells vegetable seed packets to farmers.
> - Each morning she counts the packets and writes the number on a whiteboard.
> - Her son Jignesh writes a C# tool that keeps the count in a variable and subtracts each sale.
> - At closing time the tool prints the packets left and the value of the day's sales.

### 1.2 What a variable gives you

A variable has a name and a type and a current value. The name lets you refer to it. The type decides what values are allowed. The value can change as often as you like.

> 💡 **Think of It Like This**
> 
> Think of the labelled steel tins in an Indian kitchen. One tin says Sugar and another says Rice. You can refill a tin many times. You would never pour oil into the sugar tin.
> 
> **The tin is the memory slot. The label is the variable name. The kind of food the tin is meant for is the type. Whatever is inside right now is the value.**

---

## 2. Declaring and Assigning

A declaration names the type and the variable. An assignment puts a value in it.

```csharp
int packets;
packets = 40;
double pricePerPacket = 62.5;
int morning = 14, evening = 9;
```

| Part | Meaning |
|---|---|
| int or double or string | The type of value the slot may hold |
| packets | The name in camelCase |
| = 40 | Assigns a value. Declaring and assigning on one line is called initialising |
| Comma list | Declares several variables of one type in one statement |

### 2.1 Definite assignment

C# refuses to read a local variable before it has a value. Writing `int packets;` and then printing it gives error CS0165 which says the variable is unassigned. This rule removes a whole family of bugs that C and C++ allow.

### 2.2 Types are fixed

Once a variable is declared as `int` it stays an `int` for its whole life. Assigning text to it gives error CS0029 because a string cannot turn into an int on its own.

---

## 3. What var Really Does

`var` asks the compiler to infer the type from the value on the right.

![Writing var morningSales as 14 makes the compiler infer int and produce the same IL as int morningSales while var total with no value gives error CS0818](../images/csharp-variables-and-var/var.png)

*var is decided at compile time*

1. The compiler reads the value on the right side of the equals sign.
2. It picks the exact type of that value such as int for 14 or double for 62.5.
3. It writes that type into the compiled code as if you had typed it.
4. The variable is just as strict as one declared with an explicit type.

Because the type comes from the value a declaration like `var total;` without a value is an error. The compiler has nothing to infer from.

### 3.1 When to use var

Use `var` when the type is obvious from the right side such as `var shops = new List<string>()`. Write the type when the right side hides it such as the result of a method whose name gives no clue.

---

## 4. A Demo with Explicit Types and var

This program tracks seed packets through one day. It needs .NET 10 or newer to run as a single file.

```csharp
string shop = "Anand Seeds";
int packets = 40;
double pricePerPacket = 62.5;
var morningSales = 14;
var eveningSales = 9;
packets = packets - morningSales - eveningSales;
Console.WriteLine(shop + " stock report");
Console.WriteLine("Packets left: " + packets);
Console.WriteLine("Sales value: " + (morningSales + eveningSales) * pricePerPacket);
Console.WriteLine(morningSales.GetType().Name);
Console.WriteLine(pricePerPacket.GetType().Name);
```

Save it as stock.cs and run `dotnet run stock.cs`. The output is below.

```plaintext
Anand Seeds stock report
Packets left: 17
Sales value: 1437.5
Int32
Double
```

1. `shop` and `packets` and `pricePerPacket` use explicit types.
2. `morningSales` and `eveningSales` use `var` and the compiler infers `int` for both.
3. The line `packets = packets - morningSales - eveningSales` reads the old value 40 and stores 17 back into the same variable.
4. 23 packets at 62.5 each gives 1437.5. The brackets make the addition happen before the multiplication.
5. `GetType().Name` prints Int32 and Double which proves var produced real fixed types.

Try these changes yourself.

- Change `var eveningSales = 9;` into `var eveningSales = 9.0;` and predict what GetType prints.
- Remove the value from `int packets = 40;` and read the error.
- Assign the text "many" to `packets` and read error CS0029.

---

## 5. Common Mistakes

New C# developers often trip on these.

- Believing var makes a variable dynamic like JavaScript. Its type is fixed forever at compile time.
- Writing `var count = 0;` and later assigning 2.5 to it. The inferred type is int so this fails.
- Using var for every variable even when the type is unclear to the reader.
- Reading a local before giving it a value and getting CS0165.

> **Golden Rule**
> 
> var changes how you write a declaration and never changes how strict the type is.

---

## 6. Interview Questions

These show up in nearly every C# fresher round.

| Question | Answer |
|---|---|
| Is var dynamically typed? | No. The compiler infers a fixed type at compile time |
| Can you write var x; with no value? | No. var needs a value to infer from and gives CS0818 |
| What is definite assignment? | The rule that a local must have a value before it is read |
| What type does var price = 62.5 get? | double because a number with a decimal point is a double by default |
| Can a variable change its type later? | No. Only its value can change |

---

## 7. Quick Revision

Lock in these points.

- A variable has a name and a type and a value.
- The type is fixed at compile time and only the value changes.
- Locals must be assigned before they are read.
- var infers the type from the value on the right side.
- Use var when the type is obvious and write the type when it is not.

The next lesson **Value Types** looks at int and double and bool and the other types that hold their data directly.

