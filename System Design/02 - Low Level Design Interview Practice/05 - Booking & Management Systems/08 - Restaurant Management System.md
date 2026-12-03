# Restaurant Management System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **High** · Companies: Swiggy, Zomato, DoorDash · Full Access

Source: https://algorithmxlr8.io/lld-problems/restaurant-management-system

## Content

## 1. Problem Statement

Design a **Restaurant Management System** that seats walk-in parties at the **best-fitting table** (the smallest available table whose capacity still fits the party, so a party of two is never seated at an empty table for eight), takes food orders against a menu, and tracks orders through a **single kitchen that processes them one at a time**, giving each order an estimated ready time based on how many orders are already queued ahead of it. Closing a table computes a bill from the items ordered plus tax.- **Actors:** Dining Party (requests a table, places an order), RestaurantService (the core orchestrator).
- **Scope:** a single restaurant floor with tables of varying capacity, a shared menu, one serial kitchen queue, and per-table billing.

The distinguishing mechanic is best-fit resource assignment by size (a bin-packing-style pick, not first-available or lowest-id) combined with a kitchen queue whose estimated ready time depends on the prep time of every order already ahead of it, not a fixed duration.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Table inventory:** define tables, each with a fixed seating capacity.
- **Seating:** a party requests a table for N guests; the system assigns the smallest available table that still fits N.
- **Ordering:** a seated party places an order made of one or more menu items.
- **Kitchen queue:** orders are prepared one at a time, in the order they were placed; each order is given an estimated ready time.
- **Billing:** closing a table computes a bill from all items ordered at that table plus tax, and frees the table.
- **Rejection:** if no available table fits the party size, the request is rejected with a clear reason.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/restaurant-management-system/1784902994045-891318698.png)

- **Scalability:** supporting many tables, orders, and menu items must not require touching existing assignment logic.
- **Extensibility:** a different assignment policy (e.g., preferring window tables) or a multi-station kitchen should plug in without rewriting the service.
- **Maintainability:** table assignment, notification, and table creation are isolated in their own classes.
- **Performance:** best-fit table assignment is O(tables), which stays small for a single restaurant floor.
- **Thread safety:** two parties requesting the last table that fits their size concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should a party ever be seated at a table larger than the best fit if no smaller one is free, or should that be a hard rejection?
- Is the kitchen a single serial queue, or should different stations (grill, salad, dessert) prepare items in parallel?
- Should estimated ready time be recalculated live as orders complete, or is a one-time estimate at placement time acceptable?
- Should splitting a bill among party members be supported, or is a single total per table sufficient?
- Are reservations (booked ahead of time) in scope, or is this walk-in seating only?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Seating is walk-in only; advance reservations are out of scope for this design.
- The kitchen is modeled as a single serial queue: orders are prepared strictly one after another, and within one order, items are assumed to cook in parallel so the order's own prep time is the maximum of its items' prep times, not their sum.
- **Estimated ready time is computed once, at placement time, and is not live-updated** as earlier orders actually complete; this is a reasonable estimate rather than a real-time guarantee.
- Bill splitting among party members is out of scope; each table receives a single combined bill.
- Tax is a flat 8 percent of the subtotal; no tip calculation is modeled.

---

## 6. Core Entities

The design centers on **five core entities**:

![](../images/restaurant-management-system/1784902995514-57336490.png)

- **Table:** a seating unit with a fixed capacity and a status (AVAILABLE, OCCUPIED).
- **MenuItem:** a purchasable dish with a price and a preparation time.
- **Order:** a set of menu items placed by a table, with an estimated ready time.
- **Kitchen Queue:** the FIFO sequence of orders not yet ready.
- **Bill:** the computed subtotal, tax, and total for a table's order(s).

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/restaurant-management-system/1784902996964-82928061.png)

- **Table to Order** is one-to-many over the table's lifetime.
- **Order to MenuItem** is many-to-many (an order has several items; an item can appear on many orders).
- **Order to Bill** is one-to-one, computed at table close.
- **Kitchen Queue** holds a FIFO reference to active orders.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/restaurant-management-system/1784903011498-233644119.png)

---

## 9. Design Patterns Used

Three patterns keep table assignment, notification, and table creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Table Assignment)

**Why needed:** how a table is chosen for a given party size is a policy decision (best-fit today, perhaps "prefer window seating" or "prefer round tables for large parties" tomorrow) that changes independently of the seating workflow.

![](../images/restaurant-management-system/1784902998398-69344645.png)

**Why it is the best fit:** a new assignment policy is a new strategy implementation, with zero changes to RestaurantService. **What it solves:** it isolates a frequently-revised seating policy from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** seating, rejections, order placement, and billing are all events a real restaurant system would want to react to (a host-stand display, a kitchen ticket printer, a receipt system).

![](../images/restaurant-management-system/1784902999884-848224624.png)

**Why it is the best fit:** RestaurantService does not need to know who is listening. **What it solves:** it decouples the core seating and ordering workflow from side effects.

### 9.3 Factory Pattern (Table Creation)

**Why needed:** table id generation should not be scattered across floor-plan setup code.

![](../images/restaurant-management-system/1784903001272-876308341.png)

**Why it is the best fit:** configuring the floor plan becomes a handful of factory calls. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Table:** attributes tableId, capacity, status; responsibility: track whether one seating unit is free.
- **TableFactory:** method createTables(capacity, count); responsibility: generate capacity-prefixed table ids.
- **MenuItem:** attributes name, price, prepTimeMinutes; responsibility: describe one purchasable dish.
- **Order:** attributes orderId, tableId, items, estimatedReadyMinutes, status; responsibility: capture one order end-to-end.
- **RestaurantService:** the orchestrator; responsibility: assign tables, place orders through the kitchen queue, compute bills, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/restaurant-management-system/1784903002834-939116333.png)

- **TableAssignmentStrategy:** assignTable(partySize, availableTables): returns the chosen table, or null if none fit.
- **RestaurantObserver:** onTableAssigned / onAssignmentRejected / onOrderPlaced / onBillGenerated: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **best-fit assignment among multiple qualifying tables**, a **rejection when no table fits**, and an **order joining a non-empty kitchen queue**.

### 12.1 Best-Fit Table Assignment

![](../images/restaurant-management-system/1784903013716-388761391.png)

### 12.2 Assignment Rejected (No Table Fits)

![](../images/restaurant-management-system/1784903015483-91151036.png)

### 12.3 Order Joins a Non-Empty Kitchen Queue

![](../images/restaurant-management-system/1784903016849-508221384.png)

---

## 13. Important Workflows

The **end-to-end happy path**, alongside its rejection branch, looks like this:

![](../images/restaurant-management-system/1784903004721-703744488.png)

- **Seating path:** request table → smallest fitting table free → assign, mark OCCUPIED.
- **Rejection path:** request table → no available table fits the party size → rejected.
- **Ordering path:** place order → compute own prep time (max of items) → add to the prep time of all orders already queued → estimated ready time returned.
- **Closing path:** close table → sum item prices plus tax → bill returned, table freed.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **assignTable(partySize):** finds and reserves the smallest fitting available table, or throws if none fit.
- **placeOrder(tableId, items):** queues the order behind any already-queued orders and returns it with an estimated ready time.
- **markOrderReady(orderId):** removes the order from the kitchen queue once its items are done.
- **closeTable(tableId):** computes the bill for all orders at that table and frees the table.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/restaurant-management-system/1784903007841-393161908.png)

- **NoTableAvailableException:** no available table has capacity for the requested party size.
- **InvalidOrderException:** an order with an empty item list, or a reference to an unknown table.
- **TableNotOccupiedException:** closeTable is called on a table that is not currently OCCUPIED.

---

## 16. Concurrency Considerations

The **critical race** is two parties requesting a table at the same moment when only one fitting table remains free.

![](../images/restaurant-management-system/1784903009583-696158932.png)

Synchronizing the best-fit-search-and-assign step across the whole table map ensures the check and the status update happen **atomically**, so only one party can ever claim a given table.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new assignment policy (prefer round tables, prefer a specific section) is a new TableAssignmentStrategy implementation.
- A new notification channel (kitchen display screen, host-stand pager) is a new RestaurantObserver implementation.
- Multiple kitchen stations preparing different item categories in parallel can replace the single serial queue without changing the public API.
- Reservations can be layered on top by pre-marking a table OCCUPIED-FOR-RESERVATION ahead of a scheduled time.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Table tracks seating state, TableAssignmentStrategy decides seating policy, RestaurantObserver reacts to events, each for one reason to change.
- **Open/Closed:** new assignment or notification behavior extends via new classes, not edits to RestaurantService.
- **Liskov Substitution:** any TableAssignmentStrategy or RestaurantObserver implementation can replace another without breaking the service.
- **Interface Segregation:** RestaurantObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** RestaurantService depends on the TableAssignmentStrategy and RestaurantObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A party size exactly equal to a table's capacity is a valid fit (capacity is treated as inclusive, not strict).
- Multiple tables share the exact same qualifying capacity: the lowest table id among them is chosen for a deterministic result.
- An order with an empty item list is rejected with InvalidOrderException rather than silently queued with zero prep time.
- Closing a table with no orders yet still produces a bill of zero.

---

## 20. Complexity Analysis

- **assignTable:** O(tables) to scan for the best-fit available table.
- **placeOrder:** O(items in the order) for its own prep time, plus O(queue length) to sum preceding orders' prep times.
- **Space:** O(tables + orders + queue length) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/restaurant-management-system/1784903018560-457360134.png)

- An index on Table(status, capacity) speeds up the "find the smallest fitting available table" query.
- A junction table OrderItem records the many-to-many relationship between orders and menu items, with a quantity per line.

---

## 22. Improvements & Follow-Up Questions

- Recompute estimated ready times live as orders actually complete, instead of a one-time estimate at placement.
- Support multiple parallel kitchen stations for different item categories.
- Add bill splitting among party members.
- In a distributed deployment, move table-status locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

Table, TableStatus, MenuItem and TableFactory:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        TableFactory factory = new TableFactory();
        List<Table> tables = new ArrayList<>();
        tables.addAll(factory.createTables(2, 2));
        tables.addAll(factory.createTables(4, 1));
        tables.get(0).setStatus(TableStatus.OCCUPIED);
        for (Table t : tables) {
            System.out.println(t.getTableId() + " seats " + t.getCapacity() + ", status " + t.getStatus() + ", available " + t.isAvailable());
        }
        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        System.out.println(burger.getName() + " costs " + burger.getPrice() + " and takes " + burger.getPrepTimeMinutes() + " minutes");
    }
}

// Lifecycle status of a single table.
enum TableStatus {
    AVAILABLE, // free to be assigned
    OCCUPIED   // currently seating a party
}

// A single seating unit on the restaurant floor.
class Table {
    private final String tableId; // unique id, e.g. T2-1
    private final int capacity;   // maximum party size it seats
    private TableStatus status;   // current lifecycle state

    public Table(String tableId, int capacity) {
        this.tableId = tableId;   // store id
        this.capacity = capacity;  // store capacity
        this.status = TableStatus.AVAILABLE; // new tables start free
    }

    public String getTableId() { return tableId; }     // id getter
    public int getCapacity() { return capacity; }        // capacity getter
    public TableStatus getStatus() { return status; }    // status getter
    public void setStatus(TableStatus status) { this.status = status; } // status setter
    public boolean isAvailable() { return status == TableStatus.AVAILABLE; } // convenience check
}

// A purchasable dish with a price and a kitchen preparation time.
class MenuItem {
    private final String name;         // dish name, doubles as its id
    private final double price;        // price charged per unit
    private final int prepTimeMinutes; // minutes to prepare one unit

    public MenuItem(String name, double price, int prepTimeMinutes) {
        this.name = name;                     // store name
        this.price = price;                    // store price
        this.prepTimeMinutes = prepTimeMinutes; // store prep time
    }

    public String getName() { return name; }                   // name getter
    public double getPrice() { return price; }                   // price getter
    public int getPrepTimeMinutes() { return prepTimeMinutes; }   // prep time getter
}

// Creates tables with capacity-prefixed ids.
class TableFactory {
    private final java.util.Map<Integer, Integer> counters = new java.util.HashMap<>(); // capacity -> count so far

    public java.util.List<Table> createTables(int capacity, int count) {
        java.util.List<Table> created = new java.util.ArrayList<>(); // result list
        for (int i = 0; i < count; i++) {                              // create 'count' tables
            int n = counters.getOrDefault(capacity, 0) + 1;              // next number for this capacity
            counters.put(capacity, n);                                    // remember it
            created.add(new Table("T" + capacity + "-" + n, capacity));    // e.g. T2-1
        }
        return created; // hand back the new tables
    }
}

```

**python**

```python
from enum import Enum

# Lifecycle status of a single table.
class TableStatus(Enum):
    AVAILABLE = "AVAILABLE"  # free to be assigned
    OCCUPIED = "OCCUPIED"    # currently seating a party

# A single seating unit on the restaurant floor.
class Table:
    def __init__(self, table_id, capacity):
        self.table_id = table_id  # unique id, e.g. T2-1
        self.capacity = capacity    # maximum party size it seats
        self.status = TableStatus.AVAILABLE  # new tables start free

    def is_available(self):
        return self.status == TableStatus.AVAILABLE  # convenience check

# A purchasable dish with a price and a kitchen preparation time.
class MenuItem:
    def __init__(self, name, price, prep_time_minutes):
        self.name = name                          # dish name, doubles as its id
        self.price = price                          # price charged per unit
        self.prep_time_minutes = prep_time_minutes  # minutes to prepare one unit

# Creates tables with capacity-prefixed ids.
class TableFactory:
    def __init__(self):
        self.counters = {}  # capacity -> count so far

    def create_tables(self, capacity, count):
        created = []                                     # result list
        for _ in range(count):                             # create 'count' tables
            n = self.counters.get(capacity, 0) + 1           # next number for this capacity
            self.counters[capacity] = n                       # remember it
            created.append(Table(f"T{capacity}-{n}", capacity))  # e.g. T2-1
        return created  # hand back the new tables


def main():
    factory = TableFactory()
    tables = []
    tables.extend(factory.create_tables(2, 2))
    tables.extend(factory.create_tables(4, 1))
    tables[0].status = TableStatus.OCCUPIED
    for t in tables:
        print(f"{t.table_id} seats {t.capacity}, status {t.status.value}, available {str(t.is_available()).lower()}")
    burger = MenuItem("Burger", 12.0, 10)
    print(f"{burger.name} costs {burger.price} and takes {burger.prep_time_minutes} minutes")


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
#include <algorithm>
#include <stdexcept>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double v) {
    char buf[64];
    for (int p = 1; p <= 17; p++) {
        snprintf(buf, sizeof(buf), "%.*g", p, v);
        if (strtod(buf, nullptr) == v) break;
    }
    string s = buf;
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

#include <string>
#include <vector>
#include <map>
using namespace std;

// Lifecycle status of a single table.
enum class TableStatus { AVAILABLE, OCCUPIED };

// A single seating unit on the restaurant floor.
class Table {
public:
    string tableId;      // unique id, e.g. T2-1
    int capacity;          // maximum party size it seats
    TableStatus status;    // current lifecycle state

    Table() {}
    Table(string id, int cap) : tableId(id), capacity(cap), status(TableStatus::AVAILABLE) {}
    // constructor stores id and capacity, starts the table as AVAILABLE

    bool isAvailable() const { return status == TableStatus::AVAILABLE; } // convenience check
};

// A purchasable dish with a price and a kitchen preparation time.
class MenuItem {
public:
    string name;             // dish name, doubles as its id
    double price;              // price charged per unit
    int prepTimeMinutes;        // minutes to prepare one unit

    MenuItem() {}
    MenuItem(string n, double p, int prep) : name(n), price(p), prepTimeMinutes(prep) {}
    // constructor stores name, price, and prep time
};

// Creates tables with capacity-prefixed ids.
class TableFactory {
    map<int, int> counters; // capacity -> count so far

public:
    vector<Table> createTables(int capacity, int count) {
        vector<Table> created;              // result list
        for (int i = 0; i < count; i++) {     // create 'count' tables
            int n = counters[capacity] + 1;     // next number for this capacity
            counters[capacity] = n;              // remember it
            created.push_back(Table("T" + to_string(capacity) + "-" + to_string(n), capacity)); // e.g. T2-1
        }
        return created; // hand back the new tables
    }
};

