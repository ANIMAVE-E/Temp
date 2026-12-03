# Builder

*Master Low Level Design › Creational Design Patterns*

Source: https://algorithmxlr8.io/lld/builder

Have you ever called a constructor with ten parameters… and had no idea what half of them meant?

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new Pizza("Large", "Thin", true, false, true, false, true);
        System.out.println(pizza);
    }
}

class Pizza {
    private String size;
    private String crust;
    private boolean cheese;
    private boolean pepperoni;
    private boolean mushrooms;
    private boolean extraSauce;
    private boolean olives;

    public Pizza(String size, String crust, boolean cheese, boolean pepperoni,
                 boolean mushrooms, boolean extraSauce, boolean olives) {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
        this.olives = olives;
    }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce +
               ", olives=" + olives + "}";
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, size, crust, cheese, pepperoni, mushrooms, extra_sauce, olives):
        self.size = size
        self.crust = crust
        self.cheese = cheese
        self.pepperoni = pepperoni
        self.mushrooms = mushrooms
        self.extra_sauce = extra_sauce
        self.olives = olives

    def __str__(self):
        return (f"Pizza{{size='{self.size}', crust='{self.crust}', "
                f"cheese={str(self.cheese).lower()}, pepperoni={str(self.pepperoni).lower()}, "
                f"mushrooms={str(self.mushrooms).lower()}, extraSauce={str(self.extra_sauce).lower()}, "
                f"olives={str(self.olives).lower()}}}")


def main():
    pizza = Pizza("Large", "Thin", True, False, True, False, True)
    print(pizza)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;
    bool olives;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    Pizza(string size, string crust, bool cheese, bool pepperoni,
          bool mushrooms, bool extraSauce, bool olives)
        : size(size), crust(crust), cheese(cheese), pepperoni(pepperoni),
          mushrooms(mushrooms), extraSauce(extraSauce), olives(olives) {}

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) +
               ", olives=" + b(olives) + "}";
    }
};

int main() {
    Pizza pizza("Large", "Thin", true, false, true, false, true);
    cout << pizza.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
new Pizza("Large", "Thin", true, false, true, false, true);
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza pizza = new Pizza("Large", "Thin", true, false, true, false, true);
        Console.WriteLine(pizza);
    }
}

class Pizza
{
    private string size;
    private string crust;
    private bool cheese;
    private bool pepperoni;
    private bool mushrooms;
    private bool extraSauce;
    private bool olives;

    public Pizza(string size, string crust, bool cheese, bool pepperoni,
                 bool mushrooms, bool extraSauce, bool olives)
    {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
        this.olives = olives;
    }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) +
               ", olives=" + B(olives) + "}";
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
	olives     bool
}

func NewPizza(size, crust string, cheese, pepperoni, mushrooms, extraSauce, olives bool) *Pizza {
	return &Pizza{
		size:       size,
		crust:      crust,
		cheese:     cheese,
		pepperoni:  pepperoni,
		mushrooms:  mushrooms,
		extraSauce: extraSauce,
		olives:     olives,
	}
}

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t, olives=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce, p.olives)
}

func main() {
	pizza := NewPizza("Large", "Thin", true, false, true, false, true)
	fmt.Println(pizza)
}

```

What does `true, false, true` even mean here? Nobody knows.

This is the problem the **Builder Pattern** solves.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245774924-1adcca22.png

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new Pizza.Builder()
            .size("Large")
            .crust("Thin")
            .cheese(true)
            .pepperoni(true)
            .build();
        System.out.println(pizza);
    }
}

class Pizza {
    private final String size;
    private final String crust;
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    public static class Builder {
        private String size;
        private String crust;
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        public Builder size(String size) {
            this.size = size;
            return this;
        }

        public Builder crust(String crust) {
            this.crust = crust;
            return this;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self):
            self._size = None
            self._crust = None
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def size(self, size):
            self._size = size
            return self

        def crust(self, crust):
            self._crust = crust
            return self

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


def main():
    pizza = (Pizza.Builder()
             .size("Large")
             .crust("Thin")
             .cheese(True)
             .pepperoni(True)
             .build())
    print(pizza)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder& size(const string& size) { size_ = size; return *this; }
        Builder& crust(const string& crust) { crust_ = crust; return *this; }
        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

int main() {
    Pizza pizza = Pizza::Builder()
        .size("Large")
        .crust("Thin")
        .cheese(true)
        .pepperoni(true)
        .build();
    cout << pizza.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
new Pizza.Builder()
    .size("Large")
    .crust("Thin")
    .cheese(true)
    .pepperoni(true)
    .build();
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza pizza = new Pizza.Builder()
            .Size("Large")
            .Crust("Thin")
            .Cheese(true)
            .Pepperoni(true)
            .Build();
        Console.WriteLine(pizza);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal string size;
        internal string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder Size(string size)
        {
            this.size = size;
            return this;
        }

        public Builder Crust(string crust)
        {
            this.crust = crust;
            return this;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder() *PizzaBuilder {
	return &PizzaBuilder{}
}

func (b *PizzaBuilder) Size(size string) *PizzaBuilder {
	b.size = size
	return b
}

func (b *PizzaBuilder) Crust(crust string) *PizzaBuilder {
	b.crust = crust
	return b
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

func main() {
	pizza := NewPizzaBuilder().
		Size("Large").
		Crust("Thin").
		Cheese(true).
		Pepperoni(true).
		Build()
	fmt.Println(pizza)
}

```

Clean. Readable. Hard to get wrong.

The **Builder Pattern** is especially useful when objects have many optional fields, when constructors are getting out of hand, or when an object needs to be assembled in a specific order before it is ready to use.

Let's walk through a real example and see exactly how it works.

---

## 1. The Problem: Building a Pizza Order

Imagine you are building a food ordering app. A pizza order can have:

- Size (required)
- Crust type (required)
- Cheese (optional)
- Pepperoni (optional)
- Mushrooms (optional)
- Extra sauce (optional)

#### The Naive Approach: Telescoping Constructors

**javascript**

```javascript
class Pizza {
    private String size;
    private String crust;
    private boolean cheese;
    private boolean pepperoni;
    private boolean mushrooms;
    private boolean extraSauce;

    public Pizza(String size, String crust) {
        this(size, crust, false, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese) {
        this(size, crust, cheese, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese, boolean pepperoni) {
        this(size, crust, cheese, pepperoni, false, false);
    }

    public Pizza(String size, String crust, boolean cheese,
                 boolean pepperoni, boolean mushrooms, boolean extraSauce) {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }
}
```

**python**

```python
class Pizza:
    def __init__(self, size, crust, cheese=False, pepperoni=False, mushrooms=False, extra_sauce=False):
        self.size = size
        self.crust = crust
        self.cheese = cheese
        self.pepperoni = pepperoni
        self.mushrooms = mushrooms
        self.extra_sauce = extra_sauce


def main():
    # What does True, False, True, False even mean?
    p1 = Pizza("Large", "Thin", True, False, True, False)
    print("Pizza created with the confusing telescoping constructor.")


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // What does true, false, true, false even mean?
        Pizza p1 = new Pizza("Large", "Thin", true, false, true, false);
        System.out.println("Pizza created with the confusing telescoping constructor.");
    }
}

class Pizza {
    private String size;
    private String crust;
    private boolean cheese;
    private boolean pepperoni;
    private boolean mushrooms;
    private boolean extraSauce;

    public Pizza(String size, String crust) {
        this(size, crust, false, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese) {
        this(size, crust, cheese, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese, boolean pepperoni) {
        this(size, crust, cheese, pepperoni, false, false);
    }

    public Pizza(String size, String crust, boolean cheese,
                 boolean pepperoni, boolean mushrooms, boolean extraSauce) {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

public:
    Pizza(string size, string crust, bool cheese = false, bool pepperoni = false,
          bool mushrooms = false, bool extraSauce = false)
        : size(size), crust(crust), cheese(cheese), pepperoni(pepperoni),
          mushrooms(mushrooms), extraSauce(extraSauce) {}
};

int main() {
    // What does true, false, true, false even mean?
    Pizza p1("Large", "Thin", true, false, true, false);
    cout << "Pizza created with the confusing telescoping constructor." << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza p1 = new Pizza("Large", "Thin", true, false, true, false);
        Console.WriteLine("Pizza created with the confusing telescoping constructor.");
    }
}

class Pizza
{
    private string size;
    private string crust;
    private bool cheese;
    private bool pepperoni;
    private bool mushrooms;
    private bool extraSauce;

    public Pizza(string size, string crust)
        : this(size, crust, false, false, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese)
        : this(size, crust, cheese, false, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese, bool pepperoni)
        : this(size, crust, cheese, pepperoni, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese,
                 bool pepperoni, bool mushrooms, bool extraSauce)
    {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizza(size, crust string) *Pizza {
	return NewPizzaWithAll(size, crust, false, false, false, false)
}

func NewPizzaWithCheese(size, crust string, cheese bool) *Pizza {
	return NewPizzaWithAll(size, crust, cheese, false, false, false)
}

func NewPizzaWithPepperoni(size, crust string, cheese, pepperoni bool) *Pizza {
	return NewPizzaWithAll(size, crust, cheese, pepperoni, false, false)
}

func NewPizzaWithAll(size, crust string, cheese, pepperoni, mushrooms, extraSauce bool) *Pizza {
	return &Pizza{
		size:       size,
		crust:      crust,
		cheese:     cheese,
		pepperoni:  pepperoni,
		mushrooms:  mushrooms,
		extraSauce: extraSauce,
	}
}

func main() {
	p1 := NewPizzaWithAll("Large", "Thin", true, false, true, false)
	_ = p1
	fmt.Println("Pizza created with the confusing telescoping constructor.")
}

```

