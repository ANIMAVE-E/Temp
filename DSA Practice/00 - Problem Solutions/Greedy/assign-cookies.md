# Assign Cookies

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: greedy, sorting, two-pointers · Category: Greedy

> Brute force to optimized: trying every cookie-to-child assignment versus sorting both and greedily matching in a single two-pointer sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/assign-cookies  
Code editor: https://algorithmxlr8.io/solve-dsa/assign-cookies

## 1. Problem Statement

**Problem Summary:** Each child i has a greed factor g[i], the minimum cookie size that will content them. Each cookie j has a size s[j]. A cookie can satisfy a child only if the cookie's size is at least the child's greed factor, and each child gets at most one cookie. Return the MAXIMUM number of content children achievable.

![](../images/assign-cookies/1785421606819-60162382.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | g (greed factors), s (cookie sizes) |
| Output | The maximum number of children that can be made content |
| Goal | Match cookies to children greedily to maximize satisfied children |
| Constraints | 1 <= g.length, s.length <= 3*10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Match resources to demands, maximizing satisfied demands" | Sort both and greedily match the smallest resource that meets the smallest unmet demand |
| Each cookie can only satisfy one child, sizes matter only in relation to greed | Sorting both allows a simple two-pointer greedy match |

---

## 3. Understand the Problem

To maximize the number of content children, it is best not to "waste" a large cookie on a child who would be content with a much smaller one. Sorting both children (by greed) and cookies (by size) ascending, and greedily giving the smallest available cookie that satisfies the least-greedy still-unsatisfied child, maximizes how many children can be matched overall.

> **Analogy: Matching the Smallest Shoe Size That Still Fits**
> 
> Picture matching a rack of shoes to customers, each needing at least a certain size to fit comfortably. Giving each customer the SMALLEST shoe that still fits them, processing customers from least to most demanding, saves the larger shoes for customers who actually need them, maximizing how many customers walk away satisfied.

![](../images/assign-cookies/1785421608617-550845159.png)

*Sorting both greed factors and cookie sizes lets a greedy two-pointer match maximize satisfied children*

---

## 4. Understand with Examples

### Example: g = [1, 2, 3], s = [1, 1]

Result: 1. Only child with greed 1 can be satisfied by a cookie of size 1; children needing 2 or 3 cannot be satisfied with the available cookies.

---

## 5. How Should We Think?

Before trying every possible assignment of cookies to children, notice that sorting both arrays ascending and greedily matching the smallest cookie to the smallest unmet greed factor (advancing past cookies too small to help) maximizes the count of satisfied children.

> 💡 **Building the Intuition**
> 
> Observation 1: If a cookie satisfies the currently least-greedy unsatisfied child, using a LARGER cookie for them would be wasteful, since a smaller cookie already sufficed and larger cookies might be needed for greedier children later.  
>   
> Observation 2: Sorting both g and s ascending lets a simple two-pointer sweep process children from least to most greedy, and cookies from smallest to largest.  
>   
> Observation 3: For each cookie considered in order, if it satisfies the current least-greedy unsatisfied child, that child is matched and the child pointer advances; regardless of whether a match occurred, the cookie pointer always advances (since each cookie is considered exactly once).  
>   
> Observation 4: This greedy matching never does worse than any other assignment strategy, since always using the smallest sufficient cookie preserves the most flexibility for satisfying remaining, greedier children.

This leads to sorting both g and s ascending, then a two-pointer sweep: advance the cookie pointer through every cookie, and advance the child pointer (counting a match) whenever the current cookie satisfies the current child.

---

## 6. Brute Force Solution

Try every possible way to assign cookies to children (as a matching problem), tracking the maximum number of children satisfied.

### Step by step algorithm

- Consider every possible subset/assignment of cookies to children.
- For each assignment, count how many children receive a cookie meeting their greed factor.
- Track the maximum count achieved across all valid assignments.

**python**

```python
def find_content_children_brute(g, s):
    n, m = len(g), len(s)
    best = 0
    for mask in range(1 << m):                              # try every subset of cookies used
        used_children = set()
        cookies_used = [s[j] for j in range(m) if mask & (1 << j)]
        for cookie in sorted(cookies_used, reverse=True):
            for i in range(n):
                if i not in used_children and cookie >= g[i]:
                    used_children.add(i)
                    break
        best = max(best, len(used_children))
    return best
```

**java**

```java
// Conceptually: try every subset of cookies and every way to assign them
// to children, tracking the maximum number satisfied. Correct, but
// exponential (2^m subsets), completely infeasible beyond tiny inputs.
```

### Why the code is written this way

- Trying every subset and assignment directly explores every possibility, guaranteed correct.
- This costs exponential time, utterly infeasible for g, s up to 3*10^4 in length.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, O(2^m times n).  
> **Space:** O(n) for tracking used children.

**Limitation:** completely infeasible at scale; sorting both arrays and greedily matching achieves the true maximum in O(n log n + m log m).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why trying every assignment is unnecessary: a simple greedy exchange argument shows that always using the smallest sufficient cookie for the least-greedy unsatisfied child is never worse than any other strategy, since it preserves larger cookies for children who might actually need them.  
>   
> The sort-and-sweep approach: sort both g and s ascending; use two pointers, one over children (from least to most greedy) and one over cookies (from smallest to largest).  
>   
> The matching rule: for the current cookie, if it satisfies the current child (cookie size >= child's greed), that child is now satisfied, and both pointers advance; otherwise, only the cookie pointer advances (this cookie is too small for anyone remaining).  
>   
> The core idea: sort both, then a single greedy two-pointer sweep maximizes the count of satisfied children in one pass.

Sort g and s ascending. Use two pointers i (children) and j (cookies); for each cookie, if it satisfies the current child, count a match and advance i; always advance j.

---

## 9. Optimized Solution

### Dry run for g = [1, 2, 3], s = [1, 1]

| i (child) | j (cookie) | Cookie >= greed? | Action |
|---|---|---|---|
| 0 (greed 1) | 0 (size 1) | yes (1>=1) | match! i=1, j=1 |
| 1 (greed 2) | 1 (size 1) | no (1<2) | no match, j=2 (cookies exhausted) |

![](../images/assign-cookies/1785421611521-189204157.png)

*A greedy two-pointer sweep over sorted greed factors and cookie sizes maximizes matches*

**python**

```python
def find_content_children(g, s):
    g.sort()
    s.sort()
    i = j = 0
    while i < len(g) and j < len(s):
        if s[j] >= g[i]:                    # this cookie satisfies the current child
            i += 1
        j += 1                                # always move to the next cookie
    return i
```

**java**

```java
import java.util.*;

public class Main {
    static int findContentChildren(int[] g, int[] s) {
        Arrays.sort(g);
        Arrays.sort(s);
        int i = 0, j = 0;
        while (i < g.length && j < s.length) {
            if (s[j] >= g[i]) i++;                // this cookie satisfies the current child
            j++;                                    // always move to the next cookie
        }
        return i;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findContentChildren(vector<int>& g, vector<int>& s) {
    sort(g.begin(), g.end());
    sort(s.begin(), s.end());
    int i = 0, j = 0;
    while (i < (int)g.size() && j < (int)s.size()) {
        if (s[j] >= g[i]) i++;                        // this cookie satisfies the current child
        j++;                                             // always move to the next cookie
    }
    return i;
}
```

### Why This Works

Sorting both arrays and greedily assigning the smallest available cookie that still satisfies the least-greedy unsatisfied child is optimal: if a larger cookie were used instead for this child, it could only ever help an EQUALLY or MORE greedy child later, never a less greedy one (since children are processed in increasing greed order), so no benefit is lost by using the smallest sufficient cookie now. This exchange argument guarantees the greedy two-pointer sweep achieves the true maximum.

> **Time and Space Complexity**
> 
> **Time:** O(n log n + m log m), dominated by the two sorts.  
> **Space:** O(1) extra (or O(n+m) if the sort is not in-place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every assignment | O(2^m times n) | O(n) | Correct, but utterly infeasible at scale. |
| Sort both, greedy two-pointer sweep | O(n log n + m log m) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Assign Cookies is a foundational greedy-matching problem: sort both sides, and always match the smallest sufficient resource to the least-demanding unmet need, a technique reused across many resource-allocation problems.

### Common Mistakes

- Forgetting to sort BOTH arrays, attempting to match in the original input order.
- Advancing the child pointer without also advancing the cookie pointer on a match, which would allow reusing the same cookie.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| More cookies than children | Every child can potentially be satisfied, limited only by whether cookie sizes suffice. |
| No cookie satisfies any child's greed | Returns 0. |

### Interview Tips

Explicitly justifying the greedy choice with an exchange argument ("using a bigger cookie than needed never helps and might hurt later") demonstrates rigor beyond just stating the algorithm.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"match resources to demands, maximizing satisfied demands"**, think: sort both, greedily match the smallest sufficient resource to the least-demanding need.

### Interview Follow-up Questions

- How would you adapt this if each child could receive multiple cookies to meet their greed factor?
- How would you extend this to a weighted version, where satisfying different children has different value?

### Pattern Connections

- Any "match limited resources to demands, maximize count satisfied" problem, solvable via sort-and-greedy-match.
- Two Sum II and other sorted two-pointer problems, sharing the same two-pointer sweep mechanics.

> **Complexity Summary**
> 
> The exponential brute force is infeasible at scale; the sort-and-greedy-match approach runs in O(n log n + m log m) time and O(1) extra space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** sort both sides, greedily match the smallest sufficient resource to the least-demanding unmet need.
- **Core Idea:** two pointers over sorted greed factors and cookie sizes; match and advance both on success, otherwise just advance the cookie pointer.
- **Time:** exponential for trying every assignment, O(n log n + m log m) for the optimized sort-and-sweep.
- **Space:** O(n) versus O(1) extra.
- **Most Important Observation:** using the smallest sufficient cookie for the least-greedy child is never worse than any alternative assignment.
- **Interview Difficulty:** a foundational, accessible greedy-matching problem.
- **One line memory trick:** sort both; match smallest sufficient cookie to least-greedy child, advance accordingly.

---

# Practice in the code editor

## Problem

Assume you are an awesome parent and want to give your children some cookies. But, you should give each child at most one cookie.

Each child i has a greed factor g[i], which is the minimum size of a cookie that the child will be content with; and each cookie j has a size s[j]. If s[j] >= g[i], we can assign the cookie j to the child i, and the child i will be content. Your goal is to maximize the number of your content children and output the maximum number.

Each cookie can be given to at most one child. A cookie smaller than a child's greed factor does not make that child content. Some children may get no cookie, and some cookies may stay unused.

Input format: the first line contains two integers, the number of children (the length of g) and the number of cookies (the length of s). The second line contains the greed factors g separated by spaces. The third line contains the cookie sizes s separated by spaces (it is empty when there are no cookies).

Output format: print a single integer, the maximum number of content children.

## Examples

**Example 1**

```
Input:  g = [1,2,3], s = [1,1]
Output: 1
```

You have 3 children and 2 cookies. The greed factors of the children are 1, 2 and 3. Both cookies have size 1, so you can only make the child whose greed factor is 1 content. You need to output 1.
**Example 2**

```
Input:  g = [1,2], s = [1,2,3]
Output: 2
```

You have 2 children and 3 cookies. The greed factors are 1 and 2, and you have cookies big enough for both of them (for example sizes 1 and 2), so you can make both children content. You need to output 2.

## Constraints

- `1 <= g.length <= 3 * 10^4`
- `0 <= s.length <= 3 * 10^4`
- `1 <= g[i], s[j] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Sort both g and s ascending.

</details>

<details><summary>Hint 2</summary>

Use two pointers; if the current cookie satisfies the current child, count a match and advance both.

</details>

<details><summary>Hint 3</summary>

Otherwise, only advance the cookie pointer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> g(n), s(m);
    for (int i = 0; i < n; i++) cin >> g[i];
    for (int i = 0; i < m; i++) cin >> s[i];

    // Write your solution here.
    // Print the maximum content children.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        int[] g = new int[n], s = new int[m];
        for (int i = 0; i < n; i++) g[i] = sc.nextInt();
        for (int i = 0; i < m; i++) s[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum content children.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    g = list(map(int, input().split()))
    s = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum content children.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(' ').map(Number);
const g = data[1].split(/\s+/).map(Number);
const s = data[2].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum content children.

```

## Sample test cases

**Test 1**

Input:

```
3 2
1 2 3
1 1
```

Expected output:

```
1
```

