# Elevator System

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **Medium** · Companies: Amazon, Microsoft, ThoughtWorks · Full Access

Source: https://algorithmxlr8.io/lld-problems/elevator-system

## Content

## 1. Problem Statement

**Design an elevator system for a building with multiple floors and multiple elevator cars.** Riders press UP or DOWN on a floor, the system picks the best car to answer, and once inside they choose a destination. The system must serve everyone with low waiting time while never compromising safety.Two design problems hide inside this everyday machine: **each car is a state machine** (idle, moving, doors open) that must behave safely in every state, and **the controller is a scheduler** that decides which car answers which call. The first is a State pattern problem; the second is a Strategy pattern problem, and keeping them separate is the whole design.- **Actors:** riders pressing buttons, the building system ticking the clock, and technicians taking cars in and out of service
- **Scope:** one building, N floors, M cars, hall and cab calls, LOOK style scheduling, in memory simulation
- **Goal:** a clean object oriented design where scheduling policy can change without touching the cars

An elevator is a state machine on rails, driven by a scheduler. Design the two separately and the problem falls apart into easy pieces.

---

## 2. Functional Requirements

**These are the behaviours the system must support for riders and for the building.** Every later decision traces back to this list.

![](../images/elevator-system/1783110712437-703711899.png)

- **Hall calls:** a rider on any floor presses UP or DOWN to request a pickup
- **Car assignment:** the controller picks the best car for every hall call
- **Cab calls:** a rider inside presses a destination floor button
- **Efficient movement:** a car serves stops in sweep order, not in the order buttons were pressed
- **Doors:** open on arrival, stay open a safe interval, reopen on obstruction
- **Status:** every floor shows each car position and direction
- **Safety:** overload detection blocks movement; emergency stop halts a car immediately
- **Maintenance:** a car can be removed from and returned to service

---

## 3. Non-Functional Requirements

**An elevator carries people, so the quality bar is ordered: safety first, then service, then elegance.**

![](../images/elevator-system/1783110714085-995010189.png)

### 3.1 Safety

No scheduling decision may ever override a safety interlock. Doors closed before moving, no movement on overload, and emergency stop beats everything.

### 3.2 Low wait time

**The scheduler exists to minimise how long riders wait and ride.** The LOOK sweep and a sensible assignment strategy are the levers.

### 3.3 Extensibility

New scheduling policies, destination dispatch keypads, and VIP modes must plug in as new classes, because buildings retune elevators for their traffic all the time.

### 3.4 Scalability in cars and floors

The same design must run 2 cars in a clinic or 12 cars in a tower. Nothing may hard code car counts or floor counts.

### 3.5 Thread Safety

Buttons are pressed on many floors at the same instant. Request intake and stop assignment must be safe under concurrency, with duplicates collapsed.

---

## 4. Clarifying Questions

**Elevator scope varies wildly, so pin it down before designing.** These questions separate a simulator from a control panel project.

- **Cars and floors:** how many of each, and are there basements or restricted floors?
- **Scheduling:** is nearest car acceptable, or do you want a smarter cost function?
- **Destination dispatch:** classic two button halls, or type the floor before boarding?
- **Capacity:** do we model weight and overload behaviour?
- **Simulation:** is time a clock tick we control, or real threads?
- **Priorities:** any VIP, freight, or fire service modes in scope?

**Assumed answers for this design:** M cars and N floors as constructor inputs; classic UP and DOWN hall buttons; nearest suitable car assignment behind a strategy interface; LOOK sweep per car; overload modelled; a step() clock tick drives the simulation; special modes discussed as extensions.

---

## 5. Assumptions & Constraints

**Saying these out loud keeps the interview scoped and honest.**

- **Time:** the world advances one step() at a time; one step moves a car one floor or toggles doors
- **Stops:** each car keeps its pending stops in a sorted set, not a FIFO queue
- **Sweep rule:** a car keeps its direction while any stop remains ahead, then reverses: the LOOK algorithm
- **Duplicates:** pressing an already lit button is a no op
- **Assignment:** a hall call is assigned to exactly one car at dispatch time
- **Safety:** door and weight interlocks are modelled as guards the states must respect
- **State:** in memory; the database section covers the persistent trip log

---

## 6. Core Entities

**The nouns of the problem become the classes, each with one job.**

![](../images/elevator-system/1783110715999-637965788.png)

- **ElevatorController:** the brain; receives every request and assigns it to a car through the strategy
- **Elevator:** one car; knows its floor, direction, pending stops, and current state
- **ElevatorState:** an interface with Idle, Moving, and DoorOpen implementations driving per tick behaviour
- **Request:** an abstract call; HallRequest carries a direction, CabRequest carries just a floor
- **SchedulingStrategy:** the pluggable policy that picks which car answers a hall call
- **Door:** the car door with open, close, and obstruction handling
- **Display observers:** floor panels that mirror car position and direction

---

## 7. Relationships Between Entities

**Who owns whom is half the design conversation.** All three relationship kinds appear here.

![](../images/elevator-system/1783110717505-902099220.png)

### 7.1 Composition

- **Controller composes the car fleet:** cars are created with the system and die with it
- **Each Elevator composes its Door:** a door has no life apart from its car

### 7.2 Association

- **Controller uses the SchedulingStrategy:** it calls pickCar and owns nothing inside the policy
- **States call back into their car:** to move it, open doors, and read the stop set
- **Elevator delegates to its current state:** the reference is swapped as the car moves between idle, moving, and door open
- **Controller notifies its observers:** displays subscribe and unsubscribe on their own, the controller does not own their lifecycle

### 7.3 Inheritance and realisation

- **HallRequest and CabRequest extend Request**
- **IdleState, MovingState, DoorOpenState implement ElevatorState;** NearestCarStrategy implements SchedulingStrategy

---

## 8. UML Class Diagram

**One picture holds the whole design:** the controller drives the fleet through a strategy, and each car delegates its per tick behaviour to a state.

![](../images/elevator-system/1787941225753-956078041.png)

Reading guide: the filled diamonds, controller to cars and car to door, are composition, the plain arrows to the state and strategy interfaces are association, and the two dashed hierarchies, states and strategies, are the two patterns at the heart of the design.

---

## 9. Design Patterns Used

**Two patterns split the problem cleanly, and two more support them.** Each earns its place with a reason.

### 9.1 State Pattern (the car)

**Why needed:** a car behaves differently per tick depending on whether it is idle, moving, or holding doors open. The same step() call must do three different things.

**Why it is the best choice:** the alternative is a status enum with a switch inside step(), which grows arms every time doors, safety, or new modes appear. One class per state keeps each behaviour small and testable.

**What it solves:** illegal actions like moving with open doors become impossible by construction, and adding a FireService or Maintenance state is one new class.

![](../images/elevator-system/1783110720976-492922322.png)

### 9.2 Strategy Pattern (the scheduler)

**Why needed:** which car answers a call is a business policy: nearest car, least loaded, zoned floors. Buildings tune this constantly.

**Why it is the best choice:** the policy is one pure decision, cars and request in, chosen car out, which is exactly a strategy interface. Hard coding it into the controller would force edits for every tuning.

**What it solves:** the controller stays frozen while policies compete; a new strategy is a new class and one constructor argument.

### 9.3 The LOOK sweep inside each car

**Within a car, stop order is not a pattern but an algorithm:** keep going in one direction while stops remain ahead, then reverse. It is the elevator version of the disk LOOK algorithm, and a sorted set makes it four lines of code.

![](../images/elevator-system/1783110722609-890621560.png)

### 9.4 Observer and Facade (supporting roles)

**Displays are observers** notified on every car move, keeping presentation out of the core. **The controller is a facade:** riders and the building talk to three methods and never touch cars directly.

> State runs each car, Strategy picks between cars, LOOK orders the stops. Three ideas, one clean system.

---

## 10. Class Design

**Each class in one breath: responsibility, attributes, methods.**

### 10.1 ElevatorController

- **Responsibility:** accept every request, deduplicate, assign to a car via the strategy, and tick the world
- **Attributes:** cars, strategy, pending hall calls
- **Methods:** requestPickup(floor, direction), requestFloor(carId, floor), step(), setMaintenance(carId), getStatus()

### 10.2 Elevator

- **Responsibility:** one car: hold position, direction, and stops; delegate each tick to its state
- **Attributes:** id, currentFloor, direction, sorted stop set, state, door, capacity
- **Methods:** addStop(floor), step(), nextStopInDirection(), reverse()

### 10.3 The state implementations

- **IdleState:** if a stop exists, choose a direction and become Moving; otherwise rest
- **MovingState:** advance one floor per tick; on reaching a stop, remove it and become DoorOpen
- **DoorOpenState:** hold doors for the dwell time, reopen on obstruction, then close and return to Moving or Idle

### 10.4 Request hierarchy and strategy

- **HallRequest:** floor plus desired direction, raised outside the car
- **CabRequest:** a destination floor, raised inside a specific car
- **NearestCarStrategy:** scores each car by distance and direction compatibility and returns the best

### 10.5 Door

- **Responsibility:** the safety boundary: open, close, and report obstruction
- **Methods:** open(), close() returning false when blocked, isObstructed()

---

## 11. Interface Design

**Two interfaces carry all the volatility:** what a car does each tick, and how a car is chosen.

![](../images/elevator-system/1783110724286-509313479.png)

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Elevator> cars = Arrays.asList(new Elevator(0, 8), new Elevator(1, 2));
        SchedulingStrategy strategy = new ClosestCarStrategy();
        Elevator car = strategy.pickCar(cars, new HallRequest(3));
        System.out.println("hall call at floor 3 goes to car " + car.getId());
        ElevatorState state = new IdleState();
        state.step(car);
    }
}

interface ElevatorState {
    void step(Elevator car);          // one tick of behaviour for this mode
}

interface SchedulingStrategy {
    // pure decision: given the fleet and a hall call, pick the car
    Elevator pickCar(List<Elevator> cars, HallRequest request);
}

class Elevator {
    private final int id;
    private final int currentFloor;

    Elevator(int id, int currentFloor) {
        this.id = id;
        this.currentFloor = currentFloor;
    }

    int getId() { return id; }
    int getCurrentFloor() { return currentFloor; }
}

class HallRequest {
    private final int floor;

    HallRequest(int floor) { this.floor = floor; }

    int getFloor() { return floor; }
}

class ClosestCarStrategy implements SchedulingStrategy {
    public Elevator pickCar(List<Elevator> cars, HallRequest request) {
        Elevator best = null;
        for (Elevator car : cars) {
            int distance = Math.abs(car.getCurrentFloor() - request.getFloor());
            if (best == null || distance < Math.abs(best.getCurrentFloor() - request.getFloor())) best = car;
        }
        return best;
    }
}

class IdleState implements ElevatorState {
    public void step(Elevator car) {
        System.out.println("car " + car.getId() + " rests at floor " + car.getCurrentFloor());
    }
}

```

**cpp**

```cpp
#include <cstdlib>
#include <iostream>
#include <vector>

class Elevator;      // full definition shown in a later block
class HallRequest;   // full definition shown in a later block

struct ElevatorState {
    virtual void step(Elevator& car) = 0;      // one tick of behaviour for this mode
    virtual ~ElevatorState() = default;
};

struct SchedulingStrategy {
    // pure decision: given the fleet and a hall call, pick the car
    virtual Elevator* pickCar(const std::vector<Elevator*>& cars, const HallRequest& request) = 0;
    virtual ~SchedulingStrategy() = default;
};

class Elevator {
public:
    Elevator(int id, int currentFloor) : id_(id), currentFloor_(currentFloor) {}

    int getId() const { return id_; }
    int getCurrentFloor() const { return currentFloor_; }

private:
    int id_;
    int currentFloor_;
};

class HallRequest {
public:
    explicit HallRequest(int floor) : floor_(floor) {}

    int getFloor() const { return floor_; }

private:
    int floor_;
};

class ClosestCarStrategy : public SchedulingStrategy {
public:
    Elevator* pickCar(const std::vector<Elevator*>& cars, const HallRequest& request) override {
        Elevator* best = nullptr;
        for (Elevator* car : cars) {
            int distance = std::abs(car->getCurrentFloor() - request.getFloor());
            if (best == nullptr || distance < std::abs(best->getCurrentFloor() - request.getFloor())) best = car;
        }
        return best;
    }
};

class IdleState : public ElevatorState {
public:
    void step(Elevator& car) override {
        std::cout << "car " << car.getId() << " rests at floor " << car.getCurrentFloor() << "\n";
    }
};

int main() {
    Elevator first(0, 8);
    Elevator second(1, 2);
    std::vector<Elevator*> cars = {&first, &second};
    ClosestCarStrategy closest;
    SchedulingStrategy& strategy = closest;
    Elevator* car = strategy.pickCar(cars, HallRequest(3));
    std::cout << "hall call at floor 3 goes to car " << car->getId() << "\n";
    IdleState idle;
    ElevatorState& state = idle;
    state.step(*car);
    return 0;
}

```

**python**

```python
from abc import ABC, abstractmethod
from typing import List, Optional


class ElevatorState(ABC):
    @abstractmethod
    def step(self, car: "Elevator") -> None: ...          # one tick of behaviour for this mode


class SchedulingStrategy(ABC):
    # pure decision: given the fleet and a hall call, pick the car
    @abstractmethod
    def pick_car(self, cars: List["Elevator"], request: "HallRequest") -> Optional["Elevator"]: ...


class Elevator:
    def __init__(self, elevator_id: int, current_floor: int):
        self._id = elevator_id
        self._current_floor = current_floor

    def get_id(self) -> int: return self._id
    def get_current_floor(self) -> int: return self._current_floor


class HallRequest:
    def __init__(self, floor: int):
        self._floor = floor

    def get_floor(self) -> int: return self._floor


class ClosestCarStrategy(SchedulingStrategy):
    def pick_car(self, cars: List[Elevator], request: HallRequest) -> Optional[Elevator]:
        best: Optional[Elevator] = None
        for car in cars:
            distance = abs(car.get_current_floor() - request.get_floor())
            if best is None or distance < abs(best.get_current_floor() - request.get_floor()):
                best = car
        return best


class IdleState(ElevatorState):
    def step(self, car: Elevator) -> None:
        print(f"car {car.get_id()} rests at floor {car.get_current_floor()}")


def main() -> None:
    cars = [Elevator(0, 8), Elevator(1, 2)]
    strategy: SchedulingStrategy = ClosestCarStrategy()
    car = strategy.pick_car(cars, HallRequest(3))
    print(f"hall call at floor 3 goes to car {car.get_id()}")
    state: ElevatorState = IdleState()
    state.step(car)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        List<Elevator> cars = new List<Elevator> { new Elevator(0, 8), new Elevator(1, 2) };
        SchedulingStrategy strategy = new ClosestCarStrategy();
        Elevator car = strategy.PickCar(cars, new HallRequest(3));
        Console.WriteLine("hall call at floor 3 goes to car " + car.GetId());
        ElevatorState state = new IdleState();
        state.Step(car);
    }
}

interface ElevatorState
{
    void Step(Elevator car);
}

interface SchedulingStrategy
{
    Elevator PickCar(List<Elevator> cars, HallRequest request);
}

class Elevator
{
    private readonly int id;
    private readonly int currentFloor;

    public Elevator(int id, int currentFloor)
    {
        this.id = id;
        this.currentFloor = currentFloor;
    }

    public int GetId() { return id; }
    public int GetCurrentFloor() { return currentFloor; }
}

class HallRequest
{
    private readonly int floor;

    public HallRequest(int floor) { this.floor = floor; }

    public int GetFloor() { return floor; }
}

class ClosestCarStrategy : SchedulingStrategy
{
    public Elevator PickCar(List<Elevator> cars, HallRequest request)
    {
        Elevator best = null;
        foreach (Elevator car in cars)
        {
            int distance = Math.Abs(car.GetCurrentFloor() - request.GetFloor());
            if (best == null || distance < Math.Abs(best.GetCurrentFloor() - request.GetFloor())) best = car;
        }
        return best;
    }
}

class IdleState : ElevatorState
{
    public void Step(Elevator car)
    {
        Console.WriteLine("car " + car.GetId() + " rests at floor " + car.GetCurrentFloor());
    }
}

```

**go**

```go
package main

import "fmt"

type ElevatorState interface {
	Step(car *Elevator)
}

type SchedulingStrategy interface {
	PickCar(cars []*Elevator, request HallRequest) *Elevator
}

type Elevator struct {
	id           int
	currentFloor int
}

func NewElevator(id, currentFloor int) *Elevator {
	return &Elevator{id: id, currentFloor: currentFloor}
}

func (e *Elevator) ID() int           { return e.id }
func (e *Elevator) CurrentFloor() int { return e.currentFloor }

type HallRequest struct {
	floor int
}

func (r HallRequest) Floor() int { return r.floor }

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type ClosestCarStrategy struct{}

func (ClosestCarStrategy) PickCar(cars []*Elevator, request HallRequest) *Elevator {
	var best *Elevator
	for _, car := range cars {
		distance := abs(car.CurrentFloor() - request.Floor())
		if best == nil || distance < abs(best.CurrentFloor()-request.Floor()) {
			best = car
		}
	}
	return best
}

type IdleState struct{}

func (IdleState) Step(car *Elevator) {
	fmt.Printf("car %d rests at floor %d\n", car.ID(), car.CurrentFloor())
}

func main() {
	cars := []*Elevator{NewElevator(0, 8), NewElevator(1, 2)}
	var strategy SchedulingStrategy = ClosestCarStrategy{}
	car := strategy.PickCar(cars, HallRequest{floor: 3})
	fmt.Printf("hall call at floor 3 goes to car %d\n", car.ID())
	var state ElevatorState = IdleState{}
	state.Step(car)
}