Using it looks like this:

**java**

```java
public class Main {
    public static void main(String[] args) {
        // What does true, false, true, false even mean?
        Pizza p1 = new Pizza("Large", "Thin", true, false, true, false);

        // Want mushrooms but not cheese? Still forced to pass false for cheese
        Pizza p2 = new Pizza("Medium", "Thick", false, false, true, false);

        System.out.println(p1);
        System.out.println(p2);
    }
}

class Pizza {
    private String size;
    private String crust;
    private boolean cheese;
    private boolean pepperoni;
    private boolean mushrooms;
    private boolean extraSauce;

    public Pizza(String size, String crust) {
        this(size, crust, false, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese) {
        this(size, crust, cheese, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese, boolean pepperoni) {
        this(size, crust, cheese, pepperoni, false, false);
    }

    public Pizza(String size, String crust, boolean cheese,
                 boolean pepperoni, boolean mushrooms, boolean extraSauce) {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, size, crust, cheese=False, pepperoni=False, mushrooms=False, extra_sauce=False):
        self.size = size
        self.crust = crust
        self.cheese = cheese
        self.pepperoni = pepperoni
        self.mushrooms = mushrooms
        self.extra_sauce = extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self.size}', crust='{self.crust}', "
                f"cheese={str(self.cheese).lower()}, pepperoni={str(self.pepperoni).lower()}, "
                f"mushrooms={str(self.mushrooms).lower()}, extraSauce={str(self.extra_sauce).lower()}}}")


def main():
    # What does True, False, True, False even mean?
    p1 = Pizza("Large", "Thin", True, False, True, False)

    # Want mushrooms but not cheese? Still forced to pass False for cheese
    p2 = Pizza("Medium", "Thick", False, False, True, False)

    print(p1)
    print(p2)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    Pizza(string size, string crust, bool cheese = false, bool pepperoni = false,
          bool mushrooms = false, bool extraSauce = false)
        : size(size), crust(crust), cheese(cheese), pepperoni(pepperoni),
          mushrooms(mushrooms), extraSauce(extraSauce) {}

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }
};

int main() {
    // What does true, false, true, false even mean?
    Pizza p1("Large", "Thin", true, false, true, false);

    // Want mushrooms but not cheese? Still forced to pass false for cheese
    Pizza p2("Medium", "Thick", false, false, true, false);

    cout << p1.toString() << endl;
    cout << p2.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
// What does true, false, true, false even mean?
Pizza p1 = new Pizza("Large", "Thin", true, false, true, false);

// Want mushrooms but not cheese? Still forced to pass false for cheese
Pizza p2 = new Pizza("Medium", "Thick", false, false, true, false);
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza p1 = new Pizza("Large", "Thin", true, false, true, false);

        Pizza p2 = new Pizza("Medium", "Thick", false, false, true, false);

        Console.WriteLine(p1);
        Console.WriteLine(p2);
    }
}

class Pizza
{
    private string size;
    private string crust;
    private bool cheese;
    private bool pepperoni;
    private bool mushrooms;
    private bool extraSauce;

    public Pizza(string size, string crust)
        : this(size, crust, false, false, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese)
        : this(size, crust, cheese, false, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese, bool pepperoni)
        : this(size, crust, cheese, pepperoni, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese,
                 bool pepperoni, bool mushrooms, bool extraSauce)
    {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizza(size, crust string, cheese, pepperoni, mushrooms, extraSauce bool) *Pizza {
	return &Pizza{
		size:       size,
		crust:      crust,
		cheese:     cheese,
		pepperoni:  pepperoni,
		mushrooms:  mushrooms,
		extraSauce: extraSauce,
	}
}

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

func main() {
	p1 := NewPizza("Large", "Thin", true, false, true, false)

	p2 := NewPizza("Medium", "Thick", false, false, true, false)

	fmt.Println(p1)
	fmt.Println(p2)
}

```

#### What's Wrong With This?

**1. Impossible to Read** `true, false, true, false` means nothing without reading the constructor signature. Every caller has to go back and count parameters.

**2. Easy to Make Mistakes** Swap two booleans and you silently get the wrong pizza. No error. No warning. Just a wrong order.

**3. Inflexible** Want extra sauce but nothing else? You still have to pass `false` for every field before it. The order is fixed and non-negotiable.

**4. Hard to Grow** Add a new topping like `jalapeños` and every single constructor needs updating. Every existing caller might break.

This is exactly the problem the **Builder Pattern** was designed to fix.

---

## 2. What is the Builder Pattern?

The Builder Pattern separates the construction of a complex object from its representation letting you build the same type of object in many different configurations, cleanly and safely.

Two ideas define it:

**1. Step-by-step construction** instead of passing everything to a constructor at once, you set each field through individual method calls. You only call the methods for the fields you actually need.

**2. Fluent interface** each method returns the builder itself, so you can chain calls into one clean, readable expression that ends with `build()`.

---

#### Before: Telescoping Constructor

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new Pizza("Large", "Thin", true, false, true, false);
        System.out.println(pizza);
    }
}

class Pizza {
    private String size;
    private String crust;
    private boolean cheese;
    private boolean pepperoni;
    private boolean mushrooms;
    private boolean extraSauce;

    public Pizza(String size, String crust) {
        this(size, crust, false, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese) {
        this(size, crust, cheese, false, false, false);
    }

    public Pizza(String size, String crust, boolean cheese, boolean pepperoni) {
        this(size, crust, cheese, pepperoni, false, false);
    }

    public Pizza(String size, String crust, boolean cheese,
                 boolean pepperoni, boolean mushrooms, boolean extraSauce) {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, size, crust, cheese=False, pepperoni=False, mushrooms=False, extra_sauce=False):
        self.size = size
        self.crust = crust
        self.cheese = cheese
        self.pepperoni = pepperoni
        self.mushrooms = mushrooms
        self.extra_sauce = extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self.size}', crust='{self.crust}', "
                f"cheese={str(self.cheese).lower()}, pepperoni={str(self.pepperoni).lower()}, "
                f"mushrooms={str(self.mushrooms).lower()}, extraSauce={str(self.extra_sauce).lower()}}}")


def main():
    pizza = Pizza("Large", "Thin", True, False, True, False)
    print(pizza)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    Pizza(string size, string crust, bool cheese = false, bool pepperoni = false,
          bool mushrooms = false, bool extraSauce = false)
        : size(size), crust(crust), cheese(cheese), pepperoni(pepperoni),
          mushrooms(mushrooms), extraSauce(extraSauce) {}

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }
};

int main() {
    Pizza pizza("Large", "Thin", true, false, true, false);
    cout << pizza.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
Pizza pizza = new Pizza("Large", "Thin", true, false, true, false);
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza pizza = new Pizza("Large", "Thin", true, false, true, false);
        Console.WriteLine(pizza);
    }
}

class Pizza
{
    private string size;
    private string crust;
    private bool cheese;
    private bool pepperoni;
    private bool mushrooms;
    private bool extraSauce;

    public Pizza(string size, string crust)
        : this(size, crust, false, false, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese)
        : this(size, crust, cheese, false, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese, bool pepperoni)
        : this(size, crust, cheese, pepperoni, false, false)
    {
    }

