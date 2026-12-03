# Exception Handling Design

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/exception-handling-design

Knowing what a checked exception is takes five minutes. Knowing *where* to catch it, *how* to name it, what to put in the message, and how to make sure it never swallows a root cause that takes experience.

This lesson is about the design side:** how to structure exception handling across an entire system so failures are informative, recoverable where possible, and never silently lost.

> Topics: layered exception design, exception translation, fail-fast vs graceful degradation, global handlers, logging discipline, and the most costly mistakes in production systems.

### 

## 1. The three responsibilities of exception handling

Every exception handling decision in a system boils down to three questions: who detects the failure, who decides what to do about it, and who informs the outside world. Conflating these is the root of most messy exception code.

![image.png](../images/exception-handling-design/1781598238688-897174829.png)

### 

### 1. Layered exception design

A well-designed system organises exceptions in layers that mirror the architecture. Each layer only exposes exception types that make sense at that abstraction level.

The database layer knows about connection failures. The service layer knows about payment failures. The API layer knows about HTTP error codes. None of them leak the details of the layer below to the layer above.

**javascript**

```javascript
// Layer 1 — repository (data access)

class AccountRepository {
    Account findById(long id) throws DataAccessException {
        try {
            return db.query("SELECT * FROM accounts WHERE id=?", id);
        } catch (SQLException e) {
            // translate: SQL detail stays here, not exposed upward
            throw new DataAccessException("Account lookup failed", e);
        }
    }
}

// Layer 2 — service (domain)

class PaymentService {
    void transfer(long fromId, long toId, double amount)
            throws PaymentException {
        try {
            Account from = repo.findById(fromId);
            Account to   = repo.findById(toId);
            from.debit(amount);
            to.credit(amount);
        } catch (DataAccessException e) {
            throw new PaymentException("Transfer failed: accounts unavailable", e);
        } catch (InsufficientFundsException e) {
            throw new PaymentException("Transfer failed: insufficient funds", e);
        }
    }
}

// Layer 3 — controller (boundary)

class PaymentController {
    Response transfer(Request req) {
        try {
            service.transfer(req.from, req.to, req.amount);
            return Response.ok("Transfer complete");
        } catch (PaymentException e) {
            log.error("Transfer failed", e);
            return Response.error(400, e.getMessage());
        }
    }
}
```

**python**

