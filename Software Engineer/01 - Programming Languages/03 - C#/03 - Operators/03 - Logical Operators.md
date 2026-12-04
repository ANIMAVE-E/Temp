# Logical Operators

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-logical-operators

Real decisions rarely depend on one fact. A scooter rental needs the rider to be an adult and to hold a licence. A discount applies on a festival day or for a member. Logical operators join bool values like these into one answer.

![Two checks for age and licence are joined with the and operator so the scooter is handed over only when both are True and refused when any is False](../images/csharp-logical-operators/overview.png)

*Joining two checks with and*

This lesson covers the AND plus OR plus NOT plus XOR operators with their truth tables. You will learn short circuit evaluation which skips work and also prevents crashes. You will also see the rarely used single character forms.

---

## 1. Decisions with Several Conditions

Checking conditions one by one with separate variables gets messy very fast.

### 1.1 A story from Basti

> 💡 **Step by Step**
> 
> - Shailendra runs a scooter rental stand near the railway station in Basti.
> - His staff sometimes handed scooters to riders without a licence when the stand was busy.
> - His daughter Vandana built a small app that asks for the age and the licence status.
> - The app joins both checks into one condition and only prints the key number when both pass.

### 1.2 Combining bools

Each comparison gives a bool. Logical operators take bools and give back one bool. You can join as many conditions as you need.

> 💡 **Think of It Like This**
> 
> Think of a bank locker that needs two keys. The customer brings one key and the branch manager brings the other. The locker opens only when both keys turn.
> 
> **Each key is one condition. Needing both keys is the && operator. A side door that opens with either of two keys would be the || operator. A sign saying not for staff is the ! operator that flips a condition.**

---

## 2. The Logical Operators

Four operators cover almost every need.

| Operator | Name | True when |
|---|---|---|
| && | Conditional and | Both sides are True |
| \|\| | Conditional or | At least one side is True |
| ! | Not | The single operand is False |
| ^ | Exclusive or | The two sides differ |

### 2.1 Truth table

This table shows every result for two bools a and b.

| a | b | a && b | a \|\| b | a ^ b |
|---|---|---|---|---|
| True | True | True | True | False |
| True | False | False | True | True |
| False | True | False | True | True |
| False | False | False | False | False |

The rules of De Morgan let you rewrite conditions. `!(a && b)` is the same as `!a || !b`. `!(a || b)` is the same as `!a && !b`.

---

## 3. Short Circuit Evaluation

&& and || stop as soon as the answer is known.

![For left and right C# evaluates the left side and if it is False the result is False and the right side is skipped otherwise the right side is evaluated and gives the result](../images/csharp-logical-operators/short.png)

*How && skips the right side*

- With && a False left side means the right side never runs.
- With || a True left side means the right side never runs.
- This makes guards safe. `note != null && note.Length > 3` never reads Length on a missing note.
- Put the cheap or protective check on the left.

### 3.1 The single character forms

`&` and `|` also work on bools but they always evaluate both sides. You rarely want that for conditions. They matter more for bits which the next lesson covers.

---

## 4. A Demo at the Rental Stand

This program checks a rider and shows short circuit evaluation with a helper method that prints when it runs. It needs .NET 10 or newer to run as a single file.

```csharp
int age = 22;
bool hasLicence = true;
bool hasHelmet = false;
Console.WriteLine(age >= 18 && hasLicence);
Console.WriteLine(hasLicence && hasHelmet);
Console.WriteLine(hasLicence || hasHelmet);
Console.WriteLine(!hasHelmet);
Console.WriteLine(hasLicence ^ hasHelmet);
Console.WriteLine(!(hasLicence && hasHelmet) == (!hasLicence || !hasHelmet));

Console.WriteLine(Check("A", false) && Check("B", true));
Console.WriteLine(Check("C", false) & Check("D", true));

string? note = null;
Console.WriteLine(note != null && note.Length > 3);

static bool Check(string name, bool result)
{
    Console.WriteLine("checking " + name);
    return result;
}
```

Save it as rental.cs and run `dotnet run rental.cs`. The output is below.

```plaintext
True
False
True
True
True
True
checking A
False
checking C
checking D
False
False
```

1. The rider is 22 with a licence so the first and check is True.
2. There is no helmet so licence and helmet is False while licence or helmet is True.
3. Not helmet is True and xor is True because the two values differ.
4. The De Morgan line compares two equal forms so it prints True.
5. Check A returns False so && never calls Check B. Only checking A appears.
6. The single & calls both C and D before giving False.
7. `note` is null so the guard stops before Length and prints False.

Try these changes yourself.

- Swap the order to `note.Length > 3 && note != null` and run it.
- Change the second Check call to use || and predict which lines print.
- Set age to 16 and see which lines change.

---

## 5. Common Mistakes

Logic bugs hide well. Watch for these.

- Putting the null check on the right side of && where it comes too late.
- Using a single & in a condition and running a costly method for no reason.
- Writing `!a && b` when you meant `!(a && b)`.
- Building one long condition that nobody can read. Store parts in named bool variables.

> **Golden Rule**
> 
> Put guard checks on the left of && so the risky part on the right only runs when it is safe.

---

## 6. Interview Questions

Short circuit questions are interview favourites.

| Question | Answer |
|---|---|
| What is short circuit evaluation? | && and \|\| skip the right side when the left side decides the answer |
| Difference between && and &? | && can skip the right side while & always evaluates both |
| When is a ^ b True? | When exactly one of a and b is True |
| Rewrite !(a \|\| b) | !a && !b by De Morgan |
| Why write x != null && x.Length > 0 in that order? | The null check guards the Length access |

---

## 7. Quick Revision

Remember these points.

- && needs both sides True and || needs at least one.
- ! flips a bool and ^ is True when the operands differ.
- && and || short circuit when the left side already decides.
- Single & and | evaluate both sides.
- Place guard conditions on the left.

The next lesson **Bitwise Operators** uses & and | and ^ on the individual bits of numbers.

