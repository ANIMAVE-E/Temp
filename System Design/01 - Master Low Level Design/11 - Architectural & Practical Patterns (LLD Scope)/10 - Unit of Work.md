# Unit of Work

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/unit-of-work

A pharmacy chain in Wardha runs a small online store for medicines and health products. Placing an order touches three things. A new order row is created. The stock count for the medicine goes down. A payment record is written.

The first version saved each change as soon as the code reached it. One afternoon the database connection dropped right after the stock was reduced. The order and payment were never saved. The website showed the medicine as out of stock but no customer had bought it. Over a month about 140 such ghost reductions crept in. The store manager had to count shelves by hand to fix the numbers.

The developers adopted the **Unit of Work** pattern. The service now registers every change with a unit of work while it runs. Nothing touches the database until the end. Then the unit of work opens one transaction and saves all changes together. If any statement fails it rolls everything back. Ghost stock reductions stopped completely.

![The order service registers a new order and dirty stock and a new payment with the unit of work which tracks changes and on commit opens one database transaction where if all succeed the order and stock and payment are saved together and if any fails it rolls back so nothing is saved](../images/unit-of-work/overview.png)

*The unit of work collects changes and saves them in one transaction*

This topic explains the **Unit of Work** pattern. You will learn the problem it solves and how it tracks new and changed and removed objects. You will also see a full implementation in Java and C++ and Python and how a service uses it. Finally you will learn how it relates to repositories and the identity map and how ORMs such as Hibernate and Entity Framework and SQLAlchemy build it in.

---

## 1. The Problem

Business operations usually change several objects at once. Saving them one at a time creates three problems.

| Problem | Example |
|---|---|
| Partial saves | Stock reduced but order never saved |
| Too many round trips | Ten separate updates instead of one batch |
| Scattered transaction code | Begin and commit calls spread across many classes |

Martin Fowler described the Unit of Work in Patterns of Enterprise Application Architecture. Its definition is simple. It keeps a list of objects affected by a business transaction and coordinates writing out the changes.

> 💡 **Think of a Shopping Cart at a Kirana Store**
> 
> At a kirana store you pick rice and dal and soap and keep them in a basket. You do not pay for each item the moment you pick it. At the counter the shopkeeper totals everything and you pay once.
> 
> If your card fails at the counter nothing is billed. You either take all items home or none. You can also put soap back before paying and it never appears on the bill.
> 
> **The basket is the unit of work. Changes collect in it and commit is paying at the counter once for everything.**

---

## 2. What the Unit of Work Tracks

A unit of work keeps three lists.

| List | Holds | Written As |
|---|---|---|
| New | Objects created during this operation | INSERT |
| Dirty | Existing objects whose fields changed | UPDATE |
| Removed | Existing objects marked for deletion | DELETE |

![A loaded object whose field changes goes to the dirty list and a created object goes to the new list and if it is removed before commit it is dropped and never inserted while a dirty object that is removed goes to the removed list and commit writes inserts then updates then deletes](../images/unit-of-work/states.png)

*Objects move between lists until commit writes them in order*

Some smart rules keep the lists correct.

- **New then removed:** simply drop it because it never existed in the database.
- **New then changed:** keep it only in the new list because the insert will carry the latest values.
- **Dirty then removed:** move it from dirty to removed so no pointless update runs.
- **Dirty registered twice:** ignore the second registration.

---

## 3. Implementation

Here is a complete unit of work. It depends on a small database interface so it stays easy to test.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        LoggingDatabase db = new LoggingDatabase();
        UnitOfWork uow = new UnitOfWork(db);
        Entity order = new SimpleEntity("order-1");
        Entity stock = new SimpleEntity("stock-7");
        Entity coupon = new SimpleEntity("coupon-3");
        Entity cart = new SimpleEntity("cart-9");
        uow.registerNew(order);
        uow.registerDirty(stock);
        uow.registerDirty(stock);
        uow.registerNew(coupon);
        uow.registerRemoved(coupon);
        uow.registerDirty(cart);
        uow.registerRemoved(cart);
        uow.commit();

        System.out.println("Next commit");
        db.failOn("order-2");
        UnitOfWork next = new UnitOfWork(db);
        next.registerNew(new SimpleEntity("payment-2"));
        next.registerNew(new SimpleEntity("order-2"));
        try {
            next.commit();
        } catch (RuntimeException ex) {
            System.out.println("Failed: " + ex.getMessage());
        }
    }
}

interface Entity {
    String id();
}

interface Database {
    void begin();
    void insert(Entity e);
    void update(Entity e);
    void delete(Entity e);
    void commit();
    void rollback();
}

class SimpleEntity implements Entity {
    private final String id;

    SimpleEntity(String id) {
        this.id = id;
    }

    public String id() {
        return id;
    }
}

class LoggingDatabase implements Database {
    private String failingId = "";

    void failOn(String id) {
        failingId = id;
    }

    public void begin() {
        System.out.println("BEGIN");
    }

    public void insert(Entity e) {
        if (e.id().equals(failingId)) {
            throw new RuntimeException("insert of " + e.id() + " rejected");
        }
        System.out.println("INSERT " + e.id());
    }

    public void update(Entity e) {
        System.out.println("UPDATE " + e.id());
    }

    public void delete(Entity e) {
        System.out.println("DELETE " + e.id());
    }

    public void commit() {
        System.out.println("COMMIT");
    }

    public void rollback() {
        System.out.println("ROLLBACK");
    }
}

class UnitOfWork {
    private final Database db;
    private final List<Entity> newObjects = new ArrayList<>();
    private final List<Entity> dirtyObjects = new ArrayList<>();
    private final List<Entity> removedObjects = new ArrayList<>();

    UnitOfWork(Database db) {
        this.db = db;
    }

