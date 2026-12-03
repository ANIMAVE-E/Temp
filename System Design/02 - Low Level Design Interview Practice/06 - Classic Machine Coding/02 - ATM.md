# ATM

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **Medium** · Companies: Goldman Sachs, JPMorgan, Paytm · Full Access

Source: https://algorithmxlr8.io/lld-problems/atm

## Content

## 1. Problem Statement

**Design an ATM that lets a customer insert a card, authenticate with a PIN, and then withdraw cash, deposit money, or check their balance.** The machine must verify every transaction with the bank, dispense the right mix of notes, return the card, and stay correct even when things fail midway.The ATM is a physical machine wrapped around two hard problems: a **session that moves through strict stages** (no card, card inserted, authenticated, dispensing), and **money movement that must never be wrong**, even on power failure or a network drop. The first is a classic fit for the State pattern; the second forces careful ordering of checks, debits, and dispensing.- **Actors:** the customer at the machine, the bank service behind it, and the operator who refills cash
- **Scope:** one machine, card and PIN authentication, withdraw, deposit, and balance inquiry, with an in memory bank stub behind an interface
- **Goal:** a clean object oriented design where every rupee is accounted for on every path

The ATM is a state machine standing between a person and their money. The design is judged on what happens when things go wrong.

---

## 2. Functional Requirements

**These are the behaviours the ATM must support for customers and operators.** Everything else in the design exists to deliver this list safely.

![](../images/atm/1783109456945-32392472.png)

- **Insert card:** read the card and start a session
- **Authenticate:** verify the PIN with the bank, allowing at most three attempts
- **Withdraw:** validate the amount, confirm notes are available, debit the bank, and dispense
- **Deposit:** accept cash or cheque and credit the account
- **Balance inquiry:** show the current account balance
- **Dispense correct notes:** break the amount into available denominations
- **Cancel and eject:** the customer can abort at any point and always gets the card back
- **Operator:** refill note cassettes and audit the cash held

---

## 3. Non-Functional Requirements

**An ATM is held to a higher bar than most systems because it hands out physical money.** Five qualities dominate the design.

![](../images/atm/1783109458656-209743476.png)

### 3.1 Security

PINs are verified by the bank, never stored on the machine, and three failures retain the card. Sessions end with the card ejected and state cleared.

### 3.2 Correctness of money movement

**The account debit and the cash dispense must effectively be one atomic outcome.** The design orders checks so a debit never happens unless dispensing is guaranteed possible, and failures roll back.

### 3.3 Extensibility

New transaction types, new note denominations, and new authentication methods must be added as new classes, not edits to the tested core.

### 3.4 Availability

If the bank link is down the machine fails safely: it refuses transactions cleanly and returns the card rather than hanging a session.

### 3.5 Thread Safety

One customer uses the keypad, but the same account is reachable from other channels at the same time, so all balance changes go through an atomic, bank side debit.

---

## 4. Clarifying Questions

**Confirm the scope before designing, because ATM can mean anything from a cash dispenser to a full banking kiosk.** These are the questions worth asking.

- **Transactions:** withdraw only, or also deposit, balance inquiry, and PIN change?
- **Denominations:** which notes does the machine hold, and is the amount restricted to multiples of the smallest note?
- **PIN policy:** how many attempts, and is the card retained or returned after the last failure?
- **Limits:** is there a per transaction or daily withdrawal limit?
- **Bank connectivity:** is the bank always online, and who is the source of truth for balances?
- **Accounts:** one account per card, or can a card select between accounts?
- **Receipts:** are printed receipts in scope?

**Assumed answers for this design:** withdraw, deposit, and balance inquiry; notes of 2000, 500, and 100 with amounts in multiples of 100; three PIN attempts then the card is retained; a daily limit enforced by the bank; the bank is authoritative and reachable; one account per card; receipts noted as an extension.

---

## 5. Assumptions & Constraints

**These decisions keep the design honest and the interview scoped.** Say them out loud so the interviewer can redirect early.

- **Money:** whole rupees as long integers, no floating point anywhere
- **Amounts:** withdrawals must be multiples of 100, the smallest note
- **Authority:** the bank service owns balances and limits; the ATM never computes a balance itself
- **Session:** one customer session at a time, ended by eject, retain, or timeout
- **Cash:** the machine tracks note counts per denomination in cassettes
- **Ordering:** notes are reserved before the debit, and the debit happens before dispensing
- **State:** in memory for the interview; the database section shows the persistent schema

---

## 6. Core Entities

**Underline the nouns in the requirements and the classes name themselves.** Each entity below owns exactly one responsibility.

![](../images/atm/1783109460272-434372583.png)

- **ATM:** the context object owning the session, the current card, and the current state
- **ATMState:** an interface with one implementation per session stage: Idle, CardInserted, Authenticated, Dispensing
- **Card:** the card data read at insertion: number, linked account, expiry
- **BankService:** the interface to the bank: verify PIN, get balance, debit, credit
- **Account:** the bank side record holding balance and daily usage
- **CashDispenser:** owns the note cassettes and turns an amount into physical notes
- **NoteHandler chain:** one handler per denomination, linked 2000 to 500 to 100
- **Transaction:** a record of each attempted operation for auditing

---

## 7. Relationships Between Entities

**Naming the relationship types shows you know who owns whom.** The four classic relationships all appear in this design.

![](../images/atm/1783109461939-115483317.png)

### 7.1 Composition

- **ATM composes CashDispenser:** the dispenser is part of the machine and dies with it
- **CashDispenser composes its cassette counts:** note inventory has no life outside the dispenser

### 7.2 Aggregation

- **ATM aggregates the current Card:** the card exists independently and leaves with the customer
- **CashDispenser aggregates the NoteHandler chain:** handlers are assembled outside and linked together

### 7.3 Association

- **ATM uses BankService:** it calls the bank but owns nothing inside it
- **States call back into the ATM:** to read the card, reach the bank, and switch states

### 7.4 Inheritance and realisation

- **IdleState, CardInsertedState, AuthenticatedState, DispensingState** implement ATMState
- **Note2000Handler, Note500Handler, Note100Handler** extend the abstract NoteHandler

---

## 8. UML Class Diagram

**The class diagram captures the whole design in one view:** the ATM delegates to its state, composes the cash dispenser with its handler chain, and talks to the bank through an interface.

![](../images/atm/1783109463754-230251942.png)

Reading guide: dashed triangle arrows are interface realisation, solid triangles are inheritance, the filled diamond is composition, and open diamonds are aggregation. The two hierarchies, states on the left and note handlers on the right, are the two patterns at work.

---

## 9. Design Patterns Used

**Two patterns carry this design, with two more in supporting roles.** Name each with its justification, never as a buzzword.

### 9.1 State Pattern (the session)

**Why needed:** the same button means different things at different moments. Entering a PIN before a card is inserted is meaningless; withdrawing before authentication must be impossible.

**Why it is the best choice:** the alternative is flags like cardInserted and pinVerified checked in every method, which grows into unreadable, bug prone branching. One class per stage makes the legal transitions explicit.

**What it solves:** illegal operations are rejected by construction, and adding a stage, like a language selection screen, is one new class.

![](../images/atm/1783109465683-763961422.png)

### 9.2 Chain of Responsibility (dispensing notes)

**Why needed:** breaking 3500 into notes is a cascading decision: the 2000 cassette takes its share, passes the remainder to the 500 cassette, which passes on to the 100 cassette.

**Why it is the best choice:** each handler owns one denomination and its count, and the chain order encodes the dispensing policy. Adding a 200 note is one new handler linked in, with zero edits elsewhere.

**What it solves:** no monolithic note calculation, per cassette accounting for free, and a clean failure when the chain cannot cover the amount.

![](../images/atm/1783109467588-295120203.png)

### 9.3 Facade and Singleton (supporting roles)

**The ATM class is a facade:** the keypad and screen call five simple methods and never orchestrate the bank, dispenser, and states themselves. **A single machine instance** can be enforced with a singleton, but say the tradeoff: dependency injection of one instance tests better.

> State runs the session, Chain of Responsibility counts the notes. Everything else is glue.

---

## 10. Class Design

**For every class: its single responsibility, its attributes, and its methods.** Keep each one small enough to read in a minute.

### 10.1 ATM

- **Responsibility:** own the session context and delegate every action to the current state
- **Attributes:** state, currentCard, bankService, cashDispenser
- **Methods:** insertCard(card), enterPin(pin), withdraw(amount), checkBalance(), ejectCard(), plus operator refillNotes

### 10.2 The state implementations

- **IdleState:** accepts only insertCard, which stores the card and moves to CardInserted
- **CardInsertedState:** accepts enterPin, counting attempts; three failures retain the card and reset
- **AuthenticatedState:** accepts withdraw, deposit, and balance inquiry; validates then moves to Dispensing for cash
- **DispensingState:** releases notes, records the transaction, ejects the card, and resets to Idle

### 10.3 Card and Account

- **Card responsibility:** immutable data read from the card: number, accountId, expiry
- **Account responsibility:** bank side record with balance and dailyUsed; mutated only by the bank service

### 10.4 BankService

- **Responsibility:** the single authority for authentication and money: verifyPin, getBalance, debit, credit
- **Attributes:** account store in the stub; a network client in production
- **Methods:** all validation of balance and daily limits happens here, atomically

### 10.5 CashDispenser and NoteHandler

- **CashDispenser responsibility:** answer canDispense(amount) and perform dispense(amount) through the chain
- **NoteHandler responsibility:** one denomination cassette: its note value, its count, and a link to the next handler
- **Methods:** plan(amount) computes the note split without committing; dispense(amount) commits it

---

## 11. Interface Design

**Three abstractions carry the volatility of this system:** the session stage, the bank behind the wire, and the note cassettes.

![](../images/atm/1783109469229-451693652.png)

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        BankService bank = new StubBankService();
        Card card = new Card("CARD-1", "ACC-1");
        System.out.println("PIN ok: " + bank.verifyPin(card, "1234"));
        bank.debit("ACC-1", 3500);
        bank.credit("ACC-1", 500);
        System.out.println("Balance: " + bank.getBalance("ACC-1"));

        ATM atm = new ATM();
        ATMState state = new PrintingState();
        state.insertCard(atm, card);
        state.enterPin(atm, "1234");
        state.withdraw(atm, 3500);
        state.checkBalance(atm);
        state.ejectCard(atm);
    }
}

interface ATMState {
    void insertCard(ATM atm, Card card);
    void enterPin(ATM atm, String pin);
    void withdraw(ATM atm, long amount);
    void checkBalance(ATM atm);
    void ejectCard(ATM atm);
}

interface BankService {
    boolean verifyPin(Card card, String pin);
    long getBalance(String accountId);
    void debit(String accountId, long amount);   // atomic, throws on failure
    void credit(String accountId, long amount);
}

class Card {
    private final String cardNumber;
    private final String accountId;
    Card(String cardNumber, String accountId) { this.cardNumber = cardNumber; this.accountId = accountId; }
    String getCardNumber() { return cardNumber; }
    String getAccountId() { return accountId; }
}

class ATM { }

class StubBankService implements BankService {
    private final Map<String, Long> balances = new HashMap<>();
    StubBankService() { balances.put("ACC-1", 10_000L); }

    public boolean verifyPin(Card card, String pin) { return "1234".equals(pin); }
    public long getBalance(String accountId) { return balances.get(accountId); }
    public synchronized void debit(String accountId, long amount) {
        long balance = balances.get(accountId);
        if (balance < amount) throw new IllegalStateException("insufficient balance");
        balances.put(accountId, balance - amount);
    }
    public synchronized void credit(String accountId, long amount) {
        balances.put(accountId, balances.get(accountId) + amount);
    }
}

class PrintingState implements ATMState {
    public void insertCard(ATM atm, Card card) { System.out.println("insertCard " + card.getCardNumber()); }
    public void enterPin(ATM atm, String pin) { System.out.println("enterPin ****"); }
    public void withdraw(ATM atm, long amount) { System.out.println("withdraw " + amount); }
    public void checkBalance(ATM atm) { System.out.println("checkBalance"); }
    public void ejectCard(ATM atm) { System.out.println("ejectCard"); }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>

class ATM;    // full definition shown in a later block
class Card;   // full definition shown in a later block

struct ATMState {
    virtual void insertCard(ATM& atm, const Card& card) = 0;
    virtual void enterPin(ATM& atm, const std::string& pin) = 0;
    virtual void withdraw(ATM& atm, long amount) = 0;
    virtual void checkBalance(ATM& atm) = 0;
    virtual void ejectCard(ATM& atm) = 0;
    virtual ~ATMState() = default;
};

struct BankService {
    virtual bool verifyPin(const Card& card, const std::string& pin) = 0;
    virtual long getBalance(const std::string& accountId) = 0;
    virtual void debit(const std::string& accountId, long amount) = 0;    // atomic, throws on failure
    virtual void credit(const std::string& accountId, long amount) = 0;
    virtual ~BankService() = default;
};

class Card {
public:
    Card(std::string cardNumber, std::string accountId)
        : cardNumber_(std::move(cardNumber)), accountId_(std::move(accountId)) {}
    const std::string& getCardNumber() const { return cardNumber_; }
    const std::string& getAccountId() const { return accountId_; }

private:
    std::string cardNumber_, accountId_;
};

class ATM {};

class StubBankService : public BankService {
public:
    StubBankService() { balances_["ACC-1"] = 10000; }

    bool verifyPin(const Card&, const std::string& pin) override { return pin == "1234"; }
    long getBalance(const std::string& accountId) override { return balances_.at(accountId); }
    void debit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        long balance = balances_.at(accountId);
        if (balance < amount) throw std::runtime_error("insufficient balance");
        balances_[accountId] = balance - amount;
    }
    void credit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        balances_[accountId] += amount;
    }

private:
    std::map<std::string, long> balances_;
    std::mutex mutex_;
};

class PrintingState : public ATMState {
public:
    void insertCard(ATM&, const Card& card) override { std::cout << "insertCard " << card.getCardNumber() << "\n"; }
    void enterPin(ATM&, const std::string&) override { std::cout << "enterPin ****\n"; }
    void withdraw(ATM&, long amount) override { std::cout << "withdraw " << amount << "\n"; }
    void checkBalance(ATM&) override { std::cout << "checkBalance\n"; }
    void ejectCard(ATM&) override { std::cout << "ejectCard\n"; }
};

int main() {
    StubBankService bank;
    Card card("CARD-1", "ACC-1");
    std::cout << "PIN ok: " << (bank.verifyPin(card, "1234") ? "true" : "false") << "\n";
    bank.debit("ACC-1", 3500);
    bank.credit("ACC-1", 500);
    std::cout << "Balance: " << bank.getBalance("ACC-1") << "\n";

    ATM atm;
    PrintingState state;
    state.insertCard(atm, card);
    state.enterPin(atm, "1234");
    state.withdraw(atm, 3500);
    state.checkBalance(atm);
    state.ejectCard(atm);
    return 0;
}

```

**python**

```python
import threading
from abc import ABC, abstractmethod
from typing import Dict


class ATMState(ABC):
    @abstractmethod
    def insert_card(self, atm: "ATM", card: "Card") -> None: ...
    @abstractmethod
    def enter_pin(self, atm: "ATM", pin: str) -> None: ...
    @abstractmethod
    def withdraw(self, atm: "ATM", amount: int) -> None: ...
    @abstractmethod
    def check_balance(self, atm: "ATM") -> None: ...
    @abstractmethod
    def eject_card(self, atm: "ATM") -> None: ...


class BankService(ABC):
    @abstractmethod
    def verify_pin(self, card: "Card", pin: str) -> bool: ...
    @abstractmethod
    def get_balance(self, account_id: str) -> int: ...
    @abstractmethod
    def debit(self, account_id: str, amount: int) -> None: ...   # atomic, raises on failure
    @abstractmethod
    def credit(self, account_id: str, amount: int) -> None: ...


class Card:
    def __init__(self, card_number: str, account_id: str):
        self._card_number = card_number
        self._account_id = account_id

    def get_card_number(self) -> str: return self._card_number
    def get_account_id(self) -> str: return self._account_id


class ATM:
    pass


class StubBankService(BankService):
    def __init__(self):
        self._balances: Dict[str, int] = {"ACC-1": 10_000}
        self._lock = threading.Lock()

    def verify_pin(self, card: Card, pin: str) -> bool:
        return pin == "1234"

    def get_balance(self, account_id: str) -> int:
        return self._balances[account_id]

    def debit(self, account_id: str, amount: int) -> None:
        with self._lock:
            balance = self._balances[account_id]
            if balance < amount:
                raise RuntimeError("insufficient balance")
            self._balances[account_id] = balance - amount

    def credit(self, account_id: str, amount: int) -> None:
        with self._lock:
            self._balances[account_id] += amount


class PrintingState(ATMState):
    def insert_card(self, atm, card): print(f"insertCard {card.get_card_number()}")
    def enter_pin(self, atm, pin): print("enterPin ****")
    def withdraw(self, atm, amount): print(f"withdraw {amount}")
    def check_balance(self, atm): print("checkBalance")
    def eject_card(self, atm): print("ejectCard")


def main() -> None:
    bank = StubBankService()
    card = Card("CARD-1", "ACC-1")
    print(f"PIN ok: {str(bank.verify_pin(card, '1234')).lower()}")
    bank.debit("ACC-1", 3500)
    bank.credit("ACC-1", 500)
    print(f"Balance: {bank.get_balance('ACC-1')}")

    atm = ATM()
    state = PrintingState()
    state.insert_card(atm, card)
    state.enter_pin(atm, "1234")
    state.withdraw(atm, 3500)
    state.check_balance(atm)
    state.eject_card(atm)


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
        BankService bank = new StubBankService();
        Card card = new Card("CARD-1", "ACC-1");
        Console.WriteLine("PIN ok: " + (bank.VerifyPin(card, "1234") ? "true" : "false"));
        bank.Debit("ACC-1", 3500);
        bank.Credit("ACC-1", 500);
        Console.WriteLine("Balance: " + bank.GetBalance("ACC-1"));

        ATM atm = new ATM();
        ATMState state = new PrintingState();
        state.InsertCard(atm, card);
        state.EnterPin(atm, "1234");
        state.Withdraw(atm, 3500);
        state.CheckBalance(atm);
        state.EjectCard(atm);
    }
}

interface ATMState
{
    void InsertCard(ATM atm, Card card);
    void EnterPin(ATM atm, string pin);
    void Withdraw(ATM atm, long amount);
    void CheckBalance(ATM atm);
    void EjectCard(ATM atm);
}

interface BankService
{
    bool VerifyPin(Card card, string pin);
    long GetBalance(string accountId);
    void Debit(string accountId, long amount);   // atomic, throws on failure
    void Credit(string accountId, long amount);
}

class Card
{
    private readonly string cardNumber;
    private readonly string accountId;

    public Card(string cardNumber, string accountId)
    {
        this.cardNumber = cardNumber;
        this.accountId = accountId;
    }

    public string CardNumber { get { return cardNumber; } }
    public string AccountId { get { return accountId; } }
}

class ATM
{
}

class StubBankService : BankService
{
    private readonly object sync = new object();
    private readonly Dictionary<string, long> balances = new Dictionary<string, long>();

    public StubBankService() { balances["ACC-1"] = 10000; }

    public bool VerifyPin(Card card, string pin) { return pin == "1234"; }

    public long GetBalance(string accountId)
    {
        lock (sync) { return balances[accountId]; }
    }

    public void Debit(string accountId, long amount)
    {
        lock (sync)
        {
            long balance = balances[accountId];
            if (balance < amount) throw new InvalidOperationException("insufficient balance");
            balances[accountId] = balance - amount;
        }
    }

    public void Credit(string accountId, long amount)
    {
        lock (sync) { balances[accountId] = balances[accountId] + amount; }
    }
}

class PrintingState : ATMState
{
    public void InsertCard(ATM atm, Card card) { Console.WriteLine("insertCard " + card.CardNumber); }
    public void EnterPin(ATM atm, string pin) { Console.WriteLine("enterPin ****"); }
    public void Withdraw(ATM atm, long amount) { Console.WriteLine("withdraw " + amount); }
    public void CheckBalance(ATM atm) { Console.WriteLine("checkBalance"); }
    public void EjectCard(ATM atm) { Console.WriteLine("ejectCard"); }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sync"
)

type ATMState interface {
	InsertCard(atm *ATM, card *Card) error
	EnterPin(atm *ATM, pin string) error
	Withdraw(atm *ATM, amount int64) error
	CheckBalance(atm *ATM) error
	EjectCard(atm *ATM) error
}

type BankService interface {
	VerifyPin(card *Card, pin string) bool
	GetBalance(accountID string) int64
	Debit(accountID string, amount int64) error // atomic, returns an error on failure
	Credit(accountID string, amount int64)
}

type Card struct {
	cardNumber string
	accountID  string
}

func NewCard(cardNumber, accountID string) *Card {
	return &Card{cardNumber: cardNumber, accountID: accountID}
}

func (c *Card) CardNumber() string { return c.cardNumber }
func (c *Card) AccountID() string  { return c.accountID }

type ATM struct{}

type StubBankService struct {
	mu       sync.Mutex
	balances map[string]int64
}

func NewStubBankService() *StubBankService {
	return &StubBankService{balances: map[string]int64{"ACC-1": 10000}}
}

func (b *StubBankService) VerifyPin(card *Card, pin string) bool { return pin == "1234" }

func (b *StubBankService) GetBalance(accountID string) int64 {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.balances[accountID]
}

func (b *StubBankService) Debit(accountID string, amount int64) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	balance := b.balances[accountID]
	if balance < amount {
		return errors.New("insufficient balance")
	}
	b.balances[accountID] = balance - amount
	return nil
}

func (b *StubBankService) Credit(accountID string, amount int64) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.balances[accountID] += amount
}

type PrintingState struct{}

func (s *PrintingState) InsertCard(atm *ATM, card *Card) error {
	fmt.Println("insertCard " + card.CardNumber())
	return nil
}

func (s *PrintingState) EnterPin(atm *ATM, pin string) error {
	fmt.Println("enterPin ****")
	return nil
}

func (s *PrintingState) Withdraw(atm *ATM, amount int64) error {
	fmt.Printf("withdraw %d\n", amount)
	return nil
}

func (s *PrintingState) CheckBalance(atm *ATM) error {
	fmt.Println("checkBalance")
	return nil
}

func (s *PrintingState) EjectCard(atm *ATM) error {
	fmt.Println("ejectCard")
	return nil
}

func main() {
	var bank BankService = NewStubBankService()
	card := NewCard("CARD-1", "ACC-1")
	fmt.Printf("PIN ok: %t\n", bank.VerifyPin(card, "1234"))
	if err := bank.Debit("ACC-1", 3500); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
	bank.Credit("ACC-1", 500)
	fmt.Printf("Balance: %d\n", bank.GetBalance("ACC-1"))

	atm := &ATM{}
	var state ATMState = &PrintingState{}
	state.InsertCard(atm, card)
	state.EnterPin(atm, "1234")
	state.Withdraw(atm, 3500)
	state.CheckBalance(atm)
	state.EjectCard(atm)
}

```

**Why ATMState is an interface:** the machine must hold any stage through one type, and every stage answers the same actions, even when the answer is a rejection.

**Why BankService is an interface:** the interview uses an in memory stub, production uses a network client, and tests use a mock. The ATM cannot tell the difference, which is exactly the point of depending on an abstraction.

---

## 12. Sequence Diagrams

**Three workflows define this machine:** a successful withdrawal, a failed authentication, and a withdrawal the machine itself cannot serve.

### 12.1 Happy path: successful withdrawal

![](../images/atm/1783109470788-697951381.png)

The state checks the notes **before** asking the bank to debit, so a successful debit is always followed by a successful dispense. That ordering is the heart of the money safety argument.

### 12.2 Failure path: wrong PIN

![](../images/atm/1783109472529-629802510.png)

Each failure is counted by the CardInserted state. **The third failure retains the card and resets to Idle**, which protects the account from guessing attacks.

### 12.3 Failure path: ATM out of cash

![](../images/atm/1783109474235-525133203.png)

Because the cash check runs first, **the bank is never called and no debit happens.** The customer keeps their money and their card, and the machine stays consistent.

---

## 13. Important Workflows

**The withdrawal flow is a corridor of gates:** amount validity, machine cash, then bank approval. A request only moves forward after passing each gate.

![](../images/atm/1783109475906-840912573.png)

### 13.1 Happy path, step by step

1. The customer inserts a card; the machine reads it and moves to CardInserted
2. The customer enters the PIN; the bank verifies it and the machine moves to Authenticated
3. The customer requests 3500; the amount is a valid multiple and within limits
4. The dispenser confirms it can cover 3500 with current notes and reserves them
5. The bank debits the account atomically, checking balance and daily limit
6. The dispenser releases one 2000 and three 500 notes
7. The transaction is recorded, the card is ejected, and the machine returns to Idle

### 13.2 Failure scenarios

- **Wrong PIN:** attempt counted, session continues until the third failure retains the card
- **Invalid amount:** rejected instantly, no state change, no bank call
- **Machine short of notes:** rejected before any debit, balance untouched
- **Bank declines:** reserved notes are released and the customer sees the reason
- **Dispense hardware jams after debit:** the transaction is flagged for automatic reversal, the one case needing recovery

---

## 14. Public APIs / Methods

**The customer surface is five methods, all delegated to the current state.** Operators get two more.

![](../images/atm/1783109477683-766826222.png)

**java**

```java
import java.util.Collections;
import java.util.Map;
import java.util.TreeMap;

public class Main {
    public static void main(String[] args) {
        ATM atm = new ATM(10_000);
        atm.refillNotes(2000, 10);
        atm.refillNotes(500, 20);
        atm.insertCard(new Card("CARD-1"));
        atm.enterPin("1234");
        atm.withdraw(3500);
        System.out.println("Balance: " + atm.checkBalance());
        atm.ejectCard();
        System.out.println("Cash: " + atm.auditCash());
    }
}

interface ATMOperations {
    // customer facing
    public void insertCard(Card card);      // start a session
    public void enterPin(String pin);       // authenticate, max 3 attempts
    public void withdraw(long amount);      // validate, debit, dispense
    public long checkBalance();             // read from the bank
    public void ejectCard();                // cancel or finish, always returns the card

