# Design Real-Time Leaderboard

*High Level Design Interview Practice › Counting & Ranking Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: EA Games, Hotstar, Riot Games · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-real-time-leaderboard

## 1. Problem Statement

Design a real-time leaderboard for a game or contest with millions of players, where scores update continuously as matches finish, and the system needs to answer three specific questions fast at any moment: what is my exact rank right now, who are the current top hundred players, and who is sitting just above and below me. This is a genuinely different problem from the likes counting system covered earlier in this category. Counting likes only ever needed a single aggregate number per post. A leaderboard needs an entire ordered relationship among potentially millions of players at once, since your rank is only meaningful relative to everyone else's score, and that ordering has to update efficiently every time any one score changes.The idea that makes this tractable is using a data structure purpose-built for exactly this job, an ordered structure that supports inserting or updating a score and finding anyone's rank in roughly logarithmic time, rather than anything that requires re-sorting or re-scanning the whole player base on every single update.

---

## 2. Functional Requirements

A player's score should be updatable in real time as they complete matches or earn points. Any player should be able to see their current exact rank. The system should return the current top N players, typically the top hundred, for a global or seasonal display. A player should be able to see a small window of players ranked just above and below them, since seeing your own rank alone is far less motivating than seeing exactly who you are competing against. The system should support many independent leaderboards at once, for example one per game mode, per season, or per region.

---

## 3. Non-Functional Requirements

Five qualities matter most, and getting the balance between the first two right is most of the design.

![Fast rank queries, high write throughput, read availability at scale, durability, and near real-time freshness](../images/design-real-time-leaderboard/1785229482491-158521336.png)

Rank queries have to stay fast no matter how large the player base gets, finding your exact position among a hundred million people cannot mean scanning any meaningful fraction of them. Write throughput matters because score updates arrive continuously and in large volume across an entire active player base. Reads dramatically outnumber writes in practice, since checking the leaderboard happens far more often than any single player's score actually changes, which shapes how this design splits reads and writes across different machines. Durability matters because a crash must never silently erase an already-confirmed score. And freshness only needs to be near real time, a rank that is a few hundred milliseconds behind the absolute latest update is completely fine, a rank that is stale by minutes is not.

---

## 4. Clarifying Questions

- How large can a single leaderboard realistically grow, tens of thousands of players, or hundreds of millions?
- Does the exact rank need to be perfectly precise at every instant, or is a brief lag during a burst of updates acceptable?
- Should the system support multiple separate leaderboards, such as per season or per region, or is there only ever one global leaderboard?
- Is historical rank tracking needed, such as showing a player their rank trend over the past week?
- Should score submissions be checked for plausibility to catch cheating, or is that handled entirely outside this system?

---

## 5. Assumptions & Constraints

A single leaderboard is assumed to comfortably fit in one machine's memory even at very large player counts, a claim worked out with real numbers in section 6, and this design deliberately does not attempt to shard the internal ordered structure of one leaderboard across multiple machines. Instead, the system scales by supporting many independent leaderboards, each with its own dedicated primary and set of read replicas. Reads may lag the absolute latest write by up to a few hundred milliseconds when served from a replica, a trade this design accepts in exchange for spreading heavy read traffic away from the single write path. Basic anti-cheat bounds checking on submitted scores is assumed to be in scope, deeper fraud detection is not.

---

## 6. Capacity Estimation

Say one global leaderboard tracks a hundred million players. Each entry in the ordered structure needs to store a user id, a score, and a handful of internal pointers used for fast ordering, roughly a hundred bytes all in. A hundred million entries at a hundred bytes each comes out to about ten gigabytes, comfortably within the memory of a single large, memory-optimized server, which is exactly the arithmetic behind the assumption in section 5 that one leaderboard does not need internal sharding. Score updates might arrive at fifty thousand per second at peak across the whole player base, each one an operation that takes roughly the logarithm of a hundred million steps, around twenty-seven, to complete, a trivial amount of work for a single machine. Reads, by contrast, could run into millions per minute, since checking the leaderboard is a far more common action than any individual score changing.

![A hundred million players in one leaderboard, about ten gigabytes to hold the whole ordered structure in memory, fifty thousand score updates per second at peak, and millions of reads per minute, far outpacing writes](../images/design-real-time-leaderboard/1785229484067-880196729.png)

---

## 7. High-Level Architecture

Every leaderboard has exactly one primary node holding its live, ordered structure, and every score update for that leaderboard goes to that same primary. The primary asynchronously replicates every change to a set of read replicas, and those replicas, not the primary, serve the overwhelming majority of read traffic, top-N lists, individual rank lookups, and nearby-player queries. A separate anti-cheat check sits ahead of the primary, sanity-checking that a submitted score change is even plausible given the game's own rules before it is allowed to touch the leaderboard at all.

![Score updates pass an anti-cheat check before updating the single primary, which replicates asynchronously to read replicas and persists periodically to durable storage; rank queries are served from replicas and a cached top-N list](../images/design-real-time-leaderboard/1785229485726-955018191.png)

### 7.1 The Ordered Structure Itself

The primary's core data structure is a skip list, the same underlying technique real systems like Redis use for exactly this problem. A skip list keeps multiple layered levels of links over the same sorted data, sparse at the top and dense at the bottom, letting an update or a rank lookup skip over large chunks of the structure instead of walking through it one entry at a time.

