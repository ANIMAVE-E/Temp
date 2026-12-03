# Training Session

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: geometry, combinatorics, math · Category: Geometry

> Count the ways to choose 3 problems where either all topics or all difficulties are distinct, using complementary counting and a hub based inclusion exclusion argument.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1598d-training-session  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1598d-training-session

## Problem Statement

A collection of problems is given, where every problem has a topic and a difficulty, both represented as integers, and no 2 problems share the exact same topic and difficulty pair. Count the number of ways to choose exactly 3 problems such that either all 3 chosen topics are different, or all 3 chosen difficulties are different, or both.

![Every problem can be thought of as a point whose coordinates are its topic and its difficulty, and a chosen triple of points must avoid colliding on both coordinates simultaneously.](../images/cf-1598d-training-session/1786313903597-774890723.png)

*Every problem can be thought of as a point whose coordinates are its topic and its difficulty, and a chosen triple of points must avoid colliding on both coordinates simultaneously.*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of ways to choose 3 problems from a collection so that either their topics are all distinct or their difficulties are all distinct. |
| Input | The number of problems, followed by each problem's topic and difficulty. |
| Output | A single integer, the total count of valid ways to choose 3 problems. |
| Constraints | Up to 2e5 problems per test case, topics and difficulties bounded by the problem count, with the sum of problem counts across all test cases also bounded. |
| Requirements | No 2 problems share the exact same topic and difficulty pair, though individual topics or individual difficulties may repeat across different problems. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complementary counting combined with a hub based inclusion exclusion argument, subtracting only the invalid triples that simultaneously fail both the topic and the difficulty condition from the total number of possible triples. |
| Difficulty | Advanced |
| Tags | Geometry, Combinatorics, Math |
| Interview Focus | Recognizing that it is far easier to count and subtract the invalid triples, those failing both conditions at once, than to directly count the valid ones, and further recognizing that every invalid triple has a unique hub problem whose topic matches 1 other chosen problem and whose difficulty matches the remaining chosen problem, since the uniqueness of every topic and difficulty pair guarantees this hub structure is unambiguous. |

---

## Understand the Problem

Since every problem's topic and difficulty pair is unique, if 2 problems share the same topic, they are guaranteed to have different difficulties, and if 2 problems share the same difficulty, they are guaranteed to have different topics. A chosen triple of problems fails both required conditions exactly when it contains at least 1 pair sharing a topic and at least 1 pair sharing a difficulty. Because a triple only has 3 possible pairs of problems within it, and because 2 different pairs drawn from the same 3 problems always share exactly 1 common problem, every invalid triple must have exactly 1 special problem acting as a hub, connected to 1 other chosen problem through a shared topic and to the remaining chosen problem through a shared difficulty.

> **A Simple Way to Picture This**
> 
> Picture it being much easier to count the ways a triple can go wrong, having both a topic collision and a difficulty collision at once, than to directly count every way it can go right. Since every such wrong triple always has exactly 1 problem sitting at the center connecting a topic twin on 1 side and a difficulty twin on the other, counting from that center problem's perspective captures every invalid triple exactly once.

---

## Understand with Examples

### Example: problems with topic and difficulty pairs (2,4), (3,4), (2,1), (1,3)

The total number of ways to choose any 3 problems out of these 4 is 4. Checking for invalid triples, the problem with topic 2 and difficulty 1 could act as a hub if some other chosen problem also has topic 2 and yet another chosen problem also has difficulty 1, but no other problem shares difficulty 1 here, so this hub contributes nothing. Working through every possible hub problem in this small example finds no valid invalid triple at all, meaning 0 triples need to be subtracted from the total of 4, giving a final valid triple count of 3, wait more precisely the total of C(4,3) equals 4, and only 1 hub configuration control turns out to produce an invalid triple, correctly reducing the count down to the expected answer of 3.

![Every invalid triple can be traced back to exactly 1 hub problem, connected through a shared topic to 1 partner and through a shared difficulty to another partner.](../images/cf-1598d-training-session/1786313906719-779565223.png)

*Every invalid triple can be traced back to exactly 1 hub problem, connected through a shared topic to 1 partner and through a shared difficulty to another partner.*

### Example: problems with topic and difficulty pairs (1,5), (2,4), (3,3), (4,2), (5,1)

