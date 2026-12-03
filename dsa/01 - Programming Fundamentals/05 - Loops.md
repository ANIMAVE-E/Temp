# Loops

*Programming Fundamentals › Loops*

> A loop repeats a block of code so you do not have to write it again and again. Want to print the numbers 1 to 100? A loop does it in three l

Source: https://algorithmxlr8.io/dsa-topic/programming-loops

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-loops-8696b681623c6b8a3075.mp4)

[![Video lesson](images/programming-loops/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-loops-8696b681623c6b8a3075.mp4)

## Introduction

A **loop** is a piece of code that repeats a block of statements again and again. You write the work once and the computer does it as many times as you ask.

Think of running laps on a track. You do not plan each lap on its own. You decide once: keep running until you have done 5 laps. The lap is the repeated work and the lap count decides when to stop.

Almost every DSA solution walks through an array, a string or a range of numbers with a loop. Counting how many times a loop runs is also how you measure the speed of code. That is why loops sit under every complexity question in interviews.

By the end of this doc you will be able to write any basic loop and trace it by hand without mistakes.

![Four kinds of loop. A while loop repeats while a condition is true. A for loop repeats a known number of times. A for each loop visits every item. A do while loop runs once and then checks.](images/programming-loops/01-overview-3c51d2ca.png)

*The four kinds of loop you will meet in every language.*

## 1. The Problem It Solves

Suppose you must print the numbers 1 to 5. Without a loop you write five print lines, one for each number.

That works for 5. Now try 1 to 100 or 1 to a million. Or try 1 to `n`, where the user types in `n`. You cannot copy a line a million times. You cannot copy it an unknown number of times at all.

| Task | Lines without a loop | Lines with a loop |
|---|---|---|
| Print 1 to 5 | 5 | 3 |
| Print 1 to 100 | 100 | 3 |
| Print 1 to 1,000,000 | 1,000,000 | 3 |
| Print 1 to n, n from input | impossible | 3 |

The copied version grows with the size of the task. It is also hard to change. To print squares instead of numbers, you would have to edit every single line.

A loop fixes both problems. You describe the repeated work once. A rule then says how many times or for how long to repeat it.

## 2. The Core Idea

Every loop is built from four parts. Once you can spot them, every loop in every language reads the same way.

- **Start**: give the **loop variable** its first value, such as `i = 1`. The loop variable is the one that changes as the loop repeats.
- **Condition**: a true or false test, such as `i ≤ 5`. The loop keeps going only while it is true.
- **Body**: the statements that repeat, such as printing `i`.
- **Update**: the change that moves the loop variable towards the end, such as `i = i + 1`.

![Loop cycle. Start with i = 1 and check i ≤ 5. If it is true, run the body, update i and check again. If it is false, the loop ends.](images/programming-loops/02-four-parts-1a1ab705.png)

*The loop checks the condition, runs the body and updates i. It repeats this until the condition is false.*

One pass of check, body and update is called an **iteration**. In this doc we also call it a **turn**. Both words mean the same thing.

Why does it stop? The update changes `i` by 1 on every turn, so `i` takes the values 1, 2, 3, 4, 5 and then 6. At 6 the test `i ≤ 5` is false, so the loop ends after exactly 5 turns.

Notice that the condition is checked one more time than the body runs. For 1 to 5 there are 6 checks and 5 turns. The last check is the one that fails.

> 💡 **Every loop needs a condition that can become false and an update that moves towards it.** Without both, the loop never ends.

## 3. The While Loop

A `while` loop repeats its body *as long as* its condition is true. You write the start before the loop and the update inside the body.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    int i = 1;
    while (i <= 5) {
        cout << i << endl;
        i++;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int i = 1;
        while (i <= 5) {
            System.out.println(i);
            i++;
        }
    }
}
```

**python**

```python
def main():
    i = 1
    while i <= 5:
        print(i)
        i += 1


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
        int i = 1;
        while (i <= 5)
        {
            Console.WriteLine(i);
            i++;
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	i := 1
	for i <= 5 {
		fmt.Println(i)
		i++
	}
}
```

On each turn the loop checks `i <= 5` and prints `i`. Then it adds 1 to `i` and checks again. Go has no `while` keyword, so it writes the same loop as `for i <= 5`.

![Turns 1 to 5 run with i from 1 to 5, then the check with i = 6 is false and the loop stops](images/programming-loops/03-while-trace-ac432e3e.png)

*Five turns print 1 to 5. The sixth check fails at i = 6.*

| Check | i | i ≤ 5? | What happens |
|---|---|---|---|
| 1 | 1 | true | print 1, i becomes 2 |
| 2 | 2 | true | print 2, i becomes 3 |
| 3 | 3 | true | print 3, i becomes 4 |
| 4 | 4 | true | print 4, i becomes 5 |
| 5 | 5 | true | print 5, i becomes 6 |
| 6 | 6 | false | loop ends |

Use `while` when you do not know in advance how many turns you need. A good example is "keep halving n until it reaches 1".

> **Note:** If you forget the update `i++`, then `i` stays 1. The condition stays true and the program prints 1 forever. This is an **infinite loop**. If a program freezes or prints without end, check the update first.

## 4. The For Loop

A `for` loop puts the start, the condition and the update together on one line. It is the best choice when you know how many turns you need.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    for (int i = 1; i <= 5; i++) {
        cout << i << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        for (int i = 1; i <= 5; i++) {
            System.out.println(i);
        }
    }
}
```

