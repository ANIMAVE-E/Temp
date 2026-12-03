# Longest Common Subpath

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings, binary-search · Category: Strings

> Brute force to optimized: checking every candidate directly versus binary search on the length with a rolling hash and set intersection.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-common-subpath  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-common-subpath

## 1. Problem Statement

**Problem Summary:** There are n cities and m friends, where each friend's road trip is recorded as a path, an array of city labels visited in order. Return the length of the longest contiguous stretch of cities that appears, in the exact same order, as a contiguous subarray within every single friend's path.

![](../images/longest-common-subpath/1784803869619-917407091.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the length of the longest contiguous subarray shared, in the same order, by every one of m given paths. |
| Input | n, the number of distinct cities, and paths, an array of m arrays of city labels. |
| Output | A single integer, the length of the longest common contiguous subpath. |
| Constraints | 2 <= m <= 100000, sum of all path lengths at most 100000, city labels are integers from 0 to n minus 1. |
| Requirements | The shared stretch must be contiguous and in the same relative order within every single path, not merely containing the same cities somewhere. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search over the candidate length, testing feasibility at each length with a rolling hash and set intersection across all paths. |
| Difficulty | Advanced |
| Tags | Strings, Binary Search |
| Interview Focus | Recognizing that "is a common subpath of length L achievable" is a monotonic yes or no question, which turns the search for the longest length into a binary search problem. |

---

## 3. Understand the Problem

There are n cities and m friends, where each friend's road trip is recorded as a path, an array of city labels visited in order. Return the length of the longest contiguous stretch of cities that appears, in the exact same order, as a contiguous subarray within every single friend's path.

> **Analogy: The Longest Shared Stretch of a Group Road Trip**
> 
> Like comparing several friends' separately recorded road trip logs and looking for the longest unbroken stretch of towns that every single friend drove through, in the same order, at some point during their own trip.

![](../images/longest-common-subpath/1784709946663-669813509.png)

*Find the longest contiguous stretch of cities common to every single path*

---

## 4. Understand with Examples

### Example: paths = [[1, 2, 3, 4], [2, 3, 4, 5], [0, 2, 3, 9]]

| Step | Result | Why |
|---|---|---|
| The contiguous pair [2, 3] appears in all three paths | a common subpath of length 2 exists | each path contains 2 immediately followed by 3 somewhere within it |
| No length 3 stretch is shared by all three (only cities 2 and 3 are common to every path) | length 2 is the maximum | extending the pair in either direction breaks agreement with at least one path |
| Answer | 2 | the longest length for which a common contiguous subpath exists |

### Example: paths = [[1, 2, 3], [2, 3, 1], [3, 1, 2]]

| Step | Result | Why |
|---|---|---|
| Every path is a rotation of the same three cities, but no pair stays adjacent across all three rotations | no length 2 common subpath exists | each rotation breaks a different adjacent pair |
| Every individual city (1, 2, and 3) does appear in all three paths on its own | length 1 is achievable | a single city trivially forms its own contiguous subpath of length 1 |
| Answer | 1 | the longest length for which a common contiguous subpath exists |

### Edge case: paths = [[1, 2, 3], [4, 5, 6]]

These two paths share no cities at all, so there is no common subpath of any positive length, giving **0**.

---

## 5. How Should We Think?

It helps to ask whether checking every possible length independently is really necessary, or whether the lengths themselves relate to each other in a useful way.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force generates every candidate subarray from just the first path and directly searches for it inside every other path, which is correct but treats every candidate length as an entirely separate problem.  
>   
> Observation 2: Find Minimum in Rotated Sorted Array and Sqrt(x) already showed that a monotonic yes or no question, true up to some threshold and false beyond it, can be searched with binary search instead of checking every value individually; here, if a common subpath of length L exists, one of any shorter length trivially exists too (just trim it), giving exactly that monotonic shape.  
>   
> Observation 3: Distinct Echo Substrings and Find Substring with Given Hash Value already showed that a rolling hash represents every fixed length window as a single comparable number, computed incrementally instead of rebuilt from scratch; the same idea extends here to testing "is length L achievable" directly, by computing every path's set of length L window hashes and intersecting those sets across all paths.  
>   
> Observation 4: Tracing paths equal to [[1,2,3,4],[2,3,4,5],[0,2,3,9]] for length 2 confirms it, the surviving hash set narrows from two candidates down to just one as each additional path's hash set is intersected in, proving length 2 is achievable, while binary search on top of this feasibility check converges on the true answer, 2, without ever testing every length one by one.

Recognizing that subpath feasibility is monotonic in length, and that a rolling hash can test any one length's feasibility quickly across all paths at once, is what turns this problem into a binary search wrapped around a rolling hash set intersection.

---

## 6. Brute Force Solution

Take every possible contiguous subarray of the first path as a candidate, and for each one, directly search whether it appears as a contiguous subarray inside every other path, keeping track of the longest candidate that succeeds everywhere.

### Step by step algorithm

- Generate every contiguous subarray of the first path as a candidate.
- For each candidate, directly search for it inside every other path using a straightforward subarray search.
- Keep the longest candidate that is found in every single path.

**python**

```python
def longest_common_subpath(n, paths):
    def contains_subarray(path, candidate):
        for i in range(len(path) - len(candidate) + 1):
            if path[i:i + len(candidate)] == candidate:                # direct element by element comparison
                return True
        return False

    best = 0
    first = paths[0]
    for i in range(len(first)):
        for j in range(i, len(first)):
            candidate = first[i:j + 1]
            if all(contains_subarray(path, candidate) for path in paths[1:]):
                best = max(best, len(candidate))
    return best


if __name__ == "__main__":
    n = 5
    paths = [[1, 2, 3, 4], [2, 3, 4, 5], [0, 2, 3, 9]]
    print(longest_common_subpath(n, paths))
```

**java**

```java
import java.util.*;

public class Main {
    int longestCommonSubpath(int n, int[][] paths) {
        int best = 0;
        int[] first = paths[0];
        for (int i = 0; i < first.length; i++) {
            for (int j = i; j < first.length; j++) {
                int[] candidate = Arrays.copyOfRange(first, i, j + 1);
                boolean inAll = true;
                for (int p = 1; p < paths.length; p++) {
                    if (!containsSubarray(paths[p], candidate)) { inAll = false; break; }
                }
                if (inAll) best = Math.max(best, candidate.length);
            }
        }
        return best;
    }

    boolean containsSubarray(int[] path, int[] candidate) {
        for (int i = 0; i <= path.length - candidate.length; i++) {
            boolean match = true;
            for (int k = 0; k < candidate.length; k++) {                     // direct element by element comparison
                if (path[i + k] != candidate[k]) { match = false; break; }
            }
            if (match) return true;
        }
        return false;
    }

    public static void main(String[] args) {
        int n = 5;
        int[][] paths = {{1, 2, 3, 4}, {2, 3, 4, 5}, {0, 2, 3, 9}};
        Main solution = new Main();
        System.out.println(solution.longestCommonSubpath(n, paths));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool containsSubarray(vector<int>& path, vector<int>& candidate) {
    for (int i = 0; i + (int)candidate.size() <= (int)path.size(); i++) {
        bool match = true;
        for (int k = 0; k < (int)candidate.size(); k++) {                   // direct element by element comparison
            if (path[i + k] != candidate[k]) { match = false; break; }
        }
        if (match) return true;
    }
    return false;
}

int longestCommonSubpath(int n, vector<vector<int>>& paths) {
    int best = 0;
    vector<int>& first = paths[0];
    for (int i = 0; i < (int)first.size(); i++) {
        for (int j = i; j < (int)first.size(); j++) {
            vector<int> candidate(first.begin() + i, first.begin() + j + 1);
            bool inAll = true;
            for (int p = 1; p < (int)paths.size(); p++) {
                if (!containsSubarray(paths[p], candidate)) { inAll = false; break; }
            }
            if (inAll) best = max(best, (int)candidate.size());
        }
    }
    return best;
}

int main() {
    int n = 5;
    vector<vector<int>> paths = {{1, 2, 3, 4}, {2, 3, 4, 5}, {0, 2, 3, 9}};
    cout << longestCommonSubpath(n, paths) << endl;
    return 0;
}
```

### Why the code is written this way

- Only the first path is used to generate candidates, since any common subpath must, in particular, appear somewhere within it.
- Each candidate is checked directly against every remaining path using a straightforward element by element subarray search.
- Only candidates confirmed present in every single path are considered for the running best length.

---

## 7. Analyze the Brute Force

Every candidate subpath from the first path is directly checked against every other path, so the true longest common subpath is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** extremely slow, roughly the cube of the path length times the number of paths, since there are a quadratic number of candidates, each needing a linear search through every other path.  
> **Space:** O(path length), for each candidate subarray being built and compared.

**Limitation:** this approach only ever generates candidates from the first path, and checks each one with a slow direct search, when the actual structure of the problem (a length threshold that is easy to check and monotonic) suggests a much faster overall strategy.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it generates a quadratic number of candidate subarrays and searches for each one directly, never exploiting any relationship between different candidate lengths.  
>   
> What recognizing monotonicity fixes: since a common subpath of length L implies one of any shorter length also exists, testing feasibility only needs to happen at a binary search style handful of lengths, not every one individually.  
>   
> What a rolling hash fixes at each tested length: representing every length L window across all paths as a hash value turns "does a common window exist" into a fast set intersection instead of a slow direct search.  
>   
> The core idea: binary search on the candidate length, and at each length tested, use rolling hashes and set intersection across all paths to check feasibility quickly.

Notice that if a common subpath of some length L exists across all paths, then a common subpath of any shorter length also trivially exists (just trim it), so the question "is there a common subpath of length L" becomes true for all lengths up to some maximum and false beyond it, a textbook monotonic condition perfect for binary search. For each candidate length tested during the binary search, compute the set of rolling hash values of every length L window in the first path, then for every subsequent path, compute its own set of length L window hashes and keep only the hashes that survive in every path so far. If any hash value survives all paths, that length is achievable.

---

## 9. Optimized Solution

Binary search over the candidate length, using a rolling hash and set intersection to test feasibility of each length quickly.

### Dry run checking whether length 2 is feasible, for paths = [[1, 2, 3, 4], [2, 3, 4, 5], [0, 2, 3, 9]]

| Step | Result |
|---|---|
| Length 2 window hashes for path 0 | hash of [1,2], hash of [2,3], hash of [3,4] |
| Length 2 window hashes for path 1 | hash of [2,3], hash of [3,4], hash of [4,5] |
| Intersect path 0 and path 1 hash sets | hash of [2,3] and hash of [3,4] survive |
| Length 2 window hashes for path 2 | hash of [0,2], hash of [2,3], hash of [3,9] |
| Intersect the running set with path 2's set | only hash of [2,3] survives |
| At least one hash survives every path | length 2 is feasible |

![](../images/longest-common-subpath/1784709948550-161639307.png)

*Optimized: binary search the length, testing feasibility with rolling hashes and set intersection*

**python**

```python
def longest_common_subpath(n, paths):
    base, mod = 131, (1 << 61) - 1

    def window_hashes(path, length):
        hashes = set()
        power = pow(base, length - 1, mod)
        h = 0
        for i in range(length):
            h = (h * base + path[i]) % mod
        hashes.add(h)
        for i in range(length, len(path)):
            h = (h - path[i - length] * power) % mod
            h = (h * base + path[i]) % mod                              # roll the window forward by one position
            hashes.add(h % mod)
        return hashes

    def feasible(length):
        if length == 0:
            return True
        common = window_hashes(paths[0], length)
        for path in paths[1:]:
            if len(path) < length:
                return False
            common &= window_hashes(path, length)                        # keep only hashes seen in every path so far
            if not common:
                return False
        return True

    lo, hi = 0, min(len(p) for p in paths)
    answer = 0
    while lo <= hi:
        mid = (lo + hi) // 2
        if feasible(mid):
            answer = mid
            lo = mid + 1                                                   # a longer common subpath might still exist
        else:
            hi = mid - 1                                                     # too long, search a shorter range instead
    return answer


if __name__ == "__main__":
    n = 5
    paths = [[1, 2, 3, 4], [2, 3, 4, 5], [0, 2, 3, 9]]
    print(longest_common_subpath(n, paths))
```

**java**

```java
import java.util.*;

public class Main {
    int longestCommonSubpath(int n, int[][] paths) {
        long base = 131, mod = (1L << 61) - 1;
        int lo = 0, hi = Integer.MAX_VALUE;
        for (int[] p : paths) hi = Math.min(hi, p.length);
        int answer = 0;
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            if (feasible(paths, mid, base, mod)) {
                answer = mid;
                lo = mid + 1;                                                     // a longer common subpath might still exist
            } else {
                hi = mid - 1;                                                       // too long, search a shorter range instead
            }
        }
        return answer;
    }

    boolean feasible(int[][] paths, int length, long base, long mod) {
        if (length == 0) return true;
        Set<Long> common = windowHashes(paths[0], length, base, mod);
        for (int p = 1; p < paths.length; p++) {
            if (paths[p].length < length) return false;
            common.retainAll(windowHashes(paths[p], length, base, mod));           // keep only hashes seen in every path
            if (common.isEmpty()) return false;
        }
        return true;
    }

    Set<Long> windowHashes(int[] path, int length, long base, long mod) {
        Set<Long> hashes = new HashSet<>();
        long power = 1;
        for (int i = 0; i < length - 1; i++) power = (power * base) % mod;
        long h = 0;
        for (int i = 0; i < length; i++) h = (h * base + path[i]) % mod;
        hashes.add(h);
        for (int i = length; i < path.length; i++) {
            h = ((h - path[i - length] * power % mod) % mod + mod) % mod;
            h = (h * base + path[i]) % mod;                                          // roll the window forward
            hashes.add(h);
        }
        return hashes;
    }

    public static void main(String[] args) {
        int n = 5;
        int[][] paths = {{1, 2, 3, 4}, {2, 3, 4, 5}, {0, 2, 3, 9}};
        Main solution = new Main();
        System.out.println(solution.longestCommonSubpath(n, paths));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

unordered_set<long long> windowHashes(vector<int>& path, int length, long long base, long long mod) {
    unordered_set<long long> hashes;
    long long power = 1;
    for (int i = 0; i < length - 1; i++) power = (power * base) % mod;
    long long h = 0;
    for (int i = 0; i < length; i++) h = (h * base + path[i]) % mod;
    hashes.insert(h);
    for (int i = length; i < (int)path.size(); i++) {
        h = ((h - (long long)path[i - length] * power % mod) % mod + mod) % mod;
        h = (h * base + path[i]) % mod;                                            // roll the window forward
        hashes.insert(h);
    }
    return hashes;
}

bool feasible(vector<vector<int>>& paths, int length, long long base, long long mod) {
    if (length == 0) return true;
    unordered_set<long long> common = windowHashes(paths[0], length, base, mod);
    for (int p = 1; p < (int)paths.size(); p++) {
        if ((int)paths[p].size() < length) return false;
        unordered_set<long long> pathHashes = windowHashes(paths[p], length, base, mod);
        unordered_set<long long> intersected;
        for (long long h : common) {
            if (pathHashes.count(h)) intersected.insert(h);                          // keep only shared hashes
        }
        common = intersected;
        if (common.empty()) return false;
    }
    return true;
}

int longestCommonSubpath(int n, vector<vector<int>>& paths) {
    long long base = 131, mod = (1LL << 61) - 1;
    int lo = 0, hi = INT_MAX;
    for (auto& p : paths) hi = min(hi, (int)p.size());
    int answer = 0;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;
        if (feasible(paths, mid, base, mod)) {
            answer = mid;
            lo = mid + 1;                                                            // a longer subpath might still exist
        } else {
            hi = mid - 1;                                                              // too long, search shorter lengths
        }
    }
    return answer;
}

int main() {
    int n = 5;
    vector<vector<int>> paths = {{1, 2, 3, 4}, {2, 3, 4, 5}, {0, 2, 3, 9}};
    cout << longestCommonSubpath(n, paths) << endl;
    return 0;
}
```

### Why This Works

This works because a hash value survives intersection across every path only if the exact same length L window truly occurs in all of them, so a non empty surviving set after checking all paths is proof that a genuine common subpath of that length exists, and combined with the proven monotonicity of feasibility, binary search over the length converges correctly on the true maximum in logarithmic steps.

| Case | What Happens | Result |
|---|---|---|
| The intersection of surviving hashes becomes empty partway through checking the paths | The function returns false immediately, this length is infeasible | Binary search narrows toward shorter candidate lengths |
| At least one hash survives intersection with every single path | The function returns true, this length is feasible | Binary search narrows toward longer candidate lengths, remembering this length as a valid answer |

> **Time and Space Complexity**
> 
> **Time:** O((total number of elements across all paths) times log of the shortest path length), since each binary search step processes every path once using rolling hashes.  
> **Space:** O(total number of elements across all paths), for the hash sets built at each step.

---

## 10. Complexity Comparison

| Solution | Time | Space | Lengths Tested | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every candidate from path 0) | Roughly cubic in path length times number of paths | O(path length) | Every possible length independently | Correct, but far too slow for real input sizes. |
| Optimized (binary search plus rolling hash) | O(total elements times log of shortest path length) | O(total elements) | A logarithmic number of lengths, via binary search | The expected answer, combining two techniques already seen separately. |