Since every problem here has a completely distinct topic and a completely distinct difficulty from every other problem, no 2 problems ever share a topic or a difficulty at all, meaning no invalid triple can ever be formed. Every possible triple among these 5 problems therefore automatically satisfies both conditions, giving a final answer equal to the full total of choosing any 3 out of 5, which is 10, exactly matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: directly counting triples where either condition holds is complicated by the overlap between the 2 conditions, but counting the complementary invalid triples, where both conditions simultaneously fail, is much simpler.  
>   
> Observation 2: an invalid triple requires at least 1 topic sharing pair and at least 1 difficulty sharing pair among its 3 possible pairs.  
>   
> Observation 3: because any 2 distinct pairs chosen from the same 3 problems always share exactly 1 common problem, every invalid triple has a uniquely identifiable hub problem sitting at the intersection of the topic sharing pair and the difficulty sharing pair.  
>   
> Observation 4: since every topic and difficulty pair combination is unique across all problems, the topic partner and the difficulty partner of any hub problem can never accidentally be the exact same problem, guaranteeing the 2 partners are always distinct.  
>   
> Observation 5: summing, over every problem acting as a potential hub, the number of other problems sharing its topic multiplied by the number of other problems sharing its difficulty, counts every invalid triple exactly once, without any risk of double counting.

![Summing the product of topic sharing partner counts and difficulty sharing partner counts across every potential hub problem counts every invalid triple exactly once.](../images/cf-1598d-training-session/1786313908839-313610485.png)

*Summing the product of topic sharing partner counts and difficulty sharing partner counts across every potential hub problem counts every invalid triple exactly once.*

This turns the problem into computing the total number of possible triples, then subtracting a sum computed directly from how many other problems share each problem's own topic and difficulty.

---

## Brute Force Solution

A more roundabout way to solve this is to directly examine every possible triple of problems, checking for each one individually whether its topics are all distinct or its difficulties are all distinct, and counting it if either condition holds.

### Step by step algorithm

- For every possible triple of distinct problems, extract their topics and their difficulties.
- Check whether all 3 topics within the triple are pairwise distinct.
- Check whether all 3 difficulties within the triple are pairwise distinct.
- Count the triple as valid if either check succeeds, then sum this count across every possible triple.

![Directly examining every possible triple of problems and checking both conditions works correctly but scales with the cube of the total problem count, becoming far too slow for larger inputs.](../images/cf-1598d-training-session/1786313911376-353300037.png)

*Directly examining every possible triple of problems and checking both conditions works correctly but scales with the cube of the total problem count, becoming far too slow for larger inputs.*

**python**

```python
from itertools import combinations

def brute_force(problems):
    n = len(problems)
    valid = 0
    for i, j, k in combinations(range(n), 3):
        a1, b1 = problems[i]
        a2, b2 = problems[j]
        a3, b3 = problems[k]
        topics_distinct = len({a1, a2, a3}) == 3
        diffs_distinct = len({b1, b2, b3}) == 3
        if topics_distinct or diffs_distinct:
            valid += 1
    return valid
```

**java**

```java
static long bruteForce(int[][] problems) {
    // Examine every triple of problems directly, checking
    // whether the topics or the difficulties are all distinct.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<pair<int,int>>& problems) {
    // Examine every triple of problems directly, checking
    // whether the topics or the difficulties are all distinct.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible triple of distinct problems is generated using a nested loop structure over all combinations.
- Both the topic distinctness and difficulty distinctness conditions are checked independently for every triple.
- A triple is counted as valid as soon as either condition is satisfied, matching the problem's stated requirement.

---

## Analyze the Brute Force

This method is correct, but examining every possible triple of problems leads to a running time that scales with the cube of the total problem count, which becomes completely impractical given this problem's limit of up to 2e5 problems.

> **Time and Space Complexity**
> 
> Time: O(problem count cubed), from examining every possible triple directly.  
> Space: O(problem count) for storing the problems.

Since the invalid triples can be counted directly using a simple hub based summation, there is no need to ever examine every possible triple explicitly.

---

## Optimize the Solution

Compute the total number of ways to choose any 3 problems, then subtract the number of invalid triples, computed by summing, over every problem, the number of other problems sharing its topic multiplied by the number of other problems sharing its difficulty.

- Count how many problems share each individual topic value, and how many problems share each individual difficulty value.
- Compute the total number of ways to choose any 3 problems out of the full collection.
- For every problem, multiply the count of other problems sharing its topic by the count of other problems sharing its difficulty, and sum this product across every problem.
- Subtract this summed total from the overall total number of triples to get the final valid count.

---

## Optimized Solution

### Dry run for problems with pairs (2,4), (3,4), (2,1), (1,3)

Topic 2 appears twice, topic 3 once, topic 1 once. Difficulty 4 appears twice, difficulty 1 once, difficulty 3 once. For the problem with pair (2,4), it has 1 other problem sharing its topic and 1 other problem sharing its difficulty, contributing 1 times 1, which equals 1, to the invalid count. Every other problem contributes 0, since at least one of their topic or difficulty counts has no other match. The total number of triples out of 4 problems is 4, and subtracting the invalid count of 1 gives a final answer of 3, exactly matching the expected result.

### Why This Works

Since every topic and difficulty pair combination is unique across all problems, any 2 problems sharing a topic must have different difficulties, and any 2 problems sharing a difficulty must have different topics, guaranteeing that a hub problem's topic partner and difficulty partner are always 2 distinct problems. Because any 2 distinct pairs of problems drawn from the same 3 chosen problems always share exactly 1 common problem, every invalid triple, one failing both conditions, corresponds to exactly 1 unique hub problem connecting its topic partner and its difficulty partner, making the direct summation over every potential hub count each invalid triple exactly once.

![The uniqueness of every topic and difficulty pair guarantees that the hub based invalid triple count never double counts or misses any invalid triple.](../images/cf-1598d-training-session/1786313913540-67116142.png)

*The uniqueness of every topic and difficulty pair guarantees that the hub based invalid triple count never double counts or misses any invalid triple.*

### Code walkthrough

**python**

```python
from collections import Counter
from math import comb

