# Similar Pairs

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, constructive-algorithms, sorting · Category: Binary Search

> Decide whether an array can be split into pairs that share parity or differ by exactly 1, using a parity split and a single cross-pair check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1360c-similar-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1360c-similar-pairs

## Problem Statement

Two numbers x and y are called similar if they share the same parity, meaning both are even or both are odd, or if their absolute difference equals exactly 1. You are given an array a of n positive integers, where n is even. Determine whether the array can be split into pairs, using every element exactly once, so that the two numbers in every pair are similar to each other.

![A pair is similar if both numbers share the same parity, or if they are exactly one apart.](../images/cf-1360c-similar-pairs/1786228809061-345383038.png)

*A pair is similar if both numbers share the same parity, or if they are exactly one apart.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether the array can be fully split into pairs where every pair is similar, sharing parity or differing by exactly 1. |
| Input | Several test cases, each an even integer n followed by n positive integers. |
| Output | For each test case, print YES if a valid pairing exists, otherwise NO. |
| Constraints | n is between 2 and 50, and every value is between 1 and 100. |
| Requirements | Every element must belong to exactly one pair, no element may be left out. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Parity grouping with a single greedy fix-up. |
| Difficulty | Beginner |
| Tags | Greedy, Constructive Algorithms, Sorting |
| Interview Focus | Recognizing that same-parity pairs are always trivially valid, so the only real difficulty is handling a leftover odd count on both sides. |

---

## Understand the Problem

Any two numbers with the same parity are automatically similar, no matter how far apart their actual values are, since the same-parity condition alone is enough. This means pairing odd numbers together and even numbers together always works, as long as there are an even number of each. The only trouble arises when both the odd count and the even count are odd, since then one odd number and one even number are left without a same-parity partner, and they can only be paired together if their values happen to differ by exactly 1.

> **A Simple Way to Picture This**
> 
> Picture two separate baskets, one for odd numbers and one for even numbers. Pairing within a basket is always safe, no matter which two items you grab. Trouble only starts if both baskets end up with one item left over after pairing, since those two leftover items, one odd and one even, can only be paired together if they happen to be numbers standing right next to each other, like 5 and 6.

---

## Understand with Examples

### Example: 11 14 16 12

Splitting this array into odds and evens gives one odd value, 11, and three even values, 14, 16, 12. The odd count is 1, which is odd, and the even count is 3, which is also odd, so both baskets have an odd count. Looking for an odd value and an even value that differ by exactly 1, 11 and 12 differ by exactly 1, so they can be paired together. The remaining two even values, 14 and 16, share the same parity and pair together trivially. A valid partition exists, so the answer is YES.

![With one leftover odd and one leftover even, checking whether any such pair differs by exactly 1 decides the answer.](../images/cf-1360c-similar-pairs/1786228820106-176331692.png)

*With one leftover odd and one leftover even, checking whether any such pair differs by exactly 1 decides the answer.*

### Example: 1 8

Here there is one odd value, 1, and one even value, 8. Both counts are odd, so we look for an odd and even value differing by exactly 1. The difference between 1 and 8 is 7, not 1, so no valid pairing exists. The answer is NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: separate the array into two groups, one containing all odd values and one containing all even values.  
>   
> Observation 2: if the odd group has an even number of elements, it can always be perfectly paired within itself, and the same is true for the even group, since same-parity pairs are always similar regardless of their exact values.  
>   
> Observation 3: since n is even, the odd count and even count are either both even or both odd, they can never have opposite parity.  
>   
> Observation 4: when both counts are odd, exactly one leftover odd value and one leftover even value remain after pairing the rest within their own groups, and these two leftovers can only be paired together if some odd value and some even value in the array differ by exactly 1.

![Splitting into odd and even groups reduces the whole problem to a single leftover-pair check.](../images/cf-1360c-similar-pairs/1786228825330-344670540.png)

*Splitting into odd and even groups reduces the whole problem to a single leftover-pair check.*

This means the entire problem reduces to counting how many odd and even values exist, and if both counts are odd, searching for any cross pair of an odd and an even value whose difference is exactly 1.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of splitting the array into pairs and check whether any such split satisfies the similarity condition for every pair.

### Step by step algorithm

- Consider every way of grouping the n indices into n divided by 2 unordered pairs.
- For each candidate grouping, check whether every pair in it is similar, meaning same parity or a difference of exactly 1.
- If any candidate grouping satisfies this for every pair, report YES.
- If no candidate grouping ever works, report NO.

