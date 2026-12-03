# Hotel Management System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: Airbnb, MakeMyTrip, OYO · Full Access

Source: https://algorithmxlr8.io/lld-problems/hotel-management-system

## Content

## 1. Problem Statement

Design a **Hotel Management System** that lets guests book a room for a specific date range. The system must guarantee that a room is never booked for two overlapping stays, while correctly allowing one guest to check in on the exact day another checks out.- **Actors:** guests requesting a room for a specific check-in and check-out date.
- **Scope:** a hotel with a fixed room inventory across multiple room types, date-range-based availability.
- **Goal:** guarantee no room is ever double-booked for overlapping nights, while correctly allowing back-to-back stays.

The one rule this entire system exists to enforce: **a room can never have two reservations whose date ranges genuinely overlap, but a checkout day and the next check-in day on the very same date is perfectly valid.** Getting that boundary exactly right is the whole problem.

---

## 2. Functional Requirements

1. The system shall let a guest request a specific room for a specific check-in and check-out date.
2. The system shall reject a booking if the requested date range overlaps any existing reservation for that room.
3. The system shall allow a new reservation to check in on the exact day an existing reservation checks out.
4. The system shall calculate the total price based on the room’s type and the number of nights booked.
5. The system shall notify listeners of every booking outcome, confirmed or rejected.

---

## 3. Non-Functional Requirements

![](../images/hotel-management-system/1784900540063-605809308.png)

- **No overlap:** a room must never carry two reservations that genuinely share even one night.
- **Correctness at boundaries:** a checkout day and the next checkin day being the same date must be correctly treated as non-overlapping, not rejected.
- **Extensibility:** new room types and new pricing rules (like seasonal rates) must be addable without rewriting the booking flow.
- **Observability:** every booking outcome must be visible to anything watching the system.
- **Thread Safety:** two guests requesting the same room with overlapping dates at nearly the same moment must never both succeed.

---

## 4. Clarifying Questions

1. Should cancellation be supported, freeing up a room’s previously booked date range?
2. Do different room types need different cancellation policies or minimum stay lengths?
3. Should pricing support more than a fixed nightly rate, like weekend or seasonal pricing?
4. Is a single hotel enough, or do we need to support a chain with many properties?
5. Should the system support searching for any available room of a given type within a date range, not just checking one specific room id?

---

## 5. Assumptions & Constraints

- Dates are modeled as simple integer day numbers for this design, a real system would use an actual date type, the overlap logic itself is identical either way.
- This design implements a fixed StandardRoomPricingStrategy, the pricing mechanism itself is pluggable for future strategies like seasonal pricing.
- A checkout day and the next checkin day being identical is explicitly valid, matching standard hotel industry practice.
- Cancellation is discussed as follow-up work, not implemented in the core flow shown here.
- This design covers a single hotel’s room inventory, a real system would layer a Hotel/Chain hierarchy above it, discussed in Improvements.

---

## 6. Core Entities

![](../images/hotel-management-system/1784900541782-678524318.png)

- **Room:** one physical room, identified by id, with a fixed type.
- **Reservation:** one confirmed stay, its room, guest, and date range.
- **RoomPricingStrategy:** however a room type’s nightly rate gets decided.
- **ReservationObserver:** anything that wants to react to a booking succeeding or failing.
- **HotelReservationService:** the orchestrator running the overlap-check-and-book flow.

---

## 7. Relationships Between Entities

![](../images/hotel-management-system/1784900543223-900374987.png)

- **Association:** HotelReservationService is associated with every Room and every Reservation, neither owns the other’s lifecycle directly.
- **Association:** a Reservation references its Room by id, allowing many reservations to exist for the same room across different, non-overlapping date ranges.
- **Association:** HotelReservationService is associated with a RoomPricingStrategy and zero or more ReservationObservers, both swappable independently.
- **Realization:** StandardRoomPricingStrategy realizes RoomPricingStrategy; ConsoleReservationObserver realizes ReservationObserver.

---

## 8. UML Class Diagram

![](../images/hotel-management-system/1784900556881-106793297.png)

Notice that Reservation itself has no overlap-checking logic at all, that entire responsibility lives in HotelReservationService.isRoomAvailable(). This keeps Reservation a simple, predictable data holder.

---

## 9. Design Patterns Used

Three patterns keep this design correct and genuinely extensible.

---

### 9.1 Strategy Pattern

![](../images/hotel-management-system/1784900544706-801000300.png)

**Why needed:** nightly rates vary by room type today, and may need to vary by season or demand tomorrow. **Why best:** HotelReservationService only ever calls pricingStrategy.getPricePerNight(type), it never hardcodes a rate itself. **What it solves:** lets pricing evolve independently of the booking and overlap-checking logic.

---

### 9.2 Observer Pattern

![](../images/hotel-management-system/1784900546156-968071087.png)

**Why needed:** a real system needs to send confirmation emails and update a front-desk dashboard, all reacting to the same booking outcome. **Why best:** new observer types can be added freely with zero changes to the booking flow itself. **What it solves:** keeps notification concerns fully decoupled from the reservation logic.

---

### 9.3 Factory Pattern

![](../images/hotel-management-system/1784900547621-358649895.png)

**Why needed:** manually constructing every Room object for a large hotel by hand would be repetitive and error-prone. **Why best:** RoomFactory centralizes exactly how room ids and types are generated, in one tested place. **What it solves:** makes building a hotel’s room inventory a single, reliable method call.

---

## 10. Class Design

- **Room:** responsibility is holding an id and a type. Attributes: id, type. Methods: getId(), getType().
- **Reservation:** responsibility is holding one confirmed stay’s details. Attributes: id, roomId, guestName, checkInDay, checkOutDay.
- **HotelReservationService:** responsibility is running the entire overlap-check-and-book workflow. Attributes: rooms, reservations, pricingStrategy, observers, reservationCounter. Methods: isRoomAvailable(), bookRoom(), addObserver().

---

## 11. Interface Design

![](../images/hotel-management-system/1784900549299-891532097.png)

**RoomPricingStrategy** isolates how a nightly rate is calculated. **ReservationObserver** isolates reactions to booking outcomes, letting any number of independent systems watch the same reservation service.

---

## 12. Sequence Diagrams

Three workflows matter most: a successful booking, a rejected overlapping booking, and the tricky back-to-back boundary case.

---

### 12.1 A Successful Booking

![](../images/hotel-management-system/1784900558867-689146060.png)

The overlap check runs against every existing reservation for that specific room before anything is ever created.

---

### 12.2 A Rejected Overlapping Booking

![](../images/hotel-management-system/1784900560782-376383876.png)

The rejection happens before any reservation object is created, the room’s existing bookings are left completely untouched.

---

### 12.3 The Back-to-Back Boundary Case

![](../images/hotel-management-system/1784900562370-42413098.png)

This is the case that separates a correct implementation from a subtly broken one, checkIn equal to an existing checkOut must NOT be treated as an overlap, the strict less-than comparisons in the overlap formula are exactly what make this work.

---

## 13. Important Workflows

![](../images/hotel-management-system/1784900550966-924075881.png)

- **Happy path:** the date range is valid and does not overlap any existing reservation, the booking is confirmed with a correctly calculated price.
- **Failure, invalid range:** checkIn is not strictly before checkOut, the booking is rejected immediately without ever touching the reservation list.
- **Failure, overlap:** the requested range genuinely overlaps an existing reservation for that room, the booking is rejected with no state change.
- **Edge success, back-to-back:** the requested checkIn exactly equals an existing reservation’s checkOut, correctly allowed.

---

## 14. Public APIs / Methods

- **HotelReservationService.bookRoom(roomId, guestName, checkIn, checkOut):** the single entry point for attempting a booking.
- **HotelReservationService.isRoomAvailable(roomId, checkIn, checkOut):** the core overlap check every booking decision is built on.
- **HotelReservationService.addObserver(ReservationObserver):** registers a new observer for booking outcomes.
- **RoomFactory.createRooms(singleCount, doubleCount, suiteCount):** the only way room inventories are built in this design.

---

## 15. Exception Handling

![](../images/hotel-management-system/1784900553066-547209682.png)

- **Invalid input:** a checkIn day on or after the checkOut day is rejected immediately, before any overlap logic is even attempted.
- **Resource unavailable:** a room id that does not exist in the hotel’s inventory is rejected the same way as an overlapping request.
- **Business-rule violation:** the overlap check is the single source of truth for availability, there is no code path that can create two genuinely overlapping reservations for the same room.
- **System failure:** a broken reservation observer throwing an exception should be caught per-listener, never allowed to prevent a valid booking from actually confirming.

---

## 16. Concurrency Considerations

![](../images/hotel-management-system/1784900554685-548532715.png)

bookRoom() reads the full reservation list during the overlap check, then writes a new reservation, as two separate steps. If two requests for overlapping dates on the same room run concurrently, both could pass the overlap check before either inserts. **The entire check-and-insert sequence must be synchronized**, ideally scoped per room (a lock per room id) rather than one global lock, so bookings for different rooms are never needlessly serialized against each other.

---

## 17. Extensibility Discussion

- Adding seasonal pricing (higher rates during peak dates) requires only a new RoomPricingStrategy implementation, zero changes to the booking flow.
- Adding an EmailConfirmationObserver that sends a real confirmation email is a pure ReservationObserver implementation.
- Supporting cancellation would add a cancelReservation() method that removes a Reservation from the list, the existing isRoomAvailable() logic needs no changes at all.
- Future work: searching for "any available room of type DOUBLE for these dates" would layer a new query method on top of isRoomAvailable(), reusing it directly rather than duplicating overlap logic.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Room only holds identity and type, Reservation only holds stay details, HotelReservationService only orchestrates the booking workflow.
- **Open/Closed:** new pricing strategies and observer types can be added without modifying the existing, already-correct overlap-checking logic.
- **Liskov Substitution:** any RoomPricingStrategy or ReservationObserver implementation can be substituted freely without HotelReservationService needing to know which one it has.
- **Interface Segregation:** RoomPricingStrategy exposes exactly one method, ReservationObserver exposes exactly the two events it genuinely needs.
- **Dependency Inversion:** HotelReservationService depends on the RoomPricingStrategy and ReservationObserver abstractions, never on a specific concrete implementation.

