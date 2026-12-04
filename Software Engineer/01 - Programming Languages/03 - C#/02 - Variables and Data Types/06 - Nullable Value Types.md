# Nullable Value Types

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-nullable-value-types

A normal `int` always holds a number. Sometimes a real world value is simply unknown. A sensor may skip a reading and a form field may be left empty. Writing `int?` gives you an int that can also hold null so your code can say no value yet.

![An int question mark holds a HasValue flag and a value slot and when HasValue is true you read the value but when it is false you treat it as null and reading Value anyway throws InvalidOperationException](../images/csharp-nullable-value-types/overview.png)

*What lives inside a nullable int*

This lesson covers how nullable value types work and the members you use to read them safely. You will see what happens when null meets arithmetic and comparisons.

---

## 1. The Problem with Fake Values

Without nullable types programmers invent magic numbers such as zero or minus one to mean missing.

### 1.1 A story from Ballia

> 💡 **Step by Step**
> 
> - Brijesh runs a cold storage unit in Ballia that stores potatoes for local farmers.
> - A sensor logs the chamber temperature twice a day.
> - When the sensor failed his tool stored 0 and the report showed a perfect temperature that never happened.
> - His daughter Kamini changed the field to `int?` so a failed reading is stored as null and the report says no reading.

### 1.2 Zero is a real value

Zero degrees and zero rupees and zero items are all real answers. Using them to mean unknown mixes two different facts into one number. A nullable type keeps them apart.

> 💡 **Think of It Like This**
> 
> Think of an attendance register in a school. A tick means present and a cross means absent. A blank box means the teacher has not marked that student yet.
> 
> **The register box is an int? variable. A tick or a cross is a real value. The blank box is the null state. HasValue is the question of whether the teacher has written anything at all.**

---

## 2. How int? Works

The question mark is short for the generic struct `Nullable<T>`. So `int?` is `Nullable<int>`.

| Member | What it gives |
|---|---|
| HasValue | True when a value is stored |
| Value | The stored value. Throws if there is none |
| GetValueOrDefault() | The value or the default of the type such as 0 |
| GetValueOrDefault(x) | The value or x when there is none |
| == null | True when there is no value |

A nullable value type is still a value type. It is a small struct holding a flag and the value side by side. It works for any value type such as `double?` and `bool?` and `DateTime?`.

### 2.1 Converting back to int

An int fits into an int? without any extra code. Going the other way needs care because null has no int form. Write `int x = reading.Value;` only after you checked HasValue. Module 3 adds the `??` operator that gives a fallback in one step.

---

## 3. Null Meets Operators

Arithmetic and comparison operators work on nullable types with a few special rules.

![When adding morning and evening the result is null if either side is null and a normal sum otherwise](../images/csharp-nullable-value-types/lifted.png)

*Arithmetic on nullable values*

- Arithmetic such as + and * gives `null` when one operand is missing.
- Comparisons such as < and > give `false` when an operand has no value.
- == and != treat null as a normal value so `null == null` is `true`.
- A `bool?` can be true or false or null which is handy for a yes or no question with no answer yet.

---

## 4. A Demo with Sensor Readings

This program works with one present reading and one missing reading. It needs .NET 10 or newer to run as a single file.

```csharp
int? morning = 42;
int? evening = null;
Console.WriteLine(morning.HasValue);
Console.WriteLine(evening.HasValue);
Console.WriteLine(morning.Value);
Console.WriteLine(evening.GetValueOrDefault());
Console.WriteLine(evening.GetValueOrDefault(-1));
int? total = morning + evening;
Console.WriteLine(total == null);
Console.WriteLine(morning > 40);
Console.WriteLine(evening > 40);
Console.WriteLine(evening < 40);
bool? paid = null;
Console.WriteLine(paid == true);
Console.WriteLine("[" + evening + "]");
```

Save it as readings.cs and run `dotnet run readings.cs`. The output is below.

```plaintext
True
False
42
0
-1
True
True
False
False
False
[]
```

1. `morning` holds 42 so HasValue is True and Value is 42.
2. `evening` is null so HasValue is False.
3. GetValueOrDefault gives 0 and the version with an argument gives minus one.
4. Adding a null to 42 gives null so `total == null` is True.
5. `morning > 40` is True. Both comparisons with evening are False because one side holds no value.
6. `paid == true` is False because paid holds no value.
7. Joining a null into a string adds nothing so the last line shows empty brackets.

Try these changes yourself.

- Print `evening.Value` and read the exception message.
- Set evening to 38 and predict the new total.
- Declare `int plain = null;` and read the compile error.

---

## 5. Common Mistakes

Nullable values hide a few traps.

- Reading Value without checking HasValue first.
- Using 0 or minus one to mean missing when int? would say it clearly.
- Assuming `evening < 40` is true when evening has no value. Both less than and greater than give False there.
- Mixing up int? with nullable reference types such as string? which are only compiler hints.

> **Golden Rule**
> 
> Use a nullable type when a value can be truly unknown and always check HasValue or supply a default before using it.

---

## 6. Interview Questions

Expect a couple of these in a C# screening.

| Question | Answer |
|---|---|
| What is int? in C#? | Shorthand for Nullable of int which can hold an int or null |
| Is Nullable of T a class? | No. It is a struct with a flag and a value |
| What does Value do when there is no value? | Throws InvalidOperationException |
| What is 5 + null for int? operands? | null |
| What does null < 3 give? | false because comparisons with null are false |

---

## 7. Quick Revision

Lock in these points.

- `int?` is short for `Nullable<int>`.
- HasValue tells you if a value is stored.
- Value throws when there is nothing stored.
- GetValueOrDefault gives a safe fallback.
- Arithmetic with a missing value gives `null` and comparisons give `false`.

The next lesson **Type Conversion and Casting** shows how to move values safely between types.

