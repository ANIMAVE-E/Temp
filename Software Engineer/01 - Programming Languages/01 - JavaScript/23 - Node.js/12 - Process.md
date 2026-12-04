# Process

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-process

Environment variables already introduced process.env as one small piece of a much larger object sitting globally available inside every Node script.

This closing topic covers that full process object directly since it describes the currently running Node instance itself and exposes several useful tools for working with it.

![process describes the currently running Node instance](../images/js-process/1789584354708-660586969.png)

*It's available globally inside every script without any require needed*

---

## 1. process Is A Global Object

Unlike fs or path process never needs a require call since Node makes it globally available inside every single script automatically.

```javascript
console.log(typeof process);
console.log(typeof require("process"));
```

---

## 2. Reading Command Line Arguments With argv

process.argv is an array where the first two entries are the node executable path and the script's own path while every entry after that holds an actual command line argument.

![process.argv holds the node path the script path and any extra arguments](../images/js-process/1789584356415-961110863.png)

*Extra arguments passed on the command line start from index two onward*

```javascript
console.log(Array.isArray(process.argv));
console.log(process.argv.length >= 2);
```

---

## 3. The Current Working Directory

process.cwd returns the directory a script was actually launched from which can differ entirely from __dirname whenever a script is run from somewhere else on disk.

```javascript
console.log(typeof process.cwd());
console.log(process.cwd().length > 0);
```

> 💡 **What Is process?**
> 
> process is a global object describing the currently running Node instance available inside every script without any require. It exposes tools like argv for command line arguments cwd for the working directory and exit for ending the script.

---

## 4. Ending A Script With process.exit

process.exit immediately ends a running script accepting a numeric exit code where zero conventionally signals success and any nonzero value signals some kind of failure.

![process.exit ends a script immediately with a given numeric exit code](../images/js-process/1789584357432-640432118.png)

*Zero conventionally signals success while nonzero signals a failure*

```javascript
console.log("about to exit");
process.exit(0);
console.log("this line never actually runs");
```

---

## 5. Running Cleanup With The exit Event

A listener attached to process's own exit event runs right before the process actually terminates which is useful for a final synchronous cleanup step.

```javascript
process.on("exit", (code) => {
    console.log("exiting with code", code);
});
console.log("main script running");
```

---

## 6. console.log Versus process.stdout.write

console.log adds a trailing newline and accepts multiple arguments automatically while process.stdout.write writes exactly the given string with no extra formatting added.

![console.log and process.stdout.write both ultimately write through stdout](../images/js-process/1789584358315-844785160.png)

*console.log simply adds convenient formatting process.stdout.write does not*

```javascript
process.stdout.write("no newline here");
process.stdout.write(" and this continues the same line\n");
console.log("this line adds its own newline automatically");
```

---

## 7. Memory Usage And Uptime

process.memoryUsage reports how much memory the current process is consuming while process.uptime reports how many seconds it has been running so far.

```javascript
let usage = process.memoryUsage();
console.log(typeof usage.heapUsed);
console.log(typeof process.uptime());
```

> **Handling Uncaught Errors**
> 
> Attaching a listener to process's uncaughtException event lets a script log a fatal error before it actually crashes though fixing the error itself is always the better long term solution.

---

## 8. An Analogy For The process Object

The process object behaves like a control panel mounted directly onto the currently running program exposing switches and readouts for exactly what that program is doing right now.

> 💡 **An Analogy For process**
> 
> The process object is like a control panel mounted onto the currently running program. It exposes switches like exit and readouts like uptime describing exactly what the running program is doing right now.

---

## 9. Common Mistakes

- Forgetting process.argv's first two entries aren't actual user supplied arguments
- Calling process.exit inside async code before a pending operation actually finishes
- Confusing process.cwd with __dirname when they point to different locations
- Relying on uncaughtException as a routine substitute for proper error handling

---

## 10. Key Takeaways

- process is a global object describing the currently running Node instance
- process.argv holds the node path the script path and any extra arguments
- process.exit ends a script immediately with a given numeric exit code
- The exit event lets a script run final cleanup right before termination
- process.memoryUsage and process.uptime report on the running process itself

