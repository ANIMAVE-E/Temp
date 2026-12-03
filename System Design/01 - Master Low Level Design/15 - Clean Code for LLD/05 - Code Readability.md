# Code Readability

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/code-readability

Here is a number that should change how you write code: you will read it about ten times more often than you write it.

Every bug fix, every new feature, every code review starts with someone reading what is already there. If that code is hard to follow, every one of those moments gets slower and more painful.

**Readable code** is not about looking pretty. It is about letting the next person, often future you, understand it quickly and change it safely.

---

## 1. Readability Beats Cleverness

It is tempting to feel proud of a tight, clever one liner. But clever code is usually write once and confuse forever. The reader has to decode it before they can trust it.

**java**

```java
public class Main {
    static int clever(int x, int y) {
        // clever, but the reader has to stop and decode it
        return (x > 0) ? (y > 0 ? 1 : 2) : (y > 0 ? 3 : 4);
    }

    static int boring(int x, int y) {
        // boring, but anyone can read it top to bottom
        if (x > 0 && y > 0) return 1;
        if (x > 0)          return 2;
        if (y > 0)          return 3;
        return 4;
    }

    public static void main(String[] args) {
        int[][] points = {{5, 5}, {5, -5}, {-5, 5}, {-5, -5}};
        for (int[] point : points) {
            int x = point[0];
            int y = point[1];
            System.out.println("x=" + x + " y=" + y + " clever=" + clever(x, y) + " boring=" + boring(x, y));
        }
    }
}
```

**python**

```python
def clever(x, y):
    # clever, but the reader has to stop and decode it
    return (1 if y > 0 else 2) if x > 0 else (3 if y > 0 else 4)


def boring(x, y):
    # boring, but anyone can read it top to bottom
    if x > 0 and y > 0:
        return 1
    if x > 0:
        return 2
    if y > 0:
        return 3
    return 4


def main():
    points = [(5, 5), (5, -5), (-5, 5), (-5, -5)]
    for x, y in points:
        print("x=" + str(x) + " y=" + str(y) + " clever=" + str(clever(x, y)) + " boring=" + str(boring(x, y)))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>

int clever(int x, int y) {
    // clever, but the reader has to stop and decode it
    return (x > 0) ? (y > 0 ? 1 : 2) : (y > 0 ? 3 : 4);
}

int boring(int x, int y) {
    // boring, but anyone can read it top to bottom
    if (x > 0 && y > 0) return 1;
    if (x > 0)          return 2;
    if (y > 0)          return 3;
    return 4;
}

int main() {
    std::vector<std::vector<int>> points = {{5, 5}, {5, -5}, {-5, 5}, {-5, -5}};
    for (const std::vector<int>& point : points) {
        int x = point[0];
        int y = point[1];
        std::cout << "x=" << x << " y=" << y << " clever=" << clever(x, y) << " boring=" << boring(x, y) << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static int Clever(int x, int y)
    {
        // clever, but the reader has to stop and decode it
        return (x > 0) ? (y > 0 ? 1 : 2) : (y > 0 ? 3 : 4);
    }

    static int Boring(int x, int y)
    {
        // boring, but anyone can read it top to bottom
        if (x > 0 && y > 0) return 1;
        if (x > 0)          return 2;
        if (y > 0)          return 3;
        return 4;
    }

    public static void Main(string[] args)
    {
        int[][] points = new int[][]
        {
            new int[] { 5, 5 },
            new int[] { 5, -5 },
            new int[] { -5, 5 },
            new int[] { -5, -5 }
        };
        foreach (int[] point in points)
        {
            int x = point[0];
            int y = point[1];
            Console.WriteLine("x=" + x + " y=" + y + " clever=" + Clever(x, y) + " boring=" + Boring(x, y));
        }
    }
}
```

**go**

```go
package main

import "fmt"

func clever(x, y int) int {
	// clever, but the reader has to stop and decode it
	if x > 0 {
		if y > 0 {
			return 1
		}
		return 2
	}
	if y > 0 {
		return 3
	}
	return 4
}

func boring(x, y int) int {
	// boring, but anyone can read it top to bottom
	if x > 0 && y > 0 {
		return 1
	}
	if x > 0 {
		return 2
	}
	if y > 0 {
		return 3
	}
	return 4
}

func main() {
	points := [][]int{{5, 5}, {5, -5}, {-5, 5}, {-5, -5}}
	for _, point := range points {
		x := point[0]
		y := point[1]
		fmt.Printf("x=%d y=%d clever=%d boring=%d\n", x, y, clever(x, y), boring(x, y))
	}
}
```

> Code is read far more often than it is written. Optimise for the reader, not for your own typing.

---

## 2. Names That Explain Themselves

The fastest way to make code readable is to name things well. A good name answers the reader question before they even ask it.

**java**

```java
public class Main {
    static final int SECONDS_PER_DAY = 86400;

    public static void main(String[] args) {
        int t = 259200;
        int totalSeconds = 259200;

        // what is d? what is 86400?
        int d = t / 86400;

        // the names carry the meaning
        int daysElapsed = totalSeconds / SECONDS_PER_DAY;

        System.out.println("d = " + d);
        System.out.println("daysElapsed = " + daysElapsed);
    }
}
```

**python**

```python
SECONDS_PER_DAY = 86400


def main():
    t = 259200
    total_seconds = 259200

    # what is d? what is 86400?
    d = t // 86400

    # the names carry the meaning
    days_elapsed = total_seconds // SECONDS_PER_DAY

    print("d = " + str(d))
    print("daysElapsed = " + str(days_elapsed))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

const int SECONDS_PER_DAY = 86400;

int main() {
    int t = 259200;
    int totalSeconds = 259200;

    // what is d? what is 86400?
    int d = t / 86400;

    // the names carry the meaning
    int daysElapsed = totalSeconds / SECONDS_PER_DAY;

    std::cout << "d = " << d << std::endl;
    std::cout << "daysElapsed = " << daysElapsed << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    const int SECONDS_PER_DAY = 86400;

    public static void Main(string[] args)
    {
        int t = 259200;
        int totalSeconds = 259200;

        // what is d? what is 86400?
        int d = t / 86400;

        // the names carry the meaning
        int daysElapsed = totalSeconds / SECONDS_PER_DAY;

        Console.WriteLine("d = " + d);
        Console.WriteLine("daysElapsed = " + daysElapsed);
    }
}
```

