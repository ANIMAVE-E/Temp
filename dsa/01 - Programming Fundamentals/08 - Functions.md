# Functions

*Programming Fundamentals › Functions*

> A function is a named block of code that you can run whenever you want, as many times as you want. Write the logic once, then use it everywh

Source: https://algorithmxlr8.io/dsa-topic/programming-functions

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-functions-fd46a947b3ed12a3cbab.mp4)

[![Video lesson](images/programming-functions/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-functions-fd46a947b3ed12a3cbab.mp4)

## Introduction

A **function** is a named block of code that does one job. You write it once and then run it as many times as you want just by using its name.

Think of a recipe. You write the steps down once and give the recipe a name. Later you only say "make tea", and the same steps run again with whatever ingredients you hand over.

Every DSA answer you write is a function. LeetCode gives you a function header and you fill in the body. Recursion is simply a function that calls itself. It is the idea behind trees, graphs, backtracking and dynamic programming.

By the end you will be able to write your own functions and trace a recursive call by hand.

![Arguments 3 and 4 go into add(a, b) and the return value a + b = 7 comes out](images/programming-functions/01-overview-219f0c65.png)

*Values go in as arguments. The function does its job and hands back a return value.*

## 1. The Problem It Solves

Say a program needs the sum of three lists: `marks = [4, 8, 15, 16]`, `prices = [10, 20]` and `scores = [1, 2, 3]`.

### The Naive Way

Without functions you write the summing loop three times, once for each list. The three loops are the same except for the list they read.

| List | Values | Sum |
|---|---|---|
| marks | 4, 8, 15, 16 | 43 |
| prices | 10, 20 | 30 |
| scores | 1, 2, 3 | 6 |

![Three copies of the same summing loop, all pointing to one bug that must be fixed in 3 places](images/programming-functions/02-copy-paste-4c3fc42c.png)

*Copied code means one bug has to be fixed in every copy.*

### Why the Naive Way Is Awkward

Each loop is about 4 lines, so three copies cost about 12 lines. With 10 lists you would have 10 copies.

It gets worse. A bug in the loop now lives in every copy, for example starting the sum at 1 instead of 0. Miss one copy and the program is still wrong.

## 2. The Core Idea

The three loops differ only in their input. So write the loop **once** and give it a name such as `total`. The list becomes an input that changes on every use.

![total(marks), total(prices) and total(scores) all use one total(numbers) written once. A bug needs only 1 fix](images/programming-functions/03-one-function-19f659c2.png)

*Three uses of one definition give 43, 30 and 6 from the same code.*

Using the function is called **calling** it. When a call happens, the caller pauses and the function runs with the values it was given. Its result is then handed back so the caller can continue.

![main pauses at total = add(3, 4). add runs with a = 3 and b = 4 and returns 7. Then main resumes with total = 7](images/programming-functions/04-call-flow-28cc5afe.png)

*A call jumps into the function and the return jumps back with the value.*

> 💡 **Write the steps once under a name and pass in what changes.** The name replaces every copy.

Why does this always work? The steps of summing never depend on which list they read. Only the input changes, so the input becomes a slot that each call fills with its own value.

Each call also gets its own fresh set of variables. That is why `total(marks)` and `total(prices)` never mix up their sums.

## 3. Defining and Calling a Function

A function has two parts. The **header** gives its name and the inputs it accepts. The **body** is the block of steps inside it.

Writing the header and body is called the **definition**. A definition does not run anything. It only teaches the computer the steps.

A **call** is the function name followed by brackets, such as `greet("Riya")`. Only a call runs the body.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

void greet(string name) {
    cout << "Hello, " << name << endl;
}

int main() {
    greet("Riya");
    greet("Amit");
    return 0;
}
```

**java**

```java
public class Main {
    static void greet(String name) {
        System.out.println("Hello, " + name);
    }

    public static void main(String[] args) {
        greet("Riya");
        greet("Amit");
    }
}
```

**python**

```python
def greet(name):
    print("Hello,", name)


if __name__ == "__main__":
    greet("Riya")
    greet("Amit")
```

**csharp**

```csharp
using System;

class Program
{
    static void Greet(string name)
    {
        Console.WriteLine("Hello, " + name);
    }

    static void Main()
    {
        Greet("Riya");
        Greet("Amit");
    }
}
```

**go**

```go
package main

import "fmt"

func greet(name string) {
	fmt.Println("Hello, " + name)
}

func main() {
	greet("Riya")
	greet("Amit")
}
```

This program prints "Hello, Riya" and then "Hello, Amit". One definition with two calls gives two different outputs.

![One definition greet(name) used by two calls. greet("Riya") prints Hello, Riya and greet("Amit") prints Hello, Amit](images/programming-functions/05-define-call-f96eaf17.png)

*Define it once and call it many times with different inputs.*

In C++, Java, C# and Go you also write the type of each input and of the result. The word `void` in C++, Java and C# means the function gives nothing back. Python uses `def` and writes no types.

> **Note:** In C++ a function must be defined (or declared) above the code that calls it, so helper functions go above `main`. Java, C#, Go and Python have no such rule for functions in a class or file. Python only needs its `def` line to have run before the call happens.

## 4. Parameters and Return Values

A **parameter** is a named input in the header, such as `x` in `square(x)`. An **argument** is the real value you pass in a call, such as 3 in `square(3)`. On each call the argument is stored in the parameter.

A **return value** is the result a function hands back to its caller with the `return` keyword. The caller can store it in a variable or use it in more work.

**cpp**

```cpp
#include <iostream>
using namespace std;

void square(int x) {
    cout << x * x << endl;
}

int add(int a, int b) {
    return a + b;
}

int main() {
    square(3);
    square(7);
    int total = add(3, 4);
    cout << total * 2 << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static void square(int x) {
        System.out.println(x * x);
    }

    static int add(int a, int b) {
        return a + b;
    }

    public static void main(String[] args) {
        square(3);
        square(7);
        int total = add(3, 4);
        System.out.println(total * 2);
    }
}
```

**python**

```python
def square(x):
    print(x * x)


def add(a, b):
    return a + b


if __name__ == "__main__":
    square(3)
    square(7)
    total = add(3, 4)
    print(total * 2)
```

**csharp**

```csharp
using System;

class Program
{
    static void Square(int x)
    {
        Console.WriteLine(x * x);
    }

    static int Add(int a, int b)
    {
        return a + b;
    }

    static void Main()
    {
        Square(3);
        Square(7);
        int total = Add(3, 4);
        Console.WriteLine(total * 2);
    }
}
```

**go**

```go
package main

import "fmt"

func square(x int) {
	fmt.Println(x * x)
}

func add(a int, b int) int {
	return a + b
}

func main() {
	square(3)
	square(7)
	total := add(3, 4)
	fmt.Println(total * 2)
}
```

`square(3)` prints 9 and `square(7)` prints 49, but the caller gets nothing back. `add(3, 4)` returns 7 and that value is stored in `total`. So the program can print `total * 2`, which is 14.

> 💡 **Printing shows a value. Returning hands it back.** A printed value is lost to the program. A returned value can be stored and reused. Most useful functions return.

### Several Parameters and Default Values

A function can take several parameters separated by commas. Arguments are matched to parameters by position. The first argument goes into the first parameter and the second goes into the second.

![Argument 4 goes into parameter width and argument 5 into parameter height, and the function returns 4 × 5 = 20](images/programming-functions/06-params-args-2cad6987.png)

*Arguments fill the parameters in order, so width = 4 and height = 5.*

A **default value** lets the caller leave a parameter out. Below, `greet("Riya")` uses the default greeting "Hello" and `greet("Riya", "Hi")` replaces it.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int rectangleArea(int width, int height) {
    return width * height;
}

void greet(string name, string greeting = "Hello") {
    cout << greeting << " " << name << endl;
}

int main() {
    cout << rectangleArea(4, 5) << endl;
    greet("Riya");
    greet("Riya", "Hi");
    return 0;
}
```

**java**

```java
public class Main {
    static int rectangleArea(int width, int height) {
        return width * height;
    }

    static void greet(String name, String greeting) {
        System.out.println(greeting + " " + name);
    }

    static void greet(String name) {
        greet(name, "Hello");
    }

    public static void main(String[] args) {
        System.out.println(rectangleArea(4, 5));
        greet("Riya");
        greet("Riya", "Hi");
    }
}
```

**python**

```python
def rectangle_area(width, height):
    return width * height


def greet(name, greeting="Hello"):
    print(greeting, name)


if __name__ == "__main__":
    print(rectangle_area(4, 5))
    greet("Riya")
    greet("Riya", "Hi")
```

**csharp**

```csharp
using System;

class Program
{
    static int RectangleArea(int width, int height)
    {
        return width * height;
    }

    static void Greet(string name, string greeting = "Hello")
    {
        Console.WriteLine(greeting + " " + name);
    }

    static void Main()
    {
        Console.WriteLine(RectangleArea(4, 5));
        Greet("Riya");
        Greet("Riya", "Hi");
    }
}
```

**go**

```go
package main

import "fmt"

func rectangleArea(width int, height int) int {
	return width * height
}

func greetWith(name string, greeting string) {
	fmt.Println(greeting + " " + name)
}

func greet(name string) {
	greetWith(name, "Hello")
}

func main() {
	fmt.Println(rectangleArea(4, 5))
	greet("Riya")
	greetWith("Riya", "Hi")
}
```

The program prints 20, then "Hello Riya" and then "Hi Riya". Python, C++ and C# support default values directly. Java has none. It writes two methods with the same name instead, and this is called **overloading**. Go has neither, so `greet` simply calls `greetWith` with "Hello".

## 5. Returning More Than One Value

Sometimes a job has two results. `minAndMax` walks through a list once and returns both the smallest value (`low`) and the largest value (`high`).

Both start at the first element. Then each element is checked in turn. If it is smaller than `low`, it becomes the new `low`. If it is larger than `high`, it becomes the new `high`.

![Array 4, 8, 1, 9 with low pointing to 1 at index 2 and high pointing to 9 at index 3. The function returns low = 1 and high = 9](images/programming-functions/07-min-max-5f771457.png)

*For [4, 8, 1, 9] the function returns low = 1 and high = 9.*

**cpp**

```cpp
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

pair<int, int> minAndMax(const vector<int>& numbers) {
    int low = numbers[0];
    int high = numbers[0];
    for (int n : numbers) {
        if (n < low) {
            low = n;
        }
        if (n > high) {
            high = n;
        }
    }
    return {low, high};
}

int main() {
    vector<int> numbers = {4, 8, 1, 9};
    auto [low, high] = minAndMax(numbers);
    cout << low << " " << high << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int[] minAndMax(int[] numbers) {
        int low = numbers[0];
        int high = numbers[0];
        for (int n : numbers) {
            if (n < low) {
                low = n;
            }
            if (n > high) {
                high = n;
            }
        }
        return new int[]{low, high};
    }

    public static void main(String[] args) {
        int[] numbers = {4, 8, 1, 9};
        int[] result = minAndMax(numbers);
        int low = result[0];
        int high = result[1];
        System.out.println(low + " " + high);
    }
}
```

**python**

```python
def min_and_max(numbers):
    low = numbers[0]
    high = numbers[0]
    for n in numbers:
        if n < low:
            low = n
        if n > high:
            high = n
    return low, high


if __name__ == "__main__":
    low, high = min_and_max([4, 8, 1, 9])
    print(low, high)
```

**csharp**

```csharp
using System;

class Program
{
    static (int, int) MinAndMax(int[] numbers)
    {
        int low = numbers[0];
        int high = numbers[0];
        foreach (int n in numbers)
        {
            if (n < low)
            {
                low = n;
            }
            if (n > high)
            {
                high = n;
            }
        }
        return (low, high);
    }

    static void Main()
    {
        int[] numbers = { 4, 8, 1, 9 };
        var (low, high) = MinAndMax(numbers);
        Console.WriteLine(low + " " + high);
    }
}
```

**go**

```go
package main

import "fmt"

func minAndMax(numbers []int) (int, int) {
	low := numbers[0]
	high := numbers[0]
	for _, n := range numbers {
		if n < low {
			low = n
		}
		if n > high {
			high = n
		}
	}
	return low, high
}

func main() {
	numbers := []int{4, 8, 1, 9}
	low, high := minAndMax(numbers)
	fmt.Println(low, high)
}
```

All five programs print **1 9**. Each language packs the two results its own way:

- Python returns a **tuple** `low, high` and the caller unpacks it into two variables.
- C++ returns a `pair<int, int>` and unpacks it with `auto [low, high]`.
- Java returns an array of two numbers, `result[0]` and `result[1]`.
- C# returns a tuple `(int, int)` and unpacks it with `var (low, high)`.
- Go allows several return values directly: `func minAndMax(...) (int, int)`.

> **Note:** The function reads `numbers[0]` first, so it needs a list with at least one element. An empty list would crash.

## 6. Scope and Passing Arrays

**Scope** is the part of the program where a variable can be used. A variable created inside a function is a **local variable**. It exists only while that call runs and cannot be used outside it.

In `total` below, `result` is local. `main` cannot read `result`. It only gets its value, 43, through the return.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int total(const vector<int>& numbers) {
    int result = 0;
    for (int n : numbers) {
        result += n;
    }
    return result;
}

void change(int x, vector<int>& numbers) {
    x = 100;
    numbers[0] = 100;
}

int main() {
    cout << total({4, 8, 15, 16}) << endl;
    int a = 5;
    vector<int> arr = {1, 2, 3};
    change(a, arr);
    cout << a << " " << arr[0] << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int total(int[] numbers) {
        int result = 0;
        for (int n : numbers) {
            result += n;
        }
        return result;
    }

    static void change(int x, int[] numbers) {
        x = 100;
        numbers[0] = 100;
    }

    public static void main(String[] args) {
        System.out.println(total(new int[]{4, 8, 15, 16}));
        int a = 5;
        int[] arr = {1, 2, 3};
        change(a, arr);
        System.out.println(a + " " + arr[0]);
    }
}
```

**python**

```python
def total(numbers):
    result = 0
    for n in numbers:
        result += n
    return result


def change(x, numbers):
    x = 100
    numbers[0] = 100


if __name__ == "__main__":
    print(total([4, 8, 15, 16]))
    a = 5
    arr = [1, 2, 3]
    change(a, arr)
    print(a, arr[0])
```

**csharp**

```csharp
using System;

class Program
{
    static int Total(int[] numbers)
    {
        int result = 0;
        foreach (int n in numbers)
        {
            result += n;
        }
        return result;
    }

    static void Change(int x, int[] numbers)
    {
        x = 100;
        numbers[0] = 100;
    }

    static void Main()
    {
        Console.WriteLine(Total(new int[] { 4, 8, 15, 16 }));
        int a = 5;
        int[] arr = { 1, 2, 3 };
        Change(a, arr);
        Console.WriteLine(a + " " + arr[0]);
    }
}
```

**go**

```go
package main

import "fmt"

func total(numbers []int) int {
	result := 0
	for _, n := range numbers {
		result += n
	}
	return result
}

func change(x int, numbers []int) {
	x = 100
	numbers[0] = 100
}

func main() {
	fmt.Println(total([]int{4, 8, 15, 16}))
	a := 5
	arr := []int{1, 2, 3}
	change(a, arr)
	fmt.Println(a, arr[0])
}
```

The program prints 43, then **5 100**. Look at the second line closely. `change` set both `x` and `numbers[0]` to 100, but only the array change is visible in `main`.

![a = 5 is copied into x, so a stays 5. arr is shared with numbers, so arr0 becomes 100](images/programming-functions/08-copy-share-3628bea6.png)

*A number is copied into the function but an array is shared with it.*

### Copied Values and Shared Arrays

A number argument is **passed by value**. This means the parameter gets its own copy. Changing `x` changes only the copy, so `a` is still 5.

An array argument gives the function access to the **same array** as the caller, not a copy. Changing `numbers[0]` changes `arr[0]` too. This is true for Java arrays and Python lists. It is also true for C# arrays, Go slices and C++ vectors passed with `&`.

> 💡 **Changes to a number parameter stay inside the function. Changes to the cells of an array parameter are seen by the caller.** To send a new number back, return it.

In C++ a `vector` passed without `&` is copied completely. That costs O(n) time on every call. So the code writes `const vector<int>&` for a list the function only reads and `vector<int>&` for one it changes.

## 7. Functions Calling Functions

A function can call other functions. This lets you build a big job out of small pieces that are each easy to check.

**cpp**

```cpp
#include <iostream>
using namespace std;

int square(int x) {
    return x * x;
}

int sumOfSquares(int a, int b) {
    return square(a) + square(b);
}

int main() {
    cout << sumOfSquares(3, 4) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int square(int x) {
        return x * x;
    }

    static int sumOfSquares(int a, int b) {
        return square(a) + square(b);
    }

    public static void main(String[] args) {
        System.out.println(sumOfSquares(3, 4));
    }
}
```

**python**

```python
def square(x):
    return x * x


def sum_of_squares(a, b):
    return square(a) + square(b)


if __name__ == "__main__":
    print(sum_of_squares(3, 4))
```

**csharp**

```csharp
using System;

class Program
{
    static int Square(int x)
    {
        return x * x;
    }

    static int SumOfSquares(int a, int b)
    {
        return Square(a) + Square(b);
    }

    static void Main()
    {
        Console.WriteLine(SumOfSquares(3, 4));
    }
}
```

**go**

```go
package main

import "fmt"

func square(x int) int {
	return x * x
}

func sumOfSquares(a int, b int) int {
	return square(a) + square(b)
}

func main() {
	fmt.Println(sumOfSquares(3, 4))
}
```

`sumOfSquares(3, 4)` first calls `square(3)`, which returns 9. Then it calls `square(4)`, which returns 16. Finally it returns 9 + 16 = **25**.

![main calls sumOfSquares(3, 4). It calls square(3) for 9 and square(4) for 16, then returns 25](images/programming-functions/09-call-chain-3eddc71c.png)

*sumOfSquares waits for each square call, then adds the results.*

The computer keeps track of unfinished calls in the **call stack**. Each call gets a **frame** on the stack that holds its parameters and local variables. When the call returns, its frame is removed and the caller continues.

### One Job per Function

Give each function one clear job and a name that says what it is. If you need the word "and" to describe it, it is doing too much.

- Split a `handleUser` that validates and saves and emails into `validateUser`, `saveUser` and `emailUser`.
- Start names with a verb, such as `calculateTotal` or `sendEmail`.
- Name a function that returns true or false like a question, such as `isEven` or `isPrime`.
- Avoid vague names such as `doStuff` or `process`.

### Anonymous functions

A **lambda** is a small function without a name, written right where it is used. Here `square` holds a lambda that returns `x * x`, so `square(5)` gives 25.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    auto square = [](int x) { return x * x; };
    cout << square(5) << endl;
    return 0;
}
```

**java**

```java
import java.util.function.Function;

public class Main {
    public static void main(String[] args) {
        Function<Integer, Integer> square = x -> x * x;
        System.out.println(square.apply(5));
    }
}
```

**python**

```python
if __name__ == "__main__":
    square = lambda x: x * x
    print(square(5))
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        Func<int, int> square = x => x * x;
        Console.WriteLine(square(5));
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	square := func(x int) int {
		return x * x
	}
	fmt.Println(square(5))
}
```

In DSA you meet lambdas mostly as custom rules for sorting. For anything longer than one line, a normal named function is clearer. In real Python code a named job is usually written with `def`. The lambda here only shows the syntax.

## 8. Recursion and the Base Case

**Recursion** means a function calls itself on a smaller version of the same problem. It fits problems that are built from smaller copies of themselves.

Factorial is the classic first example. The factorial of n, written n!, is n × (n − 1) × ... × 1. So 5! = 5 × 4 × 3 × 2 × 1 = 120. By definition 0! = 1.

Notice that 5! = 5 × 4!. In general factorial(n) = n × factorial(n − 1). That line is the **recursive case**. It is the part that calls the function again with a smaller input.

Every recursion also needs a **base case**. This is the smallest input, and its answer is known without another call. For factorial it is n == 0, which returns 1.

![factorial(n) checks whether n == 0. If yes it returns 1 as the base case. If no it returns n × factorial(n − 1) and calls again with n − 1](images/programming-functions/10-base-case-a4cc0b86.png)

*Each call either stops at the base case or calls itself with n − 1.*

> 💡 **Write the base case first, then make every call move closer to it.** Without a reachable base case, a function calls itself forever.

Why does it stop? Every recursive call passes n − 1, so n drops by 1 each time. Starting from any n ≥ 0 it must reach 0, and the base case ends the chain.

Without a base case the calls never end. Each one adds a frame to the call stack until the memory for the stack runs out. This is called a **stack overflow** and the program crashes.

## 9. Step by Step Example

Let us trace `factorial(5)` by hand. The rule is simple. If n == 0 return 1. Otherwise return n × factorial(n − 1).

### Going Down

factorial(5) is not the base case, so it needs factorial(4) before it can multiply. It pauses and calls factorial(4). The same happens for 4, 3, 2 and 1. Each paused call keeps its own frame with its own n.

![factorial(5) waits for factorial(4) and factorial(4) waits for factorial(3). This goes on down to factorial(1), which waits for factorial(0). The base case factorial(0) returns 1](images/programming-functions/11-factorial-down-699faf06.png)

*On the way down five calls wait while n drops from 5 to 0.*

### The Base Case

factorial(0) hits the base case and returns 1 without calling again. At this moment 6 calls are on the call stack, from factorial(5) down to factorial(0).

### Coming Back Up

Now each paused call gets its answer and finishes in reverse order. factorial(1) returns 1 × 1 = 1. factorial(2) returns 2 × 1 = 2. factorial(3) returns 3 × 2 = 6. factorial(4) returns 4 × 6 = 24. factorial(5) returns 5 × 24 = 120.

![Values return upward. factorial(0) gives 1 and factorial(1) gives 1. factorial(2) gives 2, factorial(3) gives 6 and factorial(4) gives 24. Finally factorial(5) gives 5 × 24 = 120](images/programming-functions/12-factorial-up-68b74ace.png)

*On the way back up each call multiplies its n by the answer from below.*

| Call order | Call | n == 0? | Waits for | Returns |
|---|---|---|---|---|
| 1 | factorial(5) | no | factorial(4) | 5 × 24 = 120 |
| 2 | factorial(4) | no | factorial(3) | 4 × 6 = 24 |
| 3 | factorial(3) | no | factorial(2) | 3 × 2 = 6 |
| 4 | factorial(2) | no | factorial(1) | 2 × 1 = 2 |
| 5 | factorial(1) | no | factorial(0) | 1 × 1 = 1 |
| 6 | factorial(0) | yes | nothing | 1 (base case) |

The answer is **120**, the same as 5 × 4 × 3 × 2 × 1. There were 6 calls in total, which is n + 1. At most 6 frames were on the stack at once.

## 10. Recursion Example Fibonacci

The **Fibonacci** numbers start with 0 and 1. Each next number is the sum of the two before it, so the series goes 0, 1, 1, 2, 3, 5, 8, 13. Counting from fib(0) = 0, the value fib(7) is 13.

The rule has two base cases, fib(0) = 0 and fib(1) = 1. Together they are written as "if n ≤ 1 return n". The recursive case is fib(n) = fib(n − 1) + fib(n − 2).

Unlike factorial, each call makes **two** calls. If you draw all the calls, they form a tree. This is called a **recursion tree**.

![Recursion tree of fib(4) = 3 that splits into fib(3) and fib(2). fib(2) is computed twice and there are 9 calls in total](images/programming-functions/13-fib-tree-e6b584c1.png)

*fib(4) makes 9 calls and computes fib(2) twice (red).*

fib(4) = fib(3) + fib(2) = 2 + 1 = 3. But it took 9 calls and fib(2) was worked out twice. The repeats grow fast. fib(7) makes 41 calls and fib(30) makes 2,692,537 calls.

> 💡 **Clear code is not always fast code.** Recursive fib repeats the same work again and again, so its calls grow exponentially.

### Loops vs Recursion

The same numbers come from a loop that keeps only the last two values. `a` holds fib(i) and `b` holds fib(i + 1). Each step moves both one place forward.

| After step | a | b |
|---|---|---|
| start | 0 | 1 |
| 1 | 1 | 1 |
| 2 | 1 | 2 |
| 3 | 2 | 3 |
| 4 | 3 | 5 |
| 5 | 5 | 8 |
| 6 | 8 | 13 |
| 7 | **13** | 21 |

After 7 steps `a` is 13, which is fib(7). That took 7 steps instead of 41 calls. A loop is usually faster and uses less memory. Recursion is often shorter and clearer for problems that split into smaller copies, such as trees.

## 11. Code Implementation

This program puts the main ideas together. `isEven` checks one number and `countEvens` uses it to count the even numbers in a list. `factorial` and `fib` are the recursive functions from the dry runs. `fibLoop` is the loop version of fib.

C# uses PascalCase names. Python uses snake_case names such as `count_evens` and `fib_loop`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

bool isEven(int n) {
    return n % 2 == 0;
}

int countEvens(const vector<int>& numbers) {
    int count = 0;
    for (int n : numbers) {
        if (isEven(n)) {
            count++;
        }
    }
    return count;
}

long long factorial(int n) {
    if (n == 0) {
        return 1;
    }
    return n * factorial(n - 1);
}

int fib(int n) {
    if (n <= 1) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int fibLoop(int n) {
    int a = 0;
    int b = 1;
    for (int i = 0; i < n; i++) {
        int nextValue = a + b;
        a = b;
        b = nextValue;
    }
    return a;
}

int main() {
    cout << countEvens({1, 2, 3, 4, 5, 6}) << endl;
    cout << factorial(5) << endl;
    cout << fib(7) << endl;
    cout << fibLoop(7) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static boolean isEven(int n) {
        return n % 2 == 0;
    }

    static int countEvens(int[] numbers) {
        int count = 0;
        for (int n : numbers) {
            if (isEven(n)) {
                count++;
            }
        }
        return count;
    }

    static long factorial(int n) {
        if (n == 0) {
            return 1;
        }
        return n * factorial(n - 1);
    }

    static int fib(int n) {
        if (n <= 1) {
            return n;
        }
        return fib(n - 1) + fib(n - 2);
    }

    static int fibLoop(int n) {
        int a = 0;
        int b = 1;
        for (int i = 0; i < n; i++) {
            int nextValue = a + b;
            a = b;
            b = nextValue;
        }
        return a;
    }

    public static void main(String[] args) {
        System.out.println(countEvens(new int[]{1, 2, 3, 4, 5, 6}));
        System.out.println(factorial(5));
        System.out.println(fib(7));
        System.out.println(fibLoop(7));
    }
}
```

**python**

```python
def is_even(n):
    return n % 2 == 0


def count_evens(numbers):
    count = 0
    for n in numbers:
        if is_even(n):
            count += 1
    return count


def factorial(n):
    if n == 0:
        return 1
    return n * factorial(n - 1)


def fib(n):
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)


def fib_loop(n):
    a = 0
    b = 1
    for _ in range(n):
        next_value = a + b
        a = b
        b = next_value
    return a


if __name__ == "__main__":
    print(count_evens([1, 2, 3, 4, 5, 6]))
    print(factorial(5))
    print(fib(7))
    print(fib_loop(7))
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

    static int CountEvens(int[] numbers)
    {
        int count = 0;
        foreach (int n in numbers)
        {
            if (IsEven(n))
            {
                count++;
            }
        }
        return count;
    }

    static long Factorial(int n)
    {
        if (n == 0)
        {
            return 1;
        }
        return n * Factorial(n - 1);
    }

    static int Fib(int n)
    {
        if (n <= 1)
        {
            return n;
        }
        return Fib(n - 1) + Fib(n - 2);
    }

    static int FibLoop(int n)
    {
        int a = 0;
        int b = 1;
        for (int i = 0; i < n; i++)
        {
            int nextValue = a + b;
            a = b;
            b = nextValue;
        }
        return a;
    }

    static void Main()
    {
        Console.WriteLine(CountEvens(new int[] { 1, 2, 3, 4, 5, 6 }));
        Console.WriteLine(Factorial(5));
        Console.WriteLine(Fib(7));
        Console.WriteLine(FibLoop(7));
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

func countEvens(numbers []int) int {
	count := 0
	for _, n := range numbers {
		if isEven(n) {
			count++
		}
	}
	return count
}

func factorial(n int) int64 {
	if n == 0 {
		return 1
	}
	return int64(n) * factorial(n-1)
}

func fib(n int) int {
	if n <= 1 {
		return n
	}
	return fib(n-1) + fib(n-2)
}

func fibLoop(n int) int {
	a := 0
	b := 1
	for i := 0; i < n; i++ {
		nextValue := a + b
		a = b
		b = nextValue
	}
	return a
}

func main() {
	fmt.Println(countEvens([]int{1, 2, 3, 4, 5, 6}))
	fmt.Println(factorial(5))
	fmt.Println(fib(7))
	fmt.Println(fibLoop(7))
}
```

- `isEven` returns `n % 2 == 0`, which is true when n leaves no remainder after division by 2.
- `countEvens` calls `isEven` for each number and adds 1 to `count` when it is true. For [1, 2, 3, 4, 5, 6] the even numbers are 2, 4 and 6, so it returns 3.
- `factorial` checks the base case `n == 0` first, then returns `n * factorial(n - 1)`. It returns a 64 bit integer (`long long`, `long`, `int64`) because factorials grow very fast.
- `fib` returns n itself when n ≤ 1, which covers both base cases. Otherwise it adds the two smaller results.
- `fibLoop` moves `a` and `b` forward n times using `nextValue = a + b`, then returns `a`.
- The program prints 3, 120, 13 and 13. These are the same numbers as in the examples and dry runs.

## 12. Time and Space Complexity

A function call on its own is cheap. The program jumps in, stores the arguments in a new frame and jumps back. The real cost is the work done in the body, plus the stack frames when the function is recursive.

| Operation | Time | Space | Why |
|---|---|---|---|
| One function call | O(1) | O(1) | One frame, then jump back |
| total, countEvens, minAndMax | O(n) | O(1) | One pass with a few variables |
| Pass an array by reference | O(1) | O(1) | Only a reference is passed |
| Pass a C++ vector by value | O(n) | O(n) | Every element is copied |
| factorial(n) | O(n) | O(n) | n + 1 calls and n + 1 frames |
| Recursive fib(n) | O(2ⁿ) | O(n) | Two calls per call and depth n |
| fibLoop(n) | O(n) | O(1) | n steps and two variables |

Recursion uses **stack space**. The deepest chain of unfinished calls decides how much. factorial(5) had 6 frames at once, so factorial(n) uses O(n) space even though it has no array.

Recursive fib branches twice per call. So the number of calls roughly doubles each time n grows by 1, which is O(2ⁿ). The exact growth is about 1.618ⁿ. Its depth is only n frames, so space stays O(n). The loop version needs just n steps and two variables.

## 13. Common Mistakes

These are the bugs beginners hit most often with functions.

- **Printing instead of returning.** The caller gets nothing to store. Fix: `return` the value and print it in the caller if needed.
- **A missing or unreachable base case.** factorial(−1) never reaches 0 and ends in a stack overflow. Fix: write the base case first and check that every call moves towards it.
- **Arguments in the wrong order.** Arguments match parameters by position. Swapped values can give a wrong answer with no error. A power function gives 2³ = 8 for (2, 3) but 3² = 9 for (3, 2). Fix: read the header before calling.
- **Using a local variable outside its function.** `result` does not exist in `main`. Fix: return the value and store it in the caller.
- **Expecting a number change to come back or being surprised by an array change.** Numbers are copied but array cells are shared. Fix: return new numbers. Copy the array first if the caller must keep the original.
- **Overflow in fast growing results.** 13! = 6,227,020,800 does not fit in a 32 bit `int`. Fix: use a 64 bit type, which holds up to 20!.

## 14. When To Use It

Look for these signals while you write a solution.

- The same steps are needed in more than one place or for more than one input.
- A block of code does one clear job that a name would explain, such as `isPalindrome` or `isValid`.
- The problem is defined through a smaller copy of itself, such as n! = n × (n − 1)!. A recursive function fits here.
- The data is nested and each part looks like the whole. Trees, folders and graphs are like this.

![A decision chart. If the same steps are needed in more than one place, write a function. Otherwise, if the problem splits into smaller copies, write a recursive function. Otherwise plain code is fine](images/programming-functions/14-when-to-use-1655f487.png)

*First check for repeated steps and then for a problem made of smaller copies.*

### Classic Problems

- Fibonacci Number (LeetCode 509) uses the recursion from the example above.
- Climbing Stairs (LeetCode 70) follows the same recurrence as Fibonacci.
- Pow(x, n) (LeetCode 50) uses recursion that halves n.
- Valid Palindrome (LeetCode 125) uses a small helper that checks one character.
- Maximum Depth of Binary Tree (LeetCode 104) uses recursion on a tree.

## 15. Key Takeaways

- A function is a named block of code with one job. Define it once and call it as many times as you need.
- Parameters are the inputs in the header. Arguments are the values passed in a call. `return` hands the result back.
- Printing only shows a value. Returning gives it to the caller to keep using.
- Local variables live only inside their call. Numbers are copied into a function, while array cells are shared with the caller.
- Recursion is a function calling itself on a smaller input. It needs a base case that every call moves towards.
- factorial(n) runs in O(n) time and O(n) stack space. Recursive fib is O(2ⁿ) because it repeats work. A loop brings it down to O(n).
- Write a function when steps repeat or when a block deserves a name. Use recursion when a problem is made of smaller copies of itself.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Add Two Integers](https://leetcode.com/problems/add-two-integers/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/add-two-integers.md) |
| 2 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/sqrtx.md) |
| 3 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/powx-n.md) |
| 4 | [Factorial Trailing Zeroes](https://leetcode.com/problems/factorial-trailing-zeroes/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/factorial-trailing-zeroes.md) |