---

## 11. Key Takeaways

The two ideas that make this problem tractable are recognizing the monotonic "is length L achievable" property that enables binary search, and using a rolling hash to represent every window of a fixed length as a single comparable value, so that checking whether any common window exists across all paths becomes a fast set intersection instead of a slow direct search.

### Common Mistakes

- Forgetting to intersect the running set of surviving hashes progressively with each path, instead comparing only the first and last paths and missing a path in between that breaks the common subpath.
- Using a single hash function without any collision safeguard on a problem with adversarial test data, where a more careful implementation would use double hashing or verify a hash match with a direct comparison.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Paths that share no cities at all | The binary search correctly converges to an answer of 0. |
| A single path in the input (though the problem guarantees at least 2) | Would trivially make the entire path itself the answer. |

### Interview Tips

Explain the binary search framing explicitly before diving into the rolling hash mechanics, since recognizing "is a common subpath of length L achievable" as a monotonic yes or no question is the single biggest conceptual leap in this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every possible length"**, think: binary search on the length, since feasibility is monotonic.  
> If the interviewer says **"how do you check one length quickly across many paths"**, think: a rolling hash set per path, intersected progressively across all of them.  
> If the interviewer says **"what if a hash collision occurs"**, think: use a large prime modulus, or double hashing, or verify a surviving hash with a direct comparison for extra safety.