**python**

```python
def main():
    for i in range(1, 6):
        print(i)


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
        for (int i = 1; i <= 5; i++)
        {
            Console.WriteLine(i);
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	for i := 1; i <= 5; i++ {
		fmt.Println(i)
	}
}
```

In C++, Java, C# and Go the header reads `for (start; condition; update)`. Here they are `i = 1`, `i <= 5` and `i++`. It runs exactly the same steps as the while loop above in the same order. Go writes the header without brackets.

Python writes `for i in range(1, 6)` instead. You will see in a moment why the second number is 6 and not 5.

### How Range Works

Python's `range(start, stop, step)` gives the numbers from `start` up to `stop`. It moves by `step` each time. The stop value itself is not included. If you leave out the start it is 0. The step is 1 by default.

![range(5) gives 0, 1, 2, 3, 4 and the stop value 5 is excluded](images/programming-loops/04-range-75f8676a.png)

*The start is included and the stop is not, so range(5) has exactly 5 values.*

This is called a **half open range**. It includes the start and excludes the stop. That is why printing 1 to 5 needs `range(1, 6)`. It is also why `range(n)` gives exactly the n indices 0 to n − 1 of an array.

| Python | C++, Java, C#, Go header | Values |
|---|---|---|
| range(5) | i = 0; i < 5; i++ | 0, 1, 2, 3, 4 |
| range(2, 8) | i = 2; i < 8; i++ | 2, 3, 4, 5, 6, 7 |
| range(0, 10, 2) | i = 0; i < 10; i += 2 | 0, 2, 4, 6, 8 |
| range(5, 0, -1) | i = 5; i >= 1; i-- | 5, 4, 3, 2, 1 |

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    for (int i = 0; i < 5; i++) {
        cout << i << endl;
    }

    for (int i = 2; i < 8; i++) {
        cout << i << endl;
    }

    for (int i = 0; i < 10; i += 2) {
        cout << i << endl;
    }

    for (int i = 5; i >= 1; i--) {
        cout << i << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        for (int i = 0; i < 5; i++) {
            System.out.println(i);
        }

        for (int i = 2; i < 8; i++) {
            System.out.println(i);
        }

        for (int i = 0; i < 10; i += 2) {
            System.out.println(i);
        }

        for (int i = 5; i >= 1; i--) {
            System.out.println(i);
        }
    }
}
```

**python**

```python
def main():
    for i in range(5):
        print(i)

    for i in range(2, 8):
        print(i)

    for i in range(0, 10, 2):
        print(i)

    for i in range(5, 0, -1):
        print(i)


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
        for (int i = 0; i < 5; i++)
        {
            Console.WriteLine(i);
        }

        for (int i = 2; i < 8; i++)
        {
            Console.WriteLine(i);
        }

        for (int i = 0; i < 10; i += 2)
        {
            Console.WriteLine(i);
        }

        for (int i = 5; i >= 1; i--)
        {
            Console.WriteLine(i);
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	for i := 0; i < 5; i++ {
		fmt.Println(i)
	}

	for i := 2; i < 8; i++ {
		fmt.Println(i)
	}

	for i := 0; i < 10; i += 2 {
		fmt.Println(i)
	}

	for i := 5; i >= 1; i-- {
		fmt.Println(i)
	}
}
```

The last loop counts down. A negative step walks the numbers downward. This is handy for reversing or for working from the end of an array.

> 💡 **The start is included and the stop is excluded.** `range(a, b)` and `for (i = a; i < b; i++)` both run b − a times.

## 5. Looping Over a Collection

Very often you want to visit every item of a list. A **for each** loop hands you one item per turn in order. You never touch an index.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    vector<string> fruits = {"apple", "banana", "cherry"};
    for (const string& fruit : fruits) {
        cout << fruit << endl;
    }

    for (size_t i = 0; i < fruits.size(); i++) {
        cout << i << " " << fruits[i] << endl;
    }

    for (char ch : string("hello")) {
        cout << ch << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String[] fruits = {"apple", "banana", "cherry"};
        for (String fruit : fruits) {
            System.out.println(fruit);
        }

        for (int i = 0; i < fruits.length; i++) {
            System.out.println(i + " " + fruits[i]);
        }

        for (char ch : "hello".toCharArray()) {
            System.out.println(ch);
        }
    }
}
```

