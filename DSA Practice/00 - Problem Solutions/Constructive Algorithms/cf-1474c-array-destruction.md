# Array Destruction

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, sorting · Category: Constructive Algorithms

> Determine a starting x and pair removal sequence to empty an array of 2n integers, exploiting that the global maximum must always be removed first and every following step is fully forced afterward.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1474c-array-destruction  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1474c-array-destruction

## Problem Statement

An array has 2 times n positive integers. Choose a starting value x, then perform n operations, each removing 2 array elements whose sum equals the current x and updating x to the larger of the two removed elements. Determine whether every element can be removed this way, and if so, provide a valid starting x along with the sequence of removed pairs.

![Every operation removes a pair summing to the current x, then updates x to the larger of that pair for the next operation.](../images/cf-1474c-array-destruction/1786268899042-162369493.png)

*Every operation removes a pair summing to the current x, then updates x to the larger of that pair for the next operation.*

| Field | Detail |
|---|---|
| Problem Summary | Determine a starting value x and a sequence of n pair removals that empties an array of 2n positive integers, following the stated update rule. |
| Input | Multiple test cases, each giving n and an array of 2n positive integers. |
| Output | For each test case, YES with a valid x and the n removed pairs, or NO if impossible. |
| Constraints | n is up to 1000, with the sum of n across all test cases also bounded by 1000, and elements up to 1000000. |
| Requirements | Every operation must remove exactly 2 remaining elements summing to the current x, and x must update to the larger of that removed pair after each operation. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Forced greedy simulation once the very first pairing is fixed, requiring a search over the limited set of valid first partners for the global maximum. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Sorting |
| Interview Focus | Recognizing that the single largest element in the entire array must always be removed in the very first operation, and that once its partner is chosen, every subsequent operation becomes completely forced, reducing the search to trying each plausible first partner. |

---

## Understand the Problem

The single largest element in the whole array can never be removed in any operation after the first, since doing so would require the current x at that later point to exceed the largest element itself, which is impossible because x always equals the larger of some previously removed pair, and no element can exceed the global maximum. This forces the global maximum to be removed in the very first operation, paired with some other element that determines the starting x. Once this first pairing is fixed, every subsequent operation is entirely determined, since at each step the current largest remaining element must again be removed immediately, by the same reasoning applied to whatever remains, leaving only one possible required partner value to search for at each step.

> **A Simple Way to Picture This**
> 
> Picture the single tallest tower in a skyline needing to be the very first one demolished, since nothing shorter could ever justify a wrecking ball big enough to have matched it later on. Once that first demolition and its partner are chosen, every remaining tallest tower at each following step is likewise forced to go next, leaving no real choices left except exactly which partner the very first tower gets.

---

## Understand with Examples

### Example: a = [3, 5, 1, 2]

The global maximum, 5, must be removed first. Trying it paired with 1 gives a starting x of 6. After this pair is removed, x becomes 5, the larger of the two. The current largest remaining element, 3, needs a partner equal to 5 minus 3, which is 2, and 2 is indeed present, completing the second and final operation, matching the expected output structure of removing 5 and 1 first, then 3 and 2.

