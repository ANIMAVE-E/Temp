# Value Types

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-value-types

Every C# type is either a value type or a reference type. A value type variable holds its data directly. When you copy it you get a second independent copy of the data. Numbers and bool and char and structs and enums all work this way.

![After copying stockA into stockB both hold 50 and setting stockB to 20 changes only the copy so stockA stays 50](../images/csharp-value-types/overview.png)

*Copying a value type copies the data*

This lesson covers the built in value types and their sizes and ranges and default values. You will see copy behaviour with an int and with a struct and learn why money should use decimal.

---

## 1. Why Copy Behaviour Matters

Knowing what a copy does saves you from bugs that look impossible.

### 1.1 A story from Arrah

> 💡 **Step by Step**
> 
> - Ranjeet runs a grain wholesale shop in Arrah and keeps rice stock for two godowns.
> - His daughter Sunita wrote a tool that set the second godown stock equal to the first and then changed it.
> - She worried the first godown number would change too.
> - It did not because int is a value type and the assignment made a fresh copy.

### 1.2 Data held directly

A value type variable is the data itself. There is no pointer to some other place. A local int lives right inside the method's stack frame and goes away when the method returns.

> 💡 **Think of It Like This**
> 
> Think of a photocopy of a ration card. You can write on the photocopy all day. The original card in the cupboard does not change.
> 
> **The original card is the first variable. The photocopy is the variable you assigned it to. Writing on the photocopy is changing the copy. Value types always hand out photocopies.**

---

## 2. The Built In Value Types

These are the types you will use every day.

| Type | Size | Holds | Default |
|---|---|---|---|
| int | 4 bytes | Whole numbers up to about 2.1 billion | 0 |
| long | 8 bytes | Whole numbers up to about 9.2 quintillion | 0 |
| double | 8 bytes | Decimal numbers with about 15 digits of precision | 0 |
| decimal | 16 bytes | Exact base 10 numbers for money | 0 |
| bool | 1 byte | true or false | False |
| char | 2 bytes | One UTF 16 character such as 'A' | the zero character |
| byte | 1 byte | Whole numbers from 0 to 255 | 0 |

Smaller types such as short and float exist too. Literal suffixes pick a type. `5L` is a long and `2.5f` is a float and `99.95m` is a decimal.

### 2.1 The wider family

Value types are not only numbers.

![Value types include numbers like int long double and decimal plus bool and char plus your own structs and enums](../images/csharp-value-types/family.png)

*The members of the value type family*

Each keyword is an alias for a .NET struct. `int` is System.Int32 and `bool` is System.Boolean. That is why a plain number has methods such as ToString.

---

## 3. Why Money Needs decimal

double stores numbers in base 2 so many base 10 fractions cannot be stored exactly.

- 0.1 plus 0.2 as double is 0.30000000000000004.
- The same sum as decimal is exactly 0.3.
- decimal is slower but correct for rupees and paise.
- double is right for science and graphics where tiny errors do not matter.

---

## 4. A Demo of Copies and Limits

This program copies an int and a struct and prints a few limits. It needs .NET 10 or newer to run as a single file.

```csharp
int stockA = 50;
int stockB = stockA;
stockB = 20;
Console.WriteLine("stockA: " + stockA);
Console.WriteLine("stockB: " + stockB);

Bag first = new Bag { Kilos = 25 };
Bag second = first;
second.Kilos = 40;
Console.WriteLine("first: " + first.Kilos);
Console.WriteLine("second: " + second.Kilos);

Console.WriteLine(int.MaxValue);
Console.WriteLine(sizeof(long));
Console.WriteLine(default(bool));
Console.WriteLine(0.1m + 0.2m);
Console.WriteLine(0.1 + 0.2 == 0.3);

struct Bag
{
    public int Kilos;
}
```

Save it as copy.cs and run `dotnet run copy.cs`. The output is below.

```plaintext
stockA: 50
stockB: 20
first: 25
second: 40
2147483647
8
False
0.3
False
```

1. `stockB` gets a copy of 50 and then changes to 20 while `stockA` keeps 50.
2. `Bag` is a struct so `second = first` copies the whole struct. Changing `second.Kilos` leaves `first.Kilos` at 25.
3. `int.MaxValue` is 2147483647.
4. `sizeof(long)` is 8 bytes.
5. `default(bool)` is False.
6. The decimal sum prints 0.3 while the double sum is not equal to 0.3.

Try these changes yourself.

- Print `long.MaxValue` and compare it with the int limit.
- Print `default(int)` and `default(char) == '\0'`.
- Change `struct Bag` to `class Bag` and run again. The next lesson explains the new result.

---

## 5. Common Mistakes

These cause real bugs in billing and inventory code.

- Using double for money and seeing totals off by a paisa.
- Expecting a change to a copied struct to show up in the original.
- Storing a phone number in an `int` variable. Ten digit numbers above 2147483647 do not fit.
- Comparing two doubles with == after arithmetic.

> **Golden Rule**
> 
> Use int for counts and decimal for money and double for measurements. Remember that assigning a value type always makes a copy.

---

## 6. Interview Questions

Value types come up in almost every C# interview.

| Question | Answer |
|---|---|
| What is a value type? | A type whose variable holds its data directly and is copied on assignment |
| Name some value types | int and double and decimal and bool and char and structs and enums |
| Why use decimal for money? | It stores base 10 fractions exactly while double does not |
| What is the default of an int field? | 0 |
| Is int a class? | No. It is an alias for the struct System.Int32 |

---

## 7. Quick Revision

Revise these before the next lesson.

- Value types hold their data directly.
- Assignment copies the data so the two variables are independent.
- Built in numbers and bool and char are structs under the hood.
- Your own structs and enums are value types too.
- Pick decimal for money and double for measurements.

The next lesson **Reference Types** shows the other half of the type system where variables point to shared objects.

