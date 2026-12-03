# Operators

*Programming Fundamentals › Operators*

> Operators are the symbols that actually do something with values. They add numbers, compare them, and combine true and false. Operators are what 

Source: https://algorithmxlr8.io/dsa-topic/programming-operators

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-operators-453796f604a00e60d99c.mp4)

[![Video lesson](images/programming-operators/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-operators-453796f604a00e60d99c.mp4)

## Introduction

An **operator** is a symbol such as `+`, `>` or `&&` that takes one or more values and produces a new value. The values it works on are called **operands**.

Think of a calculator. The number keys give you the values and the keys + − × ÷ are the operators. Without them the calculator could show numbers but never work anything out.

Every DSA solution is built from operators. You use them to add to a running total, to check `i < n` in a loop and to find a middle index with `(low + high) / 2`. Even a simple test for an even number needs `%`. Interviewers also like the traps hidden in them, such as integer division and the remainder of negative numbers.

By the end of this doc you will be able to read any expression and work out its value by hand, just as the computer does.

![Operators do three jobs. + - * / % compute a value. == < > && || ask true or false. = += -= store a value.](images/programming-operators/01-overview-699019e1.png)

*Most operators do one of three jobs. They compute a value, ask a true or false question or store a value.*

## 1. The Problem It Solves

Here is our starting problem. Take `n = 47` and answer two questions. **Is n even?** And **what is its last digit?**

### The Naive Way

Without the right operator you could only subtract again and again. To find the last digit, keep subtracting 10 while the number is 10 or more. What is left is the last digit.

![Subtracting 10 from 47 again and again gives 37, 27, 17 and then 7. 7 is below 10, so the last digit is 7 after 4 subtractions.](images/programming-operators/02-naive-last-digit-2c6c8750.png)

*Repeated subtraction finds the last digit 7. Even for 47 it needs 4 steps.*

To test for even, you would subtract 2 again and again. 47 becomes 45, then 43 and so on. After 23 subtractions only 1 is left. A leftover of 0 means even and a leftover of 1 means odd. So 47 is odd.

### Why the Naive Way Is Slow

The number of steps grows with n. For n = 1,000,000,000 the last digit takes 100 million subtractions and the even test takes 500 million. That is O(n) work for a question that should take one step.

The fix is the remainder operator `%`. `47 % 2` is 1, so 47 is odd. `47 % 10` is 7, which is the last digit. Each answer takes one operation, which is O(1).

## 2. The Core Idea

An operator takes its operands and turns them into one new value. Any piece of code that produces a value, such as `47 % 10`, is called an **expression**.

![The operands 47 and 10 go into the operator %, which produces the value 7](images/programming-operators/03-core-idea-eebba3bf.png)

*Two operands go in and one value comes out.*

Why is this so powerful? The value of an expression can go anywhere a value is allowed. You can store it in a variable, print it, compare it or put it inside a bigger expression. That is how a few small operators combine into any logic you need.

Each operator gives one kind of value. Arithmetic operators give a number. Comparison and logical operators give a **boolean**, a value that is either true or false. Assignment operators store a value in a variable.

An expression can have several operators. The language then follows fixed rules called **precedence** to decide which one runs first. It is just like doing multiplication before addition in school maths. Section 8 covers these rules.

> 💡 **An operator turns operands into one value.** Once you know what kind of value it gives and when it runs, you can read any expression.

> **Note:** Every code block in this doc is a complete program, so you can press Run and see the output yourself. Python uses snake_case names such as `is_sunny`.

## 3. Arithmetic Operators

**Arithmetic operators** do everyday maths. Their operands are numbers and their result is a number.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| `+` | Addition | `7 + 3` | 10 |
| `-` | Subtraction | `7 - 3` | 4 |
| `*` | Multiplication | `7 * 3` | 21 |
| `/` | Division | `7 / 3` | 2 in C++, Java, C# and Go   2.333... in Python |
| `%` | Remainder (modulo) | `7 % 3` | 1 |

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << 7 + 3 << endl;
    cout << 7 - 3 << endl;
    cout << 7 * 3 << endl;
    cout << 7 % 3 << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println(7 + 3);
        System.out.println(7 - 3);
        System.out.println(7 * 3);
        System.out.println(7 % 3);
    }
}
```

**python**

```python
if __name__ == "__main__":
    print(7 + 3)
    print(7 - 3)
    print(7 * 3)
    print(7 % 3)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine(7 + 3);
        Console.WriteLine(7 - 3);
        Console.WriteLine(7 * 3);
        Console.WriteLine(7 % 3);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println(7 + 3)
	fmt.Println(7 - 3)
	fmt.Println(7 * 3)
	fmt.Println(7 % 3)
}
```

Addition, subtraction and multiplication work exactly as in maths. All five languages print 10, 4, 21 and 1.

The minus sign has a second job. Written before a single value, it makes that value negative. That is why `3 - -2` is allowed and equals 5.

### The Division Trap

C++, Java, C# and Go do **integer division** when both operands are whole numbers. They keep the whole part and throw the fraction away. So `7 / 3` is 2 and not 2.333.

If at least one operand is a decimal, as in `7 / 3.0`, every language gives 2.333... In Python, `/` always gives a decimal and `//` does whole number division.

