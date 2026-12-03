# Render Props and Higher Order Components

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/render-props-and-higher-order-components

Before hooks arrived in 2019 React developers had two main ways to share logic between components. A **higher order component** wraps a component from the outside and injects extra props. With a **render prop** the logic stays inside a component that calls a function you pass to ask what to draw. Hooks replaced most uses of both. You will still meet them in libraries and in older codebases. Interviewers ask about them to check that you know what hooks fixed and where the old patterns still make sense.

![A HOC such as withReadings takes PondCard and returns a wrapped version. Its logic wraps the component from outside and data arrives as injected props. The render prop component PondReadings calls the function it is given. Its logic stays inside and asks what to draw and data arrives as function arguments](../images/render-props-and-higher-order-components/overview.png)

*Two older ways to share logic between components.*

This lesson explains how each pattern works and the problems each one brings. It compares both with custom hooks and lists the places where they still fit. You will read how a shrimp farming dashboard near Nellore hid its night oxygen alerts behind a prop collision. A demo then shows the collision and the nesting and a remount bug in plain JavaScript.

---

## 1. Understanding Render Props and HOCs

These words come up whenever older React patterns are discussed.

- **Higher order function:** A function that takes a function or returns one. Array map is a familiar example.
- **Higher order component:** A function that takes a component and returns a new component with extra behaviour. People shorten it to HOC.
- **Render prop:** A prop whose value is a function. The component calls it to decide what to draw.
- **Function as children:** A render prop passed as the children of a component instead of a named prop.
- **Wrapper hell:** A component buried under many HOC layers so the real one is hard to find.
- **Prop collision:** Two wrappers inject a prop with the same name and one silently replaces the other.
- **Display name:** The name a component shows in React DevTools. Good HOCs set it to show what they wrap.

> 💡 **Think of It Like This**
> 
> Many gift shops have a wrapping counter near the door. You hand over a box and get back the same box in shiny paper. Take it to the next counter and it comes back with a ribbon and a card. Each counter adds one thing around the gift without opening it. After four counters nobody can tell what is inside without peeling off layer after layer. If two counters each tuck a card into the same spot the second card hides the first.
> 
> Now think about a karaoke machine at a family function. The machine plays the music and shows each line at the right moment. When your turn comes it hands you the mic and you sing the line your own way. Your cousin sings the same song in a completely different style. The machine never decides how anyone sings.
> 
> **The wrapping counter is a HOC. It takes a component and returns it wrapped with something extra. Two cards in one spot is a prop collision. The karaoke machine is a render prop. The component owns the timing and the data and calls your function to ask what to draw.**

---

## 2. Higher Order Components

A HOC is a plain function. It receives a component and returns a new one that renders the original with extra props. Here is one written the way most teams wrote them before hooks.

```js
function withPondReadings(Component) {
  class WithPondReadings extends React.Component {
    state = { readings: null };
    componentDidMount() {
      this.stop = sensors.subscribe(this.props.pondId, (readings) => this.setState({ readings }));
    }
    componentWillUnmount() {
      this.stop();
    }
    render() {
      return <Component {...this.props} readings={this.state.readings} />;
    }
  }
  WithPondReadings.displayName = `withPondReadings(${Component.displayName || Component.name})`;
  return WithPondReadings;
}

export default withPondReadings(PondCard);
```

PondCard stays simple and just reads a readings prop. The subscription lives in one place and any component can be wrapped with it. React Redux's `connect` and React Router's `withRouter` worked this way. React Router dropped withRouter in version 6 in favour of hooks. `memo` also takes a component and returns a new one and it still ships with React.

![PondCard is wrapped by withPondReadings which adds readings. That is wrapped by withUser which adds the user and then by withTheme which adds the theme. DevTools now shows three wrapper layers above PondCard](../images/render-props-and-higher-order-components/wrap.png)

*Every HOC adds one more layer around the real component.*

The trouble shows up when several HOCs stack on one component.

| Problem | What Happens |
|---|---|
| Wrapper hell | DevTools shows layer after layer before the real component appears |
| Prop collisions | Two HOCs inject the same prop name and the inner one silently wins |
| Hidden inputs | Reading PondCard alone tells you nothing about where its props come from |
| HOC applied inside render | A new component type on every render makes React remount the child and drop its state |
| Static methods and refs | Statics are not copied over and older React needed forwardRef to pass a ref through |

