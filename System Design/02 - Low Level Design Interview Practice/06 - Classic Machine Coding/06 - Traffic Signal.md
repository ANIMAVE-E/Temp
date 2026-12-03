# Traffic Signal

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **Low** · Companies: Ola, Uber · Full Access

Source: https://algorithmxlr8.io/lld-problems/traffic-signal

## Content

## 1. Problem Statement

Design a **Traffic Signal Control System** for a road intersection. The system manages the traffic lights for each direction of traffic, cycles them safely through Red, Yellow and Green, and coordinates with pedestrian crossing signals.- **Actors:** approaching vehicles, waiting pedestrians, an emergency dispatcher, city traffic engineers.
- **Scope:** a single intersection with two perpendicular traffic directions (North-South and East-West), each with its own signal.
- **Goal:** guarantee that opposing, conflicting directions are never both green at once, while supporting configurable timing and pedestrian crossing requests.

The one rule this entire system exists to enforce: **two vehicles from conflicting directions must never both have a green light at the same time.** Every other requirement is secondary to that safety guarantee.

---

## 2. Functional Requirements

1. The system shall control traffic signals for at least two perpendicular directions at one intersection.
2. Each signal shall cycle through RED, GREEN and YELLOW in a safe, predictable order.
3. The system shall support configurable durations for each color, per intersection.
4. The system shall notify pedestrian crossing signals whenever a vehicle signal changes.
5. The system shall support an emergency override that forces a specific direction green for priority vehicles.
6. The system shall support a pedestrian crossing request that can shorten the current green phase.

---

## 3. Non-Functional Requirements

![](../images/traffic-signal/1784890993432-249707706.png)

- **Safety:** the core invariant (never both directions green) must be structurally impossible to violate, not just tested for.
- **Reliability:** the intersection must fail toward a safe state (e.g. flashing red) rather than an undefined one if a component fails.
- **Extensibility:** new timing strategies (e.g. sensor-based adaptive timing) must be addable without changing TrafficSignal or IntersectionController.
- **Observability:** every signal change must be visible to anything that has registered interest, without tight coupling to the signal itself.
- **Thread Safety:** the scheduler thread and an emergency override request may act on the same signal concurrently and must not corrupt its state.

---

## 4. Clarifying Questions

1. Is this system for a single intersection, or a network of intersections that need to coordinate (a "green wave")? Assume single intersection unless stated otherwise.
2. Do pedestrian signals need their own independent timing, or do they always mirror the vehicle signal they are attached to?
3. Should the system support more than two perpendicular directions (e.g. a five-way intersection)?
4. Is persistence required (does signal state need to survive a restart), or is this purely an in-memory control loop?
5. Are timing durations fixed at deployment, or can a traffic engineer change them at runtime?

---

## 5. Assumptions & Constraints

- Exactly one intersection with two perpendicular signal groups: North-South and East-West.
- Pedestrian signals directly mirror their associated vehicle signal (RED vehicle light means WALK is safe).
- Timing strategy is pluggable but fixed-duration timing is the default implementation for this design.
- The scheduler advances phases on a fixed timer; sensor-based dynamic adjustment is discussed as a future extension, not implemented here.
- No persistence layer is required for the core control loop; a database design is still covered separately for audit logging.

---

## 6. Core Entities

![](../images/traffic-signal/1784890994890-100333293.png)

- **SignalColor:** the enum of possible light colors, RED, YELLOW, GREEN.
- **SignalState:** represents the signal’s current color and knows what color comes next.
- **SignalTimingStrategy:** decides how long each color should last.
- **SignalObserver:** anything that needs to react whenever a signal’s color changes.
- **TrafficSignal:** one physical signal for one direction, combining a state, a timing strategy, and a list of observers.
- **IntersectionController:** owns the two perpendicular signals and drives the safe phase cycle between them.

---

## 7. Relationships Between Entities

![](../images/traffic-signal/1784890996368-600542635.png)

- **Composition:** IntersectionController composes its two TrafficSignal instances, they cannot meaningfully exist independently of the controller that coordinates them.
- **Aggregation:** TrafficSignal aggregates a SignalTimingStrategy, the same strategy instance can be shared across multiple signals.
- **Association:** TrafficSignal is associated with zero or more SignalObserver instances, added and removed independently of the signal’s own lifecycle.
- **Realization:** GreenState, YellowState and RedState each realize the SignalState interface; FixedTimingStrategy realizes SignalTimingStrategy; PedestrianSignal realizes SignalObserver.

---

## 8. UML Class Diagram

![](../images/traffic-signal/1784891007898-237562742.png)

Notice the three interfaces at the top of the diagram, SignalState, SignalTimingStrategy and SignalObserver. Every one of the design’s extension points is one of these three interfaces, this is deliberate, and is what section 9 covers in depth.

---

## 9. Design Patterns Used

This design leans on three classic patterns, each solving a distinct problem the intersection actually has.

---

### 9.1 State Pattern

![](../images/traffic-signal/1784890997763-511011006.png)

**Why needed:** a signal’s current color determines both what it does and what it transitions to next, without the State pattern, this logic collapses into if-else chains checking an enum everywhere the color matters. **Why best:** each state class owns exactly its own transition rule, adding a new state (e.g. a flashing amber state for maintenance mode) means adding one new class, not touching existing ones. **What it solves:** keeps transition logic local to each state instead of scattered across the codebase.

---

### 9.2 Strategy Pattern

![](../images/traffic-signal/1784890999317-537432143.png)

**Why needed:** different intersections need different timing rules, a busy highway crossing needs longer green phases than a quiet residential corner, and some intersections may eventually use live sensor data. **Why best:** TrafficSignal never needs to change when a new timing approach is introduced, it only ever calls getDurationSeconds(color). **What it solves:** decouples "how long should this color last" from the signal itself.

---

### 9.3 Observer Pattern

![](../images/traffic-signal/1784891000725-766691900.png)

**Why needed:** pedestrian signals, monitoring dashboards, and potentially connected-vehicle notifications all need to react the instant a signal changes, without TrafficSignal needing to know any of them exist. **Why best:** new observer types can be added (a dashboard, a logging service) without ever touching TrafficSignal’s own code. **What it solves:** keeps TrafficSignal focused purely on its own state, while still supporting an open-ended set of interested listeners.

---

## 10. Class Design

- **TrafficSignal:** responsibility is managing one signal’s current state, its timing, and its observers. Attributes: id, state, timingStrategy, observers. Methods: advance(), forceState(), getCurrentColor(), getCurrentDurationSeconds().
- **IntersectionController:** responsibility is coordinating exactly two signals so they never conflict. Attributes: northSouthSignal, eastWestSignal, phase. Methods: step(), applyPhase() (private).
- **GreenState / YellowState / RedState:** responsibility is knowing one color and its single successor. Attributes: none (stateless). Methods: getColor(), next().
- **FixedTimingStrategy:** responsibility is returning a pre-configured duration per color. Attributes: durations map. Methods: getDurationSeconds(color).
- **PedestrianSignal:** responsibility is reacting to a vehicle signal change by updating a WALK/DON’T WALK indicator. Attributes: crossingId. Methods: onSignalChange(signalId, newColor).

---

## 11. Interface Design

![](../images/traffic-signal/1784891002127-923202828.png)

Each interface exists to isolate one specific axis of change. **SignalTimingStrategy** isolates timing rules, **SignalObserver** isolates reactions to change, and **SignalState** isolates the color transition rules themselves. A new requirement almost always maps to a new implementation of exactly one of these three interfaces, rather than a change to existing, already-tested code.

---

## 12. Sequence Diagrams

Three workflows matter most for this system: the routine phase cycle, an emergency vehicle override, and a pedestrian crossing request.

---

### 12.1 Normal Phase Cycle

![](../images/traffic-signal/1784891009670-989293453.png)

This is the routine, repeating heartbeat of the entire system, the controller sets one signal green and its perpendicular counterpart red, waits out the configured duration, then begins the transition toward the opposite pairing.

---

### 12.2 Emergency Override

![](../images/traffic-signal/1784891011478-275521937.png)

An emergency override bypasses the normal phase timer entirely, forcing the requested direction green and its perpendicular counterpart red immediately, then resuming the normal cycle once released.

---

### 12.3 Pedestrian Crossing Request

![](../images/traffic-signal/1784891012987-77745516.png)

A pedestrian request is never granted instantly, the controller waits for the next safe phase boundary (it never interrupts an in-progress green phase mid-way) before shortening the cycle to grant the crossing.

---

## 13. Important Workflows

![](../images/traffic-signal/1784891003565-909238428.png)

- **Happy path:** controller applies phase 0 (NS green, EW red), waits the configured duration, advances to phase 1 (NS yellow), then phase 2 (EW green, NS red), then phase 3 (EW yellow), then back to phase 0.
- **Failure scenario, missing timing config:** if a timing strategy has no duration registered for a color, getDurationSeconds() throws immediately rather than silently returning a default that could be unsafe.
- **Failure scenario, observer throws:** a broken observer should not be allowed to prevent the signal’s own state from updating correctly, observer notification failures should be isolated and logged, not allowed to propagate back into TrafficSignal.

---

## 14. Public APIs / Methods

- **TrafficSignal.advance():** moves the signal to its state’s next() color and notifies observers.
- **TrafficSignal.forceState(SignalState):** immediately sets a specific state, used by both the controller’s phase cycle and emergency overrides.
- **TrafficSignal.getCurrentColor() / getCurrentDurationSeconds():** read-only accessors for the signal’s current status.
- **IntersectionController.step():** advances the intersection to its next safe phase.
- **SignalTimingStrategy.getDurationSeconds(SignalColor):** the single method every timing strategy must implement.

---

## 15. Exception Handling

![](../images/traffic-signal/1784891004979-734859791.png)

- **Invalid input:** constructing an IntersectionController with two null signals should fail fast with a clear error, an intersection cannot exist without both signals.
- **Resource unavailable:** a timing strategy with a missing color mapping throws an IllegalStateException (Java) / ValueError (Python) / runtime_error (C++) rather than defaulting to an arbitrary duration.
- **Business-rule violation:** any attempted external call that would set both perpendicular signals green must be rejected at the controller level, never exposed as a possible state at all.
- **System failure:** if the scheduler thread crashes mid-cycle, the last applied phase must remain in effect (fail safe), not revert to an undefined or all-green state.

---

## 16. Concurrency Considerations

![](../images/traffic-signal/1784891006383-221006086.png)

The scheduler thread calling step() on a timer, and an emergency dispatcher thread calling forceState() at an arbitrary moment, both touch the same TrafficSignal state. **Both paths must be synchronized around the same lock** so a scheduler-driven transition and an emergency override can never interleave into an invalid intermediate state (for example, one thread reading a stale color while another is mid-update). In Java, this means synchronizing advance()/forceState() on the TrafficSignal instance itself; in Python, a threading.Lock guarding the same two methods; in C++, a std::mutex serving the same purpose.

---

## 17. Extensibility Discussion

- Adding a new timing strategy (e.g. SensorAdaptiveTimingStrategy that shortens green when no cross-traffic is detected) requires only a new class implementing SignalTimingStrategy, zero changes to TrafficSignal or IntersectionController.
- Adding a new observer type (e.g. a ConnectedVehicleNotifier broadcasting signal changes to nearby cars) requires only a new SignalObserver implementation.
- Supporting a third perpendicular direction (a five-way intersection) would require generalizing IntersectionController’s fixed NS/EW fields into a list of signal groups with a more general phase table, a larger but still localized change.
- Future work: coordinating multiple adjacent intersections for a "green wave" would sit as a new layer above IntersectionController, not a modification to it.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** TrafficSignal only manages one signal’s state and notifications, IntersectionController only coordinates phase timing, timing logic lives entirely in SignalTimingStrategy.
- **Open/Closed:** new states, timing strategies, and observers can all be added without modifying existing classes.
- **Liskov Substitution:** any SignalTimingStrategy implementation can replace another without breaking TrafficSignal, since all it relies on is getDurationSeconds().
- **Interface Segregation:** SignalState, SignalTimingStrategy and SignalObserver are each a single narrow method, no implementation is forced to support behavior it does not need.
- **Dependency Inversion:** TrafficSignal depends on the SignalTimingStrategy and SignalObserver interfaces, never on concrete implementations directly.

