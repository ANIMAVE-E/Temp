# Design Underground System

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: design, hash-table, string · Category: Data Structure Design

> Brute force to optimized: storing every completed trip and rescanning per query versus maintaining a running sum and count per route.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-underground-system  
Code editor: https://algorithmxlr8.io/solve-dsa/design-underground-system

## 1. Problem Statement

**Problem Summary:** Design an underground railway system that tracks customer travel times between stations. Implement checkIn(id, stationName, t) (record a customer starting a trip), checkOut(id, stationName, t) (record a customer ending a trip that they checked into), and getAverageTime(startStation, endStation) (return the average time it has taken customers to travel between these two specific stations, across every completed trip on that route).

![](../images/design-underground-system/1785418139493-992747108.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of checkIn, checkOut, and getAverageTime calls |
| Output | getAverageTime returns the average travel time for a specific route |
| Goal | O(1) checkIn, checkOut, and getAverageTime, without re-scanning trip history |
| Constraints | Up to 2*10^4 calls, checkIn/checkOut always well-formed and called in valid order per id |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Track an in-progress event, then finalize it later" | A hash map from id to the in-progress event's start info, cleared once finalized |
| "Running average over an accumulating group of records" | Maintain a running sum and count per group, rather than storing every individual record |

---

## 3. Understand the Problem

Each customer's trip has two separate events (checkIn and checkOut) that must be correlated by their id to compute the trip's duration. Once a trip completes, only its CONTRIBUTION to that specific route's average time matters going forward, not the individual trip record itself.

> **Analogy: A Turnstile Log Correlated by Ticket Number**
> 
> Picture a turnstile system where tapping in records your ticket number, station, and time, and tapping out at another station looks up that same ticket number to compute how long the trip took. Once computed, that duration just gets folded into a running total and count for that specific station-to-station route, not kept as an individual record forever.

![](../images/design-underground-system/1785418141374-825532709.png)

*One map correlates in-progress trips by id; another maintains running totals per completed route*

---

## 4. Understand with Examples

### Example: several checkIn/checkOut pairs, then getAverageTime queries

Results: 14.00000, 11.00000, null, null, 12.00000 for the getAverageTime calls, computed from the running sum/count maintained per route as trips complete.

---

## 5. How Should We Think?

Before storing every individual completed trip and scanning them all when getAverageTime is called, notice that only the SUM of travel times and the COUNT of trips for a given route are ever needed to compute an average, so maintaining a running sum and count per route directly (updated incrementally on each checkOut) avoids any scanning at query time.

> 💡 **Building the Intuition**
> 
> Observation 1: checkIn and checkOut for the same customer must be correlated by their id, so a map from id to (station, time) at check-in time is needed to compute the trip's duration once checkOut arrives.  
>   
> Observation 2: Once a trip's duration is computed at checkOut time, it only ever needs to be FOLDED into a running total, since averages can be maintained incrementally without keeping every individual data point.  
>   
> Observation 3: A second map, keyed by the (startStation, endStation) route, storing a running (total time, trip count) pair, lets checkOut update this in O(1), and getAverageTime simply divide totalTime by count in O(1).  
>   
> Observation 4: The in-progress map entry for a customer's id can be discarded (or simply left to be overwritten by their next trip) once checkOut processes it, since it is no longer needed.

This leads to two hash maps: one from customer id to their in-progress check-in info, and one from route (start, end) to a running (total time, count) pair, updated incrementally so getAverageTime is a direct O(1) division.

---

## 6. Brute Force Solution

Store every completed trip as an individual record (start station, end station, duration). For getAverageTime, scan all records matching the requested route and compute the average directly.

### Step by step algorithm

- On checkIn, record the customer's starting station and time in a map keyed by id.
- On checkOut, look up the starting info by id, compute the duration, and append a full trip record (start, end, duration) to a growing list.
- On getAverageTime, scan the ENTIRE list of trip records, summing durations for matching (start, end) routes and dividing by their count.

**python**

```python
class UndergroundSystemBrute:
    def __init__(self):
        self.check_ins = {}
        self.trips = []                              # every completed trip stored individually

    def check_in(self, id, station_name, t):
        self.check_ins[id] = (station_name, t)

    def check_out(self, id, station_name, t):
        start_station, start_time = self.check_ins[id]
        self.trips.append((start_station, station_name, t - start_time))

    def get_average_time(self, start_station, end_station):
        total, count = 0, 0
        for s, e, duration in self.trips:              # scan ALL trips, every query
            if s == start_station and e == end_station:
                total += duration
                count += 1
        return total / count
```

**java**

```java
import java.util.*;

class UndergroundSystemBrute {
    Map<Integer, Object[]> checkIns = new HashMap<>();
    List<Object[]> trips = new ArrayList<>();          // every completed trip stored individually

    void checkIn(int id, String stationName, int t) {
        checkIns.put(id, new Object[]{stationName, t});
    }

    void checkOut(int id, String stationName, int t) {
        Object[] start = checkIns.get(id);
        trips.add(new Object[]{start[0], stationName, t - (int) start[1]});
    }

    double getAverageTime(String startStation, String endStation) {
        double total = 0; int count = 0;
        for (Object[] trip : trips) {                      // scan ALL trips, every query
            if (trip[0].equals(startStation) && trip[1].equals(endStation)) {
                total += (int) trip[2];
                count++;
            }
        }
        return total / count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class UndergroundSystemBrute {
public:
    unordered_map<int, pair<string,int>> checkIns;
    vector<tuple<string,string,int>> trips;                // every completed trip stored individually

    void checkIn(int id, string stationName, int t) {
        checkIns[id] = {stationName, t};
    }

    void checkOut(int id, string stationName, int t) {
        auto [s, startTime] = checkIns[id];
        trips.push_back({s, stationName, t - startTime});
    }

    double getAverageTime(string startStation, string endStation) {
        double total = 0; int count = 0;
        for (auto& [s, e, duration] : trips) {                 // scan ALL trips, every query
            if (s == startStation && e == endStation) { total += duration; count++; }
        }
        return total / count;
    }
};
```

### Why the code is written this way

- Storing every completed trip individually preserves full historical detail, which is more than the problem ever asks for.
- getAverageTime must rescan the ENTIRE trip history every time it is called, which is wasteful when only the aggregate sum and count are ever needed.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) for checkIn/checkOut, O(total trips) per getAverageTime call.  
> **Space:** O(total trips).

