# Soldier and Number Game

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, number theory · Category: Constructive Algorithms

> Find the maximum division rounds to reduce a factorial ratio to 1 across many queries, by counting prime factors with multiplicity using a precomputed smallest prime factor sieve and prefix sums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-546d-soldier-and-number-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-546d-soldier-and-number-game

## Problem Statement

Two soldiers play a game starting with a positive integer n. Each round, a divisor x greater than 1 is chosen and n is replaced with n divided by x, continuing until n reaches 1. Given that n equals a factorial divided by b factorial for given a and b, determine the maximum possible number of rounds achievable across many independent games.

![Each round divides the current value by some factor greater than 1, and the goal is to maximize how many rounds it takes to reach 1.](../images/cf-546d-soldier-and-number-game/1786269043553-453183928.png)

*Each round divides the current value by some factor greater than 1, and the goal is to maximize how many rounds it takes to reach 1.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum number of division rounds to reduce a factorial ratio down to 1, across many independent queries. |
| Input | An integer t, followed by t pairs of integers a and b. |
| Output | For each query, the maximum possible number of rounds. |
| Constraints | t is up to 1000000, and a and b are each up to 5000000, with b at most a. |
| Requirements | Each round must divide the current value by an integer strictly greater than 1 that evenly divides it, continuing until the value reaches exactly 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prime factor counting via a smallest prime factor sieve combined with prefix sums for fast range queries. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Number Theory |
| Interview Focus | Recognizing that the maximum number of rounds equals the total count of prime factors, counted with multiplicity, since dividing by a single prime at a time is always optimal, and combining multiple primes into a single division only ever wastes potential rounds. |

---

## Understand the Problem

The value n equals a factorial divided by b factorial, which simplifies to the product of every integer from b plus 1 up through a. Since dividing by any composite factor at once accomplishes in a single round what dividing by its individual prime factors would accomplish across several rounds, the maximum possible number of rounds is achieved precisely by always dividing by a single prime factor at a time, meaning the answer equals the total count of prime factors, counted with multiplicity, across every integer in that product range.

> **A Simple Way to Picture This**
> 
> Picture n as a tall stack of prime factor blocks glued together in groups. Removing one whole group at once counts as just a single round, no matter how many blocks it contained, so the way to rack up the most possible rounds is to always pry off just one single block at a time.

---

## Understand with Examples

### Example: a = 3, b = 1

Here n equals 3 factorial divided by 1 factorial, which is the product of 2 and 3, equal to 6. The prime factorization of 6 is 2 times 3, giving exactly 2 prime factors counted with multiplicity, matching the expected output of 2 rounds, achieved by dividing by 2 and then by 3.

![Counting the total number of prime factors, with multiplicity, across the entire product range directly gives the maximum achievable number of rounds.](../images/cf-546d-soldier-and-number-game/1786269045659-497042587.png)

*Counting the total number of prime factors, with multiplicity, across the entire product range directly gives the maximum achievable number of rounds.*

### Example: a = 6, b = 3

Here n equals 6 factorial divided by 3 factorial, which is the product of 4, 5, and 6, equal to 120. Counting prime factors with multiplicity, 4 contributes 2, since it factors as 2 times 2, 5 contributes 1, and 6 contributes 2, since it factors as 2 times 3, giving a total of 5, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: dividing by a composite number in a single round accomplishes the combined effect of dividing by each of its prime factors individually, but only counts as 1 round instead of several, meaning composite divisions always waste potential rounds compared to dividing by individual primes.  
>   
> Observation 2: the maximum possible number of rounds is therefore exactly the total number of prime factors of n, counted with multiplicity, since dividing by one prime factor at a time achieves this count exactly and no strategy can ever exceed it.  
>   
> Observation 3: since n is the product of every integer from b plus 1 through a, the total prime factor count of n is simply the sum of the prime factor counts of each individual integer in that range.  
>   
> Observation 4: precomputing the prime factor count of every integer up to the maximum possible value of a, using an efficient sieve, and then building a running prefix sum of these counts, allows every individual query to be answered instantly by subtracting 2 prefix sum values.

![Precomputing prime factor counts via a sieve and building a prefix sum allows every query to be answered instantly.](../images/cf-546d-soldier-and-number-game/1786269047447-36284034.png)

*Precomputing prime factor counts via a sieve and building a prefix sum allows every query to be answered instantly.*

This turns the whole problem into precomputing, once, the prime factor count of every integer up to the maximum possible value, building a running prefix sum of these counts, and then answering each query as the difference of 2 prefix sum values corresponding to the given range.

