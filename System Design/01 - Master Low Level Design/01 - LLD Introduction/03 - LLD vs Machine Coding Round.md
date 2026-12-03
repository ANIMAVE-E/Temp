# LLD vs Machine Coding Round

*Master Low Level Design › LLD Introduction*

Source: https://algorithmxlr8.io/lld/lld-vs-machine-coding

Two rounds that both involve code and design but they test completely different things. Walking into one expecting the other is one of the fastest ways to fail.

---

## 1. What each round actually is

LLD tests your design thinking, while Machine Coding tests your ability to convert that design into clean, working code under time constraints.

**LLD ROUND**

You are given a real-world system to design "**design a parking lot**", "**design a split wise clone**". You think out loud, sketch classes, define relationships, and apply design patterns.

You may write some code, but the focus is on *structure and thought process* not working output.

**MACHINE CODING ROUND**

You are given a problem and asked to write *working, runnable code* usually in 60 to 90 minutes. The code must compile, handle edge cases, and produce correct output.

Design matters, but the primary bar is: ***does it actually work?***

**THE CORE DIFFERENCE**

![image.png](../images/lld-vs-machine-coding/f7dbf2e0-aa6f-4668-9393-0aa83e5aae49.png)

---

## 2. Side by side, every dimension

![Diagram comparing the LLD round as a whiteboard discussion against the Machine Coding round as timed hands on implementation](../images/lld-vs-machine-coding/1783512547653-357599239.png)

| Dimension | LLD Round | Machine Coding Round |
|---|---|---|
| Goal | Show how you think and structure code | Write code that actually works end-to-end |
| Duration | 45 to 60 mins, often with discussion | 60 to 90 mins, timed and solo |
| Output | Class diagrams, interface sketches, partial code | Fully working program with correct output |
| What's tested | OOP, SOLID, design patterns, relationships | Implementation speed, edge cases, clean code |
| Communication | Heavy: think out loud the whole time | Light: mostly heads-down coding |
| Typical problems | Parking lot, chess, elevator, hotel booking | Snake game, ATM, ride-sharing CLI, inventory system |
| Design patterns | Central: you must identify and apply them | Helpful but secondary to correctness |

## 

## 3. Same problem, different expectations

Take "**design an ATM machine.**" Here's how each round approaches it differently.

![Diagram showing what each round evaluates for the same ATM design prompt, reasoning and tradeoffs in the LLD round versus running code in the Machine Coding round](../images/lld-vs-machine-coding/1783512552064-492595731.png)

#### IN AN LLD ROUND

**You identify classes: **`ATM`, `Card`, `Account`, `Transaction`, `CashDispenser`.

**You apply the State pattern for ATM states:** Idle → CardInserted → PinVerified → Dispensing.

You define interfaces like `AuthenticationService`and **explain why it's an interface and not a concrete class.**

**Interviewer asks trade-offs. **You discuss. Code may never be written at all.

#### IN A MACHINE CODING ROUND

You write the classes, wire them together, and handle the full user flow: **insert card → enter PIN → choose amount → dispense cash → print receipt.**

**Edge cases must work:** wrong PIN 3 times locks the account. Insufficient funds shows an error. Balance updates persist across transactions.

At the end, the ***interviewer runs your code.***

---

## 4. How to prepare for each

##### LLD PREP

- Study OOP pillars and SOLID principles deeply not just definitions, but when to apply each.
- Learn the 5 to 6 most common design patterns: Singleton, Factory, Strategy, Observer, Decorator, State.
- Practice drawing class diagrams for real systems. Parking lot, library, chess, hotel booking, food delivery.
- Practice talking* through your design out loud. Interviewers grade your reasoning, not just your output.

##### MACHINE CODING PREP

- Practice building complete, working mini-systems in 60 to 90 minutes. Use a real IDE, set a timer.
- Focus on clean code habits meaningful names, small methods, no god classes under time pressure.
- Master your language's standard library cold. Sorting, collections, string handling these shouldn't slow you down.
- Always handle edge cases before submitting: nulls, empty inputs, boundary conditions.

