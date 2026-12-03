# Reversing Encryption

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: implementation, strings, math · Category: CF data Structures

> Decrypting a string encrypted by reversing prefixes at every divisor length, by reapplying the same reversals in opposite order.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-999b-reversing-encryption  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-999b-reversing-encryption

## 1. Problem Statement

A string s of length n is encrypted by finding every divisor of n, listing them from largest to smallest, and for each divisor d, reversing the prefix of s consisting of its first d characters. Given the resulting encrypted string t, we need to recover the original string s that produces t when this exact encryption process is applied to it.

![Encryption reverses prefixes using every divisor of n from largest to smallest, and we need to reverse this exact process.](../images/cf-999b-reversing-encryption/1786229034157-255561826.png)

*Encryption reverses prefixes using every divisor of n from largest to smallest, and we need to reverse this exact process.*

| Field | Detail |
|---|---|
| Problem Summary | Given a string encrypted by reversing prefixes at every divisor length from largest to smallest, recover the original string. |
| Input | An integer n, then a line containing the encrypted string t of length n. |
| Output | The original string s that encrypts to t. |
| Constraints | n is between 1 and 100, and the string consists only of lowercase Latin letters. |
| Requirements | The original string is guaranteed to exist and be unique. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Reversing a sequence of operations by applying them in opposite order. |
| Difficulty | Beginner |
| Tags | Implementation, Strings, Math |
| Interview Focus | Recognizing that since every operation here is a reversal, and reversals are their own inverse, undoing the whole sequence just means repeating it in reverse order. |

---

## 3. Understand the Problem

Reversing a segment of a string twice always restores it back to its original order, meaning a reversal is its own exact inverse. Given a sequence of reversal operations applied one after another, undoing the entire sequence means applying the very same operations again, but in the opposite order from how they were originally applied. Since encryption reverses prefixes using divisors from largest to smallest, decryption reverses the exact same prefixes, but processed from smallest to largest instead.

> **A Simple Way to Picture This**
> 
> Picture folding a piece of paper along a series of creases, one after another. To unfold it back to its original flat shape, you would undo the folds in the exact opposite order they were made. Since a reversal fold, when done a second time, unfolds itself, running through the same creases from last to first perfectly reverses the entire process.

---

## 4. Understand with Examples

### Example: encrypted string rocesfedoc, n = 10

The divisors of 10 are 1, 2, 5, and 10. Encryption applied these in the order 10, 5, 2, 1, so decryption applies them in the reverse order, 1, 2, 5, 10. Reversing the first character alone changes nothing, then reversing the first two characters, then the first five, then the entire string, correctly recovers codeforces.

![Applying the same prefix reversals in reverse order, smallest divisor first, correctly undoes the encryption.](../images/cf-999b-reversing-encryption/1786229037076-649738076.png)

*Applying the same prefix reversals in reverse order, smallest divisor first, correctly undoes the encryption.*

### Example: single character string z, n = 1

With n equal to 1, the only divisor is 1 itself, and reversing a single character prefix changes nothing at all. The original string is identical to the encrypted string, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A reversal operation is its own inverse, since reversing the same segment twice restores the original order.  
>   
> Observation 2: Undoing a sequence of operations, each being its own inverse, requires applying them again in the exact opposite order they were originally performed.  
>   
> Observation 3: Since encryption processes divisors of n from largest to smallest, decryption should process the very same divisors from smallest to largest instead.  
>   
> Observation 4: Finding every divisor of n is simple given the small constraint on n, and reversing each prefix directly completes the decryption.

![Since reversals undo themselves, running the same sequence of prefix reversals in reverse order recovers the original string.](../images/cf-999b-reversing-encryption/1786229039875-520115392.png)

*Since reversals undo themselves, running the same sequence of prefix reversals in reverse order recovers the original string.*

This means the whole problem reduces to finding the divisors of n and reversing prefixes in increasing divisor order.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible rearrangement of the given characters, re-encrypt each candidate, and check whether it matches the given encrypted string.

### Step by step algorithm

- Generate every possible permutation of the characters in the encrypted string.
- For each permutation, run the full encryption process on it.
- Compare the resulting encrypted string against the given input.
- Return the first permutation that produces a match.

![Trying every possible rearrangement of characters directly grows factorially and is far too slow.](../images/cf-999b-reversing-encryption/1786229042790-713298426.png)

*Trying every possible rearrangement of characters directly grows factorially and is far too slow.*

**python**

