# Password

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: combinatorics, math · Category: CF combinatorics

> Counting 4 digit passwords using exactly 2 distinct digits, each appearing twice, avoiding a given set of excluded digits.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1743a-password  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1743a-password

## 1. Problem Statement

Monocarp forgot his 4 digit phone password. He remembers that it used exactly 2 different digits, and each of these 2 digits appeared exactly twice among the 4 positions. He also remembers a set of digits that were definitely not used anywhere in the password. We need to count how many different 4 digit sequences could be the actual password, given these constraints.

![The password uses exactly 2 distinct digits, each appearing twice, and avoids every digit known to be unused.](../images/cf-1743a-password/1786228715902-54762453.png)

*The password uses exactly 2 distinct digits, each appearing twice, and avoids every digit known to be unused.*

| Field | Detail |
|---|---|
| Problem Summary | Count 4 digit sequences using exactly 2 distinct digits, each appearing exactly twice, while avoiding a given set of excluded digits. |
| Input | An integer t for the number of test cases, then for each test case an integer n, followed by n distinct excluded digits in ascending order. |
| Output | For each test case, print the number of valid password sequences. |
| Constraints | n is between 1 and 8, and each excluded digit is between 0 and 9. |
| Requirements | The password can start with 0, and only the count of excluded digits matters for counting, not their specific values. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct combinatorial counting using combinations and fixed arrangements. |
| Difficulty | Beginner |
| Tags | Combinatorics, Math |
| Interview Focus | Breaking a counting problem into an independent choice step and an independent arrangement step, then multiplying them together. |

---

## 3. Understand the Problem

Since exactly n digits are excluded out of the 10 possible digits, there are 10 minus n digits still available to use. The password must pick exactly 2 of these available digits, which is a simple combination count. Once the 2 digits are chosen, they must be arranged across the 4 positions so that each appears exactly twice, and this arrangement count is always the same fixed number, regardless of which 2 digits were chosen, since it only depends on the pattern of repeats, not the actual digit values.

> **A Simple Way to Picture This**
> 
> Picture picking 2 flavors out of the digits still on the menu, then arranging 2 scoops of each flavor into 4 ice cream cups in a row. The number of flavor pairs and the number of arrangement patterns are two completely separate questions, and multiplying their counts together gives the total number of possible orders.

---

## 4. Understand with Examples

### Example: 8 digits excluded, only 3 and 7 remain

With only 2 digits still available, there is exactly 1 way to choose both of them. Arranging 2 threes and 2 sevens across 4 positions gives exactly 6 distinct sequences, listed as 3377, 3737, 3773, 7337, 7373, and 7733. Multiplying 1 choice by 6 arrangements gives the expected answer of 6.

![With only two digits left, all six ways to arrange two pairs of them give the full answer.](../images/cf-1743a-password/1786228722535-520188938.png)

*With only two digits left, all six ways to arrange two pairs of them give the full answer.*

### Example: 1 digit excluded

With 9 digits still available, choosing 2 of them can be done in 36 different ways. Each of these 36 digit pairs can be arranged in 6 distinct ways, giving a total of 36 times 6, which is 216, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Only the count of excluded digits matters, not their specific values, since every remaining digit behaves identically for counting purposes.  
>   
> Observation 2: Choosing which 2 digits appear in the password is a combination count, choosing 2 items out of the available digits.  
>   
> Observation 3: Arranging 2 identical pairs across 4 positions is a fixed count, independent of which specific digits were chosen, since it only depends on the repeating pattern.  
>   
> Observation 4: Multiplying the number of digit pair choices by the fixed number of arrangement patterns gives the total count directly.

![Counting available digits, choosing 2 of them, and multiplying by a fixed arrangement count solves the whole problem.](../images/cf-1743a-password/1786228727997-653909293.png)

*Counting available digits, choosing 2 of them, and multiplying by a fixed arrangement count solves the whole problem.*

This means the whole problem reduces to a single small formula, with no need to examine any actual digit values.

---

## 6. Brute Force Solution

A much slower way to think about this is to check every one of the 10000 possible 4 digit strings directly, verifying for each one whether it avoids every excluded digit and uses exactly 2 distinct digits, each appearing exactly twice.

### Step by step algorithm

- Loop through every 4 digit string from 0000 up to 9999.
- Skip any string that contains one of the excluded digits.
- Check whether the remaining valid string uses exactly 2 distinct digits.
- Check whether each of those 2 digits appears exactly twice, and count it if so.

![Checking all 10000 possible 4 digit strings directly repeats the same fixed combinatorial pattern every single test case.](../images/cf-1743a-password/1786228733768-345789198.png)

*Checking all 10000 possible 4 digit strings directly repeats the same fixed combinatorial pattern every single test case.*

**python**

