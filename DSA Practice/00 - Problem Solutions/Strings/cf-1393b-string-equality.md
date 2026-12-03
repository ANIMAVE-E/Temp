# String Equality

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: strings, greedy · Category: Strings

> Decide if free swaps plus bumping k equal letters forward can turn one string into another, using a single carry-forward pass over the alphabet.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1393b-string-equality  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1393b-string-equality

## Problem Statement

Ashish has two strings a and b, each of length n, made of lowercase English letters, and an integer k. He wants to turn a into b using any number of two kinds of moves on a: swap any two neighboring characters, or, if some k consecutive characters in a are all the same letter c, and c is not z, replace all k of them with the next letter. Decide whether a can be turned into b.

![Neighboring swaps freely rearrange the string, and a full run of k matching letters can be bumped up to the next letter.](../images/cf-1393b-string-equality/1786229720438-258834706.png)

*Neighboring swaps freely rearrange the string, and a full run of k matching letters can be bumped up to the next letter.*

| Field | Detail |
|---|---|
| Problem Summary | Given strings a and b of the same length and an integer k, decide if a can be turned into b using neighbor swaps and bumping k consecutive equal letters up to the next letter. |
| Input | Several test cases, each with n and k, then string a, then string b. |
| Output | For each test case, Yes if a can become b, No otherwise. |
| Constraints | n is up to 10 to the power 6, k is between 1 and n, the sum of n across all test cases is bounded by 10 to the power 6. |
| Requirements | Both operations may be used any number of times, in any order. Letter z cannot be bumped any further. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Letter frequency counting with a carry-forward rule. |
| Difficulty | Intermediate |
| Tags | Strings, Greedy |
| Interview Focus | Recognizing that unlimited neighboring swaps make character order irrelevant, which turns a string transformation problem into a counting problem over 26 letters. |

---

## Understand the Problem

Since neighboring swaps can be used any number of times, they can rearrange the letters of a into absolutely any order, exactly like sorting a deck of cards one adjacent swap at a time. That means the actual positions of letters never matter, only how many of each letter exist. The real question becomes: starting from the letter counts of a, and only ever being allowed to convert exactly k copies of one letter into k copies of the next letter, can we reach the exact letter counts of b?

> **A Simple Way to Picture This**
> 
> Picture 26 buckets, one for each letter a through z, holding the counts from string a. The only allowed move is to take exactly k items out of one bucket and drop them into the next bucket over. Letter z has no next bucket, so its items can never move again. We want to know if some sequence of these moves can turn the buckets from a's counts into exactly b's counts.

---

## Understand with Examples

### Example: aaabba into ddddcc, with k = 2

String a has 4 a's and 2 b's. String b needs 4 d's and 2 c's. Starting at the a bucket, all 4 a's are excess, since b needs 0 a's, and 4 is a multiple of 2, so all 4 move into the b bucket, joining the 2 already there, giving 6. All 6 are excess at b, since b needs 0 b's, and 6 is a multiple of 2, so all 6 move into the c bucket. Now c holds 6, but b only needs 2 c's, leaving 4 excess, again a multiple of 2, which moves into the d bucket. That gives exactly 4 d's, which is precisely what b needs. Every bucket now matches, so the answer is Yes.

![Excess letters are pushed forward one bucket at a time, always in exact multiples of k.](../images/cf-1393b-string-equality/1786229722424-626761382.png)

*Excess letters are pushed forward one bucket at a time, always in exact multiples of k.*

### Example: abc into bcd, with k = 3

String a has one a, one b, one c. String b needs one b, one c, one d. At the a bucket, all 1 a is excess, since b needs 0 a's, but 1 is not a multiple of k, which is 3. There is no way to move just 1 letter forward, since the operation always moves exactly k of them together. The answer is No.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Unlimited neighboring swaps mean only the count of each letter matters, never their positions.  
>   
> Observation 2: Process the 26 letters in order from a to z, keeping a running count that starts as a's count for that letter plus anything pushed forward from the previous letter.  
>   
> Observation 3: At each letter, the current count must be at least b's required count for that letter, since letters can only move forward, never backward.  
>   
> Observation 4: The leftover excess at each letter must be an exact multiple of k, since the bump operation always moves exactly k letters at a time, never more or fewer.  
>   
> Observation 5: Whatever excess remains gets carried forward to the next letter. At letter z, there is nowhere left to carry excess to, so it must be exactly zero.

