# Conditionals

*Programming Fundamentals › Conditionals*

> So far our programs run straight from top to bottom, doing every line in order. Conditionals let them make choices: do this when something i

Source: https://algorithmxlr8.io/dsa-topic/programming-conditionals

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-conditionals-8f0d676978788594022c.mp4)

[![Video lesson](images/programming-conditionals/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-conditionals-8f0d676978788594022c.mp4)

## Introduction

**Conditionals** are statements that let a program make a choice. They run some code when a condition is true and other code (or nothing) when it is false.

Think of a guard at a cinema door. He looks at your ticket and asks one question: is it for this show? If yes, you go in. If no, you are sent away. A conditional is that guard inside your program.

Every DSA solution is full of small choices. Is this the answer? Is the index still inside the array? Did we find the target? Interviews test these decisions all the time. A wrong condition is one of the most common bugs.

By the end you will be able to write any decision in code and trace it by hand, with a full FizzBuzz dry run to practise on.

![Conditionals split into four forms: if, if else, else if ladder and switch](images/programming-conditionals/01-overview-57cbad45.png)

*The four forms of decision covered in this doc.*

## 1. The Problem It Solves

Here is the first problem. A person has `age = 20`. Print **Adult** if the age is 18 or more. Otherwise print **Minor**.

So far our programs run **straight from top to bottom**. Every line runs exactly once and in order. Such a program cannot skip a line.

### The Naive Way

Without conditionals we can only write both print lines. Both of them run, so the program prints Adult and then Minor. One of the two answers is always wrong.

![age = 20 flows into print Adult and then print Minor, so both are printed](images/programming-conditionals/02-straight-line-53f2e203.png)

*A straight line program runs every line, so it prints both answers.*

### Why the Naive Way Fails

The only other option is a separate program for every case. You would write one for adults and one for minors. With four grades (A, B, C and Fail) you would need four programs. Someone would then have to pick the right one by hand.

What we need is one program that **looks at the value** and runs only the lines that fit it.

## 2. The Core Idea

A conditional asks one yes or no question, such as `age >= 18`. The answer decides which lines run.

The lines that run for yes form one **branch**. The lines for no form another. A branch is just a path the program can take. Only the branch that matches the answer runs. Then the program continues with the next line after the conditional.

![age = 20 goes to the question age ≥ 18. Yes leads to print Adult and no leads to print Minor. Both paths then join the next line.](images/programming-conditionals/03-core-idea-8dc7c081.png)

*The question picks one branch. Then both paths meet again.*

> 💡 **A condition is a true or false value. When it is true, its branch runs. When it is false, that branch is skipped.**

Why does this always give the right answer? The question is checked while the program runs, with the real value. For `age = 20` the answer is yes, so Adult is printed. Change the value to 15 and the same program prints Minor. Nothing else needs to change.

Checking a condition is just one quick comparison. So decisions are cheap, and you can use as many as the logic needs.

## 3. Conditions and Comparisons

A **condition** is any expression whose value is true or false. A true or false value is called a **boolean**. In Java its type is `boolean`. In C++, C#, Go and Python it is `bool`.

Most conditions are comparisons. A condition is a value like any other, so you can store it in a variable and print it.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int age = 20;
    bool canVote = age >= 18;
    cout << boolalpha << canVote << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int age = 20;
        boolean canVote = age >= 18;
        System.out.println(canVote);
    }
}
```

**python**

```python
if __name__ == "__main__":
    age = 20
    can_vote = age >= 18
    print(can_vote)
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        int age = 20;
        bool canVote = age >= 18;
        Console.WriteLine(canVote);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	age := 20
	canVote := age >= 18
	fmt.Println(canVote)
}
```

All five programs print true. Python and C# write it as `True`. C++ prints 1 for true unless you send `boolalpha` to `cout` first. The code above does that.

### The Comparison Operators

Each operator compares two values and gives a boolean. Here they are with `age = 20`.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| `==` | equal to | `age == 18` | false |
| `!=` | not equal to | `age != 18` | true |
| `>` | greater than | `age > 18` | true |
| `<` | less than | `age < 18` | false |
| `>=` | greater than or equal to | `age >= 18` | true |
| `<=` | less than or equal to | `age <= 18` | false |

Keep the two equals signs apart. `=` puts a value into a variable (assignment). `==` asks whether two values are equal (comparison).

### Truthy and Falsy Values

Python also accepts values that are not booleans in a condition. Empty or zero values count as false and are called **falsy**: `0`, the empty string `""`, an empty list and `None`. Every other value counts as true and is called **truthy**.

C++ does this only for numbers and pointers: 0 and `nullptr` are false. A C++ `string` cannot be used as a condition. Java, C# and Go accept only real booleans. In these languages you always write the comparison.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string name = "";
    if (!name.empty()) {
        cout << "Has a name" << endl;
    } else {
        cout << "Name is empty" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String name = "";
        if (!name.isEmpty()) {
            System.out.println("Has a name");
        } else {
            System.out.println("Name is empty");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    name = ""
    if name:
        print("Has a name")
    else:
        print("Name is empty")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        string name = "";
        if (name.Length > 0)
        {
            Console.WriteLine("Has a name");
        }
        else
        {
            Console.WriteLine("Name is empty");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	name := ""
	if name != "" {
		fmt.Println("Has a name")
	} else {
		fmt.Println("Name is empty")
	}
}
```

