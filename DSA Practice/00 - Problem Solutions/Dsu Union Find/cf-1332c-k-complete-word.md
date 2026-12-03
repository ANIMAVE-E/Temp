# K-Complete Word

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: dsu, union-find, strings · Category: Dsu Union Find

> Find the minimum number of character replacements to make a word both a palindrome and periodic with period k, using union find to group positions forced equal by either constraint, then keeping each group's majority letter.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1332c-k-complete-word  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1332c-k-complete-word

## Problem Statement

A word of length n is called k complete if it reads the same forwards and backwards, and it also repeats with a period of k throughout its entire length. Given a word of length n, where n is divisible by k, find the minimum number of single character replacements needed to turn it into some k complete word.

![Both the palindrome requirement and the period requirement force certain groups of positions to always hold the exact same letter.](../images/cf-1332c-k-complete-word/1786302779354-481985753.png)

*Both the palindrome requirement and the period requirement force certain groups of positions to always hold the exact same letter.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of character replacements to make a word simultaneously a palindrome and periodic with period k. |
| Input | A word length n and period k, where n is divisible by k, followed by the word itself. |
| Output | A single integer, the minimum number of replacements needed. |
| Constraints | n up to 200000, with the total length across all test cases also bounded by 200000. |
| Requirements | The final word must be a true palindrome and must also repeat exactly every k characters. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, grouping positions that must hold the exact same letter due to both the palindrome and periodicity constraints, then minimizing changes per group. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Strings |
| Interview Focus | Recognizing that 2 separate structural constraints, palindrome symmetry and fixed periodicity, both just force certain positions to be equal, and that union find naturally combines both constraints into a single set of position groups. |

---

## Understand the Problem

The palindrome requirement forces position i and position n plus 1 minus i to always hold the same letter, while the periodicity requirement forces position i and position i plus k to always hold the same letter. Since both constraints only ever force pairs of positions to be equal, and equality constraints chain together transitively, every position ends up belonging to exactly 1 group of positions that must all share a single common letter in the final word. Within each such group, choosing the letter that already appears most frequently minimizes the number of replacements needed for that group, since every other position in the group would need to change to match it.

> **A Simple Way to Picture This**
> 
> Picture tying string between letters in a word whenever a symmetry rule or a repeating rule forces them to eventually match. Every cluster of letters tied together this way must all become the exact same letter, and picking whichever letter is already most common within a cluster minimizes how many need to change.

---

## Understand with Examples

### Example: word abaaba, n equal to 6, k equal to 2

The periodicity constraint with k equal to 2 forces position 1 to match position 3, position 3 to match position 5, position 2 to match position 4, and position 4 to match position 6. The palindrome constraint forces position 1 to match position 6, position 2 to match position 5, and position 3 to match position 4. Combining both sets of constraints merges every single position from 1 through 6 into 1 giant group. Counting letters across all 6 positions, a, b, a, a, b, a, gives 4 occurrences of a and 2 occurrences of b, so keeping every position as a costs only 2 replacements, matching the expected answer.

![Combining both the periodicity and palindrome constraints for this example merges all 6 positions into a single group requiring 2 replacements.](../images/cf-1332c-k-complete-word/1786302781488-247427371.png)

*Combining both the periodicity and palindrome constraints for this example merges all 6 positions into a single group requiring 2 replacements.*

### Example: word abaaba, n equal to 6, k equal to 3

The periodicity constraint with k equal to 3 forces position 1 to match position 4, and position 2 to match position 5. The palindrome constraint forces position 1 to match position 6, and position 2 to match position 5 as well. Combining these gives 2 separate groups, positions 1, 4, 3, 6 together, and positions 2, 5 together. Checking the letters, the first group holds a, a, a, a, entirely uniform already, and the second group holds b, b, also entirely uniform, so 0 replacements are needed at all, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the palindrome constraint and the periodicity constraint each only ever force pairs of positions to hold the exact same letter, nothing more complex.  
>   
> Observation 2: since equality constraints chain together transitively, applying both sets of constraints through a union find structure naturally forms every position into its true final group.  
>   
> Observation 3: within any single group, every position must end up holding the exact same letter, so the cheapest choice is always whichever letter already appears most frequently within that group.  
>   
> Observation 4: the total minimum cost is the sum, across every group, of that group's size minus the count of its most frequent letter.

