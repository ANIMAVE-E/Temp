# Reposts

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, trees · Category: Graph Theory Bfs Dfs

> Find the length of the longest repost chain from a sequence of repost events, using single-pass tree depth tracking that exploits the guaranteed event ordering.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-522a-reposts  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-522a-reposts

## Problem Statement

A joke originally posted by a specific user spreads through a social network as a sequence of repost events, where every event names the person reposting and the person whose feed they reposted it from. It is guaranteed that the reposting person never already had the joke, and the source person already did. User names are treated case insensitively. Find the length of the longest resulting repost chain, measured as the total number of people involved from the original poster through to the final repost in that chain.

![Every repost event attaches a new person as a child of the person they reposted from, building up a tree rooted at the original poster.](../images/cf-522a-reposts/1786344988791-832757617.png)

*Every repost event attaches a new person as a child of the person they reposted from, building up a tree rooted at the original poster.*

| Field | Detail |
|---|---|
| Problem Summary | Find the length of the longest repost chain, starting from the original poster, given a sequence of repost events. |
| Input | The number of repost events and each event naming the reposting person and the source person. |
| Output | A single integer, the length of the longest repost chain. |
| Constraints | Up to 200 repost events, with user names treated case insensitively. |
| Requirements | Every reposting person never previously had the joke, and every source person already did, guaranteeing a valid tree structure rooted at the original poster. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Tree depth tracking through a single pass, since every repost event directly reveals a parent to child relationship that can be processed immediately in the given input order. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, Trees |
| Interview Focus | Recognizing that the repost events, guaranteed to always reference an already known source person, form a tree that can be processed in a single direct pass without needing a separate traversal step, computing every person's depth directly as their source person's depth plus 1. |

---

## Understand the Problem

Since every repost event guarantees the source person already had the joke, processing the events strictly in the given order means every new person's source is always already known by the time their own event is processed. This lets every person's depth within the repost tree, counting from the original poster as depth 1, be computed directly as their source person's own depth plus 1, without needing any separate graph traversal step afterward. The final answer is simply the largest depth value found across every person mentioned in the input.

> **A Simple Way to Picture This**
> 
> Picture building a growing family tree 1 person at a time, always attaching each new person directly beneath whichever already known relative they reposted from. The longest chain is simply the deepest branch reached anywhere in this growing tree.

---

## Understand with Examples

### Example: a chain of reposts each sourced from the immediately previous person

Starting from the original poster at depth 1, the 1st repost event attaches its person at depth 2, the 2nd repost event attaches its person, sourced from the previous one, at depth 3, and this pattern continues, growing the chain 1 person longer with each successive event, until the final chain reaches a total length of 6 people.

![Each new person's depth is computed directly as 1 more than their known source person's own depth, immediately upon processing their repost event.](../images/cf-522a-reposts/1786344990717-337380057.png)

*Each new person's depth is computed directly as 1 more than their known source person's own depth, immediately upon processing their repost event.*

### Example: several separate reposts all directly sourced from the original poster

Every 1 of these repost events names the original poster directly as their source, meaning every resulting person receives the exact same depth of 2, giving a longest chain length of only 2 people despite there being several separate reposts.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the given guarantee that every source person already had the joke ensures the repost events can always be processed directly in their given order without ever needing to wait for a later event.  
>   
> Observation 2: every person's depth within the resulting tree is exactly 1 more than their own source person's depth, letting this value be computed the instant their repost event is read.  
>   
> Observation 3: user names must be compared case insensitively, requiring a consistent normalization, such as converting every name to lowercase, before using it as a lookup key.  
>   
> Observation 4: the original poster starts the whole tree at depth 1, serving as the base case for every computed depth that follows.  
>   
> Observation 5: tracking the maximum depth value seen across every processed person directly gives the length of the longest repost chain.

