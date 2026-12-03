# Find Substring with Given Hash Value

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings · Category: Strings

> Brute force to optimized: recomputing the full polynomial per window versus rolling the hash right to left without division.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-substring-with-given-hash-value  
Code editor: https://algorithmxlr8.io/solve-dsa/find-substring-with-given-hash-value

## 1. Problem Statement

**Problem Summary:** Given a string s of lowercase letters, and parameters power, modulo, k, and a target hashValue, find the substring of s with length k whose hash, computed using the formula val(s[0]) plus val(s[1]) times power, plus val(s[2]) times power squared, and so on up through position k minus 1, all taken modulo the given modulo, equals hashValue.

![](../images/find-substring-with-given-hash-value/1784803595468-810670133.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Find the length k window of s whose polynomial hash under the given formula equals hashValue. |
| Input | s, a string of lowercase letters, and power, modulo, k, hashValue, the formula parameters and target. |
| Output | A single string, the matching length k substring. |
| Constraints | 1 <= k <= s.length <= 20000, values are chosen so the answer is well defined. |
| Requirements | If more than one window happens to share the target hash value, the one with the smallest starting index is the intended answer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A rolling hash computed right to left, avoiding any need for a modular inverse, keeping the leftmost matching window. |
| Difficulty | Advanced |
| Tags | Strings |
| Interview Focus | Recognizing that rolling the hash backward only ever needs multiplication and addition, while rolling it forward would need a modular inverse that may not exist for an arbitrary modulo. |

---

## 3. Understand the Problem

Given a string **s** of lowercase letters, and parameters **power**, **modulo**, **k**, and a target **hashValue**, find the substring of s with length k whose hash, computed using the formula val(s[0]) plus val(s[1]) times power, plus val(s[2]) times power squared, and so on up through position k minus 1, all taken modulo the given modulo, equals hashValue.

> **Analogy: Finding the One Combination That Unlocks a Specific Code**
> 
> Like testing a sliding window of dial positions against a specific target combination, where each dial contributes to an overall code value in a weighted, positional way, searching for the one window whose combined code matches exactly.

![](../images/find-substring-with-given-hash-value/1784709803659-566462574.png)

*Find the length k window whose specific polynomial hash formula matches the target value*

---

## 4. Understand with Examples

### Example: s = "leetcode", power = 7, modulo = 20, k = 2, hashValue = 0

| Step | Result | Why |
|---|---|---|
| The window "ee" has hash value(e) + value(e) times 7, taken mod 20 | this evaluates to exactly 0 | 5 plus 5 times 7 equals 40, and 40 mod 20 is 0 |
| Answer | "ee" | no window earlier in s produces a hash of 0 under this formula |

### Example: s = "fbxzaad", power = 31, modulo = 100, k = 3, hashValue = 32

| Step | Result | Why |
|---|---|---|
| The window "fbx" produces a hash of exactly 32 under this formula | the leftmost window matching the target | 6 plus 2 times 31 plus 24 times 31 squared, all mod 100, equals 32 |
| Answer | "fbx" | the window with the smallest starting index among any that share this hash value |

### Edge case: k equal to the length of s

With only one possible window covering the entire string, that single window must be the answer, since **there is no other window to compare it against**.

---

## 5. How Should We Think?

It helps to ask which direction a rolling hash can safely move in in modular arithmetic, and why that direction matters here specifically.

> 💡 **How Should We Think?**
> 
> Observation 1: Distinct Echo Substrings and Find the Index of the First Occurrence in a String already showed that a hash can roll from one window to the next in O(1), rather than being rebuilt from scratch.  
>   
> Observation 2: Rolling this specific hash forward, left to right, would require dividing out the old leading term by power, and division under an arbitrary modulus generally needs a modular inverse, which does not always exist.  
>   
> Observation 3: Scanning from the end of the string backward avoids this entirely, removing the term that is about to leave the window on the right only ever needs a subtraction and a multiplication by a precomputed power, and adding the new character joining on the left as the new lowest order term only ever needs a multiplication by power and an addition, no division anywhere.  
>   
> Observation 4: Tracing s equal to "fbxzaad" backward reveals something important, the window "bxz" at index 1 happens to share the exact same hash value, 32, as the true answer "fbx" at index 0, so the scan must continue all the way through to index 0, continuing to overwrite the recorded answer on every match, rather than stopping at the first one found, to correctly end on the leftmost match, "fbx".

Recognizing that rolling the hash backward avoids ever needing a modular inverse, and that the scan must continue to the very end overwriting its answer on every match to guarantee the leftmost one wins, is what makes this approach both efficient and correct.

---

## 6. Brute Force Solution

For every possible window of length k, compute its hash completely from scratch using the full polynomial formula, and compare it directly against the target hash value.

### Step by step algorithm

- For every starting position where a window of length k fits, compute that window's hash using the full formula from position 0 of the window through position k minus 1.
- Compare the computed hash against hashValue.
- Return the first window whose hash matches.

**python**

```python
def sub_str_hash(s, power, modulo, k, hash_value):
    n = len(s)
    for start in range(n - k + 1):
        h = 0
        p = 1
        for i in range(k):                                          # recompute the full polynomial from scratch
            val = ord(s[start + i]) - ord('a') + 1
            h = (h + val * p) % modulo
            p = (p * power) % modulo
        if h == hash_value:
            return s[start:start + k]
    return ""


if __name__ == "__main__":
    s = "fbxzaad"
    power = 31
    modulo = 100
    k = 3
    hash_value = 32
    print(sub_str_hash(s, power, modulo, k, hash_value))
```

**java**

```java
public class Main {
    String subStrHash(String s, int power, int modulo, int k, int hashValue) {
        int n = s.length();
        for (int start = 0; start <= n - k; start++) {
            long h = 0, p = 1;
            for (int i = 0; i < k; i++) {                                   // recompute the full polynomial from scratch
                long val = s.charAt(start + i) - 'a' + 1;
                h = (h + val * p) % modulo;
                p = (p * power) % modulo;
            }
            if (h == hashValue) return s.substring(start, start + k);
        }
        return "";
    }

    public static void main(String[] args) {
        String s = "fbxzaad";
        int power = 31;
        int modulo = 100;
        int k = 3;
        int hashValue = 32;
        Main solution = new Main();
        System.out.println(solution.subStrHash(s, power, modulo, k, hashValue));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string subStrHash(string s, int power, int modulo, int k, int hashValue) {
    int n = (int)s.size();
    for (int start = 0; start <= n - k; start++) {
        long long h = 0, p = 1;
        for (int i = 0; i < k; i++) {                                     // recompute the full polynomial from scratch
            long long val = s[start + i] - 'a' + 1;
            h = (h + val * p) % modulo;
            p = (p * power) % modulo;
        }
        if (h == hashValue) return s.substr(start, k);
    }
    return "";
}

int main() {
    string s = "fbxzaad";
    int power = 31;
    int modulo = 100;
    int k = 3;
    int hashValue = 32;
    cout << subStrHash(s, power, modulo, k, hashValue) << endl;
    return 0;
}
```

### Why the code is written this way

- Windows are scanned left to right, so returning immediately on the first match found already guarantees the leftmost matching window is returned.
- Each window's hash is built up term by term using a running power of the base, directly matching the formula's definition.
- A fresh hash and a fresh running power are used for every window, so no information from a previous window is reused at all.

---

## 7. Analyze the Brute Force

Every window's hash is computed exactly as the formula defines it, so the leftmost matching window is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n times k), recomputing the full k term polynomial for each of roughly n windows.  
> **Space:** O(1) extra, not counting the answer substring.

**Limitation:** consecutive windows overlap in all but one character, yet the hash is fully recomputed from the formula's very first term every single time, instead of being updated incrementally.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: recomputing the entire k term polynomial for every window ignores that consecutive windows share all but one character.  
>   
> Why rolling forward, left to right, is awkward: removing the old leading term requires dividing by power under the modulus, which needs a modular inverse that may not exist for an arbitrary modulo.  
>   
> What rolling backward fixes: removing the term about to leave the window becomes a subtraction and a multiplication by a precomputed power, since that term is now the highest order one, and adding a new lowest order term only ever needs a multiply and an add.  
>   
> The core idea: scan from the end of the string toward the beginning, rolling the hash with only multiplication, addition, and subtraction, and keep overwriting the recorded answer on every match so the scan naturally finishes on the leftmost one.

Rolling the hash forward normally requires dividing by power to remove the old leading term, which is unsafe under modular arithmetic without computing a modular inverse. This is avoided entirely by scanning from the end of the string backward instead: rolling the hash to the left only ever requires multiplying the current hash by power and adding the new character's value, both of which are safe operations under a simple modulo, with no division needed at all.

---

## 9. Optimized Solution

Scan from the end of the string, rolling the hash left one character at a time using only multiplication and addition.

### Dry run for s = "fbxzaad", power = 31, modulo = 100, k = 3, hashValue = 32

| Window (right to left) | Rolling update | Hash value |
|---|---|---|
| "aad" (start 4, last window) | built directly, term by term, for the first window processed | 76 (does not match 32) |
| "zaa" (start 3) | remove d's high order contribution, then multiply and add z | 18 (does not match 32) |
| "xza" (start 2) | remove a's high order contribution, then multiply and add x | 91 (does not match 32) |
| "bxz" (start 1) | remove a's high order contribution, then multiply and add b | 32, a match, recorded as the current answer |
| "fbx" (start 0) | remove z's high order contribution, then multiply and add f | 32, also a match, overwrites the recorded answer since the scan continues to the end |

![](../images/find-substring-with-given-hash-value/1784709805357-331073833.png)

*Optimized: roll the hash from right to left using only multiplication and addition, no division*

**python**

```python
def sub_str_hash(s, power, modulo, k, hash_value):
    n = len(s)

    def val(ch):
        return ord(ch) - ord('a') + 1

    current_hash = 0
    high_power = pow(power, k - 1, modulo)
    for i in range(n - 1, n - k - 1, -1):
        current_hash = (current_hash * power + val(s[i])) % modulo    # build the very last window directly

    result_start = n - k if current_hash == hash_value else -1
    for start in range(n - k - 1, -1, -1):
        current_hash = (current_hash - val(s[start + k]) * high_power % modulo) % modulo
        current_hash = (current_hash * power + val(s[start])) % modulo   # roll left with only multiply and add
        current_hash %= modulo
        if current_hash == hash_value:
            result_start = start                                          # keep overwriting, never stop early
    return s[result_start:result_start + k]


if __name__ == "__main__":
    s = "fbxzaad"
    power = 31
    modulo = 100
    k = 3
    hash_value = 32
    print(sub_str_hash(s, power, modulo, k, hash_value))
```

**java**

```java
public class Main {
    String subStrHash(String s, int power, int modulo, int k, int hashValue) {
        int n = s.length();
        long highPower = 1;
        for (int i = 0; i < k - 1; i++) highPower = (highPower * power) % modulo;

        long currentHash = 0;
        for (int i = n - 1; i >= n - k; i--) {
            long val = s.charAt(i) - 'a' + 1;
            currentHash = (currentHash * power + val) % modulo;               // build the very last window directly
        }
        int resultStart = (currentHash == hashValue) ? n - k : -1;
        for (int start = n - k - 1; start >= 0; start--) {
            long removeVal = s.charAt(start + k) - 'a' + 1;
            currentHash = ((currentHash - removeVal * highPower % modulo) % modulo + modulo) % modulo;
            long addVal = s.charAt(start) - 'a' + 1;
            currentHash = (currentHash * power + addVal) % modulo;               // roll left with only multiply and add
            if (currentHash == hashValue) resultStart = start;                     // keep overwriting, never stop early
        }
        return s.substring(resultStart, resultStart + k);
    }

    public static void main(String[] args) {
        String s = "fbxzaad";
        int power = 31;
        int modulo = 100;
        int k = 3;
        int hashValue = 32;
        Main solution = new Main();
        System.out.println(solution.subStrHash(s, power, modulo, k, hashValue));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string subStrHash(string s, int power, int modulo, int k, int hashValue) {
    int n = (int)s.size();
    long long highPower = 1;
    for (int i = 0; i < k - 1; i++) highPower = (highPower * power) % modulo;

    long long currentHash = 0;
    for (int i = n - 1; i >= n - k; i--) {
        long long val = s[i] - 'a' + 1;
        currentHash = (currentHash * power + val) % modulo;                  // build the very last window directly
    }
    int resultStart = (currentHash == hashValue) ? n - k : -1;
    for (int start = n - k - 1; start >= 0; start--) {
        long long removeVal = s[start + k] - 'a' + 1;
        currentHash = ((currentHash - removeVal * highPower % modulo) % modulo + modulo) % modulo;
        long long addVal = s[start] - 'a' + 1;
        currentHash = (currentHash * power + addVal) % modulo;                  // roll left with only multiply and add
        if (currentHash == hashValue) resultStart = start;                        // keep overwriting, never stop early
    }
    return s.substr(resultStart, k);
}

int main() {
    string s = "fbxzaad";
    int power = 31;
    int modulo = 100;
    int k = 3;
    int hashValue = 32;
    cout << subStrHash(s, power, modulo, k, hashValue) << endl;
    return 0;
}
```

### Why This Works

This works because removing the term about to leave the window on the right, now sitting at the highest power position, only ever needs subtracting that term's exact contribution (its value times the precomputed highest power) before multiplying the remaining hash by power and adding the new character joining on the left, reproducing the exact same value the full formula would give for that window, with no division ever required; and because the scan continues all the way to index 0 without stopping early, whichever match has the smallest starting index is guaranteed to be the very last one recorded.

| Case | What Happens | Result |
|---|---|---|
| A window's rolled hash does not equal hashValue | The scan simply continues to the next window further left | Non matching windows are correctly skipped |
| More than one window shares the same hash value | Each match overwrites the previously recorded answer as the scan continues leftward | The scan naturally finishes with the leftmost matching window recorded, as required |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single backward pass with constant work per step.  
> **Space:** O(1) extra, not counting the answer substring.

---

## 10. Complexity Comparison

| Solution | Time | Space | Handles Multiple Matches | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recompute per window) | O(n times k) | O(1) | Yes, returns the first (leftmost) match naturally, scanning forward | Correct, but slow for large n or k. |
| Optimized (right to left rolling hash) | O(n) | O(1) | Yes, by never stopping early while scanning backward | The expected answer, avoiding any modular inverse. |

