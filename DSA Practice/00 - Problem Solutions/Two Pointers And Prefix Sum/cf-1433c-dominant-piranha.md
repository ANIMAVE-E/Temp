# Dominant Piranha

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: two-pointers, greedy, array · Category: Two Pointers And Prefix Sum

> Find any piranha in a row that can eventually eat every other piranha, by checking whether any maximum-sized piranha has an immediate neighbor strictly smaller.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1433c-dominant-piranha  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1433c-dominant-piranha

## Problem Statement

There are n piranhas in a row, where piranha i has size a_i. A piranha may eat an adjacent piranha only if that neighbor is strictly smaller in size, and after eating, the piranha's own size increases by exactly 1. A piranha is called dominant if there exists some sequence of such eating moves, starting from it, that results in it eating every other piranha in the row. Find the 1-indexed position of any dominant piranha, or report that none exists.

![A piranha can only eat a strictly smaller adjacent neighbor, growing by 1 each time, and a dominant piranha can eventually eat every other piranha this way.](../images/cf-1433c-dominant-piranha/1786444813571-514705340.png)

*A piranha can only eat a strictly smaller adjacent neighbor, growing by 1 each time, and a dominant piranha can eventually eat every other piranha this way.*

| Field | Detail |
|---|---|
| Problem Summary | Find any piranha in a row that can eventually eat every other piranha by repeatedly consuming strictly smaller adjacent neighbors. |
| Input | The number of piranhas n, followed by the n piranha sizes. |
| Output | The 1-indexed position of any dominant piranha, or -1 if none exists. |
| Constraints | 2 <= n <= 3*10^5, 1 <= a_i <= 10^9, sum of n across all test cases stays bounded. |
| Requirements | A piranha may only eat an adjacent piranha that is strictly smaller at the moment of eating. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Maximum value with a neighbor check, recognizing that only the largest piranhas can ever hope to dominate, and that having even 1 smaller immediate neighbor is enough to guarantee eventual full domination. |
| Difficulty | Intermediate |
| Tags | Two Pointers, Greedy, Array |
| Interview Focus | Recognizing that a seemingly complex simulation problem reduces to checking a simple local condition around the array's maximum value. |

---

## Understand the Problem

Since a piranha can only eat something strictly smaller than itself, no piranha smaller than the global maximum size can ever eat a piranha that is currently at that maximum size, meaning only a piranha already at the maximum size can possibly become dominant. Among these maximum-sized piranhas, the key question becomes whether any of them has an immediate neighbor strictly smaller, since eating that neighbor grows it strictly larger than every other piranha, letting it continue eating in either direction indefinitely.

> **A Simple Way to Picture This**
> 
> Picture only the tallest piranhas in the row as ever having a real chance, and among them, looking for just 1 that has a shorter piranha standing right next to it, ready to be the very first bite.

---

## Understand with Examples

### Example: sizes [5, 3, 4, 4, 5]

The maximum size here is 5, occurring at the first and last positions. The first position, size 5, has an immediate right neighbor of size 3, strictly smaller, so it can eat that neighbor, grow to size 6, and then continue eating every remaining piranha in order, since each is smaller than its ever-growing size, making it dominant.

![A piranha at the maximum size with an immediate smaller neighbor can always grow past every other piranha in the row, eating its way to full domination.](../images/cf-1433c-dominant-piranha/1786444816399-784382836.png)

*A piranha at the maximum size with an immediate smaller neighbor can always grow past every other piranha in the row, eating its way to full domination.*

### Example: sizes [4, 4, 4, 4]

Every piranha here shares the exact same size, so no piranha ever has a strictly smaller adjacent neighbor to eat, meaning no piranha can ever grow, and no dominant piranha exists, giving an answer of negative 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: only a piranha already at the array's maximum size can ever hope to become dominant, since anything smaller can never eat a piranha currently at that maximum.  
>   
> Observation 2: among the piranhas at maximum size, any 1 with an immediate neighbor strictly smaller can eat that neighbor right away, becoming strictly larger than every remaining piranha in the row.  
>   
> Observation 3: once a piranha becomes strictly larger than every other piranha remaining, it can always continue eating in whichever direction has a next piranha, since every remaining piranha is smaller than it by definition.  
>   
> Observation 4: if every piranha at maximum size is flanked only by other piranhas also at that same maximum size, or by the array boundary, no piranha can ever take its first bite, meaning no dominant piranha exists.

