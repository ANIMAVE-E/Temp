# Zhily and Bracket Swapping

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, strings, simulation · Category: Greedy

> Determine whether two bracket sequences can both become regular by swapping characters at matching positions, using a greedy balance-based assignment at every freely swappable position.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2223a-zhily-and-bracket-swapping  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2223a-zhily-and-bracket-swapping

## Problem Statement

Given 2 bracket sequences of the same even length, an operation can choose any single position and swap the characters at that position between the 2 sequences, any number of times. Determine whether both sequences can be turned into regular bracket sequences, meaning every prefix has at least as many opening brackets as closing brackets, and the total counts of opening and closing brackets in each sequence are equal.

![Choosing, at every position where the 2 sequences differ, which sequence receives the opening bracket and which receives the closing bracket, aiming to make both sequences valid simultaneously.](../images/cf-2223a-zhily-and-bracket-swapping/1786359382502-335172107.png)

*Choosing, at every position where the 2 sequences differ, which sequence receives the opening bracket and which receives the closing bracket, aiming to make both sequences valid simultaneously.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether 2 bracket sequences can both become regular bracket sequences by freely swapping characters at matching positions between them. |
| Input | The length of the 2 sequences and the 2 bracket sequences themselves. |
| Output | Whether both sequences can be simultaneously turned into regular bracket sequences. |
| Constraints | Sequence lengths stay large enough to require an efficient single pass approach. |
| Requirements | At every position, the pair of characters can be freely swapped between the 2 sequences, and both resulting sequences must independently be regular. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy balance based assignment, always giving the opening bracket at any freely swappable position to whichever sequence currently has the smaller running balance, keeping both sequences as evenly and safely balanced as possible. |
| Difficulty | Beginner |
| Tags | Greedy, Strings, Simulation |
| Interview Focus | Recognizing that positions where the 2 sequences already agree are forced, while positions where they differ offer a free choice, and that greedily assigning the opening bracket to the currently lower balanced sequence keeps both sequences from ever dropping below 0. |

---

## Understand the Problem

At every position, if both sequences already hold the same character, no choice exists, and both sequences are forced to receive that exact character. At positions where the 2 sequences differ, exactly 1 sequence receives an opening bracket and the other receives a closing bracket, and this assignment can be freely chosen. Since a regular bracket sequence requires its running balance of opening minus closing brackets to never drop below 0 at any prefix, and to end at exactly 0, the goal becomes choosing, at every freely swappable position, which sequence should receive the opening bracket in order to keep both running balances safely non negative throughout.

> **A Simple Way to Picture This**
> 
> Picture walking through both sequences together, tracking a running balance for each. Wherever a position is forced, both balances update automatically. Wherever a position offers a free choice, hand the opening bracket to whichever sequence currently has the lower balance, keeping both sequences as evenly supported as possible.

---

## Understand with Examples

### Example: sequences ()() and (())

At the 1st position, both sequences hold an opening bracket, forcing both balances to increase to 1. At the 2nd position, the 2 sequences differ, offering a free choice, and since both balances are currently equal, the opening bracket can be assigned to either sequence, say the 1st, bringing its balance to 2 while the 2nd sequence's balance drops to 0. At the 3rd position, the sequences differ again, and since the 2nd sequence now has the lower balance, it receives the opening bracket, bringing its balance back to 1 while the 1st sequence's balance drops to 1. At the final position, both sequences hold a closing bracket, forcing both balances down to 0, confirming both sequences can be made regular.

![Assigning the opening bracket at every freely swappable position to whichever sequence currently has the lower balance keeps both sequences safely balanced throughout.](../images/cf-2223a-zhily-and-bracket-swapping/1786359384752-576676664.png)

*Assigning the opening bracket at every freely swappable position to whichever sequence currently has the lower balance keeps both sequences safely balanced throughout.*

### Example: sequences )) (( and (())

