# Library Management System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: TCS, Infosys, Wipro · Full Access

Source: https://algorithmxlr8.io/lld-problems/library-management-system

## Content

## 1. Problem Statement

Design a **Library Management System** that lets members check out physical copies of books. A book title may have several physical copies. Checkout must be blocked when a member has **too many active loans** or **too much unpaid fine balance**. When every copy of a title is checked out, a member joins a **hold queue** instead of being turned away, and is automatically granted the next available copy when one is returned. Returning a copy **computes an overdue fine**, capped at a maximum per loan so a badly overdue book cannot generate an unbounded charge.- **Actors:** Member (checks out, returns books), LibraryService (the core orchestrator).
- **Scope:** a single branch catalog with multiple copies per title, loan-limit and fine-limit eligibility, hold queues, and capped overdue fines.

The distinguishing mechanic is a fine-balance eligibility gate (a member with too much unpaid fine cannot borrow more, regardless of loan count) combined with a per-loan fine cap, layered ahead of the familiar per-copy checkout and FIFO hold-queue mechanic.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Catalog:** define books, each with a category (REGULAR, PREMIUM) and one or more physical copies.
- **Checkout:** a member requests a book; the system assigns an available copy if the member is eligible.
- **Eligibility:** a checkout is blocked if the member already has too many active loans, or too much unpaid fine balance.
- **Hold queue:** if the member is eligible but no copy is free, the member joins a FIFO hold queue for that title.
- **Return:** returning a copy computes an overdue fine (capped) and, if the hold queue is non-empty, automatically grants the copy to the longest-waiting member.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/library-management-system/1784902613624-584216253.png)

- **Scalability:** supporting many books, copies, and members must not require touching existing checkout logic.
- **Extensibility:** new eligibility rules or fine schemes should plug in without rewriting the service.
- **Maintainability:** eligibility checking, notification, and copy creation are isolated in their own classes.
- **Performance:** finding a free copy is O(copies of that title), which stays small in practice.
- **Thread safety:** two members checking out the last copy of a title concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should the loan-limit and fine-limit thresholds be configurable per member tier, or fixed system-wide?
- Should a promoted hold recheck the member's eligibility (loans, fines) at promotion time, in case it changed while waiting?
- Is there a maximum hold-queue length per title, or is it unbounded?
- Should fines be paid explicitly (reducing outstandingFines), or does that happen outside this system's scope?
- Should reference-only (non-circulating) books be modeled as a category that can never be checked out?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Loan duration and fine rate depend only on the book's category (REGULAR: 14-day loan, 0.5 per day fine, capped at 5; PREMIUM: 7-day loan, 1.0 per day fine, capped at 10).
- Eligibility (loan limit, fine limit) is checked at both checkout time and hold-placement time, but **not re-checked when a held member is later promoted**, matching the same simplification used in Course Registration System.
- Paying down outstandingFines is out of scope; this design only accrues fines on return.
- The hold queue is unbounded, like Course Registration System's waitlist, not capacity-bounded like Airline Management System's overbooking limit.

---

## 6. Core Entities

The design centers on **five core entities**:

![](../images/library-management-system/1784902615276-443291096.png)

- **Book:** a catalog title with a category driving loan duration and fine rate.
- **BookCopy:** one physical copy with a status (AVAILABLE, CHECKED_OUT).
- **BookCategory:** an enum (REGULAR, PREMIUM).
- **Member:** tracks outstanding fine balance.
- **Loan:** ties a member to a copy, with checkout day, due day, and fine.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/library-management-system/1784902616757-722770615.png)

- **Book to BookCopy** is one-to-many.
- **Book to Hold Queue** is one-to-one, one queue per title.
- **Member to Loan** is one-to-many.
- **Loan to BookCopy** is many-to-one.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/library-management-system/1784902629687-425723107.png)

---

## 9. Design Patterns Used

Three patterns keep eligibility, notification, and copy creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Eligibility, Duration and Fines)

**Why needed:** loan limits, fine limits, loan durations, and fine rates are all policy decisions that change independently of the checkout workflow.

![](../images/library-management-system/1784902618666-334719731.png)

**Why it is the best fit:** a new policy (e.g., a stricter fine cap during a fine amnesty period) is a new strategy implementation, with zero changes to LibraryService. **What it solves:** it isolates frequently-revised library policy from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** loan creation, rejection, holds, and returns are all events a real library system would want to react to (email reminders, fine statements).

![](../images/library-management-system/1784902620176-302674846.png)

**Why it is the best fit:** LibraryService does not need to know who is listening. **What it solves:** it decouples the core checkout workflow from side effects.

### 9.3 Factory Pattern (Copy Creation)

**Why needed:** copy id generation should not be scattered across catalog setup code.

![](../images/library-management-system/1784902621754-592661448.png)

**Why it is the best fit:** acquiring more copies of a popular title becomes a single factory call. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Book:** attributes bookId, title, category; responsibility: describe a catalog title.
- **BookCopy:** attributes copyId, bookId, status; responsibility: track whether one physical copy is free.
- **BookCopyFactory:** method createCopies(book, count); responsibility: generate title-prefixed copy ids.
- **Member:** attributes memberId, name, outstandingFines; responsibility: track fine balance relevant to eligibility.
- **Loan:** attributes loanId, memberId, copyId, checkoutDay, dueDay, fine, status; responsibility: capture one loan end-to-end.
- **LibraryService:** the orchestrator; responsibility: check eligibility, assign or hold copies, compute fines on return, process hold promotions, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/library-management-system/1784902623299-339658922.png)

- **BorrowingEligibilityStrategy:** checkEligibility(member, activeLoanCount): returns null if eligible, or a rejection reason string; also supplies loanDurationDays and fineForDaysLate by category.
- **LibraryObserver:** onLoanCreated / onLoanRejected / onHoldPlaced / onLoanReturned: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful checkout**, a **hold placed** when no copy is free, and a **return that computes a fine and promotes a held member**.

### 12.1 Successful Checkout

![](../images/library-management-system/1784902631701-422148628.png)

### 12.2 Hold Placed (No Copy Available)

![](../images/library-management-system/1784902633437-791604017.png)

### 12.3 Return with Fine and Hold Promotion

![](../images/library-management-system/1784902635024-882974776.png)

---

## 13. Important Workflows

The **end-to-end happy path**, alongside its rejection and hold branches, looks like this:

![](../images/library-management-system/1784902624888-964344527.png)

- **Happy path:** checkout → eligible → copy free → ACTIVE loan with due date set.
- **Rejection path:** checkout → loan limit reached or fine limit exceeded → rejected.
- **Hold path:** checkout → eligible → no copy free → join FIFO hold queue.
- **Return path:** return → compute fine from days late (capped) → free the copy → if hold queue non-empty, promote the longest-waiting member into a new loan.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **checkout(memberId, bookId):** validates eligibility, then assigns a copy or joins the hold queue, or throws if ineligible.
- **returnBook(loanId, returnDay):** computes and applies the overdue fine, frees the copy, and promotes a held member if applicable.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/library-management-system/1784902626474-455251316.png)

- **BorrowingNotEligibleException:** the member has too many active loans or too much unpaid fine balance.
- **InvalidLoanException:** an unknown member, book, or loan id.
- **LoanNotActiveException:** returnBook is called on a loan that is not currently ACTIVE (already returned).

---

## 16. Concurrency Considerations

The **critical race** is two members checking out the last available copy of a title at the same moment.

![](../images/library-management-system/1784902627972-359146577.png)

Synchronizing the copy-search-and-assign step per book ensures the check and the status update happen **atomically**, so only one checkout can ever claim the last copy.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new eligibility rule (membership tier, age restriction) is a new BorrowingEligibilityStrategy implementation.
- A new notification channel (SMS, due-date reminder emails) is a new LibraryObserver implementation.
- A new book category (REFERENCE, never circulating) is a new enum value plus a rule in the eligibility strategy.
- A payment feature to reduce outstandingFines can be added as a new service method without touching checkout or return logic.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** BookCopy tracks state, BorrowingEligibilityStrategy decides eligibility and fines, LibraryObserver reacts to events, each for one reason to change.
- **Open/Closed:** new eligibility or notification behavior extends via new classes, not edits to LibraryService.
- **Liskov Substitution:** any BorrowingEligibilityStrategy or LibraryObserver implementation can replace another without breaking the service.
- **Interface Segregation:** LibraryObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** LibraryService depends on the BorrowingEligibilityStrategy and LibraryObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A book returned exactly on its due day accrues no fine.
- A fine that would exceed the category's cap is clamped to the cap rather than growing unbounded.
- A member exactly at the loan limit (not over it) is still rejected, since the check is "at or above" the max.
- Returning the same loan twice throws LoanNotActiveException on the second call.

---

## 20. Complexity Analysis

- **checkout:** O(copies of the title) to find a free copy, plus O(active loans of the member) for the eligibility count.
- **returnBook:** O(1) to free the copy and compute the fine, plus O(1) to pop the head of the hold queue.
- **Space:** O(copies + loans + held) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/library-management-system/1784902636929-322848377.png)

- An index on BookCopy(bookId, status) speeds up the "find a free copy of this title" query.
- An index on Loan(memberId, status) speeds up counting a member's active loans for eligibility checks.

---

## 22. Improvements & Follow-Up Questions

- Re-check eligibility at hold-promotion time in case the member's loan count or fine balance changed while waiting.
- Add an explicit payFine(memberId, amount) method to reduce outstandingFines.
- Support renewals (extending the due date) when no hold exists for the title.
- In a distributed deployment, move copy-status locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

Book, BookCategory, BookCopy, CopyStatus and BookCopyFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Book book = new Book("B1", "Design Patterns", BookCategory.PREMIUM);
        BookCopyFactory factory = new BookCopyFactory();
        java.util.List<BookCopy> copies = factory.createCopies(book.getBookId(), 3);
        System.out.println("Book " + book.getBookId() + ": " + book.getTitle() + ", category " + book.getCategory());
        copies.get(0).setStatus(CopyStatus.CHECKED_OUT);
        for (BookCopy copy : copies) {
            System.out.println("Copy " + copy.getCopyId() + " of " + copy.getBookId() + " is " + copy.getStatus() + ", available " + copy.isAvailable());
        }
    }
}

// Book category drives loan duration and fine rate.
enum BookCategory {
    REGULAR, // standard circulation title
    PREMIUM  // new release, shorter loan, higher fine
}

// Lifecycle status of a single physical copy.
enum CopyStatus {
    AVAILABLE,    // free to be checked out
    CHECKED_OUT   // currently with a member
}

// A catalog title, which may have several physical copies.
class Book {
    private final String bookId;         // unique id, e.g. B1
    private final String title;          // display title
    private final BookCategory category; // policy tier

    public Book(String bookId, String title, BookCategory category) {
        this.bookId = bookId;     // store id
        this.title = title;        // store title
        this.category = category;  // store category
    }

    public String getBookId() { return bookId; }         // id getter
    public String getTitle() { return title; }             // title getter
    public BookCategory getCategory() { return category; } // category getter
}

// One physical copy of a book.
class BookCopy {
    private final String copyId; // unique id, e.g. B1-C1
    private final String bookId; // which title this copy belongs to
    private CopyStatus status;   // current lifecycle state

    public BookCopy(String copyId, String bookId) {
        this.copyId = copyId;  // store id
        this.bookId = bookId;   // store title reference
        this.status = CopyStatus.AVAILABLE; // new copies start free
    }

    public String getCopyId() { return copyId; }       // id getter
    public String getBookId() { return bookId; }         // book getter
    public CopyStatus getStatus() { return status; }     // status getter
    public void setStatus(CopyStatus status) { this.status = status; } // status setter
    public boolean isAvailable() { return status == CopyStatus.AVAILABLE; } // convenience check
}

// Creates copies with title-prefixed ids for a book.
class BookCopyFactory {
    public java.util.List<BookCopy> createCopies(String bookId, int count) {
        java.util.List<BookCopy> created = new java.util.ArrayList<>(); // result list
        for (int i = 1; i <= count; i++) {                                // create 'count' copies
            created.add(new BookCopy(bookId + "-C" + i, bookId));          // e.g. B1-C1
        }
        return created; // hand back the new copies
    }
}
```

**python**

```python
from enum import Enum

# Book category drives loan duration and fine rate.
class BookCategory(Enum):
    REGULAR = "REGULAR"  # standard circulation title
    PREMIUM = "PREMIUM"  # new release, shorter loan, higher fine

# Lifecycle status of a single physical copy.
class CopyStatus(Enum):
    AVAILABLE = "AVAILABLE"       # free to be checked out
    CHECKED_OUT = "CHECKED_OUT"  # currently with a member

# A catalog title, which may have several physical copies.
class Book:
    def __init__(self, book_id, title, category):
        self.book_id = book_id  # unique id, e.g. B1
        self.title = title        # display title
        self.category = category  # policy tier

# One physical copy of a book.
class BookCopy:
    def __init__(self, copy_id, book_id):
        self.copy_id = copy_id  # unique id, e.g. B1-C1
        self.book_id = book_id    # which title this copy belongs to
        self.status = CopyStatus.AVAILABLE  # new copies start free

    def is_available(self):
        return self.status == CopyStatus.AVAILABLE  # convenience check

# Creates copies with title-prefixed ids for a book.
class BookCopyFactory:
    def create_copies(self, book_id, count):
        created = []                                    # result list
        for i in range(1, count + 1):                     # create 'count' copies
            created.append(BookCopy(f"{book_id}-C{i}", book_id))  # e.g. B1-C1
        return created  # hand back the new copies

