# Advanced Pattern Matching

*C# › Advanced C#*

Source: https://algorithmxlr8.io/languages/csharp/module-25-advanced-csharp/csharp-advanced-pattern-matching

Pattern matching lets you test the shape and contents of data in one expression. Modern C# supports property patterns and relational patterns and list patterns and logical patterns. Combined with switch expressions they replace long chains of if and else with short readable rules.

![An order for Black rice goes through a switch expression that tries arms in order and the member with 10 or more arm matches so free member delivery is chosen and later arms are skipped](../images/csharp-advanced-pattern-matching/overview.png)

*A switch expression picks the first arm that matches*

This lesson tours the pattern kinds and shows how to combine them. You will write shipping rules with property patterns and describe sensor readings with list patterns. You will also grade chillies with positional patterns.

---

## 1. The Problem Patterns Solve

Business rules written as nested if blocks are hard to read and easy to get wrong.

### 1.1 A story from Kohima

> 💡 **Step by Step**
> 
> - Kevi runs an online store in Kohima that sells Naga produce to customers across the north east.
> - Shipping rules depended on quantity and city and membership and were spread over forty lines of if blocks.
> - A new rule for members once broke the local delivery rule without anyone noticing.
> - Neiko rewrote the rules as one switch expression where each arm reads like a line in the policy document.

### 1.2 Rules as data shapes

Each arm of a switch expression states a shape and a result. The compiler checks that the arms cover every case and warns when an arm can never be reached.

> 💡 **Think of It Like This**
> 
> Think of a sorting table at a market godown. Parcels slide past a row of baskets. Each basket has a label like empty box or member order over ten or local address. A parcel drops into the first basket whose label it fits.
> 
> **The parcel is the value. Each basket label is a pattern. The row of baskets in order is the switch expression. The last basket for anything else is the discard pattern.**

---

## 2. The Pattern Kinds

Each kind tests a different aspect of a value.

![Type patterns and property patterns and relational patterns and positional patterns can be combined with and or not into one readable rule per arm](../images/csharp-advanced-pattern-matching/kinds.png)

*Pattern kinds combine into readable rules*

| Pattern | Example | Matches when |
|---|---|---|
| Type | `o is Order order` | The value is an Order |
| Property | `{ Customer.City: "Kohima" }` | A nested property has that value |
| Relational | `{ Quantity: >= 10 }` | A value compares true |
| Logical | `>= 1000 and < 100_000` | Both or either or not |
| Positional | `(_, < 1_000)` | Deconstructed parts match |
| List | `[var first, .., var last]` | An array or list has that shape |
| Discard | `_` | Anything at all |

---

## 3. List Patterns

List patterns match arrays and lists by their elements.

![A temps array goes through a list pattern that matches empty for no readings and one item for one reading and first and last with .. between to compare first and last](../images/csharp-advanced-pattern-matching/list.png)

*List patterns match on length and elements*

1. `[]` matches an empty array.
2. `[var only]` matches exactly one item and captures it.
3. `..` is a slice that matches any number of items in the middle.
4. A `when` clause adds a condition that patterns alone cannot express.

---

## 4. A Full Demo Program

This program decides shipping for orders and describes temperature readings and grades chillies. Run it with `dotnet run market.cs` on .NET 10 or newer.

```csharp
Order[] orders =
[
    new("Naga king chilli", 2, new Customer("Dimapur", true)),
    new("Bamboo shoot", 25, new Customer("Kohima", false)),
    new("Smoked pork", 0, new Customer("Mokokchung", false)),
    new("Black rice", 12, new Customer("Kohima", true)),
];
foreach (Order order in orders)
{
    Console.WriteLine($"{order.Item}: {Shipping(order)}");
}

int[][] readings = [[], [18], [18, 22, 25], [30, 12]];
foreach (int[] temps in readings)
{
    Console.WriteLine(Describe(temps));
}

Chilli[] chillies =
[
    new("Bell pepper", 0),
    new("Kanthari", 75_000),
    new("Habanero", 300_000),
    new("Bhut jolokia", 1_041_427),
];
foreach (Chilli chilli in chillies)
{
    Console.WriteLine($"{chilli.Name}: {Heat(chilli)}");
}

static string Shipping(Order order) => order switch
{
    { Quantity: 0 } => "nothing to ship",
    { Customer.IsMember: true, Quantity: >= 10 } => "free member delivery",
    { Customer.City: "Kohima" } => "local van",
    { Quantity: > 20 } => "truck",
    _ => "courier"
};

static string Describe(int[] temps) => temps switch
{
    [] => "no readings",
    [var only] => $"one reading {only}",
    [var first, .., var last] when last > first => $"warming from {first} to {last}",
    [var first, .., var last] => $"cooling from {first} to {last}",
};

static string Heat(Chilli chilli) => chilli switch
{
    (_, < 1_000) => "mild",
    (_, < 100_000) => "hot",
    (_, >= 1_000_000) => "extreme",
    _ => "very hot"
};

record Customer(string City, bool IsMember);

record Order(string Item, int Quantity, Customer Customer);

record Chilli(string Name, int Scoville);
```

The output is fixed.

```plaintext
Naga king chilli: courier
Bamboo shoot: local van
Smoked pork: nothing to ship
Black rice: free member delivery
no readings
one reading 18
warming from 18 to 25
cooling from 30 to 12
Bell pepper: mild
Kanthari: hot
Habanero: very hot
Bhut jolokia: extreme
```

1. Naga king chilli is a small member order from Dimapur so only the discard arm fits and it goes by courier.
2. Bamboo shoot hits the Kohima arm before the truck arm because arms are tried in order.
3. Black rice is a member order of 12 so it gets free delivery even though it is also in Kohima.
4. The readings 18 then 22 then 25 end higher than they start so they are warming.
5. Positional patterns grade chillies by their Scoville number and the discard arm catches the range left over.

Try these changes yourself.

- Move the truck arm above the Kohima arm and predict the Bamboo shoot line.
- Add an arm `[_, _]` for exactly two readings before the general arms.
- Use `not` in a pattern that matches every city except Kohima.

---

## 5. Common Mistakes

Pattern bugs usually come from arm order.

- Putting a general arm above a specific one so the specific arm never runs.
- Forgetting the discard arm and getting a run time exception for unmatched values.
- Writing complex logic in when clauses that a property pattern could express.
- Confusing `is not null` with a check on the contents.
- Using positional patterns on types without a Deconstruct method.

> **Golden Rule**
> 
> Order arms from most specific to most general and finish with a discard. Let the compiler warnings about unreachable arms guide you.

---

## 6. Interview Questions

Modern C# interviews often include pattern questions.

| Question | Short answer |
|---|---|
| What is a property pattern? | A pattern that checks property values inside braces |
| What does .. mean in a list pattern? | A slice that matches zero or more items |
| How are switch arms chosen? | Top to bottom and the first match wins |
| What does the discard pattern do? | Matches any value and acts as the default arm |
| Which keywords combine patterns? | The keywords `and` plus `or` plus `not` |

---

## 7. Quick Revision

Remember these points.

- Switch expressions try arms in order and return the first match.
- Property patterns can reach nested properties with dots.
- Relational and logical patterns compare values in place.
- List patterns match arrays by length and elements with .. for the middle.
- Positional patterns use Deconstruct on records.

This completes Module 25 and the C# course. You now have the tools to build real applications and to answer C# questions with confidence in interviews.