---

## 19. Edge Cases

- System startup: both signals must initialize into a safe state (one green, one red) before any external caller can interact with them, never both red-then-uninitialized.
- Simultaneous pedestrian requests from both crossings: only one can be granted an early transition per cycle, the second must wait for the following cycle.
- Emergency override requested while a pedestrian crossing is already in progress: the emergency clearance takes priority, but the pedestrian signal must still be safely set to DON’T WALK before the conflicting direction goes green.
- Timing strategy returning a zero or negative duration: should be rejected at configuration time, not discovered mid-cycle.

---

## 20. Complexity Analysis

- **advance() / forceState():** O(k) where k is the number of registered observers for that signal, dominated by the observer notification loop.
- **step():** O(1) phase lookup plus the cost of the two forceState() calls it makes.
- **getDurationSeconds():** O(1) for FixedTimingStrategy’s map lookup.
- **Space:** O(n) for n registered observers per signal, plus O(1) fixed state per signal and per controller.

---

## 21. Database Design

![](../images/traffic-signal/1784891014464-47183675.png)

Even though the live control loop runs in memory, an audit trail and configuration store are still valuable in production. INTERSECTION holds one row per physical intersection, TRAFFIC_SIGNAL one row per direction within it, SIGNAL_STATE_LOG records every color change for auditing and analytics, and TIMING_STRATEGY stores the configured durations so they can be tuned without a code deployment.

---

## 22. Improvements & Follow-Up Questions

- How would you extend this design to coordinate a "green wave" across multiple adjacent intersections?
- How would you incorporate live sensor data (e.g. induction loops detecting waiting vehicles) into the timing strategy safely?
- How would you test that the safety invariant (never both directions green) can never be violated, even under concurrent access?
- How would this design change if the intersection needed to support a dedicated left-turn arrow phase?

---

## Complete Code Implementation

**SignalColor.java / signal_color.py / signal_color part of the C++ header:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        for (SignalColor color : SignalColor.values()) {
            System.out.println(color);
        }
    }
}

enum SignalColor {
    RED, YELLOW, GREEN
}

```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


def main():
    for color in SignalColor:
        print(color.name)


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

enum class SignalColor { RED, YELLOW, GREEN };

// Helper used everywhere we need to print a color, since C++ enums have no built-in name
inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

int main() {
    SignalColor colors[] = {SignalColor::RED, SignalColor::YELLOW, SignalColor::GREEN};
    for (SignalColor color : colors) {
        cout << colorName(color) << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        foreach (SignalColor color in Enum.GetValues(typeof(SignalColor)))
        {
            Console.WriteLine(color);
        }
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

func main() {
	for _, color := range allColors {
		fmt.Println(color)
	}
}

```

**SignalTimingStrategy and FixedTimingStrategy:**

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        SignalTimingStrategy strategy = new FixedTimingStrategy();
        for (SignalColor color : SignalColor.values()) {
            System.out.println(color + " lasts " + strategy.getDurationSeconds(color) + "s");
        }
    }
}

// Strategy pattern: the intersection does not care HOW durations are decided
interface SignalTimingStrategy {
    int getDurationSeconds(SignalColor color);
}

// One concrete strategy: fixed, pre-configured durations per color
class FixedTimingStrategy implements SignalTimingStrategy {
    private final Map<SignalColor, Integer> durations;

    public FixedTimingStrategy() {
        durations = new HashMap<>();
        durations.put(SignalColor.GREEN, 25);
        durations.put(SignalColor.YELLOW, 4);
        durations.put(SignalColor.RED, 30);
    }

    @Override
    public int getDurationSeconds(SignalColor color) {
        if (!durations.containsKey(color)) {
            throw new IllegalStateException("No duration configured for " + color);
        }
        return durations.get(color);
    }
}

enum SignalColor { RED, YELLOW, GREEN }

```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


# Strategy pattern: the intersection does not care HOW durations are decided
class SignalTimingStrategy:
    def get_duration_seconds(self, color):
        raise NotImplementedError


# One concrete strategy: fixed, pre-configured durations per color
class FixedTimingStrategy(SignalTimingStrategy):
    def __init__(self):
        self.durations = {
            SignalColor.GREEN: 25,
            SignalColor.YELLOW: 4,
            SignalColor.RED: 30,
        }

    def get_duration_seconds(self, color):
        if color not in self.durations:
            raise ValueError(f"No duration configured for {color}")
        return self.durations[color]


def main():
    strategy = FixedTimingStrategy()
    for color in SignalColor:
        print(f"{color.name} lasts {strategy.get_duration_seconds(color)}s")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <map>
#include <stdexcept>
#include <iostream>
#include <string>
#include <vector>
#include <memory>
using namespace std;

enum class SignalColor { RED, YELLOW, GREEN };

inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

// Strategy pattern: the intersection does not care HOW durations are decided
class SignalTimingStrategy {
public:
    virtual int getDurationSeconds(SignalColor color) = 0;
    virtual ~SignalTimingStrategy() {}
};

// One concrete strategy: fixed, pre-configured durations per color
class FixedTimingStrategy : public SignalTimingStrategy {
private:
    map<SignalColor, int> durations;

public:
    FixedTimingStrategy() {
        durations[SignalColor::GREEN] = 25;
        durations[SignalColor::YELLOW] = 4;
        durations[SignalColor::RED] = 30;
    }

    int getDurationSeconds(SignalColor color) override {
        if (durations.find(color) == durations.end()) {
            throw runtime_error("No duration configured for this color");
        }
        return durations[color];
    }
};

int main() {
    shared_ptr<SignalTimingStrategy> strategy = make_shared<FixedTimingStrategy>();
    SignalColor colors[] = {SignalColor::RED, SignalColor::YELLOW, SignalColor::GREEN};
    for (SignalColor color : colors) {
        cout << colorName(color) << " lasts " << strategy->getDurationSeconds(color) << "s" << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        SignalTimingStrategy strategy = new FixedTimingStrategy();
        foreach (SignalColor color in Enum.GetValues(typeof(SignalColor)))
        {
            Console.WriteLine(color + " lasts " + strategy.GetDurationSeconds(color) + "s");
        }
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

interface SignalTimingStrategy
{
    int GetDurationSeconds(SignalColor color);
}

class FixedTimingStrategy : SignalTimingStrategy
{
    private readonly Dictionary<SignalColor, int> durations;

    public FixedTimingStrategy()
    {
        durations = new Dictionary<SignalColor, int>();
        durations[SignalColor.GREEN] = 25;
        durations[SignalColor.YELLOW] = 4;
        durations[SignalColor.RED] = 30;
    }

    public int GetDurationSeconds(SignalColor color)
    {
        if (!durations.ContainsKey(color))
        {
            throw new InvalidOperationException("No duration configured for " + color);
        }
        return durations[color];
    }
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

type SignalTimingStrategy interface {
	GetDurationSeconds(color SignalColor) int
}

type FixedTimingStrategy struct {
	durations map[SignalColor]int
}

func NewFixedTimingStrategy() *FixedTimingStrategy {
	durations := map[SignalColor]int{}
	durations[GREEN] = 25
	durations[YELLOW] = 4
	durations[RED] = 30
	return &FixedTimingStrategy{durations: durations}
}

func (s *FixedTimingStrategy) GetDurationSeconds(color SignalColor) int {
	duration, ok := s.durations[color]
	if !ok {
		panic("No duration configured for " + color.String())
	}
	return duration
}

func main() {
	var strategy SignalTimingStrategy = NewFixedTimingStrategy()
	for _, color := range allColors {
		fmt.Printf("%v lasts %ds\n", color, strategy.GetDurationSeconds(color))
	}
}

```

**SignalObserver and PedestrianSignal:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        SignalObserver crossing = new PedestrianSignal("NS-Crossing");
        crossing.onSignalChange("NS-1", SignalColor.GREEN);
        crossing.onSignalChange("NS-1", SignalColor.YELLOW);
        crossing.onSignalChange("NS-1", SignalColor.RED);
    }
}

// Observer pattern: anything that needs to react to a signal change
interface SignalObserver {
    void onSignalChange(String signalId, SignalColor newColor);
}

// One concrete observer: a pedestrian crossing button tied to one signal
class PedestrianSignal implements SignalObserver {
    private final String crossingId;

    public PedestrianSignal(String crossingId) {
        this.crossingId = crossingId;
    }

    @Override
    public void onSignalChange(String signalId, SignalColor newColor) {
        if (newColor == SignalColor.RED) {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal ON");
        } else {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

enum SignalColor { RED, YELLOW, GREEN }

```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


# Observer pattern: anything that needs to react to a signal change
class SignalObserver:
    def on_signal_change(self, signal_id, new_color):
        raise NotImplementedError


# One concrete observer: a pedestrian crossing button tied to one signal
class PedestrianSignal(SignalObserver):
    def __init__(self, crossing_id):
        self.crossing_id = crossing_id

    def on_signal_change(self, signal_id, new_color):
        if new_color == SignalColor.RED:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal ON")
        else:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal OFF")


def main():
    crossing = PedestrianSignal("NS-Crossing")
    crossing.on_signal_change("NS-1", SignalColor.GREEN)
    crossing.on_signal_change("NS-1", SignalColor.YELLOW)
    crossing.on_signal_change("NS-1", SignalColor.RED)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <iostream>
#include <vector>
#include <map>
#include <memory>
#include <stdexcept>
using namespace std;

enum class SignalColor { RED, YELLOW, GREEN };

inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

// Observer pattern: anything that needs to react to a signal change
class SignalObserver {
public:
    virtual void onSignalChange(string signalId, SignalColor newColor) = 0;
    virtual ~SignalObserver() {}
};

// One concrete observer: a pedestrian crossing button tied to one signal
class PedestrianSignal : public SignalObserver {
private:
    string crossingId;

public:
    PedestrianSignal(string crossingId) : crossingId(crossingId) {}

    void onSignalChange(string signalId, SignalColor newColor) override {
        if (newColor == SignalColor::RED) {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal ON" << endl;
        } else {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal OFF" << endl;
        }
    }
};

int main() {
    shared_ptr<SignalObserver> crossing = make_shared<PedestrianSignal>("NS-Crossing");
    crossing->onSignalChange("NS-1", SignalColor::GREEN);
    crossing->onSignalChange("NS-1", SignalColor::YELLOW);
    crossing->onSignalChange("NS-1", SignalColor::RED);
    return 0;
}

```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        SignalObserver crossing = new PedestrianSignal("NS-Crossing");
        crossing.OnSignalChange("NS-1", SignalColor.GREEN);
        crossing.OnSignalChange("NS-1", SignalColor.YELLOW);
        crossing.OnSignalChange("NS-1", SignalColor.RED);
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

interface SignalObserver
{
    void OnSignalChange(string signalId, SignalColor newColor);
}

class PedestrianSignal : SignalObserver
{
    private readonly string crossingId;

    public PedestrianSignal(string crossingId)
    {
        this.crossingId = crossingId;
    }

    public void OnSignalChange(string signalId, SignalColor newColor)
    {
        if (newColor == SignalColor.RED)
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal ON");
        }
        else
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

type SignalObserver interface {
	OnSignalChange(signalID string, newColor SignalColor)
}

type PedestrianSignal struct {
	crossingID string
}

func NewPedestrianSignal(crossingID string) *PedestrianSignal {
	return &PedestrianSignal{crossingID: crossingID}
}

func (p *PedestrianSignal) OnSignalChange(signalID string, newColor SignalColor) {
	if newColor == RED {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal ON")
	} else {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal OFF")
	}
}

func main() {
	var crossing SignalObserver = NewPedestrianSignal("NS-Crossing")
	crossing.OnSignalChange("NS-1", GREEN)
	crossing.OnSignalChange("NS-1", YELLOW)
	crossing.OnSignalChange("NS-1", RED)
}

```

**SignalState and its three implementations:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        SignalState state = new RedState();
        for (int i = 0; i < 4; i++) {
            System.out.println("Step " + i + ": " + state.getColor());
            state = state.next();
        }
    }
}

// State pattern: each state knows its own color and exactly what comes next
interface SignalState {
    SignalColor getColor();
    SignalState next();
}

class GreenState implements SignalState {
    @Override
    public SignalColor getColor() { return SignalColor.GREEN; }

    @Override
    public SignalState next() { return new YellowState(); }
}

class YellowState implements SignalState {
    @Override
    public SignalColor getColor() { return SignalColor.YELLOW; }

    @Override
    public SignalState next() { return new RedState(); }
}

class RedState implements SignalState {
    @Override
    public SignalColor getColor() { return SignalColor.RED; }

    @Override
    public SignalState next() { return new GreenState(); }
}

enum SignalColor { RED, YELLOW, GREEN }

```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


# State pattern: each state knows its own color and exactly what comes next
class SignalState:
    def get_color(self):
        raise NotImplementedError

    def next(self):
        raise NotImplementedError


class GreenState(SignalState):
    def get_color(self):
        return SignalColor.GREEN

    def next(self):
        return YellowState()


class YellowState(SignalState):
    def get_color(self):
        return SignalColor.YELLOW

    def next(self):
        return RedState()


class RedState(SignalState):
    def get_color(self):
        return SignalColor.RED

    def next(self):
        return GreenState()


def main():
    state = RedState()
    for i in range(4):
        print(f"Step {i}: {state.get_color().name}")
        state = state.next()


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <memory>
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <stdexcept>
using namespace std;

enum class SignalColor { RED, YELLOW, GREEN };

inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

// State pattern: each state knows its own color and exactly what comes next
class SignalState {
public:
    virtual SignalColor getColor() = 0;
    virtual shared_ptr<SignalState> next() = 0;
    virtual ~SignalState() {}
};

class GreenState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::GREEN; }
    shared_ptr<SignalState> next() override;
};

class YellowState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::YELLOW; }
    shared_ptr<SignalState> next() override;
};

