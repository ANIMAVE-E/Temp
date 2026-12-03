# BerSU Ball

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, sorting, two-pointers · Category: Greedy

> Match boys and girls into pairs whose dancing skill levels differ by at most 1, maximizing the total number of pairs formed, using a greedy 2 pointer sweep over sorted skill levels.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-489b-bersu-ball  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-489b-bersu-ball

## Problem Statement

A group of boys and a group of girls are attending a ball, each with a known individual dancing skill level. A boy and girl can be paired together only if their dancing skill levels differ by at most 1. Every boy and every girl can be part of at most 1 pair. Determine the maximum possible number of pairs that can be formed.

![Pairing boys and girls into couples whose dancing skill levels differ by at most 1, maximizing the total number of pairs formed.](../images/cf-489b-bersu-ball/1786357152523-761526381.png)

*Pairing boys and girls into couples whose dancing skill levels differ by at most 1, maximizing the total number of pairs formed.*

| Field | Detail |
|---|---|
| Problem Summary | Match boys and girls into pairs whose dancing skill levels differ by at most 1, maximizing the total number of pairs formed. |
| Input | The dancing skill levels of every boy and the dancing skill levels of every girl. |
| Output | The maximum possible number of valid pairs that can be formed. |
| Constraints | Both groups contain at most 100 individuals, with skill levels bounded within a small fixed range. |
| Requirements | Every individual can be part of at most 1 pair, and a pair is only valid if the 2 skill levels differ by at most 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy 2 pointer matching over sorted sequences, pairing the smallest currently unmatched elements from each group whenever their values are close enough. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, Two Pointers |
| Interview Focus | Recognizing that sorting both groups first allows a simple 2 pointer sweep to greedily form the maximum number of valid pairs, always advancing whichever pointer currently points to the smaller, definitively unmatchable value. |

---

## Understand the Problem

Once both groups are sorted by skill level, the smallest available boy and the smallest available girl are the best candidates to consider pairing first, since delaying either of them can only ever make matching harder, never easier, as the remaining values only grow larger further along in each sorted sequence. If the 2 smallest available values are close enough to form a valid pair, matching them immediately is always safe. If 1 of them is too small to match the other, that smaller value can never match anything remaining later either, since all later values in the other group are even larger, meaning that individual should simply be skipped.

> **A Simple Way to Picture This**
> 
> Picture both groups lined up from lowest skill to highest skill. Walking through both lines together, matching the front 2 people whenever they are close enough, and otherwise moving forward in whichever line currently has the smaller, unmatchable value, builds the maximum number of pairs.

---

## Understand with Examples

### Example: boys with skills 1, 4, 6, 2 and girls with skills 5, 1, 5, 7, 9

Sorting gives boys as 1, 2, 4, 6 and girls as 1, 1, 5, 5, 7, wait actual girls sorted are 1, 5, 5, 7, 9. The smallest boy, 1, matches the smallest girl, 1, since their difference is 0. The next smallest boy, 2, cannot match the next smallest girl, 5, since their difference of 3 exceeds 1, so this boy is skipped since no later girl will be any closer. The next boy, 4, matches girl 5 with a difference of 1. The last boy, 6, also matches the next girl, 5, with a difference of 1, giving a total of 3 successful pairs.

![Sweeping through both sorted sequences together, matching close values and skipping definitively unmatchable smaller values, builds the maximum number of pairs.](../images/cf-489b-bersu-ball/1786357154493-844181132.png)

*Sweeping through both sorted sequences together, matching close values and skipping definitively unmatchable smaller values, builds the maximum number of pairs.*

### Example: boys with skills 1, 1, 1, 1, 1 and girls with skills 1, 2, 3

The first boy matches the first girl, both at skill 1, a difference of 0. The second boy matches the second girl, at skill 2, a difference of 1. The third boy cannot match the third girl, at skill 3, since their difference of 2 exceeds 1, and since all remaining boys also have skill 1, none of them can match this girl either, leaving a final total of 2 successful pairs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: sorting both groups by skill level allows the smallest currently unmatched values from each group to always be considered first.  
>   
> Observation 2: if the 2 smallest currently unmatched values are close enough to form a valid pair, matching them immediately never harms the final outcome, since no other individual could possibly benefit more from either of these 2 specific values.  
>   
> Observation 3: if the smallest currently unmatched value from 1 group is too small to match the smallest currently unmatched value from the other group, it can never match any larger value from that other group either, since the difference would only grow.  
>   
> Observation 4: in that case, the unmatchable smaller value should simply be skipped, moving forward in its own group.  
>   
> Observation 5: repeating this process until either group is fully exhausted produces the maximum possible number of valid pairs.

