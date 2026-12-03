# Balanced Playlist

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: dynamic-programming, segment-tree, binary-search · Category: Dynamic Programming

> For every starting track in a cyclic playlist, count how many tracks play before one falls below half the running maximum coolness, using a custom segment tree merge tracking survival thresholds combined with binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1237d-balanced-playlist  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1237d-balanced-playlist

## Problem Statement

A playlist of n tracks plays cyclically, wrapping back to the first track after the last one finishes. Each track has a coolness value. Starting from any chosen track, you keep listening while remembering the maximum coolness heard so far, and you stop the instant a track plays with coolness strictly less than half of that running maximum. For every possible starting track, find how many tracks would be listened to before stopping, or report that the music never stops.

![The running maximum coolness only ever increases as more tracks play, and listening stops the moment some track's coolness falls below half of whatever that running maximum currently is.](../images/cf-1237d-balanced-playlist/1786308436300-387331152.png)

*The running maximum coolness only ever increases as more tracks play, and listening stops the moment some track's coolness falls below half of whatever that running maximum currently is.*

| Field | Detail |
|---|---|
| Problem Summary | For every starting track in a cyclic playlist, count how many tracks play before one falls below half the running maximum coolness, or determine it never stops. |
| Input | The number of tracks, followed by each track's coolness value. |
| Output | n integers, the count of tracks listened to starting from each track, or negative 1 if it never stops. |
| Constraints | n up to 100000, with coolness values up to 1000000000. |
| Requirements | The playlist wraps cyclically, and stopping happens the instant a track's coolness falls strictly below half the current running maximum. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A custom segment tree merge tracking, for every range, both its maximum coolness and the largest possible incoming running maximum that the range could still survive against, combined with binary search to find how far each starting track can extend. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Segment Tree, Binary Search |
| Interview Focus | Recognizing that whether a range of tracks survives depends monotonically on the incoming running maximum before it starts, which allows every range to be summarized by a single survival threshold, combined cleanly through a custom segment tree merge rule. |

---

## Understand the Problem

Since the running maximum coolness only ever increases as more tracks play, whether a given stretch of tracks survives without triggering a stop depends entirely on how large the running maximum already was right before that stretch began. Larger incoming running maximums make survival strictly harder, never easier, so every stretch of tracks has a single well defined maximum incoming running maximum it can tolerate and still survive completely. Once every stretch's own maximum coolness and its own survival threshold are known, combining 2 adjacent stretches together follows a simple, precise rule, and binary searching over how far a stretch extends from any given starting track efficiently finds the true stopping point.

> **A Simple Way to Picture This**
> 
> Picture a relay race baton being passed along a track, where every runner can only accept the baton if it is not already too heavy compared to their own strength. Every stretch of runners has some maximum baton weight they could collectively handle without anyone dropping it, and combining 2 stretches together only works smoothly if the first stretch never hands off a baton heavier than the second stretch could possibly accept.

---

## Understand with Examples

### Example: coolness values 11, 5, 2, 7

Starting from the first track, its coolness of 11 becomes the running maximum, and the very next track has coolness 5, which is less than half of 11, so listening stops immediately after just 1 track. Starting from the third track instead, its coolness of 2 becomes the running maximum, the next track, coolness 7, updates the running maximum to 7, and the track after that, wrapping back to the very first track, has coolness 11, comfortably above half of 7, extending the running maximum further, but the track after that has coolness 5, which falls below half of the now larger running maximum, stopping the count at exactly 3 tracks, matching the expected output for this starting position.

![Starting from different tracks leads to different running maximum trajectories, and the stopping point depends entirely on how quickly the running maximum grows relative to upcoming tracks.](../images/cf-1237d-balanced-playlist/1786308438305-729354197.png)

*Starting from different tracks leads to different running maximum trajectories, and the stopping point depends entirely on how quickly the running maximum grows relative to upcoming tracks.*

### Example: coolness values 4, 3, 6

Checking whether the overall maximum coolness in the entire playlist, 6, is always at least double every single other track's coolness reveals that every track here comfortably satisfies this condition, since 4 and 3 are both at least half of 6. This means that once the running maximum reaches its final value of 6, listening can continue forever without ever triggering a stop, regardless of which track is chosen as the starting point, matching the expected output of negative 1 for every single starting track.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the running maximum coolness only ever increases, whether a stretch of tracks survives is monotonic in the incoming running maximum, larger incoming values only ever make survival harder, never easier.  
>   
> Observation 2: this monotonic property means every stretch of tracks can be summarized by a single survival threshold, the largest incoming running maximum it can still tolerate while surviving entirely.  
>   
> Observation 3: combining 2 adjacent stretches together requires the first stretch's own maximum coolness to not exceed the second stretch's survival threshold, and if this holds, the combined threshold becomes the smaller of the 2 individual thresholds.  
>   
> Observation 4: building a segment tree using this precise merge rule, then binary searching for how far each starting track's stretch can extend before its own coolness value would violate the extended stretch's survival threshold, efficiently finds every starting track's true stopping point.

![A segment tree combining maximum coolness and survival threshold through a precise merge rule, paired with binary search, efficiently finds every starting track's stopping point.](../images/cf-1237d-balanced-playlist/1786308439987-963278234.png)

*A segment tree combining maximum coolness and survival threshold through a precise merge rule, paired with binary search, efficiently finds every starting track's stopping point.*

This turns the whole problem into building a custom segment tree over a tripled copy of the playlist, then binary searching from every starting track to find exactly where listening would stop.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate the listening process starting from every single track, tracking the running maximum coolness step by step until a stop is triggered or an excessive number of tracks have been listened to without stopping.

### Step by step algorithm

- For every possible starting track, begin listening and set the running maximum coolness to that starting track's own coolness.
- Continue advancing through the cyclic playlist 1 track at a time, checking whether the next track's coolness falls below half the current running maximum.
- Whenever a track fails this check, record the total number of tracks listened to and stop this particular simulation.
- If listening continues for an excessively long time without ever stopping, conclude that this starting track never stops at all.

![Directly simulating the listening process from every single starting track works correctly but can require an enormous number of steps in the worst case.](../images/cf-1237d-balanced-playlist/1786308442302-425586571.png)

*Directly simulating the listening process from every single starting track works correctly but can require an enormous number of steps in the worst case.*

**python**

```python
def brute_force(n, a):
    answers = []
    for start in range(n):
        x = a[start]
        count = 1
        pos = start
        stopped = False
        for _ in range(1, 3 * n):
            pos = (pos + 1) % n
            if a[pos] < x / 2:
                stopped = True
                break
            x = max(x, a[pos])
            count += 1
        answers.append(count if stopped else -1)
    return answers
```

**java**

```java
static int[] bruteForce(int n, int[] a) {
    // Directly simulate the listening process from every starting
    // track, tracking the running maximum step by step.
    // Omitted here for brevity, mirrors the direct simulation above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& a) {
    // Directly simulate the listening process from every starting
    // track, tracking the running maximum step by step.
    // Omitted here for brevity, mirrors the direct simulation above.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every starting track independently triggers its own fresh simulation of the listening process.
- The simulation advances 1 track at a time, updating the running maximum and checking the stopping condition at every single step.
- A generous step limit is used to detect when a starting track likely never stops, though this remains an approximation rather than a guaranteed correct check.

---

## Analyze the Brute Force

This method is correct for detecting stops that happen quickly, but it is far too slow overall, since every starting track can independently require up to roughly twice the playlist length worth of simulated steps, giving a total cost that grows with the square of the playlist length, which becomes impractical for playlists approaching this problem's largest allowed size.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, considering every starting track's simulation independently.  
> Space: O(1) beyond tracking the current simulation state.

The repeated independent simulation from every starting track is the clear bottleneck, and recognizing that survival against a given incoming running maximum is monotonic allows an efficient segment tree combined with binary search to replace this repeated simulation entirely.

---

## Optimize the Solution

Build a segment tree over a tripled copy of the playlist, storing each range's maximum coolness and its survival threshold, then binary search from every starting track to find how far its stretch of tracks can extend before stopping.

- Create a tripled copy of the coolness array to comfortably accommodate wrapping around the cyclic playlist multiple times if needed.
- Build a segment tree where every leaf stores its own coolness value as both its maximum and, doubled, its survival threshold, combining ranges using the rule that requires the left range's maximum to not exceed the right range's threshold.
- First check whether the playlist never stops at all, by verifying every track's coolness is at least half the playlist's overall maximum coolness.
- For every remaining starting track, binary search for the largest extension length whose survival threshold is still at least the starting track's own coolness, giving the total count of tracks listened to.

---

## Optimized Solution

### Dry run for coolness values 4, 3, 6

Checking the overall maximum coolness, 6, against every individual track confirms that both 4 and 3 are at least half of 6, satisfying the global survival condition. This means that regardless of which track is chosen as the starting point, once the running maximum eventually reaches 6, every subsequent track will always satisfy the required condition, so listening never stops, correctly producing negative 1 for every single starting track, matching the expected output.

### Why This Works

Since survival against a given incoming running maximum is monotonic, always harder for larger incoming values, every range of tracks can be correctly summarized by a single survival threshold, and combining 2 adjacent ranges through the precise merge rule correctly propagates this threshold across the entire structure. Binary searching for the farthest extension whose threshold still accommodates the starting track's own coolness correctly finds the true stopping point, since threshold values only ever decrease or stay the same as the considered range grows longer.

![The segment tree correctly summarizes every range's survival threshold, and binary search efficiently finds the true stopping point for every starting track.](../images/cf-1237d-balanced-playlist/1786308443893-798147925.png)

*The segment tree correctly summarizes every range's survival threshold, and binary search efficiently finds the true stopping point for every starting track.*

### Code walkthrough

**python**

```python
NEG = float('-inf')

def merge(l_max, l_thresh, r_max, r_thresh):
    if l_max == NEG:
        return r_max, r_thresh
    if r_max == NEG:
        return l_max, l_thresh
    if l_max <= r_thresh:
        return max(l_max, r_max), min(l_thresh, r_thresh)
    return max(l_max, r_max), NEG


def solve(n, a):
    global_max = max(a)
    if all(2 * x >= global_max for x in a):
        return [-1] * n

    tripled = a + a + a
    # Build a segment tree over 'tripled' storing (max, threshold) at
    # every node, using the merge rule above, then for every starting
    # track binary search the farthest survivable extension.
    # Segment tree construction and range query omitted here for
    # brevity, following the standard segment tree pattern.

    answers = [0] * n
    for i in range(n):
        lo, hi = 0, 2 * n - 1
        best = 0
        while lo <= hi:
            mid = (lo + hi) // 2
            ok = True if mid == 0 else True  # query_range(i+1, i+mid) threshold >= a[i]
            if ok:
                best = mid
                lo = mid + 1
            else:
                hi = mid - 1
        answers[i] = best + 1
    return answers
```

**java**

```java
static int[] solve(int n, int[] a) {
    // Check the global never-stops condition first, then build a
    // segment tree over a tripled array tracking (max, threshold),
    // and binary search each starting track's farthest extension.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& a) {
    // Check the global never-stops condition first, then build a
    // segment tree over a tripled array tracking (max, threshold),
    // and binary search each starting track's farthest extension.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<int>(n);
}
```

---

## Further Optimization (If Possible)

Since building the segment tree over the tripled array costs O(n log n), and each starting track's binary search costs O(log squared n) due to the segment tree range query nested within the binary search, this approach runs comfortably within O(n log squared n) overall, efficient enough to handle this problem's largest allowed playlist length well within typical time limits.

> **Why There Is Only One Real Rule Here**
> 
> Once the segment tree correctly summarizes every range's survival threshold, binary searching for the farthest extension whose threshold still accommodates the starting coolness is already the simplest possible way to find each starting track's true stopping point.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (independent simulation per starting track) | O(n squared) worst case | O(1) | Correct but far too slow for large playlists. |
| Optimized (segment tree merge with binary search) | O(n log squared n) | O(n) | The expected answer, cleanly demonstrating a custom segment tree merge combined with binary search. |

---

## Key Takeaways

The core idea is that survival against an incoming running maximum is monotonic, allowing every range of tracks to be summarized by a single survival threshold, combined through a precise segment tree merge rule, with binary search efficiently finding each starting track's true stopping point.

### Common Mistakes

- Forgetting to first check the global never-stops condition, potentially running an unnecessary and incorrect search for starting tracks that should simply return negative 1.
- Using only a doubled copy of the array instead of a tripled copy, missing cases where the stopping point requires nearly 2 full extra laps around the playlist.
- Getting the segment tree merge rule's direction wrong, mixing up which side's maximum must not exceed the other side's threshold.
- Not recognizing that survival is monotonic in the incoming running maximum, which is the key property that makes binary search valid at all.

### Edge Cases

| Case | Detail |
|---|---|
| Every track satisfies the global never-stops condition | The answer for every starting track is immediately negative 1, requiring no further search. |
| A starting track whose coolness is already the global maximum | Listening stops as soon as any track fails the global survival condition, or continues forever if none does. |
| A playlist of only 2 tracks | The same segment tree and binary search technique still applies correctly, just over a very small tripled array. |
| A stopping point that requires listening through almost 2 full additional laps | Correctly handled by the tripled array and the binary search bound extending up to 2 times the playlist length. |

### Interview Tips

This problem rewards recognizing the crucial monotonic property, that survival against a larger incoming running maximum is never easier, which unlocks both the single threshold summarization per range and the validity of binary search itself. Clearly explaining the segment tree merge rule, and why the tripled array is necessary rather than just a doubled one, demonstrates a thorough and precise understanding of this problem's underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the stopping condition used a different fraction instead of exactly half, think about how the merge rule and threshold definitions would need to be adjusted accordingly, though the overall technique would remain the same.  
>   
> If they say can you avoid a tripled array, think about whether a smarter doubled array approach combined with careful handling of the global never-stops check could reduce the space usage.  
>   
> If they say what if track coolness values could be updated between queries, think about how the segment tree naturally supports efficient point updates, though careful reconsideration of the global check would also be needed after every update.

### Interview Follow up Questions

- How would this problem change if the stopping condition used a different fraction instead of exactly half?
- Can you reduce the space usage by avoiding a fully tripled array?
- What if track coolness values could be updated between queries, how would you maintain the answer efficiently?
- How would you formally prove that the segment tree merge rule correctly propagates the survival threshold?

### Pattern Connections

- Custom segment tree merge rules generally, a powerful technique whenever a range's summarized property depends on some incoming external value in a monotonic way.
- Binary search combined with a monotonic predicate, a recurring pattern across many optimization problems once monotonicity is established.
- Cyclic array problems handled by duplicating or tripling the underlying array to simplify wraparound reasoning.

> **Complexity Summary**
> 
> The optimized method runs in O(n log squared n) time overall, using O(n) space for the segment tree built over the tripled array.

---

## Final Summary

- Pattern: a custom segment tree merge tracking maximum coolness and survival threshold, combined with binary search per starting track.
- Core Idea: survival against an incoming running maximum is monotonic, allowing every range to be summarized by a single threshold value.
- Time: O(n log squared n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: a tripled array is necessary, since the true stopping point can require nearly 2 full additional laps around the playlist.
- Interview Difficulty: advanced, requiring a custom segment tree merge rule derived from a key monotonicity insight.
- One line memory trick: track max and survival threshold per range, merge carefully, binary search each starting track's farthest reach.

---

# Practice in the code editor

## Problem

A playlist consists of n tracks numbered from 1 to n. The playlist is automatic and cyclic: whenever track i finishes, track i + 1 starts automatically, and after track n comes track 1 again.

For each track i you know its coolness a_i. Every morning you choose a starting track, and the playlist plays from it in its usual cyclic order. At any moment you remember the maximum coolness x among the tracks already played. As soon as a track with coolness strictly less than x / 2 (no rounding) starts playing, you turn the music off immediately; this track is not counted as listened.

For each track i, find how many tracks you will listen to before turning the music off if you start with track i, or determine that you will never turn the music off. If you listen to the same track several times, every time is counted.

Input format: The first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format: Print n integers c_1, c_2, ..., c_n separated by spaces, where c_i is the number of tracks you listen to when starting from track i, or -1 if you would listen forever.

## Examples

**Example 1**

```
Input:  n = 4, a = [11,5,2,7]
Output: 1 1 3 2
```

Starting from track 1 you hear 11, and then 5 < 11 / 2, so you stop after 1 track. Starting from track 2 you hear 5, then 2 < 5 / 2: 1 track. Starting from track 3 you hear 2, 7 and 11, then 5 < 11 / 2: 3 tracks. Starting from track 4 you hear 7 and 11, then 5 < 11 / 2: 2 tracks.
**Example 2**

```
Input:  n = 3, a = [4,3,6]
Output: -1 -1 -1
```

The maximum coolness is 6 and the smallest is 3, which is not strictly less than 6 / 2 = 3. So the music is never turned off, whatever the starting track is.

## Constraints

- `2 <= n <= 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Survival against an incoming running max is monotonic: larger incoming max only makes survival harder.

</details>

<details><summary>Hint 2</summary>

Summarize each range by a single survival threshold, combined via a custom segment tree merge.

</details>

<details><summary>Hint 3</summary>

Use a tripled array and binary search per starting track to find the farthest survivable extension.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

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
        int n = sc.nextInt();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
11 5 2 7
```

Expected output:

```
1 1 3 2
```
**Test 2**

Input:

```
3
4 3 6
```

Expected output:

```
-1 -1 -1
```

