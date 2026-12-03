# Concert Ticketing System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: BookMyShow, Ticketmaster · Full Access

Source: https://algorithmxlr8.io/lld-problems/concert-ticketing-system

## Content

## 1. Problem Statement

Design a **Concert Ticketing System** where fans buy general-admission tickets for a specific section of a venue. Unlike assigned seating, a section simply has a fixed capacity, once it fills up, new requests join a first-come-first-served waitlist, and a cancellation automatically promotes the next waiting fan.- **Actors:** fans purchasing tickets, and fans on a waitlist for a sold-out section.
- **Scope:** one concert with multiple capacity-based sections (no individual seat numbers).
- **Goal:** guarantee a section is never oversold, and that a cancelled ticket is always offered to the longest-waiting fan first.

The one rule this entire system exists to enforce: **a section can never sell more tickets than its capacity, and any freed-up spot always goes to whoever has been waiting the longest.** Everything else builds on top of that.

---

## 2. Functional Requirements

1. The system shall let a fan purchase a ticket for a named section, if capacity remains.
2. The system shall automatically add a fan to a waitlist if the requested section is already full.
3. The system shall support cancelling a ticket, freeing up one spot in that section.
4. A cancellation shall automatically promote the longest-waiting fan on that section’s waitlist, if anyone is waiting.
5. The system shall notify listeners of every purchase, waitlist join, and promotion.

---

## 3. Non-Functional Requirements

![](../images/concert-ticketing-system/1784893993890-586206535.png)

- **No overbooking:** a section’s tickets sold must never exceed its capacity, under any circumstance.
- **Fairness:** the waitlist must be honored in strict first-come-first-served order, never out of turn.
- **Extensibility:** new pricing tiers and new sections must be addable without rewriting the purchase flow.
- **Observability:** every purchase, waitlisting, and promotion must be visible to anything watching the system.
- **Thread Safety:** two fans requesting the last spot in a section at nearly the same moment must never both succeed.

---

## 4. Clarifying Questions

1. Should the waitlist have a maximum size, or can it grow without bound?
2. When a fan is promoted from the waitlist, do they need to confirm within a time window, or is the ticket immediately theirs?
3. Should different sections support different pricing, and should pricing be able to change as a section fills up?
4. Do we need to support a fan being on multiple sections’ waitlists simultaneously?
5. Is a single concert enough, or does the design need to support many concurrent concerts?

---

## 5. Assumptions & Constraints

- A promoted fan’s ticket is immediately confirmed, no separate confirmation window is modeled in this core design.
- This design implements a fixed TieredPricingStrategy, the pricing mechanism itself is pluggable for future strategies like surge pricing.
- The waitlist has no maximum size in this design, real systems would likely cap it and discussed separately.
- A fan can only be on one waitlist entry per section in this simplified model, duplicate joins are not explicitly prevented here and are called out in Common Mistakes.
- This design covers a single concert, a real system would layer a Concert/Venue hierarchy above it, discussed in Improvements.

---

## 6. Core Entities

![](../images/concert-ticketing-system/1784893996081-503439855.png)

- **Section:** a named area with a fixed capacity, a sold count, and its own FIFO waitlist.
- **PricingStrategy:** however a section’s ticket price gets decided.
- **TicketingObserver:** anything that wants to react to a purchase, waitlisting, or promotion.
- **TicketingService:** the orchestrator running the purchase and cancellation-promotion flow.

---

## 7. Relationships Between Entities

![](../images/concert-ticketing-system/1784893997685-258534471.png)

- **Composition:** TicketingService composes its Section objects, they have no purpose outside the specific concert being managed.
- **Composition:** each Section composes its own waitlist queue, the queue’s entire lifecycle is tied to that one section.
- **Association:** TicketingService is associated with a PricingStrategy and zero or more TicketingObservers, both swappable independently.
- **Realization:** TieredPricingStrategy realizes PricingStrategy; ConsoleTicketingObserver realizes TicketingObserver.

---

## 8. UML Class Diagram

![](../images/concert-ticketing-system/1784894012208-870041856.png)

Notice that the waitlist queue lives entirely inside Section, not inside TicketingService. This keeps each section’s fairness guarantee self-contained and independently correct.

---

## 9. Design Patterns Used

Two patterns, plus one structural mechanic, keep this design correct and extensible.

---

### 9.1 Strategy Pattern

![](../images/concert-ticketing-system/1784893999215-651438402.png)

**Why needed:** different concerts and different sections need different pricing rules, and pricing may eventually need to respond to demand. **Why best:** TicketingService only ever calls pricingStrategy.getPrice(section), never hardcoding a price itself. **What it solves:** lets pricing evolve independently of the purchase and waitlist logic.

---

### 9.2 Observer Pattern

![](../images/concert-ticketing-system/1784894001517-292788706.png)

**Why needed:** a real system needs to send confirmation texts, update a live sold-out indicator, and notify promoted fans, all reacting to the same events. **Why best:** new observer types can be added freely with zero changes to the core purchase flow. **What it solves:** keeps every notification concern fully decoupled from the actual ticketing rules.

---

### 9.3 The Waitlist as a FIFO Queue

![](../images/concert-ticketing-system/1784894003002-402092045.png)

Using a genuine first-in-first-out queue (not a list requiring manual sorting) is what makes the fairness guarantee trivial to implement correctly: the fan who has been waiting longest is always exactly the one at the front, promoted with a single O(1) operation.

---

## 10. Class Design

- **Section:** responsibility is tracking capacity, sold count, and its own waitlist. Attributes: name, capacity, ticketsSold, waitlist. Methods: hasSpace(), sellOneTicket(), releaseOneTicket(), addToWaitlist(), pollWaitlist(), hasWaitlist().
- **TicketingService:** responsibility is running the purchase and cancellation-promotion workflow. Attributes: sections, pricingStrategy, observers. Methods: purchaseTicket(), cancelTicket(), addObserver().

---

## 11. Interface Design

![](../images/concert-ticketing-system/1784894004655-359006342.png)

**PricingStrategy** isolates how a price is calculated. **TicketingObserver** isolates reactions to the three events fans and operators actually care about: a sale, a waitlisting, and a promotion.

---

## 12. Sequence Diagrams

Three workflows matter most: a normal purchase, joining a waitlist, and a cancellation triggering a promotion.

---

### 12.1 A Normal Purchase

![](../images/concert-ticketing-system/1784894014693-133233789.png)

The capacity check and the actual sale happen as one uninterrupted step, this is exactly what section 16 discusses protecting under concurrent access.

---

### 12.2 Joining the Waitlist

![](../images/concert-ticketing-system/1784894016801-710466538.png)

Joining the waitlist is treated as a legitimate, successful outcome, not an error, the fan is given a clear place in line rather than simply being turned away.

---

### 12.3 Cancellation Triggers a Promotion

![](../images/concert-ticketing-system/1784894019757-583006622.png)

The promotion happens as part of the exact same cancellation operation, there is no separate background process required for a fan to move from waitlisted to confirmed.

---

## 13. Important Workflows

![](../images/concert-ticketing-system/1784894006077-907996516.png)

- **Happy path, direct purchase:** the section has room, the ticket sells immediately and the fan is notified of a confirmed purchase.
- **Happy path, waitlisted:** the section is full, the fan joins the waitlist and is notified they are waiting, not rejected outright.
- **Happy path, promotion:** a cancellation occurs while fans are waiting, the longest-waiting fan is automatically promoted to a confirmed ticket.
- **No-op case:** a cancellation occurs with an empty waitlist, the spot simply stays open for the next new purchase request.

---

## 14. Public APIs / Methods

- **TicketingService.purchaseTicket(userId, sectionName):** the single entry point for buying a ticket, returns whether a ticket was actually sold immediately.
- **TicketingService.cancelTicket(sectionName):** releases one sold ticket and triggers waitlist promotion if applicable.
- **TicketingService.addObserver(TicketingObserver):** registers a new observer for ticketing events.
- **Section.hasSpace():** the core capacity check every purchase decision is built on.

---

## 15. Exception Handling

![](../images/concert-ticketing-system/1784894007845-212289276.png)

- **Invalid input:** a purchase or cancellation request for a section name that does not exist is rejected immediately, with no state changes anywhere.
- **Resource unavailable:** not directly applicable to the in-memory version, a persisted variant would need to handle a failed save gracefully.
- **Business-rule violation:** a section can never be sold beyond its capacity, hasSpace() is checked before every single sale, with no code path that bypasses it.
- **System failure:** a broken ticketing observer throwing an exception should be caught per-listener, never allowed to prevent a valid purchase or promotion from completing.

---

## 16. Concurrency Considerations

![](../images/concert-ticketing-system/1784894010124-982591647.png)

