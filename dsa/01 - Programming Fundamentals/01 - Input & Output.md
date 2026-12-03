# Input & Output

*Programming Fundamentals › Input & Output*

> Every program you will ever write does the same simple dance. It takes some input, does a little thinking, and produces some output. Learn t

Source: https://algorithmxlr8.io/dsa-topic/programming-input-output

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-input-output-dc5f72d791889476147b.mp4)

[![Video lesson](images/programming-input-output/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-input-output-dc5f72d791889476147b.mp4)

## Introduction

**Input and output**, often shortened to I/O, is how a program talks to the outside world. **Input** is the data a program reads, such as numbers you type. **Output** is what it shows back, such as a result printed on the screen.

Think of a calculator. You press the keys, and that is the input. It works out the answer and shows it on the display, and that is the output. Every program has this same shape: read, work and print.

Practice sites such as Codeforces, CodeChef and HackerRank use a judge. The judge feeds hidden inputs to your program and compares what you print with the expected answer. If you read the input wrongly or print in the wrong format, even a correct idea fails.

By the end you will be able to read the common input formats and print the answer exactly as a judge wants it. We finish by tracing one full program by hand and writing it in all five languages.

![Input 4 and 5 2 9 1 is read by a program that adds the numbers and prints Sum: 17](images/programming-input-output/01-overview-79e02bb7.png)

*A program reads input, does the work and prints the output.*

## 1. The Problem It Solves

We will use one task through the whole doc. The input is a count followed by that many numbers: `4` on line 1 and `5 2 9 1` on line 2. We have to print the sum, the largest number and the average.

### The Naive Way

The first idea is to write the numbers straight into the code as `nums = [5, 2, 9, 1]`. The program prints the right sum of 17. But it works only for this one list.

A judge runs your program on many hidden inputs. Hard coded values give the same output every time, so the program fails all the other tests. You would have to edit the code for every new list.

### Why Reading Alone Is Not Enough

So the program must read the numbers. But a program always reads **text**, which is a sequence of characters. This is true even when the user types digits. The typed 5 arrives as the character `"5"` and not as the number 5.

Text cannot do maths. In Python `"5" * 2` repeats the text and gives `"55"` instead of 10. In Java `"5" + 2` joins the two into `"52"`.

![Text 5 times 2 in Python gives 55, while the number 5 times 2 gives 10](images/programming-input-output/02-text-vs-number-cf97a268.png)

*The same 5 gives 55 as text and 10 as a number.*

So every program needs two skills. It must turn the input text into values it can work with. Then it must turn the results back into text in the exact format the problem asks for.

## 2. The Core Idea

All input arrives as one **stream** of characters, and all output leaves as one stream too. A stream is data that flows in order, one character after another. Think of water flowing through a pipe.

The input side is called **standard input** (stdin) and the output side is **standard output** (stdout). A judge connects its test file to your stdin and reads your stdout.

To use the input, the program splits the stream into **tokens**. A token is a piece of text between spaces and new lines, so the line `5 2 9 1` holds 4 tokens. The program converts each token to the right type. Then it does the work and prints the result as text.

![The text 5 2 9 1 is split into 4 tokens, converted to the numbers 5, 2, 9, 1, then added and printed as Sum: 17](images/programming-input-output/03-core-idea-f9747a8f.png)

*The text becomes tokens, the tokens become numbers and the sum is printed.*

> 💡 **Read the text and split it into tokens. Convert each token, do the work and print the result in the exact format asked.**

Why does this always work? Spaces and new lines only separate values. They never belong to a value. Once the stream is cut at them, each token is exactly one value. Converting it gives the number the user meant.

## 3. Printing Output

Printing is how your program talks back. You will use it in every program. It prints your answers, and it also shows you what your code is doing.

Here is the classic first program in all five languages. Each one prints `Hello, World!` and then moves to a new line.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "Hello, World!\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
    }
}
```

**python**

```python
def main():
    print("Hello, World!")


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
        Console.WriteLine("Hello, World!");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println("Hello, World!")
}
```

Text inside double quotes is a **string**. It is printed exactly as written. `\n` is the **new line character**, and it moves the cursor to the start of the next line.

> **Note:** Every code block on this page is a complete program that you can run as it is. The includes and imports at the top are the usual setup. The lines that matter sit inside `main`.

### Same Line or New Line

Most print commands add a new line at the end. Sometimes you want several pieces on one line. For that every language also has a print that stays on the same line.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "Hello ";
    cout << "World\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.print("Hello ");
        System.out.println("World");
    }
}
```

