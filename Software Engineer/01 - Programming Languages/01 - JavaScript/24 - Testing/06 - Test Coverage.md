# Test Coverage

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-test-coverage

Assertions confirmed whether an individual claim about a value actually held true without ever measuring how much of the surrounding code those assertions actually touched.

Test coverage answers exactly that question instead by measuring how much of a codebase's actual lines and branches a test suite genuinely exercises while it runs.

![A coverage tool tracks which lines executed while a test suite runs](../images/js-test-coverage/1789585105792-275057801.png)

*It reports a percentage of how much code was actually exercised*

---

## 1. What Test Coverage Actually Measures

Coverage counts how many lines of a file actually ran during a test suite and divides that count by the file's total line count to produce a percentage.

```javascript
function coveragePercent(linesRun, totalLines) {
    return (linesRun / totalLines) * 100;
}
console.log(coveragePercent(8, 10) === 80);
```

---

## 2. Different Coverage Metrics

Line coverage counts executed lines branch coverage counts executed conditional paths and function coverage counts functions that were actually called at least once.

![Coverage tools report several different metrics rather than just one number](../images/js-test-coverage/1789585106937-351705456.png)

*Each metric measures a slightly different angle of how thoroughly code was tested*

```javascript
let metrics = {
    lines: "which individual lines ran",
    branches: "which conditional paths were taken",
    functions: "which functions were actually called"
};
console.log(Object.keys(metrics).length === 3);
```

---

## 3. Branch Coverage In Detail

A single if statement actually has two separate branches and a test suite only reaching one of them still leaves the other branch's own behavior completely unverified.

![An if statement has a true branch and a false branch to cover](../images/js-test-coverage/1789585107704-259943887.png)

*Testing only one branch leaves the other one's behavior unverified*

```javascript
function classify(n) {
    if (n >= 0) {
        return "non negative";
    } else {
        return "negative";
    }
}
console.log(classify(5) === "non negative");
console.log(classify(-5) === "negative");
```

> 💡 **What Is Test Coverage?**
> 
> Test coverage measures how much of a codebase's lines branches and functions a test suite actually exercises while it runs and reports that as a percentage. Different metrics like line and branch coverage each measure a slightly different angle.

---

## 4. High Coverage Doesn't Guarantee Correctness

A line simply running during a test proves nothing about whether that line's actual result was ever checked which is exactly why high coverage alone never guarantees genuinely correct behavior.

![High coverage only proves a line ran not that its result was actually verified](../images/js-test-coverage/1789585108505-807247977.png)

*This is exactly why coverage alone never guarantees genuinely correct behavior*

```javascript
function add(a, b) {
    return a + b;
}
add(2, 3);
console.log("this line ran but the result was never actually checked");
```

---

## 5. Reading A Coverage Report

A typical coverage report lists each file's percentage alongside the exact line numbers that never actually ran letting a developer see precisely where testing gaps remain.

```javascript
let report = {
    file: "calculator.js",
    percent: 75,
    uncoveredLines: [12, 18, 25]
};
console.log(report.uncoveredLines.length === 3);
```

---

## 6. Setting A Coverage Threshold

Many projects set a minimum coverage threshold that fails a build whenever coverage drops below it which keeps testing effort from quietly slipping over time.

| Metric | Common Threshold |
|---|---|
| Lines | 80 percent or higher |
| Branches | 70 percent or higher |

> **100 Percent Coverage Is Rarely The Real Goal**
> 
> Chasing 100 percent coverage often wastes effort testing trivial code while a more realistic threshold focused on meaningful logic tends to catch far more real bugs.

---

## 7. An Analogy For Test Coverage

Test coverage behaves like a map showing exactly which rooms in a house a cleaning crew actually entered without ever confirming those rooms were cleaned thoroughly.

> 💡 **An Analogy For Test Coverage**
> 
> Test coverage is like a map showing exactly which rooms a cleaning crew actually entered. It reveals which areas were reached at all but never confirms those rooms were actually cleaned thoroughly once inside.

---

## 8. Function Coverage Specifically

Function coverage checks whether every declared function was actually called at least once catching an entire unused helper that line coverage alone might overlook.

```javascript
function used() {
    return "called";
}
function unused() {
    return "never called";
}
console.log(used() === "called");
console.log(typeof unused === "function");
```

---

## 9. Common Mistakes

- Treating a high coverage percentage as proof the code is actually correct
- Writing a test that runs a line without ever asserting anything about its result
- Chasing 100 percent coverage instead of focusing testing effort on meaningful logic
- Ignoring branch coverage while only tracking a simpler line coverage number

---

## 10. Key Takeaways

- Test coverage measures how much code a test suite actually exercises
- Line branch and function coverage each measure a slightly different angle
- A single if statement has two separate branches both worth testing
- High coverage never guarantees genuinely correct behavior on its own
- A coverage threshold keeps testing effort from quietly slipping over time