![With two int operands 7 / 3 gives 2 in C++, Java, C# and Go. Python gives 2.333... Every language gives 2.333... when one side is 3.0.](images/programming-operators/04-division-f89c0569.png)

*Two whole numbers divide to a whole number in C++, Java, C# and Go.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << 7 / 3 << endl;
    cout << 7 / 3.0 << endl;
    cout << -7 / 3 << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println(7 / 3);
        System.out.println(7 / 3.0);
        System.out.println(-7 / 3);
    }
}
```

**python**

```python
if __name__ == "__main__":
    print(7 / 3)
    print(7 // 3)
    print(-7 // 3)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine(7 / 3);
        Console.WriteLine(7 / 3.0);
        Console.WriteLine(-7 / 3);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println(7 / 3)
	fmt.Println(7 / 3.0)
	fmt.Println(-7 / 3)
}
```

In C++, Java, C# and Go the three lines print 2, 2.333... and -2. Python prints 2.333..., 2 and -3. C++ shows only 6 digits, so its second line is 2.33333.

Negative numbers show a real difference. C++, Java, C# and Go cut the fraction towards zero. So `-7 / 3` is -2 there. Python's `//` rounds down towards minus infinity, so `-7 // 3` is -3.

> 💡 **Missing decimals almost always mean integer division.** When you need the fraction, make one operand a decimal as in `7 / 3.0` or `(double) a / b`.

> **Note:** An `int` in C++, Java and C# holds at most 2,147,483,647. `100000 * 100000` is 10 billion, so it **overflows** and gives a wrong number. Use `long long`, `long` or `int64` for big results. Python integers never overflow. Go's `int` is 64 bits on modern machines.

## 4. The Modulo Operator

The **modulo** operator `%` gives the **remainder**. That is what is left after you take out as many whole groups as fit.

For `10 % 3`, three groups of 3 fit into 10 and use 9. The remainder is 10 − 9 = 1.

![Three groups of 3 use 9 out of 10, and 10 - 9 leaves the remainder 1](images/programming-operators/05-modulo-9ca528ae.png)

*10 % 3 = 1 because 3 groups of 3 use 9 and 1 is left.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << 10 % 3 << endl;
    cout << 12 % 4 << endl;
    cout << 47 % 2 << endl;
    cout << 47 % 10 << endl;
    cout << -7 % 3 << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println(10 % 3);
        System.out.println(12 % 4);
        System.out.println(47 % 2);
        System.out.println(47 % 10);
        System.out.println(-7 % 3);
    }
}
```

**python**

```python
if __name__ == "__main__":
    print(10 % 3)
    print(12 % 4)
    print(47 % 2)
    print(47 % 10)
    print(-7 % 3)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine(10 % 3);
        Console.WriteLine(12 % 4);
        Console.WriteLine(47 % 2);
        Console.WriteLine(47 % 10);
        Console.WriteLine(-7 % 3);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println(10 % 3)
	fmt.Println(12 % 4)
	fmt.Println(47 % 2)
	fmt.Println(47 % 10)
	fmt.Println(-7 % 3)
}
```

The first four lines print 1, 0, 1 and 7 in every language. The last line is different. `-7 % 3` prints -1 in C++, Java, C# and Go but 2 in Python. In those four languages the remainder takes the sign of the left operand. In Python it takes the sign of the right operand.

### Why It Matters So Much

- **Even or odd**: `n % 2 == 0` means n is even. `47 % 2` is 1, so 47 is odd.
- **Last digit**: `n % 10` is the last digit, so `47 % 10` is 7. `n / 10` (`n // 10` in Python) drops that digit and leaves 4.
- **Divisibility**: `a % b == 0` means b divides a evenly, as in `12 % 4` = 0.
- **Wrap around**: for i ≥ 0, `i % n` is always between 0 and n − 1. So it keeps an index inside an array of size n.

![Array 10, 20, 30, 40 of size 4. With i % 4 index 4 maps to 0, 5 to 1, 6 to 2 and 7 to 3.](images/programming-operators/06-modulo-cycle-2eab8977.png)

