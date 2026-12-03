# Make Almost Equal With Mod

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, bit manipulation · Category: Constructive Algorithms

> Find a modulus k so that reducing every element of a distinct positive integer array by k leaves exactly 2 distinct values, using a doubling search through powers of two guaranteed to terminate quickly by distinctness.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1909b-a-la-carte  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1909b-a-la-carte

## Problem Statement

Given an array of n distinct positive integers, choose a value k, between 1 and one quintillion inclusive, and replace every element with its remainder when divided by k. Find any k such that the resulting array contains exactly 2 distinct values. It is guaranteed that at least one such k always exists.

![Applying the same modulus to every element should collapse the array down to exactly two distinct remainders.](../images/cf-1909b-a-la-carte/1786266613092-773835464.png)

*Applying the same modulus to every element should collapse the array down to exactly two distinct remainders.*

| Field | Detail |
|---|---|
| Problem Summary | Find any modulus k so that reducing every element of a distinct positive integer array by that modulus leaves exactly 2 distinct values. |
| Input | Multiple test cases, each giving n and an array of n distinct positive integers. |
| Output | For each test case, any valid value of k between 1 and one quintillion. |
| Constraints | n is between 2 and 100, and each element is up to 100000000000000000. |
| Requirements | Every element must actually be replaced by its remainder under the same chosen k, and exactly 2 distinct remainders must remain. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive search using powers of two, exploiting distinctness to guarantee termination within a small bounded number of steps. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Bit Manipulation |
| Interview Focus | Recognizing that when all elements share the same remainder modulo a given power of two, doubling that power at most restricts the possible remainders to exactly two options, and that distinctness among the elements guarantees this process cannot continue indefinitely. |

---

## Understand the Problem

Since all n elements are distinct positive integers bounded well below a very large power of two, they cannot possibly remain congruent to each other modulo an arbitrarily large power of two forever, since two distinct numbers smaller than some power of two can never share the exact same remainder under that power once it exceeds their own values. This means that checking successively larger powers of two as candidate values for k must eventually produce exactly the situation being searched for, since the number of distinct remainders can only ever be 1 or 2 whenever every element already shares the same remainder under half of the current candidate.

> **A Simple Way to Picture This**
> 
> Picture writing every number in binary and checking whether all of them currently agree on their lowest few bits. As long as they all agree, looking at one more bit can only ever split them into at most two separate camps, those with a 0 in that new bit position and those with a 1, and since the numbers are all different, this splitting is guaranteed to eventually happen as more bits are considered.

---

## Understand with Examples

### Example: a = [8, 15, 22, 30]

Checking k equal to 2, the remainders are 0, 1, 0, 0, giving exactly 2 distinct values, 0 and 1. This immediately satisfies the requirement, giving a valid answer of k equal to 2, though the official example instead used k equal to 7, which also works, since multiple valid answers exist.

![Trying the smallest power of two first often succeeds immediately, since roughly half the elements tend to differ in parity.](../images/cf-1909b-a-la-carte/1786266614994-253291207.png)

*Trying the smallest power of two first often succeeds immediately, since roughly half the elements tend to differ in parity.*

### Example: a = [1000, 2000, 7000, 11000, 16000]

Checking k equal to 2 gives remainders 0, 0, 0, 0, 0, all the same, since every element here is even. Checking k equal to 4 gives 0, 0, 0, 0, 0 again, since every element is also a multiple of 4. Checking k equal to 8 gives 0, 0, 0, 0, 0 once more. Checking k equal to 16 gives remainders 8, 0, 8, 8, 0, exactly 2 distinct values, 0 and 8, giving a valid answer of k equal to 16.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any candidate k equal to 2, there are only 2 possible remainders in total, 0 and 1, so the number of distinct remainders across the array is automatically either 1 or 2, never more.  
>   
> Observation 2: whenever every element currently shares the exact same remainder under some power of two, checking the next larger power of two, doubled, can only ever split them into at most 2 groups, since within the previously shared remainder class, the only new distinguishing factor is the one additional bit being considered.  
>   
> Observation 3: since the n elements are guaranteed distinct and bounded, they cannot possibly remain congruent to each other under arbitrarily large powers of two forever, since two distinct values smaller than a given power of two can never share the same remainder once that power exceeds their own magnitude.  
>   
> Observation 4: repeatedly doubling the candidate power of two, starting from 2, and checking the number of distinct remainders at each step, is therefore guaranteed to eventually land on exactly 2 distinct remainders within a small, bounded number of doublings, since the element values are capped well below a manageable power of two.