---

## 19. Edge Cases

- A one-night stay (checkOut equals checkIn plus one): correctly priced for exactly one night, not zero.
- Two back-to-back reservations meeting at the exact same day: both must be allowed, this is the core boundary case the overlap formula is specifically designed to get right.
- A room with zero existing reservations: the very first booking request for it always succeeds, since the overlap loop simply finds nothing to compare against.
- A reservation request spanning many existing reservations at once (a very long stay): the overlap check must catch a conflict with ANY of them, not just the first one found.

---

## 20. Complexity Analysis

- **isRoomAvailable():** O(n) where n is the number of existing reservations for that specific room, each compared with a constant-time overlap check.
- **bookRoom():** O(n) overall, dominated entirely by the overlap check.
- **RoomFactory.createRooms():** O(singleCount plus doubleCount plus suiteCount), directly proportional to the inventory size.
- **Space:** O(total rooms) for the room map, O(total reservations) for the reservation list.

---

## 21. Database Design

![](../images/hotel-management-system/1784900564001-738504272.png)

HOTEL stores the property itself, ROOM tracks every room’s type within that hotel, and RESERVATION records each confirmed stay with its exact date range and price, the same overlap-checking query this design implements in memory translates directly into a SQL range-overlap query against this schema.

---

## 22. Improvements & Follow-Up Questions

- How would you index reservations per room (e.g. sorted by checkInDay) to make the overlap check faster than a linear scan for a very busy room?
- How would you extend this design to support searching across all rooms of a given type for available dates?
- How would you implement cancellation and, if needed, partial refunds based on how close to check-in the cancellation happens?
- How would you extend this design to a multi-property hotel chain, searching availability across many hotels at once?

---

## Complete Code Implementation

**Room and RoomFactory:**

**java**

```java
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        List<Room> rooms = RoomFactory.createRooms(2, 1, 1);
        System.out.println("Created " + rooms.size() + " rooms");
        for (Room room : rooms) {
            System.out.println(room.getId() + " " + room.getType());
        }
    }
}

// One physical room, identified by id, with a fixed type that drives pricing
class Room {
    private String id;   // e.g. "D1"
    private String type; // "SINGLE", "DOUBLE", or "SUITE"

    Room(String id, String type) {
        this.id = id;
        this.type = type;
    }

    String getId() {
        return id; // simple accessor
    }

    String getType() {
        return type; // simple accessor
    }
}

// Factory pattern: builds a full room inventory from just three counts,
// instead of every caller manually constructing each Room by hand
class RoomFactory {
    static List<Room> createRooms(int singleCount, int doubleCount, int suiteCount) {
        List<Room> rooms = new ArrayList<>();
        for (int i = 1; i <= singleCount; i++) {
            rooms.add(new Room("S" + i, "SINGLE")); // S1, S2, ...
        }
        for (int i = 1; i <= doubleCount; i++) {
            rooms.add(new Room("D" + i, "DOUBLE")); // D1, D2, ...
        }
        for (int i = 1; i <= suiteCount; i++) {
            rooms.add(new Room("U" + i, "SUITE")); // U1, U2, ... (U for suite, D already taken)
        }
        return rooms; // hand back the fully assembled inventory
    }
}
```

**python**

```python
# One physical room, identified by id, with a fixed type that drives pricing
class Room:
    def __init__(self, room_id, room_type):
        self.id = room_id      # e.g. "D1"
        self.type = room_type  # "SINGLE", "DOUBLE", or "SUITE"


# Factory pattern: builds a full room inventory from just three counts,
# instead of every caller manually constructing each Room by hand
class RoomFactory:
    @staticmethod
    def create_rooms(single_count, double_count, suite_count):
        rooms = []
        for i in range(1, single_count + 1):
            rooms.append(Room(f"S{i}", "SINGLE"))  # S1, S2, ...
        for i in range(1, double_count + 1):
            rooms.append(Room(f"D{i}", "DOUBLE"))  # D1, D2, ...
        for i in range(1, suite_count + 1):
            rooms.append(Room(f"U{i}", "SUITE"))   # U1, U2, ... (U for suite, D already taken)
        return rooms  # hand back the fully assembled inventory


def main():
    rooms = RoomFactory.create_rooms(2, 1, 1)
    print(f"Created {len(rooms)} rooms")
    for room in rooms:
        print(f"{room.id} {room.type}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// One physical room, identified by id, with a fixed type that drives pricing
class Room {
public:
    string id;   // e.g. "D1"
    string type; // "SINGLE", "DOUBLE", or "SUITE"

    Room(string id, string type) : id(id), type(type) {}
};

// Factory pattern: builds a full room inventory from just three counts,
// instead of every caller manually constructing each Room by hand
class RoomFactory {
public:
    static vector<Room> createRooms(int singleCount, int doubleCount, int suiteCount) {
        vector<Room> rooms;
        for (int i = 1; i <= singleCount; i++) {
            rooms.push_back(Room("S" + to_string(i), "SINGLE")); // S1, S2, ...
        }
        for (int i = 1; i <= doubleCount; i++) {
            rooms.push_back(Room("D" + to_string(i), "DOUBLE")); // D1, D2, ...
        }
        for (int i = 1; i <= suiteCount; i++) {
            rooms.push_back(Room("U" + to_string(i), "SUITE")); // U1, U2, ... (U for suite)
        }
        return rooms; // hand back the fully assembled inventory
    }
};

int main() {
    vector<Room> rooms = RoomFactory::createRooms(2, 1, 1);
    cout << "Created " << rooms.size() << " rooms" << endl;
    for (const Room& room : rooms) {
        cout << room.id << " " << room.type << endl;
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
        List<Room> rooms = RoomFactory.CreateRooms(2, 1, 1);
        Console.WriteLine("Created " + rooms.Count + " rooms");
        foreach (Room room in rooms)
        {
            Console.WriteLine(room.Id + " " + room.Type);
        }
    }
}

class Room
{
    public string Id { get; private set; }
    public string Type { get; private set; }

    public Room(string id, string type)
    {
        Id = id;
        Type = type;
    }
}

class RoomFactory
{
    public static List<Room> CreateRooms(int singleCount, int doubleCount, int suiteCount)
    {
        List<Room> rooms = new List<Room>();
        for (int i = 1; i <= singleCount; i++)
        {
            rooms.Add(new Room("S" + i, "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++)
        {
            rooms.Add(new Room("D" + i, "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++)
        {
            rooms.Add(new Room("U" + i, "SUITE"));
        }
        return rooms;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Room struct {
	id       string
	roomType string
}

func NewRoom(id, roomType string) *Room {
	return &Room{id: id, roomType: roomType}
}

func (r *Room) GetId() string {
	return r.id
}

func (r *Room) GetType() string {
	return r.roomType
}

type RoomFactory struct{}

func (RoomFactory) CreateRooms(singleCount, doubleCount, suiteCount int) []*Room {
	rooms := []*Room{}
	for i := 1; i <= singleCount; i++ {
		rooms = append(rooms, NewRoom("S"+strconv.Itoa(i), "SINGLE"))
	}
	for i := 1; i <= doubleCount; i++ {
		rooms = append(rooms, NewRoom("D"+strconv.Itoa(i), "DOUBLE"))
	}
	for i := 1; i <= suiteCount; i++ {
		rooms = append(rooms, NewRoom("U"+strconv.Itoa(i), "SUITE"))
	}
	return rooms
}

func main() {
	rooms := RoomFactory{}.CreateRooms(2, 1, 1)
	fmt.Printf("Created %d rooms\n", len(rooms))
	for _, room := range rooms {
		fmt.Println(room.GetId() + " " + room.GetType())
	}
}

```

**RoomPricingStrategy, StandardRoomPricingStrategy and Reservation:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        RoomPricingStrategy pricing = new StandardRoomPricingStrategy();
        String[] types = {"SINGLE", "DOUBLE", "SUITE"};
        for (String type : types) {
            System.out.println(type + ": " + pricing.getPricePerNight(type) + " per night");
        }

        Reservation reservation = new Reservation("RES-1", "D1", "Alice", 1, 5);
        int nights = reservation.getCheckOutDay() - reservation.getCheckInDay();
        System.out.println("Reservation for " + reservation.getRoomId() + " from day " + reservation.getCheckInDay()
                + " to day " + reservation.getCheckOutDay() + ": " + nights + " nights, total " + pricing.getPricePerNight("DOUBLE") * nights);
    }
}

// Strategy pattern: the reservation service does not care HOW a room's
// nightly price is decided, only that calling getPricePerNight(type) returns a number
interface RoomPricingStrategy {
    double getPricePerNight(String roomType);
}

// Concrete strategy: a fixed nightly rate per room type
class StandardRoomPricingStrategy implements RoomPricingStrategy {
    @Override
    public double getPricePerNight(String roomType) {
        if (roomType.equals("SUITE")) return 300.0;  // suites cost the most
        if (roomType.equals("DOUBLE")) return 150.0; // doubles cost the middle rate
        return 100.0;                                // single rooms cost the base rate
    }
}

// One confirmed stay: which room, which guest, and the exact date range
class Reservation {
    private String id;         // e.g. "RES-1"
    private String roomId;     // which room this reservation is for
    private String guestName;  // who booked it
    private int checkInDay;    // the first night of the stay (inclusive)
    private int checkOutDay;   // the day the guest leaves (exclusive, no charge for this day)

    Reservation(String id, String roomId, String guestName, int checkInDay, int checkOutDay) {
        this.id = id;
        this.roomId = roomId;
        this.guestName = guestName;
        this.checkInDay = checkInDay;
        this.checkOutDay = checkOutDay;
    }

    String getRoomId() {
        return roomId; // simple accessor
    }

    int getCheckInDay() {
        return checkInDay; // simple accessor
    }

    int getCheckOutDay() {
        return checkOutDay; // simple accessor
    }
}
```

**python**

```python
# Strategy pattern: the reservation service does not care HOW a room's
# nightly price is decided, only that calling get_price_per_night(type) returns a number
class RoomPricingStrategy:
    def get_price_per_night(self, room_type):
        raise NotImplementedError


