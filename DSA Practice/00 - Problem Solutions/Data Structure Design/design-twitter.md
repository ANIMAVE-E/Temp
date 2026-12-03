# Design Twitter

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: design, heap, hash-table · Category: Data Structure Design

> Brute force to optimized: gathering and sorting all tweets from self and followees versus a max-heap k-way merge over each user's recent tail.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-twitter  
Code editor: https://algorithmxlr8.io/solve-dsa/design-twitter

## 1. Problem Statement

**Problem Summary:** Design a simplified Twitter. Implement postTweet(userId, tweetId) (compose a new tweet), getNewsFeed(userId) (return the 10 most recent tweet ids from the user and everyone they follow, most recent first), follow(followerId, followeeId), and unfollow(followerId, followeeId).

![](../images/design-twitter/1785418254958-482607332.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of postTweet, follow, unfollow, and getNewsFeed calls |
| Output | getNewsFeed returns up to 10 tweet ids, most recent first, from self + followees |
| Goal | Efficient getNewsFeed by merging only each followee's most recent tweets, not their entire history |
| Constraints | Up to 3*10^4 calls total |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Merge the k most recent items from MULTIPLE already-time-ordered lists" | A max-heap based k-way merge, taking only the top 10 overall |
| Each user's own tweets are naturally posted in chronological order | Each followee's tweet list is itself already sorted, so only its tail (most recent entries) ever matters for a top-10 merge |

---

## 3. Understand the Problem

Each user has their own list of tweets in the order they were posted. getNewsFeed(userId) must produce the 10 most recent tweets across the user's own posts AND every person they follow's posts, combined and sorted by recency, most recent first.

> **Analogy: Merging Several Personal Diaries by Date, Recent-First**
> 
> Picture several people's personal diaries, each already written in chronological order, and wanting the 10 most recent entries across ALL of them combined. Since each individual diary is already sorted, only the LATEST few entries from each diary could possibly make the final top-10, no need to read every diary cover to cover.

![](../images/design-twitter/1785418257422-247608698.png)

*Each followee's tweets are individually time-ordered; getNewsFeed merges the recent tails of these lists*

---

## 4. Understand with Examples

### Example: postTweet(1,5), getNewsFeed(1), follow(1,2), postTweet(2,6), getNewsFeed(1), unfollow(1,2), getNewsFeed(1)

| Call | Result |
|---|---|
| getNewsFeed(1) after postTweet(1,5) | [5] |
| getNewsFeed(1) after following user 2 and their postTweet(2,6) | [6,5] |
| getNewsFeed(1) after unfollowing user 2 | [5] |

---

## 5. How Should We Think?

Before merging EVERY tweet ever posted by the user and their followees, notice that since each person's own tweet list is already in chronological order, only the LAST (at most) 10 tweets from each individual list could ever appear in the final top-10 result, letting a k-way merge (via a max-heap) work over a much smaller candidate set.

> 💡 **Building the Intuition**
> 
> Observation 1: Each user's tweets are naturally stored in the order they were posted, so the most recent tweets from any single user are always at the END of their list.  
>   
> Observation 2: For getNewsFeed, at most 10 tweets total are needed, so from EACH relevant user (self plus followees), only their most recent 10 tweets could possibly contribute to the final answer, no more.  
>   
> Observation 3: Tagging each tweet with a global, monotonically increasing timestamp (simply a counter incremented on every postTweet call) lets tweets from different users be compared directly by recency.  
>   
> Observation 4: A max-heap (ordered by timestamp) seeded with the most recent tweet from each relevant user's list lets the top-10 merge proceed efficiently: repeatedly pop the globally most recent tweet, and if that user has an earlier tweet still in range, push it next, standard k-way merge technique.

This leads to tagging every tweet with a global increasing timestamp, and for getNewsFeed, merging just each relevant user's most recent (at most) 10 tweets using a max-heap-based k-way merge, taking the top 10 overall.

---

## 6. Brute Force Solution

Collect every tweet ever posted by the user and everyone they follow into one list, sort that entire list by timestamp, and take the top 10.

### Step by step algorithm

- For getNewsFeed(userId), gather ALL tweets from the user and every followee, regardless of how far back they go.
- Sort this entire combined list by timestamp, descending.
- Return the first 10 tweet ids from this sorted list.

**python**

```python
class TwitterBrute:
    def __init__(self):
        self.time = 0
        self.tweets = {}          # userId -> list of (time, tweetId)
        self.following = {}       # userId -> set of followeeIds

    def post_tweet(self, user_id, tweet_id):
        self.tweets.setdefault(user_id, []).append((self.time, tweet_id))
        self.time += 1

    def get_news_feed(self, user_id):
        followees = self.following.get(user_id, set()) | {user_id}
        all_tweets = []
        for f in followees:
            all_tweets.extend(self.tweets.get(f, []))        # gather EVERY tweet, no limit
        all_tweets.sort(key=lambda x: -x[0])
        return [tid for _, tid in all_tweets[:10]]

    def follow(self, follower_id, followee_id):
        self.following.setdefault(follower_id, set()).add(followee_id)

    def unfollow(self, follower_id, followee_id):
        self.following.get(follower_id, set()).discard(followee_id)
```

**java**

```java
// Conceptually: gather EVERY tweet from the user and all followees
// (unbounded, regardless of how far back), sort the entire combined list
// by timestamp descending, and take the first 10. Correct, but re-sorts
// an ever-growing list on every single getNewsFeed call.
```

### Why the code is written this way

- Gathering and sorting every tweet directly implements the definition of "most recent 10 overall."
- This scans and sorts an unbounded, ever-growing amount of data on every single getNewsFeed call, even though only the most recent few tweets per user could ever matter.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(T log T) per getNewsFeed call, T being the total tweets across all relevant users (potentially very large).  
> **Space:** O(T) for the combined list.

**Limitation:** since only the top 10 overall are ever needed, and each user's own tweets are already individually sorted, a k-way merge using only each user's most recent 10 tweets is far more efficient than sorting everything.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why gathering everything is wasteful: any tweet beyond the most recent 10 from a SINGLE user could never possibly be needed, since at most 10 tweets total are returned, and that user alone already has 10 more recent candidates ahead of it.  
>   
> The k-way merge approach: seed a max-heap with the most recent tweet from each relevant user (self plus followees); repeatedly pop the globally most recent tweet from the heap, and if the user it came from has an earlier tweet still worth considering (within their own most-recent-10 window), push that next tweet into the heap.  
>   
> Bounding the candidates: since at most 10 tweets are ever returned, each user only ever needs to contribute UP TO their most recent 10 tweets as candidates, capping the total candidate pool at (number of followees + 1) times 10.  
>   
> The core idea: a max-heap-based k-way merge over each user's recent-tail tweets, rather than sorting the full combined history.

Tag tweets with a global counter as timestamp. For getNewsFeed, seed a max-heap with the last tweet of each relevant user's list (capped to their most recent 10), pop the top repeatedly (pushing that user's next-earlier tweet if still within range) until 10 tweets are collected or the heap empties.