**python**

```python
def main():
    print("Hello", end=" ")
    print("World")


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
        Console.Write("Hello ");
        Console.WriteLine("World");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Print("Hello ")
	fmt.Println("World")
}
```

All five print `Hello World` on one line. Python swaps the new line for a space with `end=" "`. Java has `print` and `println`. C# has `Write` and `WriteLine`, and Go has `Print` and `Println`. C++ adds a new line only where you write `\n`.

### Printing Values

Usually you print a variable mixed with text. Here `name = "Riya"` and `score = 42`.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string name = "Riya";
    int score = 42;
    cout << name << " scored " << score << " points\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String name = "Riya";
        int score = 42;
        System.out.println(name + " scored " + score + " points");
    }
}
```

**python**

```python
def main():
    name = "Riya"
    score = 42
    print(f"{name} scored {score} points")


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
        int score = 42;
        Console.WriteLine($"{name} scored {score} points");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	name := "Riya"
	score := 42
	fmt.Printf("%s scored %d points\n", name, score)
}
```

All five print `Riya scored 42 points`. Python uses an **f-string**. This is text that starts with f, and each `{name}` inside it is replaced by the value. C# does the same with `$"..."`.

Java joins pieces with `+`, which is called **concatenation**. C++ sends each piece to `cout` in turn. Go's `Printf` fills `%s` with text and `%d` with a whole number.

## 4. Formatting Output

Raw values do not always look the way a problem wants. **Formatting** means controlling how a value looks when it is printed. For example, you may choose the number of decimals or what goes between list items.

### Decimal Places

A value like `pi = 3.14159265` prints with many digits. Most problems ask for a fixed number of decimals, such as 2.

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
using namespace std;

int main() {
    double pi = 3.14159265;
    cout << round(pi * 100.0) / 100.0 << "\n";
    cout << fixed << setprecision(2) << pi << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        double pi = 3.14159265;
        System.out.println(Math.round(pi * 100.0) / 100.0);
        System.out.printf("%.2f%n", pi);
    }
}
```

**python**

```python
def main():
    pi = 3.14159265
    print(round(pi, 2))
    print(f"{pi:.2f}")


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
        double pi = 3.14159265;
        Console.WriteLine(Math.Round(pi, 2));
        Console.WriteLine(pi.ToString("F2"));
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
	pi := 3.14159265
	fmt.Println(math.Round(pi*100) / 100)
	fmt.Printf("%.2f\n", pi)
}
```

Both lines print `3.14`. The first line rounds the number to 2 decimals and prints it. The second line formats it with exactly 2 digits after the decimal point. In C++ `round` comes from cmath and `setprecision` comes from iomanip.

You can see the difference with a value like 2.5. Rounding to 2 decimals prints `2.5`, but formatting prints `2.50`. When a problem says "print exactly 2 decimals", use formatting.

> **Note:** Formatting changes only the printed text. The value stored in `pi` is still 3.14159265.

### Printing a List

