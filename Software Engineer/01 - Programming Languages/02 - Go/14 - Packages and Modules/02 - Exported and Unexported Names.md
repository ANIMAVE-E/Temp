# Exported and Unexported Names

*Go › Packages and Modules*

Source: https://algorithmxlr8.io/languages/go/module-14-packages-and-modules/go-exported-and-unexported-names

Go has no public or private keywords. Visibility depends on one simple thing: the first letter of a name. A name that starts with a capital letter is exported and other packages can use it. A name that starts with a small letter stays inside its own package.

![Inside package wallet the names starting with capitals like Wallet New TopUp Owner and MinTopUp are visible to main while balance fits and maxBalance stay hidden](../images/go-exported-and-unexported-names/overview.png)

*Only capitalised names leave the package*

This lesson explains the capital letter rule for every kind of name and how it protects the inside of a package. You will see what the compiler says when you reach for a hidden name and why JSON encoding skips unexported fields. The demo is a small metro fare wallet.

---

## 1. The Problem

If every part of a package is reachable then every caller can break its rules.

### 1.1 A story from Vijayawada

> 💡 **Step by Step**
> 
> - Srinivas runs a prepaid fare card counter for city buses in Vijayawada.
> - His first wallet code let any package set the balance field directly.
> - A report script added refunds straight to that field and skipped the two thousand rupee limit.
> - His developer Bhavani renamed the field to start with a small letter and made every change go through a TopUp method with checks.

> 💡 **Think of It Like This**
> 
> Think of a bank branch. The counter in front is open to every customer. The strong room behind it is open only to staff of that branch.
> 
> **The counter is the set of exported names. The strong room holds the unexported names. Bank staff are the code inside the package. Customers are other packages that can only use what the counter offers.**

---

## 2. The Capital Letter Rule

The rule applies to every name declared at package level and to fields and methods.

| Name | Starts with | Visible outside wallet |
|---|---|---|
| Wallet type | Capital W | Yes |
| New function | Capital N | Yes |
| Owner field | Capital O | Yes |
| balance field | Small b | No |
| fits method | Small f | No |
| maxBalance const | Small m | No |

1. Visibility is per package and not per file or per type.
2. Every file in the same package sees every name in it.
3. Local variables inside functions are never visible outside anyway so the rule does not matter there.
4. Letters from other scripts that are not upper case count as unexported.

---

## 3. Protecting State

The common pattern is an exported type with unexported fields and exported methods.

![main calls the exported TopUp which uses the unexported fits method and updates the unexported balance field while a direct access to w.balance is a compile error](../images/go-exported-and-unexported-names/access.png)

*Callers go through exported methods to reach hidden state*

1. main can call `TopUp` because it starts with a capital letter.
2. Inside the package `TopUp` freely uses `fits` and `balance`.
3. The limit check can no longer be skipped because no outside code touches the field.
4. An exported `New` function sets up a valid value since outside code cannot fill hidden fields.

If main tries to read the field or call the method directly the build stops.

```go
fmt.Println(w.Owner, "has", w.balance)
fmt.Println(w.fits(10))
```

```plaintext
# example.com/fares
./main.go:15:32: w.balance undefined (type *wallet.Wallet has no field or method balance, but does have method Balance)
./main.go:16:16: w.fits undefined (cannot refer to unexported method fits)
```

---

## 4. Full Demo Program

The wallet package hides its balance and limit. The module needs Go 1.22 or newer as written in go.mod.

```go
package wallet

import "errors"

const MinTopUp = 10

const maxBalance = 2000

var ErrLimit = errors.New("wallet limit reached")

type Wallet struct {
	Owner   string
	balance int
}

func New(owner string) *Wallet {
	return &Wallet{Owner: owner}
}

func (w *Wallet) TopUp(amount int) error {
	if amount < MinTopUp {
		return errors.New("top up too small")
	}
	if !w.fits(amount) {
		return ErrLimit
	}
	w.balance += amount
	return nil
}

func (w *Wallet) Balance() int {
	return w.balance
}

func (w *Wallet) fits(amount int) bool {
	return w.balance+amount <= maxBalance
}
```

main lives in the module root and imports the wallet package.

```go
package main

import (
	"encoding/json"
	"fmt"

	"example.com/fares/wallet"
)

func main() {
	w := wallet.New("Bhavani")
	fmt.Println("top up 5:", w.TopUp(5))
	fmt.Println("top up 500:", w.TopUp(500))
	fmt.Println("top up 1600:", w.TopUp(1600))
	fmt.Println(w.Owner, "has", w.Balance())
	fmt.Println("minimum:", wallet.MinTopUp)

	data, _ := json.Marshal(w)
	fmt.Println("json:", string(data))
}
```

Run `go run .` from the module folder to get this output.

```plaintext
top up 5: top up too small
top up 500: <nil>
top up 1600: wallet limit reached
Bhavani has 500
minimum: 10
json: {"Owner":"Bhavani"}
```

1. A top up of five is below the exported minimum of ten so it fails.
2. A top up of 500 passes both checks and the balance becomes 500.
3. Adding 1600 would cross the hidden limit of 2000 so `ErrLimit` comes back.
4. main reads the balance only through the exported `Balance` method.
5. `json.Marshal` lives in another package so it sees only `Owner` and leaves out the balance.

Try these changes yourself.

- Rename `Owner` to `owner` and see both the compile error in main and the empty JSON.
- Add an exported `Spend` method that refuses to go below zero.
- Export the limit as a constant and print it from main.

---

## 5. Common Mistakes

The rule is simple yet it still trips people up.

- Expecting JSON or other encoders to include fields that start with a small letter.
- Exporting every field by habit and losing the chance to enforce rules.
- Returning an unexported type from an exported function so callers cannot name it in their own code.
- Thinking visibility is per file when it is per package.

> **Golden Rule**
> 
> Export the smallest useful surface. Keep fields unexported and offer methods that keep the value valid.

---

## 6. Interview Questions

These are quick checks of Go fundamentals.

| Question | Short answer |
|---|---|
| How does Go decide if a name is public? | A name starting with an upper case letter is exported |
| Is visibility per file or per package? | Per package. All files in a package see each other |
| Why does JSON skip some struct fields? | Encoders in other packages cannot see unexported fields |
| How do callers create a value with hidden fields? | Through an exported constructor such as New |
| Does Go have a private keyword? | No. Case of the first letter is the only rule |

---

## 7. Quick Revision

Keep these handy.

- Capital first letter means exported and small first letter means unexported.
- The rule covers types and functions and constants and variables and fields and methods.
- Visibility stops at the package and not at the file.
- Unexported fields plus exported methods protect the rules of a type.
- encoding/json only sees exported fields.

The next lesson **The init Function** shows code that runs automatically when a package is loaded.