```python
def solve_small(excluded):
    excluded_set = set(excluded)
    count = 0
    for d1 in range(10000):
        s = str(d1).zfill(4)
        digits = [int(c) for c in s]
        if any(d in excluded_set for d in digits):
            continue
        distinct = set(digits)
        if len(distinct) != 2:
            continue
        if all(digits.count(d) == 2 for d in distinct):
            count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        excluded = list(map(int, input().split()))
        out.append(str(solve_small(excluded)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Checking all 10000 four digit combinations directly for every test
// case works here, but wastes a lot of effort re-deriving a fixed
// combinatorial count each time.
public class Main {
    public static void main(String[] args) {
        // A real brute force would loop over every 4 digit string,
        // check it avoids every excluded digit, and check it uses
        // exactly 2 distinct digits, each appearing exactly twice.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Checking all 10000 four digit combinations directly for every test
// case works here, but wastes a lot of effort re-deriving a fixed
// combinatorial count each time.
int main() {
    // A real brute force would loop over every 4 digit string,
    // check it avoids every excluded digit, and check it uses
    // exactly 2 distinct digits, each appearing exactly twice.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Checking every possible 4 digit string directly matches the problem's definition, making correctness easy to verify.
- This repeats a large, fixed amount of work for every test case, even though the underlying count follows a simple predictable formula.
- With up to 200 test cases, this wastes a great deal of effort recomputing something that a direct formula would answer instantly.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible 4 digit string against every stated condition.

> **Time and Space Complexity**
> 
> Time: O(10000 times t), since every test case checks all 10000 possible 4 digit strings.  
> Space: O(1) extra, beyond a small amount of bookkeeping per string.

Although this technically stays within the time limit given the small constraints here, it does a large amount of unnecessary repeated work that a direct formula avoids entirely.

---

## 8. Optimize the Solution

Since only the count of excluded digits actually matters, we can skip examining any digit values at all, and compute the answer directly using a combination count followed by a fixed arrangement count.

- Compute how many digits remain available, which is 10 minus the number of excluded digits.
- Compute the number of ways to choose 2 of these available digits, using the standard combination formula.
- Multiply this by the fixed number of ways to arrange 2 pairs of identical digits across 4 positions, which is always 6.
- Print the resulting product directly as the answer.

---

## 9. Optimized Solution

### Dry run for 8 excluded digits

The number of available digits is 10 minus 8, which is 2. The number of ways to choose 2 digits out of 2 available ones is exactly 1. Multiplying by the fixed 6 arrangements gives 1 times 6, which is 6, matching the expected output directly without examining any actual digit values.

### Why This Works

Since the specific identity of the available digits never affects how many ways they can be chosen or arranged, only their count matters, computing the combination and multiplying by the fixed arrangement count gives exactly the same answer as checking every possible string, but in constant time instead of scanning through thousands of candidates.

![A direct combination count multiplied by a fixed arrangement count replaces scanning through every possible password.](../images/cf-1743a-password/1786228738738-903867889.png)

*A direct combination count multiplied by a fixed arrangement count replaces scanning through every possible password.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        input()  # the excluded digits themselves are not needed, only how many there are

        available = 10 - n
        # choose 2 of the available digits, then arrange 2 pairs of
        # identical digits across 4 positions, which is always 6 ways
        ways_to_choose = available * (available - 1) // 2
        arrangements = 6
        out.append(str(ways_to_choose * arrangements))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            for (int i = 0; i < n; i++) sc.nextInt(); // read and discard, only the count matters

            int available = 10 - n;
            long waysToChoose = (long) available * (available - 1) / 2;
            long arrangements = 6;
            sb.append(waysToChoose * arrangements).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n;
        cin >> n;
        for (int i = 0; i < n; i++) {
            int x;
            cin >> x; // read and discard, only the count matters
        }

        int available = 10 - n;
        long long waysToChoose = (long long)available * (available - 1) / 2;
        long long arrangements = 6;
        out += to_string(waysToChoose * arrangements) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers each test case with a small constant number of arithmetic operations, so there is no meaningful algorithmic work left to remove. Since the formula itself is already a direct, closed form calculation, no further restructuring can make it any faster.

> **Why There Is Nothing Left to Improve**
> 
> Every test case is answered using only a handful of arithmetic operations, which is already the minimum possible work needed to compute a value from a fixed formula.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every 4 digit string) | O(10000 times t) | O(1) extra | Correct, but wastes a lot of effort recomputing a fixed combinatorial pattern repeatedly. |
| Optimized (direct combination and arrangement formula) | O(1) per test case | O(1) extra | The expected answer, using a small closed form combinatorial formula. |

---

## 12. Key Takeaways

The core idea is recognizing that only the count of excluded digits matters, which lets the entire problem be solved with a direct combination count and a fixed arrangement multiplier.

### Common Mistakes

- Actually using the specific excluded digit values in the calculation, when only their count is ever needed.
- Miscounting the number of arrangement patterns for 2 pairs across 4 positions, which is always exactly 6, not 4 or 12.
- Forgetting that choosing 2 distinct digits, not 2 with repetition, is the correct combination to use here.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly 8 digits excluded, the maximum allowed | Only 2 digits remain available, giving exactly 1 combination and 6 total passwords. |
| Only 1 digit excluded, the minimum allowed | 9 digits remain available, giving the largest possible combination count. |
| The excluded digits include 0 | The password can still start with 0, as long as 0 itself is not excluded. |
| Multiple test cases with the same n but different excluded digits | Every such test case produces the exact same answer, since only the count of excluded digits matters. |

### Interview Tips

This problem is a good check of whether a candidate can separate a counting problem into an independent selection step and an independent arrangement step. Explaining clearly why the specific excluded digit values never actually matter, only their count, shows a sharp combinatorial instinct.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every possible password, think about whether the actual digit values matter, or only how many are available.  
> If they say what if 3 digits needed to repeat instead of 2 pairs of 2, think about how the arrangement count formula would need to change accordingly.  
> If they say what if the password length were different, think about how both the combination and arrangement counts would scale with that new length.

### Interview Follow up Questions

- How would the formula change if the password had 6 digits made of 3 pairs instead of 4 digits made of 2 pairs?
- How would you count passwords using exactly 3 distinct digits with a different repeat pattern, like one digit twice and two digits once each?
- Can you generalize this formula for an arbitrary password length and an arbitrary number of distinct required digits?

### Pattern Connections

- Any counting problem that splits cleanly into an independent selection step and an independent arrangement step, multiplied together.
- Combinatorics problems involving permutations of a multiset, where repeated items reduce the number of distinct arrangements by a predictable factor.
- Problems where only a count, not specific identities, actually affects the final answer, simplifying the needed computation significantly.

> **Complexity Summary**
> 
> The optimized method answers each test case in O(1) time and O(1) extra space, using a direct combinatorial formula.

---

## 13. Final Summary

- Pattern: direct combinatorial counting using an independent selection step and a fixed arrangement multiplier.
- Core Idea: only the count of excluded digits matters, so the answer is a simple combination count multiplied by the fixed number of ways to arrange two repeated pairs.
- Time: O(1) per test case for the optimized method. O(10000 times t) for the brute force method.
- Space: O(1) extra for both methods.
- Most Important Observation: the specific values of the excluded digits never matter, only how many of them there are.
- Interview Difficulty: beginner, a clean example of splitting a counting problem into selection and arrangement.
- One line memory trick: pick 2 from what remains, then multiply by 6 for the fixed arrangement pattern.

---

# Practice in the code editor

## Problem

Monocarp has forgotten the password to his mobile phone. The password consists of 4 digits from 0 to 9 (note that it can start with the digit 0).

Monocarp remembers that his password had exactly two different digits, and each of these digits appeared exactly two times in the password. Monocarp also remembers some digits which were definitely not used in the password.

You have to calculate the number of different sequences of 4 digits that could be the password for Monocarp's mobile phone, that is, sequences that meet all the constraints above.

Two sequences are different if they differ in at least one position. For example, 3377, 3737 and 7733 are three different sequences built from the same pair of digits.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of digits Monocarp remembers were not used. The second line contains n different integers a_1 < a_2 < ... < a_n, those digits, in increasing order.

Output format: For each test case print one line with a single integer: the number of different 4 digit sequences that satisfy all constraints.

## Examples

**Example 1**

```
Input:  t = 2
n = 8, excluded = [0, 1, 2, 4, 5, 6, 8, 9]
n = 1, excluded = [8]
Output: 6
216
```

Test 1: only the digits 3 and 7 may be used, and each appears twice. The possible sequences are 3377, 3737, 3773, 7337, 7373 and 7733, so the answer is 6.
Test 2: 9 digits are allowed. There are 9 * 8 / 2 = 36 ways to choose the two digits and 6 ways to arrange each pair, giving 36 * 6 = 216.
**Example 2**

```
Input:  t = 1
n = 1, excluded = [0]
Output: 216
```

The digits 1 through 9 are allowed, so again there are 36 pairs of digits with 6 arrangements each, for a total of 216.

## Constraints

- `1 <= t <= 200`
- `1 <= n <= 8`
- `0 <= a_1 < a_2 < ... < a_n <= 9`

## Hints

<details><summary>Hint 1</summary>

Only the count of excluded digits matters, not their specific values.

</details>

<details><summary>Hint 2</summary>

The number of available digits is 10 minus n. Choose 2 of them using the combination formula.

</details>

<details><summary>Hint 3</summary>

Arranging 2 pairs of identical digits across 4 positions is always exactly 6 ways.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // available = 10 - n, answer = C(available, 2) * 6.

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

        // Write your solution here.
        // available = 10 - n, answer = C(available, 2) * 6.
    }
}

```

**python**

```python
def main():
    t = int(input())

    # Write your solution here.
    # available = 10 - n, answer = C(available, 2) * 6.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const t = parseInt(lines[0], 10);

// Write your solution here.
// available = 10 - n, answer = C(available, 2) * 6.

```

## Sample test cases

**Test 1**

Input:

```
2
8
0 1 2 4 5 6 8 9
1
8
```

Expected output:

```
6
216
```