```

**Why ElevatorState is an interface:** the car holds one reference and calls step() blindly; each mode decides what a tick means. Adding a mode never touches the car.

**Why SchedulingStrategy is an interface:** assignment is a pure function that buildings want to swap. Keeping it stateless makes strategies trivially testable: feed cars, assert the pick.

---

## 12. Sequence Diagrams

**Three workflows tell the story:** a simple pickup, two calls merged into one sweep, and safety overriding everything.

### 12.1 Happy path: hall call to destination

![](../images/elevator-system/1783110725871-564380639.png)

The button talks only to the controller, the strategy picks car 2, and from there the car handles everything: arrival, doors, and the cab call to floor 12.

### 12.2 Two calls, one sweep

![](../images/elevator-system/1783110727620-850278592.png)

Riders at 3 and 7 both want to go up while the car climbs from 2. **The sorted stop set serves them in floor order, 3 then 7,** regardless of who pressed first. This is the LOOK sweep visible in a sequence.

### 12.3 Safety path: overload

![](../images/elevator-system/1783110729192-989028300.png)

**The weight sensor outranks the scheduler.** The car refuses to move, keeps doors open, and resumes only when the load is safe. No state may ignore a safety guard.

---

## 13. Important Workflows

**The request pipeline is short, and every arrow has a reason.**

![](../images/elevator-system/1783110730986-917229152.png)

### 13.1 Happy path, step by step

1. A rider presses UP on floor 5; the controller receives requestPickup(5, UP)
2. Duplicate check: if floor 5 UP is already pending, the press is ignored
3. The strategy scores all in service cars and picks the best
4. addStop(5) inserts the floor into that car sorted stop set
5. The car sweeps to floor 5, opens doors, and the rider boards
6. The cab call 12 is added; the car continues the sweep and delivers

### 13.2 Failure scenarios

- **All cars in maintenance:** the controller rejects with NoCarAvailable and the hall panel shows out of service
- **Door obstruction:** DoorOpen state reopens and restarts the dwell timer; repeated obstruction raises an alert
- **Overload:** the car parks with doors open until weight drops
- **Car pulled mid trip:** its unserved stops are re dispatched to other cars through the same strategy
- **Invalid floor:** rejected instantly with InvalidFloor, no state touched

---

## 14. Public APIs / Methods

**Riders see two calls; the building sees three more.** Everything else is internal.

![](../images/elevator-system/1783110732641-574524584.png)

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;

public class Main {
    public static void main(String[] args) {
        ElevatorApi ctrl = new ElevatorController(2);
        ctrl.requestPickup(2, Direction.UP);
        ctrl.requestFloor(0, 4);
        ctrl.setMaintenance(1, true);
        for (int t = 0; t < 4; t++) ctrl.step();
        for (CarStatus s : ctrl.getStatus()) System.out.println(s);
    }
}

interface ElevatorApi {
    // rider facing
    public void requestPickup(int floor, Direction dir);   // hall button
    public void requestFloor(int carId, int floor);        // cab button

    // building facing
    public void step();                                    // advance the world one tick
    public void setMaintenance(int carId, boolean on);     // pull or return a car
    public List<CarStatus> getStatus();                    // floor, direction, doors per car
}

enum Direction { UP, DOWN, NONE }

class CarStatus {
    private final int carId;
    private final int floor;
    private final Direction direction;
    private final boolean doorsOpen;
    private final boolean inService;

    CarStatus(int carId, int floor, Direction direction, boolean doorsOpen, boolean inService) {
        this.carId = carId;
        this.floor = floor;
        this.direction = direction;
        this.doorsOpen = doorsOpen;
        this.inService = inService;
    }

    public String toString() {
        return "car " + carId + ": floor " + floor + ", " + direction + ", doors "
            + (doorsOpen ? "open" : "closed") + (inService ? "" : ", in maintenance");
    }
}

class Car {
    final int id;
    int floor = 0;
    Direction direction = Direction.NONE;
    boolean doorsOpen = false;
    boolean inService = true;
    final TreeSet<Integer> stops = new TreeSet<>();

    Car(int id) { this.id = id; }
}

class ElevatorController implements ElevatorApi {
    private final List<Car> cars = new ArrayList<>();

    ElevatorController(int carCount) {
        for (int i = 0; i < carCount; i++) cars.add(new Car(i));
    }

    public void requestPickup(int floor, Direction dir) {
        Car best = null;
        for (Car car : cars) {
            if (!car.inService) continue;
            if (best == null || Math.abs(car.floor - floor) < Math.abs(best.floor - floor)) best = car;
        }
        if (best == null) return;
        best.stops.add(floor);
        System.out.println("hall call at " + floor + " going " + dir + " goes to car " + best.id);
    }

    public void requestFloor(int carId, int floor) {
        cars.get(carId).stops.add(floor);
        System.out.println("car " + carId + " gets a cab call for floor " + floor);
    }

    public void step() {
        for (Car car : cars) {
            if (!car.inService) continue;
            car.doorsOpen = false;
            if (car.stops.isEmpty()) {
                car.direction = Direction.NONE;
                continue;
            }
            int target = car.stops.first();
            if (target != car.floor) {
                car.direction = target > car.floor ? Direction.UP : Direction.DOWN;
                car.floor += target > car.floor ? 1 : -1;
            }
            if (car.floor == target) {
                car.stops.remove(target);
                car.doorsOpen = true;
                if (car.stops.isEmpty()) car.direction = Direction.NONE;
            }
        }
    }

    public void setMaintenance(int carId, boolean on) {
        cars.get(carId).inService = !on;
        System.out.println("car " + carId + (on ? " pulled for maintenance" : " back in service"));
    }

    public List<CarStatus> getStatus() {
        List<CarStatus> out = new ArrayList<>();
        for (Car car : cars) out.add(new CarStatus(car.id, car.floor, car.direction, car.doorsOpen, car.inService));
        return out;
    }
}

```

**cpp**

```cpp
#include <cstdlib>
#include <iostream>
#include <set>
#include <string>
#include <vector>

enum class Direction { UP, DOWN, NONE };

std::string toString(Direction d) {
    if (d == Direction::UP) return "UP";
    if (d == Direction::DOWN) return "DOWN";
    return "NONE";
}

class CarStatus {
public:
    CarStatus(int carId, int floor, Direction direction, bool doorsOpen, bool inService)
        : carId_(carId), floor_(floor), direction_(direction), doorsOpen_(doorsOpen), inService_(inService) {}

    std::string toString() const {
        return "car " + std::to_string(carId_) + ": floor " + std::to_string(floor_) + ", " + ::toString(direction_)
            + ", doors " + (doorsOpen_ ? "open" : "closed") + (inService_ ? "" : ", in maintenance");
    }

private:
    int carId_;
    int floor_;
    Direction direction_;
    bool doorsOpen_;
    bool inService_;
};

struct ElevatorApi {
    // rider facing
    virtual void requestPickup(int floor, Direction dir) = 0;      // hall button
    virtual void requestFloor(int carId, int floor) = 0;           // cab button

    // building facing
    virtual void step() = 0;                                       // advance the world one tick
    virtual void setMaintenance(int carId, bool on) = 0;            // pull or return a car
    virtual std::vector<CarStatus> getStatus() = 0;                 // floor, direction, doors per car
    virtual ~ElevatorApi() = default;
};

struct Car {
    explicit Car(int carId) : id(carId) {}

    int id;
    int floor = 0;
    Direction direction = Direction::NONE;
    bool doorsOpen = false;
    bool inService = true;
    std::set<int> stops;
};

class ElevatorController : public ElevatorApi {
public:
    explicit ElevatorController(int carCount) {
        for (int i = 0; i < carCount; i++) cars_.emplace_back(i);
    }

    void requestPickup(int floor, Direction dir) override {
        Car* best = nullptr;
        for (Car& car : cars_) {
            if (!car.inService) continue;
            if (best == nullptr || std::abs(car.floor - floor) < std::abs(best->floor - floor)) best = &car;
        }
        if (best == nullptr) return;
        best->stops.insert(floor);
        std::cout << "hall call at " << floor << " going " << toString(dir) << " goes to car " << best->id << "\n";
    }

    void requestFloor(int carId, int floor) override {
        cars_[carId].stops.insert(floor);
        std::cout << "car " << carId << " gets a cab call for floor " << floor << "\n";
    }

    void step() override {
        for (Car& car : cars_) {
            if (!car.inService) continue;
            car.doorsOpen = false;
            if (car.stops.empty()) {
                car.direction = Direction::NONE;
                continue;
            }
            int target = *car.stops.begin();
            if (target != car.floor) {
                car.direction = target > car.floor ? Direction::UP : Direction::DOWN;
                car.floor += target > car.floor ? 1 : -1;
            }
            if (car.floor == target) {
                car.stops.erase(target);
                car.doorsOpen = true;
                if (car.stops.empty()) car.direction = Direction::NONE;
            }
        }
    }

    void setMaintenance(int carId, bool on) override {
        cars_[carId].inService = !on;
        std::cout << "car " << carId << (on ? " pulled for maintenance" : " back in service") << "\n";
    }

    std::vector<CarStatus> getStatus() override {
        std::vector<CarStatus> out;
        for (const Car& car : cars_) out.emplace_back(car.id, car.floor, car.direction, car.doorsOpen, car.inService);
        return out;
    }

private:
    std::vector<Car> cars_;
};

int main() {
    ElevatorController controller(2);
    ElevatorApi& ctrl = controller;
    ctrl.requestPickup(2, Direction::UP);
    ctrl.requestFloor(0, 4);
    ctrl.setMaintenance(1, true);
    for (int t = 0; t < 4; t++) ctrl.step();
    for (const CarStatus& s : ctrl.getStatus()) std::cout << s.toString() << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

from enum import Enum
from typing import List


class ElevatorApi:
    # rider facing
    def request_pickup(self, floor: int, direction: Direction) -> None: ...   # hall button
    def request_floor(self, car_id: int, floor: int) -> None: ...              # cab button

    # building facing
    def step(self) -> None: ...                                    # advance the world one tick
    def set_maintenance(self, car_id: int, on: bool) -> None: ...   # pull or return a car
    def get_status(self) -> List["CarStatus"]: ...                  # floor, direction, doors per car


class Direction(Enum):
    UP = "UP"
    DOWN = "DOWN"
    NONE = "NONE"


class CarStatus:
    def __init__(self, car_id: int, floor: int, direction: Direction, doors_open: bool, in_service: bool):
        self._car_id = car_id
        self._floor = floor
        self._direction = direction
        self._doors_open = doors_open
        self._in_service = in_service

    def __str__(self) -> str:
        doors = "open" if self._doors_open else "closed"
        tail = "" if self._in_service else ", in maintenance"
        return f"car {self._car_id}: floor {self._floor}, {self._direction.value}, doors {doors}{tail}"


class Car:
    def __init__(self, car_id: int):
        self.id = car_id
        self.floor = 0
        self.direction = Direction.NONE
        self.doors_open = False
        self.in_service = True
        self.stops: set = set()


class ElevatorController(ElevatorApi):
    def __init__(self, car_count: int):
        self._cars = [Car(i) for i in range(car_count)]

    def request_pickup(self, floor: int, direction: Direction) -> None:
        best = None
        for car in self._cars:
            if not car.in_service:
                continue
            if best is None or abs(car.floor - floor) < abs(best.floor - floor):
                best = car
        if best is None:
            return
        best.stops.add(floor)
        print(f"hall call at {floor} going {direction.value} goes to car {best.id}")

    def request_floor(self, car_id: int, floor: int) -> None:
        self._cars[car_id].stops.add(floor)
        print(f"car {car_id} gets a cab call for floor {floor}")

    def step(self) -> None:
        for car in self._cars:
            if not car.in_service:
                continue
            car.doors_open = False
            if not car.stops:
                car.direction = Direction.NONE
                continue
            target = min(car.stops)
            if target != car.floor:
                car.direction = Direction.UP if target > car.floor else Direction.DOWN
                car.floor += 1 if target > car.floor else -1
            if car.floor == target:
                car.stops.discard(target)
                car.doors_open = True
                if not car.stops:
                    car.direction = Direction.NONE

    def set_maintenance(self, car_id: int, on: bool) -> None:
        self._cars[car_id].in_service = not on
        print(f"car {car_id} {'pulled for maintenance' if on else 'back in service'}")

    def get_status(self) -> List[CarStatus]:
        return [CarStatus(c.id, c.floor, c.direction, c.doors_open, c.in_service) for c in self._cars]


def main() -> None:
    ctrl: ElevatorApi = ElevatorController(2)
    ctrl.request_pickup(2, Direction.UP)
    ctrl.request_floor(0, 4)
    ctrl.set_maintenance(1, True)
    for _ in range(4):
        ctrl.step()
    for s in ctrl.get_status():
        print(s)


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        ElevatorApi ctrl = new ElevatorController(2);
        ctrl.RequestPickup(2, Direction.UP);
        ctrl.RequestFloor(0, 4);
        ctrl.SetMaintenance(1, true);
        for (int t = 0; t < 4; t++) ctrl.Step();
        foreach (CarStatus s in ctrl.GetStatus()) Console.WriteLine(s);
    }
}

interface ElevatorApi
{
    void RequestPickup(int floor, Direction dir);
    void RequestFloor(int carId, int floor);

    void Step();
    void SetMaintenance(int carId, bool on);
    List<CarStatus> GetStatus();
}

enum Direction { UP, DOWN, NONE }

class CarStatus
{
    private readonly int carId;
    private readonly int floor;
    private readonly Direction direction;
    private readonly bool doorsOpen;
    private readonly bool inService;

    public CarStatus(int carId, int floor, Direction direction, bool doorsOpen, bool inService)
    {
        this.carId = carId;
        this.floor = floor;
        this.direction = direction;
        this.doorsOpen = doorsOpen;
        this.inService = inService;
    }

    public override string ToString()
    {
        return "car " + carId + ": floor " + floor + ", " + direction + ", doors "
            + (doorsOpen ? "open" : "closed") + (inService ? "" : ", in maintenance");
    }
}

class Car
{
    public readonly int Id;
    public int Floor = 0;
    public Direction Dir = Direction.NONE;
    public bool DoorsOpen = false;
    public bool InService = true;
    public readonly SortedSet<int> Stops = new SortedSet<int>();

    public Car(int id) { Id = id; }
}

class ElevatorController : ElevatorApi
{
    private readonly List<Car> cars = new List<Car>();

    public ElevatorController(int carCount)
    {
        for (int i = 0; i < carCount; i++) cars.Add(new Car(i));
    }

    public void RequestPickup(int floor, Direction dir)
    {
        Car best = null;
        foreach (Car car in cars)
        {
            if (!car.InService) continue;
            if (best == null || Math.Abs(car.Floor - floor) < Math.Abs(best.Floor - floor)) best = car;
        }
        if (best == null) return;
        best.Stops.Add(floor);
        Console.WriteLine("hall call at " + floor + " going " + dir + " goes to car " + best.Id);
    }

    public void RequestFloor(int carId, int floor)
    {
        cars[carId].Stops.Add(floor);
        Console.WriteLine("car " + carId + " gets a cab call for floor " + floor);
    }

    public void Step()
    {
        foreach (Car car in cars)
        {
            if (!car.InService) continue;
            car.DoorsOpen = false;
            if (car.Stops.Count == 0)
            {
                car.Dir = Direction.NONE;
                continue;
            }
            int target = car.Stops.Min;
            if (target != car.Floor)
            {
                car.Dir = target > car.Floor ? Direction.UP : Direction.DOWN;
                car.Floor += target > car.Floor ? 1 : -1;
            }
            if (car.Floor == target)
            {
                car.Stops.Remove(target);
                car.DoorsOpen = true;
                if (car.Stops.Count == 0) car.Dir = Direction.NONE;
            }
        }
    }

    public void SetMaintenance(int carId, bool on)
    {
        cars[carId].InService = !on;
        Console.WriteLine("car " + carId + (on ? " pulled for maintenance" : " back in service"));
    }

    public List<CarStatus> GetStatus()
    {
        List<CarStatus> result = new List<CarStatus>();
        foreach (Car car in cars) result.Add(new CarStatus(car.Id, car.Floor, car.Dir, car.DoorsOpen, car.InService));
        return result;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

type ElevatorAPI interface {
	RequestPickup(floor int, dir Direction)
	RequestFloor(carID, floor int)

	Step()
	SetMaintenance(carID int, on bool)
	GetStatus() []CarStatus
}

type Direction int

const (
	Up Direction = iota
	Down
	None
)

func (d Direction) String() string {
	switch d {
	case Up:
		return "UP"
	case Down:
		return "DOWN"
	}
	return "NONE"
}

type CarStatus struct {
	carID     int
	floor     int
	direction Direction
	doorsOpen bool
	inService bool
}

func (s CarStatus) String() string {
	doors := "closed"
	if s.doorsOpen {
		doors = "open"
	}
	tail := ""
	if !s.inService {
		tail = ", in maintenance"
	}
	return fmt.Sprintf("car %d: floor %d, %s, doors %s%s", s.carID, s.floor, s.direction, doors, tail)
}

type Car struct {
	id        int
	floor     int
	direction Direction
	doorsOpen bool
	inService bool
	stops     map[int]bool
}

func (c *Car) lowestStop() int {
	keys := make([]int, 0, len(c.stops))
	for k := range c.stops {
		keys = append(keys, k)
	}
	sort.Ints(keys)
	return keys[0]
}

type ElevatorController struct {
	cars []*Car
}

func NewElevatorController(carCount int) *ElevatorController {
	c := &ElevatorController{}
	for i := 0; i < carCount; i++ {
		c.cars = append(c.cars, &Car{id: i, direction: None, inService: true, stops: map[int]bool{}})
	}
	return c
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

func (c *ElevatorController) RequestPickup(floor int, dir Direction) {
	var best *Car
	for _, car := range c.cars {
		if !car.inService {
			continue
		}
		if best == nil || abs(car.floor-floor) < abs(best.floor-floor) {
			best = car
		}
	}
	if best == nil {
		return
	}
	best.stops[floor] = true
	fmt.Printf("hall call at %d going %s goes to car %d\n", floor, dir, best.id)
}

func (c *ElevatorController) RequestFloor(carID, floor int) {
	c.cars[carID].stops[floor] = true
	fmt.Printf("car %d gets a cab call for floor %d\n", carID, floor)
}

func (c *ElevatorController) Step() {
	for _, car := range c.cars {
		if !car.inService {
			continue
		}
		car.doorsOpen = false
		if len(car.stops) == 0 {
			car.direction = None
			continue
		}
		target := car.lowestStop()
		if target != car.floor {
			if target > car.floor {
				car.direction = Up
				car.floor++
			} else {
				car.direction = Down
				car.floor--
			}
		}
		if car.floor == target {
			delete(car.stops, target)
			car.doorsOpen = true
			if len(car.stops) == 0 {
				car.direction = None
			}
		}
	}
}

func (c *ElevatorController) SetMaintenance(carID int, on bool) {
	c.cars[carID].inService = !on
	if on {
		fmt.Printf("car %d pulled for maintenance\n", carID)
	} else {
		fmt.Printf("car %d back in service\n", carID)
	}
}

func (c *ElevatorController) GetStatus() []CarStatus {
	out := make([]CarStatus, 0, len(c.cars))
	for _, car := range c.cars {
		out = append(out, CarStatus{car.id, car.floor, car.direction, car.doorsOpen, car.inService})
	}
	return out
}

func main() {
	var ctrl ElevatorAPI = NewElevatorController(2)
	ctrl.RequestPickup(2, Up)
	ctrl.RequestFloor(0, 4)
	ctrl.SetMaintenance(1, true)
	for t := 0; t < 4; t++ {
		ctrl.Step()
	}
	for _, s := range ctrl.GetStatus() {
		fmt.Println(s)
	}
}

```

- **requestPickup:** validates the floor, deduplicates, and dispatches through the strategy
- **requestFloor:** adds a stop to one specific car, deduplicated per car
- **step:** ticks every car once; states do the rest
- **setMaintenance:** drains and re dispatches the car pending stops

---

## 15. Exception Handling

**Failures are explicit, specific, and never corrupt a car.**

![](../images/elevator-system/1783110734371-998400632.png)

### 15.1 Invalid inputs

- **InvalidFloorException:** a floor outside the building, rejected before any dispatch
- **UnknownCarException:** a cab call naming a car that does not exist

### 15.2 Resource unavailable

- **NoCarAvailableException:** every car is out of service; the hall call is refused loudly, not queued silently
- **CarInMaintenanceException:** direct requests to a pulled car are rejected

### 15.3 Business rule violations

- **OverloadException:** movement refused while weight exceeds capacity
- **DoorObstructedException:** close attempts fail safely and reopen

### 15.4 System failures

- **Emergency stop:** a Halted state that only a technician reset can leave
- **Guarantee:** every exception leaves stop sets and states consistent; a failed dispatch assigns nothing

---

## 16. Concurrency Considerations

**The contention point is the controller intake, not the cars.** Many floors press buttons in the same instant.

![](../images/elevator-system/1783110735975-441818490.png)

### 16.1 Race conditions

- **Duplicate hall calls:** two riders press floor 5 UP together; the system must create one stop, not two
- **Assign versus maintenance:** a car being pulled exactly as the strategy picks it
- **Stop set mutation:** a cab call added while the state is choosing the next stop

### 16.2 Synchronization requirements

The rule mirrors every LLD problem: **make the check and the change one atomic step, and lock the smallest thing.** Intake and dedup lock the pending set; each car stop set is a concurrent sorted set; maintenance flips inside the same lock as assignment.

