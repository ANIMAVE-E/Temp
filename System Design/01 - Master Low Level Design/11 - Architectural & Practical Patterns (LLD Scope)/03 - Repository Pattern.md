# Repository Pattern

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/repository-pattern

MVC and MVVM both hand data responsibilities to a Model layer, but neither pattern actually says how that Model talks to a database, a file, or a remote service. The **Repository pattern** is exactly that missing piece: a clean boundary between business logic and wherever data actually lives.

---

## 1. Introduction & Why It Matters

Most real applications eventually need to read and write data somewhere: a SQL database, a NoSQL store, a remote API, sometimes even a plain file. The tempting shortcut is to let business logic reach directly into that data source, a service class opens a database connection, builds a query, and parses the result, all inline. It works, right up until you need to change databases, write a unit test, or add caching, and suddenly that same query logic is duplicated in a dozen places.

The **Repository pattern** solves this by putting one clean interface between business logic and the actual data source. Business logic asks the repository for a user, a product, an order, whatever it needs, and never has to know whether that object came from memory, a database, a cache, or a network call. That single decision, exactly where and how data is actually stored, gets pushed into one place, and everywhere else in the codebase gets simpler.

---

## 2. Real-Life Analogy

![You asking a librarian for a book without knowing whether it comes from the shelf, storage, or another branch](../images/repository-pattern/1784889741361-157989154.png)

Walk into a library and ask the librarian for a specific book by title. You do not know, and do not need to know, whether that book is sitting on the shelf two feet away, packed in a storage room in the basement, or being pulled from a sister branch across town. You just ask, and the librarian hands you the book. The **librarian** is doing exactly what a repository does, abstracting away exactly where and how the data is actually retrieved.

![You asking a bank teller for your balance without knowing which ledger or system actually holds it](../images/repository-pattern/1784889743185-829958644.png)

A bank teller works the same way. You ask for your account balance, and the teller tells you the number. You have no idea whether that balance lives in a decades old mainframe ledger, a modern core banking database, or some hybrid of both mid migration. The teller is the interface you interact with, and the actual storage system underneath can change completely without you noticing a thing. A repository plays the exact same role for your code.

---

## 3. Problem It Solves & Definition

![Business logic tightly coupled to a specific database versus business logic calling a repository interface backed by any data source](../images/repository-pattern/1784889744721-712609207.png)

Without a repository, business logic ends up tightly coupled to one specific data source. A UserService that calls a SQL library directly cannot be unit tested without spinning up a real database, cannot be moved to a different database without rewriting every query, and cannot be reused if the same lookup logic is needed somewhere else. The **Repository pattern** solves this by introducing an interface that describes what data operations are needed, find a user, save a user, while hiding exactly how those operations are carried out behind one or more concrete implementations.

> **Definition**
> 
> A repository is an abstraction that mediates between business logic and a data source, exposing a small, focused interface such as findById and save, so that calling code never depends on the specific database, file, or API actually being used underneath.

---

## 4. Key Terminology

- **Repository:** an abstraction that exposes data operations, like findById and save, without exposing how those operations are actually carried out.
- **Repository interface:** the contract, defined purely in terms of what business logic needs, with no mention of SQL, HTTP, or any specific storage technology.
- **Concrete repository:** a specific implementation of that interface, for example one backed by a HashMap, another backed by a real database.
- **Data source:** wherever the data actually lives, a relational database, a NoSQL store, a remote API, or plain memory.
- **Dependency inversion:** business logic depends on the repository interface, never on a concrete class, so the concrete class underneath can change freely.

---

## 5. Visual Diagram

![UserService depending only on the UserRepository interface, with InMemoryUserRepository and SqlUserRepository both implementing it](../images/repository-pattern/1784889746468-444882998.png)

UserService, the business logic, only ever holds a reference typed as UserRepository, the interface. InMemoryUserRepository and SqlUserRepository both implement that same interface, one backed by a HashMap, the other by a real database. UserService never imports either concrete class directly, so either one can be swapped in without touching a single line of business logic.

---

## 6. Syntax & Code Example

