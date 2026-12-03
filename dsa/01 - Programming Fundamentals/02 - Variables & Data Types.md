# Variables & Data Types

*Programming Fundamentals › Variables & Data Types*

> A variable is simply a named box that holds a value. You put something in the box, give the box a name, and then use that name whenever you 

Source: https://algorithmxlr8.io/dsa-topic/programming-variables-data-types

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-variables-data-types-91897a2424f62a246911.mp4)

[![Video lesson](images/programming-variables-data-types/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-variables-data-types-91897a2424f62a246911.mp4)

## Introduction

A **variable** is a named box in memory that holds one value. You give the box a name and put a value inside. Whenever you need that value again, you simply use the name.

Think of labelled jars on a kitchen shelf. The label is the name and what sits inside is the value. The kind of jar decides what it may hold. In code, that kind is called the **data type**.

Every algorithm keeps its state in variables. A running `sum`, the `best` answer so far and the `left` and `right` pointers are all variables. A wrong type causes real interview bugs. An `int` overflows, or a price comes out off by a tiny fraction.

By the end of this doc you will be able to store any value in the right type and avoid the bugs that catch most beginners.

![Four variables. age is an int holding 20 and price is a double holding 19.99. name is a string holding Riya and isActive is a bool holding true.](images/programming-variables-data-types/01-overview-86eea824.png)

*Every variable has a name, a type and a value.*

## 1. The Problem It Solves

A program has to remember values while it runs. Take a small shop bill. One item costs 19.99 and Riya buys 3 of them.

The naive way is to type the raw number wherever you need it. You write 19.99 × 3 for the total. Then you write 19.99 again on the receipt and once more for the tax.

| Situation | Raw numbers everywhere | With a variable |
|---|---|---|
| Price written | 3 times as 19.99 | once as `price = 19.99` |
| Price changes to 24.99 | find and edit 3 places | edit 1 line |
| One place is missed | the bill is wrong | cannot happen |
| Score that grows in a game | impossible as nothing remembers it | `score = score + 5` |

### Why the Naive Way Breaks

Each copy of a raw number is one more chance to forget it. With k copies, one price change costs k edits instead of 1.

It gets worse. Many values are not known when you write the code. A score grows during a game, a sum is built inside a loop and the user types some input. Only a named place in memory can hold such values.

## 2. The Core Idea

Every variable has three parts: a **name** (how you refer to it), a **type** (what kind of value it may hold) and a **value** (what is inside right now).

Putting a value into a variable is called **assignment** and uses the equals sign. In code `=` does not mean "is equal to" as in maths. It means "store the right side into the box on the left".

The computer always works out the right side first with the values stored at that moment. Only then does it write the result into the left side. Say `score` holds 25. The line `score = score + 5` reads 25 and adds 5 to get 30. Then it stores 30 back into `score`.

![score holds 25. It is read and 5 is added to give 30. Then 30 is stored back, so score now holds 30.](images/programming-variables-data-types/02-core-idea-54426c52.png)

*score = score + 5 reads 25, adds 5 and stores 30.*

> 💡 **Right side first, then store into the left.** Reading a variable never changes it. Only an assignment changes what is inside.

Why does the type matter? It tells the computer how many bytes to reserve and which operations make sense. Adding two numbers sums them, but adding two strings joins them. Section 7 shows this.

## 3. Creating a Variable

Creating a variable is called a **declaration**. Giving it its first value is called **initialisation**. You usually do both in one line.

The program below creates the four variables from the overview and prints them.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int age = 20;
    double price = 19.99;
    string name = "Riya";
    bool isActive = true;
    cout << boolalpha << age << " " << price << " " << name << " " << isActive << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int age = 20;
        double price = 19.99;
        String name = "Riya";
        boolean isActive = true;
        System.out.println(age + " " + price + " " + name + " " + isActive);
    }
}
```

**python**

```python
def main():
    age = 20
    price = 19.99
    name = "Riya"
    is_active = True
    print(age, price, name, is_active)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int age = 20;
        double price = 19.99;
        string name = "Riya";
        bool isActive = true;
        Console.WriteLine($"{age} {price} {name} {isActive}");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	var age int = 20
	var price float64 = 19.99
	var name string = "Riya"
	var isActive bool = true
	fmt.Println(age, price, name, isActive)
}
```

It prints `20 19.99 Riya true`. Python and C# write the boolean as `True` with a capital T. C++ prints a bool as 1 or 0 unless you send `boolalpha` to `cout` first.

### Declaring the Type

In C++, Java, C# and Go you write the type yourself. Common types are `int`, `double`, `string` and `bool`. Python works out the type from the value, so `age = 20` is enough.

Go writes the type after the name, as in `var age int = 20`. The short form `age := 20` lets Go infer the type from the value. The rest of this doc uses that short form. C++ `auto` and the `var` keyword in Java and C# also infer the type. Even then the type is fixed once it is chosen.

Each language also needs a place to start. C++ and Go start at a function called `main`. Java and C# start at a `main` method inside a class, and C# spells it `Main`. Python runs the file from top to bottom. Our Python programs put the work in `main` and call it from `if __name__ == "__main__":` at the end.

### How Variables Live in Memory

Memory is like a long wall of numbered lockers. Creating a variable reserves one locker and puts the value inside. Your name is then linked to that locker number.

Reading the variable opens the locker and gives you a copy of the value. Assigning a new value replaces what is inside. You never deal with locker numbers yourself. The name does that for you.

> **Note:** A C++ local variable declared without a value holds leftover garbage. Java and C# refuse to compile if you read it. Python raises a NameError. Go fills it with a zero value (0, empty string or false). So always initialise your variables.

## 4. Changing a Value

A variable can **vary**. You can store a new value at any time, and you can even build the new value from the old one.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 10;
    cout << score << endl;
    score = 25;
    cout << score << endl;
    score = score + 5;
    cout << score << endl;

    int total = 0;
    total += 10;
    total -= 3;
    total *= 2;
    cout << total << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int score = 10;
        System.out.println(score);
        score = 25;
        System.out.println(score);
        score = score + 5;
        System.out.println(score);

        int total = 0;
        total += 10;
        total -= 3;
        total *= 2;
        System.out.println(total);
    }
}
```