*i % 4 wraps any index back into 0 to 3, so i = 5 lands on 20.*

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> arr = {10, 20, 30, 40};
    int n = arr.size();
    int i = 5;
    cout << arr[i % n] << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] arr = {10, 20, 30, 40};
        int n = arr.length;
        int i = 5;
        System.out.println(arr[i % n]);
    }
}
```

**python**

```python
if __name__ == "__main__":
    arr = [10, 20, 30, 40]
    n = len(arr)
    i = 5
    print(arr[i % n])
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] arr = { 10, 20, 30, 40 };
        int n = arr.Length;
        int i = 5;
        Console.WriteLine(arr[i % n]);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	arr := []int{10, 20, 30, 40}
	n := len(arr)
	i := 5
	fmt.Println(arr[i%n])
}
```

Here `n = 4` and `i = 5`. `5 % 4` is 1, so the code prints `arr[1]`. That value is 20. Circular arrays and round robin turns are coded this way.

> 💡 **Think of `%` when you see "even or odd", "last digit", "divisible by", "every k-th" or "wrap around".**

> **Note:** To test for odd, write `n % 2 != 0` and not `n % 2 == 1`. For n = -7 the remainder is -1 in C++, Java, C# and Go. So `== 1` wrongly says -7 is not odd.

## 5. Comparison Operators

**Comparison operators** compare two values and always give a boolean, true or false. They are the questions inside every `if` and every loop condition.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| `==` | equal to | `5 == 5` | true |
| `!=` | not equal to | `5 != 5` | false |
| `>` | greater than | `5 > 3` | true |
| `<` | less than | `5 < 3` | false |
| `>=` | greater than or equal to | `5 >= 5` | true |
| `<=` | less than or equal to | `3 <= 2` | false |

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 5;
    cout << boolalpha;
    cout << (5 > 3) << endl;
    cout << (x == 5) << endl;
    cout << (x != 5) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int x = 5;
        System.out.println(5 > 3);
        System.out.println(x == 5);
        System.out.println(x != 5);
    }
}
```

**python**

```python
if __name__ == "__main__":
    x = 5
    print(5 > 3)
    print(x == 5)
    print(x != 5)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int x = 5;
        Console.WriteLine(5 > 3);
        Console.WriteLine(x == 5);
        Console.WriteLine(x != 5);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	x := 5
	fmt.Println(5 > 3)
	fmt.Println(x == 5)
	fmt.Println(x != 5)
}
```

The program prints true, true and false. Python and C# write them with capital letters: True, True and False.

### Equals Versus Assignment

One equals sign and two equals signs mean very different things. `=` is **assignment**: it puts a value into a variable. `==` is **comparison**: it asks whether two values are equal.

In the program, `x = 5` stores 5 and `x == 5` asks a question whose answer is true. In C++ a slip like `if (x = 5)` still compiles and is always true. So the bug stays hidden. Java, C#, Go and Python reject it for numbers.

### Comparing Decimals

Computers store most decimals as close approximations. `0.1 + 0.2` is really 0.30000000000000004, so comparing it with 0.3 using `==` gives false.

**cpp**

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main() {
    double a = 0.1;
    double b = 0.2;
    cout << boolalpha;
    cout << (a + b == 0.3) << endl;
    cout << (fabs(a + b - 0.3) < 1e-9) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        double a = 0.1;
        double b = 0.2;
        System.out.println(a + b == 0.3);
        System.out.println(Math.abs(a + b - 0.3) < 1e-9);
    }
}
```

**python**

```python
if __name__ == "__main__":
    a = 0.1
    b = 0.2
    print(a + b == 0.3)
    print(abs(a + b - 0.3) < 1e-9)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        double a = 0.1;
        double b = 0.2;
        Console.WriteLine(a + b == 0.3);
        Console.WriteLine(Math.Abs(a + b - 0.3) < 1e-9);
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
	a := 0.1
	b := 0.2
	fmt.Println(a+b == 0.3)
	fmt.Println(math.Abs(a+b-0.3) < 1e-9)
}
```

The fix is to check that the two values are very close. Their difference should be below a tiny **tolerance** such as 1e-9 (0.000000001). The program prints false and then true. Whole numbers are stored exactly, so `==` on integers is always safe.

> 💡 **Every comparison gives a boolean.** You can store it in a variable, as in `isAdult = age >= 18`. You can also print it or use it directly in an `if`.

## 6. Logical Operators

**Logical operators** combine booleans, so you can ask more than one question at once. Python writes them as words and the other languages use symbols.

| Operator | Name | Result | Example with age = 20 |
|---|---|---|---|
| `and`, `&&` | AND | true only when both sides are true | `age > 18 and age < 65` → true |
| `or`, `\|\|` | OR | true when at least one side is true | `age < 13 or age > 60` → false |
| `not`, `!` | NOT | flips true and false | `not (age > 18)` → false |

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int age = 20;
    cout << boolalpha;
    cout << (age > 18 && age < 65) << endl;
    cout << (age < 13 || age > 60) << endl;
    cout << !(age > 18) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int age = 20;
        System.out.println(age > 18 && age < 65);
        System.out.println(age < 13 || age > 60);
        System.out.println(!(age > 18));
    }
}
```