For `nums = [5, 2, 9, 1]` a problem usually wants the values on one line, separated by spaces or by commas.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {5, 2, 9, 1};
    for (size_t i = 0; i < nums.size(); i++) {
        if (i > 0) cout << " ";
        cout << nums[i];
    }
    cout << "\n";
    for (size_t i = 0; i < nums.size(); i++) {
        if (i > 0) cout << ", ";
        cout << nums[i];
    }
    cout << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {5, 2, 9, 1};
        String[] parts = new String[nums.length];
        for (int i = 0; i < nums.length; i++) {
            parts[i] = String.valueOf(nums[i]);
        }
        System.out.println(String.join(" ", parts));
        System.out.println(String.join(", ", parts));
    }
}
```

**python**

```python
def main():
    nums = [5, 2, 9, 1]
    print(*nums)
    print(", ".join(map(str, nums)))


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
        int[] nums = { 5, 2, 9, 1 };
        Console.WriteLine(string.Join(" ", nums));
        Console.WriteLine(string.Join(", ", nums));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func main() {
	nums := []int{5, 2, 9, 1}
	parts := make([]string, len(nums))
	for i, x := range nums {
		parts[i] = strconv.Itoa(x)
	}
	fmt.Println(strings.Join(parts, " "))
	fmt.Println(strings.Join(parts, ", "))
}
```

Each version prints `5 2 9 1` and then `5, 2, 9, 1`. The text between two values is called the **separator**. It goes only between values, so no extra space is left at the end of the line.

Python's `print(*nums)` passes every item to print as a separate value. Print then puts one space between them. If you print `nums` directly you get brackets as in `[5, 2, 9, 1]`, and most problems do not want that.

> 💡 **Match the required output format exactly.** Many answers are marked wrong only because of a missing space, an extra line or a different number of decimals.

## 5. Reading Input

Reading input lets a program work on data it did not know in advance. The program pauses and waits for the data, which you type or the judge sends. Then it stores what it reads.

There are two styles of reading. A **line reader** returns one whole line as text: `getline`, `nextLine()`, `input()`, `Console.ReadLine()` and Go's `ReadString('\n')`.

A **token reader** skips spaces and new lines and reads one value at a time. The value comes already converted to the type of the variable. Examples are `cin`, `sc.nextInt()` and Go's `fmt.Fscan`. Python and C# have no built in token reader, so they read a line and split it.

In this example the input is a name on line 1 and a number on line 2. They are `Riya` and `5`.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string name;
    getline(cin, name);
    int n;
    cin >> n;
    cout << "Hello, " << name << "\n";
    cout << n * 2 << "\n";
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String name = sc.nextLine();
        int n = sc.nextInt();
        System.out.println("Hello, " + name);
        System.out.println(n * 2);
    }
}
```

**python**

```python
def main():
    name = input()
    n = int(input())
    print("Hello,", name)
    print(n * 2)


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
        string name = Console.ReadLine();
        int n = int.Parse(Console.ReadLine());
        Console.WriteLine("Hello, " + name);
        Console.WriteLine(n * 2);
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	name, _ := reader.ReadString('\n')
	name = strings.TrimSpace(name)
	var n int
	fmt.Fscan(reader, &n)
	fmt.Println("Hello, " + name)
	fmt.Println(n * 2)
}
```

The output is `Hello, Riya` and `10`. Python's print puts one space between its arguments, so `"Hello,"` and `name` come out as `Hello, Riya`.

Python and C# read the number as a line of text and convert it with `int(...)` and `int.Parse(...)`. C++, Java and Go read it with a token reader. Go's `ReadString` keeps the new line at the end, so `strings.TrimSpace` removes it.

### Converting Text to Numbers

To **convert** a value means to turn it from one type into another. Here we turn text into a number, which is also called parsing. Use the whole number version for counts and the decimal version for prices or averages.

| Language | Text to whole number | Text to decimal |
|---|---|---|
| C++ | `stoi(s)` | `stod(s)` |
| Java | `Integer.parseInt(s)` | `Double.parseDouble(s)` |
| Python | `int(s)` | `float(s)` |
| C# | `int.Parse(s)` | `double.Parse(s)` |
| Go | `strconv.Atoi(s)` | `strconv.ParseFloat(s, 64)` |

Take the text `"19.99"`. Converted to a decimal it becomes 19.99, and 19.99 × 2 = 39.98. Converted to a whole number it fails with an error in Java, Python, C# and Go. C++ `stoi` quietly stops at the decimal point and gives 19.

> 💡 **If your math gives a strange result, first check that you converted the input from text to a number.**

## 6. Reading Many Values

Most problems give several values. They may sit on one line separated by spaces, or come one per line.

### Two Values on One Line