**python**

```python
def main():
    score = 10
    print(score)
    score = 25
    print(score)
    score = score + 5
    print(score)

    total = 0
    total += 10
    total -= 3
    total *= 2
    print(total)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = 10;
        Console.WriteLine(score);
        score = 25;
        Console.WriteLine(score);
        score = score + 5;
        Console.WriteLine(score);

        int total = 0;
        total += 10;
        total -= 3;
        total *= 2;
        Console.WriteLine(total);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	score := 10
	fmt.Println(score)
	score = 25
	fmt.Println(score)
	score = score + 5
	fmt.Println(score)

	total := 0
	total += 10
	total -= 3
	total *= 2
	fmt.Println(total)
}
```

Trace the first part line by line. The table shows `score` after each line runs.

| Line | Code | Right side gives | score after |
|---|---|---|---|
| 1 | `score = 10` | 10 | 10 |
| 2 | `score = 25` | 25 | 25 (the old 10 is gone) |
| 3 | `score = score + 5` | 25 + 5 = 30 | 30 |

![score goes from 10 to 25 when 25 is assigned. Then it goes from 25 to 30 with score = score + 5.](images/programming-variables-data-types/03-score-steps-21e25429.png)

*Each assignment replaces the value. The last one builds on the old value.*

Line 3 surprises many beginners. In maths, score = score + 5 has no solution. In code it is an instruction to read 25, add 5 and store 30.

### Shortcut Updates

Updating a variable from its own value is so common that every language has a shortcut called **compound assignment** (Python calls it augmented assignment). `total += 10` means `total = total + 10`. The shortcuts `-=`, `*=` and `/=` work the same way.

| Line | Code | Same as | total after |
|---|---|---|---|
| 1 | `total = 0` | start | 0 |
| 2 | `total += 10` | total = total + 10 | 0 + 10 = 10 |
| 3 | `total -= 3` | total = total − 3 | 10 − 3 = 7 |
| 4 | `total *= 2` | total = total × 2 | 7 × 2 = 14 |

![total starts at 0. It becomes 10 after += 10, 7 after -= 3 and 14 after *= 2.](images/programming-variables-data-types/04-total-steps-18819966.png)

*Each shortcut reads total, changes it and stores it back.*

The program prints 10, 25, 30 and 14 on separate lines. These match both tables.

> **Note:** You will see `+=` in almost every loop. `sum += arr[i]` builds a running total one element at a time.

## 5. Common Data Types

A **data type** is the kind of value a variable holds. Five kinds cover almost everything in DSA.

