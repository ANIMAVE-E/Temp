# Error Boundaries

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/error-boundaries

Sooner or later a component will throw an error. A field the server always sent arrives empty. In React an error thrown while rendering does not stay inside the component that threw it. If nothing catches it React removes the whole tree and the user is left with a blank page. An **error boundary** is a component that catches those errors for everything below it. It shows a small fallback in place of the broken part and lets the rest of the screen keep working.

![A root boundary is the last resort. Inside it a page boundary keeps the menu. Under the page the borrower list and the repayment schedule keep working while a chart boundary catches a crash and shows a small fallback with a Retry button](../images/error-boundaries/overview.png)

*One broken widget costs one card and not the whole page.*

This lesson explains what happens without a boundary and how to write one. It covers what boundaries catch and what they miss and where to place them. It ends with how to recover and report errors. You will read how a microfinance app in Agartala went blank in the middle of a village meeting. A demo then rebuilds that screen with no boundary and with boundaries at two levels.

---

## 1. Understanding Error Boundaries

These words come up whenever a team plans for components that fail.

- **Error boundary:** A component that catches errors thrown while its children render and shows a fallback instead.
- **Fallback UI:** What the boundary shows in place of the broken part. Usually a short message and a way to retry.
- **getDerivedStateFromError:** A static class method that runs after a child throws an error. It returns the state that switches the boundary to its fallback.
- **componentDidCatch:** A class method that runs after the error is caught. It is the place to log the error.
- **Component stack:** The chain of components from the one that threw up to the boundary. It tells you where the error happened.
- **Reset:** Clearing the error state so the boundary tries to render its children again.

> 💡 **Think of It Like This**
> 
> Open the electrical board in most Indian homes and you will see a row of small switches called MCBs. There is one for the kitchen and one for the bedrooms and one for the AC. If the mixer shorts the kitchen MCB trips. The kitchen goes dark but the bedroom fans keep running and the fridge stays cold. Older homes had a single main fuse. A short anywhere blew it and the whole house went dark until someone found the fuse wire.
> 
> An MCB only watches the wiring. A leaking tap in the kitchen does not trip it. Once the fault is fixed you push the switch back up and that room has power again.
> 
> **Each MCB is an error boundary around one part of the screen. The single main fuse is an app with no boundaries. The leaking tap is an error in an event handler that a boundary never sees. Pushing the switch back up is resetting the boundary after the cause is fixed.**

---

## 2. What Happens Without One

Since React 16 an error thrown while rendering that no boundary catches unmounts the whole component tree. React chose this because a half broken screen can show wrong data. A wrong amount on a payment screen is worse than no screen at all.

![A child throws while rendering. React looks for the nearest boundary above it. The boundary switches to its error state through getDerivedStateFromError and logs the error with the component stack through componentDidCatch. The fallback renders in place of that part of the tree](../images/error-boundaries/flow.png)

*React walks up to the nearest boundary and swaps in its fallback.*

The search always goes upwards. A boundary protects only the components below it. If there is no boundary above the component that threw the search reaches the root and the page goes blank.

---

## 3. Writing an Error Boundary

Error boundaries are still class components. There is no hook that does the same job.

```js
class ErrorBoundary extends React.Component {
  state = { error: null };

  static getDerivedStateFromError(error) {
    return { error };
  }

  componentDidCatch(error, info) {
    logError({ message: error.message, componentStack: info.componentStack });
  }

  render() {
    if (this.state.error) return this.props.fallback;
    return this.props.children;
  }
}
```

Most teams use the react-error-boundary package instead of writing the class themselves. It adds a retry function and reset keys.

```js
import { ErrorBoundary } from "react-error-boundary";

<ErrorBoundary
  fallbackRender={({ resetErrorBoundary }) => (
    <WidgetError message="Could not load the chart" onRetry={resetErrorBoundary} />
  )}
  onError={(error, info) => logError(error, info.componentStack)}
  resetKeys={[centreId]}
>
  <PaidChart centreId={centreId} />
</ErrorBoundary>
```

When centreId changes the boundary resets on its own. The officer who opens the next centre does not keep seeing the last centre's error.

---

## 4. What Boundaries Catch and What They Miss

A boundary only sees errors that happen while React is rendering. Anything that runs later is outside its reach.

![Caught by a boundary are errors thrown while rendering and in lifecycle methods and constructors and a lazy chunk that fails to load and any component below it. Not caught are event handlers such as onClick and setTimeout and promise callbacks and rendering on the server and errors inside the boundary itself](../images/error-boundaries/caught.png)