Read two numbers from the line `3 4` and print their sum, difference and product.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int a, b;
    cin >> a >> b;
    cout << "Sum: " << a + b << "\n";
    cout << "Difference: " << a - b << "\n";
    cout << "Product: " << a * b << "\n";
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        int b = sc.nextInt();
        System.out.println("Sum: " + (a + b));
        System.out.println("Difference: " + (a - b));
        System.out.println("Product: " + (a * b));
    }
}
```

**python**

```python
def main():
    a, b = map(int, input().split())
    print("Sum:", a + b)
    print("Difference:", a - b)
    print("Product:", a * b)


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
        string[] parts = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        int a = int.Parse(parts[0]);
        int b = int.Parse(parts[1]);
        Console.WriteLine("Sum: " + (a + b));
        Console.WriteLine("Difference: " + (a - b));
        Console.WriteLine("Product: " + (a * b));
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	var a, b int
	fmt.Fscan(reader, &a, &b)
	fmt.Println("Sum:", a+b)
	fmt.Println("Difference:", a-b)
	fmt.Println("Product:", a*b)
}
```

The output is `Sum: 7`, `Difference: -1` and `Product: 12`. A token reader skips the space between 3 and 4 and the new line after 4, so it reads exactly two values.

![The input holds 3, a space, 4 and a new line. 3 goes into a and 4 goes into b. The space and the new line are skipped, so a + b = 7.](images/programming-input-output/04-tokens-22e44f1c.png)

*A token reader keeps 3 and 4 and skips the space and the new line.*

In Java the brackets in `"Sum: " + (a + b)` matter. Without them Java works from left to right. `"Sum: " + 3` gives `"Sum: 3"`, and adding 4 then gives `"Sum: 34"`.

### A Whole Line of Numbers

When one line holds many numbers, read the whole line first. Then split it into tokens and convert each one. For the line `5 2 9 1` the sum is 5 + 2 + 9 + 1 = 17.

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main() {
    string line;
    getline(cin, line);
    stringstream ss(line);
    int x, sum = 0;
    while (ss >> x) sum += x;
    cout << sum << "\n";
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String[] parts = sc.nextLine().trim().split("\\s+");
        int sum = 0;
        for (String p : parts) sum += Integer.parseInt(p);
        System.out.println(sum);
    }
}
```

**python**

```python
def main():
    nums = list(map(int, input().split()))
    print(sum(nums))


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
        string[] parts = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        int sum = 0;
        foreach (string p in parts) sum += int.Parse(p);
        Console.WriteLine(sum);
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	line, _ := reader.ReadString('\n')
	sum := 0
	for _, p := range strings.Fields(line) {
		x, _ := strconv.Atoi(p)
		sum += x
	}
	fmt.Println(sum)
}
```

All five print `17`. Each version treats two spaces in a row as one gap. Python uses `split()` and Java uses `split("\\s+")`. Go has `strings.Fields`, C# has `RemoveEmptyEntries` and C++ has `stringstream`. A plain `split(" ")` in Java would give an empty piece there and crash `parseInt`.

### A Count Then the Values

The most common shape in DSA problems gives the count first. Here it is `4`, followed by `5 2 9 1`. Read `n` and then loop n times. The full program in section 11 does exactly this.

Token readers do not care whether the 4 values sit on one line or on 4 lines. Python's `input()` reads one line at a time. So if each value is on its own line, call `int(input())` inside the loop instead of splitting one line.

> 💡 **Read the line, split it into tokens and convert each token.** This one pattern handles almost every input format.

## 7. Test Cases and End of Input

Practice problems often pack many inputs into one run. Usually a count of test cases comes first. Sometimes there is no count and the values simply go on until the input ends.

### Multiple Test Cases

A **test case** is one complete input for the problem. Here line 1 says there are 2 cases, and each later line holds two numbers to add.

![Line 1 holds 2, the number of cases. Case 1 is 3 4 and prints 7. Case 2 is 10 20 and prints 30.](images/programming-input-output/05-test-cases-1c1a4332.png)

