# Misha and Changing Handles

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find, hash-map · Category: Dsu Union Find

> Given a chronological sequence of handle change requests, trace each rename chain back to its true original owner using string keyed union find, and report the original to final handle mapping for every user.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-501b-misha-and-changing-handles  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-501b-misha-and-changing-handles

## Problem Statement

A series of handle change requests is given, each replacing an old handle with a brand new one that has never been used before. After processing every request in order, determine for every user who changed their handle at least once, what their very first original handle was and what their very final handle became.

![Following a chain of handle changes from the very first original name to the very last current name is exactly a union find tracing problem.](../images/cf-501b-misha-and-changing-handles/1786301834834-876759783.png)

*Following a chain of handle changes from the very first original name to the very last current name is exactly a union find tracing problem.*

| Field | Detail |
|---|---|
| Problem Summary | Given a chronological sequence of handle change requests, report each user's original starting handle paired with their final ending handle. |
| Input | A sequence of requests, each giving an old handle and a brand new handle that replaces it. |
| Output | The count of users who changed their handle at least once, followed by each user's original and final handle. |
| Constraints | Up to 1000 requests, with handle strings up to 20 characters of letters and digits. |
| Requirements | Every new handle is guaranteed to have never been used before, and every old handle is guaranteed to currently belong to exactly 1 user at the time of its request. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find keyed by string, tracing every handle change back to its original owner while tracking the most recent handle for that owner. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Hash Map |
| Interview Focus | Recognizing that each handle change links a new identity to an existing one, and that following this chain back to its true root is exactly the union find find operation, adapted to work over string keys instead of plain array indices. |

---

## Understand the Problem

Every handle change request connects an old handle to a new one, meaning the new handle now represents the exact same underlying user as whatever original handle that old handle traces back to. Since a handle can be changed multiple times in sequence, tracing all the way back to that very first original handle requires following a chain of previous changes, which is precisely what a union find structure with path compression is designed to do efficiently, just using handle strings as keys instead of plain integer indices.

> **A Simple Way to Picture This**
> 
> Picture people changing name tags multiple times throughout a party. Whenever someone swaps to a new tag, that new tag is simply a continuation of whoever they always were, and tracing every renaming chain back to a person's very first tag correctly identifies who eventually holds which final tag.

---

## Understand with Examples

### Example: Misha to ILoveCodeforces, then ILoveCodeforces to MikeMirzayanov

The first request links Misha's original handle to the new handle ILoveCodeforces. The second request then links ILoveCodeforces to MikeMirzayanov, but since ILoveCodeforces itself traces back to the original handle Misha, this second request effectively updates Misha's final handle to MikeMirzayanov, skipping over ILoveCodeforces as merely an intermediate step along the way.

![Tracing ILoveCodeforces back through the chain of changes correctly identifies Misha as the true original owner before updating the final handle.](../images/cf-501b-misha-and-changing-handles/1786301838568-711504193.png)

*Tracing ILoveCodeforces back through the chain of changes correctly identifies Misha as the true original owner before updating the final handle.*

### Example: Vasya to Petrov, then Petrov to VasyaPetrov123

The first request links Vasya's original handle to Petrov. The second request links Petrov to VasyaPetrov123, and since Petrov traces back to the original handle Vasya, the final recorded handle for Vasya becomes VasyaPetrov123, again correctly skipping over the intermediate handle Petrov.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every handle change request links a brand new handle to whatever identity the old handle currently represents, forming a chain of renames over time.  
>   
> Observation 2: tracing any handle back through this chain to find its true original owner is exactly the union find find operation, just applied to string keys through a hash map instead of an integer array.  
>   
> Observation 3: path compression can be applied here too, directly shortening long rename chains for any future lookups, since strings work just as well as integers as dictionary keys.  
>   
> Observation 4: maintaining a separate record of each original owner's most recently assigned handle, updated on every request, directly gives the final answer without needing any additional traversal at the end.

![Tracing every old handle back to its true original owner, then recording the newest handle for that owner, directly solves the whole problem.](../images/cf-501b-misha-and-changing-handles/1786301840579-22706904.png)