purchaseTicket() reads section.hasSpace() and then calls sellOneTicket() as two separate steps, if two requests for the last spot run concurrently, both could see hasSpace() return true before either actually sells. **The entire check-and-sell sequence must be synchronized** per section (a lock scoped to that Section instance, not the whole service, for better throughput across different sections).

---

## 17. Extensibility Discussion

- Adding surge pricing (price rising as a section approaches capacity) requires only a new PricingStrategy implementation, zero changes to TicketingService.
- Adding an SmsNotificationObserver that texts a promoted fan is a pure TicketingObserver implementation.
- Supporting a confirmation window for promoted fans (must confirm within 10 minutes or lose the spot) would add a timestamp and a background sweep, without changing the core promotion logic.
- Future work: layering a Venue and multiple simultaneous Concert entities on top would let one system manage many events, reusing this exact per-section flow unchanged.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Section only tracks capacity and its own waitlist, TicketingService only orchestrates the purchase and promotion workflow.
- **Open/Closed:** new pricing strategies and observer types can be added without modifying TicketingService’s existing, already-correct logic.
- **Liskov Substitution:** any PricingStrategy or TicketingObserver implementation can be substituted freely without TicketingService needing to know which one it has.
- **Interface Segregation:** PricingStrategy exposes exactly one method, TicketingObserver exposes exactly the three events it genuinely needs.
- **Dependency Inversion:** TicketingService depends on the PricingStrategy and TicketingObserver abstractions, never on a specific concrete implementation.

---

## 19. Edge Cases

- A section with capacity zero: every purchase request immediately goes straight to the waitlist, never sells even one ticket.
- A cancellation on a section that never sold any tickets: ticketsSold would go negative, a real implementation should guard against cancelling more tickets than were ever sold.
- The exact same fan requesting a section twice while already waitlisted: without extra tracking, they could end up with two waitlist entries, called out explicitly in Common Mistakes.
- A promotion happening when the waitlist has exactly one fan: after promotion, hasWaitlist() correctly returns false, and the next cancellation simply leaves the spot open.

---

## 20. Complexity Analysis

- **Section.hasSpace() / sellOneTicket() / releaseOneTicket():** O(1), simple field checks and updates.
- **Section.addToWaitlist() / pollWaitlist():** O(1), a queue’s enqueue and dequeue are both constant time.
- **TicketingService.purchaseTicket() / cancelTicket():** O(1) overall, dominated by a single hash map lookup plus the section’s own O(1) operations.
- **Space:** O(number of sections) plus O(current waitlist size) per section.

---

## 21. Database Design

![](../images/concert-ticketing-system/1784894021508-995626315.png)

CONCERT stores the event itself, SECTION tracks capacity and current sold count per named area, TICKET records each confirmed sale, and WAITLIST_ENTRY preserves queue order explicitly via queue_position, so the fairness guarantee survives even across a server restart.

---

## 22. Improvements & Follow-Up Questions

- How would you add a confirmation window for promoted fans, automatically moving to the next waitlisted fan if they do not confirm in time?
- How would you prevent the same fan from joining one section’s waitlist multiple times?
- How would you extend this design to support a Venue managing many concurrent Concerts, each with its own sections?
- How would you scale the per-section lock across multiple servers without it becoming a bottleneck during a high-demand on-sale moment?

---

## Complete Code Implementation

**Section:**

**java**

```java
import java.util.LinkedList;
import java.util.Queue;

public class Main {
    public static void main(String[] args) {
        Section section = new Section("GA", 2);
        System.out.println(section.getName() + " capacity: " + section.getCapacity());
        section.sellOneTicket();
        section.sellOneTicket();
        System.out.println("After 2 sales, has space: " + section.hasSpace());
        section.addToWaitlist("Carol");
        System.out.println("Carol waitlisted, has waitlist: " + section.hasWaitlist());
        section.releaseOneTicket();
        System.out.println("After a cancellation, has space: " + section.hasSpace());
        System.out.println("Next from waitlist: " + section.pollWaitlist());
        System.out.println("Has waitlist: " + section.hasWaitlist());
    }
}

// One section of the venue: a fixed capacity, how many are sold, and a
// FIFO queue of fans waiting for a spot to open up once the section is full
class Section {
    private String name;           // e.g. "GA" or "VIP"
    private int capacity;          // maximum tickets this section can ever hold
    private int ticketsSold;       // how many have actually been sold so far
    private Queue<String> waitlist; // user ids waiting, in strict arrival order

    Section(String name, int capacity) {
        this.name = name;
        this.capacity = capacity;
        this.ticketsSold = 0;             // nobody has bought a ticket yet
        this.waitlist = new LinkedList<>(); // starts empty
    }

    String getName() {
        return name; // simple accessor
    }

    int getCapacity() {
        return capacity; // simple accessor
    }

    boolean hasSpace() {
        return ticketsSold < capacity; // true only if at least one spot remains
    }

    void sellOneTicket() {
        ticketsSold++; // one more spot is now taken
    }

    void releaseOneTicket() {
        ticketsSold--; // a cancellation frees up exactly one spot
    }

    void addToWaitlist(String userId) {
        waitlist.add(userId); // joins the back of the line
    }

    // Removes and returns the fan who has been waiting the longest, or null if nobody is waiting
    String pollWaitlist() {
        return waitlist.poll(); // LinkedList's poll() removes from the front, FIFO order
    }

    boolean hasWaitlist() {
        return !waitlist.isEmpty(); // true if at least one fan is still waiting
    }
}
```

**python**

```python
from collections import deque


# One section of the venue: a fixed capacity, how many are sold, and a
# FIFO queue of fans waiting for a spot to open up once the section is full
class Section:
    def __init__(self, name, capacity):
        self.name = name              # e.g. "GA" or "VIP"
        self.capacity = capacity      # maximum tickets this section can ever hold
        self.tickets_sold = 0          # how many have actually been sold so far
        self.waitlist = deque()        # user ids waiting, in strict arrival order

    def has_space(self):
        return self.tickets_sold < self.capacity  # true only if at least one spot remains

    def sell_one_ticket(self):
        self.tickets_sold += 1  # one more spot is now taken

    def release_one_ticket(self):
        self.tickets_sold -= 1  # a cancellation frees up exactly one spot

    def add_to_waitlist(self, user_id):
        self.waitlist.append(user_id)  # joins the back of the line

    def poll_waitlist(self):
        # Removes and returns the fan who has been waiting the longest, or None if nobody is waiting
        if not self.waitlist:
            return None
        return self.waitlist.popleft()  # popleft() removes from the front, FIFO order

    def has_waitlist(self):
        return len(self.waitlist) > 0  # true if at least one fan is still waiting


def main():
    section = Section("GA", 2)
    print(f"{section.name} capacity: {section.capacity}")
    section.sell_one_ticket()
    section.sell_one_ticket()
    print(f"After 2 sales, has space: {str(section.has_space()).lower()}")
    section.add_to_waitlist("Carol")
    print(f"Carol waitlisted, has waitlist: {str(section.has_waitlist()).lower()}")
    section.release_one_ticket()
    print(f"After a cancellation, has space: {str(section.has_space()).lower()}")
    print(f"Next from waitlist: {section.poll_waitlist()}")
    print(f"Has waitlist: {str(section.has_waitlist()).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <queue>
using namespace std;

// One section of the venue: a fixed capacity, how many are sold, and a
// FIFO queue of fans waiting for a spot to open up once the section is full
class Section {
private:
    string name;             // e.g. "GA" or "VIP"
    int capacity;             // maximum tickets this section can ever hold
    int ticketsSold;          // how many have actually been sold so far
    queue<string> waitlist;   // user ids waiting, in strict arrival order

public:
    Section(string name, int capacity) : name(name), capacity(capacity), ticketsSold(0) {}
    // ticketsSold(0): nobody has bought a ticket yet, waitlist starts empty automatically

    string getName() {
        return name; // simple accessor
    }

    int getCapacity() {
        return capacity; // simple accessor
    }

    bool hasSpace() {
        return ticketsSold < capacity; // true only if at least one spot remains
    }

    void sellOneTicket() {
        ticketsSold++; // one more spot is now taken
    }

    void releaseOneTicket() {
        ticketsSold--; // a cancellation frees up exactly one spot
    }

    void addToWaitlist(string userId) {
        waitlist.push(userId); // joins the back of the line
    }

    // Removes and returns the fan who has been waiting the longest, or "" if nobody is waiting
    string pollWaitlist() {
        if (waitlist.empty()) return ""; // nobody is waiting
        string next = waitlist.front();  // front() reads the oldest entry, FIFO order
        waitlist.pop();                  // actually remove it from the queue
        return next;
    }

    bool hasWaitlist() {
        return !waitlist.empty(); // true if at least one fan is still waiting
    }
};

int main() {
    Section section("GA", 2);
    cout << boolalpha;
    cout << section.getName() << " capacity: " << section.getCapacity() << endl;
    section.sellOneTicket();
    section.sellOneTicket();
    cout << "After 2 sales, has space: " << section.hasSpace() << endl;
    section.addToWaitlist("Carol");
    cout << "Carol waitlisted, has waitlist: " << section.hasWaitlist() << endl;
    section.releaseOneTicket();
    cout << "After a cancellation, has space: " << section.hasSpace() << endl;
    cout << "Next from waitlist: " << section.pollWaitlist() << endl;
    cout << "Has waitlist: " << section.hasWaitlist() << endl;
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
        Section section = new Section("GA", 2);
        Console.WriteLine(section.GetName() + " capacity: " + section.GetCapacity());
        section.SellOneTicket();
        section.SellOneTicket();
        Console.WriteLine("After 2 sales, has space: " + Fmt(section.HasSpace()));
        section.AddToWaitlist("Carol");
        Console.WriteLine("Carol waitlisted, has waitlist: " + Fmt(section.HasWaitlist()));
        section.ReleaseOneTicket();
        Console.WriteLine("After a cancellation, has space: " + Fmt(section.HasSpace()));
        Console.WriteLine("Next from waitlist: " + section.PollWaitlist());
        Console.WriteLine("Has waitlist: " + Fmt(section.HasWaitlist()));
    }

    static string Fmt(bool value)
    {
        return value ? "true" : "false";
    }
}

class Section
{
    private string name;
    private int capacity;
    private int ticketsSold;
    private Queue<string> waitlist;

    public Section(string name, int capacity)
    {
        this.name = name;
        this.capacity = capacity;
        this.ticketsSold = 0;
        this.waitlist = new Queue<string>();
    }

    public string GetName()
    {
        return name;
    }

    public int GetCapacity()
    {
        return capacity;
    }

    public bool HasSpace()
    {
        return ticketsSold < capacity;
    }

    public void SellOneTicket()
    {
        ticketsSold++;
    }

    public void ReleaseOneTicket()
    {
        ticketsSold--;
    }

    public void AddToWaitlist(string userId)
    {
        waitlist.Enqueue(userId);
    }

    public string PollWaitlist()
    {
        if (waitlist.Count == 0)
        {
            return null;
        }
        return waitlist.Dequeue();
    }

    public bool HasWaitlist()
    {
        return waitlist.Count > 0;
    }
}

```