| Kind | Holds | Example | C++, Java, C# | Python | Go |
|---|---|---|---|---|---|
| Integer | whole numbers | 42, −7, 0 | int | int | int |
| Decimal | numbers with a fraction | 3.14, 19.99 | double | float | float64 |
| Character | one symbol | 'A', '9' | char | str of length 1 | byte or rune |
| Boolean | true or false | true, false | bool (Java: boolean) | bool | bool |
| String | text of any length | "hello" | string (Java: String) | str | string |

- **Integer** is for counts, ages, indexes and lengths. It has no decimal point.
- **Decimal** is for prices, averages and distances. It is also called a **floating point** number. A `double` keeps about 15 to 16 significant digits.
- **Character** holds exactly one letter, digit or symbol in single quotes. Python has no separate character type. In Python one letter is just a string of length 1.
- **Boolean** holds only true or false. It is the result of every comparison and the input of every if.
- **String** is a sequence of characters in double quotes. It is used for names, words and whole lines of input.

### Booleans in Action

You combine booleans with **and** (true only if both are true), **or** (true if at least one is true) and **not** (flips the value).

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    bool isRaining = true;
    bool hasUmbrella = false;
    cout << boolalpha;
    cout << (isRaining && hasUmbrella) << endl;
    cout << (isRaining || hasUmbrella) << endl;
    cout << !isRaining << endl;
    cout << (5 > 3) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        boolean isRaining = true;
        boolean hasUmbrella = false;
        System.out.println(isRaining && hasUmbrella);
        System.out.println(isRaining || hasUmbrella);
        System.out.println(!isRaining);
        System.out.println(5 > 3);
    }
}
```

**python**

```python
def main():
    is_raining = True
    has_umbrella = False
    print(is_raining and has_umbrella)
    print(is_raining or has_umbrella)
    print(not is_raining)
    print(5 > 3)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        bool isRaining = true;
        bool hasUmbrella = false;
        Console.WriteLine(isRaining && hasUmbrella);
        Console.WriteLine(isRaining || hasUmbrella);
        Console.WriteLine(!isRaining);
        Console.WriteLine(5 > 3);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	isRaining := true
	hasUmbrella := false
	fmt.Println(isRaining && hasUmbrella)
	fmt.Println(isRaining || hasUmbrella)
	fmt.Println(!isRaining)
	fmt.Println(5 > 3)
}
```

| Expression | Value | Why |
|---|---|---|
| isRaining and hasUmbrella | false | hasUmbrella is false |
| isRaining or hasUmbrella | true | isRaining is true |
| not isRaining | false | flips true |
| 5 > 3 | true | a comparison gives a bool |

C++, Java, C# and Go write these as `&&`, `||` and `!`. Python uses the plain words `and`, `or` and `not`. Like C#, it prints `True` and `False` with capitals.

> 💡 Every if statement you write is checking a boolean, so a comparison such as `5 > 3` is just a value that is true or false.

## 6. Integers and Their Limits

A number type has a fixed size in memory, so it can only hold values up to a limit. A **bit** is one binary digit. 32 bits give 2³² different values, and half of them are negative.

| Type | Size | Range |
|---|---|---|
| int (C++, Java, C#), int32 (Go) | 32 bits | −2,147,483,648 to 2,147,483,647 (about ±2.1 × 10⁹) |
| long long (C++), long (Java, C#), int64 (Go) | 64 bits | about ±9.2 × 10¹⁸ |
| int (Python) | grows as needed | no fixed limit |
| double | 64 bits | about ±1.8 × 10³⁰⁸ with 15 to 16 significant digits |

C++ `int` is 32 bits on every common compiler. In Go a plain `int` is 64 bits on 64 bit machines. To see the 32 bit limit in Go, you use `int32`.

### Overflow

When a result goes past the limit, it **overflows**. In Java, C# and Go the value wraps around. So 2,147,483,647 + 1 in a 32 bit int becomes −2,147,483,648. In C++ signed overflow is **undefined behaviour**. The program may print any number or misbehave in other ways.

![2,147,483,647 plus 1 wraps to −2,147,483,648 in an int but gives 2,147,483,648 in a long](images/programming-variables-data-types/05-overflow-d8419176.png)

*The same + 1 is wrong in a 32 bit int and correct in a 64 bit long.*

Here is a classic case. Take `a = 100000` and `b = 100000`. Their product is 10,000,000,000 (10¹⁰), which is far above 2,147,483,647. Java computes `a * b` as 1,410,065,408. That is a wrong number, and you get no warning.

The fix is to turn one side into a 64 bit number before multiplying, so the multiplication itself happens in 64 bits.

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <cmath>
using namespace std;

int main() {
    int a = 100000;
    int b = 100000;
    long long product = (long long)a * b;
    cout << product << endl;

    double x = 0.1;
    double y = 0.2;
    cout << setprecision(17) << x + y << endl;
    cout << boolalpha << (x + y == 0.3) << endl;
    cout << (fabs(x + y - 0.3) < 1e-9) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int a = 100000;
        int b = 100000;
        long product = (long) a * b;
        System.out.println(product);

        double x = 0.1;
        double y = 0.2;
        System.out.println(x + y);
        System.out.println(x + y == 0.3);
        System.out.println(Math.abs(x + y - 0.3) < 1e-9);
    }
}
```