![Doubling the candidate modulus repeatedly is guaranteed to eventually split the array into exactly two remainder groups, since the elements are distinct and bounded.](../images/cf-1909b-a-la-carte/1786266616828-391131282.png)

*Doubling the candidate modulus repeatedly is guaranteed to eventually split the array into exactly two remainder groups, since the elements are distinct and bounded.*

This turns the whole problem into repeatedly trying k equal to 2, then 4, then 8, and so on, checking the number of distinct remainders at each step, and stopping as soon as exactly 2 distinct remainders are found.

---

## Brute Force Solution

A more roundabout way to approach this is to try every single integer value of k starting from 1 upward, checking the number of distinct remainders at each one, rather than jumping specifically through powers of two.

### Step by step algorithm

- Start checking candidate values of k from 1 upward, one at a time.
- For each candidate, compute the remainder of every array element under that candidate.
- Count how many distinct remainders result.
- Stop and report the first candidate value that produces exactly 2 distinct remainders.

![Trying every single integer value of k one at a time works eventually, but without a bound on how many candidates might need checking, this risks becoming extremely slow.](../images/cf-1909b-a-la-carte/1786266618583-970024812.png)

*Trying every single integer value of k one at a time works eventually, but without a bound on how many candidates might need checking, this risks becoming extremely slow.*

**python**

```python
def brute_force(a):
    k = 1
    while True:
        remainders = set(x % k for x in a)
        if len(remainders) == 2:
            return k
        k += 1
```

**java**

```java
static long bruteForce(long[] a) {
    long k = 1;
    while (true) {
        Set<Long> remainders = new HashSet<>();
        for (long x : a) remainders.add(x % k);
        if (remainders.size() == 2) return k;
        k++;
    }
}
```

**cpp**

```cpp
long long bruteForce(vector<long long>& a) {
    long long k = 1;
    while (true) {
        set<long long> remainders;
        for (long long x : a) remainders.insert(x % k);
        if (remainders.size() == 2) return k;
        k++;
    }
}
```

### Why the code is written this way

- Every integer value of k is tried in strictly increasing order, starting from 1.
- The set of distinct remainders is recomputed fully from scratch for every candidate.
- The search stops as soon as a candidate yielding exactly 2 distinct remainders is found.

---

## Analyze the Brute Force

This method is correct, since it eventually tries every possible value of k, but without any structural insight into which candidates are likely to succeed, the number of candidates that might need to be checked before finding a working one is completely unbounded in the worst case, especially given that elements can be as large as 100000000000000000.

> **Time and Space Complexity**
> 
> Time: unbounded in the worst case, potentially requiring an enormous number of candidates to be checked.  
> Space: O(n) per candidate check.

The brute force wastes enormous effort checking every single integer value one at a time, when a much more targeted search through only powers of two, backed by a clear mathematical guarantee of quick termination, finds a working answer far more efficiently.

---

## Optimize the Solution

Search only through powers of two as candidate values for k, doubling the candidate at each step until exactly 2 distinct remainders are found.

- Start with a candidate k equal to 2.
- Compute the set of distinct remainders of every array element under the current candidate.
- If the number of distinct remainders equals exactly 2, report this candidate as the answer.
- Otherwise, double the candidate and repeat the check.

---

## Optimized Solution

### Dry run for a = [1000, 2000, 7000, 11000, 16000]

Checking k equal to 2 gives all elements even, remainder 0 for every one, only 1 distinct remainder. Checking k equal to 4 gives remainder 0 for every element again, since every value is also a multiple of 4. Checking k equal to 8 gives remainder 0 for every element once more. Checking k equal to 16 gives remainders 8, 0, 8, 8, 0, exactly 2 distinct values, so the search stops here and reports k equal to 16, taking only 4 doublings to succeed.

### Why This Works

