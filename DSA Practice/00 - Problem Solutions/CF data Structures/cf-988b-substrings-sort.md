# Substrings Sort

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Sorting, Strings, Greedy · Category: CF data Structures

> Reorder strings so every earlier string is a substring of the strings that come after it, by sorting on length.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-988b-substrings-sort  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-988b-substrings-sort

## 1. Problem Statement

We are given n strings of lowercase letters, and some may repeat. We need to arrange all n strings in some order so that every string that comes before a given string is a substring of it. If such an order exists, we print it, otherwise we report that it is impossible.

![A valid chain where each string sits inside the next](../images/cf-988b-substrings-sort/1786228674320-778427364.png)

*A valid chain where each string sits inside the next*

| Field | Detail |
|---|---|
| Problem Summary | Reorder n strings so every earlier string is a substring of every string that comes after it. |
| Input | An integer n, followed by n lowercase strings. |
| Output | Print NO if no valid order exists, otherwise print YES followed by the reordered strings. |
| Constraints | 1 <= n <= 100, and each string has length between 1 and 100. Duplicate strings are allowed. |
| Requirements | Every string placed before another must be contained as a contiguous block inside it, not just share characters. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort by a necessary property, then verify a chain condition. |
| Difficulty | Easy |
| Tags | Sorting, Strings, Greedy |
| Interview Focus | Recognizing that sorting by length is a necessary condition for a valid order, which narrows the search from all permutations down to one candidate order. |

---

## 3. Understand the Problem

If string x is a substring of string y, then x cannot be longer than y. That means in any valid ordering, lengths must never decrease as we move through the list. This is a strong hint: instead of searching over every possible arrangement, we should sort strings by length first, since that is the only order where the chain condition even has a chance of holding.

> **A Simple Way to Picture This**
> 
> Think of Russian nesting dolls, where each doll must fit inside the next larger one. You would never even try to check if a bigger doll fits inside a smaller one, you would line them up smallest first and check each one nests into the next.

![Strings arranged smallest to largest, each nested inside the next](../images/cf-988b-substrings-sort/1786228677989-255380901.png)

*Strings arranged smallest to largest, each nested inside the next*

---

## 4. Understand with Examples

### Example: a, aba, abacaba, ba, aba

Sorting by length gives a, ba, aba, aba, abacaba. Checking consecutive pairs, a is inside ba, ba is inside aba, aba is inside the next aba trivially, and aba is inside abacaba. Every check passes, so this order is valid.

![A chain where every consecutive pair passes the substring check](../images/cf-988b-substrings-sort/1786228682420-431016126.png)

*A chain where every consecutive pair passes the substring check*

### Example: a, abacaba, ba, aba, abab

Sorting by length gives a, ba, aba, abab, abacaba. Checking the pair abab and abacaba, abab is not a contiguous block inside abacaba, since abacaba does not contain the substring abab anywhere. The chain breaks, so the answer is NO.

![A chain that breaks because one string is not a substring of the next](../images/cf-988b-substrings-sort/1786228688376-571353691.png)

*A chain that breaks because one string is not a substring of the next*

---

## 5. How Should We Think?

The key question is whether we really need to check all n factorial orderings, or whether one specific ordering already captures everything.

> 💡 **How Should We Think?**
> 
> Observation 1: If x is a substring of y, then length of x must be less than or equal to length of y, so length is a necessary ordering key.  
>   
> Observation 2: Sorting strings by length gives one specific candidate order, and if that order does not work, no order works, since any valid order must already respect length.  
>   
> Observation 3: It is enough to check that each string is a substring of the very next one in the sorted order, not every pair, because substring containment chains transitively.  
>   
> Observation 4: Ties in length can be placed in any relative order among themselves without affecting validity, since equal length strings can only be substrings of each other if they are identical.

![Sorting by length reduces the search to a single candidate order](../images/cf-988b-substrings-sort/1786228695763-168789679.png)

*Sorting by length reduces the search to a single candidate order*

Since length order is forced, we only need to verify a single sorted arrangement instead of searching through all possible arrangements.

---

## 6. Brute Force Solution

The direct way to solve this is to try every possible ordering of the n strings and check, for each ordering, whether every string is a substring of every string that comes after it.

### Step by step algorithm

- Generate every permutation of the n strings.
- For each permutation, check that every string is a substring of every string later in the list.
- If a permutation passes all checks, output it as the answer.
- If no permutation passes, output NO.

![Searching through permutations for one that satisfies the chain condition](../images/cf-988b-substrings-sort/1786228704268-622129147.png)

*Searching through permutations for one that satisfies the chain condition*

**python**

```python
from itertools import permutations

def solve_brute(strs):
    n = len(strs)
    for perm in permutations(strs):
        ok = True
        for i in range(n):
            for j in range(i + 1, n):
                if perm[i] not in perm[j]:
                    ok = False
                    break
            if not ok:
                break
        if ok:
            return perm
    return None
```