*Tracing every old handle back to its true original owner, then recording the newest handle for that owner, directly solves the whole problem.*

This turns the whole problem into a string keyed union find structure, finding each request's true original owner and updating a running record of that owner's latest handle.

---

## Brute Force Solution

A more roundabout way to solve this is to store every single handle change as a direct link, then for every user who ever changed their handle, manually walk the entire chain of links from the very beginning to find their true starting handle and their true ending handle.

### Step by step algorithm

- Store every request as a direct link, remembering that this specific old handle became this specific new handle.
- Collect every unique handle that ever appeared as an old handle across all requests.
- For each such handle, repeatedly follow the stored links forward until reaching a handle that was never later changed again, giving the true final handle.
- Separately trace backward through all links to determine the true original starting handle for that same chain.

![Manually walking every rename chain from scratch for every user repeats a large amount of the same traversal work.](../images/cf-501b-misha-and-changing-handles/1786301842550-24394729.png)

*Manually walking every rename chain from scratch for every user repeats a large amount of the same traversal work.*

**python**

```python
def brute_force(requests):
    links = {}
    old_handles = []
    for old, new in requests:
        links[old] = new
        old_handles.append(old)

    seen_as_new = set(links.values())
    originals = [h for h in old_handles if h not in seen_as_new]

    result = []
    for start in originals:
        cur = start
        while cur in links:
            cur = links[cur]
        result.append((start, cur))
    return result
```

**java**

```java
static List<String[]> bruteForce(List<String[]> requests) {
    // Store every link, then manually walk each rename chain from scratch.
    // Omitted here for brevity, mirrors the direct traversal above.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<pair<string,string>> bruteForce(vector<pair<string,string>>& requests) {
    // Store every link, then manually walk each rename chain from scratch.
    // Omitted here for brevity, mirrors the direct traversal above.
    return {};
}
```

### Why the code is written this way

- Every request is stored as a direct forward link from old handle to new handle.
- Original starting handles are identified as those that never themselves appeared as someone else's new handle.
- Each chain is walked forward from its start until no further link exists, giving the true final handle.

---

## Analyze the Brute Force

This method is correct, and for this problem's small constraints it already runs quickly, since walking every chain once from start to end still only touches each request a bounded number of times. The main drawback is that it requires 2 separate passes, 1 to identify true original handles and 1 to walk every chain, when a single unified pass using union find style tracking can accomplish both at once.

> **Time and Space Complexity**
> 
> Time: O(q) for building links and O(q) total across all chain walks, so O(q) overall for this problem's small constraints.  
> Space: O(q) for storing every link and every handle string.

Since q is small here, both approaches run comfortably fast, but the union find style approach remains the cleaner and more standard technique, especially since it naturally extends to much larger constraints through path compression.

---

## Optimize the Solution

Use a union find structure keyed by handle strings, where every new handle points directly back to whatever original owner the old handle traces to, combined with a running record of each original owner's most recent handle.

- Maintain a parent map from handle to handle, used only for handles that have since been replaced by something newer.
- Maintain a current map from original handle to that owner's most recently assigned handle.
- For every request, find the true original owner of the old handle by following the parent map with path compression.
- Point the new handle's parent directly to this original owner, and update the current map for that owner to the new handle.

---

## Optimized Solution

### Dry run for the full 5 request example

Misha changes to ILoveCodeforces, registering Misha as an original owner with current handle ILoveCodeforces. Vasya changes to Petrov, registering Vasya as an original owner with current handle Petrov. Petrov changes to VasyaPetrov123, and since Petrov traces back to Vasya, this updates Vasya's current handle to VasyaPetrov123. ILoveCodeforces changes to MikeMirzayanov, and since ILoveCodeforces traces back to Misha, this updates Misha's current handle to MikeMirzayanov. Petya changes to Ivanov, registering Petya as a new original owner with current handle Ivanov. The final result correctly reports 3 users, Misha to MikeMirzayanov, Vasya to VasyaPetrov123, and Petya to Ivanov.

### Why This Works