# Concrete strategy: a fixed nightly rate per room type
class StandardRoomPricingStrategy(RoomPricingStrategy):
    def get_price_per_night(self, room_type):
        if room_type == "SUITE":
            return 300.0  # suites cost the most
        if room_type == "DOUBLE":
            return 150.0  # doubles cost the middle rate
        return 100.0      # single rooms cost the base rate


# One confirmed stay: which room, which guest, and the exact date range
class Reservation:
    def __init__(self, reservation_id, room_id, guest_name, check_in_day, check_out_day):
        self.id = reservation_id      # e.g. "RES-1"
        self.room_id = room_id        # which room this reservation is for
        self.guest_name = guest_name  # who booked it
        self.check_in_day = check_in_day    # the first night of the stay (inclusive)
        self.check_out_day = check_out_day  # the day the guest leaves (exclusive)


def main():
    pricing = StandardRoomPricingStrategy()
    for room_type in ["SINGLE", "DOUBLE", "SUITE"]:
        print(f"{room_type}: {pricing.get_price_per_night(room_type)} per night")

    reservation = Reservation("RES-1", "D1", "Alice", 1, 5)
    nights = reservation.check_out_day - reservation.check_in_day
    print(f"Reservation for {reservation.room_id} from day {reservation.check_in_day} "
          f"to day {reservation.check_out_day}: {nights} nights, total {pricing.get_price_per_night('DOUBLE') * nights}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
using namespace std;

// Strategy pattern: the reservation service does not care HOW a room's
// nightly price is decided, only that calling getPricePerNight(type) returns a number
class RoomPricingStrategy {
public:
    virtual double getPricePerNight(string roomType) = 0;
    virtual ~RoomPricingStrategy() {}
};

// Concrete strategy: a fixed nightly rate per room type
class StandardRoomPricingStrategy : public RoomPricingStrategy {
public:
    double getPricePerNight(string roomType) override {
        if (roomType == "SUITE") return 300.0;  // suites cost the most
        if (roomType == "DOUBLE") return 150.0; // doubles cost the middle rate
        return 100.0;                            // single rooms cost the base rate
    }
};

// One confirmed stay: which room, which guest, and the exact date range
class Reservation {
public:
    string id;         // e.g. "RES-1"
    string roomId;      // which room this reservation is for
    string guestName;   // who booked it
    int checkInDay;      // the first night of the stay (inclusive)
    int checkOutDay;     // the day the guest leaves (exclusive, no charge for this day)

    Reservation(string id, string roomId, string guestName, int checkInDay, int checkOutDay)
        : id(id), roomId(roomId), guestName(guestName), checkInDay(checkInDay), checkOutDay(checkOutDay) {}
};

int main() {
    cout << fixed << setprecision(1);
    StandardRoomPricingStrategy standard;
    RoomPricingStrategy* pricing = &standard;
    string types[] = {"SINGLE", "DOUBLE", "SUITE"};
    for (const string& type : types) {
        cout << type << ": " << pricing->getPricePerNight(type) << " per night" << endl;
    }

    Reservation reservation("RES-1", "D1", "Alice", 1, 5);
    int nights = reservation.checkOutDay - reservation.checkInDay;
    cout << "Reservation for " << reservation.roomId << " from day " << reservation.checkInDay
         << " to day " << reservation.checkOutDay << ": " << nights << " nights, total " << pricing->getPricePerNight("DOUBLE") * nights << endl;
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
        RoomPricingStrategy pricing = new StandardRoomPricingStrategy();
        string[] types = { "SINGLE", "DOUBLE", "SUITE" };
        foreach (string type in types)
        {
            Console.WriteLine(type + ": " + Money(pricing.GetPricePerNight(type)) + " per night");
        }

        Reservation reservation = new Reservation("RES-1", "D1", "Alice", 1, 5);
        int nights = reservation.CheckOutDay - reservation.CheckInDay;
        Console.WriteLine("Reservation for " + reservation.RoomId + " from day " + reservation.CheckInDay
            + " to day " + reservation.CheckOutDay + ": " + nights + " nights, total " + Money(pricing.GetPricePerNight("DOUBLE") * nights));
    }

    static string Money(double value)
    {
        return value.ToString("0.0", CultureInfo.InvariantCulture);
    }
}

interface RoomPricingStrategy
{
    double GetPricePerNight(string roomType);
}

class StandardRoomPricingStrategy : RoomPricingStrategy
{
    public double GetPricePerNight(string roomType)
    {
        if (roomType == "SUITE") return 300.0;
        if (roomType == "DOUBLE") return 150.0;
        return 100.0;
    }
}

class Reservation
{
    public string Id { get; private set; }
    public string RoomId { get; private set; }
    public string GuestName { get; private set; }
    public int CheckInDay { get; private set; }
    public int CheckOutDay { get; private set; }

    public Reservation(string id, string roomId, string guestName, int checkInDay, int checkOutDay)
    {
        Id = id;
        RoomId = roomId;
        GuestName = guestName;
        CheckInDay = checkInDay;
        CheckOutDay = checkOutDay;
    }
}

```

**go**

```go
package main

import "fmt"

type RoomPricingStrategy interface {
	GetPricePerNight(roomType string) float64
}

type StandardRoomPricingStrategy struct{}

func (StandardRoomPricingStrategy) GetPricePerNight(roomType string) float64 {
	if roomType == "SUITE" {
		return 300.0
	}
	if roomType == "DOUBLE" {
		return 150.0
	}
	return 100.0
}

type Reservation struct {
	id          string
	roomId      string
	guestName   string
	checkInDay  int
	checkOutDay int
}

func NewReservation(id, roomId, guestName string, checkInDay, checkOutDay int) *Reservation {
	return &Reservation{id: id, roomId: roomId, guestName: guestName, checkInDay: checkInDay, checkOutDay: checkOutDay}
}

func (r *Reservation) GetRoomId() string {
	return r.roomId
}

func (r *Reservation) GetCheckInDay() int {
	return r.checkInDay
}

func (r *Reservation) GetCheckOutDay() int {
	return r.checkOutDay
}

func main() {
	var pricing RoomPricingStrategy = StandardRoomPricingStrategy{}
	for _, roomType := range []string{"SINGLE", "DOUBLE", "SUITE"} {
		fmt.Printf("%s: %.1f per night\n", roomType, pricing.GetPricePerNight(roomType))
	}

	reservation := NewReservation("RES-1", "D1", "Alice", 1, 5)
	nights := reservation.GetCheckOutDay() - reservation.GetCheckInDay()
	fmt.Printf("Reservation for %s from day %d to day %d: %d nights, total %.1f\n",
		reservation.GetRoomId(), reservation.GetCheckInDay(), reservation.GetCheckOutDay(), nights,
		pricing.GetPricePerNight("DOUBLE")*float64(nights))
}

```

**ReservationObserver, ConsoleReservationObserver and HotelReservationService:**

**java**

```java
import java.util.Map;
import java.util.HashMap;
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        List<Room> roomList = RoomFactory.createRooms(0, 1, 0);

        HotelReservationService service = new HotelReservationService(roomList, new StandardRoomPricingStrategy());
        service.addObserver(new ConsoleReservationObserver());

        service.bookRoom("D1", "Alice", 1, 5);
        service.bookRoom("D1", "Bob", 3, 7);
        service.bookRoom("D1", "Carol", 5, 8);
        service.bookRoom("X9", "Dave", 1, 2);
        service.bookRoom("D1", "Eve", 9, 9);
    }
}

// Observer pattern: anything that wants to react to a reservation outcome implements this
interface ReservationObserver {
    void onReservationConfirmed(String reservationId, String roomId, String guestName, double totalPrice);
    void onReservationRejected(String roomId, String guestName, String reason);
}

// One concrete observer: simply prints every reservation outcome to the console
class ConsoleReservationObserver implements ReservationObserver {
    @Override
    public void onReservationConfirmed(String reservationId, String roomId, String guestName, double totalPrice) {
        // report the reservation id, room, guest, and total price
        System.out.println("Reservation " + reservationId + " confirmed for " + roomId + ", guest " + guestName + ", total: " + totalPrice);
    }

    @Override
    public void onReservationRejected(String roomId, String guestName, String reason) {
        // report which room and guest, and exactly why it was rejected
        System.out.println("Reservation rejected for " + roomId + ", guest " + guestName + ": " + reason);
    }
}

// Orchestrates room lookup, date-range overlap checking, pricing, and confirmation
class HotelReservationService {
    private Map<String, Room> rooms;                    // room id -> that room
    private List<Reservation> reservations;              // every confirmed reservation, across all rooms
    private RoomPricingStrategy pricingStrategy;         // however nightly prices are decided
    private List<ReservationObserver> observers = new ArrayList<>(); // everyone watching for outcomes
    private int reservationCounter = 0;                  // used to generate readable reservation ids

    public HotelReservationService(List<Room> roomList, RoomPricingStrategy pricingStrategy) {
        this.rooms = new HashMap<>();
        for (Room room : roomList) {
            rooms.put(room.getId(), room); // index every room by id
        }
        this.reservations = new ArrayList<>();
        this.pricingStrategy = pricingStrategy;
    }

    public void addObserver(ReservationObserver observer) {
        observers.add(observer); // register a new observer, does not replace existing ones
    }

    // True only if NO existing reservation for this room overlaps [checkIn, checkOut).
    // Two ranges [a, b) and [c, d) overlap exactly when a < d AND c < b,
    // this correctly allows back-to-back stays (one checkout day equals the next checkin day)
    public boolean isRoomAvailable(String roomId, int checkIn, int checkOut) {
        for (Reservation reservation : reservations) {
            if (reservation.getRoomId().equals(roomId)) {
                boolean overlaps = checkIn < reservation.getCheckOutDay() && reservation.getCheckInDay() < checkOut;
                if (overlaps) {
                    return false; // this existing reservation blocks the requested range
                }
            }
        }
        return true; // scanned every reservation for this room, nothing overlapped
    }