int main() {
    TableFactory factory;
    vector<Table> tables;
    for (auto& t : factory.createTables(2, 2)) tables.push_back(t);
    for (auto& t : factory.createTables(4, 1)) tables.push_back(t);
    tables[0].status = TableStatus::OCCUPIED;
    for (auto& t : tables) {
        cout << t.tableId << " seats " << t.capacity << ", status " << (t.status == TableStatus::AVAILABLE ? "AVAILABLE" : "OCCUPIED") << ", available " << (t.isAvailable() ? "true" : "false") << endl;
    }
    MenuItem burger("Burger", 12.0, 10);
    cout << burger.name << " costs " << formatDouble(burger.price) << " and takes " << burger.prepTimeMinutes << " minutes" << endl;
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type TableStatus int

const (
	Available TableStatus = iota
	Occupied
)

func (s TableStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "OCCUPIED"
}

type Table struct {
	tableID  string
	capacity int
	status   TableStatus
}

func NewTable(tableID string, capacity int) *Table {
	return &Table{tableID: tableID, capacity: capacity, status: Available}
}

func (t *Table) GetTableID() string           { return t.tableID }
func (t *Table) GetCapacity() int             { return t.capacity }
func (t *Table) GetStatus() TableStatus       { return t.status }
func (t *Table) SetStatus(status TableStatus) { t.status = status }
func (t *Table) IsAvailable() bool            { return t.status == Available }

type MenuItem struct {
	name            string
	price           float64
	prepTimeMinutes int
}

func NewMenuItem(name string, price float64, prepTimeMinutes int) *MenuItem {
	return &MenuItem{name: name, price: price, prepTimeMinutes: prepTimeMinutes}
}

func (m *MenuItem) GetName() string         { return m.name }
func (m *MenuItem) GetPrice() float64       { return m.price }
func (m *MenuItem) GetPrepTimeMinutes() int { return m.prepTimeMinutes }

type TableFactory struct {
	counters map[int]int
}

func NewTableFactory() *TableFactory {
	return &TableFactory{counters: make(map[int]int)}
}

func (f *TableFactory) CreateTables(capacity int, count int) []*Table {
	created := []*Table{}
	for i := 0; i < count; i++ {
		n := f.counters[capacity] + 1
		f.counters[capacity] = n
		created = append(created, NewTable(fmt.Sprintf("T%d-%d", capacity, n), capacity))
	}
	return created
}

func main() {
	factory := NewTableFactory()
	tables := []*Table{}
	tables = append(tables, factory.CreateTables(2, 2)...)
	tables = append(tables, factory.CreateTables(4, 1)...)
	tables[0].SetStatus(Occupied)
	for _, t := range tables {
		fmt.Printf("%s seats %d, status %s, available %t\n", t.GetTableID(), t.GetCapacity(), t.GetStatus(), t.IsAvailable())
	}
	burger := NewMenuItem("Burger", 12.0, 10)
	fmt.Printf("%s costs %s and takes %d minutes\n", burger.GetName(), formatDouble(burger.GetPrice()), burger.GetPrepTimeMinutes())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

class Program
{
    public static string FormatDouble(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf(".") < 0 && s.IndexOf("E") < 0) s += ".0";
        return s;
    }

    static void Main(string[] args)
    {
        TableFactory factory = new TableFactory();
        List<Table> tables = new List<Table>();
        tables.AddRange(factory.CreateTables(2, 2));
        tables.AddRange(factory.CreateTables(4, 1));
        tables[0].SetStatus(TableStatus.OCCUPIED);
        foreach (Table t in tables)
        {
            Console.WriteLine(t.GetTableId() + " seats " + t.GetCapacity() + ", status " + t.GetStatus() + ", available " + (t.IsAvailable() ? "true" : "false"));
        }
        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        Console.WriteLine(burger.GetName() + " costs " + FormatDouble(burger.GetPrice()) + " and takes " + burger.GetPrepTimeMinutes() + " minutes");
    }
}

enum TableStatus
{
    AVAILABLE,
    OCCUPIED
}

class Table
{
    private readonly string tableId;
    private readonly int capacity;
    private TableStatus status;

    public Table(string tableId, int capacity)
    {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public string GetTableId() { return tableId; }
    public int GetCapacity() { return capacity; }
    public TableStatus GetStatus() { return status; }
    public void SetStatus(TableStatus status) { this.status = status; }
    public bool IsAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem
{
    private readonly string name;
    private readonly double price;
    private readonly int prepTimeMinutes;

    public MenuItem(string name, double price, int prepTimeMinutes)
    {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }
    public int GetPrepTimeMinutes() { return prepTimeMinutes; }
}

class TableFactory
{
    private readonly Dictionary<int, int> counters = new Dictionary<int, int>();

    public List<Table> CreateTables(int capacity, int count)
    {
        List<Table> created = new List<Table>();
        for (int i = 0; i < count; i++)
        {
            int current;
            counters.TryGetValue(capacity, out current);
            int n = current + 1;
            counters[capacity] = n;
            created.Add(new Table("T" + capacity + "-" + n, capacity));
        }
        return created;
    }
}

```

TableAssignmentStrategy, BestFitTableAssignmentStrategy, Order and Bill:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<Table> available = Arrays.asList(new Table("T2-1", 2), new Table("T4-1", 4), new Table("T6-1", 6));
        TableAssignmentStrategy strategy = new BestFitTableAssignmentStrategy();
        Table chosen = strategy.assignTable(3, available);
        System.out.println("Party of 3 gets " + chosen.getTableId());
        Table none = strategy.assignTable(7, available);
        System.out.println("Party of 7 gets " + (none == null ? "no table" : none.getTableId()));

        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        MenuItem fries = new MenuItem("Fries", 5.0, 5);
        Order order = new Order("ORD-1", "T4-1", Arrays.asList(burger, fries));
        System.out.println("Order " + order.getOrderId() + " prep time " + order.ownPrepTimeMinutes() + " minutes, subtotal " + order.subtotal());
        Bill bill = new Bill(order.subtotal(), order.subtotal() * 0.08);
        System.out.println("Bill: subtotal " + bill.getSubtotal() + ", tax " + bill.getTax() + ", total " + bill.getTotal());
    }
}

// Strategy interface: how a table is chosen for a party size.
interface TableAssignmentStrategy {
    // Returns the chosen table, or null if none of the available tables fit.
    Table assignTable(int partySize, java.util.Collection<Table> availableTables);
}

// Picks the smallest-capacity available table that still fits the party.
class BestFitTableAssignmentStrategy implements TableAssignmentStrategy {
    @Override
    public Table assignTable(int partySize, java.util.Collection<Table> availableTables) {
        Table best = null;                                    // smallest qualifying table found so far
        for (Table t : availableTables) {                       // scan all available tables
            if (t.getCapacity() >= partySize) {                    // this table fits the party
                if (best == null || t.getCapacity() < best.getCapacity()) { // smaller than current best
                    best = t;                                          // remember it
                }
            }
        }
        return best; // the best-fit table, or null if none fit
    }
}

// A set of menu items ordered by a table, tracked through the kitchen.
class Order {
    private final String orderId;                                       // unique id
    private final String tableId;                                       // which table placed it
    private final java.util.List<MenuItem> items;                        // items ordered
    private int estimatedReadyMinutes;                                    // estimate computed at placement time
    private String status;                                                // QUEUED, READY

    public Order(String orderId, String tableId, java.util.List<MenuItem> items) {
        this.orderId = orderId;   // store id
        this.tableId = tableId;    // store table
        this.items = items;        // store items
        this.status = "QUEUED";     // starts queued
    }

    public String getOrderId() { return orderId; }                      // id getter
    public String getTableId() { return tableId; }                       // table getter
    public java.util.List<MenuItem> getItems() { return items; }         // items getter
    public int getEstimatedReadyMinutes() { return estimatedReadyMinutes; } // estimate getter
    public void setEstimatedReadyMinutes(int minutes) { this.estimatedReadyMinutes = minutes; } // estimate setter
    public String getStatus() { return status; }                          // status getter
    public void setStatus(String status) { this.status = status; }         // status setter

    // The order's own prep time: items cook in parallel, so it's the slowest single item.
    public int ownPrepTimeMinutes() {
        int max = 0;                                     // running maximum
        for (MenuItem item : items) {                      // scan all items
            max = Math.max(max, item.getPrepTimeMinutes()); // track the slowest one
        }
        return max; // this order's own prep time
    }

    public double subtotal() {
        double total = 0.0;                    // running total
        for (MenuItem item : items) {             // scan all items
            total += item.getPrice();               // add each item's price
        }
        return total; // sum of item prices
    }
}

// The final computed charge for a table's order(s).
class Bill {
    private final double subtotal; // sum of item prices
    private final double tax;      // flat percentage of subtotal

    public Bill(double subtotal, double tax) {
        this.subtotal = subtotal; // store subtotal
        this.tax = tax;             // store tax
    }

    public double getSubtotal() { return subtotal; } // subtotal getter
    public double getTax() { return tax; }             // tax getter
    public double getTotal() { return subtotal + tax; } // subtotal plus tax
}

enum TableStatus { AVAILABLE, OCCUPIED }

class Table {
    private final String tableId;
    private final int capacity;
    private TableStatus status;

    public Table(String tableId, int capacity) {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public String getTableId() { return tableId; }
    public int getCapacity() { return capacity; }
    public TableStatus getStatus() { return status; }
    public void setStatus(TableStatus status) { this.status = status; }
    public boolean isAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem {
    private final String name;
    private final double price;
    private final int prepTimeMinutes;

    public MenuItem(String name, double price, int prepTimeMinutes) {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public String getName() { return name; }
    public double getPrice() { return price; }
    public int getPrepTimeMinutes() { return prepTimeMinutes; }
}

```

**python**

```python
class TableStatus:
    AVAILABLE = "AVAILABLE"
    OCCUPIED = "OCCUPIED"

class Table:
    def __init__(self, table_id, capacity):
        self.table_id = table_id
        self.capacity = capacity
        self.status = TableStatus.AVAILABLE

    def is_available(self):
        return self.status == TableStatus.AVAILABLE

class MenuItem:
    def __init__(self, name, price, prep_time_minutes):
        self.name = name
        self.price = price
        self.prep_time_minutes = prep_time_minutes

# Strategy interface: how a table is chosen for a party size.
class TableAssignmentStrategy:
    def assign_table(self, party_size, available_tables):
        raise NotImplementedError  # returns the chosen table, or None if none fit

# Picks the smallest-capacity available table that still fits the party.
class BestFitTableAssignmentStrategy(TableAssignmentStrategy):
    def assign_table(self, party_size, available_tables):
        best = None                                       # smallest qualifying table found so far
        for t in available_tables:                          # scan all available tables
            if t.capacity >= party_size:                       # this table fits the party
                if best is None or t.capacity < best.capacity:   # smaller than current best
                    best = t                                       # remember it
        return best  # the best-fit table, or None if none fit

# A set of menu items ordered by a table, tracked through the kitchen.
class Order:
    def __init__(self, order_id, table_id, items):
        self.order_id = order_id  # unique id
        self.table_id = table_id    # which table placed it
        self.items = items          # items ordered
        self.estimated_ready_minutes = 0  # estimate computed at placement time
        self.status = "QUEUED"       # starts queued

    def own_prep_time_minutes(self):
        return max((item.prep_time_minutes for item in self.items), default=0)  # slowest item, items cook in parallel

    def subtotal(self):
        return sum(item.price for item in self.items)  # sum of item prices

# The final computed charge for a table's order(s).
class Bill:
    def __init__(self, subtotal, tax):
        self.subtotal = subtotal  # sum of item prices
        self.tax = tax              # flat percentage of subtotal

    def get_total(self):
        return self.subtotal + self.tax  # subtotal plus tax


def main():
    available = [Table("T2-1", 2), Table("T4-1", 4), Table("T6-1", 6)]
    strategy = BestFitTableAssignmentStrategy()
    chosen = strategy.assign_table(3, available)
    print(f"Party of 3 gets {chosen.table_id}")
    none = strategy.assign_table(7, available)
    print(f"Party of 7 gets {'no table' if none is None else none.table_id}")

    burger = MenuItem("Burger", 12.0, 10)
    fries = MenuItem("Fries", 5.0, 5)
    order = Order("ORD-1", "T4-1", [burger, fries])
    print(f"Order {order.order_id} prep time {order.own_prep_time_minutes()} minutes, subtotal {order.subtotal()}")
    bill = Bill(order.subtotal(), order.subtotal() * 0.08)
    print(f"Bill: subtotal {bill.subtotal}, tax {bill.tax}, total {bill.get_total()}")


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
#include <algorithm>
#include <stdexcept>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double v) {
    char buf[64];
    for (int p = 1; p <= 17; p++) {
        snprintf(buf, sizeof(buf), "%.*g", p, v);
        if (strtod(buf, nullptr) == v) break;
    }
    string s = buf;
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

enum class TableStatus { AVAILABLE, OCCUPIED };

class Table {
public:
    string tableId;
    int capacity;
    TableStatus status;

    Table() {}
    Table(string id, int cap) : tableId(id), capacity(cap), status(TableStatus::AVAILABLE) {}

    bool isAvailable() const { return status == TableStatus::AVAILABLE; }
};

class MenuItem {
public:
    string name;
    double price;
    int prepTimeMinutes;

    MenuItem() {}
    MenuItem(string n, double p, int prep) : name(n), price(p), prepTimeMinutes(prep) {}
};

#include <string>
#include <vector>
#include <algorithm>
using namespace std;

// Strategy interface: how a table is chosen for a party size.
class TableAssignmentStrategy {
public:
    // Returns a pointer to the chosen table, or nullptr if none of the available tables fit.
    virtual Table* assignTable(int partySize, vector<Table*>& availableTables) = 0;
    virtual ~TableAssignmentStrategy() {}
};

// Picks the smallest-capacity available table that still fits the party.
class BestFitTableAssignmentStrategy : public TableAssignmentStrategy {
public:
    Table* assignTable(int partySize, vector<Table*>& availableTables) override {
        Table* best = nullptr;                                // smallest qualifying table found so far
        for (Table* t : availableTables) {                      // scan all available tables
            if (t->capacity >= partySize) {                        // this table fits the party
                if (best == nullptr || t->capacity < best->capacity) { // smaller than current best
                    best = t;                                           // remember it
                }
            }
        }
        return best; // the best-fit table, or nullptr if none fit
    }
};

// A set of menu items ordered by a table, tracked through the kitchen.
class Order {
public:
    string orderId;              // unique id
    string tableId;                // which table placed it
    vector<MenuItem> items;         // items ordered
    int estimatedReadyMinutes;       // estimate computed at placement time
    string status;                   // QUEUED, READY

    Order() : estimatedReadyMinutes(0) {}
    Order(string id, string tId, vector<MenuItem> its)
        : orderId(id), tableId(tId), items(its), estimatedReadyMinutes(0), status("QUEUED") {}
    // constructor stores id, table, and items; starts as QUEUED

    int ownPrepTimeMinutes() const {
        int maxPrep = 0;                            // running maximum
        for (auto& item : items) {                    // scan all items
            maxPrep = max(maxPrep, item.prepTimeMinutes); // track the slowest one
        }
        return maxPrep; // this order's own prep time
    }

    double subtotal() const {
        double total = 0.0;               // running total
        for (auto& item : items) {          // scan all items
            total += item.price;              // add each item's price
        }
        return total; // sum of item prices
    }
};

// The final computed charge for a table's order(s).
class Bill {
public:
    double subtotal; // sum of item prices
    double tax;        // flat percentage of subtotal

    Bill() : subtotal(0.0), tax(0.0) {}
    Bill(double sub, double t) : subtotal(sub), tax(t) {}
    // constructor stores subtotal and tax

    double getTotal() const { return subtotal + tax; } // subtotal plus tax
};

int main() {
    Table t2("T2-1", 2);
    Table t4("T4-1", 4);
    Table t6("T6-1", 6);
    vector<Table*> available = {&t2, &t4, &t6};
    BestFitTableAssignmentStrategy bestFit;
    TableAssignmentStrategy& strategy = bestFit;
    Table* chosen = strategy.assignTable(3, available);
    cout << "Party of 3 gets " << chosen->tableId << endl;
    Table* none = strategy.assignTable(7, available);
    cout << "Party of 7 gets " << (none == nullptr ? string("no table") : none->tableId) << endl;

    MenuItem burger("Burger", 12.0, 10);
    MenuItem fries("Fries", 5.0, 5);
    Order order("ORD-1", "T4-1", {burger, fries});
    cout << "Order " << order.orderId << " prep time " << order.ownPrepTimeMinutes() << " minutes, subtotal " << formatDouble(order.subtotal()) << endl;
    Bill bill(order.subtotal(), order.subtotal() * 0.08);
    cout << "Bill: subtotal " << formatDouble(bill.subtotal) << ", tax " << formatDouble(bill.tax) << ", total " << formatDouble(bill.getTotal()) << endl;
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type TableStatus int

const (
	Available TableStatus = iota
	Occupied
)

func (s TableStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "OCCUPIED"
}

type Table struct {
	tableID  string
	capacity int
	status   TableStatus
}

func NewTable(tableID string, capacity int) *Table {
	return &Table{tableID: tableID, capacity: capacity, status: Available}
}

func (t *Table) GetTableID() string           { return t.tableID }
func (t *Table) GetCapacity() int             { return t.capacity }
func (t *Table) GetStatus() TableStatus       { return t.status }
func (t *Table) SetStatus(status TableStatus) { t.status = status }
func (t *Table) IsAvailable() bool            { return t.status == Available }

type MenuItem struct {
	name            string
	price           float64
	prepTimeMinutes int
}

func NewMenuItem(name string, price float64, prepTimeMinutes int) *MenuItem {
	return &MenuItem{name: name, price: price, prepTimeMinutes: prepTimeMinutes}
}

func (m *MenuItem) GetName() string         { return m.name }
func (m *MenuItem) GetPrice() float64       { return m.price }
func (m *MenuItem) GetPrepTimeMinutes() int { return m.prepTimeMinutes }

type TableAssignmentStrategy interface {
	AssignTable(partySize int, availableTables []*Table) *Table
}

type BestFitTableAssignmentStrategy struct{}

func (s *BestFitTableAssignmentStrategy) AssignTable(partySize int, availableTables []*Table) *Table {
	var best *Table
	for _, t := range availableTables {
		if t.GetCapacity() >= partySize {
			if best == nil || t.GetCapacity() < best.GetCapacity() {
				best = t
			}
		}
	}
	return best
}

type Order struct {
	orderID               string
	tableID               string
	items                 []*MenuItem
	estimatedReadyMinutes int
	status                string
}

func NewOrder(orderID string, tableID string, items []*MenuItem) *Order {
	return &Order{orderID: orderID, tableID: tableID, items: items, status: "QUEUED"}
}

func (o *Order) GetOrderID() string                   { return o.orderID }
func (o *Order) GetTableID() string                   { return o.tableID }
func (o *Order) GetItems() []*MenuItem                { return o.items }
func (o *Order) GetEstimatedReadyMinutes() int        { return o.estimatedReadyMinutes }
func (o *Order) SetEstimatedReadyMinutes(minutes int) { o.estimatedReadyMinutes = minutes }
func (o *Order) GetStatus() string                    { return o.status }
func (o *Order) SetStatus(status string)              { o.status = status }

func (o *Order) OwnPrepTimeMinutes() int {
	maxPrep := 0
	for _, item := range o.items {
		if item.GetPrepTimeMinutes() > maxPrep {
			maxPrep = item.GetPrepTimeMinutes()
		}
	}
	return maxPrep
}

func (o *Order) Subtotal() float64 {
	total := 0.0
	for _, item := range o.items {
		total += item.GetPrice()
	}
	return total
}

type Bill struct {
	subtotal float64
	tax      float64
}

func NewBill(subtotal float64, tax float64) *Bill {
	return &Bill{subtotal: subtotal, tax: tax}
}

func (b *Bill) GetSubtotal() float64 { return b.subtotal }
func (b *Bill) GetTax() float64      { return b.tax }
func (b *Bill) GetTotal() float64    { return b.subtotal + b.tax }

func main() {
	available := []*Table{NewTable("T2-1", 2), NewTable("T4-1", 4), NewTable("T6-1", 6)}
	var strategy TableAssignmentStrategy = &BestFitTableAssignmentStrategy{}
	chosen := strategy.AssignTable(3, available)
	fmt.Println("Party of 3 gets " + chosen.GetTableID())
	none := strategy.AssignTable(7, available)
	if none == nil {
		fmt.Println("Party of 7 gets no table")
	} else {
		fmt.Println("Party of 7 gets " + none.GetTableID())
	}

	burger := NewMenuItem("Burger", 12.0, 10)
	fries := NewMenuItem("Fries", 5.0, 5)
	order := NewOrder("ORD-1", "T4-1", []*MenuItem{burger, fries})
	fmt.Printf("Order %s prep time %d minutes, subtotal %s\n", order.GetOrderID(), order.OwnPrepTimeMinutes(), formatDouble(order.Subtotal()))
	bill := NewBill(order.Subtotal(), order.Subtotal()*0.08)
	fmt.Printf("Bill: subtotal %s, tax %s, total %s\n", formatDouble(bill.GetSubtotal()), formatDouble(bill.GetTax()), formatDouble(bill.GetTotal()))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

class Program
{
    public static string FormatDouble(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf(".") < 0 && s.IndexOf("E") < 0) s += ".0";
        return s;
    }

    static void Main(string[] args)
    {
        List<Table> available = new List<Table> { new Table("T2-1", 2), new Table("T4-1", 4), new Table("T6-1", 6) };
        TableAssignmentStrategy strategy = new BestFitTableAssignmentStrategy();
        Table chosen = strategy.AssignTable(3, available);
        Console.WriteLine("Party of 3 gets " + chosen.GetTableId());
        Table none = strategy.AssignTable(7, available);
        Console.WriteLine("Party of 7 gets " + (none == null ? "no table" : none.GetTableId()));

        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        MenuItem fries = new MenuItem("Fries", 5.0, 5);
        Order order = new Order("ORD-1", "T4-1", new List<MenuItem> { burger, fries });
        Console.WriteLine("Order " + order.GetOrderId() + " prep time " + order.OwnPrepTimeMinutes() + " minutes, subtotal " + FormatDouble(order.Subtotal()));
        Bill bill = new Bill(order.Subtotal(), order.Subtotal() * 0.08);
        Console.WriteLine("Bill: subtotal " + FormatDouble(bill.GetSubtotal()) + ", tax " + FormatDouble(bill.GetTax()) + ", total " + FormatDouble(bill.GetTotal()));
    }
}

enum TableStatus
{
    AVAILABLE,
    OCCUPIED
}

class Table
{
    private readonly string tableId;
    private readonly int capacity;
    private TableStatus status;

    public Table(string tableId, int capacity)
    {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public string GetTableId() { return tableId; }
    public int GetCapacity() { return capacity; }
    public TableStatus GetStatus() { return status; }
    public void SetStatus(TableStatus status) { this.status = status; }
    public bool IsAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem
{
    private readonly string name;
    private readonly double price;
    private readonly int prepTimeMinutes;

    public MenuItem(string name, double price, int prepTimeMinutes)
    {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }
    public int GetPrepTimeMinutes() { return prepTimeMinutes; }
}

interface TableAssignmentStrategy
{
    Table AssignTable(int partySize, ICollection<Table> availableTables);
}

class BestFitTableAssignmentStrategy : TableAssignmentStrategy
{
    public Table AssignTable(int partySize, ICollection<Table> availableTables)
    {
        Table best = null;
        foreach (Table t in availableTables)
        {
            if (t.GetCapacity() >= partySize)
            {
                if (best == null || t.GetCapacity() < best.GetCapacity())
                {
                    best = t;
                }
            }
        }
        return best;
    }
}

class Order
{
    private readonly string orderId;
    private readonly string tableId;
    private readonly List<MenuItem> items;
    private int estimatedReadyMinutes;
    private string status;

    public Order(string orderId, string tableId, List<MenuItem> items)
    {
        this.orderId = orderId;
        this.tableId = tableId;
        this.items = items;
        this.status = "QUEUED";
    }

    public string GetOrderId() { return orderId; }
    public string GetTableId() { return tableId; }
    public List<MenuItem> GetItems() { return items; }
    public int GetEstimatedReadyMinutes() { return estimatedReadyMinutes; }
    public void SetEstimatedReadyMinutes(int minutes) { this.estimatedReadyMinutes = minutes; }
    public string GetStatus() { return status; }
    public void SetStatus(string status) { this.status = status; }

    public int OwnPrepTimeMinutes()
    {
        int max = 0;
        foreach (MenuItem item in items)
        {
            max = Math.Max(max, item.GetPrepTimeMinutes());
        }
        return max;
    }

    public double Subtotal()
    {
        double total = 0.0;
        foreach (MenuItem item in items)
        {
            total += item.GetPrice();
        }
        return total;
    }
}

class Bill
{
    private readonly double subtotal;
    private readonly double tax;

    public Bill(double subtotal, double tax)
    {
        this.subtotal = subtotal;
        this.tax = tax;
    }

    public double GetSubtotal() { return subtotal; }
    public double GetTax() { return tax; }
    public double GetTotal() { return subtotal + tax; }
}

```

RestaurantObserver, ConsoleRestaurantObserver and RestaurantService:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RestaurantService service = new RestaurantService(new BestFitTableAssignmentStrategy());
        service.addObserver(new ConsoleRestaurantObserver());
        service.addTable(new Table("T2-1", 2));
        service.addTable(new Table("T4-1", 4));

        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        MenuItem fries = new MenuItem("Fries", 5.0, 5);
        MenuItem steak = new MenuItem("Steak", 25.0, 20);

        Table couple = service.assignTable(2);
        Table family = service.assignTable(4);

        Order first = service.placeOrder(couple.getTableId(), Arrays.asList(burger, fries));
        service.placeOrder(family.getTableId(), Arrays.asList(steak));
        service.markOrderReady(first.getOrderId());
        System.out.println("Kitchen finished " + first.getOrderId());
        service.placeOrder(couple.getTableId(), Arrays.asList(fries));

        try {
            service.placeOrder(couple.getTableId(), new ArrayList<MenuItem>());
        } catch (InvalidOrderException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.closeTable(couple.getTableId());
        try {
            service.closeTable(couple.getTableId());
        } catch (TableNotOccupiedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        service.assignTable(2);
    }
}

// Observer interface: reacts to restaurant lifecycle events.
interface RestaurantObserver {
    void onTableAssigned(Table table, int partySize);         // table seated
    void onAssignmentRejected(int partySize, String reason);   // no fitting table
    void onOrderPlaced(Order order);                            // order queued
    void onBillGenerated(String tableId, Bill bill);            // table closed
}

// Simple observer that prints events to the console.
class ConsoleRestaurantObserver implements RestaurantObserver {
    @Override
    public void onTableAssigned(Table table, int partySize) {
        System.out.println("Table " + table.getTableId() + " assigned for party of " + partySize);
    }

    @Override
    public void onAssignmentRejected(int partySize, String reason) {
        System.out.println("Assignment rejected for party of " + partySize + ": " + reason);
    }

    @Override
    public void onOrderPlaced(Order order) {
        System.out.println("Order " + order.getOrderId() + " placed for " + order.getTableId() + ", estimated ready in " + order.getEstimatedReadyMinutes() + " minutes");
    }

    @Override
    public void onBillGenerated(String tableId, Bill bill) {
        System.out.println("Bill for " + tableId + ": subtotal " + bill.getSubtotal() + ", tax " + bill.getTax() + ", total " + bill.getTotal());
    }
}

// Custom exceptions for the realistic failure modes.
class NoTableAvailableException extends RuntimeException {
    public NoTableAvailableException(String msg) { super(msg); }
}
class InvalidOrderException extends RuntimeException {
    public InvalidOrderException(String msg) { super(msg); }
}
class TableNotOccupiedException extends RuntimeException {
    public TableNotOccupiedException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class RestaurantService {
    private final java.util.Map<String, Table> tables = new java.util.HashMap<>();       // tableId -> Table
    private final java.util.Map<String, Order> orders = new java.util.HashMap<>();       // orderId -> Order
    private final java.util.Map<String, java.util.List<Order>> tableOrders = new java.util.HashMap<>(); // tableId -> all its orders, for billing
    private final java.util.List<Order> kitchenQueue = new java.util.ArrayList<>();        // FIFO of orders not yet ready
    private final TableAssignmentStrategy assignmentStrategy;   // pluggable seating policy
    private final java.util.List<RestaurantObserver> observers = new java.util.ArrayList<>(); // listeners
    private int orderCounter = 0; // simple id generator

    public RestaurantService(TableAssignmentStrategy assignmentStrategy) {
        this.assignmentStrategy = assignmentStrategy; // store chosen policy
    }

    public void addTable(Table table) { tables.put(table.getTableId(), table); tableOrders.put(table.getTableId(), new java.util.ArrayList<>()); } // register a table
    public void addObserver(RestaurantObserver observer) { observers.add(observer); } // register a listener

    // Assigns the smallest fitting available table to a party, or throws.
    public synchronized Table assignTable(int partySize) {
        java.util.List<Table> available = new java.util.ArrayList<>(); // currently free tables
        for (Table t : tables.values()) {                                // scan all tables
            if (t.isAvailable()) available.add(t);                         // collect the free ones
        }
        Table chosen = assignmentStrategy.assignTable(partySize, available); // ask the strategy
        if (chosen == null) {                                              // nothing fits
            for (RestaurantObserver obs : observers) obs.onAssignmentRejected(partySize, "No table available"); // notify
            throw new NoTableAvailableException("No table available for party size " + partySize);
        }
        chosen.setStatus(TableStatus.OCCUPIED);                             // claim the table
        for (RestaurantObserver obs : observers) obs.onTableAssigned(chosen, partySize); // notify
        return chosen; // hand back to caller
    }

    // Places an order, queues it behind existing orders, and estimates a ready time.
    public synchronized Order placeOrder(String tableId, java.util.List<MenuItem> items) {
        if (items == null || items.isEmpty()) throw new InvalidOrderException("Order must contain at least one item");
        if (!tables.containsKey(tableId)) throw new InvalidOrderException("Unknown table: " + tableId);
        orderCounter++;                                                     // bump id counter
        String orderId = "ORD-" + orderCounter;                             // build id
        Order order = new Order(orderId, tableId, items);                   // build order
        int aheadMinutes = 0;                                                 // total prep time of orders already queued
        for (Order queued : kitchenQueue) aheadMinutes += queued.ownPrepTimeMinutes(); // sum preceding orders
        order.setEstimatedReadyMinutes(aheadMinutes + order.ownPrepTimeMinutes()); // this order waits behind all of them
        kitchenQueue.add(order);                                             // enqueue FIFO
        orders.put(orderId, order);                                          // store it
        tableOrders.get(tableId).add(order);                                 // track for billing
        for (RestaurantObserver obs : observers) obs.onOrderPlaced(order);  // notify
        return order; // hand back to caller
    }

    // Removes a finished order from the kitchen queue.
    public synchronized void markOrderReady(String orderId) {
        Order order = orders.get(orderId);                                 // look up order
        order.setStatus("READY");                                            // mark ready
        kitchenQueue.remove(order);                                           // leave the queue
    }

    // Computes the bill for all orders placed at a table, then frees the table.
    public synchronized Bill closeTable(String tableId) {
        Table table = tables.get(tableId);                                  // look up table
        if (table == null || table.getStatus() != TableStatus.OCCUPIED) {
            throw new TableNotOccupiedException("Table " + tableId + " is not currently occupied");
        }
        double subtotal = 0.0;                                                // running subtotal
        for (Order order : tableOrders.get(tableId)) subtotal += order.subtotal(); // sum all orders at this table
        double tax = subtotal * 0.08;                                          // flat 8 percent tax
        Bill bill = new Bill(subtotal, tax);                                    // build bill
        table.setStatus(TableStatus.AVAILABLE);                                 // free the table
        for (RestaurantObserver obs : observers) obs.onBillGenerated(tableId, bill); // notify
        return bill; // hand back to caller
    }
}

enum TableStatus { AVAILABLE, OCCUPIED }

class Table {
    private final String tableId;
    private final int capacity;
    private TableStatus status;

    public Table(String tableId, int capacity) {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public String getTableId() { return tableId; }
    public int getCapacity() { return capacity; }
    public TableStatus getStatus() { return status; }
    public void setStatus(TableStatus status) { this.status = status; }
    public boolean isAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem {
    private final String name;
    private final double price;
    private final int prepTimeMinutes;

    public MenuItem(String name, double price, int prepTimeMinutes) {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public String getName() { return name; }
    public double getPrice() { return price; }
    public int getPrepTimeMinutes() { return prepTimeMinutes; }
}

class TableFactory {
    private final Map<Integer, Integer> counters = new HashMap<>();

    public List<Table> createTables(int capacity, int count) {
        List<Table> created = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            int n = counters.getOrDefault(capacity, 0) + 1;
            counters.put(capacity, n);
            created.add(new Table("T" + capacity + "-" + n, capacity));
        }
        return created;
    }
}

interface TableAssignmentStrategy {
    Table assignTable(int partySize, Collection<Table> availableTables);
}

class BestFitTableAssignmentStrategy implements TableAssignmentStrategy {
    @Override
    public Table assignTable(int partySize, Collection<Table> availableTables) {
        Table best = null;
        for (Table t : availableTables) {
            if (t.getCapacity() >= partySize) {
                if (best == null || t.getCapacity() < best.getCapacity()) {
                    best = t;
                }
            }
        }
        return best;
    }
}

class Order {
    private final String orderId;
    private final String tableId;
    private final List<MenuItem> items;
    private int estimatedReadyMinutes;
    private String status;

    public Order(String orderId, String tableId, List<MenuItem> items) {
        this.orderId = orderId;
        this.tableId = tableId;
        this.items = items;
        this.status = "QUEUED";
    }

    public String getOrderId() { return orderId; }
    public String getTableId() { return tableId; }
    public List<MenuItem> getItems() { return items; }
    public int getEstimatedReadyMinutes() { return estimatedReadyMinutes; }
    public void setEstimatedReadyMinutes(int minutes) { this.estimatedReadyMinutes = minutes; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int ownPrepTimeMinutes() {
        int max = 0;
        for (MenuItem item : items) {
            max = Math.max(max, item.getPrepTimeMinutes());
        }
        return max;
    }

    public double subtotal() {
        double total = 0.0;
        for (MenuItem item : items) {
            total += item.getPrice();
        }
        return total;
    }
}

class Bill {
    private final double subtotal;
    private final double tax;

    public Bill(double subtotal, double tax) {
        this.subtotal = subtotal;
        this.tax = tax;
    }

    public double getSubtotal() { return subtotal; }
    public double getTax() { return tax; }
    public double getTotal() { return subtotal + tax; }
}

```

**python**

```python
class TableStatus:
    AVAILABLE = "AVAILABLE"
    OCCUPIED = "OCCUPIED"

class Table:
    def __init__(self, table_id, capacity):
        self.table_id = table_id
        self.capacity = capacity
        self.status = TableStatus.AVAILABLE

    def is_available(self):
        return self.status == TableStatus.AVAILABLE

class MenuItem:
    def __init__(self, name, price, prep_time_minutes):
        self.name = name
        self.price = price
        self.prep_time_minutes = prep_time_minutes

class TableFactory:
    def __init__(self):
        self.counters = {}

    def create_tables(self, capacity, count):
        created = []
        for _ in range(count):
            n = self.counters.get(capacity, 0) + 1
            self.counters[capacity] = n
            created.append(Table(f"T{capacity}-{n}", capacity))
        return created

class TableAssignmentStrategy:
    def assign_table(self, party_size, available_tables):
        raise NotImplementedError

class BestFitTableAssignmentStrategy(TableAssignmentStrategy):
    def assign_table(self, party_size, available_tables):
        best = None
        for t in available_tables:
            if t.capacity >= party_size:
                if best is None or t.capacity < best.capacity:
                    best = t
        return best

class Order:
    def __init__(self, order_id, table_id, items):
        self.order_id = order_id
        self.table_id = table_id
        self.items = items
        self.estimated_ready_minutes = 0
        self.status = "QUEUED"

    def own_prep_time_minutes(self):
        return max((item.prep_time_minutes for item in self.items), default=0)

    def subtotal(self):
        return sum(item.price for item in self.items)

class Bill:
    def __init__(self, subtotal, tax):
        self.subtotal = subtotal
        self.tax = tax

    def get_total(self):
        return self.subtotal + self.tax

# Observer interface: reacts to restaurant lifecycle events.
class RestaurantObserver:
    def on_table_assigned(self, table, party_size): raise NotImplementedError
    def on_assignment_rejected(self, party_size, reason): raise NotImplementedError
    def on_order_placed(self, order): raise NotImplementedError
    def on_bill_generated(self, table_id, bill): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleRestaurantObserver(RestaurantObserver):
    def on_table_assigned(self, table, party_size):
        print(f"Table {table.table_id} assigned for party of {party_size}")

    def on_assignment_rejected(self, party_size, reason):
        print(f"Assignment rejected for party of {party_size}: {reason}")

    def on_order_placed(self, order):
        print(f"Order {order.order_id} placed for {order.table_id}, estimated ready in {order.estimated_ready_minutes} minutes")

    def on_bill_generated(self, table_id, bill):
        print(f"Bill for {table_id}: subtotal {bill.subtotal}, tax {bill.tax}, total {bill.get_total()}")

# Custom exceptions for the realistic failure modes.
class NoTableAvailableException(Exception): pass
class InvalidOrderException(Exception): pass
class TableNotOccupiedException(Exception): pass

# The core orchestrator tying every piece together.
class RestaurantService:
    def __init__(self, assignment_strategy):
        self.tables = {}          # tableId -> Table
        self.orders = {}          # orderId -> Order
        self.table_orders = {}    # tableId -> all its orders, for billing
        self.kitchen_queue = []    # FIFO of orders not yet ready
        self.assignment_strategy = assignment_strategy  # pluggable seating policy
        self.observers = []         # listeners
        self.order_counter = 0      # simple id generator

    def add_table(self, table):
        self.tables[table.table_id] = table  # register a table
        self.table_orders[table.table_id] = []  # init its order list

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def assign_table(self, party_size):
        available = [t for t in self.tables.values() if t.is_available()]  # currently free tables
        chosen = self.assignment_strategy.assign_table(party_size, available)  # ask the strategy
        if chosen is None:  # nothing fits
            for obs in self.observers:
                obs.on_assignment_rejected(party_size, "No table available")  # notify
            raise NoTableAvailableException(f"No table available for party size {party_size}")
        chosen.status = TableStatus.OCCUPIED  # claim the table
        for obs in self.observers:
            obs.on_table_assigned(chosen, party_size)  # notify
        return chosen  # hand back to caller

    def place_order(self, table_id, items):
        if not items:
            raise InvalidOrderException("Order must contain at least one item")
        if table_id not in self.tables:
            raise InvalidOrderException(f"Unknown table: {table_id}")
        self.order_counter += 1                     # bump id counter
        order_id = f"ORD-{self.order_counter}"        # build id
        order = Order(order_id, table_id, items)       # build order
        ahead_minutes = sum(q.own_prep_time_minutes() for q in self.kitchen_queue)  # sum preceding orders
        order.estimated_ready_minutes = ahead_minutes + order.own_prep_time_minutes()  # this order waits behind all of them
        self.kitchen_queue.append(order)                # enqueue FIFO
        self.orders[order_id] = order                    # store it
        self.table_orders[table_id].append(order)          # track for billing
        for obs in self.observers:
            obs.on_order_placed(order)  # notify
        return order  # hand back to caller

    def mark_order_ready(self, order_id):
        order = self.orders[order_id]  # look up order
        order.status = "READY"           # mark ready
        self.kitchen_queue.remove(order)  # leave the queue

    def close_table(self, table_id):
        table = self.tables.get(table_id)  # look up table
        if table is None or table.status != TableStatus.OCCUPIED:
            raise TableNotOccupiedException(f"Table {table_id} is not currently occupied")
        subtotal = sum(order.subtotal() for order in self.table_orders[table_id])  # sum all orders at this table
        tax = subtotal * 0.08  # flat 8 percent tax
        bill = Bill(subtotal, tax)  # build bill
        table.status = TableStatus.AVAILABLE  # free the table
        for obs in self.observers:
            obs.on_bill_generated(table_id, bill)  # notify
        return bill  # hand back to caller


def main():
    service = RestaurantService(BestFitTableAssignmentStrategy())
    service.add_observer(ConsoleRestaurantObserver())
    service.add_table(Table("T2-1", 2))
    service.add_table(Table("T4-1", 4))

    burger = MenuItem("Burger", 12.0, 10)
    fries = MenuItem("Fries", 5.0, 5)
    steak = MenuItem("Steak", 25.0, 20)

    couple = service.assign_table(2)
    family = service.assign_table(4)

    first = service.place_order(couple.table_id, [burger, fries])
    service.place_order(family.table_id, [steak])
    service.mark_order_ready(first.order_id)
    print(f"Kitchen finished {first.order_id}")
    service.place_order(couple.table_id, [fries])

    try:
        service.place_order(couple.table_id, [])
    except InvalidOrderException as e:
        print(f"Caught expected: {e}")

    service.close_table(couple.table_id)
    try:
        service.close_table(couple.table_id)
    except TableNotOccupiedException as e:
        print(f"Caught expected: {e}")
    service.assign_table(2)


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
#include <algorithm>
#include <stdexcept>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double v) {
    char buf[64];
    for (int p = 1; p <= 17; p++) {
        snprintf(buf, sizeof(buf), "%.*g", p, v);
        if (strtod(buf, nullptr) == v) break;
    }
    string s = buf;
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

enum class TableStatus { AVAILABLE, OCCUPIED };

class Table {
public:
    string tableId;
    int capacity;
    TableStatus status;

    Table() {}
    Table(string id, int cap) : tableId(id), capacity(cap), status(TableStatus::AVAILABLE) {}

    bool isAvailable() const { return status == TableStatus::AVAILABLE; }
};

class MenuItem {
public:
    string name;
    double price;
    int prepTimeMinutes;

    MenuItem() {}
    MenuItem(string n, double p, int prep) : name(n), price(p), prepTimeMinutes(prep) {}
};

class TableFactory {
    map<int, int> counters;

public:
    vector<Table> createTables(int capacity, int count) {
        vector<Table> created;
        for (int i = 0; i < count; i++) {
            int n = counters[capacity] + 1;
            counters[capacity] = n;
            created.push_back(Table("T" + to_string(capacity) + "-" + to_string(n), capacity));
        }
        return created;
    }
};

class TableAssignmentStrategy {
public:
    virtual Table* assignTable(int partySize, vector<Table*>& availableTables) = 0;
    virtual ~TableAssignmentStrategy() {}
};

class BestFitTableAssignmentStrategy : public TableAssignmentStrategy {
public:
    Table* assignTable(int partySize, vector<Table*>& availableTables) override {
        Table* best = nullptr;
        for (Table* t : availableTables) {
            if (t->capacity >= partySize) {
                if (best == nullptr || t->capacity < best->capacity) {
                    best = t;
                }
            }
        }
        return best;
    }
};

class Order {
public:
    string orderId;
    string tableId;
    vector<MenuItem> items;
    int estimatedReadyMinutes;
    string status;

    Order() : estimatedReadyMinutes(0) {}
    Order(string id, string tId, vector<MenuItem> its)
        : orderId(id), tableId(tId), items(its), estimatedReadyMinutes(0), status("QUEUED") {}

    int ownPrepTimeMinutes() const {
        int maxPrep = 0;
        for (auto& item : items) {
            maxPrep = max(maxPrep, item.prepTimeMinutes);
        }
        return maxPrep;
    }

    double subtotal() const {
        double total = 0.0;
        for (auto& item : items) {
            total += item.price;
        }
        return total;
    }
};

class Bill {
public:
    double subtotal;
    double tax;

    Bill() : subtotal(0.0), tax(0.0) {}
    Bill(double sub, double t) : subtotal(sub), tax(t) {}

    double getTotal() const { return subtotal + tax; }
};

#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
#include <iostream>
using namespace std;

// Observer interface: reacts to restaurant lifecycle events.
class RestaurantObserver {
public:
    virtual void onTableAssigned(const Table& table, int partySize) = 0;
    virtual void onAssignmentRejected(int partySize, const string& reason) = 0;
    virtual void onOrderPlaced(const Order& order) = 0;
    virtual void onBillGenerated(const string& tableId, const Bill& bill) = 0;
    virtual ~RestaurantObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleRestaurantObserver : public RestaurantObserver {
public:
    void onTableAssigned(const Table& table, int partySize) override {
        cout << "Table " << table.tableId << " assigned for party of " << partySize << endl;
    }
    void onAssignmentRejected(int partySize, const string& reason) override {
        cout << "Assignment rejected for party of " << partySize << ": " << reason << endl;
    }
    void onOrderPlaced(const Order& order) override {
        cout << "Order " << order.orderId << " placed for " << order.tableId << ", estimated ready in " << order.estimatedReadyMinutes << " minutes" << endl;
    }
    void onBillGenerated(const string& tableId, const Bill& bill) override {
        cout << "Bill for " << tableId << ": subtotal " << formatDouble(bill.subtotal) << ", tax " << formatDouble(bill.tax) << ", total " << formatDouble(bill.getTotal()) << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class NoTableAvailableException : public runtime_error {
public: NoTableAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidOrderException : public runtime_error {
public: InvalidOrderException(const string& msg) : runtime_error(msg) {}
};
class TableNotOccupiedException : public runtime_error {
public: TableNotOccupiedException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class RestaurantService {
    map<string, Table> tables;                        // tableId -> Table
    map<string, Order> orders;                         // orderId -> Order
    map<string, vector<string>> tableOrders;           // tableId -> orderIds, for billing
    vector<string> kitchenQueue;                        // FIFO of orderIds not yet ready
    shared_ptr<TableAssignmentStrategy> assignmentStrategy; // pluggable seating policy
    vector<shared_ptr<RestaurantObserver>> observers;   // listeners
    int orderCounter = 0;                                 // simple id generator

public:
    RestaurantService(shared_ptr<TableAssignmentStrategy> strategy) : assignmentStrategy(strategy) {}

    void addTable(Table table) { tables.insert({table.tableId, table}); tableOrders[table.tableId] = {}; } // register a table
    void addObserver(shared_ptr<RestaurantObserver> observer) { observers.push_back(observer); } // register a listener

    Table assignTable(int partySize) {
        vector<Table*> available;                          // currently free tables
        for (auto& entry : tables) {                          // scan all tables
            if (entry.second.isAvailable()) available.push_back(&entry.second); // collect the free ones
        }
        Table* chosen = assignmentStrategy->assignTable(partySize, available); // ask the strategy
        if (chosen == nullptr) {                                // nothing fits
            for (auto& obs : observers) obs->onAssignmentRejected(partySize, "No table available"); // notify
            throw NoTableAvailableException("No table available for party size " + to_string(partySize));
        }
        chosen->status = TableStatus::OCCUPIED;                 // claim the table
        for (auto& obs : observers) obs->onTableAssigned(*chosen, partySize); // notify
        return *chosen; // hand back to caller
    }

    Order placeOrder(string tableId, vector<MenuItem> items) {
        if (items.empty()) throw InvalidOrderException("Order must contain at least one item");
        if (tables.find(tableId) == tables.end()) throw InvalidOrderException("Unknown table: " + tableId);
        orderCounter++;                                          // bump id counter
        string orderId = "ORD-" + to_string(orderCounter);         // build id
        Order order(orderId, tableId, items);                       // build order
        int aheadMinutes = 0;                                         // total prep time of orders already queued
        for (auto& qId : kitchenQueue) aheadMinutes += orders.at(qId).ownPrepTimeMinutes(); // sum preceding orders
        order.estimatedReadyMinutes = aheadMinutes + order.ownPrepTimeMinutes(); // this order waits behind all of them
        kitchenQueue.push_back(orderId);                             // enqueue FIFO
        orders.insert({orderId, order});                              // store it
        tableOrders[tableId].push_back(orderId);                       // track for billing
        for (auto& obs : observers) obs->onOrderPlaced(orders.at(orderId)); // notify
        return orders.at(orderId); // hand back to caller
    }

    void markOrderReady(string orderId) {
        orders.at(orderId).status = "READY"; // mark ready
        kitchenQueue.erase(remove(kitchenQueue.begin(), kitchenQueue.end(), orderId), kitchenQueue.end()); // leave the queue
    }

    Bill closeTable(string tableId) {
        auto it = tables.find(tableId); // look up table
        if (it == tables.end() || it->second.status != TableStatus::OCCUPIED) {
            throw TableNotOccupiedException("Table " + tableId + " is not currently occupied");
        }
        double subtotal = 0.0;                                       // running subtotal
        for (auto& orderId : tableOrders[tableId]) subtotal += orders.at(orderId).subtotal(); // sum all orders at this table
        double tax = subtotal * 0.08;                                  // flat 8 percent tax
        Bill bill(subtotal, tax);                                       // build bill
        it->second.status = TableStatus::AVAILABLE;                     // free the table
        for (auto& obs : observers) obs->onBillGenerated(tableId, bill); // notify
        return bill; // hand back to caller
    }
};

int main() {
    RestaurantService service(make_shared<BestFitTableAssignmentStrategy>());
    service.addObserver(make_shared<ConsoleRestaurantObserver>());
    service.addTable(Table("T2-1", 2));
    service.addTable(Table("T4-1", 4));

    MenuItem burger("Burger", 12.0, 10);
    MenuItem fries("Fries", 5.0, 5);
    MenuItem steak("Steak", 25.0, 20);

    Table couple = service.assignTable(2);
    Table family = service.assignTable(4);

    Order first = service.placeOrder(couple.tableId, {burger, fries});
    service.placeOrder(family.tableId, {steak});
    service.markOrderReady(first.orderId);
    cout << "Kitchen finished " << first.orderId << endl;
    service.placeOrder(couple.tableId, {fries});

    try {
        service.placeOrder(couple.tableId, vector<MenuItem>());
    } catch (InvalidOrderException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.closeTable(couple.tableId);
    try {
        service.closeTable(couple.tableId);
    } catch (TableNotOccupiedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    service.assignTable(2);
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"sync"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type TableStatus int

const (
	Available TableStatus = iota
	Occupied
)

func (s TableStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "OCCUPIED"
}

type Table struct {
	tableID  string
	capacity int
	status   TableStatus
}

func NewTable(tableID string, capacity int) *Table {
	return &Table{tableID: tableID, capacity: capacity, status: Available}
}

func (t *Table) GetTableID() string           { return t.tableID }
func (t *Table) GetCapacity() int             { return t.capacity }
func (t *Table) GetStatus() TableStatus       { return t.status }
func (t *Table) SetStatus(status TableStatus) { t.status = status }
func (t *Table) IsAvailable() bool            { return t.status == Available }

type MenuItem struct {
	name            string
	price           float64
	prepTimeMinutes int
}

func NewMenuItem(name string, price float64, prepTimeMinutes int) *MenuItem {
	return &MenuItem{name: name, price: price, prepTimeMinutes: prepTimeMinutes}
}

func (m *MenuItem) GetName() string         { return m.name }
func (m *MenuItem) GetPrice() float64       { return m.price }
func (m *MenuItem) GetPrepTimeMinutes() int { return m.prepTimeMinutes }

type TableAssignmentStrategy interface {
	AssignTable(partySize int, availableTables []*Table) *Table
}

type BestFitTableAssignmentStrategy struct{}

func (s *BestFitTableAssignmentStrategy) AssignTable(partySize int, availableTables []*Table) *Table {
	var best *Table
	for _, t := range availableTables {
		if t.GetCapacity() >= partySize {
			if best == nil || t.GetCapacity() < best.GetCapacity() {
				best = t
			}
		}
	}
	return best
}

type Order struct {
	orderID               string
	tableID               string
	items                 []*MenuItem
	estimatedReadyMinutes int
	status                string
}

func NewOrder(orderID string, tableID string, items []*MenuItem) *Order {
	return &Order{orderID: orderID, tableID: tableID, items: items, status: "QUEUED"}
}

func (o *Order) GetOrderID() string                   { return o.orderID }
func (o *Order) GetTableID() string                   { return o.tableID }
func (o *Order) GetItems() []*MenuItem                { return o.items }
func (o *Order) GetEstimatedReadyMinutes() int        { return o.estimatedReadyMinutes }
func (o *Order) SetEstimatedReadyMinutes(minutes int) { o.estimatedReadyMinutes = minutes }
func (o *Order) GetStatus() string                    { return o.status }
func (o *Order) SetStatus(status string)              { o.status = status }

func (o *Order) OwnPrepTimeMinutes() int {
	maxPrep := 0
	for _, item := range o.items {
		if item.GetPrepTimeMinutes() > maxPrep {
			maxPrep = item.GetPrepTimeMinutes()
		}
	}
	return maxPrep
}

func (o *Order) Subtotal() float64 {
	total := 0.0
	for _, item := range o.items {
		total += item.GetPrice()
	}
	return total
}

type Bill struct {
	subtotal float64
	tax      float64
}

func NewBill(subtotal float64, tax float64) *Bill {
	return &Bill{subtotal: subtotal, tax: tax}
}

func (b *Bill) GetSubtotal() float64 { return b.subtotal }
func (b *Bill) GetTax() float64      { return b.tax }
func (b *Bill) GetTotal() float64    { return b.subtotal + b.tax }

type RestaurantObserver interface {
	OnTableAssigned(table *Table, partySize int)
	OnAssignmentRejected(partySize int, reason string)
	OnOrderPlaced(order *Order)
	OnBillGenerated(tableID string, bill *Bill)
}

type ConsoleRestaurantObserver struct{}

func (c *ConsoleRestaurantObserver) OnTableAssigned(table *Table, partySize int) {
	fmt.Printf("Table %s assigned for party of %d\n", table.GetTableID(), partySize)
}

func (c *ConsoleRestaurantObserver) OnAssignmentRejected(partySize int, reason string) {
	fmt.Printf("Assignment rejected for party of %d: %s\n", partySize, reason)
}

func (c *ConsoleRestaurantObserver) OnOrderPlaced(order *Order) {
	fmt.Printf("Order %s placed for %s, estimated ready in %d minutes\n", order.GetOrderID(), order.GetTableID(), order.GetEstimatedReadyMinutes())
}

func (c *ConsoleRestaurantObserver) OnBillGenerated(tableID string, bill *Bill) {
	fmt.Printf("Bill for %s: subtotal %s, tax %s, total %s\n", tableID, formatDouble(bill.GetSubtotal()), formatDouble(bill.GetTax()), formatDouble(bill.GetTotal()))
}

type NoTableAvailableException struct{ msg string }

func (e *NoTableAvailableException) Error() string { return e.msg }

type InvalidOrderException struct{ msg string }

func (e *InvalidOrderException) Error() string { return e.msg }

type TableNotOccupiedException struct{ msg string }

func (e *TableNotOccupiedException) Error() string { return e.msg }

type RestaurantService struct {
	mu                 sync.Mutex
	tables             map[string]*Table
	tableIDs           []string
	orders             map[string]*Order
	tableOrders        map[string][]*Order
	kitchenQueue       []*Order
	assignmentStrategy TableAssignmentStrategy
	observers          []RestaurantObserver
	orderCounter       int
}

func NewRestaurantService(assignmentStrategy TableAssignmentStrategy) *RestaurantService {
	return &RestaurantService{
		tables:             make(map[string]*Table),
		orders:             make(map[string]*Order),
		tableOrders:        make(map[string][]*Order),
		assignmentStrategy: assignmentStrategy,
	}
}

func (r *RestaurantService) AddTable(table *Table) {
	r.tables[table.GetTableID()] = table
	r.tableIDs = append(r.tableIDs, table.GetTableID())
	r.tableOrders[table.GetTableID()] = []*Order{}
}

func (r *RestaurantService) AddObserver(observer RestaurantObserver) {
	r.observers = append(r.observers, observer)
}

func (r *RestaurantService) AssignTable(partySize int) (*Table, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	available := []*Table{}
	for _, id := range r.tableIDs {
		t := r.tables[id]
		if t.IsAvailable() {
			available = append(available, t)
		}
	}
	chosen := r.assignmentStrategy.AssignTable(partySize, available)
	if chosen == nil {
		for _, obs := range r.observers {
			obs.OnAssignmentRejected(partySize, "No table available")
		}
		return nil, &NoTableAvailableException{fmt.Sprintf("No table available for party size %d", partySize)}
	}
	chosen.SetStatus(Occupied)
	for _, obs := range r.observers {
		obs.OnTableAssigned(chosen, partySize)
	}
	return chosen, nil
}

func (r *RestaurantService) PlaceOrder(tableID string, items []*MenuItem) (*Order, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if len(items) == 0 {
		return nil, &InvalidOrderException{"Order must contain at least one item"}
	}
	if _, ok := r.tables[tableID]; !ok {
		return nil, &InvalidOrderException{"Unknown table: " + tableID}
	}
	r.orderCounter++
	orderID := fmt.Sprintf("ORD-%d", r.orderCounter)
	order := NewOrder(orderID, tableID, items)
	aheadMinutes := 0
	for _, queued := range r.kitchenQueue {
		aheadMinutes += queued.OwnPrepTimeMinutes()
	}
	order.SetEstimatedReadyMinutes(aheadMinutes + order.OwnPrepTimeMinutes())
	r.kitchenQueue = append(r.kitchenQueue, order)
	r.orders[orderID] = order
	r.tableOrders[tableID] = append(r.tableOrders[tableID], order)
	for _, obs := range r.observers {
		obs.OnOrderPlaced(order)
	}
	return order, nil
}

func (r *RestaurantService) MarkOrderReady(orderID string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	order := r.orders[orderID]
	order.SetStatus("READY")
	for i, queued := range r.kitchenQueue {
		if queued == order {
			r.kitchenQueue = append(r.kitchenQueue[:i], r.kitchenQueue[i+1:]...)
			break
		}
	}
}

func (r *RestaurantService) CloseTable(tableID string) (*Bill, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	table, ok := r.tables[tableID]
	if !ok || table.GetStatus() != Occupied {
		return nil, &TableNotOccupiedException{"Table " + tableID + " is not currently occupied"}
	}
	subtotal := 0.0
	for _, order := range r.tableOrders[tableID] {
		subtotal += order.Subtotal()
	}
	tax := subtotal * 0.08
	bill := NewBill(subtotal, tax)
	table.SetStatus(Available)
	for _, obs := range r.observers {
		obs.OnBillGenerated(tableID, bill)
	}
	return bill, nil
}

func main() {
	service := NewRestaurantService(&BestFitTableAssignmentStrategy{})
	service.AddObserver(&ConsoleRestaurantObserver{})
	service.AddTable(NewTable("T2-1", 2))
	service.AddTable(NewTable("T4-1", 4))

	burger := NewMenuItem("Burger", 12.0, 10)
	fries := NewMenuItem("Fries", 5.0, 5)
	steak := NewMenuItem("Steak", 25.0, 20)

	couple, _ := service.AssignTable(2)
	family, _ := service.AssignTable(4)

	first, _ := service.PlaceOrder(couple.GetTableID(), []*MenuItem{burger, fries})
	service.PlaceOrder(family.GetTableID(), []*MenuItem{steak})
	service.MarkOrderReady(first.GetOrderID())
	fmt.Println("Kitchen finished " + first.GetOrderID())
	service.PlaceOrder(couple.GetTableID(), []*MenuItem{fries})

	if _, err := service.PlaceOrder(couple.GetTableID(), []*MenuItem{}); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	service.CloseTable(couple.GetTableID())
	if _, err := service.CloseTable(couple.GetTableID()); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}
	service.AssignTable(2)
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

class Program
{
    public static string FormatDouble(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf(".") < 0 && s.IndexOf("E") < 0) s += ".0";
        return s;
    }

    static void Main(string[] args)
    {
        RestaurantService service = new RestaurantService(new BestFitTableAssignmentStrategy());
        service.AddObserver(new ConsoleRestaurantObserver());
        service.AddTable(new Table("T2-1", 2));
        service.AddTable(new Table("T4-1", 4));

        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        MenuItem fries = new MenuItem("Fries", 5.0, 5);
        MenuItem steak = new MenuItem("Steak", 25.0, 20);

        Table couple = service.AssignTable(2);
        Table family = service.AssignTable(4);

        Order first = service.PlaceOrder(couple.GetTableId(), new List<MenuItem> { burger, fries });
        service.PlaceOrder(family.GetTableId(), new List<MenuItem> { steak });
        service.MarkOrderReady(first.GetOrderId());
        Console.WriteLine("Kitchen finished " + first.GetOrderId());
        service.PlaceOrder(couple.GetTableId(), new List<MenuItem> { fries });

        try
        {
            service.PlaceOrder(couple.GetTableId(), new List<MenuItem>());
        }
        catch (InvalidOrderException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.CloseTable(couple.GetTableId());
        try
        {
            service.CloseTable(couple.GetTableId());
        }
        catch (TableNotOccupiedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        service.AssignTable(2);
    }
}

enum TableStatus
{
    AVAILABLE,
    OCCUPIED
}

class Table
{
    private readonly string tableId;
    private readonly int capacity;
    private TableStatus status;

    public Table(string tableId, int capacity)
    {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public string GetTableId() { return tableId; }
    public int GetCapacity() { return capacity; }
    public TableStatus GetStatus() { return status; }
    public void SetStatus(TableStatus status) { this.status = status; }
    public bool IsAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem
{
    private readonly string name;
    private readonly double price;
    private readonly int prepTimeMinutes;

    public MenuItem(string name, double price, int prepTimeMinutes)
    {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }
    public int GetPrepTimeMinutes() { return prepTimeMinutes; }
}

interface TableAssignmentStrategy
{
    Table AssignTable(int partySize, ICollection<Table> availableTables);
}

class BestFitTableAssignmentStrategy : TableAssignmentStrategy
{
    public Table AssignTable(int partySize, ICollection<Table> availableTables)
    {
        Table best = null;
        foreach (Table t in availableTables)
        {
            if (t.GetCapacity() >= partySize)
            {
                if (best == null || t.GetCapacity() < best.GetCapacity())
                {
                    best = t;
                }
            }
        }
        return best;
    }
}

class Order
{
    private readonly string orderId;
    private readonly string tableId;
    private readonly List<MenuItem> items;
    private int estimatedReadyMinutes;
    private string status;

    public Order(string orderId, string tableId, List<MenuItem> items)
    {
        this.orderId = orderId;
        this.tableId = tableId;
        this.items = items;
        this.status = "QUEUED";
    }

    public string GetOrderId() { return orderId; }
    public string GetTableId() { return tableId; }
    public List<MenuItem> GetItems() { return items; }
    public int GetEstimatedReadyMinutes() { return estimatedReadyMinutes; }
    public void SetEstimatedReadyMinutes(int minutes) { this.estimatedReadyMinutes = minutes; }
    public string GetStatus() { return status; }
    public void SetStatus(string status) { this.status = status; }

    public int OwnPrepTimeMinutes()
    {
        int max = 0;
        foreach (MenuItem item in items)
        {
            max = Math.Max(max, item.GetPrepTimeMinutes());
        }
        return max;
    }

    public double Subtotal()
    {
        double total = 0.0;
        foreach (MenuItem item in items)
        {
            total += item.GetPrice();
        }
        return total;
    }
}

class Bill
{
    private readonly double subtotal;
    private readonly double tax;

    public Bill(double subtotal, double tax)
    {
        this.subtotal = subtotal;
        this.tax = tax;
    }

    public double GetSubtotal() { return subtotal; }
    public double GetTax() { return tax; }
    public double GetTotal() { return subtotal + tax; }
}

interface RestaurantObserver
{
    void OnTableAssigned(Table table, int partySize);
    void OnAssignmentRejected(int partySize, string reason);
    void OnOrderPlaced(Order order);
    void OnBillGenerated(string tableId, Bill bill);
}

class ConsoleRestaurantObserver : RestaurantObserver
{
    public void OnTableAssigned(Table table, int partySize)
    {
        Console.WriteLine("Table " + table.GetTableId() + " assigned for party of " + partySize);
    }

    public void OnAssignmentRejected(int partySize, string reason)
    {
        Console.WriteLine("Assignment rejected for party of " + partySize + ": " + reason);
    }

    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " placed for " + order.GetTableId() + ", estimated ready in " + order.GetEstimatedReadyMinutes() + " minutes");
    }

    public void OnBillGenerated(string tableId, Bill bill)
    {
        Console.WriteLine("Bill for " + tableId + ": subtotal " + Program.FormatDouble(bill.GetSubtotal()) + ", tax " + Program.FormatDouble(bill.GetTax()) + ", total " + Program.FormatDouble(bill.GetTotal()));
    }
}

class NoTableAvailableException : Exception
{
    public NoTableAvailableException(string msg) : base(msg) { }
}

class InvalidOrderException : Exception
{
    public InvalidOrderException(string msg) : base(msg) { }
}

class TableNotOccupiedException : Exception
{
    public TableNotOccupiedException(string msg) : base(msg) { }
}

class RestaurantService
{
    private readonly object sync = new object();
    private readonly Dictionary<string, Table> tables = new Dictionary<string, Table>();
    private readonly List<string> tableIds = new List<string>();
    private readonly Dictionary<string, Order> orders = new Dictionary<string, Order>();
    private readonly Dictionary<string, List<Order>> tableOrders = new Dictionary<string, List<Order>>();
    private readonly List<Order> kitchenQueue = new List<Order>();
    private readonly TableAssignmentStrategy assignmentStrategy;
    private readonly List<RestaurantObserver> observers = new List<RestaurantObserver>();
    private int orderCounter = 0;

    public RestaurantService(TableAssignmentStrategy assignmentStrategy)
    {
        this.assignmentStrategy = assignmentStrategy;
    }

    public void AddTable(Table table)
    {
        tables[table.GetTableId()] = table;
        tableIds.Add(table.GetTableId());
        tableOrders[table.GetTableId()] = new List<Order>();
    }

    public void AddObserver(RestaurantObserver observer) { observers.Add(observer); }

    public Table AssignTable(int partySize)
    {
        lock (sync)
        {
            List<Table> available = new List<Table>();
            foreach (string id in tableIds)
            {
                Table t = tables[id];
                if (t.IsAvailable()) available.Add(t);
            }
            Table chosen = assignmentStrategy.AssignTable(partySize, available);
            if (chosen == null)
            {
                foreach (RestaurantObserver obs in observers) obs.OnAssignmentRejected(partySize, "No table available");
                throw new NoTableAvailableException("No table available for party size " + partySize);
            }
            chosen.SetStatus(TableStatus.OCCUPIED);
            foreach (RestaurantObserver obs in observers) obs.OnTableAssigned(chosen, partySize);
            return chosen;
        }
    }

    public Order PlaceOrder(string tableId, List<MenuItem> items)
    {
        lock (sync)
        {
            if (items == null || items.Count == 0) throw new InvalidOrderException("Order must contain at least one item");
            if (!tables.ContainsKey(tableId)) throw new InvalidOrderException("Unknown table: " + tableId);
            orderCounter++;
            string orderId = "ORD-" + orderCounter;
            Order order = new Order(orderId, tableId, items);
            int aheadMinutes = kitchenQueue.Sum(queued => queued.OwnPrepTimeMinutes());
            order.SetEstimatedReadyMinutes(aheadMinutes + order.OwnPrepTimeMinutes());
            kitchenQueue.Add(order);
            orders[orderId] = order;
            tableOrders[tableId].Add(order);
            foreach (RestaurantObserver obs in observers) obs.OnOrderPlaced(order);
            return order;
        }
    }

    public void MarkOrderReady(string orderId)
    {
        lock (sync)
        {
            Order order = orders[orderId];
            order.SetStatus("READY");
            kitchenQueue.Remove(order);
        }
    }

    public Bill CloseTable(string tableId)
    {
        lock (sync)
        {
            Table table;
            if (!tables.TryGetValue(tableId, out table) || table.GetStatus() != TableStatus.OCCUPIED)
            {
                throw new TableNotOccupiedException("Table " + tableId + " is " + "not currently occupied");
            }
            double subtotal = 0.0;
            foreach (Order order in tableOrders[tableId]) subtotal += order.Subtotal();
            double tax = subtotal * 0.08;
            Bill bill = new Bill(subtotal, tax);
            table.SetStatus(TableStatus.AVAILABLE);
            foreach (RestaurantObserver obs in observers) obs.OnBillGenerated(tableId, bill);
            return bill;
        }
    }
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating best-fit table assignment among multiple qualifying tables, a rejection when no table fits, a kitchen queue whose estimated ready time reflects an order already ahead of it, and billing:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RestaurantService service = new RestaurantService(new BestFitTableAssignmentStrategy());
        service.addObserver(new ConsoleRestaurantObserver());

        TableFactory factory = new TableFactory();
        for (Table t : factory.createTables(2, 1)) service.addTable(t);
        for (Table t : factory.createTables(4, 1)) service.addTable(t);
        for (Table t : factory.createTables(6, 1)) service.addTable(t);
        for (Table t : factory.createTables(8, 1)) service.addTable(t);

        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        MenuItem fries = new MenuItem("Fries", 5.0, 5);
        MenuItem steak = new MenuItem("Steak", 25.0, 20);

        Table small = service.assignTable(2);
        Table midSized = service.assignTable(5);

        try {
            service.assignTable(9);
        } catch (NoTableAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.placeOrder(small.getTableId(), Arrays.asList(burger, fries));
        service.placeOrder(midSized.getTableId(), Arrays.asList(steak));

        service.closeTable(small.getTableId());
        service.closeTable(midSized.getTableId());
    }
}

enum TableStatus { AVAILABLE, OCCUPIED }

class Table {
    private final String tableId;
    private final int capacity;
    private TableStatus status;

    public Table(String tableId, int capacity) {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public String getTableId() { return tableId; }
    public int getCapacity() { return capacity; }
    public TableStatus getStatus() { return status; }
    public void setStatus(TableStatus status) { this.status = status; }
    public boolean isAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem {
    private final String name;
    private final double price;
    private final int prepTimeMinutes;

    public MenuItem(String name, double price, int prepTimeMinutes) {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public String getName() { return name; }
    public double getPrice() { return price; }
    public int getPrepTimeMinutes() { return prepTimeMinutes; }
}

class TableFactory {
    private final Map<Integer, Integer> counters = new HashMap<>();

    public List<Table> createTables(int capacity, int count) {
        List<Table> created = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            int n = counters.getOrDefault(capacity, 0) + 1;
            counters.put(capacity, n);
            created.add(new Table("T" + capacity + "-" + n, capacity));
        }
        return created;
    }
}

interface TableAssignmentStrategy {
    Table assignTable(int partySize, Collection<Table> availableTables);
}

class BestFitTableAssignmentStrategy implements TableAssignmentStrategy {
    @Override
    public Table assignTable(int partySize, Collection<Table> availableTables) {
        Table best = null;
        for (Table t : availableTables) {
            if (t.getCapacity() >= partySize) {
                if (best == null || t.getCapacity() < best.getCapacity()) {
                    best = t;
                }
            }
        }
        return best;
    }
}

class Order {
    private final String orderId;
    private final String tableId;
    private final List<MenuItem> items;
    private int estimatedReadyMinutes;
    private String status;

    public Order(String orderId, String tableId, List<MenuItem> items) {
        this.orderId = orderId;
        this.tableId = tableId;
        this.items = items;
        this.status = "QUEUED";
    }

    public String getOrderId() { return orderId; }
    public String getTableId() { return tableId; }
    public List<MenuItem> getItems() { return items; }
    public int getEstimatedReadyMinutes() { return estimatedReadyMinutes; }
    public void setEstimatedReadyMinutes(int minutes) { this.estimatedReadyMinutes = minutes; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int ownPrepTimeMinutes() {
        int max = 0;
        for (MenuItem item : items) {
            max = Math.max(max, item.getPrepTimeMinutes());
        }
        return max;
    }

    public double subtotal() {
        double total = 0.0;
        for (MenuItem item : items) {
            total += item.getPrice();
        }
        return total;
    }
}

class Bill {
    private final double subtotal;
    private final double tax;

    public Bill(double subtotal, double tax) {
        this.subtotal = subtotal;
        this.tax = tax;
    }

    public double getSubtotal() { return subtotal; }
    public double getTax() { return tax; }
    public double getTotal() { return subtotal + tax; }
}

interface RestaurantObserver {
    void onTableAssigned(Table table, int partySize);
    void onAssignmentRejected(int partySize, String reason);
    void onOrderPlaced(Order order);
    void onBillGenerated(String tableId, Bill bill);
}

class ConsoleRestaurantObserver implements RestaurantObserver {
    @Override
    public void onTableAssigned(Table table, int partySize) {
        System.out.println("Table " + table.getTableId() + " assigned for party of " + partySize);
    }

    @Override
    public void onAssignmentRejected(int partySize, String reason) {
        System.out.println("Assignment rejected for party of " + partySize + ": " + reason);
    }

    @Override
    public void onOrderPlaced(Order order) {
        System.out.println("Order " + order.getOrderId() + " placed for " + order.getTableId() + ", estimated ready in " + order.getEstimatedReadyMinutes() + " minutes");
    }

    @Override
    public void onBillGenerated(String tableId, Bill bill) {
        System.out.println("Bill for " + tableId + ": subtotal " + bill.getSubtotal() + ", tax " + bill.getTax() + ", total " + bill.getTotal());
    }
}

class NoTableAvailableException extends RuntimeException {
    public NoTableAvailableException(String msg) { super(msg); }
}
class InvalidOrderException extends RuntimeException {
    public InvalidOrderException(String msg) { super(msg); }
}
class TableNotOccupiedException extends RuntimeException {
    public TableNotOccupiedException(String msg) { super(msg); }
}

class RestaurantService {
    private final Map<String, Table> tables = new HashMap<>();
    private final Map<String, Order> orders = new HashMap<>();
    private final Map<String, List<Order>> tableOrders = new HashMap<>();
    private final List<Order> kitchenQueue = new ArrayList<>();
    private final TableAssignmentStrategy assignmentStrategy;
    private final List<RestaurantObserver> observers = new ArrayList<>();
    private int orderCounter = 0;

    public RestaurantService(TableAssignmentStrategy assignmentStrategy) {
        this.assignmentStrategy = assignmentStrategy;
    }

    public void addTable(Table table) { tables.put(table.getTableId(), table); tableOrders.put(table.getTableId(), new ArrayList<>()); }
    public void addObserver(RestaurantObserver observer) { observers.add(observer); }

    public synchronized Table assignTable(int partySize) {
        List<Table> available = new ArrayList<>();
        for (Table t : tables.values()) {
            if (t.isAvailable()) available.add(t);
        }
        Table chosen = assignmentStrategy.assignTable(partySize, available);
        if (chosen == null) {
            for (RestaurantObserver obs : observers) obs.onAssignmentRejected(partySize, "No table available");
            throw new NoTableAvailableException("No table available for party size " + partySize);
        }
        chosen.setStatus(TableStatus.OCCUPIED);
        for (RestaurantObserver obs : observers) obs.onTableAssigned(chosen, partySize);
        return chosen;
    }

    public synchronized Order placeOrder(String tableId, List<MenuItem> items) {
        if (items == null || items.isEmpty()) throw new InvalidOrderException("Order must contain at least one item");
        if (!tables.containsKey(tableId)) throw new InvalidOrderException("Unknown table: " + tableId);
        orderCounter++;
        String orderId = "ORD-" + orderCounter;
        Order order = new Order(orderId, tableId, items);
        int aheadMinutes = 0;
        for (Order queued : kitchenQueue) aheadMinutes += queued.ownPrepTimeMinutes();
        order.setEstimatedReadyMinutes(aheadMinutes + order.ownPrepTimeMinutes());
        kitchenQueue.add(order);
        orders.put(orderId, order);
        tableOrders.get(tableId).add(order);
        for (RestaurantObserver obs : observers) obs.onOrderPlaced(order);
        return order;
    }

    public synchronized void markOrderReady(String orderId) {
        Order order = orders.get(orderId);
        order.setStatus("READY");
        kitchenQueue.remove(order);
    }

    public synchronized Bill closeTable(String tableId) {
        Table table = tables.get(tableId);
        if (table == null || table.getStatus() != TableStatus.OCCUPIED) {
            throw new TableNotOccupiedException("Table " + tableId + " is not currently occupied");
        }
        double subtotal = 0.0;
        for (Order order : tableOrders.get(tableId)) subtotal += order.subtotal();
        double tax = subtotal * 0.08;
        Bill bill = new Bill(subtotal, tax);
        table.setStatus(TableStatus.AVAILABLE);
        for (RestaurantObserver obs : observers) obs.onBillGenerated(tableId, bill);
        return bill;
    }
}
```

**python**

```python
class TableStatus:
    AVAILABLE = "AVAILABLE"
    OCCUPIED = "OCCUPIED"

class Table:
    def __init__(self, table_id, capacity):
        self.table_id = table_id
        self.capacity = capacity
        self.status = TableStatus.AVAILABLE

    def is_available(self):
        return self.status == TableStatus.AVAILABLE

class MenuItem:
    def __init__(self, name, price, prep_time_minutes):
        self.name = name
        self.price = price
        self.prep_time_minutes = prep_time_minutes

class TableFactory:
    def __init__(self):
        self.counters = {}

    def create_tables(self, capacity, count):
        created = []
        for _ in range(count):
            n = self.counters.get(capacity, 0) + 1
            self.counters[capacity] = n
            created.append(Table(f"T{capacity}-{n}", capacity))
        return created

class TableAssignmentStrategy:
    def assign_table(self, party_size, available_tables):
        raise NotImplementedError

class BestFitTableAssignmentStrategy(TableAssignmentStrategy):
    def assign_table(self, party_size, available_tables):
        best = None
        for t in available_tables:
            if t.capacity >= party_size:
                if best is None or t.capacity < best.capacity:
                    best = t
        return best

class Order:
    def __init__(self, order_id, table_id, items):
        self.order_id = order_id
        self.table_id = table_id
        self.items = items
        self.estimated_ready_minutes = 0
        self.status = "QUEUED"

    def own_prep_time_minutes(self):
        return max((item.prep_time_minutes for item in self.items), default=0)

    def subtotal(self):
        return sum(item.price for item in self.items)

class Bill:
    def __init__(self, subtotal, tax):
        self.subtotal = subtotal
        self.tax = tax

    def get_total(self):
        return self.subtotal + self.tax

class RestaurantObserver:
    def on_table_assigned(self, table, party_size): raise NotImplementedError
    def on_assignment_rejected(self, party_size, reason): raise NotImplementedError
    def on_order_placed(self, order): raise NotImplementedError
    def on_bill_generated(self, table_id, bill): raise NotImplementedError

class ConsoleRestaurantObserver(RestaurantObserver):
    def on_table_assigned(self, table, party_size):
        print(f"Table {table.table_id} assigned for party of {party_size}")

    def on_assignment_rejected(self, party_size, reason):
        print(f"Assignment rejected for party of {party_size}: {reason}")

    def on_order_placed(self, order):
        print(f"Order {order.order_id} placed for {order.table_id}, estimated ready in {order.estimated_ready_minutes} minutes")

    def on_bill_generated(self, table_id, bill):
        print(f"Bill for {table_id}: subtotal {bill.subtotal}, tax {bill.tax}, total {bill.get_total()}")

class NoTableAvailableException(Exception): pass
class InvalidOrderException(Exception): pass
class TableNotOccupiedException(Exception): pass

class RestaurantService:
    def __init__(self, assignment_strategy):
        self.tables = {}
        self.orders = {}
        self.table_orders = {}
        self.kitchen_queue = []
        self.assignment_strategy = assignment_strategy
        self.observers = []
        self.order_counter = 0

    def add_table(self, table):
        self.tables[table.table_id] = table
        self.table_orders[table.table_id] = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def assign_table(self, party_size):
        available = [t for t in self.tables.values() if t.is_available()]
        chosen = self.assignment_strategy.assign_table(party_size, available)
        if chosen is None:
            for obs in self.observers:
                obs.on_assignment_rejected(party_size, "No table available")
            raise NoTableAvailableException(f"No table available for party size {party_size}")
        chosen.status = TableStatus.OCCUPIED
        for obs in self.observers:
            obs.on_table_assigned(chosen, party_size)
        return chosen

    def place_order(self, table_id, items):
        if not items:
            raise InvalidOrderException("Order must contain at least one item")
        if table_id not in self.tables:
            raise InvalidOrderException(f"Unknown table: {table_id}")
        self.order_counter += 1
        order_id = f"ORD-{self.order_counter}"
        order = Order(order_id, table_id, items)
        ahead_minutes = sum(q.own_prep_time_minutes() for q in self.kitchen_queue)
        order.estimated_ready_minutes = ahead_minutes + order.own_prep_time_minutes()
        self.kitchen_queue.append(order)
        self.orders[order_id] = order
        self.table_orders[table_id].append(order)
        for obs in self.observers:
            obs.on_order_placed(order)
        return order

    def mark_order_ready(self, order_id):
        order = self.orders[order_id]
        order.status = "READY"
        self.kitchen_queue.remove(order)

    def close_table(self, table_id):
        table = self.tables.get(table_id)
        if table is None or table.status != TableStatus.OCCUPIED:
            raise TableNotOccupiedException(f"Table {table_id} is not currently occupied")
        subtotal = sum(order.subtotal() for order in self.table_orders[table_id])
        tax = subtotal * 0.08
        bill = Bill(subtotal, tax)
        table.status = TableStatus.AVAILABLE
        for obs in self.observers:
            obs.on_bill_generated(table_id, bill)
        return bill

def main():
    service = RestaurantService(BestFitTableAssignmentStrategy())
    service.add_observer(ConsoleRestaurantObserver())

    factory = TableFactory()
    for t in factory.create_tables(2, 1): service.add_table(t)
    for t in factory.create_tables(4, 1): service.add_table(t)
    for t in factory.create_tables(6, 1): service.add_table(t)
    for t in factory.create_tables(8, 1): service.add_table(t)

    burger = MenuItem("Burger", 12.0, 10)
    fries = MenuItem("Fries", 5.0, 5)
    steak = MenuItem("Steak", 25.0, 20)

    small = service.assign_table(2)
    mid_sized = service.assign_table(5)

    try:
        service.assign_table(9)
    except NoTableAvailableException as e:
        print(f"Caught expected: {e}")

    service.place_order(small.table_id, [burger, fries])
    service.place_order(mid_sized.table_id, [steak])

    service.close_table(small.table_id)
    service.close_table(mid_sized.table_id)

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
#include <algorithm>
#include <stdexcept>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double v) {
    char buf[64];
    for (int p = 1; p <= 17; p++) {
        snprintf(buf, sizeof(buf), "%.*g", p, v);
        if (strtod(buf, nullptr) == v) break;
    }
    string s = buf;
    if (s.find('.') == string::npos && s.find('e') == string::npos) s += ".0";
    return s;
}

enum class TableStatus { AVAILABLE, OCCUPIED };

class Table {
public:
    string tableId;
    int capacity;
    TableStatus status;

    Table() {}
    Table(string id, int cap) : tableId(id), capacity(cap), status(TableStatus::AVAILABLE) {}

    bool isAvailable() const { return status == TableStatus::AVAILABLE; }
};

class MenuItem {
public:
    string name;
    double price;
    int prepTimeMinutes;

    MenuItem() {}
    MenuItem(string n, double p, int prep) : name(n), price(p), prepTimeMinutes(prep) {}
};

class TableFactory {
    map<int, int> counters;

public:
    vector<Table> createTables(int capacity, int count) {
        vector<Table> created;
        for (int i = 0; i < count; i++) {
            int n = counters[capacity] + 1;
            counters[capacity] = n;
            created.push_back(Table("T" + to_string(capacity) + "-" + to_string(n), capacity));
        }
        return created;
    }
};

class TableAssignmentStrategy {
public:
    virtual Table* assignTable(int partySize, vector<Table*>& availableTables) = 0;
    virtual ~TableAssignmentStrategy() {}
};

class BestFitTableAssignmentStrategy : public TableAssignmentStrategy {
public:
    Table* assignTable(int partySize, vector<Table*>& availableTables) override {
        Table* best = nullptr;
        for (Table* t : availableTables) {
            if (t->capacity >= partySize) {
                if (best == nullptr || t->capacity < best->capacity) {
                    best = t;
                }
            }
        }
        return best;
    }
};

class Order {
public:
    string orderId;
    string tableId;
    vector<MenuItem> items;
    int estimatedReadyMinutes;
    string status;

    Order() : estimatedReadyMinutes(0) {}
    Order(string id, string tId, vector<MenuItem> its)
        : orderId(id), tableId(tId), items(its), estimatedReadyMinutes(0), status("QUEUED") {}

    int ownPrepTimeMinutes() const {
        int maxPrep = 0;
        for (auto& item : items) {
            maxPrep = max(maxPrep, item.prepTimeMinutes);
        }
        return maxPrep;
    }

    double subtotal() const {
        double total = 0.0;
        for (auto& item : items) {
            total += item.price;
        }
        return total;
    }
};

class Bill {
public:
    double subtotal;
    double tax;

    Bill() : subtotal(0.0), tax(0.0) {}
    Bill(double sub, double t) : subtotal(sub), tax(t) {}

    double getTotal() const { return subtotal + tax; }
};

class RestaurantObserver {
public:
    virtual void onTableAssigned(const Table& table, int partySize) = 0;
    virtual void onAssignmentRejected(int partySize, const string& reason) = 0;
    virtual void onOrderPlaced(const Order& order) = 0;
    virtual void onBillGenerated(const string& tableId, const Bill& bill) = 0;
    virtual ~RestaurantObserver() {}
};

class ConsoleRestaurantObserver : public RestaurantObserver {
public:
    void onTableAssigned(const Table& table, int partySize) override {
        cout << "Table " << table.tableId << " assigned for party of " << partySize << endl;
    }
    void onAssignmentRejected(int partySize, const string& reason) override {
        cout << "Assignment rejected for party of " << partySize << ": " << reason << endl;
    }
    void onOrderPlaced(const Order& order) override {
        cout << "Order " << order.orderId << " placed for " << order.tableId << ", estimated ready in " << order.estimatedReadyMinutes << " minutes" << endl;
    }
    void onBillGenerated(const string& tableId, const Bill& bill) override {
        cout << "Bill for " << tableId << ": subtotal " << formatDouble(bill.subtotal) << ", tax " << formatDouble(bill.tax) << ", total " << formatDouble(bill.getTotal()) << endl;
    }
};

class NoTableAvailableException : public runtime_error {
public: NoTableAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidOrderException : public runtime_error {
public: InvalidOrderException(const string& msg) : runtime_error(msg) {}
};
class TableNotOccupiedException : public runtime_error {
public: TableNotOccupiedException(const string& msg) : runtime_error(msg) {}
};

class RestaurantService {
    map<string, Table> tables;
    map<string, Order> orders;
    map<string, vector<string>> tableOrders;
    vector<string> kitchenQueue;
    shared_ptr<TableAssignmentStrategy> assignmentStrategy;
    vector<shared_ptr<RestaurantObserver>> observers;
    int orderCounter = 0;

public:
    RestaurantService(shared_ptr<TableAssignmentStrategy> strategy) : assignmentStrategy(strategy) {}

    void addTable(Table table) { tables.insert({table.tableId, table}); tableOrders[table.tableId] = {}; }
    void addObserver(shared_ptr<RestaurantObserver> observer) { observers.push_back(observer); }

    Table assignTable(int partySize) {
        vector<Table*> available;
        for (auto& entry : tables) {
            if (entry.second.isAvailable()) available.push_back(&entry.second);
        }
        Table* chosen = assignmentStrategy->assignTable(partySize, available);
        if (chosen == nullptr) {
            for (auto& obs : observers) obs->onAssignmentRejected(partySize, "No table available");
            throw NoTableAvailableException("No table available for party size " + to_string(partySize));
        }
        chosen->status = TableStatus::OCCUPIED;
        for (auto& obs : observers) obs->onTableAssigned(*chosen, partySize);
        return *chosen;
    }

    Order placeOrder(string tableId, vector<MenuItem> items) {
        if (items.empty()) throw InvalidOrderException("Order must contain at least one item");
        if (tables.find(tableId) == tables.end()) throw InvalidOrderException("Unknown table: " + tableId);
        orderCounter++;
        string orderId = "ORD-" + to_string(orderCounter);
        Order order(orderId, tableId, items);
        int aheadMinutes = 0;
        for (auto& qId : kitchenQueue) aheadMinutes += orders.at(qId).ownPrepTimeMinutes();
        order.estimatedReadyMinutes = aheadMinutes + order.ownPrepTimeMinutes();
        kitchenQueue.push_back(orderId);
        orders.insert({orderId, order});
        tableOrders[tableId].push_back(orderId);
        for (auto& obs : observers) obs->onOrderPlaced(orders.at(orderId));
        return orders.at(orderId);
    }

    void markOrderReady(string orderId) {
        orders.at(orderId).status = "READY";
        kitchenQueue.erase(remove(kitchenQueue.begin(), kitchenQueue.end(), orderId), kitchenQueue.end());
    }

    Bill closeTable(string tableId) {
        auto it = tables.find(tableId);
        if (it == tables.end() || it->second.status != TableStatus::OCCUPIED) {
            throw TableNotOccupiedException("Table " + tableId + " is not currently occupied");
        }
        double subtotal = 0.0;
        for (auto& orderId : tableOrders[tableId]) subtotal += orders.at(orderId).subtotal();
        double tax = subtotal * 0.08;
        Bill bill(subtotal, tax);
        it->second.status = TableStatus::AVAILABLE;
        for (auto& obs : observers) obs->onBillGenerated(tableId, bill);
        return bill;
    }
};

int main() {
    auto service = RestaurantService(make_shared<BestFitTableAssignmentStrategy>());
    service.addObserver(make_shared<ConsoleRestaurantObserver>());

    TableFactory factory;
    for (auto& t : factory.createTables(2, 1)) service.addTable(t);
    for (auto& t : factory.createTables(4, 1)) service.addTable(t);
    for (auto& t : factory.createTables(6, 1)) service.addTable(t);
    for (auto& t : factory.createTables(8, 1)) service.addTable(t);

    MenuItem burger("Burger", 12.0, 10);
    MenuItem fries("Fries", 5.0, 5);
    MenuItem steak("Steak", 25.0, 20);

    Table small = service.assignTable(2);
    Table midSized = service.assignTable(5);

    try {
        service.assignTable(9);
    } catch (NoTableAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.placeOrder(small.tableId, {burger, fries});
    service.placeOrder(midSized.tableId, {steak});

    service.closeTable(small.tableId);
    service.closeTable(midSized.tableId);

    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
	"sync"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type TableStatus int

const (
	Available TableStatus = iota
	Occupied
)

func (s TableStatus) String() string {
	if s == Available {
		return "AVAILABLE"
	}
	return "OCCUPIED"
}

type Table struct {
	tableID  string
	capacity int
	status   TableStatus
}

func NewTable(tableID string, capacity int) *Table {
	return &Table{tableID: tableID, capacity: capacity, status: Available}
}

func (t *Table) GetTableID() string           { return t.tableID }
func (t *Table) GetCapacity() int             { return t.capacity }
func (t *Table) GetStatus() TableStatus       { return t.status }
func (t *Table) SetStatus(status TableStatus) { t.status = status }
func (t *Table) IsAvailable() bool            { return t.status == Available }

type MenuItem struct {
	name            string
	price           float64
	prepTimeMinutes int
}

func NewMenuItem(name string, price float64, prepTimeMinutes int) *MenuItem {
	return &MenuItem{name: name, price: price, prepTimeMinutes: prepTimeMinutes}
}

func (m *MenuItem) GetName() string         { return m.name }
func (m *MenuItem) GetPrice() float64       { return m.price }
func (m *MenuItem) GetPrepTimeMinutes() int { return m.prepTimeMinutes }

type TableFactory struct {
	counters map[int]int
}

func NewTableFactory() *TableFactory {
	return &TableFactory{counters: make(map[int]int)}
}

func (f *TableFactory) CreateTables(capacity int, count int) []*Table {
	created := []*Table{}
	for i := 0; i < count; i++ {
		n := f.counters[capacity] + 1
		f.counters[capacity] = n
		created = append(created, NewTable(fmt.Sprintf("T%d-%d", capacity, n), capacity))
	}
	return created
}

type TableAssignmentStrategy interface {
	AssignTable(partySize int, availableTables []*Table) *Table
}

type BestFitTableAssignmentStrategy struct{}

func (s *BestFitTableAssignmentStrategy) AssignTable(partySize int, availableTables []*Table) *Table {
	var best *Table
	for _, t := range availableTables {
		if t.GetCapacity() >= partySize {
			if best == nil || t.GetCapacity() < best.GetCapacity() {
				best = t
			}
		}
	}
	return best
}

type Order struct {
	orderID               string
	tableID               string
	items                 []*MenuItem
	estimatedReadyMinutes int
	status                string
}

func NewOrder(orderID string, tableID string, items []*MenuItem) *Order {
	return &Order{orderID: orderID, tableID: tableID, items: items, status: "QUEUED"}
}

func (o *Order) GetOrderID() string                   { return o.orderID }
func (o *Order) GetTableID() string                   { return o.tableID }
func (o *Order) GetItems() []*MenuItem                { return o.items }
func (o *Order) GetEstimatedReadyMinutes() int        { return o.estimatedReadyMinutes }
func (o *Order) SetEstimatedReadyMinutes(minutes int) { o.estimatedReadyMinutes = minutes }
func (o *Order) GetStatus() string                    { return o.status }
func (o *Order) SetStatus(status string)              { o.status = status }

func (o *Order) OwnPrepTimeMinutes() int {
	maxPrep := 0
	for _, item := range o.items {
		if item.GetPrepTimeMinutes() > maxPrep {
			maxPrep = item.GetPrepTimeMinutes()
		}
	}
	return maxPrep
}

func (o *Order) Subtotal() float64 {
	total := 0.0
	for _, item := range o.items {
		total += item.GetPrice()
	}
	return total
}

type Bill struct {
	subtotal float64
	tax      float64
}

func NewBill(subtotal float64, tax float64) *Bill {
	return &Bill{subtotal: subtotal, tax: tax}
}

func (b *Bill) GetSubtotal() float64 { return b.subtotal }
func (b *Bill) GetTax() float64      { return b.tax }
func (b *Bill) GetTotal() float64    { return b.subtotal + b.tax }

type RestaurantObserver interface {
	OnTableAssigned(table *Table, partySize int)
	OnAssignmentRejected(partySize int, reason string)
	OnOrderPlaced(order *Order)
	OnBillGenerated(tableID string, bill *Bill)
}

type ConsoleRestaurantObserver struct{}

func (c *ConsoleRestaurantObserver) OnTableAssigned(table *Table, partySize int) {
	fmt.Printf("Table %s assigned for party of %d\n", table.GetTableID(), partySize)
}

func (c *ConsoleRestaurantObserver) OnAssignmentRejected(partySize int, reason string) {
	fmt.Printf("Assignment rejected for party of %d: %s\n", partySize, reason)
}

func (c *ConsoleRestaurantObserver) OnOrderPlaced(order *Order) {
	fmt.Printf("Order %s placed for %s, estimated ready in %d minutes\n", order.GetOrderID(), order.GetTableID(), order.GetEstimatedReadyMinutes())
}

func (c *ConsoleRestaurantObserver) OnBillGenerated(tableID string, bill *Bill) {
	fmt.Printf("Bill for %s: subtotal %s, tax %s, total %s\n", tableID, formatDouble(bill.GetSubtotal()), formatDouble(bill.GetTax()), formatDouble(bill.GetTotal()))
}

type NoTableAvailableException struct{ msg string }

func (e *NoTableAvailableException) Error() string { return e.msg }

type InvalidOrderException struct{ msg string }

func (e *InvalidOrderException) Error() string { return e.msg }

type TableNotOccupiedException struct{ msg string }

func (e *TableNotOccupiedException) Error() string { return e.msg }

type RestaurantService struct {
	mu                 sync.Mutex
	tables             map[string]*Table
	tableIDs           []string
	orders             map[string]*Order
	tableOrders        map[string][]*Order
	kitchenQueue       []*Order
	assignmentStrategy TableAssignmentStrategy
	observers          []RestaurantObserver
	orderCounter       int
}

func NewRestaurantService(assignmentStrategy TableAssignmentStrategy) *RestaurantService {
	return &RestaurantService{
		tables:             make(map[string]*Table),
		orders:             make(map[string]*Order),
		tableOrders:        make(map[string][]*Order),
		assignmentStrategy: assignmentStrategy,
	}
}

func (r *RestaurantService) AddTable(table *Table) {
	r.tables[table.GetTableID()] = table
	r.tableIDs = append(r.tableIDs, table.GetTableID())
	r.tableOrders[table.GetTableID()] = []*Order{}
}

func (r *RestaurantService) AddObserver(observer RestaurantObserver) {
	r.observers = append(r.observers, observer)
}

func (r *RestaurantService) AssignTable(partySize int) (*Table, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	available := []*Table{}
	for _, id := range r.tableIDs {
		t := r.tables[id]
		if t.IsAvailable() {
			available = append(available, t)
		}
	}
	chosen := r.assignmentStrategy.AssignTable(partySize, available)
	if chosen == nil {
		for _, obs := range r.observers {
			obs.OnAssignmentRejected(partySize, "No table available")
		}
		return nil, &NoTableAvailableException{fmt.Sprintf("No table available for party size %d", partySize)}
	}
	chosen.SetStatus(Occupied)
	for _, obs := range r.observers {
		obs.OnTableAssigned(chosen, partySize)
	}
	return chosen, nil
}

func (r *RestaurantService) PlaceOrder(tableID string, items []*MenuItem) (*Order, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if len(items) == 0 {
		return nil, &InvalidOrderException{"Order must contain at least one item"}
	}
	if _, ok := r.tables[tableID]; !ok {
		return nil, &InvalidOrderException{"Unknown table: " + tableID}
	}
	r.orderCounter++
	orderID := fmt.Sprintf("ORD-%d", r.orderCounter)
	order := NewOrder(orderID, tableID, items)
	aheadMinutes := 0
	for _, queued := range r.kitchenQueue {
		aheadMinutes += queued.OwnPrepTimeMinutes()
	}
	order.SetEstimatedReadyMinutes(aheadMinutes + order.OwnPrepTimeMinutes())
	r.kitchenQueue = append(r.kitchenQueue, order)
	r.orders[orderID] = order
	r.tableOrders[tableID] = append(r.tableOrders[tableID], order)
	for _, obs := range r.observers {
		obs.OnOrderPlaced(order)
	}
	return order, nil
}

func (r *RestaurantService) MarkOrderReady(orderID string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	order := r.orders[orderID]
	order.SetStatus("READY")
	for i, queued := range r.kitchenQueue {
		if queued == order {
			r.kitchenQueue = append(r.kitchenQueue[:i], r.kitchenQueue[i+1:]...)
			break
		}
	}
}

func (r *RestaurantService) CloseTable(tableID string) (*Bill, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	table, ok := r.tables[tableID]
	if !ok || table.GetStatus() != Occupied {
		return nil, &TableNotOccupiedException{"Table " + tableID + " is not currently occupied"}
	}
	subtotal := 0.0
	for _, order := range r.tableOrders[tableID] {
		subtotal += order.Subtotal()
	}
	tax := subtotal * 0.08
	bill := NewBill(subtotal, tax)
	table.SetStatus(Available)
	for _, obs := range r.observers {
		obs.OnBillGenerated(tableID, bill)
	}
	return bill, nil
}

func main() {
	service := NewRestaurantService(&BestFitTableAssignmentStrategy{})
	service.AddObserver(&ConsoleRestaurantObserver{})

	factory := NewTableFactory()
	for _, t := range factory.CreateTables(2, 1) {
		service.AddTable(t)
	}
	for _, t := range factory.CreateTables(4, 1) {
		service.AddTable(t)
	}
	for _, t := range factory.CreateTables(6, 1) {
		service.AddTable(t)
	}
	for _, t := range factory.CreateTables(8, 1) {
		service.AddTable(t)
	}

	burger := NewMenuItem("Burger", 12.0, 10)
	fries := NewMenuItem("Fries", 5.0, 5)
	steak := NewMenuItem("Steak", 25.0, 20)

	small, _ := service.AssignTable(2)
	midSized, _ := service.AssignTable(5)

	if _, err := service.AssignTable(9); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	service.PlaceOrder(small.GetTableID(), []*MenuItem{burger, fries})
	service.PlaceOrder(midSized.GetTableID(), []*MenuItem{steak})

	service.CloseTable(small.GetTableID())
	service.CloseTable(midSized.GetTableID())
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

class Program
{
    public static string FormatDouble(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf(".") < 0 && s.IndexOf("E") < 0) s += ".0";
        return s;
    }

    static void Main(string[] args)
    {
        RestaurantService service = new RestaurantService(new BestFitTableAssignmentStrategy());
        service.AddObserver(new ConsoleRestaurantObserver());

        TableFactory factory = new TableFactory();
        foreach (Table t in factory.CreateTables(2, 1)) service.AddTable(t);
        foreach (Table t in factory.CreateTables(4, 1)) service.AddTable(t);
        foreach (Table t in factory.CreateTables(6, 1)) service.AddTable(t);
        foreach (Table t in factory.CreateTables(8, 1)) service.AddTable(t);

        MenuItem burger = new MenuItem("Burger", 12.0, 10);
        MenuItem fries = new MenuItem("Fries", 5.0, 5);
        MenuItem steak = new MenuItem("Steak", 25.0, 20);

        Table small = service.AssignTable(2);
        Table midSized = service.AssignTable(5);

        try
        {
            service.AssignTable(9);
        }
        catch (NoTableAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.PlaceOrder(small.GetTableId(), new List<MenuItem> { burger, fries });
        service.PlaceOrder(midSized.GetTableId(), new List<MenuItem> { steak });

        service.CloseTable(small.GetTableId());
        service.CloseTable(midSized.GetTableId());
    }
}

enum TableStatus
{
    AVAILABLE,
    OCCUPIED
}

class Table
{
    private readonly string tableId;
    private readonly int capacity;
    private TableStatus status;

    public Table(string tableId, int capacity)
    {
        this.tableId = tableId;
        this.capacity = capacity;
        this.status = TableStatus.AVAILABLE;
    }

    public string GetTableId() { return tableId; }
    public int GetCapacity() { return capacity; }
    public TableStatus GetStatus() { return status; }
    public void SetStatus(TableStatus status) { this.status = status; }
    public bool IsAvailable() { return status == TableStatus.AVAILABLE; }
}

class MenuItem
{
    private readonly string name;
    private readonly double price;
    private readonly int prepTimeMinutes;

    public MenuItem(string name, double price, int prepTimeMinutes)
    {
        this.name = name;
        this.price = price;
        this.prepTimeMinutes = prepTimeMinutes;
    }

    public string GetName() { return name; }
    public double GetPrice() { return price; }
    public int GetPrepTimeMinutes() { return prepTimeMinutes; }
}

class TableFactory
{
    private readonly Dictionary<int, int> counters = new Dictionary<int, int>();

    public List<Table> CreateTables(int capacity, int count)
    {
        List<Table> created = new List<Table>();
        for (int i = 0; i < count; i++)
        {
            int current;
            counters.TryGetValue(capacity, out current);
            int n = current + 1;
            counters[capacity] = n;
            created.Add(new Table("T" + capacity + "-" + n, capacity));
        }
        return created;
    }
}

interface TableAssignmentStrategy
{
    Table AssignTable(int partySize, ICollection<Table> availableTables);
}

class BestFitTableAssignmentStrategy : TableAssignmentStrategy
{
    public Table AssignTable(int partySize, ICollection<Table> availableTables)
    {
        Table best = null;
        foreach (Table t in availableTables)
        {
            if (t.GetCapacity() >= partySize)
            {
                if (best == null || t.GetCapacity() < best.GetCapacity())
                {
                    best = t;
                }
            }
        }
        return best;
    }
}

class Order
{
    private readonly string orderId;
    private readonly string tableId;
    private readonly List<MenuItem> items;
    private int estimatedReadyMinutes;
    private string status;

    public Order(string orderId, string tableId, List<MenuItem> items)
    {
        this.orderId = orderId;
        this.tableId = tableId;
        this.items = items;
        this.status = "QUEUED";
    }

    public string GetOrderId() { return orderId; }
    public string GetTableId() { return tableId; }
    public List<MenuItem> GetItems() { return items; }
    public int GetEstimatedReadyMinutes() { return estimatedReadyMinutes; }
    public void SetEstimatedReadyMinutes(int minutes) { this.estimatedReadyMinutes = minutes; }
    public string GetStatus() { return status; }
    public void SetStatus(string status) { this.status = status; }

    public int OwnPrepTimeMinutes()
    {
        int max = 0;
        foreach (MenuItem item in items)
        {
            max = Math.Max(max, item.GetPrepTimeMinutes());
        }
        return max;
    }

    public double Subtotal()
    {
        double total = 0.0;
        foreach (MenuItem item in items)
        {
            total += item.GetPrice();
        }
        return total;
    }
}

class Bill
{
    private readonly double subtotal;
    private readonly double tax;

    public Bill(double subtotal, double tax)
    {
        this.subtotal = subtotal;
        this.tax = tax;
    }

    public double GetSubtotal() { return subtotal; }
    public double GetTax() { return tax; }
    public double GetTotal() { return subtotal + tax; }
}

interface RestaurantObserver
{
    void OnTableAssigned(Table table, int partySize);
    void OnAssignmentRejected(int partySize, string reason);
    void OnOrderPlaced(Order order);
    void OnBillGenerated(string tableId, Bill bill);
}

class ConsoleRestaurantObserver : RestaurantObserver
{
    public void OnTableAssigned(Table table, int partySize)
    {
        Console.WriteLine("Table " + table.GetTableId() + " assigned for party of " + partySize);
    }

    public void OnAssignmentRejected(int partySize, string reason)
    {
        Console.WriteLine("Assignment rejected for party of " + partySize + ": " + reason);
    }

    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Order " + order.GetOrderId() + " placed for " + order.GetTableId() + ", estimated ready in " + order.GetEstimatedReadyMinutes() + " minutes");
    }

    public void OnBillGenerated(string tableId, Bill bill)
    {
        Console.WriteLine("Bill for " + tableId + ": subtotal " + Program.FormatDouble(bill.GetSubtotal()) + ", tax " + Program.FormatDouble(bill.GetTax()) + ", total " + Program.FormatDouble(bill.GetTotal()));
    }
}

class NoTableAvailableException : Exception
{
    public NoTableAvailableException(string msg) : base(msg) { }
}

class InvalidOrderException : Exception
{
    public InvalidOrderException(string msg) : base(msg) { }
}

class TableNotOccupiedException : Exception
{
    public TableNotOccupiedException(string msg) : base(msg) { }
}

class RestaurantService
{
    private readonly object sync = new object();
    private readonly Dictionary<string, Table> tables = new Dictionary<string, Table>();
    private readonly List<string> tableIds = new List<string>();
    private readonly Dictionary<string, Order> orders = new Dictionary<string, Order>();
    private readonly Dictionary<string, List<Order>> tableOrders = new Dictionary<string, List<Order>>();
    private readonly List<Order> kitchenQueue = new List<Order>();
    private readonly TableAssignmentStrategy assignmentStrategy;
    private readonly List<RestaurantObserver> observers = new List<RestaurantObserver>();
    private int orderCounter = 0;

    public RestaurantService(TableAssignmentStrategy assignmentStrategy)
    {
        this.assignmentStrategy = assignmentStrategy;
    }

    public void AddTable(Table table)
    {
        tables[table.GetTableId()] = table;
        tableIds.Add(table.GetTableId());
        tableOrders[table.GetTableId()] = new List<Order>();
    }

    public void AddObserver(RestaurantObserver observer) { observers.Add(observer); }

    public Table AssignTable(int partySize)
    {
        lock (sync)
        {
            List<Table> available = new List<Table>();
            foreach (string id in tableIds)
            {
                Table t = tables[id];
                if (t.IsAvailable()) available.Add(t);
            }
            Table chosen = assignmentStrategy.AssignTable(partySize, available);
            if (chosen == null)
            {
                foreach (RestaurantObserver obs in observers) obs.OnAssignmentRejected(partySize, "No table available");
                throw new NoTableAvailableException("No table available for party size " + partySize);
            }
            chosen.SetStatus(TableStatus.OCCUPIED);
            foreach (RestaurantObserver obs in observers) obs.OnTableAssigned(chosen, partySize);
            return chosen;
        }
    }

    public Order PlaceOrder(string tableId, List<MenuItem> items)
    {
        lock (sync)
        {
            if (items == null || items.Count == 0) throw new InvalidOrderException("Order must contain at least one item");
            if (!tables.ContainsKey(tableId)) throw new InvalidOrderException("Unknown table: " + tableId);
            orderCounter++;
            string orderId = "ORD-" + orderCounter;
            Order order = new Order(orderId, tableId, items);
            int aheadMinutes = kitchenQueue.Sum(queued => queued.OwnPrepTimeMinutes());
            order.SetEstimatedReadyMinutes(aheadMinutes + order.OwnPrepTimeMinutes());
            kitchenQueue.Add(order);
            orders[orderId] = order;
            tableOrders[tableId].Add(order);
            foreach (RestaurantObserver obs in observers) obs.OnOrderPlaced(order);
            return order;
        }
    }

    public void MarkOrderReady(string orderId)
    {
        lock (sync)
        {
            Order order = orders[orderId];
            order.SetStatus("READY");
            kitchenQueue.Remove(order);
        }
    }

    public Bill CloseTable(string tableId)
    {
        lock (sync)
        {
            Table table;
            if (!tables.TryGetValue(tableId, out table) || table.GetStatus() != TableStatus.OCCUPIED)
            {
                throw new TableNotOccupiedException("Table " + tableId + " is " + "not currently occupied");
            }
            double subtotal = 0.0;
            foreach (Order order in tableOrders[tableId]) subtotal += order.Subtotal();
            double tax = subtotal * 0.08;
            Bill bill = new Bill(subtotal, tax);
            table.SetStatus(TableStatus.AVAILABLE);
            foreach (RestaurantObserver obs in observers) obs.OnBillGenerated(tableId, bill);
            return bill;
        }
    }
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/restaurant/
  Table.java
  TableStatus.java
  MenuItem.java
  TableFactory.java
  TableAssignmentStrategy.java
  BestFitTableAssignmentStrategy.java
  Order.java
  Bill.java
  RestaurantObserver.java
  ConsoleRestaurantObserver.java
  RestaurantService.java
  exceptions/
    NoTableAvailableException.java
    InvalidOrderException.java
    TableNotOccupiedException.java
  Main.java
```

**python**

```python
restaurant/
  __init__.py
  table.py
  menu_item.py
  table_factory.py
  assignment_strategy.py
  order.py
  bill.py
  restaurant_observer.py
  exceptions.py
  restaurant_service.py
  main.py
```

**cpp**

```cpp
restaurant/
  include/
    Table.h
    MenuItem.h
    TableFactory.h
    TableAssignmentStrategy.h
    Order.h
    Bill.h
    RestaurantObserver.h
    Exceptions.h
    RestaurantService.h
  src/
    TableFactory.cpp
    BestFitTableAssignmentStrategy.cpp
    RestaurantService.cpp
    main.cpp
```

**csharp**

```csharp
restaurant/
  Table.cs
  MenuItem.cs
  TableFactory.cs
  AssignmentStrategy.cs
  Order.cs
  Bill.cs
  RestaurantObserver.cs
  Exceptions.cs
  RestaurantService.cs
  Program.cs
```

**go**

```go
restaurant/
  table.go
  menu_item.go
  table_factory.go
  assignment_strategy.go
  order.go
  bill.go
  restaurant_observer.go
  exceptions.go
  restaurant_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/main/java/restaurant/",
            "  Table.java",
            "  TableStatus.java",
            "  MenuItem.java",
            "  TableFactory.java",
            "  TableAssignmentStrategy.java",
            "  BestFitTableAssignmentStrategy.java",
            "  Order.java",
            "  Bill.java",
            "  RestaurantObserver.java",
            "  ConsoleRestaurantObserver.java",
            "  RestaurantService.java",
            "  exceptions/",
            "    NoTableAvailableException.java",
            "    InvalidOrderException.java",
            "    TableNotOccupiedException.java",
            "  Main.java"
        };
        for (String line : lines) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why best-fit rather than first-available? First-available could seat a party of two at an empty eight-top, blocking it from a future large party; best-fit preserves large tables for large parties.
- Why is an order's own prep time the maximum of its items rather than the sum? Because a real kitchen typically works on the items of one order in parallel (different stations), so the order is only as slow as its slowest item.
- How would you support multiple kitchen stations instead of one serial queue? Partition MenuItem by a station field and maintain one FIFO queue per station, with an order's estimated ready time becoming the maximum across the stations its items touch.

---

## Trade-offs & Alternative Designs

- **Best-fit vs first-available table assignment:** best-fit uses floor space more efficiently at the cost of a full O(tables) scan instead of stopping at the first match; for a restaurant-sized table count this is a clearly worthwhile trade.
- **Single serial kitchen queue vs per-station queues:** a single queue is simple to reason about and implement, at the cost of not reflecting how most real kitchens actually parallelize work across stations.
- **One-time ready-time estimate vs live recalculation:** a one-time estimate is cheap to compute and simple to test, at the cost of becoming stale if an earlier order runs long.

---

## Production Considerations & Best Practices

- Persist tables, orders, and menu items in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit seating/order/billing events to a message queue so downstream systems (kitchen display, receipt printer, analytics) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to placeOrder so retried network requests cannot create duplicate orders.
- Expose metrics on average kitchen queue wait time to help staffing decisions during peak hours.