**go**

```go
package main

import "fmt"

const SECONDS_PER_DAY = 86400

func main() {
	t := 259200
	totalSeconds := 259200

	// what is d? what is 86400?
	d := t / 86400

	// the names carry the meaning
	daysElapsed := totalSeconds / SECONDS_PER_DAY

	fmt.Println("d = " + fmt.Sprint(d))
	fmt.Println("daysElapsed = " + fmt.Sprint(daysElapsed))
}
```

You should rarely need a comment to explain what a variable holds when its name already says so. We go deep on this in the Naming Conventions lesson.

---

## 3. Keep Functions Small and Focused

A function you can read top to bottom without scrolling, one that does exactly a single thing, is a function you can trust. Long functions hide bugs in their middle.

- One function, one job
- A name that fully describes that single job
- Few arguments, ideally three or fewer
- No surprises hidden inside

If you find yourself adding a comment like "now we validate the input" above a block, that block usually wants to become its own well named function.

---

## 4. Flatten the Nesting

Deeply nested code is one of the biggest readability killers. Every extra level of indentation is another condition the reader has to hold in their head at once.

The cure is the **guard clause**: handle the edge cases early and return, so the main logic stays at the left margin where it is easy to see.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order[] orders = {
            new Order("A1", true, true),
            new Order("A2", false, true),
            new Order("A3", true, false),
            null
        };

        System.out.println("Nested version:");
        NestedProcessor nested = new NestedProcessor();
        for (Order order : orders) {
            nested.process(order);
        }

        System.out.println("Guard clause version:");
        GuardClauseProcessor guarded = new GuardClauseProcessor();
        for (Order order : orders) {
            guarded.process(order);
        }
    }
}

class Order {
    private final String id;
    private final boolean paid;
    private final boolean items;

    Order(String id, boolean paid, boolean items) {
        this.id = id;
        this.paid = paid;
        this.items = items;
    }

    public String getId() {
        return id;
    }

    public boolean isPaid() {
        return paid;
    }

    public boolean hasItems() {
        return items;
    }
}

class NestedProcessor {
    // deeply nested, hard to follow
    public void process(Order order) {
        if (order != null) {
            if (order.isPaid()) {
                if (order.hasItems()) {
                    ship(order);
                }
            }
        }
    }

    private void ship(Order order) {
        System.out.println("Shipping order " + order.getId());
    }
}

class GuardClauseProcessor {
    // flat and clear with guard clauses
    public void process(Order order) {
        if (order == null) return;
        if (!order.isPaid()) return;
        if (!order.hasItems()) return;

        ship(order);
    }

    private void ship(Order order) {
        System.out.println("Shipping order " + order.getId());
    }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, is_paid, has_items):
        self.id = order_id
        self.is_paid = is_paid
        self.has_items = has_items


class NestedProcessor:
    # deeply nested, hard to follow
    def process(self, order):
        if order is not None:
            if order.is_paid:
                if order.has_items:
                    self.ship(order)

    def ship(self, order):
        print("Shipping order " + order.id)


class GuardClauseProcessor:
    # flat and clear with guard clauses
    def process(self, order):
        if order is None:
            return
        if not order.is_paid:
            return
        if not order.has_items:
            return

        self.ship(order)

    def ship(self, order):
        print("Shipping order " + order.id)


def main():
    orders = [
        Order("A1", True, True),
        Order("A2", False, True),
        Order("A3", True, False),
        None,
    ]

    print("Nested version:")
    nested = NestedProcessor()
    for order in orders:
        nested.process(order)

    print("Guard clause version:")
    guarded = GuardClauseProcessor()
    for order in orders:
        guarded.process(order)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Order {
public:
    Order(const std::string& id, bool paid, bool items) : id(id), paid(paid), items(items) {}

    std::string getId() const { return id; }
    bool isPaid() const { return paid; }
    bool hasItems() const { return items; }

private:
    std::string id;
    bool paid;
    bool items;
};

class NestedProcessor {
public:
    // deeply nested, hard to follow
    void process(Order* order) {
        if (order != nullptr) {
            if (order->isPaid()) {
                if (order->hasItems()) {
                    ship(*order);
                }
            }
        }
    }

private:
    void ship(const Order& order) {
        std::cout << "Shipping order " << order.getId() << std::endl;
    }
};

class GuardClauseProcessor {
public:
    // flat and clear with guard clauses
    void process(Order* order) {
        if (order == nullptr) return;
        if (!order->isPaid()) return;
        if (!order->hasItems()) return;

        ship(*order);
    }

private:
    void ship(const Order& order) {
        std::cout << "Shipping order " << order.getId() << std::endl;
    }
};

int main() {
    Order a1("A1", true, true);
    Order a2("A2", false, true);
    Order a3("A3", true, false);
    std::vector<Order*> orders = {&a1, &a2, &a3, nullptr};

    std::cout << "Nested version:" << std::endl;
    NestedProcessor nested;
    for (Order* order : orders) {
        nested.process(order);
    }

    std::cout << "Guard clause version:" << std::endl;
    GuardClauseProcessor guarded;
    for (Order* order : orders) {
        guarded.process(order);
    }
    return 0;
}
```

**csharp**

```csharp
using System;

class Order
{
    private readonly string id;
    private readonly bool paid;
    private readonly bool items;

    public Order(string id, bool paid, bool items)
    {
        this.id = id;
        this.paid = paid;
        this.items = items;
    }

    public string GetId()
    {
        return id;
    }

    public bool IsPaid()
    {
        return paid;
    }

    public bool HasItems()
    {
        return items;
    }
}

class NestedProcessor
{
    // deeply nested, hard to follow
    public void Process(Order order)
    {
        if (order != null)
        {
            if (order.IsPaid())
            {
                if (order.HasItems())
                {
                    Ship(order);
                }
            }
        }
    }