**python**

```python
def main():
    a = 100000
    b = 100000
    product = a * b
    print(product)

    x = 0.1
    y = 0.2
    print(x + y)
    print(x + y == 0.3)
    print(abs(x + y - 0.3) < 1e-9)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = 100000;
        int b = 100000;
        long product = (long)a * b;
        Console.WriteLine(product);

        double x = 0.1;
        double y = 0.2;
        Console.WriteLine(x + y);
        Console.WriteLine(x + y == 0.3);
        Console.WriteLine(Math.Abs(x + y - 0.3) < 1e-9);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func main() {
	var a int32 = 100000
	var b int32 = 100000
	product := int64(a) * int64(b)
	fmt.Println(product)

	x := 0.1
	y := 0.2
	fmt.Println(x + y)
	fmt.Println(x+y == 0.3)
	fmt.Println(math.Abs(x+y-0.3) < 1e-9)
}
```

It prints 10000000000 and then 0.30000000000000004. After that it prints false and true (Python and C# write False and True). Python needs no cast because its integers never overflow. Go uses `int32` to show the same 32 bit limit.

> 💡 **Cast before you multiply.** `(long long)a * b` is correct. `(long long)(a * b)` is still wrong, because the overflow already happened inside the brackets.

### Why Decimals Can Be Imprecise

A double stores numbers in binary. You cannot write 1/3 exactly in decimal (0.3333...). In the same way, 0.1 and 0.2 cannot be written exactly in binary. Each one is stored as the nearest possible value.

These tiny errors add up. `x + y` gives 0.30000000000000004, so `x + y == 0.3` is false. Compare decimals with a small tolerance instead. `abs(x + y − 0.3) < 1e-9` is true. Here 1e-9 means 0.000000001.

C++ needs `setprecision(17)` to show the error. By default `cout` prints only 6 significant digits, so it would show 0.3. The Go code uses variables on purpose. If you write `0.1 + 0.2` with plain constants, Go adds them exactly at compile time and prints 0.3.

> **Note:** For money, store whole paise (or cents) in an integer. So ₹19.99 becomes 1999 paise. Integers are exact, so the bill is never off by a fraction. Section 11 does exactly this.

## 7. Strings and Characters

A **string** is a sequence of characters in double quotes. Each character sits at an **index**, which is its position counted from 0. In "Riya" the R is at index 0 and the a is at index 3.

Joining strings with + is called **concatenation**. The **length** of a string is its number of characters, spaces included.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string first = "Riya";
    string last = "Sharma";
    string full = first + " " + last;
    cout << full << endl;
    cout << full.length() << endl;
    cout << full[0] << endl;

    string a = "5";
    int b = 5;
    cout << a + a << endl;
    cout << b + b << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String first = "Riya";
        String last = "Sharma";
        String full = first + " " + last;
        System.out.println(full);
        System.out.println(full.length());
        System.out.println(full.charAt(0));

        String a = "5";
        int b = 5;
        System.out.println(a + a);
        System.out.println(b + b);
    }
}
```

**python**

```python
def main():
    first = "Riya"
    last = "Sharma"
    full = first + " " + last
    print(full)
    print(len(full))
    print(full[0])

    a = "5"
    b = 5
    print(a + a)
    print(b + b)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        string first = "Riya";
        string last = "Sharma";
        string full = first + " " + last;
        Console.WriteLine(full);
        Console.WriteLine(full.Length);
        Console.WriteLine(full[0]);

        string a = "5";
        int b = 5;
        Console.WriteLine(a + a);
        Console.WriteLine(b + b);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	first := "Riya"
	last := "Sharma"
	full := first + " " + last
	fmt.Println(full)
	fmt.Println(len(full))
	fmt.Println(string(full[0]))

	a := "5"
	b := 5
	fmt.Println(a + a)
	fmt.Println(b + b)
}
```

![Riya has 4 characters. Adding a space makes 5. Adding Sharma gives Riya Sharma with 11 characters.](images/programming-variables-data-types/06-concat-2429c576.png)

*4 + 1 + 6 = 11 characters.*

`first` has 4 characters. The space adds 1 and `last` adds 6, so `full` has 4 + 1 + 6 = 11 characters. `full[0]` is the first character, which is R.

Go needs `string(full[0])` because indexing a Go string gives a byte. A byte on its own would print as the number 82. Go's `len` also counts bytes. For plain English letters that is the same as the number of characters.

### Text vs Numbers

The string "5" and the number 5 look the same to you, but not to the computer. The + sign joins strings but adds numbers.

![Text 5 plus text 5 is joined into 55, while number 5 plus number 5 is added to 10](images/programming-variables-data-types/07-text-vs-number-1c7390e0.png)

*Same symbols but different types give different results.*

So `a + a` prints 55 and `b + b` prints 10. This is the most common surprise when you read input, because input always arrives as text.

> 💡 When maths gives a strange result, check the type: is it really a number, or text that only looks like one?

> **Note:** In Java, C#, Go and Python strings are **immutable**. They cannot be changed in place, so every + builds a brand new string. A C++ `std::string` can be changed in place.

## 8. Converting Between Types

Changing a value from one type to another is called **type conversion** or **casting**. You need it all the time because input arrives as text.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string ageText = "20";
    int age = stoi(ageText);
    cout << age + 5 << endl;

    double rating = 3.99;
    cout << (int)rating << endl;

    string back = to_string(age);
    cout << back + "1" << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String ageText = "20";
        int age = Integer.parseInt(ageText);
        System.out.println(age + 5);

        double rating = 3.99;
        System.out.println((int) rating);

        String back = String.valueOf(age);
        System.out.println(back + "1");
    }
}
```