    // Attempts to book roomId for guestName across [checkIn, checkOut).
    // Returns the new reservation id on success, or null if the booking failed
    public String bookRoom(String roomId, String guestName, int checkIn, int checkOut) {
        Room room = rooms.get(roomId);
        if (room == null) {
            notifyRejected(roomId, guestName, "Room does not exist");
            return null;
        }

        if (checkIn >= checkOut) {
            notifyRejected(roomId, guestName, "Check-in must be strictly before check-out");
            return null; // a zero or negative-length stay makes no sense
        }

        if (!isRoomAvailable(roomId, checkIn, checkOut)) {
            notifyRejected(roomId, guestName, "Room not available for these dates");
            return null; // some existing reservation genuinely overlaps this range
        }

        int nights = checkOut-checkIn; // exactly how many nights this stay covers
        double totalPrice = pricingStrategy.getPricePerNight(room.getType()) * nights;

        reservationCounter++;
        String reservationId = "RES-" + reservationCounter;
        reservations.add(new Reservation(reservationId, roomId, guestName, checkIn, checkOut));

        for (ReservationObserver observer : observers) {
            observer.onReservationConfirmed(reservationId, roomId, guestName, totalPrice);
        }
        return reservationId; // hand the new reservation id back to the caller
    }

    private void notifyRejected(String roomId, String guestName, String reason) {
        for (ReservationObserver observer : observers) {
            observer.onReservationRejected(roomId, guestName, reason);
        }
    }
}

class Room {
    private String id;
    private String type;

    Room(String id, String type) {
        this.id = id;
        this.type = type;
    }

    String getId() {
        return id;
    }

    String getType() {
        return type;
    }
}

