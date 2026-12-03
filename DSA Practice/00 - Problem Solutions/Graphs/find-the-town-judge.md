# Find the Town Judge

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: graph · Category: Graphs

> Brute force to optimized: scanning the trust list per candidate versus a single combined pass building two count arrays.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-the-town-judge  
Code editor: https://algorithmxlr8.io/solve-dsa/find-the-town-judge

## 1. Problem Statement

**Problem Summary:** In a town of n people labeled 1 to n, given a list of trust pairs [a, b] meaning person a trusts person b, find the town judge: the one person trusted by EVERYONE else but who trusts NO ONE. Return their label, or -1 if no such person exists.

![](../images/find-the-town-judge/1785434600691-223237217.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, trust pairs |
| Output | The town judge's label, or -1 |
| Key Insight | Track two counts per person: how many people they trust (must be exactly 0), and how many trust them (must be exactly n-1) |
| Constraints | Up to 1000 people |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "One person trusted by everyone, trusting no one" | This is exactly a directed graph in/out-degree problem: the judge has in-degree n-1 and out-degree 0 |

---

## 3. Understand the Problem

Model trust as a directed edge from a to b. The town judge is exactly the person with OUT-DEGREE 0 (trusts no one) and IN-DEGREE n-1 (trusted by every other person). Tracking these two counts for every person in a single pass over the trust list directly identifies the judge, if one exists.

> **Analogy: Finding a Universally Respected Referee Who Answers to No One**
> 
> Picture a group where certain people vouch for others. The one person everyone else vouches for, but who vouches for no one themselves, would be a natural, universally trusted referee, identifiable by simply counting how many vouch for each person and how many each person vouches for.

![](../images/find-the-town-judge/1785434602581-194940168.png)

*Track two counts per person: trusts (must be 0) and trusted-by (must be n-1)*

---

## 4. Understand with Examples

### Example: n=2, trust=[[1,2]]

Result: 2 (person 2 is trusted by person 1 and trusts no one).

### Example: n=3, trust=[[1,3],[2,3],[3,1]]

Result: -1 (person 3 trusts person 1, so person 3 cannot be the judge, and no valid judge exists).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The judge must have OUT-DEGREE exactly 0 (trusts no one), since a true judge answers to nobody.  
>   
> Observation 2: The judge must have IN-DEGREE exactly n-1 (trusted by every other one of the n-1 other people).  
>   
> Observation 3: Both of these counts can be tracked simultaneously in a SINGLE pass over the trust list, incrementing an out-count for the truster and an in-count for the trustee on every pair.  
>   
> Observation 4: After this single pass, checking every person for out-count 0 and in-count n-1 directly identifies the judge, if one exists; if no person satisfies both conditions, return -1.

This leads to a single pass building two count arrays (trusts given, trusts received), then a scan checking both conditions.

---

## 6. Brute Force Solution

For each candidate person, scan the ENTIRE trust list twice: once to check they trust no one, and once to count how many people trust them.

**python**

```python
def find_judge_brute(n, trust):
    for candidate in range(1, n + 1):
        trusts_someone = any(a == candidate for a, b in trust)     # scan once
        trusted_by_count = sum(1 for a, b in trust if b == candidate)  # scan again
        if not trusts_someone and trusted_by_count == n - 1:
            return candidate
    return -1
```

**java**

```java
// Conceptually: for each candidate person, scan the entire trust list
// twice, once to check they trust no one and once to count how many
// trust them. Correct, but this repeats redundant full scans for every
// single candidate, costing O(n times trust.length) overall.
```

### Why the code is written this way

- Scanning the trust list per candidate directly checks the definition for each person.
- This repeats redundant full scans for every candidate, costing O(n times trust length); a single combined pass building both counts avoids all this repetition.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times trust.length).  
> **Space:** O(1) extra per candidate check.

**Limitation:** a single pass over trust, building both count arrays simultaneously, computes everything needed in one linear scan.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize two arrays, trustCount and trustedByCount, both of size n+1, all zeros. For each pair [a, b] in trust, increment trustCount[a] (a trusts someone) and trustedByCount[b] (b is trusted by someone). After this single pass, scan every person from 1 to n; return the first one with trustCount equal to 0 AND trustedByCount equal to n-1. If none qualifies, return -1.

Use a single pass building two count arrays, then a single scan checking both conditions.

---

## 9. Optimized Solution

### Dry run for n=2, trust=[[1,2]]

| Person | trustCount | trustedByCount | Judge? |
|---|---|---|---|
| 1 | 1 (trusts 2) | 0 | no, trusts someone |
| 2 | 0 | 1 (trusted by 1, equals n-1=1) | YES |

**python**

```python
def find_judge(n, trust):
    trust_count = [0] * (n + 1)
    trusted_by_count = [0] * (n + 1)
    for a, b in trust:
        trust_count[a] += 1                                    # a trusts someone
        trusted_by_count[b] += 1                                 # b is trusted by someone
    for i in range(1, n + 1):
        if trust_count[i] == 0 and trusted_by_count[i] == n - 1:
            return i
    return -1
```

**java**

