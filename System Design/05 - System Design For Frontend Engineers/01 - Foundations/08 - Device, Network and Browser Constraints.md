# Device, Network and Browser Constraints

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/device-network-and-browser-constraints

You build on a fast laptop with a big screen on office WiFi. Your users often hold a phone that costs a tenth as much. They tap with one thumb and ride a train with a signal that comes and goes. They may open your link inside a chat app that has its own small browser. These limits are not edge cases. For many Indian products they describe the typical user. A frontend design that ignores them looks fine in the demo and fails in real hands.

![Three groups of constraints. The device has a slow CPU for JavaScript and little memory and a small screen used with a thumb. The network has a long wait on every round trip and drops in lifts and trains and prepaid data that users count. The browser can be old or an in app browser with storage that can be wiped and features that may be missing](../images/device-network-and-browser-constraints/overview.png)

*Nine limits in three groups. Each one changes a design decision.*

This lesson covers the limits that come from devices and networks and browsers and how each one shapes a design. You will learn to write a target profile that keeps the whole design honest. Then you will read about a mock test page that broke for thousands of students on a Sunday morning. A small JavaScript demo at the end estimates load time for two builds on three kinds of device.

---

## 1. Understanding the Three Constraints

These terms appear whenever a team talks about real world limits.

- **Constraint:** A limit outside your control that the design must respect.
- **Target profile:** The weakest device and network and browser you promise to support well.
- **Round trip time:** How long one request takes to reach the server and come back before any data flows.
- **Bandwidth:** How many bytes per second the connection can carry once data is flowing.
- **Main thread:** The single thread where the browser runs your JavaScript and draws the page. When it is busy taps feel stuck.
- **In app browser:** The small browser that opens when someone taps a link inside a chat or social app.
- **Progressive enhancement:** A page that works with basic features and adds richer ones only where the browser supports them.

> 💡 **Think of It Like This**
> 
> Picture a student cooking dinner in a college hostel room. There is one small induction plate and a tiny fridge. The power goes off at eleven every night. The warden has banned pressure cookers.
> 
> A recipe written for a hotel kitchen fails in that room. It needs four burners and a big oven and an hour of steady power. The student who eats well picks recipes that fit the room. One pot dishes that cook fast and keep well and finish before the power cut.
> 
> **The induction plate is the phone's CPU. The tiny fridge is its memory. The power cut is the network drop. The warden's rules are the browser. Design the recipe for the room your users actually live in.**

---

## 2. Device Constraints

The gap between a developer laptop and a budget phone is much bigger than most people guess.

| Limit | Developer Laptop | Budget Phone | What It Means for the Design |
|---|---|---|---|
| CPU | Fast cores and good cooling | Several times slower at running JavaScript | Ship less JavaScript and split it by route |
| Memory | 16 GB or more | 2 to 3 GB shared with every app | Keep long lists short in memory and expect tabs to reload |
| Screen | Wide and roomy | About 360 px wide | One column layouts and no hover only actions |
| Input | Mouse and keyboard | A thumb on glass | Tap targets of about 48 px with space between them |
| Battery | Plugged in | Draining all day | Avoid constant polling and busy animations |

JavaScript deserves special attention. An image of 100 KB only needs to be decoded and drawn. A script of 100 KB must be parsed and compiled and run on the main thread. On a slow CPU that work blocks every tap until it finishes.

---

## 3. Network Constraints

People often talk about network speed as one number. In practice there are four separate limits and the first one hurts the most.

- **Latency:** Every request pays a waiting cost before any data arrives. On mobile networks that cost is often 150 to 300 ms.
- **Bandwidth:** Once data flows a weak connection still moves it slowly. Large images and bundles suffer most.
- **Drops:** The signal disappears in lifts and basements and trains. Requests fail halfway.
- **Data cost:** Many users are on prepaid packs and notice when a site eats their daily data.

Latency adds up when requests wait for each other. A page that needs four trips in a row pays the waiting cost four times before it shows anything useful.

![The browser asks for the page and waits 150 ms. CSS and JavaScript come next after another 150 ms. The JavaScript then calls the API for one more 150 ms wait. The images take a final 150 ms trip. That is 600 ms of pure waiting on 4G](../images/device-network-and-browser-constraints/round-trips.png)

*Chained requests multiply the waiting cost.*

This is why frontend designs try to cut the chain. Sending data inside the first HTML response removes one trip. Telling the browser early about files it will need removes another. Fewer trips in a row often beats a faster connection.

---

## 4. Browser Constraints

Your users do not all run the newest desktop Chrome. Several browser limits shape real designs.