At the very 1st position, both sequences hold a closing bracket, forcing both balances to immediately drop to negative 1, which is already below 0. Since a regular bracket sequence can never have a negative running balance at any prefix, this immediately confirms that no valid assignment exists, regardless of how the remaining positions are handled.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: at every position where the 2 sequences already agree, both sequences are forced to receive that exact character, with no choice available.  
>   
> Observation 2: at every position where the 2 sequences differ, exactly 1 sequence receives an opening bracket and the other receives a closing bracket, and this specific assignment can be freely chosen.  
>   
> Observation 3: a regular bracket sequence requires its running balance to never drop below 0 at any prefix, and to end at exactly 0.  
>   
> Observation 4: at every freely swappable position, assigning the opening bracket to whichever sequence currently has the lower running balance keeps both sequences as evenly supported as possible, minimizing the risk of either one dropping below 0 later.  
>   
> Observation 5: processing the entire sequence pair from left to right with this greedy assignment, and immediately failing if either balance ever drops below 0, correctly determines whether a valid assignment exists.

![Greedily assigning the opening bracket to whichever sequence currently has the lower running balance, at every freely swappable position, correctly determines feasibility.](../images/cf-2223a-zhily-and-bracket-swapping/1786359386492-44193726.png)

*Greedily assigning the opening bracket to whichever sequence currently has the lower running balance, at every freely swappable position, correctly determines feasibility.*

This turns the problem into a single left to right pass, maintaining 2 running balances and making a locally optimal choice at every freely swappable position.

---

## Brute Force Solution

A brute force approach might try every possible combination of swap decisions at every position where the 2 sequences differ, checking each resulting pair of sequences to see whether both happen to be regular bracket sequences.

### Step by step algorithm

- Identify every position where the 2 sequences currently differ, since only these positions offer a free choice.
- Try every possible combination of swap decisions across these differing positions.
- For each combination, construct the resulting pair of sequences and check whether both are regular bracket sequences.
- Report success if any combination produces 2 valid regular bracket sequences, otherwise report failure.

![Trying every possible combination of swap decisions becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-2223a-zhily-and-bracket-swapping/1786359388037-127209168.png)

*Trying every possible combination of swap decisions becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(a, b):
    n = len(a)
    mixed_positions = [i for i in range(n) if a[i] != b[i]]
    k = len(mixed_positions)

    def is_regular(s):
        balance = 0
        for c in s:
            balance += 1 if c == "(" else -1
            if balance < 0:
                return False
        return balance == 0

    for mask in range(1 << k):
        aa, bb = list(a), list(b)
        for j, pos in enumerate(mixed_positions):
            if (mask >> j) & 1:
                aa[pos], bb[pos] = bb[pos], aa[pos]
        if is_regular("".join(aa)) and is_regular("".join(bb)):
            return True

    return False
```

**java**

```java
static boolean bruteForce(String a, String b) {
    // Try every possible combination of swap decisions at every
    // differing position, checking both resulting sequences.
    // Omitted here for brevity, grows explosively for larger inputs.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(string& a, string& b) {
    // Try every possible combination of swap decisions at every
    // differing position, checking both resulting sequences.
    // Omitted here for brevity, grows explosively for larger inputs.
    return false;
}
```

### Why the code is written this way

- Every possible combination of swap decisions at differing positions is tried directly, guaranteeing the correct answer is eventually found.
- Checking both resulting sequences for regularity confirms whether a given combination succeeds.
- This approach only works correctly on very small inputs, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible swap combinations grows exponentially with the number of differing positions, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 200000 characters.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of differing position count), from trying every possible swap combination.  
> Space: proportional to the length of the sequences being reconstructed for each combination.

This motivates the greedy balance based assignment, which determines feasibility in a single linear pass rather than exploring every possible combination.

---

## Optimize the Solution

Maintain a running balance for each sequence, processing both sequences together from left to right. At forced positions, update both balances accordingly. At freely swappable positions, assign the opening bracket to whichever sequence currently has the lower balance. Fail immediately if either balance ever drops below 0, and confirm success only if both balances end at exactly 0.

- Initialize both running balances to 0.
- At every position, check whether the 2 sequences already agree.
- If they agree, update both balances according to that shared character.
- If they differ, assign the opening bracket to whichever sequence currently has the lower balance, updating both balances accordingly.
- After each position, immediately fail if either balance has dropped below 0.
- After processing every position, confirm success only if both final balances are exactly 0.

---

## Optimized Solution

### Dry run for sequences (((()) and ()()))

Processing position by position, forced positions update both balances together, while differing positions always hand the opening bracket to whichever sequence currently trails behind. Carefully tracking both running balances through every position confirms that neither ever drops below 0, and both balances end at exactly 0, correctly confirming that both sequences can be made regular, matching the expected result.

### Why This Works

Since forced positions offer no choice, they must simply be applied directly. At freely swappable positions, giving the opening bracket to the currently lower balanced sequence is always at least as safe as any alternative, since it directly counteracts whichever sequence is more at risk of dropping below 0, without ever making the other sequence's situation any worse than necessary. This greedy balancing strategy processes both sequences symmetrically and never makes an avoidable mistake, correctly identifying feasibility whenever it exists and correctly detecting infeasibility whenever a balance is forced below 0.

![Assigning the opening bracket to the currently lower balanced sequence at every free choice keeps both sequences as safely balanced as possible throughout the pass.](../images/cf-2223a-zhily-and-bracket-swapping/1786359389709-864987708.png)

*Assigning the opening bracket to the currently lower balanced sequence at every free choice keeps both sequences as safely balanced as possible throughout the pass.*

### Code walkthrough

**python**

```python
def solve(a, b):
    n = len(a)
    bal_a = bal_b = 0

    for i in range(n):
        ca, cb = a[i], b[i]
        if ca == cb:
            delta = 1 if ca == "(" else -1
            bal_a += delta
            bal_b += delta
        else:
            if bal_a <= bal_b:
                bal_a += 1
                bal_b -= 1
            else:
                bal_a -= 1
                bal_b += 1

        if bal_a < 0 or bal_b < 0:
            return False

    return bal_a == 0 and bal_b == 0
