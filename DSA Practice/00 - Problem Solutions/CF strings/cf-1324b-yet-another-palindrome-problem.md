# Yet Another Palindrome Problem

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: strings, brute force · Category: CF strings

> Deciding whether an array has a palindrome subsequence of length at least 3, by reducing the search to a single repeated value with a gap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1324b-yet-another-palindrome-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1324b-yet-another-palindrome-problem

## Problem Statement

You are given an array of n integers. You need to decide whether it is possible to pick out some of its elements, keeping their original order, so that they form a palindrome of length at least 3. The picked elements do not need to be next to each other in the original array, they only need to keep the same relative order.

![Pick at least 3 elements in order and check if they read the same forward and backward.](../images/cf-1324b-yet-another-palindrome-problem/1786229069833-82247890.png)

*Pick at least 3 elements in order and check if they read the same forward and backward.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether the array contains a subsequence of length at least 3 that is a palindrome. |
| Input | An integer t, then for each test case an integer n followed by n integers between 1 and n. |
| Output | For each test case, print YES if such a subsequence exists, otherwise NO. |
| Constraints | t is up to 100, n is up to 5000 per test case, the total of n across all test cases is at most 5000. |
| Requirements | The chosen elements must keep their relative order but do not need to be adjacent in the array. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | First occurrence tracking to detect a repeated value with room for a middle element. |
| Difficulty | Beginner |
| Tags | Strings, Brute Force |
| Interview Focus | Realizing the problem never needs a long palindrome, only ever a length 3 one. |

---

## Understand the Problem

A palindrome of length 3 only needs its first and last picked elements to match, the middle one can be absolutely anything. So the whole question boils down to: does some value appear at two different positions in the array with at least one element sitting somewhere between those two positions. If so, pick that value, any single element between the two positions, and that same value again, and it forms a valid palindrome.

> **A Simple Way to Picture This**
> 
> Picture bookends on a shelf. If you can find two books with the same title placed with at least one other book between them, you can grab those two matching books plus any single book in between, and you already have a tiny palindrome. It does not matter what the middle book is, only that something exists between the two matching bookends.

---

## Understand with Examples

### Example: 1 2 1

The value 1 appears at position 0 and position 2, with the value 2 sitting between them at position 1. Picking all three elements gives 1, 2, 1, which reads the same forward and backward. The answer is YES.

![Matching values at the two ends with anything in between form a palindrome of length 3.](../images/cf-1324b-yet-another-palindrome-problem/1786229071632-325780387.png)

*Matching values at the two ends with anything in between form a palindrome of length 3.*

### Example: 1 1 2

The value 1 appears at position 0 and position 1, right next to each other with nothing between them. The value 2 only appears once. There is no pair of equal values with any room between them anywhere in the array, so no length 3 palindrome can be formed. The answer is NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A palindrome subsequence longer than 3 always contains a palindrome of length exactly 3 inside it, made from its first element, any middle element, and its last element.  
>   
> Observation 2: So we never need to search for long palindromes at all, only for the shortest possible one, length 3.  
>   
> Observation 3: A length 3 palindrome only needs two equal values with at least one position strictly between them, the middle value can be anything.  
>   
> Observation 4: Tracking the very first position each value appeared at, then checking later occurrences against that first position, is enough to catch the earliest possible gap for every value.

![Any two equal values with a gap between them instantly give a valid length 3 palindrome.](../images/cf-1324b-yet-another-palindrome-problem/1786229073600-744088521.png)

*Any two equal values with a gap between them instantly give a valid length 3 palindrome.*

This shrinks the whole problem down to one simple question: does any value repeat with room to spare between the repeats.

---

## Brute Force Solution

A direct way to check this is to compare every pair of positions in the array, and see if any pair holds equal values that are at least two apart in index.

### Step by step algorithm

- Loop over every position i in the array.
- For each i, loop over every later position j.
- If the values at i and j are equal and j minus i is at least 2, a valid length 3 palindrome exists.
- If no such pair is found after checking everything, the answer is NO.

![Every pair of positions is compared directly for a matching value with a gap.](../images/cf-1324b-yet-another-palindrome-problem/1786229075599-424047524.png)

*Every pair of positions is compared directly for a matching value with a gap.*

**python**

```python
def solve_brute(a):
    n = len(a)
    for i in range(n):
        for j in range(i + 1, n):
            if a[i] == a[j] and j - i >= 2:
                return "YES"
    return "NO"


def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        print(solve_brute(a))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static String solve(int[] a) {
        int n = a.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (a[i] == a[j] && j - i >= 2) return "YES";
            }
        }
        return "NO";
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            sb.append(solve(a)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string solve(vector<int>& a) {
    int n = a.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (a[i] == a[j] && j - i >= 2) return "YES";
        }
    }
    return "NO";
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        cout << solve(a) << "\n";
    }
    return 0;
}
```