![Once a piranha exceeds every remaining piranha in size, it can keep eating in either direction all the way to full domination.](../images/cf-1433c-dominant-piranha/1786444818215-492705166.png)

*Once a piranha exceeds every remaining piranha in size, it can keep eating in either direction all the way to full domination.*

This turns the problem into finding the maximum size, then checking whether any position holding that maximum has an immediate neighbor strictly smaller.

---

## Brute Force Solution

A brute force approach might simulate the eating process starting from every possible piranha, checking at each starting position whether that piranha can eventually eat every other piranha in the row.

### Step by step algorithm

- For each possible starting piranha.
- Simulate repeatedly eating whichever adjacent piranha is currently strictly smaller, growing by 1 each time.
- Continue this simulation until no further eating move is possible.
- Check whether every other piranha was eaten in this simulation.
- Return the first starting position found where full domination succeeds, or -1 if none do.

![Simulating the full eating process separately for every possible starting piranha repeats work that a single global check would avoid.](../images/cf-1433c-dominant-piranha/1786444819890-315874505.png)

*Simulating the full eating process separately for every possible starting piranha repeats work that a single global check would avoid.*

**python**

```python
def brute_force(a):
    n = len(a)
    for start in range(n):
        alive = [True] * n
        size = a[start]
        cur = start
        changed = True
        while changed:
            changed = False
            l = cur - 1
            while l >= 0 and not alive[l]:
                l -= 1
            r = cur + 1
            while r < n and not alive[r]:
                r += 1
            if l >= 0 and a[l] < size:
                alive[l] = False
                size += 1
                changed = True
            elif r < n and a[r] < size:
                alive[r] = False
                size += 1
                changed = True
        if sum(alive) == 1:
            return start + 1
    return -1
```

**java**

```java
static int bruteForce(int[] a) {
    int n = a.length;
    for (int start = 0; start < n; start++) {
        boolean[] alive = new boolean[n];
        Arrays.fill(alive, true);
        long size = a[start];
        int cur = start;
        boolean changed = true;
        while (changed) {
            changed = false;
            int l = cur - 1;
            while (l >= 0 && !alive[l]) l--;
            int r = cur + 1;
            while (r < n && !alive[r]) r++;
            if (l >= 0 && a[l] < size) { alive[l] = false; size++; changed = true; }
            else if (r < n && a[r] < size) { alive[r] = false; size++; changed = true; }
        }
        int aliveCount = 0;
        for (boolean b : alive) if (b) aliveCount++;
        if (aliveCount == 1) return start + 1;
    }
    return -1;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    int n = a.size();
    for (int start = 0; start < n; start++) {
        vector<bool> alive(n, true);
        long long size = a[start];
        int cur = start;
        bool changed = true;
        while (changed) {
            changed = false;
            int l = cur - 1;
            while (l >= 0 && !alive[l]) l--;
            int r = cur + 1;
            while (r < n && !alive[r]) r++;
            if (l >= 0 && a[l] < size) { alive[l] = false; size++; changed = true; }
            else if (r < n && a[r] < size) { alive[r] = false; size++; changed = true; }
        }
        int aliveCount = count(alive.begin(), alive.end(), true);
        if (aliveCount == 1) return start + 1;
    }
    return -1;
}
```

### Why the code is written this way

- Every possible starting piranha is simulated directly, matching the problem's exact eating rules.
- The simulation tracks which piranhas remain alive and the current size of the growing piranha.
- This approach correctly finds a dominant piranha when 1 exists, but repeats a full simulation from scratch for every starting position.

---

## Analyze the Brute Force

Since every possible starting piranha triggers its own full simulation of up to n eating moves, this approach takes time proportional to n squared in the worst case, which becomes far too slow once n reaches up to 3*10^5, especially since only piranhas already at the maximum size could ever succeed, making most starting positions entirely unnecessary to simulate.

> **Time and Space Complexity**
> 
> Time: O(n^2) in the worst case, from simulating the full eating process for every starting position.  
> Space: O(n), for tracking which piranhas remain alive during each simulation.

This motivates checking only the piranhas already at the maximum size, and only their immediate neighbors, rather than simulating from every position.

---

## Optimize the Solution

Find the maximum size in the array. If every piranha shares this maximum size, no dominant piranha can exist. Otherwise, scan through every position holding the maximum size, checking whether its immediate left or right neighbor is strictly smaller, and return the first such position found.

![Checking only the immediate neighbors of maximum-sized piranhas replaces simulating the full eating process from every starting position.](../images/cf-1433c-dominant-piranha/1786444821890-103677906.png)