**go**

```go
package main

import "fmt"

type Section struct {
	name        string
	capacity    int
	ticketsSold int
	waitlist    []string
}

func NewSection(name string, capacity int) *Section {
	return &Section{name: name, capacity: capacity, ticketsSold: 0, waitlist: []string{}}
}

func (s *Section) GetName() string {
	return s.name
}

func (s *Section) GetCapacity() int {
	return s.capacity
}

func (s *Section) HasSpace() bool {
	return s.ticketsSold < s.capacity
}

func (s *Section) SellOneTicket() {
	s.ticketsSold++
}

func (s *Section) ReleaseOneTicket() {
	s.ticketsSold--
}

func (s *Section) AddToWaitlist(userID string) {
	s.waitlist = append(s.waitlist, userID)
}

func (s *Section) PollWaitlist() string {
	if len(s.waitlist) == 0 {
		return ""
	}
	next := s.waitlist[0]
	s.waitlist = s.waitlist[1:]
	return next
}

func (s *Section) HasWaitlist() bool {
	return len(s.waitlist) > 0
}

func main() {
	section := NewSection("GA", 2)
	fmt.Printf("%s capacity: %d\n", section.GetName(), section.GetCapacity())
	section.SellOneTicket()
	section.SellOneTicket()
	fmt.Printf("After 2 sales, has space: %t\n", section.HasSpace())
	section.AddToWaitlist("Carol")
	fmt.Printf("Carol waitlisted, has waitlist: %t\n", section.HasWaitlist())
	section.ReleaseOneTicket()
	fmt.Printf("After a cancellation, has space: %t\n", section.HasSpace())
	fmt.Printf("Next from waitlist: %s\n", section.PollWaitlist())
	fmt.Printf("Has waitlist: %t\n", section.HasWaitlist())
}

```

**PricingStrategy and TieredPricingStrategy:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        PricingStrategy pricing = new TieredPricingStrategy();
        System.out.println("GA price: " + pricing.getPrice(new Section("GA", 100)));
        System.out.println("VIP price: " + pricing.getPrice(new Section("VIP", 20)));
    }
}

class Section {
    private String name;
    private int capacity;

    Section(String name, int capacity) {
        this.name = name;
        this.capacity = capacity;
    }

    String getName() {
        return name;
    }
}

// Strategy pattern: the ticketing service does not care HOW a section's
// price is decided, only that calling getPrice(section) returns a number
interface PricingStrategy {
    double getPrice(Section section);
}

// Concrete strategy: a fixed price per named section
class TieredPricingStrategy implements PricingStrategy {
    @Override
    public double getPrice(Section section) {
        if (section.getName().equals("VIP")) {
            return 500.0; // VIP costs more
        }
        return 150.0; // general admission base price
    }
}
```

**python**

```python
class Section:
    def __init__(self, name, capacity):
        self.name = name
        self.capacity = capacity


# Strategy pattern: the ticketing service does not care HOW a section's
# price is decided, only that calling get_price(section) returns a number
class PricingStrategy:
    def get_price(self, section):
        raise NotImplementedError


# Concrete strategy: a fixed price per named section
class TieredPricingStrategy(PricingStrategy):
    def get_price(self, section):
        if section.name == "VIP":
            return 500.0  # VIP costs more
        return 150.0  # general admission base price


def main():
    pricing = TieredPricingStrategy()
    print(f"GA price: {pricing.get_price(Section('GA', 100))}")
    print(f"VIP price: {pricing.get_price(Section('VIP', 20))}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

class Section {
private:
    string name;
    int capacity;

public:
    Section(string name, int capacity) : name(name), capacity(capacity) {}

    string getName() {
        return name;
    }
};

// Strategy pattern: the ticketing service does not care HOW a section's
// price is decided, only that calling getPrice(section) returns a number
class PricingStrategy {
public:
    virtual double getPrice(Section& section) = 0;
    virtual ~PricingStrategy() {}
};

// Concrete strategy: a fixed price per named section
class TieredPricingStrategy : public PricingStrategy {
public:
    double getPrice(Section& section) override {
        if (section.getName() == "VIP") {
            return 500.0; // VIP costs more
        }
        return 150.0; // general admission base price
    }
};

int main() {
    TieredPricingStrategy pricing;
    Section ga("GA", 100);
    Section vip("VIP", 20);
    cout << fixed << setprecision(1);
    cout << "GA price: " << pricing.getPrice(ga) << endl;
    cout << "VIP price: " << pricing.getPrice(vip) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        PricingStrategy pricing = new TieredPricingStrategy();
        Console.WriteLine("GA price: " + pricing.GetPrice(new Section("GA", 100)).ToString("0.0", CultureInfo.InvariantCulture));
        Console.WriteLine("VIP price: " + pricing.GetPrice(new Section("VIP", 20)).ToString("0.0", CultureInfo.InvariantCulture));
    }
}

class Section
{
    private string name;
    private int capacity;

    public Section(string name, int capacity)
    {
        this.name = name;
        this.capacity = capacity;
    }

    public string GetName()
    {
        return name;
    }
}

interface PricingStrategy
{
    double GetPrice(Section section);
}

class TieredPricingStrategy : PricingStrategy
{
    public double GetPrice(Section section)
    {
        if (section.GetName() == "VIP")
        {
            return 500.0;
        }
        return 150.0;
    }
}

```

**go**

```go
package main

import "fmt"

type Section struct {
	name     string
	capacity int
}

func NewSection(name string, capacity int) *Section {
	return &Section{name: name, capacity: capacity}
}

func (s *Section) GetName() string {
	return s.name
}

type PricingStrategy interface {
	GetPrice(section *Section) float64
}

type TieredPricingStrategy struct{}

func (t *TieredPricingStrategy) GetPrice(section *Section) float64 {
	if section.GetName() == "VIP" {
		return 500.0
	}
	return 150.0
}

func main() {
	var pricing PricingStrategy = &TieredPricingStrategy{}
	fmt.Printf("GA price: %.1f\n", pricing.GetPrice(NewSection("GA", 100)))
	fmt.Printf("VIP price: %.1f\n", pricing.GetPrice(NewSection("VIP", 20)))
}

```

**TicketingObserver, ConsoleTicketingObserver and TicketingService:**

**java**

```java
import java.util.Map;
import java.util.HashMap;
import java.util.List;
import java.util.ArrayList;
import java.util.LinkedList;
import java.util.Queue;