class RedState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::RED; }
    shared_ptr<SignalState> next() override;
};

// Defined after all three classes exist, since each next() refers to the other two
shared_ptr<SignalState> GreenState::next() { return make_shared<YellowState>(); }
shared_ptr<SignalState> YellowState::next() { return make_shared<RedState>(); }
shared_ptr<SignalState> RedState::next() { return make_shared<GreenState>(); }

int main() {
    shared_ptr<SignalState> state = make_shared<RedState>();
    for (int i = 0; i < 4; i++) {
        cout << "Step " << i << ": " << colorName(state->getColor()) << endl;
        state = state->next();
    }
    return 0;
}

```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        SignalState state = new RedState();
        for (int i = 0; i < 4; i++)
        {
            Console.WriteLine("Step " + i + ": " + state.GetColor());
            state = state.Next();
        }
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

interface SignalState
{
    SignalColor GetColor();
    SignalState Next();
}

class GreenState : SignalState
{
    public SignalColor GetColor() { return SignalColor.GREEN; }
    public SignalState Next() { return new YellowState(); }
}

class YellowState : SignalState
{
    public SignalColor GetColor() { return SignalColor.YELLOW; }
    public SignalState Next() { return new RedState(); }
}

class RedState : SignalState
{
    public SignalColor GetColor() { return SignalColor.RED; }
    public SignalState Next() { return new GreenState(); }
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

type SignalState interface {
	GetColor() SignalColor
	Next() SignalState
}

type GreenState struct{}

func (GreenState) GetColor() SignalColor { return GREEN }
func (GreenState) Next() SignalState     { return YellowState{} }

type YellowState struct{}

func (YellowState) GetColor() SignalColor { return YELLOW }
func (YellowState) Next() SignalState     { return RedState{} }

type RedState struct{}

func (RedState) GetColor() SignalColor { return RED }
func (RedState) Next() SignalState     { return GreenState{} }

func main() {
	var state SignalState = RedState{}
	for i := 0; i < 4; i++ {
		fmt.Printf("Step %d: %v\n", i, state.GetColor())
		state = state.Next()
	}
}

```

**TrafficSignal:**

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        TrafficSignal signal = new TrafficSignal("NS-1", new FixedTimingStrategy());
        signal.addObserver(new PedestrianSignal("NS-Crossing"));
        System.out.println(signal.getId() + " starts at " + signal.getCurrentColor()
            + " (" + signal.getCurrentDurationSeconds() + "s)");
        for (int i = 0; i < 3; i++) {
            signal.advance();
            System.out.println(signal.getId() + " is now " + signal.getCurrentColor()
                + " (" + signal.getCurrentDurationSeconds() + "s)");
        }
        signal.forceState(new GreenState());
        System.out.println(signal.getId() + " forced to " + signal.getCurrentColor()
            + " (" + signal.getCurrentDurationSeconds() + "s)");
    }
}

// TrafficSignal ties together a State (current color), a Strategy (timing),
// and a list of Observers (things that react to a change)
class TrafficSignal {
    private final String id;
    private SignalState state;
    private final SignalTimingStrategy timingStrategy;
    private final List<SignalObserver> observers = new ArrayList<>();

    public TrafficSignal(String id, SignalTimingStrategy timingStrategy) {
        this.id = id;
        this.timingStrategy = timingStrategy;
        this.state = new RedState(); // every signal starts safely at red
    }

    public void addObserver(SignalObserver observer) {
        observers.add(observer);
    }

    public void advance() {
        state = state.next();
        notifyObservers();
    }

    public void forceState(SignalState newState) {
        state = newState;
        notifyObservers();
    }

    private void notifyObservers() {
        for (SignalObserver observer : observers) {
            observer.onSignalChange(id, state.getColor());
        }
    }

    public SignalColor getCurrentColor() {
        return state.getColor();
    }

    public int getCurrentDurationSeconds() {
        return timingStrategy.getDurationSeconds(state.getColor());
    }

    public String getId() {
        return id;
    }
}

enum SignalColor { RED, YELLOW, GREEN }

interface SignalTimingStrategy {
    int getDurationSeconds(SignalColor color);
}

class FixedTimingStrategy implements SignalTimingStrategy {
    private final Map<SignalColor, Integer> durations;

    FixedTimingStrategy() {
        durations = new HashMap<>();
        durations.put(SignalColor.GREEN, 25);
        durations.put(SignalColor.YELLOW, 4);
        durations.put(SignalColor.RED, 30);
    }

    public int getDurationSeconds(SignalColor color) {
        if (!durations.containsKey(color)) {
            throw new IllegalStateException("No duration configured for " + color);
        }
        return durations.get(color);
    }
}

interface SignalObserver {
    void onSignalChange(String signalId, SignalColor newColor);
}

class PedestrianSignal implements SignalObserver {
    private final String crossingId;

    PedestrianSignal(String crossingId) {
        this.crossingId = crossingId;
    }

