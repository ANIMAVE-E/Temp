# What is Go?

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-what-is-go

Go is a programming language made at Google for building fast and reliable server software. It was designed by Robert Griesemer, Rob Pike and Ken Thompson in 2007 and released as open source in 2009. Today it runs cloud tools like Docker and Kubernetes and the backend services of many large companies.

![Three pains at Google led to Go which gives fast builds and one binary and goroutines](../images/go-what-is-go/overview.png)

*Why Go was created and what it gives you*

This first lesson answers what Go is and why so many backend teams pick it. You will see how a Go program turns into a single file that you can copy to any server. You will also run a short program that already uses goroutines, the feature that made Go famous.

---

## 1. Real World Story and the Problem Go Solves

Every language exists because some team was unhappy with what they had. Go is no different.

### 1.1 A story from Nashik

> 💡 **Step by Step**
> 
> - Farhan runs a grocery delivery startup in Nashik that serves 40 local shops.
> - His order service was written in a scripting language and needed eight servers during the evening rush.
> - His developer Ishita rewrote the hot path in Go over three weeks.
> - The new service handled the same traffic on two servers and deployed as one file with no runtime to install.

### 1.2 The problem at Google

Around 2007 Google engineers waited a long time for huge C++ programs to compile. Java needed a heavy runtime and lots of setup code. Python was pleasant to write but slow for busy servers. The team wanted a language that felt light like Python and ran fast like C.

### 1.3 Why it matters for you

> 💡 **Think of It Like This**
> 
> Think of a pressure cooker in an Indian kitchen. It has very few parts and almost no settings. Anyone in the house can use it and it still cooks dal faster than an open pot.
> 
> **Go is that pressure cooker. Its few parts are the small set of keywords. The speed comes from compiling to machine code. And because anyone can use it teams can read each other's Go code easily.**

---

## 2. Core Ideas

Four ideas describe almost everything about Go.

### 2.1 Go is compiled

The Go compiler turns your code into machine code for a chosen operating system. The output is one executable file. You do not need Go installed on the server that runs it.

### 2.2 Go is statically typed

Every variable has a type that the compiler checks before the program runs. Many mistakes are caught at build time instead of at three in the morning in production. Go can still infer types so you rarely write them twice.

### 2.3 Go is small on purpose

The language has only 25 keywords. There is no class keyword and no inheritance. A tool called gofmt formats all Go code the same way so every project looks familiar.

### 2.4 Go has concurrency built in

A goroutine is a very light task that runs alongside other tasks. Channels let goroutines pass data to each other safely. Starting a goroutine costs a few kilobytes of memory so a server can run thousands of them.

| Trait | What it means for you |
|---|---|
| Compiled | Fast programs shipped as one file |
| Statically typed | Type errors are caught before the program runs |
| Garbage collected | No manual memory freeing like in C |
| Small language | Less to learn and easy to read code from others |
| Built in concurrency | Many tasks at once with goroutines and channels |

---

## 3. How a Go Program Runs

Running Go code has two clear stages. First you build and then you run.

![A main.go file goes through go build and comes out as one binary that runs on a Linux server with no Go installed](../images/go-what-is-go/build.png)

*From source code to a binary that runs anywhere*

1. You write code in a file that ends with .go.
2. You run `go build` and the compiler checks types and produces a native binary.
3. You copy that single binary to a server or a container.
4. The operating system runs it directly with no interpreter in between.

During development you can use `go run main.go`. It builds into a temporary folder and runs the result in one step.

---

## 4. Where Go Fits in a Real System

Go is most at home on the server side of an application.

![Users reach Go API pods in a Kubernetes cluster that write to a database and publish events to a queue](../images/go-what-is-go/fit.png)

*A typical place for Go in a product*

A Go service usually sits between users and the data. It receives requests and talks to databases and queues. The tools that deploy it are often written in Go too.

---

## 5. Your First Go Program

Here is the smallest useful Go program.

```go
package main

import "fmt"

func main() {
	fmt.Println("Hello, Go!")
}
```

Save it as hello.go and run `go run hello.go` in a terminal. The output is below.

```plaintext
Hello, Go!
```

1. `package main` says this file builds into a program you can run.
2. `import "fmt"` brings in the standard package for printing text.
3. `func main` is where every Go program starts.
4. `fmt.Println` prints a line and adds a newline at the end.

---

## 6. A First Taste of Goroutines

This program adds up the day's orders for three shops at the same time. Each shop is handled by its own goroutine. The code needs Go 1.22 or newer and uses only the standard library.