### Interview Follow-up Questions

- Why is "a common subpath of length L exists" a monotonic property, and why does that specifically enable binary search?
- Why must the surviving hash set be intersected progressively with every path, rather than just checked against the first and last?
- How would you adapt this approach to find the actual common subpath itself, not just its length?
- How would this approach change if paths could be updated dynamically between queries?
- How would you extend this technique to find the longest common subpath shared by at least some fraction of the paths, rather than all of them?

### Pattern Connections

- Find Minimum in Rotated Sorted Array and Sqrt(x), whose binary search on a monotonic yes or no condition is the exact same framing applied here to subpath length feasibility.
- Distinct Echo Substrings and Find Substring with Given Hash Value, whose rolling hash techniques are extended here to compare windows across multiple separate arrays at once via set intersection.
- Any "find the maximum value satisfying a monotonic condition" problem, where binary searching the answer itself, paired with a fast feasibility check, is the standard combination to reach for.

> **Complexity Summary**
> 
> Brute force: roughly cubic time in path length times the number of paths, O(path length) space per candidate. Optimized (binary search plus rolling hash): O((total elements across all paths) times log of the shortest path length) time, O(total elements across all paths) space.

---

## 12. Final Summary

- **Pattern:** binary search over the candidate length, testing feasibility at each length with a rolling hash and set intersection across all paths.
- **Core Idea:** subpath feasibility is monotonic in length, so binary searching the length, paired with a rolling hash set intersection to test each candidate length quickly across every path, finds the true maximum efficiently.
- **Time:** roughly cubic in path length for the brute force, O(total elements times log of the shortest path length) for the optimized approach.
- **Space:** O(path length) for the brute force, O(total elements across all paths) for the optimized approach.
- **Most Important Observation:** two previously seen techniques, binary search on a monotonic condition and a rolling hash for fast window comparison, combine directly to solve a problem neither could solve as efficiently alone.
- **Interview Difficulty:** recognizing the monotonic structure is the key conceptual leap; correctly implementing the rolling hash and progressive set intersection across many paths is the harder implementation detail.
- **One line memory trick:** binary search the length, and test each one with rolling hash sets intersected across every path.