    public void onSignalChange(String signalId, SignalColor newColor) {
        if (newColor == SignalColor.RED) {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal ON");
        } else {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

interface SignalState {
    SignalColor getColor();
    SignalState next();
}

class GreenState implements SignalState {
    public SignalColor getColor() { return SignalColor.GREEN; }
    public SignalState next() { return new YellowState(); }
}

class YellowState implements SignalState {
    public SignalColor getColor() { return SignalColor.YELLOW; }
    public SignalState next() { return new RedState(); }
}

class RedState implements SignalState {
    public SignalColor getColor() { return SignalColor.RED; }
    public SignalState next() { return new GreenState(); }
}

```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


class SignalTimingStrategy:
    def get_duration_seconds(self, color):
        raise NotImplementedError


class FixedTimingStrategy(SignalTimingStrategy):
    def __init__(self):
        self.durations = {
            SignalColor.GREEN: 25,
            SignalColor.YELLOW: 4,
            SignalColor.RED: 30,
        }

    def get_duration_seconds(self, color):
        if color not in self.durations:
            raise ValueError(f"No duration configured for {color}")
        return self.durations[color]


class SignalObserver:
    def on_signal_change(self, signal_id, new_color):
        raise NotImplementedError


class PedestrianSignal(SignalObserver):
    def __init__(self, crossing_id):
        self.crossing_id = crossing_id

    def on_signal_change(self, signal_id, new_color):
        if new_color == SignalColor.RED:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal ON")
        else:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal OFF")


class SignalState:
    def get_color(self):
        raise NotImplementedError

    def next(self):
        raise NotImplementedError


class GreenState(SignalState):
    def get_color(self):
        return SignalColor.GREEN

    def next(self):
        return YellowState()


class YellowState(SignalState):
    def get_color(self):
        return SignalColor.YELLOW

    def next(self):
        return RedState()


class RedState(SignalState):
    def get_color(self):
        return SignalColor.RED

    def next(self):
        return GreenState()


# TrafficSignal ties together a State (current color), a Strategy (timing),
# and a list of Observers (things that react to a change)
class TrafficSignal:
    def __init__(self, signal_id, timing_strategy):
        self.id = signal_id
        self.timing_strategy = timing_strategy
        self.state = RedState()  # every signal starts safely at red
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def advance(self):
        self.state = self.state.next()
        self._notify_observers()

    def force_state(self, new_state):
        self.state = new_state
        self._notify_observers()

    def _notify_observers(self):
        for observer in self.observers:
            observer.on_signal_change(self.id, self.state.get_color())

    def get_current_color(self):
        return self.state.get_color()

    def get_current_duration_seconds(self):
        return self.timing_strategy.get_duration_seconds(self.state.get_color())

    def get_id(self):
        return self.id


def main():
    signal = TrafficSignal("NS-1", FixedTimingStrategy())
    signal.add_observer(PedestrianSignal("NS-Crossing"))
    print(f"{signal.get_id()} starts at {signal.get_current_color().name} "
          f"({signal.get_current_duration_seconds()}s)")
    for _ in range(3):
        signal.advance()
        print(f"{signal.get_id()} is now {signal.get_current_color().name} "
              f"({signal.get_current_duration_seconds()}s)")
    signal.force_state(GreenState())
    print(f"{signal.get_id()} forced to {signal.get_current_color().name} "
          f"({signal.get_current_duration_seconds()}s)")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <memory>
#include <iostream>
#include <map>
#include <stdexcept>
using namespace std;

enum class SignalColor { RED, YELLOW, GREEN };

inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

class SignalTimingStrategy {
public:
    virtual int getDurationSeconds(SignalColor color) = 0;
    virtual ~SignalTimingStrategy() {}
};

class FixedTimingStrategy : public SignalTimingStrategy {
private:
    map<SignalColor, int> durations;

public:
    FixedTimingStrategy() {
        durations[SignalColor::GREEN] = 25;
        durations[SignalColor::YELLOW] = 4;
        durations[SignalColor::RED] = 30;
    }

    int getDurationSeconds(SignalColor color) override {
        if (durations.find(color) == durations.end()) {
            throw runtime_error("No duration configured for this color");
        }
        return durations[color];
    }
};

class SignalObserver {
public:
    virtual void onSignalChange(string signalId, SignalColor newColor) = 0;
    virtual ~SignalObserver() {}
};

class PedestrianSignal : public SignalObserver {
private:
    string crossingId;

public:
    PedestrianSignal(string crossingId) : crossingId(crossingId) {}

    void onSignalChange(string signalId, SignalColor newColor) override {
        if (newColor == SignalColor::RED) {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal ON" << endl;
        } else {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal OFF" << endl;
        }
    }
};

class SignalState {
public:
    virtual SignalColor getColor() = 0;
    virtual shared_ptr<SignalState> next() = 0;
    virtual ~SignalState() {}
};

class GreenState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::GREEN; }
    shared_ptr<SignalState> next() override;
};

class YellowState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::YELLOW; }
    shared_ptr<SignalState> next() override;
};

class RedState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::RED; }
    shared_ptr<SignalState> next() override;
};

shared_ptr<SignalState> GreenState::next() { return make_shared<YellowState>(); }
shared_ptr<SignalState> YellowState::next() { return make_shared<RedState>(); }
shared_ptr<SignalState> RedState::next() { return make_shared<GreenState>(); }

// TrafficSignal ties together a State (current color), a Strategy (timing),
// and a list of Observers (things that react to a change)
class TrafficSignal {
private:
    string id;
    shared_ptr<SignalState> state;
    shared_ptr<SignalTimingStrategy> timingStrategy;
    vector<shared_ptr<SignalObserver>> observers;

    void notifyObservers() {
        for (auto& observer : observers) {
            observer->onSignalChange(id, state->getColor());
        }
    }

public:
    TrafficSignal(string id, shared_ptr<SignalTimingStrategy> timingStrategy)
        : id(id), timingStrategy(timingStrategy), state(make_shared<RedState>()) {}

    void addObserver(shared_ptr<SignalObserver> observer) {
        observers.push_back(observer);
    }

    void advance() {
        state = state->next();
        notifyObservers();
    }

    void forceState(shared_ptr<SignalState> newState) {
        state = newState;
        notifyObservers();
    }

    SignalColor getCurrentColor() { return state->getColor(); }

    int getCurrentDurationSeconds() { return timingStrategy->getDurationSeconds(state->getColor()); }

    string getId() { return id; }
};

int main() {
    auto signal = make_shared<TrafficSignal>("NS-1", make_shared<FixedTimingStrategy>());
    signal->addObserver(make_shared<PedestrianSignal>("NS-Crossing"));
    cout << signal->getId() << " starts at " << colorName(signal->getCurrentColor())
         << " (" << signal->getCurrentDurationSeconds() << "s)" << endl;
    for (int i = 0; i < 3; i++) {
        signal->advance();
        cout << signal->getId() << " is now " << colorName(signal->getCurrentColor())
             << " (" << signal->getCurrentDurationSeconds() << "s)" << endl;
    }
    signal->forceState(make_shared<GreenState>());
    cout << signal->getId() << " forced to " << colorName(signal->getCurrentColor())
         << " (" << signal->getCurrentDurationSeconds() << "s)" << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        TrafficSignal signal = new TrafficSignal("NS-1", new FixedTimingStrategy());
        signal.AddObserver(new PedestrianSignal("NS-Crossing"));
        Console.WriteLine(signal.GetId() + " starts at " + signal.GetCurrentColor()
            + " (" + signal.GetCurrentDurationSeconds() + "s)");
        for (int i = 0; i < 3; i++)
        {
            signal.Advance();
            Console.WriteLine(signal.GetId() + " is now " + signal.GetCurrentColor()
                + " (" + signal.GetCurrentDurationSeconds() + "s)");
        }
        signal.ForceState(new GreenState());
        Console.WriteLine(signal.GetId() + " forced to " + signal.GetCurrentColor()
            + " (" + signal.GetCurrentDurationSeconds() + "s)");
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

interface SignalTimingStrategy
{
    int GetDurationSeconds(SignalColor color);
}

class FixedTimingStrategy : SignalTimingStrategy
{
    private readonly Dictionary<SignalColor, int> durations;

    public FixedTimingStrategy()
    {
        durations = new Dictionary<SignalColor, int>();
        durations[SignalColor.GREEN] = 25;
        durations[SignalColor.YELLOW] = 4;
        durations[SignalColor.RED] = 30;
    }

    public int GetDurationSeconds(SignalColor color)
    {
        if (!durations.ContainsKey(color))
        {
            throw new InvalidOperationException("No duration configured for " + color);
        }
        return durations[color];
    }
}

interface SignalObserver
{
    void OnSignalChange(string signalId, SignalColor newColor);
}

class PedestrianSignal : SignalObserver
{
    private readonly string crossingId;

    public PedestrianSignal(string crossingId)
    {
        this.crossingId = crossingId;
    }

    public void OnSignalChange(string signalId, SignalColor newColor)
    {
        if (newColor == SignalColor.RED)
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal ON");
        }
        else
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

interface SignalState
{
    SignalColor GetColor();
    SignalState Next();
}

class GreenState : SignalState
{
    public SignalColor GetColor() { return SignalColor.GREEN; }
    public SignalState Next() { return new YellowState(); }
}

class YellowState : SignalState
{
    public SignalColor GetColor() { return SignalColor.YELLOW; }
    public SignalState Next() { return new RedState(); }
}

class RedState : SignalState
{
    public SignalColor GetColor() { return SignalColor.RED; }
    public SignalState Next() { return new GreenState(); }
}

class TrafficSignal
{
    private readonly string id;
    private SignalState state;
    private readonly SignalTimingStrategy timingStrategy;
    private readonly List<SignalObserver> observers = new List<SignalObserver>();

    public TrafficSignal(string id, SignalTimingStrategy timingStrategy)
    {
        this.id = id;
        this.timingStrategy = timingStrategy;
        this.state = new RedState();
    }

    public void AddObserver(SignalObserver observer)
    {
        observers.Add(observer);
    }

    public void Advance()
    {
        state = state.Next();
        NotifyObservers();
    }

    public void ForceState(SignalState newState)
    {
        state = newState;
        NotifyObservers();
    }

    private void NotifyObservers()
    {
        foreach (SignalObserver observer in observers)
        {
            observer.OnSignalChange(id, state.GetColor());
        }
    }

    public SignalColor GetCurrentColor()
    {
        return state.GetColor();
    }

    public int GetCurrentDurationSeconds()
    {
        return timingStrategy.GetDurationSeconds(state.GetColor());
    }

    public string GetId()
    {
        return id;
    }
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

type SignalTimingStrategy interface {
	GetDurationSeconds(color SignalColor) int
}

type FixedTimingStrategy struct {
	durations map[SignalColor]int
}

func NewFixedTimingStrategy() *FixedTimingStrategy {
	durations := map[SignalColor]int{}
	durations[GREEN] = 25
	durations[YELLOW] = 4
	durations[RED] = 30
	return &FixedTimingStrategy{durations: durations}
}

func (s *FixedTimingStrategy) GetDurationSeconds(color SignalColor) int {
	duration, ok := s.durations[color]
	if !ok {
		panic("No duration configured for " + color.String())
	}
	return duration
}

type SignalObserver interface {
	OnSignalChange(signalID string, newColor SignalColor)
}

type PedestrianSignal struct {
	crossingID string
}

func NewPedestrianSignal(crossingID string) *PedestrianSignal {
	return &PedestrianSignal{crossingID: crossingID}
}

func (p *PedestrianSignal) OnSignalChange(signalID string, newColor SignalColor) {
	if newColor == RED {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal ON")
	} else {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal OFF")
	}
}

type SignalState interface {
	GetColor() SignalColor
	Next() SignalState
}

type GreenState struct{}

func (GreenState) GetColor() SignalColor { return GREEN }
func (GreenState) Next() SignalState     { return YellowState{} }

type YellowState struct{}

func (YellowState) GetColor() SignalColor { return YELLOW }
func (YellowState) Next() SignalState     { return RedState{} }

type RedState struct{}

func (RedState) GetColor() SignalColor { return RED }
func (RedState) Next() SignalState     { return GreenState{} }

type TrafficSignal struct {
	id             string
	state          SignalState
	timingStrategy SignalTimingStrategy
	observers      []SignalObserver
}

func NewTrafficSignal(id string, timingStrategy SignalTimingStrategy) *TrafficSignal {
	return &TrafficSignal{id: id, timingStrategy: timingStrategy, state: RedState{}}
}

func (t *TrafficSignal) AddObserver(observer SignalObserver) {
	t.observers = append(t.observers, observer)
}

func (t *TrafficSignal) Advance() {
	t.state = t.state.Next()
	t.notifyObservers()
}

func (t *TrafficSignal) ForceState(newState SignalState) {
	t.state = newState
	t.notifyObservers()
}

func (t *TrafficSignal) notifyObservers() {
	for _, observer := range t.observers {
		observer.OnSignalChange(t.id, t.state.GetColor())
	}
}

func (t *TrafficSignal) GetCurrentColor() SignalColor {
	return t.state.GetColor()
}

func (t *TrafficSignal) GetCurrentDurationSeconds() int {
	return t.timingStrategy.GetDurationSeconds(t.state.GetColor())
}

func (t *TrafficSignal) GetID() string {
	return t.id
}

func main() {
	signal := NewTrafficSignal("NS-1", NewFixedTimingStrategy())
	signal.AddObserver(NewPedestrianSignal("NS-Crossing"))
	fmt.Printf("%s starts at %v (%ds)\n", signal.GetID(), signal.GetCurrentColor(), signal.GetCurrentDurationSeconds())
	for i := 0; i < 3; i++ {
		signal.Advance()
		fmt.Printf("%s is now %v (%ds)\n", signal.GetID(), signal.GetCurrentColor(), signal.GetCurrentDurationSeconds())
	}
	signal.ForceState(GreenState{})
	fmt.Printf("%s forced to %v (%ds)\n", signal.GetID(), signal.GetCurrentColor(), signal.GetCurrentDurationSeconds())
}

```

**IntersectionController:**

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        SignalTimingStrategy strategy = new FixedTimingStrategy();
        TrafficSignal northSouth = new TrafficSignal("NS-1", strategy);
        TrafficSignal eastWest = new TrafficSignal("EW-1", strategy);

        northSouth.addObserver(new PedestrianSignal("NS-Crossing"));
        eastWest.addObserver(new PedestrianSignal("EW-Crossing"));

        IntersectionController controller = new IntersectionController(northSouth, eastWest);

        for (int i = 0; i < 4; i++) {
            System.out.println("Phase " + i + ": NS=" + northSouth.getCurrentColor()
                + " (" + northSouth.getCurrentDurationSeconds() + "s), EW="
                + eastWest.getCurrentColor() + " (" + eastWest.getCurrentDurationSeconds() + "s)");
            controller.step();
        }
    }
}

// Drives a 4-phase cycle and enforces the intersection's core safety invariant:
// North-South and East-West are NEVER both green at the same time
class IntersectionController {
    private final TrafficSignal northSouthSignal;
    private final TrafficSignal eastWestSignal;
    private int phase; // 0=NS green, 1=NS yellow, 2=EW green, 3=EW yellow

    public IntersectionController(TrafficSignal northSouthSignal, TrafficSignal eastWestSignal) {
        this.northSouthSignal = northSouthSignal;
        this.eastWestSignal = eastWestSignal;
        this.phase = 0;
        applyPhase();
    }

    private void applyPhase() {
        switch (phase) {
            case 0:
                northSouthSignal.forceState(new GreenState());
                eastWestSignal.forceState(new RedState());
                break;
            case 1:
                northSouthSignal.forceState(new YellowState());
                eastWestSignal.forceState(new RedState());
                break;
            case 2:
                northSouthSignal.forceState(new RedState());
                eastWestSignal.forceState(new GreenState());
                break;
            case 3:
                northSouthSignal.forceState(new RedState());
                eastWestSignal.forceState(new YellowState());
                break;
        }
    }