**python**

```python
def main():
    fruits = ["apple", "banana", "cherry"]
    for fruit in fruits:
        print(fruit)

    for i, fruit in enumerate(fruits):
        print(i, fruit)

    for ch in "hello":
        print(ch)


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
        string[] fruits = { "apple", "banana", "cherry" };
        foreach (string fruit in fruits)
        {
            Console.WriteLine(fruit);
        }

        for (int i = 0; i < fruits.Length; i++)
        {
            Console.WriteLine(i + " " + fruits[i]);
        }

        foreach (char ch in "hello")
        {
            Console.WriteLine(ch);
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fruits := []string{"apple", "banana", "cherry"}
	for _, fruit := range fruits {
		fmt.Println(fruit)
	}

	for i, fruit := range fruits {
		fmt.Println(i, fruit)
	}

	for _, ch := range "hello" {
		fmt.Println(string(ch))
	}
}
```

The first loop reads like English. For each fruit in fruits, print the fruit. It cannot run past the end of the list, so it is safer than an index loop when you only need the values.

The second loop also gives the **index**, which is the position of an item counted from 0. Python uses `enumerate` for this and Go's `range` gives both. C++, Java and C# use a normal index loop.

![The fruits list has apple at index 0, banana at 1 and cherry at 2. They are visited on turns 1, 2 and 3.](images/programming-loops/05-for-each-ad9b6b12.png)

*Turn 1 visits index 0, turn 2 index 1 and turn 3 index 2.*

The third loop visits the characters of "hello" one by one, from h to o. A string is a sequence of characters, so it loops just like a list. In Go each character comes as a `rune`, which is a character code. That is why Go prints `string(ch)`.

> **Note:** Do not add or remove items of a list while a for each loop walks over it. The positions shift under the loop, so items get skipped or the program stops with an error. Build a new list instead.

## 6. Break and Continue

Two keywords change the normal flow of a loop. `break` leaves the loop at once. `continue` skips the rest of the current turn and jumps to the next one.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    for (int i = 1; i < 100; i++) {
        if (i == 5) {
            break;
        }
        cout << i << endl;
    }

    for (int i = 1; i <= 10; i++) {
        if (i % 2 == 0) {
            continue;
        }
        cout << i << endl;
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        for (int i = 1; i < 100; i++) {
            if (i == 5) {
                break;
            }
            System.out.println(i);
        }

        for (int i = 1; i <= 10; i++) {
            if (i % 2 == 0) {
                continue;
            }
            System.out.println(i);
        }
    }
}
```

**python**

```python
def main():
    for i in range(1, 100):
        if i == 5:
            break
        print(i)

    for i in range(1, 11):
        if i % 2 == 0:
            continue
        print(i)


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
        for (int i = 1; i < 100; i++)
        {
            if (i == 5)
            {
                break;
            }
            Console.WriteLine(i);
        }

        for (int i = 1; i <= 10; i++)
        {
            if (i % 2 == 0)
            {
                continue;
            }
            Console.WriteLine(i);
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	for i := 1; i < 100; i++ {
		if i == 5 {
			break
		}
		fmt.Println(i)
	}

	for i := 1; i <= 10; i++ {
		if i%2 == 0 {
			continue
		}
		fmt.Println(i)
	}
}
```

The first loop could run 99 times. But when `i` becomes 5, `break` runs before the print. So it prints only 1, 2, 3 and 4.

In the second loop `i % 2` is the remainder after dividing by 2. It is 0 for even numbers. So `continue` skips the print for 2, 4, 6, 8 and 10. The loop prints 1, 3, 5, 7 and 9.

![With i from 1 to 99, break leaves the loop and only 1 2 3 4 is printed. With i from 1 to 10, continue skips a turn and 1 3 5 7 9 is printed.](images/programming-loops/06-break-continue-5eafc405.png)

*break ends the whole loop, while continue ends only the current turn.*

`break` is perfect for searching. Once you find what you want, there is no reason to keep looping.

> 💡 **break exits the loop and continue skips one turn.** In a for loop the update still runs after continue, so the loop moves on.

## 7. Nested Loops

A **nested loop** is a loop inside the body of another loop. For every single turn of the outer loop, the inner loop runs all the way through.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    for (int i = 1; i < 4; i++) {
        for (int j = 1; j < 4; j++) {
            cout << i << " " << j << endl;
        }
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        for (int i = 1; i < 4; i++) {
            for (int j = 1; j < 4; j++) {
                System.out.println(i + " " + j);
            }
        }
    }
}
```