    // operator facing
    public void refillNotes(int noteValue, int count);
    public Map<Integer, Integer> auditCash();
}

class Card {
    private final String cardNumber;
    Card(String cardNumber) { this.cardNumber = cardNumber; }
    String getCardNumber() { return cardNumber; }
}

class ATM implements ATMOperations {
    private final Map<Integer, Integer> cash = new TreeMap<>(Collections.reverseOrder());
    private long balance;
    private Card card;
    private boolean authenticated;

    ATM(long balance) { this.balance = balance; }

    public void insertCard(Card card) {
        this.card = card;
        System.out.println("Card inserted: " + card.getCardNumber());
    }
    public void enterPin(String pin) {
        authenticated = "1234".equals(pin);
        System.out.println(authenticated ? "PIN accepted" : "Wrong PIN");
    }
    public void withdraw(long amount) {
        if (!authenticated) throw new IllegalStateException("Enter your PIN first");
        balance -= amount;
        System.out.println("Withdrawn: " + amount);
    }
    public long checkBalance() { return balance; }
    public void ejectCard() {
        card = null;
        authenticated = false;
        System.out.println("Card returned");
    }
    public void refillNotes(int noteValue, int count) { cash.merge(noteValue, count, Integer::sum); }
    public Map<Integer, Integer> auditCash() { return cash; }
}

```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>

class Card {
public:
    explicit Card(std::string cardNumber) : cardNumber_(std::move(cardNumber)) {}
    const std::string& getCardNumber() const { return cardNumber_; }

private:
    std::string cardNumber_;
};

class ATM {
public:
    explicit ATM(long balance) : balance_(balance) {}

    // customer facing
    void insertCard(Card card);             // start a session
    void enterPin(const std::string& pin);  // authenticate, max 3 attempts
    void withdraw(long amount);             // validate, debit, dispense
    long checkBalance();                    // read from the bank
    void ejectCard();                       // cancel or finish, always returns the card

    // operator facing
    void refillNotes(int noteValue, int count);
    std::map<int, int> auditCash();

private:
    std::map<int, int> cash_;
    long balance_;
    std::string cardNumber_;
    bool authenticated_ = false;
};

void ATM::insertCard(Card card) {
    cardNumber_ = card.getCardNumber();
    std::cout << "Card inserted: " << cardNumber_ << "\n";
}
void ATM::enterPin(const std::string& pin) {
    authenticated_ = pin == "1234";
    std::cout << (authenticated_ ? "PIN accepted" : "Wrong PIN") << "\n";
}
void ATM::withdraw(long amount) {
    if (!authenticated_) throw std::runtime_error("Enter your PIN first");
    balance_ -= amount;
    std::cout << "Withdrawn: " << amount << "\n";
}
long ATM::checkBalance() { return balance_; }
void ATM::ejectCard() {
    cardNumber_.clear();
    authenticated_ = false;
    std::cout << "Card returned\n";
}
void ATM::refillNotes(int noteValue, int count) { cash_[noteValue] += count; }
std::map<int, int> ATM::auditCash() { return cash_; }

std::string formatNotes(const std::map<int, int>& notes) {
    std::string s = "{";
    for (auto it = notes.rbegin(); it != notes.rend(); ++it) {
        if (it != notes.rbegin()) s += ", ";
        s += std::to_string(it->first) + "=" + std::to_string(it->second);
    }
    return s + "}";
}

int main() {
    ATM atm(10000);
    atm.refillNotes(2000, 10);
    atm.refillNotes(500, 20);
    atm.insertCard(Card("CARD-1"));
    atm.enterPin("1234");
    atm.withdraw(3500);
    std::cout << "Balance: " << atm.checkBalance() << "\n";
    atm.ejectCard();
    std::cout << "Cash: " << formatNotes(atm.auditCash()) << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict


class Card:
    def __init__(self, card_number: str):
        self._card_number = card_number

    def get_card_number(self) -> str: return self._card_number


class ATMOperations:
    # customer facing
    def insert_card(self, card: Card) -> None: ...      # start a session
    def enter_pin(self, pin: str) -> None: ...           # authenticate, max 3 attempts
    def withdraw(self, amount: int) -> None: ...         # validate, debit, dispense
    def check_balance(self) -> int: ...                  # read from the bank
    def eject_card(self) -> None: ...                    # cancel or finish, always returns the card

    # operator facing
    def refill_notes(self, note_value: int, count: int) -> None: ...
    def audit_cash(self) -> Dict[int, int]: ...


class ATM(ATMOperations):
    def __init__(self, balance: int):
        self._cash: Dict[int, int] = {}
        self._balance = balance
        self._card = None
        self._authenticated = False

    def insert_card(self, card: Card) -> None:
        self._card = card
        print(f"Card inserted: {card.get_card_number()}")

    def enter_pin(self, pin: str) -> None:
        self._authenticated = pin == "1234"
        print("PIN accepted" if self._authenticated else "Wrong PIN")

    def withdraw(self, amount: int) -> None:
        if not self._authenticated:
            raise RuntimeError("Enter your PIN first")
        self._balance -= amount
        print(f"Withdrawn: {amount}")

    def check_balance(self) -> int:
        return self._balance

    def eject_card(self) -> None:
        self._card = None
        self._authenticated = False
        print("Card returned")

    def refill_notes(self, note_value: int, count: int) -> None:
        self._cash[note_value] = self._cash.get(note_value, 0) + count

    def audit_cash(self) -> Dict[int, int]:
        return dict(sorted(self._cash.items(), reverse=True))


def format_notes(notes: Dict[int, int]) -> str:
    return "{" + ", ".join(f"{k}={v}" for k, v in notes.items()) + "}"


def main() -> None:
    atm = ATM(10_000)
    atm.refill_notes(2000, 10)
    atm.refill_notes(500, 20)
    atm.insert_card(Card("CARD-1"))
    atm.enter_pin("1234")
    atm.withdraw(3500)
    print(f"Balance: {atm.check_balance()}")
    atm.eject_card()
    print(f"Cash: {format_notes(atm.audit_cash())}")


if __name__ == "__main__":
    main()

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
        ATM atm = new ATM(10000);
        atm.RefillNotes(2000, 10);
        atm.RefillNotes(500, 20);
        atm.InsertCard(new Card("CARD-1"));
        atm.EnterPin("1234");
        atm.Withdraw(3500);
        Console.WriteLine("Balance: " + atm.CheckBalance());
        atm.EjectCard();
        Dictionary<int, int> cash = atm.AuditCash();
        Console.WriteLine("Cash: {" + string.Join(", ", cash.OrderByDescending(n => n.Key).Select(n => n.Key + "=" + n.Value)) + "}");
    }
}

interface ATMOperations
{
    // customer facing
    void InsertCard(Card card);             // start a session
    void EnterPin(string pin);              // authenticate, max 3 attempts
    void Withdraw(long amount);             // validate, debit, dispense
    long CheckBalance();                    // read from the bank
    void EjectCard();                       // cancel or finish, always returns the card

    // operator facing
    void RefillNotes(int noteValue, int count);
    Dictionary<int, int> AuditCash();
}

class Card
{
    private readonly string cardNumber;
    public Card(string cardNumber) { this.cardNumber = cardNumber; }
    public string CardNumber { get { return cardNumber; } }
}

class ATM : ATMOperations
{
    private readonly Dictionary<int, int> cash = new Dictionary<int, int>();
    private long balance;
    private Card card;
    private bool authenticated;

    public ATM(long balance) { this.balance = balance; }

    public void InsertCard(Card card)
    {
        this.card = card;
        Console.WriteLine("Card inserted: " + card.CardNumber);
    }

    public void EnterPin(string pin)
    {
        authenticated = pin == "1234";
        Console.WriteLine(authenticated ? "PIN accepted" : "Wrong PIN");
    }

    public void Withdraw(long amount)
    {
        if (!authenticated) throw new InvalidOperationException("Enter your PIN first");
        balance -= amount;
        Console.WriteLine("Withdrawn: " + amount);
    }

    public long CheckBalance() { return balance; }

    public void EjectCard()
    {
        card = null;
        authenticated = false;
        Console.WriteLine("Card returned");
    }

    public void RefillNotes(int noteValue, int count)
    {
        int current;
        cash.TryGetValue(noteValue, out current);
        cash[noteValue] = current + count;
    }

    public Dictionary<int, int> AuditCash() { return new Dictionary<int, int>(cash); }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sort"
	"strings"
)

type Card struct {
	cardNumber string
}

func NewCard(cardNumber string) *Card { return &Card{cardNumber: cardNumber} }

func (c *Card) CardNumber() string { return c.cardNumber }

type ATMOperations interface {
	// customer facing
	InsertCard(card *Card) error  // start a session
	EnterPin(pin string) error    // authenticate, max 3 attempts
	Withdraw(amount int64) error  // validate, debit, dispense
	CheckBalance() (int64, error) // read from the bank
	EjectCard() error             // cancel or finish, always returns the card

	// operator facing
	RefillNotes(noteValue, count int)
	AuditCash() map[int]int
}

type ATM struct {
	cash          map[int]int
	balance       int64
	card          *Card
	authenticated bool
}

func NewATM(balance int64) *ATM {
	return &ATM{cash: map[int]int{}, balance: balance}
}

func (a *ATM) InsertCard(card *Card) error {
	a.card = card
	fmt.Println("Card inserted: " + card.CardNumber())
	return nil
}

func (a *ATM) EnterPin(pin string) error {
	a.authenticated = pin == "1234"
	if a.authenticated {
		fmt.Println("PIN accepted")
	} else {
		fmt.Println("Wrong PIN")
	}
	return nil
}

func (a *ATM) Withdraw(amount int64) error {
	if !a.authenticated {
		return errors.New("Enter your PIN first")
	}
	a.balance -= amount
	fmt.Printf("Withdrawn: %d\n", amount)
	return nil
}

func (a *ATM) CheckBalance() (int64, error) { return a.balance, nil }

func (a *ATM) EjectCard() error {
	a.card = nil
	a.authenticated = false
	fmt.Println("Card returned")
	return nil
}

func (a *ATM) RefillNotes(noteValue, count int) { a.cash[noteValue] += count }

func (a *ATM) AuditCash() map[int]int {
	out := make(map[int]int, len(a.cash))
	for k, v := range a.cash {
		out[k] = v
	}
	return out
}

func formatNotes(notes map[int]int) string {
	keys := make([]int, 0, len(notes))
	for k := range notes {
		keys = append(keys, k)
	}
	sort.Sort(sort.Reverse(sort.IntSlice(keys)))
	parts := make([]string, len(keys))
	for i, k := range keys {
		parts[i] = fmt.Sprintf("%d=%d", k, notes[k])
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func attempt(err error) {
	if err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

func main() {
	var atm ATMOperations = NewATM(10000)
	atm.RefillNotes(2000, 10)
	atm.RefillNotes(500, 20)
	attempt(atm.InsertCard(NewCard("CARD-1")))
	attempt(atm.EnterPin("1234"))
	attempt(atm.Withdraw(3500))
	balance, err := atm.CheckBalance()
	attempt(err)
	fmt.Printf("Balance: %d\n", balance)
	attempt(atm.EjectCard())
	fmt.Println("Cash: " + formatNotes(atm.AuditCash()))
}

```

- **insertCard:** legal only in Idle; every other state rejects a second card
- **enterPin:** legal only in CardInserted; counts attempts internally
- **withdraw and checkBalance:** legal only in Authenticated
- **ejectCard:** legal in every state except Idle, so the customer is never trapped

---

## 15. Exception Handling

**Every failure gets a specific exception, and every exception leaves the machine consistent.** Money is refunded or never taken, and the card is always accounted for.

![](../images/atm/1783109479222-667713967.png)

### 15.1 Invalid inputs

- **InvalidAmountException:** not a multiple of 100, zero, or negative
- **InvalidPinFormatException:** malformed PIN rejected before reaching the bank

### 15.2 Resource unavailable

- **InsufficientCashException:** the chain cannot cover the amount; raised before any debit
- **BankUnavailableException:** the network is down; the session ends safely with the card returned

### 15.3 Business rule violations

- **InvalidPinException:** wrong PIN with the remaining attempt count
- **CardBlockedException and CardExpiredException:** rejected at insertion
- **InsufficientBalanceException and DailyLimitExceededException:** raised by the bank during the atomic debit

### 15.4 System failures

- **DispenseFailureException:** hardware jam after a debit triggers an automatic reversal request
- **Every handler guarantees:** no path leaves a debit without cash or cash without a debit unflagged

---

## 16. Concurrency Considerations

**The dangerous race is not at the keypad, it is at the account.** The same balance is reachable from this ATM, other ATMs, and online banking at the same moment.

![](../images/atm/1783109480751-896403259.png)

### 16.1 Race conditions

- **Account race:** two withdrawals read balance 5000 and both try to take 4000
- **Cassette race:** in a multi dispenser design, two requests counting the same notes
- **Session race:** a timeout firing while a withdrawal is mid flight

### 16.2 Synchronization requirements

The debit must be a **single atomic conditional operation at the bank**: subtract if and only if balance and daily limit allow. The ATM never does read, decide, write on a balance.

### 16.3 Thread safety mechanisms

**java**

```java
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        InMemoryBankService bank = new InMemoryBankService();
        bank.addAccount(new Account("ACC-1", 5_000));

        AtomicInteger approved = new AtomicInteger();
        AtomicInteger rejected = new AtomicInteger();
        Runnable withdraw4000 = () -> {
            try {
                bank.debit("ACC-1", 4_000);
                approved.incrementAndGet();
            } catch (InsufficientBalanceException e) {
                rejected.incrementAndGet();
            }
        };
        Thread first = new Thread(withdraw4000);
        Thread second = new Thread(withdraw4000);
        first.start();
        second.start();
        first.join();
        second.join();
        System.out.println("Approved: " + approved.get() + ", rejected: " + rejected.get());
        System.out.println("Balance: " + bank.getBalance("ACC-1"));

        bank.addAccount(new Account("ACC-2", 50_000));
        bank.debit("ACC-2", 20_000);
        try {
            bank.debit("ACC-2", 10_000);
        } catch (DailyLimitExceededException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
        System.out.println("Balance: " + bank.getBalance("ACC-2"));
    }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException() { super("insufficient balance"); }
}

class DailyLimitExceededException extends RuntimeException {
    DailyLimitExceededException() { super("daily limit exceeded"); }
}

class Account {
    private final String accountId;
    private long balance;
    private long dailyUsed;
    Account(String accountId, long balance) { this.accountId = accountId; this.balance = balance; }
    String getAccountId() { return accountId; }
    long getBalance() { return balance; }
    long getDailyUsed() { return dailyUsed; }
    void setBalance(long b) { balance = b; }
    void setDailyUsed(long d) { dailyUsed = d; }
}

class InMemoryBankService {
    private static final long DAILY_LIMIT = 25_000;
    private final Map<String, Account> accounts = new ConcurrentHashMap<>();

    public void addAccount(Account acc) { accounts.put(acc.getAccountId(), acc); }
    public synchronized long getBalance(String accountId) { return accounts.get(accountId).getBalance(); }

    // bank side: the only place balance changes, guarded per account
    public synchronized void debit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        if (acc.getBalance() < amount) throw new InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw new DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);   // check and change inside one lock
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
}

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>
#include <thread>

class InsufficientBalanceException : public std::runtime_error {
public: InsufficientBalanceException() : std::runtime_error("insufficient balance") {}
};
class DailyLimitExceededException : public std::runtime_error {
public: DailyLimitExceededException() : std::runtime_error("daily limit exceeded") {}
};

class Account {
public:
    Account(std::string accountId, long balance) : accountId_(std::move(accountId)), balance_(balance) {}
    const std::string& getAccountId() const { return accountId_; }
    long getBalance() const { return balance_; }
    long getDailyUsed() const { return dailyUsed_; }
    void setBalance(long b) { balance_ = b; }
    void setDailyUsed(long d) { dailyUsed_ = d; }

private:
    std::string accountId_;
    long balance_;
    long dailyUsed_ = 0;
};

class InMemoryBankService {
public:
    static constexpr long DAILY_LIMIT = 25000;

    void addAccount(Account acc) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::string id = acc.getAccountId();
        accounts_.emplace(id, std::move(acc));
    }
    long getBalance(const std::string& accountId) {
        std::lock_guard<std::mutex> lock(mutex_);
        return accounts_.at(accountId).getBalance();
    }

    // bank side: the only place balance changes, guarded per account
    void debit(const std::string& accountId, long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        if (acc.getBalance() < amount) throw InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // check and change inside one lock
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }

private:
    std::map<std::string, Account> accounts_;
    std::mutex mutex_;
};

int main() {
    InMemoryBankService bank;
    bank.addAccount(Account("ACC-1", 5000));

    std::atomic<int> approved{0};
    std::atomic<int> rejected{0};
    auto withdraw4000 = [&] {
        try {
            bank.debit("ACC-1", 4000);
            approved++;
        } catch (const InsufficientBalanceException&) {
            rejected++;
        }
    };
    std::thread first(withdraw4000);
    std::thread second(withdraw4000);
    first.join();
    second.join();
    std::cout << "Approved: " << approved << ", rejected: " << rejected << "\n";
    std::cout << "Balance: " << bank.getBalance("ACC-1") << "\n";

    bank.addAccount(Account("ACC-2", 50000));
    bank.debit("ACC-2", 20000);
    try {
        bank.debit("ACC-2", 10000);
    } catch (const DailyLimitExceededException& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
    std::cout << "Balance: " << bank.getBalance("ACC-2") << "\n";
    return 0;
}

```

**python**

```python
import threading
from typing import Dict


class InsufficientBalanceException(Exception):
    def __init__(self): super().__init__("insufficient balance")


class DailyLimitExceededException(Exception):
    def __init__(self): super().__init__("daily limit exceeded")


class Account:
    def __init__(self, account_id: str, balance: int):
        self._account_id = account_id
        self._balance = balance
        self._daily_used = 0

    def get_account_id(self) -> str: return self._account_id
    def get_balance(self) -> int: return self._balance
    def get_daily_used(self) -> int: return self._daily_used
    def set_balance(self, b: int) -> None: self._balance = b
    def set_daily_used(self, d: int) -> None: self._daily_used = d


class InMemoryBankService:
    DAILY_LIMIT = 25_000

    def __init__(self):
        self._accounts: Dict[str, Account] = {}
        self._lock = threading.Lock()

    def add_account(self, acc: Account) -> None:
        self._accounts[acc.get_account_id()] = acc

    def get_balance(self, account_id: str) -> int:
        with self._lock:
            return self._accounts[account_id].get_balance()

    # bank side: the only place balance changes, guarded per account
    def debit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            if acc.get_balance() < amount:
                raise InsufficientBalanceException()
            if acc.get_daily_used() + amount > self.DAILY_LIMIT:
                raise DailyLimitExceededException()
            acc.set_balance(acc.get_balance() - amount)          # check and change inside one lock
            acc.set_daily_used(acc.get_daily_used() + amount)


def main() -> None:
    bank = InMemoryBankService()
    bank.add_account(Account("ACC-1", 5_000))

    counts = {"approved": 0, "rejected": 0}
    counts_lock = threading.Lock()

    def withdraw_4000() -> None:
        try:
            bank.debit("ACC-1", 4_000)
            key = "approved"
        except InsufficientBalanceException:
            key = "rejected"
        with counts_lock:
            counts[key] += 1

    first = threading.Thread(target=withdraw_4000)
    second = threading.Thread(target=withdraw_4000)
    first.start()
    second.start()
    first.join()
    second.join()
    print(f"Approved: {counts['approved']}, rejected: {counts['rejected']}")
    print(f"Balance: {bank.get_balance('ACC-1')}")

    bank.add_account(Account("ACC-2", 50_000))
    bank.debit("ACC-2", 20_000)
    try:
        bank.debit("ACC-2", 10_000)
    except DailyLimitExceededException as e:
        print(f"Rejected: {e}")
    print(f"Balance: {bank.get_balance('ACC-2')}")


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
        InMemoryBankService bank = new InMemoryBankService();
        bank.AddAccount(new Account("ACC-1", 5000));

        int approved = 0;
        int rejected = 0;
        ThreadStart withdraw4000 = () =>
        {
            try
            {
                bank.Debit("ACC-1", 4000);
                Interlocked.Increment(ref approved);
            }
            catch (InsufficientBalanceException)
            {
                Interlocked.Increment(ref rejected);
            }
        };
        Thread first = new Thread(withdraw4000);
        Thread second = new Thread(withdraw4000);
        first.Start();
        second.Start();
        first.Join();
        second.Join();
        Console.WriteLine("Approved: " + approved + ", rejected: " + rejected);
        Console.WriteLine("Balance: " + bank.GetBalance("ACC-1"));

        bank.AddAccount(new Account("ACC-2", 50000));
        bank.Debit("ACC-2", 20000);
        try
        {
            bank.Debit("ACC-2", 10000);
        }
        catch (DailyLimitExceededException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
        Console.WriteLine("Balance: " + bank.GetBalance("ACC-2"));
    }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException() : base("insufficient balance") { }
}

class DailyLimitExceededException : Exception
{
    public DailyLimitExceededException() : base("daily limit exceeded") { }
}

class Account
{
    private readonly string accountId;

    public Account(string accountId, long balance)
    {
        this.accountId = accountId;
        Balance = balance;
    }

    public string AccountId { get { return accountId; } }
    public long Balance { get; set; }
    public long DailyUsed { get; set; }
}

class InMemoryBankService
{
    private const long DailyLimit = 25000;
    private readonly object sync = new object();
    private readonly Dictionary<string, Account> accounts = new Dictionary<string, Account>();

    public void AddAccount(Account acc)
    {
        lock (sync) { accounts[acc.AccountId] = acc; }
    }

    public long GetBalance(string accountId)
    {
        lock (sync) { return accounts[accountId].Balance; }
    }

    // bank side: the only place balance changes, guarded per account
    public void Debit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            if (acc.Balance < amount) throw new InsufficientBalanceException();
            if (acc.DailyUsed + amount > DailyLimit) throw new DailyLimitExceededException();
            acc.Balance = acc.Balance - amount;   // check and change inside one lock
            acc.DailyUsed = acc.DailyUsed + amount;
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
	"sync"
)

var (
	ErrInsufficientBalance = errors.New("insufficient balance")
	ErrDailyLimitExceeded  = errors.New("daily limit exceeded")
)

type Account struct {
	accountID string
	balance   int64
	dailyUsed int64
}

func NewAccount(accountID string, balance int64) *Account {
	return &Account{accountID: accountID, balance: balance}
}

func (a *Account) AccountID() string    { return a.accountID }
func (a *Account) Balance() int64       { return a.balance }
func (a *Account) DailyUsed() int64     { return a.dailyUsed }
func (a *Account) setBalance(b int64)   { a.balance = b }
func (a *Account) setDailyUsed(d int64) { a.dailyUsed = d }

const DailyLimit int64 = 25000

type InMemoryBankService struct {
	mu       sync.Mutex
	accounts map[string]*Account
}

func NewInMemoryBankService() *InMemoryBankService {
	return &InMemoryBankService{accounts: map[string]*Account{}}
}

func (b *InMemoryBankService) AddAccount(acc *Account) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.accounts[acc.AccountID()] = acc
}

func (b *InMemoryBankService) GetBalance(accountID string) int64 {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.accounts[accountID].Balance()
}

// bank side: the only place balance changes, guarded per account
func (b *InMemoryBankService) Debit(accountID string, amount int64) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	if acc.Balance() < amount {
		return ErrInsufficientBalance
	}
	if acc.DailyUsed()+amount > DailyLimit {
		return ErrDailyLimitExceeded
	}
	acc.setBalance(acc.Balance() - amount) // check and change inside one lock
	acc.setDailyUsed(acc.DailyUsed() + amount)
	return nil
}

func main() {
	bank := NewInMemoryBankService()
	bank.AddAccount(NewAccount("ACC-1", 5000))

	var mu sync.Mutex
	approved, rejected := 0, 0
	var wg sync.WaitGroup
	withdraw4000 := func() {
		defer wg.Done()
		err := bank.Debit("ACC-1", 4000)
		mu.Lock()
		defer mu.Unlock()
		if err == ErrInsufficientBalance {
			rejected++
		} else if err == nil {
			approved++
		}
	}
	wg.Add(2)
	go withdraw4000()
	go withdraw4000()
	wg.Wait()
	fmt.Printf("Approved: %d, rejected: %d\n", approved, rejected)
	fmt.Printf("Balance: %d\n", bank.GetBalance("ACC-1"))

	bank.AddAccount(NewAccount("ACC-2", 50000))
	if err := bank.Debit("ACC-2", 20000); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
	if err := bank.Debit("ACC-2", 10000); err == ErrDailyLimitExceeded {
		fmt.Println("Rejected: " + err.Error())
	}
	fmt.Printf("Balance: %d\n", bank.GetBalance("ACC-2"))
}

```

In a real bank this is a conditional update inside a database transaction, but the invariant is identical: **the check and the change are one indivisible step per account.** Note counts on the machine use the same rule inside the dispenser.

---

## 17. Extensibility Discussion

**Every likely change lands as a new class, not an edit.** That is the payoff for the two pattern backbone.

![](../images/atm/1783109482346-569891914.png)

- **New denomination:** one new NoteHandler linked into the chain
- **New transaction type,** like mini statements or PIN change: a new operation on the Authenticated state, or a Transaction hierarchy if they multiply
- **Cardless withdrawal:** a new authentication path producing the same Authenticated state
- **Receipt printer and notifications:** observers on transaction events
- **Multi account cards:** an account selection stage, which is one new state

**Future enhancements:** contactless cards, biometric authentication, and cheque scanning all attach at the authentication boundary or as new states, leaving the money path untouched.

---

## 18. SOLID Principles Applied

**The structure earns SOLID rather than declaring it.** Here is the mapping, principle by principle.

![](../images/atm/1783109483899-916561200.png)

