# Extension Methods

*C# › Advanced C#*

Source: https://algorithmxlr8.io/languages/csharp/module-25-advanced-csharp/csharp-extension-methods

Extension methods let you add new methods to an existing type without changing it or inheriting from it. You write a static method in a static class and mark its first parameter with `this`. Callers then use it as if it were a normal instance method.

![You write name.ToTitle and the compiler rewrites it to NurseryExtensions.ToTitle of name which is a normal static method call returning Cymbidium](../images/csharp-extension-methods/overview.png)

*An extension call is a static call in disguise*

This lesson shows how to write and import extension methods for strings and numbers and sequences. You will learn the lookup rules and how LINQ is built on them. You will also see the new extension members in C# 14.

---

## 1. The Problem Extension Methods Solve

You often need helpers for types you do not own such as `string` or `int`.

### 1.1 A story from Kalimpong

> 💡 **Step by Step**
> 
> - Anita runs an orchid nursery in Kalimpong and her catalogue app formats names and prices everywhere.
> - The helpers lived in a StringHelper class so code read like `StringHelper.ToTitle(name)` on every screen.
> - Pemba turned the helpers into extension methods.
> - The same code now reads `name.ToTitle()` and the editor suggests the helpers as soon as a developer types a dot.

### 1.2 Why not inherit

string is sealed and int is a struct so you cannot derive from them. Even when you can inherit it forces everyone to use your new type. An extension method works on the original type everywhere its namespace is imported.

> 💡 **Think of It Like This**
> 
> Think of a clip on lens for a phone camera. You do not open the phone or buy a new model. You clip the lens on and the same phone can now take macro shots of orchid petals.
> 
> **The phone is the existing type. The clip on lens is the extension method. Carrying the lens in your bag is importing the namespace.**

---

## 2. Writing an Extension Method

Three rules make a method an extension.

1. Put it in a static class that is not nested or generic.
2. Make the method itself `static` as well.
3. Mark the first parameter with `this` to choose the type being extended.

```csharp
static class NurseryExtensions
{
    public static string ToRupees(this int amount) => $"Rs {amount}";
}
```

Callers need a using directive for the namespace that holds the extensions. Without it the method does not appear.

---

## 3. How the Compiler Finds Them

Extension methods have the lowest priority in method lookup.

![For a call x.Method the instance method always wins if it exists and otherwise an extension in an imported namespace is called and if neither exists the compiler reports method not found](../images/csharp-extension-methods/lookup.png)

*Instance methods beat extension methods*

If the type later gains an instance method with the same name and parameters your extension is silently ignored. Choose names that a library is unlikely to introduce later.

---

## 4. LINQ Is Built on Extensions

Where and Select and OrderBy are extension methods on IEnumerable of T.

![The orchids array uses Where which is an IEnumerable extension from LINQ and then the custom InBatchesOf extension to produce batches of three](../images/csharp-extension-methods/linq.png)

*Your own extensions chain with LINQ*

Extending an interface gives every implementation the new method at once. That is how arrays and lists and dictionaries all share the same LINQ methods.

---

## 5. A Full Demo Program

This program formats orchid names and prices and splits a list into batches. Run it with `dotnet run orchids.cs` on .NET 10 or newer.

```csharp
string[] orchids = ["Cymbidium", "Dendrobium", "Vanda", "Paphiopedilum"];

Console.WriteLine("cYMBIDIUM".ToTitle());
Console.WriteLine(1250.ToRupees());

foreach (string[] batch in orchids.InBatchesOf(3))
{
    Console.WriteLine(string.Join(" ", batch));
}

string? missing = null;
Console.WriteLine(missing.OrNone());
Console.WriteLine("Vanda".Length.IsEven());

static class NurseryExtensions
{
    public static string ToTitle(this string text) =>
        text.Length == 0 ? text : char.ToUpperInvariant(text[0]) + text[1..].ToLowerInvariant();

    public static string ToRupees(this int amount) => $"Rs {amount}";

    public static IEnumerable<T[]> InBatchesOf<T>(this IEnumerable<T> items, int size) => items.Chunk(size);

    public static string OrNone(this string? text) => string.IsNullOrEmpty(text) ? "none" : text;

    public static bool IsEven(this int number) => number % 2 == 0;
}
```

The output is fixed.

```plaintext
Cymbidium
Rs 1250
Cymbidium Dendrobium Vanda
Paphiopedilum
none
False
```

1. ToTitle upper cases the first letter and lower cases the rest.
2. ToRupees works on a number literal because 1250 has the type `int`.
3. InBatchesOf is generic and works on any sequence so four orchids become a batch of three and a batch of one.
4. OrNone runs even on a null string because an extension call is a static call.
5. Vanda has five letters so IsEven prints False.

Try these changes yourself.

- Add an extension that returns the plural of a flower name.
- Call `NurseryExtensions.ToTitle("vanda")` directly and compare.
- Add an instance method named ToTitle to a class of your own and see which one wins.

---

## 6. Extension Members in C# 14

C# 14 in .NET 10 adds extension blocks that can also declare properties.

```csharp
static class OrchidExtensions
{
    extension(string name)
    {
        public bool IsShortName => name.Length <= 5;
    }
}
```

Callers write `"Vanda".IsShortName`. Classic this methods keep working and both styles can live side by side.

---

## 7. Common Mistakes

Extensions are easy to overuse.

- Forgetting the using directive and thinking the method does not exist.
- Hiding expensive work behind a method that looks like a cheap property.
- Adding dozens of extensions on object that clutter every suggestion list.
- Expecting an extension to override an existing instance method.
- Forgetting to handle a missing value when the receiver can be `null`.

> **Golden Rule**
> 
> Write extensions for small focused helpers on types you do not own. Keep them in a clearly named namespace and handle null receivers.

---

## 8. Interview Questions

These test your understanding of how extensions really work.

| Question | Short answer |
|---|---|
| How do you declare an extension method? | A static method in a static class with this on the first parameter |
| Can an extension access private members? | No. It only sees the public surface |
| Which wins between instance and extension? | The instance method |
| Can you call an extension on null? | Yes. It is a static call so the method must handle null |
| Give a famous example | LINQ methods like Where and Select |

---

## 9. Quick Revision

Remember these points.

- Extension methods add methods to types you cannot change.
- They live in static classes and use this on the first parameter.
- The compiler turns each call into a static call.
- Instance methods always beat extensions.
- C# 14 adds extension blocks with properties.

The next lesson **Nullable Reference Types** shows how the compiler helps you avoid null reference errors.

