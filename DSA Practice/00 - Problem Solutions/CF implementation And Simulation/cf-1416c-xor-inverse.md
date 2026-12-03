# XOR Inverse

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: bit-manipulation, divide-and-conquer, greedy · Category: CF implementation And Simulation

> Choosing an XOR value to minimize array inversions, using a bit by bit greedy decision over grouped elements.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1416c-xor-inverse  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1416c-xor-inverse

## 1. Problem Statement

We are given an array a of n non-negative integers. We must choose a non-negative integer x and build a new array b, where every element of b is the corresponding element of a XORed with x. An inversion is a pair of positions i and j, with i before j, where b at position i is greater than b at position j. We must choose x to minimize the number of inversions in b, and among every x achieving that minimum, output the smallest one, along with the minimum inversion count itself.

![XORing the whole array with one chosen value x can rearrange which elements end up bigger or smaller than each other.](../images/cf-1416c-xor-inverse/1786228577879-131481715.png)

*XORing the whole array with one chosen value x can rearrange which elements end up bigger or smaller than each other.*

| Field | Detail |
|---|---|
| Problem Summary | Choose x to minimize the number of inversions in the array obtained by XORing every element with x, and report both the minimum inversions and the smallest such x. |
| Input | An integer n, then a line with n integers, the array a. |
| Output | Two integers, the minimum possible number of inversions, and the smallest x that achieves it. |
| Constraints | n is up to 300000, and each array value is between 0 and one billion. |
| Requirements | Every element of a is XORed with the same single value x. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bit by bit greedy decision using a binary trie style grouping. |
| Difficulty | Advanced |
| Tags | Bit Manipulation, Divide and Conquer, Greedy |
| Interview Focus | Recognizing that comparing two numbers only depends on their highest differing bit, and that this lets inversions be counted and minimized one bit position at a time. |

---

## 3. Understand the Problem

Whether one number is greater than another depends entirely on their highest bit where they differ, every lower bit is irrelevant to that specific comparison. Flipping a particular bit of x flips that same bit in every array element at once, which can flip the outcome of every comparison whose highest differing bit is exactly that position, while leaving comparisons decided by a higher bit completely untouched. This means we can decide x one bit at a time, starting from the highest bit, always making the single best choice for the pairs that are decided at that bit, without ever needing to revisit a higher bit decision again.

> **A Simple Way to Picture This**
> 
> Picture organizing the array into folders based on their bits, starting from the most significant one. At each level, some pairs of elements are being compared for the very first time, because their folders finally split apart at this specific bit. Deciding whether to flip that bit settles exactly those pairs, once and for all, and never affects any pair that was already settled by a higher bit.

---

## 4. Understand with Examples

### Example: 0 1 3 2

Choosing x equal to 0 leaves the array unchanged. The only inversion is between the values 3 and 2, since 3 comes before 2 and 3 is greater. No choice of x can bring the inversion count below 1 here, so x equal to 0 is optimal, and it is also the smallest possible x achieving that minimum.

![Leaving the array unchanged already achieves the minimum possible number of inversions in this case.](../images/cf-1416c-xor-inverse/1786228579992-856295054.png)

*Leaving the array unchanged already achieves the minimum possible number of inversions in this case.*

### Example: how bit level decisions combine

At the highest bit that actually differs among the array values, the elements naturally split into a group with that bit unset and a group with that bit set. Whether to flip this bit is decided once, by comparing how many cross pairs favor flipping against how many favor not flipping, counted across the whole array at once. Each resulting group is then handled the same way at the next lower bit, independently of the other group, but always using the same shared value of x.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Two numbers are compared entirely by their highest differing bit, so a fixed bit of x only ever affects pairs whose comparison is decided at that exact bit.  
>   
> Observation 2: Grouping elements by their shared higher bits identifies exactly which pairs get decided at the current bit, since those pairs are precisely the ones split between the zero side and the one side of the current groups.  
>   
> Observation 3: Since x is a single fixed number, the decision to flip a given bit must be made once for the entire array, not separately for each group, even though multiple groups might exist at that point.  
>   
> Observation 4: Summing the relevant pair counts across every current group before deciding whether to flip ensures the single shared decision for that bit is truly optimal for the whole array.

![Flipping a bit only swaps the order of pairs that first differ at that exact bit, so each bit can be decided independently of the others.](../images/cf-1416c-xor-inverse/1786228582010-141186308.png)

*Flipping a bit only swaps the order of pairs that first differ at that exact bit, so each bit can be decided independently of the others.*

![Groups split further at every bit level, but the flip decision for each bit is always made once, across every group that exists at that level.](../images/cf-1416c-xor-inverse/1786228583776-50899370.png)

*Groups split further at every bit level, but the flip decision for each bit is always made once, across every group that exists at that level.*