### 16.3 Thread safety mechanisms

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.NavigableSet;
import java.util.Objects;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentSkipListSet;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ElevatorController ctrl = new ElevatorController(2, 15, new NearestCarStrategy());
        List<Thread> riders = new ArrayList<>();
        for (int i = 0; i < 4; i++) riders.add(new Thread(() -> ctrl.requestPickup(5, Direction.UP)));
        for (Thread t : riders) t.start();
        for (Thread t : riders) t.join();
        System.out.println("pending hall calls: " + ctrl.pendingCount());
        System.out.println("car 0 stops: " + ctrl.getCar(0).getStops());
        try {
            ctrl.requestPickup(20, Direction.DOWN);
        } catch (RuntimeException e) {
            System.out.println("rejected: " + e.getMessage());
        }
        ctrl.getCar(0).setInService(false);
        ctrl.getCar(1).setInService(false);
        try {
            ctrl.requestPickup(7, Direction.DOWN);
        } catch (RuntimeException e) {
            System.out.println("rejected: " + e.getMessage());
        }
        System.out.println("pending hall calls: " + ctrl.pendingCount());
    }
}

class ElevatorController {
    private final Set<HallKey> pending = ConcurrentHashMap.newKeySet();
    private final List<Elevator> cars = new ArrayList<>();
    private final SchedulingStrategy strategy;
    private final int floors;

    ElevatorController(int carCount, int floors, SchedulingStrategy strategy) {
        this.floors = floors;
        this.strategy = strategy;
        for (int i = 0; i < carCount; i++) cars.add(new Elevator(i));
    }

    public void requestPickup(int floor, Direction dir) {
        if (!valid(floor)) throw new InvalidFloorException(floor);
        if (!pending.add(new HallKey(floor, dir))) return;   // atomic dedup: only one wins
        synchronized (this) {                                 // assignment is serialized
            Elevator car = strategy.pickCar(inServiceCars(), new HallRequest(floor, dir));
            if (car == null) { pending.remove(new HallKey(floor, dir)); throw new NoCarAvailableException(); }
            car.addStop(floor);                               // ConcurrentSkipListSet inside
        }
    }

    private boolean valid(int floor) { return floor >= 0 && floor < floors; }

    private List<Elevator> inServiceCars() {
        List<Elevator> out = new ArrayList<>();
        for (Elevator car : cars) if (car.isInService()) out.add(car);
        return out;
    }

    public int pendingCount() { return pending.size(); }
    public Elevator getCar(int id) { return cars.get(id); }
}

enum Direction { UP, DOWN, NONE }

class HallKey {
    private final int floor;
    private final Direction direction;

    HallKey(int floor, Direction direction) {
        this.floor = floor;
        this.direction = direction;
    }

    @Override
    public boolean equals(Object o) {
        if (!(o instanceof HallKey)) return false;
        HallKey k = (HallKey) o;
        return floor == k.floor && direction == k.direction;
    }

    @Override
    public int hashCode() { return Objects.hash(floor, direction); }
}

class HallRequest {
    private final int floor;
    private final Direction direction;

    HallRequest(int floor, Direction direction) {
        this.floor = floor;
        this.direction = direction;
    }

    int getFloor() { return floor; }
    Direction getDirection() { return direction; }
}

class Elevator {
    private final int id;
    private final int currentFloor = 0;
    private final NavigableSet<Integer> stops = new ConcurrentSkipListSet<>();
    private volatile boolean inService = true;

    Elevator(int id) { this.id = id; }

    void addStop(int floor) {
        if (stops.add(floor)) System.out.println("car " + id + " gets a stop at floor " + floor);
    }

    NavigableSet<Integer> getStops() { return stops; }
    int getCurrentFloor() { return currentFloor; }
    boolean isInService() { return inService; }
    void setInService(boolean b) { inService = b; }
}

interface SchedulingStrategy {
    Elevator pickCar(List<Elevator> cars, HallRequest request);
}

class NearestCarStrategy implements SchedulingStrategy {
    public Elevator pickCar(List<Elevator> cars, HallRequest req) {
        Elevator best = null;
        for (Elevator car : cars) {
            int distance = Math.abs(car.getCurrentFloor() - req.getFloor());
            if (best == null || distance < Math.abs(best.getCurrentFloor() - req.getFloor())) best = car;
        }
        return best;
    }
}

class InvalidFloorException extends RuntimeException {
    InvalidFloorException(int floor) { super("invalid floor " + floor); }
}

class NoCarAvailableException extends RuntimeException {
    NoCarAvailableException() { super("no car available"); }
}

```

**cpp**

```cpp
#include <cstdlib>
#include <iostream>
#include <memory>
#include <mutex>
#include <set>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>

enum class Direction { UP, DOWN, NONE };

struct HallKey {
    HallKey(int f, Direction d) : floor(f), direction(d) {}

    int floor;
    Direction direction;

    bool operator<(const HallKey& other) const {
        if (floor != other.floor) return floor < other.floor;
        return static_cast<int>(direction) < static_cast<int>(other.direction);
    }
};

class HallRequest {
public:
    HallRequest(int floor, Direction direction) : floor_(floor), direction_(direction) {}

    int getFloor() const { return floor_; }
    Direction getDirection() const { return direction_; }

private:
    int floor_;
    Direction direction_;
};

class Elevator {
public:
    explicit Elevator(int id) : id_(id) {}

    void addStop(int floor) {
        std::lock_guard<std::mutex> lock(stopsMutex_);
        if (stops_.insert(floor).second) std::cout << "car " << id_ << " gets a stop at floor " << floor << "\n";
    }

    std::string stopsText() {
        std::lock_guard<std::mutex> lock(stopsMutex_);
        std::string out = "[";
        for (int s : stops_) {
            if (out.size() > 1) out += ", ";
            out += std::to_string(s);
        }
        return out + "]";
    }

    int getCurrentFloor() const { return currentFloor_; }
    bool isInService() const { return inService_; }
    void setInService(bool b) { inService_ = b; }

private:
    int id_;
    int currentFloor_ = 0;
    std::set<int> stops_;
    std::mutex stopsMutex_;
    bool inService_ = true;
};

struct SchedulingStrategy {
    virtual Elevator* pickCar(const std::vector<Elevator*>& cars, const HallRequest& request) = 0;
    virtual ~SchedulingStrategy() = default;
};

class NearestCarStrategy : public SchedulingStrategy {
public:
    Elevator* pickCar(const std::vector<Elevator*>& cars, const HallRequest& req) override {
        Elevator* best = nullptr;
        for (Elevator* car : cars) {
            int distance = std::abs(car->getCurrentFloor() - req.getFloor());
            if (best == nullptr || distance < std::abs(best->getCurrentFloor() - req.getFloor())) best = car;
        }
        return best;
    }
};

class InvalidFloorException : public std::runtime_error {
public:
    explicit InvalidFloorException(int f) : std::runtime_error("invalid floor " + std::to_string(f)) {}
};

class NoCarAvailableException : public std::runtime_error {
public:
    NoCarAvailableException() : std::runtime_error("no car available") {}
};

// driver facing, called by gates
class ElevatorController {
public:
    ElevatorController(int carCount, int floors, std::unique_ptr<SchedulingStrategy> strategy)
        : strategy_(std::move(strategy)), floors_(floors) {
        for (int i = 0; i < carCount; i++) cars_.push_back(std::make_unique<Elevator>(i));
    }

    void requestPickup(int floor, Direction dir) {
        if (!valid(floor)) throw InvalidFloorException(floor);
        HallKey key(floor, dir);
        {
            std::lock_guard<std::mutex> lock(mutex_);
            if (!pending_.insert(key).second) return;   // atomic dedup: only one wins
            Elevator* car = strategy_->pickCar(inServiceCars(), HallRequest(floor, dir));
            if (car == nullptr) { pending_.erase(key); throw NoCarAvailableException(); }
            car->addStop(floor);                        // sorted set of pending stops inside
        }
    }

    int pendingCount() {
        std::lock_guard<std::mutex> lock(mutex_);
        return static_cast<int>(pending_.size());
    }

    Elevator& getCar(int id) { return *cars_[id]; }

private:
    bool valid(int floor) const { return floor >= 0 && floor < floors_; }

    std::vector<Elevator*> inServiceCars() {
        std::vector<Elevator*> out;
        for (auto& c : cars_) if (c->isInService()) out.push_back(c.get());
        return out;
    }

    std::set<HallKey> pending_;
    std::mutex mutex_;
    std::vector<std::unique_ptr<Elevator>> cars_;
    std::unique_ptr<SchedulingStrategy> strategy_;
    int floors_;
};

int main() {
    ElevatorController ctrl(2, 15, std::make_unique<NearestCarStrategy>());
    std::vector<std::thread> riders;
    for (int i = 0; i < 4; i++) riders.emplace_back([&ctrl] { ctrl.requestPickup(5, Direction::UP); });
    for (auto& t : riders) t.join();
    std::cout << "pending hall calls: " << ctrl.pendingCount() << "\n";
    std::cout << "car 0 stops: " << ctrl.getCar(0).stopsText() << "\n";
    try {
        ctrl.requestPickup(20, Direction::DOWN);
    } catch (const std::exception& e) {
        std::cout << "rejected: " << e.what() << "\n";
    }
    ctrl.getCar(0).setInService(false);
    ctrl.getCar(1).setInService(false);
    try {
        ctrl.requestPickup(7, Direction::DOWN);
    } catch (const std::exception& e) {
        std::cout << "rejected: " << e.what() << "\n";
    }
    std::cout << "pending hall calls: " << ctrl.pendingCount() << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from enum import Enum
from typing import List, Optional, Set


class ElevatorController:
    def __init__(self, car_count: int, floors: int, strategy: SchedulingStrategy):
        self._pending: Set["HallKey"] = set()
        self._pending_lock = threading.Lock()
        self._lock = threading.Lock()
        self._cars: List[Elevator] = [Elevator(i) for i in range(car_count)]
        self._strategy = strategy
        self._floors = floors

    def request_pickup(self, floor: int, direction: "Direction") -> None:
        if not self._valid(floor):
            raise InvalidFloorException(floor)
        key = HallKey(floor, direction)
        with self._pending_lock:
            if key in self._pending:
                return                          # atomic dedup: only one wins
            self._pending.add(key)
        with self._lock:                        # assignment is serialized
            car = self._strategy.pick_car(self._in_service_cars(), HallRequest(floor, direction))
            if car is None:
                self._pending.discard(key)
                raise NoCarAvailableException()
            car.add_stop(floor)                 # a sorted set of pending stops inside

    def _valid(self, floor: int) -> bool:
        return 0 <= floor < self._floors

    def _in_service_cars(self) -> List[Elevator]:
        return [c for c in self._cars if c.is_in_service()]

    def pending_count(self) -> int:
        return len(self._pending)

    def get_car(self, car_id: int) -> Elevator:
        return self._cars[car_id]


class Direction(Enum):
    UP = "UP"
    DOWN = "DOWN"
    NONE = "NONE"


class HallKey:
    def __init__(self, floor: int, direction: Direction):
        self._floor = floor
        self._direction = direction

    def __eq__(self, other: object) -> bool:
        return isinstance(other, HallKey) and self._floor == other._floor and self._direction == other._direction

    def __hash__(self) -> int:
        return hash((self._floor, self._direction))


class HallRequest:
    def __init__(self, floor: int, direction: Direction):
        self._floor = floor
        self._direction = direction

    def get_floor(self) -> int: return self._floor
    def get_direction(self) -> Direction: return self._direction


class Elevator:
    def __init__(self, elevator_id: int):
        self._id = elevator_id
        self._current_floor = 0
        self._stops: Set[int] = set()
        self._stops_lock = threading.Lock()
        self._in_service = True

    def add_stop(self, floor: int) -> None:
        with self._stops_lock:
            if floor in self._stops:
                return
            self._stops.add(floor)
        print(f"car {self._id} gets a stop at floor {floor}")

    def get_stops(self) -> List[int]:
        with self._stops_lock:
            return sorted(self._stops)

    def get_current_floor(self) -> int: return self._current_floor
    def is_in_service(self) -> bool: return self._in_service
    def set_in_service(self, b: bool) -> None: self._in_service = b


class SchedulingStrategy:
    def pick_car(self, cars: List[Elevator], request: HallRequest) -> Optional[Elevator]:
        raise NotImplementedError


class NearestCarStrategy(SchedulingStrategy):
    def pick_car(self, cars: List[Elevator], req: HallRequest) -> Optional[Elevator]:
        best: Optional[Elevator] = None
        for car in cars:
            distance = abs(car.get_current_floor() - req.get_floor())
            if best is None or distance < abs(best.get_current_floor() - req.get_floor()):
                best = car
        return best


class InvalidFloorException(Exception):
    def __init__(self, floor: int):
        super().__init__(f"invalid floor {floor}")


class NoCarAvailableException(Exception):
    def __init__(self):
        super().__init__("no car available")


def main() -> None:
    ctrl = ElevatorController(2, 15, NearestCarStrategy())
    riders = [threading.Thread(target=ctrl.request_pickup, args=(5, Direction.UP)) for _ in range(4)]
    for t in riders:
        t.start()
    for t in riders:
        t.join()
    print(f"pending hall calls: {ctrl.pending_count()}")
    print(f"car 0 stops: [{', '.join(str(s) for s in ctrl.get_car(0).get_stops())}]")
    try:
        ctrl.request_pickup(20, Direction.DOWN)
    except Exception as e:
        print(f"rejected: {e}")
    ctrl.get_car(0).set_in_service(False)
    ctrl.get_car(1).set_in_service(False)
    try:
        ctrl.request_pickup(7, Direction.DOWN)
    except Exception as e:
        print(f"rejected: {e}")
    print(f"pending hall calls: {ctrl.pending_count()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        ElevatorController ctrl = new ElevatorController(2, 15, new NearestCarStrategy());
        List<Thread> riders = new List<Thread>();
        for (int i = 0; i < 4; i++) riders.Add(new Thread(() => ctrl.RequestPickup(5, Direction.UP)));
        foreach (Thread t in riders) t.Start();
        foreach (Thread t in riders) t.Join();
        Console.WriteLine("pending hall calls: " + ctrl.PendingCount());
        Console.WriteLine("car 0 stops: " + ctrl.GetCar(0).StopsText());
        try
        {
            ctrl.RequestPickup(20, Direction.DOWN);
        }
        catch (Exception e)
        {
            Console.WriteLine("rejected: " + e.Message);
        }
        ctrl.GetCar(0).SetInService(false);
        ctrl.GetCar(1).SetInService(false);
        try
        {
            ctrl.RequestPickup(7, Direction.DOWN);
        }
        catch (Exception e)
        {
            Console.WriteLine("rejected: " + e.Message);
        }
        Console.WriteLine("pending hall calls: " + ctrl.PendingCount());
    }
}

class ElevatorController
{
    private readonly HashSet<HallKey> pending = new HashSet<HallKey>();
    private readonly object pendingLock = new object();
    private readonly object assignLock = new object();
    private readonly List<Elevator> cars = new List<Elevator>();
    private readonly SchedulingStrategy strategy;
    private readonly int floors;

    public ElevatorController(int carCount, int floors, SchedulingStrategy strategy)
    {
        this.floors = floors;
        this.strategy = strategy;
        for (int i = 0; i < carCount; i++) cars.Add(new Elevator(i));
    }

    public void RequestPickup(int floor, Direction dir)
    {
        if (!Valid(floor)) throw new InvalidFloorException(floor);
        lock (pendingLock)
        {
            if (!pending.Add(new HallKey(floor, dir))) return;
        }
        lock (assignLock)
        {
            Elevator car = strategy.PickCar(InServiceCars(), new HallRequest(floor, dir));
            if (car == null)
            {
                lock (pendingLock)
                {
                    pending.Remove(new HallKey(floor, dir));
                }
                throw new NoCarAvailableException();
            }
            car.AddStop(floor);
        }
    }

    private bool Valid(int floor) { return floor >= 0 && floor < floors; }

    private List<Elevator> InServiceCars()
    {
        List<Elevator> result = new List<Elevator>();
        foreach (Elevator car in cars) if (car.IsInService()) result.Add(car);
        return result;
    }

    public int PendingCount()
    {
        lock (pendingLock)
        {
            return pending.Count;
        }
    }

    public Elevator GetCar(int id) { return cars[id]; }
}

enum Direction { UP, DOWN, NONE }

class HallKey
{
    private readonly int floor;
    private readonly Direction direction;

    public HallKey(int floor, Direction direction)
    {
        this.floor = floor;
        this.direction = direction;
    }

    public override bool Equals(object obj)
    {
        HallKey k = obj as HallKey;
        return k != null && floor == k.floor && direction == k.direction;
    }

    public override int GetHashCode() { return floor * 31 + (int)direction; }
}

class HallRequest
{
    private readonly int floor;
    private readonly Direction direction;

    public HallRequest(int floor, Direction direction)
    {
        this.floor = floor;
        this.direction = direction;
    }

    public int GetFloor() { return floor; }
    public Direction GetDirection() { return direction; }
}

class Elevator
{
    private readonly int id;
    private readonly int currentFloor = 0;
    private readonly SortedSet<int> stops = new SortedSet<int>();
    private volatile bool inService = true;

    public Elevator(int id) { this.id = id; }

    public void AddStop(int floor)
    {
        lock (stops)
        {
            if (stops.Add(floor)) Console.WriteLine("car " + id + " gets a stop at floor " + floor);
        }
    }

    public string StopsText()
    {
        lock (stops)
        {
            return "[" + string.Join(", ", stops) + "]";
        }
    }

    public int GetCurrentFloor() { return currentFloor; }
    public bool IsInService() { return inService; }
    public void SetInService(bool b) { inService = b; }
}

interface SchedulingStrategy
{
    Elevator PickCar(List<Elevator> cars, HallRequest request);
}

class NearestCarStrategy : SchedulingStrategy
{
    public Elevator PickCar(List<Elevator> cars, HallRequest req)
    {
        Elevator best = null;
        foreach (Elevator car in cars)
        {
            int distance = Math.Abs(car.GetCurrentFloor() - req.GetFloor());
            if (best == null || distance < Math.Abs(best.GetCurrentFloor() - req.GetFloor())) best = car;
        }
        return best;
    }
}

class InvalidFloorException : Exception
{
    public InvalidFloorException(int floor) : base("invalid floor " + floor) { }
}

class NoCarAvailableException : Exception
{
    public NoCarAvailableException() : base("no car available") { }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
	"sync"
)

type ElevatorController struct {
	pending   map[HallKey]bool
	pendingMu sync.Mutex
	mu        sync.Mutex
	cars      []*Elevator
	strategy  SchedulingStrategy
	floors    int
}

func NewElevatorController(carCount, floors int, strategy SchedulingStrategy) *ElevatorController {
	c := &ElevatorController{pending: map[HallKey]bool{}, strategy: strategy, floors: floors}
	for i := 0; i < carCount; i++ {
		c.cars = append(c.cars, NewElevator(i))
	}
	return c
}

func (c *ElevatorController) RequestPickup(floor int, dir Direction) error {
	if !c.valid(floor) {
		return InvalidFloorError{floor}
	}
	key := HallKey{floor, dir}
	c.pendingMu.Lock()
	if c.pending[key] {
		c.pendingMu.Unlock()
		return nil
	}
	c.pending[key] = true
	c.pendingMu.Unlock()

	c.mu.Lock()
	defer c.mu.Unlock()
	car := c.strategy.PickCar(c.inServiceCars(), HallRequest{floor, dir})
	if car == nil {
		c.pendingMu.Lock()
		delete(c.pending, key)
		c.pendingMu.Unlock()
		return NoCarAvailableError{}
	}
	car.AddStop(floor)
	return nil
}

func (c *ElevatorController) valid(floor int) bool { return floor >= 0 && floor < c.floors }