---

## 11. Key Takeaways

The key trick is direction: rolling a hash window forward normally needs a modular inverse to undo the highest order term, which is awkward and slow, while rolling backward only ever needs a multiply and an add, since the new term being added always becomes the new lowest order term instead.

### Common Mistakes

- Attempting to roll the hash left to right the naive way, which requires dividing by power under a modulus, a genuinely harder operation requiring a modular inverse that does not always exist for an arbitrary modulo.
- Forgetting to take a proper positive modulo after a subtraction, since intermediate values can go negative and produce incorrect comparisons.
- Stopping at the first match found while scanning backward instead of continuing all the way to index 0, which can return the wrong window when more than one window shares the same hash value.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to the full length of s | Only a single window exists and no rolling is needed at all. |
| A modulo value that is not prime | Exactly why the right to left rolling technique, avoiding any need for a modular inverse, is the safe, general approach here. |

### Interview Tips

Explain clearly why scanning backward avoids the need for a modular inverse, since recognizing this specific direction trick is the entire point of this problem beyond a standard rolling hash.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you roll this hash without a modular inverse"**, think: scan right to left, where removing the outgoing term is a subtraction, not a division.  
> If the interviewer says **"what if more than one window matches"**, think: keep scanning to the very end and keep overwriting the recorded answer, so the leftmost match naturally survives.  
> If the interviewer says **"why does this specific direction avoid needing an inverse"**, think: the term leaving the window from the right is always the current highest power term, removable by a plain subtraction, while the new term joining on the left is always the new lowest power term, addable directly.