*Boundaries guard rendering. Handlers and async code need their own care.*

Errors in event handlers do not break rendering so React leaves them to you. Catch the ones you expect and show a message. Hand the unexpected ones to the nearest boundary with the `showBoundary` function from react-error-boundary.

```js
function SaveButton({ entry }) {
  const { showBoundary } = useErrorBoundary();
  const [message, setMessage] = useState("");

  async function save() {
    try {
      await saveCollection(entry);
      setMessage("Saved");
    } catch (error) {
      if (error instanceof ValidationError) setMessage(error.message);
      else showBoundary(error);
    }
  }

  return <button type="button" onClick={save}>Save</button>;
}
```

For anything that slips past both add listeners for the window `error` event and the `unhandledrejection` event. They report errors from anywhere on the page.

---

## 5. Where to Place Boundaries

A boundary decides how much of the screen disappears when something breaks. Place them at a few clear levels.

| Level | What It Wraps | What the User Sees When It Trips |
|---|---|---|
| Root | The whole app | A full page message with a reload button |
| Page | One route inside the app shell | The menu and header stay. The page area shows an error and a way back |
| Widget | A chart or a feed or a third party embed | One card shows a short message and a retry. The rest of the page works |
| List item | Each row of a list whose rows stand alone | One row says it could not be shown |

Not every component needs its own boundary. A page covered in tiny error boxes is confusing and makes problems easy to ignore. Wrap the parts that can fail on their own while the rest stays useful.

> **Golden Rule**
> 
> Never let one widget's crash cost the user the whole page. Put a boundary around every part of the screen that can fail alone.

---

## 6. Recovering and Reporting

A boundary that shows a message and stays silent is only half done.

- **Retry helps passing failures.** A lazy chunk that failed on a weak signal may load on the second attempt. A record with bad data throws again every time. That fallback should say so and let the user carry on.
- **Reset when the input changes.** Use reset keys or change the key of the boundary when the user moves to a different item.
- **Log with context.** Send the error and the component stack and the id of the record being shown. The stack says where and the id says which data.
- **Report at the root too.** React 19 adds onCaughtError and onUncaughtError options to createRoot. They are one central place to send every render error to your logging service.

- **Vue**: A component can define the errorCaptured hook to catch errors from its descendants. Returning false stops the error from going further up. The app level errorHandler catches the rest.
- **Next.js App Router**: An error.js file in a route folder wraps that route segment in an error boundary. It must be a Client Component because boundaries run in the browser.

---

## 7. A Real Story: The Meeting Screen That Went White

Agartala is the capital of Tripura. A microfinance company there lends small amounts to groups of women who run tea stalls and tailoring units and small farms across the state. Field officers visit each group once a week. They sit with the members at a centre meeting and record every repayment in a web app on a tablet. Many villages have only a weak 2G signal.

One Monday morning officer Ratan Jamatia opened the screen for his first meeting and saw a blank white page. He reloaded twice and got the same blank page. Twenty members waited while he wrote every payment on paper. Officers at four other centres called the office with the same problem that morning.

The cause was one borrower. Her record had come from the old loan system with no phone number. The row component showed the last four digits of each phone and called slice on a value that was undefined. That single throw during rendering unmounted the whole app because there was no boundary anywhere.

Developer Biplab Debbarma added a boundary at the root the same day. The white page became a polite message asking officers to reload. Officers still could not record anyone at a centre with one bad record. A second problem also surfaced. Save sometimes did nothing at all. An officer had typed 5OO with the letter O and the amount check threw inside the click handler. No boundary saw it and the officer believed the payment was saved.

Frontend lead Moumita Bhattacharjee took over the fix.

> 💡 **Step by Step**
> 
> - She kept the root boundary as the last resort with a reload button.
> - A page boundary kept the menu and the list of centres working if one meeting screen failed.
> - Each borrower row and the paid chart got their own boundary. A broken row now said it could not be shown while every other row still worked.
> - Each row boundary logged the error with the component stack and the borrower id. Within a day the log listed 37 records with no phone number and the data team fixed them.
> - The Save handler caught its own errors. A wrong amount showed an inline message and anything unexpected went to the boundary through showBoundary.
> - The chart fallback offered Retry for chunks that failed on a weak signal. The row fallback simply told the officer to carry on.