- **Single Responsibility:** states run the session, the dispenser moves cash, the bank owns balances, the ATM only coordinates
- **Open Closed:** new notes, new transactions, and new auth methods are new classes; the withdrawal corridor never changes
- **Liskov Substitution:** any ATMState drops in wherever State is expected; the machine cannot tell stages apart
- **Interface Segregation:** ATMState and BankService stay small; the keypad sees only five methods
- **Dependency Inversion:** the ATM depends on BankService and ATMState abstractions, with the stub, client, or mock injected

---

## 19. Edge Cases

**ATM interviews are won on the ugly cases.** Each of these has a defined answer in this design.

![](../images/atm/1783109485546-191180980.png)

- **Amount not payable with current notes:** canDispense fails even though the amount is valid, and no debit happens
- **Power failure mid dispense:** the journal records debit and dispense separately; recovery reverses unmatched debits
- **Card left behind:** a timeout retracts the card and ends the session
- **Daily limit reached:** the bank rejects the debit atomically with a specific error
- **Expired or blocked card:** rejected at insertion, before a PIN is ever requested
- **Cancel mid transaction:** ejectCard works in every non idle state and releases any reserved notes
- **Deposit envelope without amount confirmation:** credited only after operator verification, noted as policy

---

## 20. Complexity Analysis

**Every customer operation is constant time.** Nothing scales with the number of accounts or past transactions on the machine side.

### 20.1 Time complexity

- **insertCard, enterPin, checkBalance:** O(1) plus one bank round trip
- **withdraw:** O(k) over k denominations for the note plan, k is 3, effectively O(1), plus one bank call
- **refillNotes and auditCash:** O(k) map updates and reads

### 20.2 Space complexity

- **O(k)** for the note cassettes over k denominations
- **O(1)** per session: one card, one state, one pending amount
- **O(T)** only in the persistent journal of T transactions, which lives in the database

---

## 21. Database Design

**The persistent truth of an ATM is its transaction journal.** Cards and accounts live with the bank; the machine persists its cash state and every attempted operation.

![](../images/atm/1783109487322-629615841.png)

- **CARD:** card records with status, owned by the bank
- **ACCOUNT:** balances and daily usage, the single source of truth
- **ATM_TXN:** one row per attempted operation with type, amount, and status, the audit trail
- **ATM_CASH:** live note counts per denomination for this machine

### 21.1 Indexes

- **ATM_TXN(account_id, created_at):** statement queries and daily limit checks
- **ATM_TXN(status):** the reversal job scans pending and failed rows
- **CARD(account_id):** card lookups during support flows

The exit rule from the workflows applies here: **debit, journal row, and cash count change commit together**, so recovery after a crash can always tell what physically happened.

---

## 22. Improvements & Follow-Up Questions

**Strong candidates finish by opening doors, not closing them.** These are the natural follow ups.

### 22.1 Possible optimizations

- **Note planning:** prefer emptying overfull cassettes to balance stock, a pluggable chain ordering
- **Offline PIN verification:** chip based local verification when the bank link is briefly down, with tight limits
- **Predictive refill:** use the journal to forecast when cash runs out

### 22.2 Interview follow up discussions

- **Reversal flow:** how a debit without a dispense is detected and refunded automatically
- **State versus flags:** why four state classes beat three booleans, argued with the wrong PIN flow
- **Chain versus a greedy loop:** the loop is fine for fixed notes; the chain wins when cassettes own counts and policies

### 22.3 Distributed considerations

- **Idempotency:** every debit carries a transaction id, so a retried request never double debits
- **Fleet management:** thousands of ATMs report cash and faults to a central service; each machine remains autonomous
- **Reconciliation:** the bank matches journal rows to ledger entries nightly and flags mismatches

---

## 23. Complete Code Implementation

**The full Java implementation in dependency order:** data classes, the bank, the dispenser chain, the states, and the ATM facade with a runnable demo.

### 23.1 Card, Account, and the BankService

**java**

```java
import java.time.LocalDate;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public class Main {
    public static void main(String[] args) {
        InMemoryBankService bank = new InMemoryBankService();
        bank.addAccount(new Account("ACC-1", 30_000), "CARD-1", "1234");
        Card card = new Card("CARD-1", "ACC-1", LocalDate.now().plusYears(2));

        System.out.println("Expired: " + card.isExpired());
        System.out.println("PIN 1111 valid: " + bank.verifyPin(card, "1111"));
        System.out.println("PIN 1234 valid: " + bank.verifyPin(card, "1234"));

        bank.debit(card.getAccountId(), 20_000);
        System.out.println("After debit: " + bank.getBalance(card.getAccountId()));
        attempt(() -> bank.debit(card.getAccountId(), 6_000));
        bank.credit(card.getAccountId(), 500);
        System.out.println("After credit: " + bank.getBalance(card.getAccountId()));
        attempt(() -> bank.debit(card.getAccountId(), 15_000));
    }

    static void attempt(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

final class Card {
    private final String cardNumber;
    private final String accountId;
    private final LocalDate expiry;

    public Card(String cardNumber, String accountId, LocalDate expiry) {
        this.cardNumber = cardNumber; this.accountId = accountId; this.expiry = expiry;
    }
    public String getCardNumber() { return cardNumber; }
    public String getAccountId() { return accountId; }
    public boolean isExpired() { return expiry.isBefore(LocalDate.now()); }
}

class Account {
    private final String accountId;
    private long balance;        // whole rupees
    private long dailyUsed;
    public Account(String accountId, long balance) {
        this.accountId = accountId; this.balance = balance;
    }
    public String getAccountId() { return accountId; }
    public long getBalance() { return balance; }
    public long getDailyUsed() { return dailyUsed; }
    void setBalance(long b) { balance = b; }
    void setDailyUsed(long d) { dailyUsed = d; }
}

class InMemoryBankService implements BankService {
    private static final long DAILY_LIMIT = 25_000;
    private final Map<String, Account> accounts = new ConcurrentHashMap<>();
    private final Map<String, String> pins = new ConcurrentHashMap<>();

    public void addAccount(Account acc, String cardNumber, String pin) {
        accounts.put(acc.getAccountId(), acc);
        pins.put(cardNumber, pin);
    }
    public boolean verifyPin(Card card, String pin) {
        return pin.equals(pins.get(card.getCardNumber()));
    }
    public long getBalance(String accountId) { return accounts.get(accountId).getBalance(); }

    public synchronized void debit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        if (acc.getBalance() < amount) throw new InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw new DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // atomic check and change
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
    public synchronized void credit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        acc.setBalance(acc.getBalance() + amount);
    }
}

interface BankService {
    boolean verifyPin(Card card, String pin);
    long getBalance(String accountId);
    void debit(String accountId, long amount);   // atomic, throws on failure
    void credit(String accountId, long amount);
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException() { super("insufficient balance"); }
}

class DailyLimitExceededException extends RuntimeException {
    DailyLimitExceededException() { super("daily limit exceeded"); }
}

```

**cpp**

```cpp
#include <chrono>
#include <functional>
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>

class Card;

class InsufficientBalanceException : public std::runtime_error {
public: InsufficientBalanceException() : std::runtime_error("insufficient balance") {}
};
class DailyLimitExceededException : public std::runtime_error {
public: DailyLimitExceededException() : std::runtime_error("daily limit exceeded") {}
};

struct BankService {
    virtual bool verifyPin(const Card& card, const std::string& pin) = 0;
    virtual long getBalance(const std::string& accountId) = 0;
    virtual void debit(const std::string& accountId, long amount) = 0;    // atomic, throws on failure
    virtual void credit(const std::string& accountId, long amount) = 0;
    virtual ~BankService() = default;
};

class Card {
public:
    Card(std::string cardNumber, std::string accountId, std::chrono::system_clock::time_point expiry)
        : cardNumber_(std::move(cardNumber)), accountId_(std::move(accountId)), expiry_(expiry) {}
    const std::string& getCardNumber() const { return cardNumber_; }
    const std::string& getAccountId() const { return accountId_; }
    bool isExpired() const { return expiry_ < std::chrono::system_clock::now(); }

private:
    std::string cardNumber_, accountId_;
    std::chrono::system_clock::time_point expiry_;
};

class Account {
public:
    Account(std::string accountId, long balance) : accountId_(std::move(accountId)), balance_(balance) {}
    const std::string& getAccountId() const { return accountId_; }
    long getBalance() const { return balance_; }
    long getDailyUsed() const { return dailyUsed_; }
    void setBalance(long b) { balance_ = b; }
    void setDailyUsed(long d) { dailyUsed_ = d; }

private:
    std::string accountId_;
    long balance_;
    long dailyUsed_ = 0;
};

class InMemoryBankService : public BankService {
public:
    static constexpr long DAILY_LIMIT = 25000;

    void addAccount(Account acc, const std::string& cardNumber, const std::string& pin) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::string id = acc.getAccountId();
        accounts_.emplace(id, std::move(acc));
        pins_[cardNumber] = pin;
    }
    bool verifyPin(const Card& card, const std::string& pin) override {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = pins_.find(card.getCardNumber());
        return it != pins_.end() && it->second == pin;
    }
    long getBalance(const std::string& accountId) override {
        std::lock_guard<std::mutex> lock(mutex_);
        return accounts_.at(accountId).getBalance();
    }

    void debit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        if (acc.getBalance() < amount) throw InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // atomic check and change
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
    void credit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        acc.setBalance(acc.getBalance() + amount);
    }

private:
    std::map<std::string, Account> accounts_;
    std::map<std::string, std::string> pins_;
    std::mutex mutex_;
};

void attempt(const std::function<void()>& action) {
    try {
        action();
    } catch (const std::exception& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
}

int main() {
    InMemoryBankService bank;
    bank.addAccount(Account("ACC-1", 30000), "CARD-1", "1234");
    Card card("CARD-1", "ACC-1", std::chrono::system_clock::now() + std::chrono::hours(24 * 730));

    std::cout << std::boolalpha;
    std::cout << "Expired: " << card.isExpired() << "\n";
    std::cout << "PIN 1111 valid: " << bank.verifyPin(card, "1111") << "\n";
    std::cout << "PIN 1234 valid: " << bank.verifyPin(card, "1234") << "\n";

    bank.debit(card.getAccountId(), 20000);
    std::cout << "After debit: " << bank.getBalance(card.getAccountId()) << "\n";
    attempt([&] { bank.debit(card.getAccountId(), 6000); });
    bank.credit(card.getAccountId(), 500);
    std::cout << "After credit: " << bank.getBalance(card.getAccountId()) << "\n";
    attempt([&] { bank.debit(card.getAccountId(), 15000); });
    return 0;
}

```

**python**

```python
import threading
from abc import ABC, abstractmethod
from datetime import date, timedelta
from typing import Dict


class BankService(ABC):
    @abstractmethod
    def verify_pin(self, card: "Card", pin: str) -> bool: ...
    @abstractmethod
    def get_balance(self, account_id: str) -> int: ...
    @abstractmethod
    def debit(self, account_id: str, amount: int) -> None: ...   # atomic, raises on failure
    @abstractmethod
    def credit(self, account_id: str, amount: int) -> None: ...


class InsufficientBalanceException(Exception):
    def __init__(self): super().__init__("insufficient balance")


class DailyLimitExceededException(Exception):
    def __init__(self): super().__init__("daily limit exceeded")


class Card:
    def __init__(self, card_number: str, account_id: str, expiry: date):
        self._card_number = card_number
        self._account_id = account_id
        self._expiry = expiry

    def get_card_number(self) -> str: return self._card_number
    def get_account_id(self) -> str: return self._account_id
    def is_expired(self) -> bool: return self._expiry < date.today()


class Account:
    def __init__(self, account_id: str, balance: int):
        self._account_id = account_id
        self._balance = balance          # whole rupees
        self._daily_used = 0

    def get_account_id(self) -> str: return self._account_id
    def get_balance(self) -> int: return self._balance
    def get_daily_used(self) -> int: return self._daily_used
    def set_balance(self, b: int) -> None: self._balance = b
    def set_daily_used(self, d: int) -> None: self._daily_used = d


class InMemoryBankService(BankService):
    DAILY_LIMIT = 25_000

    def __init__(self):
        self._accounts: Dict[str, Account] = {}
        self._pins: Dict[str, str] = {}
        self._lock = threading.Lock()

    def add_account(self, acc: Account, card_number: str, pin: str) -> None:
        self._accounts[acc.get_account_id()] = acc
        self._pins[card_number] = pin

    def verify_pin(self, card: Card, pin: str) -> bool:
        return pin == self._pins.get(card.get_card_number())

    def get_balance(self, account_id: str) -> int:
        return self._accounts[account_id].get_balance()

    def debit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            if acc.get_balance() < amount:
                raise InsufficientBalanceException()
            if acc.get_daily_used() + amount > InMemoryBankService.DAILY_LIMIT:
                raise DailyLimitExceededException()
            acc.set_balance(acc.get_balance() - amount)      # atomic check and change
            acc.set_daily_used(acc.get_daily_used() + amount)

    def credit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            acc.set_balance(acc.get_balance() + amount)


def attempt(action) -> None:
    try:
        action()
    except Exception as e:
        print(f"Rejected: {e}")


def main() -> None:
    bank = InMemoryBankService()
    bank.add_account(Account("ACC-1", 30_000), "CARD-1", "1234")
    card = Card("CARD-1", "ACC-1", date.today() + timedelta(days=730))

    print(f"Expired: {str(card.is_expired()).lower()}")
    print(f"PIN 1111 valid: {str(bank.verify_pin(card, '1111')).lower()}")
    print(f"PIN 1234 valid: {str(bank.verify_pin(card, '1234')).lower()}")

    bank.debit(card.get_account_id(), 20_000)
    print(f"After debit: {bank.get_balance(card.get_account_id())}")
    attempt(lambda: bank.debit(card.get_account_id(), 6_000))
    bank.credit(card.get_account_id(), 500)
    print(f"After credit: {bank.get_balance(card.get_account_id())}")
    attempt(lambda: bank.debit(card.get_account_id(), 15_000))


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
        InMemoryBankService bank = new InMemoryBankService();
        bank.AddAccount(new Account("ACC-1", 30000), "CARD-1", "1234");
        Card card = new Card("CARD-1", "ACC-1", DateTime.Today.AddYears(2));

        Console.WriteLine("Expired: " + Lower(card.IsExpired()));
        Console.WriteLine("PIN 1111 valid: " + Lower(bank.VerifyPin(card, "1111")));
        Console.WriteLine("PIN 1234 valid: " + Lower(bank.VerifyPin(card, "1234")));

        bank.Debit(card.AccountId, 20000);
        Console.WriteLine("After debit: " + bank.GetBalance(card.AccountId));
        Attempt(() => bank.Debit(card.AccountId, 6000));
        bank.Credit(card.AccountId, 500);
        Console.WriteLine("After credit: " + bank.GetBalance(card.AccountId));
        Attempt(() => bank.Debit(card.AccountId, 15000));
    }

    static string Lower(bool value) { return value ? "true" : "false"; }

    static void Attempt(Action action)
    {
        try
        {
            action();
        }
        catch (Exception e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

sealed class Card
{
    private readonly string cardNumber;
    private readonly string accountId;
    private readonly DateTime expiry;

    public Card(string cardNumber, string accountId, DateTime expiry)
    {
        this.cardNumber = cardNumber;
        this.accountId = accountId;
        this.expiry = expiry;
    }

    public string CardNumber { get { return cardNumber; } }
    public string AccountId { get { return accountId; } }
    public bool IsExpired() { return expiry < DateTime.Today; }
}

class Account
{
    private readonly string accountId;

    public Account(string accountId, long balance)
    {
        this.accountId = accountId;
        Balance = balance;
    }

    public string AccountId { get { return accountId; } }
    public long Balance { get; internal set; }        // whole rupees
    public long DailyUsed { get; internal set; }
}

class InMemoryBankService : BankService
{
    private const long DailyLimit = 25000;
    private readonly object sync = new object();
    private readonly Dictionary<string, Account> accounts = new Dictionary<string, Account>();
    private readonly Dictionary<string, string> pins = new Dictionary<string, string>();

    public void AddAccount(Account acc, string cardNumber, string pin)
    {
        lock (sync)
        {
            accounts[acc.AccountId] = acc;
            pins[cardNumber] = pin;
        }
    }

    public bool VerifyPin(Card card, string pin)
    {
        lock (sync)
        {
            string stored;
            return pins.TryGetValue(card.CardNumber, out stored) && stored == pin;
        }
    }

    public long GetBalance(string accountId)
    {
        lock (sync) { return accounts[accountId].Balance; }
    }

    public void Debit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            if (acc.Balance < amount) throw new InsufficientBalanceException();
            if (acc.DailyUsed + amount > DailyLimit) throw new DailyLimitExceededException();
            acc.Balance = acc.Balance - amount;      // atomic check and change
            acc.DailyUsed = acc.DailyUsed + amount;
        }
    }

    public void Credit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            acc.Balance = acc.Balance + amount;
        }
    }
}

interface BankService
{
    bool VerifyPin(Card card, string pin);
    long GetBalance(string accountId);
    void Debit(string accountId, long amount);   // atomic, throws on failure
    void Credit(string accountId, long amount);
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException() : base("insufficient balance") { }
}

class DailyLimitExceededException : Exception
{
    public DailyLimitExceededException() : base("daily limit exceeded") { }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sync"
	"time"
)

type BankService interface {
	VerifyPin(card *Card, pin string) bool
	GetBalance(accountID string) int64
	Debit(accountID string, amount int64) error // atomic, returns an error on failure
	Credit(accountID string, amount int64)
}

var (
	ErrInsufficientBalance = errors.New("insufficient balance")
	ErrDailyLimitExceeded  = errors.New("daily limit exceeded")
)

type Card struct {
	cardNumber string
	accountID  string
	expiry     time.Time
}

func NewCard(cardNumber, accountID string, expiry time.Time) *Card {
	return &Card{cardNumber: cardNumber, accountID: accountID, expiry: expiry}
}

func (c *Card) CardNumber() string { return c.cardNumber }
func (c *Card) AccountID() string  { return c.accountID }
func (c *Card) IsExpired() bool    { return c.expiry.Before(time.Now()) }

type Account struct {
	accountID string
	balance   int64 // whole rupees
	dailyUsed int64
}

func NewAccount(accountID string, balance int64) *Account {
	return &Account{accountID: accountID, balance: balance}
}

func (a *Account) AccountID() string    { return a.accountID }
func (a *Account) Balance() int64       { return a.balance }
func (a *Account) DailyUsed() int64     { return a.dailyUsed }
func (a *Account) setBalance(b int64)   { a.balance = b }
func (a *Account) setDailyUsed(d int64) { a.dailyUsed = d }

const DailyLimit int64 = 25000

type InMemoryBankService struct {
	mu       sync.Mutex
	accounts map[string]*Account
	pins     map[string]string
}

func NewInMemoryBankService() *InMemoryBankService {
	return &InMemoryBankService{accounts: map[string]*Account{}, pins: map[string]string{}}
}

func (b *InMemoryBankService) AddAccount(acc *Account, cardNumber, pin string) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.accounts[acc.AccountID()] = acc
	b.pins[cardNumber] = pin
}

func (b *InMemoryBankService) VerifyPin(card *Card, pin string) bool {
	b.mu.Lock()
	defer b.mu.Unlock()
	stored, ok := b.pins[card.CardNumber()]
	return ok && stored == pin
}

func (b *InMemoryBankService) GetBalance(accountID string) int64 {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.accounts[accountID].Balance()
}

func (b *InMemoryBankService) Debit(accountID string, amount int64) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	if acc.Balance() < amount {
		return ErrInsufficientBalance
	}
	if acc.DailyUsed()+amount > DailyLimit {
		return ErrDailyLimitExceeded
	}
	acc.setBalance(acc.Balance() - amount) // atomic check and change
	acc.setDailyUsed(acc.DailyUsed() + amount)
	return nil
}

func (b *InMemoryBankService) Credit(accountID string, amount int64) {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	acc.setBalance(acc.Balance() + amount)
}

var _ BankService = (*InMemoryBankService)(nil)

func attempt(err error) {
	if err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

func main() {
	bank := NewInMemoryBankService()
	bank.AddAccount(NewAccount("ACC-1", 30000), "CARD-1", "1234")
	card := NewCard("CARD-1", "ACC-1", time.Now().AddDate(2, 0, 0))

	fmt.Printf("Expired: %t\n", card.IsExpired())
	fmt.Printf("PIN 1111 valid: %t\n", bank.VerifyPin(card, "1111"))
	fmt.Printf("PIN 1234 valid: %t\n", bank.VerifyPin(card, "1234"))

	attempt(bank.Debit(card.AccountID(), 20000))
	fmt.Printf("After debit: %d\n", bank.GetBalance(card.AccountID()))
	attempt(bank.Debit(card.AccountID(), 6000))
	bank.Credit(card.AccountID(), 500)
	fmt.Printf("After credit: %d\n", bank.GetBalance(card.AccountID()))
	attempt(bank.Debit(card.AccountID(), 15000))
}

```

### 23.2 The NoteHandler chain and CashDispenser

**java**

```java
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        NoteHandler chain = new Note2000Handler(1);
        chain.linkNext(new Note500Handler(4)).linkNext(new Note100Handler(5));
        CashDispenser dispenser = new CashDispenser(chain);

        System.out.println("Can dispense 3500: " + dispenser.canDispense(3500));
        System.out.println("Dispensed: " + dispenser.dispense(3500));
        System.out.println("Can dispense 2600: " + dispenser.canDispense(2600));
        System.out.println("Can dispense 250: " + dispenser.canDispense(250));

        chain.refill(1);
        System.out.println("After refill, can dispense 2600: " + dispenser.canDispense(2600));
        System.out.println("Dispensed: " + dispenser.dispense(2600));
        try {
            dispenser.dispense(5000);
        } catch (InsufficientCashException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

abstract class NoteHandler {
    private final int noteValue;
    private int count;
    private NoteHandler next;

    protected NoteHandler(int noteValue, int count) {
        this.noteValue = noteValue; this.count = count;
    }
    public NoteHandler linkNext(NoteHandler next) { this.next = next; return next; }
    public void refill(int more) { count += more; }

    // plan without committing: how many of each note would we give?
    public boolean plan(long amount, Map<Integer, Integer> out) {
        int use = (int) Math.min(amount / noteValue, count);
        if (use > 0) out.put(noteValue, use);
        long remaining = amount - (long) use * noteValue;
        if (remaining == 0) return true;
        if (next != null) return next.plan(remaining, out);
        return false;                                   // chain cannot cover it
    }
    public void commit(Map<Integer, Integer> plan) {
        count -= plan.getOrDefault(noteValue, 0);       // deduct this cassette
        if (next != null) next.commit(plan);
    }
}

class Note2000Handler extends NoteHandler { public Note2000Handler(int c) { super(2000, c); } }
class Note500Handler  extends NoteHandler { public Note500Handler(int c)  { super(500, c); } }
class Note100Handler  extends NoteHandler { public Note100Handler(int c)  { super(100, c); } }

class CashDispenser {
    private final NoteHandler chain;
    public CashDispenser(NoteHandler chain) { this.chain = chain; }

    public synchronized boolean canDispense(long amount) {
        return amount > 0 && amount % 100 == 0 && chain.plan(amount, new HashMap<>());
    }
    public synchronized Map<Integer, Integer> dispense(long amount) {
        Map<Integer, Integer> plan = new LinkedHashMap<>();
        if (!chain.plan(amount, plan)) throw new InsufficientCashException();
        chain.commit(plan);                             // deduct cassettes atomically
        return plan;                                    // e.g. {2000:1, 500:3}
    }
}

class InsufficientCashException extends RuntimeException {
    InsufficientCashException() { super("insufficient cash"); }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <map>
#include <mutex>
#include <stdexcept>
#include <string>

class InsufficientCashException : public std::runtime_error {
public: InsufficientCashException() : std::runtime_error("insufficient cash") {}
};

class NoteHandler {
public:
    NoteHandler(int noteValue, int count) : noteValue_(noteValue), count_(count) {}
    virtual ~NoteHandler() = default;

    NoteHandler* linkNext(NoteHandler* next) { next_ = next; return next; }
    void refill(int more) { count_ += more; }

    // plan without committing: how many of each note would we give?
    bool plan(long amount, std::map<int, int>& out) {
        int use = static_cast<int>(std::min<long>(amount / noteValue_, count_));
        if (use > 0) out[noteValue_] = use;
        long remaining = amount - static_cast<long>(use) * noteValue_;
        if (remaining == 0) return true;
        if (next_ != nullptr) return next_->plan(remaining, out);
        return false;                                    // chain cannot cover it
    }
    void commit(const std::map<int, int>& plan) {
        auto it = plan.find(noteValue_);
        count_ -= (it != plan.end() ? it->second : 0);   // deduct this cassette
        if (next_ != nullptr) next_->commit(plan);
    }

protected:
    int noteValue_;
    int count_;
    NoteHandler* next_ = nullptr;
};

class Note2000Handler : public NoteHandler { public: explicit Note2000Handler(int c) : NoteHandler(2000, c) {} };
class Note500Handler  : public NoteHandler { public: explicit Note500Handler(int c)  : NoteHandler(500, c)  {} };
class Note100Handler  : public NoteHandler { public: explicit Note100Handler(int c)  : NoteHandler(100, c)  {} };

class CashDispenser {
public:
    explicit CashDispenser(NoteHandler* chain) : chain_(chain) {}

    bool canDispense(long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::map<int, int> scratch;
        return amount > 0 && amount % 100 == 0 && chain_->plan(amount, scratch);
    }
    std::map<int, int> dispense(long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::map<int, int> plan;
        if (!chain_->plan(amount, plan)) throw InsufficientCashException();
        chain_->commit(plan);          // deduct cassettes atomically
        return plan;                    // e.g. {2000: 1, 500: 3}
    }

private:
    NoteHandler* chain_;
    std::mutex mutex_;
};

std::string formatNotes(const std::map<int, int>& notes) {
    std::string s = "{";
    for (auto it = notes.rbegin(); it != notes.rend(); ++it) {
        if (it != notes.rbegin()) s += ", ";
        s += std::to_string(it->first) + "=" + std::to_string(it->second);
    }
    return s + "}";
}

int main() {
    Note2000Handler n2000(1);
    Note500Handler n500(4);
    Note100Handler n100(5);
    n2000.linkNext(&n500)->linkNext(&n100);
    CashDispenser dispenser(&n2000);

    std::cout << std::boolalpha;
    std::cout << "Can dispense 3500: " << dispenser.canDispense(3500) << "\n";
    std::cout << "Dispensed: " << formatNotes(dispenser.dispense(3500)) << "\n";
    std::cout << "Can dispense 2600: " << dispenser.canDispense(2600) << "\n";
    std::cout << "Can dispense 250: " << dispenser.canDispense(250) << "\n";

    n2000.refill(1);
    std::cout << "After refill, can dispense 2600: " << dispenser.canDispense(2600) << "\n";
    std::cout << "Dispensed: " << formatNotes(dispenser.dispense(2600)) << "\n";
    try {
        dispenser.dispense(5000);
    } catch (const InsufficientCashException& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
    return 0;
}

```