func (c *ElevatorController) inServiceCars() []*Elevator {
	var out []*Elevator
	for _, car := range c.cars {
		if car.IsInService() {
			out = append(out, car)
		}
	}
	return out
}

func (c *ElevatorController) PendingCount() int {
	c.pendingMu.Lock()
	defer c.pendingMu.Unlock()
	return len(c.pending)
}

func (c *ElevatorController) Car(id int) *Elevator { return c.cars[id] }

type Direction int

const (
	Up Direction = iota
	Down
	None
)

type HallKey struct {
	floor     int
	direction Direction
}

type HallRequest struct {
	floor     int
	direction Direction
}

func (r HallRequest) Floor() int           { return r.floor }
func (r HallRequest) Direction() Direction { return r.direction }

type Elevator struct {
	id           int
	currentFloor int
	mu           sync.Mutex
	stops        map[int]bool
	inService    bool
}

func NewElevator(id int) *Elevator {
	return &Elevator{id: id, stops: map[int]bool{}, inService: true}
}

func (e *Elevator) AddStop(floor int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.stops[floor] {
		return
	}
	e.stops[floor] = true
	fmt.Printf("car %d gets a stop at floor %d\n", e.id, floor)
}

func (e *Elevator) StopsText() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	keys := make([]int, 0, len(e.stops))
	for k := range e.stops {
		keys = append(keys, k)
	}
	sort.Ints(keys)
	parts := make([]string, len(keys))
	for i, k := range keys {
		parts[i] = strconv.Itoa(k)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func (e *Elevator) CurrentFloor() int { return e.currentFloor }

func (e *Elevator) IsInService() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.inService
}

func (e *Elevator) SetInService(b bool) {
	e.mu.Lock()
	defer e.mu.Unlock()
	e.inService = b
}

type SchedulingStrategy interface {
	PickCar(cars []*Elevator, request HallRequest) *Elevator
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type NearestCarStrategy struct{}

func (NearestCarStrategy) PickCar(cars []*Elevator, req HallRequest) *Elevator {
	var best *Elevator
	for _, car := range cars {
		distance := abs(car.CurrentFloor() - req.Floor())
		if best == nil || distance < abs(best.CurrentFloor()-req.Floor()) {
			best = car
		}
	}
	return best
}

type InvalidFloorError struct {
	floor int
}

func (e InvalidFloorError) Error() string { return fmt.Sprintf("invalid floor %d", e.floor) }

type NoCarAvailableError struct{}

func (NoCarAvailableError) Error() string { return "no car available" }

func main() {
	ctrl := NewElevatorController(2, 15, NearestCarStrategy{})
	var wg sync.WaitGroup
	for i := 0; i < 4; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			ctrl.RequestPickup(5, Up)
		}()
	}
	wg.Wait()
	fmt.Printf("pending hall calls: %d\n", ctrl.PendingCount())
	fmt.Printf("car 0 stops: %s\n", ctrl.Car(0).StopsText())
	if err := ctrl.RequestPickup(20, Down); err != nil {
		fmt.Printf("rejected: %v\n", err)
	}
	ctrl.Car(0).SetInService(false)
	ctrl.Car(1).SetInService(false)
	if err := ctrl.RequestPickup(7, Down); err != nil {
		fmt.Printf("rejected: %v\n", err)
	}
	fmt.Printf("pending hall calls: %d\n", ctrl.PendingCount())
}

```

The pending set add is the same atomic check and act used on parking spots and vending shelves: **exactly one of two identical presses proceeds, and the loser costs nothing.**

---

## 17. Extensibility Discussion

**Elevator systems are tuned for decades, so extension paths matter more than the first version.**

![](../images/elevator-system/1783110737590-783620748.png)

- **New scheduling policy:** least loaded, zoned floors, or up peak morning mode: one new SchedulingStrategy
- **Destination dispatch:** lobby keypads become HallRequests carrying a destination; the strategy gains better information, nothing else changes
- **VIP or freight mode:** one new state that ignores hall calls while active
- **Energy saving:** an idle parking strategy that spreads waiting cars across floors
- **Lobby displays and analytics:** observers on car events, zero core changes

**Future enhancements:** fire service mode, earthquake parking, and group control across towers all arrive as states and strategies on the same skeleton.

---

## 18. SOLID Principles Applied

**The design earns each principle through its structure.**

![](../images/elevator-system/1783110739185-517011194.png)

- **Single Responsibility:** cars move, states define per mode behaviour, the strategy assigns, the controller coordinates
- **Open Closed:** policies, modes, and displays extend as new classes; the tick loop never changes
- **Liskov Substitution:** any state drops into any car; any strategy drops into the controller
- **Interface Segregation:** one method each: step() and pickCar(); no fat interfaces
- **Dependency Inversion:** the controller depends on SchedulingStrategy, the car on ElevatorState, both injected

---

## 19. Edge Cases

**Elevator interviews are decided on these.** Have an answer ready for each.

![](../images/elevator-system/1783110740812-204318699.png)

- **Request to the current floor:** just open the doors; no movement, no state churn
- **Button spam:** the pending set makes repeats free
- **All cars busy:** calls queue in the pending set and dispatch as cars free up; nothing is lost
- **Obstructed door forever:** after K reopens, alarm and take the car out of dispatch
- **Car pulled mid trip:** unserved stops re dispatch; riders inside are delivered to the nearest safe floor first
- **Top and bottom floors:** the sweep reverses naturally because no stop can exist beyond them
- **Simultaneous UP and DOWN at one floor:** two distinct hall keys; possibly two different cars answer

---

## 20. Complexity Analysis

**Everything is cheap; the sorted stop set does the heavy lifting.**

### 20.1 Time complexity

- **requestPickup:** O(M) to score M cars, plus O(log S) to insert into a stop set of size S
- **requestFloor:** O(log S) insertion, with O(1) dedup
- **step():** O(M) per tick, one state call per car; next stop lookup is O(log S)
- **getStatus:** O(M) snapshot

### 20.2 Space complexity

- **O(M x S):** stop sets across the fleet, bounded by floors, so effectively O(M x N)
- **O(P):** pending hall keys, at most 2N
- **O(1)** extra per request; history lives only in the database journal

---

## 21. Database Design

**The persistent story of an elevator is its trip log,** which powers maintenance schedules and traffic tuning.

![](../images/elevator-system/1783110742391-849996258.png)

- **ELEVATOR:** one row per car with live floor, status, and lifetime trip count
- **TRIP:** each completed movement with from, to, and timestamps: the analytics gold
- **REQUEST_LOG:** every call with its assigned car, for wait time measurement
- **MAINTENANCE:** service windows per car, feeding availability views

### 21.1 Indexes

- **TRIP(car_id, started_at):** per car usage and wear reports
- **REQUEST_LOG(created_at):** peak traffic analysis by time of day
- **MAINTENANCE(car_id, from_ts):** current availability lookups

Writes are append only logs, so there is no transactional coupling problem here: **the live system is authoritative, the database is its history.**

---

## 22. Improvements & Follow-Up Questions

**The natural follow ups all push on the scheduler, because that is where elevator engineering actually lives.**

### 22.1 Possible optimizations

- **Cost function scheduling:** estimated arrival time instead of raw distance, weighing current stops
- **Up peak mode:** park idle cars at the lobby during morning rush
- **Zoning:** dedicate cars to floor bands in tall buildings to cut travel

### 22.2 Interview follow up discussions

- **Why LOOK over FIFO:** FIFO zigzags the car; show 3, 12, 5 served as 3, 5, 12 in one sweep
- **Where State earns its keep:** the overload and door rules live in exactly one state each
- **Starvation:** can a far floor wait forever? The sweep guarantees every stop is passed each cycle

### 22.3 Distributed considerations

- **Group control:** multiple controllers coordinating banks of cars share the same strategy interface
- **Telemetry:** trips stream to a central service for predictive maintenance
- **Autonomy:** a car must serve its cab calls even if the controller link drops

---

## 23. Complete Code Implementation

**The full Java implementation in dependency order:** enums and requests, the door, the states, the car, the strategy, and the controller with a runnable demo.

### 23.1 Enums, requests, and the door

**java**

```java
public class Main {
    public static void main(String[] args) {
        HallRequest hall = new HallRequest(5, Direction.UP);
        CabRequest cab = new CabRequest(12);
        System.out.println("hall call at floor " + hall.getFloor() + " going " + hall.getDirection());
        System.out.println("cab call to floor " + cab.getFloor());
        Door door = new Door();
        door.open();
        door.setObstructed(true);
        System.out.println("closed: " + door.close());
        door.setObstructed(false);
        System.out.println("closed: " + door.close());
    }
}

enum Direction { UP, DOWN, NONE }

abstract class Request {
    protected final int floor;
    protected Request(int floor) { this.floor = floor; }
    public int getFloor() { return floor; }
}
class HallRequest extends Request {
    private final Direction direction;
    public HallRequest(int floor, Direction direction) { super(floor); this.direction = direction; }
    public Direction getDirection() { return direction; }
}
class CabRequest extends Request {
    public CabRequest(int floor) { super(floor); }
}

class Door {
    private boolean obstructed;
    public void open() { System.out.println("doors open"); }
    public boolean close() {                 // false when blocked: caller must reopen
        if (obstructed) return false;
        System.out.println("doors close");
        return true;
    }
    public void setObstructed(boolean b) { obstructed = b; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

enum class Direction { UP, DOWN, NONE };

std::string toString(Direction d) {
    if (d == Direction::UP) return "UP";
    if (d == Direction::DOWN) return "DOWN";
    return "NONE";
}

class Request {
public:
    explicit Request(int floor) : floor_(floor) {}
    virtual ~Request() = default;
    int getFloor() const { return floor_; }

protected:
    int floor_;
};
class HallRequest : public Request {
public:
    HallRequest(int floor, Direction direction) : Request(floor), direction_(direction) {}
    Direction getDirection() const { return direction_; }

private:
    Direction direction_;
};
class CabRequest : public Request {
public:
    explicit CabRequest(int floor) : Request(floor) {}
};

class Door {
public:
    void open() { std::cout << "doors open\n"; }
    bool close() {                          // false when blocked: caller must reopen
        if (obstructed_) return false;
        std::cout << "doors close\n";
        return true;
    }
    void setObstructed(bool b) { obstructed_ = b; }

private:
    bool obstructed_ = false;
};

int main() {
    HallRequest hall(5, Direction::UP);
    CabRequest cab(12);
    std::cout << "hall call at floor " << hall.getFloor() << " going " << toString(hall.getDirection()) << "\n";
    std::cout << "cab call to floor " << cab.getFloor() << "\n";
    Door door;
    door.open();
    door.setObstructed(true);
    bool closed = door.close();
    std::cout << "closed: " << (closed ? "true" : "false") << "\n";
    door.setObstructed(false);
    closed = door.close();
    std::cout << "closed: " << (closed ? "true" : "false") << "\n";
    return 0;
}

```

**python**

```python
from abc import ABC


class Direction:
    UP = "UP"
    DOWN = "DOWN"
    NONE = "NONE"


class Request(ABC):
    def __init__(self, floor: int):
        self._floor = floor

    def get_floor(self) -> int: return self._floor


class HallRequest(Request):
    def __init__(self, floor: int, direction: str):
        super().__init__(floor)
        self._direction = direction

    def get_direction(self) -> str: return self._direction


class CabRequest(Request):
    def __init__(self, floor: int): super().__init__(floor)


class Door:
    def __init__(self):
        self._obstructed = False

    def open(self) -> None: print("doors open")

    def close(self) -> bool:                 # False when blocked: caller must reopen
        if self._obstructed:
            return False
        print("doors close")
        return True

    def set_obstructed(self, b: bool) -> None: self._obstructed = b


def main() -> None:
    hall = HallRequest(5, Direction.UP)
    cab = CabRequest(12)
    print(f"hall call at floor {hall.get_floor()} going {hall.get_direction()}")
    print(f"cab call to floor {cab.get_floor()}")
    door = Door()
    door.open()
    door.set_obstructed(True)
    print(f"closed: {str(door.close()).lower()}")
    door.set_obstructed(False)
    print(f"closed: {str(door.close()).lower()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        HallRequest hall = new HallRequest(5, Direction.UP);
        CabRequest cab = new CabRequest(12);
        Console.WriteLine("hall call at floor " + hall.GetFloor() + " going " + hall.GetDirection());
        Console.WriteLine("cab call to floor " + cab.GetFloor());
        Door door = new Door();
        door.Open();
        door.SetObstructed(true);
        bool closed = door.Close();
        Console.WriteLine("closed: " + (closed ? "true" : "false"));
        door.SetObstructed(false);
        closed = door.Close();
        Console.WriteLine("closed: " + (closed ? "true" : "false"));
    }
}

enum Direction { UP, DOWN, NONE }

abstract class Request
{
    protected readonly int floor;

    protected Request(int floor) { this.floor = floor; }

    public int GetFloor() { return floor; }
}

class HallRequest : Request
{
    private readonly Direction direction;

    public HallRequest(int floor, Direction direction) : base(floor) { this.direction = direction; }

    public Direction GetDirection() { return direction; }
}

class CabRequest : Request
{
    public CabRequest(int floor) : base(floor) { }
}

class Door
{
    private bool obstructed;

    public void Open() { Console.WriteLine("doors open"); }

    public bool Close()
    {
        if (obstructed) return false;
        Console.WriteLine("doors close");
        return true;
    }

    public void SetObstructed(bool b) { obstructed = b; }
}

```

**go**

```go
package main

import "fmt"

type Direction int

const (
	Up Direction = iota
	Down
	None
)

func (d Direction) String() string {
	switch d {
	case Up:
		return "UP"
	case Down:
		return "DOWN"
	}
	return "NONE"
}

type Request struct {
	floor int
}

func (r Request) Floor() int { return r.floor }

type HallRequest struct {
	Request
	direction Direction
}

func NewHallRequest(floor int, direction Direction) HallRequest {
	return HallRequest{Request{floor}, direction}
}

func (r HallRequest) Direction() Direction { return r.direction }

type CabRequest struct {
	Request
}

func NewCabRequest(floor int) CabRequest {
	return CabRequest{Request{floor}}
}

type Door struct {
	obstructed bool
}

func (d *Door) Open() { fmt.Println("doors open") }

func (d *Door) Close() bool {
	if d.obstructed {
		return false
	}
	fmt.Println("doors close")
	return true
}

func (d *Door) SetObstructed(b bool) { d.obstructed = b }

func main() {
	hall := NewHallRequest(5, Up)
	cab := NewCabRequest(12)
	fmt.Printf("hall call at floor %d going %s\n", hall.Floor(), hall.Direction())
	fmt.Printf("cab call to floor %d\n", cab.Floor())
	door := &Door{}
	door.Open()
	door.SetObstructed(true)
	fmt.Printf("closed: %t\n", door.Close())
	door.SetObstructed(false)
	fmt.Printf("closed: %t\n", door.Close())
}

```

### 23.2 The states

**java**

```java
import java.util.NavigableSet;
import java.util.concurrent.ConcurrentSkipListSet;

public class Main {
    public static void main(String[] args) {
        Elevator car = new Elevator(0);
        car.addStop(2);
        for (int t = 1; t <= 8; t++) {
            if (t == 5) {
                car.getDoor().setObstructed(true);
                System.out.println("a rider blocks the door");
            }
            if (t == 6) {
                car.getDoor().setObstructed(false);
                System.out.println("the door is clear");
            }
            car.step();
            System.out.println("tick " + t + ": floor " + car.getCurrentFloor() + ", " + car.getDirection());
        }
    }
}

interface ElevatorState {
    void step(Elevator car);
}

class IdleState implements ElevatorState {
    public void step(Elevator car) {
        Integer next = car.nextStopAnyDirection();
        if (next == null) return;                          // rest
        car.setDirection(next > car.getCurrentFloor() ? Direction.UP : Direction.DOWN);
        car.setState(new MovingState());
    }
}

class MovingState implements ElevatorState {
    public void step(Elevator car) {
        car.moveOneFloor();                                // one floor per tick
        if (car.isStop(car.getCurrentFloor())) {
            car.clearStop(car.getCurrentFloor());
            car.getDoor().open();
            car.setState(new DoorOpenState());
        }
    }
}

class DoorOpenState implements ElevatorState {
    private int dwell = 2;                                 // ticks the doors stay open
    public void step(Elevator car) {
        if (car.isOverloaded()) return;                    // safety outranks the timer
        if (--dwell > 0) return;
        if (!car.getDoor().close()) { dwell = 2; return; } // obstructed: reopen and re-dwell
        car.setState(car.hasStops() ? new MovingState() : new IdleState());
        if (!car.hasStops()) car.setDirection(Direction.NONE);
    }
}

enum Direction { UP, DOWN, NONE }

class Door {
    private boolean obstructed;
    public void open() { System.out.println("doors open"); }
    public boolean close() {
        if (obstructed) return false;
        System.out.println("doors close");
        return true;
    }
    public void setObstructed(boolean b) { obstructed = b; }
}

class Elevator {
    private final int id;
    private int currentFloor = 0;
    private Direction direction = Direction.NONE;
    private final NavigableSet<Integer> stops = new ConcurrentSkipListSet<>();
    private ElevatorState state = new IdleState();
    private final Door door = new Door();
    private volatile boolean overloaded;
    private volatile boolean inService = true;

    public Elevator(int id) { this.id = id; }

    public void addStop(int floor) { if (floor != currentFloor) stops.add(floor); }
    public void step() { if (inService) state.step(this); }

    public Integer nextStopAnyDirection() {
        return direction == Direction.DOWN
            ? (stops.floor(currentFloor) != null ? stops.floor(currentFloor) : stops.ceiling(currentFloor))
            : (stops.ceiling(currentFloor) != null ? stops.ceiling(currentFloor) : stops.floor(currentFloor));
    }
    public void moveOneFloor() {
        Integer next = nextStopAnyDirection();
        if (next == null) return;
        direction = next > currentFloor ? Direction.UP : Direction.DOWN;
        currentFloor += direction == Direction.UP ? 1 : -1;
    }
    public boolean isStop(int f) { return stops.contains(f); }
    public void clearStop(int f) { stops.remove(f); }
    public boolean hasStops() { return !stops.isEmpty(); }

    public int getCurrentFloor() { return currentFloor; }
    public Direction getDirection() { return direction; }
    public void setDirection(Direction d) { direction = d; }
    public void setState(ElevatorState s) { state = s; }
    public Door getDoor() { return door; }
    public boolean isOverloaded() { return overloaded; }
    public boolean isInService() { return inService; }
    public void setInService(boolean b) { inService = b; }
    public int getId() { return id; }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <optional>
#include <set>
#include <string>

class Elevator;    // full definition shown in a later block

struct ElevatorState {
    virtual void step(Elevator& car) = 0;
    virtual ~ElevatorState() = default;
};

class IdleState : public ElevatorState { public: void step(Elevator& car) override; };

class MovingState : public ElevatorState { public: void step(Elevator& car) override; };

class DoorOpenState : public ElevatorState {
public:
    void step(Elevator& car) override;

private:
    int dwell_ = 2;                          // ticks the doors stay open
};

enum class Direction { UP, DOWN, NONE };

std::string toString(Direction d) {
    if (d == Direction::UP) return "UP";
    if (d == Direction::DOWN) return "DOWN";
    return "NONE";
}

class Door {
public:
    void open() { std::cout << "doors open\n"; }
    bool close() {
        if (obstructed_) return false;
        std::cout << "doors close\n";
        return true;
    }
    void setObstructed(bool b) { obstructed_ = b; }

private:
    bool obstructed_ = false;
};

class Elevator {
public:
    explicit Elevator(int id) : id_(id) {}

    void addStop(int floor) { if (floor != currentFloor_) stops_.insert(floor); }
    void step() { if (inService_) state_->step(*this); }