### Why the code is written this way

- Comparing every pair directly is the most literal translation of the gapped equal values idea.
- Returning as soon as a valid pair is found avoids unnecessary extra checks once an answer is certain.
- Scanning all pairs revisits many combinations that a value indexed lookup could skip entirely.

---

## Analyze the Brute Force

This approach is correct because it explicitly checks every possible pair of positions, so it can never miss a valid gapped pair if one exists.

> **Time and Space Complexity**
> 
> Time: O(n squared) per test case, from comparing every pair of positions.  
> Space: O(1) extra, beyond the input array.

With the sum of n capped at 5000, this passes comfortably, but it repeats comparisons for values that never matched anything in the first place.

---

## Optimize the Solution

Since every value is guaranteed to be between 1 and n, we can track the very first position each value was seen at using a simple lookup array, instead of comparing every pair of positions directly.

- Walk through the array once from left to right.
- For each value, if it has not been seen before, remember its position.
- If it has been seen before, check whether the current position is at least 2 away from the first time it appeared.
- As soon as one such gap is found, the answer is YES, otherwise after the full scan the answer is NO.

---

## Optimized Solution

### Dry run for 1 2 2 3 2

Position 0 holds value 1, first time seen, recorded. Position 1 holds value 2, first time seen, recorded. Position 2 holds value 2 again, already seen at position 1, and 2 minus 1 is only 1, not enough of a gap yet. Position 3 holds value 3, first time seen. Position 4 holds value 2 again, first seen at position 1, and 4 minus 1 is 3, which is at least 2, so the answer is YES.

### Why This Works

Keeping the earliest position a value was seen at gives every later occurrence of that value the best possible chance at a large gap, since no other occurrence of that value could ever be earlier. If even the first occurrence cannot produce a gap of at least 2 with some later occurrence, no other pairing of that value could do better either, so checking against the first occurrence alone is enough.

![Track the first seen position for each value and check every later occurrence against it.](../images/cf-1324b-yet-another-palindrome-problem/1786229078655-375675644.png)

*Track the first seen position for each value and check every later occurrence against it.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        first = {}
        found = False
        for i, v in enumerate(a):
            if v not in first:
                first[v] = i
            elif i - first[v] >= 2:
                found = True
                break
        out.append("YES" if found else "NO")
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
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            int[] first = new int[n + 1];
            Arrays.fill(first, -1);
            boolean found = false;
            for (int i = 0; i < n; i++) {
                if (first[a[i]] == -1) {
                    first[a[i]] = i;
                } else if (i - first[a[i]] >= 2) {
                    found = true;
                    break;
                }
            }
            sb.append(found ? "YES" : "NO").append("\n");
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
    int t; cin >> t;
    while (t--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        vector<int> first(n + 1, -1);
        bool found = false;
        for (int i = 0; i < n; i++) {
            if (first[a[i]] == -1) {
                first[a[i]] = i;
            } else if (i - first[a[i]] >= 2) {
                found = true;
                break;
            }
        }
        cout << (found ? "YES" : "NO") << "\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

The optimized solution already looks at each element exactly once, updating or checking a lookup array in constant time per element, so there is no algorithmic work left to remove. This is already the minimum possible, since any correct method must at least glance at every element once to know if it repeats.

> **Why There Is Nothing Left to Squeeze**
> 
> Every position is visited exactly once, and each visit does only a constant amount of lookup and comparison work, so the total work is already proportional to n.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compare every pair) | O(n squared) | O(1) | Correct, but repeats comparisons that a value indexed lookup avoids. |
| Optimized (first occurrence tracking) | O(n) | O(n) | The expected answer, uses the bounded value range to look up positions instantly. |

---

## Key Takeaways

The core idea is realizing that only a length 3 palindrome ever needs to be found, and that reduces to a single question about whether any value repeats with enough of a gap between the repeats.

### Common Mistakes

- Trying to search for longer palindromes directly, when checking for a length 3 one is always enough.
- Forgetting that the middle element in a length 3 palindrome can be absolutely anything, it never needs to match either end.
- Comparing a later occurrence of a value against the wrong earlier occurrence instead of the very first one.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every value in the array is distinct | Answer is NO, no value ever repeats. |
| A value repeats but always at adjacent positions | Answer is NO, there is never room for a middle element. |
| A value appears three or more times | Answer is likely YES, since some pair of its occurrences will have a gap. |
| n = 3 with all equal values | Answer is YES, the whole array itself is already a palindrome. |

### Interview Tips

