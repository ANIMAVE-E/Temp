# Phone Numbers

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: greedy, math, counting · Category: Greedy

> Determine the maximum number of length 11 phone numbers starting with digit 8 that can be formed from a collection of digit cards, using a simple greedy resource counting comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1060a-phone-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1060a-phone-numbers

## Problem Statement

A phone number is defined as a string of length 11 that starts with the digit 8, followed by 10 more digits of any value. Given a collection of digit cards, determine the maximum number of phone numbers that can be formed, where every card can be used in at most 1 phone number and not every card needs to be used.

![Forming as many valid phone numbers as possible from a limited collection of digit cards, where each phone number requires an 8 as its very first digit.](../images/cf-1060a-phone-numbers/1786356983108-476821618.png)

*Forming as many valid phone numbers as possible from a limited collection of digit cards, where each phone number requires an 8 as its very first digit.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the maximum number of length 11 phone numbers, each starting with digit 8, that can be formed from a given collection of digit cards. |
| Input | The total number of digit cards and the string of digits on those cards. |
| Output | The maximum number of phone numbers that can be formed. |
| Constraints | The total number of digit cards stays small enough for a direct counting based approach. |
| Requirements | Every phone number must be exactly length 11, must start with digit 8, and every card can only be used in at most 1 phone number. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy resource counting, recognizing that the scarcest required resource, the digit 8 needed as the leading digit of every phone number, directly bounds the total achievable count alongside the overall card count limit. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Counting |
| Interview Focus | Recognizing that only the count of available 8 digits and the total card count actually matter, since any of the remaining 10 positions in a phone number can be filled by any digit at all, making the answer a simple minimum of these 2 independently limiting quantities. |

---

## Understand the Problem

Every phone number consumes exactly 11 cards total, but only its very first position has a specific requirement, needing to be the digit 8. Every other position within a phone number can be filled by any digit whatsoever, including further 8s if available. This means the true limiting factors are simply how many groups of 11 cards can be formed at all, and how many of those groups can be given a leading 8, since every other position imposes no restriction.

> **A Simple Way to Picture This**
> 
> Picture every phone number as needing exactly 1 special leading card showing an 8, plus 10 completely unrestricted filler cards. The number of phone numbers you can build is limited by whichever runs out first, the supply of 8 cards or the total card count divided by 11.

---

## Understand with Examples

### Example: 22 cards forming the string 0011223344556677889988

Counting the digit 8 across this entire string finds 4 occurrences. Dividing the total card count of 22 by 11 gives a maximum of 2 complete groups of 11 cards. Since only 2 complete groups can be formed at all, regardless of how many 8s are available, the answer is limited to 2, using up 2 of the 4 available 8s as leading digits and filling every other position freely from the remaining cards.

![The smaller of the available count of digit 8 cards and the maximum number of complete groups of 11 cards determines the final answer.](../images/cf-1060a-phone-numbers/1786356985771-61431952.png)

*The smaller of the available count of digit 8 cards and the maximum number of complete groups of 11 cards determines the final answer.*

### Example: 11 cards forming the string 31415926535

Counting the digit 8 across this string finds 0 occurrences. Since not even a single leading 8 is available, no phone number can be formed at all, regardless of the fact that exactly 1 complete group of 11 cards exists, giving a final answer of 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every phone number requires exactly 1 card showing digit 8 as its leading position, with no other position imposing any digit restriction at all.  
>   
> Observation 2: the maximum number of complete groups of 11 cards that can possibly be formed from the total card count is simply the total card count divided by 11, rounded down.  
>   
> Observation 3: the maximum number of groups that could each be given a distinct leading 8 is simply the total count of available 8 digit cards.  
>   
> Observation 4: since both requirements must be satisfied simultaneously for every phone number formed, the true maximum achievable count is the smaller of these 2 independently computed limits.  
>   
> Observation 5: once the maximum count is known, the remaining unrestricted positions can always be filled successfully using any of the leftover cards, since they impose no further restriction.

![Taking the smaller of the available count of digit 8 cards and the maximum number of complete groups of 11 cards correctly answers the entire problem.](../images/cf-1060a-phone-numbers/1786356989054-240014022.png)

*Taking the smaller of the available count of digit 8 cards and the maximum number of complete groups of 11 cards correctly answers the entire problem.*

This turns the problem into a simple counting exercise, comparing 2 independently computed limiting quantities and taking the smaller of the 2.

---

## Brute Force Solution

A brute force approach might try every possible way of grouping the available cards into sets of 11, checking each grouping for validity and searching for the arrangement that maximizes the count of valid phone numbers, but this involves far more work than necessary given how simple the actual limiting factors turn out to be.

### Step by step algorithm

- Generate various possible ways of partitioning the available cards into groups of 11, potentially leaving some cards unused.
- For each generated partition, count how many of the groups can be validly arranged to start with an available 8 digit card.
- Keep track of the best count of valid phone numbers found across every generated partition.
- Report the best count found once every partition has been considered.