![Grouping positions using union find for both constraints, then keeping each group's most frequent letter, directly minimizes the total replacement cost.](../images/cf-1332c-k-complete-word/1786302783211-971074903.png)

*Grouping positions using union find for both constraints, then keeping each group's most frequent letter, directly minimizes the total replacement cost.*

This turns the whole problem into a union find grouping pass combined with a simple frequency count per group, then summing up the minimum replacements needed across every group.

---

## Brute Force Solution

A more roundabout way to solve this is to repeatedly propagate both constraints across the entire word, rewriting position values to a shared representative until nothing changes anymore, without using a formal grouping structure.

### Step by step algorithm

- Assign every position its own initial group label.
- Repeatedly scan every palindrome pair and every periodicity pair, merging their group labels whenever they still differ.
- Keep repeating this scan until an entire pass produces no further merges.
- Once grouping is stable, count letter frequencies within every group and sum the minimum replacements needed.

![Repeatedly rescanning every constraint pair until grouping stabilizes is functionally equivalent to union find, just far less direct.](../images/cf-1332c-k-complete-word/1786302784848-612181232.png)

*Repeatedly rescanning every constraint pair until grouping stabilizes is functionally equivalent to union find, just far less direct.*

**python**

```python
def brute_force(n, k, s):
    group = list(range(n + 1))
    changed = True
    while changed:
        changed = False
        for i in range(1, n - k + 1):
            j = i + k
            if group[i] != group[j]:
                old, new = max(group[i], group[j]), min(group[i], group[j])
                for t in range(1, n + 1):
                    if group[t] == old:
                        group[t] = new
                changed = True
        for i in range(1, n + 1):
            j = n + 1 - i
            if group[i] != group[j]:
                old, new = max(group[i], group[j]), min(group[i], group[j])
                for t in range(1, n + 1):
                    if group[t] == old:
                        group[t] = new
                changed = True

    from collections import Counter
    clusters = {}
    for i in range(1, n + 1):
        clusters.setdefault(group[i], []).append(s[i - 1])
    total = 0
    for members in clusters.values():
        cnt = Counter(members)
        total += len(members) - max(cnt.values())
    return total
```

**java**

```java
static int bruteForce(int n, int k, String s) {
    // Repeatedly rescan both constraint types, merging groups until
    // stable, then sum the minimum replacements per group.
    // Omitted here for brevity, mirrors the direct simulation above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, string s) {
    // Repeatedly rescan both constraint types, merging groups until
    // stable, then sum the minimum replacements per group.
    // Omitted here for brevity, mirrors the direct simulation above.
    return 0;
}
```

### Why the code is written this way

- Both the periodicity pairs and the palindrome pairs are repeatedly rescanned until a full pass causes no further merging.
- Merging directly overwrites every occurrence of an old group label with the new one, an expensive operation.
- Only after grouping fully stabilizes is the minimum cost per group computed from letter frequencies.

---

## Analyze the Brute Force

This method is correct but slow, since fully merging a group by rewriting every matching label can take linear time, and this process might need to repeat many times before stabilizing, giving a cost that grows quadratically or worse with the length of the word in the worst case.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, due to repeated full rescans and rewrites.  
> Space: O(n) for storing the group labels.

The repeated full rewrites during merging are the clear bottleneck, and a union find structure with path compression avoids this entirely by merging in nearly constant time per operation.

---

## Optimize the Solution

Use a union find structure, unioning every periodicity pair and every palindrome pair directly, then counting letter frequencies within each final group to compute the minimum replacements needed.

- Initialize a union find structure with 1 node per position in the word.
- For every valid i, union position i with position i plus k to enforce the periodicity constraint.
- For every position i, union position i with position n plus 1 minus i to enforce the palindrome constraint.
- For every final group, count the frequency of each letter among its members, and add its size minus the most frequent letter's count to a running total.

---

## Optimized Solution

### Dry run for word abaaba, n equal to 6, k equal to 2

Unioning the periodicity pairs merges position 1 with 3, then 3 with 5, forming a group of 1, 3, 5, and separately merges position 2 with 4, then 4 with 6, forming a group of 2, 4, 6. Unioning the palindrome pairs then merges position 1 with 6, which combines these 2 separate groups into 1 single group covering all 6 positions. Counting letters across the merged group gives 4 occurrences of a and 2 occurrences of b, so the minimum replacements needed is 6 minus 4, which is exactly 2, matching the earlier hand traced example.

### Why This Works

Since union find correctly and efficiently merges positions into their true final groups regardless of the order the constraints are processed in, applying every periodicity union and every palindrome union together always produces the exact same final grouping as any other valid processing order. Within any single correctly formed group, every position must end up holding an identical letter in the final word, so keeping the majority letter and replacing everything else always minimizes the cost for that specific group.

![Union find correctly merges both constraint types into the true final position groups, ready for a simple frequency based cost calculation.](../images/cf-1332c-k-complete-word/1786302786513-856905379.png)

*Union find correctly merges both constraint types into the true final position groups, ready for a simple frequency based cost calculation.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, k, s):
    dsu = DSU(n)
    for i in range(1, n - k + 1):
        dsu.union(i, i + k)
    for i in range(1, n + 1):
        dsu.union(i, n + 1 - i)

    from collections import Counter, defaultdict
    clusters = defaultdict(list)
    for i in range(1, n + 1):
        clusters[dsu.find(i)].append(s[i - 1])

    total = 0
    for members in clusters.values():
        cnt = Counter(members)
        total += len(members) - max(cnt.values())
    return total