**THE TRAP MOST PEOPLE FALL INTO: **Spending all prep time on LLD design theory and walking into a machine coding round unable to write clean, working code fast or the reverse: grinding implementation problems and being unable to articulate design decisions out loud. Both rounds need specific, separate practice.

**THE OVERLAP: **Clean class design helps you in both. A well-structured LLD makes the machine coding round faster. And writing real code in machine coding rounds deepens your LLD instincts. They reinforce each other do both.

---

## 5. Common formats companies use

Neither round looks the same everywhere. The label on the calendar invite might say "LLD interview" or "machine coding round," but the actual format, tooling, and time pressure vary a lot company to company. Knowing the format ahead of time changes how you should prepare.

![Diagram showing how an interview invite branches into LLD round formats and Machine Coding round formats](../images/lld-vs-machine-coding/1783512554640-817611570.png)

#### LLD ROUND FORMATS

Most LLD rounds fall into one of a few shapes, and the shape decides how much you should lean on talking versus writing.

- Verbal only, no artifacts: you talk through the design and the interviewer takes notes, nothing gets written down by you at all.
- Shared virtual whiteboard such as Excalidraw or Miro where you sketch boxes and arrows for classes and relationships as you talk.
- A plain document or text editor where you type class names, method signatures, and short comments, but nothing needs to compile.
- Panel format with two interviewers in the room, one driving the questions and one silently scoring how you reason.

#### MACHINE CODING ROUND FORMATS

Machine coding rounds are more standardized because the whole point is producing something that runs, but the delivery mechanism still differs.

- Standalone timed round on a platform such as CoderPad or HackerRank, with a visible countdown and an execution button.
- Take home assignment with a git repository to submit, reviewed asynchronously by the team over the following days.
- Pair programming style where the interviewer watches you code live on a shared screen and occasionally asks questions.
- Onsite room with just an IDE and no internet access, closer to how you would actually work day to day on the job.

---

## 6. Worked example, parking lot as an LLD discussion

Take the classic prompt, design a parking lot system. Here is how the exact same problem plays out completely differently depending on which round you are sitting in.

![Diagram of the parking lot LLD discussion flow from naming entities to justifying patterns to sketching signatures](../images/lld-vs-machine-coding/1783512556231-452181204.png)

#### HOW THE CONVERSATION UNFOLDS

In an LLD round you start by naming the entities out loud: `ParkingLot`, `Level`, `Slot`, `Vehicle`, `Ticket`, `Payment`. You explain how they relate to each other before writing anything.

Then you justify your patterns. A single shared `ParkingLot` instance suggests Singleton. Different fee rules for cars, bikes, and trucks suggest Strategy. Creating the right `Vehicle` subtype from a plate or ticket suggests Factory. The interviewer cares less about the pattern names and more about why each one earns its place.

#### WHAT YOU SKETCH, NOT WHAT YOU SHIP

On a whiteboard or shared document you would sketch something like this, method signatures only, bodies left as comments. Nobody expects this to compile.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        PricingStrategy strategy = new HourlyPricingStrategy();
        ParkingLot lot = ParkingLot.getInstance();
        System.out.println("Same instance: " + (lot == ParkingLot.getInstance()));
        System.out.println("ParkingLot sketch defined (not fully implemented).");
    }
}

class Ticket {}

class Vehicle {}

class Level {}

interface PricingStrategy {
    double calculateFee(Ticket ticket);
}

class HourlyPricingStrategy implements PricingStrategy {
    public double calculateFee(Ticket ticket) {
        // discussed verbally on the whiteboard, not implemented here
        return 0;
    }
}

class ParkingLot {
    private static ParkingLot instance;
    private List<Level> levels;
    private PricingStrategy pricingStrategy;