---

## 9. Optimized Solution

### Dry run: user 1 posts tweet 5, follows user 2, user 2 posts tweet 6

| Step | Result |
|---|---|
| getNewsFeed(1) with only tweet 5 | [5] |
| After following user 2 and their tweet 6 (newer) | [6, 5] |
| After unfollowing user 2 | [5] |

![](../images/design-twitter/1785418260873-5441377.png)

*A max-heap merges just the recent tails of each relevant user's tweet list*

**python**

```python
import heapq

class Twitter:
    def __init__(self):
        self.time = 0
        self.tweets = {}                          # userId -> list of (time, tweetId)
        self.following = {}                       # userId -> set of followeeIds

    def post_tweet(self, user_id, tweet_id):
        self.tweets.setdefault(user_id, []).append((self.time, tweet_id))
        self.time += 1

    def get_news_feed(self, user_id):
        heap = []
        followees = self.following.get(user_id, set()) | {user_id}
        for f in followees:
            lst = self.tweets.get(f, [])
            if lst:
                idx = len(lst) - 1                       # start from each user's MOST RECENT tweet
                t, tid = lst[idx]
                heapq.heappush(heap, (-t, tid, f, idx - 1))
        result = []
        while heap and len(result) < 10:
            neg_t, tid, f, next_idx = heapq.heappop(heap)
            result.append(tid)
            if next_idx >= 0:
                t2, tid2 = self.tweets[f][next_idx]
                heapq.heappush(heap, (-t2, tid2, f, next_idx - 1))
        return result

    def follow(self, follower_id, followee_id):
        self.following.setdefault(follower_id, set()).add(followee_id)

    def unfollow(self, follower_id, followee_id):
        self.following.get(follower_id, set()).discard(followee_id)
```

**java**

