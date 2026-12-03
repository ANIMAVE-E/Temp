# Enums

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/enums

So far every type you have built could have any number of instances. But some concepts genuinely only ever have a **small, fixed, known set of values**, a traffic light is only ever red, yellow, or green, never anything else. An **enum** is exactly the tool for modeling that.

---

## 1. Introduction & Why It Matters

An **enum** (short for enumeration) is a special type representing a fixed set of named constants. Unlike a regular class, you cannot create new instances of an enum beyond the ones it declares, RED, YELLOW, and GREEN are the only three TrafficLight values that will ever exist.

Without enums, developers used to represent fixed option sets with raw integers (0 for RED, 1 for YELLOW) or raw strings ("RED", "red", "Red"). Both approaches let completely invalid values slip through with zero compiler protection, an int meant to hold a traffic light state could just as easily hold 99, or a typo’d string could silently fail to match anything.

---

## 2. Real-Life Analogy

![The days of the week as a fixed, closed set of exactly seven named values](../images/enums/1784884685016-27964892.png)

The days of the week are a perfect real-world enum: there are exactly seven of them, Monday through Sunday, and nothing else could ever be a valid "day of the week." You would never accept "Blursday" as a day, the set is completely closed.

![A traffic light as a fixed set of exactly three named states](../images/enums/1784884686756-907029236.png)

A traffic light is exactly the same idea: it is always red, yellow, or green, never a fourth color, never "sort of red." That fixed, closed set of options is precisely what an enum expresses in code.

---

## 3. Problem It Solves & Definition

![Raw int constants allowing any invalid value, replaced by an enum that only allows the real options](../images/enums/1784884688242-12671700.png)

Enums solve the problem of **representing a fixed set of options safely**. Raw int or String constants give the compiler no way to reject an invalid value, a TrafficLight enum, by contrast, makes it impossible to even construct anything other than RED, YELLOW, or GREEN.

> **Definition**
> 
> An enum is a special data type that defines a fixed, named set of constants, and cannot be instantiated with any value outside that declared set. In simple terms: a closed list of named options the compiler actively enforces.

---

## 4. Key Terminology

- **Enum constant:** one of the fixed, named values an enum declares, like RED or GREEN.
- **Ordinal:** the position of a constant in its declared order, starting at zero.
- **values():** a built-in method returning every constant of an enum, in declaration order.
- **valueOf(String):** a built-in method that converts a matching string into its enum constant, or throws if there is no match.
- **Enum with fields and methods:** in Java, an enum can carry its own fields and methods, exactly like a real class, since it effectively is one.

---

## 5. Visual Diagram

![The TrafficLight enum with exactly three constants, each carrying its own duration value](../images/enums/1784884689795-837364702.png)

Each constant is not just a bare label, RED, YELLOW, and GREEN each carry their own duration value, exactly like an object would carry its own field values, because in Java, they genuinely are objects.

---

## 6. Syntax & Code Example

An enum lists its constants first, optionally with constructor arguments, followed by any fields and methods:

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println(Size.SMALL.getPrice());
    }
}

enum Size {
    SMALL(10), LARGE(20); // constants always come first, semicolon after

    private final int price;

    Size(int price) {
        this.price = price;
    }

    public int getPrice() {
        return price;
    }
}
```

**python**

```python
from enum import Enum


class Size(Enum):
    SMALL = 10
    LARGE = 20  # constants always come first

    @property
    def price(self):
        return self.value


if __name__ == "__main__":
    print(Size.SMALL.price)
```

**cpp**

```cpp
#include <iostream>
using namespace std;

enum class Size { SMALL, LARGE }; // constants always come first

int price(Size size) { // C++ enums don't carry fields directly, use a lookup instead
    switch (size) {
        case Size::SMALL: return 10;
        case Size::LARGE: return 20;
    }
    return 0;
}