![Always matching the 2 smallest currently unmatched values when possible, and otherwise skipping the definitively unmatchable smaller one, correctly maximizes the total pair count.](../images/cf-489b-bersu-ball/1786357156382-249716581.png)

*Always matching the 2 smallest currently unmatched values when possible, and otherwise skipping the definitively unmatchable smaller one, correctly maximizes the total pair count.*

This turns the problem into a straightforward 2 pointer sweep over both sorted sequences, always making the locally optimal choice at each step.

---

## Brute Force Solution

A brute force approach might try every possible way of selecting subsets of boys and girls and matching them together, checking every possible pairing arrangement to find the one that produces the most valid pairs, but the number of possible pairing arrangements grows explosively even for fairly small group sizes.

### Step by step algorithm

- Consider every possible way of matching individual boys to individual girls, respecting that every person can be used at most once.
- For each considered matching arrangement, count how many of the formed pairs have skill levels differing by at most 1.
- Keep track of the best count of valid pairs found across every considered matching arrangement.
- Report the best count found once every arrangement has been considered.

![Trying every possible matching arrangement between boys and girls becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-489b-bersu-ball/1786357158016-143798963.png)

*Trying every possible matching arrangement between boys and girls becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(boys, girls):
    m = len(girls)
    used_girls = [False] * m
    best = 0

    def recurse(idx, count):
        nonlocal best
        if idx == len(boys):
            best = max(best, count)
            return
        recurse(idx + 1, count)
        for j in range(m):
            if not used_girls[j] and abs(boys[idx] - girls[j]) <= 1:
                used_girls[j] = True
                recurse(idx + 1, count + 1)
                used_girls[j] = False

    recurse(0, 0)
    return best
```

**java**

```java
static int bruteForce(int[] boys, int[] girls) {
    // Recursively try matching or skipping each boy against every
    // available girl, tracking the best count of valid pairs found.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& boys, vector<int>& girls) {
    // Recursively try matching or skipping each boy against every
    // available girl, tracking the best count of valid pairs found.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every boy is either skipped entirely or matched against every currently available girl, guaranteeing the correct answer is eventually checked.
- The best count of valid pairs is tracked across every explored matching arrangement.
- This approach only works correctly on very small group sizes, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible matching arrangements between 2 groups grows explosively as their sizes increase, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 100 individuals per group.

> **Time and Space Complexity**
> 
> Time: grows explosively, far worse than exponentially, with the size of both groups.  
> Space: proportional to the recursion depth, though the search itself remains impractically slow regardless.

This motivates the greedy 2 pointer sweep, which processes both sorted groups in a single linear pass rather than exploring every possible matching arrangement.

---

## Optimize the Solution

Sort both groups by skill level, then sweep through both sorted sequences together using 2 pointers, matching the current pair whenever their difference is small enough, and otherwise advancing whichever pointer currently points to the smaller, definitively unmatchable value.

- Sort the boys' skill levels and the girls' skill levels independently in ascending order.
- Initialize 2 pointers, 1 for each sorted sequence, both starting at the beginning.
- While neither pointer has reached the end of its sequence, compare the 2 currently pointed at values.
- If their difference is at most 1, count a successful pair and advance both pointers.
- Otherwise, advance whichever pointer currently points to the smaller value, since it can never be matched with anything remaining in the other sequence.
- Report the final count of successful pairs once either pointer reaches the end of its sequence.

---

## Optimized Solution

### Dry run for boys with skills 1, 1, 1, 1, 1 and girls with skills 1, 2, 3

Both sequences are already sorted. The first boy, skill 1, and the first girl, skill 1, differ by 0, forming a valid pair, advancing both pointers. The next boy, skill 1, and the next girl, skill 2, differ by 1, forming another valid pair, advancing both pointers again. The next boy, skill 1, and the next girl, skill 3, differ by 2, exceeding the allowed limit, so the boy pointer advances since 1 is the smaller value. All remaining boys also have skill 1, so none of them can match the remaining girl either, and the sweep ends with a total of 2 successful pairs.

### Why This Works

Once both sequences are sorted, the smallest currently unmatched value from each group represents the best possible candidate for matching at that moment, since every other remaining value in that same group is at least as large, making it no easier to match. If the 2 smallest currently unmatched values can be paired, doing so immediately is always at least as good as any alternative, since delaying either of them only risks losing the opportunity as later values grow further apart. If 1 of them cannot be matched with the other, it cannot be matched with anything remaining in the other sequence either, since sorted order guarantees every later value only increases the difference further, justifying skipping it.

![Sweeping through both sorted sequences with 2 pointers, matching close values immediately and skipping definitively unmatchable smaller values, correctly maximizes the total pair count.](../images/cf-489b-bersu-ball/1786357160046-36911768.png)

*Sweeping through both sorted sequences with 2 pointers, matching close values immediately and skipping definitively unmatchable smaller values, correctly maximizes the total pair count.*

### Code walkthrough

**python**

```python
def solve(boys, girls):
    boys = sorted(boys)
    girls = sorted(girls)
    i = j = 0
    count = 0

    while i < len(boys) and j < len(girls):
        if abs(boys[i] - girls[j]) <= 1:
            count += 1
            i += 1
            j += 1
        elif boys[i] < girls[j] - 1:
            i += 1
        else:
            j += 1

    return count
```

**java**

```java
static int solve(int[] boys, int[] girls) {
    Arrays.sort(boys);
    Arrays.sort(girls);
    int i = 0, j = 0, count = 0;

    while (i < boys.length && j < girls.length) {
        if (Math.abs(boys[i] - girls[j]) <= 1) {
            count++;
            i++;
            j++;
        } else if (boys[i] < girls[j] - 1) {
            i++;
        } else {
            j++;
        }
    }

    return count;
}
```

**cpp**

```cpp
int solve(vector<int> boys, vector<int> girls) {
    sort(boys.begin(), boys.end());
    sort(girls.begin(), girls.end());
    int i = 0, j = 0, count = 0;

    while (i < (int)boys.size() && j < (int)girls.size()) {
        if (abs(boys[i] - girls[j]) <= 1) {
            count++;
            i++;
            j++;
        } else if (boys[i] < girls[j] - 1) {
            i++;
        } else {
            j++;
        }
    }

    return count;
}
```

---

## Further Optimization (If Possible)

Since sorting dominates the overall running time and the subsequent 2 pointer sweep visits each individual at most once, this approach is already close to the best possible given the need to compare relative skill levels across both groups.

> **Why There Is Only One Real Rule Here**
> 
> Since sorting is already required to enable the linear 2 pointer sweep, and no additional passes are needed afterward, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every matching arrangement) | Grows explosively with both group sizes | Proportional to recursion depth | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy 2 pointer sweep over sorted sequences | O(group sizes combined log of group sizes) for sorting, plus O(group sizes combined) for the sweep | O(1) additional space beyond sorting | The expected and correct approach, directly exploiting the ordering guarantees provided by sorting first. |