**python**

```python
def main():
    age_text = "20"
    age = int(age_text)
    print(age + 5)

    rating = 3.99
    print(int(rating))

    back = str(age)
    print(back + "1")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        string ageText = "20";
        int age = int.Parse(ageText);
        Console.WriteLine(age + 5);

        double rating = 3.99;
        Console.WriteLine((int)rating);

        string back = age.ToString();
        Console.WriteLine(back + "1");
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

func main() {
	ageText := "20"
	age, _ := strconv.Atoi(ageText)
	fmt.Println(age + 5)

	rating := 3.99
	fmt.Println(int(rating))

	back := strconv.Itoa(age)
	fmt.Println(back + "1")
}
```

| Conversion | C++ | Java | Python | C# | Go |
|---|---|---|---|---|---|
| text to int | stoi(s) | Integer.parseInt(s) | int(s) | int.Parse(s) | strconv.Atoi(s) |
| double to int | (int)x | (int) x | int(x) | (int)x | int(x) |
| int to text | to_string(n) | String.valueOf(n) | str(n) | n.ToString() | strconv.Itoa(n) |

![Text 20 becomes the int 20, and adding 5 gives 25. The double 3.99 cast to int becomes 3.](images/programming-variables-data-types/08-convert-1af03269.png)

*Text becomes a number. A cast to int cuts off the decimals.*

The output is 25, 3 and 201. The last line proves that `back` is text. "20" + "1" joins to "201" instead of adding up to 21.

Go's `strconv.Atoi` returns two values, the number and an error. The code ignores the error with `_` because "20" is valid. Code that reads real input should check it.

### Casting Cuts and Does Not Round

Turning a double into an int drops the fraction. So 3.99 becomes 3, not 4. It cuts towards zero, so −3.99 becomes −3.

When you want the nearest whole number, use a rounding function. It is `round` in C++ and Python, `Math.round` in Java, `Math.Round` in C# and `math.Round` in Go.

### Static and Dynamic Typing

C++, Java, C# and Go are **statically typed**. A variable's type is fixed when you declare it. If `x` is an int, the compiler rejects `x = "hello"` before the program ever runs.

Python is **dynamically typed**. The type belongs to the value, not to the name. After `x = 5` you may write `x = "hello"`. A type mistake shows up only when that line runs.

| Style | Languages | x = 5 then x = "hello" | Type mistakes found |
|---|---|---|---|
| Static | C++, Java, C#, Go | compile error | before the program runs |
| Dynamic | Python | allowed | only while it runs |