Every version prints Name is empty. Python reads `if name` as "if name is not empty". The other languages say it in full.

> **Note:** When in doubt, write the comparison out in full. In Python that means `len(name) > 0`. Every reader can follow it, whatever language they know.

## 4. Combining Conditions

Real rules often need more than one test. **Logical operators** join booleans into one condition.

| Python | C++, Java, C#, Go | True when |
|---|---|---|
| `and` | `&&` | both sides are true |
| `or` | `\|\|` | at least one side is true |
| `not` | `!` | the value is false (it flips true and false) |

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int age = 20;
    string country = "India";
    string day = "Saturday";
    int score = 85;

    if (age >= 18 && country == "India") {
        cout << "Eligible to vote in India" << endl;
    }
    if (day == "Saturday" || day == "Sunday") {
        cout << "It is the weekend" << endl;
    }
    if (score >= 0 && score <= 100) {
        cout << "Valid score" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int age = 20;
        String country = "India";
        String day = "Saturday";
        int score = 85;

        if (age >= 18 && country.equals("India")) {
            System.out.println("Eligible to vote in India");
        }
        if (day.equals("Saturday") || day.equals("Sunday")) {
            System.out.println("It is the weekend");
        }
        if (score >= 0 && score <= 100) {
            System.out.println("Valid score");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    age = 20
    country = "India"
    day = "Saturday"
    score = 85

    if age >= 18 and country == "India":
        print("Eligible to vote in India")
    if day == "Saturday" or day == "Sunday":
        print("It is the weekend")
    if 0 <= score <= 100:
        print("Valid score")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        int age = 20;
        string country = "India";
        string day = "Saturday";
        int score = 85;

        if (age >= 18 && country == "India")
        {
            Console.WriteLine("Eligible to vote in India");
        }
        if (day == "Saturday" || day == "Sunday")
        {
            Console.WriteLine("It is the weekend");
        }
        if (score >= 0 && score <= 100)
        {
            Console.WriteLine("Valid score");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	age := 20
	country := "India"
	day := "Saturday"
	score := 85

	if age >= 18 && country == "India" {
		fmt.Println("Eligible to vote in India")
	}
	if day == "Saturday" || day == "Sunday" {
		fmt.Println("It is the weekend")
	}
	if score >= 0 && score <= 100 {
		fmt.Println("Valid score")
	}
}
```

With these values all three lines print. `age >= 18 && country == "India"` is true and true, so it is true. `day == "Sunday"` is false, but or needs only one true side.

Java compares the text of two strings with `equals`. Its `==` on strings checks whether both are the same object in memory. That can be false even when the text is equal. C++, C#, Go and Python compare text with `==`.

The last check asks whether `score` lies in the range 0 to 100. Python allows the chained form `0 <= score <= 100`. The other four languages need two comparisons joined with `&&`.

### Brackets and Named Conditions

Use brackets to group, just like in maths. In the rule below the user must be logged in. The user must also be an admin or the owner of the page.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    bool loggedIn = true;
    bool isAdmin = false;
    bool isOwner = true;
    bool canEdit = loggedIn && (isAdmin || isOwner);

    if (canEdit) {
        cout << "You may edit this page" << endl;
    } else {
        cout << "You do not have permission" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        boolean loggedIn = true;
        boolean isAdmin = false;
        boolean isOwner = true;
        boolean canEdit = loggedIn && (isAdmin || isOwner);

        if (canEdit) {
            System.out.println("You may edit this page");
        } else {
            System.out.println("You do not have permission");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    logged_in = True
    is_admin = False
    is_owner = True
    can_edit = logged_in and (is_admin or is_owner)

    if can_edit:
        print("You may edit this page")
    else:
        print("You do not have permission")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        bool loggedIn = true;
        bool isAdmin = false;
        bool isOwner = true;
        bool canEdit = loggedIn && (isAdmin || isOwner);

        if (canEdit)
        {
            Console.WriteLine("You may edit this page");
        }
        else
        {
            Console.WriteLine("You do not have permission");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	loggedIn := true
	isAdmin := false
	isOwner := true
	canEdit := loggedIn && (isAdmin || isOwner)

	if canEdit {
		fmt.Println("You may edit this page")
	} else {
		fmt.Println("You do not have permission")
	}
}
```

![First is_admin or is_owner is worked out. False or true gives true. Then logged_in and that result is true and true. That gives true. So the user may edit.](images/programming-conditionals/04-and-or-2bb1030d.png)

*The bracket is worked out first, then the and.*

It prints You may edit this page. Storing the rule in a well named variable like `canEdit` (`can_edit` in Python) makes the `if` read like English. If you need the same test again, you reuse the variable instead of repeating the rule.

> 💡 **and** needs every part to be true. **or** needs at least one true part. Brackets decide what is worked out first.

> **Note:** Both operators stop early. With and, if the left side is false the right side is never checked. With or, if the left side is true the right side is skipped. This is called **short circuit** evaluation. It makes `i  0` safe, because `arr[i]` is read only when `i` is inside the array.

## 5. The if and else Statements

The `if` statement is the simplest decision. Its block runs only when the condition is true. When the condition is false, the block is skipped.

Adding `else` gives a second block for the false case. Exactly one of the two blocks always runs.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int age = 20;

    if (age >= 18) {
        cout << "You can vote" << endl;
    }

    if (age >= 18) {
        cout << "Adult" << endl;
    } else {
        cout << "Minor" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int age = 20;

        if (age >= 18) {
            System.out.println("You can vote");
        }

        if (age >= 18) {
            System.out.println("Adult");
        } else {
            System.out.println("Minor");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    age = 20

    if age >= 18:
        print("You can vote")

    if age >= 18:
        print("Adult")
    else:
        print("Minor")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        int age = 20;

        if (age >= 18)
        {
            Console.WriteLine("You can vote");
        }

        if (age >= 18)
        {
            Console.WriteLine("Adult");
        }
        else
        {
            Console.WriteLine("Minor");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	age := 20

	if age >= 18 {
		fmt.Println("You can vote")
	}

	if age >= 18 {
		fmt.Println("Adult")
	} else {
		fmt.Println("Minor")
	}
}
```

With `age = 20` this prints You can vote and then Adult.

![age ≥ 18? Yes runs print You can vote and then the next line. No skips straight to the next line.](images/programming-conditionals/05-if-only-905750f6.png)

*An if with no else either runs its block or skips it.*

### How a Block Is Marked

A **block** is the group of lines that belong to the if. Each language marks it a little differently.

| Language | Condition | Block |
|---|---|---|
| C++, Java, C# | `if (age >= 18)` | inside `{ }` |
| Go | `if age >= 18` (no round brackets) | inside `{ }` |
| Python | `if age >= 18:` | indented by 4 spaces |

> 💡 An if alone may run nothing. An if with an else always runs **exactly one** of its two blocks.

## 6. The Else If Ladder

Some questions have more than two answers. A grade can be A, B, C or Fail. For this we chain conditions into an **else if ladder** (Python spells it `elif`).

The program checks the conditions from top to bottom. It runs the block of the **first** true condition and skips all the rest. The final `else` runs only when every condition was false.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int marks = 82;

    if (marks >= 90) {
        cout << "Grade A" << endl;
    } else if (marks >= 75) {
        cout << "Grade B" << endl;
    } else if (marks >= 50) {
        cout << "Grade C" << endl;
    } else {
        cout << "Fail" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int marks = 82;

        if (marks >= 90) {
            System.out.println("Grade A");
        } else if (marks >= 75) {
            System.out.println("Grade B");
        } else if (marks >= 50) {
            System.out.println("Grade C");
        } else {
            System.out.println("Fail");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    marks = 82

    if marks >= 90:
        print("Grade A")
    elif marks >= 75:
        print("Grade B")
    elif marks >= 50:
        print("Grade C")
    else:
        print("Fail")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        int marks = 82;

        if (marks >= 90)
        {
            Console.WriteLine("Grade A");
        }
        else if (marks >= 75)
        {
            Console.WriteLine("Grade B");
        }
        else if (marks >= 50)
        {
            Console.WriteLine("Grade C");
        }
        else
        {
            Console.WriteLine("Fail");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	marks := 82

	if marks >= 90 {
		fmt.Println("Grade A")
	} else if marks >= 75 {
		fmt.Println("Grade B")
	} else if marks >= 50 {
		fmt.Println("Grade C")
	} else {
		fmt.Println("Fail")
	}
}
```

For `marks = 82`: is 82 ≥ 90? No. Is 82 ≥ 75? Yes, so it prints **Grade B** and stops. The check `marks >= 50` is never made, even though it is also true for 82.

![For marks = 82 the check marks ≥ 90 is no and marks ≥ 75 is yes, so it gives Grade B. The check marks ≥ 50 is never made.](images/programming-conditionals/06-ladder-429577bb.png)

*82 fails the first check and passes the second. The ladder stops at Grade B.*

| marks | First true check | Output |
|---|---|---|
| 95 | `marks >= 90` | Grade A |
| 82 | `marks >= 75` | Grade B |
| 60 | `marks >= 50` | Grade C |
| 30 | none, else runs | Fail |

The Grade B check does not need to say `marks < 90` as well. We only reach it when the check above was false, so marks is already below 90.

> 💡 **Order matters.** Put the strictest condition first. If `marks >= 50` came first, 82 would stop there. Every student with 50 or more would get Grade C.

## 7. Nested Conditions and Early Return

You can put one conditional inside another. This is called **nesting**. It fits when the second question only makes sense after the first one is answered.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    bool loggedIn = true;
    bool isAdmin = true;

    if (loggedIn) {
        if (isAdmin) {
            cout << "Welcome, admin" << endl;
        } else {
            cout << "Welcome, user" << endl;
        }
    } else {
        cout << "Please log in" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        boolean loggedIn = true;
        boolean isAdmin = true;

        if (loggedIn) {
            if (isAdmin) {
                System.out.println("Welcome, admin");
            } else {
                System.out.println("Welcome, user");
            }
        } else {
            System.out.println("Please log in");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    logged_in = True
    is_admin = True

    if logged_in:
        if is_admin:
            print("Welcome, admin")
        else:
            print("Welcome, user")
    else:
        print("Please log in")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        bool loggedIn = true;
        bool isAdmin = true;

        if (loggedIn)
        {
            if (isAdmin)
            {
                Console.WriteLine("Welcome, admin");
            }
            else
            {
                Console.WriteLine("Welcome, user");
            }
        }
        else
        {
            Console.WriteLine("Please log in");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	loggedIn := true
	isAdmin := true

	if loggedIn {
		if isAdmin {
			fmt.Println("Welcome, admin")
		} else {
			fmt.Println("Welcome, user")
		}
	} else {
		fmt.Println("Please log in")
	}
}
```

Here `isAdmin` (`is_admin` in Python) is only asked when the user is logged in. When both are true it prints Welcome, admin.

![logged_in? No gives Please log in. Yes leads to is_admin? There yes gives Welcome, admin and no gives Welcome, user.](images/programming-conditionals/07-nested-23427646.png)

*The inner question is asked only on the yes path of the outer one.*

### Return Early Instead of Nesting Deeply

Each level of nesting pushes code further right and makes it harder to follow. Inside a **function** there is a cleaner style. A function is a named block of code you can call, and it has its own lesson. `return` leaves the function at once.

An **early return** (also called a **guard clause**) checks the bad or special cases first and returns straight away. The main work then sits at the end with no nesting.

**cpp**

```cpp
#include <iostream>
using namespace std;

struct Order {
    bool paid;
};

void ship(Order* order) {
    cout << "Shipping order..." << endl;
}

void process(Order* order) {
    if (order == nullptr) {
        return;
    }
    if (!order->paid) {
        return;
    }
    ship(order);
}

int main() {
    Order paidOrder{true};
    Order unpaidOrder{false};
    process(&paidOrder);
    process(&unpaidOrder);
    process(nullptr);
    return 0;
}
```

**java**

```java
public class Main {
    static class Order {
        boolean paid;

        Order(boolean paid) {
            this.paid = paid;
        }
    }

    static void ship(Order order) {
        System.out.println("Shipping order...");
    }

    static void process(Order order) {
        if (order == null) {
            return;
        }
        if (!order.paid) {
            return;
        }
        ship(order);
    }

    public static void main(String[] args) {
        process(new Order(true));
        process(new Order(false));
        process(null);
    }
}
```

**python**

```python
class Order:
    def __init__(self, paid):
        self.paid = paid


def ship(order):
    print("Shipping order...")


def process(order):
    if order is None:
        return
    if not order.paid:
        return
    ship(order)


if __name__ == "__main__":
    process(Order(True))
    process(Order(False))
    process(None)
```

**csharp**

```csharp
using System;

class Order
{
    public bool Paid;

    public Order(bool paid)
    {
        Paid = paid;
    }
}

public class Program
{
    static void Ship(Order order)
    {
        Console.WriteLine("Shipping order...");
    }

    static void Process(Order order)
    {
        if (order == null)
        {
            return;
        }
        if (!order.Paid)
        {
            return;
        }
        Ship(order);
    }

    static void Main()
    {
        Process(new Order(true));
        Process(new Order(false));
        Process(null);
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	Paid bool
}

func ship(order *Order) {
	fmt.Println("Shipping order...")
}

func process(order *Order) {
	if order == nil {
		return
	}
	if !order.Paid {
		return
	}
	ship(order)
}

func main() {
	process(&Order{Paid: true})
	process(&Order{Paid: false})
	process(nil)
}
```

`Order` is a small record with one field, `paid`. `process` returns at once when there is no order at all or when the order is unpaid. No order is `nullptr` in C++, `null` in Java and C#, `None` in Python and `nil` in Go. Only a paid order reaches `ship`.

The main function calls it with a paid order, an unpaid order and no order. It prints Shipping order... exactly once.

![order is null? Yes returns. No leads to order not paid? Yes returns there too, and no ships the order.](images/programming-conditionals/08-early-return-6f173350.png)

*Each guard can end the function early, so only a valid order is shipped.*

The same idea guards against bad input. Before you use a value, check that it is valid. For example, check that it is not negative. Then the main logic can trust it.

> **Note:** If you find yourself three or more levels deep, try joining conditions with `&&` or returning early. Flat code is easier to read and to debug.

## 8. Ternary and Switch

Two shortcuts make common decisions shorter.

### The Ternary Operator

When you only need to pick one of two values, the **ternary operator** `condition ? a : b` does it in one line. It gives `a` when the condition is true and `b` when it is false. Python writes it as `a if condition else b`.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int age = 20;
    string status = age >= 18 ? "Adult" : "Minor";
    cout << status << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int age = 20;
        String status = age >= 18 ? "Adult" : "Minor";
        System.out.println(status);
    }
}
```

**python**

```python
if __name__ == "__main__":
    age = 20
    status = "Adult" if age >= 18 else "Minor"
    print(status)
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        int age = 20;
        string status = age >= 18 ? "Adult" : "Minor";
        Console.WriteLine(status);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	age := 20
	status := "Minor"
	if age >= 18 {
		status = "Adult"
	}
	fmt.Println(status)
}
```

All five print Adult. Go has no ternary operator, so it starts with a default value and changes it with a short if.

### The Switch Statement

When one value is compared against many fixed options, a **switch** reads more cleanly than a long ladder. Each `case` is one option. `default` runs when no case matches, like the final else.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string command = "start";

    if (command == "start") {
        cout << "Starting" << endl;
    } else if (command == "stop") {
        cout << "Stopping" << endl;
    } else {
        cout << "Unknown command" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String command = "start";

        switch (command) {
            case "start":
                System.out.println("Starting");
                break;
            case "stop":
                System.out.println("Stopping");
                break;
            default:
                System.out.println("Unknown command");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    command = "start"

    match command:
        case "start":
            print("Starting")
        case "stop":
            print("Stopping")
        case _:
            print("Unknown command")
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main()
    {
        string command = "start";

        switch (command)
        {
            case "start":
                Console.WriteLine("Starting");
                break;
            case "stop":
                Console.WriteLine("Stopping");
                break;
            default:
                Console.WriteLine("Unknown command");
                break;
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	command := "start"

	switch command {
	case "start":
		fmt.Println("Starting")
	case "stop":
		fmt.Println("Stopping")
	default:
		fmt.Println("Unknown command")
	}
}
```

![command = start goes to case start which prints Starting; case stop and default are not taken](images/programming-conditionals/09-switch-0fe731e4.png)

*Only the case that matches the value runs.*

Java and C# end each case with `break`. In Java a missing break makes the program **fall through** and run the next case too. C# refuses to compile such code. Go never falls through, so it needs no break.

Python uses `match` with `case _` as the default. It needs Python 3.10 or newer. A C++ switch works only on whole number types such as `int`, `char` and enums. It does not work on strings, so C++ uses an else if ladder here.

> 💡 Use the **ternary** for a short choice between two values and a **switch** for one value against fixed options. For everything else, an if or a ladder is clearest.

## 9. Step by Step Example

**FizzBuzz** is the most famous beginner decision problem. Take a number `n`. If it is divisible by both 3 and 5, print FizzBuzz. If it is divisible only by 3, print Fizz. If it is divisible only by 5, print Buzz. Otherwise print the number itself.

"Divisible by 3" means the remainder is 0. We test it with the remainder operator `%` as `n % 3 == 0`. For example 9 % 3 = 0 but 10 % 3 = 1.

![The ladder first checks n % 3 == 0 and n % 5 == 0, which gives FizzBuzz. Next n % 3 == 0 gives Fizz and n % 5 == 0 gives Buzz. Otherwise it prints the number n.](images/programming-conditionals/10-fizzbuzz-ladder-ae8bf447.png)

*The check for both comes first. After it come the checks for 3 and 5. The number comes last.*

We run the ladder for four numbers: 15, 9, 10 and 7.

### Check n = 15

15 % 3 = 0 and 15 % 5 = 0, so the first check is true. Print **FizzBuzz** and skip the rest.

### Check n = 9

9 % 3 = 0 but 9 % 5 = 4, so the first check is false. The second check, 9 % 3 == 0, is true. Print **Fizz**.

### Check n = 10

10 % 3 = 1, so the first two checks are false. The third check, 10 % 5 == 0, is true. Print **Buzz**.

### Check n = 7

7 % 3 = 1 and 7 % 5 = 2, so all three checks are false. The else runs and prints **7**.

| Step | n | n % 3 | n % 5 | First true check | Output |
|---|---|---|---|---|---|
| 1 | 15 | 0 | 0 | the first one (both) | FizzBuzz |
| 2 | 9 | 0 | 4 | `n % 3 == 0` | Fizz |
| 3 | 10 | 1 | 0 | `n % 5 == 0` | Buzz |
| 4 | 7 | 1 | 2 | none, else runs | 7 |

![n = 15 gives FizzBuzz, n = 9 gives Fizz, n = 10 gives Buzz and n = 7 gives 7](images/programming-conditionals/11-fizzbuzz-results-749d3182.png)

*Each number lands in exactly one branch.*

Why must the both check come first? Suppose the Fizz check were at the top. For 15 it is true, so the program would print Fizz and stop. FizzBuzz would never be printed. The **most specific case goes first**.

## 10. Code Implementation

Three small functions use everything above. `gradeFor` turns marks into a grade with a ladder. `fizzBuzz` returns the FizzBuzz word for `n` as text. `isLeapYear` returns true when `year` is a leap year.

C# uses PascalCase names and Python uses snake_case names. The Go version needs `import "strconv"` for `strconv.Itoa`, which turns a number into text.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

string gradeFor(int marks) {
    if (marks >= 90) {
        return "Grade A";
    } else if (marks >= 75) {
        return "Grade B";
    } else if (marks >= 50) {
        return "Grade C";
    } else {
        return "Fail";
    }
}

string fizzBuzz(int n) {
    if (n % 3 == 0 && n % 5 == 0) {
        return "FizzBuzz";
    } else if (n % 3 == 0) {
        return "Fizz";
    } else if (n % 5 == 0) {
        return "Buzz";
    } else {
        return to_string(n);
    }
}

bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}

int main() {
    int marksList[] = {95, 82, 60, 30};
    for (int marks : marksList) {
        cout << marks << " " << gradeFor(marks) << endl;
    }
    int numbers[] = {15, 9, 10, 7};
    for (int n : numbers) {
        cout << n << " " << fizzBuzz(n) << endl;
    }
    int years[] = {2024, 2000, 1900, 2023};
    for (int year : years) {
        cout << year << " " << boolalpha << isLeapYear(year) << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    static String gradeFor(int marks) {
        if (marks >= 90) {
            return "Grade A";
        } else if (marks >= 75) {
            return "Grade B";
        } else if (marks >= 50) {
            return "Grade C";
        } else {
            return "Fail";
        }
    }

    static String fizzBuzz(int n) {
        if (n % 3 == 0 && n % 5 == 0) {
            return "FizzBuzz";
        } else if (n % 3 == 0) {
            return "Fizz";
        } else if (n % 5 == 0) {
            return "Buzz";
        } else {
            return String.valueOf(n);
        }
    }

    static boolean isLeapYear(int year) {
        return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    }

    public static void main(String[] args) {
        int[] marksList = {95, 82, 60, 30};
        for (int marks : marksList) {
            System.out.println(marks + " " + gradeFor(marks));
        }
        int[] numbers = {15, 9, 10, 7};
        for (int n : numbers) {
            System.out.println(n + " " + fizzBuzz(n));
        }
        int[] years = {2024, 2000, 1900, 2023};
        for (int year : years) {
            System.out.println(year + " " + isLeapYear(year));
        }
    }
}
```

**python**

```python
def grade_for(marks):
    if marks >= 90:
        return "Grade A"
    elif marks >= 75:
        return "Grade B"
    elif marks >= 50:
        return "Grade C"
    else:
        return "Fail"


def fizz_buzz(n):
    if n % 3 == 0 and n % 5 == 0:
        return "FizzBuzz"
    elif n % 3 == 0:
        return "Fizz"
    elif n % 5 == 0:
        return "Buzz"
    else:
        return str(n)


def is_leap_year(year):
    return (year % 4 == 0 and year % 100 != 0) or year % 400 == 0


if __name__ == "__main__":
    for marks in [95, 82, 60, 30]:
        print(marks, grade_for(marks))
    for n in [15, 9, 10, 7]:
        print(n, fizz_buzz(n))
    for year in [2024, 2000, 1900, 2023]:
        print(year, is_leap_year(year))
```

**csharp**

```csharp
using System;

public class Program
{
    static string GradeFor(int marks)
    {
        if (marks >= 90)
        {
            return "Grade A";
        }
        else if (marks >= 75)
        {
            return "Grade B";
        }
        else if (marks >= 50)
        {
            return "Grade C";
        }
        else
        {
            return "Fail";
        }
    }

    static string FizzBuzz(int n)
    {
        if (n % 3 == 0 && n % 5 == 0)
        {
            return "FizzBuzz";
        }
        else if (n % 3 == 0)
        {
            return "Fizz";
        }
        else if (n % 5 == 0)
        {
            return "Buzz";
        }
        else
        {
            return n.ToString();
        }
    }

    static bool IsLeapYear(int year)
    {
        return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    }

    static void Main()
    {
        int[] marksList = { 95, 82, 60, 30 };
        foreach (int marks in marksList)
        {
            Console.WriteLine(marks + " " + GradeFor(marks));
        }
        int[] numbers = { 15, 9, 10, 7 };
        foreach (int n in numbers)
        {
            Console.WriteLine(n + " " + FizzBuzz(n));
        }
        int[] years = { 2024, 2000, 1900, 2023 };
        foreach (int year in years)
        {
            Console.WriteLine(year + " " + IsLeapYear(year));
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func gradeFor(marks int) string {
	if marks >= 90 {
		return "Grade A"
	} else if marks >= 75 {
		return "Grade B"
	} else if marks >= 50 {
		return "Grade C"
	} else {
		return "Fail"
	}
}

func fizzBuzz(n int) string {
	if n%3 == 0 && n%5 == 0 {
		return "FizzBuzz"
	} else if n%3 == 0 {
		return "Fizz"
	} else if n%5 == 0 {
		return "Buzz"
	} else {
		return strconv.Itoa(n)
	}
}

func isLeapYear(year int) bool {
	return (year%4 == 0 && year%100 != 0) || year%400 == 0
}

func main() {
	for _, marks := range []int{95, 82, 60, 30} {
		fmt.Println(marks, gradeFor(marks))
	}
	for _, n := range []int{15, 9, 10, 7} {
		fmt.Println(n, fizzBuzz(n))
	}
	for _, year := range []int{2024, 2000, 1900, 2023} {
		fmt.Println(year, isLeapYear(year))
	}
}
```

- Each ladder checks from the strictest condition down, so the first true check decides the answer.
- Every branch ends with `return`, so the function stops as soon as one answer is found.
- The last FizzBuzz branch turns the number into text because the function always returns a string. The five versions use `to_string`, `String.valueOf`, `str`, `ToString` and `strconv.Itoa`.
- `isLeapYear` needs no if at all. The condition is already a boolean, so it is returned directly. A year is a leap year when it is divisible by 4 but not by 100, or when it is divisible by 400.
- The main function prints every test. Grades for 95, 82, 60 and 30 are Grade A, Grade B, Grade C and Fail. `fizzBuzz` gives FizzBuzz, Fizz, Buzz and 7 for 15, 9, 10 and 7. This matches the dry run. `isLeapYear` is true for 2024 and 2000 and false for 1900 and 2023.

## 11. Common Mistakes

These are the bugs beginners hit most often with conditionals.

- **Using = instead of ==.** In C++ `if (age = 18)` compiles. It puts 18 into age and is always true. Java, C#, Go and Python reject it for numbers. Fix: use `==` to compare.
- **Wrong order in a ladder.** Putting `marks >= 50` before `marks >= 90` gives 82 a Grade C. Fix: put the strictest or most specific condition first.
- **Chaining a range outside Python.** In C++ `0 = 0 && score <= 100`.
- **Comparing strings with == in Java.** It checks whether both are the same object, not the same text. Fix: use `equals`.
- **Missing braces or wrong indentation.** In C++, Java and C# an if without braces controls only the next single statement. In Python the indentation decides what is inside the if. Fix: always use braces and indent with 4 spaces.
- **Forgetting break in a Java switch.** The program falls through and runs the next case too. Fix: end every case with `break` or `return`.

> **Note:** When a decision goes wrong, print the condition and the values it uses. Seeing true or false next to the real values usually shows the mistake at once.

## 12. When To Use It

Look for these signals in the problem statement.

- The output **depends on a value**. Words such as if and otherwise give it away. So do phrases like only when, at least and at most.
- Inputs fall into **groups or ranges**. A number can be positive, negative or zero. Marks fall into grades.
- A value must be **checked before it is used**. Think of an index inside the array, a divisor that is not zero or an input that is not negative.
- One value is matched against a **list of fixed options**, such as a command or a menu choice.

![Decision chart. If the action depends on a value, use if or if else for two outcomes. Use a switch for one value against fixed options and an else if ladder otherwise.](images/programming-conditionals/12-when-to-use-e6c40069.png)

*Pick the form of conditional from the shape of the decision.*

### Classic Problems

- FizzBuzz, LeetCode 412 (the dry run above)
- Grade from marks (the else if ladder above)
- Leap year check (divisible by 4 and not by 100, or by 400)
- Positive, negative or zero for a number
- Largest of three numbers

## 13. Key Takeaways

- A condition is a true or false value, usually a comparison such as `age >= 18`.
- `if` runs a block only when its condition is true. `else` handles the false case, so exactly one of the two runs.
- An else if ladder checks from top to bottom and runs only the first true branch. So put the strictest condition first.
- Join conditions with and (`&&`), or (`||`) and not (`!`). Use brackets to group them.
- Use `==` to compare and `=` to assign. In Java, compare strings with `equals`.
- Prefer early returns to deep nesting. Use a ternary for a short choice between two values and a switch for one value against fixed options.
- Checking a condition is one quick step, so decisions are cheap. The work inside the chosen branch is what costs time.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Fizz Buzz](https://leetcode.com/problems/fizz-buzz/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/fizz-buzz.md) |
| 2 | [Determine Color of a Chessboard Square](https://leetcode.com/problems/determine-color-of-a-chessboard-square/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/determine-color-of-a-chessboard-square.md) |
| 3 | [Maximum 69 Number](https://leetcode.com/problems/maximum-69-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/maximum-69-number.md) |