---

## 3. Render Props

A render prop turns the relationship around. The component with the logic does not wrap yours. It calls a function you give it and passes in what it knows.

```js
function PondReadings({ pondId, render }) {
  const readings = useLiveReadings(pondId);
  return render(readings);
}

<PondReadings
  pondId="P-07"
  render={(r) => <OxygenGauge value={r.oxygen} />}
/>
```

Before hooks this component would have been a class that subscribed in componentDidMount. The shape of the API is the same. The function can also be passed as children. React's own `Context.Consumer` takes its function that way. Formik and older versions of the React Router Route component used render props too.

Render props fix the naming problem because you name the argument yourself. They bring a different problem when several stack up.

![PondReadings render gives readings. Inside it PondAlerts render gives alerts. Inside that UnitPreference render gives the unit. Only then does TrendChart draw](../images/render-props-and-higher-order-components/pyramid.png)

*Each render prop pushes the real work one level deeper.*

- **Nesting.** Three render props around one chart form a pyramid that is hard to read.
- **Data trapped in JSX.** The values exist only inside the function so the component body cannot use them in an effect.
- **A new function each render.** An inline function is a fresh value every time so a child wrapped in memo still redraws.

---

## 4. Hooks Replaced Most of Both

A custom hook gives the same reuse with none of the layers. The component calls the hooks at the top and names every value itself.

```js
function PondCard({ pondId }) {
  const readings = usePondReadings(pondId);
  const alerts = usePondAlerts(pondId);
  const unit = useUnitPreference();
  return <Card readings={readings} alerts={alerts} unit={unit} />;
}
```

| Question | HOC | Render Prop | Custom Hook |
|---|---|---|---|
| Extra components in the tree | One per wrapper | One per provider | None |
| Name clashes | Possible | None since you name the argument | None since you name the variable |
| Nesting | Hidden in the export line | A visible pyramid in JSX | Flat lines in the body |
| Data usable in the component body | Yes as props | Only inside the function | Yes |
| Works in class components | Yes | Yes | No |

The last row matters for older code. Class components cannot call hooks so HOCs and render props are still how they share logic.

---

## 5. Where They Still Fit

Both patterns have a few places where they remain the right tool.

- **Render props when the parent decides where and when.** A virtual list draws only the rows on screen and calls a renderItem function for each one. React Native's FlatList takes renderItem for exactly this reason.
- **HOCs that wrap without touching.** `memo` wraps a component to skip needless renders. The react-error-boundary package offers withErrorBoundary to catch crashes around any component.
- **Class components.** Code that cannot move to hooks yet still shares logic this way.
- **Older libraries.** Redux code written before hooks still uses connect in many apps.

> **Golden Rule**
> 
> Reach for a custom hook first. Use a render prop when a component must decide where and when to draw your content. Use a HOC only to wrap a component without touching its insides.

---

## 6. A Real Story: The Night Alert That Never Rang

The coast around Nellore in Andhra Pradesh is lined with shrimp ponds. Oxygen in a pond drops at night when the algae stop producing it. Farmers switch on paddle aerators when it falls too low. A startup there sells floating sensors for each pond and a web dashboard that shows every reading.

The dashboard was first built in 2018 with class components. The team wrote a small HOC factory called withData. It took a fetch function and injected the result as a prop named data. PondCard was exported wrapped in withData with getReadings and drew its oxygen gauge from data.oxygen.

Later the farmers asked for an alert when oxygen fell below a safe level at night. A developer wrapped the card once more in withData with getAlerts. He changed PondCard to show a red badge whenever data.lowOxygen said so. Both wrappers injected data. The one closest to PondCard ran last and its readings replaced the alerts. The badge never appeared. It was checked at noon when every pond was fine so nobody noticed.

![The outer withData for alerts sets data to the alerts. The inner withData for readings sets data to the readings. PondCard reads data.lowOxygen and gets undefined so the alert never shows](../images/render-props-and-higher-order-components/story-bug.png)

*The inner wrapper wrote last and the alerts were lost.*

