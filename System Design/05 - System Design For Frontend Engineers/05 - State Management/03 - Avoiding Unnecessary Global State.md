# Avoiding Unnecessary Global State

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/avoiding-unnecessary-global-state

A global store is easy to reach from anywhere. That is its whole appeal and also its whole problem. Once it exists every new value is tempted to move in. A dropdown flag goes there because it was easy. A copy of the API response goes there because two screens use it. A half typed amount goes there because nobody thought about it. A year later the store has forty fields and nobody knows which ones can be removed. Values that should die with a screen or a customer or a user live on and turn up where they do not belong.

![Four scopes from widest to narrowest. The whole app holds the operator and shop and language until logout. One screen holds the queue of waiting customers until you leave the screen. One customer holds the bill lookup and payment details until the next customer is called. One component holds a typed amount and an open dropdown until it unmounts](../images/avoiding-unnecessary-global-state/overview.png)

*Give every value the narrowest scope that holds all its readers.*

This lesson explains why global state grows and what it costs. It gives you checks that move a value out of the global store and shows how to scope state to a screen or a record instead. You will read how a bill payment app in Darbhanga charged one customer for another customer's bill. A demo then replays three leaks and their fixes.

---

## 1. Understanding Unnecessary Global State

These words come up whenever a team tries to shrink its store.

- **Global state:** State that any part of the app can read and change for as long as the app runs.
- **Scope:** The part of the app that can see a piece of state. It can be the whole app or one screen or one record or one component.
- **Lifetime:** How long a value should exist before it is thrown away.
- **Colocation:** Keeping state next to the components that use it.
- **Leak:** State that survives past the moment it belongs to and shows up for the wrong record or the wrong user.
- **Reset:** Putting a scope back to its starting values when its lifetime ends.

> 💡 **Think of It Like This**
> 
> Think about the shared fridge in a paying guest house for young working people in a big city. Anyone can put anything in it. Half the boxes have no name. A packet of curd from three weeks ago sits behind the water bottles. When a new girl moves in she finds the last tenant's pickle still there and nobody knows if it is safe.
> 
> The house that works well has simple rules. Personal food stays on your own shelf in your room. Anything in the common fridge carries a name and a date. When someone moves out their shelf is emptied that day. Only things everyone truly shares such as drinking water and ice go in the common fridge.
> 
> **The common fridge is the global store. Your own shelf is local state. The name and date on a box are scope and lifetime. Emptying the shelf on move out is the reset on logout. Drinking water is the small set of values that really are global.**

---

## 2. Why Global State Grows

Nobody plans a forty field store. It grows one convenient decision at a time.

- **It saves a prop.** Putting a value in the store feels faster than passing it two levels down.
- **It might be needed later.** A value goes global for a reader that never arrives.
- **Server data looks shared.** Two screens show the same list so the response is copied into the store.
- **One pattern for everything.** The team uses the store for every value because that is what the codebase already does.
- **Nobody owns removal.** Adding a field takes one line. Removing it needs someone to prove nothing reads it.

---

## 3. What It Costs

Each unnecessary global value adds a small cost. Together they make the app slower and harder to trust.

| Cost | What Happens | Example |
|---|---|---|
| Leaks between records | A value from one record shows up on the next | The last customer's bill on the next customer's screen |
| Leaks between users | Data survives logout on a shared device | Yesterday's payments visible to the next operator |
| Stale copies | Server data in the store is never refreshed | A bill amount that changed after it was copied |
| Extra redraws | Busy values wake many subscribers | Every key in an amount field redraws the header |
| Hidden coupling | Any file can change the value | A bug fix in one screen breaks another |
| Order dependent tests | A module level store carries data between tests | A test passes alone and fails in the full run |

Leaks are the worst of these because they are silent. Nothing crashes. The screen simply shows data that belongs to another person.

---

## 4. Checks That Move Values Out

Go through the store one field at a time and ask four questions.

![For a value in the global store ask if only one component reads it and if so move it into that component. If it can be computed from other values derive it when you draw. If the server owns it move it to a query cache. If it is tied to one record or one screen scope it there. Otherwise keep it global](../images/avoiding-unnecessary-global-state/checks.png)

*Most fields leave the store at one of the first four questions.*

A quick way to run the first check is the delete test. Comment the field out and see what breaks. If only one component complains the value belongs in that component. If nothing complains it was dead weight.

What survives the checks is usually short. The signed in user and their permissions. The language and theme. Feature flags. Perhaps a cart that spans many screens. Those are values with many distant readers and an app wide lifetime.

> **Golden Rule**
> 
> Every value in the global store should have a reader you can name and a moment when it is cleared. If you cannot name both it does not belong there.

---

## 5. Scope State Instead of Making It Global