![Testing every possible way of grouping the array into pairs eventually finds a valid split, if one exists.](../images/cf-1360c-similar-pairs/1786228842225-179670844.png)

*Testing every possible way of grouping the array into pairs eventually finds a valid split, if one exists.*

**python**

```python
def similar(x, y):
    return x % 2 == y % 2 or abs(x - y) == 1


def brute_force(a):
    n = len(a)
    indices = list(range(n))

    def backtrack(remaining):
        if not remaining:
            return True
        first = remaining[0]
        rest = remaining[1:]
        for i in range(len(rest)):
            if similar(a[first], a[rest[i]]):
                new_remaining = rest[:i] + rest[i + 1:]
                if backtrack(new_remaining):
                    return True
        return False

    return backtrack(indices)
```

**java**

```java
static boolean similar(int x, int y) {
    return (x % 2 == y % 2) || Math.abs(x - y) == 1;
}

static boolean backtrack(int[] a, List<Integer> remaining) {
    if (remaining.isEmpty()) return true;
    int first = remaining.get(0);
    List<Integer> rest = remaining.subList(1, remaining.size());
    for (int i = 0; i < rest.size(); i++) {
        if (similar(a[first], a[rest.get(i)])) {
            List<Integer> next = new ArrayList<>(rest);
            next.remove(i);
            if (backtrack(a, next)) return true;
        }
    }
    return false;
}
```

**cpp**

```cpp
bool similar(int x, int y) {
    return (x % 2 == y % 2) || abs(x - y) == 1;
}

bool backtrack(vector<int>& a, vector<int> remaining) {
    if (remaining.empty()) return true;
    int first = remaining[0];
    vector<int> rest(remaining.begin() + 1, remaining.end());
    for (size_t i = 0; i < rest.size(); i++) {
        if (similar(a[first], a[rest[i]])) {
            vector<int> next = rest;
            next.erase(next.begin() + i);
            if (backtrack(a, next)) return true;
        }
    }
    return false;
}
```

### Why the code is written this way

- The recursion always pairs the first remaining index with every possible partner, trying each choice in turn.
- A successful full pairing at any branch immediately confirms the array is splittable.
- The similarity check is applied to every candidate pair before recursing further.

---

## Analyze the Brute Force

This method is correct, since it explores every possible way of grouping the array into pairs. But the number of ways to pair up n elements grows extremely fast, involving a double factorial, making this approach far too slow once n grows past a small size.

> **Time and Space Complexity**
> 
> Time: O(n factorial), roughly, since the recursion branches over every possible partner choice at each step.  
> Space: O(n) for the recursion depth.

The brute force wastes enormous effort exploring pairings that never needed to be considered, since any two same-parity values could always have been paired without checking anything else. Recognizing that fact removes almost the entire search.

---

## Optimize the Solution

Instead of searching over pairings, split the array into odd and even values directly. If both groups have an even size, the answer is always YES. If both groups have an odd size, search for any one odd value and any one even value that differ by exactly 1.

- Count how many values in the array are odd, and how many are even.
- If the odd count is even, the even count is also even since n is even, so answer YES immediately.
- Otherwise, both counts are odd, so check every odd value against every even value for a difference of exactly 1.
- If such a pair is found, answer YES, otherwise answer NO.

---

## Optimized Solution

### Dry run for 1 6 3 10 5 8

Splitting into odds and evens gives odds 1, 3, 5 and evens 6, 10, 8. The odd count is 3, which is odd, so we search for a cross pair differing by exactly 1. Checking each odd against each even, 5 and 6 differ by exactly 1, so a valid cross pair exists. Pairing 5 with 6, the remaining odds 1 and 3 pair together trivially, and the remaining evens 10 and 8 pair together trivially. A full valid partition exists, so the answer is YES.

### Why This Works

Same-parity pairs never fail the similarity check, so pairing within each group is always safe whenever the group size is even. Since n is even, the odd and even counts always share the same parity as each other, either both even or both odd, so the only real obstacle is the case where a single leftover value from each group must be paired across groups, which is only possible if some cross pair differs by exactly 1.

![A single search for a cross pair differing by exactly 1 resolves the only case that same-parity pairing cannot handle alone.](../images/cf-1360c-similar-pairs/1786228848416-841868403.png)

*A single search for a cross pair differing by exactly 1 resolves the only case that same-parity pairing cannot handle alone.*

### Code walkthrough

**python**

