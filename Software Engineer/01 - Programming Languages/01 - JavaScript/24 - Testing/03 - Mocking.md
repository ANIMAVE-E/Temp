# Mocking

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-mocking

Integration testing deliberately kept every real piece wired together confirming they actually work correctly as a genuine combination.

Mocking takes the opposite approach on purpose by swapping a real dependency out for a fake stand in whenever a test needs to isolate just one piece of code cleanly.

![Mocking replaces a real dependency with a fake stand in for a test](../images/js-mocking/1789584821776-559006504.png)

*This lets a test isolate just one piece of code cleanly on its own*

---

## 1. Why A Test Would Mock Something

A real dependency is often slow unpredictable or costly to call repeatedly which makes replacing it with a fake far more practical for a test that needs to run quickly and reliably.

![A test mocks a dependency that's slow unpredictable or costly to call](../images/js-mocking/1789584823063-542332293.png)

*This keeps the test itself fast reliable and repeatable*

```javascript
function getCurrentYear() {
    return new Date().getFullYear();
}
function mockGetCurrentYear() {
    return 2026;
}
console.log(typeof mockGetCurrentYear());
console.log(mockGetCurrentYear() === 2026);
```

---

## 2. Writing A Simple Mock Function By Hand

A mock at its simplest is just a plain function that returns a fixed predetermined value instead of performing whatever real work the actual dependency would normally do.

![A mock function returns a fixed predetermined value every single time](../images/js-mocking/1789584824207-264142427.png)

*It never performs whatever real work the actual dependency would normally do*

```javascript
function fetchUserFromDatabase(id) {
    throw new Error("this would hit a real database");
}
function mockFetchUser(id) {
    return { id, name: "Maya" };
}
let user = mockFetchUser(1);
console.log(user.name === "Maya");
```

---

## 3. Injecting A Dependency To Make Mocking Possible

A function accepting its dependency as a parameter rather than calling it directly makes swapping in a mock trivial since the function itself never knows which version it actually received.

![Passing a dependency in as a parameter makes swapping in a mock trivial](../images/js-mocking/1789584825108-854743967.png)

*The function itself never knows whether it received the real thing or a mock*

```javascript
function greetUser(fetchUser, id) {
    let user = fetchUser(id);
    return "hello " + user.name;
}
function mockFetchUser(id) {
    return { id, name: "Maya" };
}
console.log(greetUser(mockFetchUser, 1) === "hello Maya");
```

> 💡 **What Is Mocking?**
> 
> Mocking replaces a real dependency with a fake stand in returning a fixed predetermined value for a test. This isolates the code actually being tested from a dependency that's slow unpredictable or costly to call repeatedly.

---

## 4. Tracking Whether A Mock Was Actually Called

A mock can record its own call count and arguments which lets a test confirm the code being tested actually invoked that dependency the correct number of times.

```javascript
function createMock() {
    let calls = [];
    let mock = function (arg) {
        calls.push(arg);
        return "mocked";
    };
    mock.calls = calls;
    return mock;
}
let mockFn = createMock();
mockFn("first");
mockFn("second");
console.log(mockFn.calls.length === 2);
console.log(mockFn.calls[0] === "first");
```

---

## 5. Mocking A Function That Fails

A mock can also simulate an error condition by throwing on purpose which lets a test confirm the surrounding code actually handles that failure correctly.

```javascript
function mockFailingFetch() {
    throw new Error("network error");
}
function safeFetch(fetchFn) {
    try {
        return fetchFn();
    } catch (e) {
        return "fallback value";
    }
}
console.log(safeFetch(mockFailingFetch) === "fallback value");
```

---

## 6. Mocking Versus Stubbing

A stub simply returns a canned value with no real behavior at all while a mock also tracks how it was called which lets a test verify actual interaction rather than only the returned result.

| Term | Focus |
|---|---|
| Stub | returning a canned value |
| Mock | tracking how it was called |

> **Real Frameworks Provide Built In Mocking Tools**
> 
> Jest and Vitest both ship a built in mocking API automating exactly this same hand rolled call tracking pattern with a much richer feature set.

---

## 7. An Analogy For Mocking

A mock behaves like a stunt double standing in for the real actor during a risky scene letting the rest of production continue safely and predictably.

> 💡 **An Analogy For Mocking**
> 
> A mock is like a stunt double standing in for the real actor during a risky scene. The rest of the production continues safely and predictably without needing the genuine actor to be present for every single take.

---

## 8. Restoring The Real Implementation After A Test

A well behaved test restores any real function it swapped out once the test finishes so a later test doesn't accidentally keep running against a leftover mock.

```javascript
let real = {
    getValue: () => "real value"
};
let original = real.getValue;
real.getValue = () => "mocked value";
console.log(real.getValue() === "mocked value");
real.getValue = original;
console.log(real.getValue() === "real value");
```

---

## 9. Common Mistakes

- Mocking so much of a system that a test stops actually testing anything real
- Forgetting a mock's fixed return value might not match every real scenario
- Never verifying a mock was actually called when that call mattered for the test
- Confusing a plain stub's canned return value with a mock's call tracking ability

---

## 10. Key Takeaways

- Mocking replaces a real dependency with a fake stand in for a test
- A mock typically returns a fixed value instead of performing real work
- Injecting a dependency as a parameter makes swapping in a mock straightforward
- A mock can track its own call count and arguments for a test to verify
- A stub returns a canned value while a mock also tracks how it was called