    public Pizza(string size, string crust, bool cheese,
                 bool pepperoni, bool mushrooms, bool extraSauce)
    {
        this.size = size;
        this.crust = crust;
        this.cheese = cheese;
        this.pepperoni = pepperoni;
        this.mushrooms = mushrooms;
        this.extraSauce = extraSauce;
    }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizza(size, crust string, cheese, pepperoni, mushrooms, extraSauce bool) *Pizza {
	return &Pizza{
		size:       size,
		crust:      crust,
		cheese:     cheese,
		pepperoni:  pepperoni,
		mushrooms:  mushrooms,
		extraSauce: extraSauce,
	}
}

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

func main() {
	pizza := NewPizza("Large", "Thin", true, false, true, false)
	fmt.Println(pizza)
}

```

#### After: Builder Pattern

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new Pizza.Builder("Large", "Thin")
            .cheese(true)
            .mushrooms(true)
            .build();
        System.out.println(pizza);
    }
}

class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def get_size(self):
        return self._size

    def get_crust(self):
        return self._crust

    def has_cheese(self):
        return self._cheese

    def has_pepperoni(self):
        return self._pepperoni

    def has_mushrooms(self):
        return self._mushrooms

    def has_extra_sauce(self):
        return self._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self, size, crust):
            self._size = size
            self._crust = crust
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


def main():
    pizza = (Pizza.Builder("Large", "Thin")
             .cheese(True)
             .mushrooms(True)
             .build())
    print(pizza)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder(const string& size, const string& crust) : size_(size), crust_(crust) {}

        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string getSize() const { return size; }
    string getCrust() const { return crust; }
    bool hasCheese() const { return cheese; }
    bool hasPepperoni() const { return pepperoni; }
    bool hasMushrooms() const { return mushrooms; }
    bool hasExtraSauce() const { return extraSauce; }

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

int main() {
    Pizza pizza = Pizza::Builder("Large", "Thin")
        .cheese(true)
        .mushrooms(true)
        .build();
    cout << pizza.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
Pizza pizza = new Pizza.Builder("Large", "Thin")
    .cheese(true)
    .mushrooms(true)
    .build();
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza pizza = new Pizza.Builder("Large", "Thin")
            .Cheese(true)
            .Mushrooms(true)
            .Build();
        Console.WriteLine(pizza);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    public string GetSize() { return size; }
    public string GetCrust() { return crust; }
    public bool HasCheese() { return cheese; }
    public bool HasPepperoni() { return pepperoni; }
    public bool HasMushrooms() { return mushrooms; }
    public bool HasExtraSauce() { return extraSauce; }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal readonly string size;
        internal readonly string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder(string size, string crust)
        {
            this.size = size;
            this.crust = crust;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) Size() string        { return p.size }
func (p *Pizza) Crust() string       { return p.crust }
func (p *Pizza) HasCheese() bool     { return p.cheese }
func (p *Pizza) HasPepperoni() bool  { return p.pepperoni }
func (p *Pizza) HasMushrooms() bool  { return p.mushrooms }
func (p *Pizza) HasExtraSauce() bool { return p.extraSauce }

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder(size, crust string) *PizzaBuilder {
	return &PizzaBuilder{size: size, crust: crust}
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

func main() {
	pizza := NewPizzaBuilder("Large", "Thin").
		Cheese(true).
		Mushrooms(true).
		Build()
	fmt.Println(pizza)
}

```

Instantly clear. Only the fields you need nothing else.

![image.png](../images/builder/1778245775060-f4b6f860.png)

The Builder Pattern involves four participants:

**Client** initiates the building process. Either works directly with the builder through fluent chaining, or delegates to a Director for standard configurations.

**Director (Optional)** knows the steps to build common configurations like a Margherita or BBQ Chicken pizza. Calls builder methods in the right order so the client doesn't have to.

**Builder** exposes methods to configure the product step by step. Each method returns the builder itself to enable fluent chaining.

**ConcreteBuilder** implements the builder, stores intermediate state, and implements `build()` to validate inputs and produce the final object.

**Product** the final object being constructed. Often immutable with a private constructor that accepts the builder.

---

## 3. How It Works

The Builder workflow follows a simple four-step process:

![image.png](../images/builder/1778245775349-f52c1b66.png)

**Step 1: Create the Builder** The client creates a Builder and passes any required fields like size and crust to its constructor.

**Step 2: Configure Optional Fields** The client calls methods on the Builder for each optional field it needs. Every method returns the Builder itself enabling clean chaining. The order of calls does not matter.

**Step 3: Build the Product** The client calls `build()`. The Builder validates all fields and passes itself to the Pizza's private constructor, which copies the configured state into immutable fields.

**Step 4: Use the Product** The client receives a fully constructed, immutable Pizza. The Builder can be discarded or reused to create a different configuration.

---

## 4. Implementing Builder

Let's implement the Builder Pattern for our Pizza example. We create the Product class with a private constructor and a static nested Builder class.

#### 1. Create the Product (Pizza) and Builder

We start by creating the `Pizza` class the product we want to build. Required fields go into the Builder's constructor. Optional fields have sensible defaults. The Pizza constructor is private, forcing clients to use the Builder.

**javascript**

```javascript
class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}
```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def get_size(self):
        return self._size

    def get_crust(self):
        return self._crust

    def has_cheese(self):
        return self._cheese

    def has_pepperoni(self):
        return self._pepperoni

    def has_mushrooms(self):
        return self._mushrooms

    def has_extra_sauce(self):
        return self._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self, size, crust):
            self._size = size
            self._crust = crust
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


def main():
    pizza = (Pizza.Builder("Large", "Thin")
             .cheese(True)
             .mushrooms(True)
             .build())
    print(pizza)


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new Pizza.Builder("Large", "Thin")
            .cheese(true)
            .mushrooms(true)
            .build();
        System.out.println(pizza);
    }
}

class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder(const string& size, const string& crust) : size_(size), crust_(crust) {}

        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string getSize() const { return size; }
    string getCrust() const { return crust; }
    bool hasCheese() const { return cheese; }
    bool hasPepperoni() const { return pepperoni; }
    bool hasMushrooms() const { return mushrooms; }
    bool hasExtraSauce() const { return extraSauce; }

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

int main() {
    Pizza pizza = Pizza::Builder("Large", "Thin")
        .cheese(true)
        .mushrooms(true)
        .build();
    cout << pizza.toString() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza pizza = new Pizza.Builder("Large", "Thin")
            .Cheese(true)
            .Mushrooms(true)
            .Build();
        Console.WriteLine(pizza);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    public string GetSize() { return size; }
    public string GetCrust() { return crust; }
    public bool HasCheese() { return cheese; }
    public bool HasPepperoni() { return pepperoni; }
    public bool HasMushrooms() { return mushrooms; }
    public bool HasExtraSauce() { return extraSauce; }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal readonly string size;
        internal readonly string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder(string size, string crust)
        {
            this.size = size;
            this.crust = crust;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) Size() string        { return p.size }
func (p *Pizza) Crust() string       { return p.crust }
func (p *Pizza) HasCheese() bool     { return p.cheese }
func (p *Pizza) HasPepperoni() bool  { return p.pepperoni }
func (p *Pizza) HasMushrooms() bool  { return p.mushrooms }
func (p *Pizza) HasExtraSauce() bool { return p.extraSauce }

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder(size, crust string) *PizzaBuilder {
	return &PizzaBuilder{size: size, crust: crust}
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

func main() {
	pizza := NewPizzaBuilder("Large", "Thin").
		Cheese(true).
		Mushrooms(true).
		Build()
	fmt.Println(pizza)
}

```

#### 2. Using the Builder from Client Code

Here is how clients order different types of pizzas:

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        // Plain pizza - just size and crust
        Pizza plain = new Pizza.Builder("Small", "Thin")
                .build();

        // Cheese and pepperoni only
        Pizza classic = new Pizza.Builder("Large", "Thick")
                .cheese(true)
                .pepperoni(true)
                .build();

        // Fully loaded pizza
        Pizza loaded = new Pizza.Builder("Large", "Stuffed")
                .cheese(true)
                .pepperoni(true)
                .mushrooms(true)
                .extraSauce(true)
                .build();

        System.out.println(plain);
        System.out.println(classic);
        System.out.println(loaded);
    }
}
```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def get_size(self):
        return self._size

    def get_crust(self):
        return self._crust

    def has_cheese(self):
        return self._cheese

    def has_pepperoni(self):
        return self._pepperoni

    def has_mushrooms(self):
        return self._mushrooms

    def has_extra_sauce(self):
        return self._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self, size, crust):
            self._size = size
            self._crust = crust
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


def main():
    # Plain pizza, just size and crust
    plain = Pizza.Builder("Small", "Thin").build()

    # Cheese and pepperoni only
    classic = (Pizza.Builder("Large", "Thick")
               .cheese(True)
               .pepperoni(True)
               .build())

    # Fully loaded pizza
    loaded = (Pizza.Builder("Large", "Stuffed")
              .cheese(True)
              .pepperoni(True)
              .mushrooms(True)
              .extra_sauce(True)
              .build())

    print(plain)
    print(classic)
    print(loaded)


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Plain pizza - just size and crust
        Pizza plain = new Pizza.Builder("Small", "Thin")
                .build();

        // Cheese and pepperoni only
        Pizza classic = new Pizza.Builder("Large", "Thick")
                .cheese(true)
                .pepperoni(true)
                .build();

        // Fully loaded pizza
        Pizza loaded = new Pizza.Builder("Large", "Stuffed")
                .cheese(true)
                .pepperoni(true)
                .mushrooms(true)
                .extraSauce(true)
                .build();

        System.out.println(plain);
        System.out.println(classic);
        System.out.println(loaded);
    }
}

class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder(const string& size, const string& crust) : size_(size), crust_(crust) {}

        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string getSize() const { return size; }
    string getCrust() const { return crust; }
    bool hasCheese() const { return cheese; }
    bool hasPepperoni() const { return pepperoni; }
    bool hasMushrooms() const { return mushrooms; }
    bool hasExtraSauce() const { return extraSauce; }

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