![A skip list's sparse top levels let an update or lookup take large jumps toward the right position, dropping to denser lower levels only near the end, landing in roughly log of N steps](../images/design-real-time-leaderboard/1785396013932-997408855.png)

### 7.2 Scaling By Adding Leaderboards, Not By Sharding One

This is the single most important architectural decision in the whole design. A hundred million entries already fits comfortably on one machine, from the arithmetic in section 6, so there is no pressing need to split one leaderboard's ordered structure across multiple machines, which would be genuinely difficult anyway since a rank is only meaningful relative to the entire structure's total order. The real scaling axis is horizontal across leaderboards: a new game mode, a new season, or a new region simply gets its own dedicated primary and replicas, entirely independent of every other leaderboard.

![A hundred million players in one leaderboard fits in one machine's memory with no internal sharding needed; real scaling comes from giving each game, season, or region its own independent primary and replicas](../images/design-real-time-leaderboard/1785229488858-856314057.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Score Update API | Accepts score submissions, runs anti-cheat checks, forwards valid updates | A stateless front door for the write path | Scales with submission volume, far lower than read volume |
| Leaderboard Primary | Holds the single, authoritative, live ordered structure for one leaderboard | A rank is only meaningful relative to one consistent total order | One primary per leaderboard, never sharded internally |
| Read Replicas | Serve rank, top-N, and nearby-player queries without touching the primary | Reads vastly outnumber writes, so they need their own scaling path | Replica count grows with read traffic per leaderboard |
| Rank Query API | Answers my-rank, top-N, and nearby-player requests | A stateless read-path service, separate from the write path entirely | Scales like any ordinary stateless service |
| Durable Store | Periodic snapshots and an append log of every applied score change | The in-memory primary needs a durable backing to survive a crash | Scales with total leaderboard count, not any single leaderboard's write rate |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /leaderboards/:leaderboardId/scores | POST | Submit or update a player's score |
| /leaderboards/:leaderboardId/rank/:userId | GET | Fetch a specific player's current rank |
| /leaderboards/:leaderboardId/top | GET | Fetch the current top N players |
| /leaderboards/:leaderboardId/nearby/:userId | GET | Fetch a small window of players ranked just above and below this one |

The nearby-player endpoint is the one that most clearly needs the ordered structure rather than a plain aggregate, answering it well means finding one player's exact position and then walking a small, bounded number of entries in each direction, an operation a skip list supports naturally and efficiently.

---

## 10. Database Design

![Leaderboard, LeaderboardEntry, and ScoreHistory, with Leaderboard tracking which node currently serves as its primary](../images/design-real-time-leaderboard/1785396014228-330137379.png)

LeaderboardEntry mirrors the live in-memory ordered structure's durable backing, one row per player per leaderboard, while ScoreHistory is an append-only log of every individual change, which is what makes both crash recovery and any future historical-trend feature possible.

---

## 11. Data Modeling Decisions

The live, in-memory skip list is the fast path that every read and write actually touches, while the durable store is a periodically-synced backing that exists purely so a crash never means real data loss. This is deliberately similar in spirit to how a document's operation log backs its live in-memory state elsewhere in this project, applied here to an ordered ranking structure instead of a text document's content.

---

## 12. High-Level Data Flow

### 12.1 Score Update Flow

![A submitted score passes an anti-cheat check, updates the primary in roughly logarithmic time, and is asynchronously replicated outward](../images/design-real-time-leaderboard/1785229492689-824052325.png)

### 12.2 Nearby Rank Query Flow

![Finding a player's rank and the players around them is a single logarithmic-time lookup on a replica, followed by walking a small, bounded number of neighboring entries](../images/design-real-time-leaderboard/1785229494322-632791113.png)

---

## 13. Detailed Workflows

The happy path is exactly the score update flow above, fast in every normal case because the underlying structure is built for exactly this operation. The workflow worth walking through separately is a player's score changing enough to jump past a large number of other players at once, say from rank fifty thousand into the top hundred after a strong match. The skip list handles this the same way it handles any other update, removing the entry from its old position and reinserting it at the new one, still in roughly logarithmic time regardless of how far the position moved, which is exactly what distinguishes this from a naive approach that would need to shift every entry in between.

---

## 14. Caching Strategy

![A request for the top 100 is served from a recently cached copy whenever one exists, recomputed from the live leaderboard only when the cache has expired](../images/design-real-time-leaderboard/1785229496187-347248694.png)

The top-N list specifically is worth caching even on top of read replicas, since it is requested constantly and changes relatively rarely in its exact top entries compared to the sheer volume of players below the very top.

---

## 15. Message Queues & Async Processing

![The primary streams every change through a replication log to its read replicas, and separately triggers periodic snapshots to durable storage](../images/design-real-time-leaderboard/1785229497674-316001018.png)

Replication and durable snapshotting both happen off the critical path of a score update, a player submitting a new score gets acknowledged the moment the primary's in-memory structure is updated, without waiting on either replicas or durable storage to catch up first.

---

## 16. Load Balancing Strategy

![Every score update for a leaderboard always goes to that leaderboard's single primary; every rank or top-list query is routed to any healthy read replica](../images/design-real-time-leaderboard/1785229499109-293315323.png)

This is a clean write-read split rather than a single pool of interchangeable instances, since only the primary is allowed to be authoritative for a leaderboard's exact current order, while any replica is equally good for a read that can tolerate being a moment behind.

---

## 17. Scaling Strategy

![Read load approaching a leaderboard's current replica capacity triggers adding another replica for that specific leaderboard](../images/design-real-time-leaderboard/1785396014228-851937861.png)

Because reads so heavily outnumber writes, per section 6, the replica count is the dial that actually needs turning most often, while the primary itself rarely needs any scaling response at all given how comfortably it fits the numbers worked out earlier.

---

## 18. Database Scaling

Durable storage is partitioned by leaderboard id, matching the same independent-leaderboards philosophy used everywhere else in this design, so one exceptionally large leaderboard's durable footprint never crowds out storage capacity that another, smaller leaderboard needs.

---

## 19. Consistency & Availability

![Reading directly from the primary always reflects the exact current order; reading from a replica may lag by up to a few hundred milliseconds](../images/design-real-time-leaderboard/1785229502146-50552535.png)

This is a deliberate, explicit split: the primary is the single strongly consistent source of truth for a leaderboard's order at any instant, while replicas trade a small amount of staleness for the ability to absorb the vast majority of read traffic without ever touching that single primary.

---

## 20. Reliability & Fault Tolerance

![When a leaderboard's primary crashes, its most caught-up replica is promoted to become the new primary, and score updates resume against it](../images/design-real-time-leaderboard/1785229503845-783112871.png)

Keeping replicas nearly caught up at all times is exactly what makes this failover fast and low-loss, the promoted replica already holds almost the entire ordered structure, needing only to catch up on whatever small amount of replication lag existed at the moment of the crash.

---

## 21. Security Considerations

![A plausible score change, consistent with what the game's own rules allow, is accepted; an implausibly large or fast change is rejected and flagged for review](../images/design-real-time-leaderboard/1785396014487-967877683.png)

Leaderboards specifically attract a particular kind of abuse that a like counter does not: players directly manipulating their own submitted score to cheat their way up the rankings, which is exactly why a bounds check against what is mechanically possible in the game sits ahead of the leaderboard itself, rather than trusting every submitted score at face value.

---

## 22. Monitoring & Observability

Replica lag is the single most important metric here, since it directly measures how stale a read might be at any given moment, and a lag that starts growing is the earliest sign a leaderboard's replicas need to scale up. Primary memory usage deserves its own dedicated watch too, since the entire leaderboard lives in one node's memory, and running low there is a fundamentally different kind of emergency than running low on disk elsewhere in a typical system.

---

## 23. Bottlenecks & Single Points of Failure

![A single unusually massive leaderboard's write volume overwhelming its one primary, replica lag growing large enough that a fresh score is invisible to others for too long, and slow snapshot generation dragging out failover recovery time](../images/design-real-time-leaderboard/1785229506968-565211540.png)

The first of these is the honest limit of this design: if one specific leaderboard genuinely needed far more write throughput than a single primary can sustain, sharding within that one leaderboard would become unavoidable, and the trade-off discussion in section 24 is exactly where that harder alternative gets weighed against the simpler default used here.

---

## 24. Trade-Offs

| Approach | Rank query cost | Update cost | Where it breaks down |
|---|---|---|---|
| Naive full re-sort on every update | Fast once sorted | Extremely expensive, re-sorting a hundred million entries on every single score change | Any meaningful write volume at all |
| Skip list, single primary per leaderboard | Roughly logarithmic | Roughly logarithmic | One extraordinarily hot leaderboard exceeding a single machine's write capacity |
| Approximate, bucketed percentile tiers | Very fast, but only approximate | Very cheap | Any feature that genuinely needs someone's exact rank, not just their rough percentile |

> The skip-list, single-primary approach is the right default because it gives genuinely fast, exact answers to both reads and writes at the scale this system actually needs, reserving the harder, approximate-tier approach for the rare case of one leaderboard that is truly too large or too hot for a single machine to serve exactly.

---

## 25. Cost Optimization

Because reads dominate writes so heavily, adding read replicas rather than over-provisioning the primary is the more cost-effective lever to pull as traffic grows, since replicas are comparatively cheap and horizontally scalable while the primary is a single, larger, more carefully provisioned machine. Caching the top-N list aggressively also saves real replica load, since a huge fraction of all read traffic is asking for essentially the same small slice of data.

---

## 26. Edge Cases

- Two players end up with the exact same score, requiring a deterministic tie-breaking rule, such as whoever reached that score first, so their relative order never flickers between requests.
- A player's score decreases, which must correctly move them down in rank, not just leave them wherever an insert-only structure would have placed them.
- A new season resets a leaderboard entirely, which should provision a fresh, empty ordered structure rather than attempting to somehow reset a live, populated one in place.
- A player at rank one, or at the very last rank, requests nearby players, and the response correctly returns however many neighbors actually exist on the one available side rather than erroring.

---

## 27. Production Considerations

Promoting a replica to primary during a planned maintenance window should be a deliberate, monitored operation, confirming the chosen replica is fully caught up before cutting writes over to it, rather than an automatic failover triggered purely by a health check timing out. Load testing needs to specifically simulate the read-heavy, write-light traffic shape from section 6, since a test that treats reads and writes as equally weighted would badly misrepresent this system's real bottlenecks.

---

## 28. Future Improvements

Historical rank tracking, showing a player how their rank has trended over the past week or month, is a natural extension once ScoreHistory already exists as an append-only log. For the rare leaderboard that genuinely outgrows a single primary, a range-partitioned approach, splitting the ordered structure by score range across multiple machines with periodic rebalancing as the distribution shifts, is the natural next step, at the cost of meaningfully more coordination complexity than this design's default.

---

## 29. Follow-Up Questions

- How would you shard a single leaderboard across multiple machines if it genuinely outgrew one machine's memory or write capacity?
- How would you detect a coordinated group of players gaming the leaderboard together, beyond a simple per-submission bounds check?
- How would this design change if the product needed exact historical rank at any past point in time, not just the current moment?

---

## 30. Final Architecture Diagram

![The complete system: anti-cheat-checked score updates hit a single primary per leaderboard, which replicates to read replicas and durable storage, while rank and top-list queries are served from replicas and a cached top-N list, all watched by monitoring](../images/design-real-time-leaderboard/1785229508574-614971322.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable skip-list-based ranked structure, exactly as you would actually copy, compile and run it, demonstrating score updates, rank changes, and a tie between two equal scores broken deterministically.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SkipListLeaderboard leaderboard = new SkipListLeaderboard(); // a fresh, empty leaderboard

        leaderboard.updateScore("Alice", 100); // Alice joins with 100
        leaderboard.updateScore("Bob", 85);       // Bob joins with 85
        leaderboard.updateScore("Carol", 95);       // Carol joins with 95

        System.out.println("Alice's rank: " + leaderboard.getRank("Alice")); // expect 1, highest score
        System.out.println("Carol's rank: " + leaderboard.getRank("Carol")); // expect 2
        System.out.println("Bob's rank: " + leaderboard.getRank("Bob"));       // expect 3, lowest score

        leaderboard.updateScore("Bob", 105); // Bob has a great match and takes the lead
        System.out.println("After Bob's update to 105:");
        System.out.println("Bob's rank: " + leaderboard.getRank("Bob"));       // expect 1, now the highest
        System.out.println("Alice's rank: " + leaderboard.getRank("Alice")); // expect 2, pushed down one
        System.out.println("Carol's rank: " + leaderboard.getRank("Carol")); // expect 3, pushed down one

        leaderboard.updateScore("Dave", 95); // Dave ties Carol's score of 95 exactly
        System.out.println("After Dave ties Carol's score of 95:");
        System.out.println("Carol's rank: " + leaderboard.getRank("Carol")); // expect 3, alphabetically before Dave
        System.out.println("Dave's rank: " + leaderboard.getRank("Dave"));       // expect 4, tie broken alphabetically
        System.out.println("Tie correctly broken with Carol ahead of Dave: " + (leaderboard.getRank("Carol") < leaderboard.getRank("Dave")));
    }
}

// A single node in the skip list, holding one player's score and a set of
// forward pointers at various levels used to skip ahead quickly.
class SkipListNode {
    String userId;             // whose entry this is
    long score;                   // this player's current score
    SkipListNode[] forward;          // one forward pointer per level this node participates in

    SkipListNode(String userId, long score, int level) {
        this.userId = userId;               // store the player id
        this.score = score;                   // store the score
        this.forward = new SkipListNode[level]; // allocate forward pointers for this node's level
    }
}

// An ordered leaderboard structure supporting update and rank lookup in
// roughly logarithmic time, the same underlying idea Redis uses for its
// sorted sets.
class SkipListLeaderboard {
    private static final int MAX_LEVEL = 16;                                              // ceiling on how tall the skip list can grow
    private final SkipListNode head = new SkipListNode("", Long.MIN_VALUE, MAX_LEVEL);        // sentinel node before every real entry
    private final Map<String, Long> currentScoreByUser = new HashMap<>();                       // userId -> their latest known score
    private final Random random = new Random();                                                    // used only to pick each new node's level
    private int level = 1;                                                                            // how many levels are currently in use

    // Updates a player's score, removing any previous entry first so a
    // player's position always reflects only their latest score.
    public void updateScore(String userId, long newScore) {
        Long previousScore = currentScoreByUser.get(userId); // this player's prior score, if any
        if (previousScore != null) {
            remove(userId, previousScore); // remove the stale entry first
        }
        insert(userId, newScore);                    // insert at the position matching the new score
        currentScoreByUser.put(userId, newScore);       // remember this as their current score
    }

    // Returns this player's rank, where rank 1 is the highest score,
    // by counting how many nodes at the bottom level precede them.
    public int getRank(String userId) {
        Long score = currentScoreByUser.get(userId); // this player's current score
        if (score == null) return -1;                   // not on the leaderboard at all
        SkipListNode current = head;                        // start scanning from the sentinel
        int rank = 0;                                          // nodes counted so far
        for (int i = level-1; i >= 0; i--) {
            while (current.forward[i] != null && isHigherPriority(current.forward[i], score, userId)) {
                current = current.forward[i]; // advance past this higher-ranked node
                rank++;                          // count it
            }
        }
        return rank+1; // this player's own position is one past everyone who outranks them
    }

    private boolean isHigherPriority(SkipListNode node, long targetScore, String targetUserId) {
        // Higher score wins; a tie is broken by whichever user id sorts first,
        // giving a stable, deterministic order for equal scores.
        if (node.score != targetScore) return node.score > targetScore; // strictly higher score wins outright
        return node.userId.compareTo(targetUserId) < 0;                    // equal scores, alphabetically first user id wins
    }

    private void insert(String userId, long score) {
        SkipListNode[] update = new SkipListNode[MAX_LEVEL]; // last node before the insertion point, per level
        SkipListNode current = head;                            // start scanning from the sentinel
        for (int i = level-1; i >= 0; i--) {
            while (current.forward[i] != null && isHigherPriority(current.forward[i], score, userId)) {
                current = current.forward[i]; // keep advancing while the next node outranks the new entry
            }
            update[i] = current; // remember where this level's insertion point is
        }
        int newLevel = randomLevel();     // how tall this new node will be
        if (newLevel > level) {              // the skip list needs to grow taller
            for (int i = level; i < newLevel; i++) update[i] = head; // new top levels start right after the sentinel
            level = newLevel;                                          // record the new overall height
        }
        SkipListNode newNode = new SkipListNode(userId, score, newLevel); // the node being inserted
        for (int i = 0; i < newLevel; i++) {
            newNode.forward[i] = update[i].forward[i]; // splice in after each level's insertion point
            update[i].forward[i] = newNode;
        }
    }

    private void remove(String userId, long score) {
        SkipListNode[] update = new SkipListNode[MAX_LEVEL]; // last node before the target, per level
        SkipListNode current = head;                            // start scanning from the sentinel
        for (int i = level-1; i >= 0; i--) {
            while (current.forward[i] != null && !(current.forward[i].userId.equals(userId) && current.forward[i].score == score)
                    && isHigherPriority(current.forward[i], score, userId)) {
                current = current.forward[i]; // keep advancing until just before the target node
            }
            update[i] = current; // remember where this level's removal point is
        }
        SkipListNode target = update[0].forward[0]; // the node that should be the one to remove
        if (target != null && target.userId.equals(userId)) {
            for (int i = 0; i < level; i++) {
                if (update[i].forward[i] != target) break; // this level doesn't reference the target, stop
                update[i].forward[i] = target.forward[i];     // unlink the target at this level
            }
        }
    }

    private int randomLevel() {
        int newLevel = 1;                                                    // every node exists at least at level 1
        while (random.nextDouble() < 0.5 && newLevel < MAX_LEVEL) newLevel++;    // coin flip decides whether to grow taller
        return newLevel; // this new node's height
    }
}
```

**cpp**

```cpp
#include <climits>
#include <iostream>
#include <map>
#include <random>
#include <string>
#include <vector>

// A single node in the skip list, holding one player's score and a set of
// forward pointers at various levels used to skip ahead quickly.
struct SkipListNode {
    std::string userId;               // whose entry this is
    long long score;                     // this player's current score
    std::vector<SkipListNode*> forward;     // one forward pointer per level this node participates in

    SkipListNode(std::string userId, long long score, int level)
        : userId(std::move(userId)), score(score), forward(level, nullptr) {}
};

// An ordered leaderboard structure supporting update and rank lookup in
// roughly logarithmic time, the same underlying idea Redis uses for its
// sorted sets.
class SkipListLeaderboard {
public:
    SkipListLeaderboard()
        : head_(new SkipListNode("", LLONG_MIN, MAX_LEVEL)), rng_(std::random_device{}()), dist_(0.0, 1.0) {}

    // Updates a player's score, removing any previous entry first so a
    // player's position always reflects only their latest score.
    void updateScore(const std::string& userId, long long newScore) {
        auto it = currentScoreByUser_.find(userId);   // this player's prior score, if any
        if (it != currentScoreByUser_.end()) {
            remove(userId, it->second);   // remove the stale entry first
        }
        insert(userId, newScore);                    // insert at the position matching the new score
        currentScoreByUser_[userId] = newScore;         // remember this as their current score
    }

    // Returns this player's rank, where rank 1 is the highest score,
    // by counting how many nodes at the bottom level precede them.
    int getRank(const std::string& userId) {
        auto it = currentScoreByUser_.find(userId);   // this player's current score
        if (it == currentScoreByUser_.end()) return -1;   // not on the leaderboard at all
        long long score = it->second;
        SkipListNode* current = head_;                       // start scanning from the sentinel
        int rank = 0;                                            // nodes counted so far
        for (int i = level_ - 1; i >= 0; i--) {
            while (current->forward[i] != nullptr && isHigherPriority(current->forward[i], score, userId)) {
                current = current->forward[i];   // advance past this higher-ranked node
                rank++;                             // count it
            }
        }
        return rank + 1;   // this player's own position is one past everyone who outranks them
    }

private:
    static const int MAX_LEVEL = 16;   // ceiling on how tall the skip list can grow

    // Higher score wins; a tie is broken by whichever user id sorts first,
    // giving a stable, deterministic order for equal scores.
    bool isHigherPriority(SkipListNode* node, long long targetScore, const std::string& targetUserId) {
        if (node->score != targetScore) return node->score > targetScore;   // strictly higher score wins outright
        return node->userId < targetUserId;                                   // equal scores, alphabetically first user id wins
    }

    void insert(const std::string& userId, long long score) {
        std::vector<SkipListNode*> update(MAX_LEVEL, nullptr);   // last node before the insertion point, per level
        SkipListNode* current = head_;                              // start scanning from the sentinel
        for (int i = level_ - 1; i >= 0; i--) {
            while (current->forward[i] != nullptr && isHigherPriority(current->forward[i], score, userId)) {
                current = current->forward[i];   // keep advancing while the next node outranks the new entry
            }
            update[i] = current;   // remember where this level's insertion point is
        }
        int newLevel = randomLevel();   // how tall this new node will be
        if (newLevel > level_) {           // the skip list needs to grow taller
            for (int i = level_; i < newLevel; i++) update[i] = head_;   // new top levels start right after the sentinel
            level_ = newLevel;                                             // record the new overall height
        }
        SkipListNode* newNode = new SkipListNode(userId, score, newLevel);   // the node being inserted
        for (int i = 0; i < newLevel; i++) {
            newNode->forward[i] = update[i]->forward[i];   // splice in after each level's insertion point
            update[i]->forward[i] = newNode;
        }
    }

    void remove(const std::string& userId, long long score) {
        std::vector<SkipListNode*> update(MAX_LEVEL, nullptr);   // last node before the target, per level
        SkipListNode* current = head_;                              // start scanning from the sentinel
        for (int i = level_ - 1; i >= 0; i--) {
            while (current->forward[i] != nullptr
                   && !(current->forward[i]->userId == userId && current->forward[i]->score == score)
                   && isHigherPriority(current->forward[i], score, userId)) {
                current = current->forward[i];   // keep advancing until just before the target node
            }
            update[i] = current;   // remember where this level's removal point is
        }
        SkipListNode* target = update[0]->forward[0];   // the node that should be the one to remove
        if (target != nullptr && target->userId == userId) {
            for (int i = 0; i < level_; i++) {
                if (update[i]->forward[i] != target) break;   // this level doesn't reference the target, stop
                update[i]->forward[i] = target->forward[i];      // unlink the target at this level
            }
        }
    }

    int randomLevel() {
        int newLevel = 1;                                                 // every node exists at least at level 1
        while (dist_(rng_) < 0.5 && newLevel < MAX_LEVEL) newLevel++;         // coin flip decides whether to grow taller
        return newLevel;   // this new node's height
    }

    SkipListNode* head_;                                   // sentinel node before every real entry
    std::map<std::string, long long> currentScoreByUser_;     // userId -> their latest known score
    std::mt19937 rng_;                                            // used only to pick each new node's level
    std::uniform_real_distribution<double> dist_;
    int level_ = 1;                                                  // how many levels are currently in use
};

int main() {
    std::cout << std::boolalpha;
    SkipListLeaderboard leaderboard;   // a fresh, empty leaderboard

    leaderboard.updateScore("Alice", 100);   // Alice joins with 100
    leaderboard.updateScore("Bob", 85);         // Bob joins with 85
    leaderboard.updateScore("Carol", 95);         // Carol joins with 95

    std::cout << "Alice's rank: " << leaderboard.getRank("Alice") << "\n";   // expect 1, highest score
    std::cout << "Carol's rank: " << leaderboard.getRank("Carol") << "\n";   // expect 2
    std::cout << "Bob's rank: " << leaderboard.getRank("Bob") << "\n";          // expect 3, lowest score

    leaderboard.updateScore("Bob", 105);   // Bob has a great match and takes the lead
    std::cout << "After Bob's update to 105:\n";
    std::cout << "Bob's rank: " << leaderboard.getRank("Bob") << "\n";          // expect 1, now the highest
    std::cout << "Alice's rank: " << leaderboard.getRank("Alice") << "\n";   // expect 2, pushed down one
    std::cout << "Carol's rank: " << leaderboard.getRank("Carol") << "\n";   // expect 3, pushed down one

    leaderboard.updateScore("Dave", 95);   // Dave ties Carol's score of 95 exactly
    std::cout << "After Dave ties Carol's score of 95:\n";
    std::cout << "Carol's rank: " << leaderboard.getRank("Carol") << "\n";   // expect 3, alphabetically before Dave
    std::cout << "Dave's rank: " << leaderboard.getRank("Dave") << "\n";        // expect 4, tie broken alphabetically
    std::cout << "Tie correctly broken with Carol ahead of Dave: "
              << (leaderboard.getRank("Carol") < leaderboard.getRank("Dave")) << "\n";
    return 0;
}

```

**python**

```python
import random
from typing import Dict, List, Optional


# A single node in the skip list, holding one player's score and a set of
# forward pointers at various levels used to skip ahead quickly.
class SkipListNode:
    def __init__(self, user_id: str, score: int, level: int):
        self.user_id = user_id             # whose entry this is
        self.score = score                    # this player's current score
        self.forward: List[Optional["SkipListNode"]] = [None] * level   # one forward pointer per level this node participates in


# An ordered leaderboard structure supporting update and rank lookup in
# roughly logarithmic time, the same underlying idea Redis uses for its
# sorted sets.
class SkipListLeaderboard:
    MAX_LEVEL = 16   # ceiling on how tall the skip list can grow

    def __init__(self):
        self._head = SkipListNode("", -(2 ** 63), SkipListLeaderboard.MAX_LEVEL)   # sentinel node before every real entry
        self._current_score_by_user: Dict[str, int] = {}                             # userId -> their latest known score
        self._level = 1                                                                 # how many levels are currently in use

    # Updates a player's score, removing any previous entry first so a
    # player's position always reflects only their latest score.
    def update_score(self, user_id: str, new_score: int) -> None:
        previous_score = self._current_score_by_user.get(user_id)   # this player's prior score, if any
        if previous_score is not None:
            self._remove(user_id, previous_score)   # remove the stale entry first
        self._insert(user_id, new_score)                # insert at the position matching the new score
        self._current_score_by_user[user_id] = new_score   # remember this as their current score

    # Returns this player's rank, where rank 1 is the highest score,
    # by counting how many nodes at the bottom level precede them.
    def get_rank(self, user_id: str) -> int:
        score = self._current_score_by_user.get(user_id)   # this player's current score
        if score is None:
            return -1   # not on the leaderboard at all
        current = self._head                                   # start scanning from the sentinel
        rank = 0                                                   # nodes counted so far
        for i in range(self._level - 1, -1, -1):
            while current.forward[i] is not None and self._is_higher_priority(current.forward[i], score, user_id):
                current = current.forward[i]   # advance past this higher-ranked node
                rank += 1                          # count it
        return rank + 1   # this player's own position is one past everyone who outranks them

    def _is_higher_priority(self, node: SkipListNode, target_score: int, target_user_id: str) -> bool:
        # Higher score wins; a tie is broken by whichever user id sorts first,
        # giving a stable, deterministic order for equal scores.
        if node.score != target_score:
            return node.score > target_score   # strictly higher score wins outright
        return node.user_id < target_user_id      # equal scores, alphabetically first user id wins

    def _insert(self, user_id: str, score: int) -> None:
        update: List[Optional[SkipListNode]] = [None] * SkipListLeaderboard.MAX_LEVEL   # last node before the insertion point, per level
        current = self._head                                                               # start scanning from the sentinel
        for i in range(self._level - 1, -1, -1):
            while current.forward[i] is not None and self._is_higher_priority(current.forward[i], score, user_id):
                current = current.forward[i]   # keep advancing while the next node outranks the new entry
            update[i] = current   # remember where this level's insertion point is
        new_level = self._random_level()   # how tall this new node will be
        if new_level > self._level:            # the skip list needs to grow taller
            for i in range(self._level, new_level):
                update[i] = self._head   # new top levels start right after the sentinel
            self._level = new_level         # record the new overall height
        new_node = SkipListNode(user_id, score, new_level)   # the node being inserted
        for i in range(new_level):
            new_node.forward[i] = update[i].forward[i]   # splice in after each level's insertion point
            update[i].forward[i] = new_node

    def _remove(self, user_id: str, score: int) -> None:
        update: List[Optional[SkipListNode]] = [None] * SkipListLeaderboard.MAX_LEVEL   # last node before the target, per level
        current = self._head                                                               # start scanning from the sentinel
        for i in range(self._level - 1, -1, -1):
            while (current.forward[i] is not None
                   and not (current.forward[i].user_id == user_id and current.forward[i].score == score)
                   and self._is_higher_priority(current.forward[i], score, user_id)):
                current = current.forward[i]   # keep advancing until just before the target node
            update[i] = current   # remember where this level's removal point is
        target = update[0].forward[0]   # the node that should be the one to remove
        if target is not None and target.user_id == user_id:
            for i in range(self._level):
                if update[i].forward[i] is not target:
                    break   # this level doesn't reference the target, stop
                update[i].forward[i] = target.forward[i]   # unlink the target at this level

    def _random_level(self) -> int:
        new_level = 1                                                                   # every node exists at least at level 1
        while random.random() < 0.5 and new_level < SkipListLeaderboard.MAX_LEVEL:          # coin flip decides whether to grow taller
            new_level += 1
        return new_level   # this new node's height


if __name__ == "__main__":
    leaderboard = SkipListLeaderboard()   # a fresh, empty leaderboard

    leaderboard.update_score("Alice", 100)   # Alice joins with 100
    leaderboard.update_score("Bob", 85)         # Bob joins with 85
    leaderboard.update_score("Carol", 95)         # Carol joins with 95

    print(f"Alice's rank: {leaderboard.get_rank('Alice')}")   # expect 1, highest score
    print(f"Carol's rank: {leaderboard.get_rank('Carol')}")   # expect 2
    print(f"Bob's rank: {leaderboard.get_rank('Bob')}")         # expect 3, lowest score

    leaderboard.update_score("Bob", 105)   # Bob has a great match and takes the lead
    print("After Bob's update to 105:")
    print(f"Bob's rank: {leaderboard.get_rank('Bob')}")         # expect 1, now the highest
    print(f"Alice's rank: {leaderboard.get_rank('Alice')}")   # expect 2, pushed down one
    print(f"Carol's rank: {leaderboard.get_rank('Carol')}")   # expect 3, pushed down one

    leaderboard.update_score("Dave", 95)   # Dave ties Carol's score of 95 exactly
    print("After Dave ties Carol's score of 95:")
    print(f"Carol's rank: {leaderboard.get_rank('Carol')}")   # expect 3, alphabetically before Dave
    print(f"Dave's rank: {leaderboard.get_rank('Dave')}")         # expect 4, tie broken alphabetically
    tie_ok = leaderboard.get_rank("Carol") < leaderboard.get_rank("Dave")
    print(f"Tie correctly broken with Carol ahead of Dave: {str(tie_ok).lower()}")

```

```java
import java.util.*;

// A single node in the skip list, holding one player's score and a set of
// forward pointers at various levels used to skip ahead quickly.
class SkipListNode {
    String userId;             // whose entry this is
    long score;                   // this player's current score
    SkipListNode[] forward;          // one forward pointer per level this node participates in

    SkipListNode(String userId, long score, int level) {
        this.userId = userId;               // store the player id
        this.score = score;                   // store the score
        this.forward = new SkipListNode[level]; // allocate forward pointers for this node's level
    }
}

// An ordered leaderboard structure supporting update and rank lookup in
// roughly logarithmic time, the same underlying idea Redis uses for its
// sorted sets.
class SkipListLeaderboard {
    private static final int MAX_LEVEL = 16;                                              // ceiling on how tall the skip list can grow
    private final SkipListNode head = new SkipListNode("", Long.MIN_VALUE, MAX_LEVEL);        // sentinel node before every real entry
    private final Map<String, Long> currentScoreByUser = new HashMap<>();                       // userId -> their latest known score
    private final Random random = new Random();                                                    // used only to pick each new node's level
    private int level = 1;                                                                            // how many levels are currently in use

    // Updates a player's score, removing any previous entry first so a
    // player's position always reflects only their latest score.
    public void updateScore(String userId, long newScore) {
        Long previousScore = currentScoreByUser.get(userId); // this player's prior score, if any
        if (previousScore != null) {
            remove(userId, previousScore); // remove the stale entry first
        }
        insert(userId, newScore);                    // insert at the position matching the new score
        currentScoreByUser.put(userId, newScore);       // remember this as their current score
    }

    // Returns this player's rank, where rank 1 is the highest score,
    // by counting how many nodes at the bottom level precede them.
    public int getRank(String userId) {
        Long score = currentScoreByUser.get(userId); // this player's current score
        if (score == null) return -1;                   // not on the leaderboard at all
        SkipListNode current = head;                        // start scanning from the sentinel
        int rank = 0;                                          // nodes counted so far
        for (int i = level-1; i >= 0; i--) {
            while (current.forward[i] != null && isHigherPriority(current.forward[i], score, userId)) {
                current = current.forward[i]; // advance past this higher-ranked node
                rank++;                          // count it
            }
        }
        return rank+1; // this player's own position is one past everyone who outranks them
    }

    private boolean isHigherPriority(SkipListNode node, long targetScore, String targetUserId) {
        // Higher score wins; a tie is broken by whichever user id sorts first,
        // giving a stable, deterministic order for equal scores.
        if (node.score != targetScore) return node.score > targetScore; // strictly higher score wins outright
        return node.userId.compareTo(targetUserId) < 0;                    // equal scores, alphabetically first user id wins
    }

    private void insert(String userId, long score) {
        SkipListNode[] update = new SkipListNode[MAX_LEVEL]; // last node before the insertion point, per level
        SkipListNode current = head;                            // start scanning from the sentinel
        for (int i = level-1; i >= 0; i--) {
            while (current.forward[i] != null && isHigherPriority(current.forward[i], score, userId)) {
                current = current.forward[i]; // keep advancing while the next node outranks the new entry
            }
            update[i] = current; // remember where this level's insertion point is
        }
        int newLevel = randomLevel();     // how tall this new node will be
        if (newLevel > level) {              // the skip list needs to grow taller
            for (int i = level; i < newLevel; i++) update[i] = head; // new top levels start right after the sentinel
            level = newLevel;                                          // record the new overall height
        }
        SkipListNode newNode = new SkipListNode(userId, score, newLevel); // the node being inserted
        for (int i = 0; i < newLevel; i++) {
            newNode.forward[i] = update[i].forward[i]; // splice in after each level's insertion point
            update[i].forward[i] = newNode;
        }
    }

    private void remove(String userId, long score) {
        SkipListNode[] update = new SkipListNode[MAX_LEVEL]; // last node before the target, per level
        SkipListNode current = head;                            // start scanning from the sentinel
        for (int i = level-1; i >= 0; i--) {
            while (current.forward[i] != null && !(current.forward[i].userId.equals(userId) && current.forward[i].score == score)
                    && isHigherPriority(current.forward[i], score, userId)) {
                current = current.forward[i]; // keep advancing until just before the target node
            }
            update[i] = current; // remember where this level's removal point is
        }
        SkipListNode target = update[0].forward[0]; // the node that should be the one to remove
        if (target != null && target.userId.equals(userId)) {
            for (int i = 0; i < level; i++) {
                if (update[i].forward[i] != target) break; // this level doesn't reference the target, stop
                update[i].forward[i] = target.forward[i];     // unlink the target at this level
            }
        }
    }

    private int randomLevel() {
        int newLevel = 1;                                                    // every node exists at least at level 1
        while (random.nextDouble() < 0.5 && newLevel < MAX_LEVEL) newLevel++;    // coin flip decides whether to grow taller
        return newLevel; // this new node's height
    }
}

public class Main {
    public static void main(String[] args) {
        SkipListLeaderboard leaderboard = new SkipListLeaderboard(); // a fresh, empty leaderboard

        leaderboard.updateScore("Alice", 100); // Alice joins with 100
        leaderboard.updateScore("Bob", 85);       // Bob joins with 85
        leaderboard.updateScore("Carol", 95);       // Carol joins with 95

        System.out.println("Alice's rank: " + leaderboard.getRank("Alice")); // expect 1, highest score
        System.out.println("Carol's rank: " + leaderboard.getRank("Carol")); // expect 2
        System.out.println("Bob's rank: " + leaderboard.getRank("Bob"));       // expect 3, lowest score

        leaderboard.updateScore("Bob", 105); // Bob has a great match and takes the lead
        System.out.println("After Bob's update to 105:");
        System.out.println("Bob's rank: " + leaderboard.getRank("Bob"));       // expect 1, now the highest
        System.out.println("Alice's rank: " + leaderboard.getRank("Alice")); // expect 2, pushed down one
        System.out.println("Carol's rank: " + leaderboard.getRank("Carol")); // expect 3, pushed down one

        leaderboard.updateScore("Dave", 95); // Dave ties Carol's score of 95 exactly
        System.out.println("After Dave ties Carol's score of 95:");
        System.out.println("Carol's rank: " + leaderboard.getRank("Carol")); // expect 3, alphabetically before Dave
        System.out.println("Dave's rank: " + leaderboard.getRank("Dave"));       // expect 4, tie broken alphabetically
        System.out.println("Tie correctly broken with Carol ahead of Dave: " + (leaderboard.getRank("Carol") < leaderboard.getRank("Dave")));
    }
}
```

---

## Deliverables Recap

- Architecture: one skip-list-backed primary per leaderboard, replicated asynchronously for read scaling, with scaling handled by adding independent leaderboards rather than sharding one.
- Capacity: a hundred million players in one leaderboard fitting in about ten gigabytes of memory, fifty thousand score updates per second at peak, and read traffic far exceeding write traffic.
- The core data structure: a skip list, giving roughly logarithmic time updates and rank lookups, walked through with a real, working implementation.
- Database: a durable snapshot and append log backing the live in-memory structure, mirroring the same event-sourced idea used elsewhere in this project.
- End-to-end workflows: score submission and nearby-rank lookup, both traced as sequence diagrams.
- Trade-offs: exact skip-list ranking versus a naive full re-sort versus an approximate bucketed-percentile approach, compared directly on rank cost, update cost, and where each breaks down.
- Production considerations: deliberate, monitored primary promotion during planned maintenance, and load testing that specifically respects this system's heavily read-skewed traffic shape.