*Checking only the immediate neighbors of maximum-sized piranhas replaces simulating the full eating process from every starting position.*

- Read the array of piranha sizes.
- Find the maximum size value across the whole array.
- If every piranha equals this maximum size, output -1.
- Otherwise, scan through the array, checking each position holding the maximum size.
- For each such position, check whether its immediate left or right neighbor is strictly smaller than the maximum.
- Output the 1-indexed position of the first one found that satisfies this condition.

---

## Optimized Solution

### Dry run for sizes [4, 4, 5, 4]

The maximum size here is 5, occurring only at the third position. Checking its immediate left neighbor, size 4, which is strictly smaller than 5, confirms this position qualifies immediately, giving the answer 3, since this piranha can eat leftward, then rightward, dominating the entire row.

### Why This Works

Since no piranha can ever eat something at least as large as itself, only piranhas already at the global maximum size can ever take a first bite against a piranha smaller than the current maximum, ruling out every smaller piranha immediately. Among maximum-sized piranhas, having an immediate neighbor strictly smaller guarantees a first successful bite, after which the piranha's size strictly exceeds every remaining piranha in the row, since it was already tied for the largest and just grew further, letting it continue eating in either direction without ever encountering a piranha it cannot consume.

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    mx = max(a)
    if all(v == mx for v in a):
        return -1
    for i in range(n):
        if a[i] == mx:
            if i > 0 and a[i - 1] < mx:
                return i + 1
            if i < n - 1 and a[i + 1] < mx:
                return i + 1
    return -1
