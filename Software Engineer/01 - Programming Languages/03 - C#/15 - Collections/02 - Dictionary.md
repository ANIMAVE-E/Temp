# Dictionary

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-dictionary

`Dictionary<TKey, TValue>` stores pairs of keys and values and finds a value by its key in constant time on average. Use it whenever you ask questions like how much did this customer buy or which order has this id. It is a hash table under the hood.

![A key such as Deesa goes into a dictionary lookup that returns the value 50 litres or reports a missing key](../images/csharp-dictionary/overview.png)

*A dictionary maps keys to values*

This lesson shows how to add and read and remove entries safely. You will learn how hashing finds a key quickly and why the order of entries must never be relied on.

---

## 1. The Problem Dictionary Solves

Searching a list for a matching item gets slower as the list grows.

### 1.1 A story from Palanpur

> 💡 **Step by Step**
> 
> - Kinjal runs a milk collection route around Palanpur that covers 40 villages.
> - Her app kept every delivery in one list and scanned it to total each village.
> - With thousands of rows the evening report took minutes on the old office laptop.
> - Her developer Jignesh used a Dictionary keyed by village name and the report now finishes at once.

### 1.2 An index at the back of a book

> 💡 **Think of It Like This**
> 
> Think of the index at the back of a thick textbook. You look up a word and it tells you the page directly. You never read the book from page one.
> 
> **The word is the key. The page number is the value. The index itself is the dictionary that jumps straight to the answer.**

---

## 2. Using a Dictionary

Create one with the key type and value type and then add or read entries.

```csharp
var stock = new Dictionary<string, int>
{
    ["Toor"] = 120,
    ["Moong"] = 80,
};
stock["Chana"] = 60;
int toor = stock["Toor"];
```

### 2.1 Safe and unsafe operations

Some members throw on a missing or duplicate key and others report it quietly.

| Member | Missing key | Existing key |
|---|---|---|
| dict[key] read | Throws KeyNotFoundException | Returns the value |
| dict[key] = value | Adds the entry | Replaces the value |
| Add(key, value) | Adds the entry | Throws ArgumentException |
| TryAdd(key, value) | Adds and returns true | Returns false and changes nothing |
| TryGetValue(key, out v) | Returns false | Returns true and sets v |
| GetValueOrDefault(key) | Returns the default value | Returns the value |

### 2.2 Keys and comparers

By default string keys are case sensitive. Pass `StringComparer.OrdinalIgnoreCase` to the constructor to treat Deesa and DEESA as one key. A custom class used as a key must override `Equals` and `GetHashCode` or be a record.

---

## 3. How a Lookup Works

A dictionary turns the key into a number and uses it to jump to a small group of entries.

![The key Deesa is hashed by the comparer and the hash picks one bucket whose entries are checked with Equals until Deesa with 50 is found](../images/csharp-dictionary/hash.png)

*Hashing a key to find its value*

1. The comparer computes a hash code from the key.
2. The hash picks a bucket so only a few entries need checking.
3. Each entry in that bucket is compared with Equals until the key matches.
4. Good hash codes keep buckets short so lookups stay O(1) on average.

Adding an entry is usually just as quick. When the table gets too full the dictionary allocates more buckets and moves every entry which is called rehashing. Passing an expected size to the constructor avoids repeated rehashing for big loads.

Entries are not kept in any order you should rely on. If you need sorted output sort the keys yourself or use a sorted collection.

---

## 4. Full Demo Program

This program totals milk per village with a case insensitive dictionary. It needs .NET 10 or newer.

```csharp
var litres = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);

string[] entries = ["Dantiwada:40", "Vadgam:25", "dantiwada:35", "Deesa:50", "VADGAM:10"];
foreach (var entry in entries)
{
    var parts = entry.Split(':');
    var village = parts[0];
    var amount = int.Parse(parts[1]);
    litres[village] = litres.GetValueOrDefault(village) + amount;
}

Console.WriteLine(litres.Count);
Console.WriteLine(litres["DANTIWADA"]);

if (litres.TryGetValue("Deesa", out var deesa))
    Console.WriteLine($"Deesa {deesa}");

Console.WriteLine(litres.TryAdd("Vadgam", 99));
Console.WriteLine(litres.ContainsKey("Palanpur"));

litres.Remove("Deesa");

foreach (var key in litres.Keys.Order())
    Console.WriteLine($"{key} {litres[key]}");

try
{
    Console.WriteLine(litres["Palanpur"]);
}
catch (KeyNotFoundException)
{
    Console.WriteLine("no entry for Palanpur");
}
```

Save it as milk.cs and run `dotnet run milk.cs` to see this output.

```plaintext
3
75
Deesa 50
False
False
Dantiwada 75
Vadgam 35
no entry for Palanpur
```

1. The comparer makes dantiwada and VADGAM match their earlier spellings so only three keys exist.
2. `GetValueOrDefault` returns 0 for a new village so the same line adds and updates.
3. Reading DANTIWADA in capitals still returns 75.
4. `TryAdd` returns False because Vadgam is already a key.
5. The loop sorts the keys with `Order` so the printed order is always the same.
6. Reading a missing key with the indexer throws KeyNotFoundException.

Try these changes yourself.

- Remove the comparer and predict the new count of keys.
- Replace the indexer read in the try block with `TryGetValue` and remove the exception handling.
- Use a record `Village(string Name, string Taluka)` as the key type.

---

## 5. Common Mistakes

These cause crashes and wrong totals in real apps.

- Reading with the indexer when the key might be missing.
- Calling ContainsKey and then the indexer which looks the key up twice.
- Printing a dictionary directly and assuming the order will stay the same.
- Changing a key object after adding it so its hash code no longer matches its bucket.

> **Golden Rule**
> 
> Use TryGetValue for reads that may miss. Never depend on the order of entries in a Dictionary.

---

## 6. Interview Questions

Hash table questions appear in almost every round.

| Question | Short answer |
|---|---|
| What is the average cost of a lookup? | O(1) thanks to hashing |
| What happens with Add on an existing key? | It throws ArgumentException |
| How do you make string keys ignore case? | Pass StringComparer.OrdinalIgnoreCase to the constructor |
| What must a custom key type implement? | Equals and GetHashCode that agree with each other |
| Is the order of entries guaranteed? | No so sort keys yourself when order matters |

---

## 7. Quick Revision

Remember these points.

- A Dictionary maps unique keys to values.
- Lookups are O(1) on average because of hashing.
- TryGetValue and TryAdd avoid exceptions.
- Comparers control how keys are matched.
- Never rely on the order of entries.

The next lesson **HashSet** uses the same hashing idea to store unique values without keys.