> 💡 Neither style is better. Static typing catches errors early. Dynamic typing gives shorter and more flexible code.

## 9. Swapping Two Variables

Swapping means each of two variables ends up with the other's value. Sorting algorithms swap all the time.

The naive try is `a = b` and then `b = a`, and it fails. After the first line both hold 2 and the 1 is lost. A third variable called `temp` keeps the old value safe.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 1;
    int b = 2;
    int temp = a;
    a = b;
    b = temp;
    cout << a << " " << b << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int a = 1;
        int b = 2;
        int temp = a;
        a = b;
        b = temp;
        System.out.println(a + " " + b);
    }
}
```

**python**

```python
def main():
    a = 1
    b = 2
    temp = a
    a = b
    b = temp
    print(a, b)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = 1;
        int b = 2;
        int temp = a;
        a = b;
        b = temp;
        Console.WriteLine($"{a} {b}");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	a := 1
	b := 2
	temp := a
	a = b
	b = temp
	fmt.Println(a, b)
}
```

### Save a in temp

`temp = a` copies 1 into `temp`. Now a = 1, b = 2 and temp = 1.

![a holds 1 and b holds 2. temp now holds 1.](images/programming-variables-data-types/09-swap-1-6a0ae94b.png)

*temp = a copies the 1 to safety.*

### Copy b into a

`a = b` overwrites `a` with 2. The old 1 is gone from `a`, but `temp` still has it.

![a now holds 2 and b holds 2. temp holds 1.](images/programming-variables-data-types/10-swap-2-0d99e1ff.png)

*After a = b both hold 2. temp still remembers 1.*

### Copy temp into b

`b = temp` puts 1 into `b`. Now a = 2 and b = 1, so the values are swapped.

![a holds 2 and b now holds 1. temp holds 1.](images/programming-variables-data-types/11-swap-3-b2410932.png)

*After b = temp we have a = 2 and b = 1. The swap is done.*

| Step | Code | a | b | temp |
|---|---|---|---|---|
| 0 | start | 1 | 2 | none |
| 1 | `temp = a` | 1 | 2 | 1 |
| 2 | `a = b` | 2 | 2 | 1 |
| 3 | `b = temp` | 2 | 1 | 1 |

The program prints `2 1`.

> **Note:** Some languages do the same in one line. C++ has `swap(a, b)`. Python and Go write `a, b = b, a`. C# writes `(a, b) = (b, a)`. Java has no swap for two plain variables, so the temp version is the standard there.

## 10. Constants and Scope

A **constant** is a variable whose value must never change after it is set. The days in a week and the modulus 1,000,000,007 used in many problems are good examples. The compiler stops you if you try to change a constant.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    const int DAYS_IN_WEEK = 7;
    int weeks = 3;
    int days = weeks * DAYS_IN_WEEK;
    cout << days << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        final int DAYS_IN_WEEK = 7;
        int weeks = 3;
        int days = weeks * DAYS_IN_WEEK;
        System.out.println(days);
    }
}
```

**python**

```python
def main():
    DAYS_IN_WEEK = 7
    weeks = 3
    days = weeks * DAYS_IN_WEEK
    print(days)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        const int DaysInWeek = 7;
        int weeks = 3;
        int days = weeks * DaysInWeek;
        Console.WriteLine(days);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	const daysInWeek = 7
	weeks := 3
	days := weeks * daysInWeek
	fmt.Println(days)
}
```

It prints 21 because 3 × 7 = 21. C++, C# and Go use `const` and Java uses `final`. Python has no real constants. A name in capitals such as `DAYS_IN_WEEK` tells readers not to change it. By convention C# names constants in PascalCase and Go uses camelCase.

### Naming Variables Well

- Prefer clear names. `totalPrice` is better than `tp`.
- Start with a letter or an underscore. After that use letters, digits or underscores. A name cannot have spaces or start with a digit.
- Names are case sensitive, so `score` and `Score` are two different variables.
- Keep to one style. Java, C# and Go use camelCase (`userName`). Python uses snake_case (`user_name`). This doc uses camelCase in C++ too.
- Use single letters like `i` and `j` only for short loop counters.
- Never let a name lie. A value of 3.99 should not be called `pi`.

### Scope

The **scope** of a variable is the part of the code where its name can be used. In C++, Java, C# and Go a variable made inside a pair of braces `{ }` lives only until the closing brace.

Python is looser. A variable made inside an if or a loop is still visible later in the same function. But a variable made inside a function is not visible outside it.

