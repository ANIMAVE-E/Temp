# String Immutability

*C# › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/csharp/module-9-strings-deep-dive/csharp-string-immutability

A string in C# is immutable which means its characters can never change after it is created. Every method that seems to change a string really builds a new one. The variable then simply points at the new string while the old one stays exactly as it was.

![Variable b still points to the unchanged string mandi while a points to a new string mandi rates after the plus equals](../images/csharp-string-immutability/overview.png)

*Changing a string really creates a new one*

This lesson explains what immutability means in memory and why .NET designed strings this way. You will see how two variables behave after one is changed. You will also meet the intern pool and spans that read part of a string without copying.

---

## 1. Why Immutability Matters

Strings are shared everywhere in a program so changing one in place would be dangerous.

### 1.1 A story from Jind

> 💡 **Step by Step**
> 
> - Ritu runs a grain trading office in Jind and Sandeep writes the rate board app.
> - He passed the crop name into a helper that turned it to upper case for a banner.
> - He feared the helper would also change the name shown in the price list.
> - It did not because the helper only got a new string and the original stayed in small letters.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a printed rate card pinned at the mandi gate. Nobody edits the printed card. When a rate changes the office prints a new card and pins it while old copies in people's pockets still show the old rate.
> 
> **The printed card is a string object. Pinning a new card is assigning a new string to the variable. The old copies in pockets are other variables that still point at the old string.**

---

## 2. What Immutable Means

There is a difference between changing a variable and changing an object.

| Code | What really happens |
|---|---|
| `s.ToUpper()` | Returns a new string and s is untouched |
| `s += "x"` | Builds a new string and points s at it |
| `s[0] = 'J'` | Does not compile because the indexer is read only |
| `b = a` | Both variables point at the same string object |

Strings are reference types but they behave like values. Since no one can change the object it is safe for many variables and threads to share it.

### 2.1 Why .NET made strings immutable

- Thread safety because many threads can read a string with no locks.
- Stable hash codes so strings work as dictionary keys.
- Security because a file path or a user name checked once cannot change later.
- Sharing because identical literals can use one object in memory.

---

## 3. Interning and Equality

The runtime keeps a pool of strings called the intern pool.

![Two literals with the text wheat share one object in the intern pool while a string built at run time is a separate object until string.Intern returns the pooled one](../images/csharp-string-immutability/intern.png)

*Literals share one pooled object*

1. Every string literal in your code is placed in the intern pool once.
2. Two literals with the same text point to the same object.
3. A string built at run time is a separate object even with the same text.
4. `string.Intern` returns the pooled object for a given text.
5. The `==` operator compares text so it is true for equal content either way.

`ReferenceEquals` checks whether two variables point at the same object. Use `==` or `Equals` to compare text in real code.

---

## 4. Full Demo Program

This program shows immutability and interning at a grain market. It needs .NET 10 or newer to run with `dotnet run mandi.cs`.

```csharp
string city = "Jind";
string upper = city.ToUpper();
Console.WriteLine($"{city} {upper}");

string a = "mandi";
string b = a;
a += " rates";
Console.WriteLine($"a = {a} | b = {b}");

string lit1 = "wheat";
string lit2 = "wheat";
string built = new string(new[] { 'w', 'h', 'e', 'a', 't' });
Console.WriteLine(lit1 == built);
Console.WriteLine(ReferenceEquals(lit1, lit2));
Console.WriteLine(ReferenceEquals(lit1, built));
Console.WriteLine(ReferenceEquals(lit1, string.Intern(built)));

Shout(city);
Console.WriteLine(city);

ReadOnlySpan<char> part = "Jind Mandi".AsSpan(5);
Console.WriteLine(part.ToString());

static void Shout(string s)
{
    s = s.ToUpper();
    Console.WriteLine(s);
}
```

Running it prints these lines.

```plaintext
Jind JIND
a = mandi rates | b = mandi
True
True
False
True
JIND
Jind
Mandi
```

1. `ToUpper` gives a new string so city still prints Jind.
2. After `a += " rates"` only a points at the new text while b keeps mandi.
3. `==` is True because the text matches.
4. The two literals share one object but the built string does not until it is interned.
5. `Shout` changes its own parameter only so city stays Jind.
6. `AsSpan(5)` reads Mandi from the original text without making a copy until `ToString`.

Try these changes yourself.

- Try `city[0] = 'K'` and read the compiler error.
- Pass city to `Shout` by `ref` and see the caller change.
- Compare `ReferenceEquals("Jin" + "d", city)` and think about constant folding.

---

## 5. Common Mistakes

Most immutability bugs are about forgetting to store a result.

- Calling `name.Trim()` and expecting name itself to change.
- Using `ReferenceEquals` to compare text.
- Building big text with `+=` in a loop and creating thousands of objects.
- Thinking a method can change a string argument without `ref`.

> **Golden Rule**
> 
> A string never changes. Only the variable can be pointed at a new string.

---

## 6. Interview Questions

This topic is a favourite in .NET interviews.

| Question | Short answer |
|---|---|
| Are C# strings mutable? | No. Any change creates a new string |
| Why are strings immutable? | Thread safety and stable hashing and security and sharing |
| What is string interning? | A pool where equal literals share one object |
| Does == compare references for strings? | No. It compares the text |
| How do you read part of a string without copying? | Use a ReadOnlySpan of char |

---

## 7. Quick Revision

Remember these points.

- String objects never change after creation.
- Methods return new strings and variables are repointed.
- Literals with the same text share one interned object.
- Use == for text and ReferenceEquals only to check identity.
- Spans let you look at part of a string with no copy.

The next lesson **Verbatim and Raw String Literals** shows easier ways to write paths and quotes and multi line text.