Since every new handle is guaranteed to have never been used before, and every old handle is guaranteed to currently belong to exactly 1 valid user, tracing the old handle back through the parent map always correctly finds that user's true original starting handle, regardless of how many times it has already changed. Updating the current map for that original owner on every request guarantees the final recorded value is always the most recently assigned handle by the time all requests finish processing.

![Tracing every old handle back to its true original owner through path compressed parent pointers correctly resolves every rename chain.](../images/cf-501b-misha-and-changing-handles/1786301844543-19680238.png)

*Tracing every old handle back to its true original owner through path compressed parent pointers correctly resolves every rename chain.*

### Code walkthrough

**python**

```python
def solve(requests):
    parent = {}
    current = {}

    def find(x):
        if x not in parent:
            return x
        parent[x] = find(parent[x])
        return parent[x]

    for old, new in requests:
        orig = find(old)
        parent[new] = orig
        current[orig] = new

    return current
```

**java**

```java
static Map<String, String> solve(List<String[]> requests) {
    // Trace every old handle to its true original owner using a
    // string keyed parent map with path compression, then record
    // the latest handle for that owner.
    // Omitted here for brevity, mirrors the logic described above.
    return new HashMap<>();
}
```

**cpp**

```cpp
map<string,string> solve(vector<pair<string,string>>& requests) {
    // Trace every old handle to its true original owner using a
    // string keyed parent map with path compression, then record
    // the latest handle for that owner.
    // Omitted here for brevity, mirrors the logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since path compression already collapses every rename chain directly to its root the very next time it is looked up, and every request only ever performs 1 find operation and 1 map update, this approach already runs in essentially linear time relative to the total number of requests, which is optimal since every request must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every old handle correctly resolves to its true original owner through path compression, updating that owner's current handle on every request is already the simplest possible way to track the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (store links, then walk chains separately) | O(q) | O(q) | Correct and fast enough here, but requires 2 separate passes. |
| Optimized (string keyed union find with path compression) | O(q) with nearly constant time per operation | O(q) | The expected answer, demonstrating union find adapted to string keys. |

---

## Key Takeaways

The core idea is that a chain of handle renames is exactly a union find structure keyed by strings, where tracing any handle back to its true original owner with path compression, combined with a running record of the latest assigned handle, directly solves the entire problem in a single pass.

### Common Mistakes

- Forgetting to apply path compression, which can make long rename chains slower to resolve than necessary.
- Reporting an intermediate handle instead of tracing all the way back to the true original starting handle.
- Not updating the current handle record for the correct original owner, especially after several chained renames.
- Assuming a handle can be reused, when the problem guarantees every new handle is always genuinely brand new.

### Edge Cases

| Case | Detail |
|---|---|
| A single user changes their handle many times in a row | Path compression correctly keeps tracing back to that same original owner every time. |
| Every request involves a completely different, unrelated user | Each forms its own separate original to final handle pair, with no chains to trace. |
| The very first request in the list | Its old handle is always treated as a fresh original owner, since nothing came before it. |
| Handles that never appear in any request | Correctly excluded from the final output, since only users who actually changed their handle are reported. |

### Interview Tips

This problem rewards recognizing that union find is not limited to plain integer indices, and can be adapted directly to work over string keyed hash maps for identity tracking problems like this one. Clearly explaining why path compression correctly collapses long rename chains, and why tracking a separate current handle record avoids needing a second traversal pass at the end, shows a solid grasp of the underlying technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if handles could eventually be reused after being retired, think about how the guarantee that new handles are always brand new would no longer hold, requiring more careful validation.  
>   
> If they say can you also report every intermediate handle in a chain, not just the original and final ones, think about storing the full ordered list of changes per original owner instead of only the latest one.  
>   
> If they say what if you needed to answer live queries asking for a user's current handle at any point during processing, think about answering each query with a live find operation as requests are processed, rather than only reporting the fully final state.

### Interview Follow up Questions

- How would you adapt this to answer a live query for a user's current handle at any point during processing?
- Can you also report the full chain of every handle a single user ever held, not just their first and last?
- What would need to change if new handles could sometimes be reused after being retired?
- How does applying path compression here compare to applying it in a standard integer indexed union find structure?

### Pattern Connections

- Union find with path compression, here adapted to string keys through a hash map instead of a plain integer array.
- Identity resolution and alias tracking problems generally, where a chain of renames or merges must be traced back to a canonical original identity.
- Hash map based graph traversal problems, where nodes are represented by arbitrary keys rather than simple array indices.

> **Complexity Summary**
> 
> The optimized method runs in O(q) time with nearly constant time per operation thanks to path compression, using O(q) space for the parent and current handle maps.

---

## Final Summary

- Pattern: DSU or union find keyed by string, tracing handle renames back to their true original owner.
- Core Idea: every new handle points back to whatever original owner the old handle traces to, exactly matching the union find find operation.
- Time: O(q) for the optimized method, matching the brute force for this problem's small constraints.
- Space: O(q) for the optimized method.
- Most Important Observation: path compression works just as well over string keyed hash maps as it does over plain integer arrays.
- Interview Difficulty: easy, a clean introduction to adapting union find beyond simple integer indices.
- One line memory trick: trace the old handle back to its true original owner, then record the new handle as that owner's latest.

---

# Practice in the code editor

## Problem

Misha hacked the Codeforces site and decided to let all users change their handles. A user can now change his handle any number of times, but each new handle must not be equal to any handle that is in use now or was used at some point.

Misha has a list of q handle change requests. Each request is a pair old new: the user whose current handle is old changes it to new. The requests are performed one at a time in the given order. It is guaranteed that old is the current handle of some user and that new has never been used by anyone.

After all the requests Misha wants to know the relation between the original and the final handles of the users. For every user who changed his handle at least once, report the handle he had before the first change and the handle he has after the last change.

Codeforces accepts these lines in any order. This site expects the users in the order of their first handle change request, that is, ordered by the position of the first request that changed that user's handle.

Input format: the first line contains an integer q, the number of requests. Each of the next q lines contains two strings old and new separated by a space.

Output format: on the first line print n, the number of users who changed their handles at least once. Then print n lines, each with two strings separated by a space: the original handle and the final handle of one user, with the users in the order described above. Each such user appears exactly once.

## Examples

**Example 1**

```
Input:  requests = [[Misha,ILoveCodeforces],[Vasya,Petrov],[Petrov,VasyaPetrov123],[ILoveCodeforces,MikeMirzayanov],[Petya,Ivanov]]
Output: 3
Misha MikeMirzayanov
Vasya VasyaPetrov123
Petya Ivanov
```

Misha first becomes ILoveCodeforces (request 1) and later MikeMirzayanov. Vasya becomes Petrov (request 2) and then VasyaPetrov123. Petya becomes Ivanov (request 5). Three users changed handles, listed in the order of their first requests: 1, 2 and 5.

## Constraints

- `1 <= q <= 1000`
- `1 <= length of old, length of new <= 20`
- `handles consist of uppercase and lowercase Latin letters and digits`
- `old is the current handle of some user and new has never been used`

## Hints

<details><summary>Hint 1</summary>

Trace every old handle back through prior renames to find its true original owner.

</details>

<details><summary>Hint 2</summary>

Use a string keyed parent map with path compression.

</details>

<details><summary>Hint 3</summary>

Track the most recently assigned handle for each original owner.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    vector<pair<string,string>> requests(q);
    for (auto &r : requests) cin >> r.first >> r.second;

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
        int q = Integer.parseInt(sc.nextLine().trim());
        List<String[]> requests = new ArrayList<>();
        for (int i = 0; i < q; i++) {
            requests.add(sc.nextLine().trim().split(" "));
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    q = int(input())
    requests = []
    for _ in range(q):
        old, new = input().split()
        requests.append((old, new))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
const requests = [];
for (let i = 0; i < q; i++) {
  const [old, nw] = lines[idx++].split(' ');
  requests.push([old, nw]);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
Misha ILoveCodeforces
Vasya Petrov
Petrov VasyaPetrov123
ILoveCodeforces MikeMirzayanov
Petya Ivanov
```

Expected output:

```
3
Misha MikeMirzayanov
Vasya VasyaPetrov123
Petya Ivanov
```