```python
class DataAccessException(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


class PaymentException(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


class InsufficientFundsException(Exception):
    pass


class Account:
    def __init__(self, account_id: int, balance: float):
        self.account_id = account_id
        self.balance = balance

    def debit(self, amount: float):
        if amount > self.balance:
            raise InsufficientFundsException(f"Balance too low for account {self.account_id}")
        self.balance -= amount

    def credit(self, amount: float):
        self.balance += amount


class Database:
    def __init__(self):
        self._accounts = {1: Account(1, 500.0), 2: Account(2, 100.0)}

    def query(self, account_id: int) -> Account:
        account = self._accounts.get(account_id)
        if account is None:
            raise RuntimeError(f"SQL error: no row for id={account_id}")
        return account


# Layer 1 - repository (data access)
class AccountRepository:
    def __init__(self):
        self.db = Database()

    def find_by_id(self, account_id: int) -> Account:
        try:
            return self.db.query(account_id)
        except RuntimeError as e:
            # translate: SQL detail stays here, not exposed upward
            raise DataAccessException("Account lookup failed", e) from e


# Layer 2 - service (domain)
class PaymentService:
    def __init__(self):
        self.repo = AccountRepository()

    def transfer(self, from_id: int, to_id: int, amount: float):
        try:
            from_account = self.repo.find_by_id(from_id)
            to_account = self.repo.find_by_id(to_id)
            from_account.debit(amount)
            to_account.credit(amount)
        except DataAccessException as e:
            raise PaymentException("Transfer failed: accounts unavailable", e) from e
        except InsufficientFundsException as e:
            raise PaymentException("Transfer failed: insufficient funds", e) from e


class Response:
    def __init__(self, status: int, message: str):
        self.status = status
        self.message = message

    @staticmethod
    def ok(message: str):
        return Response(200, message)

    @staticmethod
    def error(status: int, message: str):
        return Response(status, message)

    def __repr__(self):
        return f"Response{{status={self.status}, message={self.message}}}"


# Layer 3 - controller (boundary)
class PaymentController:
    def __init__(self):
        self.service = PaymentService()

    def transfer(self, from_id: int, to_id: int, amount: float):
        try:
            self.service.transfer(from_id, to_id, amount)
            return Response.ok("Transfer complete")
        except PaymentException as e:
            print(f"[log] Transfer failed: {e}")
            return Response.error(400, str(e))


if __name__ == "__main__":
    controller = PaymentController()
    print(controller.transfer(1, 2, 50.0))
    print(controller.transfer(2, 1, 1000.0))
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        PaymentController controller = new PaymentController();
        System.out.println(controller.transfer(1, 2, 50.0));
        System.out.println(controller.transfer(2, 1, 1000.0));
    }
}

class DataAccessException extends RuntimeException {
    DataAccessException(String msg, Throwable cause) { super(msg, cause); }
}

class PaymentException extends RuntimeException {
    PaymentException(String msg, Throwable cause) { super(msg, cause); }
    PaymentException(String msg) { super(msg); }
}

class InsufficientFundsException extends RuntimeException {
    InsufficientFundsException(String msg) { super(msg); }
}

class Account {
    long id;
    double balance;

    Account(long id, double balance) {
        this.id = id;
        this.balance = balance;
    }

    void debit(double amount) {
        if (amount > balance) {
            throw new InsufficientFundsException("Balance too low for account " + id);
        }
        balance -= amount;
    }

    void credit(double amount) {
        balance += amount;
    }
}

class Database {
    private final Map<Long, Account> accounts = new HashMap<>();

    Database() {
        accounts.put(1L, new Account(1, 500.0));
        accounts.put(2L, new Account(2, 100.0));
    }

    Account query(long id) {
        Account account = accounts.get(id);
        if (account == null) {
            throw new RuntimeException("SQL error: no row for id=" + id);
        }
        return account;
    }
}

// Layer 1 - repository (data access)

class AccountRepository {
    private final Database db = new Database();

    Account findById(long id) {
        try {
            return db.query(id);
        } catch (RuntimeException e) {
            // translate: SQL detail stays here, not exposed upward
            throw new DataAccessException("Account lookup failed", e);
        }
    }
}

// Layer 2 - service (domain)

class PaymentService {
    private final AccountRepository repo = new AccountRepository();

    void transfer(long fromId, long toId, double amount) {
        try {
            Account from = repo.findById(fromId);
            Account to = repo.findById(toId);
            from.debit(amount);
            to.credit(amount);
        } catch (DataAccessException e) {
            throw new PaymentException("Transfer failed: accounts unavailable", e);
        } catch (InsufficientFundsException e) {
            throw new PaymentException("Transfer failed: insufficient funds", e);
        }
    }
}

class Response {
    int status;
    String message;

    private Response(int status, String message) {
        this.status = status;
        this.message = message;
    }

    static Response ok(String message) { return new Response(200, message); }
    static Response error(int status, String message) { return new Response(status, message); }

    @Override
    public String toString() {
        return "Response{status=" + status + ", message=" + message + "}";
    }
}

// Layer 3 - controller (boundary)

class PaymentController {
    private final PaymentService service = new PaymentService();

    Response transfer(long from, long to, double amount) {
        try {
            service.transfer(from, to, amount);
            return Response.ok("Transfer complete");
        } catch (PaymentException e) {
            System.out.println("[log] Transfer failed: " + e.getMessage());
            return Response.error(400, e.getMessage());
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <stdexcept>

class DataAccessException : public std::runtime_error {
public:
    explicit DataAccessException(const std::string& msg) : std::runtime_error(msg) {}
};

class PaymentException : public std::runtime_error {
public:
    explicit PaymentException(const std::string& msg) : std::runtime_error(msg) {}
};

class InsufficientFundsException : public std::runtime_error {
public:
    explicit InsufficientFundsException(const std::string& msg) : std::runtime_error(msg) {}
};

class Account {
public:
    long id;
    double balance;

    Account(long id = 0, double balance = 0.0) : id(id), balance(balance) {}

    void debit(double amount) {
        if (amount > balance) {
            throw InsufficientFundsException("Balance too low for account " + std::to_string(id));
        }
        balance -= amount;
    }

    void credit(double amount) {
        balance += amount;
    }
};

class Database {
    std::unordered_map<long, Account> accounts;
public:
    Database() {
        accounts[1] = Account(1, 500.0);
        accounts[2] = Account(2, 100.0);
    }

    Account& query(long id) {
        auto it = accounts.find(id);
        if (it == accounts.end()) {
            throw std::runtime_error("SQL error: no row for id=" + std::to_string(id));
        }
        return it->second;
    }
};

// Layer 1 - repository (data access)
class AccountRepository {
    Database db;
public:
    Account& findById(long id) {
        try {
            return db.query(id);
        } catch (const std::exception& e) {
            // translate: SQL detail stays here, not exposed upward
            throw DataAccessException("Account lookup failed");
        }
    }
};

// Layer 2 - service (domain)
class PaymentService {
    AccountRepository repo;
public:
    void transfer(long fromId, long toId, double amount) {
        try {
            Account& from = repo.findById(fromId);
            Account& to = repo.findById(toId);
            from.debit(amount);
            to.credit(amount);
        } catch (const DataAccessException& e) {
            throw PaymentException("Transfer failed: accounts unavailable");
        } catch (const InsufficientFundsException& e) {
            throw PaymentException("Transfer failed: insufficient funds");
        }
    }
};

struct Response {
    int status;
    std::string message;

    static Response ok(const std::string& message) { return Response{200, message}; }
    static Response error(int status, const std::string& message) { return Response{status, message}; }
};

std::ostream& operator<<(std::ostream& os, const Response& r) {
    os << "Response{status=" << r.status << ", message=" << r.message << "}";
    return os;
}

// Layer 3 - controller (boundary)
class PaymentController {
    PaymentService service;
public:
    Response transfer(long from, long to, double amount) {
        try {
            service.transfer(from, to, amount);
            return Response::ok("Transfer complete");
        } catch (const PaymentException& e) {
            std::cout << "[log] Transfer failed: " << e.what() << std::endl;
            return Response::error(400, e.what());
        }
    }
};

int main() {
    PaymentController controller;
    std::cout << controller.transfer(1, 2, 50.0) << std::endl;
    std::cout << controller.transfer(2, 1, 1000.0) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentController controller = new PaymentController();
        Console.WriteLine(controller.Transfer(1, 2, 50.0));
        Console.WriteLine(controller.Transfer(2, 1, 1000.0));
    }
}

class DataAccessException : Exception
{
    public DataAccessException(string msg, Exception cause) : base(msg, cause) { }
}

class PaymentException : Exception
{
    public PaymentException(string msg, Exception cause) : base(msg, cause) { }
    public PaymentException(string msg) : base(msg) { }
}

class InsufficientFundsException : Exception
{
    public InsufficientFundsException(string msg) : base(msg) { }
}

class Account
{
    public long Id;
    public double Balance;

    public Account(long id, double balance)
    {
        Id = id;
        Balance = balance;
    }

    public void Debit(double amount)
    {
        if (amount > Balance)
        {
            throw new InsufficientFundsException("Balance too low for account " + Id);
        }
        Balance -= amount;
    }

    public void Credit(double amount)
    {
        Balance += amount;
    }
}

class Database
{
    private readonly Dictionary<long, Account> accounts = new Dictionary<long, Account>();

    public Database()
    {
        accounts[1L] = new Account(1, 500.0);
        accounts[2L] = new Account(2, 100.0);
    }

    public Account Query(long id)
    {
        Account account;
        if (!accounts.TryGetValue(id, out account))
        {
            throw new Exception("SQL error: no row for id=" + id);
        }
        return account;
    }
}

class AccountRepository
{
    private readonly Database db = new Database();

    public Account FindById(long id)
    {
        try
        {
            return db.Query(id);
        }
        catch (Exception e)
        {
            throw new DataAccessException("Account lookup failed", e);
        }
    }
}

class PaymentService
{
    private readonly AccountRepository repo = new AccountRepository();

    public void Transfer(long fromId, long toId, double amount)
    {
        try
        {
            Account from = repo.FindById(fromId);
            Account to = repo.FindById(toId);
            from.Debit(amount);
            to.Credit(amount);
        }
        catch (DataAccessException e)
        {
            throw new PaymentException("Transfer failed: accounts unavailable", e);
        }
        catch (InsufficientFundsException e)
        {
            throw new PaymentException("Transfer failed: insufficient funds", e);
        }
    }
}

class Response
{
    public int Status;
    public string Message;

    private Response(int status, string message)
    {
        Status = status;
        Message = message;
    }

    public static Response Ok(string message) { return new Response(200, message); }
    public static Response Error(int status, string message) { return new Response(status, message); }

    public override string ToString()
    {
        return "Response{status=" + Status + ", message=" + Message + "}";
    }
}

class PaymentController
{
    private readonly PaymentService service = new PaymentService();

    public Response Transfer(long from, long to, double amount)
    {
        try
        {
            service.Transfer(from, to, amount);
            return Response.Ok("Transfer complete");
        }
        catch (PaymentException e)
        {
            Console.WriteLine("[log] Transfer failed: " + e.Message);
            return Response.Error(400, e.Message);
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
	"strconv"
)

type DataAccessException struct {
	msg   string
	cause error
}

func (e *DataAccessException) Error() string { return e.msg }
func (e *DataAccessException) Unwrap() error { return e.cause }

type PaymentException struct {
	msg   string
	cause error
}

func (e *PaymentException) Error() string { return e.msg }
func (e *PaymentException) Unwrap() error { return e.cause }

type InsufficientFundsException struct {
	msg string
}

func (e *InsufficientFundsException) Error() string { return e.msg }

type Account struct {
	id      int64
	balance float64
}

func NewAccount(id int64, balance float64) *Account {
	return &Account{id: id, balance: balance}
}

func (a *Account) Debit(amount float64) error {
	if amount > a.balance {
		return &InsufficientFundsException{msg: "Balance too low for account " + strconv.FormatInt(a.id, 10)}
	}
	a.balance -= amount
	return nil
}

func (a *Account) Credit(amount float64) {
	a.balance += amount
}

type Database struct {
	accounts map[int64]*Account
}

func NewDatabase() *Database {
	return &Database{accounts: map[int64]*Account{
		1: NewAccount(1, 500.0),
		2: NewAccount(2, 100.0),
	}}
}

func (d *Database) Query(id int64) (*Account, error) {
	account, ok := d.accounts[id]
	if !ok {
		return nil, fmt.Errorf("SQL error: no row for id=%d", id)
	}
	return account, nil
}

type AccountRepository struct {
	db *Database
}

func NewAccountRepository() *AccountRepository {
	return &AccountRepository{db: NewDatabase()}
}

func (r *AccountRepository) FindByID(id int64) (*Account, error) {
	account, err := r.db.Query(id)
	if err != nil {
		return nil, &DataAccessException{msg: "Account lookup failed", cause: err}
	}
	return account, nil
}

type PaymentService struct {
	repo *AccountRepository
}

func NewPaymentService() *PaymentService {
	return &PaymentService{repo: NewAccountRepository()}
}

func (s *PaymentService) Transfer(fromID, toID int64, amount float64) error {
	err := s.doTransfer(fromID, toID, amount)
	if err == nil {
		return nil
	}
	var dataErr *DataAccessException
	if errors.As(err, &dataErr) {
		return &PaymentException{msg: "Transfer failed: accounts unavailable", cause: err}
	}
	var fundsErr *InsufficientFundsException
	if errors.As(err, &fundsErr) {
		return &PaymentException{msg: "Transfer failed: insufficient funds", cause: err}
	}
	return err
}

func (s *PaymentService) doTransfer(fromID, toID int64, amount float64) error {
	from, err := s.repo.FindByID(fromID)
	if err != nil {
		return err
	}
	to, err := s.repo.FindByID(toID)
	if err != nil {
		return err
	}
	if err := from.Debit(amount); err != nil {
		return err
	}
	to.Credit(amount)
	return nil
}

type Response struct {
	status  int
	message string
}

func ResponseOk(message string) Response { return Response{status: 200, message: message} }

func ResponseError(status int, message string) Response {
	return Response{status: status, message: message}
}

func (r Response) String() string {
	return "Response{status=" + strconv.Itoa(r.status) + ", message=" + r.message + "}"
}

type PaymentController struct {
	service *PaymentService
}

func NewPaymentController() *PaymentController {
	return &PaymentController{service: NewPaymentService()}
}

func (c *PaymentController) Transfer(from, to int64, amount float64) Response {
	err := c.service.Transfer(from, to, amount)
	if err == nil {
		return ResponseOk("Transfer complete")
	}
	var payErr *PaymentException
	if errors.As(err, &payErr) {
		fmt.Println("[log] Transfer failed: " + payErr.Error())
		return ResponseError(400, payErr.Error())
	}
	panic(err)
}

func main() {
	controller := NewPaymentController()
	fmt.Println(controller.Transfer(1, 2, 50.0))
	fmt.Println(controller.Transfer(2, 1, 1000.0))
}

```

