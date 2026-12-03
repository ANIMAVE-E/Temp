# Introduction to Digit DP

*Dynamic Programming › Digit DP*

Source: https://algorithmxlr8.io/dsa-topic/dp-digit

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-digit-c52ded9d70730b893f9e.mp4)

[![Video lesson](images/dp-digit/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-digit-c52ded9d70730b893f9e.mp4)

## Introduction

**Digit DP** is a way to count the numbers up to some limit whose digits follow a rule. Instead of checking every number one by one, you build numbers one digit at a time and count the valid ones in groups.

Think of a number lock with three wheels where the highest code allowed is 357. Once the first wheel shows 2, the other two wheels can be anything at all. You do not need to try all 100 settings to know how many of them are allowed.

Questions like "how many numbers up to 10¹⁸ have a digit sum of 10" appear in contests and in hard interviews. A loop over 10¹⁸ numbers would never finish. Digit DP answers the same question in a few thousand steps.

By the end of this doc you will be able to write the digit DP template and change it for a new digit rule.

![N = 357 split into three slots: hundreds digit 3 at pos 0, tens digit 5 at pos 1 and units digit 7 at pos 2](images/dp-digit/01-overview-2a70e666.png)

*Digit DP fills the slots of N from left to right and counts the numbers that pass.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `N = 357`, count how many numbers from 1 to N have a **digit sum** of exactly 10.

The digit sum is what you get when you add all the digits of a number. For 352 it is 3 + 5 + 2 = 10, so 352 is counted. For 357 it is 15, so 357 is not.

Many questions have the same shape. They ask for a count of numbers whose digits follow some rule.

- How many numbers from 1 to 1000 have a digit sum equal to 10?
- How many numbers from 1 to 10000 have no two neighbouring digits that are the same?
- How many numbers from 1 to N are divisible by the sum of their own digits?

### The Naive Way

The first idea is a loop from 1 to N. For each number we add up its digits and check the rule.

![The loop checks 1, 2 and so on up to 357. Only numbers like 19 with digit sum 10 are counted, 34 in total](images/dp-digit/02-brute-force-c27ec8c7.png)

*The loop visits all 357 numbers to find the 34 that pass.*

For N = 357 that is 357 checks, and 34 numbers pass. A number has D digits where D is about log₁₀ N. So the loop costs O(N × D) time.

### Why the Naive Way Is Slow

The work grows with the value of N and not with its length. Real questions give N up to 10¹⁸. Even at a billion checks per second the loop would run for more than 30 years.

Yet 10¹⁸ has only 19 digits. If we can work digit by digit, the cost depends on 19 and not on 10¹⁸.

## 2. The Core Idea

Write every number below 1000 with exactly three digits by adding zeros in front. So 7 becomes 007 and 52 becomes 052. Now every number from 0 to 357 is a three digit string that is at most 357.

The part of the number placed so far is called the **prefix**. After placing one digit the prefix is something like 2 or 3.

Look at the first digit. If it is 0, 1 or 2, the number is already smaller than 357. The last two digits can then be anything from 00 to 99. Only when the first digit is 3 must we be careful. The rest must then stay at most 57.

![First digit choices 0, 1 and 2 each allow any ending from 00 to 99. Choice 3 allows only endings from 00 to 57](images/dp-digit/03-core-idea-f04ea0ef.png)

*Only the branch that copies N exactly stays limited.*

So we never list the numbers. For each prefix we ask a smaller question. In how many ways can the remaining digits be filled so that the rule holds?

Different prefixes often lead to the same smaller question. Prefix 07 and prefix 16 both have digit sum 7 and one free digit left. We answer that question once and reuse the answer.

> 💡 **Build the number one digit at a time from the left.** The count of valid endings depends only on the position, on whether the prefix still equals N and on a small summary of the digits so far.

Why is this correct? Every number from 0 to N matches exactly one path of digit choices. So adding up the counts of all paths counts each number exactly once. Nothing is missed and nothing is counted twice.

## 3. The Tight Flag

Each position has a **limit**. It is the largest digit we may place there. The limit depends on one yes or no fact called **tight**.

`tight = 1` means the prefix is exactly equal to the start of N. The next digit then may not go above the digit of N at that position.

`tight = 0` means the prefix is already smaller than the start of N. The number can never pass N now. So the next digit may be anything from 0 to 9. We call this state **free**.

Let `num` hold the digits of N as a string. In code the limit is `limit = tight ? num[pos] : 9`. We always start with `tight = 1` because the empty prefix matches the empty start of N.

### How Tight Changes

- If tight is 1 and you place a digit **smaller** than the limit, the prefix is now smaller than N. tight becomes 0 for good.
- If tight is 1 and you place **exactly** the limit, the prefix still equals N. tight stays 1.
- If tight is 0 it stays 0. A prefix that is already smaller can never catch up with N.

All three rules fit in one line: `newTight = tight == 1 && digit == limit`.

![From the start, digit 3 stays tight and digit 2 becomes free. After 3, digit 5 stays tight with last digit 0 to 7 while digit 4 becomes free with last digit 0 to 9](images/dp-digit/04-tight-paths-05f699f2.png)

*A path stays tight only while it copies N digit for digit.*

For N = 357 look at three paths. The path 3 then 5 is still tight, so the last digit can only be 0 to 7. The path 3 then 4 became free at the second digit. Its last digit can be 0 to 9. The path that starts with 2 became free at once, so both remaining digits can be 0 to 9.

> **Note:** The first digit may also be 0. The string 052 is just the number 52. Choosing 0 first is how the method counts the shorter numbers.

## 4. The DP State

A **state** is the small set of facts that decides how many valid endings exist. For the digit sum problem the state has three parts.

![dppostightsum has three parts: pos is the digit being placed, tight is 1 while bounded by N, and sum is the digit sum of the prefix](images/dp-digit/05-state-b12375fe.png)

*Every digit DP state has pos and tight plus one problem specific part.*

`pos` is the index of the digit we are about to place. It runs from 0 to len − 1, where len is the number of digits in N. `tight` is the flag from the last section. `sum` is the digit sum of the prefix.

`dp[pos][tight][sum]` stores in how many ways the digits from `pos` to the end can be filled so that the final digit sum equals the target.

### The Recurrence

At each state we try every digit from 0 to the limit. Each digit leads to the next position with a new tight and a new sum. The answer of the state is the total over all those digits.

When `pos` equals len every digit is placed. This is the **base case**. We return 1 if `sum` equals the target and 0 if it does not.

| Part | Meaning | Values for N = 357 |
|---|---|---|
| pos | digit being placed | 0, 1, 2 |
| tight | prefix still equals N | 0 or 1 |
| sum | digit sum so far | 0 to 10 |
| all states | pos × tight × sum | 3 × 2 × 11 = 66 |

The sum never needs to go above 10. Digits only add, so a prefix with sum 11 can never come back down to 10. We stop such a branch at once.

### Other Rules Need Other States

The first two parts never change. Only the third part depends on the rule.

| Rule | Extra state | How a digit d updates it |
|---|---|---|
| Digit sum equals a target | `sum` | sum + d |
| No two equal neighbours | `last` digit | skip d if d = last |
| Divisible by K | remainder mod K | (rem × 10 + d) mod K |
| Divisible by own digit sum | sum and remainder mod s | loop over each target sum s |

> 💡 **pos and tight appear in every digit DP.** Pick the smallest extra fact that lets you check the rule at the end.

## 5. Step by Step Example

Let us run the method on `N = 357` with target 10. The digits are 3, 5 and 7. We start at pos 0 with `tight = 1` and `sum = 0`.

### Counting Two Free Digits

A free state with two digits left can use any pair from 00 to 99. The recursion counts the pairs for us. By hand there is a shortcut.

The number of pairs with sum s is s + 1 when s ≤ 9 and 19 − s when s ≥ 10. For example sum 10 has 9 pairs: 19, 28, 37, 46, 55, 64, 73, 82 and 91.

### Choose the First Digit

The limit is 3, so the first digit can be 0, 1, 2 or 3.

| First digit | tight after | Still needed | Ways |
|---|---|---|---|
| 0 | 0 (free) | 10 | 9 |
| 1 | 0 (free) | 9 | 10 |
| 2 | 0 (free) | 8 | 9 |
| 3 | 1 (tight) | 7 | 6 |

![At pos 0 with limit 3: digit 0 needs 10 with 9 ways, digit 1 needs 9 with 10 ways, digit 2 needs 8 with 9 ways and digit 3 stays tight needing 7 with 6 ways. Total 34](images/dp-digit/06-dry-first-digit-2508c233.png)

*The four first digit branches add up to 9 + 10 + 9 + 6 = 34.*

The first three branches are free. Digit 0 needs 10 from two free digits, which gives 9 ways. These are the numbers 19, 28 and so on up to 91.

Digit 1 needs 9 more, which gives 10 ways from 109 to 190. Digit 2 needs 8 more, which gives 9 ways from 208 to 280.

### Follow the Tight Branch

Digit 3 equals the limit, so we stay tight with sum 3. We need 7 more and the second digit can be at most 5.

A second digit d from 0 to 4 makes us free with one digit left. That last digit must be 7 − d, which is always between 3 and 7. So each choice gives exactly 1 way. That is 5 numbers: 307, 316, 325, 334 and 343.

A second digit of 5 keeps us tight with sum 8. We need 2 more and the last digit can be at most 7. Only 2 works, which gives 352.

![Prefix 3 is tight and needs 7 with limit 5. Second digits 0 to 4 give 307, 316, 325, 334 and 343. Second digit 5 stays tight and gives only 352. Total 6](images/dp-digit/07-dry-tight-branch-b38770e7.png)

*The tight branch gives 5 + 1 = 6 numbers.*

So the tight branch gives 5 + 1 = 6. The total is 9 + 10 + 9 + 6 = **34**, the same answer the brute force loop gives.

### Where Memoization Helps

**Memoization** means saving the answer of a state the first time we compute it. When the same state comes up again we return the saved answer.

The prefixes 07, 16, 25 and 34 all reach pos 2 with `tight = 0` and `sum = 7`. That is one state reached four times. Its answer is 1 because only the last digit 3 works.

![Prefixes 07, 16, 25 and 34 all lead to the state pos 2, free, sum 7, which is solved once and gives 1](images/dp-digit/08-memo-reuse-449ede21.png)

*Four prefixes share one state, so it is solved only once.*

For N = 357 this saves a little. For N = 10¹⁸ the same few hundred states are reached again and again. That is why memoization turns an impossible loop into a fast one.

## 6. Leading Zeros

The digit sum example quietly used leading zeros. They add 0 to the sum, so 007 and 7 have the same digit sum. The number 0 has sum 0 and is never counted for target 10. So the zeros did no harm there.

Some rules do care about zeros in front. Take this question: count the numbers from 1 to N in which **no two neighbouring digits are equal**. For N = 357 the answer is **295**.

Inside a three digit frame the number 7 is written 007. The two zeros at the front look like two equal neighbours. A careless solution would reject 7, which is wrong.

### The Started Flag

The fix is a flag called **started**. It is 0 while we are still placing leading zeros. It becomes 1 at the first digit that is not zero. While started is 0, a zero is not treated as a real digit.

![The number 7 built as 0, 0, 7. The first two zeros are leading zeros and started becomes 1 only at the 7](images/dp-digit/09-leading-zero-a48ead6f.png)

*Zeros before the first real digit are not compared, so 7 is counted.*

- If started is 0 and the digit is 0, stay not started. There is still no last digit.
- If started is 1 and the digit equals the last digit, skip it. It would make two equal neighbours.
- Otherwise place the digit. Set started to 1 and remember the digit as `last`.
- At the end return 1 only if started is 1. This leaves out 000, which is the number 0.

The state becomes `dp[pos][tight][started][last]`. We store `last = 10` to mean there is no last digit yet.

### Check 295 by Hand

One digit numbers give 9. Two digit numbers give 90 − 9 = 81 because 11, 22 and so on up to 99 fail. Three digit numbers from 100 to 357 are counted in the table below.

| First digit | Second digit | Third digit | Count |
|---|---|---|---|
| 1 | any but 1 | any but the second | 9 × 9 = 81 |
| 2 | any but 2 | any but the second | 9 × 9 = 81 |
| 3 | 0, 1, 2 or 4 | any but the second | 4 × 9 = 36 |
| 3 | 5 (tight) | 0 to 7 but not 5 | 7 |

Three digit numbers give 81 + 81 + 36 + 7 = 205. The total is 9 + 81 + 205 = **295**, which matches the code.

> **Note:** Add started only when zeros in front change the answer. Digit sum does not need it. Rules about neighbours, about counting zeros or about the length of the number do.

## 7. Counting in a Range

Many questions ask about a range [L, R] instead of 1 to N. Let count(X) be the number of valid numbers from 1 to X.

The answer for [L, R] is **count(R) − count(L − 1)**. The numbers from 1 to L − 1 are inside count(R) too, so we take them away.

For digit sum 10 on [100, 357] we get count(357) − count(99) = 34 − 9 = **25**. The 9 numbers taken away are the two digit ones from 19 to 91.

![count(357) is 34, minus count(99) which is 9, gives 25 numbers from 100 to 357](images/dp-digit/10-range-c0703add.png)

*Two runs of the same function answer any range.*

> **Note:** Subtract count(L − 1) and not count(L). Subtracting count(L) would also remove L itself. When L is 1, count(0) is simply 0.

## 8. The General Recipe

Every digit DP follows the same plan. A new problem only changes the state and the check at the end.

- **Find what you count.** Numbers up to N whose digits follow a rule.
- **Pick the state.** pos and tight are always there. Add the smallest extra fact the rule needs, such as a sum, the last digit or a remainder.
- **Decide on leading zeros.** Add started only if a zero in front changes the answer.
- **Write the recurrence.** Try each digit from 0 to the limit. Update tight and the extra state, then add up the results.
- **Write the base case.** At pos = len return 1 if the finished number passes the rule.
- **Handle the range.** Return count(R) − count(L − 1).

## 9. Code Implementation

`countDigitSum(n, target)` counts the numbers from 1 to n whose digit sum equals target. `countNoAdjacentEqual(n)` counts the numbers from 1 to n with no two equal neighbouring digits. Both turn n into its digit string `num`, clear the memo table and start the recursion at pos 0 with tight = 1.

The `main` function prints 34 for N = 357. It then prints 25 for the range 100 to 357 and 295 for the second rule. C# uses PascalCase names. Python uses snake_case names and calls the running sum `total`, because `sum` is a built in function there.

**cpp**

```cpp
#include <cstring>
#include <iostream>
#include <string>
using namespace std;

string num;
int target;
long long dp[20][2][200];
long long dp2[20][2][2][11];

long long solve(int pos, int tight, int sum) {
    if (sum > target) return 0;
    if (pos == (int)num.size()) return sum == target ? 1 : 0;
    if (dp[pos][tight][sum] != -1) return dp[pos][tight][sum];
    int limit = tight ? num[pos] - '0' : 9;
    long long result = 0;
    for (int digit = 0; digit <= limit; digit++) {
        int newTight = (tight == 1 && digit == limit) ? 1 : 0;
        result += solve(pos + 1, newTight, sum + digit);
    }
    return dp[pos][tight][sum] = result;
}

long long countDigitSum(long long n, int t) {
    if (n < 1) return 0;
    num = to_string(n);
    target = t;
    memset(dp, -1, sizeof(dp));
    return solve(0, 1, 0);
}

long long solveNoAdjacent(int pos, int tight, int started, int last) {
    if (pos == (int)num.size()) return started;
    if (dp2[pos][tight][started][last] != -1) return dp2[pos][tight][started][last];
    int limit = tight ? num[pos] - '0' : 9;
    long long result = 0;
    for (int digit = 0; digit <= limit; digit++) {
        int newTight = (tight == 1 && digit == limit) ? 1 : 0;
        if (started == 0 && digit == 0) {
            result += solveNoAdjacent(pos + 1, newTight, 0, 10);
        } else if (started == 1 && digit == last) {
            continue;
        } else {
            result += solveNoAdjacent(pos + 1, newTight, 1, digit);
        }
    }
    return dp2[pos][tight][started][last] = result;
}

long long countNoAdjacentEqual(long long n) {
    if (n < 1) return 0;
    num = to_string(n);
    memset(dp2, -1, sizeof(dp2));
    return solveNoAdjacent(0, 1, 0, 10);
}

int main() {
    cout << countDigitSum(357, 10) << endl;
    cout << countDigitSum(357, 10) - countDigitSum(99, 10) << endl;
    cout << countNoAdjacentEqual(357) << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static String num;
    static int target;
    static long[][][] dp = new long[20][2][200];
    static long[][][][] dp2 = new long[20][2][2][11];

    static long solve(int pos, int tight, int sum) {
        if (sum > target) return 0;
        if (pos == num.length()) return sum == target ? 1 : 0;
        if (dp[pos][tight][sum] != -1) return dp[pos][tight][sum];
        int limit = tight == 1 ? num.charAt(pos) - '0' : 9;
        long result = 0;
        for (int digit = 0; digit <= limit; digit++) {
            int newTight = (tight == 1 && digit == limit) ? 1 : 0;
            result += solve(pos + 1, newTight, sum + digit);
        }
        return dp[pos][tight][sum] = result;
    }

    static long countDigitSum(long n, int t) {
        if (n < 1) return 0;
        num = Long.toString(n);
        target = t;
        for (long[][] a : dp) for (long[] b : a) Arrays.fill(b, -1);
        return solve(0, 1, 0);
    }

    static long solveNoAdjacent(int pos, int tight, int started, int last) {
        if (pos == num.length()) return started;
        if (dp2[pos][tight][started][last] != -1) return dp2[pos][tight][started][last];
        int limit = tight == 1 ? num.charAt(pos) - '0' : 9;
        long result = 0;
        for (int digit = 0; digit <= limit; digit++) {
            int newTight = (tight == 1 && digit == limit) ? 1 : 0;
            if (started == 0 && digit == 0) {
                result += solveNoAdjacent(pos + 1, newTight, 0, 10);
            } else if (started == 1 && digit == last) {
                continue;
            } else {
                result += solveNoAdjacent(pos + 1, newTight, 1, digit);
            }
        }
        return dp2[pos][tight][started][last] = result;
    }

    static long countNoAdjacentEqual(long n) {
        if (n < 1) return 0;
        num = Long.toString(n);
        for (long[][][] a : dp2) for (long[][] b : a) for (long[] c : b) Arrays.fill(c, -1);
        return solveNoAdjacent(0, 1, 0, 10);
    }

    public static void main(String[] args) {
        System.out.println(countDigitSum(357, 10));
        System.out.println(countDigitSum(357, 10) - countDigitSum(99, 10));
        System.out.println(countNoAdjacentEqual(357));
    }
}

```

**python**

```python
def count_digit_sum(n, target):
    if n < 1:
        return 0
    num = str(n)
    dp = {}

    def solve(pos, tight, total):
        if total > target:
            return 0
        if pos == len(num):
            return 1 if total == target else 0
        key = (pos, tight, total)
        if key in dp:
            return dp[key]
        limit = int(num[pos]) if tight == 1 else 9
        result = 0
        for digit in range(limit + 1):
            new_tight = 1 if tight == 1 and digit == limit else 0
            result += solve(pos + 1, new_tight, total + digit)
        dp[key] = result
        return result

    return solve(0, 1, 0)


def count_no_adjacent_equal(n):
    if n < 1:
        return 0
    num = str(n)
    dp = {}

    def solve_no_adjacent(pos, tight, started, last):
        if pos == len(num):
            return started
        key = (pos, tight, started, last)
        if key in dp:
            return dp[key]
        limit = int(num[pos]) if tight == 1 else 9
        result = 0
        for digit in range(limit + 1):
            new_tight = 1 if tight == 1 and digit == limit else 0
            if started == 0 and digit == 0:
                result += solve_no_adjacent(pos + 1, new_tight, 0, 10)
            elif started == 1 and digit == last:
                continue
            else:
                result += solve_no_adjacent(pos + 1, new_tight, 1, digit)
        dp[key] = result
        return result

    return solve_no_adjacent(0, 1, 0, 10)


if __name__ == "__main__":
    print(count_digit_sum(357, 10))
    print(count_digit_sum(357, 10) - count_digit_sum(99, 10))
    print(count_no_adjacent_equal(357))

```

**csharp**

```csharp
using System;

public class Program
{
    static string num;
    static int target;
    static long[,,] dp = new long[20, 2, 200];
    static long[,,,] dp2 = new long[20, 2, 2, 11];

    static long Solve(int pos, int tight, int sum)
    {
        if (sum > target) return 0;
        if (pos == num.Length) return sum == target ? 1 : 0;
        if (dp[pos, tight, sum] != -1) return dp[pos, tight, sum];
        int limit = tight == 1 ? num[pos] - '0' : 9;
        long result = 0;
        for (int digit = 0; digit <= limit; digit++)
        {
            int newTight = (tight == 1 && digit == limit) ? 1 : 0;
            result += Solve(pos + 1, newTight, sum + digit);
        }
        dp[pos, tight, sum] = result;
        return result;
    }

    static long CountDigitSum(long n, int t)
    {
        if (n < 1) return 0;
        num = n.ToString();
        target = t;
        for (int i = 0; i < 20; i++)
            for (int j = 0; j < 2; j++)
                for (int k = 0; k < 200; k++)
                    dp[i, j, k] = -1;
        return Solve(0, 1, 0);
    }

    static long SolveNoAdjacent(int pos, int tight, int started, int last)
    {
        if (pos == num.Length) return started;
        if (dp2[pos, tight, started, last] != -1) return dp2[pos, tight, started, last];
        int limit = tight == 1 ? num[pos] - '0' : 9;
        long result = 0;
        for (int digit = 0; digit <= limit; digit++)
        {
            int newTight = (tight == 1 && digit == limit) ? 1 : 0;
            if (started == 0 && digit == 0)
            {
                result += SolveNoAdjacent(pos + 1, newTight, 0, 10);
            }
            else if (started == 1 && digit == last)
            {
                continue;
            }
            else
            {
                result += SolveNoAdjacent(pos + 1, newTight, 1, digit);
            }
        }
        dp2[pos, tight, started, last] = result;
        return result;
    }

    static long CountNoAdjacentEqual(long n)
    {
        if (n < 1) return 0;
        num = n.ToString();
        for (int i = 0; i < 20; i++)
            for (int j = 0; j < 2; j++)
                for (int k = 0; k < 2; k++)
                    for (int m = 0; m < 11; m++)
                        dp2[i, j, k, m] = -1;
        return SolveNoAdjacent(0, 1, 0, 10);
    }

    static void Main()
    {
        Console.WriteLine(CountDigitSum(357, 10));
        Console.WriteLine(CountDigitSum(357, 10) - CountDigitSum(99, 10));
        Console.WriteLine(CountNoAdjacentEqual(357));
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

var num string
var target int
var dp [20][2][200]int64
var dp2 [20][2][2][11]int64

func solve(pos, tight, sum int) int64 {
	if sum > target {
		return 0
	}
	if pos == len(num) {
		if sum == target {
			return 1
		}
		return 0
	}
	if dp[pos][tight][sum] != -1 {
		return dp[pos][tight][sum]
	}
	limit := 9
	if tight == 1 {
		limit = int(num[pos] - '0')
	}
	var result int64
	for digit := 0; digit <= limit; digit++ {
		newTight := 0
		if tight == 1 && digit == limit {
			newTight = 1
		}
		result += solve(pos+1, newTight, sum+digit)
	}
	dp[pos][tight][sum] = result
	return result
}

func countDigitSum(n int64, t int) int64 {
	if n < 1 {
		return 0
	}
	num = strconv.FormatInt(n, 10)
	target = t
	for i := range dp {
		for j := range dp[i] {
			for k := range dp[i][j] {
				dp[i][j][k] = -1
			}
		}
	}
	return solve(0, 1, 0)
}

func solveNoAdjacent(pos, tight, started, last int) int64 {
	if pos == len(num) {
		return int64(started)
	}
	if dp2[pos][tight][started][last] != -1 {
		return dp2[pos][tight][started][last]
	}
	limit := 9
	if tight == 1 {
		limit = int(num[pos] - '0')
	}
	var result int64
	for digit := 0; digit <= limit; digit++ {
		newTight := 0
		if tight == 1 && digit == limit {
			newTight = 1
		}
		if started == 0 && digit == 0 {
			result += solveNoAdjacent(pos+1, newTight, 0, 10)
		} else if started == 1 && digit == last {
			continue
		} else {
			result += solveNoAdjacent(pos+1, newTight, 1, digit)
		}
	}
	dp2[pos][tight][started][last] = result
	return result
}

func countNoAdjacentEqual(n int64) int64 {
	if n < 1 {
		return 0
	}
	num = strconv.FormatInt(n, 10)
	for i := range dp2 {
		for j := range dp2[i] {
			for k := range dp2[i][j] {
				for m := range dp2[i][j][k] {
					dp2[i][j][k][m] = -1
				}
			}
		}
	}
	return solveNoAdjacent(0, 1, 0, 10)
}

func main() {
	fmt.Println(countDigitSum(357, 10))
	fmt.Println(countDigitSum(357, 10) - countDigitSum(99, 10))
	fmt.Println(countNoAdjacentEqual(357))
}

```

- `if (sum > target) return 0` stops a branch early. Digits only add, so a sum above the target can never come back. It also keeps `sum` inside the table.
- `pos == len` is the base case. Every digit is placed, so we return 1 only if the sum hits the target.
- The memo check comes before the loop. A state that was solved already returns its saved count at once.
- `limit` is the digit of N at `pos` when tight is 1 and 9 when it is 0.
- `newTight` is 1 only when we were tight and placed exactly the limit.
- In `solveNoAdjacent` the value `last = 10` means no digit is placed yet. A real digit is 0 to 9, so 10 never matches one.
- The tables cover N up to 10¹⁸, which has 19 digits. Counts are kept in 64 bit integers because they can pass 2 billion.

## 10. Time and Space Complexity

Let D be the number of digits in N. Let S be the number of values the extra state can take. For digit sum S is the target + 1. Each state is solved once and tries at most 10 digits.

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force loop | O(N × D) | O(1) | N numbers with D digits each |
| Digit DP | O(D × 2 × S × 10) | O(D × 2 × S) | each state solved once with 10 tries |
| Digit sum 10, N = 357 | 66 states | 66 cells | at most 660 digit tries |
| Digit sum 10, N = 10¹⁸ | 418 states | 418 cells | 19 × 2 × 11 states, about 4,180 tries |

The 2 and the 10 are constants, so digit DP is usually written as O(D × S). The time depends on the length of N and not on its value. That is the whole gain over the loop.

Space is the memo table plus the recursion stack. The stack is at most D + 1 calls deep. The no equal neighbours version has 2 × 2 × 11 states per position, which is still tiny.

## 11. Common Mistakes

These are the bugs beginners hit most often with digit DP.

- **Setting tight from the digit alone.** Writing `newTight = digit == limit` makes a free state tight again when it places 9. Fix: write `newTight = tight == 1 && digit == limit`.
- **Leaving tight out of the memo key.** A tight state and a free state at the same pos and sum have different answers. Fix: keep tight as its own dimension of the table.
- **Ignoring leading zeros when they matter.** In the no equal neighbours problem 7 is built as 007 and gets rejected. Fix: add a started flag and skip the checks until it is 1.
- **Counting 0 by mistake.** The all zero path is the number 0. If the rule accepts it, the answer is one too high. Fix: return 1 at the end only when started is 1.
- **Subtracting count(L) for a range.** That removes L itself from the answer. Fix: use count(R) − count(L − 1).
- **Not clearing the memo between calls.** count(R) and count(L − 1) work on different digit strings. Saved answers from the first call are wrong for the second. Fix: reset the table at the start of each count.

## 12. When To Use It

Look for these signals in the problem statement.

- It asks **how many numbers** in [1, N] or [L, R] follow a rule.
- The rule depends only on the **digits**. Examples are their sum, equal neighbours, how often a digit appears or the remainder they form.
- N is huge, often up to 10¹⁸. A loop over every number is far too slow.
- The rule can be checked from left to right while you carry a small amount of information.

![Decision: if the problem counts numbers in a range and the rule looks only at the digits, use digit DP. Otherwise try another pattern](images/dp-digit/11-when-to-use-a8816363.png)

*First check for counting in a range, then check that the rule is about digits.*

### Classic Problems

- Number of Digit One, LeetCode 233 (count how many times digit 1 appears)
- Numbers At Most N Given Digit Set, LeetCode 902 (tight flag with a fixed digit set)
- Numbers With Repeated Digits, LeetCode 1012 (count the opposite, numbers with all digits distinct)
- Count Special Integers, LeetCode 2376 (all digits distinct, mask of used digits)
- Count of Integers, LeetCode 2719 (digit sum between two bounds over a range)

## 13. Key Takeaways

- Digit DP counts the numbers up to N whose digits follow a rule. It builds numbers one digit at a time instead of checking each one.
- The state is pos, tight and one small extra fact such as the digit sum, the last digit or a remainder.
- tight is 1 while the prefix equals the start of N. Placing a smaller digit makes it 0 for good. After that any digit from 0 to 9 is allowed.
- Memoization works because many prefixes reach the same state. Each state is solved only once.
- Add a started flag only when leading zeros change the answer.
- For a range [L, R] the answer is count(R) − count(L − 1).
- The time is O(D × S × 10) for D digits and S extra values. It depends on the length of N and not on its value.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Number of Digit One](https://leetcode.com/problems/number-of-digit-one/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/number-of-digit-one.md) |
| 2 | [Numbers At Most N Given Digit Set](https://leetcode.com/problems/numbers-at-most-n-given-digit-set/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/numbers-at-most-n-given-digit-set.md) |