**java**

```java
// Trying every permutation, only feasible for very small n
static List<String> solveBrute(List<String> strs) {
    // Generate permutations and check every pair i < j that
    // strs.get(i) is a substring of strs.get(j). Omitted here
    // since it is factorial time and not practical beyond n ~ 8.
    return null;
}
```

**cpp**

```cpp
// Trying every permutation, only feasible for very small n
vector<string> solveBrute(vector<string> strs) {
    // Generate permutations and check every pair i < j that
    // strs[i] is a substring of strs[j]. Omitted here since it
    // is factorial time and not practical beyond n ~ 8.
    return {};
}
```

### Why the code is written this way

- It directly checks the problem statement's condition for every possible order, so correctness is obvious.
- It wastes enormous effort trying orders that could never work, like placing a longer string before a shorter one.

---

## 7. Analyze the Brute Force

There are n factorial permutations to try, and each one costs O(n^2) pairwise substring checks, each of which itself costs up to O(len^2) with a naive substring test.

> **Time and Space Complexity**
> 
> Time complexity is O(n! * n^2 * len^2) in the worst case. Space complexity is O(n) for a single permutation being tested.

With n up to 100, n factorial is astronomically large, so this approach is completely infeasible even for small inputs.

---

## 8. Optimize the Solution

Since any valid order must have non decreasing lengths, we should just sort the strings by length once, giving a single candidate order in O(n log n). Then we only need to confirm that each string in this sorted order is a substring of the very next string, which is enough to guarantee the full chain condition holds.

- Sort the n strings by length.
- Walk through the sorted list from left to right.
- For each adjacent pair, check that the earlier string is a substring of the later string.
- If every adjacent pair passes, print YES and the sorted order, otherwise print NO.

---

## 9. Optimized Solution

### Dry run for a, aba, abacaba, ba, aba

Sorting by length gives a, ba, aba, aba, abacaba. Check a inside ba, true. Check ba inside aba, true. Check aba inside aba, true since a string is trivially inside itself. Check aba inside abacaba, true. All checks pass, so the answer is YES with this exact order.

### Why This Works

If the sorted order fails at some adjacent pair, no valid order can exist, because any valid order must also be sorted by length, and the offending string would still need to be a substring of some string with length at least as large. Checking only adjacent pairs is sufficient because substring containment is transitive along the sorted chain: if s1 is inside s2 and s2 is inside s3, then s1 is also inside s3.

![One sort and one linear scan replaces a search over all orders](../images/cf-988b-substrings-sort/1786228711227-317314441.png)

*One sort and one linear scan replaces a search over all orders*

### Code walkthrough

**python**

```python
def solve(strs):
    s = sorted(strs, key=len)
    for i in range(1, len(s)):
        if s[i - 1] not in s[i]:
            return None
    return s
```

**java**

```java
static List<String> solve(List<String> strs) {
    List<String> s = new ArrayList<>(strs);
    s.sort(Comparator.comparingInt(String::length));
    for (int i = 1; i < s.size(); i++) {
        if (!s.get(i).contains(s.get(i - 1))) return null;
    }
    return s;
}
```

**cpp**

```cpp
vector<string> solve(vector<string> strs) {
    sort(strs.begin(), strs.end(), [](const string& a, const string& b) {
        return a.size() < b.size();
    });
    for (size_t i = 1; i < strs.size(); i++) {
        if (strs[i].find(strs[i - 1]) == string::npos) return {};
    }
    return strs;
}
```

---

## 10. Further Optimization (If Possible)

The sorting step already dominates the runtime at O(n log n) comparisons, and the substring checks cost O(n * len^2) in the worst case with a naive search. Using a faster substring search like Z function or KMP for each check would bring the substring checking cost down to O(n * len), but with len capped at 100 this is a minor constant factor improvement rather than a change in complexity class.

> **Faster Substring Checks**
> 
> Swapping the naive substring check for a linear time algorithm like KMP reduces the per pair cost from O(len^2) to O(len), but since len is capped at 100 in this problem, the practical difference is negligible.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(n! * n^2 * len^2) | O(n) | Avoid, factorial time is infeasible |
| Optimized (sort + linear chain check) | O(n log n + n * len^2) | O(n) | Preferred, simple and fast for the given constraints |

---

## 12. Key Takeaways

This problem shows how a necessary condition, here that lengths must be non decreasing, can collapse an exponential search into a single sort followed by a linear verification pass.

### Common Mistakes