A repository interface just lists the operations business logic actually needs, usually something like finding an entity by id and saving one:

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        UserRepository repository = new InMemoryUserRepository();
        repository.save(new User("u1", "Asha"));
        User found = repository.findById("u1");
        System.out.println(found.getName());
    }
}

class User {
    private String id;
    private String name;

    User(String id, String name) {
        this.id = id;
        this.name = name;
    }

    String getId() { return id; }
    String getName() { return name; }
}

interface UserRepository {
    User findById(String id); // WHAT: look up a user, not HOW
    void save(User user); // WHAT: persist a user, not HOW
}

class InMemoryUserRepository implements UserRepository {
    private Map<String, User> store = new HashMap<>();

    public User findById(String id) {
        return store.get(id);
    }

    public void save(User user) {
        store.put(user.getId(), user);
    }
}

```

**python**

```python
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name


class UserRepository:
    def find_by_id(self, user_id):
        raise NotImplementedError

    def save(self, user):
        raise NotImplementedError


class InMemoryUserRepository(UserRepository):
    def __init__(self):
        self.store = {}

    def find_by_id(self, user_id):
        return self.store.get(user_id)

    def save(self, user):
        self.store[user.user_id] = user


if __name__ == "__main__":
    repository = InMemoryUserRepository()
    repository.save(User("u1", "Asha"))
    found = repository.find_by_id("u1")
    print(found.name)
```

**cpp**

```cpp
#include <iostream>
#include <unordered_map>
#include <string>
using namespace std;

class User {
public:
    string id;
    string name;
    User() {}
    User(string id, string name) : id(id), name(name) {}
};

class UserRepository {
public:
    virtual User* findById(string id) = 0;
    virtual void save(User user) = 0;
    virtual ~UserRepository() {}
};

class InMemoryUserRepository : public UserRepository {
private:
    unordered_map<string, User> store;
public:
    User* findById(string id) override {
        auto it = store.find(id);
        if (it == store.end()) return nullptr;
        return &it->second;
    }

    void save(User user) override {
        store[user.id] = user;
    }
};