> 💡 If the compiler says a name is not defined, the variable may still exist. It is just not in scope where you are using it.

## 11. Code Implementation

This program puts every idea together. It works out Riya's bill for 3 items at ₹19.99 each plus ₹5 delivery. Money is kept in whole paise so the result is exact.

Python uses snake_case names such as `price_in_paise`. The other languages use camelCase.

**cpp**

```cpp
#include <cstdio>
#include <string>
using namespace std;

int main() {
    string name = "Riya";
    int priceInPaise = 1999;
    int quantity = 3;
    int totalInPaise = priceInPaise * quantity;
    totalInPaise += 500;
    bool isBigOrder = totalInPaise >= 5000;
    int rupees = totalInPaise / 100;
    int paise = totalInPaise % 100;
    printf("%s pays %d.%02d\n", name.c_str(), rupees, paise);
    printf("big order %s\n", isBigOrder ? "true" : "false");
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String name = "Riya";
        int priceInPaise = 1999;
        int quantity = 3;
        int totalInPaise = priceInPaise * quantity;
        totalInPaise += 500;
        boolean isBigOrder = totalInPaise >= 5000;
        int rupees = totalInPaise / 100;
        int paise = totalInPaise % 100;
        System.out.printf("%s pays %d.%02d%n", name, rupees, paise);
        System.out.println("big order " + isBigOrder);
    }
}
```

**python**

```python
def main():
    name = "Riya"
    price_in_paise = 1999
    quantity = 3
    total_in_paise = price_in_paise * quantity
    total_in_paise += 500
    is_big_order = total_in_paise >= 5000
    rupees = total_in_paise // 100
    paise = total_in_paise % 100
    print(f"{name} pays {rupees}.{paise:02d}")
    print("big order", is_big_order)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        string name = "Riya";
        int priceInPaise = 1999;
        int quantity = 3;
        int totalInPaise = priceInPaise * quantity;
        totalInPaise += 500;
        bool isBigOrder = totalInPaise >= 5000;
        int rupees = totalInPaise / 100;
        int paise = totalInPaise % 100;
        Console.WriteLine($"{name} pays {rupees}.{paise:D2}");
        Console.WriteLine($"big order {isBigOrder}");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	name := "Riya"
	priceInPaise := 1999
	quantity := 3
	totalInPaise := priceInPaise * quantity
	totalInPaise += 500
	isBigOrder := totalInPaise >= 5000
	rupees := totalInPaise / 100
	paise := totalInPaise % 100
	fmt.Printf("%s pays %d.%02d\n", name, rupees, paise)
	fmt.Println("big order", isBigOrder)
}
```