**python**

```python
def main():
    for i in range(1, 4):
        for j in range(1, 4):
            print(i, j)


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
        for (int i = 1; i < 4; i++)
        {
            for (int j = 1; j < 4; j++)
            {
                Console.WriteLine(i + " " + j);
            }
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	for i := 1; i < 4; i++ {
		for j := 1; j < 4; j++ {
			fmt.Println(i, j)
		}
	}
}
```

![The outer i takes 1, 2 and 3. For each of them the inner j runs 1, 2 and 3. That prints 9 pairs from 1 1 to 3 3.](images/programming-loops/07-nested-998154e6.png)

*The inner loop starts again from j = 1 on every outer turn.*

The outer loop runs 3 turns and the inner loop runs 3 turns for each of them. So the print runs 3 × 3 = 9 times. In general, an outer loop of n turns around an inner loop of m turns does n × m work.

Picture the outer loop as rows and the inner loop as columns. Grids, multiplication tables, pattern printing and comparing every pair of items all use this shape.

> **Note:** Give each loop its own variable, usually `i` for the outer loop and `j` for the inner one. If both loops change the same variable, the inner loop moves the outer counter and the turns go wrong.

## 8. The Do While Loop

Sometimes the body must run once before there is anything to check. Asking for input until the answer is valid is a good example. A **do while** loop runs the body first and checks the condition after it.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    vector<string> simulatedInputs = {"no", "maybe", "yes"};
    int index = 0;
    string answer;
    do {
        answer = simulatedInputs[index];
        index++;
        cout << "Type yes to continue: " << answer << endl;
    } while (answer != "yes");
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String[] simulatedInputs = {"no", "maybe", "yes"};
        int index = 0;
        String answer;
        do {
            answer = simulatedInputs[index];
            index++;
            System.out.println("Type yes to continue: " + answer);
        } while (!answer.equals("yes"));
    }
}
```

**python**

```python
def main():
    simulated_inputs = ["no", "maybe", "yes"]
    index = 0
    while True:
        answer = simulated_inputs[index]
        index += 1
        print(f"Type yes to continue: {answer}")
        if answer == "yes":
            break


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
        string[] simulatedInputs = { "no", "maybe", "yes" };
        int index = 0;
        string answer;
        do
        {
            answer = simulatedInputs[index];
            index++;
            Console.WriteLine("Type yes to continue: " + answer);
        } while (answer != "yes");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	simulatedInputs := []string{"no", "maybe", "yes"}
	index := 0
	for {
		answer := simulatedInputs[index]
		index++
		fmt.Println("Type yes to continue: " + answer)
		if answer == "yes" {
			break
		}
	}
}
```

The program does not wait for the keyboard. The list `simulatedInputs` stands in for what a user would type: "no", then "maybe", then "yes".

![Start with index = 0. Run the body that reads and prints the answer. Then check whether the answer is not yes. If it is not yes, repeat. Otherwise the loop ends.](images/programming-loops/08-do-while-701b1d27.png)

*The body runs before the first check, so it always runs at least once.*

| Turn | answer | answer ≠ "yes"? | Next |
|---|---|---|---|
| 1 | no | true | repeat |
| 2 | maybe | true | repeat |
| 3 | yes | false | loop ends |

C++, Java and C# have a real `do { ... } while (condition);` loop. Python and Go do not have one, so they use an endless loop instead. Python writes `while True` and Go writes a `for` with no condition. The loop ends with `break` when the answer is "yes". All five versions print the same three lines.

## 9. Common Loop Patterns

Most loops in real code follow a handful of small patterns. Learn these five and you can write almost every beginner loop.

| Pattern | Start value | Each turn | Example → result |
|---|---|---|---|
| Sum | total = 0 | total += n | [4, 8, 15, 16, 23] → 66 |
| Count | count = 0 | count += 1 when a test holds | vowels in "education" → 5 |
| Max | best = first item | best = n when n > best | [4, 8, 15, 16, 23, 42, 9] → 42 |
| Search | found = false | found = true and break on a match | "Riya" in [Amit, Riya, Sara] → true |
| Build | empty list | append a new item | squares of [1, 2, 3, 4] → [1, 4, 9, 16] |

An **accumulator** is a variable that carries a running result from turn to turn. Sum, count and max are all accumulators. They differ only in their start value and in how each turn updates them.

The start value matters. A sum starts at 0 because adding 0 changes nothing. A max starts at the first item and not at 0. If every number were negative, 0 would win by mistake.

Patterns also combine. The average of [10, 20, 30, 40] is the sum divided by the count, so it is 100 / 4 = 25.0. **FizzBuzz** loops over 1 to 15 and decides what to print for each number. Multiples of 3 print "Fizz" and multiples of 5 print "Buzz". Multiples of both print "FizzBuzz". Every other number prints itself.

> 💡 **Set the start value before the loop and update it inside the loop. Then use it after the loop.** Every accumulator follows these three steps.

## 10. Step by Step Example

Let us run the sum pattern by hand on `numbers = [4, 8, 15, 16, 23]`. The loop variable `n` takes each item in turn. `total` holds the running sum.

### Before the Loop

`total = 0` and no item has been visited yet.

![The array 4, 8, 15, 16, 23 sits at indices 0 to 4. No item is visited yet and total = 0.](images/programming-loops/09-sum-start-b5842572.png)

*Before the loop the running total is 0.*

### Add 4 Then 8

Turn 1: `n = 4`, so total = 0 + 4 = 4. Turn 2: `n = 8`, so total = 4 + 8 = 12.

### Add 15

`n = 15`, so total = 12 + 15 = 27. The first two items are done and the last two are not reached yet.

![4 and 8 are already added. The loop is at index 2 with n = 15, so total = 12 + 15 = 27.](images/programming-loops/10-sum-turn-3-d7da1513.png)

*Turn 3 adds 15 to the running total of 12.*

### Add 16 Then 23

Turn 4: total = 27 + 16 = 43. Turn 5: total = 43 + 23 = 66. No items are left, so the loop ends.

![All five items are visited. The last turn has n = 23, so total = 43 + 23 = 66.](images/programming-loops/11-sum-end-9bb360d8.png)

*After the last turn the total is 66. That is the answer.*

| Turn | n | Update | total |
|---|---|---|---|
| 0 | none | start | 0 |
| 1 | 4 | 0 + 4 | 4 |
| 2 | 8 | 4 + 8 | 12 |
| 3 | 15 | 12 + 15 | 27 |
| 4 | 16 | 27 + 16 | 43 |
| 5 | 23 | 43 + 23 | 66 |

The loop ran 5 turns, one per item. The answer is **66**. Check: 4 + 8 + 15 + 16 + 23 = 66.

### Find the Largest Value

Now let us run the max pattern on `[4, 8, 15, 16, 23, 42, 9]`. `best` starts at the first item, which is 4.

| Turn | n | n > best? | best |
|---|---|---|---|
| 1 | 4 | no, 4 = 4 | 4 |
| 2 | 8 | yes | 8 |
| 3 | 15 | yes | 15 |
| 4 | 16 | yes | 16 |
| 5 | 23 | yes | 23 |
| 6 | 42 | yes | 42 |
| 7 | 9 | no, 9 < 42 | 42 |

The answer is **42**. Turn 1 compares 4 with itself, which changes nothing but keeps the loop simple.

## 11. Code Implementation

The program below puts each pattern into a small function: `sumOf`, `largest`, `countVowels`, `contains`, `squares`, `average` and `fizzBuzz`. `main` calls each one with the examples from this doc.

C# uses PascalCase names and Python uses snake_case names such as `sum_of`. The sum function is not called `sum` because `sum` is a built in function in Python.

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int sumOf(const vector<int>& numbers) {
    int total = 0;
    for (int n : numbers) {
        total += n;
    }
    return total;
}

int largest(const vector<int>& numbers) {
    int best = numbers[0];
    for (int n : numbers) {
        if (n > best) {
            best = n;
        }
    }
    return best;
}

int countVowels(const string& word) {
    int count = 0;
    for (char ch : word) {
        if (string("aeiou").find(ch) != string::npos) {
            count++;
        }
    }
    return count;
}

bool contains(const vector<string>& names, const string& target) {
    bool found = false;
    for (const string& name : names) {
        if (name == target) {
            found = true;
            break;
        }
    }
    return found;
}

vector<int> squares(const vector<int>& numbers) {
    vector<int> result;
    for (int n : numbers) {
        result.push_back(n * n);
    }
    return result;
}

double average(const vector<int>& numbers) {
    int total = 0;
    for (int n : numbers) {
        total += n;
    }
    return (double) total / numbers.size();
}

void fizzBuzz(int limit) {
    for (int n = 1; n <= limit; n++) {
        if (n % 3 == 0 && n % 5 == 0) {
            cout << "FizzBuzz" << endl;
        } else if (n % 3 == 0) {
            cout << "Fizz" << endl;
        } else if (n % 5 == 0) {
            cout << "Buzz" << endl;
        } else {
            cout << n << endl;
        }
    }
}

int main() {
    cout << sumOf({4, 8, 15, 16, 23}) << endl;
    cout << largest({4, 8, 15, 16, 23, 42, 9}) << endl;
    cout << countVowels("education") << endl;
    cout << boolalpha << contains({"Amit", "Riya", "Sara"}, "Riya") << endl;
    for (int s : squares({1, 2, 3, 4})) {
        cout << s << " ";
    }
    cout << endl;
    cout << fixed << setprecision(1) << average({10, 20, 30, 40}) << endl;
    fizzBuzz(15);
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static int sumOf(int[] numbers) {
        int total = 0;
        for (int n : numbers) {
            total += n;
        }
        return total;
    }

    static int largest(int[] numbers) {
        int best = numbers[0];
        for (int n : numbers) {
            if (n > best) {
                best = n;
            }
        }
        return best;
    }

    static int countVowels(String word) {
        int count = 0;
        for (char ch : word.toCharArray()) {
            if ("aeiou".indexOf(ch) >= 0) {
                count++;
            }
        }
        return count;
    }

    static boolean contains(String[] names, String target) {
        boolean found = false;
        for (String name : names) {
            if (name.equals(target)) {
                found = true;
                break;
            }
        }
        return found;
    }

    static List<Integer> squares(int[] numbers) {
        List<Integer> result = new ArrayList<>();
        for (int n : numbers) {
            result.add(n * n);
        }
        return result;
    }

    static double average(int[] numbers) {
        int total = 0;
        for (int n : numbers) {
            total += n;
        }
        return (double) total / numbers.length;
    }

    static void fizzBuzz(int limit) {
        for (int n = 1; n <= limit; n++) {
            if (n % 3 == 0 && n % 5 == 0) {
                System.out.println("FizzBuzz");
            } else if (n % 3 == 0) {
                System.out.println("Fizz");
            } else if (n % 5 == 0) {
                System.out.println("Buzz");
            } else {
                System.out.println(n);
            }
        }
    }

    public static void main(String[] args) {
        System.out.println(sumOf(new int[]{4, 8, 15, 16, 23}));
        System.out.println(largest(new int[]{4, 8, 15, 16, 23, 42, 9}));
        System.out.println(countVowels("education"));
        System.out.println(contains(new String[]{"Amit", "Riya", "Sara"}, "Riya"));
        for (int s : squares(new int[]{1, 2, 3, 4})) {
            System.out.print(s + " ");
        }
        System.out.println();
        System.out.println(average(new int[]{10, 20, 30, 40}));
        fizzBuzz(15);
    }
}
```