    public void step() {
        phase = (phase + 1) % 4;
        applyPhase();
    }
}

enum SignalColor { RED, YELLOW, GREEN }

interface SignalTimingStrategy {
    int getDurationSeconds(SignalColor color);
}

class FixedTimingStrategy implements SignalTimingStrategy {
    private final Map<SignalColor, Integer> durations;

    FixedTimingStrategy() {
        durations = new HashMap<>();
        durations.put(SignalColor.GREEN, 25);
        durations.put(SignalColor.YELLOW, 4);
        durations.put(SignalColor.RED, 30);
    }

    public int getDurationSeconds(SignalColor color) {
        if (!durations.containsKey(color)) {
            throw new IllegalStateException("No duration configured for " + color);
        }
        return durations.get(color);
    }
}

interface SignalObserver {
    void onSignalChange(String signalId, SignalColor newColor);
}

class PedestrianSignal implements SignalObserver {
    private final String crossingId;

    PedestrianSignal(String crossingId) {
        this.crossingId = crossingId;
    }

    public void onSignalChange(String signalId, SignalColor newColor) {
        if (newColor == SignalColor.RED) {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal ON");
        } else {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

interface SignalState {
    SignalColor getColor();
    SignalState next();
}

class GreenState implements SignalState {
    public SignalColor getColor() { return SignalColor.GREEN; }
    public SignalState next() { return new YellowState(); }
}

class YellowState implements SignalState {
    public SignalColor getColor() { return SignalColor.YELLOW; }
    public SignalState next() { return new RedState(); }
}

class RedState implements SignalState {
    public SignalColor getColor() { return SignalColor.RED; }
    public SignalState next() { return new GreenState(); }
}

class TrafficSignal {
    private final String id;
    private SignalState state;
    private final SignalTimingStrategy timingStrategy;
    private final List<SignalObserver> observers = new ArrayList<>();

    TrafficSignal(String id, SignalTimingStrategy timingStrategy) {
        this.id = id;
        this.timingStrategy = timingStrategy;
        this.state = new RedState();
    }

    void addObserver(SignalObserver observer) {
        observers.add(observer);
    }

    void advance() {
        state = state.next();
        notifyObservers();
    }

    void forceState(SignalState newState) {
        state = newState;
        notifyObservers();
    }

    private void notifyObservers() {
        for (SignalObserver observer : observers) {
            observer.onSignalChange(id, state.getColor());
        }
    }

    SignalColor getCurrentColor() { return state.getColor(); }

    int getCurrentDurationSeconds() { return timingStrategy.getDurationSeconds(state.getColor()); }
}

```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


class SignalTimingStrategy:
    def get_duration_seconds(self, color):
        raise NotImplementedError


class FixedTimingStrategy(SignalTimingStrategy):
    def __init__(self):
        self.durations = {
            SignalColor.GREEN: 25,
            SignalColor.YELLOW: 4,
            SignalColor.RED: 30,
        }

    def get_duration_seconds(self, color):
        if color not in self.durations:
            raise ValueError(f"No duration configured for {color}")
        return self.durations[color]


class SignalObserver:
    def on_signal_change(self, signal_id, new_color):
        raise NotImplementedError


class PedestrianSignal(SignalObserver):
    def __init__(self, crossing_id):
        self.crossing_id = crossing_id

    def on_signal_change(self, signal_id, new_color):
        if new_color == SignalColor.RED:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal ON")
        else:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal OFF")


class SignalState:
    def get_color(self):
        raise NotImplementedError

    def next(self):
        raise NotImplementedError


class GreenState(SignalState):
    def get_color(self):
        return SignalColor.GREEN

    def next(self):
        return YellowState()


class YellowState(SignalState):
    def get_color(self):
        return SignalColor.YELLOW

    def next(self):
        return RedState()


class RedState(SignalState):
    def get_color(self):
        return SignalColor.RED

    def next(self):
        return GreenState()


class TrafficSignal:
    def __init__(self, signal_id, timing_strategy):
        self.id = signal_id
        self.timing_strategy = timing_strategy
        self.state = RedState()
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def advance(self):
        self.state = self.state.next()
        self._notify_observers()

    def force_state(self, new_state):
        self.state = new_state
        self._notify_observers()

    def _notify_observers(self):
        for observer in self.observers:
            observer.on_signal_change(self.id, self.state.get_color())

    def get_current_color(self):
        return self.state.get_color()

    def get_current_duration_seconds(self):
        return self.timing_strategy.get_duration_seconds(self.state.get_color())


# Drives a 4-phase cycle and enforces the intersection's core safety invariant:
# North-South and East-West are NEVER both green at the same time
class IntersectionController:
    def __init__(self, north_south_signal, east_west_signal):
        self.north_south_signal = north_south_signal
        self.east_west_signal = east_west_signal
        self.phase = 0  # 0=NS green, 1=NS yellow, 2=EW green, 3=EW yellow
        self._apply_phase()

    def _apply_phase(self):
        if self.phase == 0:
            self.north_south_signal.force_state(GreenState())
            self.east_west_signal.force_state(RedState())
        elif self.phase == 1:
            self.north_south_signal.force_state(YellowState())
            self.east_west_signal.force_state(RedState())
        elif self.phase == 2:
            self.north_south_signal.force_state(RedState())
            self.east_west_signal.force_state(GreenState())
        elif self.phase == 3:
            self.north_south_signal.force_state(RedState())
            self.east_west_signal.force_state(YellowState())

    def step(self):
        self.phase = (self.phase + 1) % 4
        self._apply_phase()


def main():
    strategy = FixedTimingStrategy()
    north_south = TrafficSignal("NS-1", strategy)
    east_west = TrafficSignal("EW-1", strategy)

    north_south.add_observer(PedestrianSignal("NS-Crossing"))
    east_west.add_observer(PedestrianSignal("EW-Crossing"))

    controller = IntersectionController(north_south, east_west)

    for i in range(4):
        print(f"Phase {i}: NS={north_south.get_current_color().name} "
              f"({north_south.get_current_duration_seconds()}s), "
              f"EW={east_west.get_current_color().name} "
              f"({east_west.get_current_duration_seconds()}s)")
        controller.step()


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

enum class SignalColor { RED, YELLOW, GREEN };

inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

class SignalTimingStrategy {
public:
    virtual int getDurationSeconds(SignalColor color) = 0;
    virtual ~SignalTimingStrategy() {}
};

class FixedTimingStrategy : public SignalTimingStrategy {
private:
    map<SignalColor, int> durations;

public:
    FixedTimingStrategy() {
        durations[SignalColor::GREEN] = 25;
        durations[SignalColor::YELLOW] = 4;
        durations[SignalColor::RED] = 30;
    }

    int getDurationSeconds(SignalColor color) override {
        if (durations.find(color) == durations.end()) {
            throw runtime_error("No duration configured for this color");
        }
        return durations[color];
    }
};

class SignalObserver {
public:
    virtual void onSignalChange(string signalId, SignalColor newColor) = 0;
    virtual ~SignalObserver() {}
};

class PedestrianSignal : public SignalObserver {
private:
    string crossingId;

public:
    PedestrianSignal(string crossingId) : crossingId(crossingId) {}

    void onSignalChange(string signalId, SignalColor newColor) override {
        if (newColor == SignalColor::RED) {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal ON" << endl;
        } else {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal OFF" << endl;
        }
    }
};

class SignalState {
public:
    virtual SignalColor getColor() = 0;
    virtual shared_ptr<SignalState> next() = 0;
    virtual ~SignalState() {}
};

class GreenState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::GREEN; }
    shared_ptr<SignalState> next() override;
};

class YellowState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::YELLOW; }
    shared_ptr<SignalState> next() override;
};

class RedState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::RED; }
    shared_ptr<SignalState> next() override;
};

shared_ptr<SignalState> GreenState::next() { return make_shared<YellowState>(); }
shared_ptr<SignalState> YellowState::next() { return make_shared<RedState>(); }
shared_ptr<SignalState> RedState::next() { return make_shared<GreenState>(); }

class TrafficSignal {
private:
    string id;
    shared_ptr<SignalState> state;
    shared_ptr<SignalTimingStrategy> timingStrategy;
    vector<shared_ptr<SignalObserver>> observers;

    void notifyObservers() {
        for (auto& observer : observers) {
            observer->onSignalChange(id, state->getColor());
        }
    }

public:
    TrafficSignal(string id, shared_ptr<SignalTimingStrategy> timingStrategy)
        : id(id), timingStrategy(timingStrategy), state(make_shared<RedState>()) {}

    void addObserver(shared_ptr<SignalObserver> observer) {
        observers.push_back(observer);
    }

    void advance() {
        state = state->next();
        notifyObservers();
    }

    void forceState(shared_ptr<SignalState> newState) {
        state = newState;
        notifyObservers();
    }

    SignalColor getCurrentColor() { return state->getColor(); }

    int getCurrentDurationSeconds() { return timingStrategy->getDurationSeconds(state->getColor()); }
};

// Drives a 4-phase cycle and enforces the intersection's core safety invariant:
// North-South and East-West are NEVER both green at the same time
class IntersectionController {
private:
    shared_ptr<TrafficSignal> northSouthSignal;
    shared_ptr<TrafficSignal> eastWestSignal;
    int phase; // 0=NS green, 1=NS yellow, 2=EW green, 3=EW yellow

    void applyPhase() {
        switch (phase) {
            case 0:
                northSouthSignal->forceState(make_shared<GreenState>());
                eastWestSignal->forceState(make_shared<RedState>());
                break;
            case 1:
                northSouthSignal->forceState(make_shared<YellowState>());
                eastWestSignal->forceState(make_shared<RedState>());
                break;
            case 2:
                northSouthSignal->forceState(make_shared<RedState>());
                eastWestSignal->forceState(make_shared<GreenState>());
                break;
            case 3:
                northSouthSignal->forceState(make_shared<RedState>());
                eastWestSignal->forceState(make_shared<YellowState>());
                break;
        }
    }

public:
    IntersectionController(shared_ptr<TrafficSignal> ns, shared_ptr<TrafficSignal> ew)
        : northSouthSignal(ns), eastWestSignal(ew), phase(0) {
        applyPhase();
    }

    void step() {
        phase = (phase + 1) % 4;
        applyPhase();
    }
};

int main() {
    shared_ptr<SignalTimingStrategy> strategy = make_shared<FixedTimingStrategy>();
    auto northSouth = make_shared<TrafficSignal>("NS-1", strategy);
    auto eastWest = make_shared<TrafficSignal>("EW-1", strategy);

    northSouth->addObserver(make_shared<PedestrianSignal>("NS-Crossing"));
    eastWest->addObserver(make_shared<PedestrianSignal>("EW-Crossing"));

    IntersectionController controller(northSouth, eastWest);

    for (int i = 0; i < 4; i++) {
        cout << "Phase " << i << ": NS=" << colorName(northSouth->getCurrentColor())
             << " (" << northSouth->getCurrentDurationSeconds() << "s), EW="
             << colorName(eastWest->getCurrentColor()) << " ("
             << eastWest->getCurrentDurationSeconds() << "s)" << endl;
        controller.step();
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        SignalTimingStrategy strategy = new FixedTimingStrategy();
        TrafficSignal northSouth = new TrafficSignal("NS-1", strategy);
        TrafficSignal eastWest = new TrafficSignal("EW-1", strategy);

        northSouth.AddObserver(new PedestrianSignal("NS-Crossing"));
        eastWest.AddObserver(new PedestrianSignal("EW-Crossing"));

        IntersectionController controller = new IntersectionController(northSouth, eastWest);

        for (int i = 0; i < 4; i++)
        {
            Console.WriteLine("Phase " + i + ": NS=" + northSouth.GetCurrentColor()
                + " (" + northSouth.GetCurrentDurationSeconds() + "s), EW="
                + eastWest.GetCurrentColor() + " (" + eastWest.GetCurrentDurationSeconds() + "s)");
            controller.Step();
        }
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

interface SignalTimingStrategy
{
    int GetDurationSeconds(SignalColor color);
}

class FixedTimingStrategy : SignalTimingStrategy
{
    private readonly Dictionary<SignalColor, int> durations;

    public FixedTimingStrategy()
    {
        durations = new Dictionary<SignalColor, int>();
        durations[SignalColor.GREEN] = 25;
        durations[SignalColor.YELLOW] = 4;
        durations[SignalColor.RED] = 30;
    }

    public int GetDurationSeconds(SignalColor color)
    {
        if (!durations.ContainsKey(color))
        {
            throw new InvalidOperationException("No duration configured for " + color);
        }
        return durations[color];
    }
}

interface SignalObserver
{
    void OnSignalChange(string signalId, SignalColor newColor);
}

class PedestrianSignal : SignalObserver
{
    private readonly string crossingId;

    public PedestrianSignal(string crossingId)
    {
        this.crossingId = crossingId;
    }

    public void OnSignalChange(string signalId, SignalColor newColor)
    {
        if (newColor == SignalColor.RED)
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal ON");
        }
        else
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

interface SignalState
{
    SignalColor GetColor();
    SignalState Next();
}

class GreenState : SignalState
{
    public SignalColor GetColor() { return SignalColor.GREEN; }
    public SignalState Next() { return new YellowState(); }
}

class YellowState : SignalState
{
    public SignalColor GetColor() { return SignalColor.YELLOW; }
    public SignalState Next() { return new RedState(); }
}

class RedState : SignalState
{
    public SignalColor GetColor() { return SignalColor.RED; }
    public SignalState Next() { return new GreenState(); }
}

class TrafficSignal
{
    private readonly string id;
    private SignalState state;
    private readonly SignalTimingStrategy timingStrategy;
    private readonly List<SignalObserver> observers = new List<SignalObserver>();

    public TrafficSignal(string id, SignalTimingStrategy timingStrategy)
    {
        this.id = id;
        this.timingStrategy = timingStrategy;
        this.state = new RedState();
    }

    public void AddObserver(SignalObserver observer)
    {
        observers.Add(observer);
    }

    public void Advance()
    {
        state = state.Next();
        NotifyObservers();
    }

    public void ForceState(SignalState newState)
    {
        state = newState;
        NotifyObservers();
    }

    private void NotifyObservers()
    {
        foreach (SignalObserver observer in observers)
        {
            observer.OnSignalChange(id, state.GetColor());
        }
    }

    public SignalColor GetCurrentColor()
    {
        return state.GetColor();
    }

    public int GetCurrentDurationSeconds()
    {
        return timingStrategy.GetDurationSeconds(state.GetColor());
    }

    public string GetId()
    {
        return id;
    }
}

class IntersectionController
{
    private readonly TrafficSignal northSouthSignal;
    private readonly TrafficSignal eastWestSignal;
    private int phase;

    public IntersectionController(TrafficSignal northSouthSignal, TrafficSignal eastWestSignal)
    {
        this.northSouthSignal = northSouthSignal;
        this.eastWestSignal = eastWestSignal;
        this.phase = 0;
        ApplyPhase();
    }

    private void ApplyPhase()
    {
        switch (phase)
        {
            case 0:
                northSouthSignal.ForceState(new GreenState());
                eastWestSignal.ForceState(new RedState());
                break;
            case 1:
                northSouthSignal.ForceState(new YellowState());
                eastWestSignal.ForceState(new RedState());
                break;
            case 2:
                northSouthSignal.ForceState(new RedState());
                eastWestSignal.ForceState(new GreenState());
                break;
            case 3:
                northSouthSignal.ForceState(new RedState());
                eastWestSignal.ForceState(new YellowState());
                break;
        }
    }

    public void Step()
    {
        phase = (phase + 1) % 4;
        ApplyPhase();
    }
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

type SignalTimingStrategy interface {
	GetDurationSeconds(color SignalColor) int
}

type FixedTimingStrategy struct {
	durations map[SignalColor]int
}

func NewFixedTimingStrategy() *FixedTimingStrategy {
	durations := map[SignalColor]int{}
	durations[GREEN] = 25
	durations[YELLOW] = 4
	durations[RED] = 30
	return &FixedTimingStrategy{durations: durations}
}

func (s *FixedTimingStrategy) GetDurationSeconds(color SignalColor) int {
	duration, ok := s.durations[color]
	if !ok {
		panic("No duration configured for " + color.String())
	}
	return duration
}

type SignalObserver interface {
	OnSignalChange(signalID string, newColor SignalColor)
}

type PedestrianSignal struct {
	crossingID string
}

func NewPedestrianSignal(crossingID string) *PedestrianSignal {
	return &PedestrianSignal{crossingID: crossingID}
}

func (p *PedestrianSignal) OnSignalChange(signalID string, newColor SignalColor) {
	if newColor == RED {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal ON")
	} else {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal OFF")
	}
}

type SignalState interface {
	GetColor() SignalColor
	Next() SignalState
}

type GreenState struct{}

func (GreenState) GetColor() SignalColor { return GREEN }
func (GreenState) Next() SignalState     { return YellowState{} }

type YellowState struct{}

func (YellowState) GetColor() SignalColor { return YELLOW }
func (YellowState) Next() SignalState     { return RedState{} }

type RedState struct{}

func (RedState) GetColor() SignalColor { return RED }
func (RedState) Next() SignalState     { return GreenState{} }

type TrafficSignal struct {
	id             string
	state          SignalState
	timingStrategy SignalTimingStrategy
	observers      []SignalObserver
}

func NewTrafficSignal(id string, timingStrategy SignalTimingStrategy) *TrafficSignal {
	return &TrafficSignal{id: id, timingStrategy: timingStrategy, state: RedState{}}
}

func (t *TrafficSignal) AddObserver(observer SignalObserver) {
	t.observers = append(t.observers, observer)
}

func (t *TrafficSignal) Advance() {
	t.state = t.state.Next()
	t.notifyObservers()
}

func (t *TrafficSignal) ForceState(newState SignalState) {
	t.state = newState
	t.notifyObservers()
}

func (t *TrafficSignal) notifyObservers() {
	for _, observer := range t.observers {
		observer.OnSignalChange(t.id, t.state.GetColor())
	}
}

func (t *TrafficSignal) GetCurrentColor() SignalColor {
	return t.state.GetColor()
}

func (t *TrafficSignal) GetCurrentDurationSeconds() int {
	return t.timingStrategy.GetDurationSeconds(t.state.GetColor())
}

func (t *TrafficSignal) GetID() string {
	return t.id
}

type IntersectionController struct {
	northSouthSignal *TrafficSignal
	eastWestSignal   *TrafficSignal
	phase            int
}

func NewIntersectionController(northSouthSignal, eastWestSignal *TrafficSignal) *IntersectionController {
	c := &IntersectionController{northSouthSignal: northSouthSignal, eastWestSignal: eastWestSignal, phase: 0}
	c.applyPhase()
	return c
}

func (c *IntersectionController) applyPhase() {
	switch c.phase {
	case 0:
		c.northSouthSignal.ForceState(GreenState{})
		c.eastWestSignal.ForceState(RedState{})
	case 1:
		c.northSouthSignal.ForceState(YellowState{})
		c.eastWestSignal.ForceState(RedState{})
	case 2:
		c.northSouthSignal.ForceState(RedState{})
		c.eastWestSignal.ForceState(GreenState{})
	case 3:
		c.northSouthSignal.ForceState(RedState{})
		c.eastWestSignal.ForceState(YellowState{})
	}
}

func (c *IntersectionController) Step() {
	c.phase = (c.phase + 1) % 4
	c.applyPhase()
}

func main() {
	var strategy SignalTimingStrategy = NewFixedTimingStrategy()
	northSouth := NewTrafficSignal("NS-1", strategy)
	eastWest := NewTrafficSignal("EW-1", strategy)

	northSouth.AddObserver(NewPedestrianSignal("NS-Crossing"))
	eastWest.AddObserver(NewPedestrianSignal("EW-Crossing"))

	controller := NewIntersectionController(northSouth, eastWest)

	for i := 0; i < 4; i++ {
		fmt.Printf("Phase %d: NS=%v (%ds), EW=%v (%ds)\n", i,
			northSouth.GetCurrentColor(), northSouth.GetCurrentDurationSeconds(),
			eastWest.GetCurrentColor(), eastWest.GetCurrentDurationSeconds())
		controller.Step()
	}
}

```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        SignalTimingStrategy strategy = new FixedTimingStrategy();
        TrafficSignal northSouth = new TrafficSignal("NS-1", strategy);
        TrafficSignal eastWest = new TrafficSignal("EW-1", strategy);

        northSouth.addObserver(new PedestrianSignal("NS-Crossing"));
        eastWest.addObserver(new PedestrianSignal("EW-Crossing"));

        IntersectionController controller = new IntersectionController(northSouth, eastWest);

        for (int i = 0; i < 4; i++) {
            System.out.println("Phase " + i + ": NS=" + northSouth.getCurrentColor()
                + " (" + northSouth.getCurrentDurationSeconds() + "s), EW="
                + eastWest.getCurrentColor() + " (" + eastWest.getCurrentDurationSeconds() + "s)");
            controller.step();
        }
    }
}

enum SignalColor { RED, YELLOW, GREEN }

interface SignalTimingStrategy {
    int getDurationSeconds(SignalColor color);
}

class FixedTimingStrategy implements SignalTimingStrategy {
    private final Map<SignalColor, Integer> durations;