int main() {
    UserRepository* repository = new InMemoryUserRepository();
    repository->save(User("u1", "Asha"));
    User* found = repository->findById("u1");
    cout << found->name << endl;
    delete repository;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class User
{
    private string id;
    private string name;

    public User(string id, string name)
    {
        this.id = id;
        this.name = name;
    }

    public string GetId() { return id; }
    public string GetName() { return name; }
}

interface IUserRepository
{
    User FindById(string id);
    void Save(User user);
}

class InMemoryUserRepository : IUserRepository
{
    private Dictionary<string, User> store = new Dictionary<string, User>();

    public User FindById(string id)
    {
        User user;
        return store.TryGetValue(id, out user) ? user : null;
    }

    public void Save(User user)
    {
        store[user.GetId()] = user;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        IUserRepository repository = new InMemoryUserRepository();
        repository.Save(new User("u1", "Asha"));
        User found = repository.FindById("u1");
        Console.WriteLine(found.GetName());
    }
}

```

**go**

```go
package main

import "fmt"

type User struct {
	id   string
	name string
}

func NewUser(id, name string) *User {
	return &User{id: id, name: name}
}

func (u *User) GetID() string   { return u.id }
func (u *User) GetName() string { return u.name }

type UserRepository interface {
	FindByID(id string) *User
	Save(user *User)
}

type InMemoryUserRepository struct {
	store map[string]*User
}

func NewInMemoryUserRepository() *InMemoryUserRepository {
	return &InMemoryUserRepository{store: make(map[string]*User)}
}

func (r *InMemoryUserRepository) FindByID(id string) *User {
	return r.store[id]
}

func (r *InMemoryUserRepository) Save(user *User) {
	r.store[user.GetID()] = user
}

func main() {
	var repository UserRepository = NewInMemoryUserRepository()
	repository.Save(NewUser("u1", "Asha"))
	found := repository.FindByID("u1")
	fmt.Println(found.GetName())
}

```

This fuller example builds a UserRepository interface, an InMemoryUserRepository backed by a HashMap, a SqlUserRepository standing in for a real database, and a UserService that depends only on the interface, then swaps the implementation with zero changes to UserService itself:

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        // Wired with the in memory implementation, useful for tests and local runs
        UserService serviceWithMemory = new UserService(new InMemoryUserRepository());
        serviceWithMemory.registerUser("u1", "Asha");
        System.out.println(serviceWithMemory.greetUser("u1"));

        // Same UserService class, swapped to a database backed implementation.
        // Not one line inside UserService changed.
        UserService serviceWithSql = new UserService(new SqlUserRepository());
        serviceWithSql.registerUser("u2", "Raj");
        System.out.println(serviceWithSql.greetUser("u2"));
    }
}

// The domain model, plain data, no data access logic here
class User {
    private String id;
    private String name;

    User(String id, String name) {
        this.id = id;
        this.name = name;
    }

    String getId() { return id; }
    String getName() { return name; }
}

// The contract. Business logic only ever depends on this interface.
interface UserRepository {
    User findById(String id);
    void save(User user);
}

// Implementation 1: a fast, disposable HashMap backed store, perfect for tests
class InMemoryUserRepository implements UserRepository {
    private Map<String, User> store = new HashMap<>();

    public User findById(String id) {
        return store.get(id);
    }

    public void save(User user) {
        store.put(user.getId(), user);
    }
}

// Implementation 2: stands in for a real, production database backed store
class SqlUserRepository implements UserRepository {
    // In a real system this would be a JDBC connection or an ORM session
    private Map<String, User> simulatedTable = new HashMap<>();

    public User findById(String id) {
        System.out.println("Running SQL: SELECT * FROM users WHERE id = " + id);
        return simulatedTable.get(id);
    }

    public void save(User user) {
        System.out.println("Running SQL: INSERT INTO users VALUES (" + user.getId() + ")");
        simulatedTable.put(user.getId(), user);
    }
}

// Business logic. Notice it only ever mentions UserRepository, never a concrete class.
class UserService {
    private UserRepository userRepository;

    UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    void registerUser(String id, String name) {
        userRepository.save(new User(id, name));
    }

    String greetUser(String id) {
        User user = userRepository.findById(id);
        return "Welcome back, " + user.getName();
    }
}

```

**python**

```python
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name


class UserRepository:
    # The contract. Business logic only ever depends on this interface.
    def find_by_id(self, user_id):
        raise NotImplementedError

    def save(self, user):
        raise NotImplementedError


class InMemoryUserRepository(UserRepository):
    # A fast, disposable dict backed store, perfect for tests
    def __init__(self):
        self.store = {}

    def find_by_id(self, user_id):
        return self.store.get(user_id)

    def save(self, user):
        self.store[user.user_id] = user


class SqlUserRepository(UserRepository):
    # Stands in for a real, production database backed store
    def __init__(self):
        # In a real system this would be a database connection or an ORM session
        self.simulated_table = {}

    def find_by_id(self, user_id):
        print(f"Running SQL: SELECT * FROM users WHERE id = {user_id}")
        return self.simulated_table.get(user_id)

    def save(self, user):
        print(f"Running SQL: INSERT INTO users VALUES ({user.user_id})")
        self.simulated_table[user.user_id] = user


class UserService:
    # Business logic. Notice it only ever mentions UserRepository, never a concrete class.
    def __init__(self, user_repository):
        self.user_repository = user_repository

    def register_user(self, user_id, name):
        self.user_repository.save(User(user_id, name))

    def greet_user(self, user_id):
        user = self.user_repository.find_by_id(user_id)
        return f"Welcome back, {user.name}"


if __name__ == "__main__":
    # Wired with the in memory implementation, useful for tests and local runs
    service_with_memory = UserService(InMemoryUserRepository())
    service_with_memory.register_user("u1", "Asha")
    print(service_with_memory.greet_user("u1"))

    # Same UserService class, swapped to a database backed implementation.
    # Not one line inside UserService changed.
    service_with_sql = UserService(SqlUserRepository())
    service_with_sql.register_user("u2", "Raj")
    print(service_with_sql.greet_user("u2"))
```

**cpp**

```cpp
#include <iostream>
#include <unordered_map>
#include <string>
using namespace std;

// The domain model, plain data, no data access logic here
class User {
public:
    string id;
    string name;
    User() {}
    User(string id, string name) : id(id), name(name) {}
};

// The contract. Business logic only ever depends on this interface.
class UserRepository {
public:
    virtual User* findById(string id) = 0;
    virtual void save(User user) = 0;
    virtual ~UserRepository() {}
};

// Implementation 1: a fast, disposable HashMap backed store, perfect for tests
class InMemoryUserRepository : public UserRepository {
private:
    unordered_map<string, User> store;
public:
    User* findById(string id) override {
        auto it = store.find(id);
        if (it == store.end()) return nullptr;
        return &it->second;
    }

    void save(User user) override {
        store[user.id] = user;
    }
};

// Implementation 2: stands in for a real, production database backed store
class SqlUserRepository : public UserRepository {
private:
    // In a real system this would be a database connection or an ORM session
    unordered_map<string, User> simulatedTable;
public:
    User* findById(string id) override {
        cout << "Running SQL: SELECT * FROM users WHERE id = " << id << endl;
        auto it = simulatedTable.find(id);
        if (it == simulatedTable.end()) return nullptr;
        return &it->second;
    }

    void save(User user) override {
        cout << "Running SQL: INSERT INTO users VALUES (" << user.id << ")" << endl;
        simulatedTable[user.id] = user;
    }
};

// Business logic. Notice it only ever mentions UserRepository, never a concrete class.
class UserService {
private:
    UserRepository* userRepository;
public:
    UserService(UserRepository* userRepository) : userRepository(userRepository) {}

    void registerUser(string id, string name) {
        userRepository->save(User(id, name));
    }

    string greetUser(string id) {
        User* user = userRepository->findById(id);
        return "Welcome back, " + user->name;
    }
};

int main() {
    // Wired with the in memory implementation, useful for tests and local runs
    InMemoryUserRepository inMemoryRepo;
    UserService serviceWithMemory(&inMemoryRepo);
    serviceWithMemory.registerUser("u1", "Asha");
    cout << serviceWithMemory.greetUser("u1") << endl;

    // Same UserService class, swapped to a database backed implementation.
    // Not one line inside UserService changed.
    SqlUserRepository sqlRepo;
    UserService serviceWithSql(&sqlRepo);
    serviceWithSql.registerUser("u2", "Raj");
    cout << serviceWithSql.greetUser("u2") << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class User
{
    private string id;
    private string name;

    public User(string id, string name)
    {
        this.id = id;
        this.name = name;
    }

    public string GetId() { return id; }
    public string GetName() { return name; }
}

interface IUserRepository
{
    User FindById(string id);
    void Save(User user);
}

class InMemoryUserRepository : IUserRepository
{
    private Dictionary<string, User> store = new Dictionary<string, User>();

    public User FindById(string id)
    {
        User user;
        return store.TryGetValue(id, out user) ? user : null;
    }

    public void Save(User user)
    {
        store[user.GetId()] = user;
    }
}

class SqlUserRepository : IUserRepository
{
    private Dictionary<string, User> simulatedTable = new Dictionary<string, User>();

    public User FindById(string id)
    {
        Console.WriteLine("Running SQL: SELECT * FROM users WHERE id = " + id);
        User user;
        return simulatedTable.TryGetValue(id, out user) ? user : null;
    }

    public void Save(User user)
    {
        Console.WriteLine("Running SQL: INSERT INTO users VALUES (" + user.GetId() + ")");
        simulatedTable[user.GetId()] = user;
    }
}

class UserService
{
    private IUserRepository userRepository;

    public UserService(IUserRepository userRepository)
    {
        this.userRepository = userRepository;
    }

    public void RegisterUser(string id, string name)
    {
        userRepository.Save(new User(id, name));
    }

    public string GreetUser(string id)
    {
        User user = userRepository.FindById(id);
        return "Welcome back, " + user.GetName();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        UserService serviceWithMemory = new UserService(new InMemoryUserRepository());
        serviceWithMemory.RegisterUser("u1", "Asha");
        Console.WriteLine(serviceWithMemory.GreetUser("u1"));

        UserService serviceWithSql = new UserService(new SqlUserRepository());
        serviceWithSql.RegisterUser("u2", "Raj");
        Console.WriteLine(serviceWithSql.GreetUser("u2"));
    }
}

```

**go**

```go
package main

import "fmt"

type User struct {
	id   string
	name string
}

func NewUser(id, name string) *User {
	return &User{id: id, name: name}
}

func (u *User) GetID() string   { return u.id }
func (u *User) GetName() string { return u.name }

type UserRepository interface {
	FindByID(id string) *User
	Save(user *User)
}

type InMemoryUserRepository struct {
	store map[string]*User
}

func NewInMemoryUserRepository() *InMemoryUserRepository {
	return &InMemoryUserRepository{store: make(map[string]*User)}
}

func (r *InMemoryUserRepository) FindByID(id string) *User {
	return r.store[id]
}

func (r *InMemoryUserRepository) Save(user *User) {
	r.store[user.GetID()] = user
}

type SqlUserRepository struct {
	simulatedTable map[string]*User
}

func NewSqlUserRepository() *SqlUserRepository {
	return &SqlUserRepository{simulatedTable: make(map[string]*User)}
}

func (r *SqlUserRepository) FindByID(id string) *User {
	fmt.Println("Running SQL: SELECT * FROM users WHERE id = " + id)
	return r.simulatedTable[id]
}

func (r *SqlUserRepository) Save(user *User) {
	fmt.Println("Running SQL: INSERT INTO users VALUES (" + user.GetID() + ")")
	r.simulatedTable[user.GetID()] = user
}

type UserService struct {
	userRepository UserRepository
}

func NewUserService(userRepository UserRepository) *UserService {
	return &UserService{userRepository: userRepository}
}

func (s *UserService) RegisterUser(id, name string) {
	s.userRepository.Save(NewUser(id, name))
}

func (s *UserService) GreetUser(id string) string {
	user := s.userRepository.FindByID(id)
	return "Welcome back, " + user.GetName()
}

func main() {
	serviceWithMemory := NewUserService(NewInMemoryUserRepository())
	serviceWithMemory.RegisterUser("u1", "Asha")
	fmt.Println(serviceWithMemory.GreetUser("u1"))

	serviceWithSql := NewUserService(NewSqlUserRepository())
	serviceWithSql.RegisterUser("u2", "Raj")
	fmt.Println(serviceWithSql.GreetUser("u2"))
}

```

---

## 7. Code Breakdown

- **interface UserRepository** declares findById and save with no mention of HashMap, SQL, or any storage detail, purely what business logic needs.
- **InMemoryUserRepository** implements that interface using a plain HashMap, ideal for tests since nothing ever touches a real database.
- **SqlUserRepository** implements the exact same interface, but its methods, in a real system, would run actual SQL statements against a real database connection.
- **UserService** holds a field typed as UserRepository, never as InMemoryUserRepository or SqlUserRepository specifically, which is why swapping the implementation inside main required editing nothing inside UserService.

---

## 8. Dry Run & Runtime Wiring

![A call on the UserRepository reference resolving at runtime to whichever concrete implementation was actually injected](../images/repository-pattern/1784889748071-328174183.png)

Here is what actually happens when serviceWithMemory and serviceWithSql each handle a call:

| Step | Call | What runs |
|---|---|---|
| 1 | serviceWithMemory.registerUser("u1", "Asha") | UserService.registerUser calls userRepository.save, resolved at runtime to InMemoryUserRepository.save, and the entry goes straight into a HashMap |
| 2 | serviceWithMemory.greetUser("u1") | resolved to InMemoryUserRepository.findById, reading straight out of that same HashMap |
| 3 | serviceWithSql.registerUser("u2", "Raj") | resolved to SqlUserRepository.save, which prints a simulated INSERT statement |
| 4 | serviceWithSql.greetUser("u2") | resolved to SqlUserRepository.findById, which prints a simulated SELECT statement |

---

## 9. Behind the Scenes (Dependency Direction)

![Application startup choosing a concrete repository and injecting it, while business logic only ever sees the interface](../images/repository-pattern/1784889749435-632529201.png)

The reason swapping implementations works so cleanly comes down to which direction the dependency points.

---

### 9.1 Depending on Abstractions, Not Concrete Classes

UserService's constructor accepts a UserRepository, the interface type, never InMemoryUserRepository or SqlUserRepository by name. That single choice means UserService's compiled code has no idea which concrete class it will actually receive, and genuinely cannot, since Java, Python, and C++ all resolve userRepository.save at runtime to whichever concrete object was actually passed in.

---

### 9.2 Deciding the Concrete Class at Startup

Something still has to pick InMemoryUserRepository or SqlUserRepository eventually, that decision just moves to one place: wherever the object gets constructed, main in this example, or a dedicated wiring step in a larger application. Everywhere else in the codebase only ever sees the interface.

---

## 10. Real-World Use Cases & Industry Examples

![Different domain specific repositories each hiding a different underlying data source](../images/repository-pattern/1784889750823-131804327.png)

- **E commerce:** a ProductRepository lets checkout logic look up prices and stock without caring whether the catalog lives in Postgres, a search index, or a cache.
- **Banking:** an AccountRepository lets a transfer service read and update balances without knowing whether the ledger sits on a mainframe or a modern core banking platform.
- **Social Media:** a PostRepository lets a feed service fetch posts without caring whether they come from a database, a content delivery cache, or a search cluster.
- **Gaming:** a PlayerRepository lets game logic load and save player progress whether that save data sits in local storage, a cloud save service, or a relational database.

This same idea is baked directly into some of the most widely used tools in the Java ecosystem:

![Spring Data JPA generating a real database backed implementation from a plain repository interface](../images/repository-pattern/1784889752204-837833445.png)

**Spring Data JPA** lets you declare a repository as a plain interface, for example an interface extending JpaRepository, and the framework generates a real, database backed implementation for you automatically at startup. Application code only ever calls methods on that interface, exactly the same idea as UserRepository, just with the concrete implementation generated instead of hand written.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Business logic can be unit tested with a fast in memory implementation, no real database required. | Introduces an extra interface and implementation class for every entity, more files to maintain. |
| The underlying data source can change, a different database, added caching, without touching business logic. | A poorly designed repository interface can leak storage specific details anyway, if not written carefully. |
| One place in the codebase to look for how data access actually happens. | For very small projects, a full repository layer can feel like unnecessary ceremony. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Leaking storage specific details into the interface, like a method named findByRawSqlFragment, which forces every implementation to understand SQL.
- Making the interface too broad, cramming in query building options meant for one specific database technology.
- Instantiating a concrete repository class directly inside business logic instead of depending on the interface, quietly reintroducing the same coupling the pattern was meant to remove.
- Skipping an in memory implementation entirely and assuming a repository interface alone makes code testable, the interface only helps once a lightweight implementation actually exists.

### 12.2 Best Practices

- Name repository methods after what business logic needs, findById, save, findByEmail, never after how a specific database performs the lookup.
- Always keep at least one lightweight implementation, in memory or fake, around specifically for fast unit tests.
- Construct the concrete repository in exactly one place, a composition root or startup wiring step, and pass it in everywhere else.
- Keep one repository per aggregate or entity type instead of one giant repository covering the entire database.

---

## 13. Key Takeaways & Cheat Sheet

- A repository is an abstraction that hides exactly where and how data is stored behind a small, focused interface.
- Business logic depends only on the repository interface, never on a concrete implementation, which is what makes swapping data sources possible.
- An in memory implementation backed by a HashMap makes business logic fast and easy to unit test, without a real database.
- A production implementation can talk to a real database, a remote API, or anything else, as long as it honors the same interface.

| Aspect | Without Repository | With Repository |
|---|---|---|
| Where queries live | Scattered across services and controllers | Isolated inside one or more repository implementations |
| Testing business logic | Requires a real, running database | Swap in a HashMap backed fake implementation |
| Changing data source | Rewrite every place a query was written | Write one new implementation of the same interface |
| Coupling | Business logic knows the specific database | Business logic knows only the repository interface |

> **Interview tip**
> 
> If asked why a repository interface is better than calling a database library directly, the fastest correct answer is that it inverts the dependency: business logic depends on an interface it owns, and the concrete database specific code depends on that interface too, which is exactly what makes the implementation swappable and business logic unit testable without a real database.