    public static ParkingLot getInstance() {
        if (instance == null) instance = new ParkingLot();
        return instance;
    }

    public Ticket parkVehicle(Vehicle vehicle) {
        // find a free slot, assign it, return a ticket
        return null;
    }

    public double unparkVehicle(Ticket ticket) {
        // free the slot, calculate the fee using pricingStrategy
        return 0;
    }
}
```

**python**

```python
class PricingStrategy:
    def calculate_fee(self, ticket):
        raise NotImplementedError


class HourlyPricingStrategy(PricingStrategy):
    def calculate_fee(self, ticket):
        # discussed verbally on the whiteboard, not implemented here
        return 0


class ParkingLot:
    _instance = None

    def __init__(self):
        self.levels = []
        self.pricing_strategy = None

    @staticmethod
    def get_instance():
        if ParkingLot._instance is None:
            ParkingLot._instance = ParkingLot()
        return ParkingLot._instance

    def park_vehicle(self, vehicle):
        # find a free slot, assign it, return a ticket
        return None

    def unpark_vehicle(self, ticket):
        # free the slot, calculate the fee using pricing_strategy
        return 0


def main():
    strategy = HourlyPricingStrategy()
    lot = ParkingLot.get_instance()
    same = lot is ParkingLot.get_instance()
    print("Same instance: " + ("true" if same else "false"))
    print("ParkingLot sketch defined (not fully implemented).")


if __name__ == "__main__":
    main()
```

**javascript**

```javascript
class PricingStrategy {
  calculateFee(ticket) {
    throw new Error("not implemented");
  }
}

class HourlyPricingStrategy extends PricingStrategy {
  calculateFee(ticket) {
    // discussed verbally on the whiteboard, not implemented here
  }
}

class ParkingLot {
  static instance = null;

  static getInstance() {
    if (!ParkingLot.instance) ParkingLot.instance = new ParkingLot();
    return ParkingLot.instance;
  }

  parkVehicle(vehicle) {
    // find a free slot, assign it, return a ticket
  }

  unparkVehicle(ticket) {
    // free the slot, calculate the fee using pricingStrategy
  }
}
```

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class Ticket {};
class Vehicle {};
class Level {};

class PricingStrategy {
public:
    virtual double calculateFee(Ticket& ticket) = 0;
    virtual ~PricingStrategy() = default;
};

class HourlyPricingStrategy : public PricingStrategy {
public:
    double calculateFee(Ticket& ticket) override {
        // discussed verbally on the whiteboard, not implemented here
        return 0;
    }
};

class ParkingLot {
    static ParkingLot* instance;
    vector<Level> levels;
    PricingStrategy* pricingStrategy = nullptr;

public:
    static ParkingLot* getInstance() {
        if (instance == nullptr) instance = new ParkingLot();
        return instance;
    }

    Ticket* parkVehicle(Vehicle& vehicle) {
        // find a free slot, assign it, return a ticket
        return nullptr;
    }

    double unparkVehicle(Ticket& ticket) {
        // free the slot, calculate the fee using pricingStrategy
        return 0;
    }
};

ParkingLot* ParkingLot::instance = nullptr;

int main() {
    HourlyPricingStrategy strategy;
    ParkingLot* lot = ParkingLot::getInstance();
    cout << "Same instance: " << (lot == ParkingLot::getInstance() ? "true" : "false") << endl;
    cout << "ParkingLot sketch defined (not fully implemented)." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Ticket {}

class Vehicle {}

class Level {}

interface PricingStrategy
{
    double CalculateFee(Ticket ticket);
}

class HourlyPricingStrategy : PricingStrategy
{
    public double CalculateFee(Ticket ticket)
    {
        // discussed verbally on the whiteboard, not implemented here
        return 0;
    }
}

class ParkingLot
{
    private static ParkingLot instance;
    private List<Level> levels = new List<Level>();
    private PricingStrategy pricingStrategy;

    public static ParkingLot GetInstance()
    {
        if (instance == null) instance = new ParkingLot();
        return instance;
    }

    public Ticket ParkVehicle(Vehicle vehicle)
    {
        // find a free slot, assign it, return a ticket
        return null;
    }

    public double UnparkVehicle(Ticket ticket)
    {
        // free the slot, calculate the fee using pricingStrategy
        return 0;
    }
}

class Program
{
    static void Main(string[] args)
    {
        PricingStrategy strategy = new HourlyPricingStrategy();
        ParkingLot lot = ParkingLot.GetInstance();
        bool same = lot == ParkingLot.GetInstance();
        Console.WriteLine("Same instance: " + (same ? "true" : "false"));
        Console.WriteLine("ParkingLot sketch defined (not fully implemented).");
    }
}
```