public class Main {
    public static void main(String[] args) {
        List<Section> sectionList = new ArrayList<>();
        sectionList.add(new Section("GA", 1));
        sectionList.add(new Section("VIP", 1));

        TicketingService service = new TicketingService(sectionList, new TieredPricingStrategy());
        service.addObserver(new ConsoleTicketingObserver());

        service.purchaseTicket("Alice", "VIP");
        service.purchaseTicket("Bob", "GA");
        service.purchaseTicket("Carol", "GA");

        service.cancelTicket("GA");
    }
}

// Observer pattern: anything that wants to react to a ticketing event implements this
interface TicketingObserver {
    void onPurchased(String userId, String sectionName, double price);
    void onWaitlisted(String userId, String sectionName);
    void onPromoted(String userId, String sectionName);
}

// One concrete observer: simply prints every event to the console
class ConsoleTicketingObserver implements TicketingObserver {
    @Override
    public void onPurchased(String userId, String sectionName, double price) {
        // report who bought a ticket, for which section, and at what price
        System.out.println(userId + " purchased a ticket for " + sectionName + " at " + price);
    }

    @Override
    public void onWaitlisted(String userId, String sectionName) {
        // report that a fan joined the waitlist because the section was full
        System.out.println(userId + " joined the waitlist for " + sectionName + " (sold out)");
    }

    @Override
    public void onPromoted(String userId, String sectionName) {
        // report that a waitlisted fan was automatically promoted after a cancellation
        System.out.println(userId + " was promoted from the waitlist for " + sectionName);
    }
}

// Orchestrates purchases, waitlisting, and cancellation-triggered promotion
class TicketingService {
    private Map<String, Section> sections;              // section name -> that section
    private PricingStrategy pricingStrategy;             // however prices are decided
    private List<TicketingObserver> observers = new ArrayList<>(); // everyone watching for events

    TicketingService(List<Section> sectionList, PricingStrategy pricingStrategy) {
        this.sections = new HashMap<>();
        for (Section section : sectionList) {
            sections.put(section.getName(), section); // index every section by name
        }
        this.pricingStrategy = pricingStrategy;
    }

    public void addObserver(TicketingObserver observer) {
        observers.add(observer); // register a new observer, does not replace existing ones
    }

    // Attempts to sell one ticket in the named section, or waitlists the fan if it is full.
    // Returns true if a ticket was actually sold, false if the fan was waitlisted instead
    public boolean purchaseTicket(String userId, String sectionName) {
        Section section = sections.get(sectionName);
        if (section == null) {
            return false; // the section does not exist at all, nothing to do
        }

        if (section.hasSpace()) {
            // there is room, sell the ticket immediately
            section.sellOneTicket();
            double price = pricingStrategy.getPrice(section);
            for (TicketingObserver observer : observers) {
                observer.onPurchased(userId, sectionName, price);
            }
            return true;
        } else {
            // no room left, join the waitlist instead of failing outright
            section.addToWaitlist(userId);
            for (TicketingObserver observer : observers) {
                observer.onWaitlisted(userId, sectionName);
            }
            return false;
        }
    }

    // Cancels one ticket in the named section, automatically promoting
    // the longest-waiting fan on that section's waitlist, if anyone is waiting
    public void cancelTicket(String sectionName) {
        Section section = sections.get(sectionName);
        if (section == null) {
            return; // nothing to cancel on a section that does not exist
        }

        section.releaseOneTicket(); // free up the spot this cancellation created

        if (section.hasWaitlist()) {
            // someone was waiting, immediately give them the freed-up spot
            String promotedUserId = section.pollWaitlist();
            section.sellOneTicket(); // the promoted fan now occupies that spot
            for (TicketingObserver observer : observers) {
                observer.onPromoted(promotedUserId, sectionName);
            }
        }
        // if nobody was waiting, the spot simply stays open for the next new request
    }
}

class Section {
    private String name;
    private int capacity;
    private int ticketsSold;
    private Queue<String> waitlist;

    Section(String name, int capacity) {
        this.name = name;
        this.capacity = capacity;
        this.ticketsSold = 0;
        this.waitlist = new LinkedList<>();
    }

    String getName() {
        return name;
    }

    int getCapacity() {
        return capacity;
    }

    boolean hasSpace() {
        return ticketsSold < capacity;
    }

    void sellOneTicket() {
        ticketsSold++;
    }

    void releaseOneTicket() {
        ticketsSold--;
    }

    void addToWaitlist(String userId) {
        waitlist.add(userId);
    }

    String pollWaitlist() {
        return waitlist.poll();
    }

    boolean hasWaitlist() {
        return !waitlist.isEmpty();
    }
}

interface PricingStrategy {
    double getPrice(Section section);
}

class TieredPricingStrategy implements PricingStrategy {
    @Override
    public double getPrice(Section section) {
        if (section.getName().equals("VIP")) return 500.0;
        return 150.0;
    }
}

```

**python**

```python
from collections import deque


class Section:
    def __init__(self, name, capacity):
        self.name = name
        self.capacity = capacity
        self.tickets_sold = 0
        self.waitlist = deque()

    def has_space(self):
        return self.tickets_sold < self.capacity

    def sell_one_ticket(self):
        self.tickets_sold += 1

    def release_one_ticket(self):
        self.tickets_sold -= 1

    def add_to_waitlist(self, user_id):
        self.waitlist.append(user_id)

    def poll_waitlist(self):
        if not self.waitlist:
            return None
        return self.waitlist.popleft()

    def has_waitlist(self):
        return len(self.waitlist) > 0


class PricingStrategy:
    def get_price(self, section):
        raise NotImplementedError


class TieredPricingStrategy(PricingStrategy):
    def get_price(self, section):
        if section.name == "VIP":
            return 500.0
        return 150.0


# Observer pattern: anything that wants to react to a ticketing event implements this
class TicketingObserver:
    def on_purchased(self, user_id, section_name, price):
        raise NotImplementedError

    def on_waitlisted(self, user_id, section_name):
        raise NotImplementedError

    def on_promoted(self, user_id, section_name):
        raise NotImplementedError


# One concrete observer: simply prints every event to the console
class ConsoleTicketingObserver(TicketingObserver):
    def on_purchased(self, user_id, section_name, price):
        # report who bought a ticket, for which section, and at what price
        print(f"{user_id} purchased a ticket for {section_name} at {price}")

    def on_waitlisted(self, user_id, section_name):
        # report that a fan joined the waitlist because the section was full
        print(f"{user_id} joined the waitlist for {section_name} (sold out)")

    def on_promoted(self, user_id, section_name):
        # report that a waitlisted fan was automatically promoted after a cancellation
        print(f"{user_id} was promoted from the waitlist for {section_name}")


# Orchestrates purchases, waitlisting, and cancellation-triggered promotion
class TicketingService:
    def __init__(self, section_list, pricing_strategy):
        self.sections = {}  # section name -> that section
        for section in section_list:
            self.sections[section.name] = section  # index every section by name
        self.pricing_strategy = pricing_strategy    # however prices are decided
        self.observers = []                          # everyone watching for events

    def add_observer(self, observer):
        self.observers.append(observer)  # register a new observer, does not replace existing ones

    def purchase_ticket(self, user_id, section_name):
        # Attempts to sell one ticket in the named section, or waitlists the fan if it is full.
        # Returns True if a ticket was actually sold, False if the fan was waitlisted instead
        section = self.sections.get(section_name)
        if section is None:
            return False  # the section does not exist at all, nothing to do

        if section.has_space():
            # there is room, sell the ticket immediately
            section.sell_one_ticket()
            price = self.pricing_strategy.get_price(section)
            for listener in self.observers:
                listener.on_purchased(user_id, section_name, price)
            return True
        else:
            # no room left, join the waitlist instead of failing outright
            section.add_to_waitlist(user_id)
            for listener in self.observers:
                listener.on_waitlisted(user_id, section_name)
            return False

    def cancel_ticket(self, section_name):
        # Cancels one ticket in the named section, automatically promoting
        # the longest-waiting fan on that section's waitlist, if anyone is waiting
        section = self.sections.get(section_name)
        if section is None:
            return  # nothing to cancel on a section that does not exist

        section.release_one_ticket()  # free up the spot this cancellation created

        if section.has_waitlist():
            # someone was waiting, immediately give them the freed-up spot
            promoted_user_id = section.poll_waitlist()
            section.sell_one_ticket()  # the promoted fan now occupies that spot
            for listener in self.observers:
                listener.on_promoted(promoted_user_id, section_name)
        # if nobody was waiting, the spot simply stays open for the next new request


def main():
    section_list = [Section("GA", 1), Section("VIP", 1)]

    service = TicketingService(section_list, TieredPricingStrategy())
    service.add_observer(ConsoleTicketingObserver())

    service.purchase_ticket("Alice", "VIP")
    service.purchase_ticket("Bob", "GA")
    service.purchase_ticket("Carol", "GA")

    service.cancel_ticket("GA")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <unordered_map>
#include <vector>
#include <string>
#include <queue>
#include <iostream>
#include <iomanip>
using namespace std;