**python**

```python
if __name__ == "__main__":
    age = 20
    print(age > 18 and age < 65)
    print(age < 13 or age > 60)
    print(not (age > 18))
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int age = 20;
        Console.WriteLine(age > 18 && age < 65);
        Console.WriteLine(age < 13 || age > 60);
        Console.WriteLine(!(age > 18));
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	age := 20
	fmt.Println(age > 18 && age < 65)
	fmt.Println(age < 13 || age > 60)
	fmt.Println(!(age > 18))
}
```

A **truth table** lists the result for every combination of inputs. AND needs both sides true. OR needs at least one.

| A | B | A and B | A or B |
|---|---|---|---|
| true | true | true | true |
| true | false | false | true |
| false | true | false | true |
| false | false | false | false |

### Combining Conditions

Real rules mix comparisons and logical operators. A walk is a good idea when it is warm and sunny. With `temperature = 25` the check `25 > 20` is true. `isSunny` is also true, so the message prints.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int temperature = 25;
    bool isSunny = true;
    if (temperature > 20 && isSunny) {
        cout << "Great day for a walk" << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int temperature = 25;
        boolean isSunny = true;
        if (temperature > 20 && isSunny) {
            System.out.println("Great day for a walk");
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    temperature = 25
    is_sunny = True
    if temperature > 20 and is_sunny:
        print("Great day for a walk")
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int temperature = 25;
        bool isSunny = true;
        if (temperature > 20 && isSunny)
        {
            Console.WriteLine("Great day for a walk");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	temperature := 25
	isSunny := true
	if temperature > 20 && isSunny {
		fmt.Println("Great day for a walk")
	}
}
```

### Short Circuit Evaluation

Logical operators stop as soon as the answer is certain. This is called **short circuit evaluation**.

- With AND, a false left side makes the whole result false. So the right side never runs.
- With OR, a true left side makes the whole result true. So the right side never runs.

This lets a safety check guard a risky one. With `x = 0` the left side `x != 0` is false. So `10 / x` is skipped and there is no division by zero. The program prints false (False in Python and C#).

![Decision chart. x != 0 is checked first. With x = 0 the answer is no, so the result is false and 10 / x is skipped. Only on yes is 10 / x > 1 checked.](images/programming-operators/07-short-circuit-f204aca6.png)

*With x = 0 the left check is false, so 10 / x never runs.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 0;
    cout << boolalpha << (x != 0 && 10 / x > 1) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int x = 0;
        System.out.println(x != 0 && 10 / x > 1);
    }
}
```

**python**

```python
if __name__ == "__main__":
    x = 0
    print(x != 0 and 10 / x > 1)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int x = 0;
        Console.WriteLine(x != 0 && 10 / x > 1);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	x := 0
	fmt.Println(x != 0 && 10/x > 1)
}
```

> 💡 **Put the safety check on the left of `&&`.** The risky part on the right runs only when the check passes.

## 7. Assignment Operators

**Assignment** with `=` stores the value on the right into the variable on the left. The right side is worked out first. So `score = score + 5` reads the old score, adds 5 and stores the new value.

**Compound assignment** operators are shortcuts for updating a variable with its own value.

| Operator | Meaning | Same as |
|---|---|---|
| `=` | assign a value | `x = 5` |
| `+=` | add, then assign | `x = x + 3` |
| `-=` | subtract, then assign | `x = x - 3` |
| `*=` | multiply, then assign | `x = x * 3` |
| `/=` | divide, then assign | `x = x / 3` |
| `%=` | remainder, then assign | `x = x % 3` |

![score starts at 10, += 5 makes it 15, then *= 2 makes it 30](images/programming-operators/08-assignment-e2b39cf4.png)

*score goes 10 → 15 → 30 with two compound assignments.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 10;
    score += 5;
    score *= 2;
    cout << score << endl;
    int count = 0;
    count++;
    cout << count << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int score = 10;
        score += 5;
        score *= 2;
        System.out.println(score);
        int count = 0;
        count++;
        System.out.println(count);
    }
}
```

**python**

```python
if __name__ == "__main__":
    score = 10
    score += 5
    score *= 2
    print(score)
    count = 0
    count += 1
    print(count)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = 10;
        score += 5;
        score *= 2;
        Console.WriteLine(score);
        int count = 0;
        count++;
        Console.WriteLine(count);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	score := 10
	score += 5
	score *= 2
	fmt.Println(score)
	count := 0
	count++
	fmt.Println(count)
}
```

`score` goes from 10 to 15 and then to 30. `count` goes from 0 to 1. So the program prints 30 and then 1.

`count++` is short for `count += 1` in C++, Java, C# and Go. Python has no `++`, so you write `count += 1`.

> **Note:** In C++, Java and C#, `count++` inside a bigger expression gives the old value and `++count` gives the new one. Keep each increment on its own line as in the program above. Then the difference never matters.

## 8. Operator Precedence

**Precedence** is the order in which operators run when one expression has several. Higher precedence runs first.

![Precedence ladder from first to last. Brackets come first. Then * / % and then + -. After them come comparisons, then and, then or. Assignment comes last.](images/programming-operators/09-precedence-3c9e32ad.png)

*Operators higher on the ladder run first, and assignment runs last.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << 2 + 3 * 4 << endl;
    cout << (2 + 3) * 4 << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println(2 + 3 * 4);
        System.out.println((2 + 3) * 4);
    }
}
```

