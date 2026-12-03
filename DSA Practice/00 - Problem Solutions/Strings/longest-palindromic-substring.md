# Longest Palindromic Substring

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: strings · Category: Strings

> Brute force to optimized: checking every substring versus expand around center versus Manacher's algorithm.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-palindromic-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-palindromic-substring

## 1. Problem Statement

**Problem Summary:** Given a string s, return the longest substring of it that reads the same forward and backward.

![](../images/longest-palindromic-substring/1784800934312-670153276.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the longest contiguous substring of s that is a palindrome. |
| Input | s, a string of length n, consisting of lowercase or uppercase letters and digits. |
| Output | A single string, the longest palindromic substring found. |
| Constraints | 1 <= s.length <= 1000. |
| Requirements | If multiple substrings tie for the longest palindrome, any one of them is an acceptable answer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Expand outward from every possible center, further optimized with Manacher's algorithm reusing mirrored radius information. |
| Difficulty | Intermediate |
| Tags | Strings |
| Interview Focus | Recognizing that every palindrome is defined by its own center, so trying every center and expanding outward is more direct than verifying every substring independently. |

---

## 3. Understand the Problem

Given a string **s**, return the longest substring of it that reads the same forward and backward.

> **Analogy: Finding the Longest Mirror Image Inside a Sentence**
> 
> Like scanning a long word or phrase for the longest stretch that reads identically whether read left to right or right to left, the same way a name like "racecar" mirrors perfectly around its middle letter.

![](../images/longest-palindromic-substring/1784708400703-327831467.png)

*Find the longest stretch of characters that reads the same in both directions*

---

## 4. Understand with Examples

### Example: s = "babad"

| Step | Result | Why |
|---|---|---|
| "bab" reads the same both ways, and so does "aba" | both are valid, equally long answers | both substrings mirror perfectly around their own middle character |
| Answer | "bab" (or "aba") | either is accepted since they tie for the longest palindrome |

### Example: s = "cbbd"

| Step | Result | Why |
|---|---|---|
| "bb" reads the same both ways, and no longer substring does | the longest palindrome here has length 2 | no 3 or 4 character substring of "cbbd" mirrors perfectly |
| Answer | "bb" | the longest genuine palindrome present in the string |

### Edge case: s = "a" (a single character)

A single character is trivially its own palindrome, so the answer is simply **"a"**.

---

## 5. How Should We Think?

It helps to ask what actually defines a palindrome structurally, rather than treating every substring as an independent guess to verify.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force checks every substring directly with a two pointer palindrome test, the same symmetric comparison used in Valid Palindrome, but it repeats this check across a huge number of overlapping candidate substrings independently.  
>   
> Observation 2: Every palindrome is uniquely defined by its own center, either a single character for an odd length palindrome, or the gap between two characters for an even length one, so instead of picking two ends and checking inward, a center can be picked and expansion can happen outward.  
>   
> Observation 3: Trying every one of the 2n minus 1 possible centers and expanding each one outward only as far as both sides genuinely keep matching finds the true longest palindrome directly, with no separate substring extraction and verification step at all.  
>   
> Observation 4: Repeated Substring Pattern already showed that reusing previously learned structural information, instead of recomputing it from scratch, can drop a problem's complexity further; Manacher's algorithm applies that same idea here, reusing an already known mirrored radius whenever the current center falls inside a previously found palindrome, confirmed by tracing s equal to "babad" through the full algorithm to the correct answer, "bab".

Recognizing that a palindrome is defined by its center, not its two ends, is what replaces verifying every substring independently with expanding outward from every possible center.

---

## 6. Brute Force Solution

Check every possible substring directly, verify whether each one is a palindrome, and keep track of the longest one found.

### Step by step algorithm

- For every starting index i and every ending index j at or after i, extract the substring from i to j.
- Check whether that substring reads the same forward and backward.
- Keep the longest substring found that passes the check.

**python**

```python
def longest_palindrome(s):
    n = len(s)
    best = ""
    for i in range(n):                                      # every possible starting index
        for j in range(i, n):                                  # every possible ending index
            candidate = s[i:j + 1]
            if candidate == candidate[::-1] and len(candidate) > len(best):
                best = candidate                                    # verify it is a palindrome directly
    return best


if __name__ == "__main__":
    s = "babad"
    print(longest_palindrome(s))
```

**java**

```java
public class Main {
    String longestPalindrome(String s) {
        int n = s.length();
        String best = "";
        for (int i = 0; i < n; i++) {                             // every possible starting index
            for (int j = i; j < n; j++) {                           // every possible ending index
                String candidate = s.substring(i, j + 1);
                if (isPalindrome(candidate) && candidate.length() > best.length()) {
                    best = candidate;                                       // verify it is a palindrome directly
                }
            }
        }
        return best;
    }

    boolean isPalindrome(String str) {
        int left = 0, right = str.length() - 1;
        while (left < right) {
            if (str.charAt(left) != str.charAt(right)) return false;
            left++; right--;
        }
        return true;
    }

    public static void main(String[] args) {
        String s = "babad";
        Main solution = new Main();
        System.out.println(solution.longestPalindrome(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindrome(const string& str) {
    int left = 0, right = (int)str.size() - 1;
    while (left < right) {
        if (str[left] != str[right]) return false;
        left++; right--;
    }
    return true;
}

string longestPalindrome(string s) {
    int n = (int)s.size();
    string best = "";
    for (int i = 0; i < n; i++) {                              // every possible starting index
        for (int j = i; j < n; j++) {                            // every possible ending index
            string candidate = s.substr(i, j - i + 1);
            if (isPalindrome(candidate) && candidate.size() > best.size()) {
                best = candidate;                                     // verify it is a palindrome directly
            }
        }
    }
    return best;
}

int main() {
    string s = "babad";
    cout << longestPalindrome(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Every possible pair of start and end indices is tried, so every possible substring of s is considered exactly once.
- Each candidate is verified using the same two pointer, converge from both ends, palindrome check used in Valid Palindrome.
- Only a longer valid palindrome ever replaces the current best, so the running best always reflects the longest one confirmed so far.

---

## 7. Analyze the Brute Force

Every possible substring is directly checked, so the true longest palindrome is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), for O(n squared) substrings, each taking up to O(n) to verify.  
> **Space:** O(n), for the substrings being built and checked.

**Limitation:** most substrings are checked completely independently, even though palindromes have a useful structural property: a longer palindrome always contains a shorter palindrome at its exact center.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it builds and verifies an enormous number of overlapping substrings independently, throwing away the fact that palindromes are naturally centered.  
>   
> What expanding from a center fixes directly: starting at a single potential center and growing outward only while both sides genuinely match finds the exact widest palindrome at that center, with no wasted verification of substrings that could never be maximal.  
>   
> What has to be covered to catch every case: both single character centers, for odd length palindromes, and the gaps between characters, for even length ones, since a palindrome can center on either.  
>   
> The core idea: try all 2n minus 1 possible centers, expand each outward while matching, and keep the widest successful expansion found across all of them.

Every palindrome has a center, either a single character (for odd length palindromes) or a gap between two characters (for even length palindromes). For each of the 2n minus 1 possible centers, expand outward one step at a time in both directions simultaneously, as long as the characters on both sides keep matching. The widest successful expansion at any center gives the longest palindrome centered there, and the best across all centers is the overall answer.

---

## 9. Optimized Solution

Try every possible center and expand outward while both sides match.

### Dry run for s = "babad", center at index 1 (the "a")

| Expansion step | Left character | Right character | Match |
|---|---|---|---|
| radius 0 (just the center) | a | a | yes, "a" is a palindrome |
| radius 1 | b (index 0) | b (index 2) | yes, "bab" is a palindrome |
| radius 2 | out of bounds on the left | d (index 4) | stop, cannot expand further |

![](../images/longest-palindromic-substring/1784708402774-582692331.png)

*Optimized: expand outward from every possible center, single character and between character*

**python**

```python
def longest_palindrome(s):
    def expand(left, right):
        while left >= 0 and right < len(s) and s[left] == s[right]:
            left -= 1
            right += 1
        return s[left + 1:right]                                # the widest match found from this center

    best = ""
    for center in range(len(s)):
        odd = expand(center, center)                              # single character center
        even = expand(center, center + 1)                          # between two characters center
        for candidate in (odd, even):
            if len(candidate) > len(best):
                best = candidate
    return best


if __name__ == "__main__":
    s = "babad"
    print(longest_palindrome(s))
```

**java**

```java
public class Main {
    String longestPalindrome(String s) {
        String best = "";
        for (int center = 0; center < s.length(); center++) {
            String odd = expand(s, center, center);                       // single character center
            String even = expand(s, center, center + 1);                   // between two characters center
            if (odd.length() > best.length()) best = odd;
            if (even.length() > best.length()) best = even;
        }
        return best;
    }

    String expand(String s, int left, int right) {
        while (left >= 0 && right < s.length() && s.charAt(left) == s.charAt(right)) {
            left--;
            right++;
        }
        return s.substring(left + 1, right);                                // the widest match found from this center
    }

    public static void main(String[] args) {
        String s = "babad";
        Main solution = new Main();
        System.out.println(solution.longestPalindrome(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string expandFromCenter(const string& s, int left, int right) {
    while (left >= 0 && right < (int)s.size() && s[left] == s[right]) {
        left--;
        right++;
    }
    return s.substr(left + 1, right - left - 1);                          // the widest match found from this center
}

string longestPalindrome(string s) {
    string best = "";
    for (int center = 0; center < (int)s.size(); center++) {
        string odd = expandFromCenter(s, center, center);                    // single character center
        string even = expandFromCenter(s, center, center + 1);                // between two characters center
        if (odd.size() > best.size()) best = odd;
        if (even.size() > best.size()) best = even;
    }
    return best;
}

int main() {
    string s = "babad";
    cout << longestPalindrome(s) << endl;
    return 0;
}
```

### Why This Works

This works because expanding outward from a center only continues while the characters on both sides genuinely match, so the moment expansion stops, the widest palindrome centered there has been found exactly, and repeating this for every possible center guarantees the true longest palindrome anywhere in the string is discovered.

| Case | What Happens | Result |
|---|---|---|
| The palindrome has odd length | Expanding from a single character center, both sides at equal distance, finds it | A center like the middle "a" in "bab" is correctly identified |
| The palindrome has even length | Expanding from a center placed between two characters finds it | A pair like "bb" in "cbbd" is correctly identified |

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the 2n minus 1 centers can expand up to O(n) times.  
> **Space:** O(1) extra, not counting the answer substring.

---

## 10. Further Optimization: Manacher's Algorithm

The expand around center approach still redoes work whenever two overlapping palindromes exist. Manacher's algorithm processes every center in a single left to right pass, and whenever the current center falls inside a previously found palindrome, it reuses the already known radius of the mirrored position on the other side of that palindrome's center as a starting point, only expanding further when genuinely necessary. This brings the total work for all centers combined down to linear time.

### Dry run insight for s = "babad" (conceptual)

| Step | Result |
|---|---|
| Process center for "bab", find radius 1 | record this palindrome's boundaries |
| Process the next center, which falls inside "bab"'s boundaries | reuse the mirrored center's already known radius instead of expanding from scratch |
| Only expand further if the reused radius reaches the boundary of the current known palindrome | avoids re-checking characters already confirmed to match |

![](../images/longest-palindromic-substring/1784708404648-767233135.png)

*Further optimization: reuse previously computed radius information from mirrored centers*

**python**

```python
def longest_palindrome(s):
    if not s:
        return ""
    transformed = "#" + "#".join(s) + "#"                    # insert separators so every palindrome has odd length
    n = len(transformed)
    radius = [0] * n
    center = right = 0
    for i in range(n):
        if i < right:
            mirror = 2 * center - i
            radius[i] = min(right - i, radius[mirror])           # reuse the mirrored center's known radius
        while i - radius[i] - 1 >= 0 and i + radius[i] + 1 < n and \
                transformed[i - radius[i] - 1] == transformed[i + radius[i] + 1]:
            radius[i] += 1                                         # only expand further if genuinely needed
        if i + radius[i] > right:
            center, right = i, i + radius[i]
    max_radius = max(radius)
    center_index = radius.index(max_radius)
    start = (center_index - max_radius) // 2
    return s[start:start + max_radius]


if __name__ == "__main__":
    s = "babad"
    print(longest_palindrome(s))
```

**java**

```java
public class Main {
    String longestPalindrome(String s) {
        if (s.isEmpty()) return "";
        StringBuilder sb = new StringBuilder("#");
        for (char ch : s.toCharArray()) sb.append(ch).append('#');   // insert separators for odd length palindromes
        String transformed = sb.toString();
        int n = transformed.length();
        int[] radius = new int[n];
        int center = 0, right = 0;
        for (int i = 0; i < n; i++) {
            if (i < right) {
                int mirror = 2 * center - i;
                radius[i] = Math.min(right - i, radius[mirror]);          // reuse the mirrored center's known radius
            }
            while (i - radius[i] - 1 >= 0 && i + radius[i] + 1 < n &&
                   transformed.charAt(i - radius[i] - 1) == transformed.charAt(i + radius[i] + 1)) {
                radius[i]++;                                                // only expand further if genuinely needed
            }
            if (i + radius[i] > right) { center = i; right = i + radius[i]; }
        }
        int maxRadius = 0, centerIndex = 0;
        for (int i = 0; i < n; i++) {
            if (radius[i] > maxRadius) { maxRadius = radius[i]; centerIndex = i; }
        }
        int start = (centerIndex - maxRadius) / 2;
        return s.substring(start, start + maxRadius);
    }

    public static void main(String[] args) {
        String s = "babad";
        Main solution = new Main();
        System.out.println(solution.longestPalindrome(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestPalindrome(string s) {
    if (s.empty()) return "";
    string transformed = "#";
    for (char ch : s) { transformed += ch; transformed += '#'; }        // insert separators for odd length palindromes
    int n = (int)transformed.size();
    vector<int> radius(n, 0);
    int center = 0, right = 0;
    for (int i = 0; i < n; i++) {
        if (i < right) {
            int mirror = 2 * center - i;
            radius[i] = min(right - i, radius[mirror]);                     // reuse the mirrored center's known radius
        }
        while (i - radius[i] - 1 >= 0 && i + radius[i] + 1 < n &&
               transformed[i - radius[i] - 1] == transformed[i + radius[i] + 1]) {
            radius[i]++;                                                     // only expand further if genuinely needed
        }
        if (i + radius[i] > right) { center = i; right = i + radius[i]; }
    }
    int maxRadius = 0, centerIndex = 0;
    for (int i = 0; i < n; i++) {
        if (radius[i] > maxRadius) { maxRadius = radius[i]; centerIndex = i; }
    }
    int start = (centerIndex - maxRadius) / 2;
    return s.substr(start, maxRadius);
}

int main() {
    string s = "babad";
    cout << longestPalindrome(s) << endl;
    return 0;
}
```

### Code walkthrough

- Separator characters are inserted between every pair of original characters so that every palindrome, odd or even length in the original string, becomes an odd length palindrome in the transformed string, unifying both cases into one procedure.
- When the current position falls within the rightmost boundary of a previously discovered palindrome, its mirrored position's already known radius gives a safe starting radius, since the two sides of that outer palindrome must mirror each other.
- Expansion only continues past that reused starting radius when genuinely necessary, and the outer boundary is updated whenever a new palindrome extends further right than any found so far.

> **Time and Space Complexity**
> 
> **Time:** O(n), every position's expansion work is bounded by the total growth of the rightmost known palindrome boundary across the whole pass.  
> **Space:** O(n), for the transformed string and the radius array.

---

## 11. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (verify every substring) | O(n cubed) | O(n) | No, every substring checked independently | Correct, but far too slow for anything but tiny strings. |
| Optimized (expand around center) | O(n squared) | O(1) extra | No, but avoids building intermediate substrings | The expected answer, intuitive and sufficient for most interviews. |
| Further optimized (Manacher's algorithm) | O(n) | O(n) | Yes, mirrored radius information is reused directly | The strongest answer, worth naming when explicitly asked to do better. |

---

## 12. Key Takeaways

The expand around center approach is usually sufficient and much easier to implement correctly under interview pressure, while Manacher's algorithm is the specialized linear time technique worth mentioning when asked to optimize further, since it exploits the mirror symmetry inherent to palindromes.

### Common Mistakes

- Forgetting to check both odd length centers (single character) and even length centers (between two characters), which misses valid even length palindromes entirely.
- Recomputing a palindrome check on an already built substring instead of expanding directly on the original string, which wastes memory building many intermediate substrings.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single character string | Trivially its own answer. |
| A string where the whole string itself is a palindrome | The center expansion from the middle correctly identifies it as the longest possible answer. |

### Interview Tips

Present the expand around center approach first, since it is intuitive and sufficient for most interviews, then mention Manacher's algorithm by name as the further optimization if explicitly asked to do better than O(n squared).

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every substring"**, think: expand outward from every possible center instead.  
> If the interviewer says **"can you do better than O(n squared)"**, think: Manacher's algorithm, reusing mirrored radius information in a single linear pass.  
> If the interviewer says **"how do you handle even length palindromes"**, think: expand from a center placed between two characters, not just from single characters.

### Interview Follow-up Questions

- Why must both single character and between character centers be tried to catch every possible palindrome?
- How does Manacher's algorithm guarantee linear time despite the nested-looking expansion step inside its main loop?
- How would you count the total number of palindromic substrings instead of just finding the longest one?
- How would you find the longest palindromic subsequence, which does not need to be contiguous, and how would that approach differ?
- How would you adapt this approach to find the longest palindrome that is also a prefix of the string?

### Pattern Connections

- Valid Palindrome, whose two pointer, converge from both ends, palindrome check is the verification step reused directly inside the brute force here.
- Repeated Substring Pattern, whose KMP prefix-suffix array is the same "reuse previously learned structure instead of recomputing" instinct that Manacher's algorithm applies to palindrome radii.
- Any problem involving symmetric structure around a center point, where expanding outward from every candidate center is often more direct than verifying complete candidates independently.

> **Complexity Summary**
> 
> Brute force: O(n cubed) time, O(n) space. Optimized (expand around center): O(n squared) time, O(1) extra space. Further optimized (Manacher's algorithm): O(n) time, O(n) space.

---

## 13. Final Summary

- **Pattern:** expand outward from every possible center, further optimized with Manacher's algorithm reusing mirrored radius information.
- **Core Idea:** every palindrome is defined by its own center, so trying all 2n minus 1 centers and expanding outward while matching finds the answer directly, and reusing mirrored radius information reduces this further to linear time.
- **Time:** O(n cubed) for the brute force, O(n squared) for expand around center, O(n) for Manacher's algorithm.
- **Space:** O(n) for the brute force, O(1) extra for expand around center, O(n) for Manacher's algorithm.
- **Most Important Observation:** a palindrome's center, not its endpoints, is the natural anchor to search from, and mirror symmetry around a known palindrome's center lets already computed information be reused instead of recomputed.
- **Interview Difficulty:** expand around center is standard and expected; Manacher's algorithm is advanced and worth naming, but rarely required to implement from memory under time pressure.
- **One line memory trick:** expand outward from every center, both single character and between character, and keep the widest match.

---

# Practice in the code editor

## Problem

Given a string s, return the longest palindromic substring in s.

A substring is a contiguous non-empty sequence of characters within the string, and a palindrome reads the same forwards and backwards. Every single character is a palindrome, so the answer always has length at least 1.

If several different substrings share the maximum length, this judge expects the one that starts at the smallest index. This is the one found first by the standard expand-around-center scan that moves the center from left to right and only replaces the best answer when a strictly longer palindrome is found.

Input format: One line containing the string s.

Output format: Print the longest palindromic substring (the leftmost one if there is a tie).

## Examples

**Example 1**

```
Input:  s = "babad"
Output: "bab"
```

Both "bab" and "aba" are palindromes of length 3, and no longer palindrome exists. "bab" starts at index 0 and "aba" at index 1, so "bab" is printed.
**Example 2**

```
Input:  s = "cbbd"
Output: "bb"
```

The longest palindromic substring is "bb" at indices 1 and 2.
**Example 3**

```
Input:  s = "racecarxyz"
Output: "racecar"
```

"racecar" reads the same in both directions and has length 7. No longer palindrome exists.

## Constraints

- `1 <= s.length <= 1000`
- `s consist of only digits and English letters`

## Hints

<details><summary>Hint 1</summary>

Every palindrome has a center: either a single character (odd length) or a gap between two characters (even length).

</details>

<details><summary>Hint 2</summary>

For each possible center, expand outward in both directions as long as the characters on each side keep matching, tracking the longest palindrome found this way.

</details>

<details><summary>Hint 3</summary>

There are exactly 2n - 1 possible centers for a string of length n (n single-character centers and n-1 between-character centers), so trying every one of them and expanding is enough to guarantee finding the true longest palindrome.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Print the longest palindromic substring of s.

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

        // Write your solution here.
        // Print the longest palindromic substring of s.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the longest palindromic substring of s.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the longest palindromic substring of s.

```

## Sample test cases

**Test 1**

Input:

```
babad
```

Expected output:

```
bab
```
**Test 2**

Input:

```
cbbd
```

Expected output:

```
bb
```
**Test 3**

Input:

```
a
```

Expected output:

```
a
```