- Trying to search over all permutations instead of noticing that sorting by length gives the only candidate order worth checking.
- Checking every pair of strings instead of just adjacent pairs in the sorted order, which is unnecessary extra work.
- Forgetting that duplicate strings are always substrings of each other, so equal length duplicates should never break the chain.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| n = 1 | A single string is trivially a valid order by itself, always YES. |
| All strings identical | Every string is a substring of every other, so any order works and the answer is YES. |
| Two strings of the same length that are not identical | Neither can be a substring of the other unless they are equal, so the chain breaks and the answer is NO. |

### Interview Tips

Point out early that substring containment forces length to be non decreasing. That observation is what turns this from a search problem into a simple sort and verify problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer describes a containment or nesting condition between items, think about what property, like size or length, is forced to be monotonic in any valid order, and sort by that property first.

### Interview Follow up Questions

- How would you report every valid ordering instead of just one?
- How would this change if we needed x to be a substring of y only when x is strictly shorter than y?

### Pattern Connections

- Same idea as the classic envelope nesting or Russian doll problem, sort by size then check a chain condition.
- Same idea as topological ordering when the containment relation is thought of as a partial order.

> **Complexity Summary**
> 
> Brute force costs O(n! * n^2 * len^2) time and O(n) space. The optimized sort and chain check solution costs O(n log n + n * len^2) time and O(n) space.

---

## 13. Final Summary

- Pattern: Sort by a necessary property, then verify a chain condition
- Core Idea: Any valid order must be sorted by length, so only that one order needs checking
- Time: O(n log n + n * len^2)
- Space: O(n)
- Most Important Observation: Substring containment forces non decreasing length in any valid order
- Interview Difficulty: Easy
- Memory trick: nesting dolls, smallest first, each must fit the next

---

# Practice in the code editor

## Problem

You are given n strings. Each string consists of lowercase English letters. Rearrange (reorder) the given strings in such a way that for every string, all strings that are placed before it are its substrings.

String a is a substring of string b if it is possible to choose several consecutive letters in b in such a way that they form a. For example, the string for is contained as a substring in the strings codeforces, for and therefore, but is not contained as a substring in the strings four, fofo and rof.

Notes:
- Some of the given strings can be equal. Every string is a substring of itself, so equal strings can be placed next to each other.
- When a valid order exists it is unique, except for the order of equal strings.

Input format:
The first line contains a single integer n, the number of strings. Each of the next n lines contains one string.

Output format:
If it is impossible to reorder the strings as required, print NO. Otherwise print YES on the first line, followed by the n strings in the required order, one per line.

## Examples

**Example 1**

```
Input:  strings = ["a","aba","abacaba","ba","aba"]
Output: YES
a
ba
aba
aba
abacaba
```

In the order a, ba, aba, aba, abacaba every string contains all strings before it: a is inside ba, ba and a are inside aba, both copies of aba are equal, and abacaba contains a, ba and aba.
**Example 2**

```
Input:  strings = ["a","abacaba","ba","aba","abab"]
Output: NO
```

abab is not a substring of abacaba, and abacaba is longer than abab, so it is not a substring of abab either. Whichever of the two comes first breaks the rule.
**Example 3**

```
Input:  strings = ["ab","ba"]
Output: NO
```

The strings have the same length but are different, so neither is a substring of the other.

## Constraints

- `1 <= n <= 100`
- `1 <= length of each string <= 100`
- `Each string consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Think about what property must hold for the lengths of strings in a valid order.

</details>

<details><summary>Hint 2</summary>

Try sorting the strings by length first.

</details>

<details><summary>Hint 3</summary>

After sorting, it is enough to check each string against only the very next one.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> s(n);
    for (auto &x : s) cin >> x;
    sort(s.begin(), s.end(), [](const string& a, const string& b) {
        return a.size() < b.size();
    });
    // TODO: check each adjacent pair, s[i-1] must be a substring of s[i]
    cout << "NO" << endl;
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
        List<String> s = new ArrayList<>();
        for (int i = 0; i < n; i++) s.add(sc.next());
        s.sort(Comparator.comparingInt(String::length));
        // TODO: check each adjacent pair, s.get(i-1) must be a substring of s.get(i)
        System.out.println("NO");
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    n = int(data[0])
    s = data[1:1 + n]
    s.sort(key=len)
    # TODO: check each adjacent pair, s[i-1] must be a substring of s[i]
    print("NO")

main()
```

**javascript**

```javascript
const data = require("fs").readFileSync(0, "utf8").split(/\s+/).filter(Boolean);
const n = Number(data[0]);
const s = data.slice(1, 1 + n);
s.sort((a, b) => a.length - b.length);
// TODO: check each adjacent pair, s[i-1] must be a substring of s[i]
console.log("NO");
```

## Sample test cases

**Test 1**

Input:

```
5
a
aba
abacaba
ba
aba
```

Expected output:

```
YES
a
ba
aba
aba
abacaba
```
**Test 2**

Input:

```
5
a
abacaba
ba
aba
abab
```

Expected output:

```
NO
```