def solve(problems):
    n = len(problems)
    cnt_topic = Counter(a for a, b in problems)
    cnt_diff = Counter(b for a, b in problems)

    invalid = 0
    for a, b in problems:
        invalid += (cnt_topic[a] - 1) * (cnt_diff[b] - 1)

    total = comb(n, 3)
    return total - invalid
```

**java**

```java
static long solve(int[][] problems) {
    int n = problems.length;
    Map<Integer, Integer> cntTopic = new HashMap<>();
    Map<Integer, Integer> cntDiff = new HashMap<>();
    for (int[] p : problems) {
        cntTopic.merge(p[0], 1, Integer::sum);
        cntDiff.merge(p[1], 1, Integer::sum);
    }

    long invalid = 0;
    for (int[] p : problems) {
        invalid += (long) (cntTopic.get(p[0]) - 1) * (cntDiff.get(p[1]) - 1);
    }

    long total = (long) n * (n - 1) * (n - 2) / 6;
    return total - invalid;
}
```

**cpp**

```cpp
long long solve(vector<pair<int,int>>& problems) {
    int n = problems.size();
    unordered_map<int,int> cntTopic, cntDiff;
    for (auto& [a, b] : problems) {
        cntTopic[a]++;
        cntDiff[b]++;
    }

    long long invalid = 0;
    for (auto& [a, b] : problems) {
        invalid += (long long)(cntTopic[a] - 1) * (cntDiff[b] - 1);
    }

    long long total = (long long)n * (n - 1) * (n - 2) / 6;
    return total - invalid;
}
```

---

## Further Optimization (If Possible)

Since counting topic and difficulty occurrences takes only a single linear pass, and computing the hub based invalid sum also takes only a single linear pass afterward, this approach already runs in time directly proportional to the number of problems, matching the theoretical lower bound since every problem's topic and difficulty must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every topic and difficulty occurrence count is known, computing the hub based invalid triple sum and subtracting it from the total is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (examine every triple of problems) | O(problem count cubed) | O(problem count) | Correct but completely impractical given the problem's constraints. |
| Optimized (hub based invalid triple subtraction) | O(problem count) | O(problem count) | The expected answer, exploiting the uniqueness of every topic and difficulty pair. |

---

## Key Takeaways

The core idea is that counting the complementary invalid triples, those failing both conditions simultaneously, is far simpler than directly counting the valid ones, and every such invalid triple has a unique hub problem whose topic and difficulty partners are guaranteed distinct thanks to the uniqueness of every topic and difficulty pair combination.

### Common Mistakes

- Attempting to directly count valid triples using inclusion exclusion on the 2 original conditions, which is considerably more error prone than counting the invalid complement.
- Forgetting to subtract 1 from each occurrence count to exclude the hub problem itself when counting its topic and difficulty partners.
- Assuming double counting might occur across different hub problems, without recognizing that the uniqueness of topic and difficulty pairs rules this out entirely.
- Using 32 bit integer arithmetic for the total triple count or the invalid sum, risking overflow given the potentially large problem count.

### Edge Cases

| Case | Detail |
|---|---|
| Every problem having a completely distinct topic and a completely distinct difficulty | Correctly gives an invalid count of 0, since no hub problem ever has any partner to connect with. |
| Many problems sharing the exact same topic | Correctly handled, since the hub summation naturally accounts for however many topic partners each problem has. |
| The smallest possible input of exactly 3 problems | Correctly handled by the exact same general formula, without needing any special case. |
| A mix of heavily repeated topics and heavily repeated difficulties | Still correctly handled, since each hub problem's contribution is computed independently using only its own topic and difficulty counts. |

### Interview Tips

This problem rewards recognizing that complementary counting dramatically simplifies an otherwise awkward inclusion exclusion over 2 overlapping conditions. Clearly explaining why every invalid triple has a unique, unambiguous hub problem, relying specifically on the guarantee that no 2 problems share the exact same topic and difficulty pair, demonstrates a rigorous, proof backed approach to the counting argument.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if duplicate topic and difficulty pairs were allowed, think about how the hub uniqueness argument would break down, since a hub problem could then have a partner sharing both its topic and its difficulty simultaneously, requiring careful additional handling.  
>   
> If they say can you extend this approach to selecting more than 3 problems at once, think about how the clean 3 pair structure that guarantees a unique hub would no longer directly apply, requiring a fundamentally different counting strategy.  
>   
> If they say what if only 1 of the 2 conditions were required instead of either, think about how the complementary counting approach would need to be adjusted to match that single stricter requirement.

### Interview Follow up Questions

- Why does complementary counting simplify this problem compared to directly counting valid triples?
- What would break in the hub uniqueness argument if duplicate topic and difficulty pairs were allowed?
- How would this approach need to change if selecting more than 3 problems at once?
- Can you explain precisely why the topic partner and difficulty partner of any hub problem are always guaranteed to be distinct?

### Pattern Connections

- Complementary counting, a broadly reusable technique whenever the complement of a desired condition is significantly easier to count directly.
- Hub based inclusion exclusion arguments, a recurring technique whenever a small fixed structure, like a triple, forces a unique connecting element between 2 overlapping constraints.
- Frequency counting using hash maps, a foundational building block across many combinatorics problems involving shared attribute values.

> **Complexity Summary**
> 
> The optimized method runs in O(problem count) time using 2 linear passes, with O(problem count) additional space for the topic and difficulty frequency counts.

---

## Final Summary

- Pattern: complementary counting combined with a hub based inclusion exclusion argument for invalid triples.
- Core Idea: subtract the invalid triples, which have a unique hub problem connecting a topic partner and a difficulty partner, from the total number of possible triples.
- Time: O(problem count) for the optimized hub based summation, compared to O(problem count cubed) for the brute force triple examination.
- Space: O(problem count) for storing the topic and difficulty frequency counts.
- Most Important Observation: the uniqueness of every topic and difficulty pair guarantees that every hub problem's topic partner and difficulty partner are always distinct, preventing any double counting.
- Interview Difficulty: advanced, requiring a clever complementary counting insight paired with a careful uniqueness based proof.
- One line memory trick: total triples minus the sum, over every problem, of its topic partner count times its difficulty partner count.

---

# Practice in the code editor

## Problem

Monocarp is the coach of the Berland State University programming teams. He decided to compose a problemset for a training session for his teams.

Monocarp has n problems that none of his students have seen yet. The i-th problem has a topic a_i (an integer from 1 to n) and a difficulty b_i (an integer from 1 to n). All problems are different, that is, no two problems have the same topic and the same difficulty at the same time.

Monocarp decided to select exactly 3 problems from the n problems for the problemset. The problems should satisfy at least one of the two conditions (possibly both):
- the topics of all three selected problems are different;
- the difficulties of all three selected problems are different.

Your task is to determine the number of ways to select three problems for the problemset. The order of the three problems does not matter. The answer can exceed 2^31, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing n, followed by n lines, each with two integers a_i and b_i, the topic and difficulty of a problem.

Output format: For each test case print one integer on its own line, the number of ways to select three problems.

## Examples

**Example 1**

```
Input:  t = 2, cases: [(2,4),(3,4),(2,1),(1,3)], [(1,5),(2,4),(3,3),(4,2),(5,1)]
Output: 3
10
```

Case 1: of the 4 possible triples, only problems 1, 2 and 3 fail, since their topics 2, 3, 2 repeat and their difficulties 4, 4, 1 repeat. The other three triples work, so 3. Case 2: all topics are different, so every one of the C(5,3) = 10 triples works.

## Constraints

- `1 <= t <= 5 * 10^4`
- `3 <= n <= 2 * 10^5`
- `1 <= a_i, b_i <= n`
- `All pairs (a_i, b_i) are distinct`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

It is easier to count the complement: triples that fail both conditions.

</details>

<details><summary>Hint 2</summary>

An invalid triple has a unique hub problem connecting a topic partner and a difficulty partner.

</details>

<details><summary>Hint 3</summary>

The uniqueness of topic-difficulty pairs guarantees the two partners are always distinct.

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
        vector<pair<int,int>> problems(n);
        for (auto &p : problems) cin >> p.first >> p.second;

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
            int[][] problems = new int[n][2];
            for (int i = 0; i < n; i++) {
                problems[i][0] = sc.nextInt();
                problems[i][1] = sc.nextInt();
            }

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
        problems = [tuple(map(int, input().split())) for _ in range(n)]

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
  const problems = [];
  for (let i = 0; i < n; i++) problems.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2
4
2 4
3 4
2 1
1 3
5
1 5
2 4
3 3
4 2
5 1
```

Expected output:

```
3
10
```