```java
public class Main {
    static int findJudge(int n, int[][] trust) {
        int[] trustCount = new int[n + 1];
        int[] trustedByCount = new int[n + 1];
        for (int[] t : trust) {
            trustCount[t[0]]++;                                        // a trusts someone
            trustedByCount[t[1]]++;                                       // b is trusted by someone
        }
        for (int i = 1; i <= n; i++) {
            if (trustCount[i] == 0 && trustedByCount[i] == n - 1) return i;
        }
        return -1;
    }
}
```

**cpp**

```cpp
int findJudge(int n, vector<vector<int>>& trust) {
    vector<int> trustCount(n + 1, 0), trustedByCount(n + 1, 0);
    for (auto& t : trust) {
        trustCount[t[0]]++;                                             // a trusts someone
        trustedByCount[t[1]]++;                                            // b is trusted by someone
    }
    for (int i = 1; i <= n; i++) {
        if (trustCount[i] == 0 && trustedByCount[i] == n - 1) return i;
    }
    return -1;
}
```

### Why This Works

Building both count arrays in a single combined pass correctly captures every person's out-degree (trustCount, how many they trust) and in-degree (trustedByCount, how many trust them) simultaneously; the town judge, by definition, is the unique person with out-degree exactly 0 and in-degree exactly n-1, directly identified by a single final scan checking both conditions together.

> **Time and Space Complexity**
> 
> **Time:** O(n plus trust.length).  
> **Space:** O(n) for the two count arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan trust list twice per candidate | O(n times trust.length) | O(1) extra per check | Correct, but redundant repeated scans. |
| Single pass building two count arrays | O(n plus trust.length) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Find the Town Judge is a clean introduction to directed graph in-degree/out-degree reasoning, expressed in an approachable, non-graph-labeled way.

### Common Mistakes

- Forgetting the judge must have out-degree EXACTLY 0, not just a low trust count.
- Off-by-one errors comparing trustedByCount against n instead of n-1 (the judge does not need to be trusted by themselves).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1, no trust pairs | The single person is trivially the judge (trusted by 0 = n-1 others, trusts no one). |
| Multiple people could plausibly be judges due to symmetric trust | Only a person satisfying BOTH conditions simultaneously qualifies; the problem guarantees at most one true judge exists. |

### Interview Tips

Explicitly stating "this is an in-degree/out-degree problem in disguise" demonstrates recognizing an underlying graph structure in an approachable problem framing.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"one entity trusted or referenced by everyone, referencing no one"**, think: track in-degree and out-degree per node, look for the (0, n-1) combination.

### Interview Follow-up Questions

- How would this change if MULTIPLE judges were possible, or if the trust relationships could be weighted?

### Pattern Connections

- Course Schedule and other directed graph in-degree/out-degree problems.

> **Complexity Summary**
> 
> The per-candidate scanning approach costs O(n times trust.length); the single combined pass costs O(n plus trust.length), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** directed graph in-degree/out-degree tracking, in a single combined pass.
- **Core Idea:** the judge has out-degree exactly 0 and in-degree exactly n-1.
- **Time:** O(n times trust.length) for the brute force, O(n plus trust.length) for the optimized approach.
- **Space:** O(1) extra per candidate for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** this is an in-degree/out-degree problem, just not labeled as a graph explicitly.
- **Interview Difficulty:** a foundational, easy graph-adjacent counting problem.
- **One line memory trick:** out-degree 0, in-degree n-1.

---

# Practice in the code editor

## Problem

In a town, there are n people labeled from 1 to n. There is a rumor that one of these people is secretly the town judge.

If the town judge exists, then:
- The town judge trusts nobody.
- Everybody (except for the town judge) trusts the town judge.
- There is exactly one person that satisfies the first two properties.

You are given an array trust where trust[i] = [a_i, b_i] representing that the person labeled a_i trusts the person labeled b_i. If a trust relationship does not exist in the trust array, then such a trust relationship does not exist. Trust is not transitive: if a trusts b and b trusts c, that does not mean a trusts c.

Return the label of the town judge if the town judge exists and can be identified, or return -1 otherwise. When n = 1 and there are no trust pairs, person 1 is the judge.

Input format: the first line contains two integers n and m, where m is the number of trust pairs (m can be 0). Each of the next m lines contains two integers a and b, meaning person a trusts person b.

Output format: print a single integer, the label of the town judge, or -1.

## Examples

**Example 1**

```
Input:  n = 2, trust = [[1,2]]
Output: 2
```

Person 1 trusts person 2 and person 2 trusts nobody, so person 2 is trusted by everyone else and is the town judge.
**Example 2**

```
Input:  n = 3, trust = [[1,3],[2,3],[3,1]]
Output: -1
```

Person 3 is trusted by persons 1 and 2, but person 3 trusts person 1, so person 3 cannot be the judge. Nobody else is trusted by everyone else, so there is no judge.

## Constraints

- `1 <= n <= 1000`
- `0 <= trust.length <= 10^4`
- `trust[i].length == 2`
- `All the pairs of trust are unique`
- `a_i != b_i`
- `1 <= a_i, b_i <= n`

## Hints

<details><summary>Hint 1</summary>

Track two counts per person: trusts given and trusts received.

</details>

<details><summary>Hint 2</summary>

The judge has trusts-given equal to 0.

</details>

<details><summary>Hint 3</summary>

The judge has trusts-received equal to n-1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 1
1 2
```

Expected output:

```
2
```

