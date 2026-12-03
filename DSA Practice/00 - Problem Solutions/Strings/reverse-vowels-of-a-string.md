# Reverse Vowels of a String

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: strings, two-pointers · Category: Strings

> Brute force to optimized: collecting vowels into a separate list versus a two pointer in place swap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-vowels-of-a-string  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-vowels-of-a-string

## 1. Problem Statement

**Problem Summary:** Given a string s, reverse only the vowels within it, leaving every consonant exactly where it already is.

![](../images/reverse-vowels-of-a-string/1784800456172-612943254.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Reverse only the vowel characters of s, leaving every consonant in its original position. |
| Input | s, a string that may contain both uppercase and lowercase letters. |
| Output | A new string with the same consonants in place and the vowels reversed among themselves. |
| Constraints | 1 <= s.length <= 30000, both uppercase and lowercase vowels count as vowels. |
| Requirements | Every consonant must remain at its original index; only the relative order of vowels among themselves is reversed. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two pointers converging from both ends, skipping consonants and swapping only when both land on vowels. |
| Difficulty | Beginner |
| Tags | Strings, Two Pointers |
| Interview Focus | Recognizing that the standard converge-and-swap reversal technique just needs a skip condition added, so only vowel positions ever get swapped. |

---

## 3. Understand the Problem

Given a string **s**, reverse only the vowels within it, leaving every consonant exactly where it already is.

> **Analogy: Swapping Only the Vowel Seats on a Bus**
> 
> Like a bus full of passengers where only the ones labeled as vowels get up and swap seats with each other from opposite ends of the bus, while every consonant passenger stays seated exactly where they started.

![](../images/reverse-vowels-of-a-string/1784708004095-765278535.png)

*Only the vowels swap positions, every consonant stays exactly where it is*

---

## 4. Understand with Examples

### Example: s = "hello"

| Step | Result | Why |
|---|---|---|
| Vowels found: e (index 1), o (index 4) | swap them with each other | these are the only two vowels in the string, so they simply trade positions |
| Answer | "holle" | the e and o have swapped places, every consonant stayed put |

### Example: s = "leetcode"

| Step | Result | Why |
|---|---|---|
| Vowels found in order: e, e, o, e | reversed order: e, o, e, e | reading the collected vowels backward gives the order they should be placed in |
| Answer | "leotcede" | each vowel position now holds the corresponding value from the reversed vowel order |

### Edge case: s = "xyz"

With no vowels present at all, there is nothing to reverse, so the string stays **"xyz"**, unchanged.

---

## 5. How Should We Think?

It helps to ask whether reversing the vowels really requires pulling them out into their own separate structure first.

> 💡 **How Should We Think?**
> 
> Observation 1: Reverse a String already established the two pointer, converge from both ends, swap technique for reversing a sequence entirely in place, with no extra storage needed.  
>   
> Observation 2: Here, not every position should be swapped, only vowels matter, so that same converging two pointer technique needs one addition: a skip condition that advances past any consonant without touching it.  
>   
> Observation 3: The left pointer advances forward whenever it currently sits on a consonant, and the right pointer retreats backward whenever it sits on a consonant, so a swap only ever happens once both pointers have independently arrived at a vowel.  
>   
> Observation 4: Tracing s equal to "leetcode" confirms it, the pointers skip past consonants like the leading l and the trailing d, and swap only the vowel pairs they land on together, converging correctly on "leotcede" with no extra list of collected vowels ever needed.

Recognizing that the standard converge-and-swap reversal only needs a skip condition added for consonants is what removes the need to collect vowels into a separate structure at all.

---

## 6. Brute Force Solution

Collect every vowel found in the string, in order, into a separate list. Reverse that list. Then build a new string by walking through the original string, substituting each vowel position with the next value taken from the reversed vowel list, one at a time, while copying every consonant straight across unchanged.

### Step by step algorithm

- Scan the string once, collecting every vowel found into a list, in order.
- Reverse that list of collected vowels.
- Scan the string again, and at every vowel position, substitute the next unused value from the reversed list, while every consonant is copied unchanged.

**python**

```python
def reverse_vowels(s):
    vowels = set("aeiouAEIOU")
    collected = [ch for ch in s if ch in vowels]                 # every vowel, in original order
    collected.reverse()
    result = []
    idx = 0
    for ch in s:
        if ch in vowels:
            result.append(collected[idx])                          # substitute the next reversed vowel
            idx += 1
        else:
            result.append(ch)                                        # consonants copied unchanged
    return ''.join(result)


if __name__ == "__main__":
    s = "leetcode"
    print(reverse_vowels(s))
```

**java**

```java
import java.util.*;

public class Main {
    String reverseVowels(String s) {
        String vowelSet = "aeiouAEIOU";
        List<Character> collected = new ArrayList<>();
        for (char ch : s.toCharArray()) {
            if (vowelSet.indexOf(ch) != -1) collected.add(ch);            // every vowel, in original order
        }
        Collections.reverse(collected);
        StringBuilder result = new StringBuilder();
        int idx = 0;
        for (char ch : s.toCharArray()) {
            if (vowelSet.indexOf(ch) != -1) {
                result.append(collected.get(idx));                          // substitute the next reversed vowel
                idx++;
            } else {
                result.append(ch);                                            // consonants copied unchanged
            }
        }
        return result.toString();
    }

    public static void main(String[] args) {
        String s = "leetcode";
        Main solution = new Main();
        System.out.println(solution.reverseVowels(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string reverseVowels(string s) {
    string vowelSet = "aeiouAEIOU";
    vector<char> collected;
    for (char ch : s) {
        if (vowelSet.find(ch) != string::npos) collected.push_back(ch);   // every vowel, in original order
    }
    reverse(collected.begin(), collected.end());
    string result;
    int idx = 0;
    for (char ch : s) {
        if (vowelSet.find(ch) != string::npos) {
            result += collected[idx];                                       // substitute the next reversed vowel
            idx++;
        } else {
            result += ch;                                                     // consonants copied unchanged
        }
    }
    return result;
}

int main() {
    string s = "leetcode";
    cout << reverseVowels(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Vowels are collected in their original left to right order first, so reversing that list afterward directly produces the order they should be placed back in.
- A separate index tracks which reversed vowel to use next, since vowel positions are encountered in the same relative order during both scans.
- Every consonant is copied through unchanged in the second scan, since only vowel positions are ever substituted.

---

## 7. Analyze the Brute Force

Every consonant stays in its original position and every vowel position receives values in reversed order, so this correctly reverses just the vowels.

> **Time and Space Complexity**
> 
> **Time:** O(n), for the two passes over the string.  
> **Space:** O(n), for the separate collected vowels list and the new result string.

**Limitation:** collecting the vowels into their own separate list is unnecessary. The same swapping can be done directly within the string itself using two pointers converging from both ends.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it builds an entirely separate list just to hold the vowels in reversed order, when the string itself already has room to hold every value it needs.  
>   
> What the two pointer converge and swap technique fixes directly: swapping values found at the two ends and moving inward reverses a sequence with zero extra storage, exactly as it does for reversing a whole string.  
>   
> What has to change for this problem specifically: a skip condition is needed, since consonants must never move, only vowels should ever be swapped.  
>   
> The core idea: advance whichever pointer currently sits on a consonant, and only swap, then advance both pointers, once they have both landed on a vowel at the same time.

Use two pointers, one starting at the front of the string and one at the back. Advance the front pointer forward whenever it sits on a consonant, and move the back pointer backward whenever it sits on a consonant. Once both pointers land on vowels, swap them directly, then move both pointers one step further inward, repeating until they cross.

---

## 9. Optimized Solution

Two pointers converging from both ends, skipping consonants and swapping vowels directly.

### Dry run for s = "leetcode"

| Left pointer | Right pointer | Action |
|---|---|---|
| 0 (l, consonant) | 7 (e, vowel) | advance left pointer past the consonant |
| 1 (e, vowel) | 7 (e, vowel) | both are vowels, swap (same letter, no visible change) |
| 2 (e, vowel) | 6 (d, consonant) | retreat right pointer past the consonant |
| 2 (e, vowel) | 5 (o, vowel) | both are vowels, swap e and o |
| 3 (t, consonant) | 4 (c, consonant) | advance left pointer past the consonant, pointers then meet and stop |

![](../images/reverse-vowels-of-a-string/1784708005796-708453614.png)

*Optimized: two pointers converge from both ends, swapping only when both sit on vowels*

**python**

```python
def reverse_vowels(s):
    vowels = set("aeiouAEIOU")
    chars = list(s)
    left, right = 0, len(chars) - 1
    while left < right:
        if chars[left] not in vowels:
            left += 1                                              # skip consonants from the left
        elif chars[right] not in vowels:
            right -= 1                                               # skip consonants from the right
        else:
            chars[left], chars[right] = chars[right], chars[left]       # both are vowels, swap them
            left += 1
            right -= 1
    return ''.join(chars)


if __name__ == "__main__":
    s = "leetcode"
    print(reverse_vowels(s))
```

**java**

```java
public class Main {
    String reverseVowels(String s) {
        String vowelSet = "aeiouAEIOU";
        char[] chars = s.toCharArray();
        int left = 0, right = chars.length - 1;
        while (left < right) {
            if (vowelSet.indexOf(chars[left]) == -1) {
                left++;                                                    // skip consonants from the left
            } else if (vowelSet.indexOf(chars[right]) == -1) {
                right--;                                                     // skip consonants from the right
            } else {
                char temp = chars[left];
                chars[left] = chars[right];
                chars[right] = temp;                                          // both are vowels, swap them
                left++;
                right--;
            }
        }
        return new String(chars);
    }

    public static void main(String[] args) {
        String s = "leetcode";
        Main solution = new Main();
        System.out.println(solution.reverseVowels(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string reverseVowels(string s) {
    string vowelSet = "aeiouAEIOU";
    int left = 0, right = (int)s.size() - 1;
    while (left < right) {
        if (vowelSet.find(s[left]) == string::npos) {
            left++;                                                      // skip consonants from the left
        } else if (vowelSet.find(s[right]) == string::npos) {
            right--;                                                       // skip consonants from the right
        } else {
            swap(s[left], s[right]);                                        // both are vowels, swap them
            left++;
            right--;
        }
    }
    return s;
}

int main() {
    string s = "leetcode";
    cout << reverseVowels(s) << endl;
    return 0;
}
```

### Why This Works

This works because the two pointers only ever advance past confirmed consonants and only ever swap when both are confirmed to be sitting on vowels, so every swap correctly exchanges two vowel positions while every consonant is left completely untouched throughout the entire scan.

| Case | What Happens | Result |
|---|---|---|
| One or both pointers currently sit on a consonant | That pointer advances inward by one without any swap | Consonants are never moved from their original position |
| Both pointers currently sit on a vowel | The two characters are swapped, then both pointers move one step further inward | Vowel positions are correctly exchanged from the outside in |

> **Time and Space Complexity**
> 
> **Time:** O(n), each pointer moves inward at most n times total.  
> **Space:** O(n) in Python and Java, to hold a mutable copy of the immutable input string (O(1) extra in C++, where strings are already mutable in place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Extra Structure | Interview Recommendation |
|---|---|---|---|---|
| Brute force (collect, reverse, substitute) | O(n) | O(n) | A separate list of collected vowels | Correct, but uses more storage than necessary. |
| Optimized (two pointers, skip and swap) | O(n) | O(n) or O(1) depending on string mutability | None beyond a mutable copy where needed | The expected answer, the standard converge-and-swap pattern with a skip condition. |

---

## 11. Key Takeaways

The two pointer approach avoids the intermediate list of collected vowels entirely, doing the swap directly within the string itself as the pointers converge, which is the same "converge from both ends" pattern used for reversing an entire string or array.

### Common Mistakes

- Forgetting that vowel checks must be case insensitive, since both uppercase and lowercase vowels count.
- Advancing both pointers on every iteration regardless of whether a swap actually happened, which can skip over valid vowel positions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string with no vowels at all | The pointers simply pass through without ever swapping anything. |
| A string that is entirely vowels | Reverses completely, identical to a full string reversal. |

### Interview Tips

Mention the language specific nuance around string mutability: some languages need an explicit mutable copy (an array of characters) before this in place swapping technique can be applied at all.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the extra vowel list"**, think: two pointers converging from both ends, skipping consonants, swapping only vowels.  
> If the interviewer says **"what if the string is immutable in this language"**, think: copy it into a mutable array of characters first, then apply the same in place technique.  
> If the interviewer says **"what about uppercase vowels"**, think: check membership against both cases, or normalize case before checking.

### Interview Follow-up Questions

- Why does the skip condition need to check both the left and right pointer's current character before deciding to swap?
- How would you adapt this to reverse only the consonants instead of the vowels?
- How would this approach change if the string could contain other special, non-alphabetic characters that should also stay untouched, like digits or punctuation?
- How would you count the total number of swaps performed without changing the final result?
- How would you reverse vowels across a sentence made of multiple words, treating word boundaries as fixed points?

### Pattern Connections

- Reverse a String, whose two pointer converge-and-swap technique is the direct, unmodified ancestor of the technique used here.
- Valid Palindrome, whose two pointers also skip over irrelevant characters (there, non-alphanumeric ones) before comparing, the same skip-then-act shape applied here to consonants.
- Any in place rearrangement problem where only a subset of positions, identified by some condition, should actually move or swap, while everything else stays fixed.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space for the separate vowel list and result string. Optimized: O(n) time, O(n) or O(1) extra space depending on whether the language's strings are mutable in place.

---

## 12. Final Summary

- **Pattern:** two pointers converging from both ends, skipping consonants and swapping only when both land on vowels.
- **Core Idea:** the standard converge-and-swap reversal technique needs only a skip condition added, advancing past consonants untouched and swapping only genuine vowel pairs, to reverse just the vowels with no extra storage.
- **Time:** O(n) for both the brute force and optimized approaches.
- **Space:** O(n) for the brute force's separate vowel list, O(n) or O(1) for the optimized approach depending on string mutability.
- **Most Important Observation:** a reversal technique built for an entire sequence can be narrowed to only a subset of positions just by adding a skip condition, no fundamentally new technique is required.
- **Interview Difficulty:** straightforward once the two pointer reversal pattern is known; remembering the case insensitive vowel check and the skip-then-swap order is what avoids small bugs.
- **One line memory trick:** skip consonants from either side, swap only when both pointers land on vowels.

---

# Practice in the code editor

## Problem

Given a string s, reverse only all the vowels in the string and return it.

The vowels are 'a', 'e', 'i', 'o', and 'u', and they can appear in both lower and upper cases, more than once.

Every character that is not a vowel (consonants, digits, spaces, punctuation) stays at exactly the same index. The vowels keep their own case but their order is reversed: the first vowel in s swaps places with the last vowel, the second with the second to last, and so on. The letter 'y' is not a vowel. A string with zero or one vowel is returned unchanged.

Two pointers work well: move one from the left and one from the right, each skipping non vowels, and swap when both point at vowels.

Input format: a single line containing s.

Output format: print the string after reversing its vowels.

## Examples

**Example 1**

```
Input:  s = "hello"
Output: holle
```

The vowels are e (index 1) and o (index 4). Swapping them gives "holle".
**Example 2**

```
Input:  s = "leetcode"
Output: leotcede
```

The vowels in order are e, e, o, e. Reversed they are e, o, e, e, and putting them back into the vowel positions gives "leotcede".
**Example 3**

```
Input:  s = "DesignGurus"
Output: DusugnGires
```

The vowels in order are e, i, u, u. Reversed they are u, u, i, e. The consonants D, s, g, n, G, r, s stay where they are, giving "DusugnGires".

## Constraints

- `1 <= s.length <= 3 * 10^5`
- `s consists of printable ASCII characters`

## Hints

<details><summary>Hint 1</summary>

This is similar to reversing a whole string with two pointers, except consonants should stay exactly where they are.

</details>

<details><summary>Hint 2</summary>

Use two pointers starting at both ends of the string, but only advance a pointer past a character that is NOT a vowel, leaving it untouched.

</details>

<details><summary>Hint 3</summary>

When both pointers are sitting on vowels, swap them and move both pointers inward.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print s with only its vowels reversed in place.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();

        // Write your solution here.
        // Print s with only its vowels reversed in place.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print s with only its vowels reversed in place.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').replace(/\n$/, '');

// Write your solution here.
// Print s with only its vowels reversed in place.

```

## Sample test cases

**Test 1**

Input:

```
hello
```

Expected output:

```
holle
```
**Test 2**

Input:

```
leetcode
```

Expected output:

```
leotcede
```

