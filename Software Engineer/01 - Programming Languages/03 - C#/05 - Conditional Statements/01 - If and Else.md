# If and Else

*C# › Conditional Statements*

Source: https://algorithmxlr8.io/languages/csharp/module-5-conditional-statements/csharp-if-and-else

Programs become useful when they can choose. Give a discount on big bills. Reject an empty form. Show a warning when stock runs low. The if statement runs a block of code only when a condition is True. The else part runs when it is False.

![The bill amount is checked against 5000 for 15 percent off and then against 2000 for 10 percent off and otherwise gets no discount](../images/csharp-if-and-else/overview.png)

*An else if chain picks one branch*

This lesson covers if and else and else if chains and nested conditions. You will learn why braces matter and how guard clauses keep code flat and readable.

---

## 1. Code That Decides

Every business has rules and rules mean branches in code.

### 1.1 A story from Chamba

> 💡 **Step by Step**
> 
> - Kuldeep runs a handloom shawl shop in Chamba that sells to tourists and wholesale buyers.
> - He gives 10 percent off on bills of 2000 rupees and 15 percent off from 5000 rupees.
> - His staff worked out discounts by hand and sometimes gave both discounts at once.
> - His daughter Nisha wrote a billing tool with a chain of else if checks so exactly one rule applies to each bill.

### 1.2 Exactly one path

An if and else pair guarantees that one of two blocks runs and never both. An else if chain extends that to many choices. The first True condition wins and the rest are skipped.

> 💡 **Think of It Like This**
> 
> Think of a toll plaza with lanes for cars and buses and trucks. The guard looks at each vehicle and sends it to exactly one lane. Anything that does not match a lane goes to the general lane.
> 
> **Each lane check is an if or else if condition. The general lane is the final `else` block. Sending each vehicle to only one lane is how a chain runs only the first matching branch.**

---

## 2. The Forms of if

There are three common shapes.

```csharp
if (stock < 10)
{
    Console.WriteLine("Reorder");
}

if (isMember)
{
    price = 90;
}
else
{
    price = 100;
}

if (marks >= 90) { grade = "A"; }
else if (marks >= 75) { grade = "B"; }
else { grade = "C"; }
```

| Rule | Detail |
|---|---|
| The condition must be a bool | Writing an int such as if (count) does not compile |
| Brackets around the condition are required | if count > 0 is a syntax error |
| Braces group several statements | Without braces only the next statement belongs to the if |
| Order matters in a chain | Put the strictest check first |

### 2.1 Always use braces

A missing brace is a classic bug. Without braces only the first statement after if is conditional. A second indented line runs every time no matter how it looks. Team style guides in .NET require braces for this reason.

---

## 3. Guard Clauses

Deep nesting makes code hard to follow. A guard clause handles the bad case first and leaves early.

![When PrintBill starts it checks if amount is zero or less and prints invalid and returns early otherwise the main logic runs without extra nesting and the bill is printed](../images/csharp-if-and-else/guard.png)

*A guard clause leaves early*

After the guard the rest of the method can assume the input is valid. This keeps the main logic at one level of indentation.

---

## 4. A Demo at the Shawl Shop

This program prints bills for four amounts. It needs .NET 10 or newer to run as a single file.

```csharp
PrintBill(800);
PrintBill(2500);
PrintBill(6000);
PrintBill(-50);

static void PrintBill(int amount)
{
    if (amount <= 0)
    {
        Console.WriteLine($"{amount}: invalid amount");
        return;
    }

    int discount;
    if (amount >= 5000)
    {
        discount = 15;
    }
    else if (amount >= 2000)
    {
        discount = 10;
    }
    else
    {
        discount = 0;
    }

    int toPay = amount - amount * discount / 100;
    Console.WriteLine($"{amount}: {discount}% off and pay {toPay}");

    if (toPay > 4000)
    {
        Console.WriteLine("  free home delivery");
    }
}
```

Save it as shawls.cs and run `dotnet run shawls.cs`. The output is below.

```plaintext
800: 0% off and pay 800
2500: 10% off and pay 2250
6000: 15% off and pay 5100
  free home delivery
-50: invalid amount
```

1. 800 fails both discount checks so the final else gives 0 percent.
2. 2500 fails the 5000 check and passes the 2000 check so it gets 10 percent and pays 2250.
3. 6000 passes the first check so it gets 15 percent and the 2000 check never runs.
4. 6000 minus 900 is 5100 which is above 4000 so the delivery line also prints.
5. -50 hits the guard clause which prints a message and returns before any discount logic.

Notice that `discount` is declared before the chain and assigned in every branch. The compiler checks that every path gives it a value before it is read.

Try these changes yourself.

- Swap the order of the 5000 and 2000 checks and see which bill goes wrong.
- Remove the final else and read the error about an unassigned variable.
- Add a 20 percent rule for bills of 10000 or more.

---

## 5. Common Mistakes

These bugs appear in almost every beginner project.

- Putting a looser check before a stricter one so the stricter branch never runs.
- Leaving out braces and adding a second line later.
- Writing a semicolon right after the condition which ends the if with an empty statement.
- Nesting five levels deep where guard clauses would keep it flat.

> **Golden Rule**
> 
> Always use braces and order else if checks from the most specific to the most general.

---

## 6. Interview Questions

These are common warm up questions.

| Question | Answer |
|---|---|
| Can an if condition be an int in C#? | No. It must be a bool |
| How many branches of a chain can run? | At most one. The first True condition wins |
| What is a guard clause? | An early check that handles a bad case and returns |
| What happens with if (x > 0); and a block after it? | The semicolon ends the if so the block always runs |
| Why use braces for one statement? | So a line added later cannot silently run outside the if |

---

## 7. Quick Revision

Remember these points.

- if runs a block when its bool condition is True.
- else runs when the condition is False.
- A chain of else if checks runs only the first match.
- Order checks from strictest to loosest.
- Guard clauses return early and keep code flat.

The next lesson **The switch Statement** handles many choices based on one value in a cleaner way.

