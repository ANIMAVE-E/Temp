# Fields and Properties

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-fields-and-properties

A field is a variable that lives inside an object and stores its data. A property looks like a field from outside but runs small get and set methods when you read or write it. Properties let a class guard its data while keeping calling code simple.

![Outside code sets PricePerKg which calls the property setter that stores the value in a private field and reading it calls the getter](../images/csharp-fields-and-properties/overview.png)

*Properties sit between outside code and private fields*

This lesson explains fields and the modifiers `readonly` and `const`. You will write full properties with validation and short auto properties. You will also use read only and computed properties in a small shop program.

---

## 1. Why Properties Exist

Public fields let any code put an object into a broken state.

### 1.1 A story from Kalaburagi

> 💡 **Step by Step**
> 
> - Rekha sells toor dal in bulk from her shop in Kalaburagi and Siddharth writes her billing app.
> - The price per kilo was a public field and a typo once saved a negative price.
> - Bills printed negative totals and the day's accounts did not match.
> - He turned the field into a property whose setter refuses negative values.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of the cash counter in a shop. Customers never reach into the drawer themselves. They hand money to the cashier who checks the notes and then puts them in the drawer.
> 
> **The drawer is the private field. The cashier is the property. Handing money over is calling the setter and asking for change is calling the getter.**

---

## 2. Fields

Fields hold the actual data of an object.

```csharp
class Shop
{
    private int _visits;
    private readonly DateOnly _opened = new(2020, 4, 1);
    public const int MaxBags = 500;

    public string Name { get; set; } = "";
    public string City { get; init; } = "";
    public int Visits => _visits;
}
```

| Kind | Rule | Example |
|---|---|---|
| Normal field | Can change at any time | `_visits` |
| readonly field | Set only in its declaration or a constructor | `_opened` |
| const | A compile time value shared by the type | `MaxBags` |

Keep fields `private` and give them a leading `_` with camelCase. A const is accessed through the type name like `Shop.MaxBags`.

---

## 3. Properties

A property has a `get` accessor and usually a `set` accessor.

### 3.1 Auto properties

`public string Name { get; set; }` asks the compiler to create a hidden backing field for you. Use auto properties when no checks are needed.

### 3.2 Full properties with a backing field

Write the field yourself when the accessors must do work. Inside `set` the keyword `value` holds what the caller assigned. In C# 14 you can also write `field` inside an accessor to use the hidden backing field directly.

### 3.3 Restricting access

| Form | Who can write |
|---|---|
| `{ get; set; }` | Anyone who can see the property |
| `{ get; private set; }` | Only code inside the class |
| `{ get; init; }` | Only while the object is being created |
| `{ get; }` | Only the constructor |
| `=> expression` | Nobody because it is computed on each read |

---

## 4. How a Setter Guards Data

A setter is just a method so it can check the value first.

![Assigning minus 5 to PricePerKg runs the setter which checks for a value of at least 0 and ignores the bad value so the old price stays](../images/csharp-fields-and-properties/setter.png)

*A setter can reject bad values*

1. The assignment calls the setter with `value` equal to minus 5.
2. The setter checks the rule that a price cannot be negative.
3. The check fails so the field keeps its old value of 120.
4. Real apps often throw an exception here instead of ignoring the value.

---

## 5. Full Demo Program

This program tracks one bag of dal. It needs .NET 10 or newer to run with `dotnet run dal.cs`. The constructor that sets the starting values gets its own lesson soon.

```csharp
var bag = new DalBag("Toor", 50);
Console.WriteLine(bag.Label);
bag.PricePerKg = 120;
Console.WriteLine($"Price {bag.PricePerKg} | Total {bag.Total}");
bag.PricePerKg = -5;
Console.WriteLine($"Price after bad value {bag.PricePerKg}");
bag.Sell(20);
Console.WriteLine($"Left {bag.Kg} kg");
Console.WriteLine($"Shop {DalBag.Shop}");

class DalBag
{
    public const string Shop = "Rekha Traders";
    private readonly string _variety;
    private int _pricePerKg;

    public DalBag(string variety, int kg)
    {
        _variety = variety;
        Kg = kg;
    }

    public int Kg { get; private set; }

    public int PricePerKg
    {
        get => _pricePerKg;
        set
        {
            if (value >= 0)
            {
                _pricePerKg = value;
            }
        }
    }

    public int Total => Kg * PricePerKg;

    public string Label => $"{_variety} dal {Kg} kg";

    public void Sell(int kg) => Kg -= kg;
}
```

The program prints the following.

```plaintext
Toor dal 50 kg
Price 120 | Total 6000
Price after bad value 120
Left 30 kg
Shop Rekha Traders
```

1. `Label` is computed from the readonly field and the Kg property.
2. Setting the price to 120 passes the check so the total is 50 times 120.
3. Setting minus 5 is ignored and the price stays 120.
4. `Kg` has a private setter so only `Sell` can lower it to 30.
5. `Shop` is a const read through the class name.

Try these changes yourself.

- Make the setter throw `ArgumentOutOfRangeException` for negative prices.
- Try `bag.Kg = 100;` from outside and read the error.
- Add a computed property `IsEmpty` that is true when Kg is 0.

---

## 6. Common Mistakes

These are frequent in early class design.

- Making fields public instead of exposing properties.
- Writing a property getter that returns itself and causes a stack overflow.
- Using `const` for a value that may change between releases.
- Doing slow work like database calls inside a getter.

> **Golden Rule**
> 
> Keep fields private and expose properties. Add checks in the setter so an object can never hold bad data.

---

## 7. Interview Questions

Common questions on this topic.

| Question | Short answer |
|---|---|
| What is the difference between a field and a property? | A field stores data and a property wraps it with accessors |
| What is an auto property? | A property whose backing field the compiler creates |
| What is the difference between const and readonly? | const is fixed at compile time and readonly is set at run time once |
| What does the value keyword mean? | The value being assigned inside a setter |
| What does init do? | Allows setting the property only during object creation |

---

## 8. Quick Revision

Remember these points.

- Fields store data and should usually be hidden from outside code.
- readonly fields are set once and const values are fixed at compile time.
- Properties expose data through get and set accessors.
- Auto properties need no written backing field.
- Private setters and computed properties keep data safe.

The next lesson **Constructors** shows how to give every new object a valid starting state.