int main() {
    // Plain pizza, just size and crust
    Pizza plain = Pizza::Builder("Small", "Thin")
        .build();

    // Cheese and pepperoni only
    Pizza classic = Pizza::Builder("Large", "Thick")
        .cheese(true)
        .pepperoni(true)
        .build();

    // Fully loaded pizza
    Pizza loaded = Pizza::Builder("Large", "Stuffed")
        .cheese(true)
        .pepperoni(true)
        .mushrooms(true)
        .extraSauce(true)
        .build();

    cout << plain.toString() << endl;
    cout << classic.toString() << endl;
    cout << loaded.toString() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza plain = new Pizza.Builder("Small", "Thin")
            .Build();

        Pizza classic = new Pizza.Builder("Large", "Thick")
            .Cheese(true)
            .Pepperoni(true)
            .Build();

        Pizza loaded = new Pizza.Builder("Large", "Stuffed")
            .Cheese(true)
            .Pepperoni(true)
            .Mushrooms(true)
            .ExtraSauce(true)
            .Build();

        Console.WriteLine(plain);
        Console.WriteLine(classic);
        Console.WriteLine(loaded);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    public string GetSize() { return size; }
    public string GetCrust() { return crust; }
    public bool HasCheese() { return cheese; }
    public bool HasPepperoni() { return pepperoni; }
    public bool HasMushrooms() { return mushrooms; }
    public bool HasExtraSauce() { return extraSauce; }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal readonly string size;
        internal readonly string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder(string size, string crust)
        {
            this.size = size;
            this.crust = crust;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) Size() string        { return p.size }
func (p *Pizza) Crust() string       { return p.crust }
func (p *Pizza) HasCheese() bool     { return p.cheese }
func (p *Pizza) HasPepperoni() bool  { return p.pepperoni }
func (p *Pizza) HasMushrooms() bool  { return p.mushrooms }
func (p *Pizza) HasExtraSauce() bool { return p.extraSauce }

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder(size, crust string) *PizzaBuilder {
	return &PizzaBuilder{size: size, crust: crust}
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

func main() {
	plain := NewPizzaBuilder("Small", "Thin").
		Build()

	classic := NewPizzaBuilder("Large", "Thick").
		Cheese(true).
		Pepperoni(true).
		Build()

	loaded := NewPizzaBuilder("Large", "Stuffed").
		Cheese(true).
		Pepperoni(true).
		Mushrooms(true).
		ExtraSauce(true).
		Build()

	fmt.Println(plain)
	fmt.Println(classic)
	fmt.Println(loaded)
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Plain pizza - just size and crust
        Pizza plain = new Pizza.Builder("Small", "Thin")
                .build();

        // Cheese and pepperoni only
        Pizza classic = new Pizza.Builder("Large", "Thick")
                .cheese(true)
                .pepperoni(true)
                .build();

        // Fully loaded pizza
        Pizza loaded = new Pizza.Builder("Large", "Stuffed")
                .cheese(true)
                .pepperoni(true)
                .mushrooms(true)
                .extraSauce(true)
                .build();

        System.out.println(plain);
        System.out.println(classic);
        System.out.println(loaded);
    }
}

class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def get_size(self):
        return self._size

    def get_crust(self):
        return self._crust

    def has_cheese(self):
        return self._cheese

    def has_pepperoni(self):
        return self._pepperoni

    def has_mushrooms(self):
        return self._mushrooms

    def has_extra_sauce(self):
        return self._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self, size, crust):
            self._size = size
            self._crust = crust
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


def main():
    # Plain pizza, just size and crust
    plain = Pizza.Builder("Small", "Thin").build()

    # Cheese and pepperoni only
    classic = (Pizza.Builder("Large", "Thick")
               .cheese(True)
               .pepperoni(True)
               .build())

    # Fully loaded pizza
    loaded = (Pizza.Builder("Large", "Stuffed")
              .cheese(True)
              .pepperoni(True)
              .mushrooms(True)
              .extra_sauce(True)
              .build())

    print(plain)
    print(classic)
    print(loaded)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder(const string& size, const string& crust) : size_(size), crust_(crust) {}

        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string getSize() const { return size; }
    string getCrust() const { return crust; }
    bool hasCheese() const { return cheese; }
    bool hasPepperoni() const { return pepperoni; }
    bool hasMushrooms() const { return mushrooms; }
    bool hasExtraSauce() const { return extraSauce; }

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

