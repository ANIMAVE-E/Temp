# Format Verbs

*Go › Input and Output*

Source: https://algorithmxlr8.io/languages/go/module-4-input-and-output/go-format-verbs

A format verb is a short code that starts with a percent sign and tells Printf how to show the next value. `%d` prints a whole number and `%s` prints a string and `%v` prints anything in a sensible default way. Width and precision numbers between the percent sign and the letter control the layout.

![A format string with percent s and percent .2f matches each verb with the next value and prints Route City Centre fare 18.50](../images/go-format-verbs/overview.png)

*How Printf fills verbs with values*

This lesson groups the common verbs by the kind of value they print. You will learn width and padding and precision and how to build a neat aligned table. You will also see what Printf shows for a broken format.

---

## 1. Why Layout Matters

Reports read by people need columns that line up and numbers with a fixed number of decimals.

### 1.1 A story from Durgapur

> 💡 **Step by Step**
> 
> - Sourav manages a city bus depot in Durgapur and prints a daily report of routes and fares.
> - His first report used Println and every column started at a different place.
> - Fares printed as 18.5 on one line and 22 on another which confused the accounts team.
> - His developer Moumita rewrote it with width and precision verbs and the report now lines up like a printed timetable.

### 1.2 Filling a printed form

> 💡 **Think of It Like This**
> 
> Think of a printed railway reservation form. Each box has a fixed size and a label that says what goes inside such as name or age or a date.
> 
> **The format string is the printed form. Each verb is a labelled box. Width is the size of the box and precision is how many digits fit after the decimal point.**

---

## 2. General Verbs

These work with any value.

| Verb | Prints | For the bus struct |
|---|---|---|
| %v | Default format | {City Centre 42} |
| %+v | Adds field names | {Route:City Centre Seats:42} |
| %#v | Go syntax | main.bus{Route:"City Centre", Seats:42} |
| %T | The type | main.bus |
| %% | A literal percent sign | % |

Use `%+v` in logs and `%#v` when debugging since it shows exactly what Go sees.

---

## 3. Verbs by Kind of Value

Each family of types has its own verbs.

| Value | Verb | Example output |
|---|---|---|
| Integer | %d or %b or %o or %x or %X | 255 or 11111111 or 377 or ff or FF |
| Float | %f or %.2f or %e or %g | 18.456000 or 18.46 or 1.845600e+01 or 18.456 |
| String | %s or %q | Benachity or "Benachity" |
| Bool | %t | true |
| Rune | %c or %U | a letter or U+09AC |

- `%f` shows six decimals unless you give a precision.
- `%g` uses the shortest form that keeps the value exact.
- `%q` wraps a string in double quotes and escapes special characters.

---

## 4. Width and Precision and Flags

Numbers and flags between the percent sign and the verb shape the output.

![A verb is built from a percent sign then an optional flag then width then precision then the verb letter](../images/go-format-verbs/anatomy.png)

*The parts of a full format verb*

| Spec | Meaning | Example |
|---|---|---|
| %8.2f | Width 8 and two decimals | "   18.50" |
| %-12s | Width 12 and left aligned | "City Centre " |
| %6d | Width 6 and right aligned | "    14" |
| %06d | Width 6 padded with zeros | "000007" |

Numbers align to the right unless told otherwise. A minus flag moves text to the left which suits names in the first column.

---

## 5. A Depot Report Program

Moumita's program prints every verb from this lesson and then an aligned table. It needs any recent Go release and a terminal that shows Bengali text.

```go
package main

import "fmt"

type bus struct {
	Route string
	Seats int
}

func main() {
	b := bus{"City Centre", 42}
	fmt.Printf("%%v   %v\n", b)
	fmt.Printf("%%+v  %+v\n", b)
	fmt.Printf("%%#v  %#v\n", b)
	fmt.Printf("%%T   %T\n", b)

	n := 255
	fmt.Printf("%%d %d  %%b %b  %%o %o  %%x %x  %%X %X\n", n, n, n, n, n)

	fare := 18.456
	fmt.Printf("%%f %f  %%.2f %.2f  %%e %e  %%g %g\n", fare, fare, fare, fare)

	stop := "Benachity"
	fmt.Printf("%%s %s  %%q %q  %%t %t\n", stop, stop, true)
	fmt.Printf("%%c %c  %%U %U\n", 'ব', 'ব')

	fmt.Println("Depot report")
	fmt.Printf("|%-12s|%6s|%8s|\n", "Route", "Buses", "Fare")
	fmt.Printf("|%-12s|%6d|%8.2f|\n", "City Centre", 14, 18.5)
	fmt.Printf("|%-12s|%6d|%8.2f|\n", "Bidhannagar", 9, 22.0)
	fmt.Printf("|%-12s|%06d|%08.2f|\n", "Steel Gate", 7, 15.25)
}
```

Save it as depot.go and run `go run depot.go` to see this output.

```plaintext
%v   {City Centre 42}
%+v  {Route:City Centre Seats:42}
%#v  main.bus{Route:"City Centre", Seats:42}
%T   main.bus
%d 255  %b 11111111  %o 377  %x ff  %X FF
%f 18.456000  %.2f 18.46  %e 1.845600e+01  %g 18.456
%s Benachity  %q "Benachity"  %t true
%c ব  %U U+09AC
Depot report
|Route       | Buses|    Fare|
|City Centre |    14|   18.50|
|Bidhannagar |     9|   22.00|
|Steel Gate  |000007|00015.25|
```

1. `%%` prints a single percent sign so each line shows its own verb name.
2. 255 appears in decimal and binary and octal and two cases of hex.
3. `%.2f` rounds 18.456 to 18.46.
4. `%c` prints the Bengali letter and `%U` prints its code point.
5. Each table row uses the same widths so the bars line up.
6. The last row pads with zeros because of the `0` flag.

Try these changes yourself.

- Change `%-12s` to `%12s` and see the route names move right.
- Print the fare with `%.0f` and with `%10.3f`.
- Add a row with a route name longer than 12 characters and see what happens to the line.

---

## 6. When Verbs and Values Do Not Match

Printf never crashes on a bad format. It prints a marker inside the output instead.

![When verbs and values match the output is clean but too few values print MISSING and a wrong type prints the type name and go vet catches both](../images/go-format-verbs/errors.png)

*What Printf prints for a bad format*

```plaintext
5 %!d(MISSING)
%!d(string=five)
```

go vet reports these problems before the program runs. Moumita's report first had an int where `%8.2f` expected a float and vet flagged the line.

---

## 7. Common Mistakes

These show up in logs and reports everywhere.

- Passing an int to `%f` or a float to `%d`.
- Forgetting that width is a minimum. Longer values push the column wider.
- Using `%v` for money where `%.2f` is needed.
- Writing a single percent sign in text and getting a broken verb.

> **Golden Rule**
> 
> Run go vet on every change that touches a Printf call. It checks each verb against the type of its value.

---

## 8. Interview Questions

Format verbs come up in practical Go rounds.

| Question | Short answer |
|---|---|
| What does %v print? | The value in its default format |
| How do you print field names of a struct? | Use %+v |
| Which verb shows the type of a value? | %T |
| How do you left align a string in 10 spaces? | Use %-10s |
| Which verb gives a literal percent sign? | %% |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- %v and %+v and %#v and %T work with any value.
- %d and %x print integers and %f and %g print floats.
- %s and %q print strings and %t prints bools.
- Width sets a minimum size and precision sets decimals.
- A minus flag aligns left and a zero flag pads with zeros.

The next lesson **Reading Input with fmt.Scan** turns things around and reads values typed by the user.