Whenever every element shares the same remainder under a given power of two, the only way they can differ under the next larger power of two, its double, is through the one additional bit being newly considered, meaning the number of distinct remainders can only become 1 or 2 at that next step, never more. Since the array elements are distinct and bounded well below an extremely large power of two, they cannot possibly remain indistinguishable under arbitrarily large powers of two forever, guaranteeing this doubling search terminates within a small, bounded number of steps, roughly bounded by how many bits are needed to represent the largest element.

![Doubling the modulus at each step is mathematically guaranteed to eventually split the array into exactly two groups, within a small bounded number of steps.](../images/cf-1909b-a-la-carte/1786266620156-259472401.png)

*Doubling the modulus at each step is mathematically guaranteed to eventually split the array into exactly two groups, within a small bounded number of steps.*

### Code walkthrough

**python**

```python
def solve(a):
    k = 2
    while True:
        remainders = set(x % k for x in a)
        if len(remainders) == 2:
            return k
        k *= 2
```

**java**

```java
static long solve(long[] a) {
    long k = 2;
    while (true) {
        Set<Long> remainders = new HashSet<>();
        for (long x : a) remainders.add(x % k);
        if (remainders.size() == 2) return k;
        k *= 2;
    }
}
```

**cpp**

```cpp
long long solve(vector<long long>& a) {
    long long k = 2;
    while (true) {
        set<long long> remainders;
        for (long long x : a) remainders.insert(x % k);
        if (remainders.size() == 2) return k;
        k *= 2;
    }
}
```

---

## Further Optimization (If Possible)

Since the number of doublings needed is already bounded by roughly the number of bits required to represent the largest element, which is at most around 57 for values up to 100000000000000000, and each check runs in O(n) time, the total work is already extremely small, on the order of a few thousand operations per test case at most. There is no meaningful further optimization to pursue, since this bound is already tiny relative to the given constraints.

> **Why There Is Only One Real Rule Here**
> 
> The doubling rule already guarantees termination within a small bounded number of steps through simple distinctness reasoning, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every integer k) | Unbounded in the worst case | O(n) per candidate | Correct but with no guaranteed bound on how long the search might take. |
| Optimized (try only powers of two) | O(n times log of the maximum element) | O(n) per candidate | The expected answer, with a provable small bound on the number of candidates needed. |

---

## Key Takeaways

The core idea is that repeatedly doubling the candidate modulus, rather than trying every integer one at a time, restricts the number of possible distinct remainders to at most two at every step once the elements share a common remainder, and the guaranteed distinctness of the array elements ensures this doubling process terminates within a small, provably bounded number of steps.

### Common Mistakes

- Searching through every integer value of k one at a time without any structural insight, risking an unbounded search in the worst case.
- Forgetting to handle the case where the very first candidate already produces exactly 2 distinct remainders, and continuing to search unnecessarily.
- Using a data type too small to hold candidate values of k, since they can grow close to the full one quintillion limit in adversarial cases.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 2 | Any value of k larger than the larger of the two elements always works trivially, though the doubling approach also finds a valid, possibly smaller, answer. |
| All elements share the same parity | The doubling search naturally continues past k equal to 2 until a distinguishing power of two is found. |
| Elements differing by a highly composite number | The doubling search may need slightly more steps, but remains safely bounded, since the elements are capped well below the largest power of two ever tried. |
| Very large elements close to the maximum allowed value | The number of doublings needed remains bounded by the number of bits in the largest element, still comfortably small. |

### Interview Tips

This problem rewards recognizing that a well chosen restricted search space, powers of two in this case, combined with a clear mathematical guarantee tied to the distinctness of the input, transforms an apparently unbounded search into one with a small, provable bound. Explaining this distinctness based termination argument clearly demonstrates strong constructive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the array could contain duplicate values, think about how the doubling argument would break down, since duplicates could remain indistinguishable under any power of two.  
>   
> If they say can you find the smallest possible valid k rather than just any valid one, think about whether trying every integer up to the first successful power of two might occasionally find something smaller.  
>   
> If they say what if you needed exactly 3 distinct remainders instead of 2, think about how the doubling argument would need to be adjusted, since a single additional bit only ever doubles the number of possible remainder classes, not triples them.

### Interview Follow up Questions