    private void Ship(Order order)
    {
        Console.WriteLine("Shipping order " + order.GetId());
    }
}

class GuardClauseProcessor
{
    // flat and clear with guard clauses
    public void Process(Order order)
    {
        if (order == null) return;
        if (!order.IsPaid()) return;
        if (!order.HasItems()) return;

        Ship(order);
    }

    private void Ship(Order order)
    {
        Console.WriteLine("Shipping order " + order.GetId());
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Order[] orders = new Order[]
        {
            new Order("A1", true, true),
            new Order("A2", false, true),
            new Order("A3", true, false),
            null
        };

        Console.WriteLine("Nested version:");
        NestedProcessor nested = new NestedProcessor();
        foreach (Order order in orders)
        {
            nested.Process(order);
        }

        Console.WriteLine("Guard clause version:");
        GuardClauseProcessor guarded = new GuardClauseProcessor();
        foreach (Order order in orders)
        {
            guarded.Process(order);
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id    string
	paid  bool
	items bool
}

func NewOrder(id string, paid bool, items bool) *Order {
	return &Order{id: id, paid: paid, items: items}
}

func (o *Order) GetId() string {
	return o.id
}

func (o *Order) IsPaid() bool {
	return o.paid
}

func (o *Order) HasItems() bool {
	return o.items
}

type NestedProcessor struct{}

// deeply nested, hard to follow
func (p *NestedProcessor) Process(order *Order) {
	if order != nil {
		if order.IsPaid() {
			if order.HasItems() {
				p.ship(order)
			}
		}
	}
}

func (p *NestedProcessor) ship(order *Order) {
	fmt.Println("Shipping order " + order.GetId())
}

type GuardClauseProcessor struct{}

// flat and clear with guard clauses
func (p *GuardClauseProcessor) Process(order *Order) {
	if order == nil {
		return
	}
	if !order.IsPaid() {
		return
	}
	if !order.HasItems() {
		return
	}

	p.ship(order)
}

func (p *GuardClauseProcessor) ship(order *Order) {
	fmt.Println("Shipping order " + order.GetId())
}

func main() {
	orders := []*Order{
		NewOrder("A1", true, true),
		NewOrder("A2", false, true),
		NewOrder("A3", true, false),
		nil,
	}

	fmt.Println("Nested version:")
	nested := &NestedProcessor{}
	for _, order := range orders {
		nested.Process(order)
	}

	fmt.Println("Guard clause version:")
	guarded := &GuardClauseProcessor{}
	for _, order := range orders {
		guarded.Process(order)
	}
}
```

> Every level of indentation is a tax on the reader. Pay it back with early returns.

---

## 5. Be Consistent

Consistency lets a reader predict your code. When the same idea always looks the same way, their brain stops spending energy on the shape and focuses on the meaning.

- Use one naming style across the whole codebase
- Order things the same way: fields, then constructor, then methods
- Format with a shared tool so nobody argues about spaces
- Solve similar problems with similar patterns

A consistent codebase that is slightly imperfect is far easier to read than a perfect file surrounded by chaos.

---

## 6. Let the Code Speak

The best readable code barely needs explaining. Before adding a comment, ask whether a better name or a small extracted function would remove the need for it entirely.

**java**

```java
public class Main {
    static void showReportBefore(User u) {
        // needs a comment to be understood
        // check if the user can access the report
        if (u.role == 2 && u.active && !u.banned) { System.out.println("before: report shown to " + u.name); }
    }

    static void showReportAfter(User user) {
        // explains itself, no comment needed
        if (user.canViewReports()) { System.out.println("after: report shown to " + user.name); }
    }

    public static void main(String[] args) {
        User[] users = {
            new User("Asha", 2, true, false),
            new User("Ravi", 1, true, false),
            new User("Meena", 2, true, true)
        };
        for (User user : users) {
            showReportBefore(user);
            showReportAfter(user);
        }
    }
}

class User {
    static final int ANALYST = 2;

    String name;
    int role;
    boolean active;
    boolean banned;

    User(String name, int role, boolean active, boolean banned) {
        this.name = name;
        this.role = role;
        this.active = active;
        this.banned = banned;
    }

    boolean canViewReports() {
        return role == ANALYST && active && !banned;
    }
}
```

**python**

```python
class User:
    ANALYST = 2

    def __init__(self, name, role, active, banned):
        self.name = name
        self.role = role
        self.active = active
        self.banned = banned

    def can_view_reports(self):
        return self.role == User.ANALYST and self.active and not self.banned


def show_report_before(u):
    # needs a comment to be understood
    # check if the user can access the report
    if u.role == 2 and u.active and not u.banned:
        print("before: report shown to " + u.name)


def show_report_after(user):
    # explains itself, no comment needed
    if user.can_view_reports():
        print("after: report shown to " + user.name)


def main():
    users = [
        User("Asha", 2, True, False),
        User("Ravi", 1, True, False),
        User("Meena", 2, True, True),
    ]
    for user in users:
        show_report_before(user)
        show_report_after(user)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class User {
public:
    static const int ANALYST = 2;

    std::string name;
    int role;
    bool active;
    bool banned;

    User(const std::string& name, int role, bool active, bool banned)
        : name(name), role(role), active(active), banned(banned) {}

    bool canViewReports() const {
        return role == ANALYST && active && !banned;
    }
};

void showReportBefore(const User& u) {
    // needs a comment to be understood
    // check if the user can access the report
    if (u.role == 2 && u.active && !u.banned) { std::cout << "before: report shown to " << u.name << std::endl; }
}

void showReportAfter(const User& user) {
    // explains itself, no comment needed
    if (user.canViewReports()) { std::cout << "after: report shown to " << user.name << std::endl; }
}

int main() {
    std::vector<User> users = {
        User("Asha", 2, true, false),
        User("Ravi", 1, true, false),
        User("Meena", 2, true, true)
    };
    for (const User& user : users) {
        showReportBefore(user);
        showReportAfter(user);
    }
    return 0;
}
```

**csharp**

```csharp
using System;

class User
{
    public const int ANALYST = 2;

    public string name;
    public int role;
    public bool active;
    public bool banned;

    public User(string name, int role, bool active, bool banned)
    {
        this.name = name;
        this.role = role;
        this.active = active;
        this.banned = banned;
    }

    public bool CanViewReports()
    {
        return role == ANALYST && active && !banned;
    }
}

public class Program
{
    static void ShowReportBefore(User u)
    {
        // needs a comment to be understood
        // check if the user can access the report
        if (u.role == 2 && u.active && !u.banned) { Console.WriteLine("before: report shown to " + u.name); }
    }

    static void ShowReportAfter(User user)
    {
        // explains itself, no comment needed
        if (user.CanViewReports()) { Console.WriteLine("after: report shown to " + user.name); }
    }

    public static void Main(string[] args)
    {
        User[] users = new User[]
        {
            new User("Asha", 2, true, false),
            new User("Ravi", 1, true, false),
            new User("Meena", 2, true, true)
        };
        foreach (User user in users)
        {
            ShowReportBefore(user);
            ShowReportAfter(user);
        }
    }
}
```

**go**

```go
package main

import "fmt"

const ANALYST = 2

type User struct {
	name   string
	role   int
	active bool
	banned bool
}

func (u *User) CanViewReports() bool {
	return u.role == ANALYST && u.active && !u.banned
}

func showReportBefore(u *User) {
	// needs a comment to be understood
	// check if the user can access the report
	if u.role == 2 && u.active && !u.banned {
		fmt.Println("before: report shown to " + u.name)
	}
}

func showReportAfter(user *User) {
	// explains itself, no comment needed
	if user.CanViewReports() {
		fmt.Println("after: report shown to " + user.name)
	}
}

func main() {
	users := []*User{
		{name: "Asha", role: 2, active: true, banned: false},
		{name: "Ravi", role: 1, active: true, banned: false},
		{name: "Meena", role: 2, active: true, banned: true},
	}
	for _, user := range users {
		showReportBefore(user)
		showReportAfter(user)
	}
}
```

We cover exactly where that balance sits in the Commenting Best Practices lesson.

---

## 10. Common Questions

**Is readable code slower to write?** A little, at first. But you make that time back many times over the moment you, or anyone else, has to read or change it. Slow to write, fast to live with.

**What if the clever version is faster?** Measure first. Most clever tricks save nothing meaningful. When performance truly matters, keep the fast code but add a short comment explaining why it looks the way it does.

**How small should a function really be?** Small enough that its name fully describes it and you can read it without scrolling. If you need the word "and" to name it, it is doing too much.

**Does readability matter in throwaway scripts?** Less so. The rule scales with how long the code lives and how many people touch it. For code that ships and stays, readability is not optional.

---

Readable code is a gift to your future self and your teammates. Write for the human who reads it next, and the machine will run it just the same.

## 7. Naming Variables, Methods, and Classes With Precision

Section 2 showed how a good variable name saves a comment. That same discipline has to extend to every identifier in your code: methods, classes, parameters, even boolean flags. Vague names spread confusion faster than almost any other habit in a codebase.

#### Variables Hold Data, So Name the Data

A variable name should tell the reader what is stored, not just its type. "list", "data", "temp", and "obj" are all technically valid names, and all equally useless. "pendingOrders", "rawResponseBody", and "retryCount" tell the reader something the type alone never could.

#### Methods Perform Actions, So Name the Action

A method name should read like a sentence when combined with its arguments. "cart.applyDiscount(code)" reads naturally, while "cart.discount(code)" leaves the reader guessing whether this reads a discount or applies one. Favor a verb at the front, calculate, validate, build, fetch, so the call site tells its own story.

#### Classes Represent One Concept, So Name the Concept

A class name should be a noun that describes what the object is, not what it does technically. "InvoiceGenerator" is fine, but "Manager", "Handler", and "Processor" attached to almost anything are a sign the class has no clear identity of its own. If you cannot describe a class in one plain sentence, the name is probably too vague, or the class is doing too much.

#### Cut the Abbreviations and the Generic Placeholders

Abbreviations save the writer a few keystrokes and cost the reader far more time decoding them. "usrCnt", "calcTtl", and "mgrRef" all force a small mental puzzle before they can be understood. Spell the word out instead: "userCount", "calculateTotal", "managerReference". Modern editors autocomplete the rest, so brevity buys nothing.

**java**

```java
public class Main {
    // before: cryptic and generic
    static double proc(User u, OrderDetails d) {
        double f = d.p * (1 - d.disc);
        double r = f > 100 ? f * 0.9 : f;
        u.bal -= r;
        return r;
    }

    // after: names explain themselves
    static double chargeUserForOrder(User user, OrderDetails orderDetails) {
        double priceAfterDiscount = orderDetails.getPrice() * (1 - orderDetails.getDiscount());
        double finalPrice = priceAfterDiscount > 100
            ? priceAfterDiscount * 0.9
            : priceAfterDiscount;

        user.setBalance(user.getBalance() - finalPrice);
        return finalPrice;
    }

    public static void main(String[] args) {
        User firstUser = new User(500.5);
        double charged = proc(firstUser, new OrderDetails(120.5, 0.2));
        System.out.println("proc charged " + charged + ", balance " + firstUser.getBalance());

        User secondUser = new User(500.5);
        double finalPrice = chargeUserForOrder(secondUser, new OrderDetails(250.5, 0.2));
        System.out.println("chargeUserForOrder charged " + finalPrice + ", balance " + secondUser.getBalance());
    }
}

class User {
    double bal;

    User(double balance) {
        this.bal = balance;
    }

    double getBalance() {
        return bal;
    }

    void setBalance(double balance) {
        this.bal = balance;
    }
}

class OrderDetails {
    double p;
    double disc;

    OrderDetails(double price, double discount) {
        this.p = price;
        this.disc = discount;
    }

    double getPrice() {
        return p;
    }

    double getDiscount() {
        return disc;
    }
}
```

**python**

```python
class User:
    def __init__(self, balance):
        self.bal = balance

    def get_balance(self):
        return self.bal

    def set_balance(self, balance):
        self.bal = balance


class OrderDetails:
    def __init__(self, price, discount):
        self.p = price
        self.disc = discount

    def get_price(self):
        return self.p

    def get_discount(self):
        return self.disc


# before: cryptic and generic
def proc(u, d):
    f = d.p * (1 - d.disc)
    r = f * 0.9 if f > 100 else f
    u.bal -= r
    return r


# after: names explain themselves
def charge_user_for_order(user, order_details):
    price_after_discount = order_details.get_price() * (1 - order_details.get_discount())
    final_price = price_after_discount * 0.9 if price_after_discount > 100 else price_after_discount

    user.set_balance(user.get_balance() - final_price)
    return final_price


def main():
    first_user = User(500.5)
    charged = proc(first_user, OrderDetails(120.5, 0.2))
    print("proc charged " + str(charged) + ", balance " + str(first_user.get_balance()))

    second_user = User(500.5)
    final_price = charge_user_for_order(second_user, OrderDetails(250.5, 0.2))
    print("chargeUserForOrder charged " + str(final_price) + ", balance " + str(second_user.get_balance()))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

class User {
public:
    double bal;

    explicit User(double balance) : bal(balance) {}

    double getBalance() const { return bal; }
    void setBalance(double balance) { bal = balance; }
};

class OrderDetails {
public:
    double p;
    double disc;

    OrderDetails(double price, double discount) : p(price), disc(discount) {}

    double getPrice() const { return p; }
    double getDiscount() const { return disc; }
};

// before: cryptic and generic
double proc(User& u, OrderDetails& d) {
    double f = d.p * (1 - d.disc);
    double r = f > 100 ? f * 0.9 : f;
    u.bal -= r;
    return r;
}

// after: names explain themselves
double chargeUserForOrder(User& user, OrderDetails& orderDetails) {
    double priceAfterDiscount = orderDetails.getPrice() * (1 - orderDetails.getDiscount());
    double finalPrice = priceAfterDiscount > 100
        ? priceAfterDiscount * 0.9
        : priceAfterDiscount;

    user.setBalance(user.getBalance() - finalPrice);
    return finalPrice;
}

int main() {
    User firstUser(500.5);
    OrderDetails firstOrder(120.5, 0.2);
    double charged = proc(firstUser, firstOrder);
    std::cout << "proc charged " << charged << ", balance " << firstUser.getBalance() << std::endl;

    User secondUser(500.5);
    OrderDetails secondOrder(250.5, 0.2);
    double finalPrice = chargeUserForOrder(secondUser, secondOrder);
    std::cout << "chargeUserForOrder charged " << finalPrice << ", balance " << secondUser.getBalance() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class User
{
    public double bal;

    public User(double balance)
    {
        this.bal = balance;
    }

    public double GetBalance()
    {
        return bal;
    }

    public void SetBalance(double balance)
    {
        this.bal = balance;
    }
}

class OrderDetails
{
    public double p;
    public double disc;

    public OrderDetails(double price, double discount)
    {
        this.p = price;
        this.disc = discount;
    }

    public double GetPrice()
    {
        return p;
    }

    public double GetDiscount()
    {
        return disc;
    }
}

public class Program
{
    // before: cryptic and generic
    static double Proc(User u, OrderDetails d)
    {
        double f = d.p * (1 - d.disc);
        double r = f > 100 ? f * 0.9 : f;
        u.bal -= r;
        return r;
    }

    // after: names explain themselves
    static double ChargeUserForOrder(User user, OrderDetails orderDetails)
    {
        double priceAfterDiscount = orderDetails.GetPrice() * (1 - orderDetails.GetDiscount());
        double finalPrice = priceAfterDiscount > 100
            ? priceAfterDiscount * 0.9
            : priceAfterDiscount;

        user.SetBalance(user.GetBalance() - finalPrice);
        return finalPrice;
    }

    public static void Main(string[] args)
    {
        User firstUser = new User(500.5);
        double charged = Proc(firstUser, new OrderDetails(120.5, 0.2));
        Console.WriteLine("proc charged " + charged + ", balance " + firstUser.GetBalance());

        User secondUser = new User(500.5);
        double finalPrice = ChargeUserForOrder(secondUser, new OrderDetails(250.5, 0.2));
        Console.WriteLine("chargeUserForOrder charged " + finalPrice + ", balance " + secondUser.GetBalance());
    }
}
```

**go**

```go
package main

import "fmt"

type User struct {
	bal float64
}

func (u *User) GetBalance() float64 {
	return u.bal
}

func (u *User) SetBalance(balance float64) {
	u.bal = balance
}

type OrderDetails struct {
	p    float64
	disc float64
}

func (d *OrderDetails) GetPrice() float64 {
	return d.p
}

func (d *OrderDetails) GetDiscount() float64 {
	return d.disc
}

// before: cryptic and generic
func proc(u *User, d *OrderDetails) float64 {
	f := d.p * (1 - d.disc)
	r := f
	if f > 100 {
		r = f * 0.9
	}
	u.bal -= r
	return r
}

// after: names explain themselves
func chargeUserForOrder(user *User, orderDetails *OrderDetails) float64 {
	priceAfterDiscount := orderDetails.GetPrice() * (1 - orderDetails.GetDiscount())
	finalPrice := priceAfterDiscount
	if priceAfterDiscount > 100 {
		finalPrice = priceAfterDiscount * 0.9
	}

	user.SetBalance(user.GetBalance() - finalPrice)
	return finalPrice
}

func main() {
	firstUser := &User{bal: 500.5}
	charged := proc(firstUser, &OrderDetails{p: 120.5, disc: 0.2})
	fmt.Println("proc charged " + fmt.Sprint(charged) + ", balance " + fmt.Sprint(firstUser.GetBalance()))

	secondUser := &User{bal: 500.5}
	finalPrice := chargeUserForOrder(secondUser, &OrderDetails{p: 250.5, disc: 0.2})
	fmt.Println("chargeUserForOrder charged " + fmt.Sprint(finalPrice) + ", balance " + fmt.Sprint(secondUser.GetBalance()))
}
```

Nothing about the logic changed between the two versions. Only the names did, yet the after version can be reviewed in seconds while the before version needs a whiteboard and a guess.

- Prefer a full word over an abbreviation, "quantity" over "qty"
- Name booleans as questions, such as "isActive", "hasPermission", "canEdit"
- Avoid noise words that add length without meaning, such as "data", "info", "manager", "helper"
- Keep a name length proportional to its scope, short names for a tiny loop, fuller names for anything longer lived
- Use the same word for the same concept everywhere, do not alternate between "fetch", "get", and "retrieve" for identical operations
- Never encode the type in the name, let the type system carry that job

A codebase where every name is precise reads almost like documentation. That is the goal: code so clear that comments become optional, not code you have to memorize.

---

## 8. Formatting and Structure a Reader Can Predict

Naming and small functions make code easy to think about. Layout makes it easy to scan. When files, classes, and blocks always follow the same shape, a reader learns where to look before they even start reading the logic.

#### Keep a Standard Order Inside a Class

Pick one order for members, for example constants, then fields, then constructor, then public methods, then private helpers, and use it in every class. A reader who knows the convention can jump straight to the constructor without scanning the whole file.

#### Use Blank Lines as Punctuation

A blank line groups related statements the way a paragraph break groups related sentences. Leave one between a block that sets up some state and the block that uses it. Do not scatter blank lines randomly, every one should mark a real shift in the flow, not just relieve visual density.

#### Let a Formatter Own the Small Decisions

Spacing, indentation width, brace placement, none of these decisions matter much on their own, but disagreeing about them wastes review time and clutters diffs with noise. Adopt one automatic formatter for the project and let it settle every argument, so the energy saved goes into reviewing logic instead of arguing about tabs.

- Run an automatic formatter on save so style never becomes a discussion
- Keep line length short enough to read without horizontal scrolling
- Group related fields and methods together instead of scattering them by when they were added
- Give similar problems the same shape, so two methods that validate two different forms use the same order of checks and the same naming pattern for the result

None of these rules are about beauty. They are about removing the small frictions that slow a reader down before they even reach the part that matters.

---

## 9. A Worked Refactor: From Dense to Readable

The best way to see all of this together is to refactor one real method. Below is a single function that validates an order, applies a discount, computes shipping, and logs the result, all crammed into one block with no clear boundary between the steps.

#### One Method, Four Responsibilities

Read through the before version first and notice how many different jobs "proc" is doing, and how little its name or its variable names tell you about any of them. Then compare it with the after version, where each responsibility has moved into its own well named function.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    // before: one dense method doing four jobs at once
    static double proc(Order o) {
        double t = 0;
        for (Item item : o.getItems()) {
            t += item.getPrice() * item.getQty();
        }
        if (o.getCoupon() != null) {
            if (o.getCoupon().equals("SAVE10")) t = t * 0.9;
            else if (o.getCoupon().equals("SAVE20")) t = t * 0.8;
        }
        double s = t > 50 ? 0 : 5.99;
        double total = t + s;
        if (total < 0) throw new IllegalStateException("bad total");
        System.out.println("order " + o.getId() + " total " + total);
        return total;
    }

    // after: the same behaviour, split into named, single purpose methods
    static double processOrder(Order order) {
        double subtotal = calculateSubtotal(order.getItems());
        double discountedTotal = applyCoupon(subtotal, order.getCoupon());
        double shippingCost = calculateShipping(discountedTotal);
        double total = discountedTotal + shippingCost;

        validateTotal(total);
        logOrderTotal(order.getId(), total);

        return total;
    }

    static double calculateSubtotal(List<Item> items) {
        double sum = 0;
        for (Item item : items) {
            sum += item.getPrice() * item.getQty();
        }
        return sum;
    }

    static double applyCoupon(double amount, String coupon) {
        if ("SAVE10".equals(coupon)) return amount * 0.9;
        if ("SAVE20".equals(coupon)) return amount * 0.8;
        return amount;
    }

    static double calculateShipping(double amount) {
        final double FREE_SHIPPING_THRESHOLD = 50;
        final double STANDARD_SHIPPING_COST = 5.99;
        return amount > FREE_SHIPPING_THRESHOLD ? 0 : STANDARD_SHIPPING_COST;
    }

    static void validateTotal(double total) {
        if (total < 0) throw new IllegalStateException("Order total cannot be negative");
    }

    static void logOrderTotal(String orderId, double total) {
        System.out.println("Order " + orderId + " total: " + total);
    }

    public static void main(String[] args) {
        List<Order> orders = Arrays.asList(
            new Order("A1", Arrays.asList(new Item(12.5, 2), new Item(10.25, 1)), null),
            new Order("A2", Arrays.asList(new Item(25.5, 3)), "SAVE20"),
            new Order("A3", Arrays.asList(new Item(60.5, 1)), "SAVE10")
        );

        System.out.println("Before:");
        for (Order order : orders) {
            proc(order);
        }

        System.out.println("After:");
        for (Order order : orders) {
            processOrder(order);
        }
    }
}

class Item {
    private final double price;
    private final int qty;

    Item(double price, int qty) {
        this.price = price;
        this.qty = qty;
    }

    public double getPrice() {
        return price;
    }

    public int getQty() {
        return qty;
    }
}

class Order {
    private final String id;
    private final List<Item> items;
    private final String coupon;

    Order(String id, List<Item> items, String coupon) {
        this.id = id;
        this.items = items;
        this.coupon = coupon;
    }

    public String getId() {
        return id;
    }

    public List<Item> getItems() {
        return items;
    }

    public String getCoupon() {
        return coupon;
    }
}
```

**python**

```python
class Item:
    def __init__(self, price, qty):
        self.price = price
        self.qty = qty


class Order:
    def __init__(self, order_id, items, coupon):
        self.id = order_id
        self.items = items
        self.coupon = coupon


# before: one dense method doing four jobs at once
def proc(o):
    t = 0
    for item in o.items:
        t += item.price * item.qty
    if o.coupon is not None:
        if o.coupon == "SAVE10":
            t = t * 0.9
        elif o.coupon == "SAVE20":
            t = t * 0.8
    s = 0 if t > 50 else 5.99
    total = t + s
    if total < 0:
        raise ValueError("bad total")
    print("order " + str(o.id) + " total " + str(total))
    return total


# after: the same behaviour, split into named, single purpose functions
def process_order(order):
    subtotal = calculate_subtotal(order.items)
    discounted_total = apply_coupon(subtotal, order.coupon)
    shipping_cost = calculate_shipping(discounted_total)
    total = discounted_total + shipping_cost

    validate_total(total)
    log_order_total(order.id, total)

    return total


def calculate_subtotal(items):
    total = 0.0
    for item in items:
        total += item.price * item.qty
    return total


def apply_coupon(amount, coupon):
    if coupon == "SAVE10":
        return amount * 0.9
    if coupon == "SAVE20":
        return amount * 0.8
    return amount


def calculate_shipping(amount):
    FREE_SHIPPING_THRESHOLD = 50
    STANDARD_SHIPPING_COST = 5.99
    return 0.0 if amount > FREE_SHIPPING_THRESHOLD else STANDARD_SHIPPING_COST


def validate_total(total):
    if total < 0:
        raise ValueError("Order total cannot be negative")


def log_order_total(order_id, total):
    print(f"Order {order_id} total: {total}")


def main():
    orders = [
        Order("A1", [Item(12.5, 2), Item(10.25, 1)], None),
        Order("A2", [Item(25.5, 3)], "SAVE20"),
        Order("A3", [Item(60.5, 1)], "SAVE10"),
    ]

    print("Before:")
    for order in orders:
        proc(order)

    print("After:")
    for order in orders:
        process_order(order)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

class Item {
public:
    Item(double price, int qty) : price(price), qty(qty) {}

    double getPrice() const { return price; }
    int getQty() const { return qty; }

private:
    double price;
    int qty;
};

class Order {
public:
    Order(const std::string& id, const std::vector<Item>& items, const std::string& coupon)
        : id(id), items(items), coupon(coupon) {}

    std::string getId() const { return id; }
    const std::vector<Item>& getItems() const { return items; }
    std::string getCoupon() const { return coupon; }

private:
    std::string id;
    std::vector<Item> items;
    std::string coupon;
};

// before: one dense method doing four jobs at once
double proc(Order o) {
    double t = 0;
    for (const Item& item : o.getItems()) {
        t += item.getPrice() * item.getQty();
    }
    if (!o.getCoupon().empty()) {
        if (o.getCoupon() == "SAVE10") t = t * 0.9;
        else if (o.getCoupon() == "SAVE20") t = t * 0.8;
    }
    double s = t > 50 ? 0 : 5.99;
    double total = t + s;
    if (total < 0) throw std::runtime_error("bad total");
    std::cout << "order " << o.getId() << " total " << total << std::endl;
    return total;
}

double calculateSubtotal(const std::vector<Item>& items) {
    double sum = 0;
    for (const Item& item : items) {
        sum += item.getPrice() * item.getQty();
    }
    return sum;
}

double applyCoupon(double amount, const std::string& coupon) {
    if (coupon == "SAVE10") return amount * 0.9;
    if (coupon == "SAVE20") return amount * 0.8;
    return amount;
}

double calculateShipping(double amount) {
    const double FREE_SHIPPING_THRESHOLD = 50;
    const double STANDARD_SHIPPING_COST = 5.99;
    return amount > FREE_SHIPPING_THRESHOLD ? 0 : STANDARD_SHIPPING_COST;
}

void validateTotal(double total) {
    if (total < 0) throw std::runtime_error("Order total cannot be negative");
}

void logOrderTotal(const std::string& orderId, double total) {
    std::cout << "Order " << orderId << " total: " << total << std::endl;
}

// after: the same behaviour, split into named, single purpose functions
double processOrder(Order order) {
    double subtotal = calculateSubtotal(order.getItems());
    double discountedTotal = applyCoupon(subtotal, order.getCoupon());
    double shippingCost = calculateShipping(discountedTotal);
    double total = discountedTotal + shippingCost;

    validateTotal(total);
    logOrderTotal(order.getId(), total);

    return total;
}

int main() {
    std::vector<Order> orders = {
        Order("A1", {Item(12.5, 2), Item(10.25, 1)}, ""),
        Order("A2", {Item(25.5, 3)}, "SAVE20"),
        Order("A3", {Item(60.5, 1)}, "SAVE10")
    };

    std::cout << "Before:" << std::endl;
    for (const Order& order : orders) {
        proc(order);
    }

    std::cout << "After:" << std::endl;
    for (const Order& order : orders) {
        processOrder(order);
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Item
{
    private readonly double price;
    private readonly int qty;

    public Item(double price, int qty)
    {
        this.price = price;
        this.qty = qty;
    }

    public double GetPrice()
    {
        return price;
    }

    public int GetQty()
    {
        return qty;
    }
}

class Order
{
    private readonly string id;
    private readonly List<Item> items;
    private readonly string coupon;

    public Order(string id, List<Item> items, string coupon)
    {
        this.id = id;
        this.items = items;
        this.coupon = coupon;
    }

    public string GetId()
    {
        return id;
    }

    public List<Item> GetItems()
    {
        return items;
    }

    public string GetCoupon()
    {
        return coupon;
    }
}

public class Program
{
    // before: one dense method doing four jobs at once
    static double Proc(Order o)
    {
        double t = 0;
        foreach (Item item in o.GetItems())
        {
            t += item.GetPrice() * item.GetQty();
        }
        if (o.GetCoupon() != null)
        {
            if (o.GetCoupon() == "SAVE10") t = t * 0.9;
            else if (o.GetCoupon() == "SAVE20") t = t * 0.8;
        }
        double s = t > 50 ? 0 : 5.99;
        double total = t + s;
        if (total < 0) throw new InvalidOperationException("bad total");
        Console.WriteLine("order " + o.GetId() + " total " + total);
        return total;
    }

    // after: the same behaviour, split into named, single purpose methods
    static double ProcessOrder(Order order)
    {
        double subtotal = CalculateSubtotal(order.GetItems());
        double discountedTotal = ApplyCoupon(subtotal, order.GetCoupon());
        double shippingCost = CalculateShipping(discountedTotal);
        double total = discountedTotal + shippingCost;

        ValidateTotal(total);
        LogOrderTotal(order.GetId(), total);

        return total;
    }

    static double CalculateSubtotal(List<Item> items)
    {
        double sum = 0;
        foreach (Item item in items)
        {
            sum += item.GetPrice() * item.GetQty();
        }
        return sum;
    }

    static double ApplyCoupon(double amount, string coupon)
    {
        if (coupon == "SAVE10") return amount * 0.9;
        if (coupon == "SAVE20") return amount * 0.8;
        return amount;
    }

    static double CalculateShipping(double amount)
    {
        const double FREE_SHIPPING_THRESHOLD = 50;
        const double STANDARD_SHIPPING_COST = 5.99;
        return amount > FREE_SHIPPING_THRESHOLD ? 0 : STANDARD_SHIPPING_COST;
    }

    static void ValidateTotal(double total)
    {
        if (total < 0) throw new InvalidOperationException("Order total cannot be negative");
    }

    static void LogOrderTotal(string orderId, double total)
    {
        Console.WriteLine("Order " + orderId + " total: " + total);
    }

    public static void Main(string[] args)
    {
        List<Order> orders = new List<Order>
        {
            new Order("A1", new List<Item> { new Item(12.5, 2), new Item(10.25, 1) }, null),
            new Order("A2", new List<Item> { new Item(25.5, 3) }, "SAVE20"),
            new Order("A3", new List<Item> { new Item(60.5, 1) }, "SAVE10")
        };

        Console.WriteLine("Before:");
        foreach (Order order in orders)
        {
            Proc(order);
        }

        Console.WriteLine("After:");
        foreach (Order order in orders)
        {
            ProcessOrder(order);
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Item struct {
	price float64
	qty   int
}

func (i Item) GetPrice() float64 {
	return i.price
}

func (i Item) GetQty() int {
	return i.qty
}

type Order struct {
	id     string
	items  []Item
	coupon string
}

func (o *Order) GetId() string {
	return o.id
}

func (o *Order) GetItems() []Item {
	return o.items
}

func (o *Order) GetCoupon() string {
	return o.coupon
}

// before: one dense method doing four jobs at once
func proc(o *Order) float64 {
	t := 0.0
	for _, item := range o.GetItems() {
		t += item.GetPrice() * float64(item.GetQty())
	}
	if o.GetCoupon() != "" {
		if o.GetCoupon() == "SAVE10" {
			t = t * 0.9
		} else if o.GetCoupon() == "SAVE20" {
			t = t * 0.8
		}
	}
	s := 5.99
	if t > 50 {
		s = 0
	}
	total := t + s
	if total < 0 {
		panic("bad total")
	}
	fmt.Println("order " + o.GetId() + " total " + fmt.Sprint(total))
	return total
}

// after: the same behaviour, split into named, single purpose functions
func processOrder(order *Order) float64 {
	subtotal := calculateSubtotal(order.GetItems())
	discountedTotal := applyCoupon(subtotal, order.GetCoupon())
	shippingCost := calculateShipping(discountedTotal)
	total := discountedTotal + shippingCost

	validateTotal(total)
	logOrderTotal(order.GetId(), total)

	return total
}

func calculateSubtotal(items []Item) float64 {
	sum := 0.0
	for _, item := range items {
		sum += item.GetPrice() * float64(item.GetQty())
	}
	return sum
}

func applyCoupon(amount float64, coupon string) float64 {
	if coupon == "SAVE10" {
		return amount * 0.9
	}
	if coupon == "SAVE20" {
		return amount * 0.8
	}
	return amount
}

func calculateShipping(amount float64) float64 {
	const FREE_SHIPPING_THRESHOLD = 50.0
	const STANDARD_SHIPPING_COST = 5.99
	if amount > FREE_SHIPPING_THRESHOLD {
		return 0
	}
	return STANDARD_SHIPPING_COST
}

func validateTotal(total float64) {
	if total < 0 {
		panic("Order total cannot be negative")
	}
}

func logOrderTotal(orderId string, total float64) {
	fmt.Println("Order " + orderId + " total: " + fmt.Sprint(total))
}

func main() {
	orders := []*Order{
		{id: "A1", items: []Item{{price: 12.5, qty: 2}, {price: 10.25, qty: 1}}, coupon: ""},
		{id: "A2", items: []Item{{price: 25.5, qty: 3}}, coupon: "SAVE20"},
		{id: "A3", items: []Item{{price: 60.5, qty: 1}}, coupon: "SAVE10"},
	}

	fmt.Println("Before:")
	for _, order := range orders {
		proc(order)
	}

	fmt.Println("After:")
	for _, order := range orders {
		processOrder(order)
	}
}
```

The extraction did not change what the code computes. It changed how much a reader has to hold in their head at once. The top level function now reads like a table of contents: calculate the subtotal, apply the coupon, calculate shipping, validate, log, return.

#### Why This Version Wins

Each extracted function can be tested on its own, without setting up an entire order. A future change, such as adding a new coupon code, now touches only "applyCoupon" instead of risking a typo somewhere inside a nineteen line block. And a reviewer scanning the diff for that change sees exactly one small function change, not a wall of unrelated logic.

| Aspect | Before | After |
|---|---|---|
| Lines in the main function | Around nineteen | Around seven |
| Names used | "proc", "o", "t", "s" | "processOrder", "calculateSubtotal", "applyCoupon", "calculateShipping" |
| Testability | Must exercise the whole flow at once | Each step can be tested in isolation |
| Impact of adding a new coupon code | Edit inside the single dense function | Edit only "applyCoupon" |

This is the whole discipline in miniature: give every piece a name that describes its one job, and the structure of the code starts to explain itself.

---