**python**

```python
if __name__ == "__main__":
    print(2 + 3 * 4)
    print((2 + 3) * 4)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine(2 + 3 * 4);
        Console.WriteLine((2 + 3) * 4);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println(2 + 3*4)
	fmt.Println((2 + 3) * 4)
}
```

In `2 + 3 * 4` the `*` has higher precedence. So 3 * 4 = 12 is done first and the result is 14. Brackets change the order. `(2 + 3) * 4` is 5 * 4 = 20.

Operators on the same level run from left to right. So `20 - 5 - 3` is (20 − 5) − 3 = 12, and `12 / 2 * 3` is 6 * 3 = 18. This rule is called **associativity**.

NOT works on one value. In C++, Java, C# and Go the `!` binds tighter than everything on the ladder. So write `!(age > 18)` with brackets. Python's `not` sits just below the comparisons. So `not age > 18` already means `not (age > 18)`.

> 💡 **When in doubt, add brackets.** They make the order clear to the computer and to the next person who reads your code.

## 9. Step by Step Example

Let us evaluate `result = 2 + 3 * 4 > 10 and True` exactly the way the computer does. In C++, Java, C# and Go it is written with `&&` and `true`.

First picture it as an **expression tree**. Each operator sits above its two operands. The deepest operator runs first and its result moves up to its parent.

![Expression tree with and at the root. Its children are > and True. The > node has children + and 10. The + node has children 2 and *. The * node has children 3 and 4.](images/programming-operators/10-expression-tree-1cd28dab.png)

*The deepest operator * runs first and the and at the root runs last.*

### Multiply 3 by 4

`*` has the highest precedence here. 3 * 4 = 12, so the expression becomes `2 + 12 > 10 and True`.

### Add 2 and 12

Next comes `+`. 2 + 12 = 14, so it becomes `14 > 10 and True`.

### Compare 14 With 10

Comparisons run after arithmetic. 14 > 10 is True, so it becomes `True and True`.

### Combine With And

Last comes `and`. Both sides are True, so the value is **True**. Assignment then stores it in `result`.

![The expression shrinks one step at a time. 2 + 3 * 4 > 10 and True becomes 2 + 12 > 10 and True. That becomes 14 > 10 and True, then True and True, and finally True.](images/programming-operators/11-evaluation-steps-cd5c9f14.png)

*Each step runs one operator and shrinks the expression until only True is left.*

| Step | Operator | Work | Expression after |
|---|---|---|---|
| 1 | `*` | 3 * 4 = 12 | 2 + 12 > 10 and True |
| 2 | `+` | 2 + 12 = 14 | 14 > 10 and True |
| 3 | `>` | 14 > 10 is True | True and True |
| 4 | `and` | both sides True | **True** |

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    bool result = 2 + 3 * 4 > 10 && true;
    cout << boolalpha << result << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        boolean result = 2 + 3 * 4 > 10 && true;
        System.out.println(result);
    }
}
```

**python**

```python
if __name__ == "__main__":
    result = 2 + 3 * 4 > 10 and True
    print(result)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        bool result = 2 + 3 * 4 > 10 && true;
        Console.WriteLine(result);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	result := 2+3*4 > 10 && true
	fmt.Println(result)
}
```

Every version gives the same answer. Python and C# print True. C++, Java and Go print true.

## 10. Operators on Text

Some operators also work on **strings**, which are pieces of text. With strings they behave differently than with numbers.

- **Concatenation**: `+` joins two strings. With `first = "Riya"`, `first + " Sharma"` gives Riya Sharma.
- **Repetition**: Python's `"ha" * 3` gives hahaha. Java has `"ha".repeat(3)`. C++, C# and Go build it here with a short loop.
- **Comparison**: strings compare character by character using their character codes. This is like dictionary order, so apple comes before banana. Java and C# cannot use `<` on strings. They call `compareTo` or `string.CompareOrdinal` instead. Both return a negative number when the first string comes first.
- **Membership**: Python's `in` asks whether a value is inside a string or list. The other languages call a method such as `contains`, `find` or `IndexOf`. Go needs the `strings` and `slices` packages for this.
- **Text plus a number**: Java and C# turn the number into text, so `"a" + 5` is a5. Python and Go stop with an error. In C++ `"a" + 5` moves a pointer instead of joining text. Convert the number first with `str(5)`, `to_string(5)` or `strconv.Itoa(5)`.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    string first = "Riya";
    cout << first + " Sharma" << endl;
    string repeated = "";
    for (int i = 0; i < 3; i++) {
        repeated += "ha";
    }
    cout << repeated << endl;
    cout << boolalpha;
    cout << (string("apple") < string("banana")) << endl;
    cout << (string("cat") == string("cat")) << endl;
    cout << (string("cat").find("a") != string::npos) << endl;
    vector<int> nums = {1, 2, 3};
    cout << (find(nums.begin(), nums.end(), 3) != nums.end()) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String first = "Riya";
        System.out.println(first + " Sharma");
        System.out.println("ha".repeat(3));
        System.out.println("apple".compareTo("banana") < 0);
        System.out.println("cat".equals("cat"));
        System.out.println("cat".contains("a"));
        java.util.List<Integer> nums = java.util.List.of(1, 2, 3);
        System.out.println(nums.contains(3));
    }
}
```