Pointing out early that only a length 3 palindrome needs to be found is the single most important insight here, and it immediately simplifies what could look like a much harder subsequence search problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to check for longer palindromes too, think about how a length 3 palindrome is always hiding inside any longer one.  
> If they say what if the values were not bounded by n, think about switching the lookup array to a hash map.  
> If they say can you find the actual subsequence, think about reporting the first occurrence position, the matching later position, and any index between them.

### Interview Follow up Questions

- Why is it always enough to search only for a length 3 palindrome instead of longer ones?
- How would the solution change if the array values were not bounded between 1 and n?
- Can you extend this approach to actually output the palindrome subsequence itself?

### Pattern Connections

- Any problem that reduces a search for a general structure down to its smallest possible valid case.
- First occurrence or last occurrence tracking problems using a bounded value range as a direct index.
- Two pointer or gap detection problems that only need one pass once the right observation is made.

> **Complexity Summary**
> 
> The optimized solution runs in O(n) time and O(n) space per test case, using one pass and a lookup array sized to the value range.

---

## Final Summary

- Pattern: reducing a long palindrome search down to detecting a length 3 palindrome.
- Core Idea: any value that repeats with a gap of at least one position between the repeats gives a valid answer.
- Time: O(n) for the optimized method. O(n squared) for the brute force pairwise comparison.
- Space: O(n) for the optimized method, O(1) for the brute force.
- Most Important Observation: a palindrome of any length always contains a length 3 palindrome inside it, so searching further is unnecessary.
- Interview Difficulty: easy, once the length 3 reduction is spotted the implementation is immediate.
- One line memory trick: any two matching values with a gap already hand you your palindrome.

---

# Practice in the code editor

## Problem

You are given an array a consisting of n integers.

Your task is to determine whether a has some subsequence of length at least 3 that is a palindrome.

An array b is a subsequence of a if b can be obtained by removing some (possibly zero) elements of a, not necessarily consecutive, without changing the order of the remaining elements. For example, [2], [1,2,1,3] and [2,3] are subsequences of [1,2,1,3], but [1,1,2] and [4] are not.

A palindrome is an array that reads the same backward as forward. In other words, an array b of length k is a palindrome if b_i = b_(k-i+1) for every i from 1 to k. For example, [1234], [1,2,1], [1,3,2,2,3,1] and [10,100,10] are palindromes, while [1,2] and [1,2,3,1] are not.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains an integer n, the length of the array, and the second contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: for each test case print one line containing YES if a has a palindromic subsequence of length at least 3, and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 5, arrays = [[1,2,1], [1,2,2,3,2], [1,1,2], [1,2,2,1], [1,1,2,2,3,3,4,4,5,5]]
Output: YES
YES
NO
YES
NO
```

Test 1: the whole array [1,2,1] is a palindrome of length 3. Test 2: [2,3,2] (positions 2, 4, 5) or [2,2,2] works. Test 3: the only subsequence of length 3 is [1,1,2], which is not a palindrome. Test 4: [1,2,1] (positions 1, 2, 4) works, and so does the whole array. Test 5: every value appears only twice and both copies are adjacent, so there is no pair of equal values with another element between them, and the answer is NO.
**Example 2**

```
Input:  t = 1, arrays = [[1,2,3,4]]
Output: NO
```

All values are distinct, so the first and last elements of any subsequence of length at least 3 differ and none of them is a palindrome.
**Example 3**

```
Input:  t = 1, arrays = [[1,2,3,2,1]]
Output: YES
```

The whole array is already a palindrome of length 5.

## Constraints

- `1 <= t <= 100`
- `3 <= n <= 5000`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 5000`

## Hints

<details><summary>Hint 1</summary>

You never need to search for a palindrome longer than length 3.

</details>

<details><summary>Hint 2</summary>

A length 3 palindrome only needs two equal values with at least one position between them, the middle can be anything.

</details>

<details><summary>Hint 3</summary>

Track the first position each value appears at, then check later occurrences against it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t; cin >> t;
    while (t--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        // Write your solution here.
        // Track the first index each value appears at, look for a gap of at least 2.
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
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            // Write your solution here.
            // Track the first index each value appears at, look for a gap of at least 2.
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
        a = list(map(int, input().split()))
        # Write your solution here.
        # Track the first index each value appears at, look for a gap of at least 2.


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
  const a = lines[idx++].split(' ').map(Number);
  // Write your solution here.
  // Track the first index each value appears at, look for a gap of at least 2.
}

```

## Sample test cases

**Test 1**

Input:

```
5
3
1 2 1
5
1 2 2 3 2
3
1 1 2
4
1 2 2 1
10
1 1 2 2 3 3 4 4 5 5
```

Expected output:

```
YES
YES
NO
YES
NO
```