---

## Brute Force Solution

A more roundabout way to solve this is to factorize every integer in the given range directly for each individual query, summing their prime factor counts from scratch every single time.

### Step by step algorithm

- For each query, iterate over every integer from b plus 1 through a.
- For each integer, factorize it directly by trial division, counting its prime factors with multiplicity.
- Sum these counts across the entire range for the current query.
- Repeat this process independently for every query given.

![Factorizing every integer in the range from scratch for each individual query works, but repeats enormous amounts of overlapping computation across many queries.](../images/cf-546d-soldier-and-number-game/1786269049253-40008587.png)

*Factorizing every integer in the range from scratch for each individual query works, but repeats enormous amounts of overlapping computation across many queries.*

**python**

```python
def factor_count(n):
    count = 0
    d = 2
    while d * d <= n:
        while n % d == 0:
            n //= d
            count += 1
        d += 1
    if n > 1:
        count += 1
    return count


def brute_force(a, b):
    total = 0
    for i in range(b + 1, a + 1):
        total += factor_count(i)
    return total
```

**java**

```java
static long bruteForce(int a, int b) {
    long total = 0;
    for (int i = b + 1; i <= a; i++) {
        total += factorCount(i);
    }
    return total;
}
```

**cpp**

```cpp
long long bruteForce(int a, int b) {
    long long total = 0;
    for (int i = b + 1; i <= a; i++) {
        total += factorCount(i);
    }
    return total;
}
```

### Why the code is written this way

- Every integer in the query's range is factorized directly using trial division by increasing candidate divisors.
- The total prime factor count is accumulated across the entire range for the current query.
- This process is repeated completely independently for every single query given.

---

## Analyze the Brute Force

This method is correct, since it directly counts prime factors for every integer in each range, but factorizing a single integer by trial division takes time proportional to its square root, and doing this for every integer across potentially up to 1000000 separate queries, each spanning up to 5000000 integers, makes this approach entirely infeasible given the scale of the constraints.

> **Time and Space Complexity**
> 
> Time: O(t times range length times square root of the maximum value), infeasible for the given constraints.  
> Space: O(1) per query.

The brute force wastes enormous effort repeatedly factorizing the same integers across many overlapping query ranges, when a single upfront sieve computation, followed by fast prefix sum lookups, answers every query in constant time each.

---

## Optimize the Solution

Precompute the prime factor count of every integer up to the maximum possible value using a smallest prime factor sieve, build a prefix sum array, and answer each query using a simple subtraction.

- Build a sieve that records the smallest prime factor of every integer up to the maximum possible value of a.
- Using this sieve, compute the total prime factor count, with multiplicity, of every integer by repeatedly dividing out its smallest prime factor.
- Build a running prefix sum array of these prime factor counts.
- For each query with given a and b, answer immediately as the prefix sum up to a minus the prefix sum up to b.

---

## Optimized Solution

### Dry run for a = 6, b = 3

Using the precomputed prefix sum array, the total prime factor count up to 6 includes the counts for 2, 3, 4, 5, and 6, which are 1, 1, 2, 1, and 2 respectively, summing to 7. The total prime factor count up to 3 includes just the counts for 2 and 3, summing to 2. Subtracting gives 7 minus 2, which is 5, matching the expected output, corresponding exactly to the combined prime factor counts of 4, 5, and 6.

### Why This Works

Since the maximum number of rounds equals the total prime factor count, with multiplicity, of every integer strictly between b and a inclusive of a, and prime factor counts are additive across a product, this total is exactly the sum of the individual prime factor counts of each integer in that range, which a prefix sum array captures directly through a single subtraction. Precomputing the sieve and prefix sums once upfront allows every subsequent query to be answered in constant time, regardless of how many queries are given.

![A precomputed prefix sum of prime factor counts allows every query to be answered instantly through a single subtraction.](../images/cf-546d-soldier-and-number-game/1786269050812-965104756.png)

*A precomputed prefix sum of prime factor counts allows every query to be answered instantly through a single subtraction.*

### Code walkthrough

**python**

```python
def build_prefix(max_val):
    spf = list(range(max_val + 1))
    for i in range(2, int(max_val ** 0.5) + 1):
        if spf[i] == i:
            for j in range(i * i, max_val + 1, i):
                if spf[j] == j:
                    spf[j] = i

    prefix = [0] * (max_val + 1)
    for i in range(2, max_val + 1):
        x = i
        count = 0
        while x > 1:
            x //= spf[x]
            count += 1
        prefix[i] = prefix[i - 1] + count
    return prefix


def answer_query(prefix, a, b):
    return prefix[a] - prefix[b]
```