*Read the case count, then solve and print each case in turn.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int cases;
    cin >> cases;
    for (int t = 0; t < cases; t++) {
        int a, b;
        cin >> a >> b;
        cout << a + b << "\n";
    }
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int cases = sc.nextInt();
        for (int t = 0; t < cases; t++) {
            int a = sc.nextInt();
            int b = sc.nextInt();
            System.out.println(a + b);
        }
    }
}
```

**python**

```python
def main():
    cases = int(input())
    for _ in range(cases):
        a, b = map(int, input().split())
        print(a + b)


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
        int cases = int.Parse(Console.ReadLine());
        for (int t = 0; t < cases; t++)
        {
            string[] parts = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
            int a = int.Parse(parts[0]);
            int b = int.Parse(parts[1]);
            Console.WriteLine(a + b);
        }
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	var cases int
	fmt.Fscan(reader, &cases)
	for t := 0; t < cases; t++ {
		var a, b int
		fmt.Fscan(reader, &a, &b)
		fmt.Println(a + b)
	}
}
```

For the input `2`, `3 4` and `10 20` the program prints `7` and then `30`. Each answer goes on its own line. Print it inside the loop, right after you solve that case.

### Reading Until the Input Ends

Sometimes no count is given and the input simply stops. That point is called **end of file** (EOF). You read in a loop that ends when the reader reports there is nothing left.

![The loop asks if there is another line. If yes, it reads the line, prints Got: with the line and asks again. If no, it stops because the input has ended.](images/programming-input-output/06-until-end-3cfa9b1d.png)

*Keep reading until the reader reports end of file.*

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string line;
    while (getline(cin, line)) {
        if (!line.empty()) {
            cout << "Got: " << line << "\n";
        }
    }
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        while (sc.hasNextLine()) {
            String line = sc.nextLine();
            if (!line.isEmpty()) {
                System.out.println("Got: " + line);
            }
        }
    }
}
```

**python**

```python
import sys


def main():
    for line in sys.stdin:
        line = line.rstrip("\n")
        if line:
            print("Got:", line)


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
        string line;
        while ((line = Console.ReadLine()) != null)
        {
            if (line.Length > 0)
            {
                Console.WriteLine("Got: " + line);
            }
        }
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	scanner := bufio.NewScanner(os.Stdin)
	for scanner.Scan() {
		line := scanner.Text()
		if line != "" {
			fmt.Println("Got: " + line)
		}
	}
}
```

The input lines are `apple`, an empty line and `mango`. The output is `Got: apple` and `Got: mango`, because the `if` skips the empty line.

At end of file every loop condition becomes false. In C++ `getline` fails and in Java `hasNextLine()` returns false. The Python `for` over `sys.stdin` stops. In C# `ReadLine()` returns null and in Go `scanner.Scan()` returns false. Python keeps the new line at the end of each line, so `rstrip("\n")` removes it.

> **Note:** When you test by typing, end the input yourself with Ctrl+D on Mac or Linux, or Ctrl+Z and then Enter on Windows. Otherwise the program keeps waiting for more input.

## 8. Fast Input and Output

For most problems the normal readers are fine. But when the input is huge, such as 1,000,000 numbers, they can be too slow for a time limit of 1 or 2 seconds.

The fix is **buffering**. The program reads a big block of input into memory at once and writes the output in one big piece. It does not ask the system for every small value.

- **C++**: call `ios_base::sync_with_stdio(false)` and `cin.tie(nullptr)` at the start of main. Print `\n` instead of `endl`, because `endl` also flushes the output every time.
- **Java**: use `BufferedReader` with `StringTokenizer` instead of `Scanner`. Write the output through a `PrintWriter`.
- **Python**: read everything at once with `sys.stdin.buffer.read().split()` instead of calling `input()` many times.
- **C#**: read everything with `Console.In.ReadToEnd()` and write through one `StreamWriter`.
- **Go**: wrap stdin and stdout in `bufio.NewReader` and `bufio.NewWriter`. Flush the writer at the end.

Here is the same sum of a count and its values, written the fast way. For `4` and `5 2 9 1` it prints `17`.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(nullptr);
    int n;
    cin >> n;
    long long sum = 0;
    for (int i = 0; i < n; i++) {
        int x;
        cin >> x;
        sum += x;
    }
    cout << sum << "\n";
    return 0;
}
```

**java**

```java
import java.io.*;
import java.util.StringTokenizer;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        StringBuilder all = new StringBuilder();
        String line;
        while ((line = br.readLine()) != null) {
            all.append(line).append(' ');
        }
        StringTokenizer st = new StringTokenizer(all.toString());
        int n = Integer.parseInt(st.nextToken());
        long sum = 0;
        for (int i = 0; i < n; i++) {
            sum += Integer.parseInt(st.nextToken());
        }
        PrintWriter out = new PrintWriter(new BufferedWriter(new OutputStreamWriter(System.out)));
        out.println(sum);
        out.flush();
    }
}
```

**python**

```python
import sys


