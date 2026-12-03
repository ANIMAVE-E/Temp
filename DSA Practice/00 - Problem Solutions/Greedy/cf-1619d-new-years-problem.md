# New Year's Problem

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, binary-search, sorting · Category: Greedy

> Maximize the minimum joy received across all friends when assigning gifts from shops, visiting at most one fewer shop than the number of friends, using greedy binary search with a two-condition feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1619d-new-years-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1619d-new-years-problem

## Problem Statement

A number of shops each offer a specific amount of joy for buying a gift for each of several friends, given as a table of joy values indexed by shop and friend. Every friend must receive exactly 1 gift, but at most 1 fewer shop than the total number of friends may actually be visited, meaning at least 1 shop must be used to buy gifts for more than 1 friend. Determine the maximum possible value of the smallest joy received across every friend.

![Choosing which shop supplies each friend's gift, visiting at most 1 fewer shop than the number of friends, to maximize the minimum joy received across everyone.](../images/cf-1619d-new-years-problem/1786361122343-482070779.png)

*Choosing which shop supplies each friend's gift, visiting at most 1 fewer shop than the number of friends, to maximize the minimum joy received across everyone.*

| Field | Detail |
|---|---|
| Problem Summary | Assign each friend a gift from some shop, visiting at most 1 fewer shop than the number of friends, maximizing the minimum joy value received across every friend. |
| Input | The number of shops, the number of friends, and the full table of joy values for every shop and friend combination. |
| Output | The maximum possible value of the minimum joy received across every friend. |
| Constraints | The combined size of the table stays large enough to require an efficient binary search based approach. |
| Requirements | Every friend must receive exactly 1 gift, and the total number of distinct shops visited must not exceed 1 fewer than the number of friends. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy binary search on the answer, checking for each candidate minimum joy value whether every friend can be satisfied while some single shop covers at least 2 friends, which together guarantee the shop budget constraint can be met. |
| Difficulty | Intermediate |
| Tags | Greedy, Binary Search, Sorting |
| Interview Focus | Recognizing that with 1 fewer shop than friends allowed, feasibility for a given threshold reduces to 2 simple checks, every friend has some shop meeting the threshold, and at least 1 shop covers 2 or more friends at that threshold, letting the answer be found through binary search on the threshold value. |

---

## Understand the Problem

Since exactly as many friends need gifts as there are, but 1 fewer shop than that count is allowed to be visited, at least 1 shop must necessarily be used to buy gifts for 2 or more friends simultaneously, since otherwise every friend would require their own separate shop, exceeding the allowed budget by exactly 1. For a candidate minimum joy threshold to be achievable, 2 conditions must both hold, every friend must have access to some shop offering at least that much joy, and at least 1 shop must offer at least that much joy to 2 or more friends at once, allowing that single shop visit to cover multiple friends and keep the total shop count within budget.

> **A Simple Way to Picture This**
> 
> Picture testing a specific minimum joy target. If every friend can reach that target somewhere, and at least 1 shop can satisfy 2 friends at that target simultaneously, then visiting that 1 shop for 2 friends and a separate shop for each remaining friend uses exactly 1 fewer shop than the friend count, fitting the allowed budget.

---

## Understand with Examples

### Example: 2 shops and 2 friends, with joy values 1 and 2 in the 1st shop, 3 and 4 in the 2nd shop

Checking a candidate threshold of 3, the 1st friend's best available joy is 3, from the 2nd shop, and the 2nd friend's best available joy is 4, also from the 2nd shop, so every friend reaches the threshold. The 2nd shop alone offers at least 3 joy to both friends simultaneously, satisfying the double coverage requirement. Since only 1 shop visit is allowed at most, using just the 2nd shop for both friends fits perfectly within budget, confirming a threshold of 3 is achievable, matching the expected result.

![Testing whether every friend reaches a candidate threshold, and whether some shop covers 2 or more friends at that threshold, determines feasibility for that candidate value.](../images/cf-1619d-new-years-problem/1786361124277-349574118.png)

*Testing whether every friend reaches a candidate threshold, and whether some shop covers 2 or more friends at that threshold, determines feasibility for that candidate value.*

### Example: 4 shops and 2 friends, with joy values increasing across shops

With 4 candidate shops offering increasing joy values to both friends, the highest achievable threshold is limited by whichever single shop provides the best simultaneous joy to both friends at once, since only 1 shop visit is allowed given the 2 friend budget of 1 shop maximum. Checking each shop's minimum joy across both friends and taking the best such minimum directly identifies the optimal achievable threshold.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since exactly 1 fewer shop than the number of friends is allowed, at least 1 shop must always be used for 2 or more friends simultaneously.  
>   
> Observation 2: for a specific candidate threshold, checking whether every friend has access to some shop meeting that threshold confirms the 1st necessary condition.  
>   
> Observation 3: checking whether at least 1 shop offers that threshold to 2 or more friends simultaneously confirms the 2nd necessary condition, allowing the shop budget to be respected.  
>   
> Observation 4: both conditions holding together are also sufficient, since the double covering shop plus 1 dedicated shop per remaining friend exactly uses the allowed shop budget.  
>   
> Observation 5: since feasibility only becomes easier as the candidate threshold decreases, and harder as it increases, binary searching over candidate threshold values correctly finds the maximum achievable one.

![Binary searching over candidate threshold values, checking both necessary conditions at each step, correctly finds the maximum achievable minimum joy value.](../images/cf-1619d-new-years-problem/1786361125894-316152797.png)

*Binary searching over candidate threshold values, checking both necessary conditions at each step, correctly finds the maximum achievable minimum joy value.*

This turns the problem into a binary search over possible threshold values, using a simple 2 condition feasibility check at each candidate value.

---

## Brute Force Solution

A brute force approach might try every possible assignment of friends to shops, checking for each assignment whether the total number of distinct shops used stays within budget, and keeping track of the best achievable minimum joy across every valid assignment found.

### Step by step algorithm

- Try every possible way of assigning each friend to some specific shop.
- For each generated assignment, count the number of distinct shops actually used.
- Discard any assignment that uses more shops than the allowed budget.
- Among every remaining valid assignment, compute the minimum joy across all friends, and keep track of the best such minimum found.

![Trying every possible assignment of friends to shops becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1619d-new-years-problem/1786361127403-254953646.png)

*Trying every possible assignment of friends to shops becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
from itertools import product

def brute_force(m, n, p):
    best = -1

    for assignment in product(range(m), repeat=n):
        shops_used = set(assignment)
        if len(shops_used) <= n - 1:
            min_joy = min(p[assignment[j]][j] for j in range(n))
            best = max(best, min_joy)

    return best
```

**java**

```java
static long bruteForce(int m, int n, long[][] p) {
    // Try every possible assignment of friends to shops directly,
    // checking shop budget and tracking the best minimum joy.
    // Omitted here for brevity, grows explosively for larger inputs.
    return -1;
}
```

**cpp**

```cpp
long long bruteForce(int m, int n, vector<vector<long long>>& p) {
    // Try every possible assignment of friends to shops directly,
    // checking shop budget and tracking the best minimum joy.
    // Omitted here for brevity, grows explosively for larger inputs.
    return -1;
}
```

### Why the code is written this way

- Every possible assignment of friends to shops is tried directly, guaranteeing the correct answer is eventually checked.
- The distinct shop count is verified against the budget before considering an assignment valid.
- This approach only works correctly on very small numbers of friends and shops, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible assignments of friends to shops grows exponentially with the number of friends, making this brute force approach completely impractical at the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: O(shop count to the power of friend count), from trying every possible assignment.  
> Space: proportional to the assignment currently being evaluated.

This motivates the greedy binary search approach, which directly checks feasibility for a candidate threshold using a simple linear pass rather than exploring every possible assignment.

---

## Optimize the Solution

Binary search over possible minimum joy threshold values. For each candidate threshold, check whether every friend has some shop meeting that threshold, and whether at least 1 shop covers 2 or more friends at that threshold, adjusting the search range based on whether both conditions hold.

- Set the binary search range from the smallest possible joy value to the largest joy value present in the table.
- For each candidate threshold considered during the search, check whether every friend has at least 1 shop offering joy at or above that threshold.
- Also check whether at least 1 shop offers joy at or above that threshold to 2 or more friends simultaneously.
- If both conditions hold, the candidate threshold is achievable, so search for potentially higher thresholds.
- If either condition fails, the candidate threshold is not achievable, so search for lower thresholds.
- Report the highest threshold value found to be achievable.

---

## Optimized Solution

### Dry run for 2 shops and 3 friends, with joy values 5, 3, 4 in the 1st shop and 2, 5, 1 in the 2nd shop

Testing a candidate threshold of 4, every friend's best available joy across both shops is checked, the 1st friend can reach 5, the 2nd friend can reach 5, and the 3rd friend can reach 4, so every friend meets the threshold. The 1st shop offers at least 4 joy to both the 1st and 3rd friends simultaneously, satisfying the double coverage requirement. Testing a threshold of 5 fails, since the 3rd friend's best available joy is only 4, falling short. The binary search correctly converges on 4 as the maximum achievable threshold, exactly matching the expected result.

### Why This Works

Since exactly 1 fewer shop than the number of friends is allowed, some shop must always cover at least 2 friends simultaneously for any assignment to fit within budget, making this condition necessary. Combined with every friend having access to some shop meeting the threshold, these 2 conditions are also sufficient, since the double covering shop can handle 2 friends in a single visit, while every other friend can be assigned their own dedicated shop, using exactly 1 fewer shop than the total friend count. Since feasibility only becomes harder as the threshold increases, binary search correctly and efficiently finds the maximum achievable value.

![Checking both necessary and sufficient conditions at each candidate threshold, combined with binary search, correctly finds the maximum achievable minimum joy.](../images/cf-1619d-new-years-problem/1786361129014-722976515.png)

*Checking both necessary and sufficient conditions at each candidate threshold, combined with binary search, correctly finds the maximum achievable minimum joy.*

### Code walkthrough

**python**

```python
def solve(m, n, p):
    def feasible(alpha):
        for j in range(n):
            if max(p[i][j] for i in range(m)) < alpha:
                return False
        for i in range(m):
            count = sum(1 for j in range(n) if p[i][j] >= alpha)
            if count >= 2:
                return True
        return False

    lo, hi = 1, max(max(row) for row in p)
    answer = 0

    while lo <= hi:
        mid = (lo + hi) // 2
        if feasible(mid):
            answer = mid
            lo = mid + 1
        else:
            hi = mid - 1

    return answer
```

**java**

```java
static long solve(int m, int n, long[][] p) {
    long lo = 1, hi = 0;
    for (long[] row : p) for (long v : row) hi = Math.max(hi, v);
    long answer = 0;

    while (lo <= hi) {
        long mid = lo + (hi - lo) / 2;
        if (feasible(m, n, p, mid)) {
            answer = mid;
            lo = mid + 1;
        } else {
            hi = mid - 1;
        }
    }
    return answer;
}

static boolean feasible(int m, int n, long[][] p, long alpha) {
    for (int j = 0; j < n; j++) {
        long best = 0;
        for (int i = 0; i < m; i++) best = Math.max(best, p[i][j]);
        if (best < alpha) return false;
    }
    for (int i = 0; i < m; i++) {
        int count = 0;
        for (int j = 0; j < n; j++) if (p[i][j] >= alpha) count++;
        if (count >= 2) return true;
    }
    return false;
}
```

**cpp**

```cpp
bool feasible(int m, int n, vector<vector<long long>>& p, long long alpha) {
    for (int j = 0; j < n; j++) {
        long long best = 0;
        for (int i = 0; i < m; i++) best = max(best, p[i][j]);
        if (best < alpha) return false;
    }
    for (int i = 0; i < m; i++) {
        int count = 0;
        for (int j = 0; j < n; j++) if (p[i][j] >= alpha) count++;
        if (count >= 2) return true;
    }
    return false;
}

long long solve(int m, int n, vector<vector<long long>>& p) {
    long long lo = 1, hi = 0;
    for (auto& row : p) for (auto v : row) hi = max(hi, v);
    long long answer = 0;

    while (lo <= hi) {
        long long mid = lo + (hi - lo) / 2;
        if (feasible(m, n, p, mid)) {
            answer = mid;
            lo = mid + 1;
        } else {
            hi = mid - 1;
        }
    }
    return answer;
}
```

---

## Further Optimization (If Possible)

Since each feasibility check examines the entire table once, and binary search requires only a logarithmic number of such checks relative to the range of possible joy values, this approach already runs efficiently given the problem's constraints.

> **Why There Is Only One Real Rule Here**
> 
> Since each feasibility check must examine the full table at least once to verify both conditions, and binary search minimizes the number of such checks needed, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every friend to shop assignment) | O(shop count to the power of friend count) | Proportional to assignment size | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy binary search with 2 condition feasibility check | O(table size times log of maximum joy value) | O(1) additional space beyond the table itself | The expected and correct approach, directly exploiting the monotonic nature of feasibility as the threshold changes. |

---

## Key Takeaways

The core idea is that with exactly 1 fewer shop than friends allowed, at least 1 shop must always cover 2 or more friends simultaneously, and checking this alongside every friend individually reaching a candidate threshold gives a simple, monotonic feasibility test suitable for binary search.

### Common Mistakes

- Forgetting that the double coverage condition, some shop reaching 2 or more friends, is required alongside every friend individually reaching the threshold.
- Using a linear search over candidate thresholds instead of binary search, missing the efficiency benefit of the monotonic feasibility property.
- Forgetting to verify feasibility is indeed monotonic before applying binary search, which is essential for the technique to work correctly.
- Computing each friend's best available joy incorrectly, scanning the wrong dimension of the joy table.

### Edge Cases

| Case | Detail |
|---|---|
| Exactly 2 friends | Correctly reduces to finding the best single shop's minimum joy across both friends, since only 1 shop visit is allowed. |
| A shop offering high joy to every single friend simultaneously | Correctly identified as satisfying the double coverage condition easily. |
| No shop ever offering high joy to more than 1 friend at any threshold | Correctly results in feasibility failing for any threshold above the smallest achievable value. |
| Every friend having wildly different best achievable joy values | Correctly bounded by the smallest of these values as an upper limit on the final answer. |

### Interview Tips

This problem rewards recognizing that a resource budget constraint, 1 fewer shop than friends, translates directly into a simple pigeonhole based necessary condition, which combined with individual feasibility becomes both necessary and sufficient. Clearly explaining why binary search applies here, due to feasibility only ever becoming harder as the threshold increases, demonstrates strong problem structuring skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the shop budget were reduced further, allowing even fewer visits, think about how the double coverage condition would need to generalize to requiring multiple shops each covering several friends simultaneously.  
>   
> If they say what if you also needed to output the actual shop assignment achieving the optimal threshold, think about how the feasibility check already identifies which shop provides double coverage and which shops serve each remaining friend.  
>   
> If they say can you solve this without binary search, think about whether sorting all the table values and using a specialized scanning technique could locate the answer directly.

### Interview Follow up Questions

- How would this approach need to change if the shop visit budget were reduced even further below n minus 1?
- How would you adapt this approach to also output the actual optimal shop assignment for every friend?
- Why is feasibility guaranteed to be monotonic with respect to the candidate threshold value?
- Can you think of an approach that avoids binary search entirely by directly sorting the table values?

### Pattern Connections

- Greedy binary search on the answer, an extremely common technique whenever a maximization or minimization objective exhibits a monotonic feasibility property.
- Pigeonhole based necessary conditions, a foundational technique for deriving simple feasibility checks under resource budget constraints.
- Combining necessary and sufficient conditions into a single feasibility check, a key skill for correctly applying binary search on the answer.

> **Complexity Summary**
> 
> The greedy binary search approach runs in O(table size times log of maximum joy value) time, using O(1) additional space beyond the table itself.

---

## Final Summary

- Pattern: greedy binary search on the answer, using a 2 condition feasibility check.
- Core Idea: with 1 fewer shop than friends allowed, feasibility requires every friend reaching the threshold plus at least 1 shop covering 2 or more friends simultaneously.
- Time: O(table size times log of maximum joy value), from binary search combined with a linear feasibility check.
- Space: O(1) additional space beyond the joy table itself.
- Most Important Observation: the shop budget constraint always forces at least 1 shop to cover multiple friends, making this a necessary and sufficient condition alongside individual friend feasibility.
- Interview Difficulty: intermediate, combining binary search with a clean pigeonhole based feasibility insight.
- One line memory trick: binary search the threshold, requiring every friend reachable and some shop covering at least 2 friends at once.

---

# Practice in the code editor

## Problem

Vlad has n friends, and for each of them he wants to buy one gift for the New Year.

There are m shops in the city, and in each of them he can buy a gift for any of his friends. If the j-th friend (1 <= j <= n) receives a gift bought in the shop with number i (1 <= i <= m), the friend receives p_{ij} units of joy. The rectangular table p is given in the input.

Vlad has time to visit at most n - 1 shops (where n is the number of friends). He chooses which shops he will visit and for which friends he buys gifts in each of them. In one shop he can buy any number of gifts.

Let the j-th friend receive a_j units of joy from Vlad's gift, and let alpha = min{a_1, a_2, ..., a_n}. Vlad's goal is to buy gifts so that alpha is as large as possible. In other words, he wants to maximize the minimum joy among his friends. Each friend must receive exactly one gift.

For example, let m = 2 and n = 2, with p_11 = 1, p_12 = 2 in the first shop and p_21 = 3, p_22 = 4 in the second shop. Then Vlad can visit only the second shop and buy gifts there for both friends, with joys 3 and 4, so alpha = min{3, 4} = 3.

Help Vlad choose gifts so that alpha is as large as possible.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing m and n, the number of shops and the number of friends, followed by m lines; the i-th of them contains n integers p_{i1}, p_{i2}, ..., p_{in}.

Output format: For each test case print one integer on its own line, the maximum possible value of alpha.

## Examples

**Example 1**

```
Input:  t = 5, cases: (m = 2, n = 2), (m = 4, n = 3), (m = 2, n = 3), (m = 4, n = 2), (m = 2, n = 4) with the tables given in the input
Output: 3
2
4
8
2
```

Case 1 is the example from the statement: buy both gifts in shop 2 for joys 3 and 4, so 3. Case 4 (n = 2) allows only one shop; shop 4 gives joys 10 and 8, so 8. In case 3 (n = 3, two shops allowed) the best plan uses shop 1 for friends 1 and 3 (joys 5 and 4) and shop 2 for friend 2 (joy 5), so 4. Cases 2 and 5 give 2.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n`
- `2 <= n * m <= 10^5`
- `1 <= p_{ij} <= 10^9`
- `The sum of n * m over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

Binary search on the answer threshold.

</details>

<details><summary>Hint 2</summary>

Feasibility requires every friend to have some shop reaching the threshold.

</details>

<details><summary>Hint 3</summary>

It also requires at least one shop to cover 2 or more friends at that threshold (since only n-1 shops are allowed).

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
        int m, n;
        cin >> m >> n;
        vector<vector<long long>> p(m, vector<long long>(n));
        for (auto &row : p) for (auto &v : row) cin >> v;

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
            int m = sc.nextInt();
            int n = sc.nextInt();
            long[][] p = new long[m][n];
            for (int i = 0; i < m; i++) for (int j = 0; j < n; j++) p[i][j] = sc.nextLong();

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
        m, n = map(int, input().split())
        p = [list(map(int, input().split())) for _ in range(m)]

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [m, n] = lines[idx++].split(' ').map(Number);
  const p = [];
  for (let r = 0; r < m; r++) p.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
2 2
1 2
3 4
4 3
1 3 1
3 1 1
1 2 2
1 1 3
2 3
5 3 4
2 5 1
4 2
7 9
8 1
9 6
10 8
2 4
6 5 2 1
7 9 7 2
```

Expected output:

```
3
2
4
8
2
```

