# Three Integers

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: brute-force, math · Category: Binary Search

> Find the minimum moves to turn three integers into a divisibility chain, by bounding the search for A and B and restricting C to the nearest multiples of B.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1311d-three-integers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1311d-three-integers

## Problem Statement

You are given three integers a, b, and c with a at most b at most c. In one move, you may add 1 to or subtract 1 from any of the three numbers, as long as no number ever becomes zero or negative. Find the minimum number of moves needed to reach three integers A, B, and C, with A at most B at most C, such that B is divisible by A and C is divisible by B. Report both the minimum number of moves and one valid resulting triple.

![The target triple must form a divisibility chain, where the middle value divides evenly into the largest.](../images/cf-1311d-three-integers/1786229550305-736405548.png)

*The target triple must form a divisibility chain, where the middle value divides evenly into the largest.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total change needed to turn a, b, c into a chain of divisors A, B, C where A divides B and B divides C. |
| Input | Several test cases, each with three integers a, b, and c. |
| Output | For each test case, the minimum number of moves, and one valid resulting triple A, B, C. |
| Constraints | a, b, and c are each up to 10000, with a at most b at most c. |
| Requirements | None of the resulting values may become zero or negative. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bounded multiple enumeration with nearest-target rounding. |
| Difficulty | Advanced |
| Tags | Brute Force, Math |
| Interview Focus | Recognizing that once A and B are fixed, the best C is always one of the two multiples of B closest to c, turning an unbounded search into a bounded harmonic-sum enumeration. |

---

## Understand the Problem

The final answer must form a divisibility chain, meaning B is some multiple of A, and C is some multiple of B. Since moving any value further away from its original position only ever increases the cost, there is no benefit in choosing A, B, or C far larger than necessary, which means every candidate value worth considering stays within a reasonably small range around the original numbers.

> **A Simple Way to Picture This**
> 
> Picture stacking three sizes of boxes, where each larger box must be an exact multiple size of the one below it. You already have three boxes roughly the right sizes, and you want to reshape them into a valid stack while making the smallest total number of size adjustments possible.

---

## Understand with Examples

### Example: a = 5, b = 10, c = 15

Trying A equal to 4, B equal to 8, a multiple of 4, and C equal to 16, a multiple of 8, the total change needed is 1 plus 2 plus 1, equal to 4. Checking nearby alternatives confirms no smaller total change achieves a valid divisibility chain, matching the expected answer of 4.

![Once A and B are chosen, the closest multiple of B to c is almost always the best choice for C.](../images/cf-1311d-three-integers/1786229552430-62705613.png)

*Once A and B are chosen, the closest multiple of B to c is almost always the best choice for C.*

### Example: a = 100, b = 100, c = 101

Choosing A, B, and C all equal to 100 requires changing only c by 1, since 100 divides 100 and 100 divides 100. This single change is enough, matching the expected answer of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since increasing any value too far away from its original position only adds unnecessary cost, only a bounded range of candidate values for A, roughly up to about twice the largest input value, is ever worth trying.  
>   
> Observation 2: once A is fixed, only multiples of A are worth trying for B, again bounded within a similar reasonable range, since B must be an exact multiple of A.  
>   
> Observation 3: once both A and B are fixed, the best possible C is always one of the two multiples of B immediately surrounding c, since any other multiple of B is strictly farther from c and can never produce a smaller cost.  
>   
> Observation 4: trying every A up to the bound, every multiple of A as B up to the bound, and only the two nearest multiples of B for C keeps the total work manageable, since the number of multiples of A within any bound shrinks as A grows, following a harmonic pattern.

![For a fixed A and B, only the two multiples of B nearest to c ever need to be checked as candidates for C.](../images/cf-1311d-three-integers/1786229554702-505528639.png)

*For a fixed A and B, only the two multiples of B nearest to c ever need to be checked as candidates for C.*

This turns the whole problem into looping over a bounded range of A values, looping over multiples of A as candidate B values, checking only the nearest multiples of B as candidate C values, and tracking the overall smallest total cost found.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible triple of A, B, and C directly within some generous range, checking the divisibility conditions for each one.

### Step by step algorithm

- Try every possible value of A within a generous range around the original numbers.
- For every value of A, try every possible value of B within the same generous range.
- For every valid pair of A and B where B is divisible by A, try every possible value of C within the same range.
- Check whether C is divisible by B, and if so, compute the total cost and keep track of the smallest one found.