**python**

```python
import threading
from typing import Dict, Optional


class InsufficientCashException(Exception):
    def __init__(self): super().__init__("insufficient cash")


class NoteHandler:
    def __init__(self, note_value: int, count: int):
        self._note_value = note_value
        self._count = count
        self._next: Optional["NoteHandler"] = None

    def link_next(self, next_handler: "NoteHandler") -> "NoteHandler":
        self._next = next_handler
        return next_handler

    def refill(self, more: int) -> None:
        self._count += more

    # plan without committing: how many of each note would we give?
    def plan(self, amount: int, out: Dict[int, int]) -> bool:
        use = min(amount // self._note_value, self._count)
        if use > 0:
            out[self._note_value] = use
        remaining = amount - use * self._note_value
        if remaining == 0:
            return True
        if self._next is not None:
            return self._next.plan(remaining, out)
        return False                                   # chain cannot cover it

    def commit(self, plan: Dict[int, int]) -> None:
        self._count -= plan.get(self._note_value, 0)    # deduct this cassette
        if self._next is not None:
            self._next.commit(plan)


class Note2000Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(2000, count)


class Note500Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(500, count)


class Note100Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(100, count)


class CashDispenser:
    def __init__(self, chain: NoteHandler):
        self._chain = chain
        self._lock = threading.Lock()

    def can_dispense(self, amount: int) -> bool:
        with self._lock:
            return amount > 0 and amount % 100 == 0 and self._chain.plan(amount, {})

    def dispense(self, amount: int) -> Dict[int, int]:
        with self._lock:
            plan: Dict[int, int] = {}
            if not self._chain.plan(amount, plan):
                raise InsufficientCashException()
            self._chain.commit(plan)         # deduct cassettes atomically
            return plan                       # e.g. {2000: 1, 500: 3}


def format_notes(notes: Dict[int, int]) -> str:
    return "{" + ", ".join(f"{k}={v}" for k, v in notes.items()) + "}"


def main() -> None:
    chain = Note2000Handler(1)
    chain.link_next(Note500Handler(4)).link_next(Note100Handler(5))
    dispenser = CashDispenser(chain)

    print(f"Can dispense 3500: {str(dispenser.can_dispense(3500)).lower()}")
    print(f"Dispensed: {format_notes(dispenser.dispense(3500))}")
    print(f"Can dispense 2600: {str(dispenser.can_dispense(2600)).lower()}")
    print(f"Can dispense 250: {str(dispenser.can_dispense(250)).lower()}")

    chain.refill(1)
    print(f"After refill, can dispense 2600: {str(dispenser.can_dispense(2600)).lower()}")
    print(f"Dispensed: {format_notes(dispenser.dispense(2600))}")
    try:
        dispenser.dispense(5000)
    except InsufficientCashException as e:
        print(f"Rejected: {e}")


if __name__ == "__main__":
    main()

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
        NoteHandler chain = new Note2000Handler(1);
        chain.LinkNext(new Note500Handler(4)).LinkNext(new Note100Handler(5));
        CashDispenser dispenser = new CashDispenser(chain);

        Console.WriteLine("Can dispense 3500: " + Lower(dispenser.CanDispense(3500)));
        Console.WriteLine("Dispensed: " + CashDispenser.Format(dispenser.Dispense(3500)));
        Console.WriteLine("Can dispense 2600: " + Lower(dispenser.CanDispense(2600)));
        Console.WriteLine("Can dispense 250: " + Lower(dispenser.CanDispense(250)));

        chain.Refill(1);
        Console.WriteLine("After refill, can dispense 2600: " + Lower(dispenser.CanDispense(2600)));
        Console.WriteLine("Dispensed: " + CashDispenser.Format(dispenser.Dispense(2600)));
        try
        {
            dispenser.Dispense(5000);
        }
        catch (InsufficientCashException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }

    static string Lower(bool value) { return value ? "true" : "false"; }
}

abstract class NoteHandler
{
    private readonly int noteValue;
    private int count;
    private NoteHandler next;

    protected NoteHandler(int noteValue, int count)
    {
        this.noteValue = noteValue;
        this.count = count;
    }

    public NoteHandler LinkNext(NoteHandler next)
    {
        this.next = next;
        return next;
    }

    public void Refill(int more) { count += more; }

    // plan without committing: how many of each note would we give?
    public bool Plan(long amount, Dictionary<int, int> output)
    {
        int use = (int)Math.Min(amount / noteValue, (long)count);
        if (use > 0) output[noteValue] = use;
        long remaining = amount - (long)use * noteValue;
        if (remaining == 0) return true;
        if (next != null) return next.Plan(remaining, output);
        return false;                                   // chain cannot cover it
    }

    public void Commit(Dictionary<int, int> plan)
    {
        int used;
        if (plan.TryGetValue(noteValue, out used)) count -= used;    // deduct this cassette
        if (next != null) next.Commit(plan);
    }
}

class Note2000Handler : NoteHandler { public Note2000Handler(int c) : base(2000, c) { } }
class Note500Handler : NoteHandler { public Note500Handler(int c) : base(500, c) { } }
class Note100Handler : NoteHandler { public Note100Handler(int c) : base(100, c) { } }

class CashDispenser
{
    private readonly object sync = new object();
    private readonly NoteHandler chain;

    public CashDispenser(NoteHandler chain) { this.chain = chain; }

    public bool CanDispense(long amount)
    {
        lock (sync)
        {
            return amount > 0 && amount % 100 == 0 && chain.Plan(amount, new Dictionary<int, int>());
        }
    }

    public Dictionary<int, int> Dispense(long amount)
    {
        lock (sync)
        {
            Dictionary<int, int> plan = new Dictionary<int, int>();
            if (!chain.Plan(amount, plan)) throw new InsufficientCashException();
            chain.Commit(plan);                             // deduct cassettes atomically
            return plan;                                    // e.g. {2000=1, 500=3}
        }
    }

    public static string Format(Dictionary<int, int> notes)
    {
        return "{" + string.Join(", ", notes.OrderByDescending(n => n.Key).Select(n => n.Key + "=" + n.Value)) + "}";
    }
}

class InsufficientCashException : Exception
{
    public InsufficientCashException() : base("insufficient cash") { }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sort"
	"strings"
	"sync"
)

var ErrInsufficientCash = errors.New("insufficient cash")

type NoteHandler struct {
	noteValue int
	count     int
	next      *NoteHandler
}

func newNoteHandler(noteValue, count int) *NoteHandler {
	return &NoteHandler{noteValue: noteValue, count: count}
}

func NewNote2000Handler(c int) *NoteHandler { return newNoteHandler(2000, c) }
func NewNote500Handler(c int) *NoteHandler  { return newNoteHandler(500, c) }
func NewNote100Handler(c int) *NoteHandler  { return newNoteHandler(100, c) }

func (h *NoteHandler) LinkNext(next *NoteHandler) *NoteHandler {
	h.next = next
	return next
}

func (h *NoteHandler) Refill(more int) { h.count += more }

func min64(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

// plan without committing: how many of each note would we give?
func (h *NoteHandler) Plan(amount int64, out map[int]int) bool {
	use := int(min64(amount/int64(h.noteValue), int64(h.count)))
	if use > 0 {
		out[h.noteValue] = use
	}
	remaining := amount - int64(use)*int64(h.noteValue)
	if remaining == 0 {
		return true
	}
	if h.next != nil {
		return h.next.Plan(remaining, out)
	}
	return false // chain cannot cover it
}

func (h *NoteHandler) Commit(plan map[int]int) {
	h.count -= plan[h.noteValue] // deduct this cassette
	if h.next != nil {
		h.next.Commit(plan)
	}
}

type CashDispenser struct {
	mu    sync.Mutex
	chain *NoteHandler
}

func NewCashDispenser(chain *NoteHandler) *CashDispenser {
	return &CashDispenser{chain: chain}
}

func (d *CashDispenser) CanDispense(amount int64) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	return amount > 0 && amount%100 == 0 && d.chain.Plan(amount, map[int]int{})
}

func (d *CashDispenser) Dispense(amount int64) (map[int]int, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan := map[int]int{}
	if !d.chain.Plan(amount, plan) {
		return nil, ErrInsufficientCash
	}
	d.chain.Commit(plan) // deduct cassettes atomically
	return plan, nil     // e.g. {2000=1, 500=3}
}

func formatNotes(notes map[int]int) string {
	keys := make([]int, 0, len(notes))
	for k := range notes {
		keys = append(keys, k)
	}
	sort.Sort(sort.Reverse(sort.IntSlice(keys)))
	parts := make([]string, len(keys))
	for i, k := range keys {
		parts[i] = fmt.Sprintf("%d=%d", k, notes[k])
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func main() {
	chain := NewNote2000Handler(1)
	chain.LinkNext(NewNote500Handler(4)).LinkNext(NewNote100Handler(5))
	dispenser := NewCashDispenser(chain)

	fmt.Printf("Can dispense 3500: %t\n", dispenser.CanDispense(3500))
	notes, _ := dispenser.Dispense(3500)
	fmt.Println("Dispensed: " + formatNotes(notes))
	fmt.Printf("Can dispense 2600: %t\n", dispenser.CanDispense(2600))
	fmt.Printf("Can dispense 250: %t\n", dispenser.CanDispense(250))

	chain.Refill(1)
	fmt.Printf("After refill, can dispense 2600: %t\n", dispenser.CanDispense(2600))
	notes, _ = dispenser.Dispense(2600)
	fmt.Println("Dispensed: " + formatNotes(notes))
	if _, err := dispenser.Dispense(5000); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

```

### 23.3 The states

**java**

```java
import java.time.LocalDate;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public class Main {
    public static void main(String[] args) {
        InMemoryBankService bank = new InMemoryBankService();
        bank.addAccount(new Account("ACC-1", 10_000), "CARD-1", "1234");

        NoteHandler chain = new Note2000Handler(10);
        chain.linkNext(new Note500Handler(20)).linkNext(new Note100Handler(50));
        ATM atm = new ATM(bank, new CashDispenser(chain));
        Card card = new Card("CARD-1", "ACC-1", LocalDate.now().plusYears(2));

        attempt(() -> atm.enterPin("1234"));
        atm.insertCard(card);
        attempt(() -> atm.withdraw(500));
        attempt(() -> atm.enterPin("0000"));
        atm.enterPin("1234");
        atm.checkBalance();
        attempt(() -> atm.withdraw(250));
        atm.withdraw(3500);

        atm.insertCard(card);
        atm.enterPin("1234");
        attempt(() -> atm.withdraw(40_000));
        atm.checkBalance();
        atm.ejectCard();

        atm.insertCard(card);
        attempt(() -> atm.enterPin("9999"));
        attempt(() -> atm.enterPin("9999"));
        attempt(() -> atm.enterPin("9999"));
        attempt(() -> atm.ejectCard());
    }

    static void attempt(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

class IdleState implements ATMState {
    public void insertCard(ATM atm, Card card) {
        if (card.isExpired()) throw new CardExpiredException();
        atm.setCard(card);
        atm.setState(new CardInsertedState());
    }
    public void enterPin(ATM atm, String pin) { throw new IllegalStateException("Insert a card first"); }
    public void withdraw(ATM atm, long amount) { throw new IllegalStateException("Insert a card first"); }
    public void checkBalance(ATM atm) { throw new IllegalStateException("Insert a card first"); }
    public void ejectCard(ATM atm) { throw new IllegalStateException("No card inside"); }
}

class CardInsertedState implements ATMState {
    private int attempts = 0;
    public void insertCard(ATM atm, Card card) { throw new IllegalStateException("A card is already inside"); }
    public void enterPin(ATM atm, String pin) {
        if (atm.getBank().verifyPin(atm.getCard(), pin)) {
            atm.setState(new AuthenticatedState());
            return;
        }
        attempts++;
        if (attempts >= 3) {                       // retain the card, protect the account
            atm.retainCard();
            atm.setState(new IdleState());
            throw new CardBlockedException();
        }
        throw new InvalidPinException(3 - attempts);
    }
    public void withdraw(ATM atm, long amount) { throw new IllegalStateException("Enter your PIN first"); }
    public void checkBalance(ATM atm) { throw new IllegalStateException("Enter your PIN first"); }
    public void ejectCard(ATM atm) { atm.returnCard(); atm.setState(new IdleState()); }
}

class AuthenticatedState implements ATMState {
    public void insertCard(ATM atm, Card card) { throw new IllegalStateException("Session in progress"); }
    public void enterPin(ATM atm, String pin) { throw new IllegalStateException("Already authenticated"); }
    public void withdraw(ATM atm, long amount) {
        if (amount <= 0 || amount % 100 != 0) throw new InvalidAmountException(amount);
        if (!atm.getDispenser().canDispense(amount))    // cash first, bank second
            throw new InsufficientCashException();
        atm.getBank().debit(atm.getCard().getAccountId(), amount);
        atm.setPendingAmount(amount);
        atm.setState(new DispensingState());
        atm.dispense();                                  // continue immediately
    }
    public void checkBalance(ATM atm) {
        long bal = atm.getBank().getBalance(atm.getCard().getAccountId());
        atm.display("Balance: " + bal);
    }
    public void ejectCard(ATM atm) { atm.returnCard(); atm.setState(new IdleState()); }
}

class DispensingState implements ATMState {
    public void insertCard(ATM atm, Card card) { throw new IllegalStateException("Dispensing in progress"); }
    public void enterPin(ATM atm, String pin) { throw new IllegalStateException("Dispensing in progress"); }
    public void withdraw(ATM atm, long amount) { throw new IllegalStateException("Dispensing in progress"); }
    public void checkBalance(ATM atm) { throw new IllegalStateException("Dispensing in progress"); }
    public void ejectCard(ATM atm) {
        Map<Integer, Integer> notes = atm.getDispenser().dispense(atm.getPendingAmount());
        atm.display("Dispensed: " + notes);
        atm.returnCard();
        atm.setState(new IdleState());
    }
}

class ATM {
    private ATMState state = new IdleState();
    private final BankService bank;
    private final CashDispenser dispenser;
    private Card card;
    private long pendingAmount;

    public ATM(BankService bank, CashDispenser dispenser) {
        this.bank = bank; this.dispenser = dispenser;
    }

    // customer facing, all delegated to the current state
    public void insertCard(Card c) { state.insertCard(this, c); }
    public void enterPin(String pin) { state.enterPin(this, pin); }
    public void withdraw(long amount) { state.withdraw(this, amount); }
    public void checkBalance() { state.checkBalance(this); }
    public void ejectCard() { state.ejectCard(this); }
    void dispense() { state.ejectCard(this); }          // DispensingState completes here

    // callbacks used by states
    void setState(ATMState s) { this.state = s; }
    void setCard(Card c) { this.card = c; }
    Card getCard() { return card; }
    BankService getBank() { return bank; }
    CashDispenser getDispenser() { return dispenser; }
    void setPendingAmount(long a) { pendingAmount = a; }
    long getPendingAmount() { return pendingAmount; }
    void returnCard() { display("Card returned"); card = null; pendingAmount = 0; }
    void retainCard() { display("Card retained"); card = null; pendingAmount = 0; }
    void display(String msg) { System.out.println(msg); }
}

interface ATMState {
    void insertCard(ATM atm, Card card);
    void enterPin(ATM atm, String pin);
    void withdraw(ATM atm, long amount);
    void checkBalance(ATM atm);
    void ejectCard(ATM atm);
}

interface BankService {
    boolean verifyPin(Card card, String pin);
    long getBalance(String accountId);
    void debit(String accountId, long amount);   // atomic, throws on failure
    void credit(String accountId, long amount);
}

class CardExpiredException extends RuntimeException {
    CardExpiredException() { super("card expired"); }
}

class CardBlockedException extends RuntimeException {
    CardBlockedException() { super("card blocked"); }
}

class InvalidPinException extends RuntimeException {
    InvalidPinException(int attemptsLeft) { super(attemptsLeft + " attempts left"); }
}

class InvalidAmountException extends RuntimeException {
    InvalidAmountException(long amount) { super("invalid amount " + amount); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException() { super("insufficient balance"); }
}

class DailyLimitExceededException extends RuntimeException {
    DailyLimitExceededException() { super("daily limit exceeded"); }
}

class InsufficientCashException extends RuntimeException {
    InsufficientCashException() { super("insufficient cash"); }
}

final class Card {
    private final String cardNumber;
    private final String accountId;
    private final LocalDate expiry;

    public Card(String cardNumber, String accountId, LocalDate expiry) {
        this.cardNumber = cardNumber; this.accountId = accountId; this.expiry = expiry;
    }
    public String getCardNumber() { return cardNumber; }
    public String getAccountId() { return accountId; }
    public boolean isExpired() { return expiry.isBefore(LocalDate.now()); }
}

class Account {
    private final String accountId;
    private long balance;        // whole rupees
    private long dailyUsed;
    public Account(String accountId, long balance) {
        this.accountId = accountId; this.balance = balance;
    }
    public String getAccountId() { return accountId; }
    public long getBalance() { return balance; }
    public long getDailyUsed() { return dailyUsed; }
    void setBalance(long b) { balance = b; }
    void setDailyUsed(long d) { dailyUsed = d; }
}

class InMemoryBankService implements BankService {
    private static final long DAILY_LIMIT = 25_000;
    private final Map<String, Account> accounts = new ConcurrentHashMap<>();
    private final Map<String, String> pins = new ConcurrentHashMap<>();

    public void addAccount(Account acc, String cardNumber, String pin) {
        accounts.put(acc.getAccountId(), acc);
        pins.put(cardNumber, pin);
    }
    public boolean verifyPin(Card card, String pin) {
        return pin.equals(pins.get(card.getCardNumber()));
    }
    public long getBalance(String accountId) { return accounts.get(accountId).getBalance(); }

    public synchronized void debit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        if (acc.getBalance() < amount) throw new InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw new DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // atomic check and change
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
    public synchronized void credit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        acc.setBalance(acc.getBalance() + amount);
    }
}

abstract class NoteHandler {
    private final int noteValue;
    private int count;
    private NoteHandler next;

    protected NoteHandler(int noteValue, int count) {
        this.noteValue = noteValue; this.count = count;
    }
    public NoteHandler linkNext(NoteHandler next) { this.next = next; return next; }
    public void refill(int more) { count += more; }

    // plan without committing: how many of each note would we give?
    public boolean plan(long amount, Map<Integer, Integer> out) {
        int use = (int) Math.min(amount / noteValue, count);
        if (use > 0) out.put(noteValue, use);
        long remaining = amount - (long) use * noteValue;
        if (remaining == 0) return true;
        if (next != null) return next.plan(remaining, out);
        return false;                                   // chain cannot cover it
    }
    public void commit(Map<Integer, Integer> plan) {
        count -= plan.getOrDefault(noteValue, 0);       // deduct this cassette
        if (next != null) next.commit(plan);
    }
}

class Note2000Handler extends NoteHandler { public Note2000Handler(int c) { super(2000, c); } }
class Note500Handler  extends NoteHandler { public Note500Handler(int c)  { super(500, c); } }
class Note100Handler  extends NoteHandler { public Note100Handler(int c)  { super(100, c); } }

class CashDispenser {
    private final NoteHandler chain;
    public CashDispenser(NoteHandler chain) { this.chain = chain; }

    public synchronized boolean canDispense(long amount) {
        return amount > 0 && amount % 100 == 0 && chain.plan(amount, new HashMap<>());
    }
    public synchronized Map<Integer, Integer> dispense(long amount) {
        Map<Integer, Integer> plan = new LinkedHashMap<>();
        if (!chain.plan(amount, plan)) throw new InsufficientCashException();
        chain.commit(plan);                             // deduct cassettes atomically
        return plan;                                    // e.g. {2000:1, 500:3}
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <chrono>
#include <functional>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>

class ATM;
class Card;

class CardExpiredException : public std::runtime_error {
public: CardExpiredException() : std::runtime_error("card expired") {}
};
class CardBlockedException : public std::runtime_error {
public: CardBlockedException() : std::runtime_error("card blocked") {}
};
class InvalidPinException : public std::runtime_error {
public: explicit InvalidPinException(int attemptsLeft) : std::runtime_error(std::to_string(attemptsLeft) + " attempts left") {}
};
class InvalidAmountException : public std::runtime_error {
public: explicit InvalidAmountException(long amount) : std::runtime_error("invalid amount " + std::to_string(amount)) {}
};
class InsufficientBalanceException : public std::runtime_error {
public: InsufficientBalanceException() : std::runtime_error("insufficient balance") {}
};
class DailyLimitExceededException : public std::runtime_error {
public: DailyLimitExceededException() : std::runtime_error("daily limit exceeded") {}
};
class InsufficientCashException : public std::runtime_error {
public: InsufficientCashException() : std::runtime_error("insufficient cash") {}
};

struct ATMState {
    virtual void insertCard(ATM& atm, const Card& card) = 0;
    virtual void enterPin(ATM& atm, const std::string& pin) = 0;
    virtual void withdraw(ATM& atm, long amount) = 0;
    virtual void checkBalance(ATM& atm) = 0;
    virtual void ejectCard(ATM& atm) = 0;
    virtual ~ATMState() = default;
};

struct BankService {
    virtual bool verifyPin(const Card& card, const std::string& pin) = 0;
    virtual long getBalance(const std::string& accountId) = 0;
    virtual void debit(const std::string& accountId, long amount) = 0;    // atomic, throws on failure
    virtual void credit(const std::string& accountId, long amount) = 0;
    virtual ~BankService() = default;
};

class Card {
public:
    Card(std::string cardNumber, std::string accountId, std::chrono::system_clock::time_point expiry)
        : cardNumber_(std::move(cardNumber)), accountId_(std::move(accountId)), expiry_(expiry) {}
    const std::string& getCardNumber() const { return cardNumber_; }
    const std::string& getAccountId() const { return accountId_; }
    bool isExpired() const { return expiry_ < std::chrono::system_clock::now(); }

private:
    std::string cardNumber_, accountId_;
    std::chrono::system_clock::time_point expiry_;
};

class Account {
public:
    Account(std::string accountId, long balance) : accountId_(std::move(accountId)), balance_(balance) {}
    const std::string& getAccountId() const { return accountId_; }
    long getBalance() const { return balance_; }
    long getDailyUsed() const { return dailyUsed_; }
    void setBalance(long b) { balance_ = b; }
    void setDailyUsed(long d) { dailyUsed_ = d; }

private:
    std::string accountId_;
    long balance_;
    long dailyUsed_ = 0;
};

class InMemoryBankService : public BankService {
public:
    static constexpr long DAILY_LIMIT = 25000;

    void addAccount(Account acc, const std::string& cardNumber, const std::string& pin) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::string id = acc.getAccountId();
        accounts_.emplace(id, std::move(acc));
        pins_[cardNumber] = pin;
    }
    bool verifyPin(const Card& card, const std::string& pin) override {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = pins_.find(card.getCardNumber());
        return it != pins_.end() && it->second == pin;
    }
    long getBalance(const std::string& accountId) override {
        std::lock_guard<std::mutex> lock(mutex_);
        return accounts_.at(accountId).getBalance();
    }

    void debit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        if (acc.getBalance() < amount) throw InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // atomic check and change
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
    void credit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        acc.setBalance(acc.getBalance() + amount);
    }

private:
    std::map<std::string, Account> accounts_;
    std::map<std::string, std::string> pins_;
    std::mutex mutex_;
};

class NoteHandler {
public:
    NoteHandler(int noteValue, int count) : noteValue_(noteValue), count_(count) {}
    virtual ~NoteHandler() = default;

    NoteHandler* linkNext(NoteHandler* next) { next_ = next; return next; }
    void refill(int more) { count_ += more; }

    // plan without committing: how many of each note would we give?
    bool plan(long amount, std::map<int, int>& out) {
        int use = static_cast<int>(std::min<long>(amount / noteValue_, count_));
        if (use > 0) out[noteValue_] = use;
        long remaining = amount - static_cast<long>(use) * noteValue_;
        if (remaining == 0) return true;
        if (next_ != nullptr) return next_->plan(remaining, out);
        return false;                                    // chain cannot cover it
    }
    void commit(const std::map<int, int>& plan) {
        auto it = plan.find(noteValue_);
        count_ -= (it != plan.end() ? it->second : 0);   // deduct this cassette
        if (next_ != nullptr) next_->commit(plan);
    }

protected:
    int noteValue_;
    int count_;
    NoteHandler* next_ = nullptr;
};

class Note2000Handler : public NoteHandler { public: explicit Note2000Handler(int c) : NoteHandler(2000, c) {} };
class Note500Handler  : public NoteHandler { public: explicit Note500Handler(int c)  : NoteHandler(500, c)  {} };
class Note100Handler  : public NoteHandler { public: explicit Note100Handler(int c)  : NoteHandler(100, c)  {} };

class CashDispenser {
public:
    explicit CashDispenser(NoteHandler* chain) : chain_(chain) {}

    bool canDispense(long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::map<int, int> scratch;
        return amount > 0 && amount % 100 == 0 && chain_->plan(amount, scratch);
    }
    std::map<int, int> dispense(long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::map<int, int> plan;
        if (!chain_->plan(amount, plan)) throw InsufficientCashException();
        chain_->commit(plan);          // deduct cassettes atomically
        return plan;                    // e.g. {2000: 1, 500: 3}
    }

private:
    NoteHandler* chain_;
    std::mutex mutex_;
};

std::string formatNotes(const std::map<int, int>& notes) {
    std::string s = "{";
    for (auto it = notes.rbegin(); it != notes.rend(); ++it) {
        if (it != notes.rbegin()) s += ", ";
        s += std::to_string(it->first) + "=" + std::to_string(it->second);
    }
    return s + "}";
}

class IdleState : public ATMState {
public:
    void insertCard(ATM& atm, const Card& card) override;
    void enterPin(ATM&, const std::string&) override { throw std::runtime_error("Insert a card first"); }
    void withdraw(ATM&, long) override { throw std::runtime_error("Insert a card first"); }
    void checkBalance(ATM&) override { throw std::runtime_error("Insert a card first"); }
    void ejectCard(ATM&) override { throw std::runtime_error("No card inside"); }
};

class CardInsertedState : public ATMState {
public:
    void insertCard(ATM&, const Card&) override { throw std::runtime_error("A card is already inside"); }
    void enterPin(ATM& atm, const std::string& pin) override;
    void withdraw(ATM&, long) override { throw std::runtime_error("Enter your PIN first"); }
    void checkBalance(ATM&) override { throw std::runtime_error("Enter your PIN first"); }
    void ejectCard(ATM& atm) override;

private:
    int attempts_ = 0;
};

class AuthenticatedState : public ATMState {
public:
    void insertCard(ATM&, const Card&) override { throw std::runtime_error("Session in progress"); }
    void enterPin(ATM&, const std::string&) override { throw std::runtime_error("Already authenticated"); }
    void withdraw(ATM& atm, long amount) override;      // cash first, bank second
    void checkBalance(ATM& atm) override;
    void ejectCard(ATM& atm) override;
};

class DispensingState : public ATMState {
public:
    void insertCard(ATM&, const Card&) override { throw std::runtime_error("Dispensing in progress"); }
    void enterPin(ATM&, const std::string&) override { throw std::runtime_error("Dispensing in progress"); }
    void withdraw(ATM&, long) override { throw std::runtime_error("Dispensing in progress"); }
    void checkBalance(ATM&) override { throw std::runtime_error("Dispensing in progress"); }
    void ejectCard(ATM& atm) override;
};

class ATM {
public:
    ATM(BankService* bank, CashDispenser* dispenser)
        : state_(std::make_shared<IdleState>()), bank_(bank), dispenser_(dispenser) {}

    // customer facing, all delegated to the current state
    void insertCard(const Card& c) { auto s = state_; s->insertCard(*this, c); }
    void enterPin(const std::string& pin) { auto s = state_; s->enterPin(*this, pin); }
    void withdraw(long amount) { auto s = state_; s->withdraw(*this, amount); }
    void checkBalance() { auto s = state_; s->checkBalance(*this); }
    void ejectCard() { auto s = state_; s->ejectCard(*this); }
    void dispense() { auto s = state_; s->ejectCard(*this); }          // DispensingState completes here

    // callbacks used by states
    void setState(std::shared_ptr<ATMState> s) { state_ = std::move(s); }
    void setCard(const Card& c) { card_ = std::make_shared<Card>(c); }
    Card& getCard() { return *card_; }
    BankService& getBank() { return *bank_; }
    CashDispenser& getDispenser() { return *dispenser_; }
    void setPendingAmount(long a) { pendingAmount_ = a; }
    long getPendingAmount() const { return pendingAmount_; }
    void returnCard() { display("Card returned"); card_ = nullptr; pendingAmount_ = 0; }
    void retainCard() { display("Card retained"); card_ = nullptr; pendingAmount_ = 0; }
    void display(const std::string& msg) { std::cout << msg << "\n"; }

private:
    std::shared_ptr<ATMState> state_;
    BankService* bank_;
    CashDispenser* dispenser_;
    std::shared_ptr<Card> card_;
    long pendingAmount_ = 0;
};

void IdleState::insertCard(ATM& atm, const Card& card) {
    if (card.isExpired()) throw CardExpiredException();
    atm.setCard(card);
    atm.setState(std::make_shared<CardInsertedState>());
}
void CardInsertedState::enterPin(ATM& atm, const std::string& pin) {
    if (atm.getBank().verifyPin(atm.getCard(), pin)) { atm.setState(std::make_shared<AuthenticatedState>()); return; }
    attempts_++;
    if (attempts_ >= 3) { atm.retainCard(); atm.setState(std::make_shared<IdleState>()); throw CardBlockedException(); }
    throw InvalidPinException(3 - attempts_);
}
void CardInsertedState::ejectCard(ATM& atm) { atm.returnCard(); atm.setState(std::make_shared<IdleState>()); }

void AuthenticatedState::withdraw(ATM& atm, long amount) {
    if (amount <= 0 || amount % 100 != 0) throw InvalidAmountException(amount);
    if (!atm.getDispenser().canDispense(amount)) throw InsufficientCashException();
    atm.getBank().debit(atm.getCard().getAccountId(), amount);
    atm.setPendingAmount(amount);
    atm.setState(std::make_shared<DispensingState>());
    atm.dispense();
}
void AuthenticatedState::checkBalance(ATM& atm) {
    long bal = atm.getBank().getBalance(atm.getCard().getAccountId());
    atm.display("Balance: " + std::to_string(bal));
}
void AuthenticatedState::ejectCard(ATM& atm) { atm.returnCard(); atm.setState(std::make_shared<IdleState>()); }

void DispensingState::ejectCard(ATM& atm) {
    auto notes = atm.getDispenser().dispense(atm.getPendingAmount());
    atm.display("Dispensed: " + formatNotes(notes));
    atm.returnCard();
    atm.setState(std::make_shared<IdleState>());
}

void attempt(const std::function<void()>& action) {
    try {
        action();
    } catch (const std::exception& e) {
        std::cout << "Rejected: " << e.what() << "\n";
    }
}

int main() {
    InMemoryBankService bank;
    bank.addAccount(Account("ACC-1", 10000), "CARD-1", "1234");

    Note2000Handler n2000(10);
    Note500Handler n500(20);
    Note100Handler n100(50);
    n2000.linkNext(&n500)->linkNext(&n100);
    CashDispenser dispenser(&n2000);
    ATM atm(&bank, &dispenser);
    Card card("CARD-1", "ACC-1", std::chrono::system_clock::now() + std::chrono::hours(24 * 730));

    attempt([&] { atm.enterPin("1234"); });
    atm.insertCard(card);
    attempt([&] { atm.withdraw(500); });
    attempt([&] { atm.enterPin("0000"); });
    atm.enterPin("1234");
    atm.checkBalance();
    attempt([&] { atm.withdraw(250); });
    atm.withdraw(3500);

    atm.insertCard(card);
    atm.enterPin("1234");
    attempt([&] { atm.withdraw(40000); });
    atm.checkBalance();
    atm.ejectCard();

    atm.insertCard(card);
    attempt([&] { atm.enterPin("9999"); });
    attempt([&] { atm.enterPin("9999"); });
    attempt([&] { atm.enterPin("9999"); });
    attempt([&] { atm.ejectCard(); });
    return 0;
}

```