- **Old versions:** Many phones never update their browser. A feature from last year may be missing.
- **In app browsers:** Links opened from chat and social apps run in a stripped down browser with its own quirks.
- **iPhones:** Every browser on an iPhone sold in India uses Apple's WebKit engine underneath. Chrome on an iPhone behaves much like Safari.
- **Storage that disappears:** Safari can wipe a site's stored data after seven days of browsing without a visit. Phones short on space clear storage too.
- **Autoplay rules:** Video with sound will not start on its own in most mobile browsers.

The safe pattern is to check for a feature before using it. The page works without it and gets better with it.

```js
if ("IntersectionObserver" in window) {
  lazyLoadImagesAsTheyScrollIn();
} else {
  loadAllImagesNow();
}

if (navigator.storage && navigator.storage.persist) {
  navigator.storage.persist();
}
```

Each fallback should be boring and reliable. Loading every image at once is slower but nobody loses the page. Asking for persistent storage costs nothing when the browser does not support it.

---

## 5. Turning Constraints into a Target Profile

A list of worries is hard to design against. A single target profile is easy. Write it on the board right next to your requirements.

![The target profile for this design. Device is an Android phone with 2 GB memory. Screen is 360 px wide and touch only. Network is weak 4G with 300 ms round trips. Browser is Chrome from two years ago and in app browsers. Data is a prepaid pack that users watch](../images/device-network-and-browser-constraints/profile.png)

*One short card that every later decision must respect.*

Once the profile exists every later choice can point back to it.

| Constraint in the Profile | Design Decision It Drives |
|---|---|
| 2 GB memory | Render only the visible part of long lists |
| Weak 4G with long round trips | Send first screen data with the HTML and avoid chains of requests |
| Signal drops | Save user input locally first and send it when the network returns |
| Old Chrome and in app browsers | Check features before using them and keep a plain fallback |
| Prepaid data | Serve images at phone width in a modern compressed format |
| Touch only at 360 px | Large tap targets and no actions hidden behind hover |

> **Golden Rule**
> 
> Design for the weakest device in your target profile and test on a real one. If it works there it works everywhere.

---

## 6. A Real Story: The Mock Test That Reset Itself

Lucknow is home to many coaching centres for government job exams. An exam prep startup there runs a free national mock test every Sunday morning. Most of its students live in small towns and use budget Android phones.

Frontend developer Ayesha Siddiqui rebuilt the test page with a rich question view and a live countdown. The whole team tested it on office laptops. On the first Sunday forty thousand students logged in and the support inbox filled up within an hour.

![Students saw the test take 20 s to open because of a slow CPU and a weak signal. Answers vanished after a reload because a low memory phone killed the tab. The test ended before the timer said because timers slow down in the background. The daily data pack ran out because images were sent at desktop size](../images/device-network-and-browser-constraints/story.png)

*Every complaint traced back to a constraint the office never felt.*

The worst problem was the reload. Students who switched to a calculator app came back to a fresh page. Android had killed the tab to free memory. All answers lived only in memory and were sent at the end so they were gone.

Engineering manager Vikas Tripathi bought three budget phones for the team that week. Ayesha rebuilt the page against them.

> 💡 **Step by Step**
> 
> - She wrote a target profile. A 2 GB Android phone on weak 4G with a Chrome version two years old.
> - She rendered only the current question and the next one instead of all hundred at once.
> - Every answer goes to browser storage the moment it is tapped and syncs in the background.
> - She computed time left from the server's end time instead of counting ticks of a timer.
> - She served question images at phone width in a compressed format.
> - A small banner now appears when the network drops and the student keeps going.

The timer fix is easy to miss so it is worth a picture. Phones slow down or pause timers when the page is in the background.

![A student switches apps for a minute. Counting ticks misses that minute and the screen shows a minute too much. Reading the clock against the end time shows the true time left](../images/device-network-and-browser-constraints/timer.png)

*Never count ticks for a deadline. Read the clock against the end time.*

The next Sunday the test opened in about four seconds on the team's slowest phone. Lost answer complaints dropped to zero. Students on prepaid packs used about a third of the data they had used before.

---

## 7. Estimate Load Time in JavaScript

This demo makes the gap between a laptop and a budget phone concrete. It estimates how long two builds take to become ready on three device and network profiles.

The code needs Node.js 18 or newer and uses no packages.