```python
def solve(a):
    odds = [x for x in a if x % 2 == 1]
    evens = [x for x in a if x % 2 == 0]
    if len(odds) % 2 == 0:
        return True
    for o in odds:
        for e in evens:
            if abs(o - e) == 1:
                return True
    return False
```

**java**

```java
static boolean solve(int[] a) {
    List<Integer> odds = new ArrayList<>(), evens = new ArrayList<>();
    for (int x : a) (x % 2 == 1 ? odds : evens).add(x);
    if (odds.size() % 2 == 0) return true;
    for (int o : odds) {
        for (int e : evens) {
            if (Math.abs(o - e) == 1) return true;
        }
    }
    return false;
}
```

**cpp**

```cpp
bool solve(vector<int>& a) {
    vector<int> odds, evens;
    for (int x : a) (x % 2 == 1 ? odds : evens).push_back(x);
    if (odds.size() % 2 == 0) return true;
    for (int o : odds) {
        for (int e : evens) {
            if (abs(o - e) == 1) return true;
        }
    }
    return false;
}
```

---

## Further Optimization (If Possible)

Splitting the array and checking the parity counts already takes only a single pass. The nested search for a cross pair differing by 1 can be sped up slightly using a set of even values, checking for each odd value o whether o minus 1 or o plus 1 exists in that set, turning the nested loop into a single pass with constant time lookups.

![Using a set of even values turns the cross pair search into a single linear pass instead of a nested loop.](../images/cf-1360c-similar-pairs/1786228856412-853744815.png)

*Using a set of even values turns the cross pair search into a single linear pass instead of a nested loop.*

**python**

```python
def solve_fast(a):
    odds = [x for x in a if x % 2 == 1]
    even_set = set(x for x in a if x % 2 == 0)
    if len(odds) % 2 == 0:
        return True
    for o in odds:
        if (o - 1) in even_set or (o + 1) in even_set:
            return True
    return False
```

**java**

```java
static boolean solveFast(int[] a) {
    List<Integer> odds = new ArrayList<>();
    Set<Integer> evenSet = new HashSet<>();
    for (int x : a) {
        if (x % 2 == 1) odds.add(x); else evenSet.add(x);
    }
    if (odds.size() % 2 == 0) return true;
    for (int o : odds) {
        if (evenSet.contains(o - 1) || evenSet.contains(o + 1)) return true;
    }
    return false;
}
```

**cpp**

```cpp
bool solveFast(vector<int>& a) {
    vector<int> odds;
    unordered_set<int> evenSet;
    for (int x : a) {
        if (x % 2 == 1) odds.push_back(x); else evenSet.insert(x);
    }
    if (odds.size() % 2 == 0) return true;
    for (int o : odds) {
        if (evenSet.count(o - 1) || evenSet.count(o + 1)) return true;
    }
    return false;
}
```

> **Why This Rarely Matters Here**
> 
> Since n is at most 50, the nested loop version is already fast enough, but the set based version shows how the same idea scales cleanly to much larger arrays.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every pairing) | O(n factorial), roughly | O(n) | Correct but hopelessly slow beyond very small n. |
| Optimized (parity split, nested cross check) | O(n squared) worst case | O(n) | Simple and fast enough given the small constraints here. |
| Optimized with a set (single pass cross check) | O(n) | O(n) | The cleanest and most scalable version of the same idea. |

---

## Key Takeaways

The core idea is that same-parity pairs are always automatically valid, so the entire problem collapses into counting parities and, in the one troublesome case where both counts are odd, checking for a single cross pair that differs by exactly 1.

### Common Mistakes

- Assuming a difference of exactly 1 is required for every pair, instead of realizing same-parity pairs need no such check.
- Forgetting that when both parity counts are odd, only one cross pair needs to be found, not multiple.
- Checking for a difference of 1 using the wrong direction, missing either o minus 1 or o plus 1.
- Not realizing that if the odd count is already even, the answer is always YES without any further checking.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All values share the same parity | The odd or even count is n, which is even, so the answer is always YES. |
| Exactly one odd and one even value, n = 2 | YES only if the two values differ by exactly 1, otherwise NO. |
| Both counts odd but no adjacent cross pair exists | The answer is NO, since the two leftover values can never be paired. |
| Multiple valid cross pairs exist | Any single one found is enough, the answer is YES. |

### Interview Tips