![Trying every possible triple directly within a generous range eventually finds the best one, but at large cost.](../images/cf-1311d-three-integers/1786229556859-874654197.png)

*Trying every possible triple directly within a generous range eventually finds the best one, but at large cost.*

**python**

```python
def brute_force(a, b, c, limit):
    best_cost = None
    best_triple = None
    for A in range(1, limit + 1):
        for B in range(A, limit + 1, A):
            for C in range(B, limit + 1, B):
                cost = abs(A - a) + abs(B - b) + abs(C - c)
                if best_cost is None or cost < best_cost:
                    best_cost = cost
                    best_triple = (A, B, C)
    return best_cost, best_triple
```

**java**

```java
static int[] bruteForce(int a, int b, int c, int limit) {
    int bestCost = Integer.MAX_VALUE;
    int[] bestTriple = null;
    for (int A = 1; A <= limit; A++) {
        for (int B = A; B <= limit; B += A) {
            for (int C = B; C <= limit; C += B) {
                int cost = Math.abs(A - a) + Math.abs(B - b) + Math.abs(C - c);
                if (cost < bestCost) {
                    bestCost = cost;
                    bestTriple = new int[]{A, B, C};
                }
            }
        }
    }
    return bestTriple;
}
```

**cpp**

```cpp
tuple<int,int,int> bruteForce(int a, int b, int c, int limit, int& bestCost) {
    bestCost = INT_MAX;
    tuple<int,int,int> bestTriple;
    for (int A = 1; A <= limit; A++) {
        for (int B = A; B <= limit; B += A) {
            for (int C = B; C <= limit; C += B) {
                int cost = abs(A - a) + abs(B - b) + abs(C - c);
                if (cost < bestCost) {
                    bestCost = cost;
                    bestTriple = {A, B, C};
                }
            }
        }
    }
    return bestTriple;
}
```

### Why the code is written this way

- Every candidate B is restricted to multiples of A, matching the divisibility requirement directly.
- Every candidate C is restricted to multiples of B for the same reason.
- The smallest total cost found across every valid triple is kept as the final answer.

---

## Analyze the Brute Force

This method is correct, since it checks every valid triple within the chosen range directly. But looping over every multiple of B up to the range limit for every pair of A and B, without narrowing down to just the nearest candidates, wastes a large amount of effort checking C values that could never be optimal.

> **Time and Space Complexity**
> 
> Time: O(limit squared) in the worst case, from looping over every multiple of B for every pair of A and B.  
> Space: O(1) extra beyond simple counters.

The brute force wastes effort checking every multiple of B as a candidate for C, when only the two multiples closest to c could ever possibly be optimal, since moving further away from c only ever increases cost.

---

## Optimize the Solution

Restrict the search for C to only the multiples of B immediately surrounding c, cutting the innermost loop down to a constant number of checks per pair of A and B.

- Set a reasonable upper bound for A and B, based on roughly twice the largest input value.
- Loop over every candidate A within this bound.
- For each A, loop over every multiple of A as a candidate B within the bound.
- For each pair of A and B, compute the nearest multiple of B to c, and check both that multiple and the ones immediately before and after it as candidates for C.
- Track the smallest total cost and its corresponding triple across every combination tried.

---

## Optimized Solution

### Dry run for a = 5, b = 10, c = 15

Trying A equal to 4, the nearest multiple of 4 to b equal to 10 is 8, giving B equal to 8. The nearest multiple of 8 to c equal to 15 is 16, giving C equal to 16. The total cost is 1 plus 2 plus 1, equal to 4. Checking every other combination of A and B within the search range confirms no smaller total cost exists, matching the expected answer of 4.

### Why This Works

Since cost only grows the farther a candidate value strays from its original number, and multiples of B are evenly spaced, the multiple of B closest to c is always at least as good as any other multiple, with the only other possible contender being the next closest multiple on the other side in case of a near tie. Restricting the search for C to just these two candidates for every pair of A and B keeps every combination's cost calculation to constant time, while still guaranteeing the true optimal C is always considered.

![Restricting C to only the two nearest multiples of B keeps the search efficient without ever missing the true optimum.](../images/cf-1311d-three-integers/1786229558735-767391645.png)

*Restricting C to only the two nearest multiples of B keeps the search efficient without ever missing the true optimum.*

### Code walkthrough

**python**

