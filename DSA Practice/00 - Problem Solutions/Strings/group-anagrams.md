# Group Anagrams

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: strings, hash-table · Category: Strings

> Brute force to optimized: scanning existing groups versus a hash map keyed by sorted signature versus a count signature.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/group-anagrams  
Code editor: https://algorithmxlr8.io/solve-dsa/group-anagrams

## 1. Problem Statement

**Problem Summary:** Given an array of strings strs, group every string with all of its anagrams, and return the groups in any order.

![](../images/group-anagrams/1784801100892-177821275.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Group every string in strs together with every other string that is its anagram. |
| Input | strs, an array of n strings of lowercase English letters. |
| Output | A list of groups, each group a list of strings that are all anagrams of each other, in any order. |
| Constraints | 1 <= strs.length <= 10000, 0 <= strs[i].length <= 100, all strings consist of lowercase English letters. |
| Requirements | Every input string must appear in exactly one output group; the order of groups and of strings within a group does not matter. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A hash map keyed by a canonical letter signature, further optimized by replacing a sorted signature with a counted one. |
| Difficulty | Intermediate |
| Tags | Strings, Hash Table |
| Interview Focus | Recognizing that any canonical signature shared by every anagram of a string turns grouping into a direct hash map lookup, no explicit group scanning needed. |

---

## 3. Understand the Problem

Given an array of strings **strs**, group every string with all of its anagrams, and return the groups in any order.

> **Analogy: Sorting Scrabble Racks Into Matching Bins**
> 
> Like sorting a pile of Scrabble letter racks into bins, where every rack made from exactly the same letters, in any order, gets placed into the same bin together.

![](../images/group-anagrams/1784708406945-829575005.png)

*Every string is grouped together with every other string that uses the exact same letters*

---

## 4. Understand with Examples

### Example: strs = ["eat", "tea", "tan", "ate", "nat", "bat"]

| Group | Members | Why |
|---|---|---|
| Group 1 | "eat", "tea", "ate" (all use e, a, t) | each is built from exactly one e, one a, and one t |
| Group 2 | "tan", "nat" (both use a, n, t) | each is built from exactly one a, one n, and one t |
| Group 3 | "bat" (no other word shares its letters) | no other string in the array uses exactly one b, one a, and one t |

### Example: strs = ["", ""]

| Step | Result | Why |
|---|---|---|
| Both empty strings use exactly the same (empty) set of letters | they belong in the same group | an empty signature is still a valid, shared signature |
| Answer | [["", ""]] | a single group containing both empty strings |

### Edge case: strs = ["a"]

With only a single string and nothing to group it with, the answer is simply that one string in its own group by itself, **[["a"]]**.

---

## 5. How Should We Think?

It helps to ask what single, shared property every anagram of a string has in common, and how that property can be used directly as a lookup key.

> 💡 **How Should We Think?**
> 
> Observation 1: Valid Anagram already established that two strings are anagrams exactly when their letter multisets match, regardless of order, which is the exact property this problem needs to group by.  
>   
> Observation 2: The brute force scans every existing group's representative signature to find a match, which reintroduces the same "compare against everything seen so far" shape that a hash map is specifically built to avoid.  
>   
> Observation 3: Giving every string a canonical signature that only depends on its letter multiset, its sorted form is one natural choice, turns "does a matching group already exist" into a single hash map lookup, letting every string join its group in O(1) average time instead of scanning existing groups by hand.  
>   
> Observation 4: Sorting each string to build that signature costs k log k per string; Valid Anagram's counting approach builds an equally valid, and cheaper, canonical signature directly from letter counts in O(k) time instead, confirmed by tracing "eat", "tea", and "tan" through the count based signature, where "eat" and "tea" produce the identical count of one each of a, e, and t and land in the same bucket automatically.

Recognizing that any signature shared by every anagram of a string, whether built by sorting or by counting, turns grouping into a direct hash map lookup is what removes the need to compare against every existing group by hand.

---

## 6. Brute Force Solution

Maintain a list of groups built so far. For every string, compare it against one representative from each existing group by checking whether their sorted letters match, and either join a matching group or start a new one.

### Step by step algorithm

- For every string, sort its letters to get a signature.
- Scan every existing group's signature to see if it matches.
- If a match is found, add the string to that group, otherwise start a brand new group.

**python**

```python
def group_anagrams(strs):
    groups = []                                             # list of (signature, list of strings) pairs
    for s in strs:
        signature = ''.join(sorted(s))
        placed = False
        for group in groups:                                    # scan every existing group for a match
            if group[0] == signature:
                group[1].append(s)
                placed = True
                break
        if not placed:
            groups.append([signature, [s]])                        # start a brand new group
    return [group[1] for group in groups]


if __name__ == "__main__":
    strs = ["eat", "tea", "tan", "ate", "nat", "bat"]
    print(group_anagrams(strs))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<String>> groupAnagrams(String[] strs) {
        List<String> signatures = new ArrayList<>();
        List<List<String>> groups = new ArrayList<>();
        for (String s : strs) {
            char[] chars = s.toCharArray();
            Arrays.sort(chars);
            String signature = new String(chars);
            int foundIndex = -1;
            for (int i = 0; i < signatures.size(); i++) {               // scan every existing group for a match
                if (signatures.get(i).equals(signature)) { foundIndex = i; break; }
            }
            if (foundIndex != -1) {
                groups.get(foundIndex).add(s);
            } else {
                signatures.add(signature);
                List<String> newGroup = new ArrayList<>();
                newGroup.add(s);
                groups.add(newGroup);                                       // start a brand new group
            }
        }
        return groups;
    }

    public static void main(String[] args) {
        String[] strs = {"eat", "tea", "tan", "ate", "nat", "bat"};
        Main solution = new Main();
        System.out.println(solution.groupAnagrams(strs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<string>> groupAnagrams(vector<string>& strs) {
    vector<string> signatures;
    vector<vector<string>> groups;
    for (string s : strs) {
        string signature = s;
        sort(signature.begin(), signature.end());
        int foundIndex = -1;
        for (int i = 0; i < (int)signatures.size(); i++) {            // scan every existing group for a match
            if (signatures[i] == signature) { foundIndex = i; break; }
        }
        if (foundIndex != -1) {
            groups[foundIndex].push_back(s);
        } else {
            signatures.push_back(signature);
            groups.push_back({s});                                        // start a brand new group
        }
    }
    return groups;
}

int main() {
    vector<string> strs = {"eat", "tea", "tan", "ate", "nat", "bat"};
    vector<vector<string>> result = groupAnagrams(strs);
    for (auto& group : result) {
        cout << "[";
        for (auto& s : group) cout << s << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Sorting a string's letters produces a signature that is identical for every anagram of that string, regardless of the original order of characters.
- Every existing group is scanned in turn to check whether its stored signature matches the current string's signature.
- A brand new group is only started once every existing group has been checked and none matched, guaranteeing every string ends up in exactly one group.

---

## 7. Analyze the Brute Force

Every string is correctly matched to a group sharing its sorted letters, so this produces valid anagram groups.

> **Time and Space Complexity**
> 
> **Time:** O(n squared times k log k), scanning every existing group for every string, with each sort costing k log k for a string of length k.  
> **Space:** O(n times k), for the groups and signatures stored.

**Limitation:** scanning every existing group by hand to find a match is unnecessary. A hash map can look up the correct group directly using the sorted signature as a key.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: comparing a new string's signature against every existing group's signature by hand repeats the same linear scan for every single string processed.  
>   
> What a hash map fixes directly: using the signature itself as the map key turns "find the matching group" into a single O(1) average lookup, with no explicit scanning at all.  
>   
> Can the signature itself be made cheaper: yes, sorting costs k log k per string, but a character count built in one linear pass is an equally valid canonical signature.  
>   
> The core idea: use any signature shared by every anagram of a string as the hash map key directly, and prefer a counted signature over a sorted one to avoid the log factor entirely.

Use a hash map from a sorted signature to the list of strings sharing it. For every string, compute its sorted signature once, and append it directly to the map entry for that signature, creating a new entry only if needed. This replaces scanning every existing group with a single constant time average lookup per string.

---

## 9. Optimized Solution

A hash map keyed by each string's sorted signature.

### Dry run for strs = ["eat", "tea", "tan"]

| String | Sorted signature | Map entry after processing |
|---|---|---|
| eat | aet | {"aet": ["eat"]} |
| tea | aet | {"aet": ["eat", "tea"]} |
| tan | ant | {"aet": ["eat", "tea"], "ant": ["tan"]} |

![](../images/group-anagrams/1784708408575-111088520.png)

*Optimized: a hash map keyed by each string's sorted signature*

**python**

```python
def group_anagrams(strs):
    groups = {}
    for s in strs:
        signature = ''.join(sorted(s))                          # the sorted letters act as the group key
        groups.setdefault(signature, []).append(s)
    return list(groups.values())


if __name__ == "__main__":
    strs = ["eat", "tea", "tan", "ate", "nat", "bat"]
    print(group_anagrams(strs))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<String>> groupAnagrams(String[] strs) {
        Map<String, List<String>> groups = new HashMap<>();
        for (String s : strs) {
            char[] chars = s.toCharArray();
            Arrays.sort(chars);
            String signature = new String(chars);                     // the sorted letters act as the group key
            groups.computeIfAbsent(signature, k -> new ArrayList<>()).add(s);
        }
        return new ArrayList<>(groups.values());
    }

    public static void main(String[] args) {
        String[] strs = {"eat", "tea", "tan", "ate", "nat", "bat"};
        Main solution = new Main();
        System.out.println(solution.groupAnagrams(strs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<string>> groupAnagrams(vector<string>& strs) {
    unordered_map<string, vector<string>> groups;
    for (string s : strs) {
        string signature = s;
        sort(signature.begin(), signature.end());                    // the sorted letters act as the group key
        groups[signature].push_back(s);
    }
    vector<vector<string>> result;
    for (auto& entry : groups) result.push_back(entry.second);
    return result;
}

int main() {
    vector<string> strs = {"eat", "tea", "tan", "ate", "nat", "bat"};
    vector<vector<string>> result = groupAnagrams(strs);
    for (auto& group : result) {
        cout << "[";
        for (auto& s : group) cout << s << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why This Works

This works because sorting a string always produces the exact same result for every anagram of it, regardless of the original order of its letters, so using that sorted form as the map key guarantees every string is appended to exactly the bucket shared by all of its true anagrams, and to no other.

| Case | What Happens | Result |
|---|---|---|
| A string's sorted signature already exists as a map key | The string is appended directly to that existing bucket | It correctly joins every earlier anagram already grouped there |
| A string's sorted signature has never been seen before | A brand new map entry is created for it | A new group correctly begins for this distinct letter signature |

> **Time and Space Complexity**
> 
> **Time:** O(n times k log k), one sort per string.  
> **Space:** O(n times k), for the map holding every string.

---

## 10. Further Optimization: Counting Instead of Sorting

Sorting each string costs k log k. Since only lowercase English letters are involved, a character count signature (how many of each of the 26 letters appear) can be built in O(k) time instead, and used as the map key directly, entirely avoiding the sort.

### Dry run for "eat"

| Step | Result |
|---|---|
| Count each letter: e:1, a:1, t:1, all others 0 | signature: (0,1,0,...,0,1,...,1,...) as a 26 length count tuple |
| This exact same count signature is produced by "tea" and "ate" | they land in the same map bucket |

![](../images/group-anagrams/1784708410941-65942388.png)

*Further optimization: a 26 letter count signature replaces sorting entirely*

**python**

```python
def group_anagrams(strs):
    groups = {}
    for s in strs:
        counts = [0] * 26
        for ch in s:
            counts[ord(ch) - ord('a')] += 1                        # build the count signature in linear time
        key = tuple(counts)
        groups.setdefault(key, []).append(s)
    return list(groups.values())


if __name__ == "__main__":
    strs = ["eat", "tea", "tan", "ate", "nat", "bat"]
    print(group_anagrams(strs))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<String>> groupAnagrams(String[] strs) {
        Map<String, List<String>> groups = new HashMap<>();
        for (String s : strs) {
            int[] counts = new int[26];
            for (char ch : s.toCharArray()) counts[ch - 'a']++;           // build the count signature in linear time
            StringBuilder key = new StringBuilder();
            for (int c : counts) key.append(c).append('#');
            groups.computeIfAbsent(key.toString(), k -> new ArrayList<>()).add(s);
        }
        return new ArrayList<>(groups.values());
    }

    public static void main(String[] args) {
        String[] strs = {"eat", "tea", "tan", "ate", "nat", "bat"};
        Main solution = new Main();
        System.out.println(solution.groupAnagrams(strs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<string>> groupAnagrams(vector<string>& strs) {
    unordered_map<string, vector<string>> groups;
    for (string s : strs) {
        int counts[26] = {0};
        for (char ch : s) counts[ch - 'a']++;                          // build the count signature in linear time
        string key;
        for (int c : counts) key += to_string(c) + "#";
        groups[key].push_back(s);
    }
    vector<vector<string>> result;
    for (auto& entry : groups) result.push_back(entry.second);
    return result;
}

int main() {
    vector<string> strs = {"eat", "tea", "tan", "ate", "nat", "bat"};
    vector<vector<string>> result = groupAnagrams(strs);
    for (auto& group : result) {
        cout << "[";
        for (auto& s : group) cout << s << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Code walkthrough

- A 26 length count array is built for each string in a single linear pass, one increment per character, with no sorting involved at all.
- That count array is converted into a hashable key, since raw arrays cannot be used directly as hash map keys in most languages.
- Two strings produce the exact same count signature if and only if they contain exactly the same letters the same number of times, which is precisely the definition of being anagrams.

> **Time and Space Complexity**
> 
> **Time:** O(n times k), building each count signature in linear time instead of sorting.  
> **Space:** O(n times k), unchanged.

---

## 11. Complexity Comparison

| Solution | Time | Space | Signature Type | Interview Recommendation |
|---|---|---|---|---|
| Brute force (scan every group) | O(n squared times k log k) | O(n times k) | Sorted, compared by manual scanning | Correct, but reintroduces a quadratic factor a hash map avoids. |
| Optimized (hash map, sorted signature) | O(n times k log k) | O(n times k) | Sorted letters as the map key | A clean, standard O(n times k log k) solution. |
| Further optimized (hash map, count signature) | O(n times k) | O(n times k) | Letter counts as the map key | The strongest answer, removing the sorting log factor entirely. |

---

## 12. Key Takeaways

The core idea across every version is finding a canonical signature that is identical for every anagram of a given string, then grouping directly by that signature with a hash map, whether the signature comes from sorting or from counting.

### Common Mistakes

- Scanning existing groups by hand instead of using a hash map, which reintroduces the quadratic factor the hash map is meant to remove.
- Using a sorted string as the key when a much cheaper count based key would work just as well and avoid the log factor.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array containing empty strings | All group together since they share the same, entirely empty, signature. |
| Strings with repeated letters | The count based signature naturally distinguishes them correctly from strings with a different letter distribution. |

### Interview Tips

Mention the count based signature as a natural follow up optimization once the sorting based hash map solution is already working, since it directly addresses the log factor.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the log factor from sorting"**, think: a 26 letter count signature built in linear time, used as the hash map key instead.  
> If the interviewer says **"what if the alphabet is not just lowercase letters"**, think: a hash map based count signature instead of a fixed size 26 array, the overall logic stays the same.  
> If the interviewer says **"can you avoid scanning existing groups"**, think: a hash map keyed directly by the signature, removing the need to scan anything by hand.

### Interview Follow-up Questions

- Why does a sorted string, or a letter count, work equally well as a canonical signature for grouping anagrams?
- How would the count based signature approach change if the alphabet were not limited to 26 lowercase letters?
- How would you return just the number of groups, without materializing every group's full contents?
- How would you group strings that are anagrams of each other after removing exactly one character from each?
- How would you adapt this approach to group strings by whether they are anagrams of a specific fixed target string, rather than of each other?

### Pattern Connections

- Valid Anagram, whose exact same sorting and counting techniques for comparing two strings are extended here to group many strings at once using a hash map.
- Find All Anagrams in a String, which reuses the same count signature idea, but applied to sliding windows of a longer string instead of a whole separate array of strings.
- Any problem asking to bucket items by a shared property, where finding a canonical, hashable signature for that property turns grouping into a single hash map pass.

> **Complexity Summary**
> 
> Brute force: O(n squared times k log k) time, O(n times k) space. Optimized (sorted signature): O(n times k log k) time, O(n times k) space. Further optimized (count signature): O(n times k) time, O(n times k) space.

---

## 13. Final Summary

- **Pattern:** a hash map keyed by a canonical letter signature, further optimized by replacing a sorted signature with a counted one.
- **Core Idea:** any signature shared by every anagram of a string, sorted letters or letter counts, turns grouping into a direct hash map lookup, with a counted signature removing the sorting log factor entirely.
- **Time:** O(n squared times k log k) for the brute force, O(n times k log k) for the sorted signature version, O(n times k) for the counted signature version.
- **Space:** O(n times k) for all three approaches.
- **Most Important Observation:** a canonical signature that is identical for every anagram of a string is what turns grouping from a comparison problem into a hash map lookup problem.
- **Interview Difficulty:** the sorted signature version is standard and easy to derive; proactively offering the counted signature as a further refinement shows extra depth.
- **One line memory trick:** group by a signature every anagram shares, sorted letters or, better, letter counts.

---

# Practice in the code editor

## Problem

Given an array of strings strs, group the anagrams together.

An anagram is a word or phrase formed by rearranging the letters of a different word or phrase, typically using all the original letters exactly once. Two strings belong to the same group exactly when they contain the same letters with the same counts, for example "eat", "tea" and "ate". A word with no anagram forms a group by itself.

LeetCode accepts the groups in any order. On this page the order is fixed: groups are listed in the order in which their first word appears in strs, and the words inside a group keep their original input order (repeated words are kept).

Because the words are given space-separated on one line, every word on this page is non-empty.

Input format: the first line contains n, the number of strings. The second line contains the n strings separated by spaces.

Output format: print one group per line, its words separated by single spaces, in the order described above.

## Examples

**Example 1**

```
Input:  strs = ["eat","tea","tan","ate","nat","bat"]
Output: [["eat","tea","ate"],["tan","nat"],["bat"]]
```

"eat" starts the first group and "tea" and "ate" join it. "tan" starts the second group and "nat" joins it. There is no string in strs that can be rearranged to form "bat", so it is alone in the third group.
**Example 2**

```
Input:  strs = ["a"]
Output: [["a"]]
```

A single word forms a single group.
**Example 3**

```
Input:  strs = ["ab","ba","abc"]
Output: [["ab","ba"],["abc"]]
```

"ab" and "ba" use the same letters. "abc" has an extra letter, so it forms its own group.

## Constraints

- `1 <= strs.length <= 10^4`
- `1 <= strs[i].length <= 100`
- `strs[i] consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Two words are anagrams of each other exactly when they contain the same letters, so if you sort each word's letters, anagrams will produce the identical sorted string.

</details>

<details><summary>Hint 2</summary>

Use that sorted string as a key in a hash map, grouping every original word under the key its sorted version produces.

</details>

<details><summary>Hint 3</summary>

At the end, the hash map's values are exactly the groups of anagrams you need to return.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> strs(n);
    for (int i = 0; i < n; i++) cin >> strs[i];

    // Write your solution here.
    // Print each group of anagrams on its own line, words space-separated,
    // in the order each group's signature was first encountered while
    // scanning strs, and words within a group in their original input order.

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
        String[] strs = new String[n];
        for (int i = 0; i < n; i++) strs[i] = sc.next();

        // Write your solution here.
        // Print each group of anagrams on its own line, words space-separated,
        // in the order each group's signature was first encountered while
        // scanning strs, and words within a group in their original input order.
    }
}

```

**python**

```python
def main():
    n = int(input())
    strs = input().split()

    # Write your solution here.
    # Print each group of anagrams on its own line, words space-separated,
    # in the order each group's signature was first encountered while
    # scanning strs, and words within a group in their original input order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const strs = data[1].split(/\s+/);

// Write your solution here.
// Print each group of anagrams on its own line, words space-separated,
// in the order each group's signature was first encountered while
// scanning strs, and words within a group in their original input order.

```

## Sample test cases

**Test 1**

Input:

```
6
eat tea tan ate nat bat
```

Expected output:

```
eat tea ate
tan nat
bat
```
**Test 2**

Input:

```
1
a
```

Expected output:

```
a
```