class RoomFactory {
    static List<Room> createRooms(int singleCount, int doubleCount, int suiteCount) {
        List<Room> rooms = new ArrayList<>();
        for (int i = 1; i <= singleCount; i++) {
            rooms.add(new Room("S" + i, "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++) {
            rooms.add(new Room("D" + i, "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++) {
            rooms.add(new Room("U" + i, "SUITE"));
        }
        return rooms;
    }
}

interface RoomPricingStrategy {
    double getPricePerNight(String roomType);
}

class StandardRoomPricingStrategy implements RoomPricingStrategy {
    @Override
    public double getPricePerNight(String roomType) {
        if (roomType.equals("SUITE")) return 300.0;
        if (roomType.equals("DOUBLE")) return 150.0;
        return 100.0;
    }
}

class Reservation {
    private String id;
    private String roomId;
    private String guestName;
    private int checkInDay;
    private int checkOutDay;

    Reservation(String id, String roomId, String guestName, int checkInDay, int checkOutDay) {
        this.id = id;
        this.roomId = roomId;
        this.guestName = guestName;
        this.checkInDay = checkInDay;
        this.checkOutDay = checkOutDay;
    }

    String getRoomId() {
        return roomId;
    }

    int getCheckInDay() {
        return checkInDay;
    }

    int getCheckOutDay() {
        return checkOutDay;
    }
}

```

**python**

```python
# Observer pattern: anything that wants to react to a reservation outcome implements this
class ReservationObserver:
    def on_reservation_confirmed(self, reservation_id, room_id, guest_name, total_price):
        raise NotImplementedError

    def on_reservation_rejected(self, room_id, guest_name, reason):
        raise NotImplementedError


# One concrete observer: simply prints every reservation outcome to the console
class ConsoleReservationObserver(ReservationObserver):
    def on_reservation_confirmed(self, reservation_id, room_id, guest_name, total_price):
        # report the reservation id, room, guest, and total price
        print(f"Reservation {reservation_id} confirmed for {room_id}, guest {guest_name}, total: {total_price}")

    def on_reservation_rejected(self, room_id, guest_name, reason):
        # report which room and guest, and exactly why it was rejected
        print(f"Reservation rejected for {room_id}, guest {guest_name}: {reason}")


# Orchestrates room lookup, date-range overlap checking, pricing, and confirmation
class HotelReservationService:
    def __init__(self, room_list, pricing_strategy):
        self.rooms = {}  # room id -> that room
        for room in room_list:
            self.rooms[room.id] = room  # index every room by id
        self.reservations = []               # every confirmed reservation, across all rooms
        self.pricing_strategy = pricing_strategy  # however nightly prices are decided
        self.observers = []                   # everyone watching for outcomes
        self.reservation_counter = 0          # used to generate readable reservation ids

    def add_observer(self, observer):
        self.observers.append(observer)  # register a new observer, does not replace existing ones

    def is_room_available(self, room_id, check_in, check_out):
        # True only if NO existing reservation for this room overlaps [check_in, check_out).
        # Two ranges [a, b) and [c, d) overlap exactly when a < d AND c < b,
        # this correctly allows back-to-back stays (one checkout day equals the next checkin day)
        for reservation in self.reservations:
            if reservation.room_id == room_id:
                overlaps = check_in < reservation.check_out_day and reservation.check_in_day < check_out
                if overlaps:
                    return False  # this existing reservation blocks the requested range
        return True  # scanned every reservation for this room, nothing overlapped

    def book_room(self, room_id, guest_name, check_in, check_out):
        # Attempts to book room_id for guest_name across [check_in, check_out).
        # Returns the new reservation id on success, or None if the booking failed
        room = self.rooms.get(room_id)
        if room is None:
            self._notify_rejected(room_id, guest_name, "Room does not exist")
            return None

        if check_in >= check_out:
            self._notify_rejected(room_id, guest_name, "Check-in must be strictly before check-out")
            return None  # a zero or negative-length stay makes no sense

        if not self.is_room_available(room_id, check_in, check_out):
            self._notify_rejected(room_id, guest_name, "Room not available for these dates")
            return None  # some existing reservation genuinely overlaps this range

        nights = check_out-check_in  # exactly how many nights this stay covers
        total_price = self.pricing_strategy.get_price_per_night(room.type) * nights

        self.reservation_counter += 1
        reservation_id = f"RES-{self.reservation_counter}"
        self.reservations.append(Reservation(reservation_id, room_id, guest_name, check_in, check_out))

        for listener in self.observers:
            listener.on_reservation_confirmed(reservation_id, room_id, guest_name, total_price)
        return reservation_id  # hand the new reservation id back to the caller

    def _notify_rejected(self, room_id, guest_name, reason):
        for listener in self.observers:
            listener.on_reservation_rejected(room_id, guest_name, reason)


class Room:
    def __init__(self, room_id, room_type):
        self.id = room_id
        self.type = room_type


class RoomFactory:
    @staticmethod
    def create_rooms(single_count, double_count, suite_count):
        rooms = []
        for i in range(1, single_count + 1):
            rooms.append(Room(f"S{i}", "SINGLE"))
        for i in range(1, double_count + 1):
            rooms.append(Room(f"D{i}", "DOUBLE"))
        for i in range(1, suite_count + 1):
            rooms.append(Room(f"U{i}", "SUITE"))
        return rooms


class RoomPricingStrategy:
    def get_price_per_night(self, room_type):
        raise NotImplementedError


class StandardRoomPricingStrategy(RoomPricingStrategy):
    def get_price_per_night(self, room_type):
        if room_type == "SUITE":
            return 300.0
        if room_type == "DOUBLE":
            return 150.0
        return 100.0


class Reservation:
    def __init__(self, reservation_id, room_id, guest_name, check_in_day, check_out_day):
        self.id = reservation_id
        self.room_id = room_id
        self.guest_name = guest_name
        self.check_in_day = check_in_day
        self.check_out_day = check_out_day


def main():
    room_list = RoomFactory.create_rooms(0, 1, 0)

    service = HotelReservationService(room_list, StandardRoomPricingStrategy())
    service.add_observer(ConsoleReservationObserver())

    service.book_room("D1", "Alice", 1, 5)
    service.book_room("D1", "Bob", 3, 7)
    service.book_room("D1", "Carol", 5, 8)
    service.book_room("X9", "Dave", 1, 2)
    service.book_room("D1", "Eve", 9, 9)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iomanip>
#include <vector>
#include <string>
#include <unordered_map>
#include <iostream>
using namespace std;

class Room {
public:
    string id;
    string type;

    Room(string id, string type) : id(id), type(type) {}
};

class RoomFactory {
public:
    static vector<Room> createRooms(int singleCount, int doubleCount, int suiteCount) {
        vector<Room> rooms;
        for (int i = 1; i <= singleCount; i++) {
            rooms.push_back(Room("S" + to_string(i), "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++) {
            rooms.push_back(Room("D" + to_string(i), "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++) {
            rooms.push_back(Room("U" + to_string(i), "SUITE"));
        }
        return rooms;
    }
};

class RoomPricingStrategy {
public:
    virtual double getPricePerNight(string roomType) = 0;
    virtual ~RoomPricingStrategy() {}
};

class StandardRoomPricingStrategy : public RoomPricingStrategy {
public:
    double getPricePerNight(string roomType) override {
        if (roomType == "SUITE") return 300.0;
        if (roomType == "DOUBLE") return 150.0;
        return 100.0;
    }
};

class Reservation {
public:
    string id;
    string roomId;
    string guestName;
    int checkInDay;
    int checkOutDay;

    Reservation(string id, string roomId, string guestName, int checkInDay, int checkOutDay)
        : id(id), roomId(roomId), guestName(guestName), checkInDay(checkInDay), checkOutDay(checkOutDay) {}
};

// Observer pattern: anything that wants to react to a reservation outcome implements this
class ReservationObserver {
public:
    virtual void onReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice) = 0;
    virtual void onReservationRejected(string roomId, string guestName, string reason) = 0;
    virtual ~ReservationObserver() {}
};

// One concrete observer: simply prints every reservation outcome to the console
class ConsoleReservationObserver : public ReservationObserver {
public:
    void onReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice) override {
        cout << "Reservation " << reservationId << " confirmed for " << roomId << ", guest " << guestName << ", total: " << totalPrice << endl;
    }

    void onReservationRejected(string roomId, string guestName, string reason) override {
        cout << "Reservation rejected for " << roomId << ", guest " << guestName << ": " << reason << endl;
    }
};

// Orchestrates room lookup, date-range overlap checking, pricing, and confirmation
class HotelReservationService {
private:
    unordered_map<string, Room> rooms;         // room id -> that room
    vector<Reservation> reservations;           // every confirmed reservation, across all rooms
    RoomPricingStrategy* pricingStrategy;        // however nightly prices are decided
    vector<ReservationObserver*> observers;      // everyone watching for outcomes
    int reservationCounter;                      // used to generate readable reservation ids

    void notifyRejected(string roomId, string guestName, string reason) {
        for (auto listener : observers) {
            listener->onReservationRejected(roomId, guestName, reason);
        }
    }

public:
    HotelReservationService(vector<Room> roomList, RoomPricingStrategy* pricingStrategy)
        : pricingStrategy(pricingStrategy), reservationCounter(0) {
        for (auto& room : roomList) {
            rooms.insert({room.id, room}); // index every room by id
        }
    }

    void addObserver(ReservationObserver* observer) {
        observers.push_back(observer); // register a new observer, does not replace existing ones
    }

    // True only if NO existing reservation for this room overlaps [checkIn, checkOut).
    // Two ranges [a, b) and [c, d) overlap exactly when a < d AND c < b,
    // this correctly allows back-to-back stays (one checkout day equals the next checkin day)
    bool isRoomAvailable(string roomId, int checkIn, int checkOut) {
        for (auto& reservation : reservations) {
            if (reservation.roomId == roomId) {
                bool overlaps = checkIn < reservation.checkOutDay && reservation.checkInDay < checkOut;
                if (overlaps) {
                    return false; // this existing reservation blocks the requested range
                }
            }
        }
        return true; // scanned every reservation for this room, nothing overlapped
    }

    // Attempts to book roomId for guestName across [checkIn, checkOut).
    // Returns the new reservation id on success, or an empty string if the booking failed
    string bookRoom(string roomId, string guestName, int checkIn, int checkOut) {
        auto it = rooms.find(roomId);
        if (it == rooms.end()) {
            notifyRejected(roomId, guestName, "Room does not exist");
            return "";
        }
        Room& room = it->second;

        if (checkIn >= checkOut) {
            notifyRejected(roomId, guestName, "Check-in must be strictly before check-out");
            return ""; // a zero or negative-length stay makes no sense
        }

        if (!isRoomAvailable(roomId, checkIn, checkOut)) {
            notifyRejected(roomId, guestName, "Room not available for these dates");
            return ""; // some existing reservation genuinely overlaps this range
        }

        int nights = checkOut-checkIn; // exactly how many nights this stay covers
        double totalPrice = pricingStrategy->getPricePerNight(room.type) * nights;

        reservationCounter++;
        string reservationId = "RES-" + to_string(reservationCounter);
        reservations.push_back(Reservation(reservationId, roomId, guestName, checkIn, checkOut));

        for (auto listener : observers) {
            listener->onReservationConfirmed(reservationId, roomId, guestName, totalPrice);
        }
        return reservationId; // hand the new reservation id back to the caller
    }
};

int main() {
    cout << fixed << setprecision(1);
    vector<Room> roomList = RoomFactory::createRooms(0, 1, 0);

    StandardRoomPricingStrategy pricing;
    HotelReservationService service(roomList, &pricing);
    ConsoleReservationObserver observer;
    service.addObserver(&observer);

    service.bookRoom("D1", "Alice", 1, 5);
    service.bookRoom("D1", "Bob", 3, 7);
    service.bookRoom("D1", "Carol", 5, 8);
    service.bookRoom("X9", "Dave", 1, 2);
    service.bookRoom("D1", "Eve", 9, 9);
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
        List<Room> roomList = RoomFactory.CreateRooms(0, 1, 0);

        HotelReservationService service = new HotelReservationService(roomList, new StandardRoomPricingStrategy());
        service.AddObserver(new ConsoleReservationObserver());

        service.BookRoom("D1", "Alice", 1, 5);
        service.BookRoom("D1", "Bob", 3, 7);
        service.BookRoom("D1", "Carol", 5, 8);
        service.BookRoom("X9", "Dave", 1, 2);
        service.BookRoom("D1", "Eve", 9, 9);
    }
}

class Room
{
    public string Id { get; private set; }
    public string Type { get; private set; }

    public Room(string id, string type)
    {
        Id = id;
        Type = type;
    }
}

class RoomFactory
{
    public static List<Room> CreateRooms(int singleCount, int doubleCount, int suiteCount)
    {
        List<Room> rooms = new List<Room>();
        for (int i = 1; i <= singleCount; i++)
        {
            rooms.Add(new Room("S" + i, "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++)
        {
            rooms.Add(new Room("D" + i, "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++)
        {
            rooms.Add(new Room("U" + i, "SUITE"));
        }
        return rooms;
    }
}

interface RoomPricingStrategy
{
    double GetPricePerNight(string roomType);
}

class StandardRoomPricingStrategy : RoomPricingStrategy
{
    public double GetPricePerNight(string roomType)
    {
        if (roomType == "SUITE") return 300.0;
        if (roomType == "DOUBLE") return 150.0;
        return 100.0;
    }
}

class Reservation
{
    public string Id { get; private set; }
    public string RoomId { get; private set; }
    public string GuestName { get; private set; }
    public int CheckInDay { get; private set; }
    public int CheckOutDay { get; private set; }

    public Reservation(string id, string roomId, string guestName, int checkInDay, int checkOutDay)
    {
        Id = id;
        RoomId = roomId;
        GuestName = guestName;
        CheckInDay = checkInDay;
        CheckOutDay = checkOutDay;
    }
}

interface ReservationObserver
{
    void OnReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice);
    void OnReservationRejected(string roomId, string guestName, string reason);
}

class ConsoleReservationObserver : ReservationObserver
{
    public void OnReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice)
    {
        Console.WriteLine("Reservation " + reservationId + " confirmed for " + roomId + ", guest " + guestName
            + ", total: " + totalPrice.ToString("0.0", CultureInfo.InvariantCulture));
    }

    public void OnReservationRejected(string roomId, string guestName, string reason)
    {
        Console.WriteLine("Reservation rejected for " + roomId + ", guest " + guestName + ": " + reason);
    }
}

class HotelReservationService
{
    private Dictionary<string, Room> rooms;
    private List<Reservation> reservations;
    private RoomPricingStrategy pricingStrategy;
    private List<ReservationObserver> observers = new List<ReservationObserver>();
    private int reservationCounter = 0;

    public HotelReservationService(List<Room> roomList, RoomPricingStrategy pricingStrategy)
    {
        rooms = new Dictionary<string, Room>();
        foreach (Room room in roomList)
        {
            rooms[room.Id] = room;
        }
        reservations = new List<Reservation>();
        this.pricingStrategy = pricingStrategy;
    }

    public void AddObserver(ReservationObserver observer)
    {
        observers.Add(observer);
    }

    public bool IsRoomAvailable(string roomId, int checkIn, int checkOut)
    {
        foreach (Reservation reservation in reservations)
        {
            if (reservation.RoomId == roomId)
            {
                bool overlaps = checkIn < reservation.CheckOutDay && reservation.CheckInDay < checkOut;
                if (overlaps)
                {
                    return false;
                }
            }
        }
        return true;
    }

    public string BookRoom(string roomId, string guestName, int checkIn, int checkOut)
    {
        Room room;
        if (!rooms.TryGetValue(roomId, out room))
        {
            NotifyRejected(roomId, guestName, "Room does not exist");
            return null;
        }

        if (checkIn >= checkOut)
        {
            NotifyRejected(roomId, guestName, "Check-in must be strictly before check-out");
            return null;
        }

        if (!IsRoomAvailable(roomId, checkIn, checkOut))
        {
            NotifyRejected(roomId, guestName, "Room not available for these dates");
            return null;
        }

        int nights = checkOut - checkIn;
        double totalPrice = pricingStrategy.GetPricePerNight(room.Type) * nights;

        reservationCounter++;
        string reservationId = "RES-" + reservationCounter;
        reservations.Add(new Reservation(reservationId, roomId, guestName, checkIn, checkOut));

        foreach (ReservationObserver observer in observers)
        {
            observer.OnReservationConfirmed(reservationId, roomId, guestName, totalPrice);
        }
        return reservationId;
    }

    private void NotifyRejected(string roomId, string guestName, string reason)
    {
        foreach (ReservationObserver observer in observers)
        {
            observer.OnReservationRejected(roomId, guestName, reason);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Room struct {
	id       string
	roomType string
}

func NewRoom(id, roomType string) *Room {
	return &Room{id: id, roomType: roomType}
}

func (r *Room) GetId() string {
	return r.id
}

func (r *Room) GetType() string {
	return r.roomType
}

type RoomFactory struct{}

func (RoomFactory) CreateRooms(singleCount, doubleCount, suiteCount int) []*Room {
	rooms := []*Room{}
	for i := 1; i <= singleCount; i++ {
		rooms = append(rooms, NewRoom("S"+strconv.Itoa(i), "SINGLE"))
	}
	for i := 1; i <= doubleCount; i++ {
		rooms = append(rooms, NewRoom("D"+strconv.Itoa(i), "DOUBLE"))
	}
	for i := 1; i <= suiteCount; i++ {
		rooms = append(rooms, NewRoom("U"+strconv.Itoa(i), "SUITE"))
	}
	return rooms
}

type RoomPricingStrategy interface {
	GetPricePerNight(roomType string) float64
}

type StandardRoomPricingStrategy struct{}

func (StandardRoomPricingStrategy) GetPricePerNight(roomType string) float64 {
	if roomType == "SUITE" {
		return 300.0
	}
	if roomType == "DOUBLE" {
		return 150.0
	}
	return 100.0
}

type Reservation struct {
	id          string
	roomId      string
	guestName   string
	checkInDay  int
	checkOutDay int
}

func NewReservation(id, roomId, guestName string, checkInDay, checkOutDay int) *Reservation {
	return &Reservation{id: id, roomId: roomId, guestName: guestName, checkInDay: checkInDay, checkOutDay: checkOutDay}
}

func (r *Reservation) GetRoomId() string {
	return r.roomId
}

func (r *Reservation) GetCheckInDay() int {
	return r.checkInDay
}

func (r *Reservation) GetCheckOutDay() int {
	return r.checkOutDay
}

type ReservationObserver interface {
	OnReservationConfirmed(reservationId, roomId, guestName string, totalPrice float64)
	OnReservationRejected(roomId, guestName, reason string)
}

type ConsoleReservationObserver struct{}

func (ConsoleReservationObserver) OnReservationConfirmed(reservationId, roomId, guestName string, totalPrice float64) {
	fmt.Printf("Reservation %s confirmed for %s, guest %s, total: %.1f\n", reservationId, roomId, guestName, totalPrice)
}

func (ConsoleReservationObserver) OnReservationRejected(roomId, guestName, reason string) {
	fmt.Printf("Reservation rejected for %s, guest %s: %s\n", roomId, guestName, reason)
}

type HotelReservationService struct {
	rooms              map[string]*Room
	reservations       []*Reservation
	pricingStrategy    RoomPricingStrategy
	observers          []ReservationObserver
	reservationCounter int
}

func NewHotelReservationService(roomList []*Room, pricingStrategy RoomPricingStrategy) *HotelReservationService {
	rooms := map[string]*Room{}
	for _, room := range roomList {
		rooms[room.GetId()] = room
	}
	return &HotelReservationService{rooms: rooms, pricingStrategy: pricingStrategy}
}

func (s *HotelReservationService) AddObserver(observer ReservationObserver) {
	s.observers = append(s.observers, observer)
}

func (s *HotelReservationService) IsRoomAvailable(roomId string, checkIn, checkOut int) bool {
	for _, reservation := range s.reservations {
		if reservation.GetRoomId() == roomId {
			overlaps := checkIn < reservation.GetCheckOutDay() && reservation.GetCheckInDay() < checkOut
			if overlaps {
				return false
			}
		}
	}
	return true
}

func (s *HotelReservationService) BookRoom(roomId, guestName string, checkIn, checkOut int) string {
	room, ok := s.rooms[roomId]
	if !ok {
		s.notifyRejected(roomId, guestName, "Room does not exist")
		return ""
	}

	if checkIn >= checkOut {
		s.notifyRejected(roomId, guestName, "Check-in must be strictly before check-out")
		return ""
	}

	if !s.IsRoomAvailable(roomId, checkIn, checkOut) {
		s.notifyRejected(roomId, guestName, "Room not available for these dates")
		return ""
	}

	nights := checkOut - checkIn
	totalPrice := s.pricingStrategy.GetPricePerNight(room.GetType()) * float64(nights)

	s.reservationCounter++
	reservationId := "RES-" + strconv.Itoa(s.reservationCounter)
	s.reservations = append(s.reservations, NewReservation(reservationId, roomId, guestName, checkIn, checkOut))

	for _, observer := range s.observers {
		observer.OnReservationConfirmed(reservationId, roomId, guestName, totalPrice)
	}
	return reservationId
}

func (s *HotelReservationService) notifyRejected(roomId, guestName, reason string) {
	for _, observer := range s.observers {
		observer.OnReservationRejected(roomId, guestName, reason)
	}
}

func main() {
	roomList := RoomFactory{}.CreateRooms(0, 1, 0)

	service := NewHotelReservationService(roomList, StandardRoomPricingStrategy{})
	service.AddObserver(ConsoleReservationObserver{})

	service.BookRoom("D1", "Alice", 1, 5)
	service.BookRoom("D1", "Bob", 3, 7)
	service.BookRoom("D1", "Carol", 5, 8)
	service.BookRoom("X9", "Dave", 1, 2)
	service.BookRoom("D1", "Eve", 9, 9)
}

```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        // Factory pattern builds the room inventory: 0 single, 1 double, 0 suite
        List<Room> roomList = RoomFactory.createRooms(0, 1, 0); // just D1

        HotelReservationService service = new HotelReservationService(roomList, new StandardRoomPricingStrategy());
        service.addObserver(new ConsoleReservationObserver()); // print every outcome

        service.bookRoom("D1", "Alice", 1, 5); // days 1-5, no conflicts, succeeds
        service.bookRoom("D1", "Bob", 3, 7);   // overlaps Alice's stay, rejected
        service.bookRoom("D1", "Carol", 5, 8); // starts exactly when Alice leaves, succeeds
    }
}

class Room {
    private String id;
    private String type;

    Room(String id, String type) {
        this.id = id;
        this.type = type;
    }

    String getId() {
        return id;
    }

    String getType() {
        return type;
    }
}

class RoomFactory {
    static List<Room> createRooms(int singleCount, int doubleCount, int suiteCount) {
        List<Room> rooms = new ArrayList<>();
        for (int i = 1; i <= singleCount; i++) {
            rooms.add(new Room("S" + i, "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++) {
            rooms.add(new Room("D" + i, "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++) {
            rooms.add(new Room("U" + i, "SUITE"));
        }
        return rooms;
    }
}

interface RoomPricingStrategy {
    double getPricePerNight(String roomType);
}

class StandardRoomPricingStrategy implements RoomPricingStrategy {
    @Override
    public double getPricePerNight(String roomType) {
        if (roomType.equals("SUITE")) return 300.0;
        if (roomType.equals("DOUBLE")) return 150.0;
        return 100.0;
    }
}

class Reservation {
    private String id;
    private String roomId;
    private String guestName;
    private int checkInDay;
    private int checkOutDay;

    Reservation(String id, String roomId, String guestName, int checkInDay, int checkOutDay) {
        this.id = id;
        this.roomId = roomId;
        this.guestName = guestName;
        this.checkInDay = checkInDay;
        this.checkOutDay = checkOutDay;
    }

    String getRoomId() {
        return roomId;
    }

    int getCheckInDay() {
        return checkInDay;
    }

    int getCheckOutDay() {
        return checkOutDay;
    }
}

interface ReservationObserver {
    void onReservationConfirmed(String reservationId, String roomId, String guestName, double totalPrice);
    void onReservationRejected(String roomId, String guestName, String reason);
}

class ConsoleReservationObserver implements ReservationObserver {
    @Override
    public void onReservationConfirmed(String reservationId, String roomId, String guestName, double totalPrice) {
        System.out.println("Reservation " + reservationId + " confirmed for " + roomId + ", guest " + guestName + ", total: " + totalPrice);
    }

    @Override
    public void onReservationRejected(String roomId, String guestName, String reason) {
        System.out.println("Reservation rejected for " + roomId + ", guest " + guestName + ": " + reason);
    }
}

class HotelReservationService {
    private Map<String, Room> rooms;
    private List<Reservation> reservations;
    private RoomPricingStrategy pricingStrategy;
    private List<ReservationObserver> observers = new ArrayList<>();
    private int reservationCounter = 0;

    HotelReservationService(List<Room> roomList, RoomPricingStrategy pricingStrategy) {
        this.rooms = new HashMap<>();
        for (Room room : roomList) {
            rooms.put(room.getId(), room);
        }
        this.reservations = new ArrayList<>();
        this.pricingStrategy = pricingStrategy;
    }

    void addObserver(ReservationObserver observer) {
        observers.add(observer);
    }

    boolean isRoomAvailable(String roomId, int checkIn, int checkOut) {
        for (Reservation reservation : reservations) {
            if (reservation.getRoomId().equals(roomId)) {
                boolean overlaps = checkIn < reservation.getCheckOutDay() && reservation.getCheckInDay() < checkOut;
                if (overlaps) {
                    return false;
                }
            }
        }
        return true;
    }

    String bookRoom(String roomId, String guestName, int checkIn, int checkOut) {
        Room room = rooms.get(roomId);
        if (room == null) {
            notifyRejected(roomId, guestName, "Room does not exist");
            return null;
        }

        if (checkIn >= checkOut) {
            notifyRejected(roomId, guestName, "Check-in must be strictly before check-out");
            return null;
        }

        if (!isRoomAvailable(roomId, checkIn, checkOut)) {
            notifyRejected(roomId, guestName, "Room not available for these dates");
            return null;
        }

        int nights = checkOut-checkIn;
        double totalPrice = pricingStrategy.getPricePerNight(room.getType()) * nights;

        reservationCounter++;
        String reservationId = "RES-" + reservationCounter;
        reservations.add(new Reservation(reservationId, roomId, guestName, checkIn, checkOut));

        for (ReservationObserver observer : observers) {
            observer.onReservationConfirmed(reservationId, roomId, guestName, totalPrice);
        }
        return reservationId;
    }

    private void notifyRejected(String roomId, String guestName, String reason) {
        for (ReservationObserver observer : observers) {
            observer.onReservationRejected(roomId, guestName, reason);
        }
    }
}
```

**python**

```python
class Room:
    def __init__(self, room_id, room_type):
        self.id = room_id
        self.type = room_type


class RoomFactory:
    @staticmethod
    def create_rooms(single_count, double_count, suite_count):
        rooms = []
        for i in range(1, single_count + 1):
            rooms.append(Room(f"S{i}", "SINGLE"))
        for i in range(1, double_count + 1):
            rooms.append(Room(f"D{i}", "DOUBLE"))
        for i in range(1, suite_count + 1):
            rooms.append(Room(f"U{i}", "SUITE"))
        return rooms


class RoomPricingStrategy:
    def get_price_per_night(self, room_type):
        raise NotImplementedError


class StandardRoomPricingStrategy(RoomPricingStrategy):
    def get_price_per_night(self, room_type):
        if room_type == "SUITE":
            return 300.0
        if room_type == "DOUBLE":
            return 150.0
        return 100.0


class Reservation:
    def __init__(self, reservation_id, room_id, guest_name, check_in_day, check_out_day):
        self.id = reservation_id
        self.room_id = room_id
        self.guest_name = guest_name
        self.check_in_day = check_in_day
        self.check_out_day = check_out_day


class ReservationObserver:
    def on_reservation_confirmed(self, reservation_id, room_id, guest_name, total_price):
        raise NotImplementedError

    def on_reservation_rejected(self, room_id, guest_name, reason):
        raise NotImplementedError


class ConsoleReservationObserver(ReservationObserver):
    def on_reservation_confirmed(self, reservation_id, room_id, guest_name, total_price):
        print(f"Reservation {reservation_id} confirmed for {room_id}, guest {guest_name}, total: {total_price}")

    def on_reservation_rejected(self, room_id, guest_name, reason):
        print(f"Reservation rejected for {room_id}, guest {guest_name}: {reason}")


class HotelReservationService:
    def __init__(self, room_list, pricing_strategy):
        self.rooms = {}
        for room in room_list:
            self.rooms[room.id] = room
        self.reservations = []
        self.pricing_strategy = pricing_strategy
        self.observers = []
        self.reservation_counter = 0

    def add_observer(self, observer):
        self.observers.append(observer)

    def is_room_available(self, room_id, check_in, check_out):
        for reservation in self.reservations:
            if reservation.room_id == room_id:
                overlaps = check_in < reservation.check_out_day and reservation.check_in_day < check_out
                if overlaps:
                    return False
        return True

    def book_room(self, room_id, guest_name, check_in, check_out):
        room = self.rooms.get(room_id)
        if room is None:
            self._notify_rejected(room_id, guest_name, "Room does not exist")
            return None

        if check_in >= check_out:
            self._notify_rejected(room_id, guest_name, "Check-in must be strictly before check-out")
            return None

        if not self.is_room_available(room_id, check_in, check_out):
            self._notify_rejected(room_id, guest_name, "Room not available for these dates")
            return None

        nights = check_out-check_in
        total_price = self.pricing_strategy.get_price_per_night(room.type) * nights

        self.reservation_counter += 1
        reservation_id = f"RES-{self.reservation_counter}"
        self.reservations.append(Reservation(reservation_id, room_id, guest_name, check_in, check_out))

        for listener in self.observers:
            listener.on_reservation_confirmed(reservation_id, room_id, guest_name, total_price)
        return reservation_id

    def _notify_rejected(self, room_id, guest_name, reason):
        for listener in self.observers:
            listener.on_reservation_rejected(room_id, guest_name, reason)


if __name__ == "__main__":
    # Factory pattern builds the room inventory: 0 single, 1 double, 0 suite
    room_list = RoomFactory.create_rooms(0, 1, 0)  # just D1

    service = HotelReservationService(room_list, StandardRoomPricingStrategy())
    service.add_observer(ConsoleReservationObserver())  # print every outcome

    service.book_room("D1", "Alice", 1, 5)  # days 1-5, no conflicts, succeeds
    service.book_room("D1", "Bob", 3, 7)    # overlaps Alice's stay, rejected
    service.book_room("D1", "Carol", 5, 8)  # starts exactly when Alice leaves, succeeds
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <vector>
#include <string>
#include <unordered_map>
using namespace std;

class Room {
public:
    string id;
    string type;

    Room(string id, string type) : id(id), type(type) {}
};

class RoomFactory {
public:
    static vector<Room> createRooms(int singleCount, int doubleCount, int suiteCount) {
        vector<Room> rooms;
        for (int i = 1; i <= singleCount; i++) {
            rooms.push_back(Room("S" + to_string(i), "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++) {
            rooms.push_back(Room("D" + to_string(i), "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++) {
            rooms.push_back(Room("U" + to_string(i), "SUITE"));
        }
        return rooms;
    }
};

class RoomPricingStrategy {
public:
    virtual double getPricePerNight(string roomType) = 0;
    virtual ~RoomPricingStrategy() {}
};

class StandardRoomPricingStrategy : public RoomPricingStrategy {
public:
    double getPricePerNight(string roomType) override {
        if (roomType == "SUITE") return 300.0;
        if (roomType == "DOUBLE") return 150.0;
        return 100.0;
    }
};

class Reservation {
public:
    string id;
    string roomId;
    string guestName;
    int checkInDay;
    int checkOutDay;

    Reservation(string id, string roomId, string guestName, int checkInDay, int checkOutDay)
        : id(id), roomId(roomId), guestName(guestName), checkInDay(checkInDay), checkOutDay(checkOutDay) {}
};

class ReservationObserver {
public:
    virtual void onReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice) = 0;
    virtual void onReservationRejected(string roomId, string guestName, string reason) = 0;
    virtual ~ReservationObserver() {}
};

class ConsoleReservationObserver : public ReservationObserver {
public:
    void onReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice) override {
        cout << "Reservation " << reservationId << " confirmed for " << roomId << ", guest " << guestName << ", total: " << totalPrice << endl;
    }

    void onReservationRejected(string roomId, string guestName, string reason) override {
        cout << "Reservation rejected for " << roomId << ", guest " << guestName << ": " << reason << endl;
    }
};

class HotelReservationService {
private:
    unordered_map<string, Room> rooms;
    vector<Reservation> reservations;
    RoomPricingStrategy* pricingStrategy;
    vector<ReservationObserver*> observers;
    int reservationCounter;

    void notifyRejected(string roomId, string guestName, string reason) {
        for (auto listener : observers) {
            listener->onReservationRejected(roomId, guestName, reason);
        }
    }

public:
    HotelReservationService(vector<Room> roomList, RoomPricingStrategy* pricingStrategy)
        : pricingStrategy(pricingStrategy), reservationCounter(0) {
        for (auto& room : roomList) {
            rooms.insert({room.id, room});
        }
    }

    void addObserver(ReservationObserver* observer) {
        observers.push_back(observer);
    }

    bool isRoomAvailable(string roomId, int checkIn, int checkOut) {
        for (auto& reservation : reservations) {
            if (reservation.roomId == roomId) {
                bool overlaps = checkIn < reservation.checkOutDay && reservation.checkInDay < checkOut;
                if (overlaps) return false;
            }
        }
        return true;
    }

    string bookRoom(string roomId, string guestName, int checkIn, int checkOut) {
        auto it = rooms.find(roomId);
        if (it == rooms.end()) {
            notifyRejected(roomId, guestName, "Room does not exist");
            return "";
        }
        Room& room = it->second;

        if (checkIn >= checkOut) {
            notifyRejected(roomId, guestName, "Check-in must be strictly before check-out");
            return "";
        }

        if (!isRoomAvailable(roomId, checkIn, checkOut)) {
            notifyRejected(roomId, guestName, "Room not available for these dates");
            return "";
        }

        int nights = checkOut-checkIn;
        double totalPrice = pricingStrategy->getPricePerNight(room.type) * nights;

        reservationCounter++;
        string reservationId = "RES-" + to_string(reservationCounter);
        reservations.push_back(Reservation(reservationId, roomId, guestName, checkIn, checkOut));

        for (auto listener : observers) {
            listener->onReservationConfirmed(reservationId, roomId, guestName, totalPrice);
        }
        return reservationId;
    }
};

int main() {
    cout << fixed << setprecision(1);
    // Factory pattern builds the room inventory: 0 single, 1 double, 0 suite
    vector<Room> roomList = RoomFactory::createRooms(0, 1, 0); // just D1

    StandardRoomPricingStrategy pricing;
    HotelReservationService service(roomList, &pricing);
    ConsoleReservationObserver observer;
    service.addObserver(&observer); // print every outcome

    service.bookRoom("D1", "Alice", 1, 5); // days 1-5, no conflicts, succeeds
    service.bookRoom("D1", "Bob", 3, 7);   // overlaps Alice's stay, rejected
    service.bookRoom("D1", "Carol", 5, 8); // starts exactly when Alice leaves, succeeds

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
        List<Room> roomList = RoomFactory.CreateRooms(0, 1, 0);

        HotelReservationService service = new HotelReservationService(roomList, new StandardRoomPricingStrategy());
        service.AddObserver(new ConsoleReservationObserver());

        service.BookRoom("D1", "Alice", 1, 5);
        service.BookRoom("D1", "Bob", 3, 7);
        service.BookRoom("D1", "Carol", 5, 8);
    }
}

class Room
{
    public string Id { get; private set; }
    public string Type { get; private set; }

    public Room(string id, string type)
    {
        Id = id;
        Type = type;
    }
}

class RoomFactory
{
    public static List<Room> CreateRooms(int singleCount, int doubleCount, int suiteCount)
    {
        List<Room> rooms = new List<Room>();
        for (int i = 1; i <= singleCount; i++)
        {
            rooms.Add(new Room("S" + i, "SINGLE"));
        }
        for (int i = 1; i <= doubleCount; i++)
        {
            rooms.Add(new Room("D" + i, "DOUBLE"));
        }
        for (int i = 1; i <= suiteCount; i++)
        {
            rooms.Add(new Room("U" + i, "SUITE"));
        }
        return rooms;
    }
}

interface RoomPricingStrategy
{
    double GetPricePerNight(string roomType);
}

class StandardRoomPricingStrategy : RoomPricingStrategy
{
    public double GetPricePerNight(string roomType)
    {
        if (roomType == "SUITE") return 300.0;
        if (roomType == "DOUBLE") return 150.0;
        return 100.0;
    }
}

class Reservation
{
    public string Id { get; private set; }
    public string RoomId { get; private set; }
    public string GuestName { get; private set; }
    public int CheckInDay { get; private set; }
    public int CheckOutDay { get; private set; }

    public Reservation(string id, string roomId, string guestName, int checkInDay, int checkOutDay)
    {
        Id = id;
        RoomId = roomId;
        GuestName = guestName;
        CheckInDay = checkInDay;
        CheckOutDay = checkOutDay;
    }
}

interface ReservationObserver
{
    void OnReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice);
    void OnReservationRejected(string roomId, string guestName, string reason);
}

class ConsoleReservationObserver : ReservationObserver
{
    public void OnReservationConfirmed(string reservationId, string roomId, string guestName, double totalPrice)
    {
        Console.WriteLine("Reservation " + reservationId + " confirmed for " + roomId + ", guest " + guestName
            + ", total: " + totalPrice.ToString("0.0", CultureInfo.InvariantCulture));
    }

    public void OnReservationRejected(string roomId, string guestName, string reason)
    {
        Console.WriteLine("Reservation rejected for " + roomId + ", guest " + guestName + ": " + reason);
    }
}

class HotelReservationService
{
    private Dictionary<string, Room> rooms;
    private List<Reservation> reservations;
    private RoomPricingStrategy pricingStrategy;
    private List<ReservationObserver> observers = new List<ReservationObserver>();
    private int reservationCounter = 0;

    public HotelReservationService(List<Room> roomList, RoomPricingStrategy pricingStrategy)
    {
        rooms = new Dictionary<string, Room>();
        foreach (Room room in roomList)
        {
            rooms[room.Id] = room;
        }
        reservations = new List<Reservation>();
        this.pricingStrategy = pricingStrategy;
    }

    public void AddObserver(ReservationObserver observer)
    {
        observers.Add(observer);
    }

    public bool IsRoomAvailable(string roomId, int checkIn, int checkOut)
    {
        foreach (Reservation reservation in reservations)
        {
            if (reservation.RoomId == roomId)
            {
                bool overlaps = checkIn < reservation.CheckOutDay && reservation.CheckInDay < checkOut;
                if (overlaps)
                {
                    return false;
                }
            }
        }
        return true;
    }

    public string BookRoom(string roomId, string guestName, int checkIn, int checkOut)
    {
        Room room;
        if (!rooms.TryGetValue(roomId, out room))
        {
            NotifyRejected(roomId, guestName, "Room does not exist");
            return null;
        }

        if (checkIn >= checkOut)
        {
            NotifyRejected(roomId, guestName, "Check-in must be strictly before check-out");
            return null;
        }

        if (!IsRoomAvailable(roomId, checkIn, checkOut))
        {
            NotifyRejected(roomId, guestName, "Room not available for these dates");
            return null;
        }

        int nights = checkOut - checkIn;
        double totalPrice = pricingStrategy.GetPricePerNight(room.Type) * nights;

        reservationCounter++;
        string reservationId = "RES-" + reservationCounter;
        reservations.Add(new Reservation(reservationId, roomId, guestName, checkIn, checkOut));

        foreach (ReservationObserver observer in observers)
        {
            observer.OnReservationConfirmed(reservationId, roomId, guestName, totalPrice);
        }
        return reservationId;
    }

    private void NotifyRejected(string roomId, string guestName, string reason)
    {
        foreach (ReservationObserver observer in observers)
        {
            observer.OnReservationRejected(roomId, guestName, reason);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Room struct {
	id       string
	roomType string
}

func NewRoom(id, roomType string) *Room {
	return &Room{id: id, roomType: roomType}
}

func (r *Room) GetId() string {
	return r.id
}

func (r *Room) GetType() string {
	return r.roomType
}

type RoomFactory struct{}

func (RoomFactory) CreateRooms(singleCount, doubleCount, suiteCount int) []*Room {
	rooms := []*Room{}
	for i := 1; i <= singleCount; i++ {
		rooms = append(rooms, NewRoom("S"+strconv.Itoa(i), "SINGLE"))
	}
	for i := 1; i <= doubleCount; i++ {
		rooms = append(rooms, NewRoom("D"+strconv.Itoa(i), "DOUBLE"))
	}
	for i := 1; i <= suiteCount; i++ {
		rooms = append(rooms, NewRoom("U"+strconv.Itoa(i), "SUITE"))
	}
	return rooms
}

type RoomPricingStrategy interface {
	GetPricePerNight(roomType string) float64
}

type StandardRoomPricingStrategy struct{}

func (StandardRoomPricingStrategy) GetPricePerNight(roomType string) float64 {
	if roomType == "SUITE" {
		return 300.0
	}
	if roomType == "DOUBLE" {
		return 150.0
	}
	return 100.0
}

type Reservation struct {
	id          string
	roomId      string
	guestName   string
	checkInDay  int
	checkOutDay int
}

func NewReservation(id, roomId, guestName string, checkInDay, checkOutDay int) *Reservation {
	return &Reservation{id: id, roomId: roomId, guestName: guestName, checkInDay: checkInDay, checkOutDay: checkOutDay}
}

func (r *Reservation) GetRoomId() string {
	return r.roomId
}

func (r *Reservation) GetCheckInDay() int {
	return r.checkInDay
}

func (r *Reservation) GetCheckOutDay() int {
	return r.checkOutDay
}

type ReservationObserver interface {
	OnReservationConfirmed(reservationId, roomId, guestName string, totalPrice float64)
	OnReservationRejected(roomId, guestName, reason string)
}

type ConsoleReservationObserver struct{}

func (ConsoleReservationObserver) OnReservationConfirmed(reservationId, roomId, guestName string, totalPrice float64) {
	fmt.Printf("Reservation %s confirmed for %s, guest %s, total: %.1f\n", reservationId, roomId, guestName, totalPrice)
}

func (ConsoleReservationObserver) OnReservationRejected(roomId, guestName, reason string) {
	fmt.Printf("Reservation rejected for %s, guest %s: %s\n", roomId, guestName, reason)
}

type HotelReservationService struct {
	rooms              map[string]*Room
	reservations       []*Reservation
	pricingStrategy    RoomPricingStrategy
	observers          []ReservationObserver
	reservationCounter int
}

func NewHotelReservationService(roomList []*Room, pricingStrategy RoomPricingStrategy) *HotelReservationService {
	rooms := map[string]*Room{}
	for _, room := range roomList {
		rooms[room.GetId()] = room
	}
	return &HotelReservationService{rooms: rooms, pricingStrategy: pricingStrategy}
}

func (s *HotelReservationService) AddObserver(observer ReservationObserver) {
	s.observers = append(s.observers, observer)
}

func (s *HotelReservationService) IsRoomAvailable(roomId string, checkIn, checkOut int) bool {
	for _, reservation := range s.reservations {
		if reservation.GetRoomId() == roomId {
			overlaps := checkIn < reservation.GetCheckOutDay() && reservation.GetCheckInDay() < checkOut
			if overlaps {
				return false
			}
		}
	}
	return true
}

func (s *HotelReservationService) BookRoom(roomId, guestName string, checkIn, checkOut int) string {
	room, ok := s.rooms[roomId]
	if !ok {
		s.notifyRejected(roomId, guestName, "Room does not exist")
		return ""
	}

	if checkIn >= checkOut {
		s.notifyRejected(roomId, guestName, "Check-in must be strictly before check-out")
		return ""
	}

	if !s.IsRoomAvailable(roomId, checkIn, checkOut) {
		s.notifyRejected(roomId, guestName, "Room not available for these dates")
		return ""
	}

	nights := checkOut - checkIn
	totalPrice := s.pricingStrategy.GetPricePerNight(room.GetType()) * float64(nights)

	s.reservationCounter++
	reservationId := "RES-" + strconv.Itoa(s.reservationCounter)
	s.reservations = append(s.reservations, NewReservation(reservationId, roomId, guestName, checkIn, checkOut))

	for _, observer := range s.observers {
		observer.OnReservationConfirmed(reservationId, roomId, guestName, totalPrice)
	}
	return reservationId
}

func (s *HotelReservationService) notifyRejected(roomId, guestName, reason string) {
	for _, observer := range s.observers {
		observer.OnReservationRejected(roomId, guestName, reason)
	}
}

func main() {
	roomList := RoomFactory{}.CreateRooms(0, 1, 0)

	service := NewHotelReservationService(roomList, StandardRoomPricingStrategy{})
	service.AddObserver(ConsoleReservationObserver{})

	service.BookRoom("D1", "Alice", 1, 5)
	service.BookRoom("D1", "Bob", 3, 7)
	service.BookRoom("D1", "Carol", 5, 8)
}

```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      hotelmanagement/
        Room.java
        RoomFactory.java
        RoomPricingStrategy.java
        StandardRoomPricingStrategy.java
        Reservation.java
        ReservationObserver.java
        ConsoleReservationObserver.java
        HotelReservationService.java
        Main.java
```

**python**

```python
hotel_management/
  room.py
  room_factory.py
  room_pricing_strategy.py
  reservation.py
  reservation_observer.py
  hotel_reservation_service.py
  main.py
```

**cpp**

```cpp
hotel_management/
  Room.h
  RoomFactory.h
  RoomPricingStrategy.h
  Reservation.h
  ReservationObserver.h
  HotelReservationService.h
  main.cpp
```

**csharp**

```csharp
hotel_management/
  Room.cs
  RoomFactory.cs
  RoomPricingStrategy.cs
  Reservation.cs
  ReservationObserver.cs
  HotelReservationService.cs
  Program.cs
```

**go**

```go
hotel_management/
  room.go
  room_factory.go
  room_pricing_strategy.go
  reservation.go
  reservation_observer.go
  hotel_reservation_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/",
            "  main/",
            "    java/",
            "      hotelmanagement/",
            "        Room.java",
            "        RoomFactory.java",
            "        RoomPricingStrategy.java",
            "        StandardRoomPricingStrategy.java",
            "        Reservation.java",
            "        ReservationObserver.java",
            "        ConsoleReservationObserver.java",
            "        HotelReservationService.java",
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

- Why does the overlap formula use strict less-than on both sides (checkIn < existingCheckOut AND existingCheckIn < checkOut) instead of less-than-or-equal? Because using less-than-or-equal would incorrectly reject a perfectly valid back-to-back stay where one guest’s checkout day equals the next guest’s checkin day.
- Why is availability checked by scanning reservations rather than maintaining a per-day boolean calendar for each room? For a small number of reservations per room, a linear scan is simple and fast enough, a calendar approach trades simplicity for better performance on rooms with very high booking density, discussed in Improvements.
- Why does bookRoom() validate the date range (checkIn strictly before checkOut) before ever running the overlap check? Because a nonsensical date range should be rejected on its own merits, independent of whether any existing reservations happen to exist.

---

## Trade-offs & Alternative Designs

- An alternative could maintain a sorted list (or interval tree) of reservations per room, allowing an O(log n) overlap check instead of O(n), valuable at very large scale, unnecessary complexity for a hotel’s typical booking volume.
- A simpler design could reject any booking touching a date already touched by another reservation (a less precise, coarser check), easier to implement, but would incorrectly reject valid back-to-back stays.
- Using a real date/time library instead of plain integers would be necessary in production for handling time zones and calendar edge cases, the core overlap algorithm itself is identical either way.

---

## Production Considerations & Best Practices

- Persist every room and reservation (already modeled in the ER diagram) so bookings survive a server restart.
- Add a database-level constraint or index supporting efficient overlap queries directly in SQL, mirroring the in-memory overlap check.
- Rate-limit booking attempts per user to prevent a single client from repeatedly probing availability across many rooms.
- Expose a read-only availability search API separately from bookRoom(), so a UI can show open dates without risking accidental mutation.