### Interview Follow-up Questions

- Why does rolling the hash from right to left avoid the need for a modular inverse, while rolling left to right would require one?
- Why must the scan continue all the way to index 0 instead of stopping at the first match found?
- How would this approach change if modulo were guaranteed to be prime?
- How would you adapt this technique to search for the rightmost matching window instead of the leftmost?
- How would you extend this approach to find every window matching the target hash value, not just the leftmost one?

### Pattern Connections

- Distinct Echo Substrings and Find the Index of the First Occurrence in a String, whose rolling hash techniques are extended here with the added twist of rolling in the direction that avoids a modular inverse.
- Any problem involving a rolling computation under a modulus, where checking whether the update needs a division (and therefore a modular inverse) versus only multiplication and addition determines which direction is safe to roll in.
- Any "find the leftmost match among possibly several" problem, where continuing a scan to completion and always overwriting on a match, rather than stopping early, is the standard way to guarantee the correct one is kept.

> **Complexity Summary**
> 
> Brute force: O(n times k) time, O(1) extra space. Optimized (right to left rolling hash): O(n) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** a rolling hash computed right to left, avoiding any need for a modular inverse, keeping the leftmost matching window.
- **Core Idea:** rolling the hash backward only ever needs multiplication, addition, and subtraction, never division, and continuing the scan to completion while always overwriting on a match guarantees the leftmost match is the one kept.
- **Time:** O(n times k) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) extra for both approaches.
- **Most Important Observation:** the direction a rolling computation moves in can determine whether an update needs a division (and a modular inverse) or only multiplication and addition, and choosing the safe direction is the whole trick.
- **Interview Difficulty:** the rolling hash mechanics themselves are standard; recognizing why the backward direction is specifically required here, and why the scan must never stop early, is what shows real depth.
- **One line memory trick:** roll right to left with multiply and add only, and never stop scanning early, since the leftmost match must win.