---

# Practice in the code editor

## Problem

There is a country of n cities numbered from 0 to n - 1. In this country, there is a road connecting every pair of cities.

There are m friends numbered from 0 to m - 1 who are traveling through the country. Each one of them will take a path consisting of some cities. Each path is represented by an integer array that contains the visited cities in order. The path may contain a city more than once, but the same city will not be listed consecutively.

Given the paths of all m friends, where paths[i] is an integer array representing the path of the ith friend, return the length of the longest common subpath that is shared by every friend's path, or 0 if there is no common subpath at all.

A subpath of a path is a contiguous sequence of cities within that path. A common subpath must appear as a contiguous block, in the same order, inside every one of the m paths.

On this judge the number of cities n is not part of the input. The city numbers are given directly, and each one lies in the range 0 to n - 1.

Input format: The first line contains m, the number of friends. Each of the next m lines describes one path: it starts with the length of the path, followed by the cities of that path in order, all separated by spaces.

Output format: Print a single integer, the length of the longest common subpath, or 0 if there is none.

## Examples

**Example 1**

```
Input:  n = 5, paths = [[0,1,2,3,4],[2,3,4],[4,0,1,2,3]]
Output: 2
```

The longest common subpath is [2,3]. It appears in all three paths. No subpath of length 3 is shared: [2,3,4] is missing from the third path.
**Example 2**