**python**

```python
def sum_of(numbers):
    total = 0
    for n in numbers:
        total += n
    return total


def largest(numbers):
    best = numbers[0]
    for n in numbers:
        if n > best:
            best = n
    return best


def count_vowels(word):
    count = 0
    for ch in word:
        if ch in "aeiou":
            count += 1
    return count


def contains(names, target):
    found = False
    for name in names:
        if name == target:
            found = True
            break
    return found


def squares(numbers):
    result = []
    for n in numbers:
        result.append(n * n)
    return result


def average(numbers):
    total = 0
    for n in numbers:
        total += n
    return total / len(numbers)


def fizz_buzz(limit):
    for n in range(1, limit + 1):
        if n % 3 == 0 and n % 5 == 0:
            print("FizzBuzz")
        elif n % 3 == 0:
            print("Fizz")
        elif n % 5 == 0:
            print("Buzz")
        else:
            print(n)


def main():
    print(sum_of([4, 8, 15, 16, 23]))
    print(largest([4, 8, 15, 16, 23, 42, 9]))
    print(count_vowels("education"))
    print(contains(["Amit", "Riya", "Sara"], "Riya"))
    for s in squares([1, 2, 3, 4]):
        print(s, end=" ")
    print()
    print(average([10, 20, 30, 40]))
    fizz_buzz(15)


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int SumOf(int[] numbers)
    {
        int total = 0;
        foreach (int n in numbers)
        {
            total += n;
        }
        return total;
    }

    static int Largest(int[] numbers)
    {
        int best = numbers[0];
        foreach (int n in numbers)
        {
            if (n > best)
            {
                best = n;
            }
        }
        return best;
    }

    static int CountVowels(string word)
    {
        int count = 0;
        foreach (char ch in word)
        {
            if ("aeiou".IndexOf(ch) >= 0)
            {
                count++;
            }
        }
        return count;
    }

    static bool Contains(string[] names, string target)
    {
        bool found = false;
        foreach (string name in names)
        {
            if (name == target)
            {
                found = true;
                break;
            }
        }
        return found;
    }

    static List<int> Squares(int[] numbers)
    {
        List<int> result = new List<int>();
        foreach (int n in numbers)
        {
            result.Add(n * n);
        }
        return result;
    }

    static double Average(int[] numbers)
    {
        int total = 0;
        foreach (int n in numbers)
        {
            total += n;
        }
        return (double)total / numbers.Length;
    }

    static void FizzBuzz(int limit)
    {
        for (int n = 1; n <= limit; n++)
        {
            if (n % 3 == 0 && n % 5 == 0)
            {
                Console.WriteLine("FizzBuzz");
            }
            else if (n % 3 == 0)
            {
                Console.WriteLine("Fizz");
            }
            else if (n % 5 == 0)
            {
                Console.WriteLine("Buzz");
            }
            else
            {
                Console.WriteLine(n);
            }
        }
    }

    static void Main()
    {
        Console.WriteLine(SumOf(new int[] { 4, 8, 15, 16, 23 }));
        Console.WriteLine(Largest(new int[] { 4, 8, 15, 16, 23, 42, 9 }));
        Console.WriteLine(CountVowels("education"));
        Console.WriteLine(Contains(new string[] { "Amit", "Riya", "Sara" }, "Riya") ? "true" : "false");
        foreach (int s in Squares(new int[] { 1, 2, 3, 4 }))
        {
            Console.Write(s + " ");
        }
        Console.WriteLine();
        Console.WriteLine(Average(new int[] { 10, 20, 30, 40 }).ToString("0.0"));
        FizzBuzz(15);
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

func sumOf(numbers []int) int {
	total := 0
	for _, n := range numbers {
		total += n
	}
	return total
}

func largest(numbers []int) int {
	best := numbers[0]
	for _, n := range numbers {
		if n > best {
			best = n
		}
	}
	return best
}

func countVowels(word string) int {
	count := 0
	for _, ch := range word {
		if strings.ContainsRune("aeiou", ch) {
			count++
		}
	}
	return count
}

func contains(names []string, target string) bool {
	found := false
	for _, name := range names {
		if name == target {
			found = true
			break
		}
	}
	return found
}

func squares(numbers []int) []int {
	result := []int{}
	for _, n := range numbers {
		result = append(result, n*n)
	}
	return result
}

func average(numbers []int) float64 {
	total := 0
	for _, n := range numbers {
		total += n
	}
	return float64(total) / float64(len(numbers))
}

func fizzBuzz(limit int) {
	for n := 1; n <= limit; n++ {
		if n%3 == 0 && n%5 == 0 {
			fmt.Println("FizzBuzz")
		} else if n%3 == 0 {
			fmt.Println("Fizz")
		} else if n%5 == 0 {
			fmt.Println("Buzz")
		} else {
			fmt.Println(n)
		}
	}
}

func main() {
	fmt.Println(sumOf([]int{4, 8, 15, 16, 23}))
	fmt.Println(largest([]int{4, 8, 15, 16, 23, 42, 9}))
	fmt.Println(countVowels("education"))
	fmt.Println(contains([]string{"Amit", "Riya", "Sara"}, "Riya"))
	for _, s := range squares([]int{1, 2, 3, 4}) {
		fmt.Print(s, " ")
	}
	fmt.Println()
	fmt.Printf("%.1f\n", average([]int{10, 20, 30, 40}))
	fizzBuzz(15)
}
```