The key rule:** each layer catches the exception types from the layer below and re-throws an exception that belongs to its own vocabulary. The controller never catches a `SQLException`.

The service never catches a raw `DatabaseError`. The hierarchy stays clean and each layer can be tested independently.

---

### 2. Exception hierarchy design

Good exception hierarchies are shallow and domain-driven. One base class per module, a small number of specific subclasses for failure modes that genuinely need different handling.

Callers who want to handle everything catch the base; callers who care about a specific failure catch the subclass.

![Vehicle Parking Process Flow-2026-06-16-070912.png](../images/exception-handling-design/1781598239426-901882704.png)

catch PaymentException for any payment failure catch subclass only when the response differs

**javascript**

```javascript
// Base — all payment failures

class PaymentException extends RuntimeException {
    public PaymentException(String msg, Throwable cause) { super(msg, cause); }
    public PaymentException(String msg) { super(msg); }
}

// Specific subclasses only when the caller needs to react differently

class InsufficientFundsException extends PaymentException {
    private final double shortfall;
    public InsufficientFundsException(double shortfall) {
        super("Short by $" + shortfall);
        this.shortfall = shortfall;
    }
    public double getShortfall() { return shortfall; }
}

class AccountNotFoundException extends PaymentException {
    public AccountNotFoundException(long id) {
        super("No account with id=" + id);
    }
}

// caller catches base for generic handling, subclass when response differs

try {
    service.transfer(from, to, amount);
} catch (InsufficientFundsException e) {
    ui.showTopUp(e.getShortfall());   // specific UX
} catch (PaymentException e) {
    ui.showGenericError(e.getMessage());
}
```

**python**