**go**

```go
package main

import "fmt"

type Ticket struct{}

type Vehicle struct{}

type Level struct{}

type PricingStrategy interface {
	CalculateFee(ticket *Ticket) float64
}

type HourlyPricingStrategy struct{}

func (h *HourlyPricingStrategy) CalculateFee(ticket *Ticket) float64 {
	// discussed verbally on the whiteboard, not implemented here
	return 0
}

type ParkingLot struct {
	levels          []Level
	pricingStrategy PricingStrategy
}

var instance *ParkingLot

func GetInstance() *ParkingLot {
	if instance == nil {
		instance = &ParkingLot{}
	}
	return instance
}

func (p *ParkingLot) ParkVehicle(vehicle *Vehicle) *Ticket {
	// find a free slot, assign it, return a ticket
	return nil
}

func (p *ParkingLot) UnparkVehicle(ticket *Ticket) float64 {
	// free the slot, calculate the fee using pricingStrategy
	return 0
}

func main() {
	var strategy PricingStrategy = &HourlyPricingStrategy{}
	_ = strategy
	lot := GetInstance()
	fmt.Printf("Same instance: %t\n", lot == GetInstance())
	fmt.Println("ParkingLot sketch defined (not fully implemented).")
}
```

#### WHAT THE INTERVIEWER IS GRADING

- Whether you identified the right entities and relationships without being told them.
- Whether you can justify why a pattern fits, not just name drop it because it sounds impressive.
- How you handle a curveball, such as adding monthly passes or electric vehicle charging slots mid-conversation.
- Whether your design would still make sense if the lot had ten levels instead of one.

---

## 7. Worked example, parking lot as a machine coding submission

Same prompt, completely different bar. Now you are told: design and build a working parking lot system in 75 minutes that supports parking a vehicle, unparking it, and printing a receipt with the fee due.

![Diagram of the parking lot machine coding flow from parking a vehicle to computing the fee and printing a receipt](../images/lld-vs-machine-coding/1783512557919-589087511.png)

#### WHAT MUST ACTUALLY RUN

- Assign the nearest available slot to an incoming vehicle, and reject entry cleanly when the lot is full.
- Track the entry time per ticket so the fee can be computed from the actual duration parked.
- Free the slot on unparking and make it available again immediately for the next vehicle.
- Return a receipt showing the ticket id, duration, and amount due, with numbers that are actually correct.

There is no time budget for five design patterns here. A plain class with a map and a queue that works beats an elaborate hierarchy that does not compile.

**javascript**