```

**java**

```java
static int solve(int[] a) {
    int n = a.length;
    int mx = Arrays.stream(a).max().getAsInt();
    boolean allEqual = true;
    for (int v : a) if (v != mx) allEqual = false;
    if (allEqual) return -1;
    for (int i = 0; i < n; i++) {
        if (a[i] == mx) {
            if (i > 0 && a[i - 1] < mx) return i + 1;
            if (i < n - 1 && a[i + 1] < mx) return i + 1;
        }
    }
    return -1;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    int n = a.size();
    int mx = *max_element(a.begin(), a.end());
    bool allEqual = all_of(a.begin(), a.end(), [&](int v) { return v == mx; });
    if (allEqual) return -1;
    for (int i = 0; i < n; i++) {
        if (a[i] == mx) {
            if (i > 0 && a[i - 1] < mx) return i + 1;
            if (i < n - 1 && a[i + 1] < mx) return i + 1;
        }
    }
    return -1;
}
```

---

## Further Optimization (If Possible)

Since every piranha must be examined at least once to find the maximum size and to check the neighbor condition, this single pass already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every piranha must be checked at least once to determine the maximum size, so no approach can examine fewer than n piranhas.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate from every starting piranha) | O(n^2) | O(n), for tracking alive piranhas per simulation | Too slow for the given constraints, though simple to reason about. |
| Maximum value with a neighbor check | O(n) | O(1), beyond the input array | The expected and correct approach, exploiting the maximum-size requirement directly. |

---

## Key Takeaways

The core idea is that only the largest values in an array can ever serve as a starting point for a growth-based domination process, and that a single local check, an immediate smaller neighbor, is enough to guarantee unstoppable growth once that first move is made.

### Common Mistakes

- Checking piranhas that are not at the maximum size, when only maximum-sized piranhas can ever succeed.
- Forgetting the special case where every piranha shares the same size, which always results in no dominant piranha.
- Assuming a maximum-sized piranha without any smaller immediate neighbor might still dominate through some indirect path, when no such path can exist.
- Returning a 0-indexed position instead of the required 1-indexed position.

### Edge Cases

| Case | Detail |
|---|---|
| Exactly 2 piranhas of different sizes | Correctly handled, since the larger one always has the smaller one as an immediate neighbor. |
| The maximum size occurring at only 1 position with both smaller neighbors around it | Correctly handled, since either neighbor check succeeds immediately. |
| A long plateau of maximum-sized piranhas in the middle of the array | Correctly handled, since the plateau's own boundary positions have a smaller neighbor just outside it. |
| Every piranha sharing the exact same size | Correctly handled, giving -1 since no piranha ever has a smaller neighbor to eat. |

### Interview Tips

This problem rewards recognizing that a seemingly complex, unbounded simulation reduces to a simple local check once the key structural insight, that only maximum-sized elements can ever matter, is identified. Clearly explaining why a single smaller neighbor guarantees unstoppable future growth demonstrates strong greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a piranha could eat a neighbor of equal size too, not just strictly smaller, think about how that would change which positions qualify and potentially make every array dominate-able.  
>   
> If they say what if eating did not increase size at all, think about how domination would then require every remaining piranha to already be smaller from the very start.  
>   
> If they say can you find every dominant piranha, not just 1, think about applying the same neighbor check to every maximum-sized position instead of stopping at the first success.

### Interview Follow up Questions

- How would the solution change if a piranha could also eat neighbors of equal size?
- How would you find every dominant piranha in the row, not just report 1?
- What would change if eating increased size by some amount other than exactly 1?
- How would you adapt this approach if piranhas were arranged in a circle instead of a row?

### Pattern Connections

- Maximum value with a local neighbor check, a recurring technique whenever only extremal elements can ever succeed at a growth-based process.
- Greedy first-move sufficiency, a widely useful idea whenever succeeding at just 1 initial step guarantees success for every subsequent step.
- Reducing simulation problems to structural checks, a common theme whenever an unbounded process can be shown to always succeed or fail based on a simple starting condition.

> **Complexity Summary**
> 
> The maximum value with a neighbor check approach runs in O(n) time, using O(1) space beyond the input array.

---

## Final Summary

- Pattern: maximum value identification combined with a single local neighbor check.
- Core Idea: only maximum-sized piranhas can ever dominate, and having 1 immediate smaller neighbor guarantees unstoppable growth afterward.
- Time: O(n), from 1 pass to find the maximum and 1 pass to check neighbors.
- Space: O(1), beyond the input array itself.
- Most Important Observation: once a piranha strictly exceeds every remaining piranha, it can always continue eating in either direction to full domination.
- Interview Difficulty: intermediate, a clean example of reducing an unbounded simulation to a simple structural check.
- One line memory trick: find the max, check if any max position has a smaller immediate neighbor.

---

# Practice in the code editor

## Problem

There are n piranhas with sizes a_1, a_2, ..., a_n in an aquarium, numbered from left to right in the order they live.

A piranha is called dominant if it can eat all the other piranhas in the aquarium (except itself). The other piranhas do nothing while the dominant piranha eats them. The aquarium is narrow, so a piranha can only eat an adjacent piranha during one move, and it may make as many moves as it needs (or as it can). More precisely:
- piranha i can eat piranha i - 1 if it exists and a_(i-1) < a_i;
- piranha i can eat piranha i + 1 if it exists and a_(i+1) < a_i.

When piranha i eats another piranha, its size increases by one (a_i becomes a_i + 1). After a piranha is eaten, its two former neighbors become adjacent.

Find a dominant piranha, or print -1 if there is none. Codeforces accepts any dominant piranha. The tests here expect one specific answer: the smallest index i such that a_i is equal to the maximum size and at least one neighbor of i is strictly smaller than a_i. Such a piranha eats that neighbor, becomes strictly larger than everyone else, and can then eat all the others. If all sizes are equal, no piranha can eat anything and the answer is -1.

Note: the original Codeforces problem has several test cases; this version reads a single aquarium.

Input format:
The first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print the 1-based index described above, or -1 if there is no dominant piranha.

## Examples

**Example 1**

```
Input:  n = 5, a = [5,3,4,4,5]
Output: 1
```

The maximum size is 5, at positions 1 and 5. Piranha 1 has a smaller neighbor (3), so it eats it and grows to 6, then eats 4, 4 and 5 in turn. It is the smallest such index, so the answer is 1.
**Example 2**

```
Input:  n = 4, a = [4,4,4,4]
Output: -1
```

All piranhas have the same size, so no piranha can eat any neighbor. The answer is -1.
**Example 3**

```
Input:  n = 4, a = [4,4,5,4]
Output: 3
```

Piranha 3 has the maximum size 5 and smaller neighbors, so it can eat everyone. The answer is 3.

## Constraints

- `2 <= n <= 3 * 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Only a piranha already at the array's maximum size can ever dominate.

</details>

<details><summary>Hint 2</summary>

Among maximum-sized piranhas, check if any has an immediate neighbor strictly smaller.

</details>

<details><summary>Hint 3</summary>

If every piranha shares the same size, no dominant piranha exists.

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
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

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
for (let i = 0; i < t; i++) {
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
5 3 4 4 5
```

Expected output:

```
1
```
**Test 2**

Input:

```
4
4 4 4 4
```

Expected output:

```
-1
```