**python**

```python
if __name__ == "__main__":
    first = "Riya"
    print(first + " Sharma")
    print("ha" * 3)
    print("apple" < "banana")
    print("cat" == "cat")
    print("a" in "cat")
    nums = [1, 2, 3]
    print(3 in nums)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        string first = "Riya";
        Console.WriteLine(first + " Sharma");
        string repeated = "";
        for (int i = 0; i < 3; i++)
        {
            repeated += "ha";
        }
        Console.WriteLine(repeated);
        Console.WriteLine(string.CompareOrdinal("apple", "banana") < 0);
        Console.WriteLine("cat" == "cat");
        Console.WriteLine("cat".Contains("a"));
        int[] nums = { 1, 2, 3 };
        Console.WriteLine(Array.IndexOf(nums, 3) >= 0);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func contains(nums []int, target int) bool {
	for _, x := range nums {
		if x == target {
			return true
		}
	}
	return false
}

func main() {
	first := "Riya"
	fmt.Println(first + " Sharma")
	repeated := ""
	for i := 0; i < 3; i++ {
		repeated += "ha"
	}
	fmt.Println(repeated)
	fmt.Println("apple" < "banana")
	fmt.Println("cat" == "cat")
	fmt.Println(strings.Contains("cat", "a"))
	nums := []int{1, 2, 3}
	fmt.Println(contains(nums, 3))
}
```

After Riya Sharma and hahaha, every line prints true (True in Python and C#). Character codes put every capital letter before every small letter. A is 65 and a is 97, so `"Zebra" < "apple"` is true. Convert both sides to the same case before you compare user input.

Membership on a list is not free. `3 in nums` hides a loop that checks the items one by one, so it costs O(n).

> **Note:** In Java, `==` on two strings checks whether they are the same object in memory. It does not check whether they hold the same letters, so always use `.equals`. C++, C#, Go and Python compare the letters with `==`.

## 11. Bitwise Operators

Computers store integers in **binary**, as **bits** that are 0 or 1. 6 is 110 and 3 is 011. **Bitwise operators** work on each pair of matching bits separately.

| Operator | Name | Rule for each bit | Example | Result |
|---|---|---|---|---|
| `&` | AND | 1 only if both bits are 1 | `6 & 3`, 110 and 011 | 010 = 2 |
| `\|` | OR | 1 if either bit is 1 | `6 \| 3` | 111 = 7 |
| `^` | XOR | 1 if exactly one bit is 1 | `6 ^ 3` | 101 = 5 |
| `<<` | shift left | moves bits left, doubles | `6 << 1` | 1100 = 12 |
| `>>` | shift right | moves bits right, halves and drops the remainder | `13 >> 1`, 1101 | 110 = 6 |

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 6;
    int b = 3;
    cout << (a & b) << endl;
    cout << (a | b) << endl;
    cout << (a ^ b) << endl;
    cout << (a << 1) << endl;
    cout << (13 >> 1) << endl;
    cout << (13 & 1) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int a = 6;
        int b = 3;
        System.out.println(a & b);
        System.out.println(a | b);
        System.out.println(a ^ b);
        System.out.println(a << 1);
        System.out.println(13 >> 1);
        System.out.println(13 & 1);
    }
}
```

**python**

```python
if __name__ == "__main__":
    a = 6
    b = 3
    print(a & b)
    print(a | b)
    print(a ^ b)
    print(a << 1)
    print(13 >> 1)
    print(13 & 1)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = 6;
        int b = 3;
        Console.WriteLine(a & b);
        Console.WriteLine(a | b);
        Console.WriteLine(a ^ b);
        Console.WriteLine(a << 1);
        Console.WriteLine(13 >> 1);
        Console.WriteLine(13 & 1);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	a := 6
	b := 3
	fmt.Println(a & b)
	fmt.Println(a | b)
	fmt.Println(a ^ b)
	fmt.Println(a << 1)
	fmt.Println(13 >> 1)
	fmt.Println(13 & 1)
}
```

The program prints 2, 7, 5, 12, 6 and 1. The last line `13 & 1` keeps only the lowest bit. That bit is 1 for every odd number and 0 for every even number.

A few DSA tricks use these operators. `n & 1` tests for odd and `1 << k` is 2 to the power k. XOR of a number with itself is 0, and this finds the one unpaired number in a list.

> **Note:** `^` is XOR and not power. `2 ^ 3` is 1, not 8. Use `pow` or a loop instead (Python's power operator is two star signs). Also put bitwise tests in brackets. In C++, Java and C#, `n & 1 == 0` means `n & (1 == 0)`. So write `(n & 1) == 0`.

## 12. Code Implementation

This program puts the main operators to work in three small functions. `isEven` tests for even numbers. `lastDigit` returns the last digit of a number n ≥ 0. `isLeapYear` combines `%`, comparisons, `&&` and `||`.

A year is a **leap year** when it divides by 4 but not by 100, or when it divides by 400. C# uses PascalCase names (`IsLeapYear`) and Python uses snake_case names (`is_leap_year`).

**cpp**

```cpp
#include <iostream>
using namespace std;

