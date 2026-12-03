# Number Problems

*Programming Fundamentals › Number Problems*

> Number problems are the classic playground for beginners. They look simple, but solving them trains you to think in loops and conditions, which is the

Source: https://algorithmxlr8.io/dsa-topic/programming-number-problems

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-number-problems-82455f2b38d0029c9e50.mp4)

[![Video lesson](images/programming-number-problems/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-number-problems-82455f2b38d0029c9e50.mp4)

## Introduction

**Number problems** are small exercises where the input is a whole number and you answer a question about it. The question may be about its digits, its divisors or a total built from it.

Think of a cashier who counts a stack of coins. She takes one coin off the top at a time until the stack is empty. Number problems work the same way. You take one piece off the number, use it and repeat until nothing is left.

Almost every programmer starts with these exercises. Digit sums and palindromes come first. Prime checks, factorials, the GCD and the Fibonacci series follow soon after. They are common warm ups in interviews and they often hide inside bigger problems. They also train the core skill of coding, which is turning an idea into exact loops and conditions.

By the end you will be able to take any number apart digit by digit and test it for primes quickly. You will also know which pattern a question is asking for.

![Number problems in three families. Digit problems such as 1234 reversed to 4321. Divisor problems such as 29 is prime. Running totals such as 5! = 120.](images/programming-number-problems/01-overview-e630da05.png)

*Three families of number problems, each with an example from this doc.*

## 1. The Problem It Solves

A computer stores `1234` as one value, not as four separate digits. Yet many questions ask about the digits. How many are there? What is their sum? Is the number the same when reversed?

Other questions ask about **divisors**. A divisor of n is a number that divides n with no remainder. For example, 3 is a divisor of 12 because 12 ÷ 3 = 4 exactly.

### The Naive Way

For digits, a first idea is to turn the number into text and read each character. It works, but it builds a new string. Each character must also be turned back into a number, because the character '4' is not the number 4.

For divisors, the first idea is to try every number. A number n is **prime** when it is greater than 1 and has no divisors other than 1 and itself. To check this, try every i from 2 to n − 1.

| n | Naive tries (2 to n − 1) | Tries up to √n |
|---|---|---|
| 29 | 27 | 4 (i = 2, 3, 4, 5) |
| 1,000,000,007 | about 1 billion | about 31,600 |

### Why the Naive Way Is Slow

Trying every number below n costs about n steps, written O(n). For a number near one billion that is a billion divisions for a single check.

This doc replaces both naive ideas with plain arithmetic. Digits need just two operators, and divisors need a smart point to stop.

## 2. The Core Idea

We write numbers in **base 10**. Each place is worth 10 times the place to its right. So 1234 is 123 tens plus 4, which means 1234 = 123 × 10 + 4.

That one line gives two tools. The **remainder** after dividing by 10, written `n % 10`, is the last digit. **Whole number division** by 10 throws the remainder away. What is left is the number without its last digit.

![1234 equals 123 times 10 plus 4, so n % 10 gives the last digit 4 and n / 10 gives the rest 123](images/programming-number-problems/02-core-idea-857f9856.png)

*One division by 10 splits 1234 into its last digit 4 and the rest 123.*

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    int n = 1234;
    cout << n % 10 << "\n";
    cout << n / 10 << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int n = 1234;
        System.out.println(n % 10);
        System.out.println(n / 10);
    }
}
```

**python**

```python
def main():
    n = 1234
    print(n % 10)
    print(n // 10)


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main()
    {
        int n = 1234;
        Console.WriteLine(n % 10);
        Console.WriteLine(n / 10);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	n := 1234
	fmt.Println(n % 10)
	fmt.Println(n / 10)
}
```

This prints 4 and then 123. In C++, Java, C# and Go the `/` sign between two whole numbers already drops the fraction. In Python `/` gives 123.4, so use `//` instead.

> 💡 **n % 10 gives the last digit and n / 10 removes it.** Repeat both in a loop and you visit every digit of any number.

Why does it always work? Dividing by 10 shifts every digit one place to the right. The digit that falls off the end is exactly the remainder. No digit is lost or repeated.

Each step makes the number about 10 times smaller, so a number with d digits needs only d steps.

## 3. Walking Through Every Digit

A **digit walk** is a loop that repeats the two tools until the number becomes 0. Each turn takes the last digit with `n % 10` and uses it. Then it removes that digit with `n / 10`.

![1234 becomes 123, 12, 1 and 0 while the digits 4, 3, 2 and 1 come out one per step](images/programming-number-problems/03-digit-walk-52bc5c46.png)

*The digit walk peels 1234 from the right as 4, 3, 2 and 1 until n is 0.*

| Turn | n before | digit = n % 10 | n after = n / 10 |
|---|---|---|---|
| 1 | 1234 | 4 | 123 |
| 2 | 123 | 3 | 12 |
| 3 | 12 | 2 | 1 |
| 4 | 1 | 1 | 0 |

The loop runs while `n > 0`. Once n reaches 0 every digit has been visited, starting from the last one. This same loop is the skeleton for counting, summing and reversing digits.

### Counting the Digits

To count digits, add 1 to a counter on every turn. For `45678` the loop runs 5 times, so the count is 5.

### Sum of the Digits

To sum digits, add each digit to a running total. For `1234` that is 4 + 3 + 2 + 1 = 10.

`countDigits` returns how many digits n has, and `sumOfDigits` returns the sum of those digits.

**cpp**

```cpp
#include <iostream>
using namespace std;

int countDigits(int n) {
    if (n == 0) return 1;
    int count = 0;
    while (n > 0) {
        count++;
        n /= 10;
    }
    return count;
}

int sumOfDigits(int n) {
    int total = 0;
    while (n > 0) {
        total += n % 10;
        n /= 10;
    }
    return total;
}

int main() {
    cout << countDigits(45678) << "\n";
    cout << sumOfDigits(1234) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int countDigits(int n) {
        if (n == 0) return 1;
        int count = 0;
        while (n > 0) {
            count++;
            n /= 10;
        }
        return count;
    }

    static int sumOfDigits(int n) {
        int total = 0;
        while (n > 0) {
            total += n % 10;
            n /= 10;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(countDigits(45678));
        System.out.println(sumOfDigits(1234));
    }
}
```

**python**

```python
def count_digits(n):
    if n == 0:
        return 1
    count = 0
    while n > 0:
        count += 1
        n //= 10
    return count


def sum_of_digits(n):
    total = 0
    while n > 0:
        total += n % 10
        n //= 10
    return total


if __name__ == "__main__":
    print(count_digits(45678))
    print(sum_of_digits(1234))
```

**csharp**

```csharp
using System;

public class Program
{
    static int CountDigits(int n)
    {
        if (n == 0) return 1;
        int count = 0;
        while (n > 0)
        {
            count++;
            n /= 10;
        }
        return count;
    }

    static int SumOfDigits(int n)
    {
        int total = 0;
        while (n > 0)
        {
            total += n % 10;
            n /= 10;
        }
        return total;
    }

    public static void Main()
    {
        Console.WriteLine(CountDigits(45678));
        Console.WriteLine(SumOfDigits(1234));
    }
}
```

**go**

```go
package main

import "fmt"

func countDigits(n int) int {
	if n == 0 {
		return 1
	}
	count := 0
	for n > 0 {
		count++
		n /= 10
	}
	return count
}

func sumOfDigits(n int) int {
	total := 0
	for n > 0 {
		total += n % 10
		n /= 10
	}
	return total
}

func main() {
	fmt.Println(countDigits(45678))
	fmt.Println(sumOfDigits(1234))
}
```

- `countDigits` returns 1 for 0 straight away. Without that line the loop never runs and 0 would wrongly have 0 digits.
- Each turn of `countDigits` drops one digit and adds 1, so the counter ends equal to the number of digits.
- `sumOfDigits` adds `n % 10` before dividing, so it adds the digit that is about to be removed.
- The program prints 5 for `countDigits(45678)` and 10 for `sumOfDigits(1234)`. Python names them `count_digits` and `sum_of_digits` and uses `//=`.

> **Note:** These loops expect n ≥ 0. For a negative number take the absolute value first. The reason is that `-1234 % 10` is −4 in C++, Java, C# and Go but 6 in Python.

## 4. Step by Step Example

Let us reverse `n = 1234` to get 4321. We keep `rev`, the reversed number built so far, and start it at 0.

Each turn does `rev = rev × 10 + n % 10` and then `n = n / 10`. Multiplying by 10 shifts rev one place left and opens an empty last place. The new digit fills that place.

### Take the 4

The last digit of 1234 is 4. So rev = 0 × 10 + 4 = 4 and n becomes 123.

### Take the 3

The last digit of 123 is 3. So rev = 4 × 10 + 3 = 43 and n becomes 12.

### Take the 2

The last digit of 12 is 2. So rev = 43 × 10 + 2 = 432 and n becomes 1.

### Take the 1

The last digit of 1 is 1. So rev = 432 × 10 + 1 = 4321. Now n becomes 0 and the loop stops.

![n goes 1234, 123, 12, 1, 0 while rev goes 0, 4, 43, 432, 4321 using rev × 10 + digit](images/programming-number-problems/04-reverse-f1a2b7d6.png)

*rev grows 4, 43, 432, 4321 as each digit is pushed in from the right.*

| Step | n | digit | rev × 10 + digit | rev |
|---|---|---|---|---|
| 1 | 1234 | 4 | 0 × 10 + 4 | 4 |
| 2 | 123 | 3 | 4 × 10 + 3 | 43 |
| 3 | 12 | 2 | 43 × 10 + 2 | 432 |
| 4 | 1 | 1 | 432 × 10 + 1 | 4321 |

The answer is **4321**. The first digit to come out was 4. It was shifted left three more times, so it ends up in the front place.

`reverseNumber` returns the digits of n in reverse order as a number.

**cpp**

```cpp
#include <iostream>
using namespace std;

long long reverseNumber(int n) {
    long long rev = 0;
    while (n > 0) {
        rev = rev * 10 + n % 10;
        n /= 10;
    }
    return rev;
}

int main() {
    cout << reverseNumber(1234) << "\n";
    cout << reverseNumber(120) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static long reverseNumber(int n) {
        long rev = 0;
        while (n > 0) {
            rev = rev * 10 + n % 10;
            n /= 10;
        }
        return rev;
    }

    public static void main(String[] args) {
        System.out.println(reverseNumber(1234));
        System.out.println(reverseNumber(120));
    }
}
```

**python**

```python
def reverse_number(n):
    rev = 0
    while n > 0:
        rev = rev * 10 + n % 10
        n //= 10
    return rev


if __name__ == "__main__":
    print(reverse_number(1234))
    print(reverse_number(120))
```

**csharp**

```csharp
using System;

public class Program
{
    static long ReverseNumber(int n)
    {
        long rev = 0;
        while (n > 0)
        {
            rev = rev * 10 + n % 10;
            n /= 10;
        }
        return rev;
    }

    public static void Main()
    {
        Console.WriteLine(ReverseNumber(1234));
        Console.WriteLine(ReverseNumber(120));
    }
}
```

**go**

```go
package main

import "fmt"

func reverseNumber(n int) int {
	rev := 0
	for n > 0 {
		rev = rev*10 + n%10
		n /= 10
	}
	return rev
}

func main() {
	fmt.Println(reverseNumber(1234))
	fmt.Println(reverseNumber(120))
}
```

- The loop is the digit walk from section 3 with one new line: `rev = rev * 10 + n % 10`.
- In C++, Java and C# `rev` is a 64 bit type. The reverse of a large int can be too big for an int. For example 1,999,999,999 reversed is 9,999,999,991, which is above the int limit of 2,147,483,647. Go's int is 64 bit on modern machines and Python's int has no limit.
- Trailing zeros vanish. `reverseNumber(120)` is 21 because a number cannot start with 0.
- `reverseNumber(1234)` returns 4321, the same as the dry run. The program prints 4321 and then 21.

## 5. Palindrome and Armstrong Numbers

A **palindrome number** reads the same forwards and backwards, like 121 or 1331. The test is short. Reverse it and compare the result with the original.

![Original 121 and its reverse 121 are compared. Equal means true and not equal means false.](images/programming-number-problems/05-palindrome-437a700a.png)

*Reverse the number, then compare it with the original.*

For 121 the reverse is 121, so it is a palindrome. For 123 the reverse is 321, so it is not.

A digit loop turns n into 0, so the original must be kept. Here `reverseNumber` works on its own copy of n, so the original is still there to compare.

A negative number is never a palindrome, because the minus sign sits only on the left. 0 and every single digit number are palindromes.

### Armstrong Numbers

An **Armstrong number** equals the sum of its digits when each digit is raised to the power of the digit count. 153 has 3 digits and 1³ + 5³ + 3³ = 1 + 125 + 27 = 153. So 153 is an Armstrong number.

![Digits 1, 5 and 3 of 153 are cubed to 1, 125 and 27, which add up to 153](images/programming-number-problems/06-armstrong-c61e1994.png)

*153 has 3 digits, so each digit is cubed and 1 + 125 + 27 = 153.*

The check is two digit walks. The first counts the digits and the second adds each digit raised to that power. 370 and 9474 are Armstrong numbers too. 154 is not, because 1 + 125 + 64 = 190.

`isPalindrome` returns true when n reads the same both ways. `isArmstrong` returns true when n is an Armstrong number. Both reuse `countDigits` and `reverseNumber` from the sections above, so the program carries those two as well.

**cpp**

```cpp
#include <iostream>
using namespace std;

int countDigits(int n) {
    if (n == 0) return 1;
    int count = 0;
    while (n > 0) {
        count++;
        n /= 10;
    }
    return count;
}

long long reverseNumber(int n) {
    long long rev = 0;
    while (n > 0) {
        rev = rev * 10 + n % 10;
        n /= 10;
    }
    return rev;
}

bool isPalindrome(int n) {
    if (n < 0) return false;
    return n == reverseNumber(n);
}

bool isArmstrong(int n) {
    int digits = countDigits(n);
    long long total = 0;
    int rest = n;
    while (rest > 0) {
        int digit = rest % 10;
        long long term = 1;
        for (int i = 0; i < digits; i++) {
            term *= digit;
        }
        total += term;
        rest /= 10;
    }
    return total == n;
}

int main() {
    cout << boolalpha;
    cout << isPalindrome(121) << "\n";
    cout << isPalindrome(123) << "\n";
    cout << isArmstrong(153) << "\n";
    cout << isArmstrong(154) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int countDigits(int n) {
        if (n == 0) return 1;
        int count = 0;
        while (n > 0) {
            count++;
            n /= 10;
        }
        return count;
    }

    static long reverseNumber(int n) {
        long rev = 0;
        while (n > 0) {
            rev = rev * 10 + n % 10;
            n /= 10;
        }
        return rev;
    }

    static boolean isPalindrome(int n) {
        if (n < 0) return false;
        return n == reverseNumber(n);
    }

    static boolean isArmstrong(int n) {
        int digits = countDigits(n);
        long total = 0;
        int rest = n;
        while (rest > 0) {
            int digit = rest % 10;
            long term = 1;
            for (int i = 0; i < digits; i++) {
                term *= digit;
            }
            total += term;
            rest /= 10;
        }
        return total == n;
    }

    public static void main(String[] args) {
        System.out.println(isPalindrome(121));
        System.out.println(isPalindrome(123));
        System.out.println(isArmstrong(153));
        System.out.println(isArmstrong(154));
    }
}
```

**python**

```python
def count_digits(n):
    if n == 0:
        return 1
    count = 0
    while n > 0:
        count += 1
        n //= 10
    return count


def reverse_number(n):
    rev = 0
    while n > 0:
        rev = rev * 10 + n % 10
        n //= 10
    return rev


def is_palindrome(n):
    if n < 0:
        return False
    return n == reverse_number(n)


def is_armstrong(n):
    digits = count_digits(n)
    total = 0
    rest = n
    while rest > 0:
        digit = rest % 10
        term = 1
        for _ in range(digits):
            term *= digit
        total += term
        rest //= 10
    return total == n


if __name__ == "__main__":
    print(is_palindrome(121))
    print(is_palindrome(123))
    print(is_armstrong(153))
    print(is_armstrong(154))
```

**csharp**

```csharp
using System;

public class Program
{
    static int CountDigits(int n)
    {
        if (n == 0) return 1;
        int count = 0;
        while (n > 0)
        {
            count++;
            n /= 10;
        }
        return count;
    }

    static long ReverseNumber(int n)
    {
        long rev = 0;
        while (n > 0)
        {
            rev = rev * 10 + n % 10;
            n /= 10;
        }
        return rev;
    }

    static bool IsPalindrome(int n)
    {
        if (n < 0) return false;
        return n == ReverseNumber(n);
    }

    static bool IsArmstrong(int n)
    {
        int digits = CountDigits(n);
        long total = 0;
        int rest = n;
        while (rest > 0)
        {
            int digit = rest % 10;
            long term = 1;
            for (int i = 0; i < digits; i++)
            {
                term *= digit;
            }
            total += term;
            rest /= 10;
        }
        return total == n;
    }

    public static void Main()
    {
        Console.WriteLine(IsPalindrome(121));
        Console.WriteLine(IsPalindrome(123));
        Console.WriteLine(IsArmstrong(153));
        Console.WriteLine(IsArmstrong(154));
    }
}
```

**go**

```go
package main

import "fmt"

func countDigits(n int) int {
	if n == 0 {
		return 1
	}
	count := 0
	for n > 0 {
		count++
		n /= 10
	}
	return count
}

func reverseNumber(n int) int {
	rev := 0
	for n > 0 {
		rev = rev*10 + n%10
		n /= 10
	}
	return rev
}

func isPalindrome(n int) bool {
	if n < 0 {
		return false
	}
	return n == reverseNumber(n)
}

func isArmstrong(n int) bool {
	digits := countDigits(n)
	total := 0
	rest := n
	for rest > 0 {
		digit := rest % 10
		term := 1
		for i := 0; i < digits; i++ {
			term *= digit
		}
		total += term
		rest /= 10
	}
	return total == n
}

func main() {
	fmt.Println(isPalindrome(121))
	fmt.Println(isPalindrome(123))
	fmt.Println(isArmstrong(153))
	fmt.Println(isArmstrong(154))
}
```

- `isPalindrome` rejects negatives and then compares n with `reverseNumber(n)`.
- `isArmstrong` gets the power from `countDigits`. Then it walks the digits of a copy called `rest`, so n stays unchanged for the final compare.
- The inner loop multiplies the digit by itself `digits` times. It uses whole numbers only because the library `pow` works with decimals. On some compilers it returns 124.99999 instead of 125, and that becomes 124 when cast to int.
- The program prints four results. `isPalindrome(121)` is true and `isPalindrome(123)` is false. `isArmstrong(153)` is true and `isArmstrong(154)` is false.

## 6. Prime Numbers

A prime is a number greater than 1 whose only divisors are 1 and itself. The first few are 2, 3, 5, 7, 11 and 13. A number above 1 that is not prime is **composite**, like 21 = 3 × 7.

### Why the Square Root Is Enough

Divisors come in pairs. If i divides n, then n ÷ i also divides n, and the two multiply to n.

Both numbers of a pair cannot be bigger than √n, because then their product would be bigger than n. So every pair has its small side at or below √n.

![Divisor pairs of 36: 1 × 36, 2 × 18, 3 × 12, 4 × 9 and 6 × 6, all with a small side of at most 6](images/programming-number-problems/07-divisor-pairs-c960d21a.png)

*Every divisor pair of 36 has a small side of at most √36 = 6.*

For 36 the pairs are 1 × 36, 2 × 18, 3 × 12, 4 × 9 and 6 × 6. Testing i from 2 to 6 is enough. If no small side divides n, no big side can either.

> 💡 **Test divisors only while i × i ≤ n.** If none of them divides n, then n is prime.

### Dry Run for 29

√29 is about 5.39, so we test i = 2, 3, 4 and 5.

![29 % 2 = 1 and 29 % 3 = 2. 29 % 4 = 1 and 29 % 5 = 4. At i = 6 the loop stops because 36 > 29, so 29 is prime.](images/programming-number-problems/08-prime-29-3e8276e1.png)

*No i from 2 to 5 divides 29. Then 6 × 6 = 36 > 29 ends the loop.*

| i | i × i ≤ 29? | 29 % i | Result |
|---|---|---|---|
| 2 | 4, yes | 1 | keep going |
| 3 | 9, yes | 2 | keep going |
| 4 | 16, yes | 1 | keep going |
| 5 | 25, yes | 4 | keep going |
| 6 | 36, no | not tested | stop, 29 is prime |

For 21 the loop ends much sooner. 21 % 2 = 1 and then 21 % 3 = 0. So 3 is a divisor and 21 is not prime.

### Perfect Numbers

A **perfect number** equals the sum of its divisors, not counting itself. 6 is perfect because 1 + 2 + 3 = 6. 28 is perfect too, because 1 + 2 + 4 + 7 + 14 = 28.

`isPrime` returns true when n is prime, and `isPerfect` returns true when n is a perfect number.

**cpp**

```cpp
#include <iostream>
using namespace std;

bool isPrime(int n) {
    if (n < 2) return false;
    for (long long i = 2; i * i <= n; i++) {
        if (n % i == 0) return false;
    }
    return true;
}

bool isPerfect(int n) {
    if (n < 2) return false;
    int total = 0;
    for (int i = 1; i < n; i++) {
        if (n % i == 0) total += i;
    }
    return total == n;
}

int main() {
    cout << boolalpha;
    cout << isPrime(29) << "\n";
    cout << isPrime(21) << "\n";
    cout << isPerfect(6) << "\n";
    cout << isPerfect(28) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static boolean isPrime(int n) {
        if (n < 2) return false;
        for (long i = 2; i * i <= n; i++) {
            if (n % i == 0) return false;
        }
        return true;
    }

    static boolean isPerfect(int n) {
        if (n < 2) return false;
        int total = 0;
        for (int i = 1; i < n; i++) {
            if (n % i == 0) total += i;
        }
        return total == n;
    }

    public static void main(String[] args) {
        System.out.println(isPrime(29));
        System.out.println(isPrime(21));
        System.out.println(isPerfect(6));
        System.out.println(isPerfect(28));
    }
}
```

**python**

```python
def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True


def is_perfect(n):
    if n < 2:
        return False
    total = 0
    for i in range(1, n):
        if n % i == 0:
            total += i
    return total == n


if __name__ == "__main__":
    print(is_prime(29))
    print(is_prime(21))
    print(is_perfect(6))
    print(is_perfect(28))
```

**csharp**

```csharp
using System;

public class Program
{
    static bool IsPrime(int n)
    {
        if (n < 2) return false;
        for (long i = 2; i * i <= n; i++)
        {
            if (n % i == 0) return false;
        }
        return true;
    }

    static bool IsPerfect(int n)
    {
        if (n < 2) return false;
        int total = 0;
        for (int i = 1; i < n; i++)
        {
            if (n % i == 0) total += i;
        }
        return total == n;
    }

    public static void Main()
    {
        Console.WriteLine(IsPrime(29));
        Console.WriteLine(IsPrime(21));
        Console.WriteLine(IsPerfect(6));
        Console.WriteLine(IsPerfect(28));
    }
}
```

**go**

```go
package main

import "fmt"

func isPrime(n int) bool {
	if n < 2 {
		return false
	}
	for i := 2; i*i <= n; i++ {
		if n%i == 0 {
			return false
		}
	}
	return true
}

func isPerfect(n int) bool {
	if n < 2 {
		return false
	}
	total := 0
	for i := 1; i < n; i++ {
		if n%i == 0 {
			total += i
		}
	}
	return total == n
}

func main() {
	fmt.Println(isPrime(29))
	fmt.Println(isPrime(21))
	fmt.Println(isPerfect(6))
	fmt.Println(isPerfect(28))
}
```

- `isPrime` returns false for 0, 1 and negatives, since primes start at 2.
- The condition `i * i <= n` means i ≤ √n without calling a square root function. The C++, Java and C# versions use a 64 bit i. So i × i cannot overflow near the int limit.
- The first divisor found ends the check with false. Reaching the end of the loop means no divisor exists, so the answer is true.
- `isPerfect` adds every divisor below n. It returns false for n < 2, so 0 and 1 are not called perfect.
- The program prints four checks. `isPrime(29)` is true and `isPrime(21)` is false. `isPerfect(6)` and `isPerfect(28)` are both true.

## 7. The Sieve of Eratosthenes

To list every prime up to a limit, you can call `isPrime` on each number. A loop over 2 to 19 prints 2 3 5 7 11 13 17 19. That costs O(√n) for every number.

The **Sieve of Eratosthenes** is faster. Mark every number from 2 to the limit as prime. Then take each number p that is still marked and cross off its multiples. A multiple of p has p as a divisor, so it cannot be prime.

Crossing starts at p × p, not at 2 × p. Smaller multiples such as 2 × p and 3 × p were already crossed by the smaller primes 2 and 3.

![Sieve up to 30. p = 2 crosses the 14 even numbers from 4 to 30. p = 3 crosses 9, 15, 21 and 27. p = 5 crosses 25. Then 6 × 6 = 36 > 30 stops the sieve and 2 3 5 7 11 13 17 19 23 29 remain.](images/programming-number-problems/09-sieve-a8495a40.png)

*Each prime crosses its multiples from p × p, and the numbers left are the primes.*

| p | Newly crossed | Already crossed |
|---|---|---|
| 2 | 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30 | none |
| 3 | 9, 15, 21, 27 | 12, 18, 24, 30 |
| 4 | skipped as 4 is crossed | none |
| 5 | 25 | 30 |
| 6 | stop as 6 × 6 = 36 > 30 | none |

The numbers still marked are the primes **2 3 5 7 11 13 17 19 23 29**. That makes ten primes up to 30.

`sieve` returns all primes from 2 up to `limit`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> sieve(int limit) {
    vector<bool> isPrime(limit + 1, true);
    isPrime[0] = false;
    if (limit >= 1) isPrime[1] = false;
    for (int i = 2; (long long) i * i <= limit; i++) {
        if (isPrime[i]) {
            for (int j = i * i; j <= limit; j += i) {
                isPrime[j] = false;
            }
        }
    }
    vector<int> primes;
    for (int i = 2; i <= limit; i++) {
        if (isPrime[i]) primes.push_back(i);
    }
    return primes;
}

int main() {
    vector<int> primes = sieve(30);
    for (int i = 0; i < (int)primes.size(); i++) {
        cout << primes[i] << (i + 1 < (int)primes.size() ? " " : "\n");
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> sieve(int limit) {
        boolean[] isPrime = new boolean[limit + 1];
        Arrays.fill(isPrime, true);
        isPrime[0] = false;
        if (limit >= 1) isPrime[1] = false;
        for (int i = 2; (long) i * i <= limit; i++) {
            if (isPrime[i]) {
                for (int j = i * i; j <= limit; j += i) {
                    isPrime[j] = false;
                }
            }
        }
        List<Integer> primes = new ArrayList<>();
        for (int i = 2; i <= limit; i++) {
            if (isPrime[i]) primes.add(i);
        }
        return primes;
    }

    public static void main(String[] args) {
        List<Integer> primes = sieve(30);
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < primes.size(); i++) {
            if (i > 0) sb.append(" ");
            sb.append(primes.get(i));
        }
        System.out.println(sb);
    }
}
```

**python**

```python
def sieve(limit):
    is_prime = [True] * (limit + 1)
    is_prime[0] = False
    if limit >= 1:
        is_prime[1] = False
    i = 2
    while i * i <= limit:
        if is_prime[i]:
            for j in range(i * i, limit + 1, i):
                is_prime[j] = False
        i += 1
    return [i for i in range(2, limit + 1) if is_prime[i]]


if __name__ == "__main__":
    print(*sieve(30))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static List<int> Sieve(int limit)
    {
        bool[] isPrime = new bool[limit + 1];
        Array.Fill(isPrime, true);
        isPrime[0] = false;
        if (limit >= 1) isPrime[1] = false;
        for (int i = 2; (long)i * i <= limit; i++)
        {
            if (isPrime[i])
            {
                for (int j = i * i; j <= limit; j += i)
                {
                    isPrime[j] = false;
                }
            }
        }
        List<int> primes = new List<int>();
        for (int i = 2; i <= limit; i++)
        {
            if (isPrime[i]) primes.Add(i);
        }
        return primes;
    }

    public static void Main()
    {
        List<int> primes = Sieve(30);
        Console.WriteLine(string.Join(" ", primes));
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

func sieve(limit int) []int {
	isPrime := make([]bool, limit+1)
	for i := 2; i <= limit; i++ {
		isPrime[i] = true
	}
	for i := 2; i*i <= limit; i++ {
		if isPrime[i] {
			for j := i * i; j <= limit; j += i {
				isPrime[j] = false
			}
		}
	}
	primes := []int{}
	for i := 2; i <= limit; i++ {
		if isPrime[i] {
			primes = append(primes, i)
		}
	}
	return primes
}

func main() {
	primes := sieve(30)
	parts := make([]string, len(primes))
	for i, p := range primes {
		parts[i] = strconv.Itoa(p)
	}
	fmt.Println(strings.Join(parts, " "))
}
```

- `isPrime` is an array of true or false flags with one flag per number from 0 to `limit`. 0 and 1 are set to false.
- The outer loop stops once i × i > limit. Any number still marked by then has no divisor at or below its square root, so it is prime.
- The inner loop starts at `i * i` and jumps by i, so it touches only multiples of i.
- The last loop collects the numbers still marked. The program prints `sieve(30)` as 2 3 5 7 11 13 17 19 23 29. Java needs `import java.util.*;` for the list, and C# needs `using System.Collections.Generic;`.

> **Note:** The sieve needs an array of size limit + 1, so it suits limits up to about 10 million. To test one big number, use `isPrime` instead.

## 8. GCD and LCM

The **greatest common divisor** (GCD) of two numbers is the largest number that divides both. The common divisors of 12 and 18 are 1, 2, 3 and 6, so gcd(12, 18) = 6.

The naive way tries every number from the smaller value down to 1. **Euclid's method** is over 2,000 years old and much faster. Replace the pair (a, b) with (b, a % b) until b becomes 0. Then a is the GCD.

Why does it work? a % b is a minus some multiple of b. So any number that divides both a and b also divides a % b. The new pair keeps exactly the same common divisors while the numbers shrink. When b reaches 0 we have gcd(a, 0) = a.

![Euclid on 12 and 18. The pair (12, 18) becomes (18, 12) and then (12, 6). Next it becomes (6, 0), so gcd = 6.](images/programming-number-problems/10-euclid-8e34f41b.png)

*Each step replaces (a, b) with (b, a % b) until b is 0.*

| Step | a | b | a % b |
|---|---|---|---|
| 1 | 12 | 18 | 12 |
| 2 | 18 | 12 | 6 |
| 3 | 12 | 6 | 0 |
| 4 | 6 | 0 | stop with gcd = 6 |

Step 1 only swapped the numbers, because 12 % 18 = 12. So the order of a and b does not matter.

> 💡 **gcd(a, b) = gcd(b, a % b), and gcd(a, 0) = a.**

### Lowest Common Multiple

The **lowest common multiple** (LCM) is the smallest positive number that both values divide. Multiples of 4 are 4, 8 and 12. Multiples of 6 are 6 and 12. So lcm(4, 6) = 12.

For two positive numbers, a × b = gcd × lcm. So lcm = a ÷ gcd × b. For 4 and 6 that is 4 ÷ 2 × 6 = 12.

`gcd` returns the greatest common divisor of two positive numbers, and `lcm` returns their lowest common multiple.

**cpp**

```cpp
#include <iostream>
using namespace std;

int gcd(int a, int b) {
    while (b != 0) {
        int t = b;
        b = a % b;
        a = t;
    }
    return a;
}

long long lcm(int a, int b) {
    return (long long) a / gcd(a, b) * b;
}

int main() {
    cout << gcd(12, 18) << "\n";
    cout << lcm(4, 6) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int gcd(int a, int b) {
        while (b != 0) {
            int t = b;
            b = a % b;
            a = t;
        }
        return a;
    }

    static long lcm(int a, int b) {
        return (long) a / gcd(a, b) * b;
    }

    public static void main(String[] args) {
        System.out.println(gcd(12, 18));
        System.out.println(lcm(4, 6));
    }
}
```

**python**

```python
def gcd(a, b):
    while b != 0:
        a, b = b, a % b
    return a


def lcm(a, b):
    return a // gcd(a, b) * b


if __name__ == "__main__":
    print(gcd(12, 18))
    print(lcm(4, 6))
```

**csharp**

```csharp
using System;

public class Program
{
    static int Gcd(int a, int b)
    {
        while (b != 0)
        {
            int t = b;
            b = a % b;
            a = t;
        }
        return a;
    }

    static long Lcm(int a, int b)
    {
        return (long)a / Gcd(a, b) * b;
    }

    public static void Main()
    {
        Console.WriteLine(Gcd(12, 18));
        Console.WriteLine(Lcm(4, 6));
    }
}
```

**go**

```go
package main

import "fmt"

func gcd(a, b int) int {
	for b != 0 {
		a, b = b, a%b
	}
	return a
}

func lcm(a, b int) int {
	return a / gcd(a, b) * b
}

func main() {
	fmt.Println(gcd(12, 18))
	fmt.Println(lcm(4, 6))
}
```

- `t` keeps the old b, because b is overwritten before a is updated. Python and Go swap both in one line with `a, b = b, a % b`.
- `lcm` divides before it multiplies. Multiplying first can overflow an int, since 100,000 × 100,000 = 10,000,000,000. Dividing first keeps the numbers small, and the result is 64 bit.
- `gcd(12, 18)` returns 6 and `lcm(4, 6)` returns 12. The program prints both.

## 9. Running Totals and Products

Many number problems build an answer one step at a time. You start with a neutral value and update it once for each number. The variable that collects the answer is called an **accumulator**.

Sums start at 0 because adding 0 changes nothing. Products start at 1 because multiplying by 1 changes nothing.

### Factorial

The **factorial** of n is written n! and equals 1 × 2 × … × n. By definition 0! = 1. Start `result` at 1 and multiply it by 2, 3 and so on up to n.

| i | result before | result × i | result after |
|---|---|---|---|
| 2 | 1 | 1 × 2 | 2 |
| 3 | 2 | 2 × 3 | 6 |
| 4 | 6 | 6 × 4 | 24 |
| 5 | 24 | 24 × 5 | 120 |

So 5! = **120**. Factorials grow very fast. 20! = 2,432,902,008,176,640,000 is the largest that fits in a 64 bit integer, and 21! overflows.

### Power

To compute base raised to exp, multiply `result` by `base` again and again, `exp` times. So power(2, 10) = 1024. A faster method called fast exponentiation needs only about log exp steps. You will meet it later.

### Sum From 1 to n

A loop adds 1 + 2 + … + 100 = 5050. The formula n × (n + 1) ÷ 2 gives the same answer at once. To see why, pair 1 with 100 and 2 with 99 and so on. That makes 50 pairs that each add up to 101, and 50 × 101 = 5050.

The same idea also counts things. Take `[4, 7, 2, 9, 10, 3]`. Add 1 to `evens` when `x % 2 == 0` and add 1 to `odds` otherwise. That gives 3 evens (4, 2 and 10) and 3 odds (7, 9 and 3).

`factorial`, `power` and `sumToN` are three accumulator loops, and `sumToNFormula` is the one line formula.

**cpp**

```cpp
#include <iostream>
using namespace std;

long long factorial(int n) {
    long long result = 1;
    for (int i = 2; i <= n; i++) {
        result *= i;
    }
    return result;
}

long long power(int base, int exp) {
    long long result = 1;
    for (int i = 0; i < exp; i++) {
        result *= base;
    }
    return result;
}

long long sumToN(int n) {
    long long total = 0;
    for (int i = 1; i <= n; i++) {
        total += i;
    }
    return total;
}

long long sumToNFormula(int n) {
    return (long long) n * (n + 1) / 2;
}

int main() {
    cout << factorial(5) << "\n";
    cout << power(2, 10) << "\n";
    cout << sumToN(100) << "\n";
    cout << sumToNFormula(100) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static long factorial(int n) {
        long result = 1;
        for (int i = 2; i <= n; i++) {
            result *= i;
        }
        return result;
    }

    static long power(int base, int exp) {
        long result = 1;
        for (int i = 0; i < exp; i++) {
            result *= base;
        }
        return result;
    }

    static long sumToN(int n) {
        long total = 0;
        for (int i = 1; i <= n; i++) {
            total += i;
        }
        return total;
    }

    static long sumToNFormula(int n) {
        return (long) n * (n + 1) / 2;
    }

    public static void main(String[] args) {
        System.out.println(factorial(5));
        System.out.println(power(2, 10));
        System.out.println(sumToN(100));
        System.out.println(sumToNFormula(100));
    }
}
```

**python**

```python
def factorial(n):
    result = 1
    for i in range(2, n + 1):
        result *= i
    return result


def power(base, exp):
    result = 1
    for _ in range(exp):
        result *= base
    return result


def sum_to_n(n):
    total = 0
    for i in range(1, n + 1):
        total += i
    return total


def sum_to_n_formula(n):
    return n * (n + 1) // 2


if __name__ == "__main__":
    print(factorial(5))
    print(power(2, 10))
    print(sum_to_n(100))
    print(sum_to_n_formula(100))
```

**csharp**

```csharp
using System;

public class Program
{
    static long Factorial(int n)
    {
        long result = 1;
        for (int i = 2; i <= n; i++)
        {
            result *= i;
        }
        return result;
    }

    static long Power(int baseValue, int exp)
    {
        long result = 1;
        for (int i = 0; i < exp; i++)
        {
            result *= baseValue;
        }
        return result;
    }

    static long SumToN(int n)
    {
        long total = 0;
        for (int i = 1; i <= n; i++)
        {
            total += i;
        }
        return total;
    }

    static long SumToNFormula(int n)
    {
        return (long)n * (n + 1) / 2;
    }

    public static void Main()
    {
        Console.WriteLine(Factorial(5));
        Console.WriteLine(Power(2, 10));
        Console.WriteLine(SumToN(100));
        Console.WriteLine(SumToNFormula(100));
    }
}
```

**go**

```go
package main

import "fmt"

func factorial(n int) int {
	result := 1
	for i := 2; i <= n; i++ {
		result *= i
	}
	return result
}

func power(base, exp int) int {
	result := 1
	for i := 0; i < exp; i++ {
		result *= base
	}
	return result
}

func sumToN(n int) int {
	total := 0
	for i := 1; i <= n; i++ {
		total += i
	}
	return total
}

func sumToNFormula(n int) int {
	return n * (n + 1) / 2
}

func main() {
	fmt.Println(factorial(5))
	fmt.Println(power(2, 10))
	fmt.Println(sumToN(100))
	fmt.Println(sumToNFormula(100))
}
```

- `factorial` starts at 1 and its loop starts at 2, since multiplying by 1 changes nothing. So factorial(0) and factorial(1) both return 1.
- `power` runs its loop exactly `exp` times, so power(base, 0) returns 1.
- `sumToN(100)` and `sumToNFormula(100)` both return 5050. The formula turns n into a 64 bit value first, so n × (n + 1) cannot overflow.
- All results are 64 bit. C# names the parameter `baseValue` because `base` is a keyword there. Python uses `sum_to_n` and `sum_to_n_formula`. The program prints 120, 1024, 5050 and 5050.

> 💡 Pick the start value with care. **Use 0 for sums and counts and 1 for products.**

## 10. The Fibonacci Series

The **Fibonacci series** starts with 0 and 1. Every next number is the sum of the two before it, which gives 0, 1, 1, 2, 3, 5, 8, 13, 21, 34.

We do not need to store the whole series. Two variables are enough. `a` holds the number to print now and `b` holds the one after it. Each turn prints a and then slides both one step. So a becomes b, and b becomes a + b.

![Series 0, 1, 1, 2, 3, 5 with a on 2 and b on 3 at turn 4. The next value is 2 + 3 = 5.](images/programming-number-problems/11-fibonacci-60ced4d2.png)

*At turn 4 we have a = 2 and b = 3, so next = 5 and both slide one step.*

| Turn | Print a | next = a + b | a after | b after |
|---|---|---|---|---|
| 1 | 0 | 0 + 1 = 1 | 1 | 1 |
| 2 | 1 | 1 + 1 = 2 | 1 | 2 |
| 3 | 1 | 1 + 2 = 3 | 2 | 3 |
| 4 | 2 | 2 + 3 = 5 | 3 | 5 |
| 5 | 3 | 3 + 5 = 8 | 5 | 8 |

Turns 6 to 10 work the same way and print 5, 8, 13, 21 and 34. Ten turns print **0 1 1 2 3 5 8 13 21 34**.

`printFibonacci` prints the first `count` Fibonacci numbers on one line.

**cpp**

```cpp
#include <iostream>
using namespace std;

void printFibonacci(int count) {
    long long a = 0, b = 1;
    for (int i = 0; i < count; i++) {
        cout << a << " ";
        long long next = a + b;
        a = b;
        b = next;
    }
    cout << "\n";
}

int main() {
    printFibonacci(10);
    return 0;
}
```

**java**

```java
public class Main {
    static void printFibonacci(int count) {
        long a = 0, b = 1;
        for (int i = 0; i < count; i++) {
            System.out.print(a + " ");
            long next = a + b;
            a = b;
            b = next;
        }
        System.out.println();
    }

    public static void main(String[] args) {
        printFibonacci(10);
    }
}
```

**python**

```python
def print_fibonacci(count):
    a, b = 0, 1
    for _ in range(count):
        print(a, end=" ")
        a, b = b, a + b
    print()


if __name__ == "__main__":
    print_fibonacci(10)
```

**csharp**

```csharp
using System;

public class Program
{
    static void PrintFibonacci(int count)
    {
        long a = 0, b = 1;
        for (int i = 0; i < count; i++)
        {
            Console.Write(a + " ");
            long next = a + b;
            a = b;
            b = next;
        }
        Console.WriteLine();
    }

    public static void Main()
    {
        PrintFibonacci(10);
    }
}
```

**go**

```go
package main

import "fmt"

func printFibonacci(count int) {
	a, b := 0, 1
	for i := 0; i < count; i++ {
		fmt.Print(a, " ")
		a, b = b, a+b
	}
	fmt.Println()
}

func main() {
	printFibonacci(10)
}
```

- `next` is computed before a changes. Otherwise the old a would be lost. Python and Go skip the extra variable with `a, b = b, a + b`.
- The values are 64 bit because Fibonacci numbers grow fast. The 48th number is 2,971,215,073, which is already above the int limit.
- The program calls `printFibonacci(10)`, which prints 0 1 1 2 3 5 8 13 21 34 just like the dry run.

## 11. Time and Space Complexity

Let d be the number of digits of n. Each digit step divides n by 10, so d is about log₁₀ n and a digit walk is O(log n).

| Problem | Time | Space | Why |
|---|---|---|---|
| Count, sum or reverse digits | O(log n) | O(1) | One turn per digit |
| Palindrome check | O(log n) | O(1) | One reverse and one compare |
| Armstrong check | O(d²) | O(1) | d digits, each multiplied d times |
| Prime check | O(√n) | O(1) | i stops once i × i > n |
| Perfect number check | O(n) | O(1) | Tries every i below n |
| Sieve up to N | O(N log log N) | O(N) | Each number is crossed only a few times |
| GCD and LCM | O(log min(a, b)) | O(1) | The pair shrinks fast |
| Factorial, power or sum loop | O(n) | O(1) | One multiply or add per step |
| Sum formula | O(1) | O(1) | One calculation |
| Fibonacci for k terms | O(k) | O(1) | Two variables slide k times |

`isPerfect` can also be made O(√n) by adding both sides of each divisor pair. It is the same trick as the prime check.

The sieve uses O(N) extra space for its flags. Every other function here keeps only a few variables, so it uses O(1) space.

## 12. Common Mistakes

These are the bugs beginners hit most often with number problems.

- **Losing the original number.** A digit loop turns n into 0, so comparing n with rev afterwards always fails. Fix: save n in another variable first or loop over a copy.
- **Using / in Python.** `1234 / 10` is 123.4 in Python. Fix: use `//` for whole number division.
- **Starting a product at 0.** 0 times anything is 0, so a factorial would always be 0. Fix: start products at 1 and sums at 0.
- **Testing divisors up to n.** It gives the right answer but costs O(n). Fix: loop while `i * i <= n`. Also remember that 0 and 1 are not prime.
- **Overflow.** 13! = 6,227,020,800 and the reverse of a large int do not fit in a 32 bit int. Fix: use 64 bit types and compute the LCM as a ÷ gcd × b.
- **Forgetting edge cases.** 0 has one digit and 1 is not prime. Negative numbers also break digit loops. Fix: test 0, 1 and a negative value before you trust the code.

> **Note:** When an answer is wrong, print n and your variables inside the loop on each turn. Compare them with a table like the dry runs above and the bug shows itself.

## 13. When To Use It

Look for these signals in the problem statement.

- It asks about the **digits** of a number. Digit counts and digit sums belong here. So do reverses, palindromes and Armstrong checks. Use a digit walk.
- It mentions **divisors, factors, primes or multiples**. Test divisors up to √n for one number and use the sieve for many primes. Use Euclid for the GCD and LCM.
- It asks for a **total, product or series**. Factorial and power are examples, and so are the sum from 1 to n and Fibonacci. Use an accumulator and look for a formula.
- The input is a single integer with a large limit such as n ≤ 10⁹. That usually rules out O(n) loops and points to O(√n), O(log n) or a formula.

![Decision chart. Digits of a number lead to a digit walk. Divisors or factors lead to testing up to √n or to Euclid. Totals or series lead to a running total or a formula.](images/programming-number-problems/12-when-to-use-bdd43bca.png)

*First ask whether the question is about digits, divisors or a running total.*

### Classic Problems

- Palindrome Number, LeetCode 9 (digit walk)
- Reverse Integer, LeetCode 7 (digit walk with an overflow check)
- Add Digits, LeetCode 258 (sum of digits)
- Count Primes, LeetCode 204 (sieve)
- Fibonacci Number, LeetCode 509 (two variables that slide)

## 14. Key Takeaways

- `n % 10` gives the last digit and `n / 10` removes it (`//` in Python). A loop of the two visits every digit in O(log n).
- Reversing uses `rev = rev × 10 + digit`. A palindrome equals its reverse, so keep the original before the loop changes n.
- Divisors come in pairs. So a prime check only tests i while i × i ≤ n, which takes O(√n).
- The sieve lists all primes up to N by crossing multiples from p × p, in O(N log log N) time.
- Euclid's rule gcd(a, b) = gcd(b, a % b) finds the GCD in O(log min(a, b)). Then lcm = a ÷ gcd × b.
- Accumulators start at 0 for sums and 1 for products. Use 64 bit types for factorials, reverses and Fibonacci numbers.
- Fibonacci needs only two variables that slide forward together.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Palindrome Number](https://leetcode.com/problems/palindrome-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/palindrome-number.md) |
| 2 | [Happy Number](https://leetcode.com/problems/happy-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/happy-number.md) |
| 3 | [Power of Three](https://leetcode.com/problems/power-of-three/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/power-of-three.md) |
| 4 | [Ugly Number](https://leetcode.com/problems/ugly-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/ugly-number.md) |
| 5 | [Count Primes](https://leetcode.com/problems/count-primes/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/count-primes.md) |