---

# Practice in the code editor

## Problem

The hash of a 0-indexed string s of length k, given integers p and m, is computed using the following function:

hash(s, p, m) = (val(s[0]) * p^0 + val(s[1]) * p^1 + ... + val(s[k-1]) * p^(k-1)) mod m

where val(s[i]) represents the index of s[i] in the alphabet from val('a') = 1 to val('z') = 26.

You are given a string s and the integers power, modulo, k, and hashValue. Return sub, the first substring of s of length k such that hash(sub, power, modulo) == hashValue.

The test cases will be generated such that an answer always exists.

A substring is a contiguous non-empty sequence of characters within a string. First means the substring with the smallest starting index: several substrings of length k may have the required hash, and only the leftmost one is the answer.

The powers grow very quickly, so reduce every term modulo modulo. Since power and modulo can be up to 10^9, a product of two reduced values can be close to 10^18, so use 64-bit arithmetic.

Input format: the first line contains the string s. The second line contains four integers power, modulo, k and hashValue separated by spaces.

Output format: print the substring of length k (just its characters, without quotes).

## Examples

**Example 1**

```
Input:  s = "leetcode", power = 7, modulo = 20, k = 2, hashValue = 0
Output: "ee"
```

The hash of "ee" is (5 * 7^0 + 5 * 7^1) mod 20 = (5 + 35) mod 20 = 40 mod 20 = 0. The only earlier substring of length 2 is "le" with hash (12 + 5 * 7) mod 20 = 47 mod 20 = 7, so "ee" is the first substring of length 2 with hashValue 0.
**Example 2**