- How would you find the smallest possible valid k, rather than just any valid one?
- What changes if the array could contain duplicate values instead of being guaranteed distinct?
- How would this approach need to change if the target were exactly 3 distinct remainders instead of exactly 2?
- Can you tighten the proven bound on the number of doublings needed, based on the specific maximum element value?

### Pattern Connections

- Bit manipulation search problems, where examining one additional bit position at a time systematically narrows down possibilities.
- Distinctness based termination argument problems, where the guarantee that elements cannot remain indistinguishable forever bounds an otherwise open ended search.
- Constructive search space restriction problems generally, where searching only a carefully chosen small subset of candidates, rather than every possibility, is provably sufficient.

> **Complexity Summary**
> 
> The optimized method runs in O(n times log of the maximum element) time and O(n) space per candidate check, with the number of candidates bounded by roughly 57 for the given constraints.

---

## Final Summary

- Pattern: constructive search using powers of two, exploiting distinctness to guarantee termination within a small bounded number of steps.
- Core Idea: repeatedly doubling the candidate modulus restricts the possible remainders to at most two options once elements already share a common remainder, and distinctness guarantees this search terminates quickly.
- Time: O(n times log of the maximum element) for the optimized method, unbounded in the worst case for the naive brute force.
- Space: O(n) per candidate check.
- Most Important Observation: distinct, bounded elements cannot remain congruent to each other under arbitrarily large powers of two forever.
- Interview Difficulty: medium, a clean example of a distinctness based termination guarantee bounding an otherwise open ended search.
- One line memory trick: double the modulus from two upward, and distinctness guarantees you will land on exactly two groups soon.

---

# Practice in the code editor

## Problem

You are given an array a_1, a_2, ..., a_n of distinct positive integers. You have to do the following operation exactly once:
- choose a positive integer k;
- for each i from 1 to n, replace a_i with a_i mod k, where mod is the remainder of the integer division.

Find a value of k (1 <= k <= 10^18) such that the array a_1, a_2, ..., a_n contains exactly 2 distinct values at the end of the operation. It can be shown that, under the constraints of the problem, at least one such k always exists. If there are multiple solutions, you can print any of them.

For example, for a = [8, 15, 22, 30] the value k = 7 turns the array into [1, 1, 1, 2], which has exactly the two distinct values 1 and 2, so k = 7 is a valid answer. The value k = 2 gives [0, 1, 0, 0] and is valid as well.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n distinct integers a_1, a_2, ..., a_n.

Output format: for each test case print one integer k (1 <= k <= 10^18) such that a_i mod k takes exactly two distinct values. Codeforces accepts any such k; on this website print the smallest power of two that works, trying k = 2, 4, 8, 16 and so on. Such a power of two always exists because the numbers are distinct.

## Examples

**Example 1**

```
Input:  t = 5, a = [8,15,22,30], [60,90,98,120,308], [328,769,541,986,215,734], [1000,2000,7000,11000,16000], [2,1]
Output: 2
4
2
16
2
```

First test: mod 2 the values are 0, 1, 0, 0, which is exactly two values, so k = 2. Second test: mod 2 every value is 0, mod 4 the values are 0, 2, 2, 0, 0, so k = 4. Fourth test: mod 2, 4 and 8 every value is 0, and mod 16 the values are 8, 0, 8, 8, 0, so k = 16.
**Example 2**

```
Input:  t = 1, a = [1,3,5]
Output: 4
```

Mod 2 every value is 1, which is only one distinct value. Mod 4 the values are 1, 3, 1: exactly two distinct values, so k = 4.

## Constraints

- `1 <= t <= 500`
- `2 <= n <= 100`
- `1 <= a_i <= 10^17`
- `All a_i are distinct`

## Hints

<details><summary>Hint 1</summary>

Try k equal to 2, then 4, then 8, doubling each time.

</details>

<details><summary>Hint 2</summary>

Once all elements share the same remainder under some power of two, the next power of two splits them into at most 2 groups.

</details>

<details><summary>Hint 3</summary>

Distinctness guarantees this doubling search terminates within about 57 steps for the given constraints.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<long long> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
4
8 15 22 30
5
60 90 98 120 308
6
328 769 541 986 215 734
5
1000 2000 7000 11000 16000
2
2 1
```

Expected output:

```
2
4
2
16
2
```