```python
class PaymentException(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


# Specific subclasses only when the caller needs to react differently
class InsufficientFundsException(PaymentException):
    def __init__(self, shortfall: float):
        super().__init__(f"Short by ${shortfall}")
        self.shortfall = shortfall


class AccountNotFoundException(PaymentException):
    def __init__(self, account_id: int):
        super().__init__(f"No account with id={account_id}")


class Ui:
    def show_top_up(self, shortfall: float):
        print(f"Show top-up prompt: need ${shortfall} more")

    def show_generic_error(self, message: str):
        print(f"Show generic error: {message}")


class PaymentServiceDemo:
    def transfer(self, from_id: int, to_id: int, amount: float):
        if amount > 200:
            raise InsufficientFundsException(amount - 200)
        if to_id == 99:
            raise AccountNotFoundException(to_id)


if __name__ == "__main__":
    service = PaymentServiceDemo()
    ui = Ui()

    # caller catches base for generic handling, subclass when response differs
    try:
        service.transfer(1, 2, 500.0)
    except InsufficientFundsException as e:
        ui.show_top_up(e.shortfall)  # specific UX
    except PaymentException as e:
        ui.show_generic_error(str(e))

    try:
        service.transfer(1, 99, 50.0)
    except InsufficientFundsException as e:
        ui.show_top_up(e.shortfall)
    except PaymentException as e:
        ui.show_generic_error(str(e))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentServiceDemo service = new PaymentServiceDemo();
        Ui ui = new Ui();

        // caller catches base for generic handling, subclass when response differs
        try {
            service.transfer(1, 2, 500.0);
        } catch (InsufficientFundsException e) {
            ui.showTopUp(e.getShortfall());   // specific UX
        } catch (PaymentException e) {
            ui.showGenericError(e.getMessage());
        }

        try {
            service.transfer(1, 99, 50.0);
        } catch (InsufficientFundsException e) {
            ui.showTopUp(e.getShortfall());
        } catch (PaymentException e) {
            ui.showGenericError(e.getMessage());
        }
    }
}

// Base - all payment failures

class PaymentException extends RuntimeException {
    public PaymentException(String msg, Throwable cause) { super(msg, cause); }
    public PaymentException(String msg) { super(msg); }
}

// Specific subclasses only when the caller needs to react differently

class InsufficientFundsException extends PaymentException {
    private final double shortfall;
    public InsufficientFundsException(double shortfall) {
        super("Short by $" + shortfall);
        this.shortfall = shortfall;
    }
    public double getShortfall() { return shortfall; }
}

class AccountNotFoundException extends PaymentException {
    public AccountNotFoundException(long id) {
        super("No account with id=" + id);
    }
}

class Ui {
    void showTopUp(double shortfall) {
        System.out.println("Show top-up prompt: need $" + shortfall + " more");
    }
    void showGenericError(String message) {
        System.out.println("Show generic error: " + message);
    }
}

class PaymentServiceDemo {
    void transfer(long from, long to, double amount) {
        if (amount > 200) {
            throw new InsufficientFundsException(amount - 200);
        }
        if (to == 99) {
            throw new AccountNotFoundException(to);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
#include <sstream>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos && text.find('e') == std::string::npos) {
        text += ".0";
    }
    return text;
}

// Base - all payment failures
class PaymentException : public std::runtime_error {
public:
    explicit PaymentException(const std::string& msg) : std::runtime_error(msg) {}
};

// Specific subclasses only when the caller needs to react differently
class InsufficientFundsException : public PaymentException {
public:
    double shortfall;
    explicit InsufficientFundsException(double shortfall)
        : PaymentException("Short by $" + formatDouble(shortfall)), shortfall(shortfall) {}
};

class AccountNotFoundException : public PaymentException {
public:
    explicit AccountNotFoundException(long id)
        : PaymentException("No account with id=" + std::to_string(id)) {}
};

class Ui {
public:
    void showTopUp(double shortfall) {
        std::cout << "Show top-up prompt: need $" << formatDouble(shortfall) << " more" << std::endl;
    }
    void showGenericError(const std::string& message) {
        std::cout << "Show generic error: " << message << std::endl;
    }
};

class PaymentServiceDemo {
public:
    void transfer(long from, long to, double amount) {
        if (amount > 200) {
            throw InsufficientFundsException(amount - 200);
        }
        if (to == 99) {
            throw AccountNotFoundException(to);
        }
    }
};

int main() {
    PaymentServiceDemo service;
    Ui ui;

    // caller catches base for generic handling, subclass when response differs
    try {
        service.transfer(1, 2, 500.0);
    } catch (const InsufficientFundsException& e) {
        ui.showTopUp(e.shortfall);   // specific UX
    } catch (const PaymentException& e) {
        ui.showGenericError(e.what());
    }

    try {
        service.transfer(1, 99, 50.0);
    } catch (const InsufficientFundsException& e) {
        ui.showTopUp(e.shortfall);
    } catch (const PaymentException& e) {
        ui.showGenericError(e.what());
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentServiceDemo service = new PaymentServiceDemo();
        Ui ui = new Ui();

        try
        {
            service.Transfer(1, 2, 500.0);
        }
        catch (InsufficientFundsException e)
        {
            ui.ShowTopUp(e.Shortfall);
        }
        catch (PaymentException e)
        {
            ui.ShowGenericError(e.Message);
        }

        try
        {
            service.Transfer(1, 99, 50.0);
        }
        catch (InsufficientFundsException e)
        {
            ui.ShowTopUp(e.Shortfall);
        }
        catch (PaymentException e)
        {
            ui.ShowGenericError(e.Message);
        }
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0)
        {
            text += ".0";
        }
        return text;
    }
}

class PaymentException : Exception
{
    public PaymentException(string msg, Exception cause) : base(msg, cause) { }
    public PaymentException(string msg) : base(msg) { }
}

class InsufficientFundsException : PaymentException
{
    private readonly double shortfall;

    public InsufficientFundsException(double shortfall) : base("Short by $" + Program.FormatDouble(shortfall))
    {
        this.shortfall = shortfall;
    }

    public double Shortfall
    {
        get { return shortfall; }
    }
}

class AccountNotFoundException : PaymentException
{
    public AccountNotFoundException(long id) : base("No account with id=" + id)
    {
    }
}

class Ui
{
    public void ShowTopUp(double shortfall)
    {
        Console.WriteLine("Show top-up prompt: need $" + Program.FormatDouble(shortfall) + " more");
    }

    public void ShowGenericError(string message)
    {
        Console.WriteLine("Show generic error: " + message);
    }
}

class PaymentServiceDemo
{
    public void Transfer(long from, long to, double amount)
    {
        if (amount > 200)
        {
            throw new InsufficientFundsException(amount - 200);
        }
        if (to == 99)
        {
            throw new AccountNotFoundException(to);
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
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type PaymentError interface {
	error
	isPaymentError()
}

type PaymentException struct {
	msg   string
	cause error
}

func (e *PaymentException) Error() string   { return e.msg }
func (e *PaymentException) Unwrap() error   { return e.cause }
func (e *PaymentException) isPaymentError() {}

type InsufficientFundsException struct {
	PaymentException
	shortfall float64
}

func NewInsufficientFundsException(shortfall float64) *InsufficientFundsException {
	return &InsufficientFundsException{
		PaymentException: PaymentException{msg: "Short by $" + formatDouble(shortfall)},
		shortfall:        shortfall,
	}
}

func (e *InsufficientFundsException) GetShortfall() float64 { return e.shortfall }

type AccountNotFoundException struct {
	PaymentException
}

func NewAccountNotFoundException(id int64) *AccountNotFoundException {
	return &AccountNotFoundException{
		PaymentException: PaymentException{msg: "No account with id=" + strconv.FormatInt(id, 10)},
	}
}

type Ui struct{}

func (u *Ui) ShowTopUp(shortfall float64) {
	fmt.Println("Show top-up prompt: need $" + formatDouble(shortfall) + " more")
}

func (u *Ui) ShowGenericError(message string) {
	fmt.Println("Show generic error: " + message)
}

type PaymentServiceDemo struct{}

func (s *PaymentServiceDemo) Transfer(from, to int64, amount float64) error {
	if amount > 200 {
		return NewInsufficientFundsException(amount - 200)
	}
	if to == 99 {
		return NewAccountNotFoundException(to)
	}
	return nil
}

func handle(ui *Ui, err error) {
	switch e := err.(type) {
	case *InsufficientFundsException:
		ui.ShowTopUp(e.GetShortfall())
	case PaymentError:
		ui.ShowGenericError(e.Error())
	}
}

func main() {
	service := &PaymentServiceDemo{}
	ui := &Ui{}

	handle(ui, service.Transfer(1, 2, 500.0))
	handle(ui, service.Transfer(1, 99, 50.0))
}

```