    FixedTimingStrategy() {
        durations = new HashMap<>();
        durations.put(SignalColor.GREEN, 25);
        durations.put(SignalColor.YELLOW, 4);
        durations.put(SignalColor.RED, 30);
    }

    public int getDurationSeconds(SignalColor color) {
        if (!durations.containsKey(color)) {
            throw new IllegalStateException("No duration configured for " + color);
        }
        return durations.get(color);
    }
}

interface SignalObserver {
    void onSignalChange(String signalId, SignalColor newColor);
}

class PedestrianSignal implements SignalObserver {
    private final String crossingId;

    PedestrianSignal(String crossingId) {
        this.crossingId = crossingId;
    }

    public void onSignalChange(String signalId, SignalColor newColor) {
        if (newColor == SignalColor.RED) {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal ON");
        } else {
            System.out.println("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

interface SignalState {
    SignalColor getColor();
    SignalState next();
}

class GreenState implements SignalState {
    public SignalColor getColor() { return SignalColor.GREEN; }
    public SignalState next() { return new YellowState(); }
}

class YellowState implements SignalState {
    public SignalColor getColor() { return SignalColor.YELLOW; }
    public SignalState next() { return new RedState(); }
}

class RedState implements SignalState {
    public SignalColor getColor() { return SignalColor.RED; }
    public SignalState next() { return new GreenState(); }
}

class TrafficSignal {
    private final String id;
    private SignalState state;
    private final SignalTimingStrategy timingStrategy;
    private final List<SignalObserver> observers = new ArrayList<>();

    TrafficSignal(String id, SignalTimingStrategy timingStrategy) {
        this.id = id;
        this.timingStrategy = timingStrategy;
        this.state = new RedState();
    }

    void addObserver(SignalObserver observer) {
        observers.add(observer);
    }

    void advance() {
        state = state.next();
        notifyObservers();
    }

    void forceState(SignalState newState) {
        state = newState;
        notifyObservers();
    }

    private void notifyObservers() {
        for (SignalObserver observer : observers) {
            observer.onSignalChange(id, state.getColor());
        }
    }

    SignalColor getCurrentColor() { return state.getColor(); }

    int getCurrentDurationSeconds() { return timingStrategy.getDurationSeconds(state.getColor()); }
}

class IntersectionController {
    private final TrafficSignal northSouthSignal;
    private final TrafficSignal eastWestSignal;
    private int phase;

    IntersectionController(TrafficSignal northSouthSignal, TrafficSignal eastWestSignal) {
        this.northSouthSignal = northSouthSignal;
        this.eastWestSignal = eastWestSignal;
        this.phase = 0;
        applyPhase();
    }

    private void applyPhase() {
        switch (phase) {
            case 0:
                northSouthSignal.forceState(new GreenState());
                eastWestSignal.forceState(new RedState());
                break;
            case 1:
                northSouthSignal.forceState(new YellowState());
                eastWestSignal.forceState(new RedState());
                break;
            case 2:
                northSouthSignal.forceState(new RedState());
                eastWestSignal.forceState(new GreenState());
                break;
            case 3:
                northSouthSignal.forceState(new RedState());
                eastWestSignal.forceState(new YellowState());
                break;
        }
    }

    void step() {
        phase = (phase + 1) % 4;
        applyPhase();
    }
}
```

**python**

```python
from enum import Enum


class SignalColor(Enum):
    RED = "RED"
    YELLOW = "YELLOW"
    GREEN = "GREEN"


class SignalTimingStrategy:
    def get_duration_seconds(self, color):
        raise NotImplementedError


class FixedTimingStrategy(SignalTimingStrategy):
    def __init__(self):
        self.durations = {
            SignalColor.GREEN: 25,
            SignalColor.YELLOW: 4,
            SignalColor.RED: 30,
        }

    def get_duration_seconds(self, color):
        if color not in self.durations:
            raise ValueError(f"No duration configured for {color}")
        return self.durations[color]


class SignalObserver:
    def on_signal_change(self, signal_id, new_color):
        raise NotImplementedError


class PedestrianSignal(SignalObserver):
    def __init__(self, crossing_id):
        self.crossing_id = crossing_id

    def on_signal_change(self, signal_id, new_color):
        if new_color == SignalColor.RED:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal ON")
        else:
            print(f"Pedestrian crossing {self.crossing_id}: WALK signal OFF")


class SignalState:
    def get_color(self):
        raise NotImplementedError

    def next(self):
        raise NotImplementedError


class GreenState(SignalState):
    def get_color(self):
        return SignalColor.GREEN

    def next(self):
        return YellowState()


class YellowState(SignalState):
    def get_color(self):
        return SignalColor.YELLOW

    def next(self):
        return RedState()


class RedState(SignalState):
    def get_color(self):
        return SignalColor.RED

    def next(self):
        return GreenState()


class TrafficSignal:
    def __init__(self, signal_id, timing_strategy):
        self.id = signal_id
        self.timing_strategy = timing_strategy
        self.state = RedState()
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def advance(self):
        self.state = self.state.next()
        self._notify_observers()

    def force_state(self, new_state):
        self.state = new_state
        self._notify_observers()

    def _notify_observers(self):
        for observer in self.observers:
            observer.on_signal_change(self.id, self.state.get_color())

    def get_current_color(self):
        return self.state.get_color()

    def get_current_duration_seconds(self):
        return self.timing_strategy.get_duration_seconds(self.state.get_color())


class IntersectionController:
    def __init__(self, north_south_signal, east_west_signal):
        self.north_south_signal = north_south_signal
        self.east_west_signal = east_west_signal
        self.phase = 0
        self._apply_phase()

    def _apply_phase(self):
        if self.phase == 0:
            self.north_south_signal.force_state(GreenState())
            self.east_west_signal.force_state(RedState())
        elif self.phase == 1:
            self.north_south_signal.force_state(YellowState())
            self.east_west_signal.force_state(RedState())
        elif self.phase == 2:
            self.north_south_signal.force_state(RedState())
            self.east_west_signal.force_state(GreenState())
        elif self.phase == 3:
            self.north_south_signal.force_state(RedState())
            self.east_west_signal.force_state(YellowState())

    def step(self):
        self.phase = (self.phase + 1) % 4
        self._apply_phase()


if __name__ == "__main__":
    strategy = FixedTimingStrategy()
    north_south = TrafficSignal("NS-1", strategy)
    east_west = TrafficSignal("EW-1", strategy)

    north_south.add_observer(PedestrianSignal("NS-Crossing"))
    east_west.add_observer(PedestrianSignal("EW-Crossing"))

    controller = IntersectionController(north_south, east_west)

    for i in range(4):
        print(f"Phase {i}: NS={north_south.get_current_color().value} "
              f"({north_south.get_current_duration_seconds()}s), "
              f"EW={east_west.get_current_color().value} "
              f"({east_west.get_current_duration_seconds()}s)")
        controller.step()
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

enum class SignalColor { RED, YELLOW, GREEN };

inline const char* colorName(SignalColor color) {
    switch (color) {
        case SignalColor::RED: return "RED";
        case SignalColor::YELLOW: return "YELLOW";
        case SignalColor::GREEN: return "GREEN";
    }
    return "";
}

class SignalTimingStrategy {
public:
    virtual int getDurationSeconds(SignalColor color) = 0;
    virtual ~SignalTimingStrategy() {}
};

class FixedTimingStrategy : public SignalTimingStrategy {
private:
    map<SignalColor, int> durations;

public:
    FixedTimingStrategy() {
        durations[SignalColor::GREEN] = 25;
        durations[SignalColor::YELLOW] = 4;
        durations[SignalColor::RED] = 30;
    }

    int getDurationSeconds(SignalColor color) override {
        if (durations.find(color) == durations.end()) {
            throw runtime_error("No duration configured for this color");
        }
        return durations[color];
    }
};

class SignalObserver {
public:
    virtual void onSignalChange(string signalId, SignalColor newColor) = 0;
    virtual ~SignalObserver() {}
};

class PedestrianSignal : public SignalObserver {
private:
    string crossingId;

public:
    PedestrianSignal(string crossingId) : crossingId(crossingId) {}

    void onSignalChange(string signalId, SignalColor newColor) override {
        if (newColor == SignalColor::RED) {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal ON" << endl;
        } else {
            cout << "Pedestrian crossing " << crossingId << ": WALK signal OFF" << endl;
        }
    }
};

class SignalState {
public:
    virtual SignalColor getColor() = 0;
    virtual shared_ptr<SignalState> next() = 0;
    virtual ~SignalState() {}
};

class GreenState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::GREEN; }
    shared_ptr<SignalState> next() override;
};

class YellowState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::YELLOW; }
    shared_ptr<SignalState> next() override;
};

class RedState : public SignalState {
public:
    SignalColor getColor() override { return SignalColor::RED; }
    shared_ptr<SignalState> next() override;
};

shared_ptr<SignalState> GreenState::next() { return make_shared<YellowState>(); }
shared_ptr<SignalState> YellowState::next() { return make_shared<RedState>(); }
shared_ptr<SignalState> RedState::next() { return make_shared<GreenState>(); }

class TrafficSignal {
private:
    string id;
    shared_ptr<SignalState> state;
    shared_ptr<SignalTimingStrategy> timingStrategy;
    vector<shared_ptr<SignalObserver>> observers;