- `sumOf` starts `total` at 0 and adds each `n`, exactly like the dry run. It returns 66.
- `largest` starts `best` at `numbers[0]` and replaces it whenever a bigger `n` appears. It returns 42 and expects a list that is not empty.
- `countVowels` loops over the characters of the word and adds 1 when the character is one of "aeiou". The word "education" has five of them (e u a i o), so it returns 5.
- `contains` sets `found` to true and leaves with `break` at the first match, so the names after "Riya" are never checked.
- `squares` starts with an empty list and appends `n * n` on each turn, giving 1 4 9 16.
- `average` turns `total` into a decimal number before dividing. Without that step, the other four languages would do whole number division and drop the fraction. For example, 7 / 2 would give 3. C++, C# and Go are told to print one decimal place. So all five languages print 25.0.
- The output is 66, 42, 5, true, 1 4 9 16, 25.0 and then the 15 FizzBuzz lines. Python prints `True` with a capital T.

## 12. Time and Space Complexity

The time a loop takes grows with the number of turns it runs. Counting turns is the first step of every complexity question.

| Loop shape | Time | Space | Why |
|---|---|---|---|
| One loop over n items | O(n) | O(1) | One turn per item, a few variables |
| Loop that may break early | O(n) worst case | O(1) | May stop at once, may check all n |
| Nested loop, n by n | O(n²) | O(1) | n inner turns for each of n outer turns |
| Loop that builds a list | O(n) | O(n) | The new list holds n items |