```javascript
class Ticket {
  constructor(id, vehicleNumber, slotId, entryTime) {
    this.id = id;
    this.vehicleNumber = vehicleNumber;
    this.slotId = slotId;
    this.entryTime = entryTime;
  }
}

class ParkingLot {
  constructor(totalSlots, ratePerHour) {
    this.ratePerHour = ratePerHour;
    this.freeSlots = [];
    for (let i = 1; i <= totalSlots; i++) this.freeSlots.push(i);
    this.tickets = new Map();
    this.nextTicketId = 1;
  }

  park(vehicleNumber) {
    if (this.freeSlots.length === 0) {
      throw new Error("Parking lot is full");
    }
    const slotId = this.freeSlots.shift();
    const ticket = new Ticket(this.nextTicketId++, vehicleNumber, slotId, Date.now());
    this.tickets.set(ticket.id, ticket);
    return ticket;
  }

  unpark(ticketId, exitTime = Date.now()) {
    const ticket = this.tickets.get(ticketId);
    if (!ticket) throw new Error("Invalid ticket");
    const hours = Math.max(1, Math.ceil((exitTime - ticket.entryTime) / 3600000));
    const fee = hours * this.ratePerHour;
    this.freeSlots.push(ticket.slotId);
    this.tickets.delete(ticketId);
    return { ticketId, hours, fee };
  }
}

const lot = new ParkingLot(2, 20);
const t1 = lot.park("KA-01-HH-1234");
lot.park("KA-02-MM-5678");
console.log("Issued ticket", t1.id, "for slot", t1.slotId);
console.log("Receipt:", lot.unpark(t1.id, t1.entryTime + 2 * 3600000));
```

**python**