---

## Key Takeaways

The core idea is that sorting both groups first allows the smallest currently unmatched values to always represent the best available matching candidates, letting a simple 2 pointer sweep greedily and correctly build the maximum number of valid pairs.

### Common Mistakes

- Forgetting to sort both groups before attempting the 2 pointer sweep, which breaks the correctness of the greedy comparisons.
- Advancing the wrong pointer when a pair cannot be formed, instead of always advancing whichever pointer currently points to the smaller value.
- Forgetting to advance both pointers together after a successful match, potentially reusing an already matched individual.
- Assuming a match must always be attempted between the current pair, instead of checking the actual skill level difference first.

### Edge Cases

| Case | Detail |
|---|---|
| No individuals in 1 of the 2 groups | Correctly results in an answer of 0, since no pairs can possibly be formed. |
| Every individual across both groups sharing the exact same skill level | Correctly results in the maximum possible pair count, limited only by the smaller group's size. |
| Skill levels in both groups so far apart that no valid pair exists | Correctly results in an answer of 0. |
| Groups of significantly different sizes | Correctly bounded by the smaller group's size, since every pair consumes exactly 1 individual from each group. |

### Interview Tips

This problem rewards recognizing that sorting transforms a seemingly combinatorial matching problem into a simple, provably optimal linear sweep. Clearly explaining why skipping a definitively unmatchable smaller value never loses a better future opportunity, using a clean exchange argument, demonstrates strong greedy reasoning skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the allowed skill difference were a larger fixed value instead of exactly 1, think about how the same sorted 2 pointer sweep would directly generalize to that new allowed difference.  
>   
> If they say what if you also needed to output the actual matched pairs, not just their count, think about how the same sweep could record each successful match as it happens.  
>   
> If they say can you prove that this greedy approach is truly optimal, think through an exchange argument showing that any optimal matching can always be rearranged into the same matching this greedy sweep produces without reducing the total pair count.