This means the whole problem reduces to processing bits from highest to lowest, making one combined decision per bit across all currently active groups.

---

## 6. Brute Force Solution

A much slower way to think about this is to simply try every possible value of x, build the resulting array each time, and count its inversions directly with a nested loop.

### Step by step algorithm

- For every candidate value of x within some range, build the array b by XORing every element with x.
- Count the inversions in b using a nested loop comparing every pair of positions.
- Keep track of the candidate x that produces the fewest inversions.
- Report the best inversion count and the corresponding x.

![Testing every possible value of x directly is far too slow once values can reach into the hundreds of millions.](../images/cf-1416c-xor-inverse/1786228585907-139957302.png)

*Testing every possible value of x directly is far too slow once values can reach into the hundreds of millions.*

**python**

```python
def count_inversions(b):
    n = len(b)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            if b[i] > b[j]:
                count += 1
    return count


def solve_small(a, limit):
    best_inv = None
    best_x = None
    for x in range(limit):
        b = [v ^ x for v in a]
        inv = count_inversions(b)
        if best_inv is None or inv < best_inv:
            best_inv = inv
            best_x = x
    return best_inv, best_x


def main():
    n = int(input())
    a = list(map(int, input().split()))
    # only checking small values of x, not feasible for the real limits
    limit = 1 << 20
    inv, x = solve_small(a, limit)
    print(inv, x)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible value of x directly is only shown conceptually
// here, since values can reach up to about one billion.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every candidate x, build the XORed
        // array, and count inversions with a nested loop each time. See
        // the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible value of x directly is only shown conceptually
// here, since values can reach up to about one billion.
int main() {
    // A real brute force would try every candidate x, build the XORed
    // array, and count inversions with a nested loop each time. See
    // the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every candidate x directly matches the definition of the problem, making correctness easy to verify.
- Counting inversions with a nested loop for every candidate repeats an enormous amount of work.
- With x potentially needing to range up to around one billion and n up to 300000, this approach is completely infeasible.

---

## 7. Analyze the Brute Force

This method is correct on very small inputs, since it genuinely tries every candidate and counts inversions exactly.

> **Time and Space Complexity**
> 
> Time: O(the range of possible x values times n squared), since every candidate requires a full nested loop inversion count.  
> Space: O(n), to store the XORed array for each candidate.

This is wildly impractical given the actual constraints, since both the number of candidates and the cost of counting inversions for each one are far too large.

---

## 8. Optimize the Solution

Instead of testing whole values of x, we decide one bit of x at a time, starting from the highest bit that could matter. At each bit, every currently active group of elements, sharing all higher bits already decided, is split into a zero side and a one side. Summing the relevant crossing pair counts across every group gives a single, shared best choice for that bit.

- Start with one group containing the entire array.
- At each bit from highest to lowest, split every current group into its zero side and one side for that bit, counting crossing pairs in both possible orders.
- Sum these counts across every group, then choose whether to flip this bit for the whole array based on which total is smaller.
- Replace the current groups with all the resulting zero and one sides, and continue to the next lower bit.

---

## 9. Optimized Solution

### Dry run for 0 1 3 2

At the highest relevant bit, the array splits into elements 0 and 1 on one side, and elements 3 and 2 on the other, with zero crossing pairs in the direction that favors flipping, so the bit is left unflipped. At the next bit, summing across the resulting smaller groups gives equal counts in both directions, so the tie is broken by not flipping, keeping x as small as possible. This leaves x equal to 0 and a total of 1 inversion, matching the expected output.

### Why This Works

Since a fixed bit of x only affects pairs whose comparison is decided at that exact bit, and every such pair is captured exactly once by the current grouping, summing crossing pair counts across every active group before deciding gives the true best choice for that bit, consistent with a single shared value of x across the whole array. Processing bits from highest to lowest ensures higher bit decisions, which affect more significant comparisons, are always locked in before lower bits are considered.

![Deciding each bit once, using totals summed across every active group, correctly respects that x is one single shared value.](../images/cf-1416c-xor-inverse/1786228587882-128928131.png)

*Deciding each bit once, using totals summed across every active group, correctly respects that x is one single shared value.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    n = int(data[0])
    a = list(map(int, data[1:1 + n]))

    groups = [a]
    total_inversions = 0
    x = 0

    for bit in range(29, -1, -1):
        total_cnt01 = 0  # count of "1 before 0" pairs at this bit, across every group
        total_cnt10 = 0  # count of "0 before 1" pairs at this bit, across every group
        new_groups = []

        for g in groups:
            if len(g) <= 1:
                if g:
                    new_groups.append(g)
                continue

            zeros = []
            ones = []
            zeros_seen = 0
            ones_seen = 0
            cnt01 = 0
            cnt10 = 0
            for v in g:
                if (v >> bit) & 1:
                    cnt10 += zeros_seen
                    ones_seen += 1
                    ones.append(v)
                else:
                    cnt01 += ones_seen
                    zeros_seen += 1
                    zeros.append(v)

            total_cnt01 += cnt01
            total_cnt10 += cnt10
            if zeros:
                new_groups.append(zeros)
            if ones:
                new_groups.append(ones)

        flip = total_cnt10 < total_cnt01
        total_inversions += total_cnt10 if flip else total_cnt01
        if flip:
            x |= (1 << bit)

        groups = new_groups

    print(total_inversions, x)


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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        List<List<Integer>> groups = new ArrayList<>();
        List<Integer> whole = new ArrayList<>();
        for (int v : a) whole.add(v);
        groups.add(whole);

        long totalInversions = 0;
        int x = 0;

        for (int bit = 29; bit >= 0; bit--) {
            long totalCnt01 = 0, totalCnt10 = 0;
            List<List<Integer>> newGroups = new ArrayList<>();

            for (List<Integer> g : groups) {
                if (g.size() <= 1) {
                    if (!g.isEmpty()) newGroups.add(g);
                    continue;
                }
                List<Integer> zeros = new ArrayList<>();
                List<Integer> ones = new ArrayList<>();
                long zerosSeen = 0, onesSeen = 0, cnt01 = 0, cnt10 = 0;
                for (int v : g) {
                    if (((v >> bit) & 1) == 1) {
                        cnt10 += zerosSeen;
                        onesSeen++;
                        ones.add(v);
                    } else {
                        cnt01 += onesSeen;
                        zerosSeen++;
                        zeros.add(v);
                    }
                }
                totalCnt01 += cnt01;
                totalCnt10 += cnt10;
                if (!zeros.isEmpty()) newGroups.add(zeros);
                if (!ones.isEmpty()) newGroups.add(ones);
            }

            boolean flip = totalCnt10 < totalCnt01;
            totalInversions += flip ? totalCnt10 : totalCnt01;
            if (flip) x |= (1 << bit);

            groups = newGroups;
        }

        System.out.println(totalInversions + " " + x);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

    vector<vector<int>> groups = {a};
    long long totalInversions = 0;
    int x = 0;

    for (int bit = 29; bit >= 0; bit--) {
        long long totalCnt01 = 0, totalCnt10 = 0;
        vector<vector<int>> newGroups;

        for (auto &g : groups) {
            if (g.size() <= 1) {
                if (!g.empty()) newGroups.push_back(g);
                continue;
            }
            vector<int> zeros, ones;
            long long zerosSeen = 0, onesSeen = 0, cnt01 = 0, cnt10 = 0;
            for (int v : g) {
                if ((v >> bit) & 1) {
                    cnt10 += zerosSeen;
                    onesSeen++;
                    ones.push_back(v);
                } else {
                    cnt01 += onesSeen;
                    zerosSeen++;
                    zeros.push_back(v);
                }
            }
            totalCnt01 += cnt01;
            totalCnt10 += cnt10;
            if (!zeros.empty()) newGroups.push_back(zeros);
            if (!ones.empty()) newGroups.push_back(ones);
        }

        bool flip = totalCnt10 < totalCnt01;
        totalInversions += flip ? totalCnt10 : totalCnt01;
        if (flip) x |= (1 << bit);

        groups = newGroups;
    }

    cout << totalInversions << " " << x << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes every element a constant number of times per bit, across about 30 bits total, which is already close to the minimum work needed to examine every element's full binary representation. There is no meaningful algorithmic work left to remove, since every bit of every element genuinely needs to be considered at least once.

> **Why There Is Nothing Left to Improve**
> 
> Since inversions can be decided by any of the roughly 30 bit positions in the values involved, every bit must be examined at least once, and the current approach already does exactly that, with no repeated work across bits.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (test every value of x) | O(range of x times n squared) | O(n) | Completely infeasible given how large both x and n can be. |
| Optimized (bit by bit grouped decisions) | O(n times the number of bits) | O(n) | The expected answer, deciding each bit once using totals summed across all active groups. |

---

## 12. Key Takeaways

The core idea is that comparisons are entirely decided by the highest differing bit, which allows the choice of x to be broken into a sequence of independent, single shared decisions, one per bit position.

### Common Mistakes

- Deciding each group's preferred bit value independently, instead of summing crossing pair counts across every active group before making one shared decision, which produces a value of x that is not actually consistent across the whole array.
- Forgetting to break ties toward not flipping a bit, which is necessary to guarantee the smallest possible x among all optimal choices.
- Not handling bits high enough to cover the full range of possible array values, missing some inversions entirely.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | A single element can never form an inversion, so the answer is always 0 inversions with x equal to 0. |
| The array is already sorted | x equal to 0 already achieves 0 inversions, which is optimal. |
| The array is in strictly decreasing order | Flipping every relevant bit may still not eliminate every inversion, since XOR cannot fully reverse an arbitrary ordering. |
| Every element of the array is identical | No pair can ever be an inversion, regardless of x, so the answer is always 0 inversions with x equal to 0. |

### Interview Tips

This problem strongly rewards understanding that XOR based comparisons decompose cleanly by bit position. Explaining clearly why the decision for a given bit must be made once across the entire array, not separately per group, shows a careful, correct understanding of what it means for x to be a single global value.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid trying every value of x, think about how comparisons are decided entirely by the highest differing bit.  
> If they say what if two different parts of the array wanted to flip the same bit differently, think about why the decision has to be made once, using totals summed across the whole array.  
> If they say how do you guarantee the smallest x among optimal choices, think about how ties should always be broken toward leaving a bit unflipped.

### Interview Follow up Questions

- How would you find the actual optimal array itself, not just the inversion count and x?
- How would the solution change if you needed the maximum number of inversions instead of the minimum?
- Can you adapt this approach to answer queries about the minimum inversions achievable for a specific subrange of the array?

### Pattern Connections

- Any problem where XOR based comparisons need to be reasoned about bit by bit, since XOR interacts cleanly with binary representations.
- Binary trie style problems, where grouping values by shared prefixes reveals exactly which comparisons are decided at each level.
- Greedy bit decision problems, where choosing the most significant bit first and locking it in is provably optimal before moving to lower bits.

> **Complexity Summary**
> 
> The optimized method runs in O(n times the number of bits) time and O(n) space, processing every element a constant number of times per bit position.

---

## 13. Final Summary

- Pattern: bit by bit greedy decision using grouped, trie-like structure over the array.
- Core Idea: comparisons depend entirely on the highest differing bit, so each bit of x can be decided once, using totals summed across every currently active group.
- Time: O(n times the number of bits) for the optimized method. O(range of x times n squared) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: since x is a single shared value, every bit decision must be made once across the whole array, never independently per group.
- Interview Difficulty: advanced, a strong example of decomposing a global choice into a sequence of locally optimal, cleanly separated decisions.
- One line memory trick: highest differing bit decides the pair, so decide every bit once, from the top down, using totals from the whole array.

---

# Practice in the code editor

## Problem

You are given an array a of n non negative integers. You have to choose a non negative integer x and form a new array b of size n according to the rule: for every i from 1 to n, b_i = a_i XOR x, where XOR is the bitwise exclusive or.

An inversion in b is a pair of integers i and j such that 1  b_j.

Choose x so that the number of inversions in b is minimized. If there are several values of x that achieve the minimum, choose the smallest one.

Notes:
- Each bit of x can be decided independently, from the highest bit to the lowest, by comparing how many inversions it creates or removes among numbers that agree on all higher bits.
- The number of inversions can exceed the range of a 32 bit integer.

Input format:
The first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print two integers separated by a space: the minimum possible number of inversions in b, and the smallest x that achieves it.

## Examples

**Example 1**

```
Input:  a = [0,1,3,2]
Output: 1 0
```

With x = 0 the array stays [0,1,3,2] and has 1 inversion (3 before 2). No x gives 0 inversions, so the answer is 1 and x = 0.
**Example 2**

```
Input:  a = [10,7,9,10,7,5,5,3,5]
Output: 4 14
```

With x = 14 the array becomes [4,9,7,4,9,11,11,13,11], which has 4 inversions. No x gives fewer, and 14 is the smallest x that gives 4.
**Example 3**

```
Input:  a = [8,10,3]
Output: 0 8
```

With x = 8 the array becomes [0,2,11], which is sorted, so there are 0 inversions. Every smaller x keeps 8 and 10 above 3, so 8 is the smallest such x.

## Constraints

- `1 <= n <= 3 * 10^5`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Two numbers are compared entirely by their highest differing bit.

</details>

<details><summary>Hint 2</summary>

Group elements by their shared higher bits, and decide each bit of x once, from the highest bit down.

</details>

<details><summary>Hint 3</summary>

At each bit, sum the crossing pair counts across every currently active group before deciding whether to flip that bit, since x is a single shared value.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Process bits from high to low, grouping elements and deciding each bit once globally.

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

        // Write your solution here.
        // Process bits from high to low, grouping elements and deciding each bit once globally.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    n = int(data[0])

    # Write your solution here.
    # Process bits from high to low, grouping elements and deciding each bit once globally.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
const n = data[0];

// Write your solution here.
// Process bits from high to low, grouping elements and deciding each bit once globally.

```

## Sample test cases

**Test 1**

Input:

```
4
0 1 3 2
```

Expected output:

```
1 0
```
**Test 2**

Input:

```
9
10 7 9 10 7 5 5 3 5
```

Expected output:

```
4 14
```
**Test 3**

Input:

```
3
8 10 3
```

Expected output:

```
0 8
```