int main() {
    // Plain pizza, just size and crust
    Pizza plain = Pizza::Builder("Small", "Thin")
        .build();

    // Cheese and pepperoni only
    Pizza classic = Pizza::Builder("Large", "Thick")
        .cheese(true)
        .pepperoni(true)
        .build();

    // Fully loaded pizza
    Pizza loaded = Pizza::Builder("Large", "Stuffed")
        .cheese(true)
        .pepperoni(true)
        .mushrooms(true)
        .extraSauce(true)
        .build();

    cout << plain.toString() << endl;
    cout << classic.toString() << endl;
    cout << loaded.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
Pizza{size='Small', crust='Thin', cheese=false, pepperoni=false, mushrooms=false, extraSauce=false}
Pizza{size='Large', crust='Thick', cheese=true, pepperoni=true, mushrooms=false, extraSauce=false}
Pizza{size='Large', crust='Stuffed', cheese=true, pepperoni=true, mushrooms=true, extraSauce=true}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Pizza plain = new Pizza.Builder("Small", "Thin")
            .Build();

        Pizza classic = new Pizza.Builder("Large", "Thick")
            .Cheese(true)
            .Pepperoni(true)
            .Build();

        Pizza loaded = new Pizza.Builder("Large", "Stuffed")
            .Cheese(true)
            .Pepperoni(true)
            .Mushrooms(true)
            .ExtraSauce(true)
            .Build();

        Console.WriteLine(plain);
        Console.WriteLine(classic);
        Console.WriteLine(loaded);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    public string GetSize() { return size; }
    public string GetCrust() { return crust; }
    public bool HasCheese() { return cheese; }
    public bool HasPepperoni() { return pepperoni; }
    public bool HasMushrooms() { return mushrooms; }
    public bool HasExtraSauce() { return extraSauce; }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal readonly string size;
        internal readonly string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder(string size, string crust)
        {
            this.size = size;
            this.crust = crust;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) Size() string        { return p.size }
func (p *Pizza) Crust() string       { return p.crust }
func (p *Pizza) HasCheese() bool     { return p.cheese }
func (p *Pizza) HasPepperoni() bool  { return p.pepperoni }
func (p *Pizza) HasMushrooms() bool  { return p.mushrooms }
func (p *Pizza) HasExtraSauce() bool { return p.extraSauce }

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder(size, crust string) *PizzaBuilder {
	return &PizzaBuilder{size: size, crust: crust}
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

func main() {
	plain := NewPizzaBuilder("Small", "Thin").
		Build()

	classic := NewPizzaBuilder("Large", "Thick").
		Cheese(true).
		Pepperoni(true).
		Build()

	loaded := NewPizzaBuilder("Large", "Stuffed").
		Cheese(true).
		Pepperoni(true).
		Mushrooms(true).
		ExtraSauce(true).
		Build()

	fmt.Println(plain)
	fmt.Println(classic)
	fmt.Println(loaded)
}

```

Compare this to the telescoping constructor version. Every field is named. No confusing`true, false, true, false`. No positional guessing. You set only what you need in any order you want.

#### What We Achieved

- **No telescoping constructors.** Each field is set by name through a dedicated method no null arguments, no positional confusion.
- **Readable and self-documenting.** The chain of method calls reads like a natural description of the pizza being ordered.
- **Immutable product.** Once built, the `Pizza` cannot be modified. Safe to share across threads.
- **Easy to extend.** Adding a new topping means adding one method to the Builder. No existing code breaks.
- **Flexible ordering.** Call builder methods in any order. No positional coupling whatsoever.

---

## 5. The Director Pattern

So far, the client has been calling builder methods directly. But what happens when multiple parts of your app need to order the same type of pizza?

For example, every Monday special needs the same toppings, size, and crust. Duplicating that configuration across 20 order points is a maintenance problem waiting to happen.

The Director solves this by encapsulating common construction sequences into named methods. Instead of every client knowing how to configure a builder, the Director provides pre-built recipes.

![image.png](../images/builder/1778245775541-c82ddae7.png)

#### Director Implementation

**javascript**

```javascript
class PizzaDirector {

    public Pizza buildMargherita() {
        return new Pizza.Builder("Medium", "Thin")
                .cheese(true)
                .extraSauce(true)
                .build();
    }

    public Pizza buildBBQChicken() {
        return new Pizza.Builder("Large", "Thick")
                .cheese(true)
                .pepperoni(true)
                .extraSauce(true)
                .build();
    }

    public Pizza buildVeggieSpecial() {
        return new Pizza.Builder("Medium", "Thin")
                .cheese(true)
                .mushrooms(true)
                .extraSauce(true)
                .build();
    }
}

// Usage
public class Main {
    public static void main(String[] args) {
        PizzaDirector director = new PizzaDirector();

        Pizza margherita = director.buildMargherita();
        Pizza bbq = director.buildBBQChicken();
        Pizza veggie = director.buildVeggieSpecial();

        System.out.println(margherita);
        System.out.println(bbq);
        System.out.println(veggie);
    }
}
```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def get_size(self):
        return self._size

    def get_crust(self):
        return self._crust

    def has_cheese(self):
        return self._cheese

    def has_pepperoni(self):
        return self._pepperoni

    def has_mushrooms(self):
        return self._mushrooms

    def has_extra_sauce(self):
        return self._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self, size, crust):
            self._size = size
            self._crust = crust
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


class PizzaDirector:
    def build_margherita(self):
        return (Pizza.Builder("Medium", "Thin")
                .cheese(True)
                .extra_sauce(True)
                .build())

    def build_bbq_chicken(self):
        return (Pizza.Builder("Large", "Thick")
                .cheese(True)
                .pepperoni(True)
                .extra_sauce(True)
                .build())

    def build_veggie_special(self):
        return (Pizza.Builder("Medium", "Thin")
                .cheese(True)
                .mushrooms(True)
                .extra_sauce(True)
                .build())


# Usage
def main():
    director = PizzaDirector()

    margherita = director.build_margherita()
    bbq = director.build_bbq_chicken()
    veggie = director.build_veggie_special()

    print(margherita)
    print(bbq)
    print(veggie)


if __name__ == "__main__":
    main()

```

**java**

```java
// Usage
public class Main {
    public static void main(String[] args) {
        PizzaDirector director = new PizzaDirector();

        Pizza margherita = director.buildMargherita();
        Pizza bbq = director.buildBBQChicken();
        Pizza veggie = director.buildVeggieSpecial();

        System.out.println(margherita);
        System.out.println(bbq);
        System.out.println(veggie);
    }
}

class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

class PizzaDirector {

    public Pizza buildMargherita() {
        return new Pizza.Builder("Medium", "Thin")
                .cheese(true)
                .extraSauce(true)
                .build();
    }

    public Pizza buildBBQChicken() {
        return new Pizza.Builder("Large", "Thick")
                .cheese(true)
                .pepperoni(true)
                .extraSauce(true)
                .build();
    }

    public Pizza buildVeggieSpecial() {
        return new Pizza.Builder("Medium", "Thin")
                .cheese(true)
                .mushrooms(true)
                .extraSauce(true)
                .build();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder(const string& size, const string& crust) : size_(size), crust_(crust) {}

        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string getSize() const { return size; }
    string getCrust() const { return crust; }
    bool hasCheese() const { return cheese; }
    bool hasPepperoni() const { return pepperoni; }
    bool hasMushrooms() const { return mushrooms; }
    bool hasExtraSauce() const { return extraSauce; }

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

class PizzaDirector {
public:
    Pizza buildMargherita() {
        return Pizza::Builder("Medium", "Thin")
            .cheese(true)
            .extraSauce(true)
            .build();
    }

    Pizza buildBBQChicken() {
        return Pizza::Builder("Large", "Thick")
            .cheese(true)
            .pepperoni(true)
            .extraSauce(true)
            .build();
    }

    Pizza buildVeggieSpecial() {
        return Pizza::Builder("Medium", "Thin")
            .cheese(true)
            .mushrooms(true)
            .extraSauce(true)
            .build();
    }
};

// Usage
int main() {
    PizzaDirector director;

    Pizza margherita = director.buildMargherita();
    Pizza bbq = director.buildBBQChicken();
    Pizza veggie = director.buildVeggieSpecial();

    cout << margherita.toString() << endl;
    cout << bbq.toString() << endl;
    cout << veggie.toString() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        PizzaDirector director = new PizzaDirector();

        Pizza margherita = director.BuildMargherita();
        Pizza bbq = director.BuildBBQChicken();
        Pizza veggie = director.BuildVeggieSpecial();

        Console.WriteLine(margherita);
        Console.WriteLine(bbq);
        Console.WriteLine(veggie);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    public string GetSize() { return size; }
    public string GetCrust() { return crust; }
    public bool HasCheese() { return cheese; }
    public bool HasPepperoni() { return pepperoni; }
    public bool HasMushrooms() { return mushrooms; }
    public bool HasExtraSauce() { return extraSauce; }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal readonly string size;
        internal readonly string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder(string size, string crust)
        {
            this.size = size;
            this.crust = crust;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

class PizzaDirector
{
    public Pizza BuildMargherita()
    {
        return new Pizza.Builder("Medium", "Thin")
            .Cheese(true)
            .ExtraSauce(true)
            .Build();
    }

    public Pizza BuildBBQChicken()
    {
        return new Pizza.Builder("Large", "Thick")
            .Cheese(true)
            .Pepperoni(true)
            .ExtraSauce(true)
            .Build();
    }

    public Pizza BuildVeggieSpecial()
    {
        return new Pizza.Builder("Medium", "Thin")
            .Cheese(true)
            .Mushrooms(true)
            .ExtraSauce(true)
            .Build();
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) Size() string        { return p.size }
func (p *Pizza) Crust() string       { return p.crust }
func (p *Pizza) HasCheese() bool     { return p.cheese }
func (p *Pizza) HasPepperoni() bool  { return p.pepperoni }
func (p *Pizza) HasMushrooms() bool  { return p.mushrooms }
func (p *Pizza) HasExtraSauce() bool { return p.extraSauce }

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder(size, crust string) *PizzaBuilder {
	return &PizzaBuilder{size: size, crust: crust}
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

type PizzaDirector struct{}

func (d *PizzaDirector) BuildMargherita() *Pizza {
	return NewPizzaBuilder("Medium", "Thin").
		Cheese(true).
		ExtraSauce(true).
		Build()
}

func (d *PizzaDirector) BuildBBQChicken() *Pizza {
	return NewPizzaBuilder("Large", "Thick").
		Cheese(true).
		Pepperoni(true).
		ExtraSauce(true).
		Build()
}

func (d *PizzaDirector) BuildVeggieSpecial() *Pizza {
	return NewPizzaBuilder("Medium", "Thin").
		Cheese(true).
		Mushrooms(true).
		ExtraSauce(true).
		Build()
}

func main() {
	director := &PizzaDirector{}

	margherita := director.BuildMargherita()
	bbq := director.BuildBBQChicken()
	veggie := director.BuildVeggieSpecial()

	fmt.Println(margherita)
	fmt.Println(bbq)
	fmt.Println(veggie)
}

```

Output:

**java**

```java
// Usage
public class Main {
    public static void main(String[] args) {
        PizzaDirector director = new PizzaDirector();

        Pizza margherita = director.buildMargherita();
        Pizza bbq = director.buildBBQChicken();
        Pizza veggie = director.buildVeggieSpecial();

        System.out.println(margherita);
        System.out.println(bbq);
        System.out.println(veggie);
    }
}

class Pizza {
    // Required
    private final String size;
    private final String crust;

    // Optional
    private final boolean cheese;
    private final boolean pepperoni;
    private final boolean mushrooms;
    private final boolean extraSauce;

    // Private constructor - only the Builder can call this
    private Pizza(Builder builder) {
        this.size = builder.size;
        this.crust = builder.crust;
        this.cheese = builder.cheese;
        this.pepperoni = builder.pepperoni;
        this.mushrooms = builder.mushrooms;
        this.extraSauce = builder.extraSauce;
    }

    public String getSize() { return size; }
    public String getCrust() { return crust; }
    public boolean hasCheese() { return cheese; }
    public boolean hasPepperoni() { return pepperoni; }
    public boolean hasMushrooms() { return mushrooms; }
    public boolean hasExtraSauce() { return extraSauce; }

    @Override
    public String toString() {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + cheese + ", pepperoni=" + pepperoni +
               ", mushrooms=" + mushrooms + ", extraSauce=" + extraSauce + "}";
    }

    // Static nested Builder class
    public static class Builder {
        // Required fields
        private final String size;
        private final String crust;

        // Optional fields with defaults
        private boolean cheese = false;
        private boolean pepperoni = false;
        private boolean mushrooms = false;
        private boolean extraSauce = false;

        // Required fields go in the Builder constructor
        public Builder(String size, String crust) {
            this.size = size;
            this.crust = crust;
        }

        public Builder cheese(boolean cheese) {
            this.cheese = cheese;
            return this;
        }

        public Builder pepperoni(boolean pepperoni) {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder mushrooms(boolean mushrooms) {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder extraSauce(boolean extraSauce) {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza build() {
            return new Pizza(this);
        }
    }
}

class PizzaDirector {

    public Pizza buildMargherita() {
        return new Pizza.Builder("Medium", "Thin")
                .cheese(true)
                .extraSauce(true)
                .build();
    }

    public Pizza buildBBQChicken() {
        return new Pizza.Builder("Large", "Thick")
                .cheese(true)
                .pepperoni(true)
                .extraSauce(true)
                .build();
    }

    public Pizza buildVeggieSpecial() {
        return new Pizza.Builder("Medium", "Thin")
                .cheese(true)
                .mushrooms(true)
                .extraSauce(true)
                .build();
    }
}

```

**python**

```python
class Pizza:
    def __init__(self, builder):
        self._size = builder._size
        self._crust = builder._crust
        self._cheese = builder._cheese
        self._pepperoni = builder._pepperoni
        self._mushrooms = builder._mushrooms
        self._extra_sauce = builder._extra_sauce

    def get_size(self):
        return self._size

    def get_crust(self):
        return self._crust

    def has_cheese(self):
        return self._cheese

    def has_pepperoni(self):
        return self._pepperoni

    def has_mushrooms(self):
        return self._mushrooms

    def has_extra_sauce(self):
        return self._extra_sauce

    def __str__(self):
        return (f"Pizza{{size='{self._size}', crust='{self._crust}', "
                f"cheese={str(self._cheese).lower()}, pepperoni={str(self._pepperoni).lower()}, "
                f"mushrooms={str(self._mushrooms).lower()}, extraSauce={str(self._extra_sauce).lower()}}}")

    class Builder:
        def __init__(self, size, crust):
            self._size = size
            self._crust = crust
            self._cheese = False
            self._pepperoni = False
            self._mushrooms = False
            self._extra_sauce = False

        def cheese(self, cheese):
            self._cheese = cheese
            return self

        def pepperoni(self, pepperoni):
            self._pepperoni = pepperoni
            return self

        def mushrooms(self, mushrooms):
            self._mushrooms = mushrooms
            return self

        def extra_sauce(self, extra_sauce):
            self._extra_sauce = extra_sauce
            return self

        def build(self):
            return Pizza(self)


class PizzaDirector:
    def build_margherita(self):
        return (Pizza.Builder("Medium", "Thin")
                .cheese(True)
                .extra_sauce(True)
                .build())

    def build_bbq_chicken(self):
        return (Pizza.Builder("Large", "Thick")
                .cheese(True)
                .pepperoni(True)
                .extra_sauce(True)
                .build())

    def build_veggie_special(self):
        return (Pizza.Builder("Medium", "Thin")
                .cheese(True)
                .mushrooms(True)
                .extra_sauce(True)
                .build())


# Usage
def main():
    director = PizzaDirector()

    margherita = director.build_margherita()
    bbq = director.build_bbq_chicken()
    veggie = director.build_veggie_special()

    print(margherita)
    print(bbq)
    print(veggie)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pizza {
    string size;
    string crust;
    bool cheese;
    bool pepperoni;
    bool mushrooms;
    bool extraSauce;

    static string b(bool v) { return v ? "true" : "false"; }

public:
    class Builder {
        string size_;
        string crust_;
        bool cheese_ = false;
        bool pepperoni_ = false;
        bool mushrooms_ = false;
        bool extraSauce_ = false;

        friend class Pizza;

    public:
        Builder(const string& size, const string& crust) : size_(size), crust_(crust) {}

        Builder& cheese(bool cheese) { cheese_ = cheese; return *this; }
        Builder& pepperoni(bool pepperoni) { pepperoni_ = pepperoni; return *this; }
        Builder& mushrooms(bool mushrooms) { mushrooms_ = mushrooms; return *this; }
        Builder& extraSauce(bool extraSauce) { extraSauce_ = extraSauce; return *this; }

        Pizza build() const { return Pizza(*this); }
    };

    string getSize() const { return size; }
    string getCrust() const { return crust; }
    bool hasCheese() const { return cheese; }
    bool hasPepperoni() const { return pepperoni; }
    bool hasMushrooms() const { return mushrooms; }
    bool hasExtraSauce() const { return extraSauce; }

    string toString() const {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + b(cheese) + ", pepperoni=" + b(pepperoni) +
               ", mushrooms=" + b(mushrooms) + ", extraSauce=" + b(extraSauce) + "}";
    }

private:
    explicit Pizza(const Builder& builder)
        : size(builder.size_), crust(builder.crust_), cheese(builder.cheese_),
          pepperoni(builder.pepperoni_), mushrooms(builder.mushrooms_),
          extraSauce(builder.extraSauce_) {}
};

class PizzaDirector {
public:
    Pizza buildMargherita() {
        return Pizza::Builder("Medium", "Thin")
            .cheese(true)
            .extraSauce(true)
            .build();
    }

    Pizza buildBBQChicken() {
        return Pizza::Builder("Large", "Thick")
            .cheese(true)
            .pepperoni(true)
            .extraSauce(true)
            .build();
    }

    Pizza buildVeggieSpecial() {
        return Pizza::Builder("Medium", "Thin")
            .cheese(true)
            .mushrooms(true)
            .extraSauce(true)
            .build();
    }
};

// Usage
int main() {
    PizzaDirector director;

    Pizza margherita = director.buildMargherita();
    Pizza bbq = director.buildBBQChicken();
    Pizza veggie = director.buildVeggieSpecial();

    cout << margherita.toString() << endl;
    cout << bbq.toString() << endl;
    cout << veggie.toString() << endl;
    return 0;
}

```

**javascript**

```javascript
Pizza{size='Medium', crust='Thin', cheese=true, pepperoni=false, mushrooms=false, extraSauce=true}
Pizza{size='Large', crust='Thick', cheese=true, pepperoni=true, mushrooms=false, extraSauce=true}
Pizza{size='Medium', crust='Thin', cheese=true, pepperoni=false, mushrooms=true, extraSauce=true}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        PizzaDirector director = new PizzaDirector();

        Pizza margherita = director.BuildMargherita();
        Pizza bbq = director.BuildBBQChicken();
        Pizza veggie = director.BuildVeggieSpecial();

        Console.WriteLine(margherita);
        Console.WriteLine(bbq);
        Console.WriteLine(veggie);
    }
}

class Pizza
{
    private readonly string size;
    private readonly string crust;
    private readonly bool cheese;
    private readonly bool pepperoni;
    private readonly bool mushrooms;
    private readonly bool extraSauce;

    private Pizza(Builder builder)
    {
        size = builder.size;
        crust = builder.crust;
        cheese = builder.cheese;
        pepperoni = builder.pepperoni;
        mushrooms = builder.mushrooms;
        extraSauce = builder.extraSauce;
    }

    public string GetSize() { return size; }
    public string GetCrust() { return crust; }
    public bool HasCheese() { return cheese; }
    public bool HasPepperoni() { return pepperoni; }
    public bool HasMushrooms() { return mushrooms; }
    public bool HasExtraSauce() { return extraSauce; }

    private static string B(bool v)
    {
        return v ? "true" : "false";
    }

    public override string ToString()
    {
        return "Pizza{size='" + size + "', crust='" + crust +
               "', cheese=" + B(cheese) + ", pepperoni=" + B(pepperoni) +
               ", mushrooms=" + B(mushrooms) + ", extraSauce=" + B(extraSauce) + "}";
    }

    public class Builder
    {
        internal readonly string size;
        internal readonly string crust;
        internal bool cheese = false;
        internal bool pepperoni = false;
        internal bool mushrooms = false;
        internal bool extraSauce = false;

        public Builder(string size, string crust)
        {
            this.size = size;
            this.crust = crust;
        }

        public Builder Cheese(bool cheese)
        {
            this.cheese = cheese;
            return this;
        }

        public Builder Pepperoni(bool pepperoni)
        {
            this.pepperoni = pepperoni;
            return this;
        }

        public Builder Mushrooms(bool mushrooms)
        {
            this.mushrooms = mushrooms;
            return this;
        }

        public Builder ExtraSauce(bool extraSauce)
        {
            this.extraSauce = extraSauce;
            return this;
        }

        public Pizza Build()
        {
            return new Pizza(this);
        }
    }
}

class PizzaDirector
{
    public Pizza BuildMargherita()
    {
        return new Pizza.Builder("Medium", "Thin")
            .Cheese(true)
            .ExtraSauce(true)
            .Build();
    }

    public Pizza BuildBBQChicken()
    {
        return new Pizza.Builder("Large", "Thick")
            .Cheese(true)
            .Pepperoni(true)
            .ExtraSauce(true)
            .Build();
    }

    public Pizza BuildVeggieSpecial()
    {
        return new Pizza.Builder("Medium", "Thin")
            .Cheese(true)
            .Mushrooms(true)
            .ExtraSauce(true)
            .Build();
    }
}

```

**go**

```go
package main

import "fmt"

type Pizza struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func newPizza(builder *PizzaBuilder) *Pizza {
	return &Pizza{
		size:       builder.size,
		crust:      builder.crust,
		cheese:     builder.cheese,
		pepperoni:  builder.pepperoni,
		mushrooms:  builder.mushrooms,
		extraSauce: builder.extraSauce,
	}
}

func (p *Pizza) Size() string        { return p.size }
func (p *Pizza) Crust() string       { return p.crust }
func (p *Pizza) HasCheese() bool     { return p.cheese }
func (p *Pizza) HasPepperoni() bool  { return p.pepperoni }
func (p *Pizza) HasMushrooms() bool  { return p.mushrooms }
func (p *Pizza) HasExtraSauce() bool { return p.extraSauce }

func (p *Pizza) String() string {
	return fmt.Sprintf("Pizza{size='%s', crust='%s', cheese=%t, pepperoni=%t, mushrooms=%t, extraSauce=%t}",
		p.size, p.crust, p.cheese, p.pepperoni, p.mushrooms, p.extraSauce)
}

type PizzaBuilder struct {
	size       string
	crust      string
	cheese     bool
	pepperoni  bool
	mushrooms  bool
	extraSauce bool
}

func NewPizzaBuilder(size, crust string) *PizzaBuilder {
	return &PizzaBuilder{size: size, crust: crust}
}

func (b *PizzaBuilder) Cheese(cheese bool) *PizzaBuilder {
	b.cheese = cheese
	return b
}

func (b *PizzaBuilder) Pepperoni(pepperoni bool) *PizzaBuilder {
	b.pepperoni = pepperoni
	return b
}

func (b *PizzaBuilder) Mushrooms(mushrooms bool) *PizzaBuilder {
	b.mushrooms = mushrooms
	return b
}

func (b *PizzaBuilder) ExtraSauce(extraSauce bool) *PizzaBuilder {
	b.extraSauce = extraSauce
	return b
}

func (b *PizzaBuilder) Build() *Pizza {
	return newPizza(b)
}

type PizzaDirector struct{}

func (d *PizzaDirector) BuildMargherita() *Pizza {
	return NewPizzaBuilder("Medium", "Thin").
		Cheese(true).
		ExtraSauce(true).
		Build()
}

func (d *PizzaDirector) BuildBBQChicken() *Pizza {
	return NewPizzaBuilder("Large", "Thick").
		Cheese(true).
		Pepperoni(true).
		ExtraSauce(true).
		Build()
}

func (d *PizzaDirector) BuildVeggieSpecial() *Pizza {
	return NewPizzaBuilder("Medium", "Thin").
		Cheese(true).
		Mushrooms(true).
		ExtraSauce(true).
		Build()
}

func main() {
	director := &PizzaDirector{}

	margherita := director.BuildMargherita()
	bbq := director.BuildBBQChicken()
	veggie := director.BuildVeggieSpecial()

	fmt.Println(margherita)
	fmt.Println(bbq)
	fmt.Println(veggie)
}

```

#### When to Use a Director

The Director is optional and in many codebases you will not need one. Here is when each approach makes sense:

![592367AC-F8D3-402E-B288-AE66C9E07E78_1_201_a.jpeg](../images/builder/1778245775812-80c45841.jpg)

hink of the Director as a menu of pre-built recipes. If you find yourself copying the same builder chain in three places, that is a signal to introduce a Director.

---

## 6. Practical Example: Email Builder

A real-world email builder that constructs email messages step by step. This is a common pattern in email libraries and notification systems.

**javascript**

```javascript
import java.util.ArrayList;
import java.util.List;

class Email {
    private final String from;
    private final List<String> to;
    private final List<String> cc;
    private final String subject;
    private final String body;
    private final boolean isHtml;
    private final String replyTo;

    private Email(Builder builder) {
        this.from = builder.from;
        this.to = List.copyOf(builder.to);
        this.cc = List.copyOf(builder.cc);
        this.subject = builder.subject;
        this.body = builder.body;
        this.isHtml = builder.isHtml;
        this.replyTo = builder.replyTo;
    }

    public void send() {
        System.out.println("─────────────────────────────");
        System.out.println("FROM    : " + from);
        System.out.println("TO      : " + String.join(", ", to));
        if (!cc.isEmpty())
            System.out.println("CC      : " + String.join(", ", cc));
        if (replyTo != null)
            System.out.println("REPLY-TO: " + replyTo);
        System.out.println("SUBJECT : " + subject);
        System.out.println("FORMAT  : " + (isHtml ? "HTML" : "Plain Text"));
        System.out.println("BODY    : " + body);
        System.out.println("─────────────────────────────");
        System.out.println("Email sent successfully!");
    }

    public static class Builder {
        // Required
        private final String from;
        private final List<String> to = new ArrayList<>();
        private final String subject;

        // Optional
        private List<String> cc = new ArrayList<>();
        private String body = "";
        private boolean isHtml = false;
        private String replyTo;

        public Builder(String from, String subject) {
            this.from = from;
            this.subject = subject;
        }

        public Builder to(String... recipients) {
            this.to.addAll(List.of(recipients));
            return this;
        }

        public Builder cc(String... recipients) {
            this.cc.addAll(List.of(recipients));
            return this;
        }

        public Builder body(String body) {
            this.body = body;
            return this;
        }

        public Builder htmlBody(String body) {
            this.body = body;
            this.isHtml = true;
            return this;
        }

        public Builder replyTo(String replyTo) {
            this.replyTo = replyTo;
            return this;
        }

        public Email build() {
            if (to.isEmpty()) {
                throw new IllegalStateException("Email must have at least one recipient.");
            }
            return new Email(this);
        }
    }
}

public class Main {
    public static void main(String[] args) {

        // Simple plain text email
        Email welcome = new Email.Builder("no-reply@app.com", "Welcome to the Platform!")
                .to("alice@example.com")
                .body("Hi Alice, thanks for signing up!")
                .build();

        // HTML email with CC and reply-to
        Email invoice = new Email.Builder("billing@app.com", "Your Invoice for October")
                .to("bob@example.com")
                .cc("accounts@app.com", "manager@app.com")
                .htmlBody("<h1>Invoice</h1><p>Total due: $149.99</p>")
                .replyTo("support@app.com")
                .build();

        // Team notification email
        Email alert = new Email.Builder("system@app.com", "Server Down Alert")
                .to("devteam@app.com", "oncall@app.com")
                .cc("manager@app.com")
                .body("Critical: Production server is not responding.")
                .build();

        welcome.send();
        invoice.send();
        alert.send();
    }
}
```

**python**

```python
class Email:
    def __init__(self, builder):
        self._from = builder._from
        self._to = list(builder._to)
        self._cc = list(builder._cc)
        self._subject = builder._subject
        self._body = builder._body
        self._is_html = builder._is_html
        self._reply_to = builder._reply_to

    def send(self):
        print("─────────────────────────────")
        print(f"FROM    : {self._from}")
        print(f"TO      : {', '.join(self._to)}")
        if self._cc:
            print(f"CC      : {', '.join(self._cc)}")
        if self._reply_to is not None:
            print(f"REPLY-TO: {self._reply_to}")
        print(f"SUBJECT : {self._subject}")
        print(f"FORMAT  : {'HTML' if self._is_html else 'Plain Text'}")
        print(f"BODY    : {self._body}")
        print("─────────────────────────────")
        print("Email sent successfully!")

    class Builder:
        def __init__(self, from_, subject):
            self._from = from_
            self._to = []
            self._subject = subject
            self._cc = []
            self._body = ""
            self._is_html = False
            self._reply_to = None

        def to(self, *recipients):
            self._to.extend(recipients)
            return self

        def cc(self, *recipients):
            self._cc.extend(recipients)
            return self

        def body(self, body):
            self._body = body
            return self

        def html_body(self, body):
            self._body = body
            self._is_html = True
            return self

        def reply_to(self, reply_to):
            self._reply_to = reply_to
            return self

        def build(self):
            if not self._to:
                raise ValueError("Email must have at least one recipient.")
            return Email(self)


def main():
    # Simple plain text email
    welcome = (Email.Builder("no-reply@app.com", "Welcome to the Platform!")
               .to("alice@example.com")
               .body("Hi Alice, thanks for signing up!")
               .build())

    # HTML email with CC and reply-to
    invoice = (Email.Builder("billing@app.com", "Your Invoice for October")
               .to("bob@example.com")
               .cc("accounts@app.com", "manager@app.com")
               .html_body("<h1>Invoice</h1><p>Total due: $149.99</p>")
               .reply_to("support@app.com")
               .build())

    # Team notification email
    alert = (Email.Builder("system@app.com", "Server Down Alert")
             .to("devteam@app.com", "oncall@app.com")
             .cc("manager@app.com")
             .body("Critical: Production server is not responding.")
             .build())

    welcome.send()
    invoice.send()
    alert.send()


if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {

        // Simple plain text email
        Email welcome = new Email.Builder("no-reply@app.com", "Welcome to the Platform!")
                .to("alice@example.com")
                .body("Hi Alice, thanks for signing up!")
                .build();

        // HTML email with CC and reply-to
        Email invoice = new Email.Builder("billing@app.com", "Your Invoice for October")
                .to("bob@example.com")
                .cc("accounts@app.com", "manager@app.com")
                .htmlBody("<h1>Invoice</h1><p>Total due: $149.99</p>")
                .replyTo("support@app.com")
                .build();

        // Team notification email
        Email alert = new Email.Builder("system@app.com", "Server Down Alert")
                .to("devteam@app.com", "oncall@app.com")
                .cc("manager@app.com")
                .body("Critical: Production server is not responding.")
                .build();

        welcome.send();
        invoice.send();
        alert.send();
    }
}

class Email {
    private final String from;
    private final List<String> to;
    private final List<String> cc;
    private final String subject;
    private final String body;
    private final boolean isHtml;
    private final String replyTo;

    private Email(Builder builder) {
        this.from = builder.from;
        this.to = List.copyOf(builder.to);
        this.cc = List.copyOf(builder.cc);
        this.subject = builder.subject;
        this.body = builder.body;
        this.isHtml = builder.isHtml;
        this.replyTo = builder.replyTo;
    }

    public void send() {
        System.out.println("─────────────────────────────");
        System.out.println("FROM    : " + from);
        System.out.println("TO      : " + String.join(", ", to));
        if (!cc.isEmpty())
            System.out.println("CC      : " + String.join(", ", cc));
        if (replyTo != null)
            System.out.println("REPLY-TO: " + replyTo);
        System.out.println("SUBJECT : " + subject);
        System.out.println("FORMAT  : " + (isHtml ? "HTML" : "Plain Text"));
        System.out.println("BODY    : " + body);
        System.out.println("─────────────────────────────");
        System.out.println("Email sent successfully!");
    }

    public static class Builder {
        // Required
        private final String from;
        private final List<String> to = new ArrayList<>();
        private final String subject;

        // Optional
        private List<String> cc = new ArrayList<>();
        private String body = "";
        private boolean isHtml = false;
        private String replyTo;

        public Builder(String from, String subject) {
            this.from = from;
            this.subject = subject;
        }

        public Builder to(String... recipients) {
            this.to.addAll(List.of(recipients));
            return this;
        }

        public Builder cc(String... recipients) {
            this.cc.addAll(List.of(recipients));
            return this;
        }

        public Builder body(String body) {
            this.body = body;
            return this;
        }

        public Builder htmlBody(String body) {
            this.body = body;
            this.isHtml = true;
            return this;
        }

        public Builder replyTo(String replyTo) {
            this.replyTo = replyTo;
            return this;
        }

        public Email build() {
            if (to.isEmpty()) {
                throw new IllegalStateException("Email must have at least one recipient.");
            }
            return new Email(this);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class Email {
    string from;
    vector<string> to;
    vector<string> cc;
    string subject;
    string body;
    bool isHtml;
    optional<string> replyTo;

    static string join(const vector<string>& v) {
        string result;
        for (size_t i = 0; i < v.size(); i++) {
            if (i > 0) result += ", ";
            result += v[i];
        }
        return result;
    }

public:
    class Builder {
        string from_;
        vector<string> to_;
        string subject_;
        vector<string> cc_;
        string body_ = "";
        bool isHtml_ = false;
        optional<string> replyTo_;

        friend class Email;

    public:
        Builder(const string& from, const string& subject) : from_(from), subject_(subject) {}

        template <typename... Recipients>
        Builder& to(const Recipients&... recipients) {
            (to_.push_back(recipients), ...);
            return *this;
        }

        template <typename... Recipients>
        Builder& cc(const Recipients&... recipients) {
            (cc_.push_back(recipients), ...);
            return *this;
        }

        Builder& body(const string& body) {
            body_ = body;
            return *this;
        }

        Builder& htmlBody(const string& body) {
            body_ = body;
            isHtml_ = true;
            return *this;
        }

        Builder& replyTo(const string& replyTo) {
            replyTo_ = replyTo;
            return *this;
        }

        Email build() const {
            if (to_.empty()) {
                throw runtime_error("Email must have at least one recipient.");
            }
            return Email(*this);
        }
    };

    void send() const {
        cout << "─────────────────────────────" << endl;
        cout << "FROM    : " << from << endl;
        cout << "TO      : " << join(to) << endl;
        if (!cc.empty())
            cout << "CC      : " << join(cc) << endl;
        if (replyTo.has_value())
            cout << "REPLY-TO: " << replyTo.value() << endl;
        cout << "SUBJECT : " << subject << endl;
        cout << "FORMAT  : " << (isHtml ? "HTML" : "Plain Text") << endl;
        cout << "BODY    : " << body << endl;
        cout << "─────────────────────────────" << endl;
        cout << "Email sent successfully!" << endl;
    }

private:
    explicit Email(const Builder& builder)
        : from(builder.from_), to(builder.to_), cc(builder.cc_), subject(builder.subject_),
          body(builder.body_), isHtml(builder.isHtml_), replyTo(builder.replyTo_) {}
};

int main() {
    // Simple plain text email
    Email welcome = Email::Builder("no-reply@app.com", "Welcome to the Platform!")
        .to("alice@example.com")
        .body("Hi Alice, thanks for signing up!")
        .build();

    // HTML email with CC and reply-to
    Email invoice = Email::Builder("billing@app.com", "Your Invoice for October")
        .to("bob@example.com")
        .cc("accounts@app.com", "manager@app.com")
        .htmlBody("<h1>Invoice</h1><p>Total due: $149.99</p>")
        .replyTo("support@app.com")
        .build();

    // Team notification email
    Email alert = Email::Builder("system@app.com", "Server Down Alert")
        .to("devteam@app.com", "oncall@app.com")
        .cc("manager@app.com")
        .body("Critical: Production server is not responding.")
        .build();

    welcome.send();
    invoice.send();
    alert.send();
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        Email welcome = new Email.Builder("no-reply@app.com", "Welcome to the Platform!")
            .To("alice@example.com")
            .Body("Hi Alice, thanks for signing up!")
            .Build();

        Email invoice = new Email.Builder("billing@app.com", "Your Invoice for October")
            .To("bob@example.com")
            .Cc("accounts@app.com", "manager@app.com")
            .HtmlBody("<h1>Invoice</h1><p>Total due: $149.99</p>")
            .ReplyTo("support@app.com")
            .Build();

        Email alert = new Email.Builder("system@app.com", "Server Down Alert")
            .To("devteam@app.com", "oncall@app.com")
            .Cc("manager@app.com")
            .Body("Critical: Production server is" + " not responding.")
            .Build();

        welcome.Send();
        invoice.Send();
        alert.Send();
    }
}

class Email
{
    private readonly string fromAddress;
    private readonly List<string> to;
    private readonly List<string> cc;
    private readonly string subject;
    private readonly string body;
    private readonly bool isHtml;
    private readonly string replyTo;

    private Email(Builder builder)
    {
        fromAddress = builder.fromAddress;
        to = new List<string>(builder.to);
        cc = new List<string>(builder.cc);
        subject = builder.subject;
        body = builder.body;
        isHtml = builder.isHtml;
        replyTo = builder.replyTo;
    }

    public void Send()
    {
        Console.WriteLine("─────────────────────────────");
        Console.WriteLine("FROM    : " + fromAddress);
        Console.WriteLine("TO      : " + string.Join(", ", to));
        if (cc.Count > 0)
            Console.WriteLine("CC      : " + string.Join(", ", cc));
        if (replyTo != null)
            Console.WriteLine("REPLY-TO: " + replyTo);
        Console.WriteLine("SUBJECT : " + subject);
        Console.WriteLine("FORMAT  : " + (isHtml ? "HTML" : "Plain Text"));
        Console.WriteLine("BODY    : " + body);
        Console.WriteLine("─────────────────────────────");
        Console.WriteLine("Email sent successfully!");
    }

    public class Builder
    {
        internal readonly string fromAddress;
        internal readonly List<string> to = new List<string>();
        internal readonly string subject;

        internal List<string> cc = new List<string>();
        internal string body = "";
        internal bool isHtml = false;
        internal string replyTo;

        public Builder(string fromAddress, string subject)
        {
            this.fromAddress = fromAddress;
            this.subject = subject;
        }

        public Builder To(params string[] recipients)
        {
            to.AddRange(recipients);
            return this;
        }

        public Builder Cc(params string[] recipients)
        {
            cc.AddRange(recipients);
            return this;
        }

        public Builder Body(string body)
        {
            this.body = body;
            return this;
        }

        public Builder HtmlBody(string body)
        {
            this.body = body;
            this.isHtml = true;
            return this;
        }

        public Builder ReplyTo(string replyTo)
        {
            this.replyTo = replyTo;
            return this;
        }

        public Email Build()
        {
            if (to.Count == 0)
            {
                throw new InvalidOperationException("Email must have at least one recipient.");
            }
            return new Email(this);
        }
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strings"
)

type Email struct {
	from    string
	to      []string
	cc      []string
	subject string
	body    string
	isHtml  bool
	replyTo string
}

func newEmail(builder *EmailBuilder) *Email {
	return &Email{
		from:    builder.from,
		to:      append([]string{}, builder.to...),
		cc:      append([]string{}, builder.cc...),
		subject: builder.subject,
		body:    builder.body,
		isHtml:  builder.isHtml,
		replyTo: builder.replyTo,
	}
}

func (e *Email) Send() {
	fmt.Println("─────────────────────────────")
	fmt.Println("FROM    : " + e.from)
	fmt.Println("TO      : " + strings.Join(e.to, ", "))
	if len(e.cc) > 0 {
		fmt.Println("CC      : " + strings.Join(e.cc, ", "))
	}
	if e.replyTo != "" {
		fmt.Println("REPLY-TO: " + e.replyTo)
	}
	fmt.Println("SUBJECT : " + e.subject)
	format := "Plain Text"
	if e.isHtml {
		format = "HTML"
	}
	fmt.Println("FORMAT  : " + format)
	fmt.Println("BODY    : " + e.body)
	fmt.Println("─────────────────────────────")
	fmt.Println("Email sent successfully!")
}

type EmailBuilder struct {
	from    string
	to      []string
	subject string
	cc      []string
	body    string
	isHtml  bool
	replyTo string
}

func NewEmailBuilder(from, subject string) *EmailBuilder {
	return &EmailBuilder{from: from, subject: subject}
}

func (b *EmailBuilder) To(recipients ...string) *EmailBuilder {
	b.to = append(b.to, recipients...)
	return b
}

func (b *EmailBuilder) Cc(recipients ...string) *EmailBuilder {
	b.cc = append(b.cc, recipients...)
	return b
}

func (b *EmailBuilder) Body(body string) *EmailBuilder {
	b.body = body
	return b
}

func (b *EmailBuilder) HtmlBody(body string) *EmailBuilder {
	b.body = body
	b.isHtml = true
	return b
}

func (b *EmailBuilder) ReplyTo(replyTo string) *EmailBuilder {
	b.replyTo = replyTo
	return b
}

func (b *EmailBuilder) Build() (*Email, error) {
	if len(b.to) == 0 {
		return nil, errors.New("Email must have at least one recipient.")
	}
	return newEmail(b), nil
}

func mustBuild(email *Email, err error) *Email {
	if err != nil {
		panic(err)
	}
	return email
}

func main() {
	welcome := mustBuild(NewEmailBuilder("no-reply@app.com", "Welcome to the Platform!").
		To("alice@example.com").
		Body("Hi Alice, thanks for signing up!").
		Build())

	invoice := mustBuild(NewEmailBuilder("billing@app.com", "Your Invoice for October").
		To("bob@example.com").
		Cc("accounts@app.com", "manager@app.com").
		HtmlBody("<h1>Invoice</h1><p>Total due: $149.99</p>").
		ReplyTo("support@app.com").
		Build())

	alert := mustBuild(NewEmailBuilder("system@app.com", "Server Down Alert").
		To("devteam@app.com", "oncall@app.com").
		Cc("manager@app.com").
		Body("Critical: Production server is not responding.").
		Build())

	welcome.Send()
	invoice.Send()
	alert.Send()
}

```

Output:

**java**

```java
─────────────────────────────
FROM    : no-reply@app.com
TO      : alice@example.com
SUBJECT : Welcome to the Platform!
FORMAT  : Plain Text
BODY    : Hi Alice, thanks for signing up!
─────────────────────────────
Email sent successfully!
─────────────────────────────
FROM    : billing@app.com
TO      : bob@example.com
CC      : accounts@app.com, manager@app.com
REPLY-TO: support@app.com
SUBJECT : Your Invoice for October
FORMAT  : HTML
BODY    : <h1>Invoice</h1><p>Total due: $149.99</p>
─────────────────────────────
Email sent successfully!
─────────────────────────────
FROM    : system@app.com
TO      : devteam@app.com, oncall@app.com
CC      : manager@app.com
SUBJECT : Server Down Alert
FORMAT  : Plain Text
BODY    : Critical: Production server is not responding.
─────────────────────────────
Email sent successfully!
```

The Email Builder shows how the pattern naturally fits real-world communication systems. Each method call adds one piece of the message.`build()`validates everything and assembles the final immutable`Email`object ready to send.