    std::optional<int> nextStopAnyDirection() {
        if (stops_.empty()) return std::nullopt;
        if (direction_ == Direction::DOWN) {
            auto it = stops_.upper_bound(currentFloor_);
            if (it != stops_.begin()) return *std::prev(it);
            return *stops_.begin();
        }
        auto it = stops_.lower_bound(currentFloor_);
        if (it != stops_.end()) return *it;
        return *stops_.rbegin();
    }
    void moveOneFloor() {
        auto next = nextStopAnyDirection();
        if (!next) return;
        direction_ = *next > currentFloor_ ? Direction::UP : Direction::DOWN;
        currentFloor_ += direction_ == Direction::UP ? 1 : -1;
    }
    bool isStop(int f) const { return stops_.count(f) > 0; }
    void clearStop(int f) { stops_.erase(f); }
    bool hasStops() const { return !stops_.empty(); }

    int getCurrentFloor() const { return currentFloor_; }
    Direction getDirection() const { return direction_; }
    void setDirection(Direction d) { direction_ = d; }
    void setState(std::shared_ptr<ElevatorState> s) { state_ = std::move(s); }
    Door& getDoor() { return door_; }
    bool isOverloaded() const { return overloaded_; }
    bool isInService() const { return inService_; }
    void setInService(bool b) { inService_ = b; }
    int getId() const { return id_; }

private:
    int id_;
    int currentFloor_ = 0;
    Direction direction_ = Direction::NONE;
    std::set<int> stops_;
    std::shared_ptr<ElevatorState> state_ = std::make_shared<IdleState>();
    Door door_;
    bool overloaded_ = false;
    bool inService_ = true;
};

void IdleState::step(Elevator& car) {
    auto next = car.nextStopAnyDirection();
    if (!next) return;
    car.setDirection(*next > car.getCurrentFloor() ? Direction::UP : Direction::DOWN);
    car.setState(std::make_shared<MovingState>());
}
void MovingState::step(Elevator& car) {
    car.moveOneFloor();
    if (car.isStop(car.getCurrentFloor())) {
        car.clearStop(car.getCurrentFloor());
        car.getDoor().open();
        car.setState(std::make_shared<DoorOpenState>());
    }
}
void DoorOpenState::step(Elevator& car) {
    if (car.isOverloaded()) return;
    if (--dwell_ > 0) return;
    if (!car.getDoor().close()) { dwell_ = 2; return; }
    car.setState(car.hasStops() ? std::static_pointer_cast<ElevatorState>(std::make_shared<MovingState>())
                                 : std::static_pointer_cast<ElevatorState>(std::make_shared<IdleState>()));
    if (!car.hasStops()) car.setDirection(Direction::NONE);
}

int main() {
    Elevator car(0);
    car.addStop(2);
    for (int t = 1; t <= 8; t++) {
        if (t == 5) {
            car.getDoor().setObstructed(true);
            std::cout << "a rider blocks the door\n";
        }
        if (t == 6) {
            car.getDoor().setObstructed(false);
            std::cout << "the door is clear\n";
        }
        car.step();
        std::cout << "tick " << t << ": floor " << car.getCurrentFloor() << ", " << toString(car.getDirection()) << "\n";
    }
    return 0;
}

```

**python**

```python
from __future__ import annotations

from abc import ABC, abstractmethod
from typing import Optional


class ElevatorState(ABC):
    @abstractmethod
    def step(self, car: "Elevator") -> None: ...


class IdleState(ElevatorState):
    def step(self, car: "Elevator") -> None:
        nxt = car.next_stop_any_direction()
        if nxt is None:
            return                          # rest
        car.set_direction(Direction.UP if nxt > car.get_current_floor() else Direction.DOWN)
        car.set_state(MovingState())


class MovingState(ElevatorState):
    def step(self, car: "Elevator") -> None:
        car.move_one_floor()                # one floor per tick
        if car.is_stop(car.get_current_floor()):
            car.clear_stop(car.get_current_floor())
            car.get_door().open()
            car.set_state(DoorOpenState())


class DoorOpenState(ElevatorState):
    def __init__(self):
        self._dwell = 2                      # ticks the doors stay open

    def step(self, car: "Elevator") -> None:
        if car.is_overloaded():
            return                           # safety outranks the timer
        self._dwell -= 1
        if self._dwell > 0:
            return
        if not car.get_door().close():       # obstructed: reopen and re-dwell
            self._dwell = 2
            return
        car.set_state(MovingState() if car.has_stops() else IdleState())
        if not car.has_stops():
            car.set_direction(Direction.NONE)


class Direction:
    UP = "UP"
    DOWN = "DOWN"
    NONE = "NONE"


class Door:
    def __init__(self):
        self._obstructed = False

    def open(self) -> None: print("doors open")

    def close(self) -> bool:
        if self._obstructed:
            return False
        print("doors close")
        return True

    def set_obstructed(self, b: bool) -> None: self._obstructed = b


class Elevator:
    def __init__(self, elevator_id: int):
        self._id = elevator_id
        self._current_floor = 0
        self._direction = Direction.NONE
        self._stops: set = set()
        self._state: ElevatorState = IdleState()
        self._door = Door()
        self._overloaded = False
        self._in_service = True

    def add_stop(self, floor: int) -> None:
        if floor != self._current_floor:
            self._stops.add(floor)

    def step(self) -> None:
        if self._in_service:
            self._state.step(self)

    def next_stop_any_direction(self) -> Optional[int]:
        if not self._stops:
            return None
        if self._direction == Direction.DOWN:
            below = [s for s in self._stops if s <= self._current_floor]
            return max(below) if below else min(self._stops)
        above = [s for s in self._stops if s >= self._current_floor]
        return min(above) if above else max(self._stops)

    def move_one_floor(self) -> None:
        nxt = self.next_stop_any_direction()
        if nxt is None:
            return
        self._direction = Direction.UP if nxt > self._current_floor else Direction.DOWN
        self._current_floor += 1 if self._direction == Direction.UP else -1

    def is_stop(self, f: int) -> bool: return f in self._stops
    def clear_stop(self, f: int) -> None: self._stops.discard(f)
    def has_stops(self) -> bool: return len(self._stops) > 0

    def get_current_floor(self) -> int: return self._current_floor
    def get_direction(self) -> str: return self._direction
    def set_direction(self, d: str) -> None: self._direction = d
    def set_state(self, s: ElevatorState) -> None: self._state = s
    def get_door(self) -> Door: return self._door
    def is_overloaded(self) -> bool: return self._overloaded
    def is_in_service(self) -> bool: return self._in_service
    def set_in_service(self, b: bool) -> None: self._in_service = b
    def get_id(self) -> int: return self._id


def main() -> None:
    car = Elevator(0)
    car.add_stop(2)
    for t in range(1, 9):
        if t == 5:
            car.get_door().set_obstructed(True)
            print("a rider blocks the door")
        if t == 6:
            car.get_door().set_obstructed(False)
            print("the door is clear")
        car.step()
        print(f"tick {t}: floor {car.get_current_floor()}, {car.get_direction()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        Elevator car = new Elevator(0);
        car.AddStop(2);
        for (int t = 1; t <= 8; t++)
        {
            if (t == 5)
            {
                car.GetDoor().SetObstructed(true);
                Console.WriteLine("a rider blocks the door");
            }
            if (t == 6)
            {
                car.GetDoor().SetObstructed(false);
                Console.WriteLine("the door is clear");
            }
            car.Step();
            Console.WriteLine("tick " + t + ": floor " + car.GetCurrentFloor() + ", " + car.GetDirection());
        }
    }
}

interface ElevatorState
{
    void Step(Elevator car);
}

class IdleState : ElevatorState
{
    public void Step(Elevator car)
    {
        Nullable<int> next = car.NextStopAnyDirection();
        if (next == null) return;
        car.SetDirection(next.Value > car.GetCurrentFloor() ? Direction.UP : Direction.DOWN);
        car.SetState(new MovingState());
    }
}

class MovingState : ElevatorState
{
    public void Step(Elevator car)
    {
        car.MoveOneFloor();
        if (car.IsStop(car.GetCurrentFloor()))
        {
            car.ClearStop(car.GetCurrentFloor());
            car.GetDoor().Open();
            car.SetState(new DoorOpenState());
        }
    }
}

class DoorOpenState : ElevatorState
{
    private int dwell = 2;

    public void Step(Elevator car)
    {
        if (car.IsOverloaded()) return;
        if (--dwell > 0) return;
        if (!car.GetDoor().Close())
        {
            dwell = 2;
            return;
        }
        if (car.HasStops()) car.SetState(new MovingState());
        else car.SetState(new IdleState());
        if (!car.HasStops()) car.SetDirection(Direction.NONE);
    }
}

enum Direction { UP, DOWN, NONE }

class Door
{
    private bool obstructed;

    public void Open() { Console.WriteLine("doors open"); }

    public bool Close()
    {
        if (obstructed) return false;
        Console.WriteLine("doors close");
        return true;
    }

    public void SetObstructed(bool b) { obstructed = b; }
}

class Elevator
{
    private readonly int id;
    private int currentFloor = 0;
    private Direction direction = Direction.NONE;
    private readonly SortedSet<int> stops = new SortedSet<int>();
    private ElevatorState state = new IdleState();
    private readonly Door door = new Door();
    private volatile bool overloaded;
    private volatile bool inService = true;

    public Elevator(int id) { this.id = id; }

    public void AddStop(int floor)
    {
        lock (stops)
        {
            if (floor != currentFloor) stops.Add(floor);
        }
    }

    public void Step()
    {
        if (inService) state.Step(this);
    }

    public Nullable<int> NextStopAnyDirection()
    {
        lock (stops)
        {
            Nullable<int> below = null;
            Nullable<int> above = null;
            foreach (int s in stops)
            {
                if (s <= currentFloor) below = s;
                if (s >= currentFloor && above == null) above = s;
            }
            if (direction == Direction.DOWN) return below != null ? below : above;
            return above != null ? above : below;
        }
    }

    public void MoveOneFloor()
    {
        Nullable<int> next = NextStopAnyDirection();
        if (next == null) return;
        direction = next.Value > currentFloor ? Direction.UP : Direction.DOWN;
        currentFloor += direction == Direction.UP ? 1 : -1;
    }

    public bool IsStop(int f)
    {
        lock (stops)
        {
            return stops.Contains(f);
        }
    }

    public void ClearStop(int f)
    {
        lock (stops)
        {
            stops.Remove(f);
        }
    }

    public bool HasStops()
    {
        lock (stops)
        {
            return stops.Count > 0;
        }
    }

    public int GetCurrentFloor() { return currentFloor; }
    public Direction GetDirection() { return direction; }
    public void SetDirection(Direction d) { direction = d; }
    public void SetState(ElevatorState s) { state = s; }
    public Door GetDoor() { return door; }
    public bool IsOverloaded() { return overloaded; }
    public bool IsInService() { return inService; }
    public void SetInService(bool b) { inService = b; }
    public int GetId() { return id; }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type ElevatorState interface {
	Step(car *Elevator)
}

type IdleState struct{}

func (IdleState) Step(car *Elevator) {
	next, ok := car.NextStopAnyDirection()
	if !ok {
		return
	}
	if next > car.CurrentFloor() {
		car.SetDirection(Up)
	} else {
		car.SetDirection(Down)
	}
	car.SetState(MovingState{})
}

type MovingState struct{}

func (MovingState) Step(car *Elevator) {
	car.MoveOneFloor()
	if car.IsStop(car.CurrentFloor()) {
		car.ClearStop(car.CurrentFloor())
		car.Door().Open()
		car.SetState(&DoorOpenState{dwell: 2})
	}
}

type DoorOpenState struct {
	dwell int
}

func (s *DoorOpenState) Step(car *Elevator) {
	if car.IsOverloaded() {
		return
	}
	s.dwell--
	if s.dwell > 0 {
		return
	}
	if !car.Door().Close() {
		s.dwell = 2
		return
	}
	if car.HasStops() {
		car.SetState(MovingState{})
	} else {
		car.SetState(IdleState{})
		car.SetDirection(None)
	}
}

type Direction int

const (
	Up Direction = iota
	Down
	None
)

func (d Direction) String() string {
	switch d {
	case Up:
		return "UP"
	case Down:
		return "DOWN"
	}
	return "NONE"
}

type Door struct {
	obstructed bool
}

func (d *Door) Open() { fmt.Println("doors open") }

func (d *Door) Close() bool {
	if d.obstructed {
		return false
	}
	fmt.Println("doors close")
	return true
}

func (d *Door) SetObstructed(b bool) { d.obstructed = b }

type Elevator struct {
	id           int
	currentFloor int
	direction    Direction
	mu           sync.Mutex
	stops        map[int]bool
	state        ElevatorState
	door         Door
	overloaded   bool
	inService    bool
}

func NewElevator(id int) *Elevator {
	return &Elevator{id: id, direction: None, stops: map[int]bool{}, state: IdleState{}, inService: true}
}

func (e *Elevator) AddStop(floor int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if floor != e.currentFloor {
		e.stops[floor] = true
	}
}

func (e *Elevator) Step() {
	if e.inService {
		e.state.Step(e)
	}
}

func (e *Elevator) NextStopAnyDirection() (int, bool) {
	e.mu.Lock()
	defer e.mu.Unlock()
	below, above := 0, 0
	hasBelow, hasAbove := false, false
	for s := range e.stops {
		if s <= e.currentFloor && (!hasBelow || s > below) {
			below, hasBelow = s, true
		}
		if s >= e.currentFloor && (!hasAbove || s < above) {
			above, hasAbove = s, true
		}
	}
	if e.direction == Down {
		if hasBelow {
			return below, true
		}
		return above, hasAbove
	}
	if hasAbove {
		return above, true
	}
	return below, hasBelow
}

func (e *Elevator) MoveOneFloor() {
	next, ok := e.NextStopAnyDirection()
	if !ok {
		return
	}
	if next > e.currentFloor {
		e.direction = Up
		e.currentFloor++
	} else {
		e.direction = Down
		e.currentFloor--
	}
}

func (e *Elevator) IsStop(f int) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.stops[f]
}

func (e *Elevator) ClearStop(f int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	delete(e.stops, f)
}

func (e *Elevator) HasStops() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return len(e.stops) > 0
}

func (e *Elevator) CurrentFloor() int        { return e.currentFloor }
func (e *Elevator) Direction() Direction     { return e.direction }
func (e *Elevator) SetDirection(d Direction) { e.direction = d }
func (e *Elevator) SetState(s ElevatorState) { e.state = s }
func (e *Elevator) Door() *Door              { return &e.door }
func (e *Elevator) IsOverloaded() bool       { return e.overloaded }
func (e *Elevator) IsInService() bool        { return e.inService }
func (e *Elevator) SetInService(b bool)      { e.inService = b }
func (e *Elevator) ID() int                  { return e.id }

func main() {
	car := NewElevator(0)
	car.AddStop(2)
	for t := 1; t <= 8; t++ {
		if t == 5 {
			car.Door().SetObstructed(true)
			fmt.Println("a rider blocks the door")
		}
		if t == 6 {
			car.Door().SetObstructed(false)
			fmt.Println("the door is clear")
		}
		car.Step()
		fmt.Printf("tick %d: floor %d, %s\n", t, car.CurrentFloor(), car.Direction())
	}
}

```

### 23.3 The Elevator car

**java**

```java
import java.util.NavigableSet;
import java.util.concurrent.ConcurrentSkipListSet;

public class Main {
    public static void main(String[] args) {
        Elevator car = new Elevator(0);
        car.addStop(4);
        car.addStop(2);
        System.out.println("next stop: " + car.nextStopAnyDirection());
        for (int t = 0; t < 10; t++) car.step();
        System.out.println("car " + car.getId() + " at floor " + car.getCurrentFloor() + ", stops left: " + car.hasStops());
        car.setInService(false);
        car.addStop(1);
        for (int t = 0; t < 3; t++) car.step();
        System.out.println("in service: " + car.isInService() + ", still at floor " + car.getCurrentFloor());
    }
}

class Elevator {
    private final int id;
    private int currentFloor = 0;
    private Direction direction = Direction.NONE;
    private final NavigableSet<Integer> stops = new ConcurrentSkipListSet<>();
    private ElevatorState state = new IdleState();
    private final Door door = new Door();
    private volatile boolean overloaded;
    private volatile boolean inService = true;

    public Elevator(int id) { this.id = id; }

    public void addStop(int floor) { if (floor != currentFloor) stops.add(floor); }
    public void step() { if (inService) state.step(this); }

    // LOOK: next stop in the current direction, else any
    public Integer nextStopAnyDirection() {
        return direction == Direction.DOWN
            ? (stops.floor(currentFloor) != null ? stops.floor(currentFloor) : stops.ceiling(currentFloor))
            : (stops.ceiling(currentFloor) != null ? stops.ceiling(currentFloor) : stops.floor(currentFloor));
    }
    public void moveOneFloor() {
        Integer next = nextStopAnyDirection();
        if (next == null) return;
        direction = next > currentFloor ? Direction.UP : Direction.DOWN;
        currentFloor += direction == Direction.UP ? 1 : -1;
    }
    public boolean isStop(int f) { return stops.contains(f); }
    public void clearStop(int f) { stops.remove(f); }
    public boolean hasStops() { return !stops.isEmpty(); }

    // plumbing for states and the controller
    public int getCurrentFloor() { return currentFloor; }
    public Direction getDirection() { return direction; }
    public void setDirection(Direction d) { direction = d; }
    public void setState(ElevatorState s) { state = s; }
    public Door getDoor() { return door; }
    public boolean isOverloaded() { return overloaded; }
    public boolean isInService() { return inService; }
    public void setInService(boolean b) { inService = b; }
    public int getId() { return id; }
}

enum Direction { UP, DOWN, NONE }

class Door {
    private boolean obstructed;
    public void open() { System.out.println("doors open"); }
    public boolean close() {
        if (obstructed) return false;
        System.out.println("doors close");
        return true;
    }
    public void setObstructed(boolean b) { obstructed = b; }
}

interface ElevatorState {
    void step(Elevator car);
}

class IdleState implements ElevatorState {
    public void step(Elevator car) {
        Integer next = car.nextStopAnyDirection();
        if (next == null) return;
        car.setDirection(next > car.getCurrentFloor() ? Direction.UP : Direction.DOWN);
        car.setState(new MovingState());
    }
}

class MovingState implements ElevatorState {
    public void step(Elevator car) {
        car.moveOneFloor();
        if (car.isStop(car.getCurrentFloor())) {
            car.clearStop(car.getCurrentFloor());
            car.getDoor().open();
            car.setState(new DoorOpenState());
        }
    }
}