![Trying various ways of partitioning the cards into groups involves far more work than necessary given the problem's simple underlying structure.](../images/cf-1060a-phone-numbers/1786356991366-909243203.png)

*Trying various ways of partitioning the cards into groups involves far more work than necessary given the problem's simple underlying structure.*

**python**

```python
def brute_force(n, s):
    from itertools import combinations

    best = 0
    max_groups = n // 11

    for k in range(max_groups, -1, -1):
        eights = s.count("8")
        if eights >= k and n >= k * 11:
            best = k
            break

    return best
```

**java**

```java
static int bruteForce(int n, String s) {
    // Try decreasing candidate group counts, checking feasibility
    // for each, though this reduces to the same simple counting
    // check shown here.
    int maxGroups = n / 11;
    long eights = s.chars().filter(c -> c == '8').count();
    return (int) Math.min(eights, maxGroups);
}
```

**cpp**

```cpp
int bruteForce(int n, string& s) {
    // Try decreasing candidate group counts, checking feasibility
    // for each, though this reduces to the same simple counting
    // check shown here.
    int maxGroups = n / 11;
    int eights = count(s.begin(), s.end(), '8');
    return min(eights, maxGroups);
}
```

### Why the code is written this way

- Every candidate group count is checked directly against the available count of 8 digit cards and the total card count.
- The search naturally reduces to the same simple counting comparison used by the optimized approach.
- This approach demonstrates that even a more exhaustive search ultimately confirms the same simple counting based answer.

---

## Analyze the Brute Force

Even though this brute force framing searches through candidate group counts, it does not actually explore combinatorially many arrangements, since the underlying feasibility check at each candidate count is itself already simple and direct, making this approach essentially just as fast as the fully optimized version once simplified.

> **Time and Space Complexity**
> 
> Time: O(card count) for counting digit occurrences, dominating the overall running time.  
> Space: O(1) additional space beyond the input itself.

This confirms that the true underlying answer is simply a direct comparison between 2 independently computed limiting quantities, without needing any deeper combinatorial search.

---

## Optimize the Solution

Count the number of 8 digit cards available, compute the maximum number of complete groups of 11 cards possible from the total card count, and report the smaller of these 2 quantities directly.

- Count how many of the available cards show the digit 8.
- Compute the total card count divided by 11, rounded down, giving the maximum number of complete groups possible.
- Report the smaller of the count of available 8 digit cards and the maximum number of complete groups possible.

---

## Optimized Solution

### Dry run for 22 cards forming the string 0011223344556677889988

Counting the digit 8 across this string finds 4 occurrences. Dividing the total card count of 22 by 11 gives 2 complete groups. Taking the smaller of 4 and 2 gives a final answer of 2, correctly matching the expected result of being able to form exactly 2 phone numbers from these cards.

### Why This Works

Since every position within a phone number other than the very first imposes no digit restriction whatsoever, the only genuinely limiting requirements are having enough 8 digit cards to serve as leading digits, and having enough total cards to form complete groups of 11 in the first place. Any leftover, unrestricted positions can always be filled successfully from whatever cards remain, since no further constraint applies to them, making the simple minimum of these 2 quantities both achievable and unbeatable.

![Counting the available 8 digit cards and computing the maximum possible group count, then taking their minimum, correctly and completely solves the entire problem.](../images/cf-1060a-phone-numbers/1786356993478-508712695.png)

*Counting the available 8 digit cards and computing the maximum possible group count, then taking their minimum, correctly and completely solves the entire problem.*

### Code walkthrough

**python**

```python
def solve(n, s):
    eight_count = s.count("8")
    max_groups = n // 11
    return min(eight_count, max_groups)
```

**java**

```java
static int solve(int n, String s) {
    long eightCount = s.chars().filter(c -> c == '8').count();
    int maxGroups = n / 11;
    return (int) Math.min(eightCount, maxGroups);
}
```

**cpp**

```cpp
int solve(int n, string& s) {
    int eightCount = count(s.begin(), s.end(), '8');
    int maxGroups = n / 11;
    return min(eightCount, maxGroups);
}
```

---

## Further Optimization (If Possible)

Since counting digit occurrences already takes time directly proportional to the total card count, and no further computation is needed beyond a single comparison, this approach is already as efficient as possible, with no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Since the answer reduces to a single pass counting a specific digit followed by 1 division and 1 comparison, this approach is already optimal given the problem's simple underlying structure.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Direct counting based approach | O(card count) | O(1) | The expected and correct approach, directly exploiting the fact that only the leading digit of each phone number imposes any real restriction. |

---

## Key Takeaways

The core idea is that only the leading digit of every phone number imposes a real restriction, making the count of available 8 digit cards and the total card count the only 2 quantities that actually matter, with the final answer being simply their appropriately computed minimum.

### Common Mistakes

- Forgetting that any digit, including further 8s, can freely fill the remaining 10 unrestricted positions of a phone number.
- Using integer division incorrectly when computing the maximum number of complete groups of 11 cards possible.
- Overcomplicating the solution by attempting to explicitly construct or arrange the actual phone numbers, when only the maximum count is required.
- Forgetting to take the minimum of both limiting quantities, instead relying on only 1 of them.

### Edge Cases

| Case | Detail |
|---|---|
| No available 8 digit cards at all | Correctly results in an answer of 0, regardless of how many total cards are available. |
| Total card count less than 11 | Correctly results in an answer of 0, since not even a single complete group can be formed. |
| An abundance of 8 digit cards but a limited total card count | Correctly bounded by the maximum number of complete groups of 11 cards possible. |
| An abundance of total cards but very few 8 digit cards | Correctly bounded by the limited count of available 8 digit cards. |

### Interview Tips

This problem rewards recognizing that not every position in a constructed object necessarily imposes a real constraint, and that identifying exactly which positions do impose restrictions often reduces a seemingly complex construction problem down to a simple counting comparison. Clearly explaining why the 10 unrestricted positions never limit the answer demonstrates precise problem analysis.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the phone number pattern required a different leading digit or a different fixed length, think about how the same counting comparison approach would directly generalize to that new pattern.  
>   
> If they say what if you also needed to output the actual constructed phone numbers, not just the count, think about how you would greedily assign 1 leading 8 per phone number, then fill the remaining positions from whatever cards are left over.  
>   
> If they say what if multiple specific positions within the pattern had digit restrictions instead of just the leading position, think about how the problem would then require tracking multiple separately limiting digit counts instead of just 1.

### Interview Follow up Questions

- How would this approach generalize if the phone number pattern required a different leading digit or a different fixed length?
- How would you adapt this approach to also output the actual constructed phone numbers, not just their count?
- How would the approach change if multiple specific positions within the pattern had their own digit restrictions?
- Why do the 10 unrestricted positions within each phone number never end up limiting the final answer?

### Pattern Connections

- Greedy resource counting, a common technique whenever a construction problem's true limiting factors reduce to a small number of independently computable quantities.
- Identifying which parts of a required structure actually impose constraints, a broadly useful skill for simplifying seemingly complex construction problems.
- Taking the minimum of independently limiting quantities, a recurring pattern across many greedy feasibility and counting problems.

> **Complexity Summary**
> 
> The direct counting based approach runs in O(card count) time, dominated by a single pass to count the available 8 digit cards, using O(1) additional space.

---

## Final Summary

- Pattern: greedy resource counting, comparing 2 independently computed limiting quantities.
- Core Idea: only the leading digit of each phone number imposes a real restriction, making the count of available 8 digit cards and the total card count the only relevant quantities.
- Time: O(card count) for a single pass counting digit occurrences.
- Space: O(1) additional space beyond the input itself.
- Most Important Observation: the remaining 10 positions of every phone number are always fillable from any leftover cards, so they never limit the answer.
- Interview Difficulty: beginner, a clean introduction to recognizing which parts of a constructed object truly impose constraints.
- One line memory trick: the answer is the smaller of the available 8 count and the total card count divided by 11.

---

# Practice in the code editor

## Problem

Call a string a phone number if it has length 11 and fits the pattern 8xxxxxxxxxx, where each x is replaced by a digit. For example, 80123456789 and 80000000000 are phone numbers, while 8012345678 and 79000000000 are not.

You have n cards, each with one digit on it, and you want to use them to make as many phone numbers as possible. Each card can be used in at most one phone number, and you do not have to use all cards. The phone numbers do not need to be distinct.

Find the maximum number of phone numbers you can make. If you cannot make even one, the answer is 0.

Input format: The first line contains n, the number of cards. The second line contains a string of n digits, the digits on the cards.

Output format: Print a single integer, the maximum number of phone numbers that can be made.

## Examples

**Example 1**

```
Input:  n = 11, s = "00000000008"
Output: 1
```

All 11 cards together form one phone number, 80000000000.
**Example 2**

```
Input:  n = 22, s = "0011223344556677889988"
Output: 2
```

There are 22 cards and four of them show 8, so two phone numbers can be built, each starting with an 8 and using 10 other cards.
**Example 3**

```
Input:  n = 11, s = "31415926535"
Output: 0
```

No card shows 8, so no phone number can be made.

## Constraints

- `1 <= n <= 100`
- `The string consists only of the digits 0 to 9`

## Hints

<details><summary>Hint 1</summary>

Only the leading digit of each phone number needs to be 8; the rest are unrestricted.

</details>

<details><summary>Hint 2</summary>

Count how many 8 digit cards are available.

</details>

<details><summary>Hint 3</summary>

The answer is the minimum of the count of 8s and n divided by 11.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;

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
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1].trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
11
00000000008
```

Expected output:

```
1
```
**Test 2**

Input:

```
22
0011223344556677889988
```

Expected output:

```
2
```
**Test 3**

Input:

```
11
31415926535
```

Expected output:

```
0
```

