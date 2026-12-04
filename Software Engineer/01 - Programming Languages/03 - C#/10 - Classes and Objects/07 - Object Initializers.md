# Object Initializers

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-object-initializers

An object initializer lets you create an object and set its properties in one expression. You write the values in braces right after `new`. The code becomes shorter and the object is fully set up before any variable can see it.

![Writing new Painting with Title and Price in braces is expanded by the compiler into a constructor call followed by two property assignments](../images/csharp-object-initializers/overview.png)

*An initializer is shorthand for a constructor plus assignments*

This lesson shows object initializers and how they combine with constructors. You will use `init` and `required` properties and nested initializers. You will also fill lists and dictionaries with collection initializers.

---

## 1. Why Object Initializers Exist

Setting properties one line at a time is long and easy to leave half done.

### 1.1 A story from Kathua

> 💡 **Step by Step**
> 
> - Sonia runs a small gallery of Basohli paintings in Kathua and Ajay builds the catalogue app.
> - Each painting took five lines to create and set up and one line was often forgotten.
> - Writing a constructor for every mix of optional values was not practical either.
> - He switched to object initializers and marked the title as required so it can never be missed.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of ordering a framed painting at a counter. You do not take a blank frame home and then come back three times to add the glass and the mount and the label. You fill one order slip and get the finished piece.
> 
> **The order slip is the object initializer. Each line on the slip is a property assignment. The required boxes on the slip are required members that the shop refuses to skip.**

---

## 2. Writing an Initializer

Both forms below build the same frame. The second one is a single expression so the object is never seen half filled.

```csharp
var before = new Frame();
before.Width = 30;
before.Height = 40;

var after = new Frame { Width = 30, Height = 40 };
```

- Each entry in the braces is `Property = value` separated by commas.
- You can set any accessible field or property with a setter or an `init` accessor.
- Properties you leave out keep their default or initializer value.
- With target typed new you can write `Painting p3 = new() { ... }`.

---

## 3. How It Works Inside

An initializer runs after the constructor has finished.

![new Frame of 50 runs the constructor to set Width then the initializer sets Height and finally the variable gets the object](../images/csharp-object-initializers/order.png)

*Constructor first and then the initializer*

1. The compiler calls the constructor you chose with its arguments.
2. It then assigns each property in the braces in the order written.
3. Only after that is the reference stored in your variable.
4. If a `required` property is missing the code does not compile.

### 3.1 init and required

| Keyword | Meaning |
|---|---|
| `init` | The property can be set in an initializer but not changed later |
| `required` | Every caller must set the property in the initializer |
| `required` with `init` | Must be set once at creation and then stays fixed |

Together they give you safe objects without writing many constructor overloads. Before C# 9 the only way to make a property fixed after creation was a constructor parameter. Now an initializer can set it once and the compiler blocks any later change.

---

## 4. Nested and Collection Initializers

Initializers can reach into child objects and fill collections. These forms keep test data and configuration code short and easy to scan.

- `Size = { Width = 30, Height = 40 }` sets properties on the existing Size object without replacing it.
- `new List<string> { "framed", "signed" }` calls Add for each value.
- `new Dictionary<string, int> { ["Basohli"] = 12 }` uses the indexer for each key.

---

## 5. Full Demo Program

This program catalogues paintings and frames. It needs .NET 10 or newer to run with `dotnet run gallery.cs`.

```csharp
var p1 = new Painting { Title = "Radha Krishna", Artist = "Rattan", Price = 15000 };
var p2 = new Painting { Title = "Mountain Village" };
p2.Price = 9000;
Painting p3 = new() { Title = "Peacock", Price = 7000, Size = { Width = 30, Height = 40 } };

Console.WriteLine(p1.Info());
Console.WriteLine(p2.Info());
Console.WriteLine(p3.Info());

var frame = new Frame(50) { Height = 70 };
Console.WriteLine($"Frame {frame.Width} x {frame.Height}");

var stock = new Dictionary<string, int>
{
    ["Basohli"] = 12,
    ["Pahari"] = 5,
};
var tags = new List<string> { "framed", "signed" };
Console.WriteLine($"Basohli {stock["Basohli"]} | styles {stock.Count} | tags {tags.Count}");

class Painting
{
    public required string Title { get; init; }
    public string Artist { get; init; } = "Unknown";
    public int Price { get; set; }
    public Frame Size { get; } = new();

    public string Info() => $"{Title} by {Artist} Rs {Price} size {Size.Width}x{Size.Height}";
}

class Frame
{
    public int Width { get; set; }
    public int Height { get; set; }

    public Frame() { }

    public Frame(int width) => Width = width;
}
```

The output is below.

```plaintext
Radha Krishna by Rattan Rs 15000 size 0x0
Mountain Village by Unknown Rs 9000 size 0x0
Peacock by Unknown Rs 7000 size 30x40
Frame 50 x 70
Basohli 12 | styles 2 | tags 2
```

1. p1 sets three properties in one expression.
2. p2 sets only the required title so the artist stays Unknown and the price is set later.
3. p3 uses target typed new and a nested initializer for its frame size of 30 by 40.
4. The frame constructor sets Width to 50 and the initializer then sets Height to 70.
5. The dictionary and list initializers fill two styles and two tags.

Try these changes yourself.

- Remove `Title` from p2 and read the required member error.
- Add `p1.Artist = "Someone";` after creation and see why init blocks it.
- Add a third style to the dictionary with the indexer syntax.

---

## 6. Common Mistakes

Watch for these.

- Expecting the initializer to run before the constructor.
- Using an initializer to set a property that has only a getter.
- Writing `Size = new Frame { ... }` on a getter only property instead of the nested form.
- Forgetting that required members must be set by every caller.

> **Golden Rule**
> 
> Mark must have properties as `required` and make values that never change `init`. Then initializers build complete and safe objects.

---

## 7. Interview Questions

Common questions on initializers.

| Question | Short answer |
|---|---|
| What is an object initializer? | Braces after new that set properties during creation |
| Which runs first the constructor or the initializer? | The constructor |
| What does init do? | Allows setting a property only during creation |
| What does required do? | Forces callers to set the member when creating the object |
| What does a collection initializer call? | The Add method or the indexer for each entry |

---

## 8. Quick Revision

Remember these points.

- Initializers set properties right after the constructor runs.
- They combine with any constructor including ones with arguments.
- init properties can be set only during creation.
- required members must appear in every initializer.
- Collection initializers fill lists and dictionaries in place.

This completes Module 10. The next lesson **Inheritance Basics** starts Module 11 and shows how one class can build on another.

