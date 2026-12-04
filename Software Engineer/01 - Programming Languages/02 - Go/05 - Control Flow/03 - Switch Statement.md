# Switch Statement

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-switch-statement

A switch statement compares one value against a list of cases and runs the first case that matches. It replaces a long chain of if and else if checks with a cleaner list. Go's switch stops after the matching case on its own so you never forget a `break`.

![switch kind compares memu against each case and the passenger or memu case runs giving Platform 7 while unmatched kinds go to default](../images/go-switch-statement/overview.png)

*A switch choosing one case*

This lesson covers the switch syntax and cases with several values and the `default` branch. You will learn why Go has no automatic fall through and when the `fallthrough` keyword is useful.

---

## 1. Why switch Exists

When one value decides between many fixed options an if chain repeats the same variable on every line.

### 1.1 A story from Gorakhpur

> 💡 **Step by Step**
> 
> - Sanjay plans platform use at a busy junction in Gorakhpur with trains of many kinds.
> - His tool had a twelve line if chain that compared the train kind again and again.
> - A typo in one comparison sent passenger trains to the express platform for a morning.
> - His developer Archana rewrote it as a switch and each kind now appears once in a neat list.

### 1.2 A railway enquiry board

> 💡 **Think of It Like This**
> 
> Think of the board at a station entrance that lists each kind of train next to a platform number. You find your train kind once and walk to that platform. If your train is not listed you go to the enquiry counter.
> 
> **The board is the switch statement. Each row is one branch. The enquiry counter is the default branch for anything that does not match.**

---

## 2. Syntax

A switch names a value and then lists cases.

```go
switch kind {
case "superfast", "intercity":
	return "Platform 1"
case "express":
	return "Platform 3"
default:
	return "Enquiry counter"
}
```

- Cases are checked from top to bottom and the first match runs.
- One case may list several values separated by commas.
- `default` runs when nothing matches. It is optional and can sit anywhere.
- Two constant cases with the same value fail to compile with a duplicate case error.
- A switch may start with a short statement such as `switch day := today(); day {`.

---

## 3. No Automatic Fall Through

In C and Java a case keeps running into the next one unless you write `break`. Go turns that rule around.

![In C and Java a case without break runs into the next case while in Go a case stops on its own and control moves after the switch](../images/go-switch-statement/nofall.png)

*Go cases stop on their own*

A missing break was one of the most common bugs in C. Go removes the bug by making every case end on its own. You may still write `break` to leave a switch early.

---

## 4. The fallthrough Keyword

Sometimes you do want a case to continue into the next one. Write `fallthrough` as the last statement of that branch.

![With level 2 case 2 runs and fallthrough moves into case 1 without checking it while case 3 is skipped](../images/go-switch-statement/fall.png)

*How fallthrough moves into the next case*

- fallthrough jumps into the following branch without checking its value.
- It must be the last statement in its branch.
- It cannot be used in the last branch of a switch statement.
- Real code uses it rarely. A case with several values is usually clearer.

---

## 5. A Junction Platform Program

Archana's program assigns platforms and builds a security checklist with fallthrough. Any recent Go release can run it.

```go
package main

import "fmt"

func platform(kind string) string {
	switch kind {
	case "superfast", "intercity":
		return "Platform 1"
	case "express":
		return "Platform 3"
	case "passenger", "memu":
		return "Platform 7"
	default:
		return "Enquiry counter"
	}
}

func main() {
	trains := []string{"superfast", "express", "memu", "goods"}
	for _, t := range trains {
		fmt.Printf("%-9s -> %s\n", t, platform(t))
	}

	level := 2
	fmt.Print("Checks for level ", level, ":")
	switch level {
	case 3:
		fmt.Print(" bomb squad")
		fallthrough
	case 2:
		fmt.Print(" dog squad")
		fallthrough
	case 1:
		fmt.Print(" bag scan")
	}
	fmt.Println()

	switch day := "Sunday"; day {
	case "Saturday", "Sunday":
		fmt.Println(day, "is a weekend timetable")
	default:
		fmt.Println(day, "is a weekday timetable")
	}
}
```

Save it as platforms.go and run `go run platforms.go` to see this output.

```plaintext
superfast -> Platform 1
express   -> Platform 3
memu      -> Platform 7
goods     -> Enquiry counter
Checks for level 2: dog squad bag scan
Sunday is a weekend timetable
```

1. superfast matches the first branch and goods matches nothing so it gets the enquiry counter.
2. Each case returns at once so no break is needed.
3. Level 2 starts at case 2 and fallthrough also runs the bag scan.
4. Level 3 would add the bomb squad and then fall through to both lower cases.
5. The last switch declares day in its short statement and matches the weekend branch.

Try these changes yourself.

- Add a festival special kind that also goes to Platform 1.
- Set level to 3 and then to 1 and predict the checks.
- Write the same case value twice and read the duplicate case error.

---

## 6. Common Mistakes

These come from habits formed in other languages.

- Adding `break` at the end of every branch out of habit.
- Expecting cases to fall through as in C.
- Using fallthrough and expecting the next case value to be checked.
- Forgetting a default case when unknown values should be reported.

> **Golden Rule**
> 
> List every value a case should catch with commas and add a default that handles unknown input clearly.

---

## 7. Interview Questions

Switch behaviour is a classic Go interview check.

| Question | Short answer |
|---|---|
| Do Go switch cases fall through? | No. Each case stops on its own |
| How do you match several values in one case? | List them with commas |
| What does fallthrough do? | Runs the following branch without a check |
| Is default required? | No. It is optional and runs when nothing matches |
| Can switch have a short statement? | Yes. switch x := f(); x { ... } |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- switch compares one value against cases from top to bottom.
- A case can list several values with commas.
- Cases stop on their own so break is rarely needed.
- fallthrough enters the next case body without a check.
- default handles every value no case lists.

The next lesson **Switch without a Condition** turns switch into a tidy replacement for long if else chains.