![Before the fix there was no boundary so one record blanked the app. Save errors vanished inside the handler. Nobody knew which record was broken and officers wrote every payment on paper. After the fix there are root and page and row level boundaries. Save shows an inline message or makes a showBoundary call. Errors are logged with the component stack and borrower id. One grey row appears and the meeting goes on](../images/error-boundaries/story-fix.png)

*Boundaries at the right levels plus handlers that catch their own errors.*

A few weeks later another bad record arrived from the old system. It showed up as one grey row with a short message. The meeting went on and the error log pointed the data team straight at the record. Officers stopped carrying paper backups.

---

## 8. Error Boundaries in JavaScript

This demo uses a tiny renderer instead of React. A boundary here is a node whose children are rendered inside a try block. It rebuilds the meeting screen from the story with no boundary and with one at the root and with one around each row. Then it shows an error inside a click handler and a retry.

The code needs Node.js 18 or newer and uses no packages.

```js
const h = (type, props = {}) => ({ type, props });
const Boundary = (props) => h("boundary", props);

function render(node, stack = []) {
  if (node === null || node === undefined || node === false) return [];
  if (Array.isArray(node)) return node.flatMap((n) => render(n, stack));
  if (typeof node === "string") return [node];
  if (node.type === "boundary") {
    try {
      return render(node.props.children, stack);
    } catch (error) {
      node.props.onError?.(error);
      return render(node.props.fallback(error), stack);
    }
  }
  const name = node.type.name;
  try {
    return render(node.type(node.props), [name, ...stack]);
  } catch (error) {
    error.componentStack ??= [name, ...stack];
    throw error;
  }
}

const BORROWERS = [
  { id: "B-0412", name: "Mitali Das", phone: "9436003381", due: 500, paid: true },
  { id: "B-0457", name: "Sabita Reang", due: 500, paid: false },
  { id: "B-0463", name: "Rupa Debnath", phone: "9862017702", due: 450, paid: true },
];

const logTo = (lines, id) => (error) => lines.push(`log  ${error.name}: ${error.message}  in ${error.componentStack.join(" < ")}  borrower ${id}`);

function BorrowerRow({ b }) {
  return `${b.name.padEnd(14)} phone ****${b.phone.slice(-4)}  Rs ${b.due}  ${b.paid ? "paid" : "due"}`;
}

function CollectionList({ list, guardRows, logs }) {
  return list.map((b) => (guardRows
    ? Boundary({ children: h(BorrowerRow, { b }), fallback: () => `Could not show ${b.id}. Other borrowers still work.`, onError: logTo(logs, b.id) })
    : h(BorrowerRow, { b })));
}

function PaidChart({ list }) {
  const paid = list.filter((b) => b.paid).length;
  return `Paid  ${"#".repeat(paid)}${".".repeat(list.length - paid)}  ${paid} of ${list.length}`;
}

const CentrePage = ({ list, guardRows = false, logs = [] }) => ["Centre 14 weekly meeting", h(CollectionList, { list, guardRows, logs }), h(PaidChart, { list })];
const show = (lines) => lines.map((l) => `   | ${l}`).join("\n");

console.log("1. No error boundary");
try {
  console.log(show(render(h(CentrePage, { list: BORROWERS }))));
} catch (error) {
  console.log(`   | (blank white screen)\n   Uncaught ${error.name}: ${error.message}`);
}

console.log("\n2. One boundary at the root");
console.log(show(render(Boundary({ children: h(CentrePage, { list: BORROWERS }), fallback: () => "Something went wrong. Please reload the app." }))));

console.log("\n3. A boundary around each borrower row");
const logs = [];
console.log(show(render(h(CentrePage, { list: BORROWERS, guardRows: true, logs }))));
for (const line of logs) console.log(`   ${line}`);

function parseAmount(text) {
  if (!/^\d+$/.test(text)) throw new Error(`Amount "${text}" is not a number`);
  return Number(text);
}

function dispatch(handler) {
  try {
    handler();
  } catch (error) {
    console.log(`   Uncaught ${error.name} in onClick: ${error.message}`);
  }
}

console.log("\n4. Officer types 5OO with the letter O and taps Save");
const before = { message: "" };
dispatch(() => { before.message = `Saved Rs ${parseAmount("5OO")}`; });
console.log(`   Handler without a catch   screen message "${before.message}" and no fallback shown`);
const after = { message: "" };
dispatch(() => {
  try {
    after.message = `Saved Rs ${parseAmount("5OO")}`;
  } catch {
    after.message = "Check the amount. Use digits only.";
  }
});
console.log(`   Handler with a catch      screen message "${after.message}"`);

console.log("\n5. Retry on the broken row");
let record = BORROWERS[1];
const row = () => render(Boundary({ children: h(BorrowerRow, { b: record }), fallback: () => `Could not show ${record.id}. [Retry]` })).join("");
console.log(`   Retry with the same record      ${row()}`);
record = { ...record, phone: "9774005519" };
console.log(`   Retry after the record is fixed ${row()}`);
```

