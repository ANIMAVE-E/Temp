# Performance on Low End Devices

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/performance-on-low-end-devices

Your app feels quick on your laptop. Many of your users in India hold a phone that costs under ten thousand rupees. That phone runs the same code several times slower. Designing for it is a core frontend skill.

![Measure with throttling and a real phone and adapt with signals and guard with memory checks and budgets](../images/performance-on-low-end-devices/overview.png)

*Measure first and then adapt and then guard.*

This lesson covers why weak phones struggle and how to test and adapt and budget for them. A team from Malda shows a real fix and a Node demo picks loading tiers.

---

## 1. Understanding Low End Terms

These words come up whenever a team talks about slow phones.

- **Low end device:** A phone with slow cores and little RAM and slow storage.
- **Thermal throttling:** The chip slows itself down when it gets hot during long use.
- **Adaptive loading:** Sending a lighter experience to weaker devices or slower networks.
- **Device class:** A bucket such as high or mid or low.
- **Tab kill:** The system closes a background tab to free memory so the page reloads later.

> 💡 **Think of It Like This**
> 
> Picture a wedding caterer who serves a city banquet hall and a village courtyard. The hall has big stoves and many helpers. The courtyard has two small burners. A smart caterer brings fewer dishes there and cooks some of them ahead.
> 
> **The burners are the phone CPU and RAM. Fewer dishes is a lighter tier and cooking ahead is server rendering.**

---

## 2. What Makes a Phone Weak

Several weak parts add up and each one hurts a different stage.

| Weak part | What it hurts |
|---|---|
| Slow CPU cores | Parsing and running JavaScript and layout |
| Only a few GB of RAM | Big DOM trees and image heavy pages |
| Slow storage | Reading the cache and starting the browser |
| Thermal throttling | Long sessions get slower after a few minutes |
| 3G or flaky 4G | Downloads and every round trip to the server |

A good network does not save a weak CPU. Bytes arrive fast and the phone still spends seconds on them.

---

## 3. Why JavaScript Costs the Most

An image only needs decoding. JavaScript must be parsed and compiled and then run on the main thread.

![A laptop parses and runs 600 KB of JavaScript quickly while a budget phone needs far longer at every step](../images/performance-on-low-end-devices/jscost.png)

*The same bundle costs far more on a budget phone.*

A budget phone can be four to six times slower than a laptop at this work. Hydration adds more long tasks. While they run the page looks ready and ignores taps. So JavaScript size is the first budget to fix.

---

## 4. Testing on Slow Devices

You cannot feel this problem on a fast machine so you have to recreate it.

1. In the Performance panel set CPU throttling to four or six times slower.
2. In the Network panel pick a slow 4G or 3G preset to add delay.
3. Keep one real budget Android phone on your desk and debug it over USB.
4. Use a remote device lab when you need many models at once.

Throttling does not copy slow storage or low memory. Only the real phone shows those.

---

## 5. Adaptive Loading with Device Signals

The browser exposes a few hints about the device and the network.

| Signal | What it gives | Support |
|---|---|---|
| `navigator.hardwareConcurrency` | Number of logical CPU cores | All major browsers |
| `navigator.deviceMemory` | RAM rounded such as 2 or 4 or 8 | Chrome and Edge |
| `navigator.connection.effectiveType` | Network class like 3g or 4g | Chromium only |
| `navigator.connection.saveData` | Data saver is on | Chromium only |
| `Save-Data: on` header | Same wish sent to the server | Chromium based browsers |

![The page picks lite for Save Data or slow networks and standard for small memory or few cores and full for the rest](../images/performance-on-low-end-devices/tiers.png)

*Pick a tier once at startup.*

Safari and Firefox do not report memory or network type. Treat a missing signal as unknown and use a safe middle tier.

> **Golden Rule**
> 
> Signals are hints and not facts. Use them to send less and never to hide core features.

---

## 6. Serving a Lighter Experience

The lite tier keeps the core task and drops the extras.

- **Fewer animations.** Skip parallax and large motion on weak devices.
- **Smaller images.** Pick lower resolution sources and avoid autoplay video.
- **No heavy widgets.** Load chat and maps and carousels only on a tap.
- **Server rendering.** Send ready HTML so the phone runs less script before the first paint.

---

## 7. Memory Leaks and Tab Kills

On a cheap phone memory runs out long before the CPU gives up.

Detached DOM nodes and forgotten listeners grow the heap on every route change. Once memory is tight Android kills background tabs. The user switches to WhatsApp and returns to a reload and an empty form. Remove listeners on unmount and virtualize long lists. Save form drafts too.

---

## 8. Segment Field Metrics by Device Class

A single average hides the users who suffer the most.

![Budget phones make up the largest share of sessions and have the worst INP at the 75th percentile](../images/performance-on-low-end-devices/segments.png)

*Split field data by device class before you judge it.*

Send device memory and core count with each field metric. Then set budgets for the slowest phone that many of your users carry. A common choice is 170 KB of compressed JavaScript for the main route.

---

## 9. A Real Story: The Mango Orders That Froze

Malda in West Bengal is famous for its mango orchards. A small company there runs a web app where growers post lots and traders place orders. Founder Sukanya Chowdhury heard that the app froze on old phones. Developer Sudipto Kundu borrowed a grower's cheap phone to test.