```python
import time
from collections import deque


class Ticket:
    def __init__(self, ticket_id, vehicle_number, slot_id, entry_time):
        self.ticket_id = ticket_id
        self.vehicle_number = vehicle_number
        self.slot_id = slot_id
        self.entry_time = entry_time


class ParkingLot:
    def __init__(self, total_slots, rate_per_hour):
        self.rate_per_hour = rate_per_hour
        self.free_slots = deque(range(1, total_slots + 1))
        self.tickets = {}
        self.next_ticket_id = 1

    def park(self, vehicle_number):
        if not self.free_slots:
            raise Exception("Parking lot is full")
        slot_id = self.free_slots.popleft()
        now = int(time.time() * 1000)
        ticket = Ticket(self.next_ticket_id, vehicle_number, slot_id, now)
        self.next_ticket_id += 1
        self.tickets[ticket.ticket_id] = ticket
        return ticket

    def unpark(self, ticket_id, exit_time):
        ticket = self.tickets.pop(ticket_id, None)
        if ticket is None:
            raise Exception("Invalid ticket")
        hours = max(1, (exit_time - ticket.entry_time + 3599999) // 3600000)
        fee = hours * self.rate_per_hour
        self.free_slots.append(ticket.slot_id)
        return fee


def main():
    lot = ParkingLot(2, 20.0)
    t1 = lot.park("KA-01-HH-1234")
    lot.park("KA-02-MM-5678")
    print("Issued ticket " + str(t1.ticket_id) + " for slot " + str(t1.slot_id))
    fee = lot.unpark(t1.ticket_id, t1.entry_time + 2 * 3600000)
    print("Fee due: " + str(fee))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        ParkingLot lot = new ParkingLot(2, 20);
        Ticket t1 = lot.park("KA-01-HH-1234");
        lot.park("KA-02-MM-5678");
        System.out.println("Issued ticket " + t1.id + " for slot " + t1.slotId);
        double fee = lot.unpark(t1.id, t1.entryTime + 2 * 3600000L);
        System.out.println("Fee due: " + fee);
    }
}

class Ticket {
    int id;
    String vehicleNumber;
    int slotId;
    long entryTime;

    Ticket(int id, String vehicleNumber, int slotId, long entryTime) {
        this.id = id;
        this.vehicleNumber = vehicleNumber;
        this.slotId = slotId;
        this.entryTime = entryTime;
    }
}

class ParkingLot {
    private Deque<Integer> freeSlots = new ArrayDeque<>();
    private Map<Integer, Ticket> tickets = new HashMap<>();
    private int nextTicketId = 1;
    private double ratePerHour;

    ParkingLot(int totalSlots, double ratePerHour) {
        this.ratePerHour = ratePerHour;
        for (int i = 1; i <= totalSlots; i++) freeSlots.add(i);
    }

    Ticket park(String vehicleNumber) {
        if (freeSlots.isEmpty()) throw new RuntimeException("Parking lot is full");
        int slotId = freeSlots.poll();
        Ticket ticket = new Ticket(nextTicketId++, vehicleNumber, slotId, System.currentTimeMillis());
        tickets.put(ticket.id, ticket);
        return ticket;
    }

    double unpark(int ticketId, long exitTime) {
        Ticket ticket = tickets.remove(ticketId);
        if (ticket == null) throw new RuntimeException("Invalid ticket");
        long hours = Math.max(1, (exitTime - ticket.entryTime + 3599999) / 3600000);
        double fee = hours * ratePerHour;
        freeSlots.add(ticket.slotId);
        return fee;
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <chrono>
#include <deque>
#include <iomanip>
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
using namespace std;

class Ticket {
public:
    int id;
    string vehicleNumber;
    int slotId;
    long long entryTime;

    Ticket(int id, string vehicleNumber, int slotId, long long entryTime)
        : id(id), vehicleNumber(vehicleNumber), slotId(slotId), entryTime(entryTime) {}
};

class ParkingLot {
    deque<int> freeSlots;
    map<int, Ticket> tickets;
    int nextTicketId = 1;
    double ratePerHour;

public:
    ParkingLot(int totalSlots, double ratePerHour) : ratePerHour(ratePerHour) {
        for (int i = 1; i <= totalSlots; i++) freeSlots.push_back(i);
    }

    Ticket park(const string& vehicleNumber) {
        if (freeSlots.empty()) throw runtime_error("Parking lot is full");
        int slotId = freeSlots.front();
        freeSlots.pop_front();
        long long now = chrono::duration_cast<chrono::milliseconds>(
            chrono::system_clock::now().time_since_epoch()).count();
        Ticket ticket(nextTicketId++, vehicleNumber, slotId, now);
        tickets.insert({ticket.id, ticket});
        return ticket;
    }

    double unpark(int ticketId, long long exitTime) {
        auto it = tickets.find(ticketId);
        if (it == tickets.end()) throw runtime_error("Invalid ticket");
        Ticket ticket = it->second;
        tickets.erase(it);
        long long hours = max(1LL, (exitTime - ticket.entryTime + 3599999) / 3600000);
        double fee = hours * ratePerHour;
        freeSlots.push_back(ticket.slotId);
        return fee;
    }
};

int main() {
    ParkingLot lot(2, 20);
    Ticket t1 = lot.park("KA-01-HH-1234");
    lot.park("KA-02-MM-5678");
    cout << "Issued ticket " << t1.id << " for slot " << t1.slotId << endl;
    double fee = lot.unpark(t1.id, t1.entryTime + 2 * 3600000LL);
    cout << fixed << setprecision(1);
    cout << "Fee due: " << fee << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Ticket
{
    public int Id;
    public string VehicleNumber;
    public int SlotId;
    public long EntryTime;

    public Ticket(int id, string vehicleNumber, int slotId, long entryTime)
    {
        Id = id;
        VehicleNumber = vehicleNumber;
        SlotId = slotId;
        EntryTime = entryTime;
    }
}

class ParkingLot
{
    private Queue<int> freeSlots = new Queue<int>();
    private Dictionary<int, Ticket> tickets = new Dictionary<int, Ticket>();
    private int nextTicketId = 1;
    private double ratePerHour;

    public ParkingLot(int totalSlots, double ratePerHour)
    {
        this.ratePerHour = ratePerHour;
        for (int i = 1; i <= totalSlots; i++) freeSlots.Enqueue(i);
    }

    public Ticket Park(string vehicleNumber)
    {
        if (freeSlots.Count == 0) throw new InvalidOperationException("Parking lot is full");
        int slotId = freeSlots.Dequeue();
        long now = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
        Ticket ticket = new Ticket(nextTicketId++, vehicleNumber, slotId, now);
        tickets[ticket.Id] = ticket;
        return ticket;
    }

    public double Unpark(int ticketId, long exitTime)
    {
        Ticket ticket;
        if (!tickets.TryGetValue(ticketId, out ticket)) throw new InvalidOperationException("Invalid ticket");
        tickets.Remove(ticketId);
        long hours = Math.Max(1L, (exitTime - ticket.EntryTime + 3599999L) / 3600000L);
        double fee = hours * ratePerHour;
        freeSlots.Enqueue(ticket.SlotId);
        return fee;
    }
}

class Program
{
    static void Main(string[] args)
    {
        ParkingLot lot = new ParkingLot(2, 20);
        Ticket t1 = lot.Park("KA-01-HH-1234");
        lot.Park("KA-02-MM-5678");
        Console.WriteLine("Issued ticket " + t1.Id + " for slot " + t1.SlotId);
        double fee = lot.Unpark(t1.Id, t1.EntryTime + 2 * 3600000L);
        Console.WriteLine("Fee due: " + fee.ToString("0.0", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type Ticket struct {
	id            int
	vehicleNumber string
	slotID        int
	entryTime     int64
}

type ParkingLot struct {
	freeSlots    []int
	tickets      map[int]*Ticket
	nextTicketID int
	ratePerHour  float64
}

func NewParkingLot(totalSlots int, ratePerHour float64) *ParkingLot {
	p := &ParkingLot{tickets: make(map[int]*Ticket), nextTicketID: 1, ratePerHour: ratePerHour}
	for i := 1; i <= totalSlots; i++ {
		p.freeSlots = append(p.freeSlots, i)
	}
	return p
}

func (p *ParkingLot) Park(vehicleNumber string) (*Ticket, error) {
	if len(p.freeSlots) == 0 {
		return nil, errors.New("Parking lot is full")
	}
	slotID := p.freeSlots[0]
	p.freeSlots = p.freeSlots[1:]
	now := time.Now().UnixNano() / int64(time.Millisecond)
	ticket := &Ticket{id: p.nextTicketID, vehicleNumber: vehicleNumber, slotID: slotID, entryTime: now}
	p.nextTicketID++
	p.tickets[ticket.id] = ticket
	return ticket, nil
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

func (p *ParkingLot) Unpark(ticketID int, exitTime int64) (float64, error) {
	ticket, ok := p.tickets[ticketID]
	if !ok {
		return 0, errors.New("Invalid ticket")
	}
	delete(p.tickets, ticketID)
	hours := maxInt64(1, (exitTime-ticket.entryTime+3599999)/3600000)
	fee := float64(hours) * p.ratePerHour
	p.freeSlots = append(p.freeSlots, ticket.slotID)
	return fee, nil
}

func main() {
	lot := NewParkingLot(2, 20)
	t1, _ := lot.Park("KA-01-HH-1234")
	lot.Park("KA-02-MM-5678")
	fmt.Printf("Issued ticket %d for slot %d\n", t1.id, t1.slotID)
	fee, _ := lot.Unpark(t1.id, t1.entryTime+2*3600000)
	fmt.Printf("Fee due: %.1f\n", fee)
}
```