def main():
    book = Book("B1", "Design Patterns", BookCategory.PREMIUM)
    factory = BookCopyFactory()
    copies = factory.create_copies(book.book_id, 3)
    print(f"Book {book.book_id}: {book.title}, category {book.category.name}")
    copies[0].status = CopyStatus.CHECKED_OUT
    for copy in copies:
        print(f"Copy {copy.copy_id} of {copy.book_id} is {copy.status.name}, available {str(copy.is_available()).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// Book category drives loan duration and fine rate.
enum class BookCategory { REGULAR, PREMIUM };

// Lifecycle status of a single physical copy.
enum class CopyStatus { AVAILABLE, CHECKED_OUT };

// A catalog title, which may have several physical copies.
class Book {
public:
    string bookId;          // unique id, e.g. B1
    string title;             // display title
    BookCategory category;    // policy tier

    Book() {}
    Book(string id, string t, BookCategory cat) : bookId(id), title(t), category(cat) {}
    // constructor stores id, title, and category
};

// One physical copy of a book.
class BookCopy {
public:
    string copyId;      // unique id, e.g. B1-C1
    string bookId;       // which title this copy belongs to
    CopyStatus status;   // current lifecycle state

    BookCopy() {}
    BookCopy(string cId, string bId) : copyId(cId), bookId(bId), status(CopyStatus::AVAILABLE) {}
    // constructor stores ids and starts the copy as AVAILABLE

    bool isAvailable() const { return status == CopyStatus::AVAILABLE; } // convenience check
};

// Creates copies with title-prefixed ids for a book.
class BookCopyFactory {
public:
    vector<BookCopy> createCopies(string bookId, int count) {
        vector<BookCopy> created;                      // result list
        for (int i = 1; i <= count; i++) {               // create 'count' copies
            created.push_back(BookCopy(bookId + "-C" + to_string(i), bookId)); // e.g. B1-C1
        }
        return created; // hand back the new copies
    }
};

string categoryName(BookCategory category) {
    return category == BookCategory::PREMIUM ? "PREMIUM" : "REGULAR";
}

string statusName(CopyStatus status) {
    return status == CopyStatus::AVAILABLE ? "AVAILABLE" : "CHECKED_OUT";
}

int main() {
    Book book("B1", "Design Patterns", BookCategory::PREMIUM);
    BookCopyFactory factory;
    vector<BookCopy> copies = factory.createCopies(book.bookId, 3);
    cout << "Book " << book.bookId << ": " << book.title << ", category " << categoryName(book.category) << endl;
    copies[0].status = CopyStatus::CHECKED_OUT;
    for (const BookCopy& copy : copies) {
        cout << "Copy " << copy.copyId << " of " << copy.bookId << " is " << statusName(copy.status) << ", available " << (copy.isAvailable() ? "true" : "false") << endl;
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
        Book book = new Book("B1", "Design Patterns", BookCategory.PREMIUM);
        BookCopyFactory factory = new BookCopyFactory();
        List<BookCopy> copies = factory.CreateCopies(book.BookId, 3);
        Console.WriteLine("Book " + book.BookId + ": " + book.Title + ", category " + book.Category);
        copies[0].Status = CopyStatus.CHECKED_OUT;
        foreach (BookCopy copy in copies)
        {
            Console.WriteLine("Copy " + copy.CopyId + " of " + copy.BookId + " is " + copy.Status + ", available " + copy.IsAvailable().ToString().ToLower());
        }
    }
}

enum BookCategory { REGULAR, PREMIUM }
enum CopyStatus { AVAILABLE, CHECKED_OUT }

class Book
{
    public string BookId { get; private set; }
    public string Title { get; private set; }
    public BookCategory Category { get; private set; }

    public Book(string bookId, string title, BookCategory category)
    {
        BookId = bookId;
        Title = title;
        Category = category;
    }
}

class BookCopy
{
    public string CopyId { get; private set; }
    public string BookId { get; private set; }
    public CopyStatus Status { get; set; }

    public BookCopy(string copyId, string bookId)
    {
        CopyId = copyId;
        BookId = bookId;
        Status = CopyStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == CopyStatus.AVAILABLE;
    }
}

class BookCopyFactory
{
    public List<BookCopy> CreateCopies(string bookId, int count)
    {
        List<BookCopy> created = new List<BookCopy>();
        for (int i = 1; i <= count; i++)
        {
            created.Add(new BookCopy(bookId + "-C" + i, bookId));
        }
        return created;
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

type BookCategory int

const (
	REGULAR BookCategory = iota
	PREMIUM
)

func (c BookCategory) String() string {
	if c == PREMIUM {
		return "PREMIUM"
	}
	return "REGULAR"
}

type CopyStatus int

const (
	AVAILABLE CopyStatus = iota
	CHECKED_OUT
)

func (s CopyStatus) String() string {
	if s == CHECKED_OUT {
		return "CHECKED_OUT"
	}
	return "AVAILABLE"
}

type Book struct {
	bookID   string
	title    string
	category BookCategory
}

func NewBook(bookID, title string, category BookCategory) *Book {
	return &Book{bookID: bookID, title: title, category: category}
}

func (b *Book) BookID() string         { return b.bookID }
func (b *Book) Title() string          { return b.title }
func (b *Book) Category() BookCategory { return b.category }

type BookCopy struct {
	copyID string
	bookID string
	status CopyStatus
}

func NewBookCopy(copyID, bookID string) *BookCopy {
	return &BookCopy{copyID: copyID, bookID: bookID, status: AVAILABLE}
}

func (c *BookCopy) CopyID() string              { return c.copyID }
func (c *BookCopy) BookID() string              { return c.bookID }
func (c *BookCopy) Status() CopyStatus          { return c.status }
func (c *BookCopy) SetStatus(status CopyStatus) { c.status = status }
func (c *BookCopy) IsAvailable() bool           { return c.status == AVAILABLE }

type BookCopyFactory struct{}

func (f *BookCopyFactory) CreateCopies(bookID string, count int) []*BookCopy {
	created := []*BookCopy{}
	for i := 1; i <= count; i++ {
		created = append(created, NewBookCopy(bookID+"-C"+strconv.Itoa(i), bookID))
	}
	return created
}

func main() {
	book := NewBook("B1", "Design Patterns", PREMIUM)
	factory := &BookCopyFactory{}
	copies := factory.CreateCopies(book.BookID(), 3)
	fmt.Println("Book " + book.BookID() + ": " + book.Title() + ", category " + book.Category().String())
	copies[0].SetStatus(CHECKED_OUT)
	for _, c := range copies {
		fmt.Println("Copy " + c.CopyID() + " of " + c.BookID() + " is " + c.Status().String() + ", available " + strconv.FormatBool(c.IsAvailable()))
	}
}

```

BorrowingEligibilityStrategy, LimitAndFineEligibilityStrategy, Member and Loan:

**java**

```java
public class Main {
    private static String describe(String reason) {
        return reason == null ? "eligible" : reason;
    }

    public static void main(String[] args) {
        BorrowingEligibilityStrategy strategy = new LimitAndFineEligibilityStrategy();
        Member alice = new Member("Alice", "Alice", 0.0);
        Member carol = new Member("Carol", "Carol", 6.0);
        System.out.println("Alice with 0 loans: " + describe(strategy.checkEligibility(alice, 0)));
        System.out.println("Alice with 3 loans: " + describe(strategy.checkEligibility(alice, 3)));
        System.out.println("Carol with 0 loans: " + describe(strategy.checkEligibility(carol, 0)));
        System.out.println("PREMIUM loan days: " + strategy.loanDurationDays(BookCategory.PREMIUM));
        System.out.println("REGULAR loan days: " + strategy.loanDurationDays(BookCategory.REGULAR));
        System.out.println("PREMIUM fine for 3 days late: " + strategy.fineForDaysLate(BookCategory.PREMIUM, 3));
        System.out.println("REGULAR fine for 30 days late: " + strategy.fineForDaysLate(BookCategory.REGULAR, 30));
        System.out.println("REGULAR fine on the due day: " + strategy.fineForDaysLate(BookCategory.REGULAR, 0));
        Loan loan = new Loan("LOAN-1", alice.getMemberId(), "B1-C1", "B1", 0, strategy.loanDurationDays(BookCategory.PREMIUM));
        System.out.println("Loan " + loan.getLoanId() + " for " + loan.getMemberId() + ", copy " + loan.getCopyId() + ", due day " + loan.getDueDay() + ", status " + loan.getStatus());
        double fine = strategy.fineForDaysLate(BookCategory.PREMIUM, 10 - loan.getDueDay());
        loan.setFine(fine);
        loan.setStatus("RETURNED");
        alice.addFine(fine);
        System.out.println("Loan " + loan.getLoanId() + " " + loan.getStatus() + " with fine " + loan.getFine() + ", " + alice.getName() + " now owes " + alice.getOutstandingFines());
    }
}

enum BookCategory { REGULAR, PREMIUM }

// Strategy interface: eligibility, loan duration, and fine policy.
interface BorrowingEligibilityStrategy {
    // Returns null if eligible, or a rejection reason string if not.
    String checkEligibility(Member member, int activeLoanCount);
    int loanDurationDays(BookCategory category);          // how many days a loan of this category runs
    double fineForDaysLate(BookCategory category, int daysLate); // fine owed for this many late days
}

// Caps active loans at 3, outstanding fines at 5.0, and applies per-category loan terms.
class LimitAndFineEligibilityStrategy implements BorrowingEligibilityStrategy {
    private static final int MAX_ACTIVE_LOANS = 3;      // loan-count ceiling
    private static final double MAX_OUTSTANDING_FINE = 5.0; // fine-balance ceiling

    @Override
    public String checkEligibility(Member member, int activeLoanCount) {
        if (member.getOutstandingFines() > MAX_OUTSTANDING_FINE) { // fine balance too high
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= MAX_ACTIVE_LOANS) {                  // already at the loan cap
            return "Loan limit reached";
        }
        return null; // eligible: fines are within limit and loan count has room
    }

    @Override
    public int loanDurationDays(BookCategory category) {
        return category == BookCategory.PREMIUM ? 7 : 14; // premium loans are shorter
    }

    @Override
    public double fineForDaysLate(BookCategory category, int daysLate) {
        if (daysLate <= 0) return 0.0;                                // not late, no fine
        double perDay = category == BookCategory.PREMIUM ? 1.0 : 0.5;  // fine rate per category
        double cap = category == BookCategory.PREMIUM ? 10.0 : 5.0;    // maximum fine per loan
        double raw = perDay * daysLate;                                  // uncapped fine
        return Math.min(raw, cap);                                        // clamp to the cap
    }
}

// A library member and their outstanding fine balance.
class Member {
    private final String memberId;  // unique id
    private final String name;      // display name
    private double outstandingFines; // unpaid fine balance

    public Member(String memberId, String name, double outstandingFines) {
        this.memberId = memberId;             // store id
        this.name = name;                      // store name
        this.outstandingFines = outstandingFines; // store starting fine balance
    }

    public String getMemberId() { return memberId; }               // id getter
    public String getName() { return name; }                        // name getter
    public double getOutstandingFines() { return outstandingFines; } // fine getter
    public void addFine(double amount) { outstandingFines += amount; } // accrue a new fine
}

// A single loan of one copy to one member.
class Loan {
    private final String loanId;    // unique id
    private final String memberId;  // who borrowed it
    private final String copyId;    // which physical copy
    private final String bookId;    // which title
    private final int checkoutDay;  // day the loan started
    private final int dueDay;       // day it is due back
    private double fine;             // fine charged on return, 0 until returned
    private String status;           // ACTIVE, RETURNED

    public Loan(String loanId, String memberId, String copyId, String bookId, int checkoutDay, int dueDay) {
        this.loanId = loanId;         // store id
        this.memberId = memberId;      // store member
        this.copyId = copyId;          // store copy
        this.bookId = bookId;          // store title
        this.checkoutDay = checkoutDay; // store checkout day
        this.dueDay = dueDay;           // store due day
        this.fine = 0.0;                 // no fine yet
        this.status = "ACTIVE";          // starts active
    }

    public String getLoanId() { return loanId; }         // id getter
    public String getMemberId() { return memberId; }      // member getter
    public String getCopyId() { return copyId; }          // copy getter
    public String getBookId() { return bookId; }          // book getter
    public int getDueDay() { return dueDay; }              // due day getter
    public double getFine() { return fine; }               // fine getter
    public void setFine(double fine) { this.fine = fine; } // fine setter
    public String getStatus() { return status; }           // status getter
    public void setStatus(String status) { this.status = status; } // status setter
}
```

**python**

```python
from enum import Enum


class BookCategory(Enum):
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"


# Strategy interface: eligibility, loan duration, and fine policy.
class BorrowingEligibilityStrategy:
    def check_eligibility(self, member, active_loan_count):
        raise NotImplementedError  # returns None if eligible, else a rejection reason string

    def loan_duration_days(self, category):
        raise NotImplementedError  # how many days a loan of this category runs

    def fine_for_days_late(self, category, days_late):
        raise NotImplementedError  # fine owed for this many late days

# Caps active loans at 3, outstanding fines at 5.0, and applies per-category loan terms.
class LimitAndFineEligibilityStrategy(BorrowingEligibilityStrategy):
    MAX_ACTIVE_LOANS = 3        # loan-count ceiling
    MAX_OUTSTANDING_FINE = 5.0  # fine-balance ceiling

    def check_eligibility(self, member, active_loan_count):
        if member.outstanding_fines > self.MAX_OUTSTANDING_FINE:  # fine balance too high
            return "Outstanding fines exceed limit"
        if active_loan_count >= self.MAX_ACTIVE_LOANS:               # already at the loan cap
            return "Loan limit reached"
        return None  # eligible: fines are within limit and loan count has room

    def loan_duration_days(self, category):
        return 7 if category == BookCategory.PREMIUM else 14  # premium loans are shorter

    def fine_for_days_late(self, category, days_late):
        if days_late <= 0:
            return 0.0  # not late, no fine
        per_day = 1.0 if category == BookCategory.PREMIUM else 0.5  # fine rate per category
        cap = 10.0 if category == BookCategory.PREMIUM else 5.0      # maximum fine per loan
        raw = per_day * days_late                                      # uncapped fine
        return min(raw, cap)                                             # clamp to the cap

# A library member and their outstanding fine balance.
class Member:
    def __init__(self, member_id, name, outstanding_fines):
        self.member_id = member_id            # unique id
        self.name = name                        # display name
        self.outstanding_fines = outstanding_fines  # unpaid fine balance

    def add_fine(self, amount):
        self.outstanding_fines += amount  # accrue a new fine

# A single loan of one copy to one member.
class Loan:
    def __init__(self, loan_id, member_id, copy_id, book_id, checkout_day, due_day):
        self.loan_id = loan_id          # unique id
        self.member_id = member_id      # who borrowed it
        self.copy_id = copy_id          # which physical copy
        self.book_id = book_id          # which title
        self.checkout_day = checkout_day  # day the loan started
        self.due_day = due_day            # day it is due back
        self.fine = 0.0                    # no fine yet
        self.status = "ACTIVE"              # starts active

def describe(reason):
    return "eligible" if reason is None else reason


def main():
    strategy = LimitAndFineEligibilityStrategy()
    alice = Member("Alice", "Alice", 0.0)
    carol = Member("Carol", "Carol", 6.0)
    print(f"Alice with 0 loans: {describe(strategy.check_eligibility(alice, 0))}")
    print(f"Alice with 3 loans: {describe(strategy.check_eligibility(alice, 3))}")
    print(f"Carol with 0 loans: {describe(strategy.check_eligibility(carol, 0))}")
    print(f"PREMIUM loan days: {strategy.loan_duration_days(BookCategory.PREMIUM)}")
    print(f"REGULAR loan days: {strategy.loan_duration_days(BookCategory.REGULAR)}")
    print(f"PREMIUM fine for 3 days late: {strategy.fine_for_days_late(BookCategory.PREMIUM, 3)}")
    print(f"REGULAR fine for 30 days late: {strategy.fine_for_days_late(BookCategory.REGULAR, 30)}")
    print(f"REGULAR fine on the due day: {strategy.fine_for_days_late(BookCategory.REGULAR, 0)}")
    loan = Loan("LOAN-1", alice.member_id, "B1-C1", "B1", 0, strategy.loan_duration_days(BookCategory.PREMIUM))
    print(f"Loan {loan.loan_id} for {loan.member_id}, copy {loan.copy_id}, due day {loan.due_day}, status {loan.status}")
    fine = strategy.fine_for_days_late(BookCategory.PREMIUM, 10 - loan.due_day)
    loan.fine = fine
    loan.status = "RETURNED"
    alice.add_fine(fine)
    print(f"Loan {loan.loan_id} {loan.status} with fine {loan.fine}, {alice.name} now owes {alice.outstanding_fines}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <algorithm>
using namespace std;

enum class BookCategory { REGULAR, PREMIUM };

// A library member and their outstanding fine balance.
class Member {
public:
    string memberId;         // unique id
    string name;               // display name
    double outstandingFines;   // unpaid fine balance

    Member() {}
    Member(string id, string n, double fines) : memberId(id), name(n), outstandingFines(fines) {}
    // constructor stores id, name, and starting fine balance

    void addFine(double amount) { outstandingFines += amount; } // accrue a new fine
};

// A single loan of one copy to one member.
class Loan {
public:
    string loanId;      // unique id
    string memberId;     // who borrowed it
    string copyId;       // which physical copy
    string bookId;       // which title
    int checkoutDay;      // day the loan started
    int dueDay;           // day it is due back
    double fine;           // fine charged on return, 0 until returned
    string status;         // ACTIVE, RETURNED

    Loan() : fine(0.0) {}
    Loan(string id, string memId, string cId, string bId, int checkout, int due)
        : loanId(id), memberId(memId), copyId(cId), bookId(bId), checkoutDay(checkout), dueDay(due), fine(0.0), status("ACTIVE") {}
    // constructor stores all fields and starts the loan as ACTIVE
};

// Strategy interface: eligibility, loan duration, and fine policy.
class BorrowingEligibilityStrategy {
public:
    // Returns empty string if eligible, or a rejection reason string if not.
    virtual string checkEligibility(const Member& member, int activeLoanCount) = 0;
    virtual int loanDurationDays(BookCategory category) = 0;             // how many days a loan of this category runs
    virtual double fineForDaysLate(BookCategory category, int daysLate) = 0; // fine owed for this many late days
    virtual ~BorrowingEligibilityStrategy() {}
};

// Caps active loans at 3, outstanding fines at 5.0, and applies per-category loan terms.
class LimitAndFineEligibilityStrategy : public BorrowingEligibilityStrategy {
    const int maxActiveLoans = 3;          // loan-count ceiling
    const double maxOutstandingFine = 5.0;  // fine-balance ceiling

public:
    string checkEligibility(const Member& member, int activeLoanCount) override {
        if (member.outstandingFines > maxOutstandingFine) { // fine balance too high
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= maxActiveLoans) {               // already at the loan cap
            return "Loan limit reached";
        }
        return ""; // eligible: fines are within limit and loan count has room
    }

    int loanDurationDays(BookCategory category) override {
        return (category == BookCategory::PREMIUM) ? 7 : 14; // premium loans are shorter
    }

    double fineForDaysLate(BookCategory category, int daysLate) override {
        if (daysLate <= 0) return 0.0;                                  // not late, no fine
        double perDay = (category == BookCategory::PREMIUM) ? 1.0 : 0.5;  // fine rate per category
        double cap = (category == BookCategory::PREMIUM) ? 10.0 : 5.0;    // maximum fine per loan
        double raw = perDay * daysLate;                                     // uncapped fine
        return min(raw, cap);                                                 // clamp to the cap
    }
};

string formatAmount(double value) {
    ostringstream out;
    out << value;
    string text = out.str();
    if (text.find('.') == string::npos) text += ".0";
    return text;
}

string describe(const string& reason) {
    return reason.empty() ? "eligible" : reason;
}

int main() {
    LimitAndFineEligibilityStrategy concreteStrategy;
    BorrowingEligibilityStrategy& strategy = concreteStrategy;
    Member alice("Alice", "Alice", 0.0);
    Member carol("Carol", "Carol", 6.0);
    cout << "Alice with 0 loans: " << describe(strategy.checkEligibility(alice, 0)) << endl;
    cout << "Alice with 3 loans: " << describe(strategy.checkEligibility(alice, 3)) << endl;
    cout << "Carol with 0 loans: " << describe(strategy.checkEligibility(carol, 0)) << endl;
    cout << "PREMIUM loan days: " << strategy.loanDurationDays(BookCategory::PREMIUM) << endl;
    cout << "REGULAR loan days: " << strategy.loanDurationDays(BookCategory::REGULAR) << endl;
    cout << "PREMIUM fine for 3 days late: " << formatAmount(strategy.fineForDaysLate(BookCategory::PREMIUM, 3)) << endl;
    cout << "REGULAR fine for 30 days late: " << formatAmount(strategy.fineForDaysLate(BookCategory::REGULAR, 30)) << endl;
    cout << "REGULAR fine on the due day: " << formatAmount(strategy.fineForDaysLate(BookCategory::REGULAR, 0)) << endl;
    Loan loan("LOAN-1", alice.memberId, "B1-C1", "B1", 0, strategy.loanDurationDays(BookCategory::PREMIUM));
    cout << "Loan " << loan.loanId << " for " << loan.memberId << ", copy " << loan.copyId << ", due day " << loan.dueDay << ", status " << loan.status << endl;
    double fine = strategy.fineForDaysLate(BookCategory::PREMIUM, 10 - loan.dueDay);
    loan.fine = fine;
    loan.status = "RETURNED";
    alice.addFine(fine);
    cout << "Loan " << loan.loanId << " " << loan.status << " with fine " << formatAmount(loan.fine) << ", " << alice.name << " now owes " << formatAmount(alice.outstandingFines) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    private static string Describe(string reason)
    {
        return reason == null ? "eligible" : reason;
    }

    private static string FormatAmount(double value)
    {
        string text = value.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }

    static void Main(string[] args)
    {
        BorrowingEligibilityStrategy strategy = new LimitAndFineEligibilityStrategy();
        Member alice = new Member("Alice", "Alice", 0.0);
        Member carol = new Member("Carol", "Carol", 6.0);
        Console.WriteLine("Alice with 0 loans: " + Describe(strategy.CheckEligibility(alice, 0)));
        Console.WriteLine("Alice with 3 loans: " + Describe(strategy.CheckEligibility(alice, 3)));
        Console.WriteLine("Carol with 0 loans: " + Describe(strategy.CheckEligibility(carol, 0)));
        Console.WriteLine("PREMIUM loan days: " + strategy.LoanDurationDays(BookCategory.PREMIUM));
        Console.WriteLine("REGULAR loan days: " + strategy.LoanDurationDays(BookCategory.REGULAR));
        Console.WriteLine("PREMIUM fine for 3 days late: " + FormatAmount(strategy.FineForDaysLate(BookCategory.PREMIUM, 3)));
        Console.WriteLine("REGULAR fine for 30 days late: " + FormatAmount(strategy.FineForDaysLate(BookCategory.REGULAR, 30)));
        Console.WriteLine("REGULAR fine on the due day: " + FormatAmount(strategy.FineForDaysLate(BookCategory.REGULAR, 0)));
        Loan loan = new Loan("LOAN-1", alice.MemberId, "B1-C1", "B1", 0, strategy.LoanDurationDays(BookCategory.PREMIUM));
        Console.WriteLine("Loan " + loan.LoanId + " for " + loan.MemberId + ", copy " + loan.CopyId + ", due day " + loan.DueDay + ", status " + loan.Status);
        double fine = strategy.FineForDaysLate(BookCategory.PREMIUM, 10 - loan.DueDay);
        loan.Fine = fine;
        loan.Status = "RETURNED";
        alice.AddFine(fine);
        Console.WriteLine("Loan " + loan.LoanId + " " + loan.Status + " with fine " + FormatAmount(loan.Fine) + ", " + alice.Name + " now owes " + FormatAmount(alice.OutstandingFines));
    }
}

enum BookCategory { REGULAR, PREMIUM }

interface BorrowingEligibilityStrategy
{
    string CheckEligibility(Member member, int activeLoanCount);
    int LoanDurationDays(BookCategory category);
    double FineForDaysLate(BookCategory category, int daysLate);
}

class LimitAndFineEligibilityStrategy : BorrowingEligibilityStrategy
{
    private const int MaxActiveLoans = 3;
    private const double MaxOutstandingFine = 5.0;

    public string CheckEligibility(Member member, int activeLoanCount)
    {
        if (member.OutstandingFines > MaxOutstandingFine)
        {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= MaxActiveLoans)
        {
            return "Loan limit reached";
        }
        return null;
    }

    public int LoanDurationDays(BookCategory category)
    {
        return category == BookCategory.PREMIUM ? 7 : 14;
    }

    public double FineForDaysLate(BookCategory category, int daysLate)
    {
        if (daysLate <= 0) return 0.0;
        double perDay = category == BookCategory.PREMIUM ? 1.0 : 0.5;
        double cap = category == BookCategory.PREMIUM ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return Math.Min(raw, cap);
    }
}

class Member
{
    public string MemberId { get; private set; }
    public string Name { get; private set; }
    public double OutstandingFines { get; private set; }

    public Member(string memberId, string name, double outstandingFines)
    {
        MemberId = memberId;
        Name = name;
        OutstandingFines = outstandingFines;
    }

    public void AddFine(double amount)
    {
        OutstandingFines += amount;
    }
}

class Loan
{
    public string LoanId { get; private set; }
    public string MemberId { get; private set; }
    public string CopyId { get; private set; }
    public string BookId { get; private set; }
    public int CheckoutDay { get; private set; }
    public int DueDay { get; private set; }
    public double Fine { get; set; }
    public string Status { get; set; }

    public Loan(string loanId, string memberId, string copyId, string bookId, int checkoutDay, int dueDay)
    {
        LoanId = loanId;
        MemberId = memberId;
        CopyId = copyId;
        BookId = bookId;
        CheckoutDay = checkoutDay;
        DueDay = dueDay;
        Fine = 0.0;
        Status = "ACTIVE";
    }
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

type BookCategory int

const (
	REGULAR BookCategory = iota
	PREMIUM
)

func (c BookCategory) String() string {
	if c == PREMIUM {
		return "PREMIUM"
	}
	return "REGULAR"
}

type BorrowingEligibilityStrategy interface {
	CheckEligibility(member *Member, activeLoanCount int) string
	LoanDurationDays(category BookCategory) int
	FineForDaysLate(category BookCategory, daysLate int) float64
}

const (
	maxActiveLoans     = 3
	maxOutstandingFine = 5.0
)

type LimitAndFineEligibilityStrategy struct{}

func (s *LimitAndFineEligibilityStrategy) CheckEligibility(member *Member, activeLoanCount int) string {
	if member.OutstandingFines() > maxOutstandingFine {
		return "Outstanding fines exceed limit"
	}
	if activeLoanCount >= maxActiveLoans {
		return "Loan limit reached"
	}
	return ""
}

func (s *LimitAndFineEligibilityStrategy) LoanDurationDays(category BookCategory) int {
	if category == PREMIUM {
		return 7
	}
	return 14
}

func (s *LimitAndFineEligibilityStrategy) FineForDaysLate(category BookCategory, daysLate int) float64 {
	if daysLate <= 0 {
		return 0.0
	}
	perDay, limit := 0.5, 5.0
	if category == PREMIUM {
		perDay, limit = 1.0, 10.0
	}
	raw := perDay * float64(daysLate)
	if raw < limit {
		return raw
	}
	return limit
}

type Member struct {
	memberID         string
	name             string
	outstandingFines float64
}

func NewMember(memberID, name string, outstandingFines float64) *Member {
	return &Member{memberID: memberID, name: name, outstandingFines: outstandingFines}
}

func (m *Member) MemberID() string          { return m.memberID }
func (m *Member) Name() string              { return m.name }
func (m *Member) OutstandingFines() float64 { return m.outstandingFines }
func (m *Member) AddFine(amount float64)    { m.outstandingFines += amount }

type Loan struct {
	loanID      string
	memberID    string
	copyID      string
	bookID      string
	checkoutDay int
	dueDay      int
	fine        float64
	status      string
}

func NewLoan(loanID, memberID, copyID, bookID string, checkoutDay, dueDay int) *Loan {
	return &Loan{loanID: loanID, memberID: memberID, copyID: copyID, bookID: bookID, checkoutDay: checkoutDay, dueDay: dueDay, fine: 0.0, status: "ACTIVE"}
}

func (l *Loan) LoanID() string          { return l.loanID }
func (l *Loan) MemberID() string        { return l.memberID }
func (l *Loan) CopyID() string          { return l.copyID }
func (l *Loan) BookID() string          { return l.bookID }
func (l *Loan) DueDay() int             { return l.dueDay }
func (l *Loan) Fine() float64           { return l.fine }
func (l *Loan) SetFine(fine float64)    { l.fine = fine }
func (l *Loan) Status() string          { return l.status }
func (l *Loan) SetStatus(status string) { l.status = status }

func formatAmount(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

func describe(reason string) string {
	if reason == "" {
		return "eligible"
	}
	return reason
}

func main() {
	var strategy BorrowingEligibilityStrategy = &LimitAndFineEligibilityStrategy{}
	alice := NewMember("Alice", "Alice", 0.0)
	carol := NewMember("Carol", "Carol", 6.0)
	fmt.Println("Alice with 0 loans: " + describe(strategy.CheckEligibility(alice, 0)))
	fmt.Println("Alice with 3 loans: " + describe(strategy.CheckEligibility(alice, 3)))
	fmt.Println("Carol with 0 loans: " + describe(strategy.CheckEligibility(carol, 0)))
	fmt.Println("PREMIUM loan days: " + strconv.Itoa(strategy.LoanDurationDays(PREMIUM)))
	fmt.Println("REGULAR loan days: " + strconv.Itoa(strategy.LoanDurationDays(REGULAR)))
	fmt.Println("PREMIUM fine for 3 days late: " + formatAmount(strategy.FineForDaysLate(PREMIUM, 3)))
	fmt.Println("REGULAR fine for 30 days late: " + formatAmount(strategy.FineForDaysLate(REGULAR, 30)))
	fmt.Println("REGULAR fine on the due day: " + formatAmount(strategy.FineForDaysLate(REGULAR, 0)))
	loan := NewLoan("LOAN-1", alice.MemberID(), "B1-C1", "B1", 0, strategy.LoanDurationDays(PREMIUM))
	fmt.Println("Loan " + loan.LoanID() + " for " + loan.MemberID() + ", copy " + loan.CopyID() + ", due day " + strconv.Itoa(loan.DueDay()) + ", status " + loan.Status())
	fine := strategy.FineForDaysLate(PREMIUM, 10-loan.DueDay())
	loan.SetFine(fine)
	loan.SetStatus("RETURNED")
	alice.AddFine(fine)
	fmt.Println("Loan " + loan.LoanID() + " " + loan.Status() + " with fine " + formatAmount(loan.Fine()) + ", " + alice.Name() + " now owes " + formatAmount(alice.OutstandingFines()))
}

```

LibraryObserver, ConsoleLibraryObserver and LibraryService:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        LibraryService service = new LibraryService(new LimitAndFineEligibilityStrategy());
        service.addObserver(new ConsoleLibraryObserver());

        Book b1 = new Book("B1", "Design Patterns", BookCategory.PREMIUM);
        Book b2 = new Book("B2", "Intro to Algorithms", BookCategory.REGULAR);
        service.addBook(b1);
        service.addBook(b2);

        BookCopyFactory factory = new BookCopyFactory();
        service.addCopies(factory.createCopies("B1", 1));
        service.addCopies(factory.createCopies("B2", 1));

        service.addMember(new Member("Alice", "Alice", 0.0));
        service.addMember(new Member("Bob", "Bob", 0.0));
        service.addMember(new Member("Carol", "Carol", 6.0));

        Loan loan1 = service.checkout("Alice", "B1");

        service.checkout("Bob", "B1");

        try {
            service.checkout("Carol", "B2");
        } catch (BorrowingNotEligibleException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.returnBook(loan1.getLoanId(), 10);
    }
}

// Observer interface: reacts to library lifecycle events.
interface LibraryObserver {
    void onLoanCreated(Loan loan);                         // copy assigned
    void onLoanRejected(String memberId, String reason);    // ineligible
    void onHoldPlaced(String memberId, String bookId);      // no copy, joined hold queue
    void onLoanReturned(Loan loan, double fine);            // copy returned, fine computed
}

// Simple observer that prints events to the console.
class ConsoleLibraryObserver implements LibraryObserver {
    @Override
    public void onLoanCreated(Loan loan) {
        System.out.println("Loan " + loan.getLoanId() + " created for " + loan.getMemberId() + ", copy " + loan.getCopyId() + ", due day " + loan.getDueDay());
    }

    @Override
    public void onLoanRejected(String memberId, String reason) {
        System.out.println("Checkout rejected for " + memberId + ": " + reason);
    }

    @Override
    public void onHoldPlaced(String memberId, String bookId) {
        System.out.println("Hold placed for " + memberId + " on book " + bookId);
    }

    @Override
    public void onLoanReturned(Loan loan, double fine) {
        System.out.println("Loan " + loan.getLoanId() + " returned by " + loan.getMemberId() + ", fine " + fine);
    }
}

// Custom exceptions for the realistic failure modes.
class BorrowingNotEligibleException extends RuntimeException {
    public BorrowingNotEligibleException(String msg) { super(msg); }
}
class InvalidLoanException extends RuntimeException {
    public InvalidLoanException(String msg) { super(msg); }
}
class LoanNotActiveException extends RuntimeException {
    public LoanNotActiveException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class LibraryService {
    private final java.util.Map<String, Book> books = new java.util.HashMap<>();          // bookId -> Book
    private final java.util.Map<String, BookCopy> copies = new java.util.HashMap<>();      // copyId -> BookCopy
    private final java.util.Map<String, Member> members = new java.util.HashMap<>();       // memberId -> Member
    private final java.util.Map<String, Loan> loans = new java.util.HashMap<>();           // loanId -> Loan
    private final java.util.Map<String, java.util.List<String>> holds = new java.util.HashMap<>(); // bookId -> FIFO queue of memberIds
    private final BorrowingEligibilityStrategy eligibilityStrategy; // pluggable policy
    private final java.util.List<LibraryObserver> observers = new java.util.ArrayList<>(); // listeners
    private int loanCounter = 0; // simple id generator

    public LibraryService(BorrowingEligibilityStrategy eligibilityStrategy) {
        this.eligibilityStrategy = eligibilityStrategy; // store chosen policy
    }

    public void addBook(Book book) { books.put(book.getBookId(), book); holds.put(book.getBookId(), new java.util.ArrayList<>()); } // register a book and its hold queue
    public void addCopies(java.util.List<BookCopy> newCopies) { for (BookCopy c : newCopies) copies.put(c.getCopyId(), c); } // register copies
    public void addMember(Member member) { members.put(member.getMemberId(), member); } // register a member
    public void addObserver(LibraryObserver observer) { observers.add(observer); }          // register a listener

    private int activeLoanCount(String memberId) {
        int count = 0;                                                // running total
        for (Loan l : loans.values()) {                                 // scan all loans
            if (l.getMemberId().equals(memberId) && "ACTIVE".equals(l.getStatus())) count++; // count active ones
        }
        return count; // total active loans for this member
    }

    private BookCopy findFreeCopy(String bookId) {
        for (BookCopy c : copies.values()) {                             // scan all copies
            if (c.getBookId().equals(bookId) && c.isAvailable()) return c; // first free copy of this title
        }
        return null; // no free copy
    }

    // Checks out a copy if eligible and available, else waitlists, else throws.
    public synchronized Loan checkout(String memberId, String bookId) {
        Member member = members.get(memberId);                          // look up member
        Book book = books.get(bookId);                                    // look up book
        String reason = eligibilityStrategy.checkEligibility(member, activeLoanCount(memberId)); // eligibility check
        if (reason != null) {                                              // not eligible
            for (LibraryObserver obs : observers) obs.onLoanRejected(memberId, reason); // notify
            throw new BorrowingNotEligibleException(reason);
        }
        BookCopy copy = findFreeCopy(bookId);                              // look for a free copy
        if (copy == null) {                                                 // none free
            holds.get(bookId).add(memberId);                                  // enqueue FIFO
            for (LibraryObserver obs : observers) obs.onHoldPlaced(memberId, bookId); // notify
            return null; // no loan yet, just a hold
        }
        copy.setStatus(CopyStatus.CHECKED_OUT);                             // claim the copy
        loanCounter++;                                                       // bump id counter
        String loanId = "LOAN-" + loanCounter;                               // build id
        int dueDay = eligibilityStrategy.loanDurationDays(book.getCategory()); // duration by category
        Loan loan = new Loan(loanId, memberId, copy.getCopyId(), bookId, 0, dueDay); // build loan (checkoutDay 0 for this demo)
        loans.put(loanId, loan);                                              // store it
        for (LibraryObserver obs : observers) obs.onLoanCreated(loan);       // notify
        return loan; // hand back to caller
    }

    // Returns a copy, computes its fine, and promotes the next held member if any.
    public synchronized double returnBook(String loanId, int returnDay) {
        Loan loan = loans.get(loanId);                                    // look up loan
        if (loan == null) throw new InvalidLoanException("Unknown loan: " + loanId);
        if (!"ACTIVE".equals(loan.getStatus())) throw new LoanNotActiveException("Loan " + loanId + " is not active");
        Book book = books.get(loan.getBookId());                          // look up book for category
        int daysLate = Math.max(0, returnDay-loan.getDueDay());            // days beyond due date
        double fine = eligibilityStrategy.fineForDaysLate(book.getCategory(), daysLate); // capped fine
        Member member = members.get(loan.getMemberId());                   // borrower
        member.addFine(fine);                                                // accrue the fine
        loan.setFine(fine);                                                   // record on the loan
        loan.setStatus("RETURNED");                                           // mark returned
        BookCopy copy = copies.get(loan.getCopyId());                        // the copy this loan held
        copy.setStatus(CopyStatus.AVAILABLE);                                  // free it
        for (LibraryObserver obs : observers) obs.onLoanReturned(loan, fine); // notify
        java.util.List<String> queue = holds.get(loan.getBookId());          // this title's hold queue
        if (!queue.isEmpty()) {                                                // someone is waiting
            String promotedMemberId = queue.remove(0);                          // longest-waiting member
            copy.setStatus(CopyStatus.CHECKED_OUT);                              // claim the freed copy
            loanCounter++;                                                        // bump id counter
            String newLoanId = "LOAN-" + loanCounter;                             // build id
            int newDueDay = returnDay + eligibilityStrategy.loanDurationDays(book.getCategory()); // fresh due date
            Loan promotedLoan = new Loan(newLoanId, promotedMemberId, copy.getCopyId(), loan.getBookId(), returnDay, newDueDay); // build loan
            loans.put(newLoanId, promotedLoan);                                    // store it
            for (LibraryObserver obs : observers) obs.onLoanCreated(promotedLoan); // notify
        }
        return fine; // hand back to caller
    }
}

enum BookCategory { REGULAR, PREMIUM }
enum CopyStatus { AVAILABLE, CHECKED_OUT }

class Book {
    private final String bookId;
    private final String title;
    private final BookCategory category;

    public Book(String bookId, String title, BookCategory category) {
        this.bookId = bookId;
        this.title = title;
        this.category = category;
    }

    public String getBookId() { return bookId; }
    public String getTitle() { return title; }
    public BookCategory getCategory() { return category; }
}

class BookCopy {
    private final String copyId;
    private final String bookId;
    private CopyStatus status;

    public BookCopy(String copyId, String bookId) {
        this.copyId = copyId;
        this.bookId = bookId;
        this.status = CopyStatus.AVAILABLE;
    }

    public String getCopyId() { return copyId; }
    public String getBookId() { return bookId; }
    public CopyStatus getStatus() { return status; }
    public void setStatus(CopyStatus status) { this.status = status; }
    public boolean isAvailable() { return status == CopyStatus.AVAILABLE; }
}

class BookCopyFactory {
    public List<BookCopy> createCopies(String bookId, int count) {
        List<BookCopy> created = new ArrayList<>();
        for (int i = 1; i <= count; i++) {
            created.add(new BookCopy(bookId + "-C" + i, bookId));
        }
        return created;
    }
}

interface BorrowingEligibilityStrategy {
    String checkEligibility(Member member, int activeLoanCount);
    int loanDurationDays(BookCategory category);
    double fineForDaysLate(BookCategory category, int daysLate);
}

class LimitAndFineEligibilityStrategy implements BorrowingEligibilityStrategy {
    private static final int MAX_ACTIVE_LOANS = 3;
    private static final double MAX_OUTSTANDING_FINE = 5.0;

    @Override
    public String checkEligibility(Member member, int activeLoanCount) {
        if (member.getOutstandingFines() > MAX_OUTSTANDING_FINE) {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= MAX_ACTIVE_LOANS) {
            return "Loan limit reached";
        }
        return null;
    }

    @Override
    public int loanDurationDays(BookCategory category) {
        return category == BookCategory.PREMIUM ? 7 : 14;
    }

    @Override
    public double fineForDaysLate(BookCategory category, int daysLate) {
        if (daysLate <= 0) return 0.0;
        double perDay = category == BookCategory.PREMIUM ? 1.0 : 0.5;
        double cap = category == BookCategory.PREMIUM ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return Math.min(raw, cap);
    }
}

class Member {
    private final String memberId;
    private final String name;
    private double outstandingFines;

    public Member(String memberId, String name, double outstandingFines) {
        this.memberId = memberId;
        this.name = name;
        this.outstandingFines = outstandingFines;
    }

    public String getMemberId() { return memberId; }
    public String getName() { return name; }
    public double getOutstandingFines() { return outstandingFines; }
    public void addFine(double amount) { outstandingFines += amount; }
}

class Loan {
    private final String loanId;
    private final String memberId;
    private final String copyId;
    private final String bookId;
    private final int checkoutDay;
    private final int dueDay;
    private double fine;
    private String status;

    public Loan(String loanId, String memberId, String copyId, String bookId, int checkoutDay, int dueDay) {
        this.loanId = loanId;
        this.memberId = memberId;
        this.copyId = copyId;
        this.bookId = bookId;
        this.checkoutDay = checkoutDay;
        this.dueDay = dueDay;
        this.fine = 0.0;
        this.status = "ACTIVE";
    }

    public String getLoanId() { return loanId; }
    public String getMemberId() { return memberId; }
    public String getCopyId() { return copyId; }
    public String getBookId() { return bookId; }
    public int getDueDay() { return dueDay; }
    public double getFine() { return fine; }
    public void setFine(double fine) { this.fine = fine; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

```

**python**

```python
# Observer interface: reacts to library lifecycle events.
class LibraryObserver:
    def on_loan_created(self, loan): raise NotImplementedError
    def on_loan_rejected(self, member_id, reason): raise NotImplementedError
    def on_hold_placed(self, member_id, book_id): raise NotImplementedError
    def on_loan_returned(self, loan, fine): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleLibraryObserver(LibraryObserver):
    def on_loan_created(self, loan):
        print(f"Loan {loan.loan_id} created for {loan.member_id}, copy {loan.copy_id}, due day {loan.due_day}")

    def on_loan_rejected(self, member_id, reason):
        print(f"Checkout rejected for {member_id}: {reason}")

    def on_hold_placed(self, member_id, book_id):
        print(f"Hold placed for {member_id} on book {book_id}")

    def on_loan_returned(self, loan, fine):
        print(f"Loan {loan.loan_id} returned by {loan.member_id}, fine {fine}")

# Custom exceptions for the realistic failure modes.
class BorrowingNotEligibleException(Exception): pass
class InvalidLoanException(Exception): pass
class LoanNotActiveException(Exception): pass

# The core orchestrator tying every piece together.
class LibraryService:
    def __init__(self, eligibility_strategy):
        self.books = {}          # bookId -> Book
        self.copies = {}         # copyId -> BookCopy
        self.members = {}        # memberId -> Member
        self.loans = {}          # loanId -> Loan
        self.holds = {}          # bookId -> FIFO queue of memberIds
        self.eligibility_strategy = eligibility_strategy  # pluggable policy
        self.observers = []       # listeners
        self.loan_counter = 0     # simple id generator

    def add_book(self, book):
        self.books[book.book_id] = book  # register a book
        self.holds[book.book_id] = []      # init its hold queue

    def add_copies(self, new_copies):
        for c in new_copies:
            self.copies[c.copy_id] = c  # register a copy

    def add_member(self, member):
        self.members[member.member_id] = member  # register a member

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def _active_loan_count(self, member_id):
        count = 0                                                # running total
        for l in self.loans.values():                             # scan all loans
            if l.member_id == member_id and l.status == "ACTIVE":
                count += 1                                            # count active ones
        return count  # total active loans for this member

    def _find_free_copy(self, book_id):
        for c in self.copies.values():                             # scan all copies
            if c.book_id == book_id and c.is_available():
                return c  # first free copy of this title
        return None  # no free copy

    def checkout(self, member_id, book_id):
        member = self.members[member_id]  # look up member
        book = self.books[book_id]          # look up book
        reason = self.eligibility_strategy.check_eligibility(member, self._active_loan_count(member_id))  # eligibility check
        if reason is not None:  # not eligible
            for obs in self.observers:
                obs.on_loan_rejected(member_id, reason)  # notify
            raise BorrowingNotEligibleException(reason)
        copy = self._find_free_copy(book_id)  # look for a free copy
        if copy is None:  # none free
            self.holds[book_id].append(member_id)  # enqueue FIFO
            for obs in self.observers:
                obs.on_hold_placed(member_id, book_id)  # notify
            return None  # no loan yet, just a hold
        copy.status = CopyStatus.CHECKED_OUT  # claim the copy
        self.loan_counter += 1                  # bump id counter
        loan_id = f"LOAN-{self.loan_counter}"    # build id
        due_day = self.eligibility_strategy.loan_duration_days(book.category)  # duration by category
        loan = Loan(loan_id, member_id, copy.copy_id, book_id, 0, due_day)  # build loan (checkout_day 0 for this demo)
        self.loans[loan_id] = loan  # store it
        for obs in self.observers:
            obs.on_loan_created(loan)  # notify
        return loan  # hand back to caller

    def return_book(self, loan_id, return_day):
        loan = self.loans.get(loan_id)  # look up loan
        if loan is None:
            raise InvalidLoanException(f"Unknown loan: {loan_id}")
        if loan.status != "ACTIVE":
            raise LoanNotActiveException(f"Loan {loan_id} is not active")
        book = self.books[loan.book_id]  # look up book for category
        days_late = max(0, return_day-loan.due_day)  # days beyond due date
        fine = self.eligibility_strategy.fine_for_days_late(book.category, days_late)  # capped fine
        member = self.members[loan.member_id]  # borrower
        member.add_fine(fine)  # accrue the fine
        loan.fine = fine          # record on the loan
        loan.status = "RETURNED"  # mark returned
        copy = self.copies[loan.copy_id]  # the copy this loan held
        copy.status = CopyStatus.AVAILABLE  # free it
        for obs in self.observers:
            obs.on_loan_returned(loan, fine)  # notify
        queue = self.holds[loan.book_id]  # this title's hold queue
        if queue:  # someone is waiting
            promoted_member_id = queue.pop(0)  # longest-waiting member
            copy.status = CopyStatus.CHECKED_OUT  # claim the freed copy
            self.loan_counter += 1                   # bump id counter
            new_loan_id = f"LOAN-{self.loan_counter}"  # build id
            new_due_day = return_day + self.eligibility_strategy.loan_duration_days(book.category)  # fresh due date
            promoted_loan = Loan(new_loan_id, promoted_member_id, copy.copy_id, loan.book_id, return_day, new_due_day)  # build loan
            self.loans[new_loan_id] = promoted_loan  # store it
            for obs in self.observers:
                obs.on_loan_created(promoted_loan)  # notify
        return fine  # hand back to caller

class BookCategory:
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"

class CopyStatus:
    AVAILABLE = "AVAILABLE"
    CHECKED_OUT = "CHECKED_OUT"

class Book:
    def __init__(self, book_id, title, category):
        self.book_id = book_id
        self.title = title
        self.category = category

class BookCopy:
    def __init__(self, copy_id, book_id):
        self.copy_id = copy_id
        self.book_id = book_id
        self.status = CopyStatus.AVAILABLE

    def is_available(self):
        return self.status == CopyStatus.AVAILABLE

class BookCopyFactory:
    def create_copies(self, book_id, count):
        created = []
        for i in range(1, count + 1):
            created.append(BookCopy(f"{book_id}-C{i}", book_id))
        return created

class BorrowingEligibilityStrategy:
    def check_eligibility(self, member, active_loan_count):
        raise NotImplementedError

    def loan_duration_days(self, category):
        raise NotImplementedError

    def fine_for_days_late(self, category, days_late):
        raise NotImplementedError

class LimitAndFineEligibilityStrategy(BorrowingEligibilityStrategy):
    MAX_ACTIVE_LOANS = 3
    MAX_OUTSTANDING_FINE = 5.0

    def check_eligibility(self, member, active_loan_count):
        if member.outstanding_fines > self.MAX_OUTSTANDING_FINE:
            return "Outstanding fines exceed limit"
        if active_loan_count >= self.MAX_ACTIVE_LOANS:
            return "Loan limit reached"
        return None

    def loan_duration_days(self, category):
        return 7 if category == BookCategory.PREMIUM else 14

    def fine_for_days_late(self, category, days_late):
        if days_late <= 0:
            return 0.0
        per_day = 1.0 if category == BookCategory.PREMIUM else 0.5
        cap = 10.0 if category == BookCategory.PREMIUM else 5.0
        raw = per_day * days_late
        return min(raw, cap)

class Member:
    def __init__(self, member_id, name, outstanding_fines):
        self.member_id = member_id
        self.name = name
        self.outstanding_fines = outstanding_fines

    def add_fine(self, amount):
        self.outstanding_fines += amount

class Loan:
    def __init__(self, loan_id, member_id, copy_id, book_id, checkout_day, due_day):
        self.loan_id = loan_id
        self.member_id = member_id
        self.copy_id = copy_id
        self.book_id = book_id
        self.checkout_day = checkout_day
        self.due_day = due_day
        self.fine = 0.0
        self.status = "ACTIVE"


def main():
    service = LibraryService(LimitAndFineEligibilityStrategy())
    service.add_observer(ConsoleLibraryObserver())

    b1 = Book("B1", "Design Patterns", BookCategory.PREMIUM)
    b2 = Book("B2", "Intro to Algorithms", BookCategory.REGULAR)
    service.add_book(b1)
    service.add_book(b2)

    factory = BookCopyFactory()
    service.add_copies(factory.create_copies("B1", 1))
    service.add_copies(factory.create_copies("B2", 1))

    service.add_member(Member("Alice", "Alice", 0.0))
    service.add_member(Member("Bob", "Bob", 0.0))
    service.add_member(Member("Carol", "Carol", 6.0))

    loan1 = service.checkout("Alice", "B1")

    service.checkout("Bob", "B1")

    try:
        service.checkout("Carol", "B2")
    except BorrowingNotEligibleException as e:
        print(f"Caught expected: {e}")

    service.return_book(loan1.loan_id, 10)

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
#include <iostream>
#include <sstream>
using namespace std;

enum class BookCategory { REGULAR, PREMIUM };
enum class CopyStatus { AVAILABLE, CHECKED_OUT };

class Book {
public:
    string bookId;
    string title;
    BookCategory category;

    Book() {}
    Book(string id, string t, BookCategory cat) : bookId(id), title(t), category(cat) {}
};

class BookCopy {
public:
    string copyId;
    string bookId;
    CopyStatus status;

    BookCopy() {}
    BookCopy(string cId, string bId) : copyId(cId), bookId(bId), status(CopyStatus::AVAILABLE) {}

    bool isAvailable() const { return status == CopyStatus::AVAILABLE; }
};

class BookCopyFactory {
public:
    vector<BookCopy> createCopies(string bookId, int count) {
        vector<BookCopy> created;
        for (int i = 1; i <= count; i++) {
            created.push_back(BookCopy(bookId + "-C" + to_string(i), bookId));
        }
        return created;
    }
};

class Member {
public:
    string memberId;
    string name;
    double outstandingFines;

    Member() {}
    Member(string id, string n, double fines) : memberId(id), name(n), outstandingFines(fines) {}

    void addFine(double amount) { outstandingFines += amount; }
};

class Loan {
public:
    string loanId;
    string memberId;
    string copyId;
    string bookId;
    int checkoutDay;
    int dueDay;
    double fine;
    string status;

    Loan() : fine(0.0) {}
    Loan(string id, string memId, string cId, string bId, int checkout, int due)
        : loanId(id), memberId(memId), copyId(cId), bookId(bId), checkoutDay(checkout), dueDay(due), fine(0.0), status("ACTIVE") {}
};

class BorrowingEligibilityStrategy {
public:
    virtual string checkEligibility(const Member& member, int activeLoanCount) = 0;
    virtual int loanDurationDays(BookCategory category) = 0;
    virtual double fineForDaysLate(BookCategory category, int daysLate) = 0;
    virtual ~BorrowingEligibilityStrategy() {}
};

class LimitAndFineEligibilityStrategy : public BorrowingEligibilityStrategy {
    const int maxActiveLoans = 3;
    const double maxOutstandingFine = 5.0;

public:
    string checkEligibility(const Member& member, int activeLoanCount) override {
        if (member.outstandingFines > maxOutstandingFine) {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= maxActiveLoans) {
            return "Loan limit reached";
        }
        return "";
    }

    int loanDurationDays(BookCategory category) override {
        return (category == BookCategory::PREMIUM) ? 7 : 14;
    }

    double fineForDaysLate(BookCategory category, int daysLate) override {
        if (daysLate <= 0) return 0.0;
        double perDay = (category == BookCategory::PREMIUM) ? 1.0 : 0.5;
        double cap = (category == BookCategory::PREMIUM) ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return min(raw, cap);
    }
};

// Observer interface: reacts to library lifecycle events.
class LibraryObserver {
public:
    virtual void onLoanCreated(const Loan& loan) = 0;
    virtual void onLoanRejected(const string& memberId, const string& reason) = 0;
    virtual void onHoldPlaced(const string& memberId, const string& bookId) = 0;
    virtual void onLoanReturned(const Loan& loan, double fine) = 0;
    virtual ~LibraryObserver() {}
};

string formatAmount(double value) {
    ostringstream out;
    out << value;
    string text = out.str();
    if (text.find('.') == string::npos) text += ".0";
    return text;
}

// Simple observer that prints events to the console.
class ConsoleLibraryObserver : public LibraryObserver {
public:
    void onLoanCreated(const Loan& loan) override {
        cout << "Loan " << loan.loanId << " created for " << loan.memberId << ", copy " << loan.copyId << ", due day " << loan.dueDay << endl;
    }
    void onLoanRejected(const string& memberId, const string& reason) override {
        cout << "Checkout rejected for " << memberId << ": " << reason << endl;
    }
    void onHoldPlaced(const string& memberId, const string& bookId) override {
        cout << "Hold placed for " << memberId << " on book " << bookId << endl;
    }
    void onLoanReturned(const Loan& loan, double fine) override {
        cout << "Loan " << loan.loanId << " returned by " << loan.memberId << ", fine " << formatAmount(fine) << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class BorrowingNotEligibleException : public runtime_error {
public: BorrowingNotEligibleException(const string& msg) : runtime_error(msg) {}
};
class InvalidLoanException : public runtime_error {
public: InvalidLoanException(const string& msg) : runtime_error(msg) {}
};
class LoanNotActiveException : public runtime_error {
public: LoanNotActiveException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class LibraryService {
    map<string, Book> books;                     // bookId -> Book
    map<string, BookCopy> copies;                 // copyId -> BookCopy
    map<string, Member> members;                  // memberId -> Member
    map<string, Loan> loans;                      // loanId -> Loan
    map<string, vector<string>> holds;            // bookId -> FIFO queue of memberIds
    shared_ptr<BorrowingEligibilityStrategy> eligibilityStrategy; // pluggable policy
    vector<shared_ptr<LibraryObserver>> observers; // listeners
    int loanCounter = 0;                             // simple id generator

    int activeLoanCount(string memberId) {
        int count = 0;                                    // running total
        for (auto& entry : loans) {                          // scan all loans
            if (entry.second.memberId == memberId && entry.second.status == "ACTIVE") count++; // count active ones
        }
        return count; // total active loans for this member
    }

    string findFreeCopyId(string bookId) {
        for (auto& entry : copies) {                          // scan all copies
            if (entry.second.bookId == bookId && entry.second.isAvailable()) return entry.first; // first free copy of this title
        }
        return ""; // no free copy
    }

public:
    LibraryService(shared_ptr<BorrowingEligibilityStrategy> strategy) : eligibilityStrategy(strategy) {}

    void addBook(Book book) { books.insert({book.bookId, book}); holds[book.bookId] = {}; } // register a book and its hold queue
    void addCopies(vector<BookCopy> newCopies) { for (auto& c : newCopies) copies.insert({c.copyId, c}); } // register copies
    void addMember(Member member) { members.insert({member.memberId, member}); } // register a member
    void addObserver(shared_ptr<LibraryObserver> observer) { observers.push_back(observer); } // register a listener

    Loan* checkout(string memberId, string bookId) {
        Member& member = members.at(memberId);                  // look up member
        Book& book = books.at(bookId);                            // look up book
        string reason = eligibilityStrategy->checkEligibility(member, activeLoanCount(memberId)); // eligibility check
        if (!reason.empty()) {                                       // not eligible
            for (auto& obs : observers) obs->onLoanRejected(memberId, reason); // notify
            throw BorrowingNotEligibleException(reason);
        }
        string copyId = findFreeCopyId(bookId);                    // look for a free copy
        if (copyId.empty()) {                                         // none free
            holds[bookId].push_back(memberId);                          // enqueue FIFO
            for (auto& obs : observers) obs->onHoldPlaced(memberId, bookId); // notify
            return nullptr; // no loan yet, just a hold
        }
        copies.at(copyId).status = CopyStatus::CHECKED_OUT;           // claim the copy
        loanCounter++;                                                  // bump id counter
        string loanId = "LOAN-" + to_string(loanCounter);               // build id
        int dueDay = eligibilityStrategy->loanDurationDays(book.category); // duration by category
        loans[loanId] = Loan(loanId, memberId, copyId, bookId, 0, dueDay); // build loan (checkoutDay 0 for this demo)
        for (auto& obs : observers) obs->onLoanCreated(loans[loanId]);   // notify
        return &loans[loanId]; // hand back to caller
    }

    double returnBook(string loanId, int returnDay) {
        auto it = loans.find(loanId);                            // look up loan
        if (it == loans.end()) throw InvalidLoanException("Unknown loan: " + loanId);
        Loan& loan = it->second;
        if (loan.status != "ACTIVE") throw LoanNotActiveException("Loan " + loanId + " is not active");
        Book& book = books.at(loan.bookId);                        // look up book for category
        int daysLate = max(0, returnDay-loan.dueDay);                // days beyond due date
        double fine = eligibilityStrategy->fineForDaysLate(book.category, daysLate); // capped fine
        Member& member = members.at(loan.memberId);                 // borrower
        member.addFine(fine);                                          // accrue the fine
        loan.fine = fine;                                                // record on the loan
        loan.status = "RETURNED";                                        // mark returned
        BookCopy& copy = copies.at(loan.copyId);                        // the copy this loan held
        copy.status = CopyStatus::AVAILABLE;                              // free it
        for (auto& obs : observers) obs->onLoanReturned(loan, fine);    // notify
        auto& queue = holds[loan.bookId];                                // this title's hold queue
        if (!queue.empty()) {                                              // someone is waiting
            string promotedMemberId = queue.front();                        // longest-waiting member
            queue.erase(queue.begin());                                       // dequeue it
            copy.status = CopyStatus::CHECKED_OUT;                             // claim the freed copy
            loanCounter++;                                                      // bump id counter
            string newLoanId = "LOAN-" + to_string(loanCounter);                 // build id
            int newDueDay = returnDay + eligibilityStrategy->loanDurationDays(book.category); // fresh due date
            loans[newLoanId] = Loan(newLoanId, promotedMemberId, loan.copyId, loan.bookId, returnDay, newDueDay); // build loan
            for (auto& obs : observers) obs->onLoanCreated(loans[newLoanId]); // notify
        }
        return fine; // hand back to caller
    }
};

int main() {
    auto service = LibraryService(make_shared<LimitAndFineEligibilityStrategy>());
    service.addObserver(make_shared<ConsoleLibraryObserver>());

    Book b1("B1", "Design Patterns", BookCategory::PREMIUM);
    Book b2("B2", "Intro to Algorithms", BookCategory::REGULAR);
    service.addBook(b1);
    service.addBook(b2);

    BookCopyFactory factory;
    service.addCopies(factory.createCopies("B1", 1));
    service.addCopies(factory.createCopies("B2", 1));

    service.addMember(Member("Alice", "Alice", 0.0));
    service.addMember(Member("Bob", "Bob", 0.0));
    service.addMember(Member("Carol", "Carol", 6.0));

    Loan* loan1 = service.checkout("Alice", "B1");

    service.checkout("Bob", "B1");

    try {
        service.checkout("Carol", "B2");
    } catch (BorrowingNotEligibleException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.returnBook(loan1->loanId, 10);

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
        LibraryService service = new LibraryService(new LimitAndFineEligibilityStrategy());
        service.AddObserver(new ConsoleLibraryObserver());

        Book b1 = new Book("B1", "Design Patterns", BookCategory.PREMIUM);
        Book b2 = new Book("B2", "Intro to Algorithms", BookCategory.REGULAR);
        service.AddBook(b1);
        service.AddBook(b2);

        BookCopyFactory factory = new BookCopyFactory();
        service.AddCopies(factory.CreateCopies("B1", 1));
        service.AddCopies(factory.CreateCopies("B2", 1));

        service.AddMember(new Member("Alice", "Alice", 0.0));
        service.AddMember(new Member("Bob", "Bob", 0.0));
        service.AddMember(new Member("Carol", "Carol", 6.0));

        Loan loan1 = service.Checkout("Alice", "B1");

        service.Checkout("Bob", "B1");

        try
        {
            service.Checkout("Carol", "B2");
        }
        catch (BorrowingNotEligibleException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.ReturnBook(loan1.LoanId, 10);
    }
}

enum BookCategory { REGULAR, PREMIUM }
enum CopyStatus { AVAILABLE, CHECKED_OUT }

class Book
{
    public string BookId { get; private set; }
    public string Title { get; private set; }
    public BookCategory Category { get; private set; }

    public Book(string bookId, string title, BookCategory category)
    {
        BookId = bookId;
        Title = title;
        Category = category;
    }
}

class BookCopy
{
    public string CopyId { get; private set; }
    public string BookId { get; private set; }
    public CopyStatus Status { get; set; }

    public BookCopy(string copyId, string bookId)
    {
        CopyId = copyId;
        BookId = bookId;
        Status = CopyStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == CopyStatus.AVAILABLE;
    }
}

class BookCopyFactory
{
    public List<BookCopy> CreateCopies(string bookId, int count)
    {
        List<BookCopy> created = new List<BookCopy>();
        for (int i = 1; i <= count; i++)
        {
            created.Add(new BookCopy(bookId + "-C" + i, bookId));
        }
        return created;
    }
}

interface BorrowingEligibilityStrategy
{
    string CheckEligibility(Member member, int activeLoanCount);
    int LoanDurationDays(BookCategory category);
    double FineForDaysLate(BookCategory category, int daysLate);
}

class LimitAndFineEligibilityStrategy : BorrowingEligibilityStrategy
{
    private const int MaxActiveLoans = 3;
    private const double MaxOutstandingFine = 5.0;

    public string CheckEligibility(Member member, int activeLoanCount)
    {
        if (member.OutstandingFines > MaxOutstandingFine)
        {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= MaxActiveLoans)
        {
            return "Loan limit reached";
        }
        return null;
    }

    public int LoanDurationDays(BookCategory category)
    {
        return category == BookCategory.PREMIUM ? 7 : 14;
    }

    public double FineForDaysLate(BookCategory category, int daysLate)
    {
        if (daysLate <= 0) return 0.0;
        double perDay = category == BookCategory.PREMIUM ? 1.0 : 0.5;
        double cap = category == BookCategory.PREMIUM ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return Math.Min(raw, cap);
    }
}

class Member
{
    public string MemberId { get; private set; }
    public string Name { get; private set; }
    public double OutstandingFines { get; private set; }

    public Member(string memberId, string name, double outstandingFines)
    {
        MemberId = memberId;
        Name = name;
        OutstandingFines = outstandingFines;
    }

    public void AddFine(double amount)
    {
        OutstandingFines += amount;
    }
}

class Loan
{
    public string LoanId { get; private set; }
    public string MemberId { get; private set; }
    public string CopyId { get; private set; }
    public string BookId { get; private set; }
    public int CheckoutDay { get; private set; }
    public int DueDay { get; private set; }
    public double Fine { get; set; }
    public string Status { get; set; }

    public Loan(string loanId, string memberId, string copyId, string bookId, int checkoutDay, int dueDay)
    {
        LoanId = loanId;
        MemberId = memberId;
        CopyId = copyId;
        BookId = bookId;
        CheckoutDay = checkoutDay;
        DueDay = dueDay;
        Fine = 0.0;
        Status = "ACTIVE";
    }
}

interface LibraryObserver
{
    void OnLoanCreated(Loan loan);
    void OnLoanRejected(string memberId, string reason);
    void OnHoldPlaced(string memberId, string bookId);
    void OnLoanReturned(Loan loan, double fine);
}

class ConsoleLibraryObserver : LibraryObserver
{
    public void OnLoanCreated(Loan loan)
    {
        Console.WriteLine("Loan " + loan.LoanId + " created for " + loan.MemberId + ", copy " + loan.CopyId + ", due day " + loan.DueDay);
    }

    public void OnLoanRejected(string memberId, string reason)
    {
        Console.WriteLine("Checkout rejected for " + memberId + ": " + reason);
    }

    public void OnHoldPlaced(string memberId, string bookId)
    {
        Console.WriteLine("Hold placed for " + memberId + " on book " + bookId);
    }

    public void OnLoanReturned(Loan loan, double fine)
    {
        Console.WriteLine("Loan " + loan.LoanId + " returned by " + loan.MemberId + ", fine " + FormatAmount(fine));
    }

    private static string FormatAmount(double fine)
    {
        string text = fine.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }
}

class BorrowingNotEligibleException : Exception
{
    public BorrowingNotEligibleException(string msg) : base(msg) { }
}

class InvalidLoanException : Exception
{
    public InvalidLoanException(string msg) : base(msg) { }
}

class LoanNotActiveException : Exception
{
    public LoanNotActiveException(string msg) : base(msg) { }
}

class LibraryService
{
    private readonly Dictionary<string, Book> books = new Dictionary<string, Book>();
    private readonly Dictionary<string, BookCopy> copies = new Dictionary<string, BookCopy>();
    private readonly Dictionary<string, Member> members = new Dictionary<string, Member>();
    private readonly Dictionary<string, Loan> loans = new Dictionary<string, Loan>();
    private readonly Dictionary<string, List<string>> holds = new Dictionary<string, List<string>>();
    private readonly BorrowingEligibilityStrategy eligibilityStrategy;
    private readonly List<LibraryObserver> observers = new List<LibraryObserver>();
    private readonly object sync = new object();
    private int loanCounter = 0;

    public LibraryService(BorrowingEligibilityStrategy eligibilityStrategy)
    {
        this.eligibilityStrategy = eligibilityStrategy;
    }

    public void AddBook(Book book)
    {
        books[book.BookId] = book;
        holds[book.BookId] = new List<string>();
    }

    public void AddCopies(List<BookCopy> newCopies)
    {
        foreach (BookCopy c in newCopies)
        {
            copies[c.CopyId] = c;
        }
    }

    public void AddMember(Member member)
    {
        members[member.MemberId] = member;
    }

    public void AddObserver(LibraryObserver observer)
    {
        observers.Add(observer);
    }

    private int ActiveLoanCount(string memberId)
    {
        int count = 0;
        foreach (Loan l in loans.Values)
        {
            if (l.MemberId == memberId && l.Status == "ACTIVE") count++;
        }
        return count;
    }

    private BookCopy FindFreeCopy(string bookId)
    {
        foreach (BookCopy c in copies.Values)
        {
            if (c.BookId == bookId && c.IsAvailable()) return c;
        }
        return null;
    }

    public Loan Checkout(string memberId, string bookId)
    {
        lock (sync)
        {
            Member member = members[memberId];
            Book book = books[bookId];
            string reason = eligibilityStrategy.CheckEligibility(member, ActiveLoanCount(memberId));
            if (reason != null)
            {
                foreach (LibraryObserver obs in observers) obs.OnLoanRejected(memberId, reason);
                throw new BorrowingNotEligibleException(reason);
            }
            BookCopy copy = FindFreeCopy(bookId);
            if (copy == null)
            {
                holds[bookId].Add(memberId);
                foreach (LibraryObserver obs in observers) obs.OnHoldPlaced(memberId, bookId);
                return null;
            }
            copy.Status = CopyStatus.CHECKED_OUT;
            loanCounter++;
            string loanId = "LOAN-" + loanCounter;
            int dueDay = eligibilityStrategy.LoanDurationDays(book.Category);
            Loan loan = new Loan(loanId, memberId, copy.CopyId, bookId, 0, dueDay);
            loans[loanId] = loan;
            foreach (LibraryObserver obs in observers) obs.OnLoanCreated(loan);
            return loan;
        }
    }

    public double ReturnBook(string loanId, int returnDay)
    {
        lock (sync)
        {
            Loan loan;
            if (!loans.TryGetValue(loanId, out loan)) throw new InvalidLoanException("Unknown loan: " + loanId);
            if (loan.Status != "ACTIVE") throw new LoanNotActiveException("Loan " + loanId + " is" + " not active");
            Book book = books[loan.BookId];
            int daysLate = Math.Max(0, returnDay - loan.DueDay);
            double fine = eligibilityStrategy.FineForDaysLate(book.Category, daysLate);
            Member member = members[loan.MemberId];
            member.AddFine(fine);
            loan.Fine = fine;
            loan.Status = "RETURNED";
            BookCopy copy = copies[loan.CopyId];
            copy.Status = CopyStatus.AVAILABLE;
            foreach (LibraryObserver obs in observers) obs.OnLoanReturned(loan, fine);
            List<string> queue = holds[loan.BookId];
            if (queue.Count > 0)
            {
                string promotedMemberId = queue[0];
                queue.RemoveAt(0);
                copy.Status = CopyStatus.CHECKED_OUT;
                loanCounter++;
                string newLoanId = "LOAN-" + loanCounter;
                int newDueDay = returnDay + eligibilityStrategy.LoanDurationDays(book.Category);
                Loan promotedLoan = new Loan(newLoanId, promotedMemberId, copy.CopyId, loan.BookId, returnDay, newDueDay);
                loans[newLoanId] = promotedLoan;
                foreach (LibraryObserver obs in observers) obs.OnLoanCreated(promotedLoan);
            }
            return fine;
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
	"strings"
	"sync"
)

type BookCategory int

const (
	REGULAR BookCategory = iota
	PREMIUM
)

func (c BookCategory) String() string {
	if c == PREMIUM {
		return "PREMIUM"
	}
	return "REGULAR"
}

type CopyStatus int

const (
	AVAILABLE CopyStatus = iota
	CHECKED_OUT
)

func (s CopyStatus) String() string {
	if s == CHECKED_OUT {
		return "CHECKED_OUT"
	}
	return "AVAILABLE"
}

type Book struct {
	bookID   string
	title    string
	category BookCategory
}

func NewBook(bookID, title string, category BookCategory) *Book {
	return &Book{bookID: bookID, title: title, category: category}
}

func (b *Book) BookID() string         { return b.bookID }
func (b *Book) Title() string          { return b.title }
func (b *Book) Category() BookCategory { return b.category }

type BookCopy struct {
	copyID string
	bookID string
	status CopyStatus
}

func NewBookCopy(copyID, bookID string) *BookCopy {
	return &BookCopy{copyID: copyID, bookID: bookID, status: AVAILABLE}
}

func (c *BookCopy) CopyID() string              { return c.copyID }
func (c *BookCopy) BookID() string              { return c.bookID }
func (c *BookCopy) Status() CopyStatus          { return c.status }
func (c *BookCopy) SetStatus(status CopyStatus) { c.status = status }
func (c *BookCopy) IsAvailable() bool           { return c.status == AVAILABLE }

type BookCopyFactory struct{}

func (f *BookCopyFactory) CreateCopies(bookID string, count int) []*BookCopy {
	created := []*BookCopy{}
	for i := 1; i <= count; i++ {
		created = append(created, NewBookCopy(bookID+"-C"+strconv.Itoa(i), bookID))
	}
	return created
}

type BorrowingEligibilityStrategy interface {
	CheckEligibility(member *Member, activeLoanCount int) string
	LoanDurationDays(category BookCategory) int
	FineForDaysLate(category BookCategory, daysLate int) float64
}

const (
	maxActiveLoans     = 3
	maxOutstandingFine = 5.0
)

type LimitAndFineEligibilityStrategy struct{}

func (s *LimitAndFineEligibilityStrategy) CheckEligibility(member *Member, activeLoanCount int) string {
	if member.OutstandingFines() > maxOutstandingFine {
		return "Outstanding fines exceed limit"
	}
	if activeLoanCount >= maxActiveLoans {
		return "Loan limit reached"
	}
	return ""
}

func (s *LimitAndFineEligibilityStrategy) LoanDurationDays(category BookCategory) int {
	if category == PREMIUM {
		return 7
	}
	return 14
}

func (s *LimitAndFineEligibilityStrategy) FineForDaysLate(category BookCategory, daysLate int) float64 {
	if daysLate <= 0 {
		return 0.0
	}
	perDay, limit := 0.5, 5.0
	if category == PREMIUM {
		perDay, limit = 1.0, 10.0
	}
	raw := perDay * float64(daysLate)
	if raw < limit {
		return raw
	}
	return limit
}

type Member struct {
	memberID         string
	name             string
	outstandingFines float64
}

func NewMember(memberID, name string, outstandingFines float64) *Member {
	return &Member{memberID: memberID, name: name, outstandingFines: outstandingFines}
}

func (m *Member) MemberID() string          { return m.memberID }
func (m *Member) Name() string              { return m.name }
func (m *Member) OutstandingFines() float64 { return m.outstandingFines }
func (m *Member) AddFine(amount float64)    { m.outstandingFines += amount }

type Loan struct {
	loanID      string
	memberID    string
	copyID      string
	bookID      string
	checkoutDay int
	dueDay      int
	fine        float64
	status      string
}

func NewLoan(loanID, memberID, copyID, bookID string, checkoutDay, dueDay int) *Loan {
	return &Loan{loanID: loanID, memberID: memberID, copyID: copyID, bookID: bookID, checkoutDay: checkoutDay, dueDay: dueDay, fine: 0.0, status: "ACTIVE"}
}

func (l *Loan) LoanID() string          { return l.loanID }
func (l *Loan) MemberID() string        { return l.memberID }
func (l *Loan) CopyID() string          { return l.copyID }
func (l *Loan) BookID() string          { return l.bookID }
func (l *Loan) DueDay() int             { return l.dueDay }
func (l *Loan) Fine() float64           { return l.fine }
func (l *Loan) SetFine(fine float64)    { l.fine = fine }
func (l *Loan) Status() string          { return l.status }
func (l *Loan) SetStatus(status string) { l.status = status }

type LibraryObserver interface {
	OnLoanCreated(loan *Loan)
	OnLoanRejected(memberID, reason string)
	OnHoldPlaced(memberID, bookID string)
	OnLoanReturned(loan *Loan, fine float64)
}

type ConsoleLibraryObserver struct{}

func (o *ConsoleLibraryObserver) OnLoanCreated(loan *Loan) {
	fmt.Println("Loan " + loan.LoanID() + " created for " + loan.MemberID() + ", copy " + loan.CopyID() + ", due day " + strconv.Itoa(loan.DueDay()))
}

func (o *ConsoleLibraryObserver) OnLoanRejected(memberID, reason string) {
	fmt.Println("Checkout rejected for " + memberID + ": " + reason)
}

func (o *ConsoleLibraryObserver) OnHoldPlaced(memberID, bookID string) {
	fmt.Println("Hold placed for " + memberID + " on book " + bookID)
}

func (o *ConsoleLibraryObserver) OnLoanReturned(loan *Loan, fine float64) {
	fmt.Println("Loan " + loan.LoanID() + " returned by " + loan.MemberID() + ", fine " + formatAmount(fine))
}

func formatAmount(fine float64) string {
	text := strconv.FormatFloat(fine, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type BorrowingNotEligibleException struct{ msg string }

func (e *BorrowingNotEligibleException) Error() string { return e.msg }

type InvalidLoanException struct{ msg string }

func (e *InvalidLoanException) Error() string { return e.msg }

type LoanNotActiveException struct{ msg string }

func (e *LoanNotActiveException) Error() string { return e.msg }

type LibraryService struct {
	mu                  sync.Mutex
	books               map[string]*Book
	copies              map[string]*BookCopy
	copyOrder           []string
	members             map[string]*Member
	loans               map[string]*Loan
	holds               map[string][]string
	eligibilityStrategy BorrowingEligibilityStrategy
	observers           []LibraryObserver
	loanCounter         int
}

func NewLibraryService(eligibilityStrategy BorrowingEligibilityStrategy) *LibraryService {
	return &LibraryService{
		books:               map[string]*Book{},
		copies:              map[string]*BookCopy{},
		members:             map[string]*Member{},
		loans:               map[string]*Loan{},
		holds:               map[string][]string{},
		eligibilityStrategy: eligibilityStrategy,
	}
}

func (s *LibraryService) AddBook(book *Book) {
	s.books[book.BookID()] = book
	s.holds[book.BookID()] = []string{}
}

func (s *LibraryService) AddCopies(newCopies []*BookCopy) {
	for _, c := range newCopies {
		if _, exists := s.copies[c.CopyID()]; !exists {
			s.copyOrder = append(s.copyOrder, c.CopyID())
		}
		s.copies[c.CopyID()] = c
	}
}

func (s *LibraryService) AddMember(member *Member) {
	s.members[member.MemberID()] = member
}

func (s *LibraryService) AddObserver(observer LibraryObserver) {
	s.observers = append(s.observers, observer)
}

func (s *LibraryService) activeLoanCount(memberID string) int {
	count := 0
	for _, l := range s.loans {
		if l.MemberID() == memberID && l.Status() == "ACTIVE" {
			count++
		}
	}
	return count
}

func (s *LibraryService) findFreeCopy(bookID string) *BookCopy {
	for _, id := range s.copyOrder {
		c := s.copies[id]
		if c.BookID() == bookID && c.IsAvailable() {
			return c
		}
	}
	return nil
}

func (s *LibraryService) Checkout(memberID, bookID string) (*Loan, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	member := s.members[memberID]
	book := s.books[bookID]
	reason := s.eligibilityStrategy.CheckEligibility(member, s.activeLoanCount(memberID))
	if reason != "" {
		for _, obs := range s.observers {
			obs.OnLoanRejected(memberID, reason)
		}
		return nil, &BorrowingNotEligibleException{msg: reason}
	}
	bookCopy := s.findFreeCopy(bookID)
	if bookCopy == nil {
		s.holds[bookID] = append(s.holds[bookID], memberID)
		for _, obs := range s.observers {
			obs.OnHoldPlaced(memberID, bookID)
		}
		return nil, nil
	}
	bookCopy.SetStatus(CHECKED_OUT)
	s.loanCounter++
	loanID := "LOAN-" + strconv.Itoa(s.loanCounter)
	dueDay := s.eligibilityStrategy.LoanDurationDays(book.Category())
	loan := NewLoan(loanID, memberID, bookCopy.CopyID(), bookID, 0, dueDay)
	s.loans[loanID] = loan
	for _, obs := range s.observers {
		obs.OnLoanCreated(loan)
	}
	return loan, nil
}

func (s *LibraryService) ReturnBook(loanID string, returnDay int) (float64, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	loan, ok := s.loans[loanID]
	if !ok {
		return 0, &InvalidLoanException{msg: "Unknown loan: " + loanID}
	}
	if loan.Status() != "ACTIVE" {
		return 0, &LoanNotActiveException{msg: "Loan " + loanID + " is not active"}
	}
	book := s.books[loan.BookID()]
	daysLate := returnDay - loan.DueDay()
	if daysLate < 0 {
		daysLate = 0
	}
	fine := s.eligibilityStrategy.FineForDaysLate(book.Category(), daysLate)
	member := s.members[loan.MemberID()]
	member.AddFine(fine)
	loan.SetFine(fine)
	loan.SetStatus("RETURNED")
	bookCopy := s.copies[loan.CopyID()]
	bookCopy.SetStatus(AVAILABLE)
	for _, obs := range s.observers {
		obs.OnLoanReturned(loan, fine)
	}
	queue := s.holds[loan.BookID()]
	if len(queue) > 0 {
		promotedMemberID := queue[0]
		s.holds[loan.BookID()] = queue[1:]
		bookCopy.SetStatus(CHECKED_OUT)
		s.loanCounter++
		newLoanID := "LOAN-" + strconv.Itoa(s.loanCounter)
		newDueDay := returnDay + s.eligibilityStrategy.LoanDurationDays(book.Category())
		promotedLoan := NewLoan(newLoanID, promotedMemberID, bookCopy.CopyID(), loan.BookID(), returnDay, newDueDay)
		s.loans[newLoanID] = promotedLoan
		for _, obs := range s.observers {
			obs.OnLoanCreated(promotedLoan)
		}
	}
	return fine, nil
}

func main() {
	service := NewLibraryService(&LimitAndFineEligibilityStrategy{})
	service.AddObserver(&ConsoleLibraryObserver{})

	b1 := NewBook("B1", "Design Patterns", PREMIUM)
	b2 := NewBook("B2", "Intro to Algorithms", REGULAR)
	service.AddBook(b1)
	service.AddBook(b2)

	factory := &BookCopyFactory{}
	service.AddCopies(factory.CreateCopies("B1", 1))
	service.AddCopies(factory.CreateCopies("B2", 1))

	service.AddMember(NewMember("Alice", "Alice", 0.0))
	service.AddMember(NewMember("Bob", "Bob", 0.0))
	service.AddMember(NewMember("Carol", "Carol", 6.0))

	loan1, _ := service.Checkout("Alice", "B1")

	service.Checkout("Bob", "B1")

	if _, err := service.Checkout("Carol", "B2"); err != nil {
		if e, ok := err.(*BorrowingNotEligibleException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.ReturnBook(loan1.LoanID(), 10)
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful checkout, a fine-limit rejection, a hold placement, and a return that computes a fine and promotes the held member:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        LibraryService service = new LibraryService(new LimitAndFineEligibilityStrategy());
        service.addObserver(new ConsoleLibraryObserver());

        Book b1 = new Book("B1", "Design Patterns", BookCategory.PREMIUM);
        Book b2 = new Book("B2", "Intro to Algorithms", BookCategory.REGULAR);
        service.addBook(b1);
        service.addBook(b2);

        BookCopyFactory factory = new BookCopyFactory();
        service.addCopies(factory.createCopies("B1", 1));
        service.addCopies(factory.createCopies("B2", 1));

        service.addMember(new Member("Alice", "Alice", 0.0));
        service.addMember(new Member("Bob", "Bob", 0.0));
        service.addMember(new Member("Carol", "Carol", 6.0));

        Loan loan1 = service.checkout("Alice", "B1");

        service.checkout("Bob", "B1");

        try {
            service.checkout("Carol", "B2");
        } catch (BorrowingNotEligibleException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.returnBook(loan1.getLoanId(), 10);
    }
}

enum BookCategory { REGULAR, PREMIUM }
enum CopyStatus { AVAILABLE, CHECKED_OUT }

class Book {
    private final String bookId;
    private final String title;
    private final BookCategory category;

    public Book(String bookId, String title, BookCategory category) {
        this.bookId = bookId;
        this.title = title;
        this.category = category;
    }

    public String getBookId() { return bookId; }
    public String getTitle() { return title; }
    public BookCategory getCategory() { return category; }
}

class BookCopy {
    private final String copyId;
    private final String bookId;
    private CopyStatus status;

    public BookCopy(String copyId, String bookId) {
        this.copyId = copyId;
        this.bookId = bookId;
        this.status = CopyStatus.AVAILABLE;
    }

    public String getCopyId() { return copyId; }
    public String getBookId() { return bookId; }
    public CopyStatus getStatus() { return status; }
    public void setStatus(CopyStatus status) { this.status = status; }
    public boolean isAvailable() { return status == CopyStatus.AVAILABLE; }
}

class BookCopyFactory {
    public List<BookCopy> createCopies(String bookId, int count) {
        List<BookCopy> created = new ArrayList<>();
        for (int i = 1; i <= count; i++) {
            created.add(new BookCopy(bookId + "-C" + i, bookId));
        }
        return created;
    }
}

interface BorrowingEligibilityStrategy {
    String checkEligibility(Member member, int activeLoanCount);
    int loanDurationDays(BookCategory category);
    double fineForDaysLate(BookCategory category, int daysLate);
}

class LimitAndFineEligibilityStrategy implements BorrowingEligibilityStrategy {
    private static final int MAX_ACTIVE_LOANS = 3;
    private static final double MAX_OUTSTANDING_FINE = 5.0;

    @Override
    public String checkEligibility(Member member, int activeLoanCount) {
        if (member.getOutstandingFines() > MAX_OUTSTANDING_FINE) {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= MAX_ACTIVE_LOANS) {
            return "Loan limit reached";
        }
        return null;
    }

    @Override
    public int loanDurationDays(BookCategory category) {
        return category == BookCategory.PREMIUM ? 7 : 14;
    }

    @Override
    public double fineForDaysLate(BookCategory category, int daysLate) {
        if (daysLate <= 0) return 0.0;
        double perDay = category == BookCategory.PREMIUM ? 1.0 : 0.5;
        double cap = category == BookCategory.PREMIUM ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return Math.min(raw, cap);
    }
}

class Member {
    private final String memberId;
    private final String name;
    private double outstandingFines;

    public Member(String memberId, String name, double outstandingFines) {
        this.memberId = memberId;
        this.name = name;
        this.outstandingFines = outstandingFines;
    }

    public String getMemberId() { return memberId; }
    public String getName() { return name; }
    public double getOutstandingFines() { return outstandingFines; }
    public void addFine(double amount) { outstandingFines += amount; }
}

class Loan {
    private final String loanId;
    private final String memberId;
    private final String copyId;
    private final String bookId;
    private final int checkoutDay;
    private final int dueDay;
    private double fine;
    private String status;

    public Loan(String loanId, String memberId, String copyId, String bookId, int checkoutDay, int dueDay) {
        this.loanId = loanId;
        this.memberId = memberId;
        this.copyId = copyId;
        this.bookId = bookId;
        this.checkoutDay = checkoutDay;
        this.dueDay = dueDay;
        this.fine = 0.0;
        this.status = "ACTIVE";
    }

    public String getLoanId() { return loanId; }
    public String getMemberId() { return memberId; }
    public String getCopyId() { return copyId; }
    public String getBookId() { return bookId; }
    public int getDueDay() { return dueDay; }
    public double getFine() { return fine; }
    public void setFine(double fine) { this.fine = fine; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

interface LibraryObserver {
    void onLoanCreated(Loan loan);
    void onLoanRejected(String memberId, String reason);
    void onHoldPlaced(String memberId, String bookId);
    void onLoanReturned(Loan loan, double fine);
}

class ConsoleLibraryObserver implements LibraryObserver {
    @Override
    public void onLoanCreated(Loan loan) {
        System.out.println("Loan " + loan.getLoanId() + " created for " + loan.getMemberId() + ", copy " + loan.getCopyId() + ", due day " + loan.getDueDay());
    }

    @Override
    public void onLoanRejected(String memberId, String reason) {
        System.out.println("Checkout rejected for " + memberId + ": " + reason);
    }

    @Override
    public void onHoldPlaced(String memberId, String bookId) {
        System.out.println("Hold placed for " + memberId + " on book " + bookId);
    }

    @Override
    public void onLoanReturned(Loan loan, double fine) {
        System.out.println("Loan " + loan.getLoanId() + " returned by " + loan.getMemberId() + ", fine " + fine);
    }
}

class BorrowingNotEligibleException extends RuntimeException {
    public BorrowingNotEligibleException(String msg) { super(msg); }
}
class InvalidLoanException extends RuntimeException {
    public InvalidLoanException(String msg) { super(msg); }
}
class LoanNotActiveException extends RuntimeException {
    public LoanNotActiveException(String msg) { super(msg); }
}

class LibraryService {
    private final Map<String, Book> books = new HashMap<>();
    private final Map<String, BookCopy> copies = new HashMap<>();
    private final Map<String, Member> members = new HashMap<>();
    private final Map<String, Loan> loans = new HashMap<>();
    private final Map<String, List<String>> holds = new HashMap<>();
    private final BorrowingEligibilityStrategy eligibilityStrategy;
    private final List<LibraryObserver> observers = new ArrayList<>();
    private int loanCounter = 0;

    public LibraryService(BorrowingEligibilityStrategy eligibilityStrategy) {
        this.eligibilityStrategy = eligibilityStrategy;
    }

    public void addBook(Book book) { books.put(book.getBookId(), book); holds.put(book.getBookId(), new ArrayList<>()); }
    public void addCopies(List<BookCopy> newCopies) { for (BookCopy c : newCopies) copies.put(c.getCopyId(), c); }
    public void addMember(Member member) { members.put(member.getMemberId(), member); }
    public void addObserver(LibraryObserver observer) { observers.add(observer); }

    private int activeLoanCount(String memberId) {
        int count = 0;
        for (Loan l : loans.values()) {
            if (l.getMemberId().equals(memberId) && "ACTIVE".equals(l.getStatus())) count++;
        }
        return count;
    }

    private BookCopy findFreeCopy(String bookId) {
        for (BookCopy c : copies.values()) {
            if (c.getBookId().equals(bookId) && c.isAvailable()) return c;
        }
        return null;
    }

    public synchronized Loan checkout(String memberId, String bookId) {
        Member member = members.get(memberId);
        Book book = books.get(bookId);
        String reason = eligibilityStrategy.checkEligibility(member, activeLoanCount(memberId));
        if (reason != null) {
            for (LibraryObserver obs : observers) obs.onLoanRejected(memberId, reason);
            throw new BorrowingNotEligibleException(reason);
        }
        BookCopy copy = findFreeCopy(bookId);
        if (copy == null) {
            holds.get(bookId).add(memberId);
            for (LibraryObserver obs : observers) obs.onHoldPlaced(memberId, bookId);
            return null;
        }
        copy.setStatus(CopyStatus.CHECKED_OUT);
        loanCounter++;
        String loanId = "LOAN-" + loanCounter;
        int dueDay = eligibilityStrategy.loanDurationDays(book.getCategory());
        Loan loan = new Loan(loanId, memberId, copy.getCopyId(), bookId, 0, dueDay);
        loans.put(loanId, loan);
        for (LibraryObserver obs : observers) obs.onLoanCreated(loan);
        return loan;
    }

    public synchronized double returnBook(String loanId, int returnDay) {
        Loan loan = loans.get(loanId);
        if (loan == null) throw new InvalidLoanException("Unknown loan: " + loanId);
        if (!"ACTIVE".equals(loan.getStatus())) throw new LoanNotActiveException("Loan " + loanId + " is not active");
        Book book = books.get(loan.getBookId());
        int daysLate = Math.max(0, returnDay-loan.getDueDay());
        double fine = eligibilityStrategy.fineForDaysLate(book.getCategory(), daysLate);
        Member member = members.get(loan.getMemberId());
        member.addFine(fine);
        loan.setFine(fine);
        loan.setStatus("RETURNED");
        BookCopy copy = copies.get(loan.getCopyId());
        copy.setStatus(CopyStatus.AVAILABLE);
        for (LibraryObserver obs : observers) obs.onLoanReturned(loan, fine);
        List<String> queue = holds.get(loan.getBookId());
        if (!queue.isEmpty()) {
            String promotedMemberId = queue.remove(0);
            copy.setStatus(CopyStatus.CHECKED_OUT);
            loanCounter++;
            String newLoanId = "LOAN-" + loanCounter;
            int newDueDay = returnDay + eligibilityStrategy.loanDurationDays(book.getCategory());
            Loan promotedLoan = new Loan(newLoanId, promotedMemberId, copy.getCopyId(), loan.getBookId(), returnDay, newDueDay);
            loans.put(newLoanId, promotedLoan);
            for (LibraryObserver obs : observers) obs.onLoanCreated(promotedLoan);
        }
        return fine;
    }
}
```

**python**

```python
class BookCategory:
    REGULAR = "REGULAR"
    PREMIUM = "PREMIUM"

class CopyStatus:
    AVAILABLE = "AVAILABLE"
    CHECKED_OUT = "CHECKED_OUT"

class Book:
    def __init__(self, book_id, title, category):
        self.book_id = book_id
        self.title = title
        self.category = category

class BookCopy:
    def __init__(self, copy_id, book_id):
        self.copy_id = copy_id
        self.book_id = book_id
        self.status = CopyStatus.AVAILABLE

    def is_available(self):
        return self.status == CopyStatus.AVAILABLE

class BookCopyFactory:
    def create_copies(self, book_id, count):
        created = []
        for i in range(1, count + 1):
            created.append(BookCopy(f"{book_id}-C{i}", book_id))
        return created

class BorrowingEligibilityStrategy:
    def check_eligibility(self, member, active_loan_count):
        raise NotImplementedError

    def loan_duration_days(self, category):
        raise NotImplementedError

    def fine_for_days_late(self, category, days_late):
        raise NotImplementedError

class LimitAndFineEligibilityStrategy(BorrowingEligibilityStrategy):
    MAX_ACTIVE_LOANS = 3
    MAX_OUTSTANDING_FINE = 5.0

    def check_eligibility(self, member, active_loan_count):
        if member.outstanding_fines > self.MAX_OUTSTANDING_FINE:
            return "Outstanding fines exceed limit"
        if active_loan_count >= self.MAX_ACTIVE_LOANS:
            return "Loan limit reached"
        return None

    def loan_duration_days(self, category):
        return 7 if category == BookCategory.PREMIUM else 14

    def fine_for_days_late(self, category, days_late):
        if days_late <= 0:
            return 0.0
        per_day = 1.0 if category == BookCategory.PREMIUM else 0.5
        cap = 10.0 if category == BookCategory.PREMIUM else 5.0
        raw = per_day * days_late
        return min(raw, cap)

class Member:
    def __init__(self, member_id, name, outstanding_fines):
        self.member_id = member_id
        self.name = name
        self.outstanding_fines = outstanding_fines

    def add_fine(self, amount):
        self.outstanding_fines += amount

class Loan:
    def __init__(self, loan_id, member_id, copy_id, book_id, checkout_day, due_day):
        self.loan_id = loan_id
        self.member_id = member_id
        self.copy_id = copy_id
        self.book_id = book_id
        self.checkout_day = checkout_day
        self.due_day = due_day
        self.fine = 0.0
        self.status = "ACTIVE"

class LibraryObserver:
    def on_loan_created(self, loan): raise NotImplementedError
    def on_loan_rejected(self, member_id, reason): raise NotImplementedError
    def on_hold_placed(self, member_id, book_id): raise NotImplementedError
    def on_loan_returned(self, loan, fine): raise NotImplementedError

class ConsoleLibraryObserver(LibraryObserver):
    def on_loan_created(self, loan):
        print(f"Loan {loan.loan_id} created for {loan.member_id}, copy {loan.copy_id}, due day {loan.due_day}")

    def on_loan_rejected(self, member_id, reason):
        print(f"Checkout rejected for {member_id}: {reason}")

    def on_hold_placed(self, member_id, book_id):
        print(f"Hold placed for {member_id} on book {book_id}")

    def on_loan_returned(self, loan, fine):
        print(f"Loan {loan.loan_id} returned by {loan.member_id}, fine {fine}")

class BorrowingNotEligibleException(Exception): pass
class InvalidLoanException(Exception): pass
class LoanNotActiveException(Exception): pass

class LibraryService:
    def __init__(self, eligibility_strategy):
        self.books = {}
        self.copies = {}
        self.members = {}
        self.loans = {}
        self.holds = {}
        self.eligibility_strategy = eligibility_strategy
        self.observers = []
        self.loan_counter = 0

    def add_book(self, book):
        self.books[book.book_id] = book
        self.holds[book.book_id] = []

    def add_copies(self, new_copies):
        for c in new_copies:
            self.copies[c.copy_id] = c

    def add_member(self, member):
        self.members[member.member_id] = member

    def add_observer(self, observer):
        self.observers.append(observer)

    def _active_loan_count(self, member_id):
        count = 0
        for l in self.loans.values():
            if l.member_id == member_id and l.status == "ACTIVE":
                count += 1
        return count

    def _find_free_copy(self, book_id):
        for c in self.copies.values():
            if c.book_id == book_id and c.is_available():
                return c
        return None

    def checkout(self, member_id, book_id):
        member = self.members[member_id]
        book = self.books[book_id]
        reason = self.eligibility_strategy.check_eligibility(member, self._active_loan_count(member_id))
        if reason is not None:
            for obs in self.observers:
                obs.on_loan_rejected(member_id, reason)
            raise BorrowingNotEligibleException(reason)
        copy = self._find_free_copy(book_id)
        if copy is None:
            self.holds[book_id].append(member_id)
            for obs in self.observers:
                obs.on_hold_placed(member_id, book_id)
            return None
        copy.status = CopyStatus.CHECKED_OUT
        self.loan_counter += 1
        loan_id = f"LOAN-{self.loan_counter}"
        due_day = self.eligibility_strategy.loan_duration_days(book.category)
        loan = Loan(loan_id, member_id, copy.copy_id, book_id, 0, due_day)
        self.loans[loan_id] = loan
        for obs in self.observers:
            obs.on_loan_created(loan)
        return loan

    def return_book(self, loan_id, return_day):
        loan = self.loans.get(loan_id)
        if loan is None:
            raise InvalidLoanException(f"Unknown loan: {loan_id}")
        if loan.status != "ACTIVE":
            raise LoanNotActiveException(f"Loan {loan_id} is not active")
        book = self.books[loan.book_id]
        days_late = max(0, return_day-loan.due_day)
        fine = self.eligibility_strategy.fine_for_days_late(book.category, days_late)
        member = self.members[loan.member_id]
        member.add_fine(fine)
        loan.fine = fine
        loan.status = "RETURNED"
        copy = self.copies[loan.copy_id]
        copy.status = CopyStatus.AVAILABLE
        for obs in self.observers:
            obs.on_loan_returned(loan, fine)
        queue = self.holds[loan.book_id]
        if queue:
            promoted_member_id = queue.pop(0)
            copy.status = CopyStatus.CHECKED_OUT
            self.loan_counter += 1
            new_loan_id = f"LOAN-{self.loan_counter}"
            new_due_day = return_day + self.eligibility_strategy.loan_duration_days(book.category)
            promoted_loan = Loan(new_loan_id, promoted_member_id, copy.copy_id, loan.book_id, return_day, new_due_day)
            self.loans[new_loan_id] = promoted_loan
            for obs in self.observers:
                obs.on_loan_created(promoted_loan)
        return fine

def main():
    service = LibraryService(LimitAndFineEligibilityStrategy())
    service.add_observer(ConsoleLibraryObserver())

    b1 = Book("B1", "Design Patterns", BookCategory.PREMIUM)
    b2 = Book("B2", "Intro to Algorithms", BookCategory.REGULAR)
    service.add_book(b1)
    service.add_book(b2)

    factory = BookCopyFactory()
    service.add_copies(factory.create_copies("B1", 1))
    service.add_copies(factory.create_copies("B2", 1))

    service.add_member(Member("Alice", "Alice", 0.0))
    service.add_member(Member("Bob", "Bob", 0.0))
    service.add_member(Member("Carol", "Carol", 6.0))

    loan1 = service.checkout("Alice", "B1")

    service.checkout("Bob", "B1")

    try:
        service.checkout("Carol", "B2")
    except BorrowingNotEligibleException as e:
        print(f"Caught expected: {e}")

    service.return_book(loan1.loan_id, 10)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

enum class BookCategory { REGULAR, PREMIUM };
enum class CopyStatus { AVAILABLE, CHECKED_OUT };

class Book {
public:
    string bookId;
    string title;
    BookCategory category;

    Book() {}
    Book(string id, string t, BookCategory cat) : bookId(id), title(t), category(cat) {}
};

class BookCopy {
public:
    string copyId;
    string bookId;
    CopyStatus status;

    BookCopy() {}
    BookCopy(string cId, string bId) : copyId(cId), bookId(bId), status(CopyStatus::AVAILABLE) {}

    bool isAvailable() const { return status == CopyStatus::AVAILABLE; }
};

class BookCopyFactory {
public:
    vector<BookCopy> createCopies(string bookId, int count) {
        vector<BookCopy> created;
        for (int i = 1; i <= count; i++) {
            created.push_back(BookCopy(bookId + "-C" + to_string(i), bookId));
        }
        return created;
    }
};

class Member {
public:
    string memberId;
    string name;
    double outstandingFines;

    Member() {}
    Member(string id, string n, double fines) : memberId(id), name(n), outstandingFines(fines) {}

    void addFine(double amount) { outstandingFines += amount; }
};

class Loan {
public:
    string loanId;
    string memberId;
    string copyId;
    string bookId;
    int checkoutDay;
    int dueDay;
    double fine;
    string status;

    Loan() : fine(0.0) {}
    Loan(string id, string memId, string cId, string bId, int checkout, int due)
        : loanId(id), memberId(memId), copyId(cId), bookId(bId), checkoutDay(checkout), dueDay(due), fine(0.0), status("ACTIVE") {}
};

class BorrowingEligibilityStrategy {
public:
    virtual string checkEligibility(const Member& member, int activeLoanCount) = 0;
    virtual int loanDurationDays(BookCategory category) = 0;
    virtual double fineForDaysLate(BookCategory category, int daysLate) = 0;
    virtual ~BorrowingEligibilityStrategy() {}
};

class LimitAndFineEligibilityStrategy : public BorrowingEligibilityStrategy {
    const int maxActiveLoans = 3;
    const double maxOutstandingFine = 5.0;

public:
    string checkEligibility(const Member& member, int activeLoanCount) override {
        if (member.outstandingFines > maxOutstandingFine) {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= maxActiveLoans) {
            return "Loan limit reached";
        }
        return "";
    }

    int loanDurationDays(BookCategory category) override {
        return (category == BookCategory::PREMIUM) ? 7 : 14;
    }

    double fineForDaysLate(BookCategory category, int daysLate) override {
        if (daysLate <= 0) return 0.0;
        double perDay = (category == BookCategory::PREMIUM) ? 1.0 : 0.5;
        double cap = (category == BookCategory::PREMIUM) ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return min(raw, cap);
    }
};

class LibraryObserver {
public:
    virtual void onLoanCreated(const Loan& loan) = 0;
    virtual void onLoanRejected(const string& memberId, const string& reason) = 0;
    virtual void onHoldPlaced(const string& memberId, const string& bookId) = 0;
    virtual void onLoanReturned(const Loan& loan, double fine) = 0;
    virtual ~LibraryObserver() {}
};

string formatAmount(double value) {
    ostringstream out;
    out << value;
    string text = out.str();
    if (text.find('.') == string::npos) text += ".0";
    return text;
}

class ConsoleLibraryObserver : public LibraryObserver {
public:
    void onLoanCreated(const Loan& loan) override {
        cout << "Loan " << loan.loanId << " created for " << loan.memberId << ", copy " << loan.copyId << ", due day " << loan.dueDay << endl;
    }
    void onLoanRejected(const string& memberId, const string& reason) override {
        cout << "Checkout rejected for " << memberId << ": " << reason << endl;
    }
    void onHoldPlaced(const string& memberId, const string& bookId) override {
        cout << "Hold placed for " << memberId << " on book " << bookId << endl;
    }
    void onLoanReturned(const Loan& loan, double fine) override {
        cout << "Loan " << loan.loanId << " returned by " << loan.memberId << ", fine " << formatAmount(fine) << endl;
    }
};

class BorrowingNotEligibleException : public runtime_error {
public: BorrowingNotEligibleException(const string& msg) : runtime_error(msg) {}
};
class InvalidLoanException : public runtime_error {
public: InvalidLoanException(const string& msg) : runtime_error(msg) {}
};
class LoanNotActiveException : public runtime_error {
public: LoanNotActiveException(const string& msg) : runtime_error(msg) {}
};

class LibraryService {
    map<string, Book> books;
    map<string, BookCopy> copies;
    map<string, Member> members;
    map<string, Loan> loans;
    map<string, vector<string>> holds;
    shared_ptr<BorrowingEligibilityStrategy> eligibilityStrategy;
    vector<shared_ptr<LibraryObserver>> observers;
    int loanCounter = 0;

    int activeLoanCount(string memberId) {
        int count = 0;
        for (auto& entry : loans) {
            if (entry.second.memberId == memberId && entry.second.status == "ACTIVE") count++;
        }
        return count;
    }

    string findFreeCopyId(string bookId) {
        for (auto& entry : copies) {
            if (entry.second.bookId == bookId && entry.second.isAvailable()) return entry.first;
        }
        return "";
    }

public:
    LibraryService(shared_ptr<BorrowingEligibilityStrategy> strategy) : eligibilityStrategy(strategy) {}

    void addBook(Book book) { books.insert({book.bookId, book}); holds[book.bookId] = {}; }
    void addCopies(vector<BookCopy> newCopies) { for (auto& c : newCopies) copies.insert({c.copyId, c}); }
    void addMember(Member member) { members.insert({member.memberId, member}); }
    void addObserver(shared_ptr<LibraryObserver> observer) { observers.push_back(observer); }

    Loan* checkout(string memberId, string bookId) {
        Member& member = members.at(memberId);
        Book& book = books.at(bookId);
        string reason = eligibilityStrategy->checkEligibility(member, activeLoanCount(memberId));
        if (!reason.empty()) {
            for (auto& obs : observers) obs->onLoanRejected(memberId, reason);
            throw BorrowingNotEligibleException(reason);
        }
        string copyId = findFreeCopyId(bookId);
        if (copyId.empty()) {
            holds[bookId].push_back(memberId);
            for (auto& obs : observers) obs->onHoldPlaced(memberId, bookId);
            return nullptr;
        }
        copies.at(copyId).status = CopyStatus::CHECKED_OUT;
        loanCounter++;
        string loanId = "LOAN-" + to_string(loanCounter);
        int dueDay = eligibilityStrategy->loanDurationDays(book.category);
        loans[loanId] = Loan(loanId, memberId, copyId, bookId, 0, dueDay);
        for (auto& obs : observers) obs->onLoanCreated(loans[loanId]);
        return &loans[loanId];
    }

    double returnBook(string loanId, int returnDay) {
        auto it = loans.find(loanId);
        if (it == loans.end()) throw InvalidLoanException("Unknown loan: " + loanId);
        Loan& loan = it->second;
        if (loan.status != "ACTIVE") throw LoanNotActiveException("Loan " + loanId + " is not active");
        Book& book = books.at(loan.bookId);
        int daysLate = max(0, returnDay-loan.dueDay);
        double fine = eligibilityStrategy->fineForDaysLate(book.category, daysLate);
        Member& member = members.at(loan.memberId);
        member.addFine(fine);
        loan.fine = fine;
        loan.status = "RETURNED";
        BookCopy& copy = copies.at(loan.copyId);
        copy.status = CopyStatus::AVAILABLE;
        for (auto& obs : observers) obs->onLoanReturned(loan, fine);
        auto& queue = holds[loan.bookId];
        if (!queue.empty()) {
            string promotedMemberId = queue.front();
            queue.erase(queue.begin());
            copy.status = CopyStatus::CHECKED_OUT;
            loanCounter++;
            string newLoanId = "LOAN-" + to_string(loanCounter);
            int newDueDay = returnDay + eligibilityStrategy->loanDurationDays(book.category);
            loans[newLoanId] = Loan(newLoanId, promotedMemberId, loan.copyId, loan.bookId, returnDay, newDueDay);
            for (auto& obs : observers) obs->onLoanCreated(loans[newLoanId]);
        }
        return fine;
    }
};

int main() {
    auto service = LibraryService(make_shared<LimitAndFineEligibilityStrategy>());
    service.addObserver(make_shared<ConsoleLibraryObserver>());

    Book b1("B1", "Design Patterns", BookCategory::PREMIUM);
    Book b2("B2", "Intro to Algorithms", BookCategory::REGULAR);
    service.addBook(b1);
    service.addBook(b2);

    BookCopyFactory factory;
    service.addCopies(factory.createCopies("B1", 1));
    service.addCopies(factory.createCopies("B2", 1));

    service.addMember(Member("Alice", "Alice", 0.0));
    service.addMember(Member("Bob", "Bob", 0.0));
    service.addMember(Member("Carol", "Carol", 6.0));

    Loan* loan1 = service.checkout("Alice", "B1");

    service.checkout("Bob", "B1");

    try {
        service.checkout("Carol", "B2");
    } catch (BorrowingNotEligibleException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.returnBook(loan1->loanId, 10);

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
        LibraryService service = new LibraryService(new LimitAndFineEligibilityStrategy());
        service.AddObserver(new ConsoleLibraryObserver());

        Book b1 = new Book("B1", "Design Patterns", BookCategory.PREMIUM);
        Book b2 = new Book("B2", "Intro to Algorithms", BookCategory.REGULAR);
        service.AddBook(b1);
        service.AddBook(b2);

        BookCopyFactory factory = new BookCopyFactory();
        service.AddCopies(factory.CreateCopies("B1", 1));
        service.AddCopies(factory.CreateCopies("B2", 1));

        service.AddMember(new Member("Alice", "Alice", 0.0));
        service.AddMember(new Member("Bob", "Bob", 0.0));
        service.AddMember(new Member("Carol", "Carol", 6.0));

        Loan loan1 = service.Checkout("Alice", "B1");

        service.Checkout("Bob", "B1");

        try
        {
            service.Checkout("Carol", "B2");
        }
        catch (BorrowingNotEligibleException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.ReturnBook(loan1.LoanId, 10);
    }
}

enum BookCategory { REGULAR, PREMIUM }
enum CopyStatus { AVAILABLE, CHECKED_OUT }

class Book
{
    public string BookId { get; private set; }
    public string Title { get; private set; }
    public BookCategory Category { get; private set; }

    public Book(string bookId, string title, BookCategory category)
    {
        BookId = bookId;
        Title = title;
        Category = category;
    }
}

class BookCopy
{
    public string CopyId { get; private set; }
    public string BookId { get; private set; }
    public CopyStatus Status { get; set; }

    public BookCopy(string copyId, string bookId)
    {
        CopyId = copyId;
        BookId = bookId;
        Status = CopyStatus.AVAILABLE;
    }

    public bool IsAvailable()
    {
        return Status == CopyStatus.AVAILABLE;
    }
}

class BookCopyFactory
{
    public List<BookCopy> CreateCopies(string bookId, int count)
    {
        List<BookCopy> created = new List<BookCopy>();
        for (int i = 1; i <= count; i++)
        {
            created.Add(new BookCopy(bookId + "-C" + i, bookId));
        }
        return created;
    }
}

interface BorrowingEligibilityStrategy
{
    string CheckEligibility(Member member, int activeLoanCount);
    int LoanDurationDays(BookCategory category);
    double FineForDaysLate(BookCategory category, int daysLate);
}

class LimitAndFineEligibilityStrategy : BorrowingEligibilityStrategy
{
    private const int MaxActiveLoans = 3;
    private const double MaxOutstandingFine = 5.0;

    public string CheckEligibility(Member member, int activeLoanCount)
    {
        if (member.OutstandingFines > MaxOutstandingFine)
        {
            return "Outstanding fines exceed limit";
        }
        if (activeLoanCount >= MaxActiveLoans)
        {
            return "Loan limit reached";
        }
        return null;
    }

    public int LoanDurationDays(BookCategory category)
    {
        return category == BookCategory.PREMIUM ? 7 : 14;
    }

    public double FineForDaysLate(BookCategory category, int daysLate)
    {
        if (daysLate <= 0) return 0.0;
        double perDay = category == BookCategory.PREMIUM ? 1.0 : 0.5;
        double cap = category == BookCategory.PREMIUM ? 10.0 : 5.0;
        double raw = perDay * daysLate;
        return Math.Min(raw, cap);
    }
}

class Member
{
    public string MemberId { get; private set; }
    public string Name { get; private set; }
    public double OutstandingFines { get; private set; }

    public Member(string memberId, string name, double outstandingFines)
    {
        MemberId = memberId;
        Name = name;
        OutstandingFines = outstandingFines;
    }

    public void AddFine(double amount)
    {
        OutstandingFines += amount;
    }
}

class Loan
{
    public string LoanId { get; private set; }
    public string MemberId { get; private set; }
    public string CopyId { get; private set; }
    public string BookId { get; private set; }
    public int CheckoutDay { get; private set; }
    public int DueDay { get; private set; }
    public double Fine { get; set; }
    public string Status { get; set; }

    public Loan(string loanId, string memberId, string copyId, string bookId, int checkoutDay, int dueDay)
    {
        LoanId = loanId;
        MemberId = memberId;
        CopyId = copyId;
        BookId = bookId;
        CheckoutDay = checkoutDay;
        DueDay = dueDay;
        Fine = 0.0;
        Status = "ACTIVE";
    }
}

interface LibraryObserver
{
    void OnLoanCreated(Loan loan);
    void OnLoanRejected(string memberId, string reason);
    void OnHoldPlaced(string memberId, string bookId);
    void OnLoanReturned(Loan loan, double fine);
}

class ConsoleLibraryObserver : LibraryObserver
{
    public void OnLoanCreated(Loan loan)
    {
        Console.WriteLine("Loan " + loan.LoanId + " created for " + loan.MemberId + ", copy " + loan.CopyId + ", due day " + loan.DueDay);
    }

    public void OnLoanRejected(string memberId, string reason)
    {
        Console.WriteLine("Checkout rejected for " + memberId + ": " + reason);
    }

    public void OnHoldPlaced(string memberId, string bookId)
    {
        Console.WriteLine("Hold placed for " + memberId + " on book " + bookId);
    }

    public void OnLoanReturned(Loan loan, double fine)
    {
        Console.WriteLine("Loan " + loan.LoanId + " returned by " + loan.MemberId + ", fine " + FormatAmount(fine));
    }

    private static string FormatAmount(double fine)
    {
        string text = fine.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }
}

class BorrowingNotEligibleException : Exception
{
    public BorrowingNotEligibleException(string msg) : base(msg) { }
}

class InvalidLoanException : Exception
{
    public InvalidLoanException(string msg) : base(msg) { }
}

class LoanNotActiveException : Exception
{
    public LoanNotActiveException(string msg) : base(msg) { }
}

class LibraryService
{
    private readonly Dictionary<string, Book> books = new Dictionary<string, Book>();
    private readonly Dictionary<string, BookCopy> copies = new Dictionary<string, BookCopy>();
    private readonly Dictionary<string, Member> members = new Dictionary<string, Member>();
    private readonly Dictionary<string, Loan> loans = new Dictionary<string, Loan>();
    private readonly Dictionary<string, List<string>> holds = new Dictionary<string, List<string>>();
    private readonly BorrowingEligibilityStrategy eligibilityStrategy;
    private readonly List<LibraryObserver> observers = new List<LibraryObserver>();
    private readonly object sync = new object();
    private int loanCounter = 0;

    public LibraryService(BorrowingEligibilityStrategy eligibilityStrategy)
    {
        this.eligibilityStrategy = eligibilityStrategy;
    }

    public void AddBook(Book book)
    {
        books[book.BookId] = book;
        holds[book.BookId] = new List<string>();
    }

    public void AddCopies(List<BookCopy> newCopies)
    {
        foreach (BookCopy c in newCopies)
        {
            copies[c.CopyId] = c;
        }
    }

    public void AddMember(Member member)
    {
        members[member.MemberId] = member;
    }

    public void AddObserver(LibraryObserver observer)
    {
        observers.Add(observer);
    }

    private int ActiveLoanCount(string memberId)
    {
        int count = 0;
        foreach (Loan l in loans.Values)
        {
            if (l.MemberId == memberId && l.Status == "ACTIVE") count++;
        }
        return count;
    }

    private BookCopy FindFreeCopy(string bookId)
    {
        foreach (BookCopy c in copies.Values)
        {
            if (c.BookId == bookId && c.IsAvailable()) return c;
        }
        return null;
    }

    public Loan Checkout(string memberId, string bookId)
    {
        lock (sync)
        {
            Member member = members[memberId];
            Book book = books[bookId];
            string reason = eligibilityStrategy.CheckEligibility(member, ActiveLoanCount(memberId));
            if (reason != null)
            {
                foreach (LibraryObserver obs in observers) obs.OnLoanRejected(memberId, reason);
                throw new BorrowingNotEligibleException(reason);
            }
            BookCopy copy = FindFreeCopy(bookId);
            if (copy == null)
            {
                holds[bookId].Add(memberId);
                foreach (LibraryObserver obs in observers) obs.OnHoldPlaced(memberId, bookId);
                return null;
            }
            copy.Status = CopyStatus.CHECKED_OUT;
            loanCounter++;
            string loanId = "LOAN-" + loanCounter;
            int dueDay = eligibilityStrategy.LoanDurationDays(book.Category);
            Loan loan = new Loan(loanId, memberId, copy.CopyId, bookId, 0, dueDay);
            loans[loanId] = loan;
            foreach (LibraryObserver obs in observers) obs.OnLoanCreated(loan);
            return loan;
        }
    }

    public double ReturnBook(string loanId, int returnDay)
    {
        lock (sync)
        {
            Loan loan;
            if (!loans.TryGetValue(loanId, out loan)) throw new InvalidLoanException("Unknown loan: " + loanId);
            if (loan.Status != "ACTIVE") throw new LoanNotActiveException("Loan " + loanId + " is" + " not active");
            Book book = books[loan.BookId];
            int daysLate = Math.Max(0, returnDay - loan.DueDay);
            double fine = eligibilityStrategy.FineForDaysLate(book.Category, daysLate);
            Member member = members[loan.MemberId];
            member.AddFine(fine);
            loan.Fine = fine;
            loan.Status = "RETURNED";
            BookCopy copy = copies[loan.CopyId];
            copy.Status = CopyStatus.AVAILABLE;
            foreach (LibraryObserver obs in observers) obs.OnLoanReturned(loan, fine);
            List<string> queue = holds[loan.BookId];
            if (queue.Count > 0)
            {
                string promotedMemberId = queue[0];
                queue.RemoveAt(0);
                copy.Status = CopyStatus.CHECKED_OUT;
                loanCounter++;
                string newLoanId = "LOAN-" + loanCounter;
                int newDueDay = returnDay + eligibilityStrategy.LoanDurationDays(book.Category);
                Loan promotedLoan = new Loan(newLoanId, promotedMemberId, copy.CopyId, loan.BookId, returnDay, newDueDay);
                loans[newLoanId] = promotedLoan;
                foreach (LibraryObserver obs in observers) obs.OnLoanCreated(promotedLoan);
            }
            return fine;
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
	"strings"
	"sync"
)

type BookCategory int

const (
	REGULAR BookCategory = iota
	PREMIUM
)

func (c BookCategory) String() string {
	if c == PREMIUM {
		return "PREMIUM"
	}
	return "REGULAR"
}

type CopyStatus int

const (
	AVAILABLE CopyStatus = iota
	CHECKED_OUT
)

func (s CopyStatus) String() string {
	if s == CHECKED_OUT {
		return "CHECKED_OUT"
	}
	return "AVAILABLE"
}

type Book struct {
	bookID   string
	title    string
	category BookCategory
}

func NewBook(bookID, title string, category BookCategory) *Book {
	return &Book{bookID: bookID, title: title, category: category}
}

func (b *Book) BookID() string         { return b.bookID }
func (b *Book) Title() string          { return b.title }
func (b *Book) Category() BookCategory { return b.category }

type BookCopy struct {
	copyID string
	bookID string
	status CopyStatus
}

func NewBookCopy(copyID, bookID string) *BookCopy {
	return &BookCopy{copyID: copyID, bookID: bookID, status: AVAILABLE}
}

func (c *BookCopy) CopyID() string              { return c.copyID }
func (c *BookCopy) BookID() string              { return c.bookID }
func (c *BookCopy) Status() CopyStatus          { return c.status }
func (c *BookCopy) SetStatus(status CopyStatus) { c.status = status }
func (c *BookCopy) IsAvailable() bool           { return c.status == AVAILABLE }

type BookCopyFactory struct{}

func (f *BookCopyFactory) CreateCopies(bookID string, count int) []*BookCopy {
	created := []*BookCopy{}
	for i := 1; i <= count; i++ {
		created = append(created, NewBookCopy(bookID+"-C"+strconv.Itoa(i), bookID))
	}
	return created
}

type BorrowingEligibilityStrategy interface {
	CheckEligibility(member *Member, activeLoanCount int) string
	LoanDurationDays(category BookCategory) int
	FineForDaysLate(category BookCategory, daysLate int) float64
}

const (
	maxActiveLoans     = 3
	maxOutstandingFine = 5.0
)

type LimitAndFineEligibilityStrategy struct{}

func (s *LimitAndFineEligibilityStrategy) CheckEligibility(member *Member, activeLoanCount int) string {
	if member.OutstandingFines() > maxOutstandingFine {
		return "Outstanding fines exceed limit"
	}
	if activeLoanCount >= maxActiveLoans {
		return "Loan limit reached"
	}
	return ""
}

func (s *LimitAndFineEligibilityStrategy) LoanDurationDays(category BookCategory) int {
	if category == PREMIUM {
		return 7
	}
	return 14
}

func (s *LimitAndFineEligibilityStrategy) FineForDaysLate(category BookCategory, daysLate int) float64 {
	if daysLate <= 0 {
		return 0.0
	}
	perDay, limit := 0.5, 5.0
	if category == PREMIUM {
		perDay, limit = 1.0, 10.0
	}
	raw := perDay * float64(daysLate)
	if raw < limit {
		return raw
	}
	return limit
}

type Member struct {
	memberID         string
	name             string
	outstandingFines float64
}

func NewMember(memberID, name string, outstandingFines float64) *Member {
	return &Member{memberID: memberID, name: name, outstandingFines: outstandingFines}
}

func (m *Member) MemberID() string          { return m.memberID }
func (m *Member) Name() string              { return m.name }
func (m *Member) OutstandingFines() float64 { return m.outstandingFines }
func (m *Member) AddFine(amount float64)    { m.outstandingFines += amount }

type Loan struct {
	loanID      string
	memberID    string
	copyID      string
	bookID      string
	checkoutDay int
	dueDay      int
	fine        float64
	status      string
}

func NewLoan(loanID, memberID, copyID, bookID string, checkoutDay, dueDay int) *Loan {
	return &Loan{loanID: loanID, memberID: memberID, copyID: copyID, bookID: bookID, checkoutDay: checkoutDay, dueDay: dueDay, fine: 0.0, status: "ACTIVE"}
}

func (l *Loan) LoanID() string          { return l.loanID }
func (l *Loan) MemberID() string        { return l.memberID }
func (l *Loan) CopyID() string          { return l.copyID }
func (l *Loan) BookID() string          { return l.bookID }
func (l *Loan) DueDay() int             { return l.dueDay }
func (l *Loan) Fine() float64           { return l.fine }
func (l *Loan) SetFine(fine float64)    { l.fine = fine }
func (l *Loan) Status() string          { return l.status }
func (l *Loan) SetStatus(status string) { l.status = status }

type LibraryObserver interface {
	OnLoanCreated(loan *Loan)
	OnLoanRejected(memberID, reason string)
	OnHoldPlaced(memberID, bookID string)
	OnLoanReturned(loan *Loan, fine float64)
}

type ConsoleLibraryObserver struct{}

func (o *ConsoleLibraryObserver) OnLoanCreated(loan *Loan) {
	fmt.Println("Loan " + loan.LoanID() + " created for " + loan.MemberID() + ", copy " + loan.CopyID() + ", due day " + strconv.Itoa(loan.DueDay()))
}

func (o *ConsoleLibraryObserver) OnLoanRejected(memberID, reason string) {
	fmt.Println("Checkout rejected for " + memberID + ": " + reason)
}

func (o *ConsoleLibraryObserver) OnHoldPlaced(memberID, bookID string) {
	fmt.Println("Hold placed for " + memberID + " on book " + bookID)
}

func (o *ConsoleLibraryObserver) OnLoanReturned(loan *Loan, fine float64) {
	fmt.Println("Loan " + loan.LoanID() + " returned by " + loan.MemberID() + ", fine " + formatAmount(fine))
}

func formatAmount(fine float64) string {
	text := strconv.FormatFloat(fine, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type BorrowingNotEligibleException struct{ msg string }

func (e *BorrowingNotEligibleException) Error() string { return e.msg }

type InvalidLoanException struct{ msg string }

func (e *InvalidLoanException) Error() string { return e.msg }

type LoanNotActiveException struct{ msg string }

func (e *LoanNotActiveException) Error() string { return e.msg }

type LibraryService struct {
	mu                  sync.Mutex
	books               map[string]*Book
	copies              map[string]*BookCopy
	copyOrder           []string
	members             map[string]*Member
	loans               map[string]*Loan
	holds               map[string][]string
	eligibilityStrategy BorrowingEligibilityStrategy
	observers           []LibraryObserver
	loanCounter         int
}

func NewLibraryService(eligibilityStrategy BorrowingEligibilityStrategy) *LibraryService {
	return &LibraryService{
		books:               map[string]*Book{},
		copies:              map[string]*BookCopy{},
		members:             map[string]*Member{},
		loans:               map[string]*Loan{},
		holds:               map[string][]string{},
		eligibilityStrategy: eligibilityStrategy,
	}
}

func (s *LibraryService) AddBook(book *Book) {
	s.books[book.BookID()] = book
	s.holds[book.BookID()] = []string{}
}

func (s *LibraryService) AddCopies(newCopies []*BookCopy) {
	for _, c := range newCopies {
		if _, exists := s.copies[c.CopyID()]; !exists {
			s.copyOrder = append(s.copyOrder, c.CopyID())
		}
		s.copies[c.CopyID()] = c
	}
}

func (s *LibraryService) AddMember(member *Member) {
	s.members[member.MemberID()] = member
}

func (s *LibraryService) AddObserver(observer LibraryObserver) {
	s.observers = append(s.observers, observer)
}

func (s *LibraryService) activeLoanCount(memberID string) int {
	count := 0
	for _, l := range s.loans {
		if l.MemberID() == memberID && l.Status() == "ACTIVE" {
			count++
		}
	}
	return count
}

func (s *LibraryService) findFreeCopy(bookID string) *BookCopy {
	for _, id := range s.copyOrder {
		c := s.copies[id]
		if c.BookID() == bookID && c.IsAvailable() {
			return c
		}
	}
	return nil
}

func (s *LibraryService) Checkout(memberID, bookID string) (*Loan, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	member := s.members[memberID]
	book := s.books[bookID]
	reason := s.eligibilityStrategy.CheckEligibility(member, s.activeLoanCount(memberID))
	if reason != "" {
		for _, obs := range s.observers {
			obs.OnLoanRejected(memberID, reason)
		}
		return nil, &BorrowingNotEligibleException{msg: reason}
	}
	bookCopy := s.findFreeCopy(bookID)
	if bookCopy == nil {
		s.holds[bookID] = append(s.holds[bookID], memberID)
		for _, obs := range s.observers {
			obs.OnHoldPlaced(memberID, bookID)
		}
		return nil, nil
	}
	bookCopy.SetStatus(CHECKED_OUT)
	s.loanCounter++
	loanID := "LOAN-" + strconv.Itoa(s.loanCounter)
	dueDay := s.eligibilityStrategy.LoanDurationDays(book.Category())
	loan := NewLoan(loanID, memberID, bookCopy.CopyID(), bookID, 0, dueDay)
	s.loans[loanID] = loan
	for _, obs := range s.observers {
		obs.OnLoanCreated(loan)
	}
	return loan, nil
}

func (s *LibraryService) ReturnBook(loanID string, returnDay int) (float64, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	loan, ok := s.loans[loanID]
	if !ok {
		return 0, &InvalidLoanException{msg: "Unknown loan: " + loanID}
	}
	if loan.Status() != "ACTIVE" {
		return 0, &LoanNotActiveException{msg: "Loan " + loanID + " is not active"}
	}
	book := s.books[loan.BookID()]
	daysLate := returnDay - loan.DueDay()
	if daysLate < 0 {
		daysLate = 0
	}
	fine := s.eligibilityStrategy.FineForDaysLate(book.Category(), daysLate)
	member := s.members[loan.MemberID()]
	member.AddFine(fine)
	loan.SetFine(fine)
	loan.SetStatus("RETURNED")
	bookCopy := s.copies[loan.CopyID()]
	bookCopy.SetStatus(AVAILABLE)
	for _, obs := range s.observers {
		obs.OnLoanReturned(loan, fine)
	}
	queue := s.holds[loan.BookID()]
	if len(queue) > 0 {
		promotedMemberID := queue[0]
		s.holds[loan.BookID()] = queue[1:]
		bookCopy.SetStatus(CHECKED_OUT)
		s.loanCounter++
		newLoanID := "LOAN-" + strconv.Itoa(s.loanCounter)
		newDueDay := returnDay + s.eligibilityStrategy.LoanDurationDays(book.Category())
		promotedLoan := NewLoan(newLoanID, promotedMemberID, bookCopy.CopyID(), loan.BookID(), returnDay, newDueDay)
		s.loans[newLoanID] = promotedLoan
		for _, obs := range s.observers {
			obs.OnLoanCreated(promotedLoan)
		}
	}
	return fine, nil
}

func main() {
	service := NewLibraryService(&LimitAndFineEligibilityStrategy{})
	service.AddObserver(&ConsoleLibraryObserver{})

	b1 := NewBook("B1", "Design Patterns", PREMIUM)
	b2 := NewBook("B2", "Intro to Algorithms", REGULAR)
	service.AddBook(b1)
	service.AddBook(b2)

	factory := &BookCopyFactory{}
	service.AddCopies(factory.CreateCopies("B1", 1))
	service.AddCopies(factory.CreateCopies("B2", 1))

	service.AddMember(NewMember("Alice", "Alice", 0.0))
	service.AddMember(NewMember("Bob", "Bob", 0.0))
	service.AddMember(NewMember("Carol", "Carol", 6.0))

	loan1, _ := service.Checkout("Alice", "B1")

	service.Checkout("Bob", "B1")

	if _, err := service.Checkout("Carol", "B2"); err != nil {
		if e, ok := err.(*BorrowingNotEligibleException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.ReturnBook(loan1.LoanID(), 10)
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/library/
  Book.java
  BookCategory.java
  BookCopy.java
  CopyStatus.java
  BookCopyFactory.java
  BorrowingEligibilityStrategy.java
  LimitAndFineEligibilityStrategy.java
  Member.java
  Loan.java
  LibraryObserver.java
  ConsoleLibraryObserver.java
  LibraryService.java
  exceptions/
    BorrowingNotEligibleException.java
    InvalidLoanException.java
    LoanNotActiveException.java
  Main.java
```

**python**

```python
library/
  __init__.py
  book.py
  book_copy.py
  book_copy_factory.py
  eligibility_strategy.py
  member.py
  loan.py
  library_observer.py
  exceptions.py
  library_service.py
  main.py
```

**cpp**

```cpp
library/
  include/
    Book.h
    BookCopy.h
    BookCopyFactory.h
    BorrowingEligibilityStrategy.h
    Member.h
    Loan.h
    LibraryObserver.h
    Exceptions.h
    LibraryService.h
  src/
    BookCopyFactory.cpp
    LimitAndFineEligibilityStrategy.cpp
    LibraryService.cpp
    main.cpp
```

**csharp**

```csharp
library/
  Book.cs
  BookCopy.cs
  BookCopyFactory.cs
  EligibilityStrategy.cs
  Member.cs
  Loan.cs
  LibraryObserver.cs
  Exceptions.cs
  LibraryService.cs
  Program.cs
```

**go**

```go
library/
  book.go
  book_copy.go
  book_copy_factory.go
  eligibility_strategy.go
  member.go
  loan.go
  library_observer.go
  exceptions.go
  library_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/library/
              Book.java
              BookCategory.java
              BookCopy.java
              CopyStatus.java
              BookCopyFactory.java
              BorrowingEligibilityStrategy.java
              LimitAndFineEligibilityStrategy.java
              Member.java
              Loan.java
              LibraryObserver.java
              ConsoleLibraryObserver.java
              LibraryService.java
              exceptions/
                BorrowingNotEligibleException.java
                InvalidLoanException.java
                LoanNotActiveException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why gate checkout on outstanding fines rather than just loan count? Real libraries use fine balance as a proxy for account standing; a member who never returns anything on time is a collection risk regardless of how many books they currently hold.
- Why cap the fine instead of letting it grow indefinitely? An uncapped fine on a lost or forgotten book could grow far past the book's replacement value, which is neither fair to the member nor useful to the library.
- How would you support renewing a loan instead of returning it? Add a renew(loanId) method that extends dueDay by the category's loan duration, but only if the book's hold queue is empty.

---

## Trade-offs & Alternative Designs

- **Fixed loan-limit and fine-limit constants vs per-member-tier configuration:** fixed constants are simple to reason about and test, at the cost of not supporting different privileges for staff, students, or premium members; a production system would likely externalize these into per-tier configuration.
- **Capped linear fine vs no cap:** a cap protects members from runaway charges but means the library recovers less on severely overdue or lost books; a real system might combine a capped daily fine with a separate lost-book replacement charge.
- **Unbounded hold queue vs bounded:** unbounded matches how most libraries actually run holds (no limit on how many members can wait for a popular title), unlike Airline Management System's bounded overbooking limit which reflects a physically constrained aircraft.

---

## Production Considerations & Best Practices

- Persist books, copies, members, and loans in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit loan/hold/return events to a message queue so downstream systems (email reminders, fine statements) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to checkout so retried network requests cannot create duplicate loans.
- Expose metrics on hold-queue length per title to help the library decide which titles need additional copies.