#### Fail-fast vs graceful degradation

Two opposite philosophies for handling failures and both are right in different situations.

1. Fail-fast **Crash immediately on the first sign of something wrong. Makes bugs visible early, prevents corrupt state from spreading.
2. Right for:** invalid constructor arguments, missing required config, programming errors, startup checks.

**Graceful degradation **Catch the failure, log it, and continue with a reduced-quality response. Right for: optional external services, non-critical features, user-facing APIs where a partial result is better than nothing.

---

### 3. Global exception handlers

No matter how carefully you design per-layer handling, some exceptions escape to the top.

A global handler is the safety net it logs the failure, returns a clean error response to the caller, and prevents a raw stack trace from leaking to end users or API clients.

**javascript**

```javascript
@ControllerAdvice
class GlobalExceptionHandler {

    @ExceptionHandler(PaymentException.class)
    ResponseEntity<ErrorResponse> handlePayment(PaymentException e) {
        log.error("Payment error", e);
        return ResponseEntity.badRequest()
            .body(new ErrorResponse("PAYMENT_FAILED", e.getMessage()));
    }

    @ExceptionHandler(Exception.class)
    ResponseEntity<ErrorResponse> handleAll(Exception e) {
        log.error("Unexpected error", e);
        // never leak internal details to the client
        return ResponseEntity.internalServerError()
            .body(new ErrorResponse("INTERNAL_ERROR", "An unexpected error occurred"));
    }
}
```

**python**

