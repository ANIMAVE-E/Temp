# Classes and Objects

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-classes-and-objects

A class is a blueprint that describes what data a thing holds and what actions it can perform. An object is one real thing built from that blueprint with `new`. Every C# program is built from classes so this is the most important idea in the language.

![The class Account is a blueprint and two calls to new Account create two objects each with its own owner and balance](../images/csharp-classes-and-objects/overview.png)

*One class can create many objects*

This lesson shows how to declare a class and create objects from it. You will see that each object keeps its own data and that variables hold references to objects. You will also learn what a null reference is.

---

## 1. Why Classes Exist

Related data and the code that works on it belong together.

### 1.1 A story from Kaithal

> 💡 **Step by Step**
> 
> - Manpreet runs a women's savings group in Kaithal and Rohit keeps its records.
> - He stored names in one array and balances in another and the indexes kept getting out of step.
> - A deposit for one member was once added to the next member's balance.
> - He made an `Account` class that holds the owner and balance together with a Deposit method.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of the printed form for opening a bank account. The form lists the boxes every account has. Each customer fills one copy and the bank files that copy as a real account.
> 
> **The blank form is the class you write. Each filled copy is an object. The boxes on the form are fields and the services the bank offers on the account are methods.**

---

## 2. Declaring a Class

A class has a name and a body with members.

```csharp
class Account
{
    public string Owner = "";
    public int Balance;

    public void Deposit(int amount)
    {
        Balance += amount;
    }
}
```

| Member | Role | Example |
|---|---|---|
| Field | Stores data inside each object | `Balance` |
| Method | Behaviour that works on that data | `Deposit` |
| Property | Controlled access to data | Next lesson |
| Constructor | Sets up a new object | Later in this module |

Class names use PascalCase. Fields declared without a value get their default so `Balance` starts at 0. In a file based program classes go below the top level statements.

---

## 3. Creating Objects

The `new` operator builds an object on the heap and gives back a reference.

- `var a = new Account();` creates one object and stores a reference in a.
- Members are reached with a dot such as `a.Owner` or `a.Deposit(100)`.
- Each object has its own copy of every field.
- Methods use the fields of the object they are called on.

Calling `a.Deposit` changes only the balance of the object a points to. The object behind b is untouched.

---

## 4. Variables Hold References

A class variable does not contain the object. It contains a reference to it.

![Variables a and c hold the same reference to Gurdev's object while b points to Seema's object and d holds null](../images/csharp-classes-and-objects/refs.png)

*Several variables can point at one object*

1. Assigning `Account c = a` copies the reference and not the object.
2. A deposit through c is visible through a because there is only one object.
3. `ReferenceEquals(a, c)` is true because both point to the same object.
4. A variable set to `null` points to no object at all.
5. Calling a method through a null reference throws `NullReferenceException`.

When no variable points at an object any more the garbage collector frees its memory later. You never delete objects by hand in C#. This is one of the main reasons C# code has fewer memory bugs than C++ code.

---

## 5. Full Demo Program

This program manages two savings accounts. It needs .NET 10 or newer to run with `dotnet run fund.cs`.

```csharp
var a = new Account();
a.Owner = "Gurdev";
a.Balance = 500;

var b = new Account();
b.Owner = "Seema";
b.Deposit(250);

a.Deposit(100);
Console.WriteLine(a.Describe());
Console.WriteLine(b.Describe());

Account c = a;
c.Deposit(50);
Console.WriteLine(a.Describe());
Console.WriteLine(ReferenceEquals(a, c));

Account? d = null;
Console.WriteLine(d is null ? "d points to no account" : d.Describe());

class Account
{
    public string Owner = "";
    public int Balance;

    public void Deposit(int amount)
    {
        Balance += amount;
    }

    public string Describe() => $"{Owner} has Rs {Balance}";
}
```

The output is below.

```plaintext
Gurdev has Rs 600
Seema has Rs 250
Gurdev has Rs 650
True
d points to no account
```

1. Gurdev starts at 500 and deposits 100 to reach 600.
2. Seema starts at the default 0 and deposits 250.
3. c points to the same object as a so a deposit of 50 through c makes Gurdev 650.
4. `ReferenceEquals` confirms there is one object.
5. d is declared as `Account?` so it may hold null and the check avoids a crash.

Try these changes yourself.

- Add a `Withdraw` method that refuses amounts above the balance.
- Create a third account and put all three in an `Account[]` array.
- Remove the null check and call `d.Describe()` to see the exception.

---

## 6. Common Mistakes

New object oriented programmers often trip here.

- Thinking assignment copies the object when it only copies the reference.
- Using a variable before calling `new` on it.
- Making every field public so any code can put the object in a bad state.
- Putting a class above top level statements in a file based program.

> **Golden Rule**
> 
> A class is the plan and an object is the thing. Variables only point at objects.

---

## 7. Interview Questions

These are asked in almost every OOP round.

| Question | Short answer |
|---|---|
| What is the difference between a class and an object? | A class is a blueprint and an object is an instance of it |
| Where are objects stored? | On the managed heap |
| What does assigning one object variable to another do? | Copies the reference so both point to one object |
| What is null? | A reference that points to no object |
| Who frees objects you no longer use? | The garbage collector |

---

## 8. Quick Revision

Keep these points in mind.

- A class groups data and behaviour under one name.
- `new` creates an object on the heap.
- Each object has its own field values.
- Class variables hold references and can share one object.
- A null reference points nowhere and cannot be used.

The next lesson **Fields and Properties** shows how to store data in a class and control access to it safely.

