# Defining Interfaces

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-defining-interfaces

An interface describes behaviour. It is a list of method signatures with a name. Any type that has those methods can be used where the interface is expected. This lets one function work with many different types without knowing their details.

![Truck and Rail both have Cost and Name so they satisfy the Shipper interface which the cheapest function uses](../images/go-defining-interfaces/overview.png)

*An interface lists methods and many types can satisfy it*

This lesson shows how to declare an interface and use it as a parameter and a variable. You will see what an interface value holds inside. The demo picks the cheapest way to ship raisins from a warehouse.

---

## 1. Why Interfaces

Code that depends on one concrete type is hard to extend.

### 1.1 A story from Sangli

> 💡 **Step by Step**
> 
> - Sachin ships raisins from a cold storage in Sangli to buyers across India.
> - His cost function accepted only a `Truck` parameter.
> - When the railway offered a cheaper rate for big loads he had to copy the whole function.
> - Madhuri defined a `Shipper` interface so one function now compares any carrier.

### 1.2 A plug socket

> 💡 **Think of It Like This**
> 
> A wall socket does not care whether you plug in a fan or a phone charger or a mixer. It only cares that the plug has the right pins. Any device with those pins can use the socket.
> 
> **The socket shape is the interface type. The pins are the methods. Each device is a concrete type. Plugging in a device is assigning a value to a variable of the interface type.**

---

## 2. Declaring an Interface

Use `type` with the `interface` keyword and list methods. Give it a name that describes what the values are able to perform.

```go
type Shipper interface {
	Cost(kg int) int
	Name() string
}
```

Each line is a method name with its parameters and results. There are no bodies and no fields. A type satisfies Shipper when it has both methods with exactly these signatures.

| Convention | Example |
|---|---|
| One method interfaces end in er | `Reader` and `Writer` and `Stringer` |
| Keep interfaces small | One to three methods is typical |
| Define where they are used | The consumer package declares what it needs |
| Accept interfaces | Functions take an interface parameter |
| Return concrete types | Constructors return the real struct |

---

## 3. Using an Interface

An interface type can be used anywhere a type is allowed.

- As a parameter so a function accepts any matching type.
- As a slice element type such as `[]Shipper` to hold different types together.
- As a variable that can be reassigned to different types over time.
- As a return type when the caller should only see behaviour.

Calling `s.Cost(kg)` on an interface runs the method of whatever type is stored inside. This is called dynamic dispatch. The caller never needs a switch over types.

---

## 4. Inside an Interface Value

An interface variable holds two things.

![A Shipper variable starts with nil type and nil value and after assigning a Truck it holds the dynamic type main.Truck and the dynamic value so s.Cost calls Truck.Cost](../images/go-defining-interfaces/value.png)

*An interface value is a type plus a value*

The first word records the dynamic type of the stored value. The second word points to the value itself. A zero interface has both words nil so `s == nil` reports `true`. The `%T` verb prints the dynamic type.

---

## 5. Full Demo Program

This program compares carriers for a raisin shipment. It runs on Go 1.22 or newer.

```go
package main

import "fmt"

type Shipper interface {
	Cost(kg int) int
	Name() string
}

type Truck struct{ PerKg int }

func (t Truck) Cost(kg int) int { return kg * t.PerKg }
func (t Truck) Name() string    { return "truck" }

type Rail struct {
	PerKg int
	Fixed int
}

func (r Rail) Cost(kg int) int { return r.Fixed + kg*r.PerKg }
func (r Rail) Name() string    { return "rail" }

func cheapest(kg int, options []Shipper) Shipper {
	best := options[0]
	for _, s := range options[1:] {
		if s.Cost(kg) < best.Cost(kg) {
			best = s
		}
	}
	return best
}

func main() {
	options := []Shipper{Truck{PerKg: 6}, Rail{PerKg: 3, Fixed: 1500}}

	for _, kg := range []int{200, 800} {
		for _, s := range options {
			fmt.Printf("%d kg by %s: Rs %d\n", kg, s.Name(), s.Cost(kg))
		}
		fmt.Println("pick:", cheapest(kg, options).Name())
	}

	var s Shipper
	fmt.Println("nil interface:", s == nil)
	s = Truck{PerKg: 5}
	fmt.Printf("holds %T with cost %d\n", s, s.Cost(10))
}
```

Save it as raisins.go and run `go run raisins.go` to see this output.

```plaintext
200 kg by truck: Rs 1200
200 kg by rail: Rs 2100
pick: truck
800 kg by truck: Rs 4800
800 kg by rail: Rs 3900
pick: rail
nil interface: true
holds main.Truck with cost 50
```

1. Truck and Rail each have Cost and Name so both fit in a `[]Shipper`.
2. For 200 kg the truck is cheaper because rail has a fixed charge.
3. For 800 kg the lower rail rate wins.
4. `cheapest` never mentions Truck or Rail by name.
5. A new Shipper variable is nil and later holds a Truck whose type `%T` prints.

Try these changes yourself.

- Add a Courier type with a flat cost and put it in the options.
- Remove the Name method from Rail and read the compile error.
- Call `s.Cost(10)` before assigning s and watch the panic.

---

## 6. Common Mistakes

Interface design mistakes often come from other languages.

- Writing huge interfaces with ten methods that few types can satisfy.
- Declaring an interface next to its only implementation before anyone needs it.
- Calling a method on a nil interface value.
- Returning an interface from a constructor when a concrete type would work fine.

> **Golden Rule**
> 
> Keep interfaces small and define them where they are used. Accept interfaces and return concrete types.

---

## 7. Interview Questions

Interface questions appear in every Go interview.

| Question | Short answer |
|---|---|
| What is an interface in Go? | A named set of method signatures |
| What does an interface value hold? | A dynamic type and a dynamic value |
| What is the zero value of an interface? | nil with no type and no value |
| Why keep interfaces small? | More types can satisfy them and they are easier to mock |
| Where should interfaces be defined? | In the package that uses them |

---

## 8. Quick Revision

Five interface basics.

- An interface lists method signatures and holds no fields.
- Any type with those methods can be stored in an interface variable.
- Calling a method dispatches to the stored type at run time.
- An interface value holds a dynamic type and a value.
- Small interfaces defined by the consumer are idiomatic Go.

The next lesson **Implicit Implementation** explains how types satisfy interfaces without ever saying so.

