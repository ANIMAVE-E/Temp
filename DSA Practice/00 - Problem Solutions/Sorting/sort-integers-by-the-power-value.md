# Sort Integers by the Power Value

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: Sorting, Memoization, Simulation · Category: Sorting

> Sort integers in a range by their Collatz-style power value, ties broken by value, using memoized simulation and a composite sort key.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-integers-by-the-power-value  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-integers-by-the-power-value

## 1. Problem Statement

The power of an integer x is the number of steps needed to transform it into 1, where each step replaces x with x/2 if x is even, or 3x+1 if x is odd. Given integers lo, hi, and k, sort all integers in [lo, hi] by increasing power, breaking ties by increasing value, and return the k-th integer (1-indexed) in that order.

![](../images/sort-integers-by-the-power-value/1785090349423-567844771.png)

*Each number's power is computed by simulating its chain to 1, then the whole range is sorted by that power.*

| Field | Details |
|---|---|
| Input | lo, hi (inclusive range), k (1-indexed rank to return) |
| Power rule | Even: x = x/2. Odd: x = 3x+1. Count steps until x reaches 1 |
| Sort order | By power ascending, ties broken by value ascending |
| Output | The k-th integer in that sorted order |

---

## 2. Pattern Detection

This is another "sort by a derived property, with a value tiebreaker" problem, the same shape as Sort Array By Increasing Frequency, but here the derived property (power) requires an actual simulation to compute rather than a simple count.

> 💡 **Connection**
> 
> Since the power computation for a large x often passes through smaller values already computed (or about to be computed) for other numbers in the range, memoization can avoid redundant work across different starting numbers.

---

## 3. Understand the Problem

Picture every integer in the range as a racer, following the Collatz-style rule (halve if even, triple-plus-one if odd) until reaching 1. Each racer's "power" is how many steps it took. Racers are ranked by fewest steps first, and ties are broken by the smaller starting number.

![](../images/sort-integers-by-the-power-value/1785090351333-301545151.png)

*Racers following the same rule finish in different numbers of steps.*

- Compute the power of every integer from lo to hi by directly simulating the chain until reaching 1.
- Sort the range using a composite key: (power, value).
- Return the k-th element (1-indexed) of that sorted order.

---

## 4. Understand with Examples

lo = 12, hi = 15, k = 2.

| x | Power (steps to reach 1) |
|---|---|
| 12 | 9 |
| 13 | 9 |
| 14 | 17 |
| 15 | 17 |

> **Answer**
> 
> Sorted by power ascending, then value ascending for ties: [12, 13, 14, 15] (12 and 13 tie at power 9, sorted by value; 14 and 15 tie at power 17). The 2nd element (k=2) is 13, matching the expected output.

---

## 5. How Should We Think?

The direct approach recomputes each number's power from scratch via simulation, which is correct but can repeat a lot of work: many different starting numbers in the range converge onto the SAME smaller values partway through their chains.

Memoizing power(x) means that once any number's chain passes through a value already computed (either from a prior number in the range, or from earlier in the same chain), the remaining steps are looked up instantly instead of resimulated.

---

## 6. Brute Force Solution

Simulate each number's power independently (no memoization), then sort the range using a manual comparison sort applying the (power, value) ordering rule.

**python**

```python
def get_power(x):
    steps = 0
    while x != 1:
        x = x // 2 if x % 2 == 0 else 3 * x + 1
        steps += 1
    return steps


def get_kth(lo, hi, k):
    powers = []
    for x in range(lo, hi + 1):
        powers.append((x, get_power(x)))

    for i in range(len(powers)):
        for j in range(len(powers) - 1 - i):
            a, b = powers[j], powers[j + 1]
            swap = False
            if a[1] > b[1]:
                swap = True
            elif a[1] == b[1] and a[0] > b[0]:
                swap = True
            if swap:
                powers[j], powers[j + 1] = powers[j + 1], powers[j]

    return powers[k - 1][0]


if __name__ == "__main__":
    print(get_kth(12, 15, 2))
    print(get_kth(7, 11, 4))
```

**java**