**python**

```python
import threading
from abc import ABC, abstractmethod
from datetime import date, timedelta
from typing import Dict, Optional


class ATMState(ABC):
    @abstractmethod
    def insert_card(self, atm: "ATM", card: "Card") -> None: ...
    @abstractmethod
    def enter_pin(self, atm: "ATM", pin: str) -> None: ...
    @abstractmethod
    def withdraw(self, atm: "ATM", amount: int) -> None: ...
    @abstractmethod
    def check_balance(self, atm: "ATM") -> None: ...
    @abstractmethod
    def eject_card(self, atm: "ATM") -> None: ...


class BankService(ABC):
    @abstractmethod
    def verify_pin(self, card: "Card", pin: str) -> bool: ...
    @abstractmethod
    def get_balance(self, account_id: str) -> int: ...
    @abstractmethod
    def debit(self, account_id: str, amount: int) -> None: ...   # atomic, raises on failure
    @abstractmethod
    def credit(self, account_id: str, amount: int) -> None: ...


class CardExpiredException(Exception):
    def __init__(self): super().__init__("card expired")


class CardBlockedException(Exception):
    def __init__(self): super().__init__("card blocked")


class InvalidPinException(Exception):
    def __init__(self, attempts_left: int): super().__init__(f"{attempts_left} attempts left")


class InvalidAmountException(Exception):
    def __init__(self, amount: int): super().__init__(f"invalid amount {amount}")


class InsufficientBalanceException(Exception):
    def __init__(self): super().__init__("insufficient balance")


class DailyLimitExceededException(Exception):
    def __init__(self): super().__init__("daily limit exceeded")


class InsufficientCashException(Exception):
    def __init__(self): super().__init__("insufficient cash")


class Card:
    def __init__(self, card_number: str, account_id: str, expiry: date):
        self._card_number = card_number
        self._account_id = account_id
        self._expiry = expiry

    def get_card_number(self) -> str: return self._card_number
    def get_account_id(self) -> str: return self._account_id
    def is_expired(self) -> bool: return self._expiry < date.today()


class Account:
    def __init__(self, account_id: str, balance: int):
        self._account_id = account_id
        self._balance = balance          # whole rupees
        self._daily_used = 0

    def get_account_id(self) -> str: return self._account_id
    def get_balance(self) -> int: return self._balance
    def get_daily_used(self) -> int: return self._daily_used
    def set_balance(self, b: int) -> None: self._balance = b
    def set_daily_used(self, d: int) -> None: self._daily_used = d


class InMemoryBankService(BankService):
    DAILY_LIMIT = 25_000

    def __init__(self):
        self._accounts: Dict[str, Account] = {}
        self._pins: Dict[str, str] = {}
        self._lock = threading.Lock()

    def add_account(self, acc: Account, card_number: str, pin: str) -> None:
        self._accounts[acc.get_account_id()] = acc
        self._pins[card_number] = pin

    def verify_pin(self, card: Card, pin: str) -> bool:
        return pin == self._pins.get(card.get_card_number())

    def get_balance(self, account_id: str) -> int:
        return self._accounts[account_id].get_balance()

    def debit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            if acc.get_balance() < amount:
                raise InsufficientBalanceException()
            if acc.get_daily_used() + amount > InMemoryBankService.DAILY_LIMIT:
                raise DailyLimitExceededException()
            acc.set_balance(acc.get_balance() - amount)      # atomic check and change
            acc.set_daily_used(acc.get_daily_used() + amount)

    def credit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            acc.set_balance(acc.get_balance() + amount)


class NoteHandler:
    def __init__(self, note_value: int, count: int):
        self._note_value = note_value
        self._count = count
        self._next: Optional["NoteHandler"] = None

    def link_next(self, next_handler: "NoteHandler") -> "NoteHandler":
        self._next = next_handler
        return next_handler

    def refill(self, more: int) -> None:
        self._count += more

    # plan without committing: how many of each note would we give?
    def plan(self, amount: int, out: Dict[int, int]) -> bool:
        use = min(amount // self._note_value, self._count)
        if use > 0:
            out[self._note_value] = use
        remaining = amount - use * self._note_value
        if remaining == 0:
            return True
        if self._next is not None:
            return self._next.plan(remaining, out)
        return False                                   # chain cannot cover it

    def commit(self, plan: Dict[int, int]) -> None:
        self._count -= plan.get(self._note_value, 0)    # deduct this cassette
        if self._next is not None:
            self._next.commit(plan)


class Note2000Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(2000, count)


class Note500Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(500, count)


class Note100Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(100, count)


class CashDispenser:
    def __init__(self, chain: NoteHandler):
        self._chain = chain
        self._lock = threading.Lock()

    def can_dispense(self, amount: int) -> bool:
        with self._lock:
            return amount > 0 and amount % 100 == 0 and self._chain.plan(amount, {})

    def dispense(self, amount: int) -> Dict[int, int]:
        with self._lock:
            plan: Dict[int, int] = {}
            if not self._chain.plan(amount, plan):
                raise InsufficientCashException()
            self._chain.commit(plan)         # deduct cassettes atomically
            return plan                       # e.g. {2000: 1, 500: 3}


def format_notes(notes: Dict[int, int]) -> str:
    return "{" + ", ".join(f"{k}={v}" for k, v in notes.items()) + "}"


class IdleState(ATMState):
    def insert_card(self, atm, card):
        if card.is_expired():
            raise CardExpiredException()
        atm.set_card(card)
        atm.set_state(CardInsertedState())

    def enter_pin(self, atm, pin): raise RuntimeError("Insert a card first")
    def withdraw(self, atm, amount): raise RuntimeError("Insert a card first")
    def check_balance(self, atm): raise RuntimeError("Insert a card first")
    def eject_card(self, atm): raise RuntimeError("No card inside")


class CardInsertedState(ATMState):
    def __init__(self):
        self._attempts = 0

    def insert_card(self, atm, card): raise RuntimeError("A card is already inside")

    def enter_pin(self, atm, pin):
        if atm.get_bank().verify_pin(atm.get_card(), pin):
            atm.set_state(AuthenticatedState())
            return
        self._attempts += 1
        if self._attempts >= 3:                # retain the card, protect the account
            atm.retain_card()
            atm.set_state(IdleState())
            raise CardBlockedException()
        raise InvalidPinException(3 - self._attempts)

    def withdraw(self, atm, amount): raise RuntimeError("Enter your PIN first")
    def check_balance(self, atm): raise RuntimeError("Enter your PIN first")
    def eject_card(self, atm):
        atm.return_card()
        atm.set_state(IdleState())


class AuthenticatedState(ATMState):
    def insert_card(self, atm, card): raise RuntimeError("Session in progress")
    def enter_pin(self, atm, pin): raise RuntimeError("Already authenticated")

    def withdraw(self, atm, amount):
        if amount <= 0 or amount % 100 != 0:
            raise InvalidAmountException(amount)
        if not atm.get_dispenser().can_dispense(amount):    # cash first, bank second
            raise InsufficientCashException()
        atm.get_bank().debit(atm.get_card().get_account_id(), amount)
        atm.set_pending_amount(amount)
        atm.set_state(DispensingState())
        atm.dispense()                                       # continue immediately

    def check_balance(self, atm):
        bal = atm.get_bank().get_balance(atm.get_card().get_account_id())
        atm.display(f"Balance: {bal}")

    def eject_card(self, atm):
        atm.return_card()
        atm.set_state(IdleState())


class DispensingState(ATMState):
    def insert_card(self, atm, card): raise RuntimeError("Dispensing in progress")
    def enter_pin(self, atm, pin): raise RuntimeError("Dispensing in progress")
    def withdraw(self, atm, amount): raise RuntimeError("Dispensing in progress")
    def check_balance(self, atm): raise RuntimeError("Dispensing in progress")

    def eject_card(self, atm):
        notes = atm.get_dispenser().dispense(atm.get_pending_amount())
        atm.display(f"Dispensed: {format_notes(notes)}")
        atm.return_card()
        atm.set_state(IdleState())


class ATM:
    def __init__(self, bank: "BankService", dispenser: "CashDispenser"):
        self._state: ATMState = IdleState()
        self._bank = bank
        self._dispenser = dispenser
        self._card: Optional[Card] = None
        self._pending_amount = 0

    # customer facing, all delegated to the current state
    def insert_card(self, c: "Card") -> None: self._state.insert_card(self, c)
    def enter_pin(self, pin: str) -> None: self._state.enter_pin(self, pin)
    def withdraw(self, amount: int) -> None: self._state.withdraw(self, amount)
    def check_balance(self) -> None: self._state.check_balance(self)
    def eject_card(self) -> None: self._state.eject_card(self)
    def dispense(self) -> None: self._state.eject_card(self)          # DispensingState completes here

    # callbacks used by states
    def set_state(self, s: ATMState) -> None: self._state = s
    def set_card(self, c: "Card") -> None: self._card = c
    def get_card(self) -> "Card": return self._card
    def get_bank(self) -> "BankService": return self._bank
    def get_dispenser(self) -> "CashDispenser": return self._dispenser
    def set_pending_amount(self, a: int) -> None: self._pending_amount = a
    def get_pending_amount(self) -> int: return self._pending_amount
    def return_card(self) -> None:
        self.display("Card returned")
        self._card = None
        self._pending_amount = 0
    def retain_card(self) -> None:
        self.display("Card retained")
        self._card = None
        self._pending_amount = 0
    def display(self, msg: str) -> None: print(msg)


def attempt(action) -> None:
    try:
        action()
    except Exception as e:
        print(f"Rejected: {e}")


def main() -> None:
    bank = InMemoryBankService()
    bank.add_account(Account("ACC-1", 10_000), "CARD-1", "1234")

    chain = Note2000Handler(10)
    chain.link_next(Note500Handler(20)).link_next(Note100Handler(50))
    atm = ATM(bank, CashDispenser(chain))
    card = Card("CARD-1", "ACC-1", date.today() + timedelta(days=730))

    attempt(lambda: atm.enter_pin("1234"))
    atm.insert_card(card)
    attempt(lambda: atm.withdraw(500))
    attempt(lambda: atm.enter_pin("0000"))
    atm.enter_pin("1234")
    atm.check_balance()
    attempt(lambda: atm.withdraw(250))
    atm.withdraw(3500)

    atm.insert_card(card)
    atm.enter_pin("1234")
    attempt(lambda: atm.withdraw(40_000))
    atm.check_balance()
    atm.eject_card()

    atm.insert_card(card)
    attempt(lambda: atm.enter_pin("9999"))
    attempt(lambda: atm.enter_pin("9999"))
    attempt(lambda: atm.enter_pin("9999"))
    attempt(lambda: atm.eject_card())


if __name__ == "__main__":
    main()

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
        InMemoryBankService bank = new InMemoryBankService();
        bank.AddAccount(new Account("ACC-1", 10000), "CARD-1", "1234");

        NoteHandler chain = new Note2000Handler(10);
        chain.LinkNext(new Note500Handler(20)).LinkNext(new Note100Handler(50));
        ATM atm = new ATM(bank, new CashDispenser(chain));
        Card card = new Card("CARD-1", "ACC-1", DateTime.Today.AddYears(2));

        Attempt(() => atm.EnterPin("1234"));
        atm.InsertCard(card);
        Attempt(() => atm.Withdraw(500));
        Attempt(() => atm.EnterPin("0000"));
        atm.EnterPin("1234");
        atm.CheckBalance();
        Attempt(() => atm.Withdraw(250));
        atm.Withdraw(3500);

        atm.InsertCard(card);
        atm.EnterPin("1234");
        Attempt(() => atm.Withdraw(40000));
        atm.CheckBalance();
        atm.EjectCard();

        atm.InsertCard(card);
        Attempt(() => atm.EnterPin("9999"));
        Attempt(() => atm.EnterPin("9999"));
        Attempt(() => atm.EnterPin("9999"));
        Attempt(() => atm.EjectCard());
    }

    static void Attempt(Action action)
    {
        try
        {
            action();
        }
        catch (Exception e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

class IdleState : ATMState
{
    public void InsertCard(ATM atm, Card card)
    {
        if (card.IsExpired()) throw new CardExpiredException();
        atm.SetCard(card);
        atm.SetState(new CardInsertedState());
    }
    public void EnterPin(ATM atm, string pin) { throw new InvalidOperationException("Insert a card first"); }
    public void Withdraw(ATM atm, long amount) { throw new InvalidOperationException("Insert a card first"); }
    public void CheckBalance(ATM atm) { throw new InvalidOperationException("Insert a card first"); }
    public void EjectCard(ATM atm) { throw new InvalidOperationException("No card inside"); }
}

class CardInsertedState : ATMState
{
    private int attempts = 0;
    public void InsertCard(ATM atm, Card card) { throw new InvalidOperationException("A card is already inside"); }
    public void EnterPin(ATM atm, string pin)
    {
        if (atm.Bank.VerifyPin(atm.Card, pin))
        {
            atm.SetState(new AuthenticatedState());
            return;
        }
        attempts++;
        if (attempts >= 3)                         // retain the card, protect the account
        {
            atm.RetainCard();
            atm.SetState(new IdleState());
            throw new CardBlockedException();
        }
        throw new InvalidPinException(3 - attempts);
    }
    public void Withdraw(ATM atm, long amount) { throw new InvalidOperationException("Enter your PIN first"); }
    public void CheckBalance(ATM atm) { throw new InvalidOperationException("Enter your PIN first"); }
    public void EjectCard(ATM atm) { atm.ReturnCard(); atm.SetState(new IdleState()); }
}

class AuthenticatedState : ATMState
{
    public void InsertCard(ATM atm, Card card) { throw new InvalidOperationException("Session in progress"); }
    public void EnterPin(ATM atm, string pin) { throw new InvalidOperationException("Already authenticated"); }
    public void Withdraw(ATM atm, long amount)
    {
        if (amount <= 0 || amount % 100 != 0) throw new InvalidAmountException(amount);
        if (!atm.Dispenser.CanDispense(amount))          // cash first, bank second
            throw new InsufficientCashException();
        atm.Bank.Debit(atm.Card.AccountId, amount);
        atm.PendingAmount = amount;
        atm.SetState(new DispensingState());
        atm.Dispense();                                  // continue immediately
    }
    public void CheckBalance(ATM atm)
    {
        long bal = atm.Bank.GetBalance(atm.Card.AccountId);
        atm.Display("Balance: " + bal);
    }
    public void EjectCard(ATM atm) { atm.ReturnCard(); atm.SetState(new IdleState()); }
}

class DispensingState : ATMState
{
    public void InsertCard(ATM atm, Card card) { throw new InvalidOperationException("Dispensing in progress"); }
    public void EnterPin(ATM atm, string pin) { throw new InvalidOperationException("Dispensing in progress"); }
    public void Withdraw(ATM atm, long amount) { throw new InvalidOperationException("Dispensing in progress"); }
    public void CheckBalance(ATM atm) { throw new InvalidOperationException("Dispensing in progress"); }
    public void EjectCard(ATM atm)
    {
        Dictionary<int, int> notes = atm.Dispenser.Dispense(atm.PendingAmount);
        atm.Display("Dispensed: " + CashDispenser.Format(notes));
        atm.ReturnCard();
        atm.SetState(new IdleState());
    }
}

class ATM
{
    private ATMState state = new IdleState();
    private readonly BankService bank;
    private readonly CashDispenser dispenser;
    private Card card;

    public ATM(BankService bank, CashDispenser dispenser)
    {
        this.bank = bank;
        this.dispenser = dispenser;
    }

    // customer facing, all delegated to the current state
    public void InsertCard(Card c) { state.InsertCard(this, c); }
    public void EnterPin(string pin) { state.EnterPin(this, pin); }
    public void Withdraw(long amount) { state.Withdraw(this, amount); }
    public void CheckBalance() { state.CheckBalance(this); }
    public void EjectCard() { state.EjectCard(this); }
    internal void Dispense() { state.EjectCard(this); }          // DispensingState completes here

    // callbacks used by states
    internal void SetState(ATMState s) { state = s; }
    internal void SetCard(Card c) { card = c; }
    internal Card Card { get { return card; } }
    internal BankService Bank { get { return bank; } }
    internal CashDispenser Dispenser { get { return dispenser; } }
    internal long PendingAmount { get; set; }
    internal void ReturnCard() { Display("Card returned"); card = null; PendingAmount = 0; }
    internal void RetainCard() { Display("Card retained"); card = null; PendingAmount = 0; }
    internal void Display(string msg) { Console.WriteLine(msg); }
}

interface ATMState
{
    void InsertCard(ATM atm, Card card);
    void EnterPin(ATM atm, string pin);
    void Withdraw(ATM atm, long amount);
    void CheckBalance(ATM atm);
    void EjectCard(ATM atm);
}

interface BankService
{
    bool VerifyPin(Card card, string pin);
    long GetBalance(string accountId);
    void Debit(string accountId, long amount);   // atomic, throws on failure
    void Credit(string accountId, long amount);
}

class CardExpiredException : Exception
{
    public CardExpiredException() : base("card expired") { }
}

class CardBlockedException : Exception
{
    public CardBlockedException() : base("card blocked") { }
}

class InvalidPinException : Exception
{
    public InvalidPinException(int attemptsLeft) : base(attemptsLeft + " attempts left") { }
}

class InvalidAmountException : Exception
{
    public InvalidAmountException(long amount) : base("invalid amount " + amount) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException() : base("insufficient balance") { }
}

class DailyLimitExceededException : Exception
{
    public DailyLimitExceededException() : base("daily limit exceeded") { }
}

class InsufficientCashException : Exception
{
    public InsufficientCashException() : base("insufficient cash") { }
}

sealed class Card
{
    private readonly string cardNumber;
    private readonly string accountId;
    private readonly DateTime expiry;

    public Card(string cardNumber, string accountId, DateTime expiry)
    {
        this.cardNumber = cardNumber;
        this.accountId = accountId;
        this.expiry = expiry;
    }

    public string CardNumber { get { return cardNumber; } }
    public string AccountId { get { return accountId; } }
    public bool IsExpired() { return expiry < DateTime.Today; }
}

class Account
{
    private readonly string accountId;

    public Account(string accountId, long balance)
    {
        this.accountId = accountId;
        Balance = balance;
    }

    public string AccountId { get { return accountId; } }
    public long Balance { get; internal set; }        // whole rupees
    public long DailyUsed { get; internal set; }
}

class InMemoryBankService : BankService
{
    private const long DailyLimit = 25000;
    private readonly object sync = new object();
    private readonly Dictionary<string, Account> accounts = new Dictionary<string, Account>();
    private readonly Dictionary<string, string> pins = new Dictionary<string, string>();

    public void AddAccount(Account acc, string cardNumber, string pin)
    {
        lock (sync)
        {
            accounts[acc.AccountId] = acc;
            pins[cardNumber] = pin;
        }
    }

    public bool VerifyPin(Card card, string pin)
    {
        lock (sync)
        {
            string stored;
            return pins.TryGetValue(card.CardNumber, out stored) && stored == pin;
        }
    }

    public long GetBalance(string accountId)
    {
        lock (sync) { return accounts[accountId].Balance; }
    }

    public void Debit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            if (acc.Balance < amount) throw new InsufficientBalanceException();
            if (acc.DailyUsed + amount > DailyLimit) throw new DailyLimitExceededException();
            acc.Balance = acc.Balance - amount;      // atomic check and change
            acc.DailyUsed = acc.DailyUsed + amount;
        }
    }

    public void Credit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            acc.Balance = acc.Balance + amount;
        }
    }
}

abstract class NoteHandler
{
    private readonly int noteValue;
    private int count;
    private NoteHandler next;

    protected NoteHandler(int noteValue, int count)
    {
        this.noteValue = noteValue;
        this.count = count;
    }

    public NoteHandler LinkNext(NoteHandler next)
    {
        this.next = next;
        return next;
    }

    public void Refill(int more) { count += more; }

    // plan without committing: how many of each note would we give?
    public bool Plan(long amount, Dictionary<int, int> output)
    {
        int use = (int)Math.Min(amount / noteValue, (long)count);
        if (use > 0) output[noteValue] = use;
        long remaining = amount - (long)use * noteValue;
        if (remaining == 0) return true;
        if (next != null) return next.Plan(remaining, output);
        return false;                                   // chain cannot cover it
    }

    public void Commit(Dictionary<int, int> plan)
    {
        int used;
        if (plan.TryGetValue(noteValue, out used)) count -= used;    // deduct this cassette
        if (next != null) next.Commit(plan);
    }
}

class Note2000Handler : NoteHandler { public Note2000Handler(int c) : base(2000, c) { } }
class Note500Handler : NoteHandler { public Note500Handler(int c) : base(500, c) { } }
class Note100Handler : NoteHandler { public Note100Handler(int c) : base(100, c) { } }

class CashDispenser
{
    private readonly object sync = new object();
    private readonly NoteHandler chain;

    public CashDispenser(NoteHandler chain) { this.chain = chain; }

    public bool CanDispense(long amount)
    {
        lock (sync)
        {
            return amount > 0 && amount % 100 == 0 && chain.Plan(amount, new Dictionary<int, int>());
        }
    }

    public Dictionary<int, int> Dispense(long amount)
    {
        lock (sync)
        {
            Dictionary<int, int> plan = new Dictionary<int, int>();
            if (!chain.Plan(amount, plan)) throw new InsufficientCashException();
            chain.Commit(plan);                             // deduct cassettes atomically
            return plan;                                    // e.g. {2000=1, 500=3}
        }
    }

    public static string Format(Dictionary<int, int> notes)
    {
        return "{" + string.Join(", ", notes.OrderByDescending(n => n.Key).Select(n => n.Key + "=" + n.Value)) + "}";
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sort"
	"strings"
	"sync"
	"time"
)

type ATMState interface {
	InsertCard(atm *ATM, card *Card) error
	EnterPin(atm *ATM, pin string) error
	Withdraw(atm *ATM, amount int64) error
	CheckBalance(atm *ATM) error
	EjectCard(atm *ATM) error
}

type BankService interface {
	VerifyPin(card *Card, pin string) bool
	GetBalance(accountID string) int64
	Debit(accountID string, amount int64) error // atomic, returns an error on failure
	Credit(accountID string, amount int64)
}

var (
	ErrCardExpired         = errors.New("card expired")
	ErrCardBlocked         = errors.New("card blocked")
	ErrInsufficientBalance = errors.New("insufficient balance")
	ErrDailyLimitExceeded  = errors.New("daily limit exceeded")
	ErrInsufficientCash    = errors.New("insufficient cash")
)

type InvalidPinError struct {
	AttemptsLeft int
}

func (e *InvalidPinError) Error() string { return fmt.Sprintf("%d attempts left", e.AttemptsLeft) }

type InvalidAmountError struct {
	Amount int64
}

func (e *InvalidAmountError) Error() string { return fmt.Sprintf("invalid amount %d", e.Amount) }

type Card struct {
	cardNumber string
	accountID  string
	expiry     time.Time
}

func NewCard(cardNumber, accountID string, expiry time.Time) *Card {
	return &Card{cardNumber: cardNumber, accountID: accountID, expiry: expiry}
}

func (c *Card) CardNumber() string { return c.cardNumber }
func (c *Card) AccountID() string  { return c.accountID }
func (c *Card) IsExpired() bool    { return c.expiry.Before(time.Now()) }

type Account struct {
	accountID string
	balance   int64 // whole rupees
	dailyUsed int64
}

func NewAccount(accountID string, balance int64) *Account {
	return &Account{accountID: accountID, balance: balance}
}

func (a *Account) AccountID() string    { return a.accountID }
func (a *Account) Balance() int64       { return a.balance }
func (a *Account) DailyUsed() int64     { return a.dailyUsed }
func (a *Account) setBalance(b int64)   { a.balance = b }
func (a *Account) setDailyUsed(d int64) { a.dailyUsed = d }

const DailyLimit int64 = 25000

type InMemoryBankService struct {
	mu       sync.Mutex
	accounts map[string]*Account
	pins     map[string]string
}

func NewInMemoryBankService() *InMemoryBankService {
	return &InMemoryBankService{accounts: map[string]*Account{}, pins: map[string]string{}}
}

func (b *InMemoryBankService) AddAccount(acc *Account, cardNumber, pin string) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.accounts[acc.AccountID()] = acc
	b.pins[cardNumber] = pin
}

func (b *InMemoryBankService) VerifyPin(card *Card, pin string) bool {
	b.mu.Lock()
	defer b.mu.Unlock()
	stored, ok := b.pins[card.CardNumber()]
	return ok && stored == pin
}

func (b *InMemoryBankService) GetBalance(accountID string) int64 {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.accounts[accountID].Balance()
}

func (b *InMemoryBankService) Debit(accountID string, amount int64) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	if acc.Balance() < amount {
		return ErrInsufficientBalance
	}
	if acc.DailyUsed()+amount > DailyLimit {
		return ErrDailyLimitExceeded
	}
	acc.setBalance(acc.Balance() - amount) // atomic check and change
	acc.setDailyUsed(acc.DailyUsed() + amount)
	return nil
}

func (b *InMemoryBankService) Credit(accountID string, amount int64) {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	acc.setBalance(acc.Balance() + amount)
}

type NoteHandler struct {
	noteValue int
	count     int
	next      *NoteHandler
}

func newNoteHandler(noteValue, count int) *NoteHandler {
	return &NoteHandler{noteValue: noteValue, count: count}
}

func NewNote2000Handler(c int) *NoteHandler { return newNoteHandler(2000, c) }
func NewNote500Handler(c int) *NoteHandler  { return newNoteHandler(500, c) }
func NewNote100Handler(c int) *NoteHandler  { return newNoteHandler(100, c) }

func (h *NoteHandler) LinkNext(next *NoteHandler) *NoteHandler {
	h.next = next
	return next
}

func (h *NoteHandler) Refill(more int) { h.count += more }

func min64(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

// plan without committing: how many of each note would we give?
func (h *NoteHandler) Plan(amount int64, out map[int]int) bool {
	use := int(min64(amount/int64(h.noteValue), int64(h.count)))
	if use > 0 {
		out[h.noteValue] = use
	}
	remaining := amount - int64(use)*int64(h.noteValue)
	if remaining == 0 {
		return true
	}
	if h.next != nil {
		return h.next.Plan(remaining, out)
	}
	return false // chain cannot cover it
}

func (h *NoteHandler) Commit(plan map[int]int) {
	h.count -= plan[h.noteValue] // deduct this cassette
	if h.next != nil {
		h.next.Commit(plan)
	}
}

type CashDispenser struct {
	mu    sync.Mutex
	chain *NoteHandler
}

func NewCashDispenser(chain *NoteHandler) *CashDispenser {
	return &CashDispenser{chain: chain}
}

func (d *CashDispenser) CanDispense(amount int64) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	return amount > 0 && amount%100 == 0 && d.chain.Plan(amount, map[int]int{})
}

func (d *CashDispenser) Dispense(amount int64) (map[int]int, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan := map[int]int{}
	if !d.chain.Plan(amount, plan) {
		return nil, ErrInsufficientCash
	}
	d.chain.Commit(plan) // deduct cassettes atomically
	return plan, nil     // e.g. {2000=1, 500=3}
}

func formatNotes(notes map[int]int) string {
	keys := make([]int, 0, len(notes))
	for k := range notes {
		keys = append(keys, k)
	}
	sort.Sort(sort.Reverse(sort.IntSlice(keys)))
	parts := make([]string, len(keys))
	for i, k := range keys {
		parts[i] = fmt.Sprintf("%d=%d", k, notes[k])
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

type IdleState struct{}

func (s *IdleState) InsertCard(atm *ATM, card *Card) error {
	if card.IsExpired() {
		return ErrCardExpired
	}
	atm.setCard(card)
	atm.setState(&CardInsertedState{})
	return nil
}
func (s *IdleState) EnterPin(atm *ATM, pin string) error { return errors.New("Insert a card first") }
func (s *IdleState) Withdraw(atm *ATM, amount int64) error {
	return errors.New("Insert a card first")
}
func (s *IdleState) CheckBalance(atm *ATM) error { return errors.New("Insert a card first") }
func (s *IdleState) EjectCard(atm *ATM) error    { return errors.New("No card inside") }

type CardInsertedState struct {
	attempts int
}

func (s *CardInsertedState) InsertCard(atm *ATM, card *Card) error {
	return errors.New("A card is already inside")
}
func (s *CardInsertedState) EnterPin(atm *ATM, pin string) error {
	if atm.Bank().VerifyPin(atm.Card(), pin) {
		atm.setState(&AuthenticatedState{})
		return nil
	}
	s.attempts++
	if s.attempts >= 3 { // retain the card, protect the account
		atm.retainCard()
		atm.setState(&IdleState{})
		return ErrCardBlocked
	}
	return &InvalidPinError{AttemptsLeft: 3 - s.attempts}
}
func (s *CardInsertedState) Withdraw(atm *ATM, amount int64) error {
	return errors.New("Enter your PIN first")
}
func (s *CardInsertedState) CheckBalance(atm *ATM) error { return errors.New("Enter your PIN first") }
func (s *CardInsertedState) EjectCard(atm *ATM) error {
	atm.returnCard()
	atm.setState(&IdleState{})
	return nil
}

type AuthenticatedState struct{}

func (s *AuthenticatedState) InsertCard(atm *ATM, card *Card) error {
	return errors.New("Session in progress")
}
func (s *AuthenticatedState) EnterPin(atm *ATM, pin string) error {
	return errors.New("Already authenticated")
}
func (s *AuthenticatedState) Withdraw(atm *ATM, amount int64) error {
	if amount <= 0 || amount%100 != 0 {
		return &InvalidAmountError{Amount: amount}
	}
	if !atm.Dispenser().CanDispense(amount) { // cash first, bank second
		return ErrInsufficientCash
	}
	if err := atm.Bank().Debit(atm.Card().AccountID(), amount); err != nil {
		return err
	}
	atm.setPendingAmount(amount)
	atm.setState(&DispensingState{})
	return atm.dispense() // continue immediately
}
func (s *AuthenticatedState) CheckBalance(atm *ATM) error {
	bal := atm.Bank().GetBalance(atm.Card().AccountID())
	atm.display(fmt.Sprintf("Balance: %d", bal))
	return nil
}
func (s *AuthenticatedState) EjectCard(atm *ATM) error {
	atm.returnCard()
	atm.setState(&IdleState{})
	return nil
}

type DispensingState struct{}

func (s *DispensingState) InsertCard(atm *ATM, card *Card) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) EnterPin(atm *ATM, pin string) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) Withdraw(atm *ATM, amount int64) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) CheckBalance(atm *ATM) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) EjectCard(atm *ATM) error {
	notes, err := atm.Dispenser().Dispense(atm.PendingAmount())
	if err != nil {
		return err
	}
	atm.display("Dispensed: " + formatNotes(notes))
	atm.returnCard()
	atm.setState(&IdleState{})
	return nil
}

type ATM struct {
	state         ATMState
	bank          BankService
	dispenser     *CashDispenser
	card          *Card
	pendingAmount int64
}

func NewATM(bank BankService, dispenser *CashDispenser) *ATM {
	return &ATM{state: &IdleState{}, bank: bank, dispenser: dispenser}
}

// customer facing, all delegated to the current state
func (a *ATM) InsertCard(c *Card) error    { return a.state.InsertCard(a, c) }
func (a *ATM) EnterPin(pin string) error   { return a.state.EnterPin(a, pin) }
func (a *ATM) Withdraw(amount int64) error { return a.state.Withdraw(a, amount) }
func (a *ATM) CheckBalance() error         { return a.state.CheckBalance(a) }
func (a *ATM) EjectCard() error            { return a.state.EjectCard(a) }
func (a *ATM) dispense() error             { return a.state.EjectCard(a) } // DispensingState completes here

// callbacks used by states
func (a *ATM) setState(s ATMState)           { a.state = s }
func (a *ATM) setCard(c *Card)               { a.card = c }
func (a *ATM) Card() *Card                   { return a.card }
func (a *ATM) Bank() BankService             { return a.bank }
func (a *ATM) Dispenser() *CashDispenser     { return a.dispenser }
func (a *ATM) setPendingAmount(amount int64) { a.pendingAmount = amount }
func (a *ATM) PendingAmount() int64          { return a.pendingAmount }
func (a *ATM) returnCard() {
	a.display("Card returned")
	a.card = nil
	a.pendingAmount = 0
}
func (a *ATM) retainCard() {
	a.display("Card retained")
	a.card = nil
	a.pendingAmount = 0
}
func (a *ATM) display(msg string) { fmt.Println(msg) }

func attempt(err error) {
	if err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}

func main() {
	bank := NewInMemoryBankService()
	bank.AddAccount(NewAccount("ACC-1", 10000), "CARD-1", "1234")

	chain := NewNote2000Handler(10)
	chain.LinkNext(NewNote500Handler(20)).LinkNext(NewNote100Handler(50))
	atm := NewATM(bank, NewCashDispenser(chain))
	card := NewCard("CARD-1", "ACC-1", time.Now().AddDate(2, 0, 0))

	attempt(atm.EnterPin("1234"))
	attempt(atm.InsertCard(card))
	attempt(atm.Withdraw(500))
	attempt(atm.EnterPin("0000"))
	attempt(atm.EnterPin("1234"))
	attempt(atm.CheckBalance())
	attempt(atm.Withdraw(250))
	attempt(atm.Withdraw(3500))

	attempt(atm.InsertCard(card))
	attempt(atm.EnterPin("1234"))
	attempt(atm.Withdraw(40000))
	attempt(atm.CheckBalance())
	attempt(atm.EjectCard())

	attempt(atm.InsertCard(card))
	attempt(atm.EnterPin("9999"))
	attempt(atm.EnterPin("9999"))
	attempt(atm.EnterPin("9999"))
	attempt(atm.EjectCard())
}

```

