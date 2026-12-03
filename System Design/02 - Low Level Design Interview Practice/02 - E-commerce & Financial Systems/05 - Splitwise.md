# Splitwise

*Low Level Design Interview Practice › E-commerce & Financial Systems*

Difficulty: **N/A** · Asked: **High** · Companies: Splitwise, Uber, Google · Full Access

Source: https://algorithmxlr8.io/lld-problems/splitwise

## Content

## 1. Problem Statement

Design the core expense-sharing engine behind a **Splitwise-style group expense tracker**. Friends add shared expenses to a group (a paid dinner, a taxi, movie tickets) that get split among some or all of the group's members, and the system tracks every member's **running net balance**. The distinguishing challenge, and the single most common Splitwise interview question, is **debt simplification**: rather than making everyone pay back every individual expense one at a time, the system nets everyone's balances against each other and produces the smallest practical set of payments to settle the whole group up.- **Actors:** User (adds expenses, wants to settle up), SplitwiseService (the core orchestrator).
- **Scope:** group membership, equal and exact expense splitting, per-member net balance tracking, and greedy debt simplification.

The distinguishing mechanic is debt simplification: a greedy algorithm that repeatedly matches the group's largest creditor against its largest debtor, collapsing what could be many pairwise IOUs into a minimal set of settlement transactions.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Create a group:** a set of users who will share expenses together.
- **Add an equal-split expense:** one member pays, and the amount divides evenly among a chosen set of participants.
- **Add an exact-split expense:** one member pays, and the caller supplies exactly how much each participant owes, which must sum to the total.
- **Track net balances:** every group member has a running balance, positive if the group owes them money, negative if they owe the group.
- **Simplify debts:** compute the smallest practical set of settlement transactions that would bring every member's balance to zero.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/splitwise/1784923672924-489391575.png)

- **Scalability:** supporting large groups with many expenses must not require touching existing split logic.
- **Extensibility:** a new split type (percentage-based, share-based) should plug in without rewriting the service.
- **Maintainability:** split rules, notification, and id creation are isolated in their own classes.
- **Performance:** simplifying debts for a group of n members runs in roughly O(n log n), dominated by repeatedly finding the current largest creditor and debtor.
- **Thread safety:** two expenses added to the same group concurrently must never both compute balance updates from the same stale snapshot.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Is the greedy largest-creditor-versus-largest-debtor pairing acceptable, or does the interviewer want the mathematically optimal minimum number of transactions, which is a harder, NP-hard problem in general?
- Can an expense be edited or deleted after it is added, and how should that affect already-computed balances?
- Should percentage-based or share-based (unequal weight) splits be supported alongside equal and exact splits?
- Should settlements themselves be recorded as a special kind of expense once a payment is actually made?
- Is multi-currency support needed, or is a single currency assumed per group?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- The greedy largest-creditor-versus-largest-debtor pairing is used for debt simplification. It is a well-known, practical heuristic that substantially reduces the number of transactions, though it is not formally guaranteed to be the mathematically optimal minimum in every possible case.
- Expense editing and deletion are out of scope; expenses are treated as immutable once added.
- Only equal and exact splits are modeled; percentage and share-based splits are noted as a follow-up extension.
- A single currency is assumed per group; multi-currency conversion is out of scope.
- A user must already be a group member to participate in or pay for an expense in that group.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/splitwise/1784923674643-212112406.png)

- **User:** a person who can belong to groups and participate in expenses.
- **Group:** a set of members sharing expenses, tracking each member's net balance.
- **Expense:** one shared cost, who paid it, and how it splits among participants.
- **Settlement:** one payment from a debtor to a creditor, produced by debt simplification.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/splitwise/1784923676044-619516711.png)

- **Group to User** is many-to-many through membership.
- **Group to Expense** is one-to-many.
- **Expense to Group balances** is a side-effect relationship: adding an expense mutates the net balance of every participant plus the payer.
- **Group to Settlement** is a derived, on-demand relationship produced only when simplifyDebts is called.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/splitwise/1784923689958-909220696.png)

---

## 9. Design Patterns Used

Three patterns keep split rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Split Rules)

**Why needed:** an equal split and an exact split fundamentally disagree on how to divide an amount, evenly versus caller-supplied and validated, and that decision genuinely varies per expense.

![](../images/splitwise/1784923677651-618122722.png)

**Why it is the best fit:** a new split type (percentage-based, share-based) is a new strategy implementation, with zero changes to the core balance-update logic in SplitwiseService. **What it solves:** it isolates split-calculation rules from the shared, stable balance-tracking algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** an expense being added, rejected, or a settlement being computed are all events a real expense-sharing app would want to react to (push notifications, activity feeds).

![](../images/splitwise/1784923679320-809655525.png)

**Why it is the best fit:** SplitwiseService does not need to know who is listening. **What it solves:** it decouples the core expense workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** expense id generation should not be scattered across calling code.

![](../images/splitwise/1784923681711-97551.png)

**Why it is the best fit:** every expense is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **User:** attributes userId, name; responsibility: identify one person across groups.
- **Group:** attributes groupId, name, memberIds, netBalances; responsibility: track membership and running balances for one group.
- **Expense:** attributes expenseId, groupId, paidBy, amount, splits, description; responsibility: represent one shared cost and how it divides.
- **Settlement:** attributes fromUserId, toUserId, amount; responsibility: represent one payment needed to net a debtor against a creditor.
- **SplitwiseService:** the orchestrator; responsibility: validate and add expenses, maintain balances, and run debt simplification.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/splitwise/1784923683277-673772143.png)

- **SplitStrategy:** computeSplits(amount, participants, exactAmounts): abstracts away exactly how an expense divides among its participants.
- **ExpenseObserver:** onExpenseAdded / onExpenseRejected / onSettlementComputed: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover an **equal-split expense**, an **exact-split expense**, and **debt simplification** across the whole group.

### 12.1 Equal-Split Expense

![](../images/splitwise/1784923691923-513132292.png)

### 12.2 Exact-Split Expense

![](../images/splitwise/1784923693719-455443278.png)

### 12.3 Debt Simplification

![](../images/splitwise/1784923695292-2194162.png)

---

## 13. Important Workflows

The **add-expense-then-simplify workflow**, alongside its rejection branches, looks like this:

![](../images/splitwise/1784923684845-306604491.png)

- **Happy path, equal split:** add expense → all participants are members → equal shares computed → payer credited, each participant debited their share.
- **Happy path, exact split:** add expense → all participants are members → exact amounts sum to the total → payer credited, each participant debited their supplied share.
- **Rejection paths:** add expense → a participant is not a group member, or split amounts do not sum to the total, or the amount is not positive → rejected before any balance changes.
- **Simplification:** once balances exist, repeatedly settle the current largest creditor against the current largest debtor until every balance reaches zero.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **addExpense(groupId, paidBy, amount, participants, strategy, exactAmounts):** validates and applies one shared expense to the group's balances.
- **simplifyDebts(groupId):** returns the minimal-effort list of settlement transactions to zero out every member's balance.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/splitwise/1784923686571-146216485.png)

- **InvalidSplitException:** exact split amounts do not sum to the expense total.
- **UserNotInGroupException:** a participant or payer is not a member of the group.
- **InvalidExpenseException:** a non-positive expense amount was supplied.

---

## 16. Concurrency Considerations

The **critical race** is two expenses added to the same group at nearly the same moment.

![](../images/splitwise/1784923688357-801893908.png)

Synchronizing the balance-update step per group ensures two concurrent expenses can never both compute their updates from the same stale balance snapshot, which would otherwise silently drop one expense's effect.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new split type (percentage-based, share-weighted) is a new SplitStrategy implementation.
- A new notification channel (push notification, activity feed entry) is a new ExpenseObserver implementation.
- Recording an actual settlement payment can be added as a new expense-like record that reduces both parties' balances without going through the split logic.
- Multi-currency support can be layered on by attaching a currency to each group and converting at the point balances are compared.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Group tracks membership and balances, SplitStrategy decides split rules, ExpenseObserver reacts to events, each for one reason to change.
- **Open/Closed:** new split types or notification behavior extends via new classes, not edits to SplitwiseService.
- **Liskov Substitution:** any SplitStrategy or ExpenseObserver implementation can replace another without breaking the service.
- **Interface Segregation:** ExpenseObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** SplitwiseService depends on the SplitStrategy and ExpenseObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- An expense where the payer is also a participant only nets the payer's own share against what they paid, rather than crediting the full amount and separately debiting their share as two unrelated numbers.
- A group where every member's balance is already zero produces an empty settlement list from simplifyDebts, not an error.
- An exact split whose amounts sum to the total within floating point tolerance (not requiring bit-for-bit equality) is accepted, since real currency amounts often involve rounding.
- A participant appearing twice in the same expense's participant list is treated as a single share, not double-counted.

---

## 20. Complexity Analysis

- **addExpense:** O(k) where k is the number of participants in the expense.
- **simplifyDebts:** O(n log n) for n group members, dominated by repeatedly extracting the current largest creditor and debtor.
- **Space:** O(users + groups + expenses) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/splitwise/1784923698212-306528357.png)

- GroupMember stores the running netBalance per user per group, avoiding a full replay of every expense on each balance read.
- ExpenseSplit is a separate table since one expense can have many participant shares, a genuine one-to-many relationship.

---

## 22. Improvements & Follow-Up Questions

- Support percentage-based and share-weighted splits as additional SplitStrategy implementations.
- Record actual settlement payments once made, so simplifyDebts reflects real-world partial progress.
- Support expense editing and deletion with correct balance reversal.
- Explore a more computationally expensive but provably optimal minimum-transaction algorithm for very small, high-value groups where minimizing transaction count matters more than raw performance.

---

## Complete Code Implementation

User, Group, Expense, Settlement, and ExpenseIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        User alice = new User("U1", "Alice");
        User bob = new User("U2", "Bob");
        Group trip = new Group("G1", "Trip");
        trip.addMember(alice.getUserId());
        trip.addMember(bob.getUserId());
        trip.adjustBalance(alice.getUserId(), 50.0);
        trip.adjustBalance(bob.getUserId(), -50.0);
        System.out.println(alice.getName() + " balance: " + trip.getBalance(alice.getUserId()));
        System.out.println(bob.getName() + " balance: " + trip.getBalance(bob.getUserId()));
        System.out.println("U2 is member: " + trip.isMember("U2"));
        System.out.println("U3 is member: " + trip.isMember("U3"));

        ExpenseIdFactory factory = new ExpenseIdFactory();
        java.util.Map<String, Double> splits = new java.util.HashMap<>();
        splits.put("U1", 50.0);
        splits.put("U2", 50.0);
        Expense dinner = new Expense(factory.nextExpenseId(), "G1", "U1", 100.0, splits, "Dinner");
        System.out.println(dinner.getExpenseId() + " paid by " + dinner.getPaidBy() + " amount " + dinner.getAmount() + " split among " + dinner.getSplits().size());
        System.out.println("Next id: " + factory.nextExpenseId());

        Settlement settlement = new Settlement("U2", "U1", 50.0);
        System.out.println(settlement.getFromUserId() + " pays " + settlement.getToUserId() + " amount " + settlement.getAmount());
    }
}

// A person who can belong to groups and share expenses.
class User {
    private final String userId; // unique id
    private final String name;     // display name

    public User(String userId, String name) {
        this.userId = userId; // store id
        this.name = name;       // store name
    }

    public String getUserId() { return userId; } // id getter
    public String getName() { return name; }        // name getter
}

// A set of members sharing expenses, tracking each member's running net balance.
class Group {
    private final String groupId;                                              // unique id
    private final String name;                                                    // display name
    private final java.util.Set<String> memberIds = new java.util.HashSet<>();      // who belongs here
    private final java.util.Map<String, Double> netBalances = new java.util.HashMap<>(); // userId -> net balance

    public Group(String groupId, String name) {
        this.groupId = groupId; // store id
        this.name = name;         // store name
    }

    public String getGroupId() { return groupId; }               // id getter
    public void addMember(String userId) {                          // register a member
        memberIds.add(userId);                                          // add to membership set
        netBalances.putIfAbsent(userId, 0.0);                             // start at zero balance
    }
    public boolean isMember(String userId) { return memberIds.contains(userId); } // membership check
    public java.util.Set<String> getMemberIds() { return memberIds; }              // full member set
    public double getBalance(String userId) { return netBalances.getOrDefault(userId, 0.0); } // balance getter
    public void adjustBalance(String userId, double amount) { netBalances.merge(userId, amount, Double::sum); } // add or subtract balance
}

// One shared cost, who paid it, and how it splits among participants.
class Expense {
    private final String expenseId;                    // unique id, e.g. EXP1
    private final String groupId;                         // which group this belongs to
    private final String paidBy;                             // who paid the full amount
    private final double amount;                                // total expense amount
    private final java.util.Map<String, Double> splits;           // userId -> their share
    private final String description;                                // human readable label

    public Expense(String expenseId, String groupId, String paidBy, double amount, java.util.Map<String, Double> splits, String description) {
        this.expenseId = expenseId;     // store id
        this.groupId = groupId;           // store group
        this.paidBy = paidBy;               // store payer
        this.amount = amount;                 // store total
        this.splits = splits;                   // store per participant shares
        this.description = description;           // store label
    }

    public String getExpenseId() { return expenseId; } // id getter
    public String getPaidBy() { return paidBy; }          // payer getter
    public double getAmount() { return amount; }             // amount getter
    public java.util.Map<String, Double> getSplits() { return splits; } // splits getter
}

// One payment from a debtor to a creditor, produced by debt simplification.
class Settlement {
    private final String fromUserId; // who pays
    private final String toUserId;     // who receives
    private final double amount;         // how much changes hands

    public Settlement(String fromUserId, String toUserId, double amount) {
        this.fromUserId = fromUserId; // store payer
        this.toUserId = toUserId;       // store receiver
        this.amount = amount;             // store amount
    }

    public String getFromUserId() { return fromUserId; } // payer getter
    public String getToUserId() { return toUserId; }        // receiver getter
    public double getAmount() { return amount; }               // amount getter
}

// Creates sequential, correctly-prefixed ids for expenses.
class ExpenseIdFactory {
    private int expenseCounter = 0; // running id counter

    public String nextExpenseId() {
        expenseCounter++;                 // bump id counter
        return "EXP" + expenseCounter;       // e.g. EXP1
    }
}
```

**python**

```python
# A person who can belong to groups and share expenses.
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id  # unique id
        self.name = name          # display name

# A set of members sharing expenses, tracking each member's running net balance.
class Group:
    def __init__(self, group_id, name):
        self.group_id = group_id  # unique id
        self.name = name             # display name
        self.member_ids = set()        # who belongs here
        self.net_balances = {}           # userId -> net balance

    def add_member(self, user_id):
        self.member_ids.add(user_id)                # register a member
        if user_id not in self.net_balances:
            self.net_balances[user_id] = 0.0  # start at zero balance

    def is_member(self, user_id):
        return user_id in self.member_ids  # membership check

    def get_balance(self, user_id):
        return self.net_balances.get(user_id, 0.0)  # balance getter

    def adjust_balance(self, user_id, amount):
        self.net_balances[user_id] = self.net_balances.get(user_id, 0.0) + amount  # add or subtract balance

# One shared cost, who paid it, and how it splits among participants.
class Expense:
    def __init__(self, expense_id, group_id, paid_by, amount, splits, description):
        self.expense_id = expense_id      # unique id, e.g. EXP1
        self.group_id = group_id            # which group this belongs to
        self.paid_by = paid_by                # who paid the full amount
        self.amount = amount                    # total expense amount
        self.splits = splits                      # userId -> their share
        self.description = description              # human readable label

# One payment from a debtor to a creditor, produced by debt simplification.
class Settlement:
    def __init__(self, from_user_id, to_user_id, amount):
        self.from_user_id = from_user_id  # who pays
        self.to_user_id = to_user_id        # who receives
        self.amount = amount                   # how much changes hands

# Creates sequential, correctly-prefixed ids for expenses.
class ExpenseIdFactory:
    def __init__(self):
        self.expense_counter = 0  # running id counter

    def next_expense_id(self):
        self.expense_counter += 1  # bump id counter
        return f"EXP{self.expense_counter}"  # e.g. EXP1