```python
class PaymentException(Exception):
    pass


class ErrorResponse:
    def __init__(self, code: str, message: str):
        self.code = code
        self.message = message

    def __repr__(self):
        return f"ErrorResponse{{code={self.code}, message={self.message}}}"


class ResponseEntity:
    def __init__(self, status: int, body: ErrorResponse):
        self.status = status
        self.body = body

    @staticmethod
    def bad_request(body: ErrorResponse):
        return ResponseEntity(400, body)

    @staticmethod
    def internal_server_error(body: ErrorResponse):
        return ResponseEntity(500, body)

    def __repr__(self):
        return f"ResponseEntity{{status={self.status}, body={self.body}}}"


# simulates a framework-level global exception handler (e.g. @ControllerAdvice)
class GlobalExceptionHandler:
    def handle_payment(self, e: PaymentException):
        print(f"[log] Payment error: {e}")
        return ResponseEntity.bad_request(ErrorResponse("PAYMENT_FAILED", str(e)))

    def handle_all(self, e: Exception):
        print(f"[log] Unexpected error: {e}")
        # never leak internal details to the client
        return ResponseEntity.internal_server_error(ErrorResponse("INTERNAL_ERROR", "An unexpected error occurred"))

    # the framework routes to the most specific handler automatically
    def dispatch(self, e: Exception):
        if isinstance(e, PaymentException):
            return self.handle_payment(e)
        return self.handle_all(e)


if __name__ == "__main__":
    handler = GlobalExceptionHandler()

    try:
        raise PaymentException("card declined")
    except Exception as e:
        print(handler.dispatch(e))

    try:
        raise RuntimeError("null pointer somewhere")
    except Exception as e:
        print(handler.dispatch(e))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        GlobalExceptionHandler handler = new GlobalExceptionHandler();

        try {
            throw new PaymentException("card declined");
        } catch (Exception e) {
            System.out.println(handler.dispatch(e));
        }

        try {
            throw new RuntimeException("null pointer somewhere");
        } catch (Exception e) {
            System.out.println(handler.dispatch(e));
        }
    }
}

class PaymentException extends RuntimeException {
    PaymentException(String msg) { super(msg); }
}

class ErrorResponse {
    String code;
    String message;

    ErrorResponse(String code, String message) {
        this.code = code;
        this.message = message;
    }

    @Override
    public String toString() {
        return "ErrorResponse{code=" + code + ", message=" + message + "}";
    }
}

class ResponseEntity {
    int status;
    ErrorResponse body;

    ResponseEntity(int status, ErrorResponse body) {
        this.status = status;
        this.body = body;
    }

    static ResponseEntity badRequest(ErrorResponse body) { return new ResponseEntity(400, body); }
    static ResponseEntity internalServerError(ErrorResponse body) { return new ResponseEntity(500, body); }

    @Override
    public String toString() {
        return "ResponseEntity{status=" + status + ", body=" + body + "}";
    }
}

// simulates a framework-level global exception handler (e.g. @ControllerAdvice)
class GlobalExceptionHandler {

    ResponseEntity handlePayment(PaymentException e) {
        System.out.println("[log] Payment error: " + e.getMessage());
        return ResponseEntity.badRequest(new ErrorResponse("PAYMENT_FAILED", e.getMessage()));
    }

    ResponseEntity handleAll(Exception e) {
        System.out.println("[log] Unexpected error: " + e.getMessage());
        // never leak internal details to the client
        return ResponseEntity.internalServerError(new ErrorResponse("INTERNAL_ERROR", "An unexpected error occurred"));
    }

    // the framework routes to the most specific handler automatically
    ResponseEntity dispatch(Exception e) {
        if (e instanceof PaymentException) {
            return handlePayment((PaymentException) e);
        }
        return handleAll(e);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class PaymentException : public std::runtime_error {
public:
    explicit PaymentException(const std::string& msg) : std::runtime_error(msg) {}
};

class ErrorResponse {
public:
    std::string code;
    std::string message;
    ErrorResponse(const std::string& code, const std::string& message) : code(code), message(message) {}
};

std::ostream& operator<<(std::ostream& os, const ErrorResponse& r) {
    os << "ErrorResponse{code=" << r.code << ", message=" << r.message << "}";
    return os;
}

class ResponseEntity {
public:
    int status;
    ErrorResponse body;
    ResponseEntity(int status, ErrorResponse body) : status(status), body(body) {}

    static ResponseEntity badRequest(ErrorResponse body) { return ResponseEntity(400, body); }
    static ResponseEntity internalServerError(ErrorResponse body) { return ResponseEntity(500, body); }
};

std::ostream& operator<<(std::ostream& os, const ResponseEntity& r) {
    os << "ResponseEntity{status=" << r.status << ", body=" << r.body << "}";
    return os;
}

// simulates a framework-level global exception handler (e.g. @ControllerAdvice)
class GlobalExceptionHandler {
public:
    ResponseEntity handlePayment(const PaymentException& e) {
        std::cout << "[log] Payment error: " << e.what() << std::endl;
        return ResponseEntity::badRequest(ErrorResponse("PAYMENT_FAILED", e.what()));
    }

    ResponseEntity handleAll(const std::exception& e) {
        std::cout << "[log] Unexpected error: " << e.what() << std::endl;
        // never leak internal details to the client
        return ResponseEntity::internalServerError(ErrorResponse("INTERNAL_ERROR", "An unexpected error occurred"));
    }

    // the framework routes to the most specific handler automatically
    ResponseEntity dispatch(const std::exception& e) {
        if (const auto* pe = dynamic_cast<const PaymentException*>(&e)) {
            return handlePayment(*pe);
        }
        return handleAll(e);
    }
};

int main() {
    GlobalExceptionHandler handler;

    try {
        throw PaymentException("card declined");
    } catch (const std::exception& e) {
        std::cout << handler.dispatch(e) << std::endl;
    }

    try {
        throw std::runtime_error("null pointer somewhere");
    } catch (const std::exception& e) {
        std::cout << handler.dispatch(e) << std::endl;
    }

    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        GlobalExceptionHandler handler = new GlobalExceptionHandler();

        try
        {
            throw new PaymentException("card declined");
        }
        catch (Exception e)
        {
            Console.WriteLine(handler.Dispatch(e));
        }

        try
        {
            throw new Exception("null pointer somewhere");
        }
        catch (Exception e)
        {
            Console.WriteLine(handler.Dispatch(e));
        }
    }
}

class PaymentException : Exception
{
    public PaymentException(string msg) : base(msg) { }
}

class ErrorResponse
{
    public string Code;
    public string Message;

    public ErrorResponse(string code, string message)
    {
        Code = code;
        Message = message;
    }

    public override string ToString()
    {
        return "ErrorResponse{code=" + Code + ", message=" + Message + "}";
    }
}

class ResponseEntity
{
    public int Status;
    public ErrorResponse Body;

    public ResponseEntity(int status, ErrorResponse body)
    {
        Status = status;
        Body = body;
    }

    public static ResponseEntity BadRequest(ErrorResponse body) { return new ResponseEntity(400, body); }
    public static ResponseEntity InternalServerError(ErrorResponse body) { return new ResponseEntity(500, body); }

    public override string ToString()
    {
        return "ResponseEntity{status=" + Status + ", body=" + Body + "}";
    }
}

class GlobalExceptionHandler
{
    public ResponseEntity HandlePayment(PaymentException e)
    {
        Console.WriteLine("[log] Payment error: " + e.Message);
        return ResponseEntity.BadRequest(new ErrorResponse("PAYMENT_FAILED", e.Message));
    }

    public ResponseEntity HandleAll(Exception e)
    {
        Console.WriteLine("[log] Unexpected error: " + e.Message);
        return ResponseEntity.InternalServerError(new ErrorResponse("INTERNAL_ERROR", "An unexpected error occurred"));
    }

    public ResponseEntity Dispatch(Exception e)
    {
        PaymentException payment = e as PaymentException;
        if (payment != null)
        {
            return HandlePayment(payment);
        }
        return HandleAll(e);
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strconv"
)

type PaymentException struct {
	msg string
}

func (e *PaymentException) Error() string { return e.msg }

type ErrorResponse struct {
	code    string
	message string
}

func (r ErrorResponse) String() string {
	return "ErrorResponse{code=" + r.code + ", message=" + r.message + "}"
}

type ResponseEntity struct {
	status int
	body   ErrorResponse
}

func BadRequest(body ErrorResponse) ResponseEntity { return ResponseEntity{status: 400, body: body} }

func InternalServerError(body ErrorResponse) ResponseEntity {
	return ResponseEntity{status: 500, body: body}
}

func (r ResponseEntity) String() string {
	return "ResponseEntity{status=" + strconv.Itoa(r.status) + ", body=" + r.body.String() + "}"
}

type GlobalExceptionHandler struct{}

func (h *GlobalExceptionHandler) HandlePayment(e *PaymentException) ResponseEntity {
	fmt.Println("[log] Payment error: " + e.Error())
	return BadRequest(ErrorResponse{code: "PAYMENT_FAILED", message: e.Error()})
}

func (h *GlobalExceptionHandler) HandleAll(e error) ResponseEntity {
	fmt.Println("[log] Unexpected error: " + e.Error())
	return InternalServerError(ErrorResponse{code: "INTERNAL_ERROR", message: "An unexpected error occurred"})
}

func (h *GlobalExceptionHandler) Dispatch(e error) ResponseEntity {
	var payment *PaymentException
	if errors.As(e, &payment) {
		return h.HandlePayment(payment)
	}
	return h.HandleAll(e)
}

func main() {
	handler := &GlobalExceptionHandler{}

	fmt.Println(handler.Dispatch(&PaymentException{msg: "card declined"}))
	fmt.Println(handler.Dispatch(errors.New("null pointer somewhere")))
}

```

### 

## 2. Logging discipline

Exception handling and logging are inseparable. The most common logging mistake is logging the same exception at multiple layers you get five lines of stack trace in your logs for a single payment failure, all saying slightly different things.

**The rule is simple:** log once, at the boundary where the exception is finally handled.

- Log at the boundary, once.**The layer that handles the exception (not re-throws it) writes the log line. Inner layers translate and re-throw silently.
- Include the original cause.**Always pass the root exception as the second argument to the logger `log.error("msg", e)` so the full stack trace appears in the log.
- Use structured context.**Log the relevant IDs alongside the message: account ID, transaction ID, user ID. Makes filtering logs in production 10× faster.
- Never log then re-throw.**Writing`log.error(e); throw e;`then logging again one layer up produces duplicate stack traces and hides which layer actually owns the problem.
- Never log then swallow.**Writing`log.warn(e)`and returning a fallback when the failure was actually serious misleads whoever reads the logs into thinking the system handled it gracefully.
- Choose the right log level.**`ERROR`for failures that need human attention.`WARN`for expected degraded states.`INFO`for normal but notable events.`DEBUG`for trace data. Miscategorised levels drown alert dashboards in noise.

**javascript**

```javascript
// Inner layer — translate only, NO logging here

class PaymentService {
    void transfer(long from, long to, double amount) throws PaymentException {
        try {
            repo.findById(from).debit(amount);
        } catch (DataAccessException e) {
            throw new PaymentException("Transfer failed", e); // no log here
        }
    }
}

// Boundary layer — log ONCE here with full context

class PaymentController {
    Response transfer(Request req) {
        try {
            service.transfer(req.from, req.to, req.amount);
            return Response.ok();
        } catch (PaymentException e) {
            log.error("Transfer failed from={} to={} amount={}",
                      req.from, req.to, req.amount, e); // context + cause
            return Response.error(400, e.getMessage());
        }
    }
}
```