def main():
    data = sys.stdin.buffer.read().split()
    n = int(data[0])
    total = 0
    for i in range(1, n + 1):
        total += int(data[i])
    sys.stdout.write(str(total) + "\n")


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string[] data = Console.In.ReadToEnd().Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
        int n = int.Parse(data[0]);
        long sum = 0;
        for (int i = 1; i <= n; i++)
        {
            sum += int.Parse(data[i]);
        }
        StreamWriter output = new StreamWriter(Console.OpenStandardOutput());
        output.WriteLine(sum);
        output.Flush();
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	writer := bufio.NewWriter(os.Stdout)
	defer writer.Flush()
	var n int
	fmt.Fscan(reader, &n)
	sum := 0
	for i := 0; i < n; i++ {
		var x int
		fmt.Fscan(reader, &x)
		sum += x
	}
	fmt.Fprintln(writer, sum)
}
```

The sums use 64 bit types (`long long` and `long`). A million values can add up to more than about 2.1 billion, which is the limit of a 32 bit `int`. Go's `int` is 64 bit on 64 bit machines, and Python integers never overflow.

In Python the running sum is called `total`, because `sum` is a built in function there.

> **Note:** Always flush a buffered writer with `out.flush()`, `output.Flush()` or `writer.Flush()`. If you forget, the output never appears. In C++ do not mix `cin` and `cout` with `scanf` and `printf` after `sync_with_stdio(false)`.

## 9. Debugging With Print

When a program misbehaves, print the actual values at each step. Seeing what the program really read usually shows the bug in seconds.

Send debug lines to **standard error** (stderr). This is a second output stream that sits next to standard output. Most judges check only standard output, so lines on stderr do not spoil your answer.

![Your program writes Sum: 17 to standard output, which the judge checks. It writes DEBUG: n is 4 to standard error, which only you see.](images/programming-input-output/07-debug-stderr-87ef697f.png)

*The judge reads standard output. Debug lines go to standard error.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int n;
    cin >> n;
    cerr << "DEBUG: n is " << n << "\n";
    int result = n * 2;
    cerr << "DEBUG: result is " << result << "\n";
    cout << result << "\n";
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        System.err.println("DEBUG: n is " + n);
        int result = n * 2;
        System.err.println("DEBUG: result is " + result);
        System.out.println(result);
    }
}
```

**python**

```python
import sys


def main():
    n = int(input())
    print("DEBUG: n is", n, file=sys.stderr)
    result = n * 2
    print("DEBUG: result is", result, file=sys.stderr)
    print(result)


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
        int n = int.Parse(Console.ReadLine());
        Console.Error.WriteLine("DEBUG: n is " + n);
        int result = n * 2;
        Console.Error.WriteLine("DEBUG: result is " + result);
        Console.WriteLine(result);
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	var n int
	fmt.Fscan(reader, &n)
	fmt.Fprintln(os.Stderr, "DEBUG: n is", n)
	result := n * 2
	fmt.Fprintln(os.Stderr, "DEBUG: result is", result)
	fmt.Println(result)
}
```

For the input `4`, standard output shows only `8`. The lines `DEBUG: n is 4` and `DEBUG: result is 8` go to standard error, which you still see in your terminal.

- Print the raw input first to confirm you read what you expected.
- Print values just before the line that breaks to see the real state.
- Label each debug print so you can tell them apart.

> **Note:** Debug prints on standard output count as wrong output. Send them to stderr, or remove them before you submit.

## 10. Step by Step Example

Let us trace the full program for the task from section 1 by hand. The input is `4` on line 1 and `5 2 9 1` on line 2. We keep two variables. `sum` is the running total and `largest` is the biggest value seen so far.

### Read the Input

First read the count, `n = 4`. Then read 4 tokens into the array `nums = [5, 2, 9, 1]`. Start with `sum = 0` and `largest = nums[0] = 5`.

![nums holds 5, 2, 9, 1 at indices 0 to 3, with n = 4, sum = 0 and largest = 5](images/programming-input-output/08-dry-read-f597274c.png)

*After reading we have n = 4 and nums = [5, 2, 9, 1], with sum = 0 and largest = 5.*

### Add Index 0 and 1

At i = 0 `sum` becomes 0 + 5 = 5. 5 is not bigger than 5, so `largest` stays 5. At i = 1 `sum` becomes 5 + 2 = 7. 2 is not bigger than 5, so `largest` stays 5.