This problem rewards recognizing that most of the pairing difficulty vanishes once you separate values by parity, since same-parity pairs never need checking. Framing the solution around the single remaining troublesome case, one leftover odd and one leftover even, shows a clear understanding of exactly where the real complexity of the problem lives.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if similarity required a difference of at most 2 instead of exactly 1, think about how the cross pair search condition would need to widen accordingly.  
>   
> If they say can you also output an actual valid pairing, not just yes or no, think about tracking which specific values were paired during the parity split and cross pair step.  
>   
> If they say what if n could be very large, think about using a set based lookup instead of a nested loop for the cross pair search.

### Interview Follow up Questions

- How would you output an explicit list of the pairs used, not just whether a valid pairing exists?
- What changes if similarity allowed a difference of at most k instead of exactly 1?
- How would you solve this if the array could contain negative numbers as well?
- Can you adapt this approach if there were three categories instead of two, like remainders modulo 3?

### Pattern Connections

- Parity grouping problems, where splitting values by even or odd status simplifies most of the difficulty away.
- Leftover matching problems, where only a small number of elements ever need special handling after a bulk grouping.
- Any problem where a symmetric condition, like same parity, guarantees safety without further checks.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared) time in the worst case using a nested loop, or O(n) time using a set, both using O(n) space.

---

## Final Summary

- Pattern: parity grouping with a single greedy fix-up.
- Core Idea: same-parity pairs are always valid, so the only real difficulty is the case where both parity counts are odd, requiring one cross pair differing by exactly 1.
- Time: O(n) using a set for the cross pair search, or O(n squared) using a simple nested loop.
- Space: O(n) to store the split odd and even groups.
- Most Important Observation: n being even guarantees the odd and even counts always share the same parity with each other.
- Interview Difficulty: easy, a clean example of removing most of a problem's complexity through a simple grouping insight.
- One line memory trick: same parity always pairs safely, only a lone odd and lone even ever need checking.

---

# Practice in the code editor

## Problem

We call two numbers x and y similar if they have the same parity, that is, if they have the same remainder when divided by 2, or if |x - y| = 1. For example, in each of the pairs (2, 6), (4, 3), (11, 7) the numbers are similar to each other, and in the pairs (1, 4), (3, 12) they are not.

You are given an array a of n (n is even) positive integers. Check if there is such a partition of the array into pairs that each element of the array belongs to exactly one pair and the numbers in each pair are similar to each other.

For example, for the array a = [11, 14, 16, 12] there is a partition into pairs (11, 12) and (14, 16). The numbers in the first pair are similar because they differ by one, and in the second pair because they are both even.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains an even integer n, and the second contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: for each test case print one line containing YES if such a partition exists, and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 7, arrays = [[11,14,16,12], [1,8], [1,1,1,1], [1,2,5,6], [12,13], [1,6,3,10,5,8], [1,12,3,10,5,8]]
Output: YES
NO
YES
YES
YES
YES
NO
```

Test 1: (11, 12) and (14, 16). Test 2: 1 and 8 have different parity and differ by 7: NO. Test 3: all elements are odd. Test 4: (1, 2) and (5, 6). Test 5: 12 and 13 differ by 1. Test 6: there are 3 odd and 3 even numbers, but 5 and 6 differ by 1, so pair (5, 6), (1, 3), (8, 10). Test 7: 3 odd and 3 even numbers and no two elements differ by 1: NO.
**Example 2**

```
Input:  t = 1, arrays = [[1,3,5,7]]
Output: YES
```

All four numbers are odd, so any pairing such as (1, 3) and (5, 7) works.

## Constraints

- `1 <= t <= 1000`
- `2 <= n <= 50`
- `n is even`
- `1 <= a_i <= 100`

## Hints

<details><summary>Hint 1</summary>

Any two values with the same parity are always similar, no matter their actual difference.

</details>

<details><summary>Hint 2</summary>

Since n is even, the count of odd values and the count of even values always share the same parity as each other.

</details>

<details><summary>Hint 3</summary>

If both counts are odd, the answer depends only on whether some odd value and some even value differ by exactly 1.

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
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Split into odds and evens, then check the leftover cross pair case.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = Integer.parseInt(st.nextToken());

            // Write your solution here.
            // Split into odds and evens, then check the leftover cross pair case.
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
        # Split into odds and evens, then check the leftover cross pair case.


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
  // Split into odds and evens, then check the leftover cross pair case.
}

```

## Sample test cases

**Test 1**

Input:

```
7
4
11 14 16 12
2
1 8
4
1 1 1 1
4
1 2 5 6
2
12 13
6
1 6 3 10 5 8
6
1 12 3 10 5 8
```

Expected output:

```
YES
NO
YES
YES
YES
YES
NO
```

