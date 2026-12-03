# Modulo Sum

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: combinatorics, dynamic-programming, pigeonhole-principle · Category: CF combinatorics

> Deciding if a non-empty subsequence sums to a multiple of m, using the pigeonhole principle and bounded remainder tracking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-577b-modulo-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-577b-modulo-sum

## 1. Problem Statement

We are given a sequence of n numbers and a number m. We need to check whether it is possible to choose a non-empty subsequence, meaning any subset of the numbers keeping their relative order, so that the sum of the chosen numbers is divisible by m.

![We want to know if any non-empty subset of the array sums to a multiple of m.](../images/cf-577b-modulo-sum/1786228511134-854415211.png)

*We want to know if any non-empty subset of the array sums to a multiple of m.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether some non-empty subsequence of the array sums to a multiple of m. |
| Input | Two integers n and m, then a line with n integers. |
| Output | Print YES if such a subsequence exists, otherwise print NO. |
| Constraints | n is up to one million, m is between 2 and 1000, and each array value is up to one billion. |
| Requirements | A subsequence must be non-empty, meaning at least one element must be chosen. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pigeonhole principle combined with subset sum tracking over remainders. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Dynamic Programming, Pigeonhole Principle |
| Interview Focus | Recognizing that once n reaches or exceeds m, a valid subsequence is guaranteed to exist, which drastically limits the cases that actually need careful checking. |

---

## 3. Understand the Problem

If n is at least m, the answer is always YES, regardless of the actual values involved. This follows from the pigeonhole principle applied to prefix sums, since there are only m possible remainders when dividing by m, having at least m prefix sums guarantees either one of them is already a multiple of m, or two of them share the same remainder, and the difference between those two prefix sums then forms a subsequence summing to a multiple of m. This means the only case that actually requires real work is when n is strictly less than m, which keeps the problem size small enough for a direct subset sum style approach tracking reachable remainders.

> **A Simple Way to Picture This**
> 
> Picture dropping pigeons, one for every partial sum you build up as you add numbers one at a time, into m labeled boxes based on their remainder when divided by m. Once you have more pigeons than boxes, two pigeons must share a box, and the numbers added between those two matching partial sums always sum to an exact multiple of m.

---

## 4. Understand with Examples

### Example: n = 6, m = 6, all values equal to 5

Since n equals m here, the pigeonhole guarantee applies immediately, and the answer is YES without needing to examine the actual values at all. In this specific case, taking the entire sequence of 6 values, each 5, gives a sum of 30, which is indeed divisible by 6, confirming the guarantee.

![Once n reaches m, the answer is always YES, guaranteed by the pigeonhole principle on prefix sum remainders.](../images/cf-577b-modulo-sum/1786228537687-884641031.png)

*Once n reaches m, the answer is always YES, guaranteed by the pigeonhole principle on prefix sum remainders.*

### Example: n = 1, m = 6, value 5

Since n is strictly less than m here, the pigeonhole shortcut does not apply, and we must check directly. The only non-empty subsequence possible is the single value 5, which is not divisible by 6, so the answer is NO.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: If n is at least m, the pigeonhole principle applied to prefix sum remainders guarantees a valid subsequence always exists, answering the question immediately.  
>   
> Observation 2: When n is strictly less than m, the problem size is bounded by m, which is small enough to track every reachable remainder using a subset sum style approach.  
>   
> Observation 3: Processing values one at a time, we can track which remainders are currently reachable using some subset of the values processed so far, updating this set as each new value is considered.  
>   
> Observation 4: If remainder 0 ever becomes reachable, whether immediately from a single value or after combining several, the answer is YES.

![The pigeonhole shortcut handles the large n case instantly, while a bounded subset sum tracks reachable remainders for the small n case.](../images/cf-577b-modulo-sum/1786228542808-862356642.png)

*The pigeonhole shortcut handles the large n case instantly, while a bounded subset sum tracks reachable remainders for the small n case.*