#### WHAT THE INTERVIEWER IS GRADING

Correctness on edge cases like a full lot or an invalid ticket, whether it compiles and runs without hand holding, and whether you managed the clock well enough to actually finish and demo it.

> 🧪 **Same design, two different bars**
> 
> The LLD round rewards the class diagram itself and the reasoning behind choosing Strategy for pricing and Singleton for the lot instance. The machine coding round does not care about any of that reasoning if park and unpark do not actually work end to end inside the timer, with the fee coming out correct.

---

## 8. Training the specific skill each round demands

Section 4 covered what to study for each round. This section covers the practice habits that actually build the skill, since reading about a topic and being able to perform it live under pressure are not the same thing.

#### BUILDING LLD VERBAL FLUENCY

Record yourself explaining a design out loud for five minutes without touching a keyboard. Listen back for the moments you go quiet or trail off, those are the spots that will hurt you in a real round.

Practice on a physical whiteboard or plain paper so drawing a class diagram becomes fast and automatic, not something you are figuring out for the first time in front of an interviewer.

Do mock interviews where the only rule is that you narrate every decision and every trade-off as you make it, even the ones that feel obvious.

#### BUILDING MACHINE CODING SPEED

Run drills with a visible timer on small, complete programs, not partial snippets. The goal is finishing something end to end, not writing a lot of code.

