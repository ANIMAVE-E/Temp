# Pipelines

*Go › Concurrency Patterns*

Source: https://algorithmxlr8.io/languages/go/module-18-concurrency-patterns/go-pipelines

A pipeline is a chain of stages joined by channels. Each stage is a goroutine that reads values from the channel before it and does one job and sends the result to the next channel. Stages run at the same time so while one bale is being graded the next is already being cleaned.

![A source stage sends raw bales to a clean stage that sends them to a grade stage whose output main prints and sums](../images/go-pipelines/overview.png)

*A pipeline passes each item through a chain of stages*

This lesson shows the shape of a pipeline stage and the rule that each stage owns and closes its output. You will learn how to stop every stage early with a done channel so no goroutine is left blocked. The demo cleans and grades cotton bales at a ginning yard.

---

## 1. The Problem

A long function that does every step for every item is hard to change and runs one step at a time.

### 1.1 A story from Hubli

> 💡 **Step by Step**
> 
> - Prashant runs a cotton ginning yard in Hubli that weighs and cleans and grades every bale.
> - His developer Vidya found all three steps inside one long loop that nobody wanted to touch.
> - She split the loop into three stages linked by channels so each step lives in its own small function.
> - Adding a new moisture check later meant writing one more stage and plugging it into the chain.

> 💡 **Think of It Like This**
> 
> Think of the yard itself. One team unloads bales and puts them on a belt. The next team removes trash and weighs the clean cotton. The last team stamps the grade. Each team works on a different bale at the same moment.
> 
> **Each team is a stage. The belts between teams are channels. Working on different bales at once is why a pipeline is concurrent. The yard closing at the end of the day is the done channel that tells every team to stop.**

---

## 2. Shape of a Stage

Every stage follows the same template.

```go
func clean(done <-chan struct{}, in <-chan bale) <-chan bale {
	out := make(chan bale)
	go func() {
		defer close(out)
		for b := range in {
			select {
			case out <- b:
			case <-done:
				return
			}
		}
	}()
	return out
}
```

| Rule | Why |
|---|---|
| Take an input as receive only | The stage cannot close or write to it by mistake |
| Make and return its own output | Callers can only read from it |
| Close the output with defer | The next stage's range ends cleanly |
| Select on done when sending | The stage can quit if nobody reads any more |

Because each stage takes a channel and returns a channel you can nest the calls and read the chain from inside out.

---

## 3. Stopping Early

If the consumer stops reading the stages before it would block forever on their sends.

![main reads two bales and closes the stop channel which wakes the select in every stage so source and clean and grade all return and close their outputs and no goroutine is left blocked](../images/go-pipelines/cancel.png)

*Closing a done channel stops every stage*

1. main reads only the first two graded bales.
2. It closes the stop channel to say no more values are wanted.
3. Each stage is blocked on a send or about to send and its select now sees stop is closed.
4. Each stage returns and its deferred close runs so the stage after it also finishes.

Real services pass a `context.Context` and select on `ctx.Done()` in the same way.

---

## 4. Full Demo Program

This program runs on any recent Go version.

```go
package main

import "fmt"

type bale struct {
	id    int
	kg    int
	grade string
	netKg int
}

func source(done <-chan struct{}, kgs ...int) <-chan bale {
	out := make(chan bale)
	go func() {
		defer close(out)
		for i, kg := range kgs {
			select {
			case out <- bale{id: i + 1, kg: kg}:
			case <-done:
				return
			}
		}
	}()
	return out
}

func clean(done <-chan struct{}, in <-chan bale) <-chan bale {
	out := make(chan bale)
	go func() {
		defer close(out)
		for b := range in {
			b.netKg = b.kg * 96 / 100
			select {
			case out <- b:
			case <-done:
				return
			}
		}
	}()
	return out
}

func grade(done <-chan struct{}, in <-chan bale) <-chan bale {
	out := make(chan bale)
	go func() {
		defer close(out)
		for b := range in {
			b.grade = "B"
			if b.netKg >= 165 {
				b.grade = "A"
			}
			select {
			case out <- b:
			case <-done:
				return
			}
		}
	}()
	return out
}

func main() {
	done := make(chan struct{})
	total := 0
	for b := range grade(done, clean(done, source(done, 170, 180, 160, 175))) {
		fmt.Printf("bale %d: %d kg raw, %d kg net, grade %s\n", b.id, b.kg, b.netKg, b.grade)
		total += b.netKg
	}
	close(done)
	fmt.Println("net cotton:", total, "kg")

	stop := make(chan struct{})
	sample := grade(stop, clean(stop, source(stop, 190, 150, 185, 170, 160)))
	first := <-sample
	second := <-sample
	close(stop)
	fmt.Println("sample bales:", first.id, second.id, "then stopped early")
}
```

Save it as cotton.go and run `go run -race cotton.go` to see the output below.

```plaintext
bale 1: 170 kg raw, 163 kg net, grade B
bale 2: 180 kg raw, 172 kg net, grade A
bale 3: 160 kg raw, 153 kg net, grade B
bale 4: 175 kg raw, 168 kg net, grade A
net cotton: 656 kg
sample bales: 1 2 then stopped early
```

1. The source sends four raw bales with ids.
2. clean keeps 96 percent of the weight as net cotton.
3. grade marks 165 kg net or more as grade A.
4. A single item moves through stages in order so the output order matches the input order.
5. The second pipeline is stopped after two bales by closing its stop channel.

Try these changes yourself.

- Add a `moisture` stage between clean and grade.
- Remove the select on done in grade and think about where it would block after the early stop.
- Start two clean stages and merge them with the merge function from the previous lesson.

---

## 5. Common Mistakes

Pipelines leak goroutines when shutdown is forgotten.

- Sending without a select on done so stages block forever when the reader quits.
- Closing an input channel from inside the stage that reads it.
- Forgetting to close the output so the next range never ends.
- Making stages so tiny that channel overhead costs more than the work.

> **Golden Rule**
> 
> Each stage owns and closes its output and every send also listens to a done channel or a context.

---

## 6. Interview Questions

Pipelines often appear in system design rounds for Go roles.

| Question | Short answer |
|---|---|
| What is a pipeline in Go? | A chain of goroutine stages linked by channels |
| Who closes a stage's output? | The stage itself with a deferred close |
| How do you stop a pipeline early? | Close a done channel or cancel a context that every stage selects on |
| Why does order stay the same in a simple pipeline? | Each stage handles items one at a time in arrival order |
| How do you speed up a slow stage? | Fan it out to several goroutines and fan the results back in |

---

## 7. Quick Revision

Five points to remember.

- A stage reads an input channel and returns its own output channel.
- Each stage closes its output when it finishes.
- Stages work on different items at the same time.
- A done channel or context lets every stage stop early.
- Slow stages can be fanned out and fanned in.

The next lesson **Rate Limiting** controls how fast work is allowed to flow.

