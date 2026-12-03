# Real-Time Leaderboards

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/real-time-leaderboards

A live quiz app in Kota runs evening contests for students preparing for engineering and medical exams. About 2 lakh students join each contest. After every question the app shows the top 100 and each student's own rank.

The first version stored scores in a SQL table. After each question it ran a query that sorted all 2 lakh rows to find the top 100 and then counted how many students scored higher than each user to find their rank. With 2 lakh students refreshing at once the database sat at full CPU. Rank screens took eight seconds to load and sometimes showed wrong positions because scores changed during the query.

The team moved the live leaderboard to a **Redis sorted set**. Each answer adds points with one command. Fetching the top 100 and any student's rank each take about a millisecond. The database still stores final results but no longer serves live rank queries. Rank screens now load in under 100 ms even at the busiest moment.

![A quiz answer is submitted to the score service which adds points to a Redis sorted set for contest 12 with ZINCRBY and writes a score event to an event log then the top 100 are read with ZREVRANGE and cached for 1 second and each student's rank is read with ZREVRANK such as 4,812 of 2 lakh while the event log feeds final results into the database](../images/real-time-leaderboards/flow.png)

*Redis sorted sets serve live ranks and the database keeps final results*

This topic explains **real time leaderboards**. You will learn why SQL struggles with live ranking and how sorted sets solve it. You will also learn how to break ties and handle daily and weekly boards and very large player counts. Finally you will see how to push updates to screens and how real games and contest platforms build leaderboards.

---

## 1. Why Ranking Is Hard

A leaderboard asks two questions again and again.

| Question | SQL Approach | Cost at 2 Lakh Players |
|---|---|---|
| Who are the top 100? | ORDER BY score DESC LIMIT 100 | Sort or index scan on every refresh |
| What is my rank? | COUNT of players with a higher score | Scans a large part of the index |
| Update my score | UPDATE one row | Index must be updated each time |

An index on score helps the top 100 query. The rank query is the real problem. Counting everyone above you touches many rows and it runs for every player on every refresh. With scores changing every few seconds this becomes very expensive.

> 💡 **Think of a School Sports Day**
> 
> At a school sports day a teacher keeps a board of house points. Every time an event ends the teacher adds points and slides the house card up or down. Anyone can glance at the board and see who leads.
> 
> Now imagine the teacher had to recount every result from the morning each time someone asked about the standings. Nobody would get an answer before lunch.
> 
> **A sorted set is that board that stays sorted as points arrive. Asking for the leader or your own position is instant.**

---

## 2. Redis Sorted Sets

A sorted set stores unique members each with a numeric score. Redis keeps them ordered by score at all times using a skip list.

![A table shows rank 1 kavya with 985 points in 412 seconds and rank 2 neha with 972 points in 390 seconds and rank 3 arjun with 972 points in 455 seconds and rank 4,812 you with 614 points where each stored score is points times 10 lakh minus seconds taken](../images/real-time-leaderboards/zset.png)

*A composite score keeps equal points in finishing order and ranks stay instant*

| Command | Use | Cost |
|---|---|---|
| ZADD | Set a member's score | O(log N) |
| ZINCRBY | Add points to a member | O(log N) |
| ZREVRANGE with scores | Top K members | O(log N plus K) |
| ZREVRANK | One member's rank from the top | O(log N) |
| ZSCORE | One member's score | O(1) |
| ZCOUNT | How many members in a score range | O(log N) |

With 2 lakh members log N is about 18. Every operation stays well under a millisecond. A single Redis node can serve tens of thousands of these commands a second. The **Caching Strategies** topic covers Redis more broadly.

### 2.1 Around Me View

Many apps show the players just above and below you. Get your rank with ZREVRANK and then fetch ranks from five above to five below with ZREVRANGE. Two quick commands give a personal view that motivates players more than a distant top 100.

### 2.2 Why a Skip List

A skip list is a linked list with extra express lanes. Searching starts on the top lane and drops down level by level so it skips most nodes. Redis also stores a span on each link so it can count how many members it skipped. That count is what makes rank lookups fast without scanning. A hash map beside the skip list gives a member's score in constant time.

---

## 3. Breaking Ties

Two students with the same score need a fair order. Sorted sets order equal scores by member name which is not fair.

- **Earlier finisher wins:** combine score and time into one number.
- **Composite score:** score multiplied by a large factor minus the timestamp. Higher points rank first and among equals the earlier time ranks first.
- **Fewer attempts wins:** include attempts in the composite instead of time.
- **Same rank display:** show equal ranks such as 2 and 2 by counting players with a strictly higher score.

Keep the composite within the range where double precision numbers stay exact. Redis stores scores as 64 bit floats so integers up to about 9 thousand trillion are safe.

---

## 4. Time Windows

Games often have daily and weekly and all time boards.

| Board | Key | Expiry |
|---|---|---|
| Contest | board contest 12 | Kept for a week then archived |
| Daily | board daily 2026 10 31 | Two days |
| Weekly | board weekly 2026 w44 | Two weeks |
| All time | board alltime | Never |

Friends leaderboards need a different approach. Each user's friends list is small so the app can fetch scores for those few users and sort them in memory. Building a separate sorted set for every user's friends would waste memory. Redis ZUNIONSTORE can also combine a few sets when a temporary board is needed.

Each score update writes to every relevant key in one pipeline. Old keys expire on their own. A new day starts a fresh key so there is no reset job. This is the same period in the key idea used for quotas in the **API Quotas and Usage-Based Limits** topic.

---

## 5. Very Large Boards

A single sorted set holds crores of members but memory and single node limits eventually matter.

![Scores from 50 lakh players are hashed by player id into shard 1 and shard 2 up to shard 8 each holding a sorted set and the top 100 from each shard are merged into a global top 100](../images/real-time-leaderboards/shard.png)

*Shard by player and merge the top lists for the global board*

- **Memory:** about 100 bytes per member so 1 crore members need around 1 GB.
- **Shard by player:** each shard holds part of the players.
- **Global top K:** take the top K from each shard and merge them.
- **Global rank:** sum the count of higher scores from every shard using ZCOUNT.
- **Approximate ranks:** for huge boards show top 1 percent or rank about 4.8 lakh using score buckets.

### 5.1 Score Buckets

A bucket table counts how many players fall in each score range such as 0 to 99 and 100 to 199. A player's approximate rank is the sum of counts in all higher buckets plus their position inside their own bucket estimated from the score. Updating a bucket count is a single increment so this scales to crores of players at very low cost.

Many games show exact ranks only for the top players and approximate positions for all other players. Nobody minds seeing about 48 lakh instead of 48,12,331.

---

## 6. Pushing Updates to Screens

Refreshing every second from every phone wastes work. A smarter design pushes changes.

- **Cache the top 100:** compute once a second and share the same result with everyone.
- **Broadcast over WebSockets:** send the new top list to all connected viewers of the contest.
- **Personal rank on demand:** each phone asks for its own rank after its own answer.
- **Throttle updates:** one broadcast per second is plenty for human eyes.

Two lakh phones asking for the top 100 every second is 2 lakh Redis reads. One cached result broadcast to all is one read. The **Connection Management** topic explains how broadcasts reach many sockets.

---

## 7. Durability and Fairness

Redis is fast but the leaderboard also needs to be trustworthy.

- **Event log first:** write each score event to a durable log or database.
- **Rebuild from events:** if Redis loses data replay the log to rebuild the board.
- **Server side scoring:** never trust a score sent by the client.
- **Idempotent updates:** each answer has an id so a retry does not add points twice.
- **Final results in the database:** prizes and certificates come from the durable record.
- **Cheat checks:** flag impossible scores such as answering all questions in one second.

Hot keys need attention too. One contest board receives every update from 2 lakh players on a single Redis node. That is usually fine because each update is tiny. If a board grows beyond what one node can handle then batch increments for a second on the app servers before writing. The **Distributed Counters** topic explains this batching.

The **Idempotency** topic explains safe retries. The live board can be slightly behind but the final board must be exact.

---

## 8. Other Ways to Rank

Redis is the common choice but not the only one.

| Approach | Good For |
|---|---|
| Redis sorted set | Live boards with frequent updates |
| SQL with an index | Small boards or rare refreshes |
| Precomputed batch ranks | Daily boards computed overnight |
| Stream processing | Huge event volumes aggregated into windows |
| Score buckets | Approximate ranks for crores of players |

---

## 9. A Worked Example

Here is the Kota quiz app after the change.

> 💡 **Dry Run**
> 
> - **Contest size:** about 2 lakh students and 20 questions.
> - **Before:** SQL rank queries kept the database at full CPU and rank screens took about 8 seconds.
> - **Score update:** ZINCRBY with a composite score of points times 10 lakh minus seconds taken.
> - **Top 100:** read once a second and broadcast to all viewers over WebSockets.
> - **My rank:** ZREVRANK after each answer in about 1 ms.
> - **Around me:** five above and five below shown under the top list.
> - **Durability:** every answer written to the database with an answer id and Redis rebuilt from it if needed.
> - **Memory:** 2 lakh members use about 20 MB.
> - **Result:** rank screens load in under 100 ms and database CPU dropped from 100 percent to about 25 percent during contests.

| Measure | SQL Ranking | Redis Sorted Set |
|---|---|---|
| Rank screen load | About 8 seconds | Under 100 ms |
| Database CPU during contest | About 100 percent | About 25 percent |
| Top 100 reads per second | About 2 lakh | One cached read |
| Tie handling | Unclear | Earlier finisher wins |

---

## 10. Real World Examples

Leaderboards are everywhere in games and contests.

| Example | Practice |
|---|---|
| Mobile games | Redis sorted sets for daily and weekly boards |
| AWS GameLift and gaming guides | Recommend sorted sets for real time ranking |
| Coding contest platforms | Live standings with penalty time as the tie breaker |
| Fantasy cricket apps | Contest leaderboards updated after each ball |
| Fitness apps | Weekly step leaderboards among friends |

---

## 11. Common Mistakes

These mistakes make leaderboards slow or unfair.

- **Counting ranks in SQL on every refresh:** the database melts.
- **Trusting client scores:** cheaters top the board.
- **No tie breaker:** equal scores sort by name.
- **Every phone polling the top list:** huge repeated reads.
- **Redis as the only record:** a crash loses final results.
- **Reset jobs for daily boards:** use new keys with expiry instead.
- **Exact ranks for crores of players:** costly when approximate is enough.

---

## 12. Questions Interviewers Ask

Leaderboards are a classic design question.

- **Why not SQL for live ranks?** Rank queries count many rows on every refresh.
- **What data structure fits?** A sorted set backed by a skip list.
- **How fast are sorted set operations?** O(log N) for updates and rank lookups.
- **How do you break ties?** A composite score that includes time.
- **How do you build daily boards?** A new key per day with expiry.
- **How do you scale to crores of players?** Shard and merge top lists and approximate lower ranks.
- **How do you keep it reliable?** Durable event log and rebuild Redis from it.
- **How do you update screens?** Cache the top list and broadcast once a second.

> **Golden Rule**
> 
> Keep live ranks in a sorted set and the truth in a durable log. Cache the top list once and broadcast it instead of letting every phone ask.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | SQL rank counts are expensive |
| Structure | Redis sorted set |
| Update | ZINCRBY |
| Top K | ZREVRANGE |
| My rank | ZREVRANK |
| Cost | O(log N) |
| Ties | Composite score with time |
| Windows | New key per day or week |
| Huge boards | Shard and merge top lists |
| Screens | Cache and broadcast |
| Durability | Event log and rebuild |
| Fairness | Server side scoring |