class DoorOpenState implements ElevatorState {
    private int dwell = 2;
    public void step(Elevator car) {
        if (car.isOverloaded()) return;
        if (--dwell > 0) return;
        if (!car.getDoor().close()) { dwell = 2; return; }
        car.setState(car.hasStops() ? new MovingState() : new IdleState());
        if (!car.hasStops()) car.setDirection(Direction.NONE);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <optional>
#include <set>
#include <string>

enum class Direction { UP, DOWN, NONE };

std::string toString(Direction d) {
    if (d == Direction::UP) return "UP";
    if (d == Direction::DOWN) return "DOWN";
    return "NONE";
}

class Door {
public:
    void open() { std::cout << "doors open\n"; }
    bool close() {
        if (obstructed_) return false;
        std::cout << "doors close\n";
        return true;
    }
    void setObstructed(bool b) { obstructed_ = b; }

private:
    bool obstructed_ = false;
};

class Elevator;

struct ElevatorState {
    virtual void step(Elevator& car) = 0;
    virtual ~ElevatorState() = default;
};

class IdleState : public ElevatorState { public: void step(Elevator& car) override; };

class MovingState : public ElevatorState { public: void step(Elevator& car) override; };

class DoorOpenState : public ElevatorState {
public:
    void step(Elevator& car) override;

private:
    int dwell_ = 2;
};

class Elevator {
public:
    explicit Elevator(int id) : id_(id) {}

    void addStop(int floor) { if (floor != currentFloor_) stops_.insert(floor); }
    void step() { if (inService_) state_->step(*this); }

    // LOOK: next stop in the current direction, else any
    std::optional<int> nextStopAnyDirection() {
        if (stops_.empty()) return std::nullopt;
        if (direction_ == Direction::DOWN) {
            auto it = stops_.upper_bound(currentFloor_);
            if (it != stops_.begin()) return *std::prev(it);
            return *stops_.begin();
        }
        auto it = stops_.lower_bound(currentFloor_);
        if (it != stops_.end()) return *it;
        return *stops_.rbegin();
    }
    void moveOneFloor() {
        auto next = nextStopAnyDirection();
        if (!next) return;
        direction_ = *next > currentFloor_ ? Direction::UP : Direction::DOWN;
        currentFloor_ += direction_ == Direction::UP ? 1 : -1;
    }
    bool isStop(int f) const { return stops_.count(f) > 0; }
    void clearStop(int f) { stops_.erase(f); }
    bool hasStops() const { return !stops_.empty(); }

    // plumbing for states and the controller
    int getCurrentFloor() const { return currentFloor_; }
    Direction getDirection() const { return direction_; }
    void setDirection(Direction d) { direction_ = d; }
    void setState(std::shared_ptr<ElevatorState> s) { state_ = std::move(s); }
    Door& getDoor() { return door_; }
    bool isOverloaded() const { return overloaded_; }
    bool isInService() const { return inService_; }
    void setInService(bool b) { inService_ = b; }
    int getId() const { return id_; }

private:
    int id_;
    int currentFloor_ = 0;
    Direction direction_ = Direction::NONE;
    std::set<int> stops_;
    std::shared_ptr<ElevatorState> state_ = std::make_shared<IdleState>();
    Door door_;
    bool overloaded_ = false;
    bool inService_ = true;
};

void IdleState::step(Elevator& car) {
    auto next = car.nextStopAnyDirection();
    if (!next) return;                                     // rest
    car.setDirection(*next > car.getCurrentFloor() ? Direction::UP : Direction::DOWN);
    car.setState(std::make_shared<MovingState>());
}
void MovingState::step(Elevator& car) {
    car.moveOneFloor();                                    // one floor per tick
    if (car.isStop(car.getCurrentFloor())) {
        car.clearStop(car.getCurrentFloor());
        car.getDoor().open();
        car.setState(std::make_shared<DoorOpenState>());
    }
}
void DoorOpenState::step(Elevator& car) {
    if (car.isOverloaded()) return;                        // safety outranks the timer
    if (--dwell_ > 0) return;
    if (!car.getDoor().close()) { dwell_ = 2; return; }     // obstructed: reopen and re-dwell
    car.setState(car.hasStops() ? std::static_pointer_cast<ElevatorState>(std::make_shared<MovingState>())
                                 : std::static_pointer_cast<ElevatorState>(std::make_shared<IdleState>()));
    if (!car.hasStops()) car.setDirection(Direction::NONE);
}

int main() {
    Elevator car(0);
    car.addStop(4);
    car.addStop(2);
    std::cout << "next stop: " << *car.nextStopAnyDirection() << "\n";
    for (int t = 0; t < 10; t++) car.step();
    std::cout << "car " << car.getId() << " at floor " << car.getCurrentFloor() << ", stops left: "
              << (car.hasStops() ? "true" : "false") << "\n";
    car.setInService(false);
    car.addStop(1);
    for (int t = 0; t < 3; t++) car.step();
    std::cout << "in service: " << (car.isInService() ? "true" : "false") << ", still at floor "
              << car.getCurrentFloor() << "\n";
    return 0;
}

```

**python**

```python
from __future__ import annotations

import threading
from abc import ABC, abstractmethod
from typing import Optional


class Elevator:
    def __init__(self, elevator_id: int):
        self._id = elevator_id
        self._current_floor = 0
        self._direction = Direction.NONE
        self._stops: set = set()
        self._state: ElevatorState = IdleState()
        self._door = Door()
        self._overloaded = False
        self._in_service = True

    def add_stop(self, floor: int) -> None:
        if floor != self._current_floor:
            self._stops.add(floor)

    def step(self) -> None:
        if self._in_service:
            self._state.step(self)

    # LOOK: next stop in the current direction, else any
    def next_stop_any_direction(self) -> Optional[int]:
        if not self._stops:
            return None
        if self._direction == Direction.DOWN:
            below = [s for s in self._stops if s <= self._current_floor]
            return max(below) if below else min(self._stops)
        above = [s for s in self._stops if s >= self._current_floor]
        return min(above) if above else max(self._stops)

    def move_one_floor(self) -> None:
        nxt = self.next_stop_any_direction()
        if nxt is None:
            return
        self._direction = Direction.UP if nxt > self._current_floor else Direction.DOWN
        self._current_floor += 1 if self._direction == Direction.UP else -1

    def is_stop(self, f: int) -> bool: return f in self._stops
    def clear_stop(self, f: int) -> None: self._stops.discard(f)
    def has_stops(self) -> bool: return len(self._stops) > 0

    # plumbing for states and the controller
    def get_current_floor(self) -> int: return self._current_floor
    def get_direction(self) -> "Direction": return self._direction
    def set_direction(self, d: "Direction") -> None: self._direction = d
    def set_state(self, s: ElevatorState) -> None: self._state = s
    def get_door(self) -> Door: return self._door
    def is_overloaded(self) -> bool: return self._overloaded
    def is_in_service(self) -> bool: return self._in_service
    def set_in_service(self, b: bool) -> None: self._in_service = b
    def get_id(self) -> int: return self._id


class Direction:
    UP = "UP"
    DOWN = "DOWN"
    NONE = "NONE"


class Door:
    def __init__(self):
        self._obstructed = False

    def open(self) -> None: print("doors open")

    def close(self) -> bool:
        if self._obstructed:
            return False
        print("doors close")
        return True

    def set_obstructed(self, b: bool) -> None: self._obstructed = b


class ElevatorState(ABC):
    @abstractmethod
    def step(self, car: "Elevator") -> None: ...


class IdleState(ElevatorState):
    def step(self, car: "Elevator") -> None:
        nxt = car.next_stop_any_direction()
        if nxt is None:
            return
        car.set_direction(Direction.UP if nxt > car.get_current_floor() else Direction.DOWN)
        car.set_state(MovingState())


class MovingState(ElevatorState):
    def step(self, car: "Elevator") -> None:
        car.move_one_floor()
        if car.is_stop(car.get_current_floor()):
            car.clear_stop(car.get_current_floor())
            car.get_door().open()
            car.set_state(DoorOpenState())


class DoorOpenState(ElevatorState):
    def __init__(self):
        self._dwell = 2

    def step(self, car: "Elevator") -> None:
        if car.is_overloaded():
            return
        self._dwell -= 1
        if self._dwell > 0:
            return
        if not car.get_door().close():
            self._dwell = 2
            return
        car.set_state(MovingState() if car.has_stops() else IdleState())
        if not car.has_stops():
            car.set_direction(Direction.NONE)


def main() -> None:
    car = Elevator(0)
    car.add_stop(4)
    car.add_stop(2)
    print(f"next stop: {car.next_stop_any_direction()}")
    for _ in range(10):
        car.step()
    print(f"car {car.get_id()} at floor {car.get_current_floor()}, stops left: {str(car.has_stops()).lower()}")
    car.set_in_service(False)
    car.add_stop(1)
    for _ in range(3):
        car.step()
    print(f"in service: {str(car.is_in_service()).lower()}, still at floor {car.get_current_floor()}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        Elevator car = new Elevator(0);
        car.AddStop(4);
        car.AddStop(2);
        Console.WriteLine("next stop: " + car.NextStopAnyDirection().Value);
        for (int t = 0; t < 10; t++) car.Step();
        Console.WriteLine("car " + car.GetId() + " at floor " + car.GetCurrentFloor() + ", stops left: "
            + (car.HasStops() ? "true" : "false"));
        car.SetInService(false);
        car.AddStop(1);
        for (int t = 0; t < 3; t++) car.Step();
        Console.WriteLine("in service: " + (car.IsInService() ? "true" : "false") + ", still at floor "
            + car.GetCurrentFloor());
    }
}

class Elevator
{
    private readonly int id;
    private int currentFloor = 0;
    private Direction direction = Direction.NONE;
    private readonly SortedSet<int> stops = new SortedSet<int>();
    private ElevatorState state = new IdleState();
    private readonly Door door = new Door();
    private volatile bool overloaded;
    private volatile bool inService = true;

    public Elevator(int id) { this.id = id; }

    public void AddStop(int floor)
    {
        lock (stops)
        {
            if (floor != currentFloor) stops.Add(floor);
        }
    }

    public void Step()
    {
        if (inService) state.Step(this);
    }

    public Nullable<int> NextStopAnyDirection()
    {
        lock (stops)
        {
            Nullable<int> below = null;
            Nullable<int> above = null;
            foreach (int s in stops)
            {
                if (s <= currentFloor) below = s;
                if (s >= currentFloor && above == null) above = s;
            }
            if (direction == Direction.DOWN) return below != null ? below : above;
            return above != null ? above : below;
        }
    }

    public void MoveOneFloor()
    {
        Nullable<int> next = NextStopAnyDirection();
        if (next == null) return;
        direction = next.Value > currentFloor ? Direction.UP : Direction.DOWN;
        currentFloor += direction == Direction.UP ? 1 : -1;
    }

    public bool IsStop(int f)
    {
        lock (stops)
        {
            return stops.Contains(f);
        }
    }

    public void ClearStop(int f)
    {
        lock (stops)
        {
            stops.Remove(f);
        }
    }

    public bool HasStops()
    {
        lock (stops)
        {
            return stops.Count > 0;
        }
    }

    public int GetCurrentFloor() { return currentFloor; }
    public Direction GetDirection() { return direction; }
    public void SetDirection(Direction d) { direction = d; }
    public void SetState(ElevatorState s) { state = s; }
    public Door GetDoor() { return door; }
    public bool IsOverloaded() { return overloaded; }
    public bool IsInService() { return inService; }
    public void SetInService(bool b) { inService = b; }
    public int GetId() { return id; }
}

enum Direction { UP, DOWN, NONE }

class Door
{
    private bool obstructed;

    public void Open() { Console.WriteLine("doors open"); }

    public bool Close()
    {
        if (obstructed) return false;
        Console.WriteLine("doors close");
        return true;
    }

    public void SetObstructed(bool b) { obstructed = b; }
}

interface ElevatorState
{
    void Step(Elevator car);
}

class IdleState : ElevatorState
{
    public void Step(Elevator car)
    {
        Nullable<int> next = car.NextStopAnyDirection();
        if (next == null) return;
        car.SetDirection(next.Value > car.GetCurrentFloor() ? Direction.UP : Direction.DOWN);
        car.SetState(new MovingState());
    }
}

class MovingState : ElevatorState
{
    public void Step(Elevator car)
    {
        car.MoveOneFloor();
        if (car.IsStop(car.GetCurrentFloor()))
        {
            car.ClearStop(car.GetCurrentFloor());
            car.GetDoor().Open();
            car.SetState(new DoorOpenState());
        }
    }
}

class DoorOpenState : ElevatorState
{
    private int dwell = 2;