Save the file as error_boundaries.mjs and run `node error_boundaries.mjs` in a terminal.

```plaintext
1. No error boundary
   | (blank white screen)
   Uncaught TypeError: Cannot read properties of undefined (reading 'slice')

2. One boundary at the root
   | Something went wrong. Please reload the app.

3. A boundary around each borrower row
   | Centre 14 weekly meeting
   | Mitali Das     phone ****3381  Rs 500  paid
   | Could not show B-0457. Other borrowers still work.
   | Rupa Debnath   phone ****7702  Rs 450  paid
   | Paid  ##.  2 of 3
   log  TypeError: Cannot read properties of undefined (reading 'slice')  in BorrowerRow < CollectionList < CentrePage  borrower B-0457

4. Officer types 5OO with the letter O and taps Save
   Uncaught Error in onClick: Amount "5OO" is not a number
   Handler without a catch   screen message "" and no fallback shown
   Handler with a catch      screen message "Check the amount. Use digits only."

5. Retry on the broken row
   Retry with the same record      Could not show B-0457. [Retry]
   Retry after the record is fixed Sabita Reang   phone ****5519  Rs 500  due
```

Here is what each part of the code does.

1. **render.** Renders strings and arrays and function components. A boundary node catches errors from its children and renders its fallback. Each component adds its name to the component stack.
2. **BorrowerRow.** Shows the last four digits of the phone. It throws for the record with no phone.
3. **CollectionList.** Wraps each row in its own boundary when guardRows is on and logs the borrower id.
4. **dispatch.** Runs a click handler outside rendering. An error there is uncaught and no boundary sees it.
5. **row.** Renders one guarded row so a retry can be tried before and after the record is fixed.

With no boundary the screen is blank. With one at the root the officer sees only a reload message. With a boundary per row two borrowers and the chart still render and the log names the component stack and the borrower. The handler error never reaches a boundary and the screen stays silent until the handler catches it. Retry fails on the same bad record and works once the record is fixed.

Try these changes yourself.

1. Make PaidChart throw when the list is empty and wrap it in its own boundary.
2. Move the row boundary up around CollectionList and see how much of the screen the fallback replaces.
3. Make the handler without a catch call a showBoundary style function that swaps the row for its fallback.

---

## 9. Common Mistakes

These mistakes leave users with blank pages or silent failures.

- Shipping an app with no error boundary at all.
- Using only a root boundary so any small crash replaces the whole page.
- Expecting a boundary to catch errors from click handlers and timers.
- Showing a fallback with no retry and no way back.
- Offering Retry for errors caused by bad data that will throw again.
- Catching errors without logging the component stack and the record id.

---

## 10. Interview Questions

These questions check whether you can design for components that fail.

| Question | Short Answer |
|---|---|
| What is an error boundary? | A component that catches errors while its children render and shows a fallback in their place. |
| What happens to an uncaught render error in React? | Since React 16 the whole component tree unmounts and the user sees a blank page. |
| Can a function component be an error boundary? | No. Boundaries are class components. Libraries such as react-error-boundary wrap the class for you. |
| What do boundaries not catch? | Errors in event handlers and async callbacks and server rendering and errors inside the boundary itself. |
| How do you handle an error in an onClick? | Catch it in the handler. Show a message for expected errors and pass unexpected ones to the boundary. |
| Where would you place boundaries on a dashboard? | At the root and around each page and around each widget that can fail on its own. |
| How does a boundary recover? | It resets when the user retries or when a reset key such as the current item id changes. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- An uncaught render error unmounts the whole React tree.
- An error boundary catches render errors below it and shows a fallback.
- Boundaries are class components or come from react-error-boundary.
- Handlers and timers and promises need their own error handling.
- Place boundaries at the root and page and widget levels.
- Log the component stack and the record id and reset when the input changes.

The next lesson **Portals for Modals and Tooltips** shows how to render content outside its parent's box while keeping it inside the component tree.
