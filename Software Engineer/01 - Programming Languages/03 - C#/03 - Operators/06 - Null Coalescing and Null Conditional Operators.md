# Null Coalescing and Null Conditional Operators

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-null-coalescing-and-null-conditional-operators

Missing values are a fact of life. A customer may have no nickname and a form may skip the address. Reading a member through null crashes the program with a NullReferenceException. C# gives you short operators that handle null cleanly. `??` supplies a fallback and `?.` stops a chain the moment it meets `null`.

![For nickname ?? Guest C# checks if the left side is null and uses the left value when it is not and evaluates and uses the right value when it is](../images/csharp-null-coalescing-and-null-conditional-operators/overview.png)

*How the ?? operator picks a value*

This lesson covers the null coalescing operator and its assignment form and the null conditional operators for members and indexes. You will see how to chain them and what types they produce.

---

## 1. The Cost of Missing Values

Code that forgets about null works in testing and crashes for real users.

### 1.1 A story from Betul

> 💡 **Step by Step**
> 
> - Devendra runs a hardware store in Betul with a loyalty card for regular customers.
> - The billing screen read the customer address to print it on each bill.
> - Walk in buyers had no customer record and the screen crashed on every such sale.
> - His developer Shraddha added ?. and ?? so walk in bills print a fallback line in place of an address.

### 1.2 Long checks versus short operators

Without these operators you write an if for every step of a chain. Three levels deep that becomes three nested checks. The operators express the same logic in one readable line.

> 💡 **Think of It Like This**
> 
> Think of asking at a railway enquiry counter for a train's platform. If the clerk knows the train he tells you the platform. If the train is not listed he says not available instead of making something up. If you have no ticket the clerk does not even look it up.
> 
> **Asking for the platform is reading a member. Saying not available is the ?? fallback. Not looking it up when there is no ticket is ?. stopping the chain at a missing object.**

---

## 2. The Null Coalescing Operators

`??` returns the left value when it is not null and otherwise the right value.

| Expression | Meaning |
|---|---|
| a ?? b | a when it has a value and b otherwise |
| a ??= b | Assign b to a only when a is null |
| discount ?? 0 | Turns an int? into a plain int with a default |
| a ?? b ?? c | First non null value from left to right |

- The right side runs only when it is needed so an expensive fallback costs nothing most of the time.
- `??=` never overwrites a value that is already there.
- The left side must be a type that can be null such as a reference type or a nullable value type.

---

## 3. The Null Conditional Operators

`?.` reads a member only when the object is not `null`. `?[]` does the same for an index.

![For walkIn?.Home?.Street.Length C# checks walkIn then Home and gives null for the whole chain if either is null and Street.Length as an int? otherwise and ?? turns null into the fallback -1](../images/csharp-null-coalescing-and-null-conditional-operators/chain.png)

*How a null conditional chain short circuits*

1. If the object before ?. is null the whole chain stops and the result is `null`.
2. Later parts of the chain do not run at all so no exception can happen.
3. If the member is a value type the result becomes nullable. Length is int so `name?.Length` is int?.
4. Pair it with ?? to get back a plain value with a sensible fallback value.

A common use is calling a method only when an object exists such as `logger?.Log(message)`.

---

## 4. A Demo at the Hardware Store

This program handles a walk in buyer and a regular customer. It needs .NET 10 or newer to run as a single file.

```csharp
string? nickname = null;
string display = nickname ?? "Guest";
Console.WriteLine(display);

int? discount = null;
Console.WriteLine(discount ?? 0);

string? town = null;
town ??= "Betul";
town ??= "Other";
Console.WriteLine(town);

Customer? walkIn = null;
Customer regular = new("Shraddha", new Address("Ganj Road"));
Console.WriteLine(walkIn?.Name ?? "No name");
Console.WriteLine(regular?.Name);
Console.WriteLine(regular.Home?.Street.Length);
Console.WriteLine(walkIn?.Home?.Street.Length ?? -1);

string[]? tags = null;
Console.WriteLine(tags?[0] ?? "No tags");

int? length = walkIn?.Name.Length;
Console.WriteLine(length.HasValue);

record Address(string Street);
record Customer(string Name, Address? Home);
```

Save it as customers.cs and run `dotnet run customers.cs`. The output is below.

```plaintext
Guest
0
Betul
No name
Shraddha
9
-1
No tags
False
```

1. nickname is null so ?? gives Guest.
2. discount is null so the fallback 0 prints.
3. The first ??= fills town with Betul. The second does nothing because town already has a value.
4. `walkIn?.Name` is null so the fallback No name prints.
5. The regular customer prints Shraddha and the street Ganj Road has 9 characters.
6. The walk in chain stops at walkIn and the fallback -1 prints.
7. `tags?[0]` is null because the array itself is `null`.
8. `walkIn?.Name.Length` has type int? and holds no value so HasValue is False.

Try these changes yourself.

- Give walkIn a record with no Home and predict each line.
- Remove the ?. after walkIn and run it to see the exception.
- Chain three fallbacks with ?? and check which one wins.

---

## 5. Common Mistakes

These operators are easy to misuse.

- Using ?. everywhere so real bugs hide behind silent nulls.
- Forgetting that ?. on a value member gives a nullable type that needs ?? or a check.
- Putting ?? on a plain int which can never be `null`.
- Expecting ??= to replace a value that is already present.

> **Golden Rule**
> 
> Use ?. where null is a normal case and add ?? to say what the fallback is. Let truly unexpected nulls fail loudly.

---

## 6. Interview Questions

These operators come up in almost every modern C# interview.

| Question | Answer |
|---|---|
| What does a ?? b return? | a if a is not null and b otherwise |
| What does ??= do? | Assigns the right value only when the left side is null |
| What does ?. do when the object is null? | Stops the chain and returns null without throwing |
| What is the type of s?.Length? | int? because the result may be null |
| Is the right side of ?? always evaluated? | No. Only when it is needed |

---

## 7. Quick Revision

Remember these points.

- ?? gives a fallback for a missing left value.
- ??= assigns only when the variable is `null`.
- ?. and ?[] stop a chain at the first `null`.
- A chain ending in a value type gives a nullable result.
- Combine ?. with ?? to get a plain value back.

The next lesson **Operator Precedence** explains which operator runs first when many appear in one expression.