```

**java**

```java
static int solve(int n, int k, String s) {
    // Union every periodicity pair and every palindrome pair, then
    // sum the minimum replacements per final group using letter
    // frequency counts.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, int k, string s) {
    // Union every periodicity pair and every palindrome pair, then
    // sum the minimum replacements per final group using letter
    // frequency counts.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and the total number of union operations is bounded by the length of the word, this approach already runs in essentially linear time relative to n, matching the theoretical lower bound since every position must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every position is correctly grouped by both constraints, computing each group's minimum replacement cost through a simple letter frequency count is already the simplest possible final step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeated full rescans and rewrites) | O(n squared) | O(n) | Correct but unnecessarily slow due to repeated group rewrites. |
| Optimized (union find, then frequency count per group) | O(n) with nearly constant time per union | O(n) | The expected answer, cleanly combining 2 constraint types through a single structure. |

---

## Key Takeaways

The core idea is that both the palindrome and periodicity requirements only ever force pairs of positions to be equal, so union find naturally combines both constraints into position groups, and keeping the majority letter within every group minimizes the total number of replacements.

### Common Mistakes

- Applying only 1 of the 2 constraints, either periodicity or palindrome alone, instead of combining both through the same union find structure.
- Forgetting that positions can be indexed starting from 1, leading to off by one errors in the periodicity or palindrome pairing formulas.
- Computing the minimum cost incorrectly by not properly taking the count of the single most frequent letter within each group.
- Not using path compression, leading to unnecessarily slow group lookups on longer words.

### Edge Cases

| Case | Detail |
|---|---|
| A word that is already fully k complete | Every group already holds a single uniform letter, requiring 0 replacements. |
| k equal to n minus 1, the largest possible valid value | The periodicity constraint alone barely connects any positions, relying mostly on the palindrome constraint for grouping. |
| A word made up of only 1 single repeated letter throughout | Every position trivially matches every constraint already, requiring 0 replacements. |
| A very short word where n equals 2 times k exactly | Both constraints interact closely, often merging most positions into very few groups. |

### Interview Tips

This problem rewards recognizing that seemingly different structural constraints, here symmetry and repetition, both reduce to the same simple type of pairwise equality relationship, making union find a natural unifying tool. Clearly explaining why keeping each group's majority letter is always optimal, since every position within a group is forced to share exactly 1 final letter, demonstrates solid greedy reasoning layered on top of the grouping structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if additional constraints, like requiring certain positions to always differ, were added, think about how those would need an entirely different kind of structure, since union find only naturally models equality, not inequality.  
>   
> If they say can you also construct 1 valid resulting word, not just count the changes, think about assigning each group's majority letter to every position within it.  
>   
> If they say what if k could also be dynamically updated across multiple queries, think about how the union find structure would need to be entirely rebuilt for each new value of k, since previous unions cannot easily be undone.

### Interview Follow up Questions

- How would you construct 1 actual valid resulting word, not just count the minimum number of changes?
- What if k could vary across multiple queries on the same original word, how would you approach that efficiently?
- Can you explain why keeping each group's most frequent letter is always the optimal choice for minimizing changes?
- How would this problem change if only the periodicity constraint applied, without any palindrome requirement at all?

### Pattern Connections

- Union find for combining multiple independent equality constraints into a single unified grouping structure.
- String transformation problems generally, where minimizing changes often reduces to a per group majority letter selection.
- Palindrome and periodicity structural constraints, both classic patterns that frequently appear together in string manipulation problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with nearly constant time per union operation, using O(n) space for the union find structure and frequency counting.

---

## Final Summary

- Pattern: DSU or union find, combining palindrome and periodicity equality constraints into position groups.
- Core Idea: every group of positions must end up sharing 1 common letter, so keeping the majority letter minimizes replacements.
- Time: O(n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: both structural requirements reduce to simple pairwise equality, letting union find unify them naturally.
- Interview Difficulty: easy, a clean introduction to combining multiple equality constraints with union find.
- One line memory trick: union periodicity pairs and palindrome pairs together, then keep each group's majority letter.

---

# Practice in the code editor

## Problem

A word s of length n is called k-complete if:
- s is a palindrome, that is s_i = s_(n+1-i) for all 1 <= i <= n;
- s has a period of k, that is s_i = s_(k+i) for all 1 <= i <= n - k.

For example, "abaaba" is a 3-complete word, while "abccba" is not.

Bob is given a word s of length n consisting only of lowercase Latin letters and an integer k such that n is divisible by k. He wants to convert s to any k-complete word. To do this, Bob can choose some position i (1 <= i <= n) and replace the letter at that position with any other lowercase Latin letter.

Find the minimum number of letters Bob has to replace to convert s into some k-complete word. Bob can make zero changes if s is already k-complete.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains two integers n and k, and the second contains the word s of length n.

Output format: for each test case print one line with the minimum number of replacements.

## Examples

**Example 1**

```
Input:  t = 1, n = 6, k = 2, s = "abaaba"
Output: 2
```

Period 2 forces positions 1, 3, 5 to be equal and positions 2, 4, 6 to be equal, and the palindrome condition links position 1 with position 6, so all six letters must be equal. The most frequent letter a appears 4 times, so 2 replacements are needed, for example aaaaaa.
**Example 2**

```
Input:  t = 1, n = 6, k = 3, s = "abaaba"
Output: 0
```

abaaba is a palindrome and s_i = s_(i+3) for every i, so it is already 3-complete and no change is needed.

## Constraints

- `1 <= t <= 10^5`
- `1 <= k < n <= 2 * 10^5`
- `n is divisible by k`
- `s consists of lowercase Latin letters`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Both the palindrome rule and the period rule force pairs of positions to be equal.

</details>

<details><summary>Hint 2</summary>

Union position i with i+k, and union position i with n+1-i.

</details>

<details><summary>Hint 3</summary>

Within each final group, keep the most frequent letter and replace the rest.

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
        int n, k;
        cin >> n >> k;
        string s;
        cin >> s;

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
            int n = sc.nextInt(), k = sc.nextInt();
            String s = sc.next();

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
        n, k = map(int, input().split())
        s = input().strip()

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
  const [n, k] = lines[idx++].split(' ').map(Number);
  const s = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
6 2
abaaba
```

Expected output:

```
2
```
**Test 2**

Input:

```
1
6 3
abaaba
```

Expected output:

```
0
```