**Limitation:** maintaining a running sum and count per route directly, updated at checkOut time, makes getAverageTime an O(1) division instead of an O(total trips) scan.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why storing every individual trip is unnecessary: getAverageTime only ever needs the SUM of durations and the COUNT of trips for a specific route, never the individual trip details.  
>   
> The incremental aggregation trick: maintain a second map keyed by the route (startStation, endStation), storing a running (totalTime, count) pair; on every checkOut, look up this pair for the relevant route, add the new trip's duration to totalTime, and increment count.  
>   
> Why this preserves correctness: since averages are just totalTime divided by count, maintaining these two running aggregates incrementally, rather than storing individual data points, produces the exact same result at query time, just computed once per checkOut instead of rescanned per query.  
>   
> The core idea: two hash maps, one correlating in-progress check-ins by id, one maintaining running (sum, count) aggregates per route.

Maintain a map from id to in-progress check-in info, and a map from route (start, end) to a running (totalTime, count) pair. checkOut computes the duration and updates the route's running pair directly. getAverageTime looks up the pair and divides in O(1).

---

## 9. Optimized Solution

### Dry run for a Leyton -> Waterloo route with two completed trips

| Event | Route stats update |
|---|---|
| checkOut(45, Waterloo, 15) after checkIn(45, Leyton, 3) | Leyton->Waterloo: (totalTime=12, count=1) |
| checkOut(27, Waterloo, 20) after checkIn(27, Leyton, 10) | Leyton->Waterloo: (totalTime=22, count=2) |
| getAverageTime(Leyton, Waterloo) | 22/2 = 11.0 |

![](../images/design-underground-system/1785418144633-153487364.png)

*Running (totalTime, count) per route makes getAverageTime an O(1) division*

**python**

```python
class UndergroundSystem:
    def __init__(self):
        self.check_ins = {}                            # id -> (station, time)
        self.stats = {}                                # (start, end) -> [total_time, count]

    def check_in(self, id, station_name, t):
        self.check_ins[id] = (station_name, t)

    def check_out(self, id, station_name, t):
        start_station, start_time = self.check_ins.pop(id)
        key = (start_station, station_name)
        if key not in self.stats:
            self.stats[key] = [0, 0]
        self.stats[key][0] += t - start_time            # add to running total
        self.stats[key][1] += 1                          # increment running count

    def get_average_time(self, start_station, end_station):
        total, count = self.stats[(start_station, end_station)]
        return total / count                              # O(1) division
```