bool isEven(int n) {
    return n % 2 == 0;
}

int lastDigit(int n) {
    return n % 10;
}

bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}

int main() {
    cout << boolalpha;
    cout << isEven(47) << endl;
    cout << lastDigit(47) << endl;
    cout << isLeapYear(2024) << endl;
    cout << isLeapYear(1900) << endl;
    cout << isLeapYear(2000) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static boolean isEven(int n) {
        return n % 2 == 0;
    }

    static int lastDigit(int n) {
        return n % 10;
    }

    static boolean isLeapYear(int year) {
        return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    }

    public static void main(String[] args) {
        System.out.println(isEven(47));
        System.out.println(lastDigit(47));
        System.out.println(isLeapYear(2024));
        System.out.println(isLeapYear(1900));
        System.out.println(isLeapYear(2000));
    }
}
```

**python**

```python
def is_even(n):
    return n % 2 == 0


def last_digit(n):
    return n % 10


def is_leap_year(year):
    return (year % 4 == 0 and year % 100 != 0) or year % 400 == 0


if __name__ == "__main__":
    print(is_even(47))
    print(last_digit(47))
    print(is_leap_year(2024))
    print(is_leap_year(1900))
    print(is_leap_year(2000))
```

**csharp**

```csharp
using System;

class Program
{
    static bool IsEven(int n)
    {
        return n % 2 == 0;
    }

    static int LastDigit(int n)
    {
        return n % 10;
    }

    static bool IsLeapYear(int year)
    {
        return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    }

    static void Main()
    {
        Console.WriteLine(IsEven(47));
        Console.WriteLine(LastDigit(47));
        Console.WriteLine(IsLeapYear(2024));
        Console.WriteLine(IsLeapYear(1900));
        Console.WriteLine(IsLeapYear(2000));
    }
}
```

**go**

```go
package main

import "fmt"

func isEven(n int) bool {
	return n%2 == 0
}

func lastDigit(n int) int {
	return n % 10
}

func isLeapYear(year int) bool {
	return (year%4 == 0 && year%100 != 0) || year%400 == 0
}