```js
const PROFILES = [
  { name: "Office laptop on WiFi", kbPerSec: 2500, rttMs: 20, cpuSlowdown: 1 },
  { name: "Mid range phone on 4G", kbPerSec: 500, rttMs: 150, cpuSlowdown: 3 },
  { name: "Budget phone on weak 4G", kbPerSec: 150, rttMs: 300, cpuSlowdown: 6 },
];

const BUILDS = [
  { name: "heavy build", jsKb: 600, imageKb: 900, roundTrips: 4 },
  { name: "lean build", jsKb: 150, imageKb: 200, roundTrips: 3 },
];

const JS_MS_PER_KB_ON_LAPTOP = 1;

function estimate(build, profile) {
  const downloadMs = ((build.jsKb + build.imageKb) / profile.kbPerSec) * 1000;
  const waitingMs = build.roundTrips * profile.rttMs;
  const runMs = build.jsKb * JS_MS_PER_KB_ON_LAPTOP * profile.cpuSlowdown;
  return { downloadMs, waitingMs, runMs, totalMs: downloadMs + waitingMs + runMs };
}

const seconds = (ms) => `${(ms / 1000).toFixed(1)} s`.padStart(7);

for (const build of BUILDS) {
  console.log(`${build.name}: ${build.jsKb} KB JavaScript + ${build.imageKb} KB images, ${build.roundTrips} round trips`);
  console.log(`  ${"profile".padEnd(26)}${"download".padStart(9)}${"waiting".padStart(9)}${"run JS".padStart(9)}${"ready".padStart(9)}`);
  for (const profile of PROFILES) {
    const t = estimate(build, profile);
    console.log(`  ${profile.name.padEnd(26)}${seconds(t.downloadMs).padStart(9)}${seconds(t.waitingMs).padStart(9)}${seconds(t.runMs).padStart(9)}${seconds(t.totalMs).padStart(9)}`);
  }
  console.log("");
}

const worst = (build) => estimate(build, PROFILES[2]).totalMs;
console.log(`On the budget phone the lean build is ready ${(worst(BUILDS[0]) / worst(BUILDS[1])).toFixed(1)} times sooner`);
```

Save the file as load_estimate.mjs and run `node load_estimate.mjs` in a terminal.

```plaintext
heavy build: 600 KB JavaScript + 900 KB images, 4 round trips
  profile                    download  waiting   run JS    ready
  Office laptop on WiFi         0.6 s    0.1 s    0.6 s    1.3 s
  Mid range phone on 4G         3.0 s    0.6 s    1.8 s    5.4 s
  Budget phone on weak 4G      10.0 s    1.2 s    3.6 s   14.8 s

lean build: 150 KB JavaScript + 200 KB images, 3 round trips
  profile                    download  waiting   run JS    ready
  Office laptop on WiFi         0.1 s    0.1 s    0.1 s    0.3 s
  Mid range phone on 4G         0.7 s    0.5 s    0.5 s    1.6 s
  Budget phone on weak 4G       2.3 s    0.9 s    0.9 s    4.1 s

On the budget phone the lean build is ready 3.6 times sooner
```

Here is what each part of the code does.

1. **PROFILES.** Three setups with bandwidth and round trip time and a CPU slowdown compared with the laptop.
2. **BUILDS.** A heavy build and a lean build with their JavaScript size and image size and round trips.
3. **estimate.** Adds download time and waiting time and the time to run the JavaScript.
4. **The last line.** Compares both builds on the budget phone.

The heavy build looks fine on the laptop at 1.3 s. On the budget phone it takes almost 15 s. The lean build is ready in about 4 s on the same phone. The model is rough and real pages have more moving parts. The shape of the gap is still exactly what real users feel.

Try these changes yourself to see which limit matters most.

1. Set roundTrips to 8 for the lean build and watch the waiting column grow on the budget phone.
2. Halve the images of the heavy build and see how much of the gap closes.
3. Add a fourth profile for a fast phone on 5G and compare it with the laptop.

---

## 8. Common Mistakes

These mistakes come from designing for the room you work in instead of the room users live in.

- Testing only on a new laptop and office WiFi.
- Treating JavaScript size the same as image size.
- Keeping user input only in memory until the very end.
- Counting timer ticks to track a deadline.
- Assuming every user runs the latest browser.
- Hiding actions behind hover on a touch screen.

> **Golden Rule**
> 
> Write the target profile before you draw a single component. Every later choice should point back to it.

---

## 9. Interview Questions

These questions check whether real world limits are part of your thinking.

| Question | Short Answer |
|---|---|
| What is a target profile? | The weakest device and network and browser you promise to support well. |
| Why is JavaScript costlier than an image of the same size? | Script must be parsed and compiled and run on the main thread while an image is only decoded. |
| Why do round trips matter so much on mobile? | Each one costs 150 to 300 ms of waiting and requests that wait for each other add up. |
| What happens to a tab on a low memory phone? | The system may kill it in the background and the page reloads when the user returns. |
| How do you handle an older browser? | Check for the feature before using it and keep a plain fallback that still works. |
| How should a countdown track time? | Compare the current clock with a fixed end time instead of counting ticks. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Devices limit CPU and memory and screen size and input.
- Networks limit latency and bandwidth and stability and data cost.
- Browsers limit features and storage and behaviour.
- Latency across chained requests often hurts more than bandwidth.
- Write one target profile and design every choice against it.
- Test on a real budget phone before calling a feature done.

The next lesson **Drawing Component Trees and Data Flow** starts the architecture step and shows how to split a screen into components that respect these limits.