**java**

```java
import java.util.*;

class UndergroundSystem {
    Map<Integer, Object[]> checkIns = new HashMap<>();       // id -> (station, time)
    Map<String, double[]> stats = new HashMap<>();            // route key -> [totalTime, count]

    void checkIn(int id, String stationName, int t) {
        checkIns.put(id, new Object[]{stationName, t});
    }

    void checkOut(int id, String stationName, int t) {
        Object[] start = checkIns.remove(id);
        String key = start[0] + "->" + stationName;
        stats.putIfAbsent(key, new double[]{0, 0});
        double[] s = stats.get(key);
        s[0] += t - (int) start[1];                            // add to running total
        s[1] += 1;                                              // increment running count
    }

    double getAverageTime(String startStation, String endStation) {
        double[] s = stats.get(startStation + "->" + endStation);
        return s[0] / s[1];                                      // O(1) division
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class UndergroundSystem {
public:
    unordered_map<int, pair<string,int>> checkIns;             // id -> (station, time)
    map<pair<string,string>, pair<double,int>> stats;            // route -> (totalTime, count)

    void checkIn(int id, string stationName, int t) {
        checkIns[id] = {stationName, t};
    }

    void checkOut(int id, string stationName, int t) {
        auto [s, startTime] = checkIns[id];
        checkIns.erase(id);
        auto& stat = stats[{s, stationName}];
        stat.first += t - startTime;                              // add to running total
        stat.second += 1;                                          // increment running count
    }

    double getAverageTime(string startStation, string endStation) {
        auto& stat = stats[{startStation, endStation}];
        return stat.first / stat.second;                            // O(1) division
    }
};
```

### Why This Works

Since an average is fully determined by just a sum and a count, maintaining these two aggregates incrementally as each trip completes produces mathematically identical results to storing and later summing every individual trip, but without ever needing to rescan history. The id-keyed map correctly correlates each checkOut with its matching checkIn, since ids are guaranteed to check in before checking out in valid usage.

> **Time and Space Complexity**
> 
> **Time:** O(1) for checkIn, checkOut, and getAverageTime.  
> **Space:** O(active check-ins + distinct routes).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Store every trip, scan for getAverageTime | O(1) checkIn/checkOut, O(total trips) per query | O(total trips) | Correct, but slow if getAverageTime is called often. |
| Running (sum, count) per route | O(1) for all three operations | O(active check-ins + distinct routes) | The expected, efficient solution. |

---

## 11. Key Takeaways

Design Underground System is a clean example of the "maintain running aggregates instead of storing raw history" technique, whenever only a summary statistic (like an average) is ever queried, not individual records.

### Common Mistakes

- Forgetting to remove or overwrite the id-keyed check-in entry after checkOut, though this is often harmless since a new checkIn for the same id would overwrite it anyway.
- Recomputing the average by re-scanning stored trips instead of maintaining a running sum and count, missing the intended optimization.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Multiple different customers taking the same route | Their durations all correctly accumulate into the same route's running total and count. |
| getAverageTime called for a route with only one completed trip | Returns exactly that one trip's duration. |

### Interview Tips

Explicitly stating "only a running sum and count are needed for an average, not the full history" shows recognition of a broadly reusable aggregation technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"maintain a running average over an accumulating set of events"**, think: a running sum and count per group, updated incrementally, avoiding any rescanning.

### Interview Follow-up Questions

- How would you support removing or correcting a previously recorded trip?
- How would you extend this to report the median trip time instead of the average?

### Pattern Connections

- Any "maintain a running average/statistic over an accumulating stream of events" design problem.
- Two-map correlation designs generally, pairing an in-progress-event map with an aggregated-results map.

> **Complexity Summary**
> 
> Storing every trip and scanning for getAverageTime costs O(total trips) per query; maintaining running (sum, count) aggregates per route costs O(1) for every operation, the standard efficient design.

---

## 12. Final Summary