func main() {
	fmt.Println(isEven(47))
	fmt.Println(lastDigit(47))
	fmt.Println(isLeapYear(2024))
	fmt.Println(isLeapYear(1900))
	fmt.Println(isLeapYear(2000))
}
```

- `n % 2 == 0`: `%` runs first and gives the remainder. Then `==` turns it into true or false. For 47 the remainder is 1, so `isEven(47)` is false.
- `n % 10` returns 7 for 47 in one step. That is the answer from section 1.
- In `isLeapYear` the brackets group the first rule. `&&` binds tighter than `||` anyway, but the brackets make the intent clear.
- 2024: 2024 % 4 = 0 and 2024 % 100 = 24, so the first rule is true. `||` then skips the 400 check (short circuit). 2024 is a leap year.
- 1900: 1900 % 4 = 0 but 1900 % 100 = 0, so the first rule is false. 1900 % 400 = 300, so the second rule is false too. So 1900 is not a leap year.
- 2000: 2000 % 100 = 0, so the first rule is false. But 2000 % 400 = 0, so 2000 is a leap year.
- The program prints false, 7, true, false and true. Python and C# print False and True with capital letters.

## 13. Time and Space Complexity

Operators on numbers work on a fixed number of bits, so each one takes constant time. Operators on strings and lists touch every element, so their cost grows with the length.

| Operation | Time | Space | Why |
|---|---|---|---|
| Arithmetic, comparison, logical, bitwise on numbers | O(1) | O(1) | fixed size, 32 or 64 bits |
| `a + b` on two strings | O(len a + len b) | O(len a + len b) | copies both into a new string |
| Repeat a string k times | O(k × len) | O(k × len) | builds a string k times longer |
| Compare two strings | O(min(len a, len b)) | O(1) | stops at the first different character |
| `x in list`, `contains` on a list | O(n) | O(1) | checks items one by one |
| `x in` a Python set or dict | O(1) on average | O(1) | jumps straight to the item by hashing |

Watch out for string concatenation inside a loop. Strings cannot change in Java, C#, Go and Python. So `s = s + c` can copy the whole string every time, and n such steps cost O(n²). Use a `StringBuilder`, `strings.Builder` or a list joined at the end instead.

## 14. Common Mistakes

These are the operator bugs beginners hit most often.

- **Integer division by surprise.** `7 / 2` is 3 in C++, Java, C# and Go. Fix: when you need 3.5, make one operand a decimal as in `7 / 2.0`.
- **Using = instead of ==.** `if (x = 5)` stores 5 instead of comparing, and C++ still compiles it. Fix: use `==` for questions and read it aloud as "is equal to".
- **Testing odd with % 2 == 1.** For negative n the remainder is -1 in C++, Java, C# and Go. So -7 is reported as not odd. Fix: test `n % 2 != 0`.
- **Overflow in int.** `100000 * 100000` does not fit in a C++, Java or C# `int`. The result comes out wrong. Fix: use a 64 bit type, and write a middle index as `low + (high - low) / 2`.
- **Mixing and with or without brackets.** AND binds tighter than OR, so `a or b and c` means `a or (b and c)`. Fix: add brackets whenever both appear.
- **Comparing decimals or Java strings with ==.** `0.1 + 0.2 == 0.3` is false. Java's `==` compares string objects and not their letters. Fix: compare decimals with a tolerance and Java strings with `.equals`.

## 15. When To Use It

Every program uses operators, so the real question is which one. Look for these signals in a problem statement.

- "even", "odd", "divisible by" or "every k-th" → `%`.
- "digits of a number", "reverse a number" or "sum of digits" → `n % 10` to read a digit and `n / 10` to drop it.
- "circular", "wrap around" or "rotate" → `(i + 1) % n`.
- "return the answer modulo 10⁹ + 7" → apply `%` after every step, using a 64 bit type.
- Several rules that must all hold, or any one of which is enough → `&&` and `||`.
- "bits", "power of two" or "every number appears twice except one" → bitwise operators.

![Decision chart. Need a new number from numbers? Use arithmetic. Need a yes or no answer? Use comparison and logical operators. Updating a variable with its own value? Use compound assignment, otherwise plain assignment.](images/programming-operators/12-when-to-use-11dd5197.png)

*Pick the operator family by the kind of result you need.*

### Classic Problems

- Fizz Buzz, LeetCode 412 (`%` and logical operators)
- Palindrome Number, LeetCode 9 (`% 10` and `/ 10` on digits)
- Reverse Integer, LeetCode 7 (digits plus an overflow check)
- Single Number, LeetCode 136 (XOR)
- Power of Two, LeetCode 231 (`n & (n - 1)`)

## 16. Key Takeaways

- An operator turns operands into one value, and any code that produces a value is an expression.
- Two whole numbers divide to a whole number in C++, Java, C# and Go. Python's `/` always gives a decimal and `//` rounds down.
- `%` gives the remainder. It answers even or odd, last digit, divisibility and wrap around in O(1). For negative numbers its sign differs between Python and the other languages.
- Comparisons give booleans. `=` stores and `==` compares. Compare decimals with a tolerance.
- `&&` and `||` short circuit, so put the safety check first.
- Precedence goes from brackets to `* / %` and then to `+ -`. Comparisons come next, then AND and then OR. Assignment runs last. Add brackets when you are unsure.
- Operators on numbers are O(1). Operators on strings and lists cost time that grows with their length.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Add Binary](https://leetcode.com/problems/add-binary/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dsa%20Foundation/add-binary.md) |
| 2 | [Divide Two Integers](https://leetcode.com/problems/divide-two-integers/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/divide-two-integers.md) |
| 3 | [Single Number](https://leetcode.com/problems/single-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/single-number.md) |