- `priceInPaise = 1999` stores ₹19.99 as an int, so there is no floating point error.
- `totalInPaise = priceInPaise * quantity` gives 1999 × 3 = 5997. Then `+= 500` adds ₹5 delivery to make 6497.
- `isBigOrder = totalInPaise >= 5000` stores the result of a comparison in a bool. Since 6497 ≥ 5000, it is true.
- `totalInPaise / 100` is **integer division**. Dividing two ints drops the fraction, so 6497 / 100 = 64. In Python `/` always gives a float (64.97), so Python uses `//` for the same result.
- `totalInPaise % 100` is the remainder, which is 97 paise. The format `%02d` pads it to two digits, so 5 paise would print as 05. C# writes this as `D2` and Python as `02d`.
- The output is `Riya pays 64.97` and `big order true` (True in Python and C#).

| Step | Variable | Value | Type |
|---|---|---|---|
| 1 | name | "Riya" | string |
| 2 | priceInPaise | 1999 | int |
| 3 | quantity | 3 | int |
| 4 | totalInPaise | 1999 × 3 = 5997 | int |
| 5 | totalInPaise | 5997 + 500 = 6497 | int |
| 6 | isBigOrder | 6497 ≥ 5000 → true | bool |
| 7 | rupees | 6497 / 100 = 64 | int |
| 8 | paise | 6497 % 100 = 97 | int |

## 12. Time and Space Complexity

Variables are the cheapest thing in a program. Strings are the one exception, because their cost grows with their length.

| Operation | Time | Space | Why |
|---|---|---|---|
| Create, read or assign an int, double, bool or char | O(1) | O(1) | fixed size of 1 to 8 bytes |
| Swap two variables with temp | O(1) | O(1) | three assignments and one extra variable |
| Convert between int and text | O(d) | O(d) | d is the number of digits |
| Copy a string of length n | O(n) | O(n) | every character is copied |
| Join strings of lengths n and m | O(n + m) | O(n + m) | a new string is built |

A program that keeps only a fixed number of number variables uses O(1) extra space. That is what "constant space" means in an interview answer.

Watch out when you build a string with += inside a loop. Strings in Java, C#, Go and Python are immutable. So each += may copy the whole string built so far, and n appends can cost O(n²).

Use `StringBuilder` in Java and C# and `strings.Builder` in Go. In Python, collect the parts in a list and join them with `"".join(parts)`. In C++ `+=` on a `std::string` adds in place and is fast.

## 13. Common Mistakes

These are the bugs beginners hit most often with variables and types.

- **Using a variable before giving it a value.** In C++ it holds garbage, so results look random. Fix: initialise every variable when you declare it, as in `int sum = 0;`.
- **Integer overflow.** 100000 × 100000 does not fit in an int. Fix: use a 64 bit type and cast before multiplying, as in `(long long)a * b`.
- **Mixing text and numbers.** "5" + "5" gives "55", not 10. Fix: convert the input before doing maths. Use `stoi`, `Integer.parseInt`, `int()`, `int.Parse` or `strconv.Atoi`.
- **Expecting a cast to round.** `(int)3.99` is 3. Fix: call a rounding function when you want the nearest whole number.
- **Comparing decimals with ==.** `0.1 + 0.2 == 0.3` is false. Fix: check `abs(x − y) < 1e-9`, or keep money in whole paise.
- **Surprise integer division.** In C++, Java, C# and Go `7 / 2` is 3 because both sides are ints. Fix: make one side a double. Then `7 / 2.0` gives 3.5. In Python `7 / 2` is already 3.5 and `7 // 2` is 3.

## 14. When To Use It

Choosing a type is the first decision for every variable. Look for these signals in a problem statement.

- Counts, indexes, lengths and numbers of steps → **int**.
- Values that can pass about 2 × 10⁹, such as a sum of 10⁵ numbers each up to 10⁹ or the product of two values below 1,000,000,007 → **long long** (C++), **long** (Java, C#) or **int64** (Go).
- Prices, averages, ratios and distances → **double**. Use whole paise when money must be exact.
- Yes or no states such as found, visited or isValid → **bool**.
- Names, words and lines of input → **string**. One letter or digit → **char**.
- A fixed number used many times, such as a modulus or a board size → a **constant**.

![Decision chart. Whole numbers that stay below about 2 × 10⁹ use int and larger ones use a 64 bit type. Fractions use double and yes or no uses bool. Everything else uses string or char.](images/programming-variables-data-types/12-choose-type-cfa7f4a2.png)

*Ask these questions in order to pick a type.*

### Classic Problems

- Reverse Integer, LeetCode 7 (the answer must stay inside the 32 bit int range)
- String to Integer (atoi), LeetCode 8 (turn text into a number and clamp it to the int range)
- Sqrt(x), LeetCode 69 (`mid * mid` overflows an int, so it needs a 64 bit type)
- Reverse String, LeetCode 344 (swap two characters with a temp variable)
- Fizz Buzz, LeetCode 412 (turn numbers into text)

## 15. Key Takeaways

- A variable is a named place in memory with a name, a type and a value.
- `=` means store. The right side is worked out first and then saved into the left, so `score = score + 5` turns 25 into 30.
- The five everyday types are `int`, `double`, `char`, `bool` and `string`. The type decides the size and which operations make sense.
- A 32 bit int stops at 2,147,483,647. Use a 64 bit type and cast before multiplying when values can pass about 2 × 10⁹.
- Doubles are approximate. Never compare them with ==, and keep money in whole paise.
- Text and numbers are different, so "5" + "5" is "55". Convert input before doing maths. Remember that a cast to int cuts off the fraction.
- Swap with a temp variable and mark fixed values as constants. Choose names that say what the value means.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Convert Integer to the Sum of Two No-Zero Integers](https://leetcode.com/problems/convert-integer-to-the-sum-of-two-no-zero-integers/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Programming%20Fundamentals/convert-integer-to-the-sum-of-two-no-zero-integers.md) |
| 2 | [Defanging an IP Address](https://leetcode.com/problems/defanging-an-ip-address/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Programming%20Fundamentals/defanging-an-ip-address.md) |
| 3 | [To Lower Case](https://leetcode.com/problems/to-lower-case/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Programming%20Fundamentals/to-lower-case.md) |