class Section {
private:
    string name;
    int capacity;
    int ticketsSold;
    queue<string> waitlist;

public:
    Section(string name, int capacity) : name(name), capacity(capacity), ticketsSold(0) {}

    string getName() {
        return name;
    }

    int getCapacity() {
        return capacity;
    }

    bool hasSpace() {
        return ticketsSold < capacity;
    }

    void sellOneTicket() {
        ticketsSold++;
    }

    void releaseOneTicket() {
        ticketsSold--;
    }

    void addToWaitlist(string userId) {
        waitlist.push(userId);
    }

    string pollWaitlist() {
        if (waitlist.empty()) return "";
        string next = waitlist.front();
        waitlist.pop();
        return next;
    }

    bool hasWaitlist() {
        return !waitlist.empty();
    }
};

class PricingStrategy {
public:
    virtual double getPrice(Section& section) = 0;
    virtual ~PricingStrategy() {}
};

class TieredPricingStrategy : public PricingStrategy {
public:
    double getPrice(Section& section) override {
        if (section.getName() == "VIP") return 500.0;
        return 150.0;
    }
};

// Observer pattern: anything that wants to react to a ticketing event implements this
class TicketingObserver {
public:
    virtual void onPurchased(string userId, string sectionName, double price) = 0;
    virtual void onWaitlisted(string userId, string sectionName) = 0;
    virtual void onPromoted(string userId, string sectionName) = 0;
    virtual ~TicketingObserver() {}
};

// One concrete observer: simply prints every event to the console
class ConsoleTicketingObserver : public TicketingObserver {
public:
    void onPurchased(string userId, string sectionName, double price) override {
        // report who bought a ticket, for which section, and at what price
        cout << userId << " purchased a ticket for " << sectionName << " at " << fixed << setprecision(1) << price << endl;
    }

    void onWaitlisted(string userId, string sectionName) override {
        // report that a fan joined the waitlist because the section was full
        cout << userId << " joined the waitlist for " << sectionName << " (sold out)" << endl;
    }

    void onPromoted(string userId, string sectionName) override {
        // report that a waitlisted fan was automatically promoted after a cancellation
        cout << userId << " was promoted from the waitlist for " << sectionName << endl;
    }
};

// Orchestrates purchases, waitlisting, and cancellation-triggered promotion
class TicketingService {
private:
    unordered_map<string, Section> sections;   // section name -> that section
    PricingStrategy* pricingStrategy;           // however prices are decided
    vector<TicketingObserver*> observers;       // everyone watching for events

public:
    TicketingService(vector<Section> sectionList, PricingStrategy* pricingStrategy)
        : pricingStrategy(pricingStrategy) {
        for (auto& section : sectionList) {
            sections.insert({section.getName(), section}); // index every section by name
        }
    }

    void addObserver(TicketingObserver* observer) {
        observers.push_back(observer); // register a new observer, does not replace existing ones
    }

    // Attempts to sell one ticket in the named section, or waitlists the fan if it is full.
    // Returns true if a ticket was actually sold, false if the fan was waitlisted instead
    bool purchaseTicket(string userId, string sectionName) {
        auto it = sections.find(sectionName);
        if (it == sections.end()) {
            return false; // the section does not exist at all, nothing to do
        }
        Section& section = it->second;

        if (section.hasSpace()) {
            // there is room, sell the ticket immediately
            section.sellOneTicket();
            double price = pricingStrategy->getPrice(section);
            for (auto listener : observers) {
                listener->onPurchased(userId, sectionName, price);
            }
            return true;
        } else {
            // no room left, join the waitlist instead of failing outright
            section.addToWaitlist(userId);
            for (auto listener : observers) {
                listener->onWaitlisted(userId, sectionName);
            }
            return false;
        }
    }

    // Cancels one ticket in the named section, automatically promoting
    // the longest-waiting fan on that section's waitlist, if anyone is waiting
    void cancelTicket(string sectionName) {
        auto it = sections.find(sectionName);
        if (it == sections.end()) {
            return; // nothing to cancel on a section that does not exist
        }
        Section& section = it->second;

        section.releaseOneTicket(); // free up the spot this cancellation created

        if (section.hasWaitlist()) {
            // someone was waiting, immediately give them the freed-up spot
            string promotedUserId = section.pollWaitlist();
            section.sellOneTicket(); // the promoted fan now occupies that spot
            for (auto listener : observers) {
                listener->onPromoted(promotedUserId, sectionName);
            }
        }
        // if nobody was waiting, the spot simply stays open for the next new request
    }
};

int main() {
    vector<Section> sectionList = {Section("GA", 1), Section("VIP", 1)};

    TieredPricingStrategy pricing;
    TicketingService service(sectionList, &pricing);
    ConsoleTicketingObserver observer;
    service.addObserver(&observer);

    service.purchaseTicket("Alice", "VIP");
    service.purchaseTicket("Bob", "GA");
    service.purchaseTicket("Carol", "GA");

    service.cancelTicket("GA");

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        List<Section> sectionList = new List<Section>();
        sectionList.Add(new Section("GA", 1));
        sectionList.Add(new Section("VIP", 1));

        TicketingService service = new TicketingService(sectionList, new TieredPricingStrategy());
        service.AddObserver(new ConsoleTicketingObserver());

        service.PurchaseTicket("Alice", "VIP");
        service.PurchaseTicket("Bob", "GA");
        service.PurchaseTicket("Carol", "GA");

        service.CancelTicket("GA");
    }
}

class Section
{
    private string name;
    private int capacity;
    private int ticketsSold;
    private Queue<string> waitlist;

    public Section(string name, int capacity)
    {
        this.name = name;
        this.capacity = capacity;
        this.ticketsSold = 0;
        this.waitlist = new Queue<string>();
    }

    public string GetName()
    {
        return name;
    }

    public int GetCapacity()
    {
        return capacity;
    }

    public bool HasSpace()
    {
        return ticketsSold < capacity;
    }

    public void SellOneTicket()
    {
        ticketsSold++;
    }

    public void ReleaseOneTicket()
    {
        ticketsSold--;
    }

    public void AddToWaitlist(string userId)
    {
        waitlist.Enqueue(userId);
    }

    public string PollWaitlist()
    {
        if (waitlist.Count == 0)
        {
            return null;
        }
        return waitlist.Dequeue();
    }

    public bool HasWaitlist()
    {
        return waitlist.Count > 0;
    }
}

interface PricingStrategy
{
    double GetPrice(Section section);
}

class TieredPricingStrategy : PricingStrategy
{
    public double GetPrice(Section section)
    {
        if (section.GetName() == "VIP")
        {
            return 500.0;
        }
        return 150.0;
    }
}

interface TicketingObserver
{
    void OnPurchased(string userId, string sectionName, double price);
    void OnWaitlisted(string userId, string sectionName);
    void OnPromoted(string userId, string sectionName);
}

class ConsoleTicketingObserver : TicketingObserver
{
    public void OnPurchased(string userId, string sectionName, double price)
    {
        Console.WriteLine(userId + " purchased a ticket for " + sectionName + " at " + price.ToString("0.0", CultureInfo.InvariantCulture));
    }

    public void OnWaitlisted(string userId, string sectionName)
    {
        Console.WriteLine(userId + " joined the waitlist for " + sectionName + " (sold out)");
    }

    public void OnPromoted(string userId, string sectionName)
    {
        Console.WriteLine(userId + " was promoted from the waitlist for " + sectionName);
    }
}

class TicketingService
{
    private Dictionary<string, Section> sections;
    private PricingStrategy pricingStrategy;
    private List<TicketingObserver> observers = new List<TicketingObserver>();

    public TicketingService(List<Section> sectionList, PricingStrategy pricingStrategy)
    {
        this.sections = new Dictionary<string, Section>();
        foreach (Section section in sectionList)
        {
            sections[section.GetName()] = section;
        }
        this.pricingStrategy = pricingStrategy;
    }

    public void AddObserver(TicketingObserver observer)
    {
        observers.Add(observer);
    }

    public bool PurchaseTicket(string userId, string sectionName)
    {
        Section section;
        if (!sections.TryGetValue(sectionName, out section))
        {
            return false;
        }

        if (section.HasSpace())
        {
            section.SellOneTicket();
            double price = pricingStrategy.GetPrice(section);
            foreach (TicketingObserver observer in observers)
            {
                observer.OnPurchased(userId, sectionName, price);
            }
            return true;
        }
        else
        {
            section.AddToWaitlist(userId);
            foreach (TicketingObserver observer in observers)
            {
                observer.OnWaitlisted(userId, sectionName);
            }
            return false;
        }
    }

