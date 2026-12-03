# Different Ways to Add Parentheses

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: divide-and-conquer, recursion, memoization, math · Category: Divide And Conquer

> Brute force to optimized: generating every full parenthesization shape versus divide-and-conquer on substrings with memoization.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/different-ways-to-add-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/different-ways-to-add-parentheses

## 1. Problem Statement

**Problem Summary:** Given a string expression of numbers and the operators "+", "-", and "*", return all possible results obtained by computing the expression with parentheses added in every possible way, grouping numbers and operators differently. The results may be returned in any order.

![](../images/different-ways-to-add-parentheses/1785417032050-593142517.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | expression, a string of digits and +, -, * operators |
| Output | Every distinct result achievable by some valid parenthesization |
| Goal | Enumerate all groupings efficiently, reusing overlapping subproblem results |
| Constraints | 1 <= expression.length <= 20, at most 3-4 operators typically |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every way of grouping/parenthesizing an expression" | Divide and conquer: split at each operator, treating it as the LAST one applied, and combine results from both sides |
| Overlapping substrings recomputed across different splits | Memoization on the substring to avoid redundant recomputation |

---

## 3. Understand the Problem

Every way of adding parentheses corresponds to choosing, at the TOP level, which operator is applied LAST (outermost). Splitting the expression at that operator divides it into a left substring and a right substring, each of which can itself be grouped in every possible way, recursively.

> **Analogy: Every Way to Total a Multi-Step Purchase**
> 
> Picture a receipt combining several add, subtract, and multiply steps, and wanting every possible final total depending on which operation is considered "applied last" (like choosing to bracket different parts of a formula). This problem asks for every such possible final total.

![](../images/different-ways-to-add-parentheses/1785417033878-99437039.png)

*Trying every operator as the LAST one applied splits the expression into two independently-recursible halves*

---

## 4. Understand with Examples

### Example: expression = "2-1-1"

Result: [2, 0]. (2-1)-1 = 0, and 2-(1-1) = 2, giving these two distinct results.

---

## 5. How Should We Think?

Before generating every possible fully-parenthesized string and evaluating each, notice that choosing which operator is applied LAST is exactly what a parenthesization determines, and this choice naturally splits the expression into a left and right substring, each solvable by the exact same recursive process.

> 💡 **Building the Intuition**
> 
> Observation 1: For any operator in the expression, imagining it as the LAST operation applied means everything to its left forms one sub-expression, and everything to its right forms another, each of which can independently be grouped in every possible way.  
>   
> Observation 2: The set of possible results for the left substring, combined pairwise (using the chosen operator) with the set of possible results for the right substring, gives every result achievable with that operator as the outermost one.  
>   
> Observation 3: Repeating this for EVERY operator position in the expression, and taking the union of all resulting values, covers every possible full parenthesization.  
>   
> Observation 4: Many different splits can produce the SAME substring (for example, in longer expressions), so memoizing results by substring avoids redundant recomputation of identical subproblems.

This leads to recursively trying every operator as the last one applied, splitting into left and right substrings, recursing (with memoization) on each, and combining every pair of results with that operator.

---

## 6. Brute Force Solution

Generate every possible fully-parenthesized version of the expression (as strings), then evaluate each one from scratch using an expression evaluator.

### Step by step algorithm

- Enumerate every way to fully parenthesize the expression (every binary tree shape over the operators).
- For each parenthesization, evaluate it directly following the explicit grouping.
- Collect all distinct results.

**python**

```python
# Conceptually: generate every possible binary tree shape over the operators
# (Catalan-number many shapes), build the corresponding fully-parenthesized
# expression for each, and evaluate it directly. Correct, but treats each
# shape independently, re-evaluating overlapping sub-expressions repeatedly
# instead of reusing their results.
```

**java**

```java
// Conceptually: generate every possible binary tree shape over the operators
// (Catalan-number many shapes), evaluate each directly. Correct, but re-evaluates
// overlapping sub-expressions across different shapes instead of reusing results.
```

### Why the code is written this way

- Enumerating every full parenthesization shape directly mirrors the problem definition.
- It does not reuse the result of evaluating a shared sub-expression across different overall shapes, doing redundant work.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Catalan-number many shapes (exponential in the number of operators), each requiring evaluation.  
> **Space:** exponential, to store all generated shapes.

**Limitation:** different top-level splits can share identical substrings; recursing directly on substrings and memoizing results avoids re-deriving the same substring's possible values multiple times.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why generating full shapes explicitly is wasteful: many different overall parenthesizations share the exact same left or right sub-expression, and re-evaluating that shared sub-expression from scratch each time repeats work.  
>   
> The divide-and-conquer reformulation: instead of generating full shapes, recursively define solve(substring) as the list of every possible value that substring could evaluate to, by trying every operator within it as the "last applied," splitting into left and right, and combining their recursively-computed value lists.  
>   
> Adding memoization: since solve() is called on OVERLAPPING substrings across different recursive paths, caching results by the substring itself avoids recomputing identical subproblems.  
>   
> The core idea: divide and conquer directly on the substring (not on full parenthesization shapes), memoized by substring, is both a cleaner formulation and avoids redundant work.

Recursively define solve(substring): if it is purely digits, return that number as the only possible value. Otherwise, for each operator position, recursively solve the left and right substrings, combine every pair of their results using that operator, and collect all such combined values, memoizing by substring.

---

## 9. Optimized Solution

### Dry run for expression = "2-1-1"

| Split at operator | Left substring result(s) | Right substring result(s) | Combined |
|---|---|---|---|
| first "-" (index 1) | solve("2") = [2] | solve("1-1") = [0] | 2-0 = 2 |
| second "-" (index 3) | solve("2-1") = [1] | solve("1") = [1] | 1-1 = 0 |

![](../images/different-ways-to-add-parentheses/1785417036782-62394648.png)

*Each operator position splits the expression; recursively combine memoized left/right results*

**python**

```python
def diff_ways_to_compute(expression):
    memo = {}

    def solve(expr):
        if expr in memo:
            return memo[expr]
        if expr.isdigit():
            memo[expr] = [int(expr)]
            return memo[expr]
        results = []
        for i, ch in enumerate(expr):
            if ch in '+-*':
                left = solve(expr[:i])                 # recursively solve left substring
                right = solve(expr[i+1:])               # recursively solve right substring
                for l in left:
                    for r in right:
                        if ch == '+':
                            results.append(l + r)
                        elif ch == '-':
                            results.append(l - r)
                        else:
                            results.append(l * r)
        memo[expr] = results                             # memoize by substring
        return results

    return solve(expression)
```

**java**

```java
import java.util.*;

public class Main {
    static Map<String, List<Integer>> memo = new HashMap<>();

    static List<Integer> diffWaysToCompute(String expr) {
        if (memo.containsKey(expr)) return memo.get(expr);
        if (expr.chars().allMatch(Character::isDigit)) {
            List<Integer> single = new ArrayList<>();
            single.add(Integer.parseInt(expr));
            memo.put(expr, single);
            return single;
        }
        List<Integer> results = new ArrayList<>();
        for (int i = 0; i < expr.length(); i++) {
            char c = expr.charAt(i);
            if (c == '+' || c == '-' || c == '*') {
                List<Integer> left = diffWaysToCompute(expr.substring(0, i));    // left substring
                List<Integer> right = diffWaysToCompute(expr.substring(i + 1));  // right substring
                for (int l : left) {
                    for (int r : right) {
                        if (c == '+') results.add(l + r);
                        else if (c == '-') results.add(l - r);
                        else results.add(l * r);
                    }
                }
            }
        }
        memo.put(expr, results);                                                 // memoize by substring
        return results;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

unordered_map<string, vector<int>> memo;

vector<int> diffWaysToCompute(string expr) {
    if (memo.count(expr)) return memo[expr];
    bool allDigits = all_of(expr.begin(), expr.end(), ::isdigit);
    if (allDigits) {
        memo[expr] = {stoi(expr)};
        return memo[expr];
    }
    vector<int> results;
    for (int i = 0; i < (int)expr.size(); i++) {
        char c = expr[i];
        if (c == '+' || c == '-' || c == '*') {
            vector<int> left = diffWaysToCompute(expr.substr(0, i));       // left substring
            vector<int> right = diffWaysToCompute(expr.substr(i + 1));      // right substring
            for (int l : left) {
                for (int r : right) {
                    if (c == '+') results.push_back(l + r);
                    else if (c == '-') results.push_back(l - r);
                    else results.push_back(l * r);
                }
            }
        }
    }
    memo[expr] = results;                                                    // memoize by substring
    return results;
}
```

### Why This Works

Every valid parenthesization of the expression corresponds to some choice of which operator is applied last, at the outermost level, which splits the expression into a left and right sub-expression. Since these sub-expressions are strictly shorter, recursively solving them (and combining every pair of their results with the splitting operator) correctly enumerates every possible value the full expression could take. Memoizing by the exact substring ensures that if the same sub-expression arises via different split paths, its result list is computed only once.

> **Time and Space Complexity**
> 
> **Time:** bounded by the Catalan number of ways to parenthesize (exponential in operator count), but memoization avoids recomputation of shared substrings, keeping actual work proportional to the number of DISTINCT substrings encountered times combination cost.  
> **Space:** O(number of distinct substrings times average result list size) for the memo table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate every full parenthesization shape, evaluate each | Exponential (Catalan number of shapes), no reuse | Exponential | Correct, but redundantly re-evaluates shared substrings. |
| Divide and conquer on substrings, memoized | Still exponential in the worst case, but avoids redundant recomputation | O(distinct substrings times result sizes) | The expected, standard solution for this problem's small input size. |

---

## 11. Key Takeaways

Different Ways to Add Parentheses is a classic divide-and-conquer-plus-memoization problem: splitting at every operator as the "last applied" one, recursing on both halves, and reusing results for identical substrings.

### Common Mistakes

- Forgetting the base case (a pure-digit substring returns that number as its only possible value), causing infinite recursion or missing single-number sub-expressions.
- Not memoizing, leading to redundant recomputation of the same substring across different split paths in longer expressions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| expression is a single number with no operators | Returns a list containing just that one number. |
| expression has multiple operators of the same type in a row (e.g., "2-1-1") | Every possible left-to-right vs. alternative grouping is still explored correctly. |

### Interview Tips

Explicitly framing this as "choose which operator is applied LAST, recursively split, and combine," rather than trying to enumerate parenthesized strings directly, demonstrates the divide-and-conquer insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"every way of grouping an expression with parentheses"**, think: divide at each operator (as the last applied), recurse on both sides, combine, memoize by substring.

### Interview Follow-up Questions

- How would you extend this to support division as an additional operator?
- How would you count just the NUMBER of distinct results without generating them all explicitly?

### Pattern Connections

- Unique Binary Search Trees, sharing the same Catalan-number "split at every position" recursive structure.
- Matrix Chain Multiplication, a related "choose where to split, combine both sides" divide-and-conquer/DP problem.

> **Complexity Summary**
> 
> Both approaches share an inherently exponential worst-case bound tied to the Catalan numbers, but memoizing by substring avoids redundant recomputation of shared sub-expressions, making the divide-and-conquer approach the practical standard.

---

## 12. Final Summary

- **Pattern:** divide and conquer on substrings, splitting at every operator as the "last applied," combined with memoization.
- **Core Idea:** recursively solve left and right substrings for every operator split, combine every pair of results with that operator, memoize by substring to avoid recomputation.
- **Time:** exponential (Catalan-bounded) for both, but memoization avoids redundant recomputation of shared substrings.
- **Space:** exponential for the naive shape-generation approach, O(distinct substrings) for the memoized approach.
- **Most Important Observation:** every parenthesization corresponds to choosing an operator to apply last, which cleanly splits the problem into two smaller recursive subproblems.
- **Interview Difficulty:** a well-known divide-and-conquer problem closely related to Catalan-number counting problems.
- **One line memory trick:** split at each operator, recurse both sides, combine every pair, memoize by substring.

---

# Practice in the code editor

## Problem

Given a string expression of numbers and operators, return all possible results from computing all the different possible ways to group numbers and operators. Every way of fully parenthesizing the expression gives one result.

The expression contains non-negative integers and the binary operators '+', '-' and '*'. A grouping decides the order in which the operators are applied: for example 2-1-1 can be computed as (2-1)-1 or as 2-(1-1).

The test cases are generated such that the output values fit in a 32-bit integer and the number of different results does not exceed 10^4.

LeetCode accepts the results in any order. On this website print them sorted in ascending order so the output is unique.

Input format: a single line with the expression, with no spaces.

Output format: print every possible result, one per way of grouping (so the same value can appear more than once), sorted in ascending order on one line and separated by single spaces.

## Examples

**Example 1**

```
Input:  expression = "2-1-1"
Output: 0 2
```

The grouping ((2-1)-1) gives 0 and the grouping (2-(1-1)) gives 2. The distinct results in ascending order are 0 and 2.
**Example 2**

```
Input:  expression = "2*3-4*5"
Output: [-34,-14,-10,-10,10]
```

(2*(3-(4*5))) = -34, ((2*3)-(4*5)) = -14, ((2*(3-4))*5) = -10, (2*((3-4)*5)) = -10, (((2*3)-4)*5) = 10. The value -10 comes from two different groupings, so it appears twice.

## Constraints

- `1 <= expression.length <= 20`
- `expression consists of digits and the operator '+', '-' and '*'`
- `All the integer values in the input expression are in the range [0, 99]`
- `The integer values in the input expression do not have a leading '-' or '+' denoting the sign`

## Hints

<details><summary>Hint 1</summary>

For each operator position, treat it as the LAST one applied, splitting into left and right substrings.

</details>

<details><summary>Hint 2</summary>

Recursively solve both substrings, combining every pair of results with that operator.

</details>

<details><summary>Hint 3</summary>

Memoize results by the exact substring to avoid redundant recomputation.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string expr;
    getline(cin, expr);

    // Write your solution here.
    // Print all distinct results, space-separated, sorted ascending.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String expr = sc.nextLine();

        // Write your solution here.
        // Print all distinct results, space-separated, sorted ascending.
    }
}

```

**python**

```python
def main():
    expr = input().strip()

    # Write your solution here.
    # Print all distinct results, space-separated, sorted ascending.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const expr = (data[0] || '').trim();

// Write your solution here.
// Print all distinct results, space-separated, sorted ascending.

```

## Sample test cases

**Test 1**

Input:

```
2-1-1
```

Expected output:

```
0 2
```