```java
import java.util.*;

class Twitter {
    int time = 0;
    Map<Integer, List<int[]>> tweets = new HashMap<>();      // userId -> list of [time, tweetId]
    Map<Integer, Set<Integer>> following = new HashMap<>();

    void postTweet(int userId, int tweetId) {
        tweets.computeIfAbsent(userId, k -> new ArrayList<>()).add(new int[]{time++, tweetId});
    }

    List<Integer> getNewsFeed(int userId) {
        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> b[0] - a[0]);  // max-heap by time
        Set<Integer> followees = new HashSet<>(following.getOrDefault(userId, new HashSet<>()));
        followees.add(userId);
        for (int f : followees) {
            List<int[]> lst = tweets.getOrDefault(f, new ArrayList<>());
            if (!lst.isEmpty()) {
                int idx = lst.size() - 1;                       // start from each user's MOST RECENT tweet
                heap.offer(new int[]{lst.get(idx)[0], lst.get(idx)[1], f, idx - 1});
            }
        }
        List<Integer> result = new ArrayList<>();
        while (!heap.isEmpty() && result.size() < 10) {
            int[] top = heap.poll();
            result.add(top[1]);
            if (top[3] >= 0) {
                int[] nextTweet = tweets.get(top[2]).get(top[3]);
                heap.offer(new int[]{nextTweet[0], nextTweet[1], top[2], top[3] - 1});
            }
        }
        return result;
    }

    void follow(int followerId, int followeeId) {
        following.computeIfAbsent(followerId, k -> new HashSet<>()).add(followeeId);
    }

    void unfollow(int followerId, int followeeId) {
        if (following.containsKey(followerId)) following.get(followerId).remove(followeeId);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Twitter {
public:
    int time_ = 0;
    unordered_map<int, vector<pair<int,int>>> tweets;         // userId -> list of (time, tweetId)
    unordered_map<int, unordered_set<int>> following;

    void postTweet(int userId, int tweetId) {
        tweets[userId].push_back({time_++, tweetId});
    }

    vector<int> getNewsFeed(int userId) {
        priority_queue<tuple<int,int,int,int>> heap;              // (time, tweetId, userId, nextIdx)
        unordered_set<int> followees = following[userId];
        followees.insert(userId);
        for (int f : followees) {
            auto& lst = tweets[f];
            if (!lst.empty()) {
                int idx = lst.size() - 1;                            // most recent tweet first
                heap.push({lst[idx].first, lst[idx].second, f, idx - 1});
            }
        }
        vector<int> result;
        while (!heap.empty() && (int)result.size() < 10) {
            auto [t, tid, f, nextIdx] = heap.top(); heap.pop();
            result.push_back(tid);
            if (nextIdx >= 0) {
                auto& nt = tweets[f][nextIdx];
                heap.push({nt.first, nt.second, f, nextIdx - 1});
            }
        }
        return result;
    }

    void follow(int followerId, int followeeId) { following[followerId].insert(followeeId); }
    void unfollow(int followerId, int followeeId) { following[followerId].erase(followeeId); }
};
```

### Why This Works

Because at most 10 tweets are ever returned, and each user's own tweets are already time-ordered, no tweet BEYOND a user's most recent 10 could ever make the final answer, since that user alone would already contribute 10 more recent candidates first. The max-heap correctly performs a k-way merge: at every step, it extracts the globally most recent tweet remaining among all active candidates, and replaces it with that same user's next most recent tweet (if still relevant), guaranteeing the true top-10 across all users is produced without ever needing to sort a user's full tweet history.

> **Time and Space Complexity**
> 
> **Time:** O((F + 10) log F) per getNewsFeed, F being the number of followees, since the heap holds at most F+1 entries at a time and at most 10 pops/pushes are needed.  
> **Space:** O(F) for the heap, O(total tweets) for the underlying storage.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Gather and sort ALL tweets from self + followees | O(T log T), T potentially huge | O(T) | Correct, but rescans an ever-growing amount of data on every call. |
| Max-heap k-way merge over recent tails | O((F + 10) log F) per call | O(F) | The expected, efficient solution. |

---

## 11. Key Takeaways

Design Twitter is a strong example of the "k-way merge of already-sorted lists" technique, recognizing that bounding the output size (top 10) means only a small, bounded number of candidates per source list ever needs consideration.

### Common Mistakes

- Forgetting to include the user themselves (not just their followees) when building the news feed.
- Not bounding candidates to each user's most recent 10, instead pulling their entire history into the heap unnecessarily.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A user follows nobody and has posted fewer than 10 tweets | getNewsFeed returns just their own tweets, most recent first. |
| unfollow() called on someone never followed | No effect, and later getNewsFeed calls are unaffected by this no-op. |

### Interview Tips

Explicitly stating "since output is capped at 10, each source list only ever needs to contribute its 10 most recent items to a k-way merge" demonstrates the key bounding insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"merge the top k items from several already-sorted sources"**, think: a max-heap-based k-way merge, seeded with each source's most recent (or largest) candidate.