**java**

```java
static long[] buildPrefix(int maxVal) {
    int[] spf = new int[maxVal + 1];
    for (int i = 0; i <= maxVal; i++) spf[i] = i;
    for (int i = 2; (long) i * i <= maxVal; i++) {
        if (spf[i] == i) {
            for (int j = i * i; j <= maxVal; j += i) {
                if (spf[j] == j) spf[j] = i;
            }
        }
    }
    long[] prefix = new long[maxVal + 1];
    for (int i = 2; i <= maxVal; i++) {
        int x = i, count = 0;
        while (x > 1) { x /= spf[x]; count++; }
        prefix[i] = prefix[i - 1] + count;
    }
    return prefix;
}

static long answerQuery(long[] prefix, int a, int b) {
    return prefix[a] - prefix[b];
}
```

**cpp**

```cpp
vector<long long> buildPrefix(int maxVal) {
    vector<int> spf(maxVal + 1);
    for (int i = 0; i <= maxVal; i++) spf[i] = i;
    for (int i = 2; (long long)i * i <= maxVal; i++) {
        if (spf[i] == i) {
            for (int j = i * i; j <= maxVal; j += i) {
                if (spf[j] == j) spf[j] = i;
            }
        }
    }
    vector<long long> prefix(maxVal + 1, 0);
    for (int i = 2; i <= maxVal; i++) {
        int x = i, count = 0;
        while (x > 1) { x /= spf[x]; count++; }
        prefix[i] = prefix[i - 1] + count;
    }
    return prefix;
}

long long answerQuery(vector<long long>& prefix, int a, int b) {
    return prefix[a] - prefix[b];
}
```

---

## Further Optimization (If Possible)

Since the sieve and prefix sum construction already run in time close to linear relative to the maximum possible value, and every individual query is then answered in strictly constant time, this approach already achieves close to the theoretically minimum possible work given that every integer up to the maximum bound must be examined at least once during preprocessing.

> **Why There Is Only One Real Rule Here**
> 
> Once the prefix sums are built, answering a query is a single subtraction, leaving nothing further to simplify beyond the one time sieve construction itself.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (factorize every integer per query) | O(t times range length times square root of the maximum value) | O(1) per query | Correct but entirely infeasible given the scale of the constraints. |
| Optimized (sieve plus prefix sums) | O(maximum value log log maximum value, plus t) | O(maximum value) | The expected answer, precomputing once and answering every query in constant time. |

---

## Key Takeaways

The core idea is that the maximum number of rounds equals the total prime factor count, with multiplicity, of the factorial ratio, which reduces to a sum over a contiguous range that a precomputed sieve and prefix sum array can answer instantly for every query.

### Common Mistakes

- Refactorizing every integer from scratch for each query instead of precomputing prime factor counts once upfront.
- Forgetting that dividing by a composite factor in one round wastes potential rounds compared to dividing by individual primes.
- Off by one errors in the prefix sum range, forgetting that the product spans from b plus 1 through a, not from b through a.
- Using a data type too small to hold the accumulated prime factor counts across the full range up to 5000000.

### Edge Cases

| Case | Detail |
|---|---|
| a equals b | The product range is empty, giving an answer of 0 rounds. |
| b equals 1 | The range effectively starts from 2, covering the entire factorial of a. |
| a and b both at their maximum allowed value of 5000000 | The precomputed sieve and prefix sums handle this instantly, having already covered the full range during preprocessing. |
| A very large number of queries, up to 1000000 | Each is answered in constant time thanks to the precomputed prefix sums, keeping the total time manageable. |

### Interview Tips

This problem rewards recognizing that maximizing the number of division rounds is equivalent to counting prime factors with multiplicity, and that heavy query loads over a fixed numeric range are a strong signal to precompute once with a sieve and prefix sums rather than repeating work per query. Explaining this precomputation strategy clearly demonstrates strong number theory and algorithmic efficiency instincts.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a could be as large as a billion instead of 5000000, think about how the sieve based precomputation would become infeasible, requiring a different per query factorization strategy instead.  
>   
> If they say can you reduce the memory usage of the sieve, think about using a smaller data type for the smallest prime factor array or computing prime factor counts without storing the full sieve.  
>   
> If they say what if the game instead wanted the minimum possible number of rounds, think about how choosing the largest possible divisor each time, ideally n itself, would immediately end the game in a single round whenever n exceeds 1.