    public void CancelTicket(string sectionName)
    {
        Section section;
        if (!sections.TryGetValue(sectionName, out section))
        {
            return;
        }

        section.ReleaseOneTicket();

        if (section.HasWaitlist())
        {
            string promotedUserId = section.PollWaitlist();
            section.SellOneTicket();
            foreach (TicketingObserver observer in observers)
            {
                observer.OnPromoted(promotedUserId, sectionName);
            }
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Section struct {
	name        string
	capacity    int
	ticketsSold int
	waitlist    []string
}

func NewSection(name string, capacity int) *Section {
	return &Section{name: name, capacity: capacity, ticketsSold: 0, waitlist: []string{}}
}

func (s *Section) GetName() string {
	return s.name
}

func (s *Section) GetCapacity() int {
	return s.capacity
}

func (s *Section) HasSpace() bool {
	return s.ticketsSold < s.capacity
}

func (s *Section) SellOneTicket() {
	s.ticketsSold++
}

func (s *Section) ReleaseOneTicket() {
	s.ticketsSold--
}

func (s *Section) AddToWaitlist(userID string) {
	s.waitlist = append(s.waitlist, userID)
}

func (s *Section) PollWaitlist() string {
	if len(s.waitlist) == 0 {
		return ""
	}
	next := s.waitlist[0]
	s.waitlist = s.waitlist[1:]
	return next
}

func (s *Section) HasWaitlist() bool {
	return len(s.waitlist) > 0
}

type PricingStrategy interface {
	GetPrice(section *Section) float64
}

type TieredPricingStrategy struct{}

func (t *TieredPricingStrategy) GetPrice(section *Section) float64 {
	if section.GetName() == "VIP" {
		return 500.0
	}
	return 150.0
}

type TicketingObserver interface {
	OnPurchased(userID string, sectionName string, price float64)
	OnWaitlisted(userID string, sectionName string)
	OnPromoted(userID string, sectionName string)
}

type ConsoleTicketingObserver struct{}

func (c *ConsoleTicketingObserver) OnPurchased(userID string, sectionName string, price float64) {
	fmt.Printf("%s purchased a ticket for %s at %.1f\n", userID, sectionName, price)
}

func (c *ConsoleTicketingObserver) OnWaitlisted(userID string, sectionName string) {
	fmt.Printf("%s joined the waitlist for %s (sold out)\n", userID, sectionName)
}

func (c *ConsoleTicketingObserver) OnPromoted(userID string, sectionName string) {
	fmt.Printf("%s was promoted from the waitlist for %s\n", userID, sectionName)
}

type TicketingService struct {
	sections        map[string]*Section
	pricingStrategy PricingStrategy
	observers       []TicketingObserver
}

func NewTicketingService(sectionList []*Section, pricingStrategy PricingStrategy) *TicketingService {
	sections := make(map[string]*Section)
	for _, section := range sectionList {
		sections[section.GetName()] = section
	}
	return &TicketingService{sections: sections, pricingStrategy: pricingStrategy, observers: []TicketingObserver{}}
}

func (t *TicketingService) AddObserver(observer TicketingObserver) {
	t.observers = append(t.observers, observer)
}

func (t *TicketingService) PurchaseTicket(userID string, sectionName string) bool {
	section, ok := t.sections[sectionName]
	if !ok {
		return false
	}

	if section.HasSpace() {
		section.SellOneTicket()
		price := t.pricingStrategy.GetPrice(section)
		for _, observer := range t.observers {
			observer.OnPurchased(userID, sectionName, price)
		}
		return true
	}
	section.AddToWaitlist(userID)
	for _, observer := range t.observers {
		observer.OnWaitlisted(userID, sectionName)
	}
	return false
}

func (t *TicketingService) CancelTicket(sectionName string) {
	section, ok := t.sections[sectionName]
	if !ok {
		return
	}

	section.ReleaseOneTicket()

	if section.HasWaitlist() {
		promotedUserID := section.PollWaitlist()
		section.SellOneTicket()
		for _, observer := range t.observers {
			observer.OnPromoted(promotedUserID, sectionName)
		}
	}
}

func main() {
	sectionList := []*Section{NewSection("GA", 1), NewSection("VIP", 1)}

	service := NewTicketingService(sectionList, &TieredPricingStrategy{})
	service.AddObserver(&ConsoleTicketingObserver{})

	service.PurchaseTicket("Alice", "VIP")
	service.PurchaseTicket("Bob", "GA")
	service.PurchaseTicket("Carol", "GA")

	service.CancelTicket("GA")
}

```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.HashMap;
import java.util.LinkedList;
import java.util.Queue;

public class Main {
    public static void main(String[] args) {
        // A tiny GA section with capacity for only 2 fans, to demonstrate sellout and waitlisting
        List<Section> sectionList = new ArrayList<>();
        sectionList.add(new Section("GA", 2));

        TicketingService service = new TicketingService(sectionList, new TieredPricingStrategy());
        service.addObserver(new ConsoleTicketingObserver()); // print every event

        service.purchaseTicket("Alice", "GA"); // succeeds, 1 of 2 spots taken
        service.purchaseTicket("Bob", "GA");   // succeeds, 2 of 2 spots taken, now full
        service.purchaseTicket("Carol", "GA"); // section full, Carol joins the waitlist

        service.cancelTicket("GA"); // Bob or Alice cancels, Carol is automatically promoted
    }
}

class Section {
    private String name;
    private int capacity;
    private int ticketsSold;
    private Queue<String> waitlist;

    Section(String name, int capacity) {
        this.name = name;
        this.capacity = capacity;
        this.ticketsSold = 0;
        this.waitlist = new LinkedList<>();
    }

    String getName() {
        return name;
    }

    int getCapacity() {
        return capacity;
    }

    boolean hasSpace() {
        return ticketsSold < capacity;
    }

    void sellOneTicket() {
        ticketsSold++;
    }

    void releaseOneTicket() {
        ticketsSold--;
    }

    void addToWaitlist(String userId) {
        waitlist.add(userId);
    }

    String pollWaitlist() {
        return waitlist.poll();
    }

    boolean hasWaitlist() {
        return !waitlist.isEmpty();
    }
}

interface PricingStrategy {
    double getPrice(Section section);
}

class TieredPricingStrategy implements PricingStrategy {
    @Override
    public double getPrice(Section section) {
        if (section.getName().equals("VIP")) return 500.0;
        return 150.0;
    }
}

interface TicketingObserver {
    void onPurchased(String userId, String sectionName, double price);
    void onWaitlisted(String userId, String sectionName);
    void onPromoted(String userId, String sectionName);
}

class ConsoleTicketingObserver implements TicketingObserver {
    @Override
    public void onPurchased(String userId, String sectionName, double price) {
        System.out.println(userId + " purchased a ticket for " + sectionName + " at " + price);
    }

    @Override
    public void onWaitlisted(String userId, String sectionName) {
        System.out.println(userId + " joined the waitlist for " + sectionName + " (sold out)");
    }

    @Override
    public void onPromoted(String userId, String sectionName) {
        System.out.println(userId + " was promoted from the waitlist for " + sectionName);
    }
}

class TicketingService {
    private Map<String, Section> sections;
    private PricingStrategy pricingStrategy;
    private List<TicketingObserver> observers = new ArrayList<>();

    TicketingService(List<Section> sectionList, PricingStrategy pricingStrategy) {
        this.sections = new HashMap<>();
        for (Section section : sectionList) {
            sections.put(section.getName(), section);
        }
        this.pricingStrategy = pricingStrategy;
    }

    void addObserver(TicketingObserver observer) {
        observers.add(observer);
    }

    boolean purchaseTicket(String userId, String sectionName) {
        Section section = sections.get(sectionName);
        if (section == null) {
            return false;
        }

        if (section.hasSpace()) {
            section.sellOneTicket();
            double price = pricingStrategy.getPrice(section);
            for (TicketingObserver observer : observers) {
                observer.onPurchased(userId, sectionName, price);
            }
            return true;
        } else {
            section.addToWaitlist(userId);
            for (TicketingObserver observer : observers) {
                observer.onWaitlisted(userId, sectionName);
            }
            return false;
        }
    }

    void cancelTicket(String sectionName) {
        Section section = sections.get(sectionName);
        if (section == null) {
            return;
        }

        section.releaseOneTicket();

        if (section.hasWaitlist()) {
            String promotedUserId = section.pollWaitlist();
            section.sellOneTicket();
            for (TicketingObserver observer : observers) {
                observer.onPromoted(promotedUserId, sectionName);
            }
        }
    }
}
```

**python**

```python
from collections import deque


class Section:
    def __init__(self, name, capacity):
        self.name = name
        self.capacity = capacity
        self.tickets_sold = 0
        self.waitlist = deque()

    def has_space(self):
        return self.tickets_sold < self.capacity

    def sell_one_ticket(self):
        self.tickets_sold += 1

    def release_one_ticket(self):
        self.tickets_sold -= 1

    def add_to_waitlist(self, user_id):
        self.waitlist.append(user_id)

    def poll_waitlist(self):
        if not self.waitlist:
            return None
        return self.waitlist.popleft()

    def has_waitlist(self):
        return len(self.waitlist) > 0


class PricingStrategy:
    def get_price(self, section):
        raise NotImplementedError


class TieredPricingStrategy(PricingStrategy):
    def get_price(self, section):
        if section.name == "VIP":
            return 500.0
        return 150.0


class TicketingObserver:
    def on_purchased(self, user_id, section_name, price):
        raise NotImplementedError

    def on_waitlisted(self, user_id, section_name):
        raise NotImplementedError

    def on_promoted(self, user_id, section_name):
        raise NotImplementedError


class ConsoleTicketingObserver(TicketingObserver):
    def on_purchased(self, user_id, section_name, price):
        print(f"{user_id} purchased a ticket for {section_name} at {price}")

    def on_waitlisted(self, user_id, section_name):
        print(f"{user_id} joined the waitlist for {section_name} (sold out)")

    def on_promoted(self, user_id, section_name):
        print(f"{user_id} was promoted from the waitlist for {section_name}")


class TicketingService:
    def __init__(self, section_list, pricing_strategy):
        self.sections = {}
        for section in section_list:
            self.sections[section.name] = section
        self.pricing_strategy = pricing_strategy
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def purchase_ticket(self, user_id, section_name):
        section = self.sections.get(section_name)
        if section is None:
            return False

        if section.has_space():
            section.sell_one_ticket()
            price = self.pricing_strategy.get_price(section)
            for listener in self.observers:
                listener.on_purchased(user_id, section_name, price)
            return True
        else:
            section.add_to_waitlist(user_id)
            for listener in self.observers:
                listener.on_waitlisted(user_id, section_name)
            return False

    def cancel_ticket(self, section_name):
        section = self.sections.get(section_name)
        if section is None:
            return

        section.release_one_ticket()

        if section.has_waitlist():
            promoted_user_id = section.poll_waitlist()
            section.sell_one_ticket()
            for listener in self.observers:
                listener.on_promoted(promoted_user_id, section_name)


if __name__ == "__main__":
    # A tiny GA section with capacity for only 2 fans, to demonstrate sellout and waitlisting
    section_list = [Section("GA", 2)]

    service = TicketingService(section_list, TieredPricingStrategy())
    service.add_observer(ConsoleTicketingObserver())  # print every event

    service.purchase_ticket("Alice", "GA")  # succeeds, 1 of 2 spots taken
    service.purchase_ticket("Bob", "GA")    # succeeds, 2 of 2 spots taken, now full
    service.purchase_ticket("Carol", "GA")  # section full, Carol joins the waitlist

    service.cancel_ticket("GA")  # Bob or Alice cancels, Carol is automatically promoted
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <string>
#include <queue>
#include <vector>
#include <unordered_map>
using namespace std;

class Section {
private:
    string name;
    int capacity;
    int ticketsSold;
    queue<string> waitlist;

public:
    Section(string name, int capacity) : name(name), capacity(capacity), ticketsSold(0) {}

    string getName() {
        return name;
    }

    int getCapacity() {
        return capacity;
    }

    bool hasSpace() {
        return ticketsSold < capacity;
    }

    void sellOneTicket() {
        ticketsSold++;
    }

    void releaseOneTicket() {
        ticketsSold--;
    }

    void addToWaitlist(string userId) {
        waitlist.push(userId);
    }

    string pollWaitlist() {
        if (waitlist.empty()) return "";
        string next = waitlist.front();
        waitlist.pop();
        return next;
    }

    bool hasWaitlist() {
        return !waitlist.empty();
    }
};

class PricingStrategy {
public:
    virtual double getPrice(Section& section) = 0;
    virtual ~PricingStrategy() {}
};

class TieredPricingStrategy : public PricingStrategy {
public:
    double getPrice(Section& section) override {
        if (section.getName() == "VIP") return 500.0;
        return 150.0;
    }
};

class TicketingObserver {
public:
    virtual void onPurchased(string userId, string sectionName, double price) = 0;
    virtual void onWaitlisted(string userId, string sectionName) = 0;
    virtual void onPromoted(string userId, string sectionName) = 0;
    virtual ~TicketingObserver() {}
};

class ConsoleTicketingObserver : public TicketingObserver {
public:
    void onPurchased(string userId, string sectionName, double price) override {
        cout << userId << " purchased a ticket for " << sectionName << " at " << fixed << setprecision(1) << price << endl;
    }

    void onWaitlisted(string userId, string sectionName) override {
        cout << userId << " joined the waitlist for " << sectionName << " (sold out)" << endl;
    }

    void onPromoted(string userId, string sectionName) override {
        cout << userId << " was promoted from the waitlist for " << sectionName << endl;
    }
};

class TicketingService {
private:
    unordered_map<string, Section> sections;
    PricingStrategy* pricingStrategy;
    vector<TicketingObserver*> observers;

public:
    TicketingService(vector<Section> sectionList, PricingStrategy* pricingStrategy)
        : pricingStrategy(pricingStrategy) {
        for (auto& section : sectionList) {
            sections.insert({section.getName(), section});
        }
    }

    void addObserver(TicketingObserver* observer) {
        observers.push_back(observer);
    }

    bool purchaseTicket(string userId, string sectionName) {
        auto it = sections.find(sectionName);
        if (it == sections.end()) return false;
        Section& section = it->second;

        if (section.hasSpace()) {
            section.sellOneTicket();
            double price = pricingStrategy->getPrice(section);
            for (auto listener : observers) {
                listener->onPurchased(userId, sectionName, price);
            }
            return true;
        } else {
            section.addToWaitlist(userId);
            for (auto listener : observers) {
                listener->onWaitlisted(userId, sectionName);
            }
            return false;
        }
    }

    void cancelTicket(string sectionName) {
        auto it = sections.find(sectionName);
        if (it == sections.end()) return;
        Section& section = it->second;

        section.releaseOneTicket();

        if (section.hasWaitlist()) {
            string promotedUserId = section.pollWaitlist();
            section.sellOneTicket();
            for (auto listener : observers) {
                listener->onPromoted(promotedUserId, sectionName);
            }
        }
    }
};

int main() {
    // A tiny GA section with capacity for only 2 fans, to demonstrate sellout and waitlisting
    vector<Section> sectionList = {Section("GA", 2)};

    TieredPricingStrategy pricing;
    TicketingService service(sectionList, &pricing);
    ConsoleTicketingObserver observer;
    service.addObserver(&observer); // print every event

    service.purchaseTicket("Alice", "GA"); // succeeds, 1 of 2 spots taken
    service.purchaseTicket("Bob", "GA");   // succeeds, 2 of 2 spots taken, now full
    service.purchaseTicket("Carol", "GA"); // section full, Carol joins the waitlist

    service.cancelTicket("GA"); // Bob or Alice cancels, Carol is automatically promoted

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        List<Section> sectionList = new List<Section>();
        sectionList.Add(new Section("GA", 2));

        TicketingService service = new TicketingService(sectionList, new TieredPricingStrategy());
        service.AddObserver(new ConsoleTicketingObserver());

        service.PurchaseTicket("Alice", "GA");
        service.PurchaseTicket("Bob", "GA");
        service.PurchaseTicket("Carol", "GA");

        service.CancelTicket("GA");
    }
}

class Section
{
    private string name;
    private int capacity;
    private int ticketsSold;
    private Queue<string> waitlist;

    public Section(string name, int capacity)
    {
        this.name = name;
        this.capacity = capacity;
        this.ticketsSold = 0;
        this.waitlist = new Queue<string>();
    }

    public string GetName()
    {
        return name;
    }

    public int GetCapacity()
    {
        return capacity;
    }

    public bool HasSpace()
    {
        return ticketsSold < capacity;
    }

    public void SellOneTicket()
    {
        ticketsSold++;
    }

    public void ReleaseOneTicket()
    {
        ticketsSold--;
    }

    public void AddToWaitlist(string userId)
    {
        waitlist.Enqueue(userId);
    }

    public string PollWaitlist()
    {
        if (waitlist.Count == 0)
        {
            return null;
        }
        return waitlist.Dequeue();
    }

    public bool HasWaitlist()
    {
        return waitlist.Count > 0;
    }
}

interface PricingStrategy
{
    double GetPrice(Section section);
}

class TieredPricingStrategy : PricingStrategy
{
    public double GetPrice(Section section)
    {
        if (section.GetName() == "VIP")
        {
            return 500.0;
        }
        return 150.0;
    }
}

interface TicketingObserver
{
    void OnPurchased(string userId, string sectionName, double price);
    void OnWaitlisted(string userId, string sectionName);
    void OnPromoted(string userId, string sectionName);
}

class ConsoleTicketingObserver : TicketingObserver
{
    public void OnPurchased(string userId, string sectionName, double price)
    {
        Console.WriteLine(userId + " purchased a ticket for " + sectionName + " at " + price.ToString("0.0", CultureInfo.InvariantCulture));
    }

    public void OnWaitlisted(string userId, string sectionName)
    {
        Console.WriteLine(userId + " joined the waitlist for " + sectionName + " (sold out)");
    }

    public void OnPromoted(string userId, string sectionName)
    {
        Console.WriteLine(userId + " was promoted from the waitlist for " + sectionName);
    }
}

class TicketingService
{
    private Dictionary<string, Section> sections;
    private PricingStrategy pricingStrategy;
    private List<TicketingObserver> observers = new List<TicketingObserver>();

    public TicketingService(List<Section> sectionList, PricingStrategy pricingStrategy)
    {
        this.sections = new Dictionary<string, Section>();
        foreach (Section section in sectionList)
        {
            sections[section.GetName()] = section;
        }
        this.pricingStrategy = pricingStrategy;
    }

    public void AddObserver(TicketingObserver observer)
    {
        observers.Add(observer);
    }

    public bool PurchaseTicket(string userId, string sectionName)
    {
        Section section;
        if (!sections.TryGetValue(sectionName, out section))
        {
            return false;
        }

        if (section.HasSpace())
        {
            section.SellOneTicket();
            double price = pricingStrategy.GetPrice(section);
            foreach (TicketingObserver observer in observers)
            {
                observer.OnPurchased(userId, sectionName, price);
            }
            return true;
        }
        else
        {
            section.AddToWaitlist(userId);
            foreach (TicketingObserver observer in observers)
            {
                observer.OnWaitlisted(userId, sectionName);
            }
            return false;
        }
    }

    public void CancelTicket(string sectionName)
    {
        Section section;
        if (!sections.TryGetValue(sectionName, out section))
        {
            return;
        }

        section.ReleaseOneTicket();

        if (section.HasWaitlist())
        {
            string promotedUserId = section.PollWaitlist();
            section.SellOneTicket();
            foreach (TicketingObserver observer in observers)
            {
                observer.OnPromoted(promotedUserId, sectionName);
            }
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Section struct {
	name        string
	capacity    int
	ticketsSold int
	waitlist    []string
}

func NewSection(name string, capacity int) *Section {
	return &Section{name: name, capacity: capacity, ticketsSold: 0, waitlist: []string{}}
}

func (s *Section) GetName() string {
	return s.name
}

func (s *Section) GetCapacity() int {
	return s.capacity
}

func (s *Section) HasSpace() bool {
	return s.ticketsSold < s.capacity
}

func (s *Section) SellOneTicket() {
	s.ticketsSold++
}

func (s *Section) ReleaseOneTicket() {
	s.ticketsSold--
}

func (s *Section) AddToWaitlist(userID string) {
	s.waitlist = append(s.waitlist, userID)
}

func (s *Section) PollWaitlist() string {
	if len(s.waitlist) == 0 {
		return ""
	}
	next := s.waitlist[0]
	s.waitlist = s.waitlist[1:]
	return next
}

func (s *Section) HasWaitlist() bool {
	return len(s.waitlist) > 0
}

type PricingStrategy interface {
	GetPrice(section *Section) float64
}

type TieredPricingStrategy struct{}

func (t *TieredPricingStrategy) GetPrice(section *Section) float64 {
	if section.GetName() == "VIP" {
		return 500.0
	}
	return 150.0
}

type TicketingObserver interface {
	OnPurchased(userID string, sectionName string, price float64)
	OnWaitlisted(userID string, sectionName string)
	OnPromoted(userID string, sectionName string)
}

type ConsoleTicketingObserver struct{}

func (c *ConsoleTicketingObserver) OnPurchased(userID string, sectionName string, price float64) {
	fmt.Printf("%s purchased a ticket for %s at %.1f\n", userID, sectionName, price)
}

func (c *ConsoleTicketingObserver) OnWaitlisted(userID string, sectionName string) {
	fmt.Printf("%s joined the waitlist for %s (sold out)\n", userID, sectionName)
}

func (c *ConsoleTicketingObserver) OnPromoted(userID string, sectionName string) {
	fmt.Printf("%s was promoted from the waitlist for %s\n", userID, sectionName)
}

type TicketingService struct {
	sections        map[string]*Section
	pricingStrategy PricingStrategy
	observers       []TicketingObserver
}

func NewTicketingService(sectionList []*Section, pricingStrategy PricingStrategy) *TicketingService {
	sections := make(map[string]*Section)
	for _, section := range sectionList {
		sections[section.GetName()] = section
	}
	return &TicketingService{sections: sections, pricingStrategy: pricingStrategy, observers: []TicketingObserver{}}
}

func (t *TicketingService) AddObserver(observer TicketingObserver) {
	t.observers = append(t.observers, observer)
}

func (t *TicketingService) PurchaseTicket(userID string, sectionName string) bool {
	section, ok := t.sections[sectionName]
	if !ok {
		return false
	}

	if section.HasSpace() {
		section.SellOneTicket()
		price := t.pricingStrategy.GetPrice(section)
		for _, observer := range t.observers {
			observer.OnPurchased(userID, sectionName, price)
		}
		return true
	}
	section.AddToWaitlist(userID)
	for _, observer := range t.observers {
		observer.OnWaitlisted(userID, sectionName)
	}
	return false
}

func (t *TicketingService) CancelTicket(sectionName string) {
	section, ok := t.sections[sectionName]
	if !ok {
		return
	}

	section.ReleaseOneTicket()

	if section.HasWaitlist() {
		promotedUserID := section.PollWaitlist()
		section.SellOneTicket()
		for _, observer := range t.observers {
			observer.OnPromoted(promotedUserID, sectionName)
		}
	}
}

func main() {
	sectionList := []*Section{NewSection("GA", 2)}

	service := NewTicketingService(sectionList, &TieredPricingStrategy{})
	service.AddObserver(&ConsoleTicketingObserver{})

	service.PurchaseTicket("Alice", "GA")
	service.PurchaseTicket("Bob", "GA")
	service.PurchaseTicket("Carol", "GA")

	service.CancelTicket("GA")
}

```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      concertticketing/
        Section.java
        PricingStrategy.java
        TieredPricingStrategy.java
        TicketingObserver.java
        ConsoleTicketingObserver.java
        TicketingService.java
        Main.java
```

**python**

```python
concert_ticketing/
  section.py
  pricing_strategy.py
  ticketing_observer.py
  ticketing_service.py
  main.py
```

**cpp**

```cpp
concert_ticketing/
  Section.h
  PricingStrategy.h
  TicketingObserver.h
  TicketingService.h
  main.cpp
```

**csharp**

```csharp
concert_ticketing/
  Section.cs
  PricingStrategy.cs
  TicketingObserver.cs
  TicketingService.cs
  Program.cs
```

**go**

```go
concert_ticketing/
  section.go
  pricing_strategy.go
  ticketing_observer.go
  ticketing_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/",
            "  main/",
            "    java/",
            "      concertticketing/",
            "        Section.java",
            "        PricingStrategy.java",
            "        TieredPricingStrategy.java",
            "        TicketingObserver.java",
            "        ConsoleTicketingObserver.java",
            "        TicketingService.java",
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

- Why does the waitlist live on Section rather than as one global waitlist on TicketingService? Because fairness is a per-section guarantee, a fan waiting for GA should never be affected by demand for VIP, keeping the queue scoped to its own section makes that isolation automatic.
- Why use a queue instead of a list you sort by timestamp? Because a queue gives O(1) enqueue and dequeue by construction, sorting a list by timestamp on every promotion would be needlessly slower and more error-prone.
- Why is joining the waitlist treated as a legitimate outcome rather than a failure? Because from the fan’s perspective, being placed in a fair queue for a sold-out section is meaningfully different from being rejected outright, the design’s observer events reflect that distinction explicitly.

---

## Trade-offs & Alternative Designs

- An alternative could sell tickets on a strict lottery basis instead of first-come-first-served, fairer in spirit for extremely high-demand events, but a materially different (and more complex) allocation mechanism than what this design implements.
- A simpler design could reject purchases outright once a section is full, with no waitlist at all, much simpler, but loses the ability to automatically fill cancellations with genuinely interested fans.
- Using a shared, cross-section waitlist would let a fan wait for "any available section," a reasonable variant, but complicates fairness since sections likely have very different demand levels.

---

## Production Considerations & Best Practices

- Persist every section, ticket and waitlist entry (already modeled in the ER diagram) so an on-sale event survives a server restart without losing queue order.
- Add a confirmation window with automatic re-promotion for fans who do not respond in time, to avoid a promoted spot sitting unclaimed indefinitely.
- Rate-limit purchase attempts per user during high-demand on-sale moments to keep the system responsive under load.
- Expose a read-only "spots remaining" API separately from purchaseTicket(), so a UI can show live availability without risking accidental mutation.