### 23.4 The ATM facade and demo

**java**

```java
import java.time.LocalDate;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public class Main {
    public static void main(String[] args) {
        InMemoryBankService bank = new InMemoryBankService();
        bank.addAccount(new Account("ACC-1", 10_000), "CARD-1", "1234");

        NoteHandler chain = new Note2000Handler(10);
        chain.linkNext(new Note500Handler(20)).linkNext(new Note100Handler(50));
        ATM atm = new ATM(bank, new CashDispenser(chain));

        Card card = new Card("CARD-1", "ACC-1", LocalDate.now().plusYears(2));
        atm.insertCard(card);        // Idle -> CardInserted
        atm.enterPin("1234");        // CardInserted -> Authenticated
        atm.withdraw(3500);          // cash check, debit, Dispensing -> Idle
        // prints: Dispensed: {2000=1, 500=3}, Card returned
    }
}

class ATM {
    private ATMState state = new IdleState();
    private final BankService bank;
    private final CashDispenser dispenser;
    private Card card;
    private long pendingAmount;

    public ATM(BankService bank, CashDispenser dispenser) {
        this.bank = bank; this.dispenser = dispenser;
    }

    // customer facing, all delegated to the current state
    public void insertCard(Card c) { state.insertCard(this, c); }
    public void enterPin(String pin) { state.enterPin(this, pin); }
    public void withdraw(long amount) { state.withdraw(this, amount); }
    public void checkBalance() { state.checkBalance(this); }
    public void ejectCard() { state.ejectCard(this); }
    void dispense() { state.ejectCard(this); }          // DispensingState completes here

    // callbacks used by states
    void setState(ATMState s) { this.state = s; }
    void setCard(Card c) { this.card = c; }
    Card getCard() { return card; }
    BankService getBank() { return bank; }
    CashDispenser getDispenser() { return dispenser; }
    void setPendingAmount(long a) { pendingAmount = a; }
    long getPendingAmount() { return pendingAmount; }
    void returnCard() { display("Card returned"); card = null; pendingAmount = 0; }
    void retainCard() { display("Card retained"); card = null; pendingAmount = 0; }
    void display(String msg) { System.out.println(msg); }
}

class IdleState implements ATMState {
    public void insertCard(ATM atm, Card card) {
        if (card.isExpired()) throw new CardExpiredException();
        atm.setCard(card);
        atm.setState(new CardInsertedState());
    }
    public void enterPin(ATM atm, String pin) { throw new IllegalStateException("Insert a card first"); }
    public void withdraw(ATM atm, long amount) { throw new IllegalStateException("Insert a card first"); }
    public void checkBalance(ATM atm) { throw new IllegalStateException("Insert a card first"); }
    public void ejectCard(ATM atm) { throw new IllegalStateException("No card inside"); }
}

class CardInsertedState implements ATMState {
    private int attempts = 0;
    public void insertCard(ATM atm, Card card) { throw new IllegalStateException("A card is already inside"); }
    public void enterPin(ATM atm, String pin) {
        if (atm.getBank().verifyPin(atm.getCard(), pin)) {
            atm.setState(new AuthenticatedState());
            return;
        }
        attempts++;
        if (attempts >= 3) {                       // retain the card, protect the account
            atm.retainCard();
            atm.setState(new IdleState());
            throw new CardBlockedException();
        }
        throw new InvalidPinException(3 - attempts);
    }
    public void withdraw(ATM atm, long amount) { throw new IllegalStateException("Enter your PIN first"); }
    public void checkBalance(ATM atm) { throw new IllegalStateException("Enter your PIN first"); }
    public void ejectCard(ATM atm) { atm.returnCard(); atm.setState(new IdleState()); }
}

class AuthenticatedState implements ATMState {
    public void insertCard(ATM atm, Card card) { throw new IllegalStateException("Session in progress"); }
    public void enterPin(ATM atm, String pin) { throw new IllegalStateException("Already authenticated"); }
    public void withdraw(ATM atm, long amount) {
        if (amount <= 0 || amount % 100 != 0) throw new InvalidAmountException(amount);
        if (!atm.getDispenser().canDispense(amount))    // cash first, bank second
            throw new InsufficientCashException();
        atm.getBank().debit(atm.getCard().getAccountId(), amount);
        atm.setPendingAmount(amount);
        atm.setState(new DispensingState());
        atm.dispense();                                  // continue immediately
    }
    public void checkBalance(ATM atm) {
        long bal = atm.getBank().getBalance(atm.getCard().getAccountId());
        atm.display("Balance: " + bal);
    }
    public void ejectCard(ATM atm) { atm.returnCard(); atm.setState(new IdleState()); }
}

class DispensingState implements ATMState {
    public void insertCard(ATM atm, Card card) { throw new IllegalStateException("Dispensing in progress"); }
    public void enterPin(ATM atm, String pin) { throw new IllegalStateException("Dispensing in progress"); }
    public void withdraw(ATM atm, long amount) { throw new IllegalStateException("Dispensing in progress"); }
    public void checkBalance(ATM atm) { throw new IllegalStateException("Dispensing in progress"); }
    public void ejectCard(ATM atm) {
        Map<Integer, Integer> notes = atm.getDispenser().dispense(atm.getPendingAmount());
        atm.display("Dispensed: " + notes);
        atm.returnCard();
        atm.setState(new IdleState());
    }
}

interface ATMState {
    void insertCard(ATM atm, Card card);
    void enterPin(ATM atm, String pin);
    void withdraw(ATM atm, long amount);
    void checkBalance(ATM atm);
    void ejectCard(ATM atm);
}

interface BankService {
    boolean verifyPin(Card card, String pin);
    long getBalance(String accountId);
    void debit(String accountId, long amount);   // atomic, throws on failure
    void credit(String accountId, long amount);
}

class CardExpiredException extends RuntimeException {
    CardExpiredException() { super("card expired"); }
}

class CardBlockedException extends RuntimeException {
    CardBlockedException() { super("card blocked"); }
}

class InvalidPinException extends RuntimeException {
    InvalidPinException(int attemptsLeft) { super(attemptsLeft + " attempts left"); }
}

class InvalidAmountException extends RuntimeException {
    InvalidAmountException(long amount) { super("invalid amount " + amount); }
}

class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException() { super("insufficient balance"); }
}

class DailyLimitExceededException extends RuntimeException {
    DailyLimitExceededException() { super("daily limit exceeded"); }
}

class InsufficientCashException extends RuntimeException {
    InsufficientCashException() { super("insufficient cash"); }
}

final class Card {
    private final String cardNumber;
    private final String accountId;
    private final LocalDate expiry;

    public Card(String cardNumber, String accountId, LocalDate expiry) {
        this.cardNumber = cardNumber; this.accountId = accountId; this.expiry = expiry;
    }
    public String getCardNumber() { return cardNumber; }
    public String getAccountId() { return accountId; }
    public boolean isExpired() { return expiry.isBefore(LocalDate.now()); }
}

class Account {
    private final String accountId;
    private long balance;        // whole rupees
    private long dailyUsed;
    public Account(String accountId, long balance) {
        this.accountId = accountId; this.balance = balance;
    }
    public String getAccountId() { return accountId; }
    public long getBalance() { return balance; }
    public long getDailyUsed() { return dailyUsed; }
    void setBalance(long b) { balance = b; }
    void setDailyUsed(long d) { dailyUsed = d; }
}

class InMemoryBankService implements BankService {
    private static final long DAILY_LIMIT = 25_000;
    private final Map<String, Account> accounts = new ConcurrentHashMap<>();
    private final Map<String, String> pins = new ConcurrentHashMap<>();

    public void addAccount(Account acc, String cardNumber, String pin) {
        accounts.put(acc.getAccountId(), acc);
        pins.put(cardNumber, pin);
    }
    public boolean verifyPin(Card card, String pin) {
        return pin.equals(pins.get(card.getCardNumber()));
    }
    public long getBalance(String accountId) { return accounts.get(accountId).getBalance(); }

    public synchronized void debit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        if (acc.getBalance() < amount) throw new InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw new DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // atomic check and change
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
    public synchronized void credit(String accountId, long amount) {
        Account acc = accounts.get(accountId);
        acc.setBalance(acc.getBalance() + amount);
    }
}

abstract class NoteHandler {
    private final int noteValue;
    private int count;
    private NoteHandler next;

    protected NoteHandler(int noteValue, int count) {
        this.noteValue = noteValue; this.count = count;
    }
    public NoteHandler linkNext(NoteHandler next) { this.next = next; return next; }
    public void refill(int more) { count += more; }

    // plan without committing: how many of each note would we give?
    public boolean plan(long amount, Map<Integer, Integer> out) {
        int use = (int) Math.min(amount / noteValue, count);
        if (use > 0) out.put(noteValue, use);
        long remaining = amount - (long) use * noteValue;
        if (remaining == 0) return true;
        if (next != null) return next.plan(remaining, out);
        return false;                                   // chain cannot cover it
    }
    public void commit(Map<Integer, Integer> plan) {
        count -= plan.getOrDefault(noteValue, 0);       // deduct this cassette
        if (next != null) next.commit(plan);
    }
}

class Note2000Handler extends NoteHandler { public Note2000Handler(int c) { super(2000, c); } }
class Note500Handler  extends NoteHandler { public Note500Handler(int c)  { super(500, c); } }
class Note100Handler  extends NoteHandler { public Note100Handler(int c)  { super(100, c); } }

class CashDispenser {
    private final NoteHandler chain;
    public CashDispenser(NoteHandler chain) { this.chain = chain; }

    public synchronized boolean canDispense(long amount) {
        return amount > 0 && amount % 100 == 0 && chain.plan(amount, new HashMap<>());
    }
    public synchronized Map<Integer, Integer> dispense(long amount) {
        Map<Integer, Integer> plan = new LinkedHashMap<>();
        if (!chain.plan(amount, plan)) throw new InsufficientCashException();
        chain.commit(plan);                             // deduct cassettes atomically
        return plan;                                    // e.g. {2000:1, 500:3}
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <chrono>
#include <functional>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>

class ATM;
class Card;

class CardExpiredException : public std::runtime_error {
public: CardExpiredException() : std::runtime_error("card expired") {}
};
class CardBlockedException : public std::runtime_error {
public: CardBlockedException() : std::runtime_error("card blocked") {}
};
class InvalidPinException : public std::runtime_error {
public: explicit InvalidPinException(int attemptsLeft) : std::runtime_error(std::to_string(attemptsLeft) + " attempts left") {}
};
class InvalidAmountException : public std::runtime_error {
public: explicit InvalidAmountException(long amount) : std::runtime_error("invalid amount " + std::to_string(amount)) {}
};
class InsufficientBalanceException : public std::runtime_error {
public: InsufficientBalanceException() : std::runtime_error("insufficient balance") {}
};
class DailyLimitExceededException : public std::runtime_error {
public: DailyLimitExceededException() : std::runtime_error("daily limit exceeded") {}
};
class InsufficientCashException : public std::runtime_error {
public: InsufficientCashException() : std::runtime_error("insufficient cash") {}
};

struct ATMState {
    virtual void insertCard(ATM& atm, const Card& card) = 0;
    virtual void enterPin(ATM& atm, const std::string& pin) = 0;
    virtual void withdraw(ATM& atm, long amount) = 0;
    virtual void checkBalance(ATM& atm) = 0;
    virtual void ejectCard(ATM& atm) = 0;
    virtual ~ATMState() = default;
};

struct BankService {
    virtual bool verifyPin(const Card& card, const std::string& pin) = 0;
    virtual long getBalance(const std::string& accountId) = 0;
    virtual void debit(const std::string& accountId, long amount) = 0;    // atomic, throws on failure
    virtual void credit(const std::string& accountId, long amount) = 0;
    virtual ~BankService() = default;
};

class Card {
public:
    Card(std::string cardNumber, std::string accountId, std::chrono::system_clock::time_point expiry)
        : cardNumber_(std::move(cardNumber)), accountId_(std::move(accountId)), expiry_(expiry) {}
    const std::string& getCardNumber() const { return cardNumber_; }
    const std::string& getAccountId() const { return accountId_; }
    bool isExpired() const { return expiry_ < std::chrono::system_clock::now(); }

private:
    std::string cardNumber_, accountId_;
    std::chrono::system_clock::time_point expiry_;
};

class Account {
public:
    Account(std::string accountId, long balance) : accountId_(std::move(accountId)), balance_(balance) {}
    const std::string& getAccountId() const { return accountId_; }
    long getBalance() const { return balance_; }
    long getDailyUsed() const { return dailyUsed_; }
    void setBalance(long b) { balance_ = b; }
    void setDailyUsed(long d) { dailyUsed_ = d; }

private:
    std::string accountId_;
    long balance_;
    long dailyUsed_ = 0;
};

class InMemoryBankService : public BankService {
public:
    static constexpr long DAILY_LIMIT = 25000;

    void addAccount(Account acc, const std::string& cardNumber, const std::string& pin) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::string id = acc.getAccountId();
        accounts_.emplace(id, std::move(acc));
        pins_[cardNumber] = pin;
    }
    bool verifyPin(const Card& card, const std::string& pin) override {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = pins_.find(card.getCardNumber());
        return it != pins_.end() && it->second == pin;
    }
    long getBalance(const std::string& accountId) override {
        std::lock_guard<std::mutex> lock(mutex_);
        return accounts_.at(accountId).getBalance();
    }

    void debit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        if (acc.getBalance() < amount) throw InsufficientBalanceException();
        if (acc.getDailyUsed() + amount > DAILY_LIMIT) throw DailyLimitExceededException();
        acc.setBalance(acc.getBalance() - amount);      // atomic check and change
        acc.setDailyUsed(acc.getDailyUsed() + amount);
    }
    void credit(const std::string& accountId, long amount) override {
        std::lock_guard<std::mutex> lock(mutex_);
        Account& acc = accounts_.at(accountId);
        acc.setBalance(acc.getBalance() + amount);
    }

private:
    std::map<std::string, Account> accounts_;
    std::map<std::string, std::string> pins_;
    std::mutex mutex_;
};

class NoteHandler {
public:
    NoteHandler(int noteValue, int count) : noteValue_(noteValue), count_(count) {}
    virtual ~NoteHandler() = default;

    NoteHandler* linkNext(NoteHandler* next) { next_ = next; return next; }
    void refill(int more) { count_ += more; }

    // plan without committing: how many of each note would we give?
    bool plan(long amount, std::map<int, int>& out) {
        int use = static_cast<int>(std::min<long>(amount / noteValue_, count_));
        if (use > 0) out[noteValue_] = use;
        long remaining = amount - static_cast<long>(use) * noteValue_;
        if (remaining == 0) return true;
        if (next_ != nullptr) return next_->plan(remaining, out);
        return false;                                    // chain cannot cover it
    }
    void commit(const std::map<int, int>& plan) {
        auto it = plan.find(noteValue_);
        count_ -= (it != plan.end() ? it->second : 0);   // deduct this cassette
        if (next_ != nullptr) next_->commit(plan);
    }

protected:
    int noteValue_;
    int count_;
    NoteHandler* next_ = nullptr;
};

class Note2000Handler : public NoteHandler { public: explicit Note2000Handler(int c) : NoteHandler(2000, c) {} };
class Note500Handler  : public NoteHandler { public: explicit Note500Handler(int c)  : NoteHandler(500, c)  {} };
class Note100Handler  : public NoteHandler { public: explicit Note100Handler(int c)  : NoteHandler(100, c)  {} };

class CashDispenser {
public:
    explicit CashDispenser(NoteHandler* chain) : chain_(chain) {}

    bool canDispense(long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::map<int, int> scratch;
        return amount > 0 && amount % 100 == 0 && chain_->plan(amount, scratch);
    }
    std::map<int, int> dispense(long amount) {
        std::lock_guard<std::mutex> lock(mutex_);
        std::map<int, int> plan;
        if (!chain_->plan(amount, plan)) throw InsufficientCashException();
        chain_->commit(plan);          // deduct cassettes atomically
        return plan;                    // e.g. {2000: 1, 500: 3}
    }

private:
    NoteHandler* chain_;
    std::mutex mutex_;
};

std::string formatNotes(const std::map<int, int>& notes) {
    std::string s = "{";
    for (auto it = notes.rbegin(); it != notes.rend(); ++it) {
        if (it != notes.rbegin()) s += ", ";
        s += std::to_string(it->first) + "=" + std::to_string(it->second);
    }
    return s + "}";
}

class IdleState : public ATMState {
public:
    void insertCard(ATM& atm, const Card& card) override;
    void enterPin(ATM&, const std::string&) override { throw std::runtime_error("Insert a card first"); }
    void withdraw(ATM&, long) override { throw std::runtime_error("Insert a card first"); }
    void checkBalance(ATM&) override { throw std::runtime_error("Insert a card first"); }
    void ejectCard(ATM&) override { throw std::runtime_error("No card inside"); }
};

class CardInsertedState : public ATMState {
public:
    void insertCard(ATM&, const Card&) override { throw std::runtime_error("A card is already inside"); }
    void enterPin(ATM& atm, const std::string& pin) override;
    void withdraw(ATM&, long) override { throw std::runtime_error("Enter your PIN first"); }
    void checkBalance(ATM&) override { throw std::runtime_error("Enter your PIN first"); }
    void ejectCard(ATM& atm) override;

private:
    int attempts_ = 0;
};

class AuthenticatedState : public ATMState {
public:
    void insertCard(ATM&, const Card&) override { throw std::runtime_error("Session in progress"); }
    void enterPin(ATM&, const std::string&) override { throw std::runtime_error("Already authenticated"); }
    void withdraw(ATM& atm, long amount) override;      // cash first, bank second
    void checkBalance(ATM& atm) override;
    void ejectCard(ATM& atm) override;
};

class DispensingState : public ATMState {
public:
    void insertCard(ATM&, const Card&) override { throw std::runtime_error("Dispensing in progress"); }
    void enterPin(ATM&, const std::string&) override { throw std::runtime_error("Dispensing in progress"); }
    void withdraw(ATM&, long) override { throw std::runtime_error("Dispensing in progress"); }
    void checkBalance(ATM&) override { throw std::runtime_error("Dispensing in progress"); }
    void ejectCard(ATM& atm) override;
};

class ATM {
public:
    ATM(BankService* bank, CashDispenser* dispenser)
        : state_(std::make_shared<IdleState>()), bank_(bank), dispenser_(dispenser) {}

    // customer facing, all delegated to the current state
    void insertCard(const Card& c) { auto s = state_; s->insertCard(*this, c); }
    void enterPin(const std::string& pin) { auto s = state_; s->enterPin(*this, pin); }
    void withdraw(long amount) { auto s = state_; s->withdraw(*this, amount); }
    void checkBalance() { auto s = state_; s->checkBalance(*this); }
    void ejectCard() { auto s = state_; s->ejectCard(*this); }
    void dispense() { auto s = state_; s->ejectCard(*this); }          // DispensingState completes here

    // callbacks used by states
    void setState(std::shared_ptr<ATMState> s) { state_ = std::move(s); }
    void setCard(const Card& c) { card_ = std::make_shared<Card>(c); }
    Card& getCard() { return *card_; }
    BankService& getBank() { return *bank_; }
    CashDispenser& getDispenser() { return *dispenser_; }
    void setPendingAmount(long a) { pendingAmount_ = a; }
    long getPendingAmount() const { return pendingAmount_; }
    void returnCard() { display("Card returned"); card_ = nullptr; pendingAmount_ = 0; }
    void retainCard() { display("Card retained"); card_ = nullptr; pendingAmount_ = 0; }
    void display(const std::string& msg) { std::cout << msg << "\n"; }

private:
    std::shared_ptr<ATMState> state_;
    BankService* bank_;
    CashDispenser* dispenser_;
    std::shared_ptr<Card> card_;
    long pendingAmount_ = 0;
};

void IdleState::insertCard(ATM& atm, const Card& card) {
    if (card.isExpired()) throw CardExpiredException();
    atm.setCard(card);
    atm.setState(std::make_shared<CardInsertedState>());
}
void CardInsertedState::enterPin(ATM& atm, const std::string& pin) {
    if (atm.getBank().verifyPin(atm.getCard(), pin)) { atm.setState(std::make_shared<AuthenticatedState>()); return; }
    attempts_++;
    if (attempts_ >= 3) { atm.retainCard(); atm.setState(std::make_shared<IdleState>()); throw CardBlockedException(); }
    throw InvalidPinException(3 - attempts_);
}
void CardInsertedState::ejectCard(ATM& atm) { atm.returnCard(); atm.setState(std::make_shared<IdleState>()); }

void AuthenticatedState::withdraw(ATM& atm, long amount) {
    if (amount <= 0 || amount % 100 != 0) throw InvalidAmountException(amount);
    if (!atm.getDispenser().canDispense(amount)) throw InsufficientCashException();
    atm.getBank().debit(atm.getCard().getAccountId(), amount);
    atm.setPendingAmount(amount);
    atm.setState(std::make_shared<DispensingState>());
    atm.dispense();
}
void AuthenticatedState::checkBalance(ATM& atm) {
    long bal = atm.getBank().getBalance(atm.getCard().getAccountId());
    atm.display("Balance: " + std::to_string(bal));
}
void AuthenticatedState::ejectCard(ATM& atm) { atm.returnCard(); atm.setState(std::make_shared<IdleState>()); }

void DispensingState::ejectCard(ATM& atm) {
    auto notes = atm.getDispenser().dispense(atm.getPendingAmount());
    atm.display("Dispensed: " + formatNotes(notes));
    atm.returnCard();
    atm.setState(std::make_shared<IdleState>());
}

int main() {
    InMemoryBankService bank;
    bank.addAccount(Account("ACC-1", 10000), "CARD-1", "1234");

    Note2000Handler n2000(10);
    Note500Handler n500(20);
    Note100Handler n100(50);
    n2000.linkNext(&n500)->linkNext(&n100);
    CashDispenser dispenser(&n2000);
    ATM atm(&bank, &dispenser);

    Card card("CARD-1", "ACC-1", std::chrono::system_clock::now() + std::chrono::hours(24 * 730));
    atm.insertCard(card);      // Idle -> CardInserted
    atm.enterPin("1234");      // CardInserted -> Authenticated
    atm.withdraw(3500);        // cash check, debit, Dispensing -> Idle
    return 0;
}

```