This means the whole problem splits into two clean cases, an instant answer when n is large enough, and a bounded tracking process otherwise.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible non-empty subset of the array directly, computing its sum and checking divisibility by m for each one.

### Step by step algorithm

- Generate every possible non-empty subset of the array using a bitmask representing which elements are included.
- Compute the sum of each subset.
- Check whether this sum is divisible by m.
- Report YES as soon as any subset satisfies the condition, otherwise report NO after checking every subset.

![Trying every possible subset directly grows exponentially and is far too slow for large n.](../images/cf-577b-modulo-sum/1786228545429-691364866.png)

*Trying every possible subset directly grows exponentially and is far too slow for large n.*

**python**

```python
def solve_small(n, m, a):
    for mask in range(1, 1 << n):
        total = 0
        for i in range(n):
            if (mask >> i) & 1:
                total += a[i]
        if total % m == 0:
            return "YES"
    return "NO"


def main():
    n, m = map(int, input().split())
    a = list(map(int, input().split()))
    print(solve_small(n, m, a))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every non-empty subsequence directly is only shown
// conceptually here, since it does not scale to n up to one million.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every non-empty subset of the
        // array and check whether its sum is divisible by m.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every non-empty subsequence directly is only shown
// conceptually here, since it does not scale to n up to one million.
int main() {
    // A real brute force would try every non-empty subset of the
    // array and check whether its sum is divisible by m.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subset directly matches the problem's definition exactly, making correctness easy to verify on tiny inputs.
- The number of subsets doubles with every additional element, making this approach infeasible very quickly.
- This cannot handle n anywhere close to one million, since the number of subsets would be astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible non-empty subset and checks the divisibility condition directly.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n), since every subset requires summing its elements.  
> Space: O(1) extra, beyond a running sum.

With n up to one million, this exponential approach is completely impractical, since the number of subsets vastly exceeds any feasible computation.

---

## 8. Optimize the Solution

Instead of examining subsets directly, we first check whether n is at least m, which guarantees an immediate YES answer. Otherwise, since n is now bounded by m, we track which remainders are reachable using a subset of the values processed so far, updating this set one value at a time.

- Check whether n is at least m, and if so, immediately answer YES using the pigeonhole guarantee.
- Otherwise, maintain a set of remainders that are currently reachable using some non-empty subset of the values processed so far.
- For each new value, compute its own remainder, and also combine it with every currently reachable remainder to discover newly reachable remainders.
- If remainder 0 ever becomes reachable at any point, answer YES, otherwise answer NO after processing every value.

---

## 9. Optimized Solution

### Dry run for n = 4, m = 6, values 3, 1, 1, 3

Since n is less than m, we track reachable remainders directly. Processing the first value 3 makes remainder 3 reachable. Processing the second value 1 makes remainder 1 reachable directly, and combining it with the already reachable remainder 3 makes remainder 4 reachable too. Continuing this way, by the time all four values have been processed, remainder 0 becomes reachable, specifically from the subsequence formed by the two values of 3, confirming the answer YES.

### Why This Works

The pigeonhole shortcut is a proven guarantee whenever n is at least m, so no further checking is needed in that case. When n is smaller, tracking every reachable remainder as values are processed one at a time correctly captures every possible non-empty subset sum's remainder, without ever needing to enumerate the subsets themselves, since combining a new value with every previously reachable remainder covers every way that value could extend an existing partial subset.

![The pigeonhole shortcut handles large n instantly, while remainder tracking handles small n directly and efficiently.](../images/cf-577b-modulo-sum/1786228547736-480489443.png)

*The pigeonhole shortcut handles large n instantly, while remainder tracking handles small n directly and efficiently.*

### Code walkthrough

**python**

```python
def main():
    n, m = map(int, input().split())
    a = list(map(int, input().split()))

    if n >= m:
        # by pigeonhole on prefix sums, a valid subsequence is guaranteed
        print("YES")
        return

    reachable = [False] * m
    for v in a:
        r = v % m
        if r == 0:
            print("YES")
            return

        new_reachable = reachable[:]
        new_reachable[r] = True
        for prev in range(m):
            if reachable[prev]:
                new_reachable[(prev + r) % m] = True
        reachable = new_reachable

        if reachable[0]:
            print("YES")
            return

    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int m = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        if (n >= m) {
            System.out.println("YES");
            return;
        }

        boolean[] reachable = new boolean[m];
        for (int v : a) {
            int r = v % m;
            if (r == 0) {
                System.out.println("YES");
                return;
            }

            boolean[] newReachable = reachable.clone();
            newReachable[r] = true;
            for (int prev = 0; prev < m; prev++) {
                if (reachable[prev]) newReachable[(prev + r) % m] = true;
            }
            reachable = newReachable;

            if (reachable[0]) {
                System.out.println("YES");
                return;
            }
        }

        System.out.println("NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

    if (n >= m) {
        cout << "YES\n";
        return 0;
    }

    vector<bool> reachable(m, false);
    for (int v : a) {
        int r = v % m;
        if (r == 0) {
            cout << "YES\n";
            return 0;
        }

        vector<bool> newReachable = reachable;
        newReachable[r] = true;
        for (int prev = 0; prev < m; prev++) {
            if (reachable[prev]) newReachable[(prev + r) % m] = true;
        }
        reachable = newReachable;

        if (reachable[0]) {
            cout << "YES\n";
            return 0;
        }
    }

    cout << "NO\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already uses the pigeonhole shortcut to avoid any real computation whenever n is large, and bounds the remaining work by m whenever n is small, which is already close to the minimum necessary work for the harder case. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Since the pigeonhole principle already guarantees an instant answer once n reaches m, the only remaining work is bounded by m itself, and the remainder tracking approach already handles this in the most direct way possible.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every subset directly) | O(2 to the power n times n) | O(1) extra | Completely infeasible for n up to one million. |
| Optimized (pigeonhole shortcut plus bounded remainder tracking) | O(m squared) in the worst case | O(m) | The expected answer, using the pigeonhole principle to avoid unnecessary work entirely. |

---

## 12. Key Takeaways

The core idea is recognizing that the pigeonhole principle guarantees an instant answer once n reaches m, which bounds the remaining work needed for smaller n to a manageable subset sum tracking process.

### Common Mistakes

- Forgetting the pigeonhole shortcut entirely and attempting a subset sum approach even when n is very large, which would be far too slow.
- Not checking for remainder 0 immediately when a single value's own remainder happens to already be 0.
- Updating the reachable remainder set incorrectly, overwriting it in place while still reading from it during the same update step.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n is exactly equal to m | The pigeonhole guarantee still applies, so the answer is always YES. |
| A single value is itself already divisible by m | The answer is immediately YES, without needing to consider any other values. |
| n is much smaller than m | The remainder tracking process handles this directly, bounded comfortably by m. |
| Every value shares the same remainder | The reachable remainder set still grows correctly as values combine, potentially reaching 0 after enough combinations. |

### Interview Tips

This problem rewards recognizing the pigeonhole principle as a powerful shortcut before attempting any direct computation. Explaining clearly why n reaching m guarantees a valid subsequence, using prefix sum remainders, shows strong mathematical intuition before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every subset, think about whether a large enough n alone might already guarantee the answer, regardless of the actual values.  
> If they say why does the pigeonhole principle apply here, think about how many distinct remainders are possible, and how many prefix sums you actually have once n reaches that count.  
> If they say what if n were always guaranteed to be small, think about how the remainder tracking approach alone would already be sufficient without the shortcut.

### Interview Follow up Questions

- How would you find the actual subsequence itself, not just answer yes or no?
- How would the solution change if you needed the sum to be divisible by m with a specific non-zero remainder instead?
- Can you prove rigorously why n reaching m always guarantees a valid subsequence exists?

### Pattern Connections

- Any problem where the pigeonhole principle applied to remainders guarantees a solution exists once a certain size threshold is reached.
- Subset sum and reachability problems in general, where tracking which sums or remainders are achievable replaces enumerating subsets directly.
- Prefix sum based divisibility problems, where two equal prefix sum remainders always reveal a subarray with the desired divisibility property.

> **Complexity Summary**
> 
> The optimized method runs in O(m squared) time in the worst case and O(m) space, only when n is smaller than m, otherwise answering instantly.

---

## 13. Final Summary

- Pattern: pigeonhole principle combined with bounded subset sum remainder tracking.
- Core Idea: once n reaches m, a valid subsequence is guaranteed by the pigeonhole principle, otherwise track reachable remainders directly since the problem size is bounded by m.
- Time: O(m squared) worst case for the optimized method. O(2 to the power n times n) for the brute force method.
- Space: O(m) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: n reaching m guarantees a solution exists, regardless of the actual values, through the pigeonhole principle on prefix sum remainders.
- Interview Difficulty: intermediate, a strong example of using pigeonhole reasoning to bound an otherwise expensive search.
- One line memory trick: n at least m always wins, otherwise track reachable remainders and watch for zero.

---

# Practice in the code editor

## Problem

You are given a sequence of numbers a_1, a_2, ..., a_n, and a number m.

Check if it is possible to choose a non-empty subsequence a_i1, a_i2, ..., a_ik such that the sum of the numbers in this subsequence is divisible by m.

A subsequence is obtained by keeping some of the elements in their original order and deleting the rest. Its elements do not have to be adjacent, but at least one element must be kept. A sum equal to 0 counts as divisible by m, so a single element equal to 0 is already enough.

Input format:
The first line contains two integers n and m separated by a space: the size of the sequence and the number the sum should be divisible by. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print YES if there exists a non-empty subsequence whose sum is divisible by m, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 3, m = 5, a = [1,2,3]
Output: YES
```

Choose the subsequence [2, 3]. Its sum is 5, which is divisible by 5.
**Example 2**

```
Input:  n = 1, m = 6, a = [5]
Output: NO
```

The only non-empty subsequence is [5], and 5 is not divisible by 6.
**Example 3**

```
Input:  n = 6, m = 6, a = [5,5,5,5,5,5]
Output: YES
```

Taking all six numbers gives the sum 30, which is divisible by 6.

## Constraints

- `1 <= n <= 10^6`
- `2 <= m <= 10^3`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

If n is at least m, the pigeonhole principle on prefix sum remainders guarantees a valid subsequence always exists.

</details>

<details><summary>Hint 2</summary>

Otherwise, n is bounded by m, so track which remainders mod m are reachable using some subset of values processed so far.

</details>

<details><summary>Hint 3</summary>

If remainder 0 ever becomes reachable, the answer is YES.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;

    // Write your solution here.
    // If n >= m, answer YES. Otherwise track reachable remainders mod m.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int m = sc.nextInt();

        // Write your solution here.
        // If n >= m, answer YES. Otherwise track reachable remainders mod m.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())

    # Write your solution here.
    # If n >= m, answer YES. Otherwise track reachable remainders mod m.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const [n, m] = lines[0].trim().split(' ').map(Number);

// Write your solution here.
// If n >= m, answer YES. Otherwise track reachable remainders mod m.

```

## Sample test cases

**Test 1**

Input:

```
3 5
1 2 3
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1 6
5
```

Expected output:

```
NO
```
**Test 3**

Input:

```
4 6
3 1 1 3
```

Expected output:

```
YES
```
**Test 4**

Input:

```
6 6
5 5 5 5 5 5
```

Expected output:

```
YES
```

