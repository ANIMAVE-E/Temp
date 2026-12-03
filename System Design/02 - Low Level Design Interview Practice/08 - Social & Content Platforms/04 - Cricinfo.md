# Cricinfo

*Low Level Design Interview Practice › Social & Content Platforms*

Difficulty: **N/A** · Asked: **Low** · Companies: Dream11, Hotstar · Full Access

Source: https://algorithmxlr8.io/lld-problems/cricinfo

## Content

## 1. Problem Statement

Design the core scoring engine behind a **live cricket score and commentary platform like Cricinfo**: a scorer records what happens on every single ball bowled, and the platform continuously shows the current score, wickets, overs, and which batsman is on strike. The distinguishing idea is that **nothing about the current match state is stored directly**. Every delivery is appended to an immutable, ordered log, and the total runs, wickets, overs completed, and strike rotation are all **derived by replaying that log** from the start of the innings.- **Actors:** Scorer (records each delivery), MatchService (the core orchestrator).
- **Scope:** ball-by-ball delivery recording, legal-versus-extra delivery handling, and state derivation for a single innings.

This is the first event-sourcing style design in this problem set: instead of mutating a running score directly, every action is appended to a log, and the current state is always a pure function of replaying that log, the same pattern real scoring systems use so a full ball-by-ball history is never lost.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Record a delivery:** a scorer logs the runs scored, the delivery type (normal, wide, no-ball), and whether a wicket fell on that ball.
- **Derive current state:** at any point, compute the total runs, wickets, overs completed, balls bowled in the current over, and which batsman is on strike.
- **Distinguish legal from extra deliveries:** wides and no-balls add runs but do not count toward the six legal balls that make up an over.
- **Enforce an overs limit:** once an innings reaches its configured overs limit, no further deliveries can be recorded.
- **Notify on key events:** a wicket falling, an over completing, and the innings completing are all events other parts of a real platform would react to.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/cricinfo/1784920906411-360205031.png)

- **Scalability:** supporting many concurrent matches and innings must not require touching existing recording logic.
- **Extensibility:** new scoring rules (a different extras convention) should plug in without rewriting the service.
- **Maintainability:** scoring rules, notification, and delivery id creation are isolated in their own classes.
- **Performance:** deriving the current state is O(deliveries recorded so far), which stays small for a single innings.
- **Thread safety:** two deliveries recorded for the same innings concurrently must not corrupt the event log's order.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should byes and leg-byes be modeled as their own delivery types, or is the scope limited to normal deliveries, wides, and no-balls?
- Does a no-ball also grant a free hit on the following delivery, or is that out of scope?
- Should the derived state be recomputed fresh on every request, or cached and incrementally updated for performance at very high query volume?
- Can a delivery be corrected or removed after being recorded, given the append-only log model?
- Should strike rotation account for runs actually run on extras (wides, no-balls), or is that simplified away?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Delivery types are limited to NORMAL, WIDE, and NO_BALL; byes and leg-byes are noted as a future extension, not implemented.
- A wide or no-ball always adds exactly 1 extra run and never counts toward the six legal balls of an over; runs scored on an extra delivery are also possible (a batsman can still run) but are folded into the total without affecting strike rotation, a deliberate simplification called out explicitly here.
- Strike rotation on a legal, normal delivery follows the standard cricket rule: an odd number of runs rotates strike, an even number does not, and the end of every completed over also rotates strike.
- The delivery log is append-only in this design; correcting a mis-recorded delivery is noted as a future improvement, not implemented.
- Each innings has a configurable overs limit; once reached, no further deliveries can be recorded for that innings.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/cricinfo/1784920908508-765774434.png)

- **Match:** a top-level contest between two teams, containing one or more innings.
- **Innings:** owns the append-only log of deliveries for one team's batting turn.
- **Delivery:** a single, immutable event describing one ball bowled: runs scored, delivery type, and whether a wicket fell.
- **MatchState:** not a stored entity but a computed value, derived fresh by replaying an innings's delivery log.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/cricinfo/1784920910134-469280705.png)

- **Match to Innings** is one-to-many.
- **Innings to Delivery** is one-to-many and strictly ordered, appended in the sequence balls were actually bowled.
- **Innings to MatchState** is a derivation, not a stored relationship: the state is recomputed from the delivery log, not persisted independently of it.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/cricinfo/1784920923289-422300512.png)

---

## 9. Design Patterns Used

Three patterns keep scoring rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Scoring Rules)

**Why needed:** which delivery types count as a legal ball, and how many extra runs each earns, is a rules decision that could plausibly vary (a different tournament format experimenting with different extras conventions) independently of how the delivery log itself is stored and replayed.

![](../images/cricinfo/1784920911784-84436734.png)

**Why it is the best fit:** a new rules variant is a new strategy implementation, with zero changes to MatchService. **What it solves:** it isolates a rules decision that could change per format from the stable log-replay mechanics.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a wicket falling, an over completing, and an innings completing are exactly the moments a real live-scoring platform pushes an update to millions of watching fans.

![](../images/cricinfo/1784920913318-349153543.png)

**Why it is the best fit:** MatchService does not need to know who is listening. **What it solves:** it decouples the core recording workflow from side effects like push notifications and commentary updates.

### 9.3 Factory Pattern (Delivery Creation)

**Why needed:** delivery id generation should not be scattered across calling code.

![](../images/cricinfo/1784920914849-374209413.png)

**Why it is the best fit:** every delivery is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Delivery:** attributes deliveryId, runsScored, deliveryType, isWicket; responsibility: represent one immutable event.
- **DeliveryFactory:** method createDelivery(runs, type, isWicket); responsibility: generate sequential delivery ids.
- **Innings:** attributes inningsId, battingTeam, bowlingTeam, deliveries, complete; responsibility: own the append-only event log for one batting turn.
- **MatchState:** a plain computed result object; responsibility: represent the derived totals at a point in time.
- **MatchService:** the orchestrator; responsibility: append deliveries, enforce the overs limit, derive state by replay, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/cricinfo/1784920916503-801756954.png)

- **ScoringRuleStrategy:** isLegalDelivery(type) and extraRuns(type): abstract away exactly which deliveries count toward an over and how many extras they earn.
- **MatchObserver:** onDeliveryRecorded / onWicketFallen / onOverCompleted / onInningsCompleted: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **normal scoring delivery**, a **wide that does not count toward the over**, and the **innings-complete rejection once the overs limit is reached**.

### 12.1 Normal Scoring Delivery

![](../images/cricinfo/1784920925298-29626104.png)

### 12.2 Wide Delivery Does Not Count as a Legal Ball

![](../images/cricinfo/1784920927169-900369949.png)

### 12.3 Innings Complete, Further Deliveries Rejected

![](../images/cricinfo/1784920929120-523639847.png)

---

## 13. Important Workflows

The **end-to-end recording workflow**, alongside its rejection branch, looks like this:

![](../images/cricinfo/1784920918152-472972503.png)

- **Happy path:** record delivery → innings not yet complete → append to log → replay entire log → return updated state.
- **Completion path:** record delivery → this delivery brings legal ball count to the overs limit → mark innings complete → notify.
- **Rejection path:** record delivery → innings already marked complete → rejected.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **recordDelivery(inningsId, runsScored, deliveryType, isWicket):** appends a delivery event and returns the freshly derived match state, or throws if the innings is already complete.
- **getCurrentState(inningsId):** replays the delivery log and returns the current derived state without recording anything new.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/cricinfo/1784920919921-698978666.png)

- **InningsCompleteException:** a delivery is recorded after the overs limit has already been reached.
- **InvalidDeliveryException:** a negative runs value or other malformed delivery input.
- **InvalidInningsException:** an unknown innings id.

---

## 16. Concurrency Considerations

The **critical race** is two attempts to record the next delivery for the same innings at nearly the same moment.

![](../images/cricinfo/1784920921554-676440644.png)

Synchronizing the append-and-derive step per innings ensures deliveries are always appended in a **single, well-defined order**, which matters enormously here since the entire derived state depends on replaying the log in exactly the order balls were actually bowled.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new scoring rules variant (a tournament experimenting with different extras conventions) is a new ScoringRuleStrategy implementation.
- A new notification channel (push notifications, live commentary feed) is a new MatchObserver implementation.
- Adding byes and leg-byes as new delivery types only requires extending the enum and the strategy's rules, not restructuring the log or replay mechanism.
- Caching the derived state and updating it incrementally per delivery, rather than replaying the full log every time, is a natural performance optimization that does not change the public API at all.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Innings owns the log, ScoringRuleStrategy decides legality and extras, MatchObserver reacts to events, each for one reason to change.
- **Open/Closed:** new scoring rules or notification behavior extends via new classes, not edits to MatchService.
- **Liskov Substitution:** any ScoringRuleStrategy or MatchObserver implementation can replace another without breaking the service.
- **Interface Segregation:** MatchObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** MatchService depends on the ScoringRuleStrategy and MatchObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A wide or no-ball with a wicket still needs to increment the wicket count, even though it does not count as a legal ball.
- The very last legal ball of the overs limit still needs to correctly mark the innings complete in the same operation that records it.
- An innings with zero deliveries recorded yet returns a valid, zeroed-out state rather than an error.
- Two consecutive extras (a wide followed immediately by a no-ball) correctly add up their extra runs without either counting toward the over.

---

## 20. Complexity Analysis

- **recordDelivery:** O(1) to append, plus O(n) to replay the log and derive fresh state, where n is deliveries recorded so far in the innings.
- **getCurrentState:** O(n) for the same replay.
- **Space:** O(deliveries per innings) held in memory, growing by exactly one entry per ball bowled.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/cricinfo/1784920930822-700583079.png)

- Delivery rows are strictly append-only and ordered by a sequenceNumber column, never updated or deleted, matching the event-sourcing model directly.
- An index on Delivery(inningsId, sequenceNumber) supports fast, in-order replay of a single innings's log.

---

## 22. Improvements & Follow-Up Questions

- Cache the derived state and update it incrementally per delivery instead of replaying the full log on every request, once innings length makes full replay noticeably slow.
- Add byes and leg-byes as additional delivery types.
- Support correcting a mis-recorded delivery by appending a compensating correction event, rather than mutating the log, preserving the append-only guarantee.
- Model a free hit following a no-ball, where a wicket cannot be given except for a run out.

---

## Complete Code Implementation

DeliveryType, Delivery and DeliveryFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        DeliveryFactory factory = new DeliveryFactory();
        Delivery[] deliveries = {
            factory.createDelivery(4, DeliveryType.NORMAL, false),
            factory.createDelivery(0, DeliveryType.WIDE, false),
            factory.createDelivery(1, DeliveryType.NO_BALL, false),
            factory.createDelivery(0, DeliveryType.NORMAL, true)
        };
        for (Delivery d : deliveries) {
            System.out.println(d.getDeliveryId() + ": runs=" + d.getRunsScored() + " type=" + d.getDeliveryType() + " wicket=" + d.isWicket());
        }
    }
}

// The kinds of deliveries that can be bowled.
enum DeliveryType {
    NORMAL,  // a standard, legal delivery
    WIDE,    // an illegal delivery, adds an extra run
    NO_BALL  // an illegal delivery, adds an extra run
}

// A single, immutable event describing one ball bowled.
class Delivery {
    private final String deliveryId;      // unique id, e.g. D1
    private final int runsScored;          // runs scored off this delivery
    private final DeliveryType deliveryType; // normal, wide, or no-ball
    private final boolean isWicket;          // whether a wicket fell on this ball

    public Delivery(String deliveryId, int runsScored, DeliveryType deliveryType, boolean isWicket) {
        this.deliveryId = deliveryId;       // store id
        this.runsScored = runsScored;        // store runs
        this.deliveryType = deliveryType;     // store type
        this.isWicket = isWicket;              // store wicket flag
    }

    public String getDeliveryId() { return deliveryId; }         // id getter
    public int getRunsScored() { return runsScored; }              // runs getter
    public DeliveryType getDeliveryType() { return deliveryType; }   // type getter
    public boolean isWicket() { return isWicket; }                    // wicket getter
}

// Creates deliveries with sequential ids.
class DeliveryFactory {
    private int counter = 0; // running id counter across all deliveries created

    public Delivery createDelivery(int runsScored, DeliveryType deliveryType, boolean isWicket) {
        counter++;                                                    // bump id counter
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket); // e.g. D1
    }
}

```

**python**

```python
from enum import Enum

# The kinds of deliveries that can be bowled.
class DeliveryType(Enum):
    NORMAL = "NORMAL"     # a standard, legal delivery
    WIDE = "WIDE"          # an illegal delivery, adds an extra run
    NO_BALL = "NO_BALL"    # an illegal delivery, adds an extra run

# A single, immutable event describing one ball bowled.
class Delivery:
    def __init__(self, delivery_id, runs_scored, delivery_type, is_wicket):
        self.delivery_id = delivery_id      # unique id, e.g. D1
        self.runs_scored = runs_scored        # runs scored off this delivery
        self.delivery_type = delivery_type      # normal, wide, or no-ball
        self.is_wicket = is_wicket                # whether a wicket fell on this ball

# Creates deliveries with sequential ids.
class DeliveryFactory:
    def __init__(self):
        self.counter = 0  # running id counter across all deliveries created

    def create_delivery(self, runs_scored, delivery_type, is_wicket):
        self.counter += 1  # bump id counter
        return Delivery(f"D{self.counter}", runs_scored, delivery_type, is_wicket)  # e.g. D1