- **Pattern:** maintain running aggregates (sum and count) per group, rather than storing and rescanning raw individual records.
- **Core Idea:** correlate checkIn/checkOut by customer id; on checkOut, fold the trip's duration into a running (totalTime, count) pair for that specific route.
- **Time:** O(total trips) per getAverageTime query for the brute force, O(1) for all operations in the optimized approach.
- **Space:** O(total trips) versus O(active check-ins + distinct routes).
- **Most Important Observation:** an average only ever needs a sum and a count, never the full history of individual values.
- **Interview Difficulty:** an accessible, practical design problem about choosing the right aggregate representation.
- **One line memory trick:** two maps: id to in-progress trip, route to running (sum, count).

---

# Practice in the code editor

## Problem

An underground railway system is keeping track of customer travel times between different stations. They are using this data to calculate the average time it takes to travel from one station to another.

Implement the UndergroundSystem class:
- checkIn(id, stationName, t): a customer with a card ID equal to id checks in at the station stationName at time t. A customer can only be checked into one place at a time.
- checkOut(id, stationName, t): the customer with card ID id checks out from the station stationName at time t.
- getAverageTime(startStation, endStation): returns the average time it takes to travel from startStation to endStation.

The average time is computed from all the previous traveling times from startStation to endStation that happened directly, meaning a check in at startStation followed by a check out from endStation. The travel time from startStation to endStation may be different from the travel time from endStation to startStation, so the two directions are separate routes.

You may assume all calls to checkIn and checkOut are consistent: if a customer checks in at time t1 then checks out at time t2, then t1 < t2, and all events happen in chronological order. There will be at least one customer that has traveled from startStation to endStation before getAverageTime is called.

Input format: the first line is q, the number of calls. Each of the next q lines is one call: "checkIn id stationName t", "checkOut id stationName t" or "getAverageTime startStation endStation". Station names contain no spaces.

Output format: print one line per call. For checkIn and checkOut print null. For getAverageTime print the average with exactly 5 digits after the decimal point, for example 14.00000.

## Examples

**Example 1**

```
Input:  checkIn 45 Leyton 3, checkIn 32 Paradise 8, checkIn 27 Leyton 10, checkOut 45 Waterloo 15, checkOut 27 Waterloo 20, checkOut 32 Cambridge 22, getAverageTime Paradise Cambridge, getAverageTime Leyton Waterloo, checkIn 10 Leyton 24, checkOut 10 Waterloo 38, getAverageTime Leyton Waterloo
Output: null
null
null
null
null
null
14.00000
11.00000
null
null
12.00000
```

Customer 45 travels Leyton to Waterloo in 15 - 3 = 12, customer 27 in 20 - 10 = 10, and customer 32 travels Paradise to Cambridge in 22 - 8 = 14. So Paradise to Cambridge averages 14 and Leyton to Waterloo averages (12 + 10) / 2 = 11. Then customer 10 travels Leyton to Waterloo in 38 - 24 = 14, and the average becomes (12 + 10 + 14) / 3 = 12.

## Constraints

- `1 <= id, t <= 10^6`
- `1 <= stationName.length, startStation.length, endStation.length <= 10`
- `All strings consist of uppercase and lowercase English letters and digits`
- `There will be at most 2 * 10^4 calls in total to checkIn, checkOut and getAverageTime`
- `There will be at least one completed trip from startStation to endStation before getAverageTime is called`

## Hints

<details><summary>Hint 1</summary>

Maintain a map from id to (station, time) for in-progress trips.

</details>

<details><summary>Hint 2</summary>

Maintain a second map from (startStation, endStation) to a running (totalTime, count) pair.

</details>

<details><summary>Hint 3</summary>

getAverageTime is then a direct O(1) division of totalTime by count.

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
    // Print each getAverageTime result (5 decimals) on its own line.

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
        // Print each getAverageTime result (5 decimals) on its own line.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Print each getAverageTime result (5 decimals) on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Print each getAverageTime result (5 decimals) on its own line.

```

## Sample test cases

**Test 1**

Input:

```
11
checkIn 45 Leyton 3
checkIn 32 Paradise 8
checkIn 27 Leyton 10
checkOut 45 Waterloo 15
checkOut 27 Waterloo 20
checkOut 32 Cambridge 22
getAverageTime Paradise Cambridge
getAverageTime Leyton Waterloo
checkIn 10 Leyton 24
checkOut 10 Waterloo 38
getAverageTime Leyton Waterloo
```

Expected output:

```
null
null
null
null
null
null
14.00000
11.00000
null
null
12.00000
```