> 💡 **Step by Step**
> 
> - A trace showed close to two seconds of script work before the first tap worked.
> - Field data split by device memory showed most sessions came from weak phones.
> - Sudipto split the bundle into three tiers picked from device signals at startup.
> - The lite tier dropped the price chart animation and loaded the chat widget on tap.
> - Lead Paramita Lahiri fixed two listener leaks and added a budget check to every pull request.

![Before the fix one bundle went to every phone with slow startup and lost carts and after it three tiers and leak fixes made startup fast](../images/performance-on-low-end-devices/story.png)

*Smaller tiers and fixed leaks calmed the old phones.*

---

## 10. Pick Loading Tiers in JavaScript

This demo picks a tier for six devices and estimates script time before and after. It needs Node.js 18 or newer and no packages.

```js
const BUNDLES = { full: 600, standard: 380, lite: 180 };
const BUDGET_MS = 700;

const devices = [
  { name: "Laptop", cores: 8, memory: 16, ect: "4g", saveData: false, msPerKb: 0.25 },
  { name: "Mid phone", cores: 8, memory: 6, ect: "4g", saveData: false, msPerKb: 0.8 },
  { name: "Budget phone", cores: 4, memory: 3, ect: "4g", saveData: false, msPerKb: 1.8 },
  { name: "Old budget phone", cores: 4, memory: 2, ect: "3g", saveData: false, msPerKb: 3.0 },
  { name: "Data saver phone", cores: 8, memory: 4, ect: "4g", saveData: true, msPerKb: 1.2 },
  { name: "iPhone Safari", cores: 6, memory: undefined, ect: undefined, saveData: undefined, msPerKb: 0.5 },
];

function pickTier(d) {
  if (d.saveData === true) return "lite";
  if (d.memory === undefined && d.ect === undefined) return "standard";
  if (["slow-2g", "2g", "3g"].includes(d.ect)) return "lite";
  if (d.memory !== undefined && d.memory <= 2) return "lite";
  if (d.cores <= 4 || (d.memory !== undefined && d.memory <= 4)) return "standard";
  return "full";
}

const show = (v) => (v === undefined ? "n/a" : String(v));
const mark = (ms) => (ms <= BUDGET_MS ? "ok" : "over");

console.log(`Bundle sizes in KB: full ${BUNDLES.full}, standard ${BUNDLES.standard}, lite ${BUNDLES.lite}`);
console.log(`JS budget for startup work: ${BUDGET_MS} ms`);
console.log("");
console.log("Device            cores  mem  net  save  tier          before        after");
let overBefore = 0;
let overAfter = 0;
for (const d of devices) {
  const tier = pickTier(d);
  const before = Math.round(BUNDLES.full * d.msPerKb);
  const after = Math.round(BUNDLES[tier] * d.msPerKb);
  if (before > BUDGET_MS) overBefore++;
  if (after > BUDGET_MS) overAfter++;
  console.log(
    `${d.name.padEnd(17)} ${String(d.cores).padStart(5)} ${show(d.memory).padStart(4)} ${show(d.ect).padStart(4)} ${show(d.saveData).padStart(5)}  ${tier.padEnd(8)} ${`${before} ms ${mark(before)}`.padStart(13)} ${`${after} ms ${mark(after)}`.padStart(12)}`
  );
}
console.log("");
console.log(`Devices over budget before: ${overBefore} of ${devices.length}`);
console.log(`Devices over budget after:  ${overAfter} of ${devices.length}`);
```

Save it as tiers.mjs and run `node tiers.mjs` in a terminal.

```plaintext
Bundle sizes in KB: full 600, standard 380, lite 180
JS budget for startup work: 700 ms

Device            cores  mem  net  save  tier          before        after
Laptop                8   16   4g false  full         150 ms ok    150 ms ok
Mid phone             8    6   4g false  full         480 ms ok    480 ms ok
Budget phone          4    3   4g false  standard  1080 ms over    684 ms ok
Old budget phone      4    2   3g false  lite      1800 ms over    540 ms ok
Data saver phone      8    4   4g  true  lite       720 ms over    216 ms ok
iPhone Safari         6  n/a  n/a   n/a  standard     300 ms ok    190 ms ok

Devices over budget before: 3 of 6
Devices over budget after:  0 of 6
```

Three phones went over budget before and none do after. The iPhone reports no memory so it lands on the safe standard tier.

---

## 11. Common Mistakes

These slip in when a team only tests on fast machines.

- **Testing only on a MacBook.** Every number looks great and means little.
- **Trusting lab scores alone.** Field data from real phones tells the true story.
- **Treating missing signals as weak.** Safari users get a worse page for no reason.
- **Ignoring memory.** Leaks show up as random reloads on budget phones.

---

## 12. Interview Questions

Expect these when the interviewer mentions users in smaller towns.

| Question | Short Answer |
|---|---|
| Why does JavaScript hurt most? | It must be parsed and compiled and run on a slow main thread. |
| How do you detect a weak device? | Cores and device memory and effectiveType and saveData as hints. |
| What if signals are missing? | Fall back to a safe middle tier. |
| Why do tabs reload on cheap phones? | Low RAM makes the system kill background tabs. |
| How do you set a budget? | Measure the slowest common phone of your users in the field. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Weak phones have slow cores and little RAM and a poor network.
- JavaScript runs several times slower there than on a laptop.
- Test with throttling and on a real budget phone.
- Adapt with cores and memory and connection hints.
- Serve fewer animations and smaller images and fewer widgets.
- Fix leaks and split field data by device type.

The Performance module ends here. The next lesson **How Bundlers Work** opens the Build and Asset Delivery module.