The fourth check needs a tool. When several components share a value that belongs to one screen or one record give that screen or record its own small provider. Its state lives inside the provider and disappears with it.

```js
function CounterScreen() {
  const [visit, setVisit] = useState(1);
  return (
    <CustomerSessionProvider key={visit}>
      <BillPanel />
      <PaymentPanel />
      <button onClick={() => setVisit((n) => n + 1)}>Next customer</button>
    </CustomerSessionProvider>
  );
}
```

Changing the key throws away the provider and everything inside it. The next customer starts clean without anyone writing reset code for each field. The same idea works with a store library. Create the store inside the provider instead of at the top of a module.

Logout needs a full reset too. Clear the client store and the query cache before showing the login screen.

```js
function logout() {
  queryClient.clear();
  resetAppStore();
  navigate("/login", { replace: true });
}
```

- **Global by Default**: Every value lives for the whole session. Clearing it is manual work and easy to forget. Any component can read or change it.
- **Scoped by Default**: Each value lives as long as its screen or record. Clearing happens when the scope unmounts. Only components inside the scope can see it.

---

## 6. A Real Story: The Bill That Belonged to Someone Else

Darbhanga in north Bihar sits at the heart of the Mithila region and is a major centre for makhana. Many people in the villages around it pay electricity bills and recharge phones and send money home at small shops. A startup in Darbhanga sells those shops a counter app that runs on a cheap tablet.

The app kept almost everything in one global store. The operator and the shop and the current customer and the bill lookup and the typed amount and the day's payments all lived there. One evening an operator served Sunita and her ₹1,840 electricity bill. He called the next customer and typed a new consumer number. The lookup was slow on the weak signal so the bill panel still showed Sunita's amount. He collected ₹1,840 from a customer whose bill was ₹615.

![Sunita pays a ₹1,840 power bill and the global store keeps her bill on screen. The operator calls the next customer. The new lookup is slow on a weak signal so the next customer is charged ₹1,840](../images/avoiding-unnecessary-global-state/story-bug.png)

*Nothing crashed. The screen simply showed the previous customer's bill.*

Two more reports came that week. A shop owner logged out and his son logged in and the son saw his father's payments from the morning. And the tablet lagged on every key typed into the amount field. Operations head Pratima Thakur asked frontend developer Abhinav Karn to find every place where state outlived its moment.

> 💡 **Step by Step**
> 
> - Abhinav ran the delete test on all 38 fields of the store and wrote down the real readers of each one.
> - The typed amount and dropdown flags moved into the components that used them.
> - The bill lookup moved into a query cache keyed by consumer number. The panel now showed a loading state instead of an old bill.
> - The customer and the payment details moved into a CustomerSession provider keyed by visit. Next customer changed the key.
> - Logout now cleared the query cache and reset the app store in one function.
> - Tests created a fresh store for each case instead of importing one shared copy.

![Before there were 38 fields in one app store and the bill and customer outlived the visit. Logout cleared only the operator and typing an amount redrew the app. Tests passed or failed by run order. After there are 5 fields in the app store and the customer session resets on next. Logout resets the store and clears the cache. The amount is local to its input and each test makes a fresh store](../images/avoiding-unnecessary-global-state/story-fix.png)

*Thirty three fields left the store and every leak closed.*

The app store kept five fields. Those were the operator and the shop and the language and the printer setting and a feature flag. No customer was charged for another customer's bill after the release. Typing an amount stopped lagging because only the input redrew.

---

## 7. Three Leaks in JavaScript

This demo replays the Darbhanga leaks with a tiny store. Each part shows the global version first and the scoped version second.

The code needs Node.js 18 or newer and uses no packages.