def main():
    factory = DeliveryFactory()
    deliveries = [
        factory.create_delivery(4, DeliveryType.NORMAL, False),
        factory.create_delivery(0, DeliveryType.WIDE, False),
        factory.create_delivery(1, DeliveryType.NO_BALL, False),
        factory.create_delivery(0, DeliveryType.NORMAL, True),
    ]
    for d in deliveries:
        print(f"{d.delivery_id}: runs={d.runs_scored} type={d.delivery_type.name} wicket={str(d.is_wicket).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// The kinds of deliveries that can be bowled.
enum class DeliveryType { NORMAL, WIDE, NO_BALL };

// A single, immutable event describing one ball bowled.
class Delivery {
public:
    string deliveryId;         // unique id, e.g. D1
    int runsScored;               // runs scored off this delivery
    DeliveryType deliveryType;      // normal, wide, or no-ball
    bool isWicket;                    // whether a wicket fell on this ball

    Delivery() {}
    Delivery(string id, int runs, DeliveryType type, bool wicket)
        : deliveryId(id), runsScored(runs), deliveryType(type), isWicket(wicket) {}
    // constructor stores id, runs, type, and wicket flag
};

// Creates deliveries with sequential ids.
class DeliveryFactory {
    int counter = 0; // running id counter across all deliveries created

public:
    Delivery createDelivery(int runsScored, DeliveryType deliveryType, bool isWicket) {
        counter++;                                                            // bump id counter
        return Delivery("D" + to_string(counter), runsScored, deliveryType, isWicket); // e.g. D1
    }
};

string toString(DeliveryType type) {
    if (type == DeliveryType::WIDE) return "WIDE";
    if (type == DeliveryType::NO_BALL) return "NO_BALL";
    return "NORMAL";
}

int main() {
    DeliveryFactory factory;
    vector<Delivery> deliveries = {
        factory.createDelivery(4, DeliveryType::NORMAL, false),
        factory.createDelivery(0, DeliveryType::WIDE, false),
        factory.createDelivery(1, DeliveryType::NO_BALL, false),
        factory.createDelivery(0, DeliveryType::NORMAL, true)
    };
    for (const Delivery& d : deliveries) {
        cout << d.deliveryId << ": runs=" << d.runsScored << " type=" << toString(d.deliveryType) << " wicket=" << (d.isWicket ? "true" : "false") << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        DeliveryFactory factory = new DeliveryFactory();
        Delivery[] deliveries = {
            factory.CreateDelivery(4, DeliveryType.NORMAL, false),
            factory.CreateDelivery(0, DeliveryType.WIDE, false),
            factory.CreateDelivery(1, DeliveryType.NO_BALL, false),
            factory.CreateDelivery(0, DeliveryType.NORMAL, true)
        };
        foreach (Delivery d in deliveries)
        {
            Console.WriteLine(d.GetDeliveryId() + ": runs=" + d.GetRunsScored() + " type=" + d.GetDeliveryType() + " wicket=" + (d.IsWicket() ? "true" : "false"));
        }
    }
}

enum DeliveryType
{
    NORMAL,
    WIDE,
    NO_BALL
}

class Delivery
{
    private readonly string deliveryId;
    private readonly int runsScored;
    private readonly DeliveryType deliveryType;
    private readonly bool isWicket;

    public Delivery(string deliveryId, int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public string GetDeliveryId() { return deliveryId; }
    public int GetRunsScored() { return runsScored; }
    public DeliveryType GetDeliveryType() { return deliveryType; }
    public bool IsWicket() { return isWicket; }
}

class DeliveryFactory
{
    private int counter = 0;

    public Delivery CreateDelivery(int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

```

**go**

```go
package main

import (
	"fmt"
)

type DeliveryType int

const (
	Normal DeliveryType = iota
	Wide
	NoBall
)

func (t DeliveryType) String() string {
	switch t {
	case Wide:
		return "WIDE"
	case NoBall:
		return "NO_BALL"
	default:
		return "NORMAL"
	}
}

type Delivery struct {
	deliveryID   string
	runsScored   int
	deliveryType DeliveryType
	isWicket     bool
}

func NewDelivery(deliveryID string, runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	return &Delivery{deliveryID: deliveryID, runsScored: runsScored, deliveryType: deliveryType, isWicket: isWicket}
}

func (d *Delivery) GetDeliveryID() string         { return d.deliveryID }
func (d *Delivery) GetRunsScored() int            { return d.runsScored }
func (d *Delivery) GetDeliveryType() DeliveryType { return d.deliveryType }
func (d *Delivery) IsWicket() bool                { return d.isWicket }

type DeliveryFactory struct {
	counter int
}

func (f *DeliveryFactory) CreateDelivery(runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	f.counter++
	return NewDelivery(fmt.Sprintf("D%d", f.counter), runsScored, deliveryType, isWicket)
}

func main() {
	factory := &DeliveryFactory{}
	deliveries := []*Delivery{
		factory.CreateDelivery(4, Normal, false),
		factory.CreateDelivery(0, Wide, false),
		factory.CreateDelivery(1, NoBall, false),
		factory.CreateDelivery(0, Normal, true),
	}
	for _, d := range deliveries {
		fmt.Printf("%s: runs=%d type=%s wicket=%t\n", d.GetDeliveryID(), d.GetRunsScored(), d.GetDeliveryType(), d.IsWicket())
	}
}

```

ScoringRuleStrategy, StandardScoringRuleStrategy, MatchState and Innings:

**java**

```java
public class Main {
    public static void main(String[] args) {
        ScoringRuleStrategy rules = new StandardScoringRuleStrategy();
        for (DeliveryType type : DeliveryType.values()) {
            System.out.println(type + ": legal=" + rules.isLegalDelivery(type) + " extras=" + rules.extraRuns(type));
        }

        DeliveryFactory factory = new DeliveryFactory();
        Innings innings = new Innings("I1", "India", "Australia");
        innings.appendDelivery(factory.createDelivery(4, DeliveryType.NORMAL, false));
        innings.appendDelivery(factory.createDelivery(0, DeliveryType.WIDE, false));
        innings.appendDelivery(factory.createDelivery(1, DeliveryType.NORMAL, false));
        System.out.println("Innings " + innings.getInningsId() + " log size=" + innings.getDeliveries().size() + " complete=" + innings.isComplete());
        innings.markComplete();
        System.out.println("Innings " + innings.getInningsId() + " complete=" + innings.isComplete());

        MatchState state = new MatchState(6, 0, 0, 2, 1);
        System.out.println("State: runs=" + state.getTotalRuns() + " wickets=" + state.getWickets() + " overs=" + state.getOversCompleted() + " balls=" + state.getBallsInCurrentOver() + " strike=" + state.getStrikeBatsmanIndex());
    }
}

// Strategy interface: which deliveries are legal, and how many extras they earn.
interface ScoringRuleStrategy {
    boolean isLegalDelivery(DeliveryType type); // counts toward the six balls of an over
    int extraRuns(DeliveryType type);            // extra runs added beyond what was scored off the bat
}

// The standard rules: normal deliveries are legal and add no extras;
// wides and no-balls are illegal and each add exactly one extra run.
class StandardScoringRuleStrategy implements ScoringRuleStrategy {
    @Override
    public boolean isLegalDelivery(DeliveryType type) {
        return type == DeliveryType.NORMAL; // only a normal delivery counts toward the over
    }

    @Override
    public int extraRuns(DeliveryType type) {
        if (type == DeliveryType.WIDE || type == DeliveryType.NO_BALL) return 1; // one extra run
        return 0; // a normal delivery adds no extra beyond what was scored
    }
}

// The derived, computed state of an innings at a point in time.
class MatchState {
    private final int totalRuns;           // runs scored off the bat plus all extras
    private final int wickets;              // wickets fallen so far
    private final int oversCompleted;        // full overs of six legal balls completed
    private final int ballsInCurrentOver;     // legal balls bowled in the over still in progress
    private final int strikeBatsmanIndex;      // which of the two current batsmen is on strike, 0 or 1

    public MatchState(int totalRuns, int wickets, int oversCompleted, int ballsInCurrentOver, int strikeBatsmanIndex) {
        this.totalRuns = totalRuns;                 // store total
        this.wickets = wickets;                       // store wickets
        this.oversCompleted = oversCompleted;           // store overs
        this.ballsInCurrentOver = ballsInCurrentOver;     // store balls in progress
        this.strikeBatsmanIndex = strikeBatsmanIndex;       // store strike index
    }

    public int getTotalRuns() { return totalRuns; }                 // total getter
    public int getWickets() { return wickets; }                       // wickets getter
    public int getOversCompleted() { return oversCompleted; }           // overs getter
    public int getBallsInCurrentOver() { return ballsInCurrentOver; }     // balls-in-over getter
    public int getStrikeBatsmanIndex() { return strikeBatsmanIndex; }       // strike getter
}

// Owns the append-only event log of deliveries for one batting turn.
class Innings {
    private final String inningsId;                                          // unique id
    private final String battingTeam;                                         // team currently batting
    private final String bowlingTeam;                                          // team currently bowling
    private final java.util.List<Delivery> deliveries = new java.util.ArrayList<>(); // append-only event log
    private boolean complete;                                                    // whether the overs limit has been reached

    public Innings(String inningsId, String battingTeam, String bowlingTeam) {
        this.inningsId = inningsId;   // store id
        this.battingTeam = battingTeam; // store batting team
        this.bowlingTeam = bowlingTeam;  // store bowling team
        this.complete = false;            // starts not complete
    }

    public String getInningsId() { return inningsId; }               // id getter
    public java.util.List<Delivery> getDeliveries() { return deliveries; } // log getter
    public void appendDelivery(Delivery delivery) { deliveries.add(delivery); } // append to the log
    public boolean isComplete() { return complete; }                    // complete getter
    public void markComplete() { this.complete = true; }                 // mark complete
}

enum DeliveryType { NORMAL, WIDE, NO_BALL }

class Delivery {
    private final String deliveryId;
    private final int runsScored;
    private final DeliveryType deliveryType;
    private final boolean isWicket;

    public Delivery(String deliveryId, int runsScored, DeliveryType deliveryType, boolean isWicket) {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public String getDeliveryId() { return deliveryId; }
    public int getRunsScored() { return runsScored; }
    public DeliveryType getDeliveryType() { return deliveryType; }
    public boolean isWicket() { return isWicket; }
}

class DeliveryFactory {
    private int counter = 0;

    public Delivery createDelivery(int runsScored, DeliveryType deliveryType, boolean isWicket) {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

```

**python**

```python
from enum import Enum

class DeliveryType(Enum):
    NORMAL = "NORMAL"
    WIDE = "WIDE"
    NO_BALL = "NO_BALL"

class Delivery:
    def __init__(self, delivery_id, runs_scored, delivery_type, is_wicket):
        self.delivery_id = delivery_id
        self.runs_scored = runs_scored
        self.delivery_type = delivery_type
        self.is_wicket = is_wicket

class DeliveryFactory:
    def __init__(self):
        self.counter = 0

    def create_delivery(self, runs_scored, delivery_type, is_wicket):
        self.counter += 1
        return Delivery(f"D{self.counter}", runs_scored, delivery_type, is_wicket)


# Strategy interface: which deliveries are legal, and how many extras they earn.
class ScoringRuleStrategy:
    def is_legal_delivery(self, delivery_type): raise NotImplementedError
    def extra_runs(self, delivery_type): raise NotImplementedError

# The standard rules: normal deliveries are legal and add no extras;
# wides and no-balls are illegal and each add exactly one extra run.
class StandardScoringRuleStrategy(ScoringRuleStrategy):
    def is_legal_delivery(self, delivery_type):
        return delivery_type == DeliveryType.NORMAL  # only a normal delivery counts toward the over

    def extra_runs(self, delivery_type):
        if delivery_type in (DeliveryType.WIDE, DeliveryType.NO_BALL):
            return 1  # one extra run
        return 0  # a normal delivery adds no extra beyond what was scored

# The derived, computed state of an innings at a point in time.
class MatchState:
    def __init__(self, total_runs, wickets, overs_completed, balls_in_current_over, strike_batsman_index):
        self.total_runs = total_runs                  # runs scored off the bat plus all extras
        self.wickets = wickets                          # wickets fallen so far
        self.overs_completed = overs_completed            # full overs of six legal balls completed
        self.balls_in_current_over = balls_in_current_over  # legal balls bowled in the over still in progress
        self.strike_batsman_index = strike_batsman_index      # which of the two current batsmen is on strike, 0 or 1

# Owns the append-only event log of deliveries for one batting turn.
class Innings:
    def __init__(self, innings_id, batting_team, bowling_team):
        self.innings_id = innings_id      # unique id
        self.batting_team = batting_team    # team currently batting
        self.bowling_team = bowling_team      # team currently bowling
        self.deliveries = []                    # append-only event log
        self.complete = False                     # starts not complete

    def append_delivery(self, delivery):
        self.deliveries.append(delivery)  # append to the log

    def mark_complete(self):
        self.complete = True  # mark complete


def main():
    rules = StandardScoringRuleStrategy()
    for delivery_type in DeliveryType:
        print(f"{delivery_type.name}: legal={str(rules.is_legal_delivery(delivery_type)).lower()} extras={rules.extra_runs(delivery_type)}")

    factory = DeliveryFactory()
    innings = Innings("I1", "India", "Australia")
    innings.append_delivery(factory.create_delivery(4, DeliveryType.NORMAL, False))
    innings.append_delivery(factory.create_delivery(0, DeliveryType.WIDE, False))
    innings.append_delivery(factory.create_delivery(1, DeliveryType.NORMAL, False))
    print(f"Innings {innings.innings_id} log size={len(innings.deliveries)} complete={str(innings.complete).lower()}")
    innings.mark_complete()
    print(f"Innings {innings.innings_id} complete={str(innings.complete).lower()}")

    state = MatchState(6, 0, 0, 2, 1)
    print(f"State: runs={state.total_runs} wickets={state.wickets} overs={state.overs_completed} balls={state.balls_in_current_over} strike={state.strike_batsman_index}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

enum class DeliveryType { NORMAL, WIDE, NO_BALL };

class Delivery {
public:
    string deliveryId;
    int runsScored;
    DeliveryType deliveryType;
    bool isWicket;

    Delivery() {}
    Delivery(string id, int runs, DeliveryType type, bool wicket)
        : deliveryId(id), runsScored(runs), deliveryType(type), isWicket(wicket) {}
};

class DeliveryFactory {
    int counter = 0;

public:
    Delivery createDelivery(int runsScored, DeliveryType deliveryType, bool isWicket) {
        counter++;
        return Delivery("D" + to_string(counter), runsScored, deliveryType, isWicket);
    }
};

string toString(DeliveryType type) {
    if (type == DeliveryType::WIDE) return "WIDE";
    if (type == DeliveryType::NO_BALL) return "NO_BALL";
    return "NORMAL";
}

// Strategy interface: which deliveries are legal, and how many extras they earn.
class ScoringRuleStrategy {
public:
    virtual bool isLegalDelivery(DeliveryType type) = 0;
    virtual int extraRuns(DeliveryType type) = 0;
    virtual ~ScoringRuleStrategy() {}
};

// The standard rules: normal deliveries are legal and add no extras;
// wides and no-balls are illegal and each add exactly one extra run.
class StandardScoringRuleStrategy : public ScoringRuleStrategy {
public:
    bool isLegalDelivery(DeliveryType type) override {
        return type == DeliveryType::NORMAL; // only a normal delivery counts toward the over
    }

    int extraRuns(DeliveryType type) override {
        if (type == DeliveryType::WIDE || type == DeliveryType::NO_BALL) return 1; // one extra run
        return 0; // a normal delivery adds no extra beyond what was scored
    }
};

// The derived, computed state of an innings at a point in time.
class MatchState {
public:
    int totalRuns;            // runs scored off the bat plus all extras
    int wickets;                 // wickets fallen so far
    int oversCompleted;             // full overs of six legal balls completed
    int ballsInCurrentOver;            // legal balls bowled in the over still in progress
    int strikeBatsmanIndex;               // which of the two current batsmen is on strike, 0 or 1

    MatchState() : totalRuns(0), wickets(0), oversCompleted(0), ballsInCurrentOver(0), strikeBatsmanIndex(0) {}
    MatchState(int runs, int w, int overs, int balls, int strike)
        : totalRuns(runs), wickets(w), oversCompleted(overs), ballsInCurrentOver(balls), strikeBatsmanIndex(strike) {}
    // constructor stores every derived field
};

// Owns the append-only event log of deliveries for one batting turn.
class Innings {
public:
    string inningsId;        // unique id
    string battingTeam;         // team currently batting
    string bowlingTeam;            // team currently bowling
    vector<Delivery> deliveries;      // append-only event log
    bool complete;                       // whether the overs limit has been reached

    Innings() : complete(false) {}
    Innings(string id, string batting, string bowling)
        : inningsId(id), battingTeam(batting), bowlingTeam(bowling), complete(false) {}
    // constructor stores id, teams; starts with an empty log and not complete

    void appendDelivery(Delivery delivery) { deliveries.push_back(delivery); } // append to the log
    void markComplete() { complete = true; } // mark complete
};

int main() {
    StandardScoringRuleStrategy rules;
    vector<DeliveryType> types = {DeliveryType::NORMAL, DeliveryType::WIDE, DeliveryType::NO_BALL};
    for (DeliveryType type : types) {
        cout << toString(type) << ": legal=" << (rules.isLegalDelivery(type) ? "true" : "false") << " extras=" << rules.extraRuns(type) << endl;
    }

    DeliveryFactory factory;
    Innings innings("I1", "India", "Australia");
    innings.appendDelivery(factory.createDelivery(4, DeliveryType::NORMAL, false));
    innings.appendDelivery(factory.createDelivery(0, DeliveryType::WIDE, false));
    innings.appendDelivery(factory.createDelivery(1, DeliveryType::NORMAL, false));
    cout << "Innings " << innings.inningsId << " log size=" << innings.deliveries.size() << " complete=" << (innings.complete ? "true" : "false") << endl;
    innings.markComplete();
    cout << "Innings " << innings.inningsId << " complete=" << (innings.complete ? "true" : "false") << endl;

    MatchState state(6, 0, 0, 2, 1);
    cout << "State: runs=" << state.totalRuns << " wickets=" << state.wickets << " overs=" << state.oversCompleted << " balls=" << state.ballsInCurrentOver << " strike=" << state.strikeBatsmanIndex << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static string Flag(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        ScoringRuleStrategy rules = new StandardScoringRuleStrategy();
        DeliveryType[] types = { DeliveryType.NORMAL, DeliveryType.WIDE, DeliveryType.NO_BALL };
        foreach (DeliveryType type in types)
        {
            Console.WriteLine(type + ": legal=" + Flag(rules.IsLegalDelivery(type)) + " extras=" + rules.ExtraRuns(type));
        }

        DeliveryFactory factory = new DeliveryFactory();
        Innings innings = new Innings("I1", "India", "Australia");
        innings.AppendDelivery(factory.CreateDelivery(4, DeliveryType.NORMAL, false));
        innings.AppendDelivery(factory.CreateDelivery(0, DeliveryType.WIDE, false));
        innings.AppendDelivery(factory.CreateDelivery(1, DeliveryType.NORMAL, false));
        Console.WriteLine("Innings " + innings.GetInningsId() + " log size=" + innings.GetDeliveries().Count + " complete=" + Flag(innings.IsComplete()));
        innings.MarkComplete();
        Console.WriteLine("Innings " + innings.GetInningsId() + " complete=" + Flag(innings.IsComplete()));

        MatchState state = new MatchState(6, 0, 0, 2, 1);
        Console.WriteLine("State: runs=" + state.GetTotalRuns() + " wickets=" + state.GetWickets() + " overs=" + state.GetOversCompleted() + " balls=" + state.GetBallsInCurrentOver() + " strike=" + state.GetStrikeBatsmanIndex());
    }
}

interface ScoringRuleStrategy
{
    bool IsLegalDelivery(DeliveryType type);
    int ExtraRuns(DeliveryType type);
}

class StandardScoringRuleStrategy : ScoringRuleStrategy
{
    public bool IsLegalDelivery(DeliveryType type)
    {
        return type == DeliveryType.NORMAL;
    }

    public int ExtraRuns(DeliveryType type)
    {
        if (type == DeliveryType.WIDE || type == DeliveryType.NO_BALL) return 1;
        return 0;
    }
}

class MatchState
{
    private readonly int totalRuns;
    private readonly int wickets;
    private readonly int oversCompleted;
    private readonly int ballsInCurrentOver;
    private readonly int strikeBatsmanIndex;

    public MatchState(int totalRuns, int wickets, int oversCompleted, int ballsInCurrentOver, int strikeBatsmanIndex)
    {
        this.totalRuns = totalRuns;
        this.wickets = wickets;
        this.oversCompleted = oversCompleted;
        this.ballsInCurrentOver = ballsInCurrentOver;
        this.strikeBatsmanIndex = strikeBatsmanIndex;
    }

    public int GetTotalRuns() { return totalRuns; }
    public int GetWickets() { return wickets; }
    public int GetOversCompleted() { return oversCompleted; }
    public int GetBallsInCurrentOver() { return ballsInCurrentOver; }
    public int GetStrikeBatsmanIndex() { return strikeBatsmanIndex; }
}

class Innings
{
    private readonly string inningsId;
    private readonly string battingTeam;
    private readonly string bowlingTeam;
    private readonly List<Delivery> deliveries = new List<Delivery>();
    private bool complete;

    public Innings(string inningsId, string battingTeam, string bowlingTeam)
    {
        this.inningsId = inningsId;
        this.battingTeam = battingTeam;
        this.bowlingTeam = bowlingTeam;
        this.complete = false;
    }

    public string GetInningsId() { return inningsId; }
    public List<Delivery> GetDeliveries() { return deliveries; }
    public void AppendDelivery(Delivery delivery) { deliveries.Add(delivery); }
    public bool IsComplete() { return complete; }
    public void MarkComplete() { complete = true; }
}

enum DeliveryType
{
    NORMAL,
    WIDE,
    NO_BALL
}

class Delivery
{
    private readonly string deliveryId;
    private readonly int runsScored;
    private readonly DeliveryType deliveryType;
    private readonly bool isWicket;

    public Delivery(string deliveryId, int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public string GetDeliveryId() { return deliveryId; }
    public int GetRunsScored() { return runsScored; }
    public DeliveryType GetDeliveryType() { return deliveryType; }
    public bool IsWicket() { return isWicket; }
}

class DeliveryFactory
{
    private int counter = 0;

    public Delivery CreateDelivery(int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

```

**go**

```go
package main

import (
	"fmt"
)

type ScoringRuleStrategy interface {
	IsLegalDelivery(t DeliveryType) bool
	ExtraRuns(t DeliveryType) int
}

type StandardScoringRuleStrategy struct{}

func (s StandardScoringRuleStrategy) IsLegalDelivery(t DeliveryType) bool {
	return t == Normal
}

func (s StandardScoringRuleStrategy) ExtraRuns(t DeliveryType) int {
	if t == Wide || t == NoBall {
		return 1
	}
	return 0
}

type MatchState struct {
	totalRuns          int
	wickets            int
	oversCompleted     int
	ballsInCurrentOver int
	strikeBatsmanIndex int
}

func NewMatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeBatsmanIndex int) *MatchState {
	return &MatchState{
		totalRuns:          totalRuns,
		wickets:            wickets,
		oversCompleted:     oversCompleted,
		ballsInCurrentOver: ballsInCurrentOver,
		strikeBatsmanIndex: strikeBatsmanIndex,
	}
}

func (m *MatchState) GetTotalRuns() int          { return m.totalRuns }
func (m *MatchState) GetWickets() int            { return m.wickets }
func (m *MatchState) GetOversCompleted() int     { return m.oversCompleted }
func (m *MatchState) GetBallsInCurrentOver() int { return m.ballsInCurrentOver }
func (m *MatchState) GetStrikeBatsmanIndex() int { return m.strikeBatsmanIndex }

type Innings struct {
	inningsID   string
	battingTeam string
	bowlingTeam string
	deliveries  []*Delivery
	complete    bool
}

func NewInnings(inningsID, battingTeam, bowlingTeam string) *Innings {
	return &Innings{inningsID: inningsID, battingTeam: battingTeam, bowlingTeam: bowlingTeam}
}

func (i *Innings) GetInningsID() string              { return i.inningsID }
func (i *Innings) GetDeliveries() []*Delivery        { return i.deliveries }
func (i *Innings) AppendDelivery(delivery *Delivery) { i.deliveries = append(i.deliveries, delivery) }
func (i *Innings) IsComplete() bool                  { return i.complete }
func (i *Innings) MarkComplete()                     { i.complete = true }

type DeliveryType int

const (
	Normal DeliveryType = iota
	Wide
	NoBall
)

func (t DeliveryType) String() string {
	switch t {
	case Wide:
		return "WIDE"
	case NoBall:
		return "NO_BALL"
	default:
		return "NORMAL"
	}
}

type Delivery struct {
	deliveryID   string
	runsScored   int
	deliveryType DeliveryType
	isWicket     bool
}

func NewDelivery(deliveryID string, runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	return &Delivery{deliveryID: deliveryID, runsScored: runsScored, deliveryType: deliveryType, isWicket: isWicket}
}

func (d *Delivery) GetDeliveryID() string         { return d.deliveryID }
func (d *Delivery) GetRunsScored() int            { return d.runsScored }
func (d *Delivery) GetDeliveryType() DeliveryType { return d.deliveryType }
func (d *Delivery) IsWicket() bool                { return d.isWicket }

type DeliveryFactory struct {
	counter int
}

func (f *DeliveryFactory) CreateDelivery(runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	f.counter++
	return NewDelivery(fmt.Sprintf("D%d", f.counter), runsScored, deliveryType, isWicket)
}

func main() {
	var rules ScoringRuleStrategy = StandardScoringRuleStrategy{}
	for _, t := range []DeliveryType{Normal, Wide, NoBall} {
		fmt.Printf("%s: legal=%t extras=%d\n", t, rules.IsLegalDelivery(t), rules.ExtraRuns(t))
	}

	factory := &DeliveryFactory{}
	innings := NewInnings("I1", "India", "Australia")
	innings.AppendDelivery(factory.CreateDelivery(4, Normal, false))
	innings.AppendDelivery(factory.CreateDelivery(0, Wide, false))
	innings.AppendDelivery(factory.CreateDelivery(1, Normal, false))
	fmt.Printf("Innings %s log size=%d complete=%t\n", innings.GetInningsID(), len(innings.GetDeliveries()), innings.IsComplete())
	innings.MarkComplete()
	fmt.Printf("Innings %s complete=%t\n", innings.GetInningsID(), innings.IsComplete())

	state := NewMatchState(6, 0, 0, 2, 1)
	fmt.Printf("State: runs=%d wickets=%d overs=%d balls=%d strike=%d\n", state.GetTotalRuns(), state.GetWickets(), state.GetOversCompleted(), state.GetBallsInCurrentOver(), state.GetStrikeBatsmanIndex())
}

```

MatchObserver, ConsoleMatchObserver and MatchService, including the log-replay derivation:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MatchService service = new MatchService(new StandardScoringRuleStrategy(), 1);
        service.addObserver(new ConsoleMatchObserver());
        DeliveryFactory factory = new DeliveryFactory();
        service.addInnings(new Innings("I1", "India", "Australia"));
        service.addInnings(new Innings("I2", "Australia", "India"));

        service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 0, DeliveryType.WIDE, false, factory);
        service.recordDelivery("I1", 4, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 0, DeliveryType.NORMAL, true, factory);
        service.recordDelivery("I1", 2, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 3, DeliveryType.NORMAL, false, factory);
        MatchState state = service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        System.out.println("State: runs=" + state.getTotalRuns() + " wickets=" + state.getWickets() + " overs=" + state.getOversCompleted() + " balls=" + state.getBallsInCurrentOver() + " strike=" + state.getStrikeBatsmanIndex());

        try {
            service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        } catch (InningsCompleteException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
        try {
            service.recordDelivery("I2", -1, DeliveryType.NORMAL, false, factory);
        } catch (InvalidDeliveryException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
        try {
            service.getCurrentState("I9");
        } catch (InvalidInningsException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

// Observer interface: reacts to key scoring events.
interface MatchObserver {
    void onDeliveryRecorded(Delivery delivery);   // a new delivery was appended
    void onWicketFallen(String inningsId);          // a wicket just fell
    void onOverCompleted(String inningsId);           // six legal balls just completed
    void onInningsCompleted(String inningsId);          // the overs limit was just reached
}

// Simple observer that prints events to the console.
class ConsoleMatchObserver implements MatchObserver {
    @Override
    public void onDeliveryRecorded(Delivery delivery) {
        System.out.println("Delivery " + delivery.getDeliveryId() + " recorded: " + delivery.getRunsScored() + " runs, " + delivery.getDeliveryType());
    }

    @Override
    public void onWicketFallen(String inningsId) {
        System.out.println("Wicket fallen in innings " + inningsId);
    }

    @Override
    public void onOverCompleted(String inningsId) {
        System.out.println("Over completed in innings " + inningsId);
    }

    @Override
    public void onInningsCompleted(String inningsId) {
        System.out.println("Innings " + inningsId + " completed, overs limit reached");
    }
}

// Custom exceptions for the realistic failure modes.
class InningsCompleteException extends RuntimeException {
    public InningsCompleteException(String msg) { super(msg); }
}
class InvalidDeliveryException extends RuntimeException {
    public InvalidDeliveryException(String msg) { super(msg); }
}
class InvalidInningsException extends RuntimeException {
    public InvalidInningsException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class MatchService {
    private final java.util.Map<String, Innings> innings = new java.util.HashMap<>(); // inningsId -> Innings
    private final ScoringRuleStrategy scoringRuleStrategy; // pluggable rules
    private final java.util.List<MatchObserver> observers = new java.util.ArrayList<>(); // listeners
    private final int oversLimit; // legal balls limit divided by six for this innings

    public MatchService(ScoringRuleStrategy scoringRuleStrategy, int oversLimit) {
        this.scoringRuleStrategy = scoringRuleStrategy; // store chosen rules
        this.oversLimit = oversLimit;                     // store overs limit
    }

    public void addInnings(Innings inn) { innings.put(inn.getInningsId(), inn); } // register an innings
    public void addObserver(MatchObserver observer) { observers.add(observer); }    // register a listener

    // Replays the entire delivery log to derive the current state, from scratch every time.
    public MatchState getCurrentState(String inningsId) {
        Innings inn = innings.get(inningsId);           // look up innings
        if (inn == null) throw new InvalidInningsException("Unknown innings: " + inningsId);
        int totalRuns = 0;                                 // running total across the whole replay
        int wickets = 0;                                     // running wicket count
        int legalBalls = 0;                                    // legal balls bowled so far
        int strikeIndex = 0;                                     // which batsman is on strike, 0 or 1
        for (Delivery d : inn.getDeliveries()) {                  // replay every event in order
            totalRuns += d.getRunsScored();                          // add runs scored off the bat
            totalRuns += scoringRuleStrategy.extraRuns(d.getDeliveryType()); // add any extras
            if (d.isWicket()) wickets++;                                // count a wicket
            boolean legal = scoringRuleStrategy.isLegalDelivery(d.getDeliveryType()); // legal or an extra
            if (legal) {                                                    // only legal balls affect over progress
                legalBalls++;                                                  // one more legal ball bowled
                if (d.getRunsScored() % 2 == 1) strikeIndex = 1-strikeIndex;   // odd runs rotate strike
                if (legalBalls % 6 == 0) strikeIndex = 1-strikeIndex;            // end of over also rotates strike
            }
        }
        int oversCompleted = legalBalls / 6;               // full overs completed
        int ballsInCurrentOver = legalBalls % 6;             // legal balls into the current, unfinished over
        return new MatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex); // derived result
    }

    // Appends a new delivery, enforcing the overs limit, and returns the freshly derived state.
    public synchronized MatchState recordDelivery(String inningsId, int runsScored, DeliveryType type, boolean isWicket, DeliveryFactory factory) {
        Innings inn = innings.get(inningsId);                  // look up innings
        if (inn == null) throw new InvalidInningsException("Unknown innings: " + inningsId);
        if (inn.isComplete()) {                                    // overs limit already reached
            throw new InningsCompleteException("Innings " + inningsId + " is already complete");
        }
        if (runsScored < 0) throw new InvalidDeliveryException("Runs scored cannot be negative"); // guard bad input
        Delivery delivery = factory.createDelivery(runsScored, type, isWicket); // build the event
        inn.appendDelivery(delivery);                                             // append it to the log
        for (MatchObserver obs : observers) obs.onDeliveryRecorded(delivery);       // notify
        if (isWicket) { for (MatchObserver obs : observers) obs.onWicketFallen(inningsId); } // notify wicket
        MatchState state = getCurrentState(inningsId);                              // replay to derive fresh state
        if (scoringRuleStrategy.isLegalDelivery(type) && state.getBallsInCurrentOver() == 0 && state.getOversCompleted() > 0) {
            for (MatchObserver obs : observers) obs.onOverCompleted(inningsId);        // notify over completion
        }
        if (state.getOversCompleted() >= oversLimit) {                                // overs limit just reached
            inn.markComplete();                                                          // mark innings complete
            for (MatchObserver obs : observers) obs.onInningsCompleted(inningsId);          // notify
        }
        return state; // hand back the freshly derived state
    }
}

enum DeliveryType { NORMAL, WIDE, NO_BALL }

class Delivery {
    private final String deliveryId;
    private final int runsScored;
    private final DeliveryType deliveryType;
    private final boolean isWicket;

    public Delivery(String deliveryId, int runsScored, DeliveryType deliveryType, boolean isWicket) {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public String getDeliveryId() { return deliveryId; }
    public int getRunsScored() { return runsScored; }
    public DeliveryType getDeliveryType() { return deliveryType; }
    public boolean isWicket() { return isWicket; }
}

class DeliveryFactory {
    private int counter = 0;

    public Delivery createDelivery(int runsScored, DeliveryType deliveryType, boolean isWicket) {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

interface ScoringRuleStrategy {
    boolean isLegalDelivery(DeliveryType type);
    int extraRuns(DeliveryType type);
}

class StandardScoringRuleStrategy implements ScoringRuleStrategy {
    @Override
    public boolean isLegalDelivery(DeliveryType type) {
        return type == DeliveryType.NORMAL;
    }

    @Override
    public int extraRuns(DeliveryType type) {
        if (type == DeliveryType.WIDE || type == DeliveryType.NO_BALL) return 1;
        return 0;
    }
}

class MatchState {
    private final int totalRuns;
    private final int wickets;
    private final int oversCompleted;
    private final int ballsInCurrentOver;
    private final int strikeBatsmanIndex;

    public MatchState(int totalRuns, int wickets, int oversCompleted, int ballsInCurrentOver, int strikeBatsmanIndex) {
        this.totalRuns = totalRuns;
        this.wickets = wickets;
        this.oversCompleted = oversCompleted;
        this.ballsInCurrentOver = ballsInCurrentOver;
        this.strikeBatsmanIndex = strikeBatsmanIndex;
    }

    public int getTotalRuns() { return totalRuns; }
    public int getWickets() { return wickets; }
    public int getOversCompleted() { return oversCompleted; }
    public int getBallsInCurrentOver() { return ballsInCurrentOver; }
    public int getStrikeBatsmanIndex() { return strikeBatsmanIndex; }
}

class Innings {
    private final String inningsId;
    private final String battingTeam;
    private final String bowlingTeam;
    private final List<Delivery> deliveries = new ArrayList<>();
    private boolean complete;

    public Innings(String inningsId, String battingTeam, String bowlingTeam) {
        this.inningsId = inningsId;
        this.battingTeam = battingTeam;
        this.bowlingTeam = bowlingTeam;
        this.complete = false;
    }

    public String getInningsId() { return inningsId; }
    public List<Delivery> getDeliveries() { return deliveries; }
    public void appendDelivery(Delivery delivery) { deliveries.add(delivery); }
    public boolean isComplete() { return complete; }
    public void markComplete() { this.complete = true; }
}

```

**python**

```python
from enum import Enum

class DeliveryType(Enum):
    NORMAL = "NORMAL"
    WIDE = "WIDE"
    NO_BALL = "NO_BALL"

class Delivery:
    def __init__(self, delivery_id, runs_scored, delivery_type, is_wicket):
        self.delivery_id = delivery_id
        self.runs_scored = runs_scored
        self.delivery_type = delivery_type
        self.is_wicket = is_wicket

class DeliveryFactory:
    def __init__(self):
        self.counter = 0

    def create_delivery(self, runs_scored, delivery_type, is_wicket):
        self.counter += 1
        return Delivery(f"D{self.counter}", runs_scored, delivery_type, is_wicket)


class ScoringRuleStrategy:
    def is_legal_delivery(self, delivery_type): raise NotImplementedError
    def extra_runs(self, delivery_type): raise NotImplementedError

class StandardScoringRuleStrategy(ScoringRuleStrategy):
    def is_legal_delivery(self, delivery_type):
        return delivery_type == DeliveryType.NORMAL

    def extra_runs(self, delivery_type):
        if delivery_type in (DeliveryType.WIDE, DeliveryType.NO_BALL):
            return 1
        return 0

class MatchState:
    def __init__(self, total_runs, wickets, overs_completed, balls_in_current_over, strike_batsman_index):
        self.total_runs = total_runs
        self.wickets = wickets
        self.overs_completed = overs_completed
        self.balls_in_current_over = balls_in_current_over
        self.strike_batsman_index = strike_batsman_index

class Innings:
    def __init__(self, innings_id, batting_team, bowling_team):
        self.innings_id = innings_id
        self.batting_team = batting_team
        self.bowling_team = bowling_team
        self.deliveries = []
        self.complete = False

    def append_delivery(self, delivery):
        self.deliveries.append(delivery)

    def mark_complete(self):
        self.complete = True


# Observer interface: reacts to key scoring events.
class MatchObserver:
    def on_delivery_recorded(self, delivery): raise NotImplementedError
    def on_wicket_fallen(self, innings_id): raise NotImplementedError
    def on_over_completed(self, innings_id): raise NotImplementedError
    def on_innings_completed(self, innings_id): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleMatchObserver(MatchObserver):
    def on_delivery_recorded(self, delivery):
        print(f"Delivery {delivery.delivery_id} recorded: {delivery.runs_scored} runs, {delivery.delivery_type.name}")

    def on_wicket_fallen(self, innings_id):
        print(f"Wicket fallen in innings {innings_id}")

    def on_over_completed(self, innings_id):
        print(f"Over completed in innings {innings_id}")

    def on_innings_completed(self, innings_id):
        print(f"Innings {innings_id} completed, overs limit reached")

# Custom exceptions for the realistic failure modes.
class InningsCompleteException(Exception): pass
class InvalidDeliveryException(Exception): pass
class InvalidInningsException(Exception): pass

# The core orchestrator tying every piece together.
class MatchService:
    def __init__(self, scoring_rule_strategy, overs_limit):
        self.innings = {}                          # inningsId -> Innings
        self.scoring_rule_strategy = scoring_rule_strategy  # pluggable rules
        self.observers = []                           # listeners
        self.overs_limit = overs_limit                  # legal balls limit divided by six for this innings

    def add_innings(self, inn):
        self.innings[inn.innings_id] = inn  # register an innings

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def get_current_state(self, innings_id):
        inn = self.innings.get(innings_id)  # look up innings
        if inn is None:
            raise InvalidInningsException(f"Unknown innings: {innings_id}")
        total_runs = 0     # running total across the whole replay
        wickets = 0          # running wicket count
        legal_balls = 0        # legal balls bowled so far
        strike_index = 0         # which batsman is on strike, 0 or 1
        for d in inn.deliveries:   # replay every event in order
            total_runs += d.runs_scored  # add runs scored off the bat
            total_runs += self.scoring_rule_strategy.extra_runs(d.delivery_type)  # add any extras
            if d.is_wicket:
                wickets += 1  # count a wicket
            legal = self.scoring_rule_strategy.is_legal_delivery(d.delivery_type)  # legal or an extra
            if legal:  # only legal balls affect over progress
                legal_balls += 1  # one more legal ball bowled
                if d.runs_scored % 2 == 1:
                    strike_index = 1-strike_index  # odd runs rotate strike
                if legal_balls % 6 == 0:
                    strike_index = 1-strike_index  # end of over also rotates strike
        overs_completed = legal_balls // 6       # full overs completed
        balls_in_current_over = legal_balls % 6    # legal balls into the current, unfinished over
        return MatchState(total_runs, wickets, overs_completed, balls_in_current_over, strike_index)  # derived result

    def record_delivery(self, innings_id, runs_scored, delivery_type, is_wicket, factory):
        inn = self.innings.get(innings_id)  # look up innings
        if inn is None:
            raise InvalidInningsException(f"Unknown innings: {innings_id}")
        if inn.complete:  # overs limit already reached
            raise InningsCompleteException(f"Innings {innings_id} is already complete")
        if runs_scored < 0:
            raise InvalidDeliveryException("Runs scored cannot be negative")  # guard bad input
        delivery = factory.create_delivery(runs_scored, delivery_type, is_wicket)  # build the event
        inn.append_delivery(delivery)  # append it to the log
        for obs in self.observers:
            obs.on_delivery_recorded(delivery)  # notify
        if is_wicket:
            for obs in self.observers:
                obs.on_wicket_fallen(innings_id)  # notify wicket
        state = self.get_current_state(innings_id)  # replay to derive fresh state
        if self.scoring_rule_strategy.is_legal_delivery(delivery_type) and state.balls_in_current_over == 0 and state.overs_completed > 0:
            for obs in self.observers:
                obs.on_over_completed(innings_id)  # notify over completion
        if state.overs_completed >= self.overs_limit:  # overs limit just reached
            inn.mark_complete()  # mark innings complete
            for obs in self.observers:
                obs.on_innings_completed(innings_id)  # notify
        return state  # hand back the freshly derived state


def main():
    service = MatchService(StandardScoringRuleStrategy(), 1)
    service.add_observer(ConsoleMatchObserver())
    factory = DeliveryFactory()
    service.add_innings(Innings("I1", "India", "Australia"))
    service.add_innings(Innings("I2", "Australia", "India"))

    service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 0, DeliveryType.WIDE, False, factory)
    service.record_delivery("I1", 4, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 0, DeliveryType.NORMAL, True, factory)
    service.record_delivery("I1", 2, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 3, DeliveryType.NORMAL, False, factory)
    state = service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    print(f"State: runs={state.total_runs} wickets={state.wickets} overs={state.overs_completed} balls={state.balls_in_current_over} strike={state.strike_batsman_index}")

    try:
        service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    except InningsCompleteException as e:
        print(f"Rejected: {e}")
    try:
        service.record_delivery("I2", -1, DeliveryType.NORMAL, False, factory)
    except InvalidDeliveryException as e:
        print(f"Rejected: {e}")
    try:
        service.get_current_state("I9")
    except InvalidInningsException as e:
        print(f"Rejected: {e}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <stdexcept>
using namespace std;

enum class DeliveryType { NORMAL, WIDE, NO_BALL };

class Delivery {
public:
    string deliveryId;
    int runsScored;
    DeliveryType deliveryType;
    bool isWicket;

    Delivery() {}
    Delivery(string id, int runs, DeliveryType type, bool wicket)
        : deliveryId(id), runsScored(runs), deliveryType(type), isWicket(wicket) {}
};

class DeliveryFactory {
    int counter = 0;

public:
    Delivery createDelivery(int runsScored, DeliveryType deliveryType, bool isWicket) {
        counter++;
        return Delivery("D" + to_string(counter), runsScored, deliveryType, isWicket);
    }
};

string toString(DeliveryType type) {
    if (type == DeliveryType::WIDE) return "WIDE";
    if (type == DeliveryType::NO_BALL) return "NO_BALL";
    return "NORMAL";
}

class ScoringRuleStrategy {
public:
    virtual bool isLegalDelivery(DeliveryType type) = 0;
    virtual int extraRuns(DeliveryType type) = 0;
    virtual ~ScoringRuleStrategy() {}
};

class StandardScoringRuleStrategy : public ScoringRuleStrategy {
public:
    bool isLegalDelivery(DeliveryType type) override {
        return type == DeliveryType::NORMAL;
    }

    int extraRuns(DeliveryType type) override {
        if (type == DeliveryType::WIDE || type == DeliveryType::NO_BALL) return 1;
        return 0;
    }
};

class MatchState {
public:
    int totalRuns;
    int wickets;
    int oversCompleted;
    int ballsInCurrentOver;
    int strikeBatsmanIndex;

    MatchState() : totalRuns(0), wickets(0), oversCompleted(0), ballsInCurrentOver(0), strikeBatsmanIndex(0) {}
    MatchState(int runs, int w, int overs, int balls, int strike)
        : totalRuns(runs), wickets(w), oversCompleted(overs), ballsInCurrentOver(balls), strikeBatsmanIndex(strike) {}
};

class Innings {
public:
    string inningsId;
    string battingTeam;
    string bowlingTeam;
    vector<Delivery> deliveries;
    bool complete;

    Innings() : complete(false) {}
    Innings(string id, string batting, string bowling)
        : inningsId(id), battingTeam(batting), bowlingTeam(bowling), complete(false) {}

    void appendDelivery(Delivery delivery) { deliveries.push_back(delivery); }
    void markComplete() { complete = true; }
};

// Observer interface: reacts to key scoring events.
class MatchObserver {
public:
    virtual void onDeliveryRecorded(const Delivery& delivery) = 0;
    virtual void onWicketFallen(const string& inningsId) = 0;
    virtual void onOverCompleted(const string& inningsId) = 0;
    virtual void onInningsCompleted(const string& inningsId) = 0;
    virtual ~MatchObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleMatchObserver : public MatchObserver {
public:
    void onDeliveryRecorded(const Delivery& delivery) override {
        cout << "Delivery " << delivery.deliveryId << " recorded: " << delivery.runsScored << " runs, " << toString(delivery.deliveryType) << endl;
    }
    void onWicketFallen(const string& inningsId) override {
        cout << "Wicket fallen in innings " << inningsId << endl;
    }
    void onOverCompleted(const string& inningsId) override {
        cout << "Over completed in innings " << inningsId << endl;
    }
    void onInningsCompleted(const string& inningsId) override {
        cout << "Innings " << inningsId << " completed, overs limit reached" << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class InningsCompleteException : public runtime_error {
public: InningsCompleteException(const string& msg) : runtime_error(msg) {}
};
class InvalidDeliveryException : public runtime_error {
public: InvalidDeliveryException(const string& msg) : runtime_error(msg) {}
};
class InvalidInningsException : public runtime_error {
public: InvalidInningsException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class MatchService {
    map<string, Innings> innings;                      // inningsId -> Innings
    shared_ptr<ScoringRuleStrategy> scoringRuleStrategy;  // pluggable rules
    vector<shared_ptr<MatchObserver>> observers;           // listeners
    int oversLimit;                                          // legal balls limit divided by six for this innings

public:
    MatchService(shared_ptr<ScoringRuleStrategy> strategy, int limit)
        : scoringRuleStrategy(strategy), oversLimit(limit) {}

    void addInnings(Innings inn) { innings.insert({inn.inningsId, inn}); } // register an innings
    void addObserver(shared_ptr<MatchObserver> observer) { observers.push_back(observer); } // register a listener

    MatchState getCurrentState(string inningsId) {
        auto it = innings.find(inningsId);            // look up innings
        if (it == innings.end()) throw InvalidInningsException("Unknown innings: " + inningsId);
        Innings& inn = it->second;
        int totalRuns = 0;                               // running total across the whole replay
        int wickets = 0;                                    // running wicket count
        int legalBalls = 0;                                    // legal balls bowled so far
        int strikeIndex = 0;                                     // which batsman is on strike, 0 or 1
        for (auto& d : inn.deliveries) {                          // replay every event in order
            totalRuns += d.runsScored;                                // add runs scored off the bat
            totalRuns += scoringRuleStrategy->extraRuns(d.deliveryType); // add any extras
            if (d.isWicket) wickets++;                                   // count a wicket
            bool legal = scoringRuleStrategy->isLegalDelivery(d.deliveryType); // legal or an extra
            if (legal) {                                                   // only legal balls affect over progress
                legalBalls++;                                                // one more legal ball bowled
                if (d.runsScored % 2 == 1) strikeIndex = 1-strikeIndex;         // odd runs rotate strike
                if (legalBalls % 6 == 0) strikeIndex = 1-strikeIndex;             // end of over also rotates strike
            }
        }
        int oversCompleted = legalBalls / 6;               // full overs completed
        int ballsInCurrentOver = legalBalls % 6;             // legal balls into the current, unfinished over
        return MatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex); // derived result
    }

    MatchState recordDelivery(string inningsId, int runsScored, DeliveryType type, bool isWicket, DeliveryFactory& factory) {
        auto it = innings.find(inningsId);                  // look up innings
        if (it == innings.end()) throw InvalidInningsException("Unknown innings: " + inningsId);
        Innings& inn = it->second;
        if (inn.complete) {                                    // overs limit already reached
            throw InningsCompleteException("Innings " + inningsId + " is already complete");
        }
        if (runsScored < 0) throw InvalidDeliveryException("Runs scored cannot be negative"); // guard bad input
        Delivery delivery = factory.createDelivery(runsScored, type, isWicket); // build the event
        inn.appendDelivery(delivery);                                             // append it to the log
        for (auto& obs : observers) obs->onDeliveryRecorded(delivery);              // notify
        if (isWicket) { for (auto& obs : observers) obs->onWicketFallen(inningsId); } // notify wicket
        MatchState state = getCurrentState(inningsId);                                // replay to derive fresh state
        if (scoringRuleStrategy->isLegalDelivery(type) && state.ballsInCurrentOver == 0 && state.oversCompleted > 0) {
            for (auto& obs : observers) obs->onOverCompleted(inningsId);                // notify over completion
        }
        if (state.oversCompleted >= oversLimit) {                                       // overs limit just reached
            inn.markComplete();                                                           // mark innings complete
            for (auto& obs : observers) obs->onInningsCompleted(inningsId);                 // notify
        }
        return state; // hand back the freshly derived state
    }
};

int main() {
    MatchService service(make_shared<StandardScoringRuleStrategy>(), 1);
    service.addObserver(make_shared<ConsoleMatchObserver>());
    DeliveryFactory factory;
    service.addInnings(Innings("I1", "India", "Australia"));
    service.addInnings(Innings("I2", "Australia", "India"));

    service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 0, DeliveryType::WIDE, false, factory);
    service.recordDelivery("I1", 4, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 0, DeliveryType::NORMAL, true, factory);
    service.recordDelivery("I1", 2, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 3, DeliveryType::NORMAL, false, factory);
    MatchState state = service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    cout << "State: runs=" << state.totalRuns << " wickets=" << state.wickets << " overs=" << state.oversCompleted << " balls=" << state.ballsInCurrentOver << " strike=" << state.strikeBatsmanIndex << endl;

    try {
        service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    } catch (InningsCompleteException& e) {
        cout << "Rejected: " << e.what() << endl;
    }
    try {
        service.recordDelivery("I2", -1, DeliveryType::NORMAL, false, factory);
    } catch (InvalidDeliveryException& e) {
        cout << "Rejected: " << e.what() << endl;
    }
    try {
        service.getCurrentState("I9");
    } catch (InvalidInningsException& e) {
        cout << "Rejected: " << e.what() << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        MatchService service = new MatchService(new StandardScoringRuleStrategy(), 1);
        service.AddObserver(new ConsoleMatchObserver());
        DeliveryFactory factory = new DeliveryFactory();
        service.AddInnings(new Innings("I1", "India", "Australia"));
        service.AddInnings(new Innings("I2", "Australia", "India"));

        service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 0, DeliveryType.WIDE, false, factory);
        service.RecordDelivery("I1", 4, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 0, DeliveryType.NORMAL, true, factory);
        service.RecordDelivery("I1", 2, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 3, DeliveryType.NORMAL, false, factory);
        MatchState state = service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        Console.WriteLine("State: runs=" + state.GetTotalRuns() + " wickets=" + state.GetWickets() + " overs=" + state.GetOversCompleted() + " balls=" + state.GetBallsInCurrentOver() + " strike=" + state.GetStrikeBatsmanIndex());

        try
        {
            service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        }
        catch (InningsCompleteException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
        try
        {
            service.RecordDelivery("I2", -1, DeliveryType.NORMAL, false, factory);
        }
        catch (InvalidDeliveryException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
        try
        {
            service.GetCurrentState("I9");
        }
        catch (InvalidInningsException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

interface MatchObserver
{
    void OnDeliveryRecorded(Delivery delivery);
    void OnWicketFallen(string inningsId);
    void OnOverCompleted(string inningsId);
    void OnInningsCompleted(string inningsId);
}

class ConsoleMatchObserver : MatchObserver
{
    public void OnDeliveryRecorded(Delivery delivery)
    {
        Console.WriteLine("Delivery " + delivery.GetDeliveryId() + " recorded: " + delivery.GetRunsScored() + " runs, " + delivery.GetDeliveryType());
    }

    public void OnWicketFallen(string inningsId)
    {
        Console.WriteLine("Wicket fallen in innings " + inningsId);
    }

    public void OnOverCompleted(string inningsId)
    {
        Console.WriteLine("Over completed in innings " + inningsId);
    }

    public void OnInningsCompleted(string inningsId)
    {
        Console.WriteLine("Innings " + inningsId + " completed, overs limit reached");
    }
}

class InningsCompleteException : Exception
{
    public InningsCompleteException(string msg) : base(msg) { }
}

class InvalidDeliveryException : Exception
{
    public InvalidDeliveryException(string msg) : base(msg) { }
}

class InvalidInningsException : Exception
{
    public InvalidInningsException(string msg) : base(msg) { }
}

class MatchService
{
    private readonly Dictionary<string, Innings> innings = new Dictionary<string, Innings>();
    private readonly ScoringRuleStrategy scoringRuleStrategy;
    private readonly List<MatchObserver> observers = new List<MatchObserver>();
    private readonly int oversLimit;
    private readonly object sync = new object();

    public MatchService(ScoringRuleStrategy scoringRuleStrategy, int oversLimit)
    {
        this.scoringRuleStrategy = scoringRuleStrategy;
        this.oversLimit = oversLimit;
    }

    public void AddInnings(Innings inn) { innings[inn.GetInningsId()] = inn; }
    public void AddObserver(MatchObserver observer) { observers.Add(observer); }

    public MatchState GetCurrentState(string inningsId)
    {
        Innings inn;
        if (!innings.TryGetValue(inningsId, out inn)) throw new InvalidInningsException("Unknown innings: " + inningsId);
        int totalRuns = 0;
        int wickets = 0;
        int legalBalls = 0;
        int strikeIndex = 0;
        foreach (Delivery d in inn.GetDeliveries())
        {
            totalRuns += d.GetRunsScored();
            totalRuns += scoringRuleStrategy.ExtraRuns(d.GetDeliveryType());
            if (d.IsWicket()) wickets++;
            bool legal = scoringRuleStrategy.IsLegalDelivery(d.GetDeliveryType());
            if (legal)
            {
                legalBalls++;
                if (d.GetRunsScored() % 2 == 1) strikeIndex = 1 - strikeIndex;
                if (legalBalls % 6 == 0) strikeIndex = 1 - strikeIndex;
            }
        }
        int oversCompleted = legalBalls / 6;
        int ballsInCurrentOver = legalBalls % 6;
        return new MatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex);
    }

    public MatchState RecordDelivery(string inningsId, int runsScored, DeliveryType type, bool isWicket, DeliveryFactory factory)
    {
        lock (sync)
        {
            Innings inn;
            if (!innings.TryGetValue(inningsId, out inn)) throw new InvalidInningsException("Unknown innings: " + inningsId);
            if (inn.IsComplete())
            {
                throw new InningsCompleteException("Innings " + inningsId + " is already complete");
            }
            if (runsScored < 0) throw new InvalidDeliveryException("Runs scored cannot be negative");
            Delivery delivery = factory.CreateDelivery(runsScored, type, isWicket);
            inn.AppendDelivery(delivery);
            foreach (MatchObserver obs in observers) obs.OnDeliveryRecorded(delivery);
            if (isWicket)
            {
                foreach (MatchObserver obs in observers) obs.OnWicketFallen(inningsId);
            }
            MatchState state = GetCurrentState(inningsId);
            if (scoringRuleStrategy.IsLegalDelivery(type) && state.GetBallsInCurrentOver() == 0 && state.GetOversCompleted() > 0)
            {
                foreach (MatchObserver obs in observers) obs.OnOverCompleted(inningsId);
            }
            if (state.GetOversCompleted() >= oversLimit)
            {
                inn.MarkComplete();
                foreach (MatchObserver obs in observers) obs.OnInningsCompleted(inningsId);
            }
            return state;
        }
    }
}

enum DeliveryType
{
    NORMAL,
    WIDE,
    NO_BALL
}

class Delivery
{
    private readonly string deliveryId;
    private readonly int runsScored;
    private readonly DeliveryType deliveryType;
    private readonly bool isWicket;

    public Delivery(string deliveryId, int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public string GetDeliveryId() { return deliveryId; }
    public int GetRunsScored() { return runsScored; }
    public DeliveryType GetDeliveryType() { return deliveryType; }
    public bool IsWicket() { return isWicket; }
}

class DeliveryFactory
{
    private int counter = 0;

    public Delivery CreateDelivery(int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

interface ScoringRuleStrategy
{
    bool IsLegalDelivery(DeliveryType type);
    int ExtraRuns(DeliveryType type);
}

class StandardScoringRuleStrategy : ScoringRuleStrategy
{
    public bool IsLegalDelivery(DeliveryType type)
    {
        return type == DeliveryType.NORMAL;
    }

    public int ExtraRuns(DeliveryType type)
    {
        if (type == DeliveryType.WIDE || type == DeliveryType.NO_BALL) return 1;
        return 0;
    }
}

class MatchState
{
    private readonly int totalRuns;
    private readonly int wickets;
    private readonly int oversCompleted;
    private readonly int ballsInCurrentOver;
    private readonly int strikeBatsmanIndex;

    public MatchState(int totalRuns, int wickets, int oversCompleted, int ballsInCurrentOver, int strikeBatsmanIndex)
    {
        this.totalRuns = totalRuns;
        this.wickets = wickets;
        this.oversCompleted = oversCompleted;
        this.ballsInCurrentOver = ballsInCurrentOver;
        this.strikeBatsmanIndex = strikeBatsmanIndex;
    }

    public int GetTotalRuns() { return totalRuns; }
    public int GetWickets() { return wickets; }
    public int GetOversCompleted() { return oversCompleted; }
    public int GetBallsInCurrentOver() { return ballsInCurrentOver; }
    public int GetStrikeBatsmanIndex() { return strikeBatsmanIndex; }
}

class Innings
{
    private readonly string inningsId;
    private readonly string battingTeam;
    private readonly string bowlingTeam;
    private readonly List<Delivery> deliveries = new List<Delivery>();
    private bool complete;

    public Innings(string inningsId, string battingTeam, string bowlingTeam)
    {
        this.inningsId = inningsId;
        this.battingTeam = battingTeam;
        this.bowlingTeam = bowlingTeam;
        this.complete = false;
    }

    public string GetInningsId() { return inningsId; }
    public List<Delivery> GetDeliveries() { return deliveries; }
    public void AppendDelivery(Delivery delivery) { deliveries.Add(delivery); }
    public bool IsComplete() { return complete; }
    public void MarkComplete() { complete = true; }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type MatchObserver interface {
	OnDeliveryRecorded(delivery *Delivery)
	OnWicketFallen(inningsID string)
	OnOverCompleted(inningsID string)
	OnInningsCompleted(inningsID string)
}

type ConsoleMatchObserver struct{}

func (c ConsoleMatchObserver) OnDeliveryRecorded(delivery *Delivery) {
	fmt.Printf("Delivery %s recorded: %d runs, %s\n", delivery.GetDeliveryID(), delivery.GetRunsScored(), delivery.GetDeliveryType())
}

func (c ConsoleMatchObserver) OnWicketFallen(inningsID string) {
	fmt.Println("Wicket fallen in innings " + inningsID)
}

func (c ConsoleMatchObserver) OnOverCompleted(inningsID string) {
	fmt.Println("Over completed in innings " + inningsID)
}

func (c ConsoleMatchObserver) OnInningsCompleted(inningsID string) {
	fmt.Println("Innings " + inningsID + " completed, overs limit reached")
}

type InningsCompleteException struct{ msg string }

func (e *InningsCompleteException) Error() string { return e.msg }

type InvalidDeliveryException struct{ msg string }

func (e *InvalidDeliveryException) Error() string { return e.msg }

type InvalidInningsException struct{ msg string }

func (e *InvalidInningsException) Error() string { return e.msg }

type MatchService struct {
	mu                  sync.Mutex
	innings             map[string]*Innings
	scoringRuleStrategy ScoringRuleStrategy
	observers           []MatchObserver
	oversLimit          int
}

func NewMatchService(scoringRuleStrategy ScoringRuleStrategy, oversLimit int) *MatchService {
	return &MatchService{
		innings:             make(map[string]*Innings),
		scoringRuleStrategy: scoringRuleStrategy,
		oversLimit:          oversLimit,
	}
}

func (s *MatchService) AddInnings(inn *Innings) { s.innings[inn.GetInningsID()] = inn }
func (s *MatchService) AddObserver(observer MatchObserver) {
	s.observers = append(s.observers, observer)
}

func (s *MatchService) GetCurrentState(inningsID string) (*MatchState, error) {
	inn, ok := s.innings[inningsID]
	if !ok {
		return nil, &InvalidInningsException{"Unknown innings: " + inningsID}
	}
	totalRuns := 0
	wickets := 0
	legalBalls := 0
	strikeIndex := 0
	for _, d := range inn.GetDeliveries() {
		totalRuns += d.GetRunsScored()
		totalRuns += s.scoringRuleStrategy.ExtraRuns(d.GetDeliveryType())
		if d.IsWicket() {
			wickets++
		}
		legal := s.scoringRuleStrategy.IsLegalDelivery(d.GetDeliveryType())
		if legal {
			legalBalls++
			if d.GetRunsScored()%2 == 1 {
				strikeIndex = 1 - strikeIndex
			}
			if legalBalls%6 == 0 {
				strikeIndex = 1 - strikeIndex
			}
		}
	}
	oversCompleted := legalBalls / 6
	ballsInCurrentOver := legalBalls % 6
	return NewMatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex), nil
}

func (s *MatchService) RecordDelivery(inningsID string, runsScored int, t DeliveryType, isWicket bool, factory *DeliveryFactory) (*MatchState, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	inn, ok := s.innings[inningsID]
	if !ok {
		return nil, &InvalidInningsException{"Unknown innings: " + inningsID}
	}
	if inn.IsComplete() {
		return nil, &InningsCompleteException{"Innings " + inningsID + " is already complete"}
	}
	if runsScored < 0 {
		return nil, &InvalidDeliveryException{"Runs scored cannot be negative"}
	}
	delivery := factory.CreateDelivery(runsScored, t, isWicket)
	inn.AppendDelivery(delivery)
	for _, obs := range s.observers {
		obs.OnDeliveryRecorded(delivery)
	}
	if isWicket {
		for _, obs := range s.observers {
			obs.OnWicketFallen(inningsID)
		}
	}
	state, err := s.GetCurrentState(inningsID)
	if err != nil {
		return nil, err
	}
	if s.scoringRuleStrategy.IsLegalDelivery(t) && state.GetBallsInCurrentOver() == 0 && state.GetOversCompleted() > 0 {
		for _, obs := range s.observers {
			obs.OnOverCompleted(inningsID)
		}
	}
	if state.GetOversCompleted() >= s.oversLimit {
		inn.MarkComplete()
		for _, obs := range s.observers {
			obs.OnInningsCompleted(inningsID)
		}
	}
	return state, nil
}

type DeliveryType int

const (
	Normal DeliveryType = iota
	Wide
	NoBall
)

func (t DeliveryType) String() string {
	switch t {
	case Wide:
		return "WIDE"
	case NoBall:
		return "NO_BALL"
	default:
		return "NORMAL"
	}
}

type Delivery struct {
	deliveryID   string
	runsScored   int
	deliveryType DeliveryType
	isWicket     bool
}

func NewDelivery(deliveryID string, runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	return &Delivery{deliveryID: deliveryID, runsScored: runsScored, deliveryType: deliveryType, isWicket: isWicket}
}

func (d *Delivery) GetDeliveryID() string         { return d.deliveryID }
func (d *Delivery) GetRunsScored() int            { return d.runsScored }
func (d *Delivery) GetDeliveryType() DeliveryType { return d.deliveryType }
func (d *Delivery) IsWicket() bool                { return d.isWicket }

type DeliveryFactory struct {
	counter int
}

func (f *DeliveryFactory) CreateDelivery(runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	f.counter++
	return NewDelivery(fmt.Sprintf("D%d", f.counter), runsScored, deliveryType, isWicket)
}

type ScoringRuleStrategy interface {
	IsLegalDelivery(t DeliveryType) bool
	ExtraRuns(t DeliveryType) int
}

type StandardScoringRuleStrategy struct{}

func (s StandardScoringRuleStrategy) IsLegalDelivery(t DeliveryType) bool {
	return t == Normal
}

func (s StandardScoringRuleStrategy) ExtraRuns(t DeliveryType) int {
	if t == Wide || t == NoBall {
		return 1
	}
	return 0
}

type MatchState struct {
	totalRuns          int
	wickets            int
	oversCompleted     int
	ballsInCurrentOver int
	strikeBatsmanIndex int
}

func NewMatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeBatsmanIndex int) *MatchState {
	return &MatchState{
		totalRuns:          totalRuns,
		wickets:            wickets,
		oversCompleted:     oversCompleted,
		ballsInCurrentOver: ballsInCurrentOver,
		strikeBatsmanIndex: strikeBatsmanIndex,
	}
}

func (m *MatchState) GetTotalRuns() int          { return m.totalRuns }
func (m *MatchState) GetWickets() int            { return m.wickets }
func (m *MatchState) GetOversCompleted() int     { return m.oversCompleted }
func (m *MatchState) GetBallsInCurrentOver() int { return m.ballsInCurrentOver }
func (m *MatchState) GetStrikeBatsmanIndex() int { return m.strikeBatsmanIndex }

type Innings struct {
	inningsID   string
	battingTeam string
	bowlingTeam string
	deliveries  []*Delivery
	complete    bool
}

func NewInnings(inningsID, battingTeam, bowlingTeam string) *Innings {
	return &Innings{inningsID: inningsID, battingTeam: battingTeam, bowlingTeam: bowlingTeam}
}

func (i *Innings) GetInningsID() string              { return i.inningsID }
func (i *Innings) GetDeliveries() []*Delivery        { return i.deliveries }
func (i *Innings) AppendDelivery(delivery *Delivery) { i.deliveries = append(i.deliveries, delivery) }
func (i *Innings) IsComplete() bool                  { return i.complete }
func (i *Innings) MarkComplete()                     { i.complete = true }

func main() {
	service := NewMatchService(StandardScoringRuleStrategy{}, 1)
	service.AddObserver(ConsoleMatchObserver{})
	factory := &DeliveryFactory{}
	service.AddInnings(NewInnings("I1", "India", "Australia"))
	service.AddInnings(NewInnings("I2", "Australia", "India"))

	service.RecordDelivery("I1", 1, Normal, false, factory)
	service.RecordDelivery("I1", 0, Wide, false, factory)
	service.RecordDelivery("I1", 4, Normal, false, factory)
	service.RecordDelivery("I1", 0, Normal, true, factory)
	service.RecordDelivery("I1", 2, Normal, false, factory)
	service.RecordDelivery("I1", 3, Normal, false, factory)
	state, _ := service.RecordDelivery("I1", 1, Normal, false, factory)
	fmt.Printf("State: runs=%d wickets=%d overs=%d balls=%d strike=%d\n", state.GetTotalRuns(), state.GetWickets(), state.GetOversCompleted(), state.GetBallsInCurrentOver(), state.GetStrikeBatsmanIndex())

	if _, err := service.RecordDelivery("I1", 1, Normal, false, factory); err != nil {
		if e, ok := err.(*InningsCompleteException); ok {
			fmt.Println("Rejected: " + e.Error())
		}
	}
	if _, err := service.RecordDelivery("I2", -1, Normal, false, factory); err != nil {
		if e, ok := err.(*InvalidDeliveryException); ok {
			fmt.Println("Rejected: " + e.Error())
		}
	}
	if _, err := service.GetCurrentState("I9"); err != nil {
		if e, ok := err.(*InvalidInningsException); ok {
			fmt.Println("Rejected: " + e.Error())
		}
	}
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a normal scoring delivery, a wide that does not count toward the over, a wicket, and the innings-complete rejection once the overs limit is reached:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MatchService service = new MatchService(new StandardScoringRuleStrategy(), 2);
        service.addObserver(new ConsoleMatchObserver());
        DeliveryFactory factory = new DeliveryFactory();

        Innings innings = new Innings("I1", "India", "Australia");
        service.addInnings(innings);

        service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 0, DeliveryType.WIDE, false, factory);
        service.recordDelivery("I1", 4, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 0, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 2, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 1, DeliveryType.NO_BALL, false, factory);
        service.recordDelivery("I1", 1, DeliveryType.NORMAL, true, factory);
        MatchState afterOver1 = service.recordDelivery("I1", 3, DeliveryType.NORMAL, false, factory);
        System.out.println("After over 1: runs=" + afterOver1.getTotalRuns() + " wickets=" + afterOver1.getWickets() + " overs=" + afterOver1.getOversCompleted());

        service.recordDelivery("I1", 2, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 0, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 4, DeliveryType.NORMAL, false, factory);
        service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        MatchState afterOver2 = service.recordDelivery("I1", 6, DeliveryType.NORMAL, false, factory);
        System.out.println("After over 2: runs=" + afterOver2.getTotalRuns() + " wickets=" + afterOver2.getWickets() + " overs=" + afterOver2.getOversCompleted());

        try {
            service.recordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        } catch (InningsCompleteException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

enum DeliveryType { NORMAL, WIDE, NO_BALL }

class Delivery {
    private final String deliveryId;
    private final int runsScored;
    private final DeliveryType deliveryType;
    private final boolean isWicket;

    public Delivery(String deliveryId, int runsScored, DeliveryType deliveryType, boolean isWicket) {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public String getDeliveryId() { return deliveryId; }
    public int getRunsScored() { return runsScored; }
    public DeliveryType getDeliveryType() { return deliveryType; }
    public boolean isWicket() { return isWicket; }
}

class DeliveryFactory {
    private int counter = 0;

    public Delivery createDelivery(int runsScored, DeliveryType deliveryType, boolean isWicket) {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

interface ScoringRuleStrategy {
    boolean isLegalDelivery(DeliveryType type);
    int extraRuns(DeliveryType type);
}

class StandardScoringRuleStrategy implements ScoringRuleStrategy {
    @Override
    public boolean isLegalDelivery(DeliveryType type) {
        return type == DeliveryType.NORMAL;
    }

    @Override
    public int extraRuns(DeliveryType type) {
        if (type == DeliveryType.WIDE || type == DeliveryType.NO_BALL) return 1;
        return 0;
    }
}

class MatchState {
    private final int totalRuns;
    private final int wickets;
    private final int oversCompleted;
    private final int ballsInCurrentOver;
    private final int strikeBatsmanIndex;

    public MatchState(int totalRuns, int wickets, int oversCompleted, int ballsInCurrentOver, int strikeBatsmanIndex) {
        this.totalRuns = totalRuns;
        this.wickets = wickets;
        this.oversCompleted = oversCompleted;
        this.ballsInCurrentOver = ballsInCurrentOver;
        this.strikeBatsmanIndex = strikeBatsmanIndex;
    }

    public int getTotalRuns() { return totalRuns; }
    public int getWickets() { return wickets; }
    public int getOversCompleted() { return oversCompleted; }
    public int getBallsInCurrentOver() { return ballsInCurrentOver; }
    public int getStrikeBatsmanIndex() { return strikeBatsmanIndex; }
}

class Innings {
    private final String inningsId;
    private final String battingTeam;
    private final String bowlingTeam;
    private final List<Delivery> deliveries = new ArrayList<>();
    private boolean complete;

    public Innings(String inningsId, String battingTeam, String bowlingTeam) {
        this.inningsId = inningsId;
        this.battingTeam = battingTeam;
        this.bowlingTeam = bowlingTeam;
        this.complete = false;
    }

    public String getInningsId() { return inningsId; }
    public List<Delivery> getDeliveries() { return deliveries; }
    public void appendDelivery(Delivery delivery) { deliveries.add(delivery); }
    public boolean isComplete() { return complete; }
    public void markComplete() { this.complete = true; }
}

interface MatchObserver {
    void onDeliveryRecorded(Delivery delivery);
    void onWicketFallen(String inningsId);
    void onOverCompleted(String inningsId);
    void onInningsCompleted(String inningsId);
}

class ConsoleMatchObserver implements MatchObserver {
    @Override
    public void onDeliveryRecorded(Delivery delivery) {
        System.out.println("Delivery " + delivery.getDeliveryId() + " recorded: " + delivery.getRunsScored() + " runs, " + delivery.getDeliveryType());
    }

    @Override
    public void onWicketFallen(String inningsId) {
        System.out.println("Wicket fallen in innings " + inningsId);
    }

    @Override
    public void onOverCompleted(String inningsId) {
        System.out.println("Over completed in innings " + inningsId);
    }

    @Override
    public void onInningsCompleted(String inningsId) {
        System.out.println("Innings " + inningsId + " completed, overs limit reached");
    }
}

class InningsCompleteException extends RuntimeException {
    public InningsCompleteException(String msg) { super(msg); }
}
class InvalidDeliveryException extends RuntimeException {
    public InvalidDeliveryException(String msg) { super(msg); }
}
class InvalidInningsException extends RuntimeException {
    public InvalidInningsException(String msg) { super(msg); }
}

class MatchService {
    private final Map<String, Innings> innings = new HashMap<>();
    private final ScoringRuleStrategy scoringRuleStrategy;
    private final List<MatchObserver> observers = new ArrayList<>();
    private final int oversLimit;

    public MatchService(ScoringRuleStrategy scoringRuleStrategy, int oversLimit) {
        this.scoringRuleStrategy = scoringRuleStrategy;
        this.oversLimit = oversLimit;
    }

    public void addInnings(Innings inn) { innings.put(inn.getInningsId(), inn); }
    public void addObserver(MatchObserver observer) { observers.add(observer); }

    public MatchState getCurrentState(String inningsId) {
        Innings inn = innings.get(inningsId);
        if (inn == null) throw new InvalidInningsException("Unknown innings: " + inningsId);
        int totalRuns = 0;
        int wickets = 0;
        int legalBalls = 0;
        int strikeIndex = 0;
        for (Delivery d : inn.getDeliveries()) {
            totalRuns += d.getRunsScored();
            totalRuns += scoringRuleStrategy.extraRuns(d.getDeliveryType());
            if (d.isWicket()) wickets++;
            boolean legal = scoringRuleStrategy.isLegalDelivery(d.getDeliveryType());
            if (legal) {
                legalBalls++;
                if (d.getRunsScored() % 2 == 1) strikeIndex = 1-strikeIndex;
                if (legalBalls % 6 == 0) strikeIndex = 1-strikeIndex;
            }
        }
        int oversCompleted = legalBalls / 6;
        int ballsInCurrentOver = legalBalls % 6;
        return new MatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex);
    }

    public synchronized MatchState recordDelivery(String inningsId, int runsScored, DeliveryType type, boolean isWicket, DeliveryFactory factory) {
        Innings inn = innings.get(inningsId);
        if (inn == null) throw new InvalidInningsException("Unknown innings: " + inningsId);
        if (inn.isComplete()) {
            throw new InningsCompleteException("Innings " + inningsId + " is already complete");
        }
        if (runsScored < 0) throw new InvalidDeliveryException("Runs scored cannot be negative");
        Delivery delivery = factory.createDelivery(runsScored, type, isWicket);
        inn.appendDelivery(delivery);
        for (MatchObserver obs : observers) obs.onDeliveryRecorded(delivery);
        if (isWicket) { for (MatchObserver obs : observers) obs.onWicketFallen(inningsId); }
        MatchState state = getCurrentState(inningsId);
        if (scoringRuleStrategy.isLegalDelivery(type) && state.getBallsInCurrentOver() == 0 && state.getOversCompleted() > 0) {
            for (MatchObserver obs : observers) obs.onOverCompleted(inningsId);
        }
        if (state.getOversCompleted() >= oversLimit) {
            inn.markComplete();
            for (MatchObserver obs : observers) obs.onInningsCompleted(inningsId);
        }
        return state;
    }
}
```

**python**

```python
class DeliveryType:
    NORMAL = "NORMAL"
    WIDE = "WIDE"
    NO_BALL = "NO_BALL"

class Delivery:
    def __init__(self, delivery_id, runs_scored, delivery_type, is_wicket):
        self.delivery_id = delivery_id
        self.runs_scored = runs_scored
        self.delivery_type = delivery_type
        self.is_wicket = is_wicket

class DeliveryFactory:
    def __init__(self):
        self.counter = 0

    def create_delivery(self, runs_scored, delivery_type, is_wicket):
        self.counter += 1
        return Delivery(f"D{self.counter}", runs_scored, delivery_type, is_wicket)

class ScoringRuleStrategy:
    def is_legal_delivery(self, delivery_type): raise NotImplementedError
    def extra_runs(self, delivery_type): raise NotImplementedError

class StandardScoringRuleStrategy(ScoringRuleStrategy):
    def is_legal_delivery(self, delivery_type):
        return delivery_type == DeliveryType.NORMAL

    def extra_runs(self, delivery_type):
        if delivery_type in (DeliveryType.WIDE, DeliveryType.NO_BALL):
            return 1
        return 0

class MatchState:
    def __init__(self, total_runs, wickets, overs_completed, balls_in_current_over, strike_batsman_index):
        self.total_runs = total_runs
        self.wickets = wickets
        self.overs_completed = overs_completed
        self.balls_in_current_over = balls_in_current_over
        self.strike_batsman_index = strike_batsman_index

class Innings:
    def __init__(self, innings_id, batting_team, bowling_team):
        self.innings_id = innings_id
        self.batting_team = batting_team
        self.bowling_team = bowling_team
        self.deliveries = []
        self.complete = False

    def append_delivery(self, delivery):
        self.deliveries.append(delivery)

    def mark_complete(self):
        self.complete = True

class MatchObserver:
    def on_delivery_recorded(self, delivery): raise NotImplementedError
    def on_wicket_fallen(self, innings_id): raise NotImplementedError
    def on_over_completed(self, innings_id): raise NotImplementedError
    def on_innings_completed(self, innings_id): raise NotImplementedError

class ConsoleMatchObserver(MatchObserver):
    def on_delivery_recorded(self, delivery):
        print(f"Delivery {delivery.delivery_id} recorded: {delivery.runs_scored} runs, {delivery.delivery_type}")

    def on_wicket_fallen(self, innings_id):
        print(f"Wicket fallen in innings {innings_id}")

    def on_over_completed(self, innings_id):
        print(f"Over completed in innings {innings_id}")

    def on_innings_completed(self, innings_id):
        print(f"Innings {innings_id} completed, overs limit reached")

class InningsCompleteException(Exception): pass
class InvalidDeliveryException(Exception): pass
class InvalidInningsException(Exception): pass

class MatchService:
    def __init__(self, scoring_rule_strategy, overs_limit):
        self.innings = {}
        self.scoring_rule_strategy = scoring_rule_strategy
        self.observers = []
        self.overs_limit = overs_limit

    def add_innings(self, inn):
        self.innings[inn.innings_id] = inn

    def add_observer(self, observer):
        self.observers.append(observer)

    def get_current_state(self, innings_id):
        inn = self.innings.get(innings_id)
        if inn is None:
            raise InvalidInningsException(f"Unknown innings: {innings_id}")
        total_runs = 0
        wickets = 0
        legal_balls = 0
        strike_index = 0
        for d in inn.deliveries:
            total_runs += d.runs_scored
            total_runs += self.scoring_rule_strategy.extra_runs(d.delivery_type)
            if d.is_wicket:
                wickets += 1
            legal = self.scoring_rule_strategy.is_legal_delivery(d.delivery_type)
            if legal:
                legal_balls += 1
                if d.runs_scored % 2 == 1:
                    strike_index = 1-strike_index
                if legal_balls % 6 == 0:
                    strike_index = 1-strike_index
        overs_completed = legal_balls // 6
        balls_in_current_over = legal_balls % 6
        return MatchState(total_runs, wickets, overs_completed, balls_in_current_over, strike_index)

    def record_delivery(self, innings_id, runs_scored, delivery_type, is_wicket, factory):
        inn = self.innings.get(innings_id)
        if inn is None:
            raise InvalidInningsException(f"Unknown innings: {innings_id}")
        if inn.complete:
            raise InningsCompleteException(f"Innings {innings_id} is already complete")
        if runs_scored < 0:
            raise InvalidDeliveryException("Runs scored cannot be negative")
        delivery = factory.create_delivery(runs_scored, delivery_type, is_wicket)
        inn.append_delivery(delivery)
        for obs in self.observers:
            obs.on_delivery_recorded(delivery)
        if is_wicket:
            for obs in self.observers:
                obs.on_wicket_fallen(innings_id)
        state = self.get_current_state(innings_id)
        if self.scoring_rule_strategy.is_legal_delivery(delivery_type) and state.balls_in_current_over == 0 and state.overs_completed > 0:
            for obs in self.observers:
                obs.on_over_completed(innings_id)
        if state.overs_completed >= self.overs_limit:
            inn.mark_complete()
            for obs in self.observers:
                obs.on_innings_completed(innings_id)
        return state

def main():
    service = MatchService(StandardScoringRuleStrategy(), 2)
    service.add_observer(ConsoleMatchObserver())
    factory = DeliveryFactory()

    innings = Innings("I1", "India", "Australia")
    service.add_innings(innings)

    service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 0, DeliveryType.WIDE, False, factory)
    service.record_delivery("I1", 4, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 0, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 2, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 1, DeliveryType.NO_BALL, False, factory)
    service.record_delivery("I1", 1, DeliveryType.NORMAL, True, factory)
    after_over1 = service.record_delivery("I1", 3, DeliveryType.NORMAL, False, factory)
    print(f"After over 1: runs={after_over1.total_runs} wickets={after_over1.wickets} overs={after_over1.overs_completed}")

    service.record_delivery("I1", 2, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 0, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 4, DeliveryType.NORMAL, False, factory)
    service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    after_over2 = service.record_delivery("I1", 6, DeliveryType.NORMAL, False, factory)
    print(f"After over 2: runs={after_over2.total_runs} wickets={after_over2.wickets} overs={after_over2.overs_completed}")

    try:
        service.record_delivery("I1", 1, DeliveryType.NORMAL, False, factory)
    except InningsCompleteException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <stdexcept>
using namespace std;

enum class DeliveryType { NORMAL, WIDE, NO_BALL };

string toString(DeliveryType type) {
    if (type == DeliveryType::WIDE) return "WIDE";
    if (type == DeliveryType::NO_BALL) return "NO_BALL";
    return "NORMAL";
}

class Delivery {
public:
    string deliveryId;
    int runsScored;
    DeliveryType deliveryType;
    bool isWicket;

    Delivery() {}
    Delivery(string id, int runs, DeliveryType type, bool wicket)
        : deliveryId(id), runsScored(runs), deliveryType(type), isWicket(wicket) {}
};

class DeliveryFactory {
    int counter = 0;

public:
    Delivery createDelivery(int runsScored, DeliveryType deliveryType, bool isWicket) {
        counter++;
        return Delivery("D" + to_string(counter), runsScored, deliveryType, isWicket);
    }
};

class ScoringRuleStrategy {
public:
    virtual bool isLegalDelivery(DeliveryType type) = 0;
    virtual int extraRuns(DeliveryType type) = 0;
    virtual ~ScoringRuleStrategy() {}
};

class StandardScoringRuleStrategy : public ScoringRuleStrategy {
public:
    bool isLegalDelivery(DeliveryType type) override {
        return type == DeliveryType::NORMAL;
    }

    int extraRuns(DeliveryType type) override {
        if (type == DeliveryType::WIDE || type == DeliveryType::NO_BALL) return 1;
        return 0;
    }
};

class MatchState {
public:
    int totalRuns;
    int wickets;
    int oversCompleted;
    int ballsInCurrentOver;
    int strikeBatsmanIndex;

    MatchState() : totalRuns(0), wickets(0), oversCompleted(0), ballsInCurrentOver(0), strikeBatsmanIndex(0) {}
    MatchState(int runs, int w, int overs, int balls, int strike)
        : totalRuns(runs), wickets(w), oversCompleted(overs), ballsInCurrentOver(balls), strikeBatsmanIndex(strike) {}
};

class Innings {
public:
    string inningsId;
    string battingTeam;
    string bowlingTeam;
    vector<Delivery> deliveries;
    bool complete;

    Innings() : complete(false) {}
    Innings(string id, string batting, string bowling)
        : inningsId(id), battingTeam(batting), bowlingTeam(bowling), complete(false) {}

    void appendDelivery(Delivery delivery) { deliveries.push_back(delivery); }
    void markComplete() { complete = true; }
};

class MatchObserver {
public:
    virtual void onDeliveryRecorded(const Delivery& delivery) = 0;
    virtual void onWicketFallen(const string& inningsId) = 0;
    virtual void onOverCompleted(const string& inningsId) = 0;
    virtual void onInningsCompleted(const string& inningsId) = 0;
    virtual ~MatchObserver() {}
};

class ConsoleMatchObserver : public MatchObserver {
public:
    void onDeliveryRecorded(const Delivery& delivery) override {
        cout << "Delivery " << delivery.deliveryId << " recorded: " << delivery.runsScored << " runs, " << toString(delivery.deliveryType) << endl;
    }
    void onWicketFallen(const string& inningsId) override {
        cout << "Wicket fallen in innings " << inningsId << endl;
    }
    void onOverCompleted(const string& inningsId) override {
        cout << "Over completed in innings " << inningsId << endl;
    }
    void onInningsCompleted(const string& inningsId) override {
        cout << "Innings " << inningsId << " completed, overs limit reached" << endl;
    }
};

class InningsCompleteException : public runtime_error {
public: InningsCompleteException(const string& msg) : runtime_error(msg) {}
};
class InvalidDeliveryException : public runtime_error {
public: InvalidDeliveryException(const string& msg) : runtime_error(msg) {}
};
class InvalidInningsException : public runtime_error {
public: InvalidInningsException(const string& msg) : runtime_error(msg) {}
};

class MatchService {
    map<string, Innings> innings;
    shared_ptr<ScoringRuleStrategy> scoringRuleStrategy;
    vector<shared_ptr<MatchObserver>> observers;
    int oversLimit;

public:
    MatchService(shared_ptr<ScoringRuleStrategy> strategy, int limit)
        : scoringRuleStrategy(strategy), oversLimit(limit) {}

    void addInnings(Innings inn) { innings.insert({inn.inningsId, inn}); }
    void addObserver(shared_ptr<MatchObserver> observer) { observers.push_back(observer); }

    MatchState getCurrentState(string inningsId) {
        auto it = innings.find(inningsId);
        if (it == innings.end()) throw InvalidInningsException("Unknown innings: " + inningsId);
        Innings& inn = it->second;
        int totalRuns = 0;
        int wickets = 0;
        int legalBalls = 0;
        int strikeIndex = 0;
        for (auto& d : inn.deliveries) {
            totalRuns += d.runsScored;
            totalRuns += scoringRuleStrategy->extraRuns(d.deliveryType);
            if (d.isWicket) wickets++;
            bool legal = scoringRuleStrategy->isLegalDelivery(d.deliveryType);
            if (legal) {
                legalBalls++;
                if (d.runsScored % 2 == 1) strikeIndex = 1-strikeIndex;
                if (legalBalls % 6 == 0) strikeIndex = 1-strikeIndex;
            }
        }
        int oversCompleted = legalBalls / 6;
        int ballsInCurrentOver = legalBalls % 6;
        return MatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex);
    }

    MatchState recordDelivery(string inningsId, int runsScored, DeliveryType type, bool isWicket, DeliveryFactory& factory) {
        auto it = innings.find(inningsId);
        if (it == innings.end()) throw InvalidInningsException("Unknown innings: " + inningsId);
        Innings& inn = it->second;
        if (inn.complete) {
            throw InningsCompleteException("Innings " + inningsId + " is already complete");
        }
        if (runsScored < 0) throw InvalidDeliveryException("Runs scored cannot be negative");
        Delivery delivery = factory.createDelivery(runsScored, type, isWicket);
        inn.appendDelivery(delivery);
        for (auto& obs : observers) obs->onDeliveryRecorded(delivery);
        if (isWicket) { for (auto& obs : observers) obs->onWicketFallen(inningsId); }
        MatchState state = getCurrentState(inningsId);
        if (scoringRuleStrategy->isLegalDelivery(type) && state.ballsInCurrentOver == 0 && state.oversCompleted > 0) {
            for (auto& obs : observers) obs->onOverCompleted(inningsId);
        }
        if (state.oversCompleted >= oversLimit) {
            inn.markComplete();
            for (auto& obs : observers) obs->onInningsCompleted(inningsId);
        }
        return state;
    }
};

int main() {
    auto service = MatchService(make_shared<StandardScoringRuleStrategy>(), 2);
    service.addObserver(make_shared<ConsoleMatchObserver>());
    DeliveryFactory factory;

    Innings innings("I1", "India", "Australia");
    service.addInnings(innings);

    service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 0, DeliveryType::WIDE, false, factory);
    service.recordDelivery("I1", 4, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 0, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 2, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 1, DeliveryType::NO_BALL, false, factory);
    service.recordDelivery("I1", 1, DeliveryType::NORMAL, true, factory);
    MatchState afterOver1 = service.recordDelivery("I1", 3, DeliveryType::NORMAL, false, factory);
    cout << "After over 1: runs=" << afterOver1.totalRuns << " wickets=" << afterOver1.wickets << " overs=" << afterOver1.oversCompleted << endl;

    service.recordDelivery("I1", 2, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 0, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 4, DeliveryType::NORMAL, false, factory);
    service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    MatchState afterOver2 = service.recordDelivery("I1", 6, DeliveryType::NORMAL, false, factory);
    cout << "After over 2: runs=" << afterOver2.totalRuns << " wickets=" << afterOver2.wickets << " overs=" << afterOver2.oversCompleted << endl;

    try {
        service.recordDelivery("I1", 1, DeliveryType::NORMAL, false, factory);
    } catch (InningsCompleteException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        MatchService service = new MatchService(new StandardScoringRuleStrategy(), 2);
        service.AddObserver(new ConsoleMatchObserver());
        DeliveryFactory factory = new DeliveryFactory();

        Innings innings = new Innings("I1", "India", "Australia");
        service.AddInnings(innings);

        service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 0, DeliveryType.WIDE, false, factory);
        service.RecordDelivery("I1", 4, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 0, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 2, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 1, DeliveryType.NO_BALL, false, factory);
        service.RecordDelivery("I1", 1, DeliveryType.NORMAL, true, factory);
        MatchState afterOver1 = service.RecordDelivery("I1", 3, DeliveryType.NORMAL, false, factory);
        Console.WriteLine("After over 1: runs=" + afterOver1.GetTotalRuns() + " wickets=" + afterOver1.GetWickets() + " overs=" + afterOver1.GetOversCompleted());

        service.RecordDelivery("I1", 2, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 0, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 4, DeliveryType.NORMAL, false, factory);
        service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        MatchState afterOver2 = service.RecordDelivery("I1", 6, DeliveryType.NORMAL, false, factory);
        Console.WriteLine("After over 2: runs=" + afterOver2.GetTotalRuns() + " wickets=" + afterOver2.GetWickets() + " overs=" + afterOver2.GetOversCompleted());

        try
        {
            service.RecordDelivery("I1", 1, DeliveryType.NORMAL, false, factory);
        }
        catch (InningsCompleteException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

enum DeliveryType
{
    NORMAL,
    WIDE,
    NO_BALL
}

class Delivery
{
    private readonly string deliveryId;
    private readonly int runsScored;
    private readonly DeliveryType deliveryType;
    private readonly bool isWicket;

    public Delivery(string deliveryId, int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        this.deliveryId = deliveryId;
        this.runsScored = runsScored;
        this.deliveryType = deliveryType;
        this.isWicket = isWicket;
    }

    public string GetDeliveryId() { return deliveryId; }
    public int GetRunsScored() { return runsScored; }
    public DeliveryType GetDeliveryType() { return deliveryType; }
    public bool IsWicket() { return isWicket; }
}

class DeliveryFactory
{
    private int counter = 0;

    public Delivery CreateDelivery(int runsScored, DeliveryType deliveryType, bool isWicket)
    {
        counter++;
        return new Delivery("D" + counter, runsScored, deliveryType, isWicket);
    }
}

interface ScoringRuleStrategy
{
    bool IsLegalDelivery(DeliveryType type);
    int ExtraRuns(DeliveryType type);
}

class StandardScoringRuleStrategy : ScoringRuleStrategy
{
    public bool IsLegalDelivery(DeliveryType type)
    {
        return type == DeliveryType.NORMAL;
    }

    public int ExtraRuns(DeliveryType type)
    {
        if (type == DeliveryType.WIDE || type == DeliveryType.NO_BALL) return 1;
        return 0;
    }
}

class MatchState
{
    private readonly int totalRuns;
    private readonly int wickets;
    private readonly int oversCompleted;
    private readonly int ballsInCurrentOver;
    private readonly int strikeBatsmanIndex;

    public MatchState(int totalRuns, int wickets, int oversCompleted, int ballsInCurrentOver, int strikeBatsmanIndex)
    {
        this.totalRuns = totalRuns;
        this.wickets = wickets;
        this.oversCompleted = oversCompleted;
        this.ballsInCurrentOver = ballsInCurrentOver;
        this.strikeBatsmanIndex = strikeBatsmanIndex;
    }

    public int GetTotalRuns() { return totalRuns; }
    public int GetWickets() { return wickets; }
    public int GetOversCompleted() { return oversCompleted; }
    public int GetBallsInCurrentOver() { return ballsInCurrentOver; }
    public int GetStrikeBatsmanIndex() { return strikeBatsmanIndex; }
}

class Innings
{
    private readonly string inningsId;
    private readonly string battingTeam;
    private readonly string bowlingTeam;
    private readonly List<Delivery> deliveries = new List<Delivery>();
    private bool complete;

    public Innings(string inningsId, string battingTeam, string bowlingTeam)
    {
        this.inningsId = inningsId;
        this.battingTeam = battingTeam;
        this.bowlingTeam = bowlingTeam;
        this.complete = false;
    }

    public string GetInningsId() { return inningsId; }
    public List<Delivery> GetDeliveries() { return deliveries; }
    public void AppendDelivery(Delivery delivery) { deliveries.Add(delivery); }
    public bool IsComplete() { return complete; }
    public void MarkComplete() { complete = true; }
}

interface MatchObserver
{
    void OnDeliveryRecorded(Delivery delivery);
    void OnWicketFallen(string inningsId);
    void OnOverCompleted(string inningsId);
    void OnInningsCompleted(string inningsId);
}

class ConsoleMatchObserver : MatchObserver
{
    public void OnDeliveryRecorded(Delivery delivery)
    {
        Console.WriteLine("Delivery " + delivery.GetDeliveryId() + " recorded: " + delivery.GetRunsScored() + " runs, " + delivery.GetDeliveryType());
    }

    public void OnWicketFallen(string inningsId)
    {
        Console.WriteLine("Wicket fallen in innings " + inningsId);
    }

    public void OnOverCompleted(string inningsId)
    {
        Console.WriteLine("Over completed in innings " + inningsId);
    }

    public void OnInningsCompleted(string inningsId)
    {
        Console.WriteLine("Innings " + inningsId + " completed, overs limit reached");
    }
}

class InningsCompleteException : Exception
{
    public InningsCompleteException(string msg) : base(msg) { }
}

class InvalidDeliveryException : Exception
{
    public InvalidDeliveryException(string msg) : base(msg) { }
}

class InvalidInningsException : Exception
{
    public InvalidInningsException(string msg) : base(msg) { }
}

class MatchService
{
    private readonly Dictionary<string, Innings> innings = new Dictionary<string, Innings>();
    private readonly ScoringRuleStrategy scoringRuleStrategy;
    private readonly List<MatchObserver> observers = new List<MatchObserver>();
    private readonly int oversLimit;
    private readonly object sync = new object();

    public MatchService(ScoringRuleStrategy scoringRuleStrategy, int oversLimit)
    {
        this.scoringRuleStrategy = scoringRuleStrategy;
        this.oversLimit = oversLimit;
    }

    public void AddInnings(Innings inn) { innings[inn.GetInningsId()] = inn; }
    public void AddObserver(MatchObserver observer) { observers.Add(observer); }

    public MatchState GetCurrentState(string inningsId)
    {
        Innings inn;
        if (!innings.TryGetValue(inningsId, out inn)) throw new InvalidInningsException("Unknown innings: " + inningsId);
        int totalRuns = 0;
        int wickets = 0;
        int legalBalls = 0;
        int strikeIndex = 0;
        foreach (Delivery d in inn.GetDeliveries())
        {
            totalRuns += d.GetRunsScored();
            totalRuns += scoringRuleStrategy.ExtraRuns(d.GetDeliveryType());
            if (d.IsWicket()) wickets++;
            bool legal = scoringRuleStrategy.IsLegalDelivery(d.GetDeliveryType());
            if (legal)
            {
                legalBalls++;
                if (d.GetRunsScored() % 2 == 1) strikeIndex = 1 - strikeIndex;
                if (legalBalls % 6 == 0) strikeIndex = 1 - strikeIndex;
            }
        }
        int oversCompleted = legalBalls / 6;
        int ballsInCurrentOver = legalBalls % 6;
        return new MatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex);
    }

    public MatchState RecordDelivery(string inningsId, int runsScored, DeliveryType type, bool isWicket, DeliveryFactory factory)
    {
        lock (sync)
        {
            Innings inn;
            if (!innings.TryGetValue(inningsId, out inn)) throw new InvalidInningsException("Unknown innings: " + inningsId);
            if (inn.IsComplete())
            {
                throw new InningsCompleteException("Innings " + inningsId + " is already complete");
            }
            if (runsScored < 0) throw new InvalidDeliveryException("Runs scored cannot be negative");
            Delivery delivery = factory.CreateDelivery(runsScored, type, isWicket);
            inn.AppendDelivery(delivery);
            foreach (MatchObserver obs in observers) obs.OnDeliveryRecorded(delivery);
            if (isWicket)
            {
                foreach (MatchObserver obs in observers) obs.OnWicketFallen(inningsId);
            }
            MatchState state = GetCurrentState(inningsId);
            if (scoringRuleStrategy.IsLegalDelivery(type) && state.GetBallsInCurrentOver() == 0 && state.GetOversCompleted() > 0)
            {
                foreach (MatchObserver obs in observers) obs.OnOverCompleted(inningsId);
            }
            if (state.GetOversCompleted() >= oversLimit)
            {
                inn.MarkComplete();
                foreach (MatchObserver obs in observers) obs.OnInningsCompleted(inningsId);
            }
            return state;
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type DeliveryType int

const (
	Normal DeliveryType = iota
	Wide
	NoBall
)

func (t DeliveryType) String() string {
	switch t {
	case Wide:
		return "WIDE"
	case NoBall:
		return "NO_BALL"
	default:
		return "NORMAL"
	}
}

type Delivery struct {
	deliveryID   string
	runsScored   int
	deliveryType DeliveryType
	isWicket     bool
}

func NewDelivery(deliveryID string, runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	return &Delivery{deliveryID: deliveryID, runsScored: runsScored, deliveryType: deliveryType, isWicket: isWicket}
}

func (d *Delivery) GetDeliveryID() string         { return d.deliveryID }
func (d *Delivery) GetRunsScored() int            { return d.runsScored }
func (d *Delivery) GetDeliveryType() DeliveryType { return d.deliveryType }
func (d *Delivery) IsWicket() bool                { return d.isWicket }

type DeliveryFactory struct {
	counter int
}

func (f *DeliveryFactory) CreateDelivery(runsScored int, deliveryType DeliveryType, isWicket bool) *Delivery {
	f.counter++
	return NewDelivery(fmt.Sprintf("D%d", f.counter), runsScored, deliveryType, isWicket)
}

type ScoringRuleStrategy interface {
	IsLegalDelivery(t DeliveryType) bool
	ExtraRuns(t DeliveryType) int
}

type StandardScoringRuleStrategy struct{}

func (s StandardScoringRuleStrategy) IsLegalDelivery(t DeliveryType) bool {
	return t == Normal
}

func (s StandardScoringRuleStrategy) ExtraRuns(t DeliveryType) int {
	if t == Wide || t == NoBall {
		return 1
	}
	return 0
}

type MatchState struct {
	totalRuns          int
	wickets            int
	oversCompleted     int
	ballsInCurrentOver int
	strikeBatsmanIndex int
}

func NewMatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeBatsmanIndex int) *MatchState {
	return &MatchState{
		totalRuns:          totalRuns,
		wickets:            wickets,
		oversCompleted:     oversCompleted,
		ballsInCurrentOver: ballsInCurrentOver,
		strikeBatsmanIndex: strikeBatsmanIndex,
	}
}

func (m *MatchState) GetTotalRuns() int          { return m.totalRuns }
func (m *MatchState) GetWickets() int            { return m.wickets }
func (m *MatchState) GetOversCompleted() int     { return m.oversCompleted }
func (m *MatchState) GetBallsInCurrentOver() int { return m.ballsInCurrentOver }
func (m *MatchState) GetStrikeBatsmanIndex() int { return m.strikeBatsmanIndex }

type Innings struct {
	inningsID   string
	battingTeam string
	bowlingTeam string
	deliveries  []*Delivery
	complete    bool
}

func NewInnings(inningsID, battingTeam, bowlingTeam string) *Innings {
	return &Innings{inningsID: inningsID, battingTeam: battingTeam, bowlingTeam: bowlingTeam}
}

func (i *Innings) GetInningsID() string              { return i.inningsID }
func (i *Innings) GetDeliveries() []*Delivery        { return i.deliveries }
func (i *Innings) AppendDelivery(delivery *Delivery) { i.deliveries = append(i.deliveries, delivery) }
func (i *Innings) IsComplete() bool                  { return i.complete }
func (i *Innings) MarkComplete()                     { i.complete = true }

type MatchObserver interface {
	OnDeliveryRecorded(delivery *Delivery)
	OnWicketFallen(inningsID string)
	OnOverCompleted(inningsID string)
	OnInningsCompleted(inningsID string)
}

type ConsoleMatchObserver struct{}

func (c ConsoleMatchObserver) OnDeliveryRecorded(delivery *Delivery) {
	fmt.Printf("Delivery %s recorded: %d runs, %s\n", delivery.GetDeliveryID(), delivery.GetRunsScored(), delivery.GetDeliveryType())
}

func (c ConsoleMatchObserver) OnWicketFallen(inningsID string) {
	fmt.Println("Wicket fallen in innings " + inningsID)
}

func (c ConsoleMatchObserver) OnOverCompleted(inningsID string) {
	fmt.Println("Over completed in innings " + inningsID)
}

func (c ConsoleMatchObserver) OnInningsCompleted(inningsID string) {
	fmt.Println("Innings " + inningsID + " completed, overs limit reached")
}

type InningsCompleteException struct{ msg string }

func (e *InningsCompleteException) Error() string { return e.msg }

type InvalidDeliveryException struct{ msg string }

func (e *InvalidDeliveryException) Error() string { return e.msg }

type InvalidInningsException struct{ msg string }

func (e *InvalidInningsException) Error() string { return e.msg }

type MatchService struct {
	mu                  sync.Mutex
	innings             map[string]*Innings
	scoringRuleStrategy ScoringRuleStrategy
	observers           []MatchObserver
	oversLimit          int
}

func NewMatchService(scoringRuleStrategy ScoringRuleStrategy, oversLimit int) *MatchService {
	return &MatchService{
		innings:             make(map[string]*Innings),
		scoringRuleStrategy: scoringRuleStrategy,
		oversLimit:          oversLimit,
	}
}

func (s *MatchService) AddInnings(inn *Innings) { s.innings[inn.GetInningsID()] = inn }
func (s *MatchService) AddObserver(observer MatchObserver) {
	s.observers = append(s.observers, observer)
}

func (s *MatchService) GetCurrentState(inningsID string) (*MatchState, error) {
	inn, ok := s.innings[inningsID]
	if !ok {
		return nil, &InvalidInningsException{"Unknown innings: " + inningsID}
	}
	totalRuns := 0
	wickets := 0
	legalBalls := 0
	strikeIndex := 0
	for _, d := range inn.GetDeliveries() {
		totalRuns += d.GetRunsScored()
		totalRuns += s.scoringRuleStrategy.ExtraRuns(d.GetDeliveryType())
		if d.IsWicket() {
			wickets++
		}
		legal := s.scoringRuleStrategy.IsLegalDelivery(d.GetDeliveryType())
		if legal {
			legalBalls++
			if d.GetRunsScored()%2 == 1 {
				strikeIndex = 1 - strikeIndex
			}
			if legalBalls%6 == 0 {
				strikeIndex = 1 - strikeIndex
			}
		}
	}
	oversCompleted := legalBalls / 6
	ballsInCurrentOver := legalBalls % 6
	return NewMatchState(totalRuns, wickets, oversCompleted, ballsInCurrentOver, strikeIndex), nil
}

func (s *MatchService) RecordDelivery(inningsID string, runsScored int, t DeliveryType, isWicket bool, factory *DeliveryFactory) (*MatchState, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	inn, ok := s.innings[inningsID]
	if !ok {
		return nil, &InvalidInningsException{"Unknown innings: " + inningsID}
	}
	if inn.IsComplete() {
		return nil, &InningsCompleteException{"Innings " + inningsID + " is already complete"}
	}
	if runsScored < 0 {
		return nil, &InvalidDeliveryException{"Runs scored cannot be negative"}
	}
	delivery := factory.CreateDelivery(runsScored, t, isWicket)
	inn.AppendDelivery(delivery)
	for _, obs := range s.observers {
		obs.OnDeliveryRecorded(delivery)
	}
	if isWicket {
		for _, obs := range s.observers {
			obs.OnWicketFallen(inningsID)
		}
	}
	state, err := s.GetCurrentState(inningsID)
	if err != nil {
		return nil, err
	}
	if s.scoringRuleStrategy.IsLegalDelivery(t) && state.GetBallsInCurrentOver() == 0 && state.GetOversCompleted() > 0 {
		for _, obs := range s.observers {
			obs.OnOverCompleted(inningsID)
		}
	}
	if state.GetOversCompleted() >= s.oversLimit {
		inn.MarkComplete()
		for _, obs := range s.observers {
			obs.OnInningsCompleted(inningsID)
		}
	}
	return state, nil
}

func main() {
	service := NewMatchService(StandardScoringRuleStrategy{}, 2)
	service.AddObserver(ConsoleMatchObserver{})
	factory := &DeliveryFactory{}

	innings := NewInnings("I1", "India", "Australia")
	service.AddInnings(innings)

	service.RecordDelivery("I1", 1, Normal, false, factory)
	service.RecordDelivery("I1", 0, Wide, false, factory)
	service.RecordDelivery("I1", 4, Normal, false, factory)
	service.RecordDelivery("I1", 0, Normal, false, factory)
	service.RecordDelivery("I1", 2, Normal, false, factory)
	service.RecordDelivery("I1", 1, NoBall, false, factory)
	service.RecordDelivery("I1", 1, Normal, true, factory)
	afterOver1, _ := service.RecordDelivery("I1", 3, Normal, false, factory)
	fmt.Printf("After over 1: runs=%d wickets=%d overs=%d\n", afterOver1.GetTotalRuns(), afterOver1.GetWickets(), afterOver1.GetOversCompleted())

	service.RecordDelivery("I1", 2, Normal, false, factory)
	service.RecordDelivery("I1", 1, Normal, false, factory)
	service.RecordDelivery("I1", 0, Normal, false, factory)
	service.RecordDelivery("I1", 4, Normal, false, factory)
	service.RecordDelivery("I1", 1, Normal, false, factory)
	afterOver2, _ := service.RecordDelivery("I1", 6, Normal, false, factory)
	fmt.Printf("After over 2: runs=%d wickets=%d overs=%d\n", afterOver2.GetTotalRuns(), afterOver2.GetWickets(), afterOver2.GetOversCompleted())

	if _, err := service.RecordDelivery("I1", 1, Normal, false, factory); err != nil {
		if e, ok := err.(*InningsCompleteException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/cricinfo/
  DeliveryType.java
  Delivery.java
  DeliveryFactory.java
  ScoringRuleStrategy.java
  StandardScoringRuleStrategy.java
  MatchState.java
  Innings.java
  MatchObserver.java
  ConsoleMatchObserver.java
  MatchService.java
  exceptions/
    InningsCompleteException.java
    InvalidDeliveryException.java
    InvalidInningsException.java
  Main.java
```

**python**

```python
cricinfo/
  __init__.py
  delivery_type.py
  delivery.py
  delivery_factory.py
  scoring_rule_strategy.py
  match_state.py
  innings.py
  match_observer.py
  exceptions.py
  match_service.py
  main.py
```

**cpp**

```cpp
cricinfo/
  include/
    DeliveryType.h
    Delivery.h
    DeliveryFactory.h
    ScoringRuleStrategy.h
    MatchState.h
    Innings.h
    MatchObserver.h
    Exceptions.h
    MatchService.h
  src/
    DeliveryFactory.cpp
    StandardScoringRuleStrategy.cpp
    MatchService.cpp
    main.cpp
```

**csharp**

```csharp
cricinfo/
  DeliveryType.cs
  Delivery.cs
  DeliveryFactory.cs
  ScoringRuleStrategy.cs
  MatchState.cs
  Innings.cs
  MatchObserver.cs
  Exceptions.cs
  MatchService.cs
  Program.cs
```

**go**

```go
cricinfo/
  delivery_type.go
  delivery.go
  delivery_factory.go
  scoring_rule_strategy.go
  match_state.go
  innings.go
  match_observer.go
  exceptions.go
  match_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/cricinfo/
              DeliveryType.java
              Delivery.java
              DeliveryFactory.java
              ScoringRuleStrategy.java
              StandardScoringRuleStrategy.java
              MatchState.java
              Innings.java
              MatchObserver.java
              ConsoleMatchObserver.java
              MatchService.java
              exceptions/
                InningsCompleteException.java
                InvalidDeliveryException.java
                InvalidInningsException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why replay the entire log instead of maintaining a running total incrementally? Replaying from scratch guarantees the derived state can never drift out of sync with the actual sequence of events, at the cost of O(n) work per query; a production system would likely cache the last computed state and apply just the newest delivery incrementally, falling back to a full replay only when rebuilding from scratch (for example after a crash).
- Why does a wide or no-ball still increment the wicket count even though it does not count as a legal ball? Because a batsman can still be run out or stumped on an illegal delivery in real cricket, so wicket-taking and over-progress are genuinely independent concerns in the rules.
- How would you extend this to support byes and leg-byes? Add them as new DeliveryType values and extend the strategy's extraRuns and isLegalDelivery methods, without touching the replay loop's structure at all.

---

## Trade-offs & Alternative Designs

- **Full log replay vs incrementally maintained state:** full replay is simple and always correct by construction, at the cost of O(n) work per state query; incremental maintenance is faster per query but introduces the risk of the maintained state silently drifting from what the log actually says if an update is ever missed.
- **Append-only log vs mutable score fields:** the append-only log preserves a complete, auditable ball-by-ball history for free (useful for full scorecards, replays, and dispute resolution), at the cost of more storage and computation than simply mutating a running total directly.
- **Simplified extras (no strike rotation on wides or no-balls) vs full real-world rules:** the simplification keeps the derivation logic easy to reason about and test, at the cost of not perfectly matching every real cricket scoring nuance, which a production scorer would need to layer on top.

---

## Production Considerations & Best Practices

- Persist the delivery log in an append-only table in a real database, using the schema in the Database Design section, rather than an in-memory list.
- Emit delivery, wicket, over-completed, and innings-completed events to a message queue so downstream systems (live commentary, push notifications, analytics) can consume them asynchronously instead of via in-process observers.
- Cache the derived state after each delivery and update it incrementally rather than replaying the full log on every single read, once innings length makes full replay noticeably slow.
- Expose metrics on replay latency per innings, which would reveal exactly when the incremental-caching optimization becomes worth the added complexity.