Memorize your language collection APIs cold: sorting, maps, queues, string handling. Every second spent searching documentation mid-round is a second you do not get back.

Practice typing out full class hierarchies rather than pseudocode, and force yourself to finish a small runnable program from scratch every day for a couple of weeks before a machine coding round.

> **Practice under the conditions of the actual round**
> 
> Reading about design patterns will not make you fast on a whiteboard, and reading about clean code will not make you fast at the keyboard. Rehearse the exact activity: verbal explanation and diagramming for one round, timed typing and complete implementations for the other. The two skills do not transfer to each other automatically.

---

## 9. Common mistakes in each round

The same instinct that helps you in one round can actively hurt you in the other. Here is where candidates most often trip up.

| Mistake | In an LLD round | In a machine coding round |
|---|---|---|
| Over-engineering | Adding five design patterns to a system that only needed one, just to show you know them | Building an elaborate class hierarchy instead of a small working solution, then running out of time |
| Under-communicating | Designing silently in your head and only revealing the final answer at the end | Going quiet for forty minutes and only showing code right before time runs out |
| Ignoring constraints | Skipping stated requirements like concurrency or scale because the diagram looks cleaner without them | Skipping stated edge cases like empty input or duplicate entries because handling them takes extra time |
| Wrong depth for the round | Jumping straight to code instead of first agreeing on entities and responsibilities | Spending the first thirty minutes debating design patterns instead of writing code |

Notice the pattern: almost every mistake in one column is the same instinct applied in the wrong round. The fix is not learning more theory, it is learning to recognize which round you are in and switching modes deliberately.

---

## 10. Figuring out which round you are walking into

Job descriptions and interview process emails rarely spell this out plainly. It is worth just asking rather than guessing and preparing for the wrong thing.

1. Ask the recruiter directly whether you are expected to submit compiling code or just discuss a design verbally.
2. Ask whether the round is timed strictly or open ended with back and forth discussion built in.
3. Ask what tool you will use: a shared document, a whiteboard app, or an actual IDE with a run button.
4. Read the process email for verbs. Words like implement and submit usually signal machine coding. Words like design and discuss usually signal LLD.

If the recruiter cannot answer, treat it as a signal to prepare for both in miniature rather than betting everything on one format.

---

## 11. The bottom line

> Both rounds are trying to answer the same underlying question, can this person build maintainable software, they are just asking it in different formats and under different constraints.

An LLD round wants to see how you think before a single line of code is committed. A machine coding round wants to see whether that thinking survives contact with a compiler and a clock. Strong engineers train for both separately, because the overlap between them is real but it is not automatic.

Walk into each round knowing exactly which one it is, prepare the specific skill it demands, and you remove most of the surprise before you even sit down.

---

## 12. A quick self-check before you walk in

A few minutes before the round starts, or the night before, run through these questions so you switch into the right mode instead of defaulting to whichever one feels more comfortable.

1. Do I know whether I need to produce working code, or just a design and a conversation?
2. If code is expected, have I practiced typing a complete small program under a real timer this week?
3. If no code is expected, have I practiced explaining a design out loud without writing anything down?
4. Do I know the two or three design patterns most likely to fit whatever prompt shows up, and can I justify each one in a sentence?

If you can answer all four without hesitating, you are prepared for the format, not just the topic, and that is the distinction that actually matters in the room.

None of this replaces knowing the fundamentals. It just makes sure the fundamentals you already have get expressed in the way the specific round is actually measuring.