    void notifyObservers() {
        for (auto& observer : observers) {
            observer->onSignalChange(id, state->getColor());
        }
    }

public:
    TrafficSignal(string id, shared_ptr<SignalTimingStrategy> timingStrategy)
        : id(id), timingStrategy(timingStrategy), state(make_shared<RedState>()) {}

    void addObserver(shared_ptr<SignalObserver> observer) {
        observers.push_back(observer);
    }

    void advance() {
        state = state->next();
        notifyObservers();
    }

    void forceState(shared_ptr<SignalState> newState) {
        state = newState;
        notifyObservers();
    }

    SignalColor getCurrentColor() { return state->getColor(); }

    int getCurrentDurationSeconds() { return timingStrategy->getDurationSeconds(state->getColor()); }
};

class IntersectionController {
private:
    shared_ptr<TrafficSignal> northSouthSignal;
    shared_ptr<TrafficSignal> eastWestSignal;
    int phase;

    void applyPhase() {
        switch (phase) {
            case 0:
                northSouthSignal->forceState(make_shared<GreenState>());
                eastWestSignal->forceState(make_shared<RedState>());
                break;
            case 1:
                northSouthSignal->forceState(make_shared<YellowState>());
                eastWestSignal->forceState(make_shared<RedState>());
                break;
            case 2:
                northSouthSignal->forceState(make_shared<RedState>());
                eastWestSignal->forceState(make_shared<GreenState>());
                break;
            case 3:
                northSouthSignal->forceState(make_shared<RedState>());
                eastWestSignal->forceState(make_shared<YellowState>());
                break;
        }
    }

public:
    IntersectionController(shared_ptr<TrafficSignal> ns, shared_ptr<TrafficSignal> ew)
        : northSouthSignal(ns), eastWestSignal(ew), phase(0) {
        applyPhase();
    }

    void step() {
        phase = (phase + 1) % 4;
        applyPhase();
    }
};

int main() {
    shared_ptr<SignalTimingStrategy> strategy = make_shared<FixedTimingStrategy>();
    auto northSouth = make_shared<TrafficSignal>("NS-1", strategy);
    auto eastWest = make_shared<TrafficSignal>("EW-1", strategy);

    northSouth->addObserver(make_shared<PedestrianSignal>("NS-Crossing"));
    eastWest->addObserver(make_shared<PedestrianSignal>("EW-Crossing"));

    IntersectionController controller(northSouth, eastWest);

    for (int i = 0; i < 4; i++) {
        cout << "Phase " << i << ": NS=" << colorName(northSouth->getCurrentColor())
             << " (" << northSouth->getCurrentDurationSeconds() << "s), EW="
             << colorName(eastWest->getCurrentColor()) << " ("
             << eastWest->getCurrentDurationSeconds() << "s)" << endl;
        controller.step();
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        SignalTimingStrategy strategy = new FixedTimingStrategy();
        TrafficSignal northSouth = new TrafficSignal("NS-1", strategy);
        TrafficSignal eastWest = new TrafficSignal("EW-1", strategy);

        northSouth.AddObserver(new PedestrianSignal("NS-Crossing"));
        eastWest.AddObserver(new PedestrianSignal("EW-Crossing"));

        IntersectionController controller = new IntersectionController(northSouth, eastWest);

        for (int i = 0; i < 4; i++)
        {
            Console.WriteLine("Phase " + i + ": NS=" + northSouth.GetCurrentColor()
                + " (" + northSouth.GetCurrentDurationSeconds() + "s), EW="
                + eastWest.GetCurrentColor() + " (" + eastWest.GetCurrentDurationSeconds() + "s)");
            controller.Step();
        }
    }
}

enum SignalColor
{
    RED,
    YELLOW,
    GREEN
}

interface SignalTimingStrategy
{
    int GetDurationSeconds(SignalColor color);
}

class FixedTimingStrategy : SignalTimingStrategy
{
    private readonly Dictionary<SignalColor, int> durations;

    public FixedTimingStrategy()
    {
        durations = new Dictionary<SignalColor, int>();
        durations[SignalColor.GREEN] = 25;
        durations[SignalColor.YELLOW] = 4;
        durations[SignalColor.RED] = 30;
    }