```
Input:  s = "fbxzaad", power = 31, modulo = 100, k = 3, hashValue = 32
Output: "fbx"
```

The hash of "fbx" is (6 * 1 + 2 * 31 + 24 * 31^2) mod 100 = 23132 mod 100 = 32. The hash of "bxz" is (2 * 1 + 24 * 31 + 26 * 31^2) mod 100 = 25732 mod 100 = 32 as well, but "fbx" starts earlier, so it is returned.

## Constraints

- `1 <= k <= s.length <= 2 * 10^4`
- `1 <= power, modulo <= 10^9`
- `0 <= hashValue < modulo`
- `s consists of lowercase English letters only`
- `The test cases are generated such that an answer always exists`

## Hints

<details><summary>Hint 1</summary>

Computing each substring's hash completely from scratch is correct but repeats a lot of work across overlapping windows.

</details>

<details><summary>Hint 2</summary>

A window's hash can be updated incrementally as it slides one position: remove the contribution of the character leaving the window, shift the remaining terms, and add the contribution of the new character entering the window.

</details>

<details><summary>Hint 3</summary>

It is often easier to compute the rolling hash scanning from right to left, since removing the leftmost term (which has the largest power) is awkward, while removing the rightmost term (which always has a fixed power) is simple; adjust your update formula accordingly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;
    long long power, modulo, k, hashValue;
    cin >> power >> modulo >> k >> hashValue;

    // Write your solution here.
    // Print the first (smallest starting index) substring of s with length k
    // whose hash under (power, modulo) equals hashValue.
    // hash(sub) = sum(val(sub[i]) * power^i) mod modulo, where val('a') = 1.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        long power = sc.nextLong();
        long modulo = sc.nextLong();
        long k = sc.nextLong();
        long hashValue = sc.nextLong();

        // Write your solution here.
        // Print the first (smallest starting index) substring of s with length k
        // whose hash under (power, modulo) equals hashValue.
        // hash(sub) = sum(val(sub[i]) * power^i) mod modulo, where val('a') = 1.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    power, modulo, k, hash_value = map(int, input().split())

    # Write your solution here.
    # Print the first (smallest starting index) substring of s with length k
    # whose hash under (power, modulo) equals hash_value.
    # hash(sub) = sum(val(sub[i]) * power^i) mod modulo, where val('a') = 1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const [power, modulo, k, hashValue] = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the first (smallest starting index) substring of s with length k
// whose hash under (power, modulo) equals hashValue.
// hash(sub) = sum(val(sub[i]) * power^i) mod modulo, where val('a') = 1.

```

## Sample test cases

**Test 1**

Input:

```
leetcode
7 20 2 0
```

Expected output:

```
ee
```
**Test 2**

Input:

```
fbxzaad
31 100 3 32
```

Expected output:

```
fbx
```