```js
function createStore(initial) {
  let state = structuredClone(initial);
  return {
    read: () => state,
    patch: (part) => (state = { ...state, ...part }),
    reset: () => (state = structuredClone(initial)),
  };
}

const billServer = {
  "1100234": { name: "Sunita", amount: 1840 },
  "1100871": { name: "Arif", amount: 615 },
};

console.log("1. The next customer at the counter");
const appStore = createStore({ operator: null, customer: null, bill: null, history: [] });
appStore.patch({ operator: "Sanjay" });
appStore.patch({ customer: "1100234", bill: billServer["1100234"] });
appStore.patch({ history: [...appStore.read().history, "1100234 paid 1840"] });
appStore.patch({ customer: null });
console.log(`   one global store     bill panel shows ${JSON.stringify(appStore.read().bill)}`);

function createCustomerSession() {
  return createStore({ customer: null, bill: null, amount: "" });
}
let session = createCustomerSession();
session.patch({ customer: "1100234", bill: billServer["1100234"] });
session = createCustomerSession();
console.log(`   session per customer bill panel shows ${JSON.stringify(session.read().bill)}`);

console.log("\n2. Sanjay logs out and his son Rohit logs in on the same tablet");
const leftover = (s) => {
  const n = s.read().history.length;
  return `history ${n} entr${n === 1 ? "y" : "ies"}  last bill ${s.read().bill ? s.read().bill.name : "none"}`;
};
appStore.patch({ operator: null });
appStore.patch({ operator: "Rohit" });
console.log(`   logout clears only the operator   ${leftover(appStore)}`);
const queryCache = new Map([["bill:1100234", billServer["1100234"]]]);
function logout(store, cache) {
  cache.clear();
  store.reset();
}
logout(appStore, queryCache);
appStore.patch({ operator: "Rohit" });
console.log(`   logout resets store and cache     ${leftover(appStore)}  cached bills ${queryCache.size}`);

console.log("\n3. Two tests that share one module level store");
const shared = createStore({ history: [] });
const tests = {
  "A records a payment": (store) => {
    store.patch({ history: [...store.read().history, "1100871 paid 615"] });
    return store.read().history.length === 1;
  },
  "B starts with an empty history": (store) => store.read().history.length === 0,
};
function runAll(order, freshStore) {
  if (!freshStore) shared.reset();
  return order.map((name) => `${tests[name](freshStore ? createStore({ history: [] }) : shared) ? "pass" : "FAIL"} ${name}`).join("   ");
}
const forward = Object.keys(tests);
const backward = [...forward].reverse();
console.log(`   shared store  order A then B   ${runAll(forward, false)}`);
console.log(`   shared store  order B then A   ${runAll(backward, false)}`);
console.log(`   fresh store   order A then B   ${runAll(forward, true)}`);
console.log(`   fresh store   order B then A   ${runAll(backward, true)}`);
```

Save the file as global_leaks.mjs and run `node global_leaks.mjs` in a terminal.

```plaintext
1. The next customer at the counter
   one global store     bill panel shows {"name":"Sunita","amount":1840}
   session per customer bill panel shows null

2. Sanjay logs out and his son Rohit logs in on the same tablet
   logout clears only the operator   history 1 entry  last bill Sunita
   logout resets store and cache     history 0 entries  last bill none  cached bills 0

3. Two tests that share one module level store
   shared store  order A then B   pass A records a payment   FAIL B starts with an empty history
   shared store  order B then A   pass B starts with an empty history   pass A records a payment
   fresh store   order A then B   pass A records a payment   pass B starts with an empty history
   fresh store   order B then A   pass B starts with an empty history   pass A records a payment
```

Here is what each part of the code does.

1. **createStore.** A minimal store that can read and patch and reset its state.
2. **appStore.** The old design with the customer and bill and history all held globally.
3. **createCustomerSession.** A small store made fresh for every customer visit.
4. **logout.** Clears the query cache and resets the store in one place.
5. **runAll.** Runs two tests in both orders against one shared store and then against a fresh store per test.

In the global version the next customer sees Sunita's bill. With a session per customer the panel starts empty. After a bare logout Rohit still sees his father's history and the last bill. A full reset leaves nothing behind. The shared store makes test B fail only when it runs after test A. With a fresh store per test the order stops mattering.

Try these changes yourself.

1. Add the typed amount to appStore and print it after the next customer arrives.
2. Make logout forget to clear the cache and print the cached bills.
3. Add a third test that also writes to history and try all six orders.

---

## 8. Common Mistakes

These habits fill a global store with values that should not be there.

- Adding a value to the store just to avoid passing a prop.
- Copying server responses into the store instead of using a query cache.
- Keeping per record values such as a selected bill in app wide state.
- Clearing only the user on logout and leaving everything else behind.
- Creating a store at module level and importing it into tests.
- Adding fields without a plan for when they are cleared.

---

## 9. Interview Questions

These questions check whether you can keep a global store small and safe.

| Question | Short Answer |
|---|---|
| Why is too much global state a problem? | Values leak between records and users. Copies go stale and busy values cause extra redraws. |
| What should stay global? | Values with many distant readers and an app wide lifetime such as the user and the language. |
| What is the delete test? | Remove a field and see what breaks. One complaining reader means the value belongs there. |
| How do you scope state to one record? | Wrap the record's screen in a provider and give it a key so a new record starts clean. |
| What must logout do? | Reset the client store and clear the query cache so nothing survives for the next user. |
| Why can a shared store break tests? | It carries data from one test to the next so results depend on run order. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Global stores grow one convenient field at a time.
- Leaks between records and users are the most dangerous cost.
- Move values down when one component reads them and derive what can be computed.
- Server data belongs in a query cache and per record data in a scoped provider.
- Use a key to reset a scope and a full reset on logout.
- Every global value needs a named reader and a moment when it is cleared.

The next lesson **Flux and Unidirectional Data Flow** shows the pattern that keeps the state you do share predictable.