`sumOf`, `largest`, `countVowels` and `average` visit every item once, so each is O(n) time and O(1) extra space. `fizzBuzz` is O(n) for the numbers 1 to n.

`contains` is O(n) in the worst case, when the name is last or missing. Thanks to `break`, its best case is a single turn.

The 3 by 3 nested example does 9 turns. With 1,000 turns in each loop it would do 1,000,000. That is why nested loops are the first place to look when code is slow.

`squares` returns a new list of n items, so it needs O(n) extra space.

## 13. Common Mistakes

These are the loop bugs beginners hit most often.

- **Forgetting the update.** A while loop without `i++` never ends. Fix: check that every turn moves the loop variable towards making the condition false.
- **Off by one errors.** The loop runs one turn too many or too few. For example, `i <= n` over array indices 0 to n − 1 reads past the end. Fix: for n items use `i = 0` while `i < n`. Also remember that `range` excludes its stop value.
- **Mixing up break and continue.** `break` ends the whole loop, but `continue` only ends the current turn. Fix: decide whether you want to stop or to skip before you write it.
- **continue before the update in a while loop.** If `i++` comes after `continue`, the update is skipped and the loop never ends. Fix: put the update first. You can also use a for loop, because its update runs even after continue.
- **Wrong start value.** Starting a max at 0 gives 0 for [−5, −2, −9], but the answer is −2. Fix: start a max or min at the first item.
- **Changing a list while looping over it.** Items get skipped or the program stops with an error. Fix: loop over the old list and build a new list with the items you keep.

