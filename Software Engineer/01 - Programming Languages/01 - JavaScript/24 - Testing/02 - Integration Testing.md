# Integration Testing

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-integration-testing

Unit testing isolated a single function completely on its own away from everything else surrounding it in a real application.

Integration testing takes the opposite approach by wiring several real pieces together and confirming that combination actually works correctly as a whole.

![An integration test wires several pieces of code together](../images/js-integration-testing/1789584710572-653276226.png)

*It confirms that combination actually works correctly as a whole*

---

## 1. What Integration Testing Actually Checks

An integration test confirms that two or more units correctly pass data between each other rather than checking either unit's own internal logic in isolation.

```javascript
function parseOrder(text) {
    let [item, quantity] = text.split(":");
    return { item, quantity: Number(quantity) };
}
function calculateTotal(order, pricePerItem) {
    return order.quantity * pricePerItem;
}
let order = parseOrder("apple:3");
let total = calculateTotal(order, 2);
console.log(total === 6);
```

---

## 2. A Small Multi Function System Under Test

A realistic integration test exercises a small chain of real functions together confirming the entire chain produces the correct final result end to end.

```javascript
function validateUser(user) {
    return typeof user.name === "string" && user.age >= 0;
}
function formatGreeting(user) {
    return "welcome " + user.name;
}
function processUser(user) {
    if (!validateUser(user)) {
        throw new Error("invalid user");
    }
    return formatGreeting(user);
}
console.log(processUser({ name: "Maya", age: 30 }) === "welcome Maya");
```

---

## 3. Integration Tests Using A Real Database Connection

A more realistic integration test often exercises a real file system database or network call rather than every dependency being faked which is exactly what separates it from a pure unit test.

```javascript
let fs = require("fs");
let path = require("path");
function saveUser(user, dir) {
    let filePath = path.join(dir, user.name + ".json");
    fs.writeFileSync(filePath, JSON.stringify(user));
    return filePath;
}
function loadUser(filePath) {
    let raw = fs.readFileSync(filePath, "utf8");
    return JSON.parse(raw);
}
let filePath = saveUser({ name: "Maya", age: 30 }, __dirname);
let loaded = loadUser(filePath);
console.log(loaded.name === "Maya");
fs.unlinkSync(filePath);
```

> 💡 **What Is Integration Testing?**
> 
> Integration testing confirms that two or more real pieces of code correctly work together rather than checking any single piece's internal logic in isolation. It often exercises a real file system database or network call too.

---

## 4. Real Pieces Versus Faked Pieces

An integration test deliberately keeps real pieces wired together while a unit test commonly replaces a dependency with a fake stand in to isolate exactly the one function actually being tested.

![An integration test uses real pieces while a unit test often replaces them with fakes](../images/js-integration-testing/1789584714594-551514697.png)

*Mocking covered in the next topic explains exactly how those fakes get built*

```javascript
function getDiscount(user) {
    return user.isMember ? 0.1 : 0;
}
function calculatePrice(price, user) {
    let discount = getDiscount(user);
    return price - price * discount;
}
console.log(calculatePrice(100, { isMember: true }) === 90);
```

---

## 5. The Testing Pyramid

A healthy test suite typically has many fast unit tests fewer integration tests and even fewer slow end to end tests since each layer trades speed for how realistic it actually is.

![A healthy test suite has many unit tests fewer integration tests and even fewer end to end tests](../images/js-integration-testing/1789584716366-189548624.png)

*Each layer trades test speed for how realistic that layer's coverage actually is*

| Layer | Typical Volume |
|---|---|
| Unit tests | many |
| Integration tests | fewer |

> **Integration Tests Run Slower Than Unit Tests**
> 
> Touching a real file system or network connection makes an integration test naturally slower than a pure unit test which is exactly why a suite usually keeps far fewer of them.

---

## 6. Setup And Teardown Around A Test

A setup step prepares whatever real resources an integration test needs before it runs while a teardown step cleans those exact same resources up again once the test finishes.

![Setup prepares real resources and teardown cleans them up afterward](../images/js-integration-testing/1789584717549-293614860.png)

*This keeps one integration test from leaving leftover state for the next one*

```javascript
let fs = require("fs");
let path = require("path");
function setup() {
    let dir = path.join(__dirname, "test-fixture");
    fs.mkdirSync(dir, { recursive: true });
    return dir;
}
function teardown(dir) {
    fs.rmSync(dir, { recursive: true, force: true });
}
let dir = setup();
console.log(fs.existsSync(dir));
teardown(dir);
console.log(fs.existsSync(dir));
```

---

## 7. Testing A Chain Of Async Operations

An integration test involving asynchronous code awaits each real step in order confirming the final combined result comes out correct once every step has actually finished.

```javascript
function fetchUser(id) {
    return Promise.resolve({ id, name: "Maya" });
}
function fetchOrders(user) {
    return Promise.resolve([{ item: "book", owner: user.name }]);
}
async function run() {
    let user = await fetchUser(1);
    let orders = await fetchOrders(user);
    console.log(orders[0].owner === "Maya");
}
run();
```

> 💡 **An Analogy For Integration Testing**
> 
> Integration testing is like test driving several real car parts bolted together rather than examining one single part sitting alone on a workbench. Only the fully assembled combination reveals whether the parts truly mesh correctly.

---

## 8. Testing How Two Modules Actually Interact

An integration test can confirm two separately written modules pass data to each other in the exact shape each one actually expects rather than assuming that shape simply matches.

```javascript
function createCart() {
    return { items: [] };
}
function addItem(cart, item) {
    cart.items.push(item);
    return cart;
}
let cart = createCart();
addItem(cart, "book");
addItem(cart, "pen");
console.log(cart.items.length === 2);
```

---

## 9. Common Mistakes

- Mocking away so many dependencies that a test stops being a real integration test
- Letting one integration test leave leftover files or data behind for the next test
- Writing only integration tests while skipping fast focused unit tests entirely
- Assuming a passing integration test alone proves every individual unit works correctly

---

## 10. Key Takeaways

- Integration testing confirms several real pieces of code work together correctly
- It often exercises a real file system database or network call unlike a pure unit test
- A healthy suite balances many fast unit tests with fewer slower integration tests
- Integration tests catch bugs that isolated unit tests alone would miss entirely
- Cleaning up any files or data an integration test creates matters for reliability