A few weeks later two farmers found their shrimp sluggish at dawn and called to ask why no alert had come. Frontend lead Harika Kandula opened PondCard. The export line held three wrappers and the trend chart below it nested three render props. Nothing inside PondCard said where data came from. Operations head Srinivas Bandi wanted a fix within the week and a promise that it could not happen again.

> 💡 **Step by Step**
> 
> - Harika listed every HOC and render prop in the dashboard and what each one injected.
> - She wrote usePondReadings and usePondAlerts as custom hooks that return named values.
> - PondCard called both hooks in its body so readings and alerts could never share a name.
> - The trend chart's three nested render props became three hook calls one after another.
> - withErrorBoundary stayed around each card so one broken sensor could not blank the dashboard.
> - The virtual pond list kept its renderItem prop because the list decides which rows to draw.
> - A new test set oxygen below the limit and checked that the badge appeared.

![Two withData wrappers that both injected data became two hooks that return named values. The trend chart's three nested render props became three hook calls one after another. withErrorBoundary around each card was kept because it wraps without touching. renderItem on the pond list was kept because the list picks the rows](../images/render-props-and-higher-order-components/story-fix.png)

*Hooks where they help and the old patterns kept where they belong.*

The badge showed up in the first night test. Readings and alerts now had their own names so one could not hide the other. PondCard also lost two wrapper layers in DevTools.

---

## 7. All Three Patterns in JavaScript

This demo uses plain functions as components. It wraps a pond card in two HOCs that both inject data. Then it builds the same card with nested render props and with flat calls in the body like hooks. Last it shows what happens when a HOC is applied inside a render function.

The code needs Node.js 18 or newer and uses no packages.

```js
const READINGS = { "P-07": { oxygen: 3.2, ph: 7.9 }, "P-08": { oxygen: 5.6, ph: 8.1 } };
const ALERTS = { "P-07": { lowOxygen: true }, "P-08": { lowOxygen: false } };
const getReadings = (pondId) => READINGS[pondId];
const getAlerts = (pondId) => ALERTS[pondId];

const line = (pondId, readings, alerts) => `${pondId}  oxygen ${readings.oxygen} mg/L  ${alerts.lowOxygen ? "LOW OXYGEN ALERT" : "no alert"}`;
const nameOf = (C) => C.displayName ?? C.name;

function withData(fetcher) {
  return (Component) => {
    const Wrapped = (props) => Component({ ...props, data: fetcher(props.pondId) });
    Wrapped.displayName = `withData(${nameOf(Component)})`;
    return Wrapped;
  };
}

function PondCard({ pondId, data }) {
  return line(pondId, data, data);
}

const WrappedCard = withData(getAlerts)(withData(getReadings)(PondCard));

console.log("1. Two HOCs that both inject a prop called data");
console.log(`   DevTools name  ${nameOf(WrappedCard)}`);
for (const pondId of Object.keys(READINGS)) console.log(`   ${WrappedCard({ pondId })}`);

const PondReadings = ({ pondId, render }) => render(getReadings(pondId));
const PondAlerts = ({ pondId, render }) => render(getAlerts(pondId));

console.log("\n2. The same card with nested render props");
for (const pondId of Object.keys(READINGS)) {
  const out = PondReadings({
    pondId,
    render: (readings) => PondAlerts({ pondId, render: (alerts) => line(pondId, readings, alerts) }),
  });
  console.log(`   ${out}`);
}

function PondCardFlat({ pondId }) {
  const readings = getReadings(pondId);
  const alerts = getAlerts(pondId);
  return line(pondId, readings, alerts);
}

console.log("\n3. The same card calling two data functions in its body like hooks");
for (const pondId of Object.keys(READINGS)) console.log(`   ${PondCardFlat({ pondId })}`);

function makeSlot() {
  return { type: null, state: null, mounts: 0 };
}

function reconcile(slot, type, props) {
  if (slot.type !== type) {
    slot.type = type;
    slot.state = { expanded: false };
    slot.mounts++;
  }
  return type({ ...props, state: slot.state });
}

const ExpandableCard = ({ pondId, data, state }) => `${line(pondId, data, data)}  expanded ${state.expanded}`;
const CardOnce = withData(getReadings)(ExpandableCard);

function DashboardBad(slot) {
  const Card = withData(getReadings)(ExpandableCard);
  return reconcile(slot, Card, { pondId: "P-08" });
}

function DashboardGood(slot) {
  return reconcile(slot, CardOnce, { pondId: "P-08" });
}

console.log("\n4. Farmer expands a card and then the dashboard renders twice more");
for (const [label, Dashboard] of [["HOC applied inside render", DashboardBad], ["HOC applied once outside", DashboardGood]]) {
  const slot = makeSlot();
  Dashboard(slot);
  slot.state.expanded = true;
  Dashboard(slot);
  Dashboard(slot);
  console.log(`   ${label.padEnd(28)}mounts ${slot.mounts}   expanded now ${slot.state.expanded}`);
}
```

Save the file as hoc_and_render_props.mjs and run `node hoc_and_render_props.mjs` in a terminal.

```plaintext
1. Two HOCs that both inject a prop called data
   DevTools name  withData(withData(PondCard))
   P-07  oxygen 3.2 mg/L  no alert
   P-08  oxygen 5.6 mg/L  no alert

2. The same card with nested render props
   P-07  oxygen 3.2 mg/L  LOW OXYGEN ALERT
   P-08  oxygen 5.6 mg/L  no alert

3. The same card calling two data functions in its body like hooks
   P-07  oxygen 3.2 mg/L  LOW OXYGEN ALERT
   P-08  oxygen 5.6 mg/L  no alert

4. Farmer expands a card and then the dashboard renders twice more
   HOC applied inside render   mounts 3   expanded now false
   HOC applied once outside    mounts 1   expanded now true
```

Here is what each part of the code does.

1. **withData.** A HOC factory. It returns a wrapper that injects a prop named data and sets a display name.
2. **WrappedCard.** PondCard inside two withData wrappers from the story.
3. **PondReadings and PondAlerts.** Render prop components that call the function they are given.
4. **PondCardFlat.** Calls both data functions in its body the way a component calls hooks.
5. **reconcile.** Mimics the React rule that a changed component type means a fresh mount with fresh state.

The HOC version shows no alert for pond P-07 even though its oxygen is 3.2 mg/L. The render prop and flat versions both show the alert. The last block shows the card mounting three times and losing its expanded state when the HOC is applied inside the dashboard function. Applied once outside it mounts once and stays expanded.

Try these changes yourself.

1. Swap the order of the two withData calls and see which value wins now.
2. Give each withData wrapper its own prop name and fix the collision without hooks.
3. Add a third render prop for the unit and look at how deep the nesting gets.

---

## 8. Common Mistakes

These mistakes show up wherever HOCs and render props are still in use.

- Stacking two HOCs that both inject a prop called data.
- Applying a HOC inside a render function or a component body.
- Forgetting to pass unrelated props through to the wrapped component.
- Leaving the display name as an anonymous wrapper.
- Nesting three or more render props around one component.
- Writing a new HOC or render prop where a custom hook would be simpler.

---

## 9. Interview Questions

These questions check whether you know the older patterns and what replaced them.

| Question | Short Answer |
|---|---|
| What is a higher order component? | A function that wraps a component and hands back an enhanced version of it. |
| What is a render prop? | A prop whose value is a function that the component calls to decide what to draw. |
| What is a prop collision? | Two HOCs inject the same prop name and one silently overwrites the other. |
| Why never apply a HOC inside render? | Each render makes a new component type so React remounts the child and its state is lost. |
| Why did hooks replace most of these patterns? | Hooks share logic with no extra layers and the caller names every value. |
| Where is a render prop still a good fit? | When a component controls where and when to draw and the caller controls what. A virtual list's renderItem is the classic case. |
| Name a HOC still in common use. | memo and withErrorBoundary. Older Redux code also uses connect. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A HOC takes a component and returns a wrapped one with extra props.
- Render props are function props that a component calls to draw.
- HOCs bring wrapper layers and prop collisions and hidden inputs.
- Render props bring nesting and data trapped inside JSX.
- Custom hooks give the same reuse with flat code and named values.
- Keep render props for renderItem cases and HOCs for wrappers like memo.

The next lesson **Compound and Headless Components** looks at groups of parts that share state and at components that ship behaviour with no markup at all.