```python
def solve(a, b, c):
    limit = 2 * c + 2
    best_cost = None
    best_triple = None
    for A in range(1, limit + 1):
        for B in range(A, limit + 1, A):
            k = max(1, round(c / B))
            for kk in (k - 1, k, k + 1):
                if kk < 1:
                    continue
                C = B * kk
                cost = abs(A - a) + abs(B - b) + abs(C - c)
                if best_cost is None or cost < best_cost:
                    best_cost = cost
                    best_triple = (A, B, C)
    return best_cost, best_triple
```

**java**

```java
static long solve(int a, int b, int c, int[] bestTriple) {
    int limit = 2 * c + 2;
    long bestCost = Long.MAX_VALUE;
    for (int A = 1; A <= limit; A++) {
        for (int B = A; B <= limit; B += A) {
            int k = Math.max(1, Math.round((float) c / B));
            for (int kk = k - 1; kk <= k + 1; kk++) {
                if (kk < 1) continue;
                int C = B * kk;
                long cost = Math.abs(A - a) + Math.abs(B - b) + Math.abs(C - c);
                if (cost < bestCost) {
                    bestCost = cost;
                    bestTriple[0] = A; bestTriple[1] = B; bestTriple[2] = C;
                }
            }
        }
    }
    return bestCost;
}
```

**cpp**

```cpp
long long solve(int a, int b, int c, int result[3]) {
    int limit = 2 * c + 2;
    long long bestCost = LLONG_MAX;
    for (int A = 1; A <= limit; A++) {
        for (int B = A; B <= limit; B += A) {
            int k = max(1, (int)round((double)c / B));
            for (int kk = k - 1; kk <= k + 1; kk++) {
                if (kk < 1) continue;
                int C = B * kk;
                long long cost = abs(A - a) + abs(B - b) + abs(C - c);
                if (cost < bestCost) {
                    bestCost = cost;
                    result[0] = A; result[1] = B; result[2] = C;
                }
            }
        }
    }
    return bestCost;
}
```

---

## Further Optimization (If Possible)

Since the number of multiples of A within the search bound shrinks as A grows, the total work across all values of A and their multiples follows a harmonic pattern, giving a total time proportional to the bound times the logarithm of the bound. This is already efficient enough for the given constraints, and the constant number of C candidates per pair keeps the innermost work minimal.

> **Why This Rarely Needs Further Work**
> 
> Given the input sizes involved, this harmonic-style enumeration comfortably fits within the time limits without needing any further restructuring.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every multiple of B for C) | O(limit squared) | O(1) extra | Correct but noticeably slower than necessary. |
| Optimized (nearest multiples only for C) | O(limit log limit) | O(1) extra | The expected answer, using a harmonic-style enumeration with constant work per pair. |

---

## Key Takeaways

The core idea is that once A and B are fixed, only the two multiples of B closest to c can ever be optimal choices for C, which shrinks an otherwise large search down to a manageable harmonic-style enumeration over A and its multiples.

### Common Mistakes

- Searching an unbounded range for A and B instead of restricting to a reasonable bound based on the input size.
- Checking only the single nearest multiple of B for C instead of also checking the one immediately on the other side, which can occasionally be better.
- Forgetting that no resulting value may become zero, requiring candidates to start from at least 1.
- Not tracking the actual triple alongside the cost, when the problem requires reporting one valid triple, not just the cost.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| a, b, and c are already a valid divisibility chain | The answer is 0, and the original triple is reported unchanged. |
| a, b, and c are all equal | Choosing A equal to B equal to C at that same value, or nearby, is often optimal. |
| c is much larger than a and b | Larger candidate values for A and B become more attractive to reduce the cost of matching C. |
| a equals 1 | A can often stay at 1, since every value is divisible by 1, simplifying the search for B. |

### Interview Tips

This problem rewards recognizing that once two of the three target values are fixed, the third is tightly constrained to just a couple of realistic candidates, turning what looks like a three dimensional search into a much smaller two dimensional one with constant extra work per pair. Explaining why moving a candidate value farther from its target only ever increases cost, and why this justifies restricting the search range, demonstrates the exact kind of bounding argument that makes brute force approaches practical here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were four numbers in the divisibility chain instead of three, think about how the search would need another nested loop, with cost still growing manageable due to the same harmonic-style shrinking.  
>   
> If they say can you tighten the search bound further, think about whether a bound smaller than twice the largest input value could still guarantee correctness.  
>   
> If they say what if operations had different costs for increasing versus decreasing, think about how the cost formula and nearest-candidate selection would need to adapt.

### Interview Follow up Questions

- How would you extend this approach to a chain of four numbers instead of three?
- Can you tighten the search bound for A and B while still guaranteeing the optimal answer is found?
- What changes if increasing a value cost more than decreasing it, or vice versa?
- How would you adapt this if the numbers could be much larger, in the millions rather than up to ten thousand?