**python**

```python
import threading
from abc import ABC, abstractmethod
from datetime import date, timedelta
from typing import Dict, Optional


class ATMState(ABC):
    @abstractmethod
    def insert_card(self, atm: "ATM", card: "Card") -> None: ...
    @abstractmethod
    def enter_pin(self, atm: "ATM", pin: str) -> None: ...
    @abstractmethod
    def withdraw(self, atm: "ATM", amount: int) -> None: ...
    @abstractmethod
    def check_balance(self, atm: "ATM") -> None: ...
    @abstractmethod
    def eject_card(self, atm: "ATM") -> None: ...


class BankService(ABC):
    @abstractmethod
    def verify_pin(self, card: "Card", pin: str) -> bool: ...
    @abstractmethod
    def get_balance(self, account_id: str) -> int: ...
    @abstractmethod
    def debit(self, account_id: str, amount: int) -> None: ...   # atomic, raises on failure
    @abstractmethod
    def credit(self, account_id: str, amount: int) -> None: ...


class CardExpiredException(Exception):
    def __init__(self): super().__init__("card expired")


class CardBlockedException(Exception):
    def __init__(self): super().__init__("card blocked")


class InvalidPinException(Exception):
    def __init__(self, attempts_left: int): super().__init__(f"{attempts_left} attempts left")


class InvalidAmountException(Exception):
    def __init__(self, amount: int): super().__init__(f"invalid amount {amount}")


class InsufficientBalanceException(Exception):
    def __init__(self): super().__init__("insufficient balance")


class DailyLimitExceededException(Exception):
    def __init__(self): super().__init__("daily limit exceeded")


class InsufficientCashException(Exception):
    def __init__(self): super().__init__("insufficient cash")


class Card:
    def __init__(self, card_number: str, account_id: str, expiry: date):
        self._card_number = card_number
        self._account_id = account_id
        self._expiry = expiry

    def get_card_number(self) -> str: return self._card_number
    def get_account_id(self) -> str: return self._account_id
    def is_expired(self) -> bool: return self._expiry < date.today()


class Account:
    def __init__(self, account_id: str, balance: int):
        self._account_id = account_id
        self._balance = balance          # whole rupees
        self._daily_used = 0

    def get_account_id(self) -> str: return self._account_id
    def get_balance(self) -> int: return self._balance
    def get_daily_used(self) -> int: return self._daily_used
    def set_balance(self, b: int) -> None: self._balance = b
    def set_daily_used(self, d: int) -> None: self._daily_used = d


class InMemoryBankService(BankService):
    DAILY_LIMIT = 25_000

    def __init__(self):
        self._accounts: Dict[str, Account] = {}
        self._pins: Dict[str, str] = {}
        self._lock = threading.Lock()

    def add_account(self, acc: Account, card_number: str, pin: str) -> None:
        self._accounts[acc.get_account_id()] = acc
        self._pins[card_number] = pin

    def verify_pin(self, card: Card, pin: str) -> bool:
        return pin == self._pins.get(card.get_card_number())

    def get_balance(self, account_id: str) -> int:
        return self._accounts[account_id].get_balance()

    def debit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            if acc.get_balance() < amount:
                raise InsufficientBalanceException()
            if acc.get_daily_used() + amount > InMemoryBankService.DAILY_LIMIT:
                raise DailyLimitExceededException()
            acc.set_balance(acc.get_balance() - amount)      # atomic check and change
            acc.set_daily_used(acc.get_daily_used() + amount)

    def credit(self, account_id: str, amount: int) -> None:
        with self._lock:
            acc = self._accounts[account_id]
            acc.set_balance(acc.get_balance() + amount)


class NoteHandler:
    def __init__(self, note_value: int, count: int):
        self._note_value = note_value
        self._count = count
        self._next: Optional["NoteHandler"] = None

    def link_next(self, next_handler: "NoteHandler") -> "NoteHandler":
        self._next = next_handler
        return next_handler

    def refill(self, more: int) -> None:
        self._count += more

    # plan without committing: how many of each note would we give?
    def plan(self, amount: int, out: Dict[int, int]) -> bool:
        use = min(amount // self._note_value, self._count)
        if use > 0:
            out[self._note_value] = use
        remaining = amount - use * self._note_value
        if remaining == 0:
            return True
        if self._next is not None:
            return self._next.plan(remaining, out)
        return False                                   # chain cannot cover it

    def commit(self, plan: Dict[int, int]) -> None:
        self._count -= plan.get(self._note_value, 0)    # deduct this cassette
        if self._next is not None:
            self._next.commit(plan)


class Note2000Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(2000, count)


class Note500Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(500, count)


class Note100Handler(NoteHandler):
    def __init__(self, count: int): super().__init__(100, count)


class CashDispenser:
    def __init__(self, chain: NoteHandler):
        self._chain = chain
        self._lock = threading.Lock()

    def can_dispense(self, amount: int) -> bool:
        with self._lock:
            return amount > 0 and amount % 100 == 0 and self._chain.plan(amount, {})

    def dispense(self, amount: int) -> Dict[int, int]:
        with self._lock:
            plan: Dict[int, int] = {}
            if not self._chain.plan(amount, plan):
                raise InsufficientCashException()
            self._chain.commit(plan)         # deduct cassettes atomically
            return plan                       # e.g. {2000: 1, 500: 3}


def format_notes(notes: Dict[int, int]) -> str:
    return "{" + ", ".join(f"{k}={v}" for k, v in notes.items()) + "}"


class IdleState(ATMState):
    def insert_card(self, atm, card):
        if card.is_expired():
            raise CardExpiredException()
        atm.set_card(card)
        atm.set_state(CardInsertedState())

    def enter_pin(self, atm, pin): raise RuntimeError("Insert a card first")
    def withdraw(self, atm, amount): raise RuntimeError("Insert a card first")
    def check_balance(self, atm): raise RuntimeError("Insert a card first")
    def eject_card(self, atm): raise RuntimeError("No card inside")


class CardInsertedState(ATMState):
    def __init__(self):
        self._attempts = 0

    def insert_card(self, atm, card): raise RuntimeError("A card is already inside")

    def enter_pin(self, atm, pin):
        if atm.get_bank().verify_pin(atm.get_card(), pin):
            atm.set_state(AuthenticatedState())
            return
        self._attempts += 1
        if self._attempts >= 3:                # retain the card, protect the account
            atm.retain_card()
            atm.set_state(IdleState())
            raise CardBlockedException()
        raise InvalidPinException(3 - self._attempts)

    def withdraw(self, atm, amount): raise RuntimeError("Enter your PIN first")
    def check_balance(self, atm): raise RuntimeError("Enter your PIN first")
    def eject_card(self, atm):
        atm.return_card()
        atm.set_state(IdleState())


class AuthenticatedState(ATMState):
    def insert_card(self, atm, card): raise RuntimeError("Session in progress")
    def enter_pin(self, atm, pin): raise RuntimeError("Already authenticated")

    def withdraw(self, atm, amount):
        if amount <= 0 or amount % 100 != 0:
            raise InvalidAmountException(amount)
        if not atm.get_dispenser().can_dispense(amount):    # cash first, bank second
            raise InsufficientCashException()
        atm.get_bank().debit(atm.get_card().get_account_id(), amount)
        atm.set_pending_amount(amount)
        atm.set_state(DispensingState())
        atm.dispense()                                       # continue immediately

    def check_balance(self, atm):
        bal = atm.get_bank().get_balance(atm.get_card().get_account_id())
        atm.display(f"Balance: {bal}")

    def eject_card(self, atm):
        atm.return_card()
        atm.set_state(IdleState())


class DispensingState(ATMState):
    def insert_card(self, atm, card): raise RuntimeError("Dispensing in progress")
    def enter_pin(self, atm, pin): raise RuntimeError("Dispensing in progress")
    def withdraw(self, atm, amount): raise RuntimeError("Dispensing in progress")
    def check_balance(self, atm): raise RuntimeError("Dispensing in progress")

    def eject_card(self, atm):
        notes = atm.get_dispenser().dispense(atm.get_pending_amount())
        atm.display(f"Dispensed: {format_notes(notes)}")
        atm.return_card()
        atm.set_state(IdleState())


class ATM:
    def __init__(self, bank: "BankService", dispenser: "CashDispenser"):
        self._state: ATMState = IdleState()
        self._bank = bank
        self._dispenser = dispenser
        self._card: Optional[Card] = None
        self._pending_amount = 0

    # customer facing, all delegated to the current state
    def insert_card(self, c: "Card") -> None: self._state.insert_card(self, c)
    def enter_pin(self, pin: str) -> None: self._state.enter_pin(self, pin)
    def withdraw(self, amount: int) -> None: self._state.withdraw(self, amount)
    def check_balance(self) -> None: self._state.check_balance(self)
    def eject_card(self) -> None: self._state.eject_card(self)
    def dispense(self) -> None: self._state.eject_card(self)          # DispensingState completes here

    # callbacks used by states
    def set_state(self, s: ATMState) -> None: self._state = s
    def set_card(self, c: "Card") -> None: self._card = c
    def get_card(self) -> "Card": return self._card
    def get_bank(self) -> "BankService": return self._bank
    def get_dispenser(self) -> "CashDispenser": return self._dispenser
    def set_pending_amount(self, a: int) -> None: self._pending_amount = a
    def get_pending_amount(self) -> int: return self._pending_amount
    def return_card(self) -> None:
        self.display("Card returned")
        self._card = None
        self._pending_amount = 0
    def retain_card(self) -> None:
        self.display("Card retained")
        self._card = None
        self._pending_amount = 0
    def display(self, msg: str) -> None: print(msg)


if __name__ == "__main__":
    bank = InMemoryBankService()
    bank.add_account(Account("ACC-1", 10_000), "CARD-1", "1234")

    chain = Note2000Handler(10)
    chain.link_next(Note500Handler(20)).link_next(Note100Handler(50))
    atm = ATM(bank, CashDispenser(chain))

    card = Card("CARD-1", "ACC-1", date.today() + timedelta(days=730))
    atm.insert_card(card)         # Idle -> CardInserted
    atm.enter_pin("1234")         # CardInserted -> Authenticated
    atm.withdraw(3500)            # cash check, debit, Dispensing -> Idle
    # prints: Dispensed: {2000=1, 500=3}, Card returned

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
        InMemoryBankService bank = new InMemoryBankService();
        bank.AddAccount(new Account("ACC-1", 10000), "CARD-1", "1234");

        NoteHandler chain = new Note2000Handler(10);
        chain.LinkNext(new Note500Handler(20)).LinkNext(new Note100Handler(50));
        ATM atm = new ATM(bank, new CashDispenser(chain));

        Card card = new Card("CARD-1", "ACC-1", DateTime.Today.AddYears(2));
        atm.InsertCard(card);        // Idle -> CardInserted
        atm.EnterPin("1234");        // CardInserted -> Authenticated
        atm.Withdraw(3500);          // cash check, debit, Dispensing -> Idle
        // prints: Dispensed: {2000=1, 500=3}, Card returned
    }
}

class ATM
{
    private ATMState state = new IdleState();
    private readonly BankService bank;
    private readonly CashDispenser dispenser;
    private Card card;

    public ATM(BankService bank, CashDispenser dispenser)
    {
        this.bank = bank;
        this.dispenser = dispenser;
    }

    // customer facing, all delegated to the current state
    public void InsertCard(Card c) { state.InsertCard(this, c); }
    public void EnterPin(string pin) { state.EnterPin(this, pin); }
    public void Withdraw(long amount) { state.Withdraw(this, amount); }
    public void CheckBalance() { state.CheckBalance(this); }
    public void EjectCard() { state.EjectCard(this); }
    internal void Dispense() { state.EjectCard(this); }          // DispensingState completes here

    // callbacks used by states
    internal void SetState(ATMState s) { state = s; }
    internal void SetCard(Card c) { card = c; }
    internal Card Card { get { return card; } }
    internal BankService Bank { get { return bank; } }
    internal CashDispenser Dispenser { get { return dispenser; } }
    internal long PendingAmount { get; set; }
    internal void ReturnCard() { Display("Card returned"); card = null; PendingAmount = 0; }
    internal void RetainCard() { Display("Card retained"); card = null; PendingAmount = 0; }
    internal void Display(string msg) { Console.WriteLine(msg); }
}

class IdleState : ATMState
{
    public void InsertCard(ATM atm, Card card)
    {
        if (card.IsExpired()) throw new CardExpiredException();
        atm.SetCard(card);
        atm.SetState(new CardInsertedState());
    }
    public void EnterPin(ATM atm, string pin) { throw new InvalidOperationException("Insert a card first"); }
    public void Withdraw(ATM atm, long amount) { throw new InvalidOperationException("Insert a card first"); }
    public void CheckBalance(ATM atm) { throw new InvalidOperationException("Insert a card first"); }
    public void EjectCard(ATM atm) { throw new InvalidOperationException("No card inside"); }
}

class CardInsertedState : ATMState
{
    private int attempts = 0;
    public void InsertCard(ATM atm, Card card) { throw new InvalidOperationException("A card is already inside"); }
    public void EnterPin(ATM atm, string pin)
    {
        if (atm.Bank.VerifyPin(atm.Card, pin))
        {
            atm.SetState(new AuthenticatedState());
            return;
        }
        attempts++;
        if (attempts >= 3)                         // retain the card, protect the account
        {
            atm.RetainCard();
            atm.SetState(new IdleState());
            throw new CardBlockedException();
        }
        throw new InvalidPinException(3 - attempts);
    }
    public void Withdraw(ATM atm, long amount) { throw new InvalidOperationException("Enter your PIN first"); }
    public void CheckBalance(ATM atm) { throw new InvalidOperationException("Enter your PIN first"); }
    public void EjectCard(ATM atm) { atm.ReturnCard(); atm.SetState(new IdleState()); }
}

class AuthenticatedState : ATMState
{
    public void InsertCard(ATM atm, Card card) { throw new InvalidOperationException("Session in progress"); }
    public void EnterPin(ATM atm, string pin) { throw new InvalidOperationException("Already authenticated"); }
    public void Withdraw(ATM atm, long amount)
    {
        if (amount <= 0 || amount % 100 != 0) throw new InvalidAmountException(amount);
        if (!atm.Dispenser.CanDispense(amount))          // cash first, bank second
            throw new InsufficientCashException();
        atm.Bank.Debit(atm.Card.AccountId, amount);
        atm.PendingAmount = amount;
        atm.SetState(new DispensingState());
        atm.Dispense();                                  // continue immediately
    }
    public void CheckBalance(ATM atm)
    {
        long bal = atm.Bank.GetBalance(atm.Card.AccountId);
        atm.Display("Balance: " + bal);
    }
    public void EjectCard(ATM atm) { atm.ReturnCard(); atm.SetState(new IdleState()); }
}

class DispensingState : ATMState
{
    public void InsertCard(ATM atm, Card card) { throw new InvalidOperationException("Dispensing in progress"); }
    public void EnterPin(ATM atm, string pin) { throw new InvalidOperationException("Dispensing in progress"); }
    public void Withdraw(ATM atm, long amount) { throw new InvalidOperationException("Dispensing in progress"); }
    public void CheckBalance(ATM atm) { throw new InvalidOperationException("Dispensing in progress"); }
    public void EjectCard(ATM atm)
    {
        Dictionary<int, int> notes = atm.Dispenser.Dispense(atm.PendingAmount);
        atm.Display("Dispensed: " + CashDispenser.Format(notes));
        atm.ReturnCard();
        atm.SetState(new IdleState());
    }
}

interface ATMState
{
    void InsertCard(ATM atm, Card card);
    void EnterPin(ATM atm, string pin);
    void Withdraw(ATM atm, long amount);
    void CheckBalance(ATM atm);
    void EjectCard(ATM atm);
}

interface BankService
{
    bool VerifyPin(Card card, string pin);
    long GetBalance(string accountId);
    void Debit(string accountId, long amount);   // atomic, throws on failure
    void Credit(string accountId, long amount);
}

class CardExpiredException : Exception
{
    public CardExpiredException() : base("card expired") { }
}

class CardBlockedException : Exception
{
    public CardBlockedException() : base("card blocked") { }
}

class InvalidPinException : Exception
{
    public InvalidPinException(int attemptsLeft) : base(attemptsLeft + " attempts left") { }
}

class InvalidAmountException : Exception
{
    public InvalidAmountException(long amount) : base("invalid amount " + amount) { }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException() : base("insufficient balance") { }
}

class DailyLimitExceededException : Exception
{
    public DailyLimitExceededException() : base("daily limit exceeded") { }
}

class InsufficientCashException : Exception
{
    public InsufficientCashException() : base("insufficient cash") { }
}

sealed class Card
{
    private readonly string cardNumber;
    private readonly string accountId;
    private readonly DateTime expiry;

    public Card(string cardNumber, string accountId, DateTime expiry)
    {
        this.cardNumber = cardNumber;
        this.accountId = accountId;
        this.expiry = expiry;
    }

    public string CardNumber { get { return cardNumber; } }
    public string AccountId { get { return accountId; } }
    public bool IsExpired() { return expiry < DateTime.Today; }
}

class Account
{
    private readonly string accountId;

    public Account(string accountId, long balance)
    {
        this.accountId = accountId;
        Balance = balance;
    }

    public string AccountId { get { return accountId; } }
    public long Balance { get; internal set; }        // whole rupees
    public long DailyUsed { get; internal set; }
}

class InMemoryBankService : BankService
{
    private const long DailyLimit = 25000;
    private readonly object sync = new object();
    private readonly Dictionary<string, Account> accounts = new Dictionary<string, Account>();
    private readonly Dictionary<string, string> pins = new Dictionary<string, string>();

    public void AddAccount(Account acc, string cardNumber, string pin)
    {
        lock (sync)
        {
            accounts[acc.AccountId] = acc;
            pins[cardNumber] = pin;
        }
    }

    public bool VerifyPin(Card card, string pin)
    {
        lock (sync)
        {
            string stored;
            return pins.TryGetValue(card.CardNumber, out stored) && stored == pin;
        }
    }

    public long GetBalance(string accountId)
    {
        lock (sync) { return accounts[accountId].Balance; }
    }

    public void Debit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            if (acc.Balance < amount) throw new InsufficientBalanceException();
            if (acc.DailyUsed + amount > DailyLimit) throw new DailyLimitExceededException();
            acc.Balance = acc.Balance - amount;      // atomic check and change
            acc.DailyUsed = acc.DailyUsed + amount;
        }
    }

    public void Credit(string accountId, long amount)
    {
        lock (sync)
        {
            Account acc = accounts[accountId];
            acc.Balance = acc.Balance + amount;
        }
    }
}

abstract class NoteHandler
{
    private readonly int noteValue;
    private int count;
    private NoteHandler next;

    protected NoteHandler(int noteValue, int count)
    {
        this.noteValue = noteValue;
        this.count = count;
    }

    public NoteHandler LinkNext(NoteHandler next)
    {
        this.next = next;
        return next;
    }

    public void Refill(int more) { count += more; }

    // plan without committing: how many of each note would we give?
    public bool Plan(long amount, Dictionary<int, int> output)
    {
        int use = (int)Math.Min(amount / noteValue, (long)count);
        if (use > 0) output[noteValue] = use;
        long remaining = amount - (long)use * noteValue;
        if (remaining == 0) return true;
        if (next != null) return next.Plan(remaining, output);
        return false;                                   // chain cannot cover it
    }

    public void Commit(Dictionary<int, int> plan)
    {
        int used;
        if (plan.TryGetValue(noteValue, out used)) count -= used;    // deduct this cassette
        if (next != null) next.Commit(plan);
    }
}

class Note2000Handler : NoteHandler { public Note2000Handler(int c) : base(2000, c) { } }
class Note500Handler : NoteHandler { public Note500Handler(int c) : base(500, c) { } }
class Note100Handler : NoteHandler { public Note100Handler(int c) : base(100, c) { } }

class CashDispenser
{
    private readonly object sync = new object();
    private readonly NoteHandler chain;

    public CashDispenser(NoteHandler chain) { this.chain = chain; }

    public bool CanDispense(long amount)
    {
        lock (sync)
        {
            return amount > 0 && amount % 100 == 0 && chain.Plan(amount, new Dictionary<int, int>());
        }
    }

    public Dictionary<int, int> Dispense(long amount)
    {
        lock (sync)
        {
            Dictionary<int, int> plan = new Dictionary<int, int>();
            if (!chain.Plan(amount, plan)) throw new InsufficientCashException();
            chain.Commit(plan);                             // deduct cassettes atomically
            return plan;                                    // e.g. {2000=1, 500=3}
        }
    }

    public static string Format(Dictionary<int, int> notes)
    {
        return "{" + string.Join(", ", notes.OrderByDescending(n => n.Key).Select(n => n.Key + "=" + n.Value)) + "}";
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sort"
	"strings"
	"sync"
	"time"
)

func main() {
	bank := NewInMemoryBankService()
	bank.AddAccount(NewAccount("ACC-1", 10000), "CARD-1", "1234")

	chain := NewNote2000Handler(10)
	chain.LinkNext(NewNote500Handler(20)).LinkNext(NewNote100Handler(50))
	atm := NewATM(bank, NewCashDispenser(chain))

	card := NewCard("CARD-1", "ACC-1", time.Now().AddDate(2, 0, 0))
	steps := []error{
		atm.InsertCard(card), // Idle -> CardInserted
		atm.EnterPin("1234"), // CardInserted -> Authenticated
		atm.Withdraw(3500),   // cash check, debit, Dispensing -> Idle
	}
	for _, err := range steps {
		if err != nil {
			fmt.Println("Error: " + err.Error())
		}
	}
	// prints: Dispensed: {2000=1, 500=3}, Card returned
}

type ATM struct {
	state         ATMState
	bank          BankService
	dispenser     *CashDispenser
	card          *Card
	pendingAmount int64
}

func NewATM(bank BankService, dispenser *CashDispenser) *ATM {
	return &ATM{state: &IdleState{}, bank: bank, dispenser: dispenser}
}

// customer facing, all delegated to the current state
func (a *ATM) InsertCard(c *Card) error    { return a.state.InsertCard(a, c) }
func (a *ATM) EnterPin(pin string) error   { return a.state.EnterPin(a, pin) }
func (a *ATM) Withdraw(amount int64) error { return a.state.Withdraw(a, amount) }
func (a *ATM) CheckBalance() error         { return a.state.CheckBalance(a) }
func (a *ATM) EjectCard() error            { return a.state.EjectCard(a) }
func (a *ATM) dispense() error             { return a.state.EjectCard(a) } // DispensingState completes here

// callbacks used by states
func (a *ATM) setState(s ATMState)           { a.state = s }
func (a *ATM) setCard(c *Card)               { a.card = c }
func (a *ATM) Card() *Card                   { return a.card }
func (a *ATM) Bank() BankService             { return a.bank }
func (a *ATM) Dispenser() *CashDispenser     { return a.dispenser }
func (a *ATM) setPendingAmount(amount int64) { a.pendingAmount = amount }
func (a *ATM) PendingAmount() int64          { return a.pendingAmount }
func (a *ATM) returnCard() {
	a.display("Card returned")
	a.card = nil
	a.pendingAmount = 0
}
func (a *ATM) retainCard() {
	a.display("Card retained")
	a.card = nil
	a.pendingAmount = 0
}
func (a *ATM) display(msg string) { fmt.Println(msg) }

type IdleState struct{}

func (s *IdleState) InsertCard(atm *ATM, card *Card) error {
	if card.IsExpired() {
		return ErrCardExpired
	}
	atm.setCard(card)
	atm.setState(&CardInsertedState{})
	return nil
}
func (s *IdleState) EnterPin(atm *ATM, pin string) error { return errors.New("Insert a card first") }
func (s *IdleState) Withdraw(atm *ATM, amount int64) error {
	return errors.New("Insert a card first")
}
func (s *IdleState) CheckBalance(atm *ATM) error { return errors.New("Insert a card first") }
func (s *IdleState) EjectCard(atm *ATM) error    { return errors.New("No card inside") }

type CardInsertedState struct {
	attempts int
}

func (s *CardInsertedState) InsertCard(atm *ATM, card *Card) error {
	return errors.New("A card is already inside")
}
func (s *CardInsertedState) EnterPin(atm *ATM, pin string) error {
	if atm.Bank().VerifyPin(atm.Card(), pin) {
		atm.setState(&AuthenticatedState{})
		return nil
	}
	s.attempts++
	if s.attempts >= 3 { // retain the card, protect the account
		atm.retainCard()
		atm.setState(&IdleState{})
		return ErrCardBlocked
	}
	return &InvalidPinError{AttemptsLeft: 3 - s.attempts}
}
func (s *CardInsertedState) Withdraw(atm *ATM, amount int64) error {
	return errors.New("Enter your PIN first")
}
func (s *CardInsertedState) CheckBalance(atm *ATM) error { return errors.New("Enter your PIN first") }
func (s *CardInsertedState) EjectCard(atm *ATM) error {
	atm.returnCard()
	atm.setState(&IdleState{})
	return nil
}

type AuthenticatedState struct{}

func (s *AuthenticatedState) InsertCard(atm *ATM, card *Card) error {
	return errors.New("Session in progress")
}
func (s *AuthenticatedState) EnterPin(atm *ATM, pin string) error {
	return errors.New("Already authenticated")
}
func (s *AuthenticatedState) Withdraw(atm *ATM, amount int64) error {
	if amount <= 0 || amount%100 != 0 {
		return &InvalidAmountError{Amount: amount}
	}
	if !atm.Dispenser().CanDispense(amount) { // cash first, bank second
		return ErrInsufficientCash
	}
	if err := atm.Bank().Debit(atm.Card().AccountID(), amount); err != nil {
		return err
	}
	atm.setPendingAmount(amount)
	atm.setState(&DispensingState{})
	return atm.dispense() // continue immediately
}
func (s *AuthenticatedState) CheckBalance(atm *ATM) error {
	bal := atm.Bank().GetBalance(atm.Card().AccountID())
	atm.display(fmt.Sprintf("Balance: %d", bal))
	return nil
}
func (s *AuthenticatedState) EjectCard(atm *ATM) error {
	atm.returnCard()
	atm.setState(&IdleState{})
	return nil
}

type DispensingState struct{}

func (s *DispensingState) InsertCard(atm *ATM, card *Card) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) EnterPin(atm *ATM, pin string) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) Withdraw(atm *ATM, amount int64) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) CheckBalance(atm *ATM) error {
	return errors.New("Dispensing in progress")
}
func (s *DispensingState) EjectCard(atm *ATM) error {
	notes, err := atm.Dispenser().Dispense(atm.PendingAmount())
	if err != nil {
		return err
	}
	atm.display("Dispensed: " + formatNotes(notes))
	atm.returnCard()
	atm.setState(&IdleState{})
	return nil
}

type ATMState interface {
	InsertCard(atm *ATM, card *Card) error
	EnterPin(atm *ATM, pin string) error
	Withdraw(atm *ATM, amount int64) error
	CheckBalance(atm *ATM) error
	EjectCard(atm *ATM) error
}

type BankService interface {
	VerifyPin(card *Card, pin string) bool
	GetBalance(accountID string) int64
	Debit(accountID string, amount int64) error // atomic, returns an error on failure
	Credit(accountID string, amount int64)
}

var (
	ErrCardExpired         = errors.New("card expired")
	ErrCardBlocked         = errors.New("card blocked")
	ErrInsufficientBalance = errors.New("insufficient balance")
	ErrDailyLimitExceeded  = errors.New("daily limit exceeded")
	ErrInsufficientCash    = errors.New("insufficient cash")
)

type InvalidPinError struct {
	AttemptsLeft int
}

func (e *InvalidPinError) Error() string { return fmt.Sprintf("%d attempts left", e.AttemptsLeft) }

type InvalidAmountError struct {
	Amount int64
}

func (e *InvalidAmountError) Error() string { return fmt.Sprintf("invalid amount %d", e.Amount) }

type Card struct {
	cardNumber string
	accountID  string
	expiry     time.Time
}

func NewCard(cardNumber, accountID string, expiry time.Time) *Card {
	return &Card{cardNumber: cardNumber, accountID: accountID, expiry: expiry}
}

func (c *Card) CardNumber() string { return c.cardNumber }
func (c *Card) AccountID() string  { return c.accountID }
func (c *Card) IsExpired() bool    { return c.expiry.Before(time.Now()) }

type Account struct {
	accountID string
	balance   int64 // whole rupees
	dailyUsed int64
}

func NewAccount(accountID string, balance int64) *Account {
	return &Account{accountID: accountID, balance: balance}
}

func (a *Account) AccountID() string    { return a.accountID }
func (a *Account) Balance() int64       { return a.balance }
func (a *Account) DailyUsed() int64     { return a.dailyUsed }
func (a *Account) setBalance(b int64)   { a.balance = b }
func (a *Account) setDailyUsed(d int64) { a.dailyUsed = d }

const DailyLimit int64 = 25000

type InMemoryBankService struct {
	mu       sync.Mutex
	accounts map[string]*Account
	pins     map[string]string
}

func NewInMemoryBankService() *InMemoryBankService {
	return &InMemoryBankService{accounts: map[string]*Account{}, pins: map[string]string{}}
}

func (b *InMemoryBankService) AddAccount(acc *Account, cardNumber, pin string) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.accounts[acc.AccountID()] = acc
	b.pins[cardNumber] = pin
}

func (b *InMemoryBankService) VerifyPin(card *Card, pin string) bool {
	b.mu.Lock()
	defer b.mu.Unlock()
	stored, ok := b.pins[card.CardNumber()]
	return ok && stored == pin
}

func (b *InMemoryBankService) GetBalance(accountID string) int64 {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.accounts[accountID].Balance()
}

func (b *InMemoryBankService) Debit(accountID string, amount int64) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	if acc.Balance() < amount {
		return ErrInsufficientBalance
	}
	if acc.DailyUsed()+amount > DailyLimit {
		return ErrDailyLimitExceeded
	}
	acc.setBalance(acc.Balance() - amount) // atomic check and change
	acc.setDailyUsed(acc.DailyUsed() + amount)
	return nil
}

func (b *InMemoryBankService) Credit(accountID string, amount int64) {
	b.mu.Lock()
	defer b.mu.Unlock()
	acc := b.accounts[accountID]
	acc.setBalance(acc.Balance() + amount)
}

type NoteHandler struct {
	noteValue int
	count     int
	next      *NoteHandler
}

func newNoteHandler(noteValue, count int) *NoteHandler {
	return &NoteHandler{noteValue: noteValue, count: count}
}

func NewNote2000Handler(c int) *NoteHandler { return newNoteHandler(2000, c) }
func NewNote500Handler(c int) *NoteHandler  { return newNoteHandler(500, c) }
func NewNote100Handler(c int) *NoteHandler  { return newNoteHandler(100, c) }

func (h *NoteHandler) LinkNext(next *NoteHandler) *NoteHandler {
	h.next = next
	return next
}

func (h *NoteHandler) Refill(more int) { h.count += more }

func min64(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

// plan without committing: how many of each note would we give?
func (h *NoteHandler) Plan(amount int64, out map[int]int) bool {
	use := int(min64(amount/int64(h.noteValue), int64(h.count)))
	if use > 0 {
		out[h.noteValue] = use
	}
	remaining := amount - int64(use)*int64(h.noteValue)
	if remaining == 0 {
		return true
	}
	if h.next != nil {
		return h.next.Plan(remaining, out)
	}
	return false // chain cannot cover it
}

func (h *NoteHandler) Commit(plan map[int]int) {
	h.count -= plan[h.noteValue] // deduct this cassette
	if h.next != nil {
		h.next.Commit(plan)
	}
}

type CashDispenser struct {
	mu    sync.Mutex
	chain *NoteHandler
}

func NewCashDispenser(chain *NoteHandler) *CashDispenser {
	return &CashDispenser{chain: chain}
}

func (d *CashDispenser) CanDispense(amount int64) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	return amount > 0 && amount%100 == 0 && d.chain.Plan(amount, map[int]int{})
}

func (d *CashDispenser) Dispense(amount int64) (map[int]int, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	plan := map[int]int{}
	if !d.chain.Plan(amount, plan) {
		return nil, ErrInsufficientCash
	}
	d.chain.Commit(plan) // deduct cassettes atomically
	return plan, nil     // e.g. {2000=1, 500=3}
}

func formatNotes(notes map[int]int) string {
	keys := make([]int, 0, len(notes))
	for k := range notes {
		keys = append(keys, k)
	}
	sort.Sort(sort.Reverse(sort.IntSlice(keys)))
	parts := make([]string, len(keys))
	for i, k := range keys {
		parts[i] = fmt.Sprintf("%d=%d", k, notes[k])
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

```