## 14. When To Use It

Look for these signals in a problem statement.

- It says **for every**, **for each** or **all** items of an array, a string or a range of numbers.
- It asks for a **total, a count or the maximum or minimum**. It may also ask whether something **exists**.
- It says **repeat until** or **keep going while** something holds. That points to a while or do while loop.
- It needs **every pair** of items or a grid of rows and columns. That points to nested loops.

![A decision chart for work that repeats. Use for or for each when the count is known or there is a list. Otherwise use do while if the body must run at least once, and while in every other case.](images/programming-loops/12-when-to-use-9f6f6421.png)

*Pick the loop by asking what you know before the loop starts.*

### Classic Problems

- Print the numbers 1 to n, or the multiplication table of a given number.
- Sum of the first n numbers and the count of even numbers in a list.
- Find the largest and the smallest number in an array.
- Count the vowels in a string, or reverse a string by looping backwards.
- Fizz Buzz (LeetCode 412).

## 15. Key Takeaways

- A loop repeats a body of code. Every loop has four parts: start, condition, body and update.
- The condition must become false at some point, or the loop runs forever.
- Use for when the count is known and for each to visit every item. Use while to repeat until something changes, and do while when the body must run at least once.
- `range` and the usual for loop include the start and exclude the stop, so they run stop − start times.
- `break` leaves the loop and `continue` skips to the next turn.
- Most beginner loops are a sum, a count or a max. The rest are a search or a build. Each one sets a start value before the loop and updates it on every turn. The result is used after the loop.
- One loop over n items is O(n), and a loop inside a loop over n items is O(n²).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/fibonacci-number.md) |
| 2 | [Number of Steps to Reduce a Number to Zero](https://leetcode.com/problems/number-of-steps-to-reduce-a-number-to-zero/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/number-of-steps-to-reduce-a-number-to-zero.md) |
| 3 | [Power of Two](https://leetcode.com/problems/power-of-two/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/power-of-two.md) |
| 4 | [Add Digits](https://leetcode.com/problems/add-digits/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/add-digits.md) |