**python**

```python
class DataAccessException(Exception):
    pass


class PaymentException(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


class Account:
    def __init__(self, account_id: int, balance: float):
        self.account_id = account_id
        self.balance = balance

    def debit(self, amount: float):
        if amount > self.balance:
            raise DataAccessException(f"Insufficient balance for account {self.account_id}")
        self.balance -= amount


class AccountRepository:
    def find_by_id(self, account_id: int) -> Account:
        return Account(account_id, 100.0)


# Inner layer - translate only, NO logging here
class PaymentService:
    def __init__(self):
        self.repo = AccountRepository()

    def transfer(self, from_id: int, to_id: int, amount: float):
        try:
            self.repo.find_by_id(from_id).debit(amount)
        except DataAccessException as e:
            raise PaymentException("Transfer failed", e) from e  # no log here


class Request:
    def __init__(self, from_id: int, to_id: int, amount: float):
        self.from_id = from_id
        self.to_id = to_id
        self.amount = amount


class Response:
    def __init__(self, status: int, message: str):
        self.status = status
        self.message = message

    @staticmethod
    def ok():
        return Response(200, "OK")

    @staticmethod
    def error(status: int, message: str):
        return Response(status, message)

    def __repr__(self):
        return f"Response{{status={self.status}, message={self.message}}}"


# Boundary layer - log ONCE here with full context
class PaymentController:
    def __init__(self):
        self.service = PaymentService()

    def transfer(self, req: Request):
        try:
            self.service.transfer(req.from_id, req.to_id, req.amount)
            return Response.ok()
        except PaymentException as e:
            print(f"[log] Transfer failed from={req.from_id} to={req.to_id} "
                  f"amount={req.amount:.2f} cause={e}")  # context + cause
            return Response.error(400, str(e))


if __name__ == "__main__":
    controller = PaymentController()
    print(controller.transfer(Request(1, 2, 500.0)))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentController controller = new PaymentController();
        System.out.println(controller.transfer(new Request(1, 2, 500.0)));
    }
}

class DataAccessException extends RuntimeException {
    DataAccessException(String msg) { super(msg); }
}

class PaymentException extends RuntimeException {
    PaymentException(String msg, Throwable cause) { super(msg, cause); }
}

class Account {
    long id;
    double balance;
    Account(long id, double balance) { this.id = id; this.balance = balance; }
    void debit(double amount) {
        if (amount > balance) {
            throw new DataAccessException("Insufficient balance for account " + id);
        }
        balance -= amount;
    }
}

class AccountRepository {
    Account findById(long id) {
        return new Account(id, 100.0);
    }
}

// Inner layer - translate only, NO logging here

class PaymentService {
    private final AccountRepository repo = new AccountRepository();

    void transfer(long from, long to, double amount) {
        try {
            repo.findById(from).debit(amount);
        } catch (DataAccessException e) {
            throw new PaymentException("Transfer failed", e); // no log here
        }
    }
}

class Request {
    long from, to;
    double amount;
    Request(long from, long to, double amount) { this.from = from; this.to = to; this.amount = amount; }
}

class Response {
    int status;
    String message;
    private Response(int status, String message) { this.status = status; this.message = message; }
    static Response ok() { return new Response(200, "OK"); }
    static Response error(int status, String message) { return new Response(status, message); }
    @Override
    public String toString() { return "Response{status=" + status + ", message=" + message + "}"; }
}

// Boundary layer - log ONCE here with full context

class PaymentController {
    private final PaymentService service = new PaymentService();

    Response transfer(Request req) {
        try {
            service.transfer(req.from, req.to, req.amount);
            return Response.ok();
        } catch (PaymentException e) {
            System.out.printf("[log] Transfer failed from=%d to=%d amount=%.2f cause=%s%n",
                      req.from, req.to, req.amount, e.getMessage()); // context + cause
            return Response.error(400, e.getMessage());
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
#include <cstdio>

class DataAccessException : public std::runtime_error {
public:
    explicit DataAccessException(const std::string& msg) : std::runtime_error(msg) {}
};

class PaymentException : public std::runtime_error {
public:
    explicit PaymentException(const std::string& msg) : std::runtime_error(msg) {}
};

class Account {
public:
    long id;
    double balance;
    Account(long id, double balance) : id(id), balance(balance) {}
    void debit(double amount) {
        if (amount > balance) {
            throw DataAccessException("Insufficient balance for account " + std::to_string(id));
        }
        balance -= amount;
    }
};

class AccountRepository {
public:
    Account findById(long id) {
        return Account(id, 100.0);
    }
};

// Inner layer - translate only, NO logging here
class PaymentService {
    AccountRepository repo;
public:
    void transfer(long from, long to, double amount) {
        try {
            Account account = repo.findById(from);
            account.debit(amount);
        } catch (const DataAccessException& e) {
            throw PaymentException("Transfer failed"); // no log here
        }
    }
};

struct Request {
    long from, to;
    double amount;
    Request(long from, long to, double amount) : from(from), to(to), amount(amount) {}
};

struct Response {
    int status;
    std::string message;
    static Response ok() { return Response{200, "OK"}; }
    static Response error(int status, const std::string& message) { return Response{status, message}; }
};

std::ostream& operator<<(std::ostream& os, const Response& r) {
    os << "Response{status=" << r.status << ", message=" << r.message << "}";
    return os;
}

// Boundary layer - log ONCE here with full context
class PaymentController {
    PaymentService service;
public:
    Response transfer(const Request& req) {
        try {
            service.transfer(req.from, req.to, req.amount);
            return Response::ok();
        } catch (const PaymentException& e) {
            char buf[128];
            snprintf(buf, sizeof(buf), "[log] Transfer failed from=%ld to=%ld amount=%.2f cause=%s",
                     req.from, req.to, req.amount, e.what()); // context + cause
            std::cout << buf << std::endl;
            return Response::error(400, e.what());
        }
    }
};

int main() {
    PaymentController controller;
    std::cout << controller.transfer(Request(1, 2, 500.0)) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentController controller = new PaymentController();
        Console.WriteLine(controller.Transfer(new Request(1, 2, 500.0)));
    }
}

class DataAccessException : Exception
{
    public DataAccessException(string msg) : base(msg) { }
}

class PaymentException : Exception
{
    public PaymentException(string msg, Exception cause) : base(msg, cause) { }
}

class Account
{
    public long Id;
    public double Balance;

    public Account(long id, double balance)
    {
        Id = id;
        Balance = balance;
    }

    public void Debit(double amount)
    {
        if (amount > Balance)
        {
            throw new DataAccessException("Insufficient balance for account " + Id);
        }
        Balance -= amount;
    }
}

class AccountRepository
{
    public Account FindById(long id)
    {
        return new Account(id, 100.0);
    }
}

class PaymentService
{
    private readonly AccountRepository repo = new AccountRepository();

    public void Transfer(long from, long to, double amount)
    {
        try
        {
            repo.FindById(from).Debit(amount);
        }
        catch (DataAccessException e)
        {
            throw new PaymentException("Transfer failed", e);
        }
    }
}

class Request
{
    public long From;
    public long To;
    public double Amount;

    public Request(long from, long to, double amount)
    {
        From = from;
        To = to;
        Amount = amount;
    }
}

class Response
{
    public int Status;
    public string Message;

    private Response(int status, string message)
    {
        Status = status;
        Message = message;
    }

    public static Response Ok() { return new Response(200, "OK"); }
    public static Response Error(int status, string message) { return new Response(status, message); }

    public override string ToString()
    {
        return "Response{status=" + Status + ", message=" + Message + "}";
    }
}

class PaymentController
{
    private readonly PaymentService service = new PaymentService();

    public Response Transfer(Request req)
    {
        try
        {
            service.Transfer(req.From, req.To, req.Amount);
            return Response.Ok();
        }
        catch (PaymentException e)
        {
            Console.WriteLine(string.Format(CultureInfo.InvariantCulture,
                "[log] Transfer failed from={0} to={1} amount={2:F2} cause={3}",
                req.From, req.To, req.Amount, e.Message));
            return Response.Error(400, e.Message);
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
	"strconv"
)

type DataAccessException struct {
	msg string
}

func (e *DataAccessException) Error() string { return e.msg }

type PaymentException struct {
	msg   string
	cause error
}

func (e *PaymentException) Error() string { return e.msg }
func (e *PaymentException) Unwrap() error { return e.cause }

type Account struct {
	id      int64
	balance float64
}

func (a *Account) Debit(amount float64) error {
	if amount > a.balance {
		return &DataAccessException{msg: "Insufficient balance for account " + strconv.FormatInt(a.id, 10)}
	}
	a.balance -= amount
	return nil
}

type AccountRepository struct{}

func (r *AccountRepository) FindByID(id int64) *Account {
	return &Account{id: id, balance: 100.0}
}

type PaymentService struct {
	repo *AccountRepository
}

func (s *PaymentService) Transfer(from, to int64, amount float64) error {
	err := s.repo.FindByID(from).Debit(amount)
	var dataErr *DataAccessException
	if errors.As(err, &dataErr) {
		return &PaymentException{msg: "Transfer failed", cause: err}
	}
	return err
}

type Request struct {
	from   int64
	to     int64
	amount float64
}

type Response struct {
	status  int
	message string
}

func ResponseOk() Response { return Response{status: 200, message: "OK"} }

func ResponseError(status int, message string) Response {
	return Response{status: status, message: message}
}

func (r Response) String() string {
	return "Response{status=" + strconv.Itoa(r.status) + ", message=" + r.message + "}"
}

type PaymentController struct {
	service *PaymentService
}

func (c *PaymentController) Transfer(req Request) Response {
	err := c.service.Transfer(req.from, req.to, req.amount)
	if err == nil {
		return ResponseOk()
	}
	var payErr *PaymentException
	if errors.As(err, &payErr) {
		fmt.Printf("[log] Transfer failed from=%d to=%d amount=%.2f cause=%s\n",
			req.from, req.to, req.amount, payErr.Error())
		return ResponseError(400, payErr.Error())
	}
	panic(err)
}

func main() {
	controller := &PaymentController{service: &PaymentService{repo: &AccountRepository{}}}
	fmt.Println(controller.Transfer(Request{from: 1, to: 2, amount: 500.0}))
}

```