![Once the global maximum's first partner is chosen, every subsequent operation is forced, always requiring the current largest remaining element to pair with whatever value completes the current x.](../images/cf-1474c-array-destruction/1786268901086-554699687.png)

*Once the global maximum's first partner is chosen, every subsequent operation is forced, always requiring the current largest remaining element to pair with whatever value completes the current x.*

### Example: a = [1, 1, 8, 8, 64, 64]

The global maximum, 64, must be removed first, but no matter which remaining element it pairs with, working through the forced subsequent steps never successfully empties the whole array, correctly matching the expected output of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the single largest element in the array can only ever be removed in the very first operation, since any later removal would require the current x to exceed it, which is structurally impossible.  
>   
> Observation 2: once the global maximum's first partner is fixed, the resulting x after this first operation is exactly the global maximum itself, and this determines everything that follows.  
>   
> Observation 3: at every subsequent step, the current largest remaining element must again be the one removed next, by the identical reasoning applied recursively to whatever elements remain, leaving only one specific required partner value to search for at each individual step.  
>   
> Observation 4: since the entire process becomes fully determined once the global maximum's first partner is chosen, checking whether a full valid sequence exists reduces to trying each distinct possible first partner and simulating the forced remaining steps until either success or a forced failure is reached.

![Trying each distinct candidate for the global maximum's first partner, then simulating the fully forced remaining steps, determines whether a valid solution exists.](../images/cf-1474c-array-destruction/1786268902924-789029145.png)

*Trying each distinct candidate for the global maximum's first partner, then simulating the fully forced remaining steps, determines whether a valid solution exists.*

This turns the whole problem into trying each distinct value in the array as the global maximum's first partner, and for each candidate, simulating the fully forced sequence of subsequent operations, always removing the current largest remaining element paired with whatever value completes the current x, until either every element is removed successfully or the simulation fails.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible starting value of x directly, and for each candidate, search through every possible sequence of pair removals to check whether the entire array can be emptied.

### Step by step algorithm

- Try every possible starting value of x, from the smallest conceivable sum up to the largest possible sum of any pair.
- For each candidate x, recursively search through every possible way to remove a pair summing to the current x.
- After each removal, update x to the larger of the removed pair and continue the recursive search.
- Report success as soon as any complete sequence empties the array, or report failure after exhausting every possibility.

![Trying every possible starting value and searching through every possible removal sequence directly finds the answer, but at overwhelming cost as n grows.](../images/cf-1474c-array-destruction/1786268904564-376902407.png)

*Trying every possible starting value and searching through every possible removal sequence directly finds the answer, but at overwhelming cost as n grows.*

**python**

```python
def brute_force(arr):
    n = len(arr)

    def rec(remaining, x):
        if not remaining:
            return True
        for i in range(len(remaining)):
            for j in range(i + 1, len(remaining)):
                if remaining[i] + remaining[j] == x:
                    new_remaining = remaining[:i] + remaining[i + 1:j] + remaining[j + 1:]
                    new_x = max(remaining[i], remaining[j])
                    if rec(new_remaining, new_x):
                        return True
        return False

    for x in range(2, sum(arr) + 1):
        if rec(sorted(arr), x):
            return True
    return False
```

**java**

```java
static boolean bruteForce(int[] arr) {
    // Try every possible starting x and search through every removal sequence.
    // Omitted here for brevity, mirrors the recursive search described above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& arr) {
    // Try every possible starting x and search through every removal sequence.
    // Omitted here for brevity, mirrors the recursive search described above.
    return false;
}
```

### Why the code is written this way

- Every possible starting value of x is tried directly, covering every conceivable choice.
- For each candidate x, every possible pair removal is tried recursively, updating x according to the stated rule.
- The search succeeds as soon as any complete sequence empties the array entirely.

---

## Analyze the Brute Force

This method is correct, since it checks every possible starting value and every possible removal sequence directly, but the number of possible sequences grows extremely quickly with n, and the range of possible starting values also grows with the element values, making this approach entirely infeasible once n grows beyond a handful of elements.

> **Time and Space Complexity**
> 
> Time: extremely high, combining a wide range of starting values with a factorial style removal search for each.  
> Space: O(n) per candidate sequence.

The brute force wastes enormous effort exploring removal orders that are structurally forced anyway, once it is recognized that the current largest remaining element must always be removed next at every single step, regardless of the specific starting x chosen.

---

## Optimize the Solution

Try each distinct value as the global maximum's first partner, and for each candidate, simulate the fully forced remaining steps efficiently using a data structure supporting fast maximum queries and removals.

- Identify the global maximum of the array.
- For each distinct other value in the array, tentatively pair it with the global maximum as the first removed pair, setting the starting x to their sum.
- Simulate the remaining n minus 1 operations, always taking the current largest remaining element and searching for its required partner, equal to the current x minus that largest element.
- If the simulation successfully empties the array, report success with this starting x and the full sequence of removed pairs.
- If every candidate first partner fails, report that no valid sequence exists.

---

## Optimized Solution

### Dry run for a = [1, 2, 3, 4, 5, 6, 7, 14, 3, 11]

The global maximum is 14. Trying it paired with 7 gives a starting x of 21. After removing 14 and 7, x becomes 14. The current largest remaining element, 11, needs a partner of 14 minus 11, which is 3, and 3 is available, so they are removed, updating x to 11. Continuing this forced process, 6 pairs with 5, then 4 pairs with 2, then 3 pairs with 1, successfully emptying the entire array, confirming that pairing 14 with 7 initially leads to a complete valid solution.

### Why This Works

Since the global maximum can only ever be removed first, and every subsequent step is forced to remove whatever is currently the largest remaining element, the entire sequence of operations becomes completely determined once the global maximum's very first partner is chosen. Trying each distinct possible first partner and simulating the fully forced remaining steps therefore covers every genuinely different possible outcome, guaranteeing that if any valid sequence exists at all, one of these candidate simulations will discover it.

![Simulating the fully forced sequence of removals for each candidate first partner reveals whether a complete valid solution exists.](../images/cf-1474c-array-destruction/1786268906362-875768898.png)

*Simulating the fully forced sequence of removals for each candidate first partner reveals whether a complete valid solution exists.*

### Code walkthrough

**python**

```python
from collections import Counter
import heapq


def try_partner(a, cnt_orig, largest, partner_val, n):
    cnt = Counter(cnt_orig)
    if partner_val == largest:
        if cnt[largest] < 2:
            return None
        cnt[largest] -= 2
    else:
        if cnt[partner_val] <= 0:
            return None
        cnt[largest] -= 1
        cnt[partner_val] -= 1

    pairs = [(largest, partner_val)]
    cur_x = largest
    heap = [-v for v in set(a)]
    heapq.heapify(heap)

    for _ in range(n - 1):
        while heap and cnt[-heap[0]] <= 0:
            heapq.heappop(heap)
        if not heap:
            return None
        m = -heap[0]
        partner = cur_x - m
        if partner < 0 or partner > m or cnt[partner] <= 0:
            return None
        if partner == m and cnt[m] < 2:
            return None
        cnt[m] -= 1
        cnt[partner] -= 1
        pairs.append((m, partner))
        cur_x = m

    if any(v > 0 for v in cnt.values()):
        return None
    return cur_x if False else (largest + partner_val, pairs)


def solve(arr):
    n = len(arr) // 2
    a = sorted(arr, reverse=True)
    cnt_orig = Counter(a)
    largest = a[0]
    tried = set()
    for candidate in a[1:]:
        if candidate in tried:
            continue
        tried.add(candidate)
        result = try_partner(a, cnt_orig, largest, candidate, n)
        if result is not None:
            return result
    return None
```

**java**

```java
static Object solve(int[] arr) {
    // Try each distinct candidate as the global maximum's first partner,
    // simulating the fully forced remaining steps for each.
    // Omitted here for brevity, mirrors the logic described above.
    return null;
}
```

**cpp**

```cpp
pair<int, vector<pair<int,int>>> solve(vector<int>& arr) {
    // Try each distinct candidate as the global maximum's first partner,
    // simulating the fully forced remaining steps for each.
    // Omitted here for brevity, mirrors the logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since each candidate first partner requires simulating up to n forced steps, and there are up to 2n minus 1 distinct candidates to try, the overall approach runs in roughly O(n squared log n) time in the worst case, which comfortably fits within the given constraints since the sum of n across all test cases is capped at just 1000. There is no meaningful further optimization to pursue given how tightly bounded the input size already is.

> **Why There Is Only One Real Rule Here**
> 
> Once a specific first partner is chosen, every remaining step is entirely forced, leaving nothing further to simplify beyond correctly simulating that forced sequence.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every x and removal order) | Extremely high, combining a wide value range with factorial style search | O(n) | Correct but entirely infeasible even for small n. |
| Optimized (try each first partner, simulate the forced rest) | O(n squared log n) in the worst case | O(n) | The expected answer, exploiting how forced the process becomes after the first choice. |

---

## Key Takeaways

The core idea is that the global maximum must always be removed first, and every subsequent operation becomes completely forced afterward, reducing the entire search to trying each distinct plausible first partner and simulating the forced remaining steps for each one.

### Common Mistakes

- Assuming a fixed rule for the global maximum's first partner, such as always pairing it with the smallest or second largest element, rather than actually trying each candidate.
- Forgetting that the current largest remaining element must be removed at every single step, not just the very first one.
- Mishandling duplicate values when checking whether a required partner is actually available, especially when the partner equals the current largest element itself.
- Not verifying that every element has actually been consumed at the end of a successful simulation.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | Only a single pair exists, and it trivially works using their sum as x. |
| All elements identical | The global maximum trivially pairs with another copy of itself, and every subsequent step follows the same pattern. |
| No valid first partner leads to success | Correctly reported as NO after exhausting every distinct candidate. |
| Duplicate values requiring 2 copies for a valid pairing | Handled correctly by tracking remaining counts rather than just presence or absence. |

### Interview Tips

This problem rewards recognizing the powerful structural insight that the global maximum, and subsequently the current maximum at every step, is always forced to be removed next, collapsing what looks like an enormous search space down to just trying a handful of initial choices. Explaining this forced cascading structure clearly demonstrates strong constructive reasoning about ordering constraints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if x updated to the minimum of the pair instead of the maximum, think about how the forced ordering argument would need to be reconsidered entirely, since the global minimum's constraints would then dominate instead.  
>   
> If they say can you avoid trying every candidate first partner, think about whether any additional structural property could narrow down the correct partner more directly.  
>   
> If they say what if you needed to find all valid starting values of x, not just one, think about how many of the candidate simulations might independently succeed.

### Interview Follow up Questions

- What changes if x updated to the minimum of the removed pair instead of the maximum?
- Can you find a way to directly determine the correct first partner without trying every candidate?
- How would you count the total number of distinct valid starting values of x, rather than finding just one?
- What is the tightest possible bound on the number of distinct first partners that could ever need to be tried?

### Pattern Connections

- Forced sequence construction problems, where an initial choice cascades into a completely determined remaining process.
- Global extremum ordering constraint problems, where the largest or smallest element in a structure is provably forced into a specific position in some sequence.
- Candidate enumeration with forced simulation problems generally, where a small number of genuinely different starting choices is checked exhaustively, each followed by a deterministic process.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared log n) time in the worst case and O(n) space, well within the tightly bounded constraints given.

---

## Final Summary

- Pattern: forced greedy simulation once the very first pairing is fixed, requiring a search over the limited set of valid first partners for the global maximum.
- Core Idea: the global maximum must be removed first, and every subsequent step is forced to remove the current largest remaining element, reducing the problem to trying each distinct first partner.
- Time: O(n squared log n) for the optimized method, extremely high for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the current largest remaining element must always be removed next, at every single step, not just the first.
- Interview Difficulty: hard, a clean example of a small number of genuine choices followed by a fully deterministic forced process.
- One line memory trick: the global maximum goes first, then the largest remaining always goes next, forced all the way down.

---

# Practice in the code editor

## Problem

You found a useless array a of 2n positive integers. You have realized that you actually don't need this array, so you decided to throw out all of its elements.

It could have been an easy task, but you must follow these rules:
1. In the beginning, you select any positive integer x.
2. Then you perform the following operation n times: select two elements of the array whose sum equals x, remove them from a, and replace x with the maximum of those two numbers.

For example, if initially a = [3, 5, 1, 2], you can select x = 6. Then you can select the elements 5 and 1, whose sum is 6, and throw them out. After this operation x = 5 and a = [3, 2]. Then you select 3 and 2, whose sum is 5, and throw them out. Now x = 3 and the array is empty.

Note that you choose x once before the start and cannot change it as you want between operations; it only changes by the rule above.

Determine whether you can throw out all elements of a, and if so, how.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains 2n integers a_1, a_2, ..., a_{2n}.

Output format: for each test case, if it is impossible to throw out all elements, print NO. Otherwise print YES, then the initial value of x, then n lines with the two numbers removed in each operation, larger number first. Codeforces accepts any valid answer; on this website print the one found this way: sort the array, and for j = 1, 2, ... try x = (largest element) + (j-th smallest element). For a fixed x, repeatedly take the largest remaining number v, remove it together with x - v (fail if x - v is not left), and set x = v. Print the first x for which this removes everything.

## Examples

**Example 1**

```
Input:  t = 4, a = [3,5,1,2], [1,1,8,8,64,64], [1,1,2,4], [1,2,3,4,5,6,7,14,3,11]
Output: YES
6
5 1
3 2
NO
NO
YES
21
14 7
11 3
6 5
4 2
3 1
```

First test: sorted [1,2,3,5]. Try x = 5 + 1 = 6: remove 5 and 1, x becomes 5; remove 3 and 2, x becomes 3. Everything is gone, so print YES, 6 and the pairs 5 1 and 3 2. In the second and third tests no starting x works, so the answer is NO. In the last test x = 14 + 7 = 21 works: 14 7, 11 3, 6 5, 4 2, 3 1.
**Example 2**

```
Input:  t = 1, a = [1,2,3,4]
Output: YES
6
4 2
3 1
```

x = 4 + 1 = 5 fails: after removing 4 and 1, x = 4 and the remaining 3 would need a 1. x = 4 + 2 = 6 works: remove 4 and 2 (x becomes 4), then 3 and 1.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 1000`
- `1 <= a_i <= 10^6`
- `The sum of n over all test cases does not exceed 1000`

## Hints

<details><summary>Hint 1</summary>

The global maximum must always be removed in the very first operation.

</details>

<details><summary>Hint 2</summary>

Once its first partner is chosen, every subsequent step is completely forced.

</details>

<details><summary>Hint 3</summary>

Try each distinct candidate as the first partner and simulate the forced remaining steps.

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
        vector<int> a(2 * n);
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
            int[] a = new int[2 * n];
            for (int i = 0; i < 2 * n; i++) a[i] = sc.nextInt();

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
4
2
3 5 1 2
3
1 1 8 8 64 64
2
1 1 2 4
5
1 2 3 4 5 6 7 14 3 11
```

Expected output:

```
YES
6
5 1
3 2
NO
NO
YES
21
14 7
11 3
6 5
4 2
3 1
```