def main():
    alice = User("U1", "Alice")
    bob = User("U2", "Bob")
    trip = Group("G1", "Trip")
    trip.add_member(alice.user_id)
    trip.add_member(bob.user_id)
    trip.adjust_balance(alice.user_id, 50.0)
    trip.adjust_balance(bob.user_id, -50.0)
    print(f"{alice.name} balance: {trip.get_balance(alice.user_id)}")
    print(f"{bob.name} balance: {trip.get_balance(bob.user_id)}")
    print(f"U2 is member: {str(trip.is_member('U2')).lower()}")
    print(f"U3 is member: {str(trip.is_member('U3')).lower()}")

    factory = ExpenseIdFactory()
    splits = {"U1": 50.0, "U2": 50.0}
    dinner = Expense(factory.next_expense_id(), "G1", "U1", 100.0, splits, "Dinner")
    print(f"{dinner.expense_id} paid by {dinner.paid_by} amount {dinner.amount} split among {len(dinner.splits)}")
    print(f"Next id: {factory.next_expense_id()}")

    settlement = Settlement("U2", "U1", 50.0)
    print(f"{settlement.from_user_id} pays {settlement.to_user_id} amount {settlement.amount}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <string>
#include <set>
#include <map>
#include <iostream>
#include <cstdio>
#include <cmath>
#include <cstdlib>
using namespace std;

// A person who can belong to groups and share expenses.
class User {
public:
    string userId; // unique id
    string name;     // display name

    User() {}
    User(string id, string n) : userId(id), name(n) {}
    // constructor stores id and name
};

// A set of members sharing expenses, tracking each member's running net balance.
class Group {
public:
    string groupId;               // unique id
    string name;                     // display name
    set<string> memberIds;              // who belongs here
    map<string, double> netBalances;       // userId -> net balance

    Group() {}
    Group(string id, string n) : groupId(id), name(n) {}
    // constructor stores id and name

    void addMember(string userId) {                       // register a member
        memberIds.insert(userId);                             // add to membership set
        if (netBalances.find(userId) == netBalances.end()) netBalances[userId] = 0.0; // start at zero balance
    }
    bool isMember(string userId) { return memberIds.count(userId) > 0; } // membership check
    double getBalance(string userId) { return netBalances.count(userId) ? netBalances[userId] : 0.0; } // balance getter
    void adjustBalance(string userId, double amount) { netBalances[userId] = getBalance(userId) + amount; } // add or subtract balance
};

// One shared cost, who paid it, and how it splits among participants.
class Expense {
public:
    string expenseId;              // unique id, e.g. EXP1
    string groupId;                   // which group this belongs to
    string paidBy;                       // who paid the full amount
    double amount;                          // total expense amount
    map<string, double> splits;                // userId -> their share
    string description;                           // human readable label

    Expense() : amount(0.0) {}
    Expense(string eid, string gid, string payer, double amt, map<string, double> s, string desc)
        : expenseId(eid), groupId(gid), paidBy(payer), amount(amt), splits(s), description(desc) {}
    // constructor stores every field describing this expense
};

// One payment from a debtor to a creditor, produced by debt simplification.
class Settlement {
public:
    string fromUserId; // who pays
    string toUserId;      // who receives
    double amount;           // how much changes hands

    Settlement() : amount(0.0) {}
    Settlement(string from, string to, double amt) : fromUserId(from), toUserId(to), amount(amt) {}
    // constructor stores payer, receiver, and amount
};

// Creates sequential, correctly-prefixed ids for expenses.
class ExpenseIdFactory {
    int expenseCounter = 0; // running id counter

public:
    string nextExpenseId() {
        expenseCounter++;                     // bump id counter
        return "EXP" + to_string(expenseCounter); // e.g. EXP1
    }
};

string formatDouble(double value) {
    if (value == floor(value) && fabs(value) < 1e7) {
        char buf[64];
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    char buf[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) break;
    }
    return buf;
}

int main() {
    User alice("U1", "Alice");
    User bob("U2", "Bob");
    Group trip("G1", "Trip");
    trip.addMember(alice.userId);
    trip.addMember(bob.userId);
    trip.adjustBalance(alice.userId, 50.0);
    trip.adjustBalance(bob.userId, -50.0);
    cout << alice.name << " balance: " << formatDouble(trip.getBalance(alice.userId)) << endl;
    cout << bob.name << " balance: " << formatDouble(trip.getBalance(bob.userId)) << endl;
    cout << "U2 is member: " << (trip.isMember("U2") ? "true" : "false") << endl;
    cout << "U3 is member: " << (trip.isMember("U3") ? "true" : "false") << endl;

    ExpenseIdFactory factory;
    map<string, double> splits;
    splits["U1"] = 50.0;
    splits["U2"] = 50.0;
    Expense dinner(factory.nextExpenseId(), "G1", "U1", 100.0, splits, "Dinner");
    cout << dinner.expenseId << " paid by " << dinner.paidBy << " amount " << formatDouble(dinner.amount) << " split among " << dinner.splits.size() << endl;
    cout << "Next id: " << factory.nextExpenseId() << endl;

    Settlement settlement("U2", "U1", 50.0);
    cout << settlement.fromUserId << " pays " << settlement.toUserId << " amount " << formatDouble(settlement.amount) << endl;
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
    public static string FormatDouble(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }

    public static string FormatBool(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        User alice = new User("U1", "Alice");
        User bob = new User("U2", "Bob");
        Group trip = new Group("G1", "Trip");
        trip.AddMember(alice.GetUserId());
        trip.AddMember(bob.GetUserId());
        trip.AdjustBalance(alice.GetUserId(), 50.0);
        trip.AdjustBalance(bob.GetUserId(), -50.0);
        Console.WriteLine(alice.GetName() + " balance: " + FormatDouble(trip.GetBalance(alice.GetUserId())));
        Console.WriteLine(bob.GetName() + " balance: " + FormatDouble(trip.GetBalance(bob.GetUserId())));
        Console.WriteLine("U2 is member: " + FormatBool(trip.IsMember("U2")));
        Console.WriteLine("U3 is member: " + FormatBool(trip.IsMember("U3")));

        ExpenseIdFactory factory = new ExpenseIdFactory();
        Dictionary<string, double> splits = new Dictionary<string, double>();
        splits["U1"] = 50.0;
        splits["U2"] = 50.0;
        Expense dinner = new Expense(factory.NextExpenseId(), "G1", "U1", 100.0, splits, "Dinner");
        Console.WriteLine(dinner.GetExpenseId() + " paid by " + dinner.GetPaidBy() + " amount " + FormatDouble(dinner.GetAmount()) + " split among " + dinner.GetSplits().Count);
        Console.WriteLine("Next id: " + factory.NextExpenseId());

        Settlement settlement = new Settlement("U2", "U1", 50.0);
        Console.WriteLine(settlement.GetFromUserId() + " pays " + settlement.GetToUserId() + " amount " + FormatDouble(settlement.GetAmount()));
    }
}

class User
{
    private readonly string userId;
    private readonly string name;

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string GetUserId() { return userId; }
    public string GetName() { return name; }
}

class Group
{
    private readonly string groupId;
    private readonly string name;
    private readonly HashSet<string> memberIds = new HashSet<string>();
    private readonly Dictionary<string, double> netBalances = new Dictionary<string, double>();

    public Group(string groupId, string name)
    {
        this.groupId = groupId;
        this.name = name;
    }

    public string GetGroupId() { return groupId; }

    public void AddMember(string userId)
    {
        memberIds.Add(userId);
        if (!netBalances.ContainsKey(userId)) netBalances[userId] = 0.0;
    }

    public bool IsMember(string userId) { return memberIds.Contains(userId); }
    public HashSet<string> GetMemberIds() { return memberIds; }

    public double GetBalance(string userId)
    {
        double balance;
        return netBalances.TryGetValue(userId, out balance) ? balance : 0.0;
    }

    public void AdjustBalance(string userId, double amount) { netBalances[userId] = GetBalance(userId) + amount; }
}

class Expense
{
    private readonly string expenseId;
    private readonly string groupId;
    private readonly string paidBy;
    private readonly double amount;
    private readonly Dictionary<string, double> splits;
    private readonly string description;

    public Expense(string expenseId, string groupId, string paidBy, double amount, Dictionary<string, double> splits, string description)
    {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public string GetExpenseId() { return expenseId; }
    public string GetPaidBy() { return paidBy; }
    public double GetAmount() { return amount; }
    public Dictionary<string, double> GetSplits() { return splits; }
}

class Settlement
{
    private readonly string fromUserId;
    private readonly string toUserId;
    private readonly double amount;

    public Settlement(string fromUserId, string toUserId, double amount)
    {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public string GetFromUserId() { return fromUserId; }
    public string GetToUserId() { return toUserId; }
    public double GetAmount() { return amount; }
}

class ExpenseIdFactory
{
    private int expenseCounter = 0;

    public string NextExpenseId()
    {
        expenseCounter++;
        return "EXP" + expenseCounter;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

type User struct {
	userID string
	name   string
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name}
}

func (u *User) GetUserID() string { return u.userID }
func (u *User) GetName() string   { return u.name }

type Group struct {
	groupID     string
	name        string
	memberIDs   map[string]bool
	netBalances map[string]float64
}

func NewGroup(groupID, name string) *Group {
	return &Group{groupID: groupID, name: name, memberIDs: map[string]bool{}, netBalances: map[string]float64{}}
}

func (g *Group) GetGroupID() string { return g.groupID }

func (g *Group) AddMember(userID string) {
	g.memberIDs[userID] = true
	if _, ok := g.netBalances[userID]; !ok {
		g.netBalances[userID] = 0.0
	}
}

func (g *Group) IsMember(userID string) bool { return g.memberIDs[userID] }

func (g *Group) GetMemberIDs() map[string]bool { return g.memberIDs }

func (g *Group) GetBalance(userID string) float64 { return g.netBalances[userID] }

func (g *Group) AdjustBalance(userID string, amount float64) {
	g.netBalances[userID] = g.GetBalance(userID) + amount
}

type Expense struct {
	expenseID   string
	groupID     string
	paidBy      string
	amount      float64
	splits      map[string]float64
	description string
}

func NewExpense(expenseID, groupID, paidBy string, amount float64, splits map[string]float64, description string) *Expense {
	return &Expense{expenseID: expenseID, groupID: groupID, paidBy: paidBy, amount: amount, splits: splits, description: description}
}

func (e *Expense) GetExpenseID() string          { return e.expenseID }
func (e *Expense) GetPaidBy() string             { return e.paidBy }
func (e *Expense) GetAmount() float64            { return e.amount }
func (e *Expense) GetSplits() map[string]float64 { return e.splits }

type Settlement struct {
	fromUserID string
	toUserID   string
	amount     float64
}

func NewSettlement(fromUserID, toUserID string, amount float64) *Settlement {
	return &Settlement{fromUserID: fromUserID, toUserID: toUserID, amount: amount}
}

func (s *Settlement) GetFromUserID() string { return s.fromUserID }
func (s *Settlement) GetToUserID() string   { return s.toUserID }
func (s *Settlement) GetAmount() float64    { return s.amount }

type ExpenseIdFactory struct {
	expenseCounter int
}

func (f *ExpenseIdFactory) NextExpenseId() string {
	f.expenseCounter++
	return "EXP" + strconv.Itoa(f.expenseCounter)
}

func formatDouble(value float64) string {
	if value == math.Floor(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

func main() {
	alice := NewUser("U1", "Alice")
	bob := NewUser("U2", "Bob")
	trip := NewGroup("G1", "Trip")
	trip.AddMember(alice.GetUserID())
	trip.AddMember(bob.GetUserID())
	trip.AdjustBalance(alice.GetUserID(), 50.0)
	trip.AdjustBalance(bob.GetUserID(), -50.0)
	fmt.Println(alice.GetName() + " balance: " + formatDouble(trip.GetBalance(alice.GetUserID())))
	fmt.Println(bob.GetName() + " balance: " + formatDouble(trip.GetBalance(bob.GetUserID())))
	fmt.Printf("U2 is member: %t\n", trip.IsMember("U2"))
	fmt.Printf("U3 is member: %t\n", trip.IsMember("U3"))

	factory := &ExpenseIdFactory{}
	splits := map[string]float64{"U1": 50.0, "U2": 50.0}
	dinner := NewExpense(factory.NextExpenseId(), "G1", "U1", 100.0, splits, "Dinner")
	fmt.Printf("%s paid by %s amount %s split among %d\n", dinner.GetExpenseID(), dinner.GetPaidBy(), formatDouble(dinner.GetAmount()), len(dinner.GetSplits()))
	fmt.Println("Next id: " + factory.NextExpenseId())

	settlement := NewSettlement("U2", "U1", 50.0)
	fmt.Println(settlement.GetFromUserID() + " pays " + settlement.GetToUserID() + " amount " + formatDouble(settlement.GetAmount()))
}
```

SplitStrategy, EqualSplitStrategy, ExactSplitStrategy, ExpenseObserver and ConsoleExpenseObserver:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SplitStrategy equal = new EqualSplitStrategy();
        Map<String, Double> equalSplits = equal.computeSplits(90.0, Arrays.asList("Alice", "Bob", "Carol", "Alice"), null);
        for (Map.Entry<String, Double> entry : new TreeMap<>(equalSplits).entrySet()) {
            System.out.println("Equal share of " + entry.getKey() + ": " + entry.getValue());
        }

        SplitStrategy exact = new ExactSplitStrategy();
        Map<String, Double> supplied = new HashMap<>();
        supplied.put("Alice", 20.0);
        supplied.put("Bob", 70.0);
        Map<String, Double> exactSplits = exact.computeSplits(90.0, Arrays.asList("Alice", "Bob"), supplied);
        for (Map.Entry<String, Double> entry : new TreeMap<>(exactSplits).entrySet()) {
            System.out.println("Exact share of " + entry.getKey() + ": " + entry.getValue());
        }

        Map<String, Double> wrong = new HashMap<>();
        wrong.put("Alice", 20.0);
        wrong.put("Bob", 60.0);
        try {
            exact.computeSplits(90.0, Arrays.asList("Alice", "Bob"), wrong);
        } catch (InvalidSplitException e) {
            System.out.println("Error: " + e.getMessage());
        }

        ExpenseObserver observer = new ConsoleExpenseObserver();
        observer.onExpenseAdded(new Expense("EXP1", "G1", "Alice", 90.0, equalSplits, "Dinner"));
        observer.onExpenseRejected("G1", "Payer not in group");
        List<Settlement> settlements = new ArrayList<>();
        settlements.add(new Settlement("Bob", "Alice", 30.0));
        settlements.add(new Settlement("Carol", "Alice", 30.0));
        observer.onSettlementComputed(settlements);
    }
}

// Strategy interface: how an expense divides among its participants.
interface SplitStrategy {
    java.util.Map<String, Double> computeSplits(double amount, java.util.List<String> participants, java.util.Map<String, Double> exactAmounts);
}

// Divides the amount evenly across every participant.
class EqualSplitStrategy implements SplitStrategy {
    @Override
    public java.util.Map<String, Double> computeSplits(double amount, java.util.List<String> participants, java.util.Map<String, Double> exactAmounts) {
        java.util.Set<String> unique = new java.util.LinkedHashSet<>(participants); // dedupe repeated participants
        double share = amount / unique.size();                                          // even share per person
        java.util.Map<String, Double> result = new java.util.HashMap<>();                   // userId -> share
        for (String userId : unique) result.put(userId, share);                                // assign the same share to everyone
        return result; // the computed equal splits
    }
}

// Uses caller supplied amounts, validated to sum to the expense total.
class ExactSplitStrategy implements SplitStrategy {
    @Override
    public java.util.Map<String, Double> computeSplits(double amount, java.util.List<String> participants, java.util.Map<String, Double> exactAmounts) {
        double sum = 0.0;                                          // running sum of supplied amounts
        for (double v : exactAmounts.values()) sum += v;               // add up every supplied share
        if (Math.abs(sum-amount) > 0.001) throw new InvalidSplitException("Exact splits sum to " + sum + " but expense total is " + amount); // must match
        return exactAmounts; // the caller supplied splits, now validated
    }
}

// Observer interface: reacts to expense lifecycle events.
interface ExpenseObserver {
    void onExpenseAdded(Expense expense);                      // an expense was accepted
    void onExpenseRejected(String groupId, String reason);       // an expense could not be added
    void onSettlementComputed(java.util.List<Settlement> settlements); // debts were simplified
}

// Simple observer that prints events to the console.
class ConsoleExpenseObserver implements ExpenseObserver {
    @Override
    public void onExpenseAdded(Expense expense) {
        System.out.println("Expense " + expense.getExpenseId() + " added: " + expense.getAmount() + " paid by " + expense.getPaidBy());
    }

    @Override
    public void onExpenseRejected(String groupId, String reason) {
        System.out.println("Expense rejected for group " + groupId + ": " + reason);
    }

    @Override
    public void onSettlementComputed(java.util.List<Settlement> settlements) {
        System.out.println("Computed " + settlements.size() + " settlement transactions");
    }
}

class Expense {
    private final String expenseId;
    private final String groupId;
    private final String paidBy;
    private final double amount;
    private final Map<String, Double> splits;
    private final String description;

    public Expense(String expenseId, String groupId, String paidBy, double amount, Map<String, Double> splits, String description) {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public String getExpenseId() { return expenseId; }
    public String getPaidBy() { return paidBy; }
    public double getAmount() { return amount; }
    public Map<String, Double> getSplits() { return splits; }
}

class Settlement {
    private final String fromUserId;
    private final String toUserId;
    private final double amount;

    public Settlement(String fromUserId, String toUserId, double amount) {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public String getFromUserId() { return fromUserId; }
    public String getToUserId() { return toUserId; }
    public double getAmount() { return amount; }
}

class InvalidSplitException extends RuntimeException {
    public InvalidSplitException(String msg) { super(msg); }
}
```

**python**

```python
# Strategy interface: how an expense divides among its participants.
class SplitStrategy:
    def compute_splits(self, amount, participants, exact_amounts): raise NotImplementedError

# Divides the amount evenly across every participant.
class EqualSplitStrategy(SplitStrategy):
    def compute_splits(self, amount, participants, exact_amounts):
        unique = list(dict.fromkeys(participants))  # dedupe repeated participants, preserve order
        share = amount / len(unique)  # even share per person
        return {user_id: share for user_id in unique}  # assign the same share to everyone

# Uses caller supplied amounts, validated to sum to the expense total.
class ExactSplitStrategy(SplitStrategy):
    def compute_splits(self, amount, participants, exact_amounts):
        total = sum(exact_amounts.values())  # running sum of supplied amounts
        if abs(total-amount) > 0.001:
            raise InvalidSplitException(f"Exact splits sum to {total} but expense total is {amount}")  # must match
        return exact_amounts  # the caller supplied splits, now validated

# Observer interface: reacts to expense lifecycle events.
class ExpenseObserver:
    def on_expense_added(self, expense): raise NotImplementedError
    def on_expense_rejected(self, group_id, reason): raise NotImplementedError
    def on_settlement_computed(self, settlements): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleExpenseObserver(ExpenseObserver):
    def on_expense_added(self, expense):
        print(f"Expense {expense.expense_id} added: {expense.amount} paid by {expense.paid_by}")

    def on_expense_rejected(self, group_id, reason):
        print(f"Expense rejected for group {group_id}: {reason}")

    def on_settlement_computed(self, settlements):
        print(f"Computed {len(settlements)} settlement transactions")


class Expense:
    def __init__(self, expense_id, group_id, paid_by, amount, splits, description):
        self.expense_id = expense_id
        self.group_id = group_id
        self.paid_by = paid_by
        self.amount = amount
        self.splits = splits
        self.description = description


class Settlement:
    def __init__(self, from_user_id, to_user_id, amount):
        self.from_user_id = from_user_id
        self.to_user_id = to_user_id
        self.amount = amount


class InvalidSplitException(Exception):
    pass


def main():
    equal = EqualSplitStrategy()
    equal_splits = equal.compute_splits(90.0, ["Alice", "Bob", "Carol", "Alice"], None)
    for user_id in sorted(equal_splits):
        print(f"Equal share of {user_id}: {equal_splits[user_id]}")

    exact = ExactSplitStrategy()
    supplied = {"Alice": 20.0, "Bob": 70.0}
    exact_splits = exact.compute_splits(90.0, ["Alice", "Bob"], supplied)
    for user_id in sorted(exact_splits):
        print(f"Exact share of {user_id}: {exact_splits[user_id]}")

    wrong = {"Alice": 20.0, "Bob": 60.0}
    try:
        exact.compute_splits(90.0, ["Alice", "Bob"], wrong)
    except InvalidSplitException as e:
        print(f"Error: {e}")

    observer = ConsoleExpenseObserver()
    observer.on_expense_added(Expense("EXP1", "G1", "Alice", 90.0, equal_splits, "Dinner"))
    observer.on_expense_rejected("G1", "Payer not in group")
    settlements = [Settlement("Bob", "Alice", 30.0), Settlement("Carol", "Alice", 30.0)]
    observer.on_settlement_computed(settlements)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <string>
#include <vector>
#include <map>
#include <set>
#include <iostream>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
using namespace std;

string formatDouble(double value) {
    if (value == floor(value) && fabs(value) < 1e7) {
        char buf[64];
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    char buf[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) break;
    }
    return buf;
}

class InvalidSplitException : public runtime_error {
public: InvalidSplitException(const string& msg) : runtime_error(msg) {}
};

class Expense {
public:
    string expenseId;
    string groupId;
    string paidBy;
    double amount;
    map<string, double> splits;
    string description;

    Expense() : amount(0.0) {}
    Expense(string eid, string gid, string payer, double amt, map<string, double> s, string desc)
        : expenseId(eid), groupId(gid), paidBy(payer), amount(amt), splits(s), description(desc) {}
};

class Settlement {
public:
    string fromUserId;
    string toUserId;
    double amount;

    Settlement() : amount(0.0) {}
    Settlement(string from, string to, double amt) : fromUserId(from), toUserId(to), amount(amt) {}
};

// Strategy interface: how an expense divides among its participants.
class SplitStrategy {
public:
    virtual map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) = 0;
    virtual ~SplitStrategy() {}
};

// Divides the amount evenly across every participant.
class EqualSplitStrategy : public SplitStrategy {
public:
    map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) override {
        set<string> unique(participants.begin(), participants.end()); // dedupe repeated participants
        double share = amount / unique.size();                            // even share per person
        map<string, double> result;                                          // userId -> share
        for (auto& userId : unique) result[userId] = share;                     // assign the same share to everyone
        return result; // the computed equal splits
    }
};

// Uses caller supplied amounts, validated to sum to the expense total.
class ExactSplitStrategy : public SplitStrategy {
public:
    map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) override {
        double sum = 0.0;                                            // running sum of supplied amounts
        for (auto& pair : exactAmounts) sum += pair.second;              // add up every supplied share
        if (abs(sum-amount) > 0.001) throw InvalidSplitException("Exact splits sum to " + formatDouble(sum) + " but expense total is " + formatDouble(amount)); // must match
        return exactAmounts; // the caller supplied splits, now validated
    }
};

// Observer interface: reacts to expense lifecycle events.
class ExpenseObserver {
public:
    virtual void onExpenseAdded(const Expense& expense) = 0;
    virtual void onExpenseRejected(const string& groupId, const string& reason) = 0;
    virtual void onSettlementComputed(const vector<Settlement>& settlements) = 0;
    virtual ~ExpenseObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleExpenseObserver : public ExpenseObserver {
public:
    void onExpenseAdded(const Expense& expense) override {
        cout << "Expense " << expense.expenseId << " added: " << formatDouble(expense.amount) << " paid by " << expense.paidBy << endl;
    }
    void onExpenseRejected(const string& groupId, const string& reason) override {
        cout << "Expense rejected for group " << groupId << ": " << reason << endl;
    }
    void onSettlementComputed(const vector<Settlement>& settlements) override {
        cout << "Computed " << settlements.size() << " settlement transactions" << endl;
    }
};

int main() {
    EqualSplitStrategy equal;
    map<string, double> equalSplits = equal.computeSplits(90.0, {"Alice", "Bob", "Carol", "Alice"}, {});
    for (auto& entry : equalSplits) {
        cout << "Equal share of " << entry.first << ": " << formatDouble(entry.second) << endl;
    }

    ExactSplitStrategy exact;
    map<string, double> supplied = {{"Alice", 20.0}, {"Bob", 70.0}};
    map<string, double> exactSplits = exact.computeSplits(90.0, {"Alice", "Bob"}, supplied);
    for (auto& entry : exactSplits) {
        cout << "Exact share of " << entry.first << ": " << formatDouble(entry.second) << endl;
    }

    map<string, double> wrong = {{"Alice", 20.0}, {"Bob", 60.0}};
    try {
        exact.computeSplits(90.0, {"Alice", "Bob"}, wrong);
    } catch (const InvalidSplitException& e) {
        cout << "Error: " << e.what() << endl;
    }

    ConsoleExpenseObserver observer;
    observer.onExpenseAdded(Expense("EXP1", "G1", "Alice", 90.0, equalSplits, "Dinner"));
    observer.onExpenseRejected("G1", "Payer not in group");
    vector<Settlement> settlements;
    settlements.push_back(Settlement("Bob", "Alice", 30.0));
    settlements.push_back(Settlement("Carol", "Alice", 30.0));
    observer.onSettlementComputed(settlements);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static string FormatDouble(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }

    static void Main(string[] args)
    {
        SplitStrategy equal = new EqualSplitStrategy();
        Dictionary<string, double> equalSplits = equal.ComputeSplits(90.0, new List<string> { "Alice", "Bob", "Carol", "Alice" }, null);
        foreach (KeyValuePair<string, double> entry in equalSplits.OrderBy(kv => kv.Key, StringComparer.Ordinal))
        {
            Console.WriteLine("Equal share of " + entry.Key + ": " + FormatDouble(entry.Value));
        }

        SplitStrategy exact = new ExactSplitStrategy();
        Dictionary<string, double> supplied = new Dictionary<string, double>();
        supplied["Alice"] = 20.0;
        supplied["Bob"] = 70.0;
        Dictionary<string, double> exactSplits = exact.ComputeSplits(90.0, new List<string> { "Alice", "Bob" }, supplied);
        foreach (KeyValuePair<string, double> entry in exactSplits.OrderBy(kv => kv.Key, StringComparer.Ordinal))
        {
            Console.WriteLine("Exact share of " + entry.Key + ": " + FormatDouble(entry.Value));
        }

        Dictionary<string, double> wrong = new Dictionary<string, double>();
        wrong["Alice"] = 20.0;
        wrong["Bob"] = 60.0;
        try
        {
            exact.ComputeSplits(90.0, new List<string> { "Alice", "Bob" }, wrong);
        }
        catch (InvalidSplitException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }

        ExpenseObserver observer = new ConsoleExpenseObserver();
        observer.OnExpenseAdded(new Expense("EXP1", "G1", "Alice", 90.0, equalSplits, "Dinner"));
        observer.OnExpenseRejected("G1", "Payer not in group");
        List<Settlement> settlements = new List<Settlement>();
        settlements.Add(new Settlement("Bob", "Alice", 30.0));
        settlements.Add(new Settlement("Carol", "Alice", 30.0));
        observer.OnSettlementComputed(settlements);
    }
}

interface SplitStrategy
{
    Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts);
}

class EqualSplitStrategy : SplitStrategy
{
    public Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts)
    {
        List<string> unique = participants.Distinct().ToList();
        double share = amount / unique.Count;
        Dictionary<string, double> result = new Dictionary<string, double>();
        foreach (string userId in unique) result[userId] = share;
        return result;
    }
}

class ExactSplitStrategy : SplitStrategy
{
    public Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts)
    {
        double sum = 0.0;
        foreach (double v in exactAmounts.Values) sum += v;
        if (Math.Abs(sum - amount) > 0.001) throw new InvalidSplitException("Exact splits sum to " + Program.FormatDouble(sum) + " but expense total is " + Program.FormatDouble(amount));
        return exactAmounts;
    }
}

interface ExpenseObserver
{
    void OnExpenseAdded(Expense expense);
    void OnExpenseRejected(string groupId, string reason);
    void OnSettlementComputed(List<Settlement> settlements);
}

class ConsoleExpenseObserver : ExpenseObserver
{
    public void OnExpenseAdded(Expense expense)
    {
        Console.WriteLine("Expense " + expense.GetExpenseId() + " added: " + Program.FormatDouble(expense.GetAmount()) + " paid by " + expense.GetPaidBy());
    }

    public void OnExpenseRejected(string groupId, string reason)
    {
        Console.WriteLine("Expense rejected for group " + groupId + ": " + reason);
    }

    public void OnSettlementComputed(List<Settlement> settlements)
    {
        Console.WriteLine("Computed " + settlements.Count + " settlement transactions");
    }
}

class Expense
{
    private readonly string expenseId;
    private readonly string groupId;
    private readonly string paidBy;
    private readonly double amount;
    private readonly Dictionary<string, double> splits;
    private readonly string description;

    public Expense(string expenseId, string groupId, string paidBy, double amount, Dictionary<string, double> splits, string description)
    {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public string GetExpenseId() { return expenseId; }
    public string GetPaidBy() { return paidBy; }
    public double GetAmount() { return amount; }
    public Dictionary<string, double> GetSplits() { return splits; }
}

class Settlement
{
    private readonly string fromUserId;
    private readonly string toUserId;
    private readonly double amount;

    public Settlement(string fromUserId, string toUserId, double amount)
    {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public string GetFromUserId() { return fromUserId; }
    public string GetToUserId() { return toUserId; }
    public double GetAmount() { return amount; }
}

class InvalidSplitException : Exception
{
    public InvalidSplitException(string msg) : base(msg) { }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sort"
	"strconv"
)

type SplitStrategy interface {
	ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error)
}

type EqualSplitStrategy struct{}

func (s *EqualSplitStrategy) ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error) {
	seen := map[string]bool{}
	unique := []string{}
	for _, userID := range participants {
		if !seen[userID] {
			seen[userID] = true
			unique = append(unique, userID)
		}
	}
	share := amount / float64(len(unique))
	result := map[string]float64{}
	for _, userID := range unique {
		result[userID] = share
	}
	return result, nil
}

type ExactSplitStrategy struct{}

func (s *ExactSplitStrategy) ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error) {
	sum := 0.0
	for _, v := range exactAmounts {
		sum += v
	}
	if math.Abs(sum-amount) > 0.001 {
		return nil, &InvalidSplitException{msg: "Exact splits sum to " + formatDouble(sum) + " but expense total is " + formatDouble(amount)}
	}
	return exactAmounts, nil
}

type ExpenseObserver interface {
	OnExpenseAdded(expense *Expense)
	OnExpenseRejected(groupID, reason string)
	OnSettlementComputed(settlements []*Settlement)
}

type ConsoleExpenseObserver struct{}

func (o *ConsoleExpenseObserver) OnExpenseAdded(expense *Expense) {
	fmt.Println("Expense " + expense.GetExpenseID() + " added: " + formatDouble(expense.GetAmount()) + " paid by " + expense.GetPaidBy())
}

func (o *ConsoleExpenseObserver) OnExpenseRejected(groupID, reason string) {
	fmt.Println("Expense rejected for group " + groupID + ": " + reason)
}

func (o *ConsoleExpenseObserver) OnSettlementComputed(settlements []*Settlement) {
	fmt.Printf("Computed %d settlement transactions\n", len(settlements))
}

type Expense struct {
	expenseID   string
	groupID     string
	paidBy      string
	amount      float64
	splits      map[string]float64
	description string
}

func NewExpense(expenseID, groupID, paidBy string, amount float64, splits map[string]float64, description string) *Expense {
	return &Expense{expenseID: expenseID, groupID: groupID, paidBy: paidBy, amount: amount, splits: splits, description: description}
}

func (e *Expense) GetExpenseID() string { return e.expenseID }
func (e *Expense) GetPaidBy() string    { return e.paidBy }
func (e *Expense) GetAmount() float64   { return e.amount }

type Settlement struct {
	fromUserID string
	toUserID   string
	amount     float64
}

func NewSettlement(fromUserID, toUserID string, amount float64) *Settlement {
	return &Settlement{fromUserID: fromUserID, toUserID: toUserID, amount: amount}
}

type InvalidSplitException struct {
	msg string
}

func (e *InvalidSplitException) Error() string { return e.msg }

func formatDouble(value float64) string {
	if value == math.Floor(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

func sortedKeys(m map[string]float64) []string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	return keys
}

func main() {
	var equal SplitStrategy = &EqualSplitStrategy{}
	equalSplits, _ := equal.ComputeSplits(90.0, []string{"Alice", "Bob", "Carol", "Alice"}, nil)
	for _, userID := range sortedKeys(equalSplits) {
		fmt.Println("Equal share of " + userID + ": " + formatDouble(equalSplits[userID]))
	}

	var exact SplitStrategy = &ExactSplitStrategy{}
	supplied := map[string]float64{"Alice": 20.0, "Bob": 70.0}
	exactSplits, _ := exact.ComputeSplits(90.0, []string{"Alice", "Bob"}, supplied)
	for _, userID := range sortedKeys(exactSplits) {
		fmt.Println("Exact share of " + userID + ": " + formatDouble(exactSplits[userID]))
	}

	wrong := map[string]float64{"Alice": 20.0, "Bob": 60.0}
	if _, err := exact.ComputeSplits(90.0, []string{"Alice", "Bob"}, wrong); err != nil {
		fmt.Println("Error: " + err.Error())
	}

	var observer ExpenseObserver = &ConsoleExpenseObserver{}
	observer.OnExpenseAdded(NewExpense("EXP1", "G1", "Alice", 90.0, equalSplits, "Dinner"))
	observer.OnExpenseRejected("G1", "Payer not in group")
	settlements := []*Settlement{NewSettlement("Bob", "Alice", 30.0), NewSettlement("Carol", "Alice", 30.0)}
	observer.OnSettlementComputed(settlements)
}
```

SplitwiseService, including addExpense and the greedy simplifyDebts algorithm:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SplitwiseService service = new SplitwiseService();
        service.addObserver(new ConsoleExpenseObserver());
        ExpenseIdFactory factory = new ExpenseIdFactory();
        service.addUser(new User("Alice", "Alice"));
        service.addUser(new User("Bob", "Bob"));
        Group flat = new Group("G1", "Flat");
        flat.addMember("Alice");
        flat.addMember("Bob");
        service.addGroup(flat);

        service.addExpense("G1", "Alice", 100.0, Arrays.asList("Alice", "Bob"), new EqualSplitStrategy(), null, factory);
        try {
            service.addExpense("G1", "Dave", 40.0, Arrays.asList("Alice"), new EqualSplitStrategy(), null, factory);
        } catch (UserNotInGroupException e) {
            System.out.println("Error: " + e.getMessage());
        }
        try {
            service.addExpense("G1", "Alice", 0.0, Arrays.asList("Alice", "Bob"), new EqualSplitStrategy(), null, factory);
        } catch (InvalidExpenseException e) {
            System.out.println("Error: " + e.getMessage());
        }

        List<Settlement> settlements = service.simplifyDebts("G1");
        for (Settlement s : settlements) {
            System.out.println(s.getFromUserId() + " pays " + s.getToUserId() + " amount " + s.getAmount());
        }
    }
}

// Custom exceptions for the realistic failure modes.
class InvalidSplitException extends RuntimeException {
    public InvalidSplitException(String msg) { super(msg); }
}
class UserNotInGroupException extends RuntimeException {
    public UserNotInGroupException(String msg) { super(msg); }
}
class InvalidExpenseException extends RuntimeException {
    public InvalidExpenseException(String msg) { super(msg); }
}

// The core expense-sharing engine tying every piece together.
class SplitwiseService {
    private final java.util.Map<String, Group> groups = new java.util.HashMap<>();            // groupId -> Group
    private final java.util.Map<String, User> users = new java.util.HashMap<>();                 // userId -> User
    private final java.util.List<ExpenseObserver> observers = new java.util.ArrayList<>();          // listeners

    public void addUser(User user) { users.put(user.getUserId(), user); }              // register a user
    public void addGroup(Group group) { groups.put(group.getGroupId(), group); }          // register a group
    public void addObserver(ExpenseObserver observer) { observers.add(observer); }           // register a listener

    // Adds one shared expense to a group, validating membership and split totals before touching any balance.
    public synchronized Expense addExpense(String groupId, String paidBy, double amount, java.util.List<String> participants, SplitStrategy strategy, java.util.Map<String, Double> exactAmounts, ExpenseIdFactory factory) {
        Group group = groups.get(groupId);                                                 // the group this expense belongs to
        if (amount <= 0) {                                                                    // reject non-positive amounts
            for (ExpenseObserver obs : observers) obs.onExpenseRejected(groupId, "Invalid amount");
            throw new InvalidExpenseException("Amount must be positive");
        }
        if (!group.isMember(paidBy)) {                                                          // payer must be a member
            for (ExpenseObserver obs : observers) obs.onExpenseRejected(groupId, "Payer not in group");
            throw new UserNotInGroupException("Payer " + paidBy + " is not in group " + groupId);
        }
        for (String participant : participants) {                                                 // every participant must be a member
            if (!group.isMember(participant)) {
                for (ExpenseObserver obs : observers) obs.onExpenseRejected(groupId, "Participant not in group");
                throw new UserNotInGroupException("Participant " + participant + " is not in group " + groupId);
            }
        }
        java.util.Map<String, Double> splits = strategy.computeSplits(amount, participants, exactAmounts); // may throw InvalidSplitException
        String expenseId = factory.nextExpenseId();                                                 // build id
        group.adjustBalance(paidBy, amount);                                                          // payer is credited the full amount
        for (java.util.Map.Entry<String, Double> entry : splits.entrySet()) {                            // each participant is debited their share
            group.adjustBalance(entry.getKey(), -entry.getValue());
        }
        Expense expense = new Expense(expenseId, groupId, paidBy, amount, splits, "expense");         // build the record
        for (ExpenseObserver obs : observers) obs.onExpenseAdded(expense);                              // notify
        return expense; // hand back the recorded expense
    }

    // Greedily nets the group's largest creditor against its largest debtor until every balance reaches zero.
    public java.util.List<Settlement> simplifyDebts(String groupId) {
        Group group = groups.get(groupId);                                                    // the group to settle up
        java.util.Map<String, Double> balances = new java.util.HashMap<>();                          // working copy of every member's balance
        for (String memberId : group.getMemberIds()) balances.put(memberId, group.getBalance(memberId)); // snapshot balances
        java.util.List<Settlement> settlements = new java.util.ArrayList<>();                            // accumulated result

        while (true) {
            String maxCreditor = null;                                     // member with the largest positive balance
            String maxDebtor = null;                                          // member with the largest negative balance
            for (java.util.Map.Entry<String, Double> entry : balances.entrySet()) {
                if (maxCreditor == null || entry.getValue() > balances.get(maxCreditor)) maxCreditor = entry.getKey(); // track the largest creditor
                if (maxDebtor == null || entry.getValue() < balances.get(maxDebtor)) maxDebtor = entry.getKey();          // track the largest debtor
            }
            double creditAmount = balances.get(maxCreditor);                   // how much the creditor is owed
            double debtAmount = -balances.get(maxDebtor);                        // how much the debtor owes
            if (creditAmount < 0.001 || debtAmount < 0.001) break;                  // everyone is settled up
            double settleAmount = Math.min(creditAmount, debtAmount);                 // settle the smaller of the two
            settlements.add(new Settlement(maxDebtor, maxCreditor, settleAmount));       // record this payment
            balances.put(maxCreditor, creditAmount-settleAmount);                          // reduce the creditor's remaining balance
            balances.put(maxDebtor, -(debtAmount-settleAmount));                             // reduce the debtor's remaining balance
        }
        for (ExpenseObserver obs : observers) obs.onSettlementComputed(settlements);              // notify
        return settlements; // the minimal-effort list of payments
    }
}

class User {
    private final String userId;
    private final String name;

    public User(String userId, String name) {
        this.userId = userId;
        this.name = name;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
}

class Group {
    private final String groupId;
    private final String name;
    private final Set<String> memberIds = new HashSet<>();
    private final Map<String, Double> netBalances = new HashMap<>();

    public Group(String groupId, String name) {
        this.groupId = groupId;
        this.name = name;
    }

    public String getGroupId() { return groupId; }
    public void addMember(String userId) {
        memberIds.add(userId);
        netBalances.putIfAbsent(userId, 0.0);
    }
    public boolean isMember(String userId) { return memberIds.contains(userId); }
    public Set<String> getMemberIds() { return memberIds; }
    public double getBalance(String userId) { return netBalances.getOrDefault(userId, 0.0); }
    public void adjustBalance(String userId, double amount) { netBalances.merge(userId, amount, Double::sum); }
}

class Expense {
    private final String expenseId;
    private final String groupId;
    private final String paidBy;
    private final double amount;
    private final Map<String, Double> splits;
    private final String description;

    public Expense(String expenseId, String groupId, String paidBy, double amount, Map<String, Double> splits, String description) {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public String getExpenseId() { return expenseId; }
    public String getPaidBy() { return paidBy; }
    public double getAmount() { return amount; }
    public Map<String, Double> getSplits() { return splits; }
}

class Settlement {
    private final String fromUserId;
    private final String toUserId;
    private final double amount;

    public Settlement(String fromUserId, String toUserId, double amount) {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public String getFromUserId() { return fromUserId; }
    public String getToUserId() { return toUserId; }
    public double getAmount() { return amount; }
}

class ExpenseIdFactory {
    private int expenseCounter = 0;

    public String nextExpenseId() {
        expenseCounter++;
        return "EXP" + expenseCounter;
    }
}

interface SplitStrategy {
    Map<String, Double> computeSplits(double amount, List<String> participants, Map<String, Double> exactAmounts);
}

class EqualSplitStrategy implements SplitStrategy {
    @Override
    public Map<String, Double> computeSplits(double amount, List<String> participants, Map<String, Double> exactAmounts) {
        Set<String> unique = new LinkedHashSet<>(participants);
        double share = amount / unique.size();
        Map<String, Double> result = new HashMap<>();
        for (String userId : unique) result.put(userId, share);
        return result;
    }
}

interface ExpenseObserver {
    void onExpenseAdded(Expense expense);
    void onExpenseRejected(String groupId, String reason);
    void onSettlementComputed(List<Settlement> settlements);
}

class ConsoleExpenseObserver implements ExpenseObserver {
    @Override
    public void onExpenseAdded(Expense expense) {
        System.out.println("Expense " + expense.getExpenseId() + " added: " + expense.getAmount() + " paid by " + expense.getPaidBy());
    }

    @Override
    public void onExpenseRejected(String groupId, String reason) {
        System.out.println("Expense rejected for group " + groupId + ": " + reason);
    }

    @Override
    public void onSettlementComputed(List<Settlement> settlements) {
        System.out.println("Computed " + settlements.size() + " settlement transactions");
    }
}
```

**python**

```python
# Custom exceptions for the realistic failure modes.
class InvalidSplitException(Exception): pass
class UserNotInGroupException(Exception): pass
class InvalidExpenseException(Exception): pass

# The core expense-sharing engine tying every piece together.
class SplitwiseService:
    def __init__(self):
        self.groups = {}       # groupId -> Group
        self.users = {}          # userId -> User
        self.observers = []         # listeners

    def add_user(self, user):
        self.users[user.user_id] = user  # register a user

    def add_group(self, group):
        self.groups[group.group_id] = group  # register a group

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def add_expense(self, group_id, paid_by, amount, participants, strategy, exact_amounts, factory):
        group = self.groups[group_id]  # the group this expense belongs to
        if amount <= 0:  # reject non-positive amounts
            for obs in self.observers:
                obs.on_expense_rejected(group_id, "Invalid amount")
            raise InvalidExpenseException("Amount must be positive")
        if not group.is_member(paid_by):  # payer must be a member
            for obs in self.observers:
                obs.on_expense_rejected(group_id, "Payer not in group")
            raise UserNotInGroupException(f"Payer {paid_by} is not in group {group_id}")
        for participant in participants:  # every participant must be a member
            if not group.is_member(participant):
                for obs in self.observers:
                    obs.on_expense_rejected(group_id, "Participant not in group")
                raise UserNotInGroupException(f"Participant {participant} is not in group {group_id}")
        splits = strategy.compute_splits(amount, participants, exact_amounts)  # may raise InvalidSplitException
        expense_id = factory.next_expense_id()  # build id
        group.adjust_balance(paid_by, amount)  # payer is credited the full amount
        for user_id, share in splits.items():  # each participant is debited their share
            group.adjust_balance(user_id, -share)
        expense = Expense(expense_id, group_id, paid_by, amount, splits, "expense")  # build the record
        for obs in self.observers:
            obs.on_expense_added(expense)  # notify
        return expense  # hand back the recorded expense

    def simplify_debts(self, group_id):
        group = self.groups[group_id]  # the group to settle up
        balances = {member_id: group.get_balance(member_id) for member_id in group.member_ids}  # snapshot balances
        settlements = []  # accumulated result

        while True:
            max_creditor = None  # member with the largest positive balance
            max_debtor = None      # member with the largest negative balance
            for user_id, balance in balances.items():
                if max_creditor is None or balance > balances[max_creditor]:
                    max_creditor = user_id  # track the largest creditor
                if max_debtor is None or balance < balances[max_debtor]:
                    max_debtor = user_id  # track the largest debtor
            credit_amount = balances[max_creditor]  # how much the creditor is owed
            debt_amount = -balances[max_debtor]  # how much the debtor owes
            if credit_amount < 0.001 or debt_amount < 0.001:
                break  # everyone is settled up
            settle_amount = min(credit_amount, debt_amount)  # settle the smaller of the two
            settlements.append(Settlement(max_debtor, max_creditor, settle_amount))  # record this payment
            balances[max_creditor] = credit_amount-settle_amount  # reduce the creditor's remaining balance
            balances[max_debtor] = -(debt_amount-settle_amount)  # reduce the debtor's remaining balance

        for obs in self.observers:
            obs.on_settlement_computed(settlements)  # notify
        return settlements  # the minimal-effort list of payments


class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name

class Group:
    def __init__(self, group_id, name):
        self.group_id = group_id
        self.name = name
        self.member_ids = set()
        self.net_balances = {}

    def add_member(self, user_id):
        self.member_ids.add(user_id)
        if user_id not in self.net_balances:
            self.net_balances[user_id] = 0.0

    def is_member(self, user_id):
        return user_id in self.member_ids

    def get_balance(self, user_id):
        return self.net_balances.get(user_id, 0.0)

    def adjust_balance(self, user_id, amount):
        self.net_balances[user_id] = self.net_balances.get(user_id, 0.0) + amount

class Expense:
    def __init__(self, expense_id, group_id, paid_by, amount, splits, description):
        self.expense_id = expense_id
        self.group_id = group_id
        self.paid_by = paid_by
        self.amount = amount
        self.splits = splits
        self.description = description

class Settlement:
    def __init__(self, from_user_id, to_user_id, amount):
        self.from_user_id = from_user_id
        self.to_user_id = to_user_id
        self.amount = amount

class ExpenseIdFactory:
    def __init__(self):
        self.expense_counter = 0

    def next_expense_id(self):
        self.expense_counter += 1
        return f"EXP{self.expense_counter}"

class SplitStrategy:
    def compute_splits(self, amount, participants, exact_amounts): raise NotImplementedError

class EqualSplitStrategy(SplitStrategy):
    def compute_splits(self, amount, participants, exact_amounts):
        unique = list(dict.fromkeys(participants))
        share = amount / len(unique)
        return {user_id: share for user_id in unique}

class ExpenseObserver:
    def on_expense_added(self, expense): raise NotImplementedError
    def on_expense_rejected(self, group_id, reason): raise NotImplementedError
    def on_settlement_computed(self, settlements): raise NotImplementedError

class ConsoleExpenseObserver(ExpenseObserver):
    def on_expense_added(self, expense):
        print(f"Expense {expense.expense_id} added: {expense.amount} paid by {expense.paid_by}")

    def on_expense_rejected(self, group_id, reason):
        print(f"Expense rejected for group {group_id}: {reason}")

    def on_settlement_computed(self, settlements):
        print(f"Computed {len(settlements)} settlement transactions")


def main():
    service = SplitwiseService()
    service.add_observer(ConsoleExpenseObserver())
    factory = ExpenseIdFactory()
    service.add_user(User("Alice", "Alice"))
    service.add_user(User("Bob", "Bob"))
    flat = Group("G1", "Flat")
    flat.add_member("Alice")
    flat.add_member("Bob")
    service.add_group(flat)

    service.add_expense("G1", "Alice", 100.0, ["Alice", "Bob"], EqualSplitStrategy(), None, factory)
    try:
        service.add_expense("G1", "Dave", 40.0, ["Alice"], EqualSplitStrategy(), None, factory)
    except UserNotInGroupException as e:
        print(f"Error: {e}")
    try:
        service.add_expense("G1", "Alice", 0.0, ["Alice", "Bob"], EqualSplitStrategy(), None, factory)
    except InvalidExpenseException as e:
        print(f"Error: {e}")

    settlements = service.simplify_debts("G1")
    for s in settlements:
        print(f"{s.from_user_id} pays {s.to_user_id} amount {s.amount}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <stdexcept>
#include <iostream>
#include <set>
#include <cmath>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    if (value == floor(value) && fabs(value) < 1e7) {
        char buf[64];
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    char buf[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) break;
    }
    return buf;
}

class User {
public:
    string userId;
    string name;

    User() {}
    User(string id, string n) : userId(id), name(n) {}
};

class Group {
public:
    string groupId;
    string name;
    set<string> memberIds;
    map<string, double> netBalances;

    Group() {}
    Group(string id, string n) : groupId(id), name(n) {}

    void addMember(string userId) {
        memberIds.insert(userId);
        if (netBalances.find(userId) == netBalances.end()) netBalances[userId] = 0.0;
    }
    bool isMember(string userId) { return memberIds.count(userId) > 0; }
    double getBalance(string userId) { return netBalances.count(userId) ? netBalances[userId] : 0.0; }
    void adjustBalance(string userId, double amount) { netBalances[userId] = getBalance(userId) + amount; }
};

class Expense {
public:
    string expenseId;
    string groupId;
    string paidBy;
    double amount;
    map<string, double> splits;
    string description;

    Expense() : amount(0.0) {}
    Expense(string eid, string gid, string payer, double amt, map<string, double> s, string desc)
        : expenseId(eid), groupId(gid), paidBy(payer), amount(amt), splits(s), description(desc) {}
};

class Settlement {
public:
    string fromUserId;
    string toUserId;
    double amount;

    Settlement() : amount(0.0) {}
    Settlement(string from, string to, double amt) : fromUserId(from), toUserId(to), amount(amt) {}
};

class ExpenseIdFactory {
    int expenseCounter = 0;

public:
    string nextExpenseId() {
        expenseCounter++;
        return "EXP" + to_string(expenseCounter);
    }
};

class SplitStrategy {
public:
    virtual map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) = 0;
    virtual ~SplitStrategy() {}
};

class EqualSplitStrategy : public SplitStrategy {
public:
    map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) override {
        set<string> unique(participants.begin(), participants.end());
        double share = amount / unique.size();
        map<string, double> result;
        for (auto& userId : unique) result[userId] = share;
        return result;
    }
};

class ExpenseObserver {
public:
    virtual void onExpenseAdded(const Expense& expense) = 0;
    virtual void onExpenseRejected(const string& groupId, const string& reason) = 0;
    virtual void onSettlementComputed(const vector<Settlement>& settlements) = 0;
    virtual ~ExpenseObserver() {}
};

class ConsoleExpenseObserver : public ExpenseObserver {
public:
    void onExpenseAdded(const Expense& expense) override {
        cout << "Expense " << expense.expenseId << " added: " << formatDouble(expense.amount) << " paid by " << expense.paidBy << endl;
    }
    void onExpenseRejected(const string& groupId, const string& reason) override {
        cout << "Expense rejected for group " << groupId << ": " << reason << endl;
    }
    void onSettlementComputed(const vector<Settlement>& settlements) override {
        cout << "Computed " << settlements.size() << " settlement transactions" << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class InvalidSplitException : public runtime_error {
public: InvalidSplitException(const string& msg) : runtime_error(msg) {}
};
class UserNotInGroupException : public runtime_error {
public: UserNotInGroupException(const string& msg) : runtime_error(msg) {}
};
class InvalidExpenseException : public runtime_error {
public: InvalidExpenseException(const string& msg) : runtime_error(msg) {}
};

// The core expense-sharing engine tying every piece together.
class SplitwiseService {
    map<string, Group> groups;                          // groupId -> Group
    map<string, User> users;                               // userId -> User
    vector<shared_ptr<ExpenseObserver>> observers;            // listeners

public:
    void addUser(User user) { users[user.userId] = user; }              // register a user
    void addGroup(Group group) { groups[group.groupId] = group; }          // register a group
    void addObserver(shared_ptr<ExpenseObserver> observer) { observers.push_back(observer); } // register a listener
    double getBalance(string groupId, string userId) { return groups.at(groupId).getBalance(userId); } // balance lookup through the service, since groups are stored by value

    Expense addExpense(string groupId, string paidBy, double amount, vector<string> participants, shared_ptr<SplitStrategy> strategy, map<string, double> exactAmounts, ExpenseIdFactory& factory) {
        Group& group = groups.at(groupId);                                                    // the group this expense belongs to
        if (amount <= 0) {                                                                        // reject non-positive amounts
            for (auto& obs : observers) obs->onExpenseRejected(groupId, "Invalid amount");
            throw InvalidExpenseException("Amount must be positive");
        }
        if (!group.isMember(paidBy)) {                                                              // payer must be a member
            for (auto& obs : observers) obs->onExpenseRejected(groupId, "Payer not in group");
            throw UserNotInGroupException("Payer " + paidBy + " is not in group " + groupId);
        }
        for (auto& participant : participants) {                                                      // every participant must be a member
            if (!group.isMember(participant)) {
                for (auto& obs : observers) obs->onExpenseRejected(groupId, "Participant not in group");
                throw UserNotInGroupException("Participant " + participant + " is not in group " + groupId);
            }
        }
        map<string, double> splits = strategy->computeSplits(amount, participants, exactAmounts);       // may throw InvalidSplitException
        string expenseId = factory.nextExpenseId();                                                       // build id
        group.adjustBalance(paidBy, amount);                                                                // payer is credited the full amount
        for (auto& pair : splits) group.adjustBalance(pair.first, -pair.second);                              // each participant is debited their share
        Expense expense(expenseId, groupId, paidBy, amount, splits, "expense");                                 // build the record
        for (auto& obs : observers) obs->onExpenseAdded(expense);                                                 // notify
        return expense; // hand back the recorded expense
    }

    vector<Settlement> simplifyDebts(string groupId) {
        Group& group = groups.at(groupId);                                                     // the group to settle up
        map<string, double> balances;                                                             // working copy of every member's balance
        for (auto& memberId : group.memberIds) balances[memberId] = group.getBalance(memberId);       // snapshot balances
        vector<Settlement> settlements;                                                                 // accumulated result

        while (true) {
            string maxCreditor;                                       // member with the largest positive balance
            string maxDebtor;                                            // member with the largest negative balance
            bool first = true;                                              // tracks whether we have picked an initial candidate
            for (auto& pair : balances) {
                if (first || pair.second > balances[maxCreditor]) maxCreditor = pair.first; // track the largest creditor
                if (first || pair.second < balances[maxDebtor]) maxDebtor = pair.first;         // track the largest debtor
                first = false;
            }
            double creditAmount = balances[maxCreditor];                    // how much the creditor is owed
            double debtAmount = -balances[maxDebtor];                          // how much the debtor owes
            if (creditAmount < 0.001 || debtAmount < 0.001) break;                // everyone is settled up
            double settleAmount = min(creditAmount, debtAmount);                    // settle the smaller of the two
            settlements.push_back(Settlement(maxDebtor, maxCreditor, settleAmount));  // record this payment
            balances[maxCreditor] = creditAmount-settleAmount;                          // reduce the creditor's remaining balance
            balances[maxDebtor] = -(debtAmount-settleAmount);                             // reduce the debtor's remaining balance
        }
        for (auto& obs : observers) obs->onSettlementComputed(settlements);                 // notify
        return settlements; // the minimal-effort list of payments
    }
};


int main() {
    SplitwiseService service;
    service.addObserver(make_shared<ConsoleExpenseObserver>());
    ExpenseIdFactory factory;
    service.addUser(User("Alice", "Alice"));
    service.addUser(User("Bob", "Bob"));
    Group flat("G1", "Flat");
    flat.addMember("Alice");
    flat.addMember("Bob");
    service.addGroup(flat);

    service.addExpense("G1", "Alice", 100.0, {"Alice", "Bob"}, make_shared<EqualSplitStrategy>(), {}, factory);
    try {
        service.addExpense("G1", "Dave", 40.0, {"Alice"}, make_shared<EqualSplitStrategy>(), {}, factory);
    } catch (const UserNotInGroupException& e) {
        cout << "Error: " << e.what() << endl;
    }
    try {
        service.addExpense("G1", "Alice", 0.0, {"Alice", "Bob"}, make_shared<EqualSplitStrategy>(), {}, factory);
    } catch (const InvalidExpenseException& e) {
        cout << "Error: " << e.what() << endl;
    }

    vector<Settlement> settlements = service.simplifyDebts("G1");
    for (auto& s : settlements) {
        cout << s.fromUserId << " pays " << s.toUserId << " amount " << formatDouble(s.amount) << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static string FormatDouble(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }

    static void Main(string[] args)
    {
        SplitwiseService service = new SplitwiseService();
        service.AddObserver(new ConsoleExpenseObserver());
        ExpenseIdFactory factory = new ExpenseIdFactory();
        service.AddUser(new User("Alice", "Alice"));
        service.AddUser(new User("Bob", "Bob"));
        Group flat = new Group("G1", "Flat");
        flat.AddMember("Alice");
        flat.AddMember("Bob");
        service.AddGroup(flat);

        service.AddExpense("G1", "Alice", 100.0, new List<string> { "Alice", "Bob" }, new EqualSplitStrategy(), null, factory);
        try
        {
            service.AddExpense("G1", "Dave", 40.0, new List<string> { "Alice" }, new EqualSplitStrategy(), null, factory);
        }
        catch (UserNotInGroupException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
        try
        {
            service.AddExpense("G1", "Alice", 0.0, new List<string> { "Alice", "Bob" }, new EqualSplitStrategy(), null, factory);
        }
        catch (InvalidExpenseException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }

        List<Settlement> settlements = service.SimplifyDebts("G1");
        foreach (Settlement s in settlements)
        {
            Console.WriteLine(s.GetFromUserId() + " pays " + s.GetToUserId() + " amount " + FormatDouble(s.GetAmount()));
        }
    }
}

class InvalidSplitException : Exception
{
    public InvalidSplitException(string msg) : base(msg) { }
}

class UserNotInGroupException : Exception
{
    public UserNotInGroupException(string msg) : base(msg) { }
}

class InvalidExpenseException : Exception
{
    public InvalidExpenseException(string msg) : base(msg) { }
}

class SplitwiseService
{
    private readonly Dictionary<string, Group> groups = new Dictionary<string, Group>();
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly List<ExpenseObserver> observers = new List<ExpenseObserver>();
    private readonly object sync = new object();

    public void AddUser(User user) { users[user.GetUserId()] = user; }
    public void AddGroup(Group group) { groups[group.GetGroupId()] = group; }
    public void AddObserver(ExpenseObserver observer) { observers.Add(observer); }

    public Expense AddExpense(string groupId, string paidBy, double amount, List<string> participants, SplitStrategy strategy, Dictionary<string, double> exactAmounts, ExpenseIdFactory factory)
    {
        lock (sync)
        {
            Group group = groups[groupId];
            if (amount <= 0)
            {
                foreach (ExpenseObserver obs in observers) obs.OnExpenseRejected(groupId, "Invalid amount");
                throw new InvalidExpenseException("Amount must be positive");
            }
            if (!group.IsMember(paidBy))
            {
                foreach (ExpenseObserver obs in observers) obs.OnExpenseRejected(groupId, "Payer not in group");
                throw new UserNotInGroupException("Payer " + paidBy + " is" + " not in group " + groupId);
            }
            foreach (string participant in participants)
            {
                if (!group.IsMember(participant))
                {
                    foreach (ExpenseObserver obs in observers) obs.OnExpenseRejected(groupId, "Participant not in group");
                    throw new UserNotInGroupException("Participant " + participant + " is" + " not in group " + groupId);
                }
            }
            Dictionary<string, double> splits = strategy.ComputeSplits(amount, participants, exactAmounts);
            string expenseId = factory.NextExpenseId();
            group.AdjustBalance(paidBy, amount);
            foreach (KeyValuePair<string, double> entry in splits)
            {
                group.AdjustBalance(entry.Key, -entry.Value);
            }
            Expense expense = new Expense(expenseId, groupId, paidBy, amount, splits, "expense");
            foreach (ExpenseObserver obs in observers) obs.OnExpenseAdded(expense);
            return expense;
        }
    }

    public List<Settlement> SimplifyDebts(string groupId)
    {
        Group group = groups[groupId];
        Dictionary<string, double> balances = new Dictionary<string, double>();
        foreach (string memberId in group.GetMemberIds().OrderBy(m => m, StringComparer.Ordinal)) balances[memberId] = group.GetBalance(memberId);
        List<Settlement> settlements = new List<Settlement>();

        while (true)
        {
            string maxCreditor = null;
            string maxDebtor = null;
            foreach (KeyValuePair<string, double> entry in balances)
            {
                if (maxCreditor == null || entry.Value > balances[maxCreditor]) maxCreditor = entry.Key;
                if (maxDebtor == null || entry.Value < balances[maxDebtor]) maxDebtor = entry.Key;
            }
            double creditAmount = balances[maxCreditor];
            double debtAmount = -balances[maxDebtor];
            if (creditAmount < 0.001 || debtAmount < 0.001) break;
            double settleAmount = Math.Min(creditAmount, debtAmount);
            settlements.Add(new Settlement(maxDebtor, maxCreditor, settleAmount));
            balances[maxCreditor] = creditAmount - settleAmount;
            balances[maxDebtor] = -(debtAmount - settleAmount);
        }
        foreach (ExpenseObserver obs in observers) obs.OnSettlementComputed(settlements);
        return settlements;
    }
}

class User
{
    private readonly string userId;
    private readonly string name;

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string GetUserId() { return userId; }
    public string GetName() { return name; }
}

class Group
{
    private readonly string groupId;
    private readonly string name;
    private readonly HashSet<string> memberIds = new HashSet<string>();
    private readonly Dictionary<string, double> netBalances = new Dictionary<string, double>();

    public Group(string groupId, string name)
    {
        this.groupId = groupId;
        this.name = name;
    }

    public string GetGroupId() { return groupId; }

    public void AddMember(string userId)
    {
        memberIds.Add(userId);
        if (!netBalances.ContainsKey(userId)) netBalances[userId] = 0.0;
    }

    public bool IsMember(string userId) { return memberIds.Contains(userId); }
    public HashSet<string> GetMemberIds() { return memberIds; }

    public double GetBalance(string userId)
    {
        double balance;
        return netBalances.TryGetValue(userId, out balance) ? balance : 0.0;
    }

    public void AdjustBalance(string userId, double amount) { netBalances[userId] = GetBalance(userId) + amount; }
}

class Expense
{
    private readonly string expenseId;
    private readonly string groupId;
    private readonly string paidBy;
    private readonly double amount;
    private readonly Dictionary<string, double> splits;
    private readonly string description;

    public Expense(string expenseId, string groupId, string paidBy, double amount, Dictionary<string, double> splits, string description)
    {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public string GetExpenseId() { return expenseId; }
    public string GetPaidBy() { return paidBy; }
    public double GetAmount() { return amount; }
    public Dictionary<string, double> GetSplits() { return splits; }
}

class Settlement
{
    private readonly string fromUserId;
    private readonly string toUserId;
    private readonly double amount;

    public Settlement(string fromUserId, string toUserId, double amount)
    {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public string GetFromUserId() { return fromUserId; }
    public string GetToUserId() { return toUserId; }
    public double GetAmount() { return amount; }
}

class ExpenseIdFactory
{
    private int expenseCounter = 0;

    public string NextExpenseId()
    {
        expenseCounter++;
        return "EXP" + expenseCounter;
    }
}

interface SplitStrategy
{
    Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts);
}

class EqualSplitStrategy : SplitStrategy
{
    public Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts)
    {
        List<string> unique = participants.Distinct().ToList();
        double share = amount / unique.Count;
        Dictionary<string, double> result = new Dictionary<string, double>();
        foreach (string userId in unique) result[userId] = share;
        return result;
    }
}

interface ExpenseObserver
{
    void OnExpenseAdded(Expense expense);
    void OnExpenseRejected(string groupId, string reason);
    void OnSettlementComputed(List<Settlement> settlements);
}

class ConsoleExpenseObserver : ExpenseObserver
{
    public void OnExpenseAdded(Expense expense)
    {
        Console.WriteLine("Expense " + expense.GetExpenseId() + " added: " + Program.FormatDouble(expense.GetAmount()) + " paid by " + expense.GetPaidBy());
    }

    public void OnExpenseRejected(string groupId, string reason)
    {
        Console.WriteLine("Expense rejected for group " + groupId + ": " + reason);
    }

    public void OnSettlementComputed(List<Settlement> settlements)
    {
        Console.WriteLine("Computed " + settlements.Count + " settlement transactions");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sort"
	"strconv"
	"sync"
)

type InvalidSplitException struct {
	msg string
}

func (e *InvalidSplitException) Error() string { return e.msg }

type UserNotInGroupException struct {
	msg string
}

func (e *UserNotInGroupException) Error() string { return e.msg }

type InvalidExpenseException struct {
	msg string
}

func (e *InvalidExpenseException) Error() string { return e.msg }

type SplitwiseService struct {
	mu        sync.Mutex
	groups    map[string]*Group
	users     map[string]*User
	observers []ExpenseObserver
}

func NewSplitwiseService() *SplitwiseService {
	return &SplitwiseService{groups: map[string]*Group{}, users: map[string]*User{}}
}

func (s *SplitwiseService) AddUser(user *User)    { s.users[user.GetUserID()] = user }
func (s *SplitwiseService) AddGroup(group *Group) { s.groups[group.GetGroupID()] = group }
func (s *SplitwiseService) AddObserver(observer ExpenseObserver) {
	s.observers = append(s.observers, observer)
}

func (s *SplitwiseService) AddExpense(groupID, paidBy string, amount float64, participants []string, strategy SplitStrategy, exactAmounts map[string]float64, factory *ExpenseIdFactory) (*Expense, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	group := s.groups[groupID]
	if amount <= 0 {
		for _, obs := range s.observers {
			obs.OnExpenseRejected(groupID, "Invalid amount")
		}
		return nil, &InvalidExpenseException{msg: "Amount must be positive"}
	}
	if !group.IsMember(paidBy) {
		for _, obs := range s.observers {
			obs.OnExpenseRejected(groupID, "Payer not in group")
		}
		return nil, &UserNotInGroupException{msg: "Payer " + paidBy + " is not in group " + groupID}
	}
	for _, participant := range participants {
		if !group.IsMember(participant) {
			for _, obs := range s.observers {
				obs.OnExpenseRejected(groupID, "Participant not in group")
			}
			return nil, &UserNotInGroupException{msg: "Participant " + participant + " is not in group " + groupID}
		}
	}
	splits, err := strategy.ComputeSplits(amount, participants, exactAmounts)
	if err != nil {
		return nil, err
	}
	expenseID := factory.NextExpenseId()
	group.AdjustBalance(paidBy, amount)
	for _, userID := range sortedKeys(splits) {
		group.AdjustBalance(userID, -splits[userID])
	}
	expense := NewExpense(expenseID, groupID, paidBy, amount, splits, "expense")
	for _, obs := range s.observers {
		obs.OnExpenseAdded(expense)
	}
	return expense, nil
}

func (s *SplitwiseService) SimplifyDebts(groupID string) []*Settlement {
	group := s.groups[groupID]
	balances := map[string]float64{}
	memberIDs := []string{}
	for memberID := range group.GetMemberIDs() {
		memberIDs = append(memberIDs, memberID)
	}
	sort.Strings(memberIDs)
	for _, memberID := range memberIDs {
		balances[memberID] = group.GetBalance(memberID)
	}
	settlements := []*Settlement{}

	for {
		maxCreditor := ""
		maxDebtor := ""
		for _, userID := range memberIDs {
			balance := balances[userID]
			if maxCreditor == "" || balance > balances[maxCreditor] {
				maxCreditor = userID
			}
			if maxDebtor == "" || balance < balances[maxDebtor] {
				maxDebtor = userID
			}
		}
		creditAmount := balances[maxCreditor]
		debtAmount := -balances[maxDebtor]
		if creditAmount < 0.001 || debtAmount < 0.001 {
			break
		}
		settleAmount := math.Min(creditAmount, debtAmount)
		settlements = append(settlements, NewSettlement(maxDebtor, maxCreditor, settleAmount))
		balances[maxCreditor] = creditAmount - settleAmount
		balances[maxDebtor] = -(debtAmount - settleAmount)
	}
	for _, obs := range s.observers {
		obs.OnSettlementComputed(settlements)
	}
	return settlements
}

type User struct {
	userID string
	name   string
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name}
}

func (u *User) GetUserID() string { return u.userID }
func (u *User) GetName() string   { return u.name }

type Group struct {
	groupID     string
	name        string
	memberIDs   map[string]bool
	netBalances map[string]float64
}

func NewGroup(groupID, name string) *Group {
	return &Group{groupID: groupID, name: name, memberIDs: map[string]bool{}, netBalances: map[string]float64{}}
}

func (g *Group) GetGroupID() string { return g.groupID }

func (g *Group) AddMember(userID string) {
	g.memberIDs[userID] = true
	if _, ok := g.netBalances[userID]; !ok {
		g.netBalances[userID] = 0.0
	}
}

func (g *Group) IsMember(userID string) bool { return g.memberIDs[userID] }

func (g *Group) GetMemberIDs() map[string]bool { return g.memberIDs }

func (g *Group) GetBalance(userID string) float64 { return g.netBalances[userID] }

func (g *Group) AdjustBalance(userID string, amount float64) {
	g.netBalances[userID] = g.GetBalance(userID) + amount
}

type Expense struct {
	expenseID   string
	groupID     string
	paidBy      string
	amount      float64
	splits      map[string]float64
	description string
}

func NewExpense(expenseID, groupID, paidBy string, amount float64, splits map[string]float64, description string) *Expense {
	return &Expense{expenseID: expenseID, groupID: groupID, paidBy: paidBy, amount: amount, splits: splits, description: description}
}

func (e *Expense) GetExpenseID() string          { return e.expenseID }
func (e *Expense) GetPaidBy() string             { return e.paidBy }
func (e *Expense) GetAmount() float64            { return e.amount }
func (e *Expense) GetSplits() map[string]float64 { return e.splits }

type Settlement struct {
	fromUserID string
	toUserID   string
	amount     float64
}

func NewSettlement(fromUserID, toUserID string, amount float64) *Settlement {
	return &Settlement{fromUserID: fromUserID, toUserID: toUserID, amount: amount}
}

func (s *Settlement) GetFromUserID() string { return s.fromUserID }
func (s *Settlement) GetToUserID() string   { return s.toUserID }
func (s *Settlement) GetAmount() float64    { return s.amount }

type ExpenseIdFactory struct {
	expenseCounter int
}

func (f *ExpenseIdFactory) NextExpenseId() string {
	f.expenseCounter++
	return "EXP" + strconv.Itoa(f.expenseCounter)
}

type SplitStrategy interface {
	ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error)
}

type EqualSplitStrategy struct{}

func (s *EqualSplitStrategy) ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error) {
	seen := map[string]bool{}
	unique := []string{}
	for _, userID := range participants {
		if !seen[userID] {
			seen[userID] = true
			unique = append(unique, userID)
		}
	}
	share := amount / float64(len(unique))
	result := map[string]float64{}
	for _, userID := range unique {
		result[userID] = share
	}
	return result, nil
}

type ExpenseObserver interface {
	OnExpenseAdded(expense *Expense)
	OnExpenseRejected(groupID, reason string)
	OnSettlementComputed(settlements []*Settlement)
}

type ConsoleExpenseObserver struct{}

func (o *ConsoleExpenseObserver) OnExpenseAdded(expense *Expense) {
	fmt.Println("Expense " + expense.GetExpenseID() + " added: " + formatDouble(expense.GetAmount()) + " paid by " + expense.GetPaidBy())
}

func (o *ConsoleExpenseObserver) OnExpenseRejected(groupID, reason string) {
	fmt.Println("Expense rejected for group " + groupID + ": " + reason)
}

func (o *ConsoleExpenseObserver) OnSettlementComputed(settlements []*Settlement) {
	fmt.Printf("Computed %d settlement transactions\n", len(settlements))
}

func formatDouble(value float64) string {
	if value == math.Floor(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

func sortedKeys(m map[string]float64) []string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	return keys
}

func main() {
	service := NewSplitwiseService()
	service.AddObserver(&ConsoleExpenseObserver{})
	factory := &ExpenseIdFactory{}
	service.AddUser(NewUser("Alice", "Alice"))
	service.AddUser(NewUser("Bob", "Bob"))
	flat := NewGroup("G1", "Flat")
	flat.AddMember("Alice")
	flat.AddMember("Bob")
	service.AddGroup(flat)

	service.AddExpense("G1", "Alice", 100.0, []string{"Alice", "Bob"}, &EqualSplitStrategy{}, nil, factory)
	if _, err := service.AddExpense("G1", "Dave", 40.0, []string{"Alice"}, &EqualSplitStrategy{}, nil, factory); err != nil {
		fmt.Println("Error: " + err.Error())
	}
	if _, err := service.AddExpense("G1", "Alice", 0.0, []string{"Alice", "Bob"}, &EqualSplitStrategy{}, nil, factory); err != nil {
		fmt.Println("Error: " + err.Error())
	}

	settlements := service.SimplifyDebts("G1")
	for _, s := range settlements {
		fmt.Println(s.GetFromUserID() + " pays " + s.GetToUserID() + " amount " + formatDouble(s.GetAmount()))
	}
}
```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating an equal-split expense, an exact-split expense, and debt simplification collapsing three nonzero balances into two settlement transactions:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SplitwiseService service = new SplitwiseService();
        service.addObserver(new ConsoleExpenseObserver());
        ExpenseIdFactory factory = new ExpenseIdFactory();

        service.addUser(new User("Alice", "Alice"));
        service.addUser(new User("Bob", "Bob"));
        service.addUser(new User("Carol", "Carol"));

        Group trip = new Group("G1", "Trip");
        trip.addMember("Alice");
        trip.addMember("Bob");
        trip.addMember("Carol");
        service.addGroup(trip);

        service.addExpense("G1", "Alice", 300.0, Arrays.asList("Alice", "Bob", "Carol"), new EqualSplitStrategy(), null, factory);
        service.addExpense("G1", "Bob", 150.0, Arrays.asList("Bob", "Carol"), new EqualSplitStrategy(), null, factory);

        Map<String, Double> exact = new HashMap<>();
        exact.put("Alice", 30.0);
        exact.put("Carol", 60.0);
        service.addExpense("G1", "Carol", 90.0, Arrays.asList("Alice", "Carol"), new ExactSplitStrategy(), exact, factory);

        System.out.println("Alice balance: " + trip.getBalance("Alice"));
        System.out.println("Bob balance: " + trip.getBalance("Bob"));
        System.out.println("Carol balance: " + trip.getBalance("Carol"));

        List<Settlement> settlements = service.simplifyDebts("G1");
        for (Settlement s : settlements) {
            System.out.println(s.getFromUserId() + " pays " + s.getToUserId() + " amount " + s.getAmount());
        }
    }
}

class User {
    private final String userId;
    private final String name;

    public User(String userId, String name) {
        this.userId = userId;
        this.name = name;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
}

class Group {
    private final String groupId;
    private final String name;
    private final Set<String> memberIds = new HashSet<>();
    private final Map<String, Double> netBalances = new HashMap<>();

    public Group(String groupId, String name) {
        this.groupId = groupId;
        this.name = name;
    }

    public String getGroupId() { return groupId; }
    public void addMember(String userId) {
        memberIds.add(userId);
        netBalances.putIfAbsent(userId, 0.0);
    }
    public boolean isMember(String userId) { return memberIds.contains(userId); }
    public Set<String> getMemberIds() { return memberIds; }
    public double getBalance(String userId) { return netBalances.getOrDefault(userId, 0.0); }
    public void adjustBalance(String userId, double amount) { netBalances.merge(userId, amount, Double::sum); }
}

class Expense {
    private final String expenseId;
    private final String groupId;
    private final String paidBy;
    private final double amount;
    private final Map<String, Double> splits;
    private final String description;

    public Expense(String expenseId, String groupId, String paidBy, double amount, Map<String, Double> splits, String description) {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public String getExpenseId() { return expenseId; }
    public String getPaidBy() { return paidBy; }
    public double getAmount() { return amount; }
    public Map<String, Double> getSplits() { return splits; }
}

class Settlement {
    private final String fromUserId;
    private final String toUserId;
    private final double amount;

    public Settlement(String fromUserId, String toUserId, double amount) {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public String getFromUserId() { return fromUserId; }
    public String getToUserId() { return toUserId; }
    public double getAmount() { return amount; }
}

class ExpenseIdFactory {
    private int expenseCounter = 0;

    public String nextExpenseId() {
        expenseCounter++;
        return "EXP" + expenseCounter;
    }
}

interface SplitStrategy {
    Map<String, Double> computeSplits(double amount, List<String> participants, Map<String, Double> exactAmounts);
}

class EqualSplitStrategy implements SplitStrategy {
    @Override
    public Map<String, Double> computeSplits(double amount, List<String> participants, Map<String, Double> exactAmounts) {
        Set<String> unique = new LinkedHashSet<>(participants);
        double share = amount / unique.size();
        Map<String, Double> result = new HashMap<>();
        for (String userId : unique) result.put(userId, share);
        return result;
    }
}

class ExactSplitStrategy implements SplitStrategy {
    @Override
    public Map<String, Double> computeSplits(double amount, List<String> participants, Map<String, Double> exactAmounts) {
        double sum = 0.0;
        for (double v : exactAmounts.values()) sum += v;
        if (Math.abs(sum-amount) > 0.001) throw new InvalidSplitException("Exact splits sum to " + sum + " but expense total is " + amount);
        return exactAmounts;
    }
}

interface ExpenseObserver {
    void onExpenseAdded(Expense expense);
    void onExpenseRejected(String groupId, String reason);
    void onSettlementComputed(List<Settlement> settlements);
}

class ConsoleExpenseObserver implements ExpenseObserver {
    @Override
    public void onExpenseAdded(Expense expense) {
        System.out.println("Expense " + expense.getExpenseId() + " added: " + expense.getAmount() + " paid by " + expense.getPaidBy());
    }

    @Override
    public void onExpenseRejected(String groupId, String reason) {
        System.out.println("Expense rejected for group " + groupId + ": " + reason);
    }

    @Override
    public void onSettlementComputed(List<Settlement> settlements) {
        System.out.println("Computed " + settlements.size() + " settlement transactions");
    }
}

class InvalidSplitException extends RuntimeException {
    public InvalidSplitException(String msg) { super(msg); }
}
class UserNotInGroupException extends RuntimeException {
    public UserNotInGroupException(String msg) { super(msg); }
}
class InvalidExpenseException extends RuntimeException {
    public InvalidExpenseException(String msg) { super(msg); }
}

class SplitwiseService {
    private final Map<String, Group> groups = new HashMap<>();
    private final Map<String, User> users = new HashMap<>();
    private final List<ExpenseObserver> observers = new ArrayList<>();

    public void addUser(User user) { users.put(user.getUserId(), user); }
    public void addGroup(Group group) { groups.put(group.getGroupId(), group); }
    public void addObserver(ExpenseObserver observer) { observers.add(observer); }

    public synchronized Expense addExpense(String groupId, String paidBy, double amount, List<String> participants, SplitStrategy strategy, Map<String, Double> exactAmounts, ExpenseIdFactory factory) {
        Group group = groups.get(groupId);
        if (amount <= 0) {
            for (ExpenseObserver obs : observers) obs.onExpenseRejected(groupId, "Invalid amount");
            throw new InvalidExpenseException("Amount must be positive");
        }
        if (!group.isMember(paidBy)) {
            for (ExpenseObserver obs : observers) obs.onExpenseRejected(groupId, "Payer not in group");
            throw new UserNotInGroupException("Payer " + paidBy + " is not in group " + groupId);
        }
        for (String participant : participants) {
            if (!group.isMember(participant)) {
                for (ExpenseObserver obs : observers) obs.onExpenseRejected(groupId, "Participant not in group");
                throw new UserNotInGroupException("Participant " + participant + " is not in group " + groupId);
            }
        }
        Map<String, Double> splits = strategy.computeSplits(amount, participants, exactAmounts);
        String expenseId = factory.nextExpenseId();
        group.adjustBalance(paidBy, amount);
        for (Map.Entry<String, Double> entry : splits.entrySet()) {
            group.adjustBalance(entry.getKey(), -entry.getValue());
        }
        Expense expense = new Expense(expenseId, groupId, paidBy, amount, splits, "expense");
        for (ExpenseObserver obs : observers) obs.onExpenseAdded(expense);
        return expense;
    }

    public List<Settlement> simplifyDebts(String groupId) {
        Group group = groups.get(groupId);
        Map<String, Double> balances = new HashMap<>();
        for (String memberId : group.getMemberIds()) balances.put(memberId, group.getBalance(memberId));
        List<Settlement> settlements = new ArrayList<>();

        while (true) {
            String maxCreditor = null;
            String maxDebtor = null;
            for (Map.Entry<String, Double> entry : balances.entrySet()) {
                if (maxCreditor == null || entry.getValue() > balances.get(maxCreditor)) maxCreditor = entry.getKey();
                if (maxDebtor == null || entry.getValue() < balances.get(maxDebtor)) maxDebtor = entry.getKey();
            }
            double creditAmount = balances.get(maxCreditor);
            double debtAmount = -balances.get(maxDebtor);
            if (creditAmount < 0.001 || debtAmount < 0.001) break;
            double settleAmount = Math.min(creditAmount, debtAmount);
            settlements.add(new Settlement(maxDebtor, maxCreditor, settleAmount));
            balances.put(maxCreditor, creditAmount-settleAmount);
            balances.put(maxDebtor, -(debtAmount-settleAmount));
        }
        for (ExpenseObserver obs : observers) obs.onSettlementComputed(settlements);
        return settlements;
    }
}
```

**python**

```python
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name

class Group:
    def __init__(self, group_id, name):
        self.group_id = group_id
        self.name = name
        self.member_ids = set()
        self.net_balances = {}

    def add_member(self, user_id):
        self.member_ids.add(user_id)
        if user_id not in self.net_balances:
            self.net_balances[user_id] = 0.0

    def is_member(self, user_id):
        return user_id in self.member_ids

    def get_balance(self, user_id):
        return self.net_balances.get(user_id, 0.0)

    def adjust_balance(self, user_id, amount):
        self.net_balances[user_id] = self.net_balances.get(user_id, 0.0) + amount

class Expense:
    def __init__(self, expense_id, group_id, paid_by, amount, splits, description):
        self.expense_id = expense_id
        self.group_id = group_id
        self.paid_by = paid_by
        self.amount = amount
        self.splits = splits
        self.description = description

class Settlement:
    def __init__(self, from_user_id, to_user_id, amount):
        self.from_user_id = from_user_id
        self.to_user_id = to_user_id
        self.amount = amount

class ExpenseIdFactory:
    def __init__(self):
        self.expense_counter = 0

    def next_expense_id(self):
        self.expense_counter += 1
        return f"EXP{self.expense_counter}"

class SplitStrategy:
    def compute_splits(self, amount, participants, exact_amounts): raise NotImplementedError

class EqualSplitStrategy(SplitStrategy):
    def compute_splits(self, amount, participants, exact_amounts):
        unique = list(dict.fromkeys(participants))
        share = amount / len(unique)
        return {user_id: share for user_id in unique}

class ExactSplitStrategy(SplitStrategy):
    def compute_splits(self, amount, participants, exact_amounts):
        total = sum(exact_amounts.values())
        if abs(total-amount) > 0.001:
            raise InvalidSplitException(f"Exact splits sum to {total} but expense total is {amount}")
        return exact_amounts

class ExpenseObserver:
    def on_expense_added(self, expense): raise NotImplementedError
    def on_expense_rejected(self, group_id, reason): raise NotImplementedError
    def on_settlement_computed(self, settlements): raise NotImplementedError

class ConsoleExpenseObserver(ExpenseObserver):
    def on_expense_added(self, expense):
        print(f"Expense {expense.expense_id} added: {expense.amount} paid by {expense.paid_by}")

    def on_expense_rejected(self, group_id, reason):
        print(f"Expense rejected for group {group_id}: {reason}")

    def on_settlement_computed(self, settlements):
        print(f"Computed {len(settlements)} settlement transactions")

class InvalidSplitException(Exception): pass
class UserNotInGroupException(Exception): pass
class InvalidExpenseException(Exception): pass

class SplitwiseService:
    def __init__(self):
        self.groups = {}
        self.users = {}
        self.observers = []

    def add_user(self, user):
        self.users[user.user_id] = user

    def add_group(self, group):
        self.groups[group.group_id] = group

    def add_observer(self, observer):
        self.observers.append(observer)

    def add_expense(self, group_id, paid_by, amount, participants, strategy, exact_amounts, factory):
        group = self.groups[group_id]
        if amount <= 0:
            for obs in self.observers:
                obs.on_expense_rejected(group_id, "Invalid amount")
            raise InvalidExpenseException("Amount must be positive")
        if not group.is_member(paid_by):
            for obs in self.observers:
                obs.on_expense_rejected(group_id, "Payer not in group")
            raise UserNotInGroupException(f"Payer {paid_by} is not in group {group_id}")
        for participant in participants:
            if not group.is_member(participant):
                for obs in self.observers:
                    obs.on_expense_rejected(group_id, "Participant not in group")
                raise UserNotInGroupException(f"Participant {participant} is not in group {group_id}")
        splits = strategy.compute_splits(amount, participants, exact_amounts)
        expense_id = factory.next_expense_id()
        group.adjust_balance(paid_by, amount)
        for user_id, share in splits.items():
            group.adjust_balance(user_id, -share)
        expense = Expense(expense_id, group_id, paid_by, amount, splits, "expense")
        for obs in self.observers:
            obs.on_expense_added(expense)
        return expense

    def simplify_debts(self, group_id):
        group = self.groups[group_id]
        balances = {member_id: group.get_balance(member_id) for member_id in group.member_ids}
        settlements = []

        while True:
            max_creditor = None
            max_debtor = None
            for user_id, balance in balances.items():
                if max_creditor is None or balance > balances[max_creditor]:
                    max_creditor = user_id
                if max_debtor is None or balance < balances[max_debtor]:
                    max_debtor = user_id
            credit_amount = balances[max_creditor]
            debt_amount = -balances[max_debtor]
            if credit_amount < 0.001 or debt_amount < 0.001:
                break
            settle_amount = min(credit_amount, debt_amount)
            settlements.append(Settlement(max_debtor, max_creditor, settle_amount))
            balances[max_creditor] = credit_amount-settle_amount
            balances[max_debtor] = -(debt_amount-settle_amount)

        for obs in self.observers:
            obs.on_settlement_computed(settlements)
        return settlements

def main():
    service = SplitwiseService()
    service.add_observer(ConsoleExpenseObserver())
    factory = ExpenseIdFactory()

    service.add_user(User("Alice", "Alice"))
    service.add_user(User("Bob", "Bob"))
    service.add_user(User("Carol", "Carol"))

    trip = Group("G1", "Trip")
    trip.add_member("Alice")
    trip.add_member("Bob")
    trip.add_member("Carol")
    service.add_group(trip)

    service.add_expense("G1", "Alice", 300.0, ["Alice", "Bob", "Carol"], EqualSplitStrategy(), None, factory)
    service.add_expense("G1", "Bob", 150.0, ["Bob", "Carol"], EqualSplitStrategy(), None, factory)

    exact = {"Alice": 30.0, "Carol": 60.0}
    service.add_expense("G1", "Carol", 90.0, ["Alice", "Carol"], ExactSplitStrategy(), exact, factory)

    print(f"Alice balance: {trip.get_balance('Alice')}")
    print(f"Bob balance: {trip.get_balance('Bob')}")
    print(f"Carol balance: {trip.get_balance('Carol')}")

    settlements = service.simplify_debts("G1")
    for s in settlements:
        print(f"{s.from_user_id} pays {s.to_user_id} amount {s.amount}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <cmath>
#include <stdexcept>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    if (value == floor(value) && fabs(value) < 1e7) {
        char buf[64];
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    char buf[64];
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) break;
    }
    return buf;
}

class User {
public:
    string userId;
    string name;

    User() {}
    User(string id, string n) : userId(id), name(n) {}
};

class Group {
public:
    string groupId;
    string name;
    set<string> memberIds;
    map<string, double> netBalances;

    Group() {}
    Group(string id, string n) : groupId(id), name(n) {}

    void addMember(string userId) {
        memberIds.insert(userId);
        if (netBalances.find(userId) == netBalances.end()) netBalances[userId] = 0.0;
    }
    bool isMember(string userId) { return memberIds.count(userId) > 0; }
    double getBalance(string userId) { return netBalances.count(userId) ? netBalances[userId] : 0.0; }
    void adjustBalance(string userId, double amount) { netBalances[userId] = getBalance(userId) + amount; }
};

class Expense {
public:
    string expenseId;
    string groupId;
    string paidBy;
    double amount;
    map<string, double> splits;
    string description;

    Expense() : amount(0.0) {}
    Expense(string eid, string gid, string payer, double amt, map<string, double> s, string desc)
        : expenseId(eid), groupId(gid), paidBy(payer), amount(amt), splits(s), description(desc) {}
};

class Settlement {
public:
    string fromUserId;
    string toUserId;
    double amount;

    Settlement() : amount(0.0) {}
    Settlement(string from, string to, double amt) : fromUserId(from), toUserId(to), amount(amt) {}
};

class ExpenseIdFactory {
    int expenseCounter = 0;

public:
    string nextExpenseId() {
        expenseCounter++;
        return "EXP" + to_string(expenseCounter);
    }
};

class InvalidSplitException : public runtime_error {
public: InvalidSplitException(const string& msg) : runtime_error(msg) {}
};
class UserNotInGroupException : public runtime_error {
public: UserNotInGroupException(const string& msg) : runtime_error(msg) {}
};
class InvalidExpenseException : public runtime_error {
public: InvalidExpenseException(const string& msg) : runtime_error(msg) {}
};

class SplitStrategy {
public:
    virtual map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) = 0;
    virtual ~SplitStrategy() {}
};

class EqualSplitStrategy : public SplitStrategy {
public:
    map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) override {
        set<string> unique(participants.begin(), participants.end());
        double share = amount / unique.size();
        map<string, double> result;
        for (auto& userId : unique) result[userId] = share;
        return result;
    }
};

class ExactSplitStrategy : public SplitStrategy {
public:
    map<string, double> computeSplits(double amount, vector<string> participants, map<string, double> exactAmounts) override {
        double sum = 0.0;
        for (auto& pair : exactAmounts) sum += pair.second;
        if (abs(sum-amount) > 0.001) throw InvalidSplitException("Exact splits sum to " + formatDouble(sum) + " but expense total is " + formatDouble(amount));
        return exactAmounts;
    }
};

class ExpenseObserver {
public:
    virtual void onExpenseAdded(const Expense& expense) = 0;
    virtual void onExpenseRejected(const string& groupId, const string& reason) = 0;
    virtual void onSettlementComputed(const vector<Settlement>& settlements) = 0;
    virtual ~ExpenseObserver() {}
};

class ConsoleExpenseObserver : public ExpenseObserver {
public:
    void onExpenseAdded(const Expense& expense) override {
        cout << "Expense " << expense.expenseId << " added: " << formatDouble(expense.amount) << " paid by " << expense.paidBy << endl;
    }
    void onExpenseRejected(const string& groupId, const string& reason) override {
        cout << "Expense rejected for group " << groupId << ": " << reason << endl;
    }
    void onSettlementComputed(const vector<Settlement>& settlements) override {
        cout << "Computed " << settlements.size() << " settlement transactions" << endl;
    }
};

class SplitwiseService {
    map<string, Group> groups;
    map<string, User> users;
    vector<shared_ptr<ExpenseObserver>> observers;

public:
    void addUser(User user) { users[user.userId] = user; }
    void addGroup(Group group) { groups[group.groupId] = group; }
    void addObserver(shared_ptr<ExpenseObserver> observer) { observers.push_back(observer); }
    double getBalance(string groupId, string userId) { return groups.at(groupId).getBalance(userId); }

    Expense addExpense(string groupId, string paidBy, double amount, vector<string> participants, shared_ptr<SplitStrategy> strategy, map<string, double> exactAmounts, ExpenseIdFactory& factory) {
        Group& group = groups.at(groupId);
        if (amount <= 0) {
            for (auto& obs : observers) obs->onExpenseRejected(groupId, "Invalid amount");
            throw InvalidExpenseException("Amount must be positive");
        }
        if (!group.isMember(paidBy)) {
            for (auto& obs : observers) obs->onExpenseRejected(groupId, "Payer not in group");
            throw UserNotInGroupException("Payer " + paidBy + " is not in group " + groupId);
        }
        for (auto& participant : participants) {
            if (!group.isMember(participant)) {
                for (auto& obs : observers) obs->onExpenseRejected(groupId, "Participant not in group");
                throw UserNotInGroupException("Participant " + participant + " is not in group " + groupId);
            }
        }
        map<string, double> splits = strategy->computeSplits(amount, participants, exactAmounts);
        string expenseId = factory.nextExpenseId();
        group.adjustBalance(paidBy, amount);
        for (auto& pair : splits) group.adjustBalance(pair.first, -pair.second);
        Expense expense(expenseId, groupId, paidBy, amount, splits, "expense");
        for (auto& obs : observers) obs->onExpenseAdded(expense);
        return expense;
    }

    vector<Settlement> simplifyDebts(string groupId) {
        Group& group = groups.at(groupId);
        map<string, double> balances;
        for (auto& memberId : group.memberIds) balances[memberId] = group.getBalance(memberId);
        vector<Settlement> settlements;

        while (true) {
            string maxCreditor;
            string maxDebtor;
            bool first = true;
            for (auto& pair : balances) {
                if (first || pair.second > balances[maxCreditor]) maxCreditor = pair.first;
                if (first || pair.second < balances[maxDebtor]) maxDebtor = pair.first;
                first = false;
            }
            double creditAmount = balances[maxCreditor];
            double debtAmount = -balances[maxDebtor];
            if (creditAmount < 0.001 || debtAmount < 0.001) break;
            double settleAmount = min(creditAmount, debtAmount);
            settlements.push_back(Settlement(maxDebtor, maxCreditor, settleAmount));
            balances[maxCreditor] = creditAmount-settleAmount;
            balances[maxDebtor] = -(debtAmount-settleAmount);
        }
        for (auto& obs : observers) obs->onSettlementComputed(settlements);
        return settlements;
    }
};

int main() {
    SplitwiseService service;
    service.addObserver(make_shared<ConsoleExpenseObserver>());
    ExpenseIdFactory factory;

    service.addUser(User("Alice", "Alice"));
    service.addUser(User("Bob", "Bob"));
    service.addUser(User("Carol", "Carol"));

    Group trip("G1", "Trip");
    trip.addMember("Alice");
    trip.addMember("Bob");
    trip.addMember("Carol");
    service.addGroup(trip);

    service.addExpense("G1", "Alice", 300.0, {"Alice", "Bob", "Carol"}, make_shared<EqualSplitStrategy>(), {}, factory);
    service.addExpense("G1", "Bob", 150.0, {"Bob", "Carol"}, make_shared<EqualSplitStrategy>(), {}, factory);

    map<string, double> exact = {{"Alice", 30.0}, {"Carol", 60.0}};
    service.addExpense("G1", "Carol", 90.0, {"Alice", "Carol"}, make_shared<ExactSplitStrategy>(), exact, factory);

    cout << "Alice balance: " << formatDouble(service.getBalance("G1", "Alice")) << endl;
    cout << "Bob balance: " << formatDouble(service.getBalance("G1", "Bob")) << endl;
    cout << "Carol balance: " << formatDouble(service.getBalance("G1", "Carol")) << endl;

    vector<Settlement> settlements = service.simplifyDebts("G1");
    for (auto& s : settlements) {
        cout << s.fromUserId << " pays " << s.toUserId << " amount " << formatDouble(s.amount) << endl;
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static string FormatDouble(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }

    static void Main(string[] args)
    {
        SplitwiseService service = new SplitwiseService();
        service.AddObserver(new ConsoleExpenseObserver());
        ExpenseIdFactory factory = new ExpenseIdFactory();

        service.AddUser(new User("Alice", "Alice"));
        service.AddUser(new User("Bob", "Bob"));
        service.AddUser(new User("Carol", "Carol"));

        Group trip = new Group("G1", "Trip");
        trip.AddMember("Alice");
        trip.AddMember("Bob");
        trip.AddMember("Carol");
        service.AddGroup(trip);

        service.AddExpense("G1", "Alice", 300.0, new List<string> { "Alice", "Bob", "Carol" }, new EqualSplitStrategy(), null, factory);
        service.AddExpense("G1", "Bob", 150.0, new List<string> { "Bob", "Carol" }, new EqualSplitStrategy(), null, factory);

        Dictionary<string, double> exact = new Dictionary<string, double>();
        exact["Alice"] = 30.0;
        exact["Carol"] = 60.0;
        service.AddExpense("G1", "Carol", 90.0, new List<string> { "Alice", "Carol" }, new ExactSplitStrategy(), exact, factory);

        Console.WriteLine("Alice balance: " + FormatDouble(trip.GetBalance("Alice")));
        Console.WriteLine("Bob balance: " + FormatDouble(trip.GetBalance("Bob")));
        Console.WriteLine("Carol balance: " + FormatDouble(trip.GetBalance("Carol")));

        List<Settlement> settlements = service.SimplifyDebts("G1");
        foreach (Settlement s in settlements)
        {
            Console.WriteLine(s.GetFromUserId() + " pays " + s.GetToUserId() + " amount " + FormatDouble(s.GetAmount()));
        }
    }
}

class User
{
    private readonly string userId;
    private readonly string name;

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string GetUserId() { return userId; }
    public string GetName() { return name; }
}

class Group
{
    private readonly string groupId;
    private readonly string name;
    private readonly HashSet<string> memberIds = new HashSet<string>();
    private readonly Dictionary<string, double> netBalances = new Dictionary<string, double>();

    public Group(string groupId, string name)
    {
        this.groupId = groupId;
        this.name = name;
    }

    public string GetGroupId() { return groupId; }

    public void AddMember(string userId)
    {
        memberIds.Add(userId);
        if (!netBalances.ContainsKey(userId)) netBalances[userId] = 0.0;
    }

    public bool IsMember(string userId) { return memberIds.Contains(userId); }
    public HashSet<string> GetMemberIds() { return memberIds; }

    public double GetBalance(string userId)
    {
        double balance;
        return netBalances.TryGetValue(userId, out balance) ? balance : 0.0;
    }

    public void AdjustBalance(string userId, double amount) { netBalances[userId] = GetBalance(userId) + amount; }
}

class Expense
{
    private readonly string expenseId;
    private readonly string groupId;
    private readonly string paidBy;
    private readonly double amount;
    private readonly Dictionary<string, double> splits;
    private readonly string description;

    public Expense(string expenseId, string groupId, string paidBy, double amount, Dictionary<string, double> splits, string description)
    {
        this.expenseId = expenseId;
        this.groupId = groupId;
        this.paidBy = paidBy;
        this.amount = amount;
        this.splits = splits;
        this.description = description;
    }

    public string GetExpenseId() { return expenseId; }
    public string GetPaidBy() { return paidBy; }
    public double GetAmount() { return amount; }
    public Dictionary<string, double> GetSplits() { return splits; }
}

class Settlement
{
    private readonly string fromUserId;
    private readonly string toUserId;
    private readonly double amount;

    public Settlement(string fromUserId, string toUserId, double amount)
    {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.amount = amount;
    }

    public string GetFromUserId() { return fromUserId; }
    public string GetToUserId() { return toUserId; }
    public double GetAmount() { return amount; }
}

class ExpenseIdFactory
{
    private int expenseCounter = 0;

    public string NextExpenseId()
    {
        expenseCounter++;
        return "EXP" + expenseCounter;
    }
}

interface SplitStrategy
{
    Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts);
}

class EqualSplitStrategy : SplitStrategy
{
    public Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts)
    {
        List<string> unique = participants.Distinct().ToList();
        double share = amount / unique.Count;
        Dictionary<string, double> result = new Dictionary<string, double>();
        foreach (string userId in unique) result[userId] = share;
        return result;
    }
}

class ExactSplitStrategy : SplitStrategy
{
    public Dictionary<string, double> ComputeSplits(double amount, List<string> participants, Dictionary<string, double> exactAmounts)
    {
        double sum = 0.0;
        foreach (double v in exactAmounts.Values) sum += v;
        if (Math.Abs(sum - amount) > 0.001) throw new InvalidSplitException("Exact splits sum to " + Program.FormatDouble(sum) + " but expense total is " + Program.FormatDouble(amount));
        return exactAmounts;
    }
}

interface ExpenseObserver
{
    void OnExpenseAdded(Expense expense);
    void OnExpenseRejected(string groupId, string reason);
    void OnSettlementComputed(List<Settlement> settlements);
}

class ConsoleExpenseObserver : ExpenseObserver
{
    public void OnExpenseAdded(Expense expense)
    {
        Console.WriteLine("Expense " + expense.GetExpenseId() + " added: " + Program.FormatDouble(expense.GetAmount()) + " paid by " + expense.GetPaidBy());
    }

    public void OnExpenseRejected(string groupId, string reason)
    {
        Console.WriteLine("Expense rejected for group " + groupId + ": " + reason);
    }

    public void OnSettlementComputed(List<Settlement> settlements)
    {
        Console.WriteLine("Computed " + settlements.Count + " settlement transactions");
    }
}

class InvalidSplitException : Exception
{
    public InvalidSplitException(string msg) : base(msg) { }
}

class UserNotInGroupException : Exception
{
    public UserNotInGroupException(string msg) : base(msg) { }
}

class InvalidExpenseException : Exception
{
    public InvalidExpenseException(string msg) : base(msg) { }
}

class SplitwiseService
{
    private readonly Dictionary<string, Group> groups = new Dictionary<string, Group>();
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly List<ExpenseObserver> observers = new List<ExpenseObserver>();
    private readonly object sync = new object();

    public void AddUser(User user) { users[user.GetUserId()] = user; }
    public void AddGroup(Group group) { groups[group.GetGroupId()] = group; }
    public void AddObserver(ExpenseObserver observer) { observers.Add(observer); }

    public Expense AddExpense(string groupId, string paidBy, double amount, List<string> participants, SplitStrategy strategy, Dictionary<string, double> exactAmounts, ExpenseIdFactory factory)
    {
        lock (sync)
        {
            Group group = groups[groupId];
            if (amount <= 0)
            {
                foreach (ExpenseObserver obs in observers) obs.OnExpenseRejected(groupId, "Invalid amount");
                throw new InvalidExpenseException("Amount must be positive");
            }
            if (!group.IsMember(paidBy))
            {
                foreach (ExpenseObserver obs in observers) obs.OnExpenseRejected(groupId, "Payer not in group");
                throw new UserNotInGroupException("Payer " + paidBy + " is" + " not in group " + groupId);
            }
            foreach (string participant in participants)
            {
                if (!group.IsMember(participant))
                {
                    foreach (ExpenseObserver obs in observers) obs.OnExpenseRejected(groupId, "Participant not in group");
                    throw new UserNotInGroupException("Participant " + participant + " is" + " not in group " + groupId);
                }
            }
            Dictionary<string, double> splits = strategy.ComputeSplits(amount, participants, exactAmounts);
            string expenseId = factory.NextExpenseId();
            group.AdjustBalance(paidBy, amount);
            foreach (KeyValuePair<string, double> entry in splits)
            {
                group.AdjustBalance(entry.Key, -entry.Value);
            }
            Expense expense = new Expense(expenseId, groupId, paidBy, amount, splits, "expense");
            foreach (ExpenseObserver obs in observers) obs.OnExpenseAdded(expense);
            return expense;
        }
    }

    public List<Settlement> SimplifyDebts(string groupId)
    {
        Group group = groups[groupId];
        Dictionary<string, double> balances = new Dictionary<string, double>();
        foreach (string memberId in group.GetMemberIds().OrderBy(m => m, StringComparer.Ordinal)) balances[memberId] = group.GetBalance(memberId);
        List<Settlement> settlements = new List<Settlement>();

        while (true)
        {
            string maxCreditor = null;
            string maxDebtor = null;
            foreach (KeyValuePair<string, double> entry in balances)
            {
                if (maxCreditor == null || entry.Value > balances[maxCreditor]) maxCreditor = entry.Key;
                if (maxDebtor == null || entry.Value < balances[maxDebtor]) maxDebtor = entry.Key;
            }
            double creditAmount = balances[maxCreditor];
            double debtAmount = -balances[maxDebtor];
            if (creditAmount < 0.001 || debtAmount < 0.001) break;
            double settleAmount = Math.Min(creditAmount, debtAmount);
            settlements.Add(new Settlement(maxDebtor, maxCreditor, settleAmount));
            balances[maxCreditor] = creditAmount - settleAmount;
            balances[maxDebtor] = -(debtAmount - settleAmount);
        }
        foreach (ExpenseObserver obs in observers) obs.OnSettlementComputed(settlements);
        return settlements;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sort"
	"strconv"
	"sync"
)

type User struct {
	userID string
	name   string
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name}
}

func (u *User) GetUserID() string { return u.userID }
func (u *User) GetName() string   { return u.name }

type Group struct {
	groupID     string
	name        string
	memberIDs   map[string]bool
	netBalances map[string]float64
}

func NewGroup(groupID, name string) *Group {
	return &Group{groupID: groupID, name: name, memberIDs: map[string]bool{}, netBalances: map[string]float64{}}
}

func (g *Group) GetGroupID() string { return g.groupID }

func (g *Group) AddMember(userID string) {
	g.memberIDs[userID] = true
	if _, ok := g.netBalances[userID]; !ok {
		g.netBalances[userID] = 0.0
	}
}

func (g *Group) IsMember(userID string) bool { return g.memberIDs[userID] }

func (g *Group) GetMemberIDs() map[string]bool { return g.memberIDs }

func (g *Group) GetBalance(userID string) float64 { return g.netBalances[userID] }

func (g *Group) AdjustBalance(userID string, amount float64) {
	g.netBalances[userID] = g.GetBalance(userID) + amount
}

type Expense struct {
	expenseID   string
	groupID     string
	paidBy      string
	amount      float64
	splits      map[string]float64
	description string
}

func NewExpense(expenseID, groupID, paidBy string, amount float64, splits map[string]float64, description string) *Expense {
	return &Expense{expenseID: expenseID, groupID: groupID, paidBy: paidBy, amount: amount, splits: splits, description: description}
}

func (e *Expense) GetExpenseID() string          { return e.expenseID }
func (e *Expense) GetPaidBy() string             { return e.paidBy }
func (e *Expense) GetAmount() float64            { return e.amount }
func (e *Expense) GetSplits() map[string]float64 { return e.splits }

type Settlement struct {
	fromUserID string
	toUserID   string
	amount     float64
}

func NewSettlement(fromUserID, toUserID string, amount float64) *Settlement {
	return &Settlement{fromUserID: fromUserID, toUserID: toUserID, amount: amount}
}

func (s *Settlement) GetFromUserID() string { return s.fromUserID }
func (s *Settlement) GetToUserID() string   { return s.toUserID }
func (s *Settlement) GetAmount() float64    { return s.amount }

type ExpenseIdFactory struct {
	expenseCounter int
}

func (f *ExpenseIdFactory) NextExpenseId() string {
	f.expenseCounter++
	return "EXP" + strconv.Itoa(f.expenseCounter)
}

type SplitStrategy interface {
	ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error)
}

type EqualSplitStrategy struct{}

func (s *EqualSplitStrategy) ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error) {
	seen := map[string]bool{}
	unique := []string{}
	for _, userID := range participants {
		if !seen[userID] {
			seen[userID] = true
			unique = append(unique, userID)
		}
	}
	share := amount / float64(len(unique))
	result := map[string]float64{}
	for _, userID := range unique {
		result[userID] = share
	}
	return result, nil
}

type ExactSplitStrategy struct{}

func (s *ExactSplitStrategy) ComputeSplits(amount float64, participants []string, exactAmounts map[string]float64) (map[string]float64, error) {
	sum := 0.0
	for _, v := range exactAmounts {
		sum += v
	}
	if math.Abs(sum-amount) > 0.001 {
		return nil, &InvalidSplitException{msg: "Exact splits sum to " + formatDouble(sum) + " but expense total is " + formatDouble(amount)}
	}
	return exactAmounts, nil
}

type ExpenseObserver interface {
	OnExpenseAdded(expense *Expense)
	OnExpenseRejected(groupID, reason string)
	OnSettlementComputed(settlements []*Settlement)
}

type ConsoleExpenseObserver struct{}

func (o *ConsoleExpenseObserver) OnExpenseAdded(expense *Expense) {
	fmt.Println("Expense " + expense.GetExpenseID() + " added: " + formatDouble(expense.GetAmount()) + " paid by " + expense.GetPaidBy())
}

func (o *ConsoleExpenseObserver) OnExpenseRejected(groupID, reason string) {
	fmt.Println("Expense rejected for group " + groupID + ": " + reason)
}

func (o *ConsoleExpenseObserver) OnSettlementComputed(settlements []*Settlement) {
	fmt.Printf("Computed %d settlement transactions\n", len(settlements))
}

type InvalidSplitException struct {
	msg string
}

func (e *InvalidSplitException) Error() string { return e.msg }

type UserNotInGroupException struct {
	msg string
}

func (e *UserNotInGroupException) Error() string { return e.msg }

type InvalidExpenseException struct {
	msg string
}

func (e *InvalidExpenseException) Error() string { return e.msg }

type SplitwiseService struct {
	mu        sync.Mutex
	groups    map[string]*Group
	users     map[string]*User
	observers []ExpenseObserver
}

func NewSplitwiseService() *SplitwiseService {
	return &SplitwiseService{groups: map[string]*Group{}, users: map[string]*User{}}
}

func (s *SplitwiseService) AddUser(user *User)    { s.users[user.GetUserID()] = user }
func (s *SplitwiseService) AddGroup(group *Group) { s.groups[group.GetGroupID()] = group }
func (s *SplitwiseService) AddObserver(observer ExpenseObserver) {
	s.observers = append(s.observers, observer)
}

func (s *SplitwiseService) AddExpense(groupID, paidBy string, amount float64, participants []string, strategy SplitStrategy, exactAmounts map[string]float64, factory *ExpenseIdFactory) (*Expense, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	group := s.groups[groupID]
	if amount <= 0 {
		for _, obs := range s.observers {
			obs.OnExpenseRejected(groupID, "Invalid amount")
		}
		return nil, &InvalidExpenseException{msg: "Amount must be positive"}
	}
	if !group.IsMember(paidBy) {
		for _, obs := range s.observers {
			obs.OnExpenseRejected(groupID, "Payer not in group")
		}
		return nil, &UserNotInGroupException{msg: "Payer " + paidBy + " is not in group " + groupID}
	}
	for _, participant := range participants {
		if !group.IsMember(participant) {
			for _, obs := range s.observers {
				obs.OnExpenseRejected(groupID, "Participant not in group")
			}
			return nil, &UserNotInGroupException{msg: "Participant " + participant + " is not in group " + groupID}
		}
	}
	splits, err := strategy.ComputeSplits(amount, participants, exactAmounts)
	if err != nil {
		return nil, err
	}
	expenseID := factory.NextExpenseId()
	group.AdjustBalance(paidBy, amount)
	for _, userID := range sortedKeys(splits) {
		group.AdjustBalance(userID, -splits[userID])
	}
	expense := NewExpense(expenseID, groupID, paidBy, amount, splits, "expense")
	for _, obs := range s.observers {
		obs.OnExpenseAdded(expense)
	}
	return expense, nil
}

func (s *SplitwiseService) SimplifyDebts(groupID string) []*Settlement {
	group := s.groups[groupID]
	balances := map[string]float64{}
	memberIDs := []string{}
	for memberID := range group.GetMemberIDs() {
		memberIDs = append(memberIDs, memberID)
	}
	sort.Strings(memberIDs)
	for _, memberID := range memberIDs {
		balances[memberID] = group.GetBalance(memberID)
	}
	settlements := []*Settlement{}

	for {
		maxCreditor := ""
		maxDebtor := ""
		for _, userID := range memberIDs {
			balance := balances[userID]
			if maxCreditor == "" || balance > balances[maxCreditor] {
				maxCreditor = userID
			}
			if maxDebtor == "" || balance < balances[maxDebtor] {
				maxDebtor = userID
			}
		}
		creditAmount := balances[maxCreditor]
		debtAmount := -balances[maxDebtor]
		if creditAmount < 0.001 || debtAmount < 0.001 {
			break
		}
		settleAmount := math.Min(creditAmount, debtAmount)
		settlements = append(settlements, NewSettlement(maxDebtor, maxCreditor, settleAmount))
		balances[maxCreditor] = creditAmount - settleAmount
		balances[maxDebtor] = -(debtAmount - settleAmount)
	}
	for _, obs := range s.observers {
		obs.OnSettlementComputed(settlements)
	}
	return settlements
}

func formatDouble(value float64) string {
	if value == math.Floor(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

func sortedKeys(m map[string]float64) []string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	return keys
}

func main() {
	service := NewSplitwiseService()
	service.AddObserver(&ConsoleExpenseObserver{})
	factory := &ExpenseIdFactory{}

	service.AddUser(NewUser("Alice", "Alice"))
	service.AddUser(NewUser("Bob", "Bob"))
	service.AddUser(NewUser("Carol", "Carol"))

	trip := NewGroup("G1", "Trip")
	trip.AddMember("Alice")
	trip.AddMember("Bob")
	trip.AddMember("Carol")
	service.AddGroup(trip)

	service.AddExpense("G1", "Alice", 300.0, []string{"Alice", "Bob", "Carol"}, &EqualSplitStrategy{}, nil, factory)
	service.AddExpense("G1", "Bob", 150.0, []string{"Bob", "Carol"}, &EqualSplitStrategy{}, nil, factory)

	exact := map[string]float64{"Alice": 30.0, "Carol": 60.0}
	service.AddExpense("G1", "Carol", 90.0, []string{"Alice", "Carol"}, &ExactSplitStrategy{}, exact, factory)

	fmt.Println("Alice balance: " + formatDouble(trip.GetBalance("Alice")))
	fmt.Println("Bob balance: " + formatDouble(trip.GetBalance("Bob")))
	fmt.Println("Carol balance: " + formatDouble(trip.GetBalance("Carol")))

	settlements := service.SimplifyDebts("G1")
	for _, s := range settlements {
		fmt.Println(s.GetFromUserID() + " pays " + s.GetToUserID() + " amount " + formatDouble(s.GetAmount()))
	}
}
```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/splitwise/
  User.java
  Group.java
  Expense.java
  Settlement.java
  ExpenseIdFactory.java
  SplitStrategy.java
  EqualSplitStrategy.java
  ExactSplitStrategy.java
  ExpenseObserver.java
  ConsoleExpenseObserver.java
  SplitwiseService.java
  exceptions/
    InvalidSplitException.java
    UserNotInGroupException.java
    InvalidExpenseException.java
  Main.java
```

**python**

```python
splitwise/
  __init__.py
  user.py
  group.py
  expense.py
  settlement.py
  expense_id_factory.py
  split_strategy.py
  expense_observer.py
  exceptions.py
  splitwise_service.py
  main.py
```

**cpp**

```cpp
splitwise/
  include/
    User.h
    Group.h
    Expense.h
    Settlement.h
    ExpenseIdFactory.h
    SplitStrategy.h
    ExpenseObserver.h
    Exceptions.h
    SplitwiseService.h
  src/
    ExpenseIdFactory.cpp
    EqualSplitStrategy.cpp
    ExactSplitStrategy.cpp
    SplitwiseService.cpp
    main.cpp
```

**csharp**

```csharp
splitwise/
  User.cs
  Group.cs
  Expense.cs
  Settlement.cs
  ExpenseIdFactory.cs
  SplitStrategy.cs
  ExpenseObserver.cs
  Exceptions.cs
  SplitwiseService.cs
  Program.cs
```

**go**

```go
splitwise/
  user.go
  group.go
  expense.go
  settlement.go
  expense_id_factory.go
  split_strategy.go
  expense_observer.go
  exceptions.go
  splitwise_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/main/java/splitwise/",
            "  User.java",
            "  Group.java",
            "  Expense.java",
            "  Settlement.java",
            "  ExpenseIdFactory.java",
            "  SplitStrategy.java",
            "  EqualSplitStrategy.java",
            "  ExactSplitStrategy.java",
            "  ExpenseObserver.java",
            "  ConsoleExpenseObserver.java",
            "  SplitwiseService.java",
            "  exceptions/",
            "    InvalidSplitException.java",
            "    UserNotInGroupException.java",
            "    InvalidExpenseException.java",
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

- Why greedily pair the largest creditor against the largest debtor rather than settling expenses pairwise as they happen? Because settling every individual expense pairwise can require far more transactions than necessary; netting balances first and then simplifying produces noticeably fewer real-world payments, which is the entire point of the feature.
- Is the greedy algorithm guaranteed to produce the mathematically minimum number of transactions? Not in every case, that general problem is NP-hard, but the greedy largest-versus-largest pairing is simple, fast, and empirically very close to optimal, which is why it is the standard answer in interviews and in Splitwise itself.
- How would you extend this to record when a settlement is actually paid? Add a recordSettlement method that behaves like a two-person expense, adjusting both parties' balances directly without going through a SplitStrategy at all.

---

## Trade-offs & Alternative Designs

- **Greedy simplification vs an exact minimum-transaction solver:** greedy runs in O(n log n) and is simple to implement and reason about, at the cost of not being provably optimal; an exact solver could find fewer transactions in rare cases but is far more complex and slower, overkill for most group sizes.
- **Running net balance per member vs replaying every expense on read:** a running balance gives O(1) reads at the cost of needing careful synchronization on writes; replaying every expense would always be correct by construction but scale poorly as a group's expense history grows.
- **Immutable expenses vs editable expenses:** immutability keeps balance bookkeeping simple and auditable, at the cost of needing a correcting entry rather than a true edit when someone makes a mistake entering an expense.

---

## Production Considerations & Best Practices

- Persist users, groups, expenses, and per-member balances in a relational database using the schema in the Database Design section.
- Emit expense and settlement events to a message queue so downstream systems (push notifications, activity feeds) can consume them asynchronously instead of via in-process observers.
- Cache each group's current balances in memory or a fast key-value store, invalidated on every new expense, to keep simplifyDebts fast for large, active groups.
- Add audit logging around every balance mutation, since money-adjacent bugs are far more costly to leave silently unnoticed than in most other domains.