### Interview Follow-up Questions

- How would you support deleting a specific tweet?
- How would you scale getNewsFeed for a user following millions of people?

### Pattern Connections

- Merge k Sorted Lists, the general-purpose version of this exact k-way merge technique.
- Any "combine the top results from many pre-sorted sources" design problem, such as a distributed search result merger.

> **Complexity Summary**
> 
> Gathering and sorting all tweets costs O(T log T) per call, T being unbounded; the max-heap k-way merge over recent tails costs O((F + 10) log F) per call, F being the number of followees, the standard efficient approach.

---

## 12. Final Summary

- **Pattern:** k-way merge via a max-heap, over each relevant user's recent tail of already-sorted tweets.
- **Core Idea:** seed the heap with each user's most recent tweet; repeatedly pop the globally most recent, replacing it with that user's next-most-recent tweet, until 10 are collected.
- **Time:** O(T log T) for the gather-and-sort-everything approach, O((F + 10) log F) for the optimized k-way merge.
- **Space:** O(T) versus O(F).
- **Most Important Observation:** bounding the output to 10 means each source list only ever needs to contribute its 10 most recent candidates.
- **Interview Difficulty:** a well-known system-design-flavored problem combining hash maps with the k-way merge technique.
- **One line memory trick:** max-heap merge of each followee's most recent tweets, capped at 10.

---

# Practice in the code editor

## Problem

Design a simplified version of Twitter where users can post tweets, follow and unfollow other users, and see the 10 most recent tweets in their news feed.

Implement the Twitter class:
- postTweet(userId, tweetId) composes a new tweet with ID tweetId by the user userId. Each call to this function is made with a unique tweetId.
- getNewsFeed(userId) retrieves the 10 most recent tweet IDs in the user's news feed. Each item in the news feed must be posted by users who the user followed or by the user themself. Tweets must be ordered from most recent to least recent. If there are fewer than 10 such tweets, return all of them.
- follow(followerId, followeeId) makes the user with ID followerId start following the user with ID followeeId.
- unfollow(followerId, followeeId) makes the user with ID followerId stop following the user with ID followeeId.

Recency is decided by the order of the postTweet calls: a tweet posted by a later call is more recent. Following someone you already follow, or unfollowing someone you do not follow, changes nothing. A user always sees their own tweets, and following takes effect for all of the followee's tweets, including the ones posted before the follow.

Input format: the first line is q, the number of calls. Each of the next q lines is one call: "postTweet userId tweetId", "getNewsFeed userId", "follow followerId followeeId" or "unfollow followerId followeeId". There is no line for the constructor.

Output format: print one line per call. For postTweet, follow and unfollow print null. For getNewsFeed print the tweet IDs of the feed separated by single spaces, most recent first, or an empty line if the feed is empty.

## Examples

**Example 1**

```
Input:  ["postTweet","getNewsFeed","follow","postTweet","getNewsFeed","unfollow","getNewsFeed"] with [[1,5],[1],[1,2],[2,6],[1],[1,2],[1]]
Output: null
5
null
null
6 5
null
5
```

User 1 posts tweet 5, so their feed is [5]. User 1 follows user 2, and user 2 posts tweet 6. Now user 1's feed holds tweet 6 (newer) and tweet 5, printed as 6 5. After user 1 unfollows user 2, only tweet 5 remains in the feed.

## Constraints

- `1 <= userId, followerId, followeeId <= 500`
- `0 <= tweetId <= 10^4`
- `All the tweets have unique IDs`
- `At most 3 * 10^4 calls will be made to postTweet, getNewsFeed, follow and unfollow`
- `A user cannot follow himself`

## Hints

<details><summary>Hint 1</summary>

Tag each tweet with a global increasing timestamp counter.

</details>

<details><summary>Hint 2</summary>

For getNewsFeed, seed a max-heap with the most recent tweet of self + each followee.

</details>

<details><summary>Hint 3</summary>

Pop the top repeatedly, pushing that user's next-earlier tweet, until 10 are collected.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    cin.ignore();

    // Write your solution here.
    // Print each getNewsFeed result on its own line ("null" for others).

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

        // Write your solution here.
        // Print each getNewsFeed result on its own line ("null" for others).
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Print each getNewsFeed result on its own line ("null" for others).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Print each getNewsFeed result on its own line ("null" for others).

```

## Sample test cases

**Test 1**

Input:

```
7
postTweet 1 5
getNewsFeed 1
follow 1 2
postTweet 2 6
getNewsFeed 1
unfollow 1 2
getNewsFeed 1
```

Expected output:

```
null
5
null
null
6 5
null
5
```