![Carrying excess forward one letter at a time, in exact multiples of k, decides the whole answer.](../images/cf-1393b-string-equality/1786229724087-136517182.png)

*Carrying excess forward one letter at a time, in exact multiples of k, decides the whole answer.*

This means the whole problem reduces to a single pass through the alphabet, tracking one running excess value.

---

## Brute Force Solution

A more roundabout way to think about this is to simulate the actual operations, trying every possible swap and every possible valid bump at each step, searching through the space of reachable strings to see if b ever appears.

### Step by step algorithm

- Start from string a as the current state.
- Generate every string reachable by one swap or one valid bump from the current state.
- Add every newly seen string to a queue of states still to explore.
- Continue exploring until either b is found among the reachable states, or no new states are left to explore.

![Every reachable string is explored one operation at a time, searching for whether b ever appears.](../images/cf-1393b-string-equality/1786229725656-385267761.png)

*Every reachable string is explored one operation at a time, searching for whether b ever appears.*

**python**

```python
def reachable_contains(a, b, k):
    from collections import deque
    n = len(a)
    seen = {a}
    queue = deque([a])
    while queue:
        cur = queue.popleft()
        if cur == b:
            return True
        # try every swap
        for i in range(n - 1):
            lst = list(cur)
            lst[i], lst[i + 1] = lst[i + 1], lst[i]
            nxt = "".join(lst)
            if nxt not in seen:
                seen.add(nxt)
                queue.append(nxt)
        # try every valid bump
        for i in range(n - k + 1):
            window = cur[i:i + k]
            if len(set(window)) == 1 and window[0] != "z":
                c = window[0]
                nxt = cur[:i] + chr(ord(c) + 1) * k + cur[i + k:]
                if nxt not in seen:
                    seen.add(nxt)
                    queue.append(nxt)
    return b in seen
```

**java**

```java
// Conceptual only, this brute force explores an enormous state space
// and is not practical to run for n beyond a handful of characters.
```

### Why the code is written this way

- Every reachable string is discovered exactly once, using a set to avoid revisiting the same state twice.
- Both operation types are tried from every state, since either one might be needed to eventually reach b.
- The search stops the moment b is found, or once nothing new is left to explore.

---

## Analyze the Brute Force

This method is correct, since it genuinely explores every state reachable through any sequence of the two allowed operations.

> **Time and Space Complexity**
> 
> Time and Space: both exponential in n, since the number of distinct reachable strings can grow enormously with even a handful of characters and operations.

With n up to 10 to the power 6, this approach could never finish, or even fit in memory, for anything beyond the tiniest test strings. It is only useful here as a way to confirm the counting rule on small cases.

---

## Optimize the Solution

Instead of simulating individual operations, count how many times each letter appears in a and in b, then walk through the alphabet from a to z, carrying any excess count forward in exact multiples of k.

- Count the occurrences of every letter in a and in b.
- Walk through the letters from a to z. At each letter, add anything carried forward from the previous letter to a's count for this letter.
- The excess, current count minus b's required count, must be zero or positive, and must be an exact multiple of k. If not, the answer is No.
- Carry that excess forward to the next letter. At z, the excess must be exactly zero, since there is no letter beyond z to carry it to.

---

## Optimized Solution

### Dry run for zz into aa, with k = 1

String a has 2 z's, string b needs 2 a's and 0 z's. At the a bucket, a's count is 0, but b needs 2, and since letters can only move forward, never backward, there is no way to reach 2 a's starting from 0. The answer is No immediately.

### Why This Works

Since a letter can only ever be bumped forward, never backward, and always in groups of exactly k, the count needed at each letter can only be supplied by what started there in a, plus whatever excess was pushed forward from the letter just before it. Checking this one letter at a time, left to right, correctly accounts for every possible sequence of bump operations, since the order they happen in never changes the final counts, only the intermediate steps do.

![Walking through the alphabet once, carrying excess counts forward, replaces simulating every operation.](../images/cf-1393b-string-equality/1786229727244-492479130.png)