### Add Index 2

At i = 2 `sum` becomes 7 + 9 = 16. 9 is bigger than 5, so `largest` becomes 9.

![Indices 0 and 1 are already added. Index 2 with value 9 is current and index 3 is not reached yet. sum = 7 + 9 = 16 and largest = 9.](images/programming-input-output/09-dry-middle-85c43312.png)

*At i = 2 the sum reaches 16 and 9 becomes the largest.*

### Add Index 3

At i = 3 `sum` becomes 16 + 1 = 17. 1 is not bigger than 9, so `largest` stays 9.

![All four values are added and 9 at index 2 is marked as the largest. sum = 17, largest = 9 and average = 17 / 4 = 4.25.](images/programming-input-output/10-dry-end-ba606715.png)

*After the loop sum = 17 and largest = 9.*

| i | nums[i] | sum | largest |
|---|---|---|---|
| start | none | 0 | 5 |
| 0 | 5 | 0 + 5 = 5 | 5 |
| 1 | 2 | 5 + 2 = 7 | 5 |
| 2 | 9 | 7 + 9 = 16 | 9 |
| 3 | 1 | 16 + 1 = 17 | 9 |

### Average and Print

The average is 17 / 4 = 4.25. Dividing two whole numbers in C++, Java, C# and Go drops the decimals and gives 4. So we turn `sum` into a decimal before dividing. Python's `/` always gives a decimal.

![17 / 4 with two whole numbers gives 4, which is wrong. 17.0 / 4 with a decimal gives 4.25, which is right.](images/programming-input-output/11-int-division-6fd964b8.png)

*Convert to a decimal before dividing, or the .25 is lost.*

The program prints three lines: `Sum: 17`, `Largest: 9` and `Average: 4.25`.

## 11. Code Implementation

The program reads a count `n` and then `n` whole numbers. It prints their sum, the largest value and the average with exactly 2 decimals. It assumes n ≥ 1.

Python calls the running sum `total`, because `sum` is a built in function there. Every language uses `largest` instead of `max` for the same reason.

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <vector>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) {
        cin >> nums[i];
    }
    int sum = 0;
    int largest = nums[0];
    for (int i = 0; i < n; i++) {
        sum += nums[i];
        if (nums[i] > largest) {
            largest = nums[i];
        }
    }
    double average = (double) sum / n;
    cout << "Sum: " << sum << "\n";
    cout << "Largest: " << largest << "\n";
    cout << "Average: " << fixed << setprecision(2) << average << "\n";
    return 0;
}
```

**java**

```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) {
            nums[i] = sc.nextInt();
        }
        int sum = 0;
        int largest = nums[0];
        for (int i = 0; i < n; i++) {
            sum += nums[i];
            if (nums[i] > largest) {
                largest = nums[i];
            }
        }
        double average = (double) sum / n;
        System.out.println("Sum: " + sum);
        System.out.println("Largest: " + largest);
        System.out.printf("Average: %.2f%n", average);
    }
}
```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))
    total = 0
    largest = nums[0]
    for i in range(n):
        total += nums[i]
        if nums[i] > largest:
            largest = nums[i]
    average = total / n
    print("Sum:", total)
    print("Largest:", largest)
    print(f"Average: {average:.2f}")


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
        int n = int.Parse(Console.ReadLine());
        string[] parts = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        int[] nums = new int[n];
        for (int i = 0; i < n; i++)
        {
            nums[i] = int.Parse(parts[i]);
        }
        int sum = 0;
        int largest = nums[0];
        for (int i = 0; i < n; i++)
        {
            sum += nums[i];
            if (nums[i] > largest)
            {
                largest = nums[i];
            }
        }
        double average = (double)sum / n;
        Console.WriteLine("Sum: " + sum);
        Console.WriteLine("Largest: " + largest);
        Console.WriteLine("Average: " + average.ToString("F2"));
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	var n int
	fmt.Fscan(reader, &n)
	if n <= 0 {
		fmt.Println("No numbers given")
		return
	}
	nums := make([]int, n)
	for i := 0; i < n; i++ {
		fmt.Fscan(reader, &nums[i])
	}
	sum := 0
	largest := nums[0]
	for i := 0; i < n; i++ {
		sum += nums[i]
		if nums[i] > largest {
			largest = nums[i]
		}
	}
	average := float64(sum) / float64(n)
	fmt.Println("Sum:", sum)
	fmt.Println("Largest:", largest)
	fmt.Printf("Average: %.2f\n", average)
}
```