int main() {
    cout << price(Size::SMALL) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public enum Size
{
    SMALL,
    LARGE
}

public static class SizeExtensions
{
    public static int GetPrice(this Size size)
    {
        switch (size)
        {
            case Size.SMALL: return 10;
            case Size.LARGE: return 20;
            default: throw new InvalidOperationException();
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine(Size.SMALL.GetPrice());
    }
}
```

**go**

```go
package main

import "fmt"

type Size int

const (
	SMALL Size = iota
	LARGE
)

func (s Size) GetPrice() int {
	switch s {
	case SMALL:
		return 10
	case LARGE:
		return 20
	}
	return 0
}

func main() {
	fmt.Println(SMALL.GetPrice())
}

```

This example builds a TrafficLight enum where each constant carries its own duration, plus a next() method that cycles through them:

**java**

```java
public class Main {
    public static void main(String[] args) {
        TrafficLight current = TrafficLight.RED;

        System.out.println(current + " lasts " + current.getDurationSeconds() + " seconds");
        current = current.next();
        System.out.println("Next: " + current);

        // values() returns every constant, in declaration order
        for (TrafficLight light : TrafficLight.values()) {
            System.out.println(light + " -> " + light.getDurationSeconds() + "s");
        }
    }
}

enum TrafficLight {
    RED(30), YELLOW(5), GREEN(25); // exactly three fixed constants, each with its own duration

    private final int durationSeconds;

    TrafficLight(int durationSeconds) { // enum constructors are implicitly private
        this.durationSeconds = durationSeconds;
    }

    public int getDurationSeconds() {
        return durationSeconds;
    }

    public TrafficLight next() {
        switch (this) {
            case RED: return GREEN;
            case GREEN: return YELLOW;
            case YELLOW: return RED;
            default: throw new IllegalStateException();
        }
    }
}
```

**python**

```python
from enum import Enum


class TrafficLight(Enum):
    RED = 30
    YELLOW = 5
    GREEN = 25  # exactly three fixed constants, each carrying its own duration

    @property
    def duration_seconds(self):
        return self.value

    def next(self):
        order = {
            TrafficLight.RED: TrafficLight.GREEN,
            TrafficLight.GREEN: TrafficLight.YELLOW,
            TrafficLight.YELLOW: TrafficLight.RED,
        }
        return order[self]


if __name__ == "__main__":
    current = TrafficLight.RED

    print(f"{current.name} lasts {current.duration_seconds} seconds")
    current = current.next()
    print(f"Next: {current.name}")

    # iterating an Enum class yields every constant, in declaration order
    for light in TrafficLight:
        print(f"{light.name} -> {light.duration_seconds}s")
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

enum class TrafficLight { RED, YELLOW, GREEN }; // a fixed, type-safe set of constants

// C++ enums don't carry fields directly, duration lives in a lookup function instead
int durationSeconds(TrafficLight light) {
    switch (light) {
        case TrafficLight::RED: return 30;
        case TrafficLight::YELLOW: return 5;
        case TrafficLight::GREEN: return 25;
    }
    return 0;
}

TrafficLight next(TrafficLight light) {
    switch (light) {
        case TrafficLight::RED: return TrafficLight::GREEN;
        case TrafficLight::GREEN: return TrafficLight::YELLOW;
        case TrafficLight::YELLOW: return TrafficLight::RED;
    }
    return TrafficLight::RED;
}

string name(TrafficLight light) {
    switch (light) {
        case TrafficLight::RED: return "RED";
        case TrafficLight::YELLOW: return "YELLOW";
        case TrafficLight::GREEN: return "GREEN";
    }
    return "";
}

int main() {
    TrafficLight current = TrafficLight::RED;

    cout << name(current) << " lasts " << durationSeconds(current) << " seconds" << endl;
    current = next(current);
    cout << "Next: " << name(current) << endl;

    TrafficLight all[] = { TrafficLight::RED, TrafficLight::YELLOW, TrafficLight::GREEN };
    for (TrafficLight light : all) {
        cout << name(light) << " -> " << durationSeconds(light) << "s" << endl;
    }

    return 0;
}
```

**csharp**

```csharp
using System;

public enum TrafficLight
{
    RED,
    YELLOW,
    GREEN
}

public static class TrafficLightExtensions
{
    public static int GetDurationSeconds(this TrafficLight light)
    {
        switch (light)
        {
            case TrafficLight.RED: return 30;
            case TrafficLight.YELLOW: return 5;
            case TrafficLight.GREEN: return 25;
            default: throw new InvalidOperationException();
        }
    }

    public static TrafficLight Next(this TrafficLight light)
    {
        switch (light)
        {
            case TrafficLight.RED: return TrafficLight.GREEN;
            case TrafficLight.GREEN: return TrafficLight.YELLOW;
            case TrafficLight.YELLOW: return TrafficLight.RED;
            default: throw new InvalidOperationException();
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        TrafficLight current = TrafficLight.RED;

        Console.WriteLine(current + " lasts " + current.GetDurationSeconds() + " seconds");
        current = current.Next();
        Console.WriteLine("Next: " + current);

        foreach (TrafficLight light in (TrafficLight[])Enum.GetValues(typeof(TrafficLight)))
        {
            Console.WriteLine(light + " -> " + light.GetDurationSeconds() + "s");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type TrafficLight int

const (
	RED TrafficLight = iota
	YELLOW
	GREEN
)

func Values() []TrafficLight {
	return []TrafficLight{RED, YELLOW, GREEN}
}

func (t TrafficLight) String() string {
	switch t {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

func (t TrafficLight) GetDurationSeconds() int {
	switch t {
	case RED:
		return 30
	case YELLOW:
		return 5
	case GREEN:
		return 25
	}
	return 0
}

func (t TrafficLight) Next() TrafficLight {
	switch t {
	case RED:
		return GREEN
	case GREEN:
		return YELLOW
	case YELLOW:
		return RED
	}
	panic("unknown traffic light")
}

func main() {
	current := RED

	fmt.Println(current.String() + " lasts " + fmt.Sprint(current.GetDurationSeconds()) + " seconds")
	current = current.Next()
	fmt.Println("Next: " + current.String())

	for _, light := range Values() {
		fmt.Println(light.String() + " -> " + fmt.Sprint(light.GetDurationSeconds()) + "s")
	}
}

```

---

## 7. Code Breakdown

- **RED(30), YELLOW(5), GREEN(25);** declares exactly three constants, each passing its own value to the enum’s constructor.
- **TrafficLight(int durationSeconds)** is the enum’s constructor, it runs exactly once per constant, when the enum type is first loaded.
- **next()** is a regular method living on the enum, just like a method on any class, here it defines the RED to GREEN to YELLOW to RED cycle.
- **TrafficLight.values()** returns an array of all three constants in the order they were declared, useful for looping over every possible value.

---

## 8. Dry Run & Behavior

![Starting at RED, moving to the next state, then listing every constant with its duration](../images/enums/1784884691561-716924117.png)

Here is exactly what each step produces:

| Step | Call | Result |
|---|---|---|
| 1 | current = RED, print duration | prints "RED lasts 30 seconds" |
| 2 | current = current.next() | RED.next() returns GREEN, current is now GREEN |
| 3 | loop over values() | prints RED -> 30s, YELLOW -> 5s, GREEN -> 25s, in declared order |

---

## 9. Behind the Scenes (Enums Are Real Classes)

![An enum declaration compiling into a real class with exactly one instance per constant](../images/enums/1784884692971-418325548.png)

In Java, an enum is not a special language trick, the compiler actually turns it into a full class, secretly extending java.lang.Enum. Each declared constant (RED, YELLOW, GREEN) becomes exactly one **singleton instance** of that class, created once, when the enum is first loaded, and reused forever after, this is why you can safely compare enum values with == instead of .equals().

---

## 10. Real-World Use Cases & Industry Examples

![Fixed sets of named options modeled as enums across e-commerce, banking, social and gaming domains](../images/enums/1784884694472-872464897.png)

- **E-commerce:** an OrderStatus enum with PENDING, SHIPPED, DELIVERED, and nothing else valid.
- **Banking:** a TransactionType enum with DEPOSIT, WITHDRAWAL, TRANSFER.
- **Social Media:** a Visibility enum with PUBLIC, FRIENDS, PRIVATE.
- **Gaming:** a Difficulty enum with EASY, MEDIUM, HARD.

The Java standard library itself leans on this feature heavily:

![The TimeUnit enum providing named, fixed constants like SECONDS, MINUTES and HOURS](../images/enums/1784884695964-340890275.png)

**java.util.concurrent.TimeUnit** is a real, richly-featured enum, SECONDS, MINUTES, HOURS, and more, each carrying real conversion logic as methods, exactly the same pattern as the TrafficLight example above, just applied to time units instead of colors.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| The compiler rejects any value outside the declared set, unlike raw ints or strings. | Adding a brand new constant later can require updating every switch statement that handles the enum exhaustively. |
| Enum constants can safely be compared with ==, since each is a genuine singleton. | C++ enums are far more limited than Java’s, they cannot directly carry fields or methods the same way. |
| In Java, an enum can carry its own fields and methods, making it a genuinely rich type, not just a label. | Enums are best for values truly fixed at compile time, they are the wrong tool for options that can change at runtime. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Using raw int or String constants for a fixed option set instead of an enum, losing all compiler-enforced safety.
- Comparing enum values with .equals() out of habit, when == is both safe and idiomatic for enums.
- Forgetting to update every switch statement over an enum when a new constant is added later.
- Assuming C++ enums can carry fields and methods the same rich way Java enums can, they generally cannot without extra wrapper code.

### 12.2 Best Practices

- Reach for an enum any time a value is genuinely one of a small, fixed, known set of options.
- Put behavior that varies per constant directly on the enum itself (like next() above) instead of scattering switch statements everywhere.
- Use values() to iterate safely over every possible constant instead of hardcoding a list elsewhere.
- Let compile-time exhaustiveness checks (where the language supports them) help catch missing cases when a new constant is added.

---

## 13. Key Takeaways & Cheat Sheet

- An enum represents a fixed, closed set of named constants, and the compiler rejects any value outside that set.
- In Java, enum constants are real singleton objects, and can carry their own fields and methods.
- values() lists every constant in declaration order, valueOf(String) converts a matching name back into its constant.
- Enum constants can be compared safely with ==, since only one instance of each ever exists.
- Reach for an enum whenever a value is genuinely one of a small, fixed set of known options.

| Term | One-line meaning |
|---|---|
| Enum constant | One fixed, named value the enum declares |
| Ordinal | Zero-based position in declaration order |
| values() | Returns every constant, in declaration order |
| valueOf(String) | Converts a matching string into its constant |

> **Interview tip**
> 
> If asked "why prefer an enum over int constants," the fastest correct answer is: an enum gives the compiler a fixed, closed set of valid values to enforce, an int constant is just a number, nothing stops an invalid or out-of-range value from being passed in its place.