![Since the source person is always already known when a repost event is processed, every person's depth can be computed directly in a single forward pass.](../images/cf-522a-reposts/1786344992586-173562017.png)

*Since the source person is always already known when a repost event is processed, every person's depth can be computed directly in a single forward pass.*

This turns the problem into a simple single pass computation, normalizing names for case insensitive comparison and computing each new person's depth directly from their already known source person's depth.

---

## Brute Force Solution

A more roundabout way to solve this is to first build a full explicit tree structure from every repost event, then run a separate graph traversal such as depth first search or breadth first search afterward to compute every person's depth.

### Step by step algorithm

- Build an adjacency structure representing every parent to child relationship described by the repost events.
- Starting from the original poster, run a separate depth first search or breadth first search traversal over this constructed tree.
- Track the depth of every person visited during this traversal.
- Report the maximum depth found across every visited person.

![Building a full explicit tree structure and running a separate traversal afterward works correctly but performs unnecessary extra steps given that the depth can already be computed directly while reading the input.](../images/cf-522a-reposts/1786344994181-473943872.png)

*Building a full explicit tree structure and running a separate traversal afterward works correctly but performs unnecessary extra steps given that the depth can already be computed directly while reading the input.*

**python**

```python
def brute_force(n, lines):
    children = {}
    for line in lines:
        parts = line.split()
        name1, name2 = parts[0].lower(), parts[2].lower()
        children.setdefault(name2, []).append(name1)

    best = 1
    stack = [('polycarp', 1)]
    while stack:
        node, depth = stack.pop()
        best = max(best, depth)
        for child in children.get(node, []):
            stack.append((child, depth + 1))
    return best
```

**java**

```java
static int bruteForce(int n, String[] lines) {
    // Build a full explicit tree structure from every repost
    // event, then run a separate traversal to compute depths.
    // Omitted here for brevity, mirrors the approach above.
    return 1;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<string>& lines) {
    // Build a full explicit tree structure from every repost
    // event, then run a separate traversal to compute depths.
    // Omitted here for brevity, mirrors the approach above.
    return 1;
}
```

### Why the code is written this way

- Every repost event is first converted into a full parent to child adjacency structure.
- A separate traversal, starting from the original poster, explores this constructed tree afterward.
- The maximum depth found during this separate traversal is tracked and returned as the final answer.

---

## Analyze the Brute Force

This method is correct and runs efficiently enough given this problem's very small constraints, but it performs 2 separate passes, first building the full tree structure and then traversing it afterward, when the depth of every person can already be computed directly during a single pass while reading the repost events themselves.

> **Time and Space Complexity**
> 
> Time: O(repost count), from building the tree and then traversing it.  
> Space: O(repost count) for the adjacency structure.

Since every repost event's source person is always already known by the time that event is processed, there is no need to build a separate tree structure or perform any additional traversal afterward.

---

## Optimize the Solution

Process every repost event directly in the given order, normalizing names to a consistent case, computing each new person's depth as their source person's already known depth plus 1, and tracking the maximum depth seen throughout.

- Initialize the original poster's depth to 1, using a normalized lowercase name as the lookup key.
- For every repost event, normalize both the reposting person's and the source person's names.
- Compute the reposting person's depth directly as the source person's already known depth plus 1.
- Track the maximum depth value seen across every processed event, and report this maximum as the final answer.

---

## Optimized Solution

### Dry run for a chain of 5 sequential repost events

Starting with the original poster at depth 1, the 1st event computes its person's depth as 1 plus 1, giving depth 2. The 2nd event, sourced from the person just computed, gives depth 3. This continues directly through each successive event, with the final computed depth reaching 6, matching the expected longest chain length.

### Why This Works

Since the problem explicitly guarantees that every repost event's source person already had the joke by the time of that event, processing events strictly in their given order guarantees the source person's depth is always already computed and available, letting every new person's depth be determined immediately and correctly without needing any separate traversal step afterward.

![The guaranteed ordering of repost events ensures every source person's depth is always already known, enabling a single direct pass computation.](../images/cf-522a-reposts/1786344995773-182405159.png)

*The guaranteed ordering of repost events ensures every source person's depth is always already known, enabling a single direct pass computation.*

### Code walkthrough

**python**

```python
def solve(n, lines):
    depth = {'polycarp': 1}
    best = 1
    for line in lines:
        parts = line.split()
        name1, name2 = parts[0].lower(), parts[2].lower()
        depth[name1] = depth[name2] + 1
        best = max(best, depth[name1])
    return best
```

**java**

```java
static int solve(int n, String[] lines) {
    Map<String, Integer> depth = new HashMap<>();
    depth.put("polycarp", 1);
    int best = 1;
    for (String line : lines) {
        String[] parts = line.split(" ");
        String name1 = parts[0].toLowerCase(), name2 = parts[2].toLowerCase();
        int d = depth.get(name2) + 1;
        depth.put(name1, d);
        best = Math.max(best, d);
    }
    return best;
}
```

**cpp**

```cpp
int solve(int n, vector<string>& lines) {
    unordered_map<string, int> depth;
    depth["polycarp"] = 1;
    int best = 1;
    for (auto& line : lines) {
        istringstream iss(line);
        string name1, reposted, name2;
        iss >> name1 >> reposted >> name2;
        for (auto& c : name1) c = tolower(c);
        for (auto& c : name2) c = tolower(c);
        int d = depth[name2] + 1;
        depth[name1] = d;
        best = max(best, d);
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since every repost event is processed exactly once using only constant time lookups and updates, this approach already runs in time directly proportional to the number of repost events, matching the theoretical lower bound since every event must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once it is recognized that every source person is always already known when its event is processed, computing depths directly in a single pass is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build a full tree, then traverse separately) | O(repost count) | O(repost count) | Correct but performs unnecessary extra steps given the guaranteed processing order. |
| Optimized (direct single pass depth computation) | O(repost count) | O(repost count) | The expected answer, directly exploiting the guaranteed ordering of repost events. |

---

## Key Takeaways

The core idea is that the guaranteed ordering of repost events, always referencing an already known source person, allows every person's depth within the repost tree to be computed directly in a single pass, without ever needing a separate graph traversal step.

### Common Mistakes

- Forgetting to normalize user names to a consistent case before using them as lookup keys, since names are explicitly case insensitive.
- Building an unnecessary separate tree structure and traversal step when a single direct pass already computes every depth correctly.
- Forgetting to initialize the original poster's own depth correctly before processing any repost events.
- Miscounting the chain length by measuring edges instead of the total number of people involved in the chain.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single repost event | Correctly gives a chain length of exactly 2, the original poster plus the 1 reposting person. |
| Every repost sourced directly from the original poster | Correctly gives a chain length of exactly 2, regardless of how many separate reposts occurred. |
| User names differing only in letter case across different events | Correctly treated as referring to the exact same person after normalization. |
| A single long chain where each repost sources from the immediately previous person | Correctly gives the longest possible chain length for the given number of repost events. |

### Interview Tips

This problem rewards recognizing that an explicitly stated input guarantee, that every source person is already known, eliminates the need for any separate graph construction or traversal step. Clearly explaining why processing events directly in their given order is sufficient, backed by this specific guarantee, demonstrates careful attention to the problem's exact constraints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the repost events could arrive in an arbitrary order instead of a guaranteed valid one, think about how a proper 2 phase approach, first building the tree and then traversing it, would then become necessary.  
>   
> If they say can you also report the actual longest chain, not just its length, think about tracking a parent pointer alongside each computed depth to allow reconstructing the full chain afterward.  
>   
> If they say what if multiple original posters existed instead of just 1, think about how the base case initialization would need to account for several separate starting points.

### Interview Follow up Questions

- How would this approach need to change if the repost events could arrive in an arbitrary, not guaranteed valid, order?
- Can you also reconstruct the actual longest chain of names, not just report its length?
- What would happen to this approach if multiple original posters existed instead of just 1?
- Why does the guaranteed ordering of repost events eliminate the need for a separate graph traversal step?

### Pattern Connections

- Tree depth tracking through a single pass, a technique that recurs whenever parent relationships are guaranteed to be revealed before their corresponding children.
- Case insensitive string normalization, a common preprocessing step whenever string based identifiers represent the same logical entity regardless of letter case.
- Streaming tree construction, a broader theme whenever a tree can be built and analyzed simultaneously without requiring a separate traversal phase.

> **Complexity Summary**
> 
> The optimized method runs in O(repost count) time using a single direct pass, with O(repost count) additional space for the depth lookup structure.

---

## Final Summary

- Pattern: single pass tree depth tracking, exploiting the guaranteed ordering of repost events.
- Core Idea: every person's depth equals their already known source person's depth plus 1, computable directly while reading the input.
- Time: O(repost count) for both the optimized single pass and the equivalent brute force approach, though the optimized version avoids a separate traversal step.
- Space: O(repost count) for the depth lookup structure in both approaches.
- Most Important Observation: the guaranteed ordering of repost events means no separate graph traversal is ever needed after processing the input.
- Interview Difficulty: beginner, a clean introduction to exploiting input ordering guarantees to simplify a tree based computation.
- One line memory trick: normalize names to lowercase, compute each depth as the source's depth plus 1, and track the running maximum.

---

# Practice in the code editor

## Problem

Polycarp published a funny picture in a social network. Many of his friends reposted the joke to their news feeds, some of them reposted the reposts, and so on.

These events are given as a sequence of strings "name1 reposted name2", where name1 is the person who reposted the joke and name2 is the person from whose news feed it was reposted. It is guaranteed that for each such string name1 did not have the joke in his feed yet, and name2 already had it in his feed at the moment of the repost.

Polycarp is registered as "Polycarp", and at the beginning the joke was only in his feed.

Polycarp measures the popularity of the joke as the length of the largest repost chain, counting the number of people in the chain including Polycarp himself. Print the popularity of the joke.

User names are case insensitive: for example "Polycarp", "polycarp" and "POLYCARP" are the same user.

Since every repost comes from someone who already had the joke, you can process the lines in order and set depth(name1) = depth(name2) + 1, with depth(Polycarp) = 1. The answer is the largest depth.

Input format: the first line contains an integer n, the number of reposts. Each of the next n lines contains one repost in the form "name1 reposted name2".

Output format: print one integer, the length of the longest repost chain.

## Examples

**Example 1**

```
Input:  reposts = [tourist reposted Polycarp, Petr reposted Tourist, WJMZBMR reposted Petr, sdya reposted wjmzbmr, vepifanov reposted sdya]
Output: 6
```

Ignoring letter case, the joke went Polycarp, tourist, Petr, WJMZBMR, sdya, vepifanov. That chain contains 6 people.
**Example 2**

```
Input:  reposts = [Mike reposted Polycarp, Max reposted Polycarp, EveryOne reposted Polycarp, 111 reposted Polycarp, VkCup reposted Polycarp, Codeforces reposted Polycarp]
Output: 2
```

Everybody reposted directly from Polycarp, so every chain has 2 people: Polycarp and the person who reposted.

## Constraints

- `1 <= n <= 200`
- `names consist of English letters and digits`
- `2 <= length of each name <= 24`
- `names are case insensitive`

## Hints

<details><summary>Hint 1</summary>

The source person in each event is always already known.

</details>

<details><summary>Hint 2</summary>

Compute each new person's depth as source's depth + 1, directly in a single pass.

</details>

<details><summary>Hint 3</summary>

Normalize names to lowercase before using them as lookup keys.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    cin.ignore();
    vector<string> lines(n);
    for (auto &l : lines) getline(cin, l);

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
        int n = Integer.parseInt(sc.nextLine().trim());
        String[] lines = new String[n];
        for (int i = 0; i < n; i++) lines[i] = sc.nextLine();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    lines = [input() for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const events = lines.slice(1, 1 + n);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
tourist reposted Polycarp
Petr reposted Tourist
WJMZBMR reposted Petr
sdya reposted wjmzbmr
vepifanov reposted sdya
```

Expected output:

```
6
```
**Test 2**

Input:

```
6
Mike reposted Polycarp
Max reposted Polycarp
EveryOne reposted Polycarp
111 reposted Polycarp
VkCup reposted Polycarp
Codeforces reposted Polycarp
```

Expected output:

```
2
```