---

## 24. Folder Structure

**The package layout mirrors the responsibilities**, so a reviewer finds any concern in one obvious place.

**java**

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            atm/
            ├── ATM.java                     // the facade and session context
            ├── Main.java                    // runnable entry point
            ├── model/
            │   ├── Card.java                // immutable card data
            │   └── Account.java             // bank side record
            ├── bank/
            │   ├── BankService.java         // the interface
            │   └── InMemoryBankService.java // stub with atomic debit
            ├── state/
            │   ├── ATMState.java            // the interface
            │   ├── IdleState.java
            │   ├── CardInsertedState.java   // counts PIN attempts
            │   ├── AuthenticatedState.java  // validates and orders the money path
            │   └── DispensingState.java
            ├── cash/
            │   ├── NoteHandler.java         // abstract chain link
            │   ├── Note2000Handler.java  Note500Handler.java  Note100Handler.java
            │   └── CashDispenser.java       // plan then commit
            └── exception/
                ├── InvalidPinException.java  CardBlockedException.java
                ├── InsufficientBalanceException.java  InsufficientCashException.java
                ├── DailyLimitExceededException.java  InvalidAmountException.java
                └── CardExpiredException.java  BankUnavailableException.java
            """;
        System.out.print(tree);
    }
}

```

**python**

```python
TREE = """\
atm/
├── atm.py                       # the facade and session context
├── demo.py                      # runnable entry point
├── model/
│   ├── card.py                  # immutable card data
│   └── account.py               # bank side record
├── bank/
│   ├── bank_service.py          # the abstract base
│   └── in_memory_bank_service.py # stub with atomic debit
├── state/
│   ├── atm_state.py             # the abstract base
│   ├── idle_state.py
│   ├── card_inserted_state.py   # counts PIN attempts
│   ├── authenticated_state.py   # validates and orders the money path
│   └── dispensing_state.py
├── cash/
│   ├── note_handler.py          # abstract chain link
│   ├── note_handlers.py         # Note2000, Note500, Note100 handlers
│   └── cash_dispenser.py        # plan then commit
└── exception/
    └── errors.py                # InvalidPinException, CardBlockedException,
                                 # InsufficientBalanceException, InsufficientCashException,
                                 # DailyLimitExceededException, InvalidAmountException,
                                 # CardExpiredException, BankUnavailableException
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
    const char* tree = R"(
atm/
├── ATM.h / ATM.cpp              // the facade and session context
├── main.cpp                     // runnable entry point
├── model/
│   ├── Card.h                   // immutable card data
│   └── Account.h                // bank side record
├── bank/
│   ├── BankService.h            // the interface
│   └── InMemoryBankService.h    // stub with atomic debit
├── state/
│   ├── ATMState.h               // the interface
│   ├── IdleState.h
│   ├── CardInsertedState.h      // counts PIN attempts
│   ├── AuthenticatedState.h     // validates and orders the money path
│   └── DispensingState.h
├── cash/
│   ├── NoteHandler.h            // abstract chain link
│   ├── Note2000Handler.h  Note500Handler.h  Note100Handler.h
│   └── CashDispenser.h          // plan then commit
└── exception/
    ├── InvalidPinException.h  CardBlockedException.h
    ├── InsufficientBalanceException.h  InsufficientCashException.h
    ├── DailyLimitExceededException.h  InvalidAmountException.h
    └── CardExpiredException.h  BankUnavailableException.h
)";
    std::cout << (tree + 1);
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
        string tree = @"Atm/
├── Atm.csproj
├── Program.cs                   // runnable entry point
├── ATM.cs                       // the facade and session context
├── Model/
│   ├── Card.cs                  // immutable card data
│   └── Account.cs               // bank side record
├── Bank/
│   ├── BankService.cs           // the interface
│   └── InMemoryBankService.cs   // stub with atomic debit
├── State/
│   ├── ATMState.cs              // the interface
│   ├── IdleState.cs
│   ├── CardInsertedState.cs     // counts PIN attempts
│   ├── AuthenticatedState.cs    // validates and orders the money path
│   └── DispensingState.cs
├── Cash/
│   ├── NoteHandler.cs           // abstract chain link
│   ├── Note2000Handler.cs  Note500Handler.cs  Note100Handler.cs
│   └── CashDispenser.cs         // plan then commit
└── Exceptions/
    ├── InvalidPinException.cs  CardBlockedException.cs
    ├── InsufficientBalanceException.cs  InsufficientCashException.cs
    ├── DailyLimitExceededException.cs  InvalidAmountException.cs
    └── CardExpiredException.cs  BankUnavailableException.cs
";
        Console.Write(tree);
    }
}

```

**go**

```go
package main

import "fmt"

const tree = `atm/
├── go.mod
├── main.go                      // runnable entry point
├── atm.go                       // the facade and session context
├── state.go                     // the ATMState interface
├── idle_state.go
├── card_inserted_state.go       // counts PIN attempts
├── authenticated_state.go       // validates and orders the money path
├── dispensing_state.go
├── model/
│   ├── card.go                  // immutable card data
│   └── account.go               // bank side record
├── bank/
│   ├── bank_service.go          // the interface
│   └── in_memory_bank_service.go // stub with atomic debit
├── cash/
│   ├── note_handler.go          // chain link plus the 2000, 500 and 100 handlers
│   └── cash_dispenser.go        // plan then commit
└── errs/
    └── errors.go                // ErrCardBlocked, ErrCardExpired, ErrInsufficientBalance,
                                 // ErrInsufficientCash, ErrDailyLimitExceeded,
                                 // InvalidPinError, InvalidAmountError
`

func main() {
	fmt.Print(tree)
}

```

---

## 25. Interview Discussion Points

**This is the walkthrough that scores, in order.** Lead with the two patterns and the money ordering.

1. Open by naming the two backbones: **State for the session, Chain of Responsibility for the notes**
2. Draw the state diagram early: Idle, CardInserted, Authenticated, Dispensing, with the three PIN attempt rule
3. Stress the money ordering: **validate amount, check cash, then debit, then dispense**, and why that order
4. Show the note chain on 3500: one 2000, three 500, and what happens when a cassette is empty
5. Point out that the bank owns balances and the debit is one atomic conditional step
6. Cover the power failure case: the journal plus reversal is the answer interviewers wait for
7. Explain plan versus commit in the dispenser: never deduct notes you might not hand over
8. Close with extensibility: a new note or a new transaction type is one new class

---

## 26. Trade-offs and Alternative Designs

**Every choice here has a defensible alternative.** Knowing both sides is what separates memorisation from design.

### 26.1 Chain of Responsibility versus a greedy loop

A simple loop over denominations computes the same split in five lines. The chain earns its place when each cassette owns its count, its refill, and its policy; the loop wins on pure simplicity. Say the tradeoff and pick the chain here because cassettes are real stateful hardware.

### 26.2 Debit before dispense versus dispense before debit

**Debit first risks a jam after taking money; dispense first risks giving cash without payment.** Debit first with automatic reversal is the industry answer, because a reversal wrongs no one, while unpaid cash is unrecoverable.

### 26.3 State classes versus an enum switch

An enum with a switch per action is compact for four states, but the PIN attempt counter shows why classes win: CardInsertedState carries its own attempts field naturally, where the enum needs external bookkeeping.

### 26.4 ATM side versus bank side validation

The ATM could pre check balances to fail fast, but the bank must recheck atomically anyway. Doing validation only at the bank keeps one source of truth and avoids double maintenance of rules like daily limits.

### 26.5 Singleton versus injected instance

One machine is naturally a singleton, but injecting the single instance keeps tests clean and lets a simulator run many machines side by side. Prefer injection and mention the singleton temptation.

---

## 27. Production Considerations and Best Practices

**Real ATMs are audited machines with decades of hard lessons.** These are the practices that carry from this design into production.

- **Electronic journal:** every step, card in, PIN result, debit, dispense, is journaled locally before it happens, enabling exact recovery
- **Automatic reversal:** a debit without a matching dispense confirmation is reversed by a reconciliation job
- **Idempotent debits:** each transaction carries a unique id so network retries never double charge
- **PIN security:** PIN blocks are encrypted at the keypad by hardware and never touch application memory in plain text
- **Cash reconciliation:** counted notes at refill must match the journal, with alerts on drift
- **Monitoring:** cash levels, dispense failures, and decline rates on dashboards, with predictive refill alerts
- **Tamper response:** physical intrusion sensors disable the machine and alert operations
- **Testing:** table driven state transition tests, property tests on the note chain, and a chaos test that kills the process between debit and dispense

> Order the money path so every failure is either free or reversible: check cash, debit atomically, dispense, and journal everything.