- The first read gets `n`, and the first loop reads exactly n values into `nums`. The token readers in C++, Java and Go accept the values on one line or on many lines. Python and C# read the second line and split it.
- `largest` starts at `nums[0]`, which is a real value from the input. Starting at 0 would give a wrong answer if every number were negative.
- `sum += nums[i]` adds each value once, and the `if` replaces `largest` only when a bigger value appears.
- `(double) sum / n` converts before dividing, so 17 / 4 gives 4.25 and not 4. Go converts both sides with `float64`, because Go never mixes number types in one expression.
- The last print shows the average with exactly 2 decimals: `fixed` with `setprecision(2)`, `%.2f`, `:.2f` or `"F2"`.
- For the input `4` and `5 2 9 1` every version prints `Sum: 17`, `Largest: 9` and `Average: 4.25`. This matches the dry run.

## 12. Common Mistakes

Most early input and output bugs come from this short list.

- **Doing math on text.** `"5" * 2` gives `"55"` in Python. Fix: convert with `int(...)`, `Integer.parseInt(...)` or the matching function before any math.
- **Mixing token and line reads.** In C++ and Java, reading a number leaves the rest of its line behind. The next `getline` or `nextLine()` then returns an empty string. Fix: skip the rest of the line first with `cin.ignore()` or one extra `sc.nextLine()`.
- **Whole number division.** 17 / 4 gives 4 in C++, Java, C# and Go. Fix: convert one side to a decimal first, as in `(double) sum / n`.
- **Output format slightly off.** An extra space, a missing new line or `4.250000` when `4.25` is asked all count as wrong. Fix: copy the sample output format exactly and print separators only between values.
- **Debug prints left in.** Extra lines on standard output fail the judge. Fix: print debug lines to stderr or delete them before you submit.
- **Slow input on huge data.** `Scanner`, many `input()` calls and `endl` can time out with 1,000,000 values. Fix: switch to the buffered readers and writers from section 8.

## 13. When To Use It

Every program that runs on a judge reads input and prints output. These signals in the problem statement tell you which reading pattern to use.

- "The first line contains n": read the count, then loop n times.
- "The first line contains T, the number of test cases": loop over T cases and print one answer per case.
- "Read until end of file" or no count at all: loop until the reader reports the input ended.
- n can be up to 100,000 or 1,000,000: use fast input and output.
- "Print with exactly 2 decimal places" or "space separated": format the output exactly.

![First pick the loop. If a count is given, read n and loop n times. Otherwise read until the input ends. Then use fast input and output if there are more than about 100,000 values. Otherwise normal input is fine.](images/programming-input-output/12-when-to-use-fe5da635.png)

*Pick the reading loop first, then decide whether you need fast I/O.*

### Classic Problems

- Sum, difference and product of two numbers (the `3 4` example above)
- Sum, largest and average of n numbers (the dry run above)
- A + B for T test cases (the test cases example above)
- Echo every line until end of file (the Got: example above)
- Watermelon (Codeforces 4A), a classic first judge problem with one number in and YES or NO out

## 14. Key Takeaways

- Input arrives as text and output leaves as text. Read the text and split it into tokens. Then convert them, do the work and print.
- Convert before doing math: `"5" * 2` is `"55"` in Python, and whole number division turns 17 / 4 into 4.
- Line readers return a whole line. Token readers skip spaces and new lines and read one value at a time.
- Most inputs are a count and then values, T test cases, or values until end of file.
- Match the output format exactly. Put separators only between values, print the asked number of decimals and give one answer per line.
- For huge inputs use buffered fast I/O, and send debug prints to standard error.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Fizz Buzz](https://leetcode.com/problems/fizz-buzz/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/fizz-buzz.md) |
| 2 | [Print in Order](https://leetcode.com/problems/print-in-order/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Programming%20Fundamentals/print-in-order.md) |
| 3 | [Shuffle the Array](https://leetcode.com/problems/shuffle-the-array/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Programming%20Fundamentals/shuffle-the-array.md) |