*Walking through the alphabet once, carrying excess counts forward, replaces simulating every operation.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, k = map(int, data[idx].split()); idx += 1
        a = data[idx]; idx += 1
        b = data[idx]; idx += 1
        cnt_a = [0] * 26
        cnt_b = [0] * 26
        for ch in a:
            cnt_a[ord(ch) - 97] += 1
        for ch in b:
            cnt_b[ord(ch) - 97] += 1
        ok = True
        for c in range(26):
            excess = cnt_a[c] - cnt_b[c]
            if excess < 0 or excess % k != 0:
                ok = False
                break
            if c < 25:
                cnt_a[c + 1] += excess
            elif excess != 0:
                ok = False
                break
        out.append("Yes" if ok else "No")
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
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        for (int tc = 0; tc < t; tc++) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            int k = Integer.parseInt(st.nextToken());
            String a = sc.nextLine();
            String b = sc.nextLine();
            long[] cntA = new long[26];
            long[] cntB = new long[26];
            for (char ch : a.toCharArray()) cntA[ch - 'a']++;
            for (char ch : b.toCharArray()) cntB[ch - 'a']++;
            boolean ok = true;
            for (int c = 0; c < 26; c++) {
                long excess = cntA[c] - cntB[c];
                if (excess < 0 || excess % k != 0) { ok = false; break; }
                if (c < 25) cntA[c + 1] += excess;
                else if (excess != 0) { ok = false; break; }
            }
            sb.append(ok ? "Yes" : "No").append("\n");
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
    while (t--) {
        long long n, k;
        cin >> n >> k;
        string a, b;
        cin >> a >> b;
        vector<long long> cntA(26, 0), cntB(26, 0);
        for (char ch : a) cntA[ch - 'a']++;
        for (char ch : b) cntB[ch - 'a']++;
        bool ok = true;
        for (int c = 0; c < 26; c++) {
            long long excess = cntA[c] - cntB[c];
            if (excess < 0 || excess % k != 0) { ok = false; break; }
            if (c < 25) cntA[c + 1] += excess;
            else if (excess != 0) { ok = false; break; }
        }
        cout << (ok ? "Yes" : "No") << "\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Counting the letters in a and b already takes O(n) time, and walking through the fixed 26 letters afterward is a constant amount of extra work. This is already the fastest possible way to solve this problem, since every character of both strings has to be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem comes down to one running excess value carried across 26 fixed buckets. There is nothing left to simplify, the single left to right pass over the alphabet is already the simplest correct method.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate operations) | Exponential in n | Exponential in n | Correct in principle, but completely infeasible beyond tiny strings. |
| Optimized (letter count carry-forward) | O(n) | O(1) extra, 26 buckets | The expected answer, one pass to count and one pass over the alphabet. |

---

## Key Takeaways

The core idea is realizing that unlimited neighboring swaps erase all positional information, turning a string transformation problem into a pure counting problem, then modeling the bump operation as pushing exact multiples of k forward through the alphabet.

### Common Mistakes

- Trying to reason about actual character positions or specific swap sequences, when only the letter counts ever matter.
- Forgetting that excess at each letter must be an exact multiple of k, not just any non negative amount.
- Forgetting the special case at z, where any leftover excess makes the answer No, since z can never be bumped further.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| a and b are already identical | Every letter's excess is 0, which is always a multiple of k, answer is Yes. |
| k equals n | The only way to bump is if the entire string is one repeated letter. |
| b requires a letter that never appears anywhere in a or before it in the alphabet | That letter's required count can never be reached, answer is No. |
| Excess remains at letter z | Always No, since z has nowhere left to carry excess to. |

### Interview Tips

This problem rewards recognizing which operation, swapping, actually removes information from the problem, here positional order, leaving only counts to reason about. Explaining clearly why the bump operation must move exact multiples of k, and why the carry-forward direction only ever goes from a to z, shows a solid grasp of the underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if swaps were not allowed at all, think about how position would suddenly matter, turning this into a much harder problem involving matching specific runs.  
>   
> If they say what if the bump operation could also move backward, think about whether the carry-forward direction would still be well defined, or whether cycles of exchange become possible.  
>   
> If they say can you reconstruct one valid sequence of operations, not just decide Yes or No, think about replaying the excess calculations to know exactly how many bumps happen at each letter.

### Interview Follow up Questions

- How would you reconstruct one actual valid sequence of swaps and bumps, not just decide feasibility?
- What changes if the bump operation could also move a letter backward, to the previous letter?
- How would you solve this if swaps were not allowed at all, so character positions mattered?
- Can you compute, for a fixed a and k, every string b that is reachable, instead of checking one specific b?

### Pattern Connections

- Frequency counting problems, where only how many of each element exist matters, not their order.
- Carry-forward or chip-firing style problems, where excess at one position flows into the next.
- Problems where recognizing a free operation, like unlimited swaps, eliminates an entire dimension of the search space.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space beyond the 26 letter buckets, one pass to count and one pass to carry excess forward.

---

## Final Summary

- Pattern: letter frequency counting with a carry-forward rule across the alphabet.
- Core Idea: unlimited swaps make only letter counts matter, and the bump operation pushes exact multiples of k forward from one letter to the next.
- Time: O(n) for the optimized method. Exponential for the brute force operation simulation.
- Space: O(1) extra, 26 fixed buckets, for the optimized method.
- Most Important Observation: excess at each letter must be a non negative exact multiple of k, and any leftover excess at z makes the answer No.
- Interview Difficulty: medium, a clean example of stripping away irrelevant structure, here position, before solving what remains.
- One line memory trick: count letters, then carry the leftover forward in chunks of k, letter by letter.

---

# Practice in the code editor

## Problem

Ashish has two strings a and b, each of length n, and an integer k. The strings contain only lowercase English letters.

He wants to convert string a into string b by performing some (possibly zero) operations on a. In one operation he can either:
- choose an index i (1 <= i <= n - 1) and swap a_i and a_(i+1), or
- choose an index i (1 <= i <= n - k + 1) such that a_i, a_(i+1), ..., a_(i+k-1) are all equal to some character c with c != z, and replace each of them with the next character c + 1 (a becomes b, b becomes c, and so on).

He can perform any number of operations, and only on string a. Determine whether it is possible to convert a into b.

Notes:
- Because adjacent swaps are free, only the count of each letter matters.
- Letters can only move up the alphabet, and always in groups of exactly k equal letters.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and k. The second line contains the string a and the third line contains the string b.

Output format:
For each test case print Yes if a can be converted into b and No otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  t = 4, cases: (k = 3, a = "abc", b = "bcd"), (k = 2, a = "abba", b = "azza"), (k = 1, a = "zz", b = "aa"), (k = 2, a = "aaabba", b = "ddddcc")
Output: No
Yes
No
Yes
```

Case 1: no three equal letters ever exist, so no letter can be raised; No. Case 2: raise the two b letters together again and again until they become z; Yes. Case 3: letters can never go down from z to a; No. Case 4: the four a are raised in pairs to b, giving six b; the six b are raised to c; two c stay and the other four are raised to d; Yes.
**Example 2**

```
Input:  t = 1, cases: (k = 2, a = "aa", b = "bb")
Output: Yes
```

The two a letters form a group of k = 2 equal letters, so one operation turns them into bb.
**Example 3**

```
Input:  t = 1, cases: (k = 1, a = "aa", b = "bb")
Output: Yes
```

With k = 1 every letter can be raised on its own, so each a becomes b.

## Constraints

- `1 <= t <= 10^5`
- `2 <= n <= 10^6`
- `1 <= k <= n`
- `a and b consist of lowercase English letters`
- `The sum of n over all test cases does not exceed 10^6`

## Hints

<details><summary>Hint 1</summary>

Unlimited neighboring swaps mean only how many of each letter exist matters, never their positions.

</details>

<details><summary>Hint 2</summary>

Count the letters in a and b, then walk through the alphabet from a to z, carrying any excess forward.

</details>

<details><summary>Hint 3</summary>

At each letter, the excess (current count minus required count) must be non negative and an exact multiple of k. Any leftover excess at z means No.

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
        long long n, k;
        cin >> n >> k;
        string a, b;
        cin >> a >> b;

        // Write your solution here.
        // Count letters, then carry excess forward through the alphabet in multiples of k.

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
        for (int tc = 0; tc < t; tc++) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            int k = Integer.parseInt(st.nextToken());
            String a = sc.nextLine();
            String b = sc.nextLine();

            // Write your solution here.
            // Count letters, then carry excess forward through the alphabet in multiples of k.
        }
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t = int(data[idx]); idx += 1
    for _ in range(t):
        n, k = map(int, data[idx].split()); idx += 1
        a = data[idx]; idx += 1
        b = data[idx]; idx += 1

        # Write your solution here.
        # Count letters, then carry excess forward through the alphabet in multiples of k.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++];
  const b = lines[idx++];

  // Write your solution here.
  // Count letters, then carry excess forward through the alphabet in multiples of k.
}

```

## Sample test cases

**Test 1**

Input:

```
4
3 3
abc
bcd
4 2
abba
azza
2 1
zz
aa
6 2
aaabba
ddddcc
```

Expected output:

```
No
Yes
No
Yes
```