```

**java**

```java
static boolean solve(String a, String b) {
    int n = a.length();
    int balA = 0, balB = 0;

    for (int i = 0; i < n; i++) {
        char ca = a.charAt(i), cb = b.charAt(i);
        if (ca == cb) {
            int delta = ca == '(' ? 1 : -1;
            balA += delta;
            balB += delta;
        } else {
            if (balA <= balB) {
                balA++;
                balB--;
            } else {
                balA--;
                balB++;
            }
        }
        if (balA < 0 || balB < 0) return false;
    }

    return balA == 0 && balB == 0;
}
```

**cpp**

```cpp
bool solve(string& a, string& b) {
    int n = a.size();
    int balA = 0, balB = 0;

    for (int i = 0; i < n; i++) {
        char ca = a[i], cb = b[i];
        if (ca == cb) {
            int delta = ca == '(' ? 1 : -1;
            balA += delta;
            balB += delta;
        } else {
            if (balA <= balB) {
                balA++;
                balB--;
            } else {
                balA--;
                balB++;
            }
        }
        if (balA < 0 || balB < 0) return false;
    }

    return balA == 0 && balB == 0;
}
```

---

## Further Optimization (If Possible)

Since this approach already processes every position exactly once using only a small constant amount of running state, this is already the most efficient possible approach, with no further meaningful optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Since every position must be examined at least once to determine feasibility, and this single pass already does exactly that with constant work per position, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every swap combination) | O(2 to the power of differing position count) | Proportional to sequence length | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy balance based assignment | O(sequence length) | O(1) additional space | The expected and correct approach, directly exploiting the local optimality of always balancing the lower sequence first. |

---

## Key Takeaways

The core idea is that positions where the sequences agree are forced, while positions where they differ offer a free choice, and greedily assigning the opening bracket to whichever sequence currently trails behind keeps both sequences safely balanced throughout a single linear pass.

### Common Mistakes

- Forgetting to check both balances for negativity after every single position, not just at the very end.
- Assigning the opening bracket arbitrarily at differing positions instead of always favoring the currently lower balanced sequence.
- Forgetting to verify that both final balances equal exactly 0, not just that neither ever went negative.
- Miscounting which character corresponds to a positive versus negative contribution to the running balance.

### Edge Cases

| Case | Detail |
|---|---|
| Both sequences already regular from the start | Correctly results in success without needing any actual swaps. |
| A forced closing bracket appearing before any opening bracket in either sequence | Correctly results in immediate failure, since a negative balance can never recover. |
| Sequences that agree at every single position | Correctly reduces to simply checking whether each sequence is already regular on its own. |
| Sequences that differ at every single position | Correctly relies entirely on the greedy balance based assignment throughout. |

### Interview Tips

This problem rewards recognizing that forced positions and free choice positions behave fundamentally differently, and that a simple greedy balancing rule at free choice positions correctly handles the harder part of the problem. Clearly explaining why favoring the currently lower balanced sequence is always safe demonstrates strong greedy reasoning about maintaining feasibility invariants.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 or more sequences instead of just 2, think about how the same balance based greedy assignment might need to generalize to always favoring whichever sequence currently has the lowest balance among all of them.  
>   
> If they say what if swaps had an associated cost instead of being free, think about how this would turn the problem into an optimization rather than a simple feasibility check.  
>   
> If they say can you also reconstruct which specific positions should be swapped, think about how the same greedy pass already determines this directly as it runs.

### Interview Follow up Questions

- How would this approach generalize if there were 3 or more bracket sequences instead of just 2?
- How would the approach change if each swap operation had an associated cost instead of being completely free?
- How would you adapt this approach to also output which specific positions should be swapped?
- Why is it always safe to assign the opening bracket to whichever sequence currently has the lower running balance?

### Pattern Connections

- Greedy balance based assignment, a useful technique whenever a resource must be distributed between multiple tracked quantities to keep all of them safely non negative.
- Bracket sequence balance tracking, a foundational technique across many problems involving regular bracket sequences and their validity conditions.
- Distinguishing forced decisions from free choices, a broadly useful skill for simplifying problems that mix constrained and unconstrained elements.

> **Complexity Summary**
> 
> The greedy balance based assignment runs in O(sequence length) time, processing each position exactly once, using O(1) additional space beyond the running balances.

---

## Final Summary

- Pattern: greedy balance based assignment at every freely swappable position.
- Core Idea: positions where the sequences agree are forced, while differing positions offer a free choice, best resolved by favoring whichever sequence currently trails behind.
- Time: O(sequence length) for a single linear pass.
- Space: O(1) additional space beyond the running balances.
- Most Important Observation: assigning the opening bracket to the currently lower balanced sequence at every free choice keeps both sequences as safely balanced as possible.
- Interview Difficulty: beginner, a clean introduction to greedy balance maintenance across 2 tracked quantities simultaneously.
- One line memory trick: at every disagreement, give the opening bracket to whichever sequence is currently behind.

---

# Practice in the code editor

## Problem

You are given two bracket sequences a and b, each of even length n and consisting only of the characters ( and ).

You may perform the following operation any number of times: choose a position i (1 <= i <= n) and swap the characters a_i and b_i. Only characters at the same position of the two strings can be swapped.

Determine whether it is possible to make both a and b regular bracket sequences at the same time.

A regular bracket sequence is a bracket sequence that can be turned into a valid mathematical expression by inserting the characters 1 and + between the brackets. For example, (), (()) and ()() are regular, while )(, (() and ())( are not. Equivalently, every prefix contains at least as many ( as ), and the whole sequence contains equally many of both.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines: the first contains the even integer n, the second contains the string a, and the third contains the string b, both of length n.

Output format: For each test case print one line containing YES if both sequences can be made regular and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 7
n = 2, a = "()", b = "()"
n = 4, a = "))((", b = "(())"
n = 4, a = "((((", b = "))))"
n = 4, a = "()()", b = "(())"
n = 6, a = "(((())", b = "()()))"
n = 8, a = "()()()()", b = "(((())))"
n = 4, a = "((((", b = "(((("
Output: YES
NO
NO
YES
YES
YES
NO
```

Tests 1, 4 and 6: both sequences are already regular, so the answer is YES.
Tests 2 and 3: at position 1 one of the strings has ), and swapping only moves it to the other string, so one sequence always starts with ) and cannot be regular: NO.
Test 5: swapping position 4 turns a = (((()) into ((())) and b = ()())) into ()(()), both regular: YES.
Test 7: both strings contain only (, so they can never be balanced: NO.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `n is even`
- `a and b consist only of the characters ( and )`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

At positions where a and b agree, both are forced to that character.

</details>

<details><summary>Hint 2</summary>

At positions where they differ, you choose which sequence gets the opening bracket.

</details>

<details><summary>Hint 3</summary>

Greedily give the opening bracket to whichever sequence currently has the lower balance.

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
        string a, b;
        cin >> a >> b;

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
            String a = sc.next();
            String b = sc.next();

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
        a = input().strip()
        b = input().strip()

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
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].trim();
  const b = lines[idx++].trim();

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
7
2
()
()
4
))((
(())
4
((((
))))
4
()()
(())
6
(((())
()()))
8
()()()()
(((())))
4
((((
((((
```

Expected output:

```
YES
NO
NO
YES
YES
YES
NO
```