### Interview Follow up Questions

- How would this approach generalize if the allowed skill difference were some other larger fixed value?
- How would you adapt this approach to also output the actual matched pairs, not just their count?
- Can you prove why this greedy 2 pointer approach is guaranteed to produce the maximum possible number of pairs?
- How would the approach need to change if individuals could be matched with more than 1 partner?

### Pattern Connections

- Greedy 2 pointer matching over sorted sequences, a widely applicable technique whenever pairing decisions benefit from processing both sides in sorted order together.
- Exchange argument reasoning, a broadly important technique for proving that a straightforward greedy choice is truly optimal.
- Bipartite matching under a simple compatibility rule, a common problem shape that often admits a much faster greedy solution when the compatibility rule is based on sorted numeric closeness.

> **Complexity Summary**
> 
> The greedy 2 pointer sweep runs in time dominated by sorting both groups, followed by a single linear pass, using only O(1) additional space beyond the sort itself.

---

## Final Summary

- Pattern: greedy 2 pointer matching over sorted sequences.
- Core Idea: sort both groups, then sweep together, matching close values immediately and skipping definitively unmatchable smaller values.
- Time: dominated by sorting both groups, followed by a single linear sweep.
- Space: O(1) additional space beyond the sort itself.
- Most Important Observation: a value too small to match its current counterpart can never match any larger value later in the other sorted sequence either.
- Interview Difficulty: beginner, a clean introduction to greedy 2 pointer matching over sorted sequences.
- One line memory trick: sort both sides, match close pairs immediately, and skip whichever smaller value can never catch up.

---

# Practice in the code editor

## Problem

The Berland State University is hosting a ballroom dance. n boys and m girls are already rehearsing. Several boy and girl pairs will be invited to the ball, but the dancing skills of the two partners in each pair must differ by at most one.

For every boy you know his dancing skill, and for every girl you know her dancing skill. Determine the largest possible number of pairs that can be formed. Each boy and each girl can be in at most one pair.

Hint: sort both lists. Walk through them with two pointers: if the current boy and girl differ by at most one, pair them and move both pointers, otherwise move the pointer of the one with the smaller skill. This greedy is optimal.

Input format: the first line contains an integer n, the number of boys. The second line contains n integers a_1, a_2, ..., a_n, the skills of the boys. The third line contains an integer m, the number of girls. The fourth line contains m integers b_1, b_2, ..., b_m, the skills of the girls.

Output format: print one integer, the largest possible number of pairs.

## Examples

**Example 1**

```
Input:  a = [1,4,6,2], b = [5,1,5,7,9]
Output: 3
```

Pair the boy with skill 1 with the girl with skill 1, the boy with skill 4 with a girl with skill 5, and the boy with skill 6 with the other girl with skill 5 (or the girl with skill 7). The boy with skill 2 has no partner left, so 3 pairs is the maximum.
**Example 2**

```
Input:  a = [1,2,3,4], b = [10,11,12,13]
Output: 0
```

Every girl is far more skilled than every boy, so no pair can be formed.
**Example 3**

```
Input:  a = [1,1,1,1,1], b = [1,2,3]
Output: 2
```

The girls with skills 1 and 2 can each dance with a boy of skill 1, but the girl with skill 3 differs from every boy by 2. So 2 pairs.

## Constraints

- `1 <= n, m <= 100`
- `1 <= a_i, b_j <= 100`

## Hints

<details><summary>Hint 1</summary>

Sort both groups' skill levels first.

</details>

<details><summary>Hint 2</summary>

Use two pointers, one for each sorted sequence.

</details>

<details><summary>Hint 3</summary>

Match when the difference is at most 1, otherwise advance the pointer with the smaller value.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> boys(n);
    for (auto &x : boys) cin >> x;
    int m;
    cin >> m;
    vector<int> girls(m);
    for (auto &x : girls) cin >> x;

    // Write your solution here.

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
        int[] boys = new int[n];
        for (int i = 0; i < n; i++) boys[i] = sc.nextInt();
        int m = sc.nextInt();
        int[] girls = new int[m];
        for (int i = 0; i < m; i++) girls[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    boys = list(map(int, input().split()))
    m = int(input())
    girls = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const boys = lines[1].split(' ').map(Number);
const m = parseInt(lines[2]);
const girls = lines[3].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 4 6 2
5
5 1 5 7 9
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
1 2 3 4
4
10 11 12 13
```

Expected output:

```
0
```
**Test 3**

Input:

```
5
1 1 1 1 1
3
1 2 3
```

Expected output:

```
2
```