---

## 3. Exception messages

A good exception message is a first-responder tool. Someone reads it at 2 AM during an incident. It must tell them what happened, which entity was involved, and what value caused the failure without requiring them to read source code.

1. Include the offending value:**`"Transfer amount -50.0 must be positive"` not just`"Invalid amount"`
2. Include the entity ID:**`"Account id=4821 not found"` something you can paste into a database query immediately
3. State the constraint that was violated:**`"Transfer $1500.00 exceeds daily limit $1000.00"` tells you both what happened and why it was wrong
4. Never include passwords, tokens, or PII **in exception messages they end up in logs, which end up in log aggregators, which are far less secured than your database
5. Avoid vague messages:**`"Something went wrong"`,`"Error occurred"`,`"Failed"` these are noise that make log search impossible

---

## 4. Common design mistakes

**Mistake 1: exception hierarchy too deep**

Five levels of inheritance for exceptions that all end in the same log line. If you never catch the subclass differently from the parent, the subclass adds nothing. Keep hierarchies flat  one or two levels below the module base is almost always enough.

---

**Mistake 2: using exceptions for flow control**

Throwing`ItemNotFoundException`to signal "this item simply doesn't exist in a cache lookup" and then catching it one line later to return a default is not exception handling it is a slow, misleading goto. Use`Optional`, a sentinel value, or a boolean return for expected absence.

---

**Mistake 3: leaking internal exception types across module boundaries**

Letting`SQLException`propagate from the repository layer to the controller, or letting a`std::filesystem::filesystem_error`reach your REST handler, couples layers that should be independent. Always translate at the boundary.

---

**Mistake 4: catching then re-throwing without chaining**

In Python,`raise PaymentError("failed")`inside an except block silently drops the original traceback.

In Java,`throw new PaymentException("failed")`without passing the caught exception as a cause loses the root. Both make post-incident debugging dramatically harder. Always chain: pass the cause explicitly.

---

**Mistake 5: no global handler in a web service**

Any unhandled exception that reaches an HTTP framework without a global handler either returns a raw 500 with a stack trace (security leak) or silently returns a 200 with an empty body (worse). Always wire a catch-all handler that returns a clean error shape and logs the details.

---

**Mistake 6: retry without idempotency check**

Catching a timeout and retrying a payment transfer without verifying idempotency can charge a user twice. Transient failures that touch mutable state need a token-based deduplication strategy before the retry is safe.

---

## 5. Design checklist

- One base per module **Each module or service has its own base exception class. Callers import that, not the implementation details underneath.
- Translate at layer boundaries **Catch the lower layer's exception type, throw your own. The root cause travels as a chained cause, not as a leaked type.
- Global safety net **Every web service has a catch-all handler that logs the full trace and returns a sanitised error response never a raw stack trace.
- Log once at the boundary **Inner layers translate silently. The outermost handler that resolves the exception writes the one log line with context IDs and the original cause.
- Message tells the story **Every exception message includes the entity, the offending value, and the constraint violated. No vague strings, no PII.
- Fail-fast on programming errors **Null arguments, invalid config, broken invariants throw immediately. Don't let corrupt state propagate silently through the system.
