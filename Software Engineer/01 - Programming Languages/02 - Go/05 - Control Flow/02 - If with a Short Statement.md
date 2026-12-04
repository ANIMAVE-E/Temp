# If with a Short Statement

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-if-with-a-short-statement

Go lets you run one short statement at the start of an if line before the condition. The statement usually declares a variable that the condition then checks. The variable lives only inside that if and its else blocks so it never leaks into the rest of the function.

![One if line runs strconv.Atoi to get room and err and then checks err so bad input is reported and good input uses room safely](../images/go-if-with-a-short-statement/overview.png)

*A short statement followed by its condition*

This lesson shows the form and its scope rules and the two places you will meet it every day. Those are error checks and map lookups. You will also chain several short statements in one if else ladder.

---

## 1. Why Put a Statement in the if

Many checks need a value that is only useful for that check. Declaring it above the if keeps it alive for the rest of the function where it only adds clutter.

### 1.1 A story from Gaya

> 💡 **Step by Step**
> 
> - Vikash runs a guest house near the Mahabodhi Temple in Gaya with rooms on two floors.
> - Pilgrims book by typing a room number on a tablet at the front desk.
> - His first script declared err and room and rate at the top and reused err in five places so one bug hid another.
> - His developer Priti moved each value into the if line that checks it and every check became self contained.

### 1.2 A token at the counter

> 💡 **Think of It Like This**
> 
> Think of a token you get at a temple shoe counter. You get it when you hand over your shoes and you return it when you collect them. It is useless anywhere else in town.
> 
> **A short statement variable is that token. It is created as you enter the if and it is valid only inside the if and its else blocks. When you leave the block the token is gone.**

---

## 2. The Form

A semicolon separates the short statement from the condition.

```go
if room, err := strconv.Atoi(text); err != nil {
	fmt.Println("bad room number:", err)
} else {
	fmt.Println("room", room)
}
```

- The statement runs first and then the condition is checked.
- The statement can be a short declaration or an assignment or a function call.
- Variables declared there are visible in the if block and in every else if and else block.
- They are gone after the final closing brace.

![Inside if guests 4 the if and else blocks both see guests but after the closing brace Go reports undefined guests](../images/go-if-with-a-short-statement/scope.png)

*Where a short statement variable can be used*

```plaintext
./main.go:9:14: undefined: guests
```

---

## 3. Two Everyday Uses

You will write these two patterns more than any other kind of check.

### 3.1 Checking an error

```go
if err := saveBooking(b); err != nil {
	return err
}
```

The error exists only for the check. Nothing later can use a stale error by mistake.

### 3.2 Looking up a map

```go
if rate, ok := tariff[room]; ok {
	fmt.Println("rate is", rate)
}
```

The second value `ok` is true when the key exists. Maps and this comma ok form get a full module later.

---

## 4. Chaining Short Statements

Every else if may have its own short statement. Values from earlier links in the chain stay visible in later ones.

![For text 305 Atoi succeeds then the tariff lookup fails so it reports room does not exist while other inputs reach the bill check](../images/go-if-with-a-short-statement/chain.png)

*A ladder of checks with a fresh value at each step*

---

## 5. A Guest House Booking Program

Priti's program checks four typed room numbers with one ladder. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"strconv"
)

func main() {
	tariff := map[int]int{101: 1200, 102: 1500, 201: 2200}
	requests := []string{"101", "201", "305", "2O1"}

	for _, text := range requests {
		if room, err := strconv.Atoi(text); err != nil {
			fmt.Printf("%-4s bad room number: %v\n", text, err)
		} else if rate, ok := tariff[room]; !ok {
			fmt.Printf("%-4s room %d does not exist\n", text, room)
		} else if nights := 3; rate*nights > 5000 {
			fmt.Printf("%-4s room %d for %d nights = Rs %d (ask for advance)\n", text, room, nights, rate*nights)
		} else {
			fmt.Printf("%-4s room %d for %d nights = Rs %d\n", text, room, nights, rate*nights)
		}
	}

	if guests := 4; guests > 3 {
		fmt.Println("Extra bed needed for", guests, "guests")
	}
}
```

Save it as rooms.go and run `go run rooms.go` to see this output.

```plaintext
101  room 101 for 3 nights = Rs 3600
201  room 201 for 3 nights = Rs 6600 (ask for advance)
305  room 305 does not exist
2O1  bad room number: strconv.Atoi: parsing "2O1": invalid syntax
Extra bed needed for 4 guests
```

1. 101 parses and exists and 3 nights cost 3600 so it is a normal bill.
2. 201 costs 6600 for 3 nights which is over 5000 so an advance is requested.
3. 305 parses but is not in the tariff map.
4. 2O1 has a letter O instead of a zero so Atoi fails first.
5. `room` from the first link is still visible in every later link.
6. The last if declares guests only for that check.

Try these changes yourself.

- Add room 202 at 1800 rupees and book it.
- Change nights to 5 and see which bookings now need an advance.
- Print room after the loop body ends and read the error.

---

## 6. Common Mistakes

These cause confusion when people first use the form.

- Expecting the variable to exist after the if ends.
- Shadowing an outer err with `:=` and then checking the outer one later.
- Packing a long calculation into the short statement until the line is hard to read.
- Forgetting the semicolon between the statement and the condition.

> **Golden Rule**
> 
> Declare a value in the if line when it is needed only for that check. Declare it above the if when later code needs it.

---

## 7. Interview Questions

These come up in Go code reading rounds.

| Question | Short answer |
|---|---|
| What separates the short statement from the condition? | A semicolon |
| Where is the declared variable visible? | In the if block and all its else blocks |
| Why use if err := f(); err != nil? | It keeps err scoped to the one check |
| Can an else if declare a new value? | Yes. Each link may declare new values |
| What does ok mean in if v, ok := m[k]; ok? | It is true when the key exists in the map |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- if statement; condition runs the statement first.
- Variables declared there live only in the if and else blocks.
- The form is standard for error checks and map lookups.
- Each else if can declare fresh values too.
- Keep the statement short so the line stays readable.

The next lesson **Switch Statement** shows a cleaner way to choose between many fixed values.