### Interview Follow up Questions

- How would this approach need to change if a could be as large as a billion instead of 5000000?
- Can you reduce the memory footprint of the sieve while still answering queries efficiently?
- What would the answer be if the game instead sought the minimum possible number of rounds?
- How would you handle queries where a and b could also be very large themselves, beyond the given constraints?

### Pattern Connections

- Sieve based precomputation problems, where a smallest prime factor array enables fast factorization for every integer up to a fixed bound.
- Prefix sum range query problems, where precomputing cumulative values allows any range query to be answered through a single subtraction.
- Prime factor counting problems generally, where the total count with multiplicity has direct combinatorial meaning, such as the maximum number of division steps achievable.

> **Complexity Summary**
> 
> The optimized method runs in O(maximum value log log maximum value) time for preprocessing, plus O(1) per query, using O(maximum value) space for the sieve and prefix sums.

---

## Final Summary

- Pattern: prime factor counting via a smallest prime factor sieve combined with prefix sums for fast range queries.
- Core Idea: the maximum number of rounds equals the total prime factor count, with multiplicity, of the factorial ratio, computed as a range sum using a precomputed sieve and prefix sums.
- Time: O(maximum value log log maximum value) for preprocessing, O(1) per query.
- Space: O(maximum value) for the sieve and prefix sum arrays.
- Most Important Observation: dividing by individual prime factors, rather than composite factors, always maximizes the total number of rounds achievable.
- Interview Difficulty: hard, a classic combination of number theory insight and heavy query precomputation.
- One line memory trick: precompute prime factor counts with a sieve, prefix sum them, and answer every query with a single subtraction.

---

# Practice in the code editor

## Problem

Two soldiers are playing a game. At the beginning the first soldier chooses a positive integer n and gives it to the second soldier. Then the second soldier tries to make the maximum possible number of rounds.

Each round consists of choosing a positive integer x > 1 such that n is divisible by x, and replacing n with n / x. When n becomes equal to 1 there are no more valid moves, the game is over, and the score of the second soldier is equal to the number of rounds he performed.

To make the game more interesting, the first soldier chooses n of the form a! / b! for some positive integers a and b with a >= b. Here k! denotes the factorial of k, the product of all integers from 1 to k.

For every game, find the maximum possible score of the second soldier.

Notes:
- The value n itself is never given and can be astronomically large. Only a and b are given.
- When a = b, n = 1, no round can be made and the score is 0.
- There can be up to 10^6 games, so the answers must be produced efficiently.

Input format:
The first line contains a single integer t, the number of games. Each of the next t lines contains two integers a and b separated by a space, defining n = a! / b! for that game.

Output format:
For each game print one line with a single integer, the maximum score the second soldier can get.

## Examples

**Example 1**

```
Input:  t = 2, games = [[3,1],[6,3]]
Output: [2,5]
```

Game 1: n = 3! / 1! = 6. Dividing by 2 gives 3, then dividing by 3 gives 1, so 2 rounds. No sequence can be longer because 6 = 2 * 3 has only two prime factors. Game 2: n = 6! / 3! = 4 * 5 * 6 = 120 = 2 * 2 * 2 * 3 * 5. Dividing by 2, 2, 2, 3 and 5 one at a time gives 5 rounds.

## Constraints

- `1 <= t <= 10^6`
- `1 <= b <= a <= 5 * 10^6`

## Hints

<details><summary>Hint 1</summary>

The maximum rounds equals the total prime factor count, with multiplicity, of n.

</details>

<details><summary>Hint 2</summary>

n = a!/b! is the product of every integer from b+1 through a.

</details>

<details><summary>Hint 3</summary>

Precompute prime factor counts with a sieve, then use prefix sums for O(1) per query.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    vector<pair<int,int>> queries(t);
    for (auto &q : queries) scanf("%d %d", &q.first, &q.second);

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        int t = Integer.parseInt(br.readLine().trim());

        // Write your solution here.
    }
}

```

**python**

```python
import sys


def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    queries = []
    idx = 1
    for _ in range(t):
        a, b = int(data[idx]), int(data[idx+1])
        idx += 2
        queries.append((a, b))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).map(Number);
let idx = 0;
const t = data[idx++];
const queries = [];
for (let i = 0; i < t; i++) {
  const a = data[idx++], b = data[idx++];
  queries.push([a, b]);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
3 1
6 3
```

Expected output:

```
2
5
```