```go
package main

import (
	"fmt"
	"sync"
)

type shop struct {
	name   string
	orders []int
}

func total(orders []int) int {
	sum := 0
	for _, amount := range orders {
		sum += amount
	}
	return sum
}

func main() {
	shops := []shop{
		{"Panchavati Store", []int{240, 180, 560}},
		{"College Road Mart", []int{999, 120}},
		{"Gangapur Kirana", []int{75, 310, 410, 95}},
	}

	totals := make([]int, len(shops))
	var wg sync.WaitGroup
	for i, s := range shops {
		wg.Add(1)
		go func() {
			defer wg.Done()
			totals[i] = total(s.orders)
		}()
	}
	wg.Wait()

	grand := 0
	for i, s := range shops {
		fmt.Printf("%-18s Rs %d\n", s.name, totals[i])
		grand += totals[i]
	}
	fmt.Printf("%-18s Rs %d\n", "All shops", grand)
}
```

Save the file as shops.go and run `go run shops.go` in a terminal. You will see this output.

```plaintext
Panchavati Store   Rs 980
College Road Mart  Rs 1119
Gangapur Kirana    Rs 890
All shops          Rs 2989
```

1. A `shop` struct groups a name with a list of order amounts.
2. The `total` function loops over the amounts and adds them.
3. The keyword `go` starts each total in its own goroutine.
4. A `sync.WaitGroup` makes main wait until every goroutine has finished.
5. Each goroutine writes to its own slot in `totals` so no two tasks touch the same memory.

Notice that the output order never changes. The goroutines may finish in any order but the final loop prints by index. Later modules explain goroutines and WaitGroups in full detail.

Try these changes yourself.

- Add a fourth shop and check that the grand total updates.
- Run `go build shops.go` and then run the binary it creates.
- Run `go run -race shops.go` to see the race detector report no problems.

---

## 7. Tools and Ecosystem

Go ships with most of what a team needs in one download.

- The go command builds code and runs tests and manages modules.
- gofmt formats code so style debates never happen in reviews.
- The standard library includes an HTTP server and JSON support and cryptography.
- pkg.go.dev is the official place to search and read about Go packages.

---

## 8. Strengths and Limits

No language fits every job and Go makes clear tradeoffs.

| Strengths | Limits |
|---|---|
| Fast startup and low memory use | Fewer features than Java or C# by design |
| One binary makes deployment simple | Error handling with if err != nil feels repetitive |
| Goroutines make concurrent servers easy | Not the first choice for desktop or mobile apps |
| Code from any team reads the same way | Machine learning libraries are far fewer than in Python |

Rust or C++ is the better pick when you need control over every byte of memory. Python wins for data science and quick scripts. Go shines for network services and command line tools.

---

## 9. Who Uses Go

Go powers a large part of modern cloud infrastructure.

- Docker and Kubernetes are both written in Go.
- Terraform and Prometheus are written in Go as well.
- Uber has written about running some of its highest traffic services in Go.
- Cloudflare uses Go for many internal services and tools.
- Dropbox moved its performance critical backend services from Python to Go.

---

## 10. Common Mistakes

These trip up almost everyone in the first week.

- Writing a package name other than main and wondering why go run refuses to start.
- Leaving an unused import or variable. Go treats both as compile errors.
- Treating goroutines as free and starting one per item without any limit.
- Fighting gofmt instead of letting the editor format on save.

> **Golden Rule**
> 
> If the compiler complains about an unused variable it is helping you. Remove the variable or use it and move on.

---

## 11. Interview Questions

These are asked often in Go backend interviews.

| Question | Short answer |
|---|---|
| Why was Go created? | To get fast builds and simple code for large server programs at Google |
| Is Go compiled or interpreted? | Compiled to native machine code as one binary |
| What is a goroutine? | A light task managed by the Go runtime and started with the go keyword |
| Does Go have classes? | No. It uses structs with methods and interfaces |
| How does Go manage memory? | With a garbage collector that runs alongside the program |

---

## 12. Quick Revision

Keep these points in mind before moving on.

- Go was designed at Google and released as open source in 2009.
- It compiles to one native binary that needs no runtime on the server.
- It is statically typed and garbage collected with only 25 keywords.
- Goroutines and channels make concurrent programs simple to write.
- Docker and Kubernetes and many backend services are written in Go.

The next lesson **Installing Go** sets up Go on your machine so you can build and run every example in this course.