    public int GetDurationSeconds(SignalColor color)
    {
        if (!durations.ContainsKey(color))
        {
            throw new InvalidOperationException("No duration configured for " + color);
        }
        return durations[color];
    }
}

interface SignalObserver
{
    void OnSignalChange(string signalId, SignalColor newColor);
}

class PedestrianSignal : SignalObserver
{
    private readonly string crossingId;

    public PedestrianSignal(string crossingId)
    {
        this.crossingId = crossingId;
    }

    public void OnSignalChange(string signalId, SignalColor newColor)
    {
        if (newColor == SignalColor.RED)
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal ON");
        }
        else
        {
            Console.WriteLine("Pedestrian crossing " + crossingId + ": WALK signal OFF");
        }
    }
}

interface SignalState
{
    SignalColor GetColor();
    SignalState Next();
}

class GreenState : SignalState
{
    public SignalColor GetColor() { return SignalColor.GREEN; }
    public SignalState Next() { return new YellowState(); }
}

class YellowState : SignalState
{
    public SignalColor GetColor() { return SignalColor.YELLOW; }
    public SignalState Next() { return new RedState(); }
}

class RedState : SignalState
{
    public SignalColor GetColor() { return SignalColor.RED; }
    public SignalState Next() { return new GreenState(); }
}

class TrafficSignal
{
    private readonly string id;
    private SignalState state;
    private readonly SignalTimingStrategy timingStrategy;
    private readonly List<SignalObserver> observers = new List<SignalObserver>();

    public TrafficSignal(string id, SignalTimingStrategy timingStrategy)
    {
        this.id = id;
        this.timingStrategy = timingStrategy;
        this.state = new RedState();
    }

    public void AddObserver(SignalObserver observer)
    {
        observers.Add(observer);
    }

    public void Advance()
    {
        state = state.Next();
        NotifyObservers();
    }

    public void ForceState(SignalState newState)
    {
        state = newState;
        NotifyObservers();
    }

    private void NotifyObservers()
    {
        foreach (SignalObserver observer in observers)
        {
            observer.OnSignalChange(id, state.GetColor());
        }
    }

    public SignalColor GetCurrentColor()
    {
        return state.GetColor();
    }

    public int GetCurrentDurationSeconds()
    {
        return timingStrategy.GetDurationSeconds(state.GetColor());
    }

    public string GetId()
    {
        return id;
    }
}

class IntersectionController
{
    private readonly TrafficSignal northSouthSignal;
    private readonly TrafficSignal eastWestSignal;
    private int phase;

    public IntersectionController(TrafficSignal northSouthSignal, TrafficSignal eastWestSignal)
    {
        this.northSouthSignal = northSouthSignal;
        this.eastWestSignal = eastWestSignal;
        this.phase = 0;
        ApplyPhase();
    }

    private void ApplyPhase()
    {
        switch (phase)
        {
            case 0:
                northSouthSignal.ForceState(new GreenState());
                eastWestSignal.ForceState(new RedState());
                break;
            case 1:
                northSouthSignal.ForceState(new YellowState());
                eastWestSignal.ForceState(new RedState());
                break;
            case 2:
                northSouthSignal.ForceState(new RedState());
                eastWestSignal.ForceState(new GreenState());
                break;
            case 3:
                northSouthSignal.ForceState(new RedState());
                eastWestSignal.ForceState(new YellowState());
                break;
        }
    }

    public void Step()
    {
        phase = (phase + 1) % 4;
        ApplyPhase();
    }
}

```

**go**

```go
package main

import "fmt"

type SignalColor int

const (
	RED SignalColor = iota
	YELLOW
	GREEN
)

var allColors = []SignalColor{RED, YELLOW, GREEN}

func (c SignalColor) String() string {
	switch c {
	case RED:
		return "RED"
	case YELLOW:
		return "YELLOW"
	case GREEN:
		return "GREEN"
	}
	return ""
}

type SignalTimingStrategy interface {
	GetDurationSeconds(color SignalColor) int
}

type FixedTimingStrategy struct {
	durations map[SignalColor]int
}

func NewFixedTimingStrategy() *FixedTimingStrategy {
	durations := map[SignalColor]int{}
	durations[GREEN] = 25
	durations[YELLOW] = 4
	durations[RED] = 30
	return &FixedTimingStrategy{durations: durations}
}

func (s *FixedTimingStrategy) GetDurationSeconds(color SignalColor) int {
	duration, ok := s.durations[color]
	if !ok {
		panic("No duration configured for " + color.String())
	}
	return duration
}

type SignalObserver interface {
	OnSignalChange(signalID string, newColor SignalColor)
}

type PedestrianSignal struct {
	crossingID string
}

func NewPedestrianSignal(crossingID string) *PedestrianSignal {
	return &PedestrianSignal{crossingID: crossingID}
}

func (p *PedestrianSignal) OnSignalChange(signalID string, newColor SignalColor) {
	if newColor == RED {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal ON")
	} else {
		fmt.Println("Pedestrian crossing " + p.crossingID + ": WALK signal OFF")
	}
}

type SignalState interface {
	GetColor() SignalColor
	Next() SignalState
}

type GreenState struct{}

func (GreenState) GetColor() SignalColor { return GREEN }
func (GreenState) Next() SignalState     { return YellowState{} }

type YellowState struct{}

func (YellowState) GetColor() SignalColor { return YELLOW }
func (YellowState) Next() SignalState     { return RedState{} }

type RedState struct{}

func (RedState) GetColor() SignalColor { return RED }
func (RedState) Next() SignalState     { return GreenState{} }

type TrafficSignal struct {
	id             string
	state          SignalState
	timingStrategy SignalTimingStrategy
	observers      []SignalObserver
}

func NewTrafficSignal(id string, timingStrategy SignalTimingStrategy) *TrafficSignal {
	return &TrafficSignal{id: id, timingStrategy: timingStrategy, state: RedState{}}
}

func (t *TrafficSignal) AddObserver(observer SignalObserver) {
	t.observers = append(t.observers, observer)
}

func (t *TrafficSignal) Advance() {
	t.state = t.state.Next()
	t.notifyObservers()
}

func (t *TrafficSignal) ForceState(newState SignalState) {
	t.state = newState
	t.notifyObservers()
}

func (t *TrafficSignal) notifyObservers() {
	for _, observer := range t.observers {
		observer.OnSignalChange(t.id, t.state.GetColor())
	}
}

func (t *TrafficSignal) GetCurrentColor() SignalColor {
	return t.state.GetColor()
}

func (t *TrafficSignal) GetCurrentDurationSeconds() int {
	return t.timingStrategy.GetDurationSeconds(t.state.GetColor())
}

func (t *TrafficSignal) GetID() string {
	return t.id
}

type IntersectionController struct {
	northSouthSignal *TrafficSignal
	eastWestSignal   *TrafficSignal
	phase            int
}

func NewIntersectionController(northSouthSignal, eastWestSignal *TrafficSignal) *IntersectionController {
	c := &IntersectionController{northSouthSignal: northSouthSignal, eastWestSignal: eastWestSignal, phase: 0}
	c.applyPhase()
	return c
}

func (c *IntersectionController) applyPhase() {
	switch c.phase {
	case 0:
		c.northSouthSignal.ForceState(GreenState{})
		c.eastWestSignal.ForceState(RedState{})
	case 1:
		c.northSouthSignal.ForceState(YellowState{})
		c.eastWestSignal.ForceState(RedState{})
	case 2:
		c.northSouthSignal.ForceState(RedState{})
		c.eastWestSignal.ForceState(GreenState{})
	case 3:
		c.northSouthSignal.ForceState(RedState{})
		c.eastWestSignal.ForceState(YellowState{})
	}
}

func (c *IntersectionController) Step() {
	c.phase = (c.phase + 1) % 4
	c.applyPhase()
}

func main() {
	var strategy SignalTimingStrategy = NewFixedTimingStrategy()
	northSouth := NewTrafficSignal("NS-1", strategy)
	eastWest := NewTrafficSignal("EW-1", strategy)

	northSouth.AddObserver(NewPedestrianSignal("NS-Crossing"))
	eastWest.AddObserver(NewPedestrianSignal("EW-Crossing"))

	controller := NewIntersectionController(northSouth, eastWest)

	for i := 0; i < 4; i++ {
		fmt.Printf("Phase %d: NS=%v (%ds), EW=%v (%ds)\n", i,
			northSouth.GetCurrentColor(), northSouth.GetCurrentDurationSeconds(),
			eastWest.GetCurrentColor(), eastWest.GetCurrentDurationSeconds())
		controller.Step()
	}
}

```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      trafficsignal/
        SignalColor.java
        SignalState.java
        GreenState.java
        YellowState.java
        RedState.java
        SignalTimingStrategy.java
        FixedTimingStrategy.java
        SignalObserver.java
        PedestrianSignal.java
        TrafficSignal.java
        IntersectionController.java
        Main.java
```

**python**

```python
traffic_signal/
  signal_color.py
  signal_state.py
  signal_timing_strategy.py
  signal_observer.py
  traffic_signal.py
  intersection_controller.py
  main.py
```

**cpp**

```cpp
traffic_signal/
  SignalColor.h
  SignalState.h
  SignalTimingStrategy.h
  SignalObserver.h
  TrafficSignal.h
  IntersectionController.h
  main.cpp
```

**csharp**

```csharp
traffic_signal/
  SignalColor.cs
  SignalState.cs
  SignalTimingStrategy.cs
  SignalObserver.cs
  TrafficSignal.cs
  IntersectionController.cs
  Program.cs
```

**go**

```go
traffic_signal/
  signal_color.go
  signal_state.go
  signal_timing_strategy.go
  signal_observer.go
  traffic_signal.go
  intersection_controller.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/",
            "  main/",
            "    java/",
            "      trafficsignal/",
            "        SignalColor.java",
            "        SignalState.java",
            "        GreenState.java",
            "        YellowState.java",
            "        RedState.java",
            "        SignalTimingStrategy.java",
            "        FixedTimingStrategy.java",
            "        SignalObserver.java",
            "        PedestrianSignal.java",
            "        TrafficSignal.java",
            "        IntersectionController.java",
            "        Main.java"
        };
        for (String line : lines) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why is the phase modeled as a single integer (0-3) inside IntersectionController rather than letting each signal decide its own next color independently? Because independent decisions could momentarily both be green, the controller must own the joint invariant, not each signal separately.
- Why does forceState() exist separately from advance()? advance() always follows the State pattern’s natural next(), forceState() is needed for phase resets and emergency overrides, which must be able to jump to any state, not just the next one in sequence.
- Why is PedestrianSignal an observer rather than something IntersectionController calls directly? Because the controller should not need to know pedestrian signals exist at all, that responsibility belongs entirely to TrafficSignal’s own observer list.

---

## Trade-offs & Alternative Designs

- An alternative design could store phase transitions as data (a table of phase-to-signal-state mappings) rather than a switch statement, more flexible for many signal groups, but harder to read for the simple two-direction case this problem targets.
- A simpler design could skip the State pattern entirely and just store a SignalColor enum with a helper function computing the next color, fewer classes, but transition logic and color both live in one place, making it harder to extend with, say, a flashing-amber maintenance state later.
- Using a full event bus instead of a direct observer list would decouple observers even further, at the cost of added infrastructure complexity that is not justified at the scale of a single intersection.

---

## Production Considerations & Best Practices

- Log every state transition (already modeled via SIGNAL_STATE_LOG) so unsafe states can be reconstructed and audited after the fact.
- Add a watchdog that forces a flashing-red failsafe state if the scheduler thread stops advancing phases unexpectedly, rather than freezing on the last active color indefinitely.
- Expose timing configuration through a separate configuration service so traffic engineers can tune durations without redeploying code.
- Add metrics (phase duration actually observed vs configured) to detect drift caused by system load or scheduling delays.