```
Input:  n = 2, paths = [[0],[1]]
Output: 0
```

The two paths have no city in common, so there is no common subpath and the answer is 0.

## Constraints

- `1 <= n <= 10^5`
- `m == paths.length`
- `2 <= m <= 10^5`
- `sum(paths[i].length) <= 10^5`
- `0 <= paths[i][j] < n`
- `The same city is not listed multiple times consecutively in paths[i]`

## Hints

<details><summary>Hint 1</summary>

If a common subpath of length L exists, then a common subpath of every SHORTER length also exists (just take a piece of it), so the answer as a function of length has a natural yes/no cutoff point, a classic setup for binary search on the answer.

</details>

<details><summary>Hint 2</summary>

For a candidate length L, you need to check whether some length-L subpath appears in every friend's path. Represent each length-L window as a rolling hash to make this comparison fast instead of comparing raw subarrays every time.

</details>

<details><summary>Hint 3</summary>

For each friend, compute the SET of rolling hashes for all their length-L windows, then intersect these sets across every friend; a candidate length works exactly when that intersection is non-empty. Increase L when it works, decrease when it doesn't.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m;
    cin >> m;
    vector<vector<long long>> paths(m);
    for (int i = 0; i < m; i++) {
        int len;
        cin >> len;
        paths[i].resize(len);
        for (int j = 0; j < len; j++) cin >> paths[i][j];
    }

    // Write your solution here.
    // Print the length of the longest common contiguous subpath shared by
    // every friend's path, or 0 if none exists.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt();
        long[][] paths = new long[m][];
        for (int i = 0; i < m; i++) {
            int len = sc.nextInt();
            paths[i] = new long[len];
            for (int j = 0; j < len; j++) paths[i][j] = sc.nextLong();
        }

        // Write your solution here.
        // Print the length of the longest common contiguous subpath shared by
        // every friend's path, or 0 if none exists.
    }
}

```

**python**

```python
def main():
    m = int(input())
    paths = []
    for _ in range(m):
        parts = list(map(int, input().split()))
        length = parts[0]
        paths.append(parts[1:1 + length])

    # Write your solution here.
    # Print the length of the longest common contiguous subpath shared by
    # every friend's path, or 0 if none exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const m = parseInt(data[0]);
const paths = [];
for (let i = 0; i < m; i++) {
  const parts = data[i + 1].split(/\s+/).map(Number);
  paths.push(parts.slice(1, 1 + parts[0]));
}

// Write your solution here.
// Print the length of the longest common contiguous subpath shared by
// every friend's path, or 0 if none exists.

```

## Sample test cases

**Test 1**

Input:

```
3
5 0 1 2 3 4
3 2 3 4
5 4 0 1 2 3
```

Expected output:

```
2
```
**Test 2**

Input:

```
2
1 0
1 1
```

Expected output:

```
0
```