    public void Step(Elevator car)
    {
        if (car.IsOverloaded()) return;
        if (--dwell > 0) return;
        if (!car.GetDoor().Close())
        {
            dwell = 2;
            return;
        }
        if (car.HasStops()) car.SetState(new MovingState());
        else car.SetState(new IdleState());
        if (!car.HasStops()) car.SetDirection(Direction.NONE);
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

type Elevator struct {
	id           int
	currentFloor int
	direction    Direction
	mu           sync.Mutex
	stops        map[int]bool
	state        ElevatorState
	door         Door
	overloaded   bool
	inService    bool
}

func NewElevator(id int) *Elevator {
	return &Elevator{id: id, direction: None, stops: map[int]bool{}, state: IdleState{}, inService: true}
}

func (e *Elevator) AddStop(floor int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if floor != e.currentFloor {
		e.stops[floor] = true
	}
}

func (e *Elevator) Step() {
	if e.inService {
		e.state.Step(e)
	}
}

func (e *Elevator) NextStopAnyDirection() (int, bool) {
	e.mu.Lock()
	defer e.mu.Unlock()
	below, above := 0, 0
	hasBelow, hasAbove := false, false
	for s := range e.stops {
		if s <= e.currentFloor && (!hasBelow || s > below) {
			below, hasBelow = s, true
		}
		if s >= e.currentFloor && (!hasAbove || s < above) {
			above, hasAbove = s, true
		}
	}
	if e.direction == Down {
		if hasBelow {
			return below, true
		}
		return above, hasAbove
	}
	if hasAbove {
		return above, true
	}
	return below, hasBelow
}

func (e *Elevator) MoveOneFloor() {
	next, ok := e.NextStopAnyDirection()
	if !ok {
		return
	}
	if next > e.currentFloor {
		e.direction = Up
		e.currentFloor++
	} else {
		e.direction = Down
		e.currentFloor--
	}
}

func (e *Elevator) IsStop(f int) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.stops[f]
}

func (e *Elevator) ClearStop(f int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	delete(e.stops, f)
}

func (e *Elevator) HasStops() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return len(e.stops) > 0
}

func (e *Elevator) CurrentFloor() int        { return e.currentFloor }
func (e *Elevator) Direction() Direction     { return e.direction }
func (e *Elevator) SetDirection(d Direction) { e.direction = d }
func (e *Elevator) SetState(s ElevatorState) { e.state = s }
func (e *Elevator) Door() *Door              { return &e.door }
func (e *Elevator) IsOverloaded() bool       { return e.overloaded }
func (e *Elevator) IsInService() bool        { return e.inService }
func (e *Elevator) SetInService(b bool)      { e.inService = b }
func (e *Elevator) ID() int                  { return e.id }

type Direction int

const (
	Up Direction = iota
	Down
	None
)

func (d Direction) String() string {
	switch d {
	case Up:
		return "UP"
	case Down:
		return "DOWN"
	}
	return "NONE"
}

type Door struct {
	obstructed bool
}

func (d *Door) Open() { fmt.Println("doors open") }

func (d *Door) Close() bool {
	if d.obstructed {
		return false
	}
	fmt.Println("doors close")
	return true
}

func (d *Door) SetObstructed(b bool) { d.obstructed = b }

type ElevatorState interface {
	Step(car *Elevator)
}

type IdleState struct{}

func (IdleState) Step(car *Elevator) {
	next, ok := car.NextStopAnyDirection()
	if !ok {
		return
	}
	if next > car.CurrentFloor() {
		car.SetDirection(Up)
	} else {
		car.SetDirection(Down)
	}
	car.SetState(MovingState{})
}

type MovingState struct{}

func (MovingState) Step(car *Elevator) {
	car.MoveOneFloor()
	if car.IsStop(car.CurrentFloor()) {
		car.ClearStop(car.CurrentFloor())
		car.Door().Open()
		car.SetState(&DoorOpenState{dwell: 2})
	}
}

type DoorOpenState struct {
	dwell int
}

func (s *DoorOpenState) Step(car *Elevator) {
	if car.IsOverloaded() {
		return
	}
	s.dwell--
	if s.dwell > 0 {
		return
	}
	if !car.Door().Close() {
		s.dwell = 2
		return
	}
	if car.HasStops() {
		car.SetState(MovingState{})
	} else {
		car.SetState(IdleState{})
		car.SetDirection(None)
	}
}

func main() {
	car := NewElevator(0)
	car.AddStop(4)
	car.AddStop(2)
	next, _ := car.NextStopAnyDirection()
	fmt.Printf("next stop: %d\n", next)
	for t := 0; t < 10; t++ {
		car.Step()
	}
	fmt.Printf("car %d at floor %d, stops left: %t\n", car.ID(), car.CurrentFloor(), car.HasStops())
	car.SetInService(false)
	car.AddStop(1)
	for t := 0; t < 3; t++ {
		car.Step()
	}
	fmt.Printf("in service: %t, still at floor %d\n", car.IsInService(), car.CurrentFloor())
}

```

### 23.4 Strategy, controller, and demo

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.NavigableSet;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentSkipListSet;
import java.util.stream.Collectors;

public class Main {
    public static void main(String[] args) {
        ElevatorController ctrl = new ElevatorController(2, 15, new NearestCarStrategy());
        ctrl.requestPickup(5, Direction.UP);   // rider on 5 going up
        ctrl.requestPickup(3, Direction.UP);   // rider on 3 going up
        for (int t = 0; t < 8; t++) ctrl.step();
        ctrl.requestFloor(0, 12);              // rider boarded car 0, wants 12
        for (int t = 0; t < 12; t++) ctrl.step();
        // one sweep serves 3, then 5, then 12
    }
}

class NearestCarStrategy implements SchedulingStrategy {
    public Elevator pickCar(List<Elevator> cars, HallRequest req) {
        Elevator best = null;
        int bestScore = Integer.MAX_VALUE;
        for (Elevator car : cars) {
            int distance = Math.abs(car.getCurrentFloor() - req.getFloor());
            boolean onTheWay =
                (car.getDirection() == Direction.UP && req.getDirection() == Direction.UP
                    && car.getCurrentFloor() <= req.getFloor()) ||
                (car.getDirection() == Direction.DOWN && req.getDirection() == Direction.DOWN
                    && car.getCurrentFloor() >= req.getFloor()) ||
                car.getDirection() == Direction.NONE;
            int score = distance + (onTheWay ? 0 : 100);   // penalise cars going the wrong way
            if (score < bestScore) { bestScore = score; best = car; }
        }
        return best;
    }
}

class ElevatorController {
    private final List<Elevator> cars = new ArrayList<>();
    private final SchedulingStrategy strategy;
    private final int floors;
    private final Set<String> pending = ConcurrentHashMap.newKeySet();

    public ElevatorController(int carCount, int floors, SchedulingStrategy strategy) {
        this.floors = floors; this.strategy = strategy;
        for (int i = 0; i < carCount; i++) cars.add(new Elevator(i));
    }

    public void requestPickup(int floor, Direction dir) {
        if (floor < 0 || floor >= floors) throw new InvalidFloorException(floor);
        if (!pending.add(floor + ":" + dir)) return;       // atomic dedup
        synchronized (this) {
            List<Elevator> inService = cars.stream().filter(Elevator::isInService).collect(Collectors.toCollection(ArrayList::new));
            if (inService.isEmpty()) { pending.remove(floor + ":" + dir); throw new NoCarAvailableException(); }
            strategy.pickCar(inService, new HallRequest(floor, dir)).addStop(floor);
        }
    }
    public void requestFloor(int carId, int floor) {
        if (floor < 0 || floor >= floors) throw new InvalidFloorException(floor);
        cars.get(carId).addStop(floor);
    }
    public void step() {
        for (Elevator car : cars) {
            int before = car.getCurrentFloor();
            car.step();
            if (car.getCurrentFloor() != before)           // clear served hall keys
                pending.removeIf(k -> k.startsWith(car.getCurrentFloor() + ":"));
        }
    }
}

interface SchedulingStrategy {
    Elevator pickCar(List<Elevator> cars, HallRequest request);
}

class InvalidFloorException extends RuntimeException {
    InvalidFloorException(int floor) { super("invalid floor " + floor); }
}

class NoCarAvailableException extends RuntimeException {
    NoCarAvailableException() { super("no car available"); }
}

enum Direction { UP, DOWN, NONE }

abstract class Request {
    protected final int floor;
    protected Request(int floor) { this.floor = floor; }
    public int getFloor() { return floor; }
}
class HallRequest extends Request {
    private final Direction direction;
    public HallRequest(int floor, Direction direction) { super(floor); this.direction = direction; }
    public Direction getDirection() { return direction; }
}
class CabRequest extends Request {
    public CabRequest(int floor) { super(floor); }
}

class Door {
    private boolean obstructed;
    public void open() { System.out.println("doors open"); }
    public boolean close() {
        if (obstructed) return false;
        System.out.println("doors close");
        return true;
    }
    public void setObstructed(boolean b) { obstructed = b; }
}

interface ElevatorState {
    void step(Elevator car);
}

class IdleState implements ElevatorState {
    public void step(Elevator car) {
        Integer next = car.nextStopAnyDirection();
        if (next == null) return;
        car.setDirection(next > car.getCurrentFloor() ? Direction.UP : Direction.DOWN);
        car.setState(new MovingState());
    }
}

class MovingState implements ElevatorState {
    public void step(Elevator car) {
        car.moveOneFloor();
        if (car.isStop(car.getCurrentFloor())) {
            car.clearStop(car.getCurrentFloor());
            car.getDoor().open();
            car.setState(new DoorOpenState());
        }
    }
}

class DoorOpenState implements ElevatorState {
    private int dwell = 2;
    public void step(Elevator car) {
        if (car.isOverloaded()) return;
        if (--dwell > 0) return;
        if (!car.getDoor().close()) { dwell = 2; return; }
        car.setState(car.hasStops() ? new MovingState() : new IdleState());
        if (!car.hasStops()) car.setDirection(Direction.NONE);
    }
}

class Elevator {
    private final int id;
    private int currentFloor = 0;
    private Direction direction = Direction.NONE;
    private final NavigableSet<Integer> stops = new ConcurrentSkipListSet<>();
    private ElevatorState state = new IdleState();
    private final Door door = new Door();
    private volatile boolean overloaded;
    private volatile boolean inService = true;

    public Elevator(int id) { this.id = id; }

    public void addStop(int floor) { if (floor != currentFloor) stops.add(floor); }
    public void step() { if (inService) state.step(this); }

    public Integer nextStopAnyDirection() {
        return direction == Direction.DOWN
            ? (stops.floor(currentFloor) != null ? stops.floor(currentFloor) : stops.ceiling(currentFloor))
            : (stops.ceiling(currentFloor) != null ? stops.ceiling(currentFloor) : stops.floor(currentFloor));
    }
    public void moveOneFloor() {
        Integer next = nextStopAnyDirection();
        if (next == null) return;
        direction = next > currentFloor ? Direction.UP : Direction.DOWN;
        currentFloor += direction == Direction.UP ? 1 : -1;
    }
    public boolean isStop(int f) { return stops.contains(f); }
    public void clearStop(int f) { stops.remove(f); }
    public boolean hasStops() { return !stops.isEmpty(); }

    public int getCurrentFloor() { return currentFloor; }
    public Direction getDirection() { return direction; }
    public void setDirection(Direction d) { direction = d; }
    public void setState(ElevatorState s) { state = s; }
    public Door getDoor() { return door; }
    public boolean isOverloaded() { return overloaded; }
    public boolean isInService() { return inService; }
    public void setInService(boolean b) { inService = b; }
    public int getId() { return id; }
}

```

**cpp**

```cpp
#include <climits>
#include <cstdlib>
#include <iostream>
#include <memory>
#include <optional>
#include <set>
#include <stdexcept>
#include <string>
#include <vector>

enum class Direction { UP, DOWN, NONE };

std::string toString(Direction d) {
    if (d == Direction::UP) return "UP";
    if (d == Direction::DOWN) return "DOWN";
    return "NONE";
}

class Request {
public:
    explicit Request(int floor) : floor_(floor) {}
    virtual ~Request() = default;
    int getFloor() const { return floor_; }

protected:
    int floor_;
};
class HallRequest : public Request {
public:
    HallRequest(int floor, Direction direction) : Request(floor), direction_(direction) {}
    Direction getDirection() const { return direction_; }

private:
    Direction direction_;
};
class CabRequest : public Request {
public:
    explicit CabRequest(int floor) : Request(floor) {}
};

class Door {
public:
    void open() { std::cout << "doors open\n"; }
    bool close() {
        if (obstructed_) return false;
        std::cout << "doors close\n";
        return true;
    }
    void setObstructed(bool b) { obstructed_ = b; }

private:
    bool obstructed_ = false;
};

class Elevator;

struct ElevatorState {
    virtual void step(Elevator& car) = 0;
    virtual ~ElevatorState() = default;
};

class IdleState : public ElevatorState { public: void step(Elevator& car) override; };

class MovingState : public ElevatorState { public: void step(Elevator& car) override; };

class DoorOpenState : public ElevatorState {
public:
    void step(Elevator& car) override;

private:
    int dwell_ = 2;
};

class Elevator {
public:
    explicit Elevator(int id) : id_(id) {}

    void addStop(int floor) { if (floor != currentFloor_) stops_.insert(floor); }
    void step() { if (inService_) state_->step(*this); }

    std::optional<int> nextStopAnyDirection() {
        if (stops_.empty()) return std::nullopt;
        if (direction_ == Direction::DOWN) {
            auto it = stops_.upper_bound(currentFloor_);
            if (it != stops_.begin()) return *std::prev(it);
            return *stops_.begin();
        }
        auto it = stops_.lower_bound(currentFloor_);
        if (it != stops_.end()) return *it;
        return *stops_.rbegin();
    }
    void moveOneFloor() {
        auto next = nextStopAnyDirection();
        if (!next) return;
        direction_ = *next > currentFloor_ ? Direction::UP : Direction::DOWN;
        currentFloor_ += direction_ == Direction::UP ? 1 : -1;
    }
    bool isStop(int f) const { return stops_.count(f) > 0; }
    void clearStop(int f) { stops_.erase(f); }
    bool hasStops() const { return !stops_.empty(); }

    int getCurrentFloor() const { return currentFloor_; }
    Direction getDirection() const { return direction_; }
    void setDirection(Direction d) { direction_ = d; }
    void setState(std::shared_ptr<ElevatorState> s) { state_ = std::move(s); }
    Door& getDoor() { return door_; }
    bool isOverloaded() const { return overloaded_; }
    bool isInService() const { return inService_; }
    void setInService(bool b) { inService_ = b; }
    int getId() const { return id_; }

private:
    int id_;
    int currentFloor_ = 0;
    Direction direction_ = Direction::NONE;
    std::set<int> stops_;
    std::shared_ptr<ElevatorState> state_ = std::make_shared<IdleState>();
    Door door_;
    bool overloaded_ = false;
    bool inService_ = true;
};

void IdleState::step(Elevator& car) {
    auto next = car.nextStopAnyDirection();
    if (!next) return;
    car.setDirection(*next > car.getCurrentFloor() ? Direction::UP : Direction::DOWN);
    car.setState(std::make_shared<MovingState>());
}
void MovingState::step(Elevator& car) {
    car.moveOneFloor();
    if (car.isStop(car.getCurrentFloor())) {
        car.clearStop(car.getCurrentFloor());
        car.getDoor().open();
        car.setState(std::make_shared<DoorOpenState>());
    }
}
void DoorOpenState::step(Elevator& car) {
    if (car.isOverloaded()) return;
    if (--dwell_ > 0) return;
    if (!car.getDoor().close()) { dwell_ = 2; return; }
    car.setState(car.hasStops() ? std::static_pointer_cast<ElevatorState>(std::make_shared<MovingState>())
                                 : std::static_pointer_cast<ElevatorState>(std::make_shared<IdleState>()));
    if (!car.hasStops()) car.setDirection(Direction::NONE);
}

struct SchedulingStrategy {
    virtual Elevator* pickCar(const std::vector<Elevator*>& cars, const HallRequest& request) = 0;
    virtual ~SchedulingStrategy() = default;
};

class InvalidFloorException : public std::runtime_error {
public: explicit InvalidFloorException(int f) : std::runtime_error("invalid floor " + std::to_string(f)) {}
};
class NoCarAvailableException : public std::runtime_error {
public: NoCarAvailableException() : std::runtime_error("no car available") {}
};

class NearestCarStrategy : public SchedulingStrategy {
public:
    Elevator* pickCar(const std::vector<Elevator*>& cars, const HallRequest& req) override {
        Elevator* best = nullptr;
        int bestScore = INT_MAX;
        for (Elevator* car : cars) {
            int distance = std::abs(car->getCurrentFloor() - req.getFloor());
            bool onTheWay =
                (car->getDirection() == Direction::UP && req.getDirection() == Direction::UP
                    && car->getCurrentFloor() <= req.getFloor()) ||
                (car->getDirection() == Direction::DOWN && req.getDirection() == Direction::DOWN
                    && car->getCurrentFloor() >= req.getFloor()) ||
                car->getDirection() == Direction::NONE;
            int score = distance + (onTheWay ? 0 : 100);    // penalise cars going the wrong way
            if (score < bestScore) { bestScore = score; best = car; }
        }
        return best;
    }
};

class ElevatorController {
public:
    ElevatorController(int carCount, int floors, std::unique_ptr<SchedulingStrategy> strategy)
        : floors_(floors), strategy_(std::move(strategy)) {
        for (int i = 0; i < carCount; i++) cars_.push_back(std::make_unique<Elevator>(i));
    }

    void requestPickup(int floor, Direction dir) {
        if (floor < 0 || floor >= floors_) throw InvalidFloorException(floor);
        std::string key = std::to_string(floor) + ":" + std::to_string(static_cast<int>(dir));
        if (pending_.count(key)) return;                    // atomic dedup
        pending_.insert(key);
        std::vector<Elevator*> inService;
        for (auto& c : cars_) if (c->isInService()) inService.push_back(c.get());
        if (inService.empty()) { pending_.erase(key); throw NoCarAvailableException(); }
        Elevator* car = strategy_->pickCar(inService, HallRequest(floor, dir));
        car->addStop(floor);
    }
    void requestFloor(int carId, int floor) {
        if (floor < 0 || floor >= floors_) throw InvalidFloorException(floor);
        cars_[carId]->addStop(floor);
    }
    void step() {
        for (auto& car : cars_) {
            int before = car->getCurrentFloor();
            car->step();
            if (car->getCurrentFloor() != before) {        // clear served hall keys
                std::string prefix = std::to_string(car->getCurrentFloor()) + ":";
                for (auto it = pending_.begin(); it != pending_.end();) {
                    if (it->rfind(prefix, 0) == 0) it = pending_.erase(it); else ++it;
                }
            }
        }
    }

private:
    std::vector<std::unique_ptr<Elevator>> cars_;
    std::unique_ptr<SchedulingStrategy> strategy_;
    int floors_;
    std::set<std::string> pending_;
};

int main() {
    ElevatorController ctrl(2, 15, std::make_unique<NearestCarStrategy>());
    ctrl.requestPickup(5, Direction::UP);   // rider on 5 going up
    ctrl.requestPickup(3, Direction::UP);   // rider on 3 going up
    for (int t = 0; t < 8; t++) ctrl.step();
    ctrl.requestFloor(0, 12);               // rider boarded car 0, wants 12
    for (int t = 0; t < 12; t++) ctrl.step();
    // one sweep serves 3, then 5, then 12
    return 0;
}

```

**python**

```python
from __future__ import annotations

from abc import ABC, abstractmethod
from typing import List, Optional, Set


class Direction:
    UP = "UP"
    DOWN = "DOWN"
    NONE = "NONE"


class Request(ABC):
    def __init__(self, floor: int):
        self._floor = floor

    def get_floor(self) -> int: return self._floor


class HallRequest(Request):
    def __init__(self, floor: int, direction: str):
        super().__init__(floor)
        self._direction = direction

    def get_direction(self) -> str: return self._direction


class CabRequest(Request):
    def __init__(self, floor: int): super().__init__(floor)


class Door:
    def __init__(self):
        self._obstructed = False

    def open(self) -> None: print("doors open")

    def close(self) -> bool:
        if self._obstructed:
            return False
        print("doors close")
        return True

    def set_obstructed(self, b: bool) -> None: self._obstructed = b


class ElevatorState(ABC):
    @abstractmethod
    def step(self, car: "Elevator") -> None: ...


class IdleState(ElevatorState):
    def step(self, car: "Elevator") -> None:
        nxt = car.next_stop_any_direction()
        if nxt is None:
            return
        car.set_direction(Direction.UP if nxt > car.get_current_floor() else Direction.DOWN)
        car.set_state(MovingState())


class MovingState(ElevatorState):
    def step(self, car: "Elevator") -> None:
        car.move_one_floor()
        if car.is_stop(car.get_current_floor()):
            car.clear_stop(car.get_current_floor())
            car.get_door().open()
            car.set_state(DoorOpenState())


class DoorOpenState(ElevatorState):
    def __init__(self):
        self._dwell = 2

    def step(self, car: "Elevator") -> None:
        if car.is_overloaded():
            return
        self._dwell -= 1
        if self._dwell > 0:
            return
        if not car.get_door().close():
            self._dwell = 2
            return
        car.set_state(MovingState() if car.has_stops() else IdleState())
        if not car.has_stops():
            car.set_direction(Direction.NONE)


class Elevator:
    def __init__(self, elevator_id: int):
        self._id = elevator_id
        self._current_floor = 0
        self._direction = Direction.NONE
        self._stops: set = set()
        self._state: ElevatorState = IdleState()
        self._door = Door()
        self._overloaded = False
        self._in_service = True

    def add_stop(self, floor: int) -> None:
        if floor != self._current_floor:
            self._stops.add(floor)

    def step(self) -> None:
        if self._in_service:
            self._state.step(self)

    def next_stop_any_direction(self) -> Optional[int]:
        if not self._stops:
            return None
        if self._direction == Direction.DOWN:
            below = [s for s in self._stops if s <= self._current_floor]
            return max(below) if below else min(self._stops)
        above = [s for s in self._stops if s >= self._current_floor]
        return min(above) if above else max(self._stops)

    def move_one_floor(self) -> None:
        nxt = self.next_stop_any_direction()
        if nxt is None:
            return
        self._direction = Direction.UP if nxt > self._current_floor else Direction.DOWN
        self._current_floor += 1 if self._direction == Direction.UP else -1

    def is_stop(self, f: int) -> bool: return f in self._stops
    def clear_stop(self, f: int) -> None: self._stops.discard(f)
    def has_stops(self) -> bool: return len(self._stops) > 0

    def get_current_floor(self) -> int: return self._current_floor
    def get_direction(self) -> str: return self._direction
    def set_direction(self, d: str) -> None: self._direction = d
    def set_state(self, s: ElevatorState) -> None: self._state = s
    def get_door(self) -> Door: return self._door
    def is_overloaded(self) -> bool: return self._overloaded
    def is_in_service(self) -> bool: return self._in_service
    def set_in_service(self, b: bool) -> None: self._in_service = b
    def get_id(self) -> int: return self._id


class SchedulingStrategy(ABC):
    @abstractmethod
    def pick_car(self, cars: List["Elevator"], request: "HallRequest") -> Optional["Elevator"]: ...


class InvalidFloorException(Exception):
    def __init__(self, floor: int): super().__init__(f"invalid floor {floor}")


class NoCarAvailableException(Exception): pass


class NearestCarStrategy(SchedulingStrategy):
    def pick_car(self, cars: List[Elevator], req: HallRequest) -> Optional[Elevator]:
        best: Optional[Elevator] = None
        best_score = float("inf")
        for car in cars:
            distance = abs(car.get_current_floor() - req.get_floor())
            on_the_way = (
                (car.get_direction() == Direction.UP and req.get_direction() == Direction.UP
                 and car.get_current_floor() <= req.get_floor())
                or (car.get_direction() == Direction.DOWN and req.get_direction() == Direction.DOWN
                    and car.get_current_floor() >= req.get_floor())
                or car.get_direction() == Direction.NONE
            )
            score = distance + (0 if on_the_way else 100)   # penalise cars going the wrong way
            if score < best_score:
                best_score = score
                best = car
        return best


class ElevatorController:
    def __init__(self, car_count: int, floors: int, strategy: SchedulingStrategy):
        self._floors = floors
        self._strategy = strategy
        self._cars: List[Elevator] = [Elevator(i) for i in range(car_count)]
        self._pending: Set[str] = set()

    def request_pickup(self, floor: int, direction: Direction) -> None:
        if floor < 0 or floor >= self._floors:
            raise InvalidFloorException(floor)
        key = f"{floor}:{direction}"
        if key in self._pending:
            return                          # atomic dedup
        self._pending.add(key)
        in_service = [c for c in self._cars if c.is_in_service()]
        if not in_service:
            self._pending.discard(key)
            raise NoCarAvailableException()
        self._strategy.pick_car(in_service, HallRequest(floor, direction)).add_stop(floor)

    def request_floor(self, car_id: int, floor: int) -> None:
        if floor < 0 or floor >= self._floors:
            raise InvalidFloorException(floor)
        self._cars[car_id].add_stop(floor)

    def step(self) -> None:
        for car in self._cars:
            before = car.get_current_floor()
            car.step()
            if car.get_current_floor() != before:           # clear served hall keys
                prefix = f"{car.get_current_floor()}:"
                self._pending = {k for k in self._pending if not k.startswith(prefix)}


if __name__ == "__main__":
    ctrl = ElevatorController(2, 15, NearestCarStrategy())
    ctrl.request_pickup(5, Direction.UP)    # rider on 5 going up
    ctrl.request_pickup(3, Direction.UP)    # rider on 3 going up
    for _ in range(8):
        ctrl.step()
    ctrl.request_floor(0, 12)               # rider boarded car 0, wants 12
    for _ in range(12):
        ctrl.step()
    # one sweep serves 3, then 5, then 12

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        ElevatorController ctrl = new ElevatorController(2, 15, new NearestCarStrategy());
        ctrl.RequestPickup(5, Direction.UP);
        ctrl.RequestPickup(3, Direction.UP);
        for (int t = 0; t < 8; t++) ctrl.Step();
        ctrl.RequestFloor(0, 12);
        for (int t = 0; t < 12; t++) ctrl.Step();
    }
}

interface SchedulingStrategy
{
    Elevator PickCar(List<Elevator> cars, HallRequest request);
}

class NearestCarStrategy : SchedulingStrategy
{
    public Elevator PickCar(List<Elevator> cars, HallRequest req)
    {
        Elevator best = null;
        int bestScore = int.MaxValue;
        foreach (Elevator car in cars)
        {
            int distance = Math.Abs(car.GetCurrentFloor() - req.GetFloor());
            bool onTheWay =
                (car.GetDirection() == Direction.UP && req.GetDirection() == Direction.UP
                    && car.GetCurrentFloor() <= req.GetFloor()) ||
                (car.GetDirection() == Direction.DOWN && req.GetDirection() == Direction.DOWN
                    && car.GetCurrentFloor() >= req.GetFloor()) ||
                car.GetDirection() == Direction.NONE;
            int score = distance + (onTheWay ? 0 : 100);
            if (score < bestScore)
            {
                bestScore = score;
                best = car;
            }
        }
        return best;
    }
}

class ElevatorController
{
    private readonly List<Elevator> cars = new List<Elevator>();
    private readonly SchedulingStrategy strategy;
    private readonly int floors;
    private readonly HashSet<string> pending = new HashSet<string>();
    private readonly object sync = new object();

    public ElevatorController(int carCount, int floors, SchedulingStrategy strategy)
    {
        this.floors = floors;
        this.strategy = strategy;
        for (int i = 0; i < carCount; i++) cars.Add(new Elevator(i));
    }

    public void RequestPickup(int floor, Direction dir)
    {
        if (floor < 0 || floor >= floors) throw new InvalidFloorException(floor);
        string key = floor + ":" + dir;
        lock (sync)
        {
            if (!pending.Add(key)) return;
            List<Elevator> inService = cars.Where(c => c.IsInService()).ToList();
            if (inService.Count == 0)
            {
                pending.Remove(key);
                throw new NoCarAvailableException();
            }
            strategy.PickCar(inService, new HallRequest(floor, dir)).AddStop(floor);
        }
    }

    public void RequestFloor(int carId, int floor)
    {
        if (floor < 0 || floor >= floors) throw new InvalidFloorException(floor);
        cars[carId].AddStop(floor);
    }

    public void Step()
    {
        foreach (Elevator car in cars)
        {
            int before = car.GetCurrentFloor();
            car.Step();
            if (car.GetCurrentFloor() != before)
            {
                string prefix = car.GetCurrentFloor() + ":";
                lock (sync)
                {
                    pending.RemoveWhere(k => k.StartsWith(prefix));
                }
            }
        }
    }
}

class InvalidFloorException : Exception
{
    public InvalidFloorException(int floor) : base("invalid floor " + floor) { }
}

class NoCarAvailableException : Exception
{
    public NoCarAvailableException() : base("no car available") { }
}

enum Direction { UP, DOWN, NONE }

abstract class Request
{
    protected readonly int floor;

    protected Request(int floor) { this.floor = floor; }

    public int GetFloor() { return floor; }
}

class HallRequest : Request
{
    private readonly Direction direction;

    public HallRequest(int floor, Direction direction) : base(floor) { this.direction = direction; }

    public Direction GetDirection() { return direction; }
}

class CabRequest : Request
{
    public CabRequest(int floor) : base(floor) { }
}

class Door
{
    private bool obstructed;

    public void Open() { Console.WriteLine("doors open"); }

    public bool Close()
    {
        if (obstructed) return false;
        Console.WriteLine("doors close");
        return true;
    }

    public void SetObstructed(bool b) { obstructed = b; }
}

interface ElevatorState
{
    void Step(Elevator car);
}

class IdleState : ElevatorState
{
    public void Step(Elevator car)
    {
        Nullable<int> next = car.NextStopAnyDirection();
        if (next == null) return;
        car.SetDirection(next.Value > car.GetCurrentFloor() ? Direction.UP : Direction.DOWN);
        car.SetState(new MovingState());
    }
}

class MovingState : ElevatorState
{
    public void Step(Elevator car)
    {
        car.MoveOneFloor();
        if (car.IsStop(car.GetCurrentFloor()))
        {
            car.ClearStop(car.GetCurrentFloor());
            car.GetDoor().Open();
            car.SetState(new DoorOpenState());
        }
    }
}

class DoorOpenState : ElevatorState
{
    private int dwell = 2;

    public void Step(Elevator car)
    {
        if (car.IsOverloaded()) return;
        if (--dwell > 0) return;
        if (!car.GetDoor().Close())
        {
            dwell = 2;
            return;
        }
        if (car.HasStops()) car.SetState(new MovingState());
        else car.SetState(new IdleState());
        if (!car.HasStops()) car.SetDirection(Direction.NONE);
    }
}

class Elevator
{
    private readonly int id;
    private int currentFloor = 0;
    private Direction direction = Direction.NONE;
    private readonly SortedSet<int> stops = new SortedSet<int>();
    private ElevatorState state = new IdleState();
    private readonly Door door = new Door();
    private volatile bool overloaded;
    private volatile bool inService = true;

    public Elevator(int id) { this.id = id; }

    public void AddStop(int floor)
    {
        lock (stops)
        {
            if (floor != currentFloor) stops.Add(floor);
        }
    }

    public void Step()
    {
        if (inService) state.Step(this);
    }

    public Nullable<int> NextStopAnyDirection()
    {
        lock (stops)
        {
            Nullable<int> below = null;
            Nullable<int> above = null;
            foreach (int s in stops)
            {
                if (s <= currentFloor) below = s;
                if (s >= currentFloor && above == null) above = s;
            }
            if (direction == Direction.DOWN) return below != null ? below : above;
            return above != null ? above : below;
        }
    }

    public void MoveOneFloor()
    {
        Nullable<int> next = NextStopAnyDirection();
        if (next == null) return;
        direction = next.Value > currentFloor ? Direction.UP : Direction.DOWN;
        currentFloor += direction == Direction.UP ? 1 : -1;
    }

    public bool IsStop(int f)
    {
        lock (stops)
        {
            return stops.Contains(f);
        }
    }

    public void ClearStop(int f)
    {
        lock (stops)
        {
            stops.Remove(f);
        }
    }

    public bool HasStops()
    {
        lock (stops)
        {
            return stops.Count > 0;
        }
    }

    public int GetCurrentFloor() { return currentFloor; }
    public Direction GetDirection() { return direction; }
    public void SetDirection(Direction d) { direction = d; }
    public void SetState(ElevatorState s) { state = s; }
    public Door GetDoor() { return door; }
    public bool IsOverloaded() { return overloaded; }
    public bool IsInService() { return inService; }
    public void SetInService(bool b) { inService = b; }
    public int GetId() { return id; }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strings"
	"sync"
)

type SchedulingStrategy interface {
	PickCar(cars []*Elevator, request HallRequest) *Elevator
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type NearestCarStrategy struct{}

func (NearestCarStrategy) PickCar(cars []*Elevator, req HallRequest) *Elevator {
	var best *Elevator
	bestScore := math.MaxInt64
	for _, car := range cars {
		distance := abs(car.CurrentFloor() - req.Floor())
		onTheWay := (car.Direction() == Up && req.Direction() == Up && car.CurrentFloor() <= req.Floor()) ||
			(car.Direction() == Down && req.Direction() == Down && car.CurrentFloor() >= req.Floor()) ||
			car.Direction() == None
		score := distance
		if !onTheWay {
			score += 100
		}
		if score < bestScore {
			bestScore = score
			best = car
		}
	}
	return best
}

type InvalidFloorError struct {
	floor int
}

func (e InvalidFloorError) Error() string { return fmt.Sprintf("invalid floor %d", e.floor) }

type NoCarAvailableError struct{}

func (NoCarAvailableError) Error() string { return "no car available" }

type ElevatorController struct {
	cars     []*Elevator
	strategy SchedulingStrategy
	floors   int
	mu       sync.Mutex
	pending  map[string]bool
}

func NewElevatorController(carCount, floors int, strategy SchedulingStrategy) *ElevatorController {
	c := &ElevatorController{strategy: strategy, floors: floors, pending: map[string]bool{}}
	for i := 0; i < carCount; i++ {
		c.cars = append(c.cars, NewElevator(i))
	}
	return c
}

func (c *ElevatorController) RequestPickup(floor int, dir Direction) error {
	if floor < 0 || floor >= c.floors {
		return InvalidFloorError{floor}
	}
	key := fmt.Sprintf("%d:%s", floor, dir)
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.pending[key] {
		return nil
	}
	c.pending[key] = true
	var inService []*Elevator
	for _, car := range c.cars {
		if car.IsInService() {
			inService = append(inService, car)
		}
	}
	if len(inService) == 0 {
		delete(c.pending, key)
		return NoCarAvailableError{}
	}
	c.strategy.PickCar(inService, NewHallRequest(floor, dir)).AddStop(floor)
	return nil
}

func (c *ElevatorController) RequestFloor(carID, floor int) error {
	if floor < 0 || floor >= c.floors {
		return InvalidFloorError{floor}
	}
	c.cars[carID].AddStop(floor)
	return nil
}

func (c *ElevatorController) Step() {
	for _, car := range c.cars {
		before := car.CurrentFloor()
		car.Step()
		if car.CurrentFloor() != before {
			prefix := fmt.Sprintf("%d:", car.CurrentFloor())
			c.mu.Lock()
			for k := range c.pending {
				if strings.HasPrefix(k, prefix) {
					delete(c.pending, k)
				}
			}
			c.mu.Unlock()
		}
	}
}

type Direction int

const (
	Up Direction = iota
	Down
	None
)

func (d Direction) String() string {
	switch d {
	case Up:
		return "UP"
	case Down:
		return "DOWN"
	}
	return "NONE"
}

type Request struct {
	floor int
}

func (r Request) Floor() int { return r.floor }

type HallRequest struct {
	Request
	direction Direction
}

func NewHallRequest(floor int, direction Direction) HallRequest {
	return HallRequest{Request{floor}, direction}
}

func (r HallRequest) Direction() Direction { return r.direction }

type CabRequest struct {
	Request
}

func NewCabRequest(floor int) CabRequest {
	return CabRequest{Request{floor}}
}

type Door struct {
	obstructed bool
}

func (d *Door) Open() { fmt.Println("doors open") }

func (d *Door) Close() bool {
	if d.obstructed {
		return false
	}
	fmt.Println("doors close")
	return true
}

func (d *Door) SetObstructed(b bool) { d.obstructed = b }

type ElevatorState interface {
	Step(car *Elevator)
}

type IdleState struct{}

func (IdleState) Step(car *Elevator) {
	next, ok := car.NextStopAnyDirection()
	if !ok {
		return
	}
	if next > car.CurrentFloor() {
		car.SetDirection(Up)
	} else {
		car.SetDirection(Down)
	}
	car.SetState(MovingState{})
}

type MovingState struct{}

func (MovingState) Step(car *Elevator) {
	car.MoveOneFloor()
	if car.IsStop(car.CurrentFloor()) {
		car.ClearStop(car.CurrentFloor())
		car.Door().Open()
		car.SetState(&DoorOpenState{dwell: 2})
	}
}

type DoorOpenState struct {
	dwell int
}

func (s *DoorOpenState) Step(car *Elevator) {
	if car.IsOverloaded() {
		return
	}
	s.dwell--
	if s.dwell > 0 {
		return
	}
	if !car.Door().Close() {
		s.dwell = 2
		return
	}
	if car.HasStops() {
		car.SetState(MovingState{})
	} else {
		car.SetState(IdleState{})
		car.SetDirection(None)
	}
}

type Elevator struct {
	id           int
	currentFloor int
	direction    Direction
	mu           sync.Mutex
	stops        map[int]bool
	state        ElevatorState
	door         Door
	overloaded   bool
	inService    bool
}

func NewElevator(id int) *Elevator {
	return &Elevator{id: id, direction: None, stops: map[int]bool{}, state: IdleState{}, inService: true}
}

func (e *Elevator) AddStop(floor int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if floor != e.currentFloor {
		e.stops[floor] = true
	}
}

func (e *Elevator) Step() {
	if e.inService {
		e.state.Step(e)
	}
}

func (e *Elevator) NextStopAnyDirection() (int, bool) {
	e.mu.Lock()
	defer e.mu.Unlock()
	below, above := 0, 0
	hasBelow, hasAbove := false, false
	for s := range e.stops {
		if s <= e.currentFloor && (!hasBelow || s > below) {
			below, hasBelow = s, true
		}
		if s >= e.currentFloor && (!hasAbove || s < above) {
			above, hasAbove = s, true
		}
	}
	if e.direction == Down {
		if hasBelow {
			return below, true
		}
		return above, hasAbove
	}
	if hasAbove {
		return above, true
	}
	return below, hasBelow
}

func (e *Elevator) MoveOneFloor() {
	next, ok := e.NextStopAnyDirection()
	if !ok {
		return
	}
	if next > e.currentFloor {
		e.direction = Up
		e.currentFloor++
	} else {
		e.direction = Down
		e.currentFloor--
	}
}

func (e *Elevator) IsStop(f int) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.stops[f]
}

func (e *Elevator) ClearStop(f int) {
	e.mu.Lock()
	defer e.mu.Unlock()
	delete(e.stops, f)
}

func (e *Elevator) HasStops() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return len(e.stops) > 0
}

func (e *Elevator) CurrentFloor() int        { return e.currentFloor }
func (e *Elevator) Direction() Direction     { return e.direction }
func (e *Elevator) SetDirection(d Direction) { e.direction = d }
func (e *Elevator) SetState(s ElevatorState) { e.state = s }
func (e *Elevator) Door() *Door              { return &e.door }
func (e *Elevator) IsOverloaded() bool       { return e.overloaded }
func (e *Elevator) IsInService() bool        { return e.inService }
func (e *Elevator) SetInService(b bool)      { e.inService = b }
func (e *Elevator) ID() int                  { return e.id }

func main() {
	ctrl := NewElevatorController(2, 15, NearestCarStrategy{})
	ctrl.RequestPickup(5, Up)
	ctrl.RequestPickup(3, Up)
	for t := 0; t < 8; t++ {
		ctrl.Step()
	}
	ctrl.RequestFloor(0, 12)
	for t := 0; t < 12; t++ {
		ctrl.Step()
	}
}

```

---

## 24. Folder Structure

**The package layout mirrors the responsibilities.**

**java**

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            elevator/
            ├── ElevatorController.java      // facade: intake, dedup, dispatch, tick
            ├── Demo.java                    // runnable entry point
            ├── model/
            │   ├── Direction.java
            │   ├── Request.java  HallRequest.java  CabRequest.java
            │   ├── Elevator.java            // the car: floor, stops, state
            │   └── Door.java                // safety boundary
            ├── state/
            │   ├── ElevatorState.java       // the interface
            │   ├── IdleState.java  MovingState.java  DoorOpenState.java
            ├── strategy/
            │   ├── SchedulingStrategy.java  // the interface
            │   └── NearestCarStrategy.java
            └── exception/
                ├── InvalidFloorException.java  NoCarAvailableException.java
                └── CarInMaintenanceException.java  OverloadException.java
            """;
        System.out.print(tree);
    }
}

```

**python**

```python
TREE = """\
elevator/
├── elevator_controller.py       # facade: intake, dedup, dispatch, tick
├── demo.py                      # runnable entry point
├── model/
│   ├── direction.py
│   ├── request.py               # Request, HallRequest, CabRequest
│   ├── elevator.py              # the car: floor, stops, state
│   └── door.py                  # safety boundary
├── state/
│   ├── elevator_state.py        # the abstract base
│   ├── idle_state.py  moving_state.py  door_open_state.py
├── strategy/
│   ├── scheduling_strategy.py   # the abstract base
│   └── nearest_car_strategy.py
└── exception/
    └── errors.py                # InvalidFloorError, NoCarAvailableError,
                                 # CarInMaintenanceError, OverloadError
"""


def main() -> None:
    print(TREE, end="")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>

int main() {
    std::cout << R"(elevator/
├── ElevatorController.h / ElevatorController.cpp  // facade: intake, dedup, dispatch, tick
├── main.cpp                     // runnable entry point
├── model/
│   ├── Direction.h
│   ├── Request.h  HallRequest.h  CabRequest.h
│   ├── Elevator.h               // the car: floor, stops, state
│   └── Door.h                   // safety boundary
├── state/
│   ├── ElevatorState.h          // the interface
│   ├── IdleState.h  MovingState.h  DoorOpenState.h
├── strategy/
│   ├── SchedulingStrategy.h     // the interface
│   └── NearestCarStrategy.h
└── exception/
    ├── InvalidFloorException.h  NoCarAvailableException.h
    └── CarInMaintenanceException.h  OverloadException.h
)";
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
        string tree = @"elevator/
├── ElevatorController.cs        // facade: intake, dedup, dispatch, tick
├── Program.cs                   // runnable entry point
├── Model/
│   ├── Direction.cs
│   ├── Request.cs  HallRequest.cs  CabRequest.cs
│   ├── Elevator.cs              // the car: floor, stops, state
│   └── Door.cs                  // safety boundary
├── State/
│   ├── ElevatorState.cs         // the interface
│   ├── IdleState.cs  MovingState.cs  DoorOpenState.cs
├── Strategy/
│   ├── SchedulingStrategy.cs    // the interface
│   └── NearestCarStrategy.cs
└── Exceptions/
    ├── InvalidFloorException.cs  NoCarAvailableException.cs
    └── CarInMaintenanceException.cs  OverloadException.cs
";
        Console.Write(tree);
    }
}

```

**go**

```go
package main

import "fmt"

const tree = `elevator/
├── go.mod
├── main.go                      // runnable entry point
├── controller.go                // facade: intake, dedup, dispatch, tick
├── direction.go
├── request.go                   // Request, HallRequest, CabRequest
├── elevator.go                  // the car: floor, stops, state
├── door.go                      // safety boundary
├── state.go                     // the ElevatorState interface
├── idle_state.go  moving_state.go  door_open_state.go
├── strategy.go                  // the SchedulingStrategy interface
├── nearest_car_strategy.go
└── errors.go                    // InvalidFloorError, NoCarAvailableError,
                                 // CarInMaintenanceError, OverloadError
`

func main() {
	fmt.Print(tree)
}

```

---

## 25. Interview Discussion Points

**Walk it in this order and every scored box gets ticked.**

1. Open with the split: **each car is a State machine, the controller is a Strategy driven scheduler**
2. Draw the car state diagram: Idle, Moving, DoorOpen, and the safety Halted
3. Explain LOOK with the 3, 12, 5 example: one sweep, sorted order, no zigzag
4. Show the sorted stop set and why it replaces a FIFO queue
5. Point at the dedup: two identical presses, one atomic winner
6. Stress that safety guards live inside states and outrank the scheduler
7. Contrast strategies: nearest car versus zoned versus up peak, all one interface
8. Close with starvation: the sweep passes every floor each cycle, so no stop waits forever

---

## 26. Trade-offs and Alternative Designs

**Every elevator decision has a defensible alternative; knowing both sides is the senior signal.**

### 26.1 LOOK sweep versus FIFO queue

FIFO is simpler and fair by arrival, but the car zigzags: 3, 12, 5 travels 9 extra floors. LOOK serves sorted stops per direction and wins on every metric riders feel. Concede FIFO only if the interviewer wants strict arrival fairness.

### 26.2 Central dispatch versus car autonomy

Central dispatch, as designed, gives globally better assignments and one place to tune. Fully autonomous cars grabbing calls are simpler and survive controller failure. Real systems blend: central assignment, autonomous cab call serving.

### 26.3 Immediate assignment versus re-evaluation

We assign a hall call once, at dispatch. Re-evaluating assignments each tick can improve times when traffic shifts, at the cost of complexity and rider confusion when a promised car changes. Immediate assignment is the right interview default; name re-evaluation as the tuning knob.

### 26.4 Tick simulation versus real threads

A step() clock makes the system deterministic and testable, which interviews reward. Real threads per car are closer to hardware but drown the hour in synchronisation noise. Choose ticks and say why.

### 26.5 State classes versus a status enum

Three modes fit a switch today, but doors, overload, fire service, and maintenance each add arms to every method. State classes keep each mode one small file, and the DoorOpen dwell timer shows why: it is state that belongs to the mode itself.

---

## 27. Production Considerations and Best Practices

**Real elevator controllers are safety certified embedded systems, and their habits transfer.**

- **Safety interlocks in hardware:** door and overload circuits physically prevent movement, software mirrors them, never replaces them
- **Watchdogs:** a car that misses heartbeats is pulled from dispatch automatically
- **Trip journals:** every movement logged for maintenance prediction and incident review
- **Graceful degradation:** controller down means cars still serve their cab calls
- **Monitoring:** wait time percentiles, door reopen rates, and per car trip counts on dashboards
- **Chaos drills:** kill a car mid trip in simulation and assert its stops re dispatch
- **Testing:** property tests on the sweep (never passes a pending stop without serving it) and table driven state transition tests
- **Firmware updates:** cars update one at a time, never the whole bank at once

> Split the machine from the policy: State drives each car safely, Strategy decides who goes where, and the sweep keeps everyone moving.