```python
from itertools import permutations


def encrypt(s, n):
    s = list(s)
    for d in range(n, 0, -1):
        if n % d == 0:
            s[:d] = s[:d][::-1]
    return "".join(s)


def solve_small(t, n):
    # try every possible rearrangement of the characters, only
    # feasible for very short strings
    for perm in set(permutations(t)):
        candidate = "".join(perm)
        if encrypt(candidate, n) == t:
            return candidate
    return t


def main():
    n = int(input())
    t = input().strip()
    print(solve_small(t, n))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible rearrangement of characters directly is only
// shown conceptually here, since it does not scale beyond tiny strings.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every permutation of the given
        // characters, re-encrypt each one, and check for a match.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible rearrangement of characters directly is only
// shown conceptually here, since it does not scale beyond tiny strings.
int main() {
    // A real brute force would try every permutation of the given
    // characters, re-encrypt each one, and check for a match.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every permutation directly matches the idea of searching for the correct original string, making correctness easy to verify on tiny inputs.
- The number of permutations grows factorially with the string length, making this approach infeasible almost immediately.
- This ignores the much simpler structural fact that reversals are self inverse, doing far more work than necessary.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely searches through candidate strings and verifies the encryption result directly.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), since every permutation requires a full re-encryption to check.  
> Space: O(n), for storing each candidate permutation.

Even with n capped at 100, this factorial approach is completely impractical, since the number of permutations vastly exceeds any feasible computation.

---

## 8. Optimize the Solution

Instead of searching through permutations, we directly exploit the fact that reversals undo themselves, applying the exact same sequence of prefix reversals used during encryption, but in the opposite order.

- Find every divisor of n.
- Sort these divisors in increasing order, the opposite of how encryption processed them.
- For each divisor in this increasing order, reverse the prefix of that exact length.
- The resulting string is the original, decrypted string.

---

## 9. Optimized Solution

### Dry run for rocesfedoc, n = 10

The divisors of 10, in increasing order, are 1, 2, 5, and 10. Reversing the first character does nothing. Reversing the first two characters turns ro into or, giving orcesfedoc. Reversing the first five characters turns orces into secro, giving secrofedoc. Reversing the entire string gives codeforces, matching the expected output.

### Why This Works

Since every individual reversal is its own exact inverse, and the original encryption applied these reversals in a specific order, applying the exact same reversals again but in the opposite order perfectly retraces the process backward, undoing each step exactly as it was originally done, in reverse.

![Applying the same prefix reversals in increasing divisor order exactly undoes the original encryption.](../images/cf-999b-reversing-encryption/1786229046704-117842143.png)

*Applying the same prefix reversals in increasing divisor order exactly undoes the original encryption.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    t = list(input().strip())

    # find every divisor of n, in increasing order
    divisors = [d for d in range(1, n + 1) if n % d == 0]

    for d in divisors:
        t[:d] = t[:d][::-1]

    print("".join(t))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        char[] t = sc.next().toCharArray();

        List<Integer> divisors = new ArrayList<>();
        for (int d = 1; d <= n; d++) {
            if (n % d == 0) divisors.add(d);
        }

        for (int d : divisors) {
            int lo = 0, hi = d - 1;
            while (lo < hi) {
                char tmp = t[lo];
                t[lo] = t[hi];
                t[hi] = tmp;
                lo++;
                hi--;
            }
        }

        System.out.println(new String(t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string t;
    cin >> t;

    vector<int> divisors;
    for (int d = 1; d <= n; d++) {
        if (n % d == 0) divisors.push_back(d);
    }

    for (int d : divisors) {
        reverse(t.begin(), t.begin() + d);
    }

    cout << t << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already finds the divisors and applies each corresponding reversal exactly once, which is already the minimum work needed, since every divisor used during encryption must also be used during decryption. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every divisor of n used during encryption must be applied exactly once during decryption as well, and the optimized method already achieves this with no repeated or wasted work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every permutation) | O(n factorial times n) | O(n) | Completely infeasible beyond the tiniest strings. |
| Optimized (reverse operations in opposite order) | O(n squared) in the worst case | O(n) | The expected answer, directly undoing the encryption using its self inverse property. |

---

## 12. Key Takeaways

The core idea is recognizing that a sequence of self inverse operations, like reversals, can always be undone by repeating them in the exact opposite order they were originally applied.

### Common Mistakes

- Applying the reversals in the same order as encryption instead of the reverse order, which would not correctly undo the process.
- Forgetting to include n itself as one of its own divisors, missing the full string reversal step entirely.
- Reversing suffixes instead of prefixes, misreading which part of the string each operation actually affects.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | The only divisor is 1, and reversing a single character prefix changes nothing, so the string is unchanged. |
| n is prime | Only the divisors 1 and n itself exist, so decryption applies just two reversal steps. |
| n has many divisors | Every one of them must be applied in increasing order to correctly reverse the encryption. |
| The string is a palindrome | Even though many reversals may not visibly change the string, applying every step correctly still recovers the true original. |

### Interview Tips

This problem is a clean test of recognizing self inverse operations and knowing that undoing a sequence of them means running the same sequence backward. Explaining this principle clearly, rather than searching for the original string directly, shows a strong grasp of operation reversibility.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid searching for the original string directly, think about whether the operations used to create the encrypted string can simply be undone.  
> If they say why does reversing in the opposite order work, think about what happens when you reverse the same segment of a string twice in a row.  
> If they say what if the operations were not all self inverse, think about how you would need to know the actual inverse operation for each step, not just repeat it directly.

### Interview Follow up Questions

- How would the solution change if the encryption used a mix of reversals and rotations instead of only reversals?
- How would you verify that a given decrypted string is indeed correct without knowing the answer in advance?
- Can you generalize this reversal principle to any sequence of self inverse operations applied to a data structure?

### Pattern Connections

- Any problem where undoing a sequence of self inverse operations requires simply reapplying them in reverse order.
- Divisor enumeration problems in general, where finding all divisors of a small number is a simple, fast preprocessing step.
- String transformation problems, where recognizing the reversibility of an operation avoids an unnecessary search for the original input.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared) time in the worst case, dominated by the prefix reversals, using O(n) space for the string itself.

---

## 13. Final Summary

- Pattern: reversing a sequence of self inverse operations by applying them in opposite order.
- Core Idea: since prefix reversal is its own inverse, decrypting means applying the same reversals used during encryption, but in the opposite, increasing divisor order.
- Time: O(n squared) worst case for the optimized method. O(n factorial times n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: a reversal undoes itself, so reversing a whole sequence of reversals just means repeating them backward.
- Interview Difficulty: beginner, a clean example of exploiting operation reversibility instead of searching for an answer directly.
- One line memory trick: find the divisors, reverse prefixes smallest to largest, done.

---

# Practice in the code editor

## Problem

A string s of length n can be encrypted by the following algorithm:
- iterate over all divisors of n in decreasing order (from n down to 1);
- for each divisor d, reverse the substring s[1 ... d] (the prefix of s that starts at position 1 and ends at position d).

For example, the above algorithm applied to the string s = codeforces leads to the following changes: codeforces -> secrofedoc -> orcesfedoc -> rocesfedoc -> rocesfedoc. The last reverse operation does not change the string because d = 1.

You are given the encrypted string t. Your task is to decrypt this string, that is, to find a string s such that the above algorithm turns s into t. It can be proven that this string s always exists and is unique.

Notes:
- Positions are numbered from 1. The divisors of 10 used above are 10, 5, 2 and 1.

Input format:
The first line contains a single integer n, the length of the string. The second line contains the encrypted string t, made of n lowercase Latin letters.

Output format:
Print the decrypted string s.

## Examples

**Example 1**

```
Input:  n = 10, t = "rocesfedoc"
Output: codeforces
```

Encrypting codeforces reverses the prefixes of length 10, 5, 2 and 1 in this order and produces rocesfedoc, as shown in the statement. So the original string is codeforces.
**Example 2**

```
Input:  n = 16, t = "plmaetwoxesisiht"
Output: thisisexampletwo
```

Encrypting thisisexampletwo reverses the prefixes of length 16, 8, 4, 2 and 1 in this order, which produces plmaetwoxesisiht.
**Example 3**

```
Input:  n = 1, t = "z"
Output: z
```

With n = 1 the only divisor is 1, and reversing a single letter changes nothing, so s = t.

## Constraints

- `1 <= n <= 100`
- `t consists of n lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

A prefix reversal is its own inverse: reversing the same prefix twice restores the original.

</details>

<details><summary>Hint 2</summary>

Encryption applies reversals for every divisor of n from largest to smallest.

</details>

<details><summary>Hint 3</summary>

Decryption applies the exact same reversals, but from smallest divisor to largest.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Find divisors of n in increasing order, reverse each prefix in that order.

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

        // Write your solution here.
        // Find divisors of n in increasing order, reverse each prefix in that order.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Find divisors of n in increasing order, reverse each prefix in that order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const n = parseInt(lines[0], 10);
const t = lines[1].trim();

// Write your solution here.
// Find divisors of n in increasing order, reverse each prefix in that order.

```

## Sample test cases

**Test 1**

Input:

```
10
rocesfedoc
```

Expected output:

```
codeforces
```
**Test 2**

Input:

```
16
plmaetwoxesisiht
```

Expected output:

```
thisisexampletwo
```
**Test 3**

Input:

```
1
z
```

Expected output:

```
z
```