```java
import java.util.*;

public class Main {
    static int getPower(int x) {
        long v = x;
        int steps = 0;
        while (v != 1) {
            v = v % 2 == 0 ? v / 2 : 3 * v + 1;
            steps++;
        }
        return steps;
    }

    static int getKth(int lo, int hi, int k) {
        int n = hi - lo + 1;
        int[][] powers = new int[n][2];
        for (int i = 0; i < n; i++) {
            powers[i][0] = lo + i;
            powers[i][1] = getPower(lo + i);
        }
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n - 1 - i; j++) {
                boolean swap = powers[j][1] > powers[j + 1][1]
                    || (powers[j][1] == powers[j + 1][1] && powers[j][0] > powers[j + 1][0]);
                if (swap) {
                    int[] tmp = powers[j];
                    powers[j] = powers[j + 1];
                    powers[j + 1] = tmp;
                }
            }
        }
        return powers[k - 1][0];
    }

    public static void main(String[] args) {
        System.out.println(getKth(12, 15, 2));
        System.out.println(getKth(7, 11, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getPower(int x) {
    long long v = x;
    int steps = 0;
    while (v != 1) {
        v = v % 2 == 0 ? v / 2 : 3 * v + 1;
        steps++;
    }
    return steps;
}

int getKth(int lo, int hi, int k) {
    vector<pair<int,int>> powers;
    for (int x = lo; x <= hi; x++) powers.push_back({x, getPower(x)});

    int n = powers.size();
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n - 1 - i; j++) {
            bool swap_needed = powers[j].second > powers[j + 1].second
                || (powers[j].second == powers[j + 1].second && powers[j].first > powers[j + 1].first);
            if (swap_needed) swap(powers[j], powers[j + 1]);
        }
    }
    return powers[k - 1].first;
}

int main() {
    cout << getKth(12, 15, 2) << endl;
    cout << getKth(7, 11, 4) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O((hi - lo) * (S + log(hi - lo))) | S is the average chain length per number, resimulated from scratch each time, plus a bubble sort |
| Space | O(hi - lo) | The array of (value, power) pairs |

> **Bottleneck**
> 
> Recomputing power from scratch for every number, with no reuse of shared chain suffixes, and a quadratic sort, both do unnecessary work.

---

## 8. Optimize the Solution

Memoize power(x) in a hash map: whenever a chain reaches a value already computed, return the cached result immediately instead of continuing the simulation. Sort the range using a built-in efficient sort with a composite (power, value) key.

- Compute power(x) recursively, caching results in a memo map so overlapping chain suffixes are only computed once total.
- Sort the range with a comparator using the cached power values, O((hi-lo) log(hi-lo)).
- Return the k-th element (1-indexed) directly.

---

## 9. Optimized Solution

**python**

```python
def get_power(x, memo):
    if x == 1:
        return 0
    if x in memo:
        return memo[x]
    result = 1 + get_power(x // 2 if x % 2 == 0 else 3 * x + 1, memo)
    memo[x] = result
    return result


def get_kth(lo, hi, k):
    memo = {}
    nums = list(range(lo, hi + 1))
    nums.sort(key=lambda x: (get_power(x, memo), x))
    return nums[k - 1]


if __name__ == "__main__":
    print(get_kth(12, 15, 2))
    print(get_kth(7, 11, 4))
```

**java**

```java
import java.util.*;

public class Main {
    static Map<Long, Integer> memo = new HashMap<>();

    static int getPower(long x) {
        if (x == 1) return 0;
        if (memo.containsKey(x)) return memo.get(x);
        int result = 1 + getPower(x % 2 == 0 ? x / 2 : 3 * x + 1);
        memo.put(x, result);
        return result;
    }

    static int getKth(int lo, int hi, int k) {
        Integer[] nums = new Integer[hi - lo + 1];
        for (int i = 0; i < nums.length; i++) nums[i] = lo + i;

        Arrays.sort(nums, (a, b) -> {
            int pa = getPower(a), pb = getPower(b);
            if (pa != pb) return pa - pb;
            return a - b;
        });
        return nums[k - 1];
    }

    public static void main(String[] args) {
        System.out.println(getKth(12, 15, 2));
        System.out.println(getKth(7, 11, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

unordered_map<long long, int> memo;

int getPower(long long x) {
    if (x == 1) return 0;
    if (memo.count(x)) return memo[x];
    int result = 1 + getPower(x % 2 == 0 ? x / 2 : 3 * x + 1);
    memo[x] = result;
    return result;
}

int getKth(int lo, int hi, int k) {
    vector<int> nums;
    for (int x = lo; x <= hi; x++) nums.push_back(x);

    sort(nums.begin(), nums.end(), [](int a, int b) {
        int pa = getPower(a), pb = getPower(b);
        if (pa != pb) return pa < pb;
        return a < b;
    });
    return nums[k - 1];
}

int main() {
    cout << getKth(12, 15, 2) << endl;
    cout << getKth(7, 11, 4) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, no memoization + bubble sort | O((hi-lo) * S + (hi-lo)^2) | O(hi - lo) |
| Optimized, memoized power + efficient sort | O((hi-lo) * (S + log(hi-lo))) | O(hi - lo + cache size) |

> **Note**
> 
> Memoization mainly helps when chains from different numbers converge onto shared values, reducing redundant simulation; the efficient sort removes the quadratic sorting cost.

---

## 11. Key Takeaways

- When a derived property requires simulation to compute (not just a lookup or count), memoization avoids recomputing shared chain suffixes across different inputs.
- A composite sort key (primary property, then value as tiebreaker) is the standard way to encode "sort by X, ties broken by Y."
- This Collatz-style chain-length property appears in several classic problems and always benefits from caching intermediate results.

---

## 12. Final Summary

Sort Integers by the Power Value is solved by computing each integer's power via simulation (memoized to avoid recomputing shared chain suffixes), then sorting the range with a composite key of (power, value) and returning the k-th element.

---

# Practice in the code editor

## Problem

The power of an integer x is defined as the number of steps needed to transform x into 1 using the following steps:
- if x is even then x = x / 2
- if x is odd then x = 3 * x + 1

For example, the power of x = 3 is 7 because 3 needs 7 steps to become 1 (3 --> 10 --> 5 --> 16 --> 8 --> 4 --> 2 --> 1). The power of 1 is 0.

Given three integers lo, hi and k. The task is to sort all integers in the interval [lo, hi] by the power value in ascending order, if two or more integers have the same power value sort them by ascending order.

Return the k-th integer in the range [lo, hi] sorted by the power value. Here k is 1-based, so k = 1 means the first integer in that order.

Notice that for any integer x (lo <= x <= hi) it is guaranteed that x will transform into 1 using these steps and that the power of x will fit in a 32-bit signed integer.

Input format: A single line containing three integers lo, hi and k separated by spaces.

Output format: Print the k-th integer in the sorted order.

## Examples

**Example 1**

```
Input:  lo = 12, hi = 15, k = 2
Output: 13
```

The power of 12 is 9 (12 --> 6 --> 3 --> 10 --> 5 --> 16 --> 8 --> 4 --> 2 --> 1), the power of 13 is 9, the power of 14 is 17 and the power of 15 is 17. Sorted by power and then by value the order is [12,13,14,15], and the second integer is 13.
**Example 2**

```
Input:  lo = 7, hi = 11, k = 4
Output: 7
```

The powers are 7 -> 16, 8 -> 3, 9 -> 19, 10 -> 6 and 11 -> 14. Sorted by power the order is [8,10,11,7,9], and the fourth integer is 7.
**Example 3**

```
Input:  lo = 1, hi = 1, k = 1
Output: 1
```

The interval contains only 1, so it is the first and only integer.

## Constraints

- `1 <= lo <= hi <= 1000`
- `1 <= k <= hi - lo + 1`

## Hints

<details><summary>Hint 1</summary>

Compute each integer's power by directly simulating the chain until it reaches 1.

</details>

<details><summary>Hint 2</summary>

Memoize power(x) in a cache, since chains from different starting numbers often converge onto shared smaller values.

</details>

<details><summary>Hint 3</summary>

Sort the range [lo, hi] using a composite key: power ascending, then value ascending for ties.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int lo, hi, k;
    cin >> lo >> hi >> k;

    // Write your solution here.
    // Compute each integer's power (steps to reach 1 via x/2 if even,
    // 3x+1 if odd), memoizing to avoid recomputing shared chain
    // suffixes. Sort [lo, hi] by (power, value). Print the k-th
    // (1-indexed) integer in that order.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int lo = sc.nextInt();
        int hi = sc.nextInt();
        int k = sc.nextInt();

        // Write your solution here.
        // Compute each integer's power (steps to reach 1 via x/2 if even,
        // 3x+1 if odd), memoizing to avoid recomputing shared chain
        // suffixes. Sort [lo, hi] by (power, value). Print the k-th
        // (1-indexed) integer in that order.
    }
}

```

**python**

```python
def main():
    lo, hi, k = map(int, input().split())

    # Write your solution here.
    # Compute each integer's power (steps to reach 1 via x/2 if even,
    # 3x+1 if odd), memoizing to avoid recomputing shared chain
    # suffixes. Sort [lo, hi] by (power, value). Print the k-th
    # (1-indexed) integer in that order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(' ');
const [lo, hi, k] = data.map(Number);

// Write your solution here.
// Compute each integer's power (steps to reach 1 via x/2 if even,
// 3x+1 if odd), memoizing to avoid recomputing shared chain
// suffixes. Sort [lo, hi] by (power, value). Print the k-th
// (1-indexed) integer in that order.

```

## Sample test cases

**Test 1**

Input:

```
12 15 2
```

Expected output:

```
13
```
**Test 2**

Input:

```
7 11 4
```

Expected output:

```
7
```
**Test 3**

Input:

```
1 1 1
```

Expected output:

```
1
```