### Pattern Connections

- Bounded search with harmonic enumeration problems, where looping over a value and its multiples naturally shrinks the total work.
- Nearest-multiple problems, where the closest multiple of a fixed number to a target is always among the best candidates.
- Divisibility chain problems, where fixing earlier elements sharply constrains the realistic choices for later ones.

> **Complexity Summary**
> 
> The optimized method runs in O(limit log limit) time and O(1) extra space, using a bounded harmonic-style enumeration with constant work per pair of candidates.

---

## Final Summary

- Pattern: bounded multiple enumeration with nearest-target rounding.
- Core Idea: once A and B are fixed, only the two multiples of B closest to c can ever be optimal for C, shrinking the search to a manageable harmonic enumeration over A and its multiples.
- Time: O(limit log limit) for the optimized method. O(limit squared) for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: cost only grows as a candidate value strays farther from its target, which bounds the realistic search range and narrows down candidate choices sharply.
- Interview Difficulty: hard, a strong example of using a cost-monotonicity argument to bound an otherwise large search.
- One line memory trick: fix A and B, then only the nearest multiples of B to c are ever worth trying for C.

---

# Practice in the code editor

## Problem

You are given three integers a <= b <= c.

In one move, you can add +1 or -1 to any of these integers, that is, increase or decrease any number by one. You can perform such moves any number of times, even several times on the same number. However, you can never make a number non-positive: every number must stay at least 1.

Perform the minimum number of moves so that you obtain three integers A <= B <= C such that B is divisible by A and C is divisible by B.

On Codeforces any optimal triple is accepted; here one specific triple is expected: among all triples (A, B, C) that reach the minimum number of moves, print the lexicographically smallest one (the smallest A, then the smallest B, then the smallest C).

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains three integers a, b and c.

Output format: for each test case print two lines. The first line contains the minimum number of moves res. The second line contains the three integers A, B and C described above, separated by spaces.

## Examples

**Example 1**

```
Input:  t = 8, cases = [[1,2,3],[123,321,456],[5,10,15],[15,18,21],[100,100,101],[1,22,29],[3,19,38],[6,30,46]]
Output: 1
1 1 3
102
114 228 456
4
4 8 16
6
18 18 18
1
100 100 100
7
1 22 22
2
1 19 38
8
6 24 48
```

Case 1: decreasing b by 1 gives (1, 1, 3), where 1 divides 1 and 1 divides 3, in 1 move. (1, 2, 2) also needs 1 move, but (1, 1, 3) is lexicographically smaller. Case 3: (4, 8, 16) needs 1 + 2 + 1 = 4 moves. Case 6: every (1, B, B) with 22 <= B <= 29 costs 7 moves, and the smallest is (1, 22, 22). Case 8: (6, 24, 48) costs 0 + 6 + 2 = 8 moves.

## Constraints

- `1 <= t <= 100`
- `1 <= a <= b <= c <= 10^4`

## Hints

<details><summary>Hint 1</summary>

No candidate for A, B, or C ever needs to be very far from a, b, or c, since moving farther only increases cost.

</details>

<details><summary>Hint 2</summary>

Once A and B are fixed, B must be a multiple of A, and only a bounded range of such multiples is worth trying.

</details>

<details><summary>Hint 3</summary>

Once A and B are fixed, the best C is always one of the two multiples of B closest to c.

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
        int a, b, c;
        cin >> a >> b >> c;

        // Write your solution here.
        // Bound A and B, and for each pair, check the nearest multiples of B for C.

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
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int a = Integer.parseInt(st.nextToken());
            int b = Integer.parseInt(st.nextToken());
            int c = Integer.parseInt(st.nextToken());

            // Write your solution here.
            // Bound A and B, and for each pair, check the nearest multiples of B for C.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        a, b, c = map(int, input().split())

        # Write your solution here.
        # Bound A and B, and for each pair, check the nearest multiples of B for C.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [a, b, c] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Bound A and B, and for each pair, check the nearest multiples of B for C.
}

```

## Sample test cases

**Test 1**

Input:

```
8
1 2 3
123 321 456
5 10 15
15 18 21
100 100 101
1 22 29
3 19 38
6 30 46
```

Expected output:

```
1
1 1 3
102
114 228 456
4
4 8 16
6
18 18 18
1
100 100 100
7
1 22 22
2
1 19 38
8
6 24 48
```