    void registerNew(Entity e) {
        newObjects.add(e);
    }

    void registerDirty(Entity e) {
        if (!newObjects.contains(e) && !dirtyObjects.contains(e)) {
            dirtyObjects.add(e);
        }
    }

    void registerRemoved(Entity e) {
        if (newObjects.remove(e)) {
            return;
        }
        dirtyObjects.remove(e);
        removedObjects.add(e);
    }

    void commit() {
        db.begin();
        try {
            newObjects.forEach(db::insert);
            dirtyObjects.forEach(db::update);
            removedObjects.forEach(db::delete);
            db.commit();
        } catch (RuntimeException ex) {
            db.rollback();
            throw ex;
        }
        newObjects.clear();
        dirtyObjects.clear();
        removedObjects.clear();
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

struct Entity {
    virtual ~Entity() = default;
    virtual std::string id() const = 0;
};

using EntityPtr = std::shared_ptr<Entity>;

struct Database {
    virtual ~Database() = default;
    virtual void begin() = 0;
    virtual void insert(const EntityPtr& e) = 0;
    virtual void update(const EntityPtr& e) = 0;
    virtual void remove(const EntityPtr& e) = 0;
    virtual void commit() = 0;
    virtual void rollback() = 0;
};

class UnitOfWork {
public:
    explicit UnitOfWork(Database& db) : db_(db) {}

    void registerNew(const EntityPtr& e) {
        newObjects_.push_back(e);
    }

    void registerDirty(const EntityPtr& e) {
        if (!contains(newObjects_, e) && !contains(dirtyObjects_, e)) {
            dirtyObjects_.push_back(e);
        }
    }

    void registerRemoved(const EntityPtr& e) {
        if (erase(newObjects_, e)) {
            return;
        }
        erase(dirtyObjects_, e);
        removedObjects_.push_back(e);
    }

    void commit() {
        db_.begin();
        try {
            for (auto& e : newObjects_) db_.insert(e);
            for (auto& e : dirtyObjects_) db_.update(e);
            for (auto& e : removedObjects_) db_.remove(e);
            db_.commit();
        } catch (...) {
            db_.rollback();
            throw;
        }
        newObjects_.clear();
        dirtyObjects_.clear();
        removedObjects_.clear();
    }

private:
    static bool contains(const std::vector<EntityPtr>& v, const EntityPtr& e) {
        return std::find(v.begin(), v.end(), e) != v.end();
    }

    static bool erase(std::vector<EntityPtr>& v, const EntityPtr& e) {
        auto it = std::find(v.begin(), v.end(), e);
        if (it == v.end()) return false;
        v.erase(it);
        return true;
    }

    Database& db_;
    std::vector<EntityPtr> newObjects_;
    std::vector<EntityPtr> dirtyObjects_;
    std::vector<EntityPtr> removedObjects_;
};

class SimpleEntity : public Entity {
public:
    explicit SimpleEntity(std::string id) : id_(std::move(id)) {}

    std::string id() const override {
        return id_;
    }

private:
    std::string id_;
};

class LoggingDatabase : public Database {
public:
    void failOn(const std::string& id) {
        failingId_ = id;
    }

    void begin() override {
        std::cout << "BEGIN" << std::endl;
    }

    void insert(const EntityPtr& e) override {
        if (e->id() == failingId_) {
            throw std::runtime_error("insert of " + e->id() + " rejected");
        }
        std::cout << "INSERT " << e->id() << std::endl;
    }

    void update(const EntityPtr& e) override {
        std::cout << "UPDATE " << e->id() << std::endl;
    }

    void remove(const EntityPtr& e) override {
        std::cout << "DELETE " << e->id() << std::endl;
    }

    void commit() override {
        std::cout << "COMMIT" << std::endl;
    }

    void rollback() override {
        std::cout << "ROLLBACK" << std::endl;
    }

private:
    std::string failingId_;
};

int main() {
    LoggingDatabase db;
    UnitOfWork uow(db);
    EntityPtr order = std::make_shared<SimpleEntity>("order-1");
    EntityPtr stock = std::make_shared<SimpleEntity>("stock-7");
    EntityPtr coupon = std::make_shared<SimpleEntity>("coupon-3");
    EntityPtr cart = std::make_shared<SimpleEntity>("cart-9");
    uow.registerNew(order);
    uow.registerDirty(stock);
    uow.registerDirty(stock);
    uow.registerNew(coupon);
    uow.registerRemoved(coupon);
    uow.registerDirty(cart);
    uow.registerRemoved(cart);
    uow.commit();

    std::cout << "Next commit" << std::endl;
    db.failOn("order-2");
    UnitOfWork next(db);
    next.registerNew(std::make_shared<SimpleEntity>("payment-2"));
    next.registerNew(std::make_shared<SimpleEntity>("order-2"));
    try {
        next.commit();
    } catch (const std::runtime_error& ex) {
        std::cout << "Failed: " << ex.what() << std::endl;
    }
    return 0;
}
```

**python**

```python
class Entity:
    def __init__(self, entity_id):
        self.entity_id = entity_id

    def id(self):
        return self.entity_id


class LoggingDatabase:
    def __init__(self):
        self.failing_id = ""

    def fail_on(self, entity_id):
        self.failing_id = entity_id

    def begin(self):
        print("BEGIN")

    def insert(self, entity):
        if entity.id() == self.failing_id:
            raise RuntimeError("insert of " + entity.id() + " rejected")
        print("INSERT " + entity.id())

    def update(self, entity):
        print("UPDATE " + entity.id())

    def delete(self, entity):
        print("DELETE " + entity.id())

    def commit(self):
        print("COMMIT")

    def rollback(self):
        print("ROLLBACK")


class UnitOfWork:
    def __init__(self, db):
        self.db = db
        self.new_objects = []
        self.dirty_objects = []
        self.removed_objects = []

    def register_new(self, entity):
        self.new_objects.append(entity)

    def register_dirty(self, entity):
        if entity not in self.new_objects and entity not in self.dirty_objects:
            self.dirty_objects.append(entity)

    def register_removed(self, entity):
        if entity in self.new_objects:
            self.new_objects.remove(entity)
            return
        if entity in self.dirty_objects:
            self.dirty_objects.remove(entity)
        self.removed_objects.append(entity)

    def commit(self):
        self.db.begin()
        try:
            for entity in self.new_objects:
                self.db.insert(entity)
            for entity in self.dirty_objects:
                self.db.update(entity)
            for entity in self.removed_objects:
                self.db.delete(entity)
            self.db.commit()
        except Exception:
            self.db.rollback()
            raise
        self.new_objects.clear()
        self.dirty_objects.clear()
        self.removed_objects.clear()


def main():
    db = LoggingDatabase()
    uow = UnitOfWork(db)
    order = Entity("order-1")
    stock = Entity("stock-7")
    coupon = Entity("coupon-3")
    cart = Entity("cart-9")
    uow.register_new(order)
    uow.register_dirty(stock)
    uow.register_dirty(stock)
    uow.register_new(coupon)
    uow.register_removed(coupon)
    uow.register_dirty(cart)
    uow.register_removed(cart)
    uow.commit()

    print("Next commit")
    db.fail_on("order-2")
    next_uow = UnitOfWork(db)
    next_uow.register_new(Entity("payment-2"))
    next_uow.register_new(Entity("order-2"))
    try:
        next_uow.commit()
    except RuntimeError as ex:
        print("Failed: " + str(ex))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface Entity
{
    string Id();
}

interface Database
{
    void Begin();
    void Insert(Entity e);
    void Update(Entity e);
    void Delete(Entity e);
    void Commit();
    void Rollback();
}

class SimpleEntity : Entity
{
    private readonly string id;

    public SimpleEntity(string id)
    {
        this.id = id;
    }

    public string Id()
    {
        return id;
    }
}

class LoggingDatabase : Database
{
    private string failingId = "";

    public void FailOn(string id)
    {
        failingId = id;
    }

    public void Begin()
    {
        Console.WriteLine("BEGIN");
    }

    public void Insert(Entity e)
    {
        if (e.Id() == failingId)
        {
            throw new InvalidOperationException("insert of " + e.Id() + " rejected");
        }
        Console.WriteLine("INSERT " + e.Id());
    }

    public void Update(Entity e)
    {
        Console.WriteLine("UPDATE " + e.Id());
    }

    public void Delete(Entity e)
    {
        Console.WriteLine("DELETE " + e.Id());
    }

    public void Commit()
    {
        Console.WriteLine("COMMIT");
    }

    public void Rollback()
    {
        Console.WriteLine("ROLLBACK");
    }
}

class UnitOfWork
{
    private readonly Database db;
    private readonly List<Entity> newObjects = new List<Entity>();
    private readonly List<Entity> dirtyObjects = new List<Entity>();
    private readonly List<Entity> removedObjects = new List<Entity>();

    public UnitOfWork(Database db)
    {
        this.db = db;
    }

    public void RegisterNew(Entity e)
    {
        newObjects.Add(e);
    }

    public void RegisterDirty(Entity e)
    {
        if (!newObjects.Contains(e) && !dirtyObjects.Contains(e))
        {
            dirtyObjects.Add(e);
        }
    }

    public void RegisterRemoved(Entity e)
    {
        if (newObjects.Remove(e))
        {
            return;
        }
        dirtyObjects.Remove(e);
        removedObjects.Add(e);
    }

    public void Commit()
    {
        db.Begin();
        try
        {
            newObjects.ForEach(db.Insert);
            dirtyObjects.ForEach(db.Update);
            removedObjects.ForEach(db.Delete);
            db.Commit();
        }
        catch (Exception)
        {
            db.Rollback();
            throw;
        }
        newObjects.Clear();
        dirtyObjects.Clear();
        removedObjects.Clear();
    }
}

class Program
{
    static void Main(string[] args)
    {
        LoggingDatabase db = new LoggingDatabase();
        UnitOfWork uow = new UnitOfWork(db);
        Entity order = new SimpleEntity("order-1");
        Entity stock = new SimpleEntity("stock-7");
        Entity coupon = new SimpleEntity("coupon-3");
        Entity cart = new SimpleEntity("cart-9");
        uow.RegisterNew(order);
        uow.RegisterDirty(stock);
        uow.RegisterDirty(stock);
        uow.RegisterNew(coupon);
        uow.RegisterRemoved(coupon);
        uow.RegisterDirty(cart);
        uow.RegisterRemoved(cart);
        uow.Commit();

        Console.WriteLine("Next commit");
        db.FailOn("order-2");
        UnitOfWork next = new UnitOfWork(db);
        next.RegisterNew(new SimpleEntity("payment-2"));
        next.RegisterNew(new SimpleEntity("order-2"));
        try
        {
            next.Commit();
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine("Failed: " + ex.Message);
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Entity interface {
	ID() string
}

type Database interface {
	Begin()
	Insert(e Entity) error
	Update(e Entity) error
	Delete(e Entity) error
	Commit() error
	Rollback()
}

type SimpleEntity struct {
	id string
}

func NewSimpleEntity(id string) *SimpleEntity {
	return &SimpleEntity{id: id}
}

func (s *SimpleEntity) ID() string {
	return s.id
}

type LoggingDatabase struct {
	failingID string
}

func (d *LoggingDatabase) FailOn(id string) {
	d.failingID = id
}

func (d *LoggingDatabase) Begin() {
	fmt.Println("BEGIN")
}

func (d *LoggingDatabase) Insert(e Entity) error {
	if e.ID() == d.failingID {
		return errors.New("insert of " + e.ID() + " rejected")
	}
	fmt.Println("INSERT " + e.ID())
	return nil
}

func (d *LoggingDatabase) Update(e Entity) error {
	fmt.Println("UPDATE " + e.ID())
	return nil
}

func (d *LoggingDatabase) Delete(e Entity) error {
	fmt.Println("DELETE " + e.ID())
	return nil
}

func (d *LoggingDatabase) Commit() error {
	fmt.Println("COMMIT")
	return nil
}

func (d *LoggingDatabase) Rollback() {
	fmt.Println("ROLLBACK")
}

type UnitOfWork struct {
	db             Database
	newObjects     []Entity
	dirtyObjects   []Entity
	removedObjects []Entity
}

func NewUnitOfWork(db Database) *UnitOfWork {
	return &UnitOfWork{db: db}
}

func indexOf(list []Entity, e Entity) int {
	for i, item := range list {
		if item == e {
			return i
		}
	}
	return -1
}

func removeFrom(list []Entity, e Entity) ([]Entity, bool) {
	i := indexOf(list, e)
	if i < 0 {
		return list, false
	}
	return append(list[:i], list[i+1:]...), true
}

func (u *UnitOfWork) RegisterNew(e Entity) {
	u.newObjects = append(u.newObjects, e)
}

func (u *UnitOfWork) RegisterDirty(e Entity) {
	if indexOf(u.newObjects, e) < 0 && indexOf(u.dirtyObjects, e) < 0 {
		u.dirtyObjects = append(u.dirtyObjects, e)
	}
}

func (u *UnitOfWork) RegisterRemoved(e Entity) {
	var removed bool
	u.newObjects, removed = removeFrom(u.newObjects, e)
	if removed {
		return
	}
	u.dirtyObjects, _ = removeFrom(u.dirtyObjects, e)
	u.removedObjects = append(u.removedObjects, e)
}

func (u *UnitOfWork) write() error {
	for _, e := range u.newObjects {
		if err := u.db.Insert(e); err != nil {
			return err
		}
	}
	for _, e := range u.dirtyObjects {
		if err := u.db.Update(e); err != nil {
			return err
		}
	}
	for _, e := range u.removedObjects {
		if err := u.db.Delete(e); err != nil {
			return err
		}
	}
	return u.db.Commit()
}

func (u *UnitOfWork) Commit() error {
	u.db.Begin()
	if err := u.write(); err != nil {
		u.db.Rollback()
		return err
	}
	u.newObjects = nil
	u.dirtyObjects = nil
	u.removedObjects = nil
	return nil
}

func main() {
	db := &LoggingDatabase{}
	uow := NewUnitOfWork(db)
	order := NewSimpleEntity("order-1")
	stock := NewSimpleEntity("stock-7")
	coupon := NewSimpleEntity("coupon-3")
	cart := NewSimpleEntity("cart-9")
	uow.RegisterNew(order)
	uow.RegisterDirty(stock)
	uow.RegisterDirty(stock)
	uow.RegisterNew(coupon)
	uow.RegisterRemoved(coupon)
	uow.RegisterDirty(cart)
	uow.RegisterRemoved(cart)
	if err := uow.Commit(); err != nil {
		fmt.Println("Failed: " + err.Error())
	}

	fmt.Println("Next commit")
	db.FailOn("order-2")
	next := NewUnitOfWork(db)
	next.RegisterNew(NewSimpleEntity("payment-2"))
	next.RegisterNew(NewSimpleEntity("order-2"))
	if err := next.Commit(); err != nil {
		fmt.Println("Failed: " + err.Error())
	}
}
```

### 3.1 Reading the Code

- **registerNew** simply appends because a brand new object cannot already be dirty or removed.
- **registerDirty** skips objects already in the new list since their insert will carry the latest values.
- **registerRemoved** drops a new object completely and moves a dirty one to the removed list.
- **commit** wraps every statement in one transaction and rolls back on any error.

Notice the order inside `commit`. Inserts run first so new rows exist before updates refer to them. Deletes run last. The lists are cleared only after a successful commit so a failed attempt can be inspected or retried.

### 3.2 Why the Database Is an Interface

The unit of work only needs begin and insert and update and delete and commit and rollback. Hiding the real database behind an interface means a test can pass a fake that records calls. You can check that a failed insert really triggers a rollback without a real database.

---

## 4. Using It in a Service

The service focuses on business logic. It registers changes and calls commit once at the end.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new LoggingDatabase());
        Stock stock = new Stock("stock-paracetamol", 30);
        Order order = new Order("order-501", 2);
        Payment payment = new Payment("payment-501");
        service.placeOrder(order, stock, payment);
        System.out.println("Stock left: " + stock.count());
    }
}

interface Entity {
    String id();
}

interface Database {
    void begin();
    void insert(Entity e);
    void update(Entity e);
    void delete(Entity e);
    void commit();
    void rollback();
}

class Order implements Entity {
    private final String id;
    private final int quantity;

    Order(String id, int quantity) {
        this.id = id;
        this.quantity = quantity;
    }

    public String id() {
        return id;
    }

    int quantity() {
        return quantity;
    }
}

class Stock implements Entity {
    private final String id;
    private int count;

    Stock(String id, int count) {
        this.id = id;
        this.count = count;
    }

    public String id() {
        return id;
    }

    int count() {
        return count;
    }

    void reduce(int amount) {
        count -= amount;
    }
}

class Payment implements Entity {
    private final String id;

    Payment(String id) {
        this.id = id;
    }

    public String id() {
        return id;
    }
}

class LoggingDatabase implements Database {
    public void begin() {
        System.out.println("BEGIN");
    }

    public void insert(Entity e) {
        System.out.println("INSERT " + e.id());
    }

    public void update(Entity e) {
        System.out.println("UPDATE " + e.id());
    }

    public void delete(Entity e) {
        System.out.println("DELETE " + e.id());
    }

    public void commit() {
        System.out.println("COMMIT");
    }

    public void rollback() {
        System.out.println("ROLLBACK");
    }
}

class OrderService {
    private final Database db;

    OrderService(Database db) {
        this.db = db;
    }

    void placeOrder(Order order, Stock stock, Payment payment) {
        UnitOfWork uow = new UnitOfWork(db);
        stock.reduce(order.quantity());
        uow.registerNew(order);
        uow.registerDirty(stock);
        uow.registerNew(payment);
        uow.commit();
    }
}

class UnitOfWork {
    private final Database db;
    private final List<Entity> newObjects = new ArrayList<>();
    private final List<Entity> dirtyObjects = new ArrayList<>();
    private final List<Entity> removedObjects = new ArrayList<>();

    UnitOfWork(Database db) {
        this.db = db;
    }

    void registerNew(Entity e) {
        newObjects.add(e);
    }

    void registerDirty(Entity e) {
        if (!newObjects.contains(e) && !dirtyObjects.contains(e)) {
            dirtyObjects.add(e);
        }
    }

    void registerRemoved(Entity e) {
        if (newObjects.remove(e)) {
            return;
        }
        dirtyObjects.remove(e);
        removedObjects.add(e);
    }

    void commit() {
        db.begin();
        try {
            newObjects.forEach(db::insert);
            dirtyObjects.forEach(db::update);
            removedObjects.forEach(db::delete);
            db.commit();
        } catch (RuntimeException ex) {
            db.rollback();
            throw ex;
        }
        newObjects.clear();
        dirtyObjects.clear();
        removedObjects.clear();
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

struct Entity {
    virtual ~Entity() = default;
    virtual std::string id() const = 0;
};

using EntityPtr = std::shared_ptr<Entity>;

struct Database {
    virtual ~Database() = default;
    virtual void begin() = 0;
    virtual void insert(const EntityPtr& e) = 0;
    virtual void update(const EntityPtr& e) = 0;
    virtual void remove(const EntityPtr& e) = 0;
    virtual void commit() = 0;
    virtual void rollback() = 0;
};

class UnitOfWork {
public:
    explicit UnitOfWork(Database& db) : db_(db) {}

    void registerNew(const EntityPtr& e) {
        newObjects_.push_back(e);
    }

    void registerDirty(const EntityPtr& e) {
        if (!contains(newObjects_, e) && !contains(dirtyObjects_, e)) {
            dirtyObjects_.push_back(e);
        }
    }

    void registerRemoved(const EntityPtr& e) {
        if (erase(newObjects_, e)) {
            return;
        }
        erase(dirtyObjects_, e);
        removedObjects_.push_back(e);
    }

    void commit() {
        db_.begin();
        try {
            for (auto& e : newObjects_) db_.insert(e);
            for (auto& e : dirtyObjects_) db_.update(e);
            for (auto& e : removedObjects_) db_.remove(e);
            db_.commit();
        } catch (...) {
            db_.rollback();
            throw;
        }
        newObjects_.clear();
        dirtyObjects_.clear();
        removedObjects_.clear();
    }

private:
    static bool contains(const std::vector<EntityPtr>& v, const EntityPtr& e) {
        return std::find(v.begin(), v.end(), e) != v.end();
    }

    static bool erase(std::vector<EntityPtr>& v, const EntityPtr& e) {
        auto it = std::find(v.begin(), v.end(), e);
        if (it == v.end()) return false;
        v.erase(it);
        return true;
    }

    Database& db_;
    std::vector<EntityPtr> newObjects_;
    std::vector<EntityPtr> dirtyObjects_;
    std::vector<EntityPtr> removedObjects_;
};

class Order : public Entity {
public:
    Order(std::string id, int quantity) : id_(std::move(id)), quantity_(quantity) {}

    std::string id() const override {
        return id_;
    }

    int quantity() const {
        return quantity_;
    }

private:
    std::string id_;
    int quantity_;
};

class Stock : public Entity {
public:
    Stock(std::string id, int count) : id_(std::move(id)), count_(count) {}

    std::string id() const override {
        return id_;
    }

    int count() const {
        return count_;
    }

    void reduce(int amount) {
        count_ -= amount;
    }

private:
    std::string id_;
    int count_;
};

class Payment : public Entity {
public:
    explicit Payment(std::string id) : id_(std::move(id)) {}

    std::string id() const override {
        return id_;
    }

private:
    std::string id_;
};

class LoggingDatabase : public Database {
public:
    void begin() override {
        std::cout << "BEGIN" << std::endl;
    }

    void insert(const EntityPtr& e) override {
        std::cout << "INSERT " << e->id() << std::endl;
    }

    void update(const EntityPtr& e) override {
        std::cout << "UPDATE " << e->id() << std::endl;
    }

    void remove(const EntityPtr& e) override {
        std::cout << "DELETE " << e->id() << std::endl;
    }

    void commit() override {
        std::cout << "COMMIT" << std::endl;
    }

    void rollback() override {
        std::cout << "ROLLBACK" << std::endl;
    }
};

class OrderService {
public:
    explicit OrderService(Database& db) : db_(db) {}

    void placeOrder(const std::shared_ptr<Order>& order,
                    const std::shared_ptr<Stock>& stock,
                    const std::shared_ptr<Payment>& payment) {
        UnitOfWork uow(db_);
        stock->reduce(order->quantity());
        uow.registerNew(order);
        uow.registerDirty(stock);
        uow.registerNew(payment);
        uow.commit();
    }

private:
    Database& db_;
};

int main() {
    LoggingDatabase db;
    OrderService service(db);
    auto stock = std::make_shared<Stock>("stock-paracetamol", 30);
    auto order = std::make_shared<Order>("order-501", 2);
    auto payment = std::make_shared<Payment>("payment-501");
    service.placeOrder(order, stock, payment);
    std::cout << "Stock left: " << stock->count() << std::endl;
    return 0;
}
```

**python**

```python
class Order:
    def __init__(self, order_id, quantity):
        self.order_id = order_id
        self.quantity = quantity

    def id(self):
        return self.order_id


class Stock:
    def __init__(self, stock_id, count):
        self.stock_id = stock_id
        self.count = count

    def id(self):
        return self.stock_id

    def reduce(self, amount):
        self.count -= amount


class Payment:
    def __init__(self, payment_id):
        self.payment_id = payment_id

    def id(self):
        return self.payment_id


class LoggingDatabase:
    def begin(self):
        print("BEGIN")

    def insert(self, entity):
        print("INSERT " + entity.id())

    def update(self, entity):
        print("UPDATE " + entity.id())

    def delete(self, entity):
        print("DELETE " + entity.id())

    def commit(self):
        print("COMMIT")

    def rollback(self):
        print("ROLLBACK")


class UnitOfWork:
    def __init__(self, db):
        self.db = db
        self.new_objects = []
        self.dirty_objects = []
        self.removed_objects = []

    def register_new(self, entity):
        self.new_objects.append(entity)

    def register_dirty(self, entity):
        if entity not in self.new_objects and entity not in self.dirty_objects:
            self.dirty_objects.append(entity)

    def register_removed(self, entity):
        if entity in self.new_objects:
            self.new_objects.remove(entity)
            return
        if entity in self.dirty_objects:
            self.dirty_objects.remove(entity)
        self.removed_objects.append(entity)

    def commit(self):
        self.db.begin()
        try:
            for entity in self.new_objects:
                self.db.insert(entity)
            for entity in self.dirty_objects:
                self.db.update(entity)
            for entity in self.removed_objects:
                self.db.delete(entity)
            self.db.commit()
        except Exception:
            self.db.rollback()
            raise
        self.new_objects.clear()
        self.dirty_objects.clear()
        self.removed_objects.clear()


class OrderService:
    def __init__(self, db):
        self.db = db

    def place_order(self, order, stock, payment):
        uow = UnitOfWork(self.db)
        stock.reduce(order.quantity)
        uow.register_new(order)
        uow.register_dirty(stock)
        uow.register_new(payment)
        uow.commit()


def main():
    service = OrderService(LoggingDatabase())
    stock = Stock("stock-paracetamol", 30)
    order = Order("order-501", 2)
    payment = Payment("payment-501")
    service.place_order(order, stock, payment)
    print("Stock left: " + str(stock.count))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface Entity
{
    string Id();
}

interface Database
{
    void Begin();
    void Insert(Entity e);
    void Update(Entity e);
    void Delete(Entity e);
    void Commit();
    void Rollback();
}

class Order : Entity
{
    private readonly string id;
    private readonly int quantity;

    public Order(string id, int quantity)
    {
        this.id = id;
        this.quantity = quantity;
    }

    public string Id()
    {
        return id;
    }

    public int Quantity()
    {
        return quantity;
    }
}

class Stock : Entity
{
    private readonly string id;
    private int count;

    public Stock(string id, int count)
    {
        this.id = id;
        this.count = count;
    }

    public string Id()
    {
        return id;
    }

    public int Count()
    {
        return count;
    }

    public void Reduce(int amount)
    {
        count -= amount;
    }
}

class Payment : Entity
{
    private readonly string id;

    public Payment(string id)
    {
        this.id = id;
    }

    public string Id()
    {
        return id;
    }
}

class LoggingDatabase : Database
{
    public void Begin()
    {
        Console.WriteLine("BEGIN");
    }

    public void Insert(Entity e)
    {
        Console.WriteLine("INSERT " + e.Id());
    }

    public void Update(Entity e)
    {
        Console.WriteLine("UPDATE " + e.Id());
    }

    public void Delete(Entity e)
    {
        Console.WriteLine("DELETE " + e.Id());
    }

    public void Commit()
    {
        Console.WriteLine("COMMIT");
    }

    public void Rollback()
    {
        Console.WriteLine("ROLLBACK");
    }
}

class UnitOfWork
{
    private readonly Database db;
    private readonly List<Entity> newObjects = new List<Entity>();
    private readonly List<Entity> dirtyObjects = new List<Entity>();
    private readonly List<Entity> removedObjects = new List<Entity>();

    public UnitOfWork(Database db)
    {
        this.db = db;
    }

    public void RegisterNew(Entity e)
    {
        newObjects.Add(e);
    }

    public void RegisterDirty(Entity e)
    {
        if (!newObjects.Contains(e) && !dirtyObjects.Contains(e))
        {
            dirtyObjects.Add(e);
        }
    }

    public void RegisterRemoved(Entity e)
    {
        if (newObjects.Remove(e))
        {
            return;
        }
        dirtyObjects.Remove(e);
        removedObjects.Add(e);
    }

    public void Commit()
    {
        db.Begin();
        try
        {
            newObjects.ForEach(db.Insert);
            dirtyObjects.ForEach(db.Update);
            removedObjects.ForEach(db.Delete);
            db.Commit();
        }
        catch (Exception)
        {
            db.Rollback();
            throw;
        }
        newObjects.Clear();
        dirtyObjects.Clear();
        removedObjects.Clear();
    }
}

class OrderService
{
    private readonly Database db;

    public OrderService(Database db)
    {
        this.db = db;
    }

    public void PlaceOrder(Order order, Stock stock, Payment payment)
    {
        UnitOfWork uow = new UnitOfWork(db);
        stock.Reduce(order.Quantity());
        uow.RegisterNew(order);
        uow.RegisterDirty(stock);
        uow.RegisterNew(payment);
        uow.Commit();
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new LoggingDatabase());
        Stock stock = new Stock("stock-paracetamol", 30);
        Order order = new Order("order-501", 2);
        Payment payment = new Payment("payment-501");
        service.PlaceOrder(order, stock, payment);
        Console.WriteLine("Stock left: " + stock.Count());
    }
}
```

**go**

```go
package main

import "fmt"

type Entity interface {
	ID() string
}

type Database interface {
	Begin()
	Insert(e Entity) error
	Update(e Entity) error
	Delete(e Entity) error
	Commit() error
	Rollback()
}

type Order struct {
	id       string
	quantity int
}

func NewOrder(id string, quantity int) *Order {
	return &Order{id: id, quantity: quantity}
}

func (o *Order) ID() string {
	return o.id
}

func (o *Order) Quantity() int {
	return o.quantity
}

type Stock struct {
	id    string
	count int
}

func NewStock(id string, count int) *Stock {
	return &Stock{id: id, count: count}
}

func (s *Stock) ID() string {
	return s.id
}

func (s *Stock) Count() int {
	return s.count
}

func (s *Stock) Reduce(amount int) {
	s.count -= amount
}

type Payment struct {
	id string
}

func NewPayment(id string) *Payment {
	return &Payment{id: id}
}

func (p *Payment) ID() string {
	return p.id
}

type LoggingDatabase struct{}

func (d *LoggingDatabase) Begin() {
	fmt.Println("BEGIN")
}

func (d *LoggingDatabase) Insert(e Entity) error {
	fmt.Println("INSERT " + e.ID())
	return nil
}

func (d *LoggingDatabase) Update(e Entity) error {
	fmt.Println("UPDATE " + e.ID())
	return nil
}

func (d *LoggingDatabase) Delete(e Entity) error {
	fmt.Println("DELETE " + e.ID())
	return nil
}

func (d *LoggingDatabase) Commit() error {
	fmt.Println("COMMIT")
	return nil
}

func (d *LoggingDatabase) Rollback() {
	fmt.Println("ROLLBACK")
}

type UnitOfWork struct {
	db             Database
	newObjects     []Entity
	dirtyObjects   []Entity
	removedObjects []Entity
}

func NewUnitOfWork(db Database) *UnitOfWork {
	return &UnitOfWork{db: db}
}

func indexOf(list []Entity, e Entity) int {
	for i, item := range list {
		if item == e {
			return i
		}
	}
	return -1
}

func removeFrom(list []Entity, e Entity) ([]Entity, bool) {
	i := indexOf(list, e)
	if i < 0 {
		return list, false
	}
	return append(list[:i], list[i+1:]...), true
}

func (u *UnitOfWork) RegisterNew(e Entity) {
	u.newObjects = append(u.newObjects, e)
}

func (u *UnitOfWork) RegisterDirty(e Entity) {
	if indexOf(u.newObjects, e) < 0 && indexOf(u.dirtyObjects, e) < 0 {
		u.dirtyObjects = append(u.dirtyObjects, e)
	}
}

func (u *UnitOfWork) RegisterRemoved(e Entity) {
	var removed bool
	u.newObjects, removed = removeFrom(u.newObjects, e)
	if removed {
		return
	}
	u.dirtyObjects, _ = removeFrom(u.dirtyObjects, e)
	u.removedObjects = append(u.removedObjects, e)
}

func (u *UnitOfWork) write() error {
	for _, e := range u.newObjects {
		if err := u.db.Insert(e); err != nil {
			return err
		}
	}
	for _, e := range u.dirtyObjects {
		if err := u.db.Update(e); err != nil {
			return err
		}
	}
	for _, e := range u.removedObjects {
		if err := u.db.Delete(e); err != nil {
			return err
		}
	}
	return u.db.Commit()
}

func (u *UnitOfWork) Commit() error {
	u.db.Begin()
	if err := u.write(); err != nil {
		u.db.Rollback()
		return err
	}
	u.newObjects = nil
	u.dirtyObjects = nil
	u.removedObjects = nil
	return nil
}

type OrderService struct {
	db Database
}

func NewOrderService(db Database) *OrderService {
	return &OrderService{db: db}
}

func (s *OrderService) PlaceOrder(order *Order, stock *Stock, payment *Payment) error {
	uow := NewUnitOfWork(s.db)
	stock.Reduce(order.Quantity())
	uow.RegisterNew(order)
	uow.RegisterDirty(stock)
	uow.RegisterNew(payment)
	return uow.Commit()
}

func main() {
	service := NewOrderService(&LoggingDatabase{})
	stock := NewStock("stock-paracetamol", 30)
	order := NewOrder("order-501", 2)
	payment := NewPayment("payment-501")
	if err := service.PlaceOrder(order, stock, payment); err != nil {
		fmt.Println("Failed: " + err.Error())
	}
	fmt.Printf("Stock left: %d\n", stock.Count())
}
```

![The order service registers a new order and dirty stock and then a new payment and calls commit then the unit of work begins a transaction in the database and inserts the order and payment and updates the stock and when all statements succeed it commits and clears its lists for the next unit](../images/unit-of-work/commit.png)

*One commit call wraps all changes in a single transaction*

The service never calls begin or commit on the database directly. Transaction handling lives in one place. Adding a fourth change such as a loyalty points update only needs one more register call.

---

## 5. Registration Styles

Objects can join the unit of work in different ways.

| Style | How It Works | Trade Off |
|---|---|---|
| Caller registration | The service calls registerNew and registerDirty | Simple but easy to forget a call |
| Object registration | Setters on the entity register it as dirty | Automatic but entities depend on the unit of work |
| Change detection | Take a snapshot at load and compare at commit | No manual calls but uses more memory |

ORMs usually use change detection. Hibernate compares each managed entity with its snapshot during flush. Entity Framework tracks changes inside DbContext. This is why you can change a field and call save without telling the ORM what changed.

---

## 6. Unit of Work and Repository

The two patterns often appear together.

- **Repository:** gives collection like access such as find order by id and add order.
- **Unit of Work:** tracks what those repositories changed and saves it together.
- **Shared unit:** several repositories in one operation share the same unit of work so their changes commit as one.

A common design gives each request one unit of work. The order repository and stock repository both register changes with it. The application service calls commit at the end of the request. The **Repository Pattern** topic explains repositories in detail.

---

## 7. Identity Map

A unit of work usually works with an **identity map**. It remembers every object loaded in the current unit by id.

- Loading order 42 twice returns the same object instead of two copies.
- Changes made through one reference are seen through the other.
- The unit of work never writes two conflicting versions of the same row.

Hibernate calls this the first level cache inside a Session. SQLAlchemy keeps an identity map inside each Session as well.

---

## 8. Transactions and Concurrency

A unit of work groups changes from one operation. It does not stop two operations from clashing.

| Concern | Handled By |
|---|---|
| All or nothing for one operation | The database transaction in commit |
| Two users editing the same row | Optimistic locking with a version column |
| Very long user workflows | Short units of work per step rather than one long transaction |

With optimistic locking each table has a version column. The update statement adds a condition such as where version equals 5 and sets version to 6. If another user already changed the row the update touches zero rows. The unit of work then treats that as a failure and rolls back so the user can reload and try again.

Keep each unit of work short. Holding a transaction open while waiting for a user to click keeps rows locked for minutes. The **Optimistic vs Pessimistic Locking** topic covers version checks.

### 8.1 Side Effects After Commit

Sending an SMS or calling a payment gateway should not happen inside the transaction. If the transaction rolls back the SMS cannot be taken back. Collect such side effects as events during the unit of work and run them only after commit succeeds. The **Transactional Outbox Pattern** topic shows a reliable way to run them.

---

## 9. A Worked Example

Here is the Wardha pharmacy store after the change.

> 💡 **Dry Run**
> 
> - **Order:** 2 strips of a medicine with stock 30.
> - **Register:** new order and new payment and the stock object as dirty after reducing it to 28.
> - **Commit:** begin then insert order then insert payment then update stock then commit.
> - **Failure case:** the payment insert fails on a duplicate reference number. Rollback undoes the order insert and stock stays 30.
> - **Before:** about 140 ghost stock reductions in a month.
> - **After:** zero ghost reductions in three months.
> - **Round trips:** statements are sent in one transaction instead of three separate auto commits.
> - **Code:** transaction calls moved from six service classes into a single place.

| Measure | Save as You Go | Unit of Work |
|---|---|---|
| Partial saves after a crash | Common | None |
| Places with transaction code | Six classes | One class |
| Ghost stock reductions a month | About 140 | Zero |
| Adding a new change to an order | New save call and error handling | One register call |

---

## 10. Real World Examples

Most data frameworks include a unit of work.

| Framework | Unit of Work |
|---|---|
| Hibernate and JPA | Session or EntityManager flushes tracked changes on commit |
| Entity Framework | DbContext tracks entities and SaveChanges writes them in one transaction |
| SQLAlchemy | Session collects changes and commit flushes them |
| Django | transaction.atomic groups saves into one transaction |
| Doctrine for PHP | EntityManager with flush |

---

## 11. Common Mistakes

These mistakes undo the benefits of the pattern.

- **Committing inside loops:** each item becomes its own transaction again.
- **Forgetting to register a change:** the change silently never reaches the database.
- **Very long units of work:** locks are held and memory grows.
- **Sharing one unit across requests or threads:** changes from different users mix.
- **Calling external services inside the transaction:** a slow payment API keeps rows locked.
- **Clearing lists after a failed commit:** the failure becomes hard to inspect.
- **Ignoring the identity map:** two copies of one row overwrite each other.

---

## 12. Questions Interviewers Ask

Unit of Work often comes up in LLD and ORM discussions.

- **What is a unit of work?** An object that tracks changes during an operation and saves them together.
- **Which lists does it keep?** New and dirty and removed objects.
- **Why insert before update and delete?** New rows must exist before others refer to them.
- **What happens if one statement fails?** The whole transaction rolls back.
- **How does it relate to repositories?** Repositories register changes and the unit of work commits them.
- **What is an identity map?** A per unit cache that returns the same object for the same id.
- **How do ORMs detect changes?** Snapshots taken at load are compared at flush.
- **Can threads share a unit of work?** No. Use one per request or operation.

> **Golden Rule**
> 
> Collect every change of one business operation in a unit of work and commit it once. Keep the unit short and never share it across requests.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Purpose | Save related changes together |
| Lists | New and dirty and removed |
| Commit order | Inserts then updates then deletes |
| Failure | Rollback everything |
| New then removed | Drop it entirely |
| Registration | Caller or object or change detection |
| Repository | Registers changes with the unit |
| Identity map | One object per id |
| Scope | One unit per request |
| Concurrency | Use optimistic locking separately |
| ORMs | Hibernate Session and EF DbContext and SQLAlchemy Session |
| Origin | Martin Fowler PoEAA |
