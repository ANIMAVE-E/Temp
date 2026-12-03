# Micro Frontends vs Monolith Frontend

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/micro-frontends-vs-monolith-frontend

Most frontends start as one app in one repo. As more teams join that app gets slow to change and every release turns into a group event. Micro frontends promise to split it into pieces that teams ship on their own. This lesson opens the Micro Frontends module.

![A monolith frontend has one repo and one build and one deploy while micro frontends give each team its own slice joined by a shell](../images/micro-frontends-vs-monolith-frontend/overview.png)

*One app shipped together or many slices shipped alone.*

We cover what each setup is and the modular monolith in between. Then the ways slices join and a side by side comparison and why team shape decides the answer.

---

## 1. Understanding the Terms

These words come up through the whole module.

- **Monolith frontend:** One codebase with one build and one deploy for the whole site.
- **Modular monolith:** Still one build and deploy but split into modules with strict boundaries.
- **Micro frontend:** A slice of the UI that one team builds and deploys on its own.
- **Shell or host:** The app that loads the slices and joins them into one page.
- **Release train:** A shared release where every team's changes go out together.
- **Conway's law:** Systems end up shaped like the teams that build them.

> 💡 **Think of It Like This**
> 
> A big wedding can be run by one caterer who cooks every dish in one kitchen. The food matches and one person answers for everything. If the dal burns the whole meal waits.
> 
> Another family books separate counters for chaat and dosa and sweets. Each counter runs on its own and one late counter does not stop the others. Yet the plates and timings must still match or guests notice.
> 
> **The single caterer is the monolith. The counters are micro frontends and the plates are the shared design system.**

---

## 2. What a Frontend Monolith Is

A monolith is not a bad word. It is the normal starting point.

All code lives in one repo and builds into one bundle with one pipeline. One team or ten teams can work in it. Refactors are easy because one search finds every caller. Types and shared components stay in sync for free.

The pain shows up with scale. Builds get slow and merge conflicts grow. Every team waits for the same release and one broken test stops everyone.

---

## 3. The Modular Monolith in Between

There is a middle path that many teams skip.

![The spectrum runs from a plain monolith to a modular monolith to build time packages to independently deployed micro frontends](../images/micro-frontends-vs-monolith-frontend/spectrum.png)

*Each step adds independence and also adds cost.*

A modular monolith still ships as a single bundle. Each domain gets its own folder with a public entry file. Lint rules block imports into another module's internals and code owners decide who reviews what. You get most of the clean boundaries with none of the runtime cost.

---

## 4. What Micro Frontends Are

Micro frontends apply the split to the release itself.

Each team owns a slice such as search or cart or account. It has its own repo or folder and its own pipeline and its own deploy. A shell loads the slices at the right place and the user sees one site. The key word is independent. If two slices must always ship together they are not really micro frontends.

---

## 5. Integration Styles at a Glance

Slices can be joined at build time or in the browser or on the server.

![Slices join as build time packages or runtime JavaScript with Module Federation or iframes or web components or server side composition](../images/micro-frontends-vs-monolith-frontend/styles.png)

*Five ways to join slices into one page.*

Build time packages are simple but bring back a shared release. Runtime styles give true independent deploys. Each style gets its own lesson later in this module.

---

## 6. Comparing the Two Side by Side

Neither setup wins on every row.

![Micro frontends win on team autonomy while the monolith wins on UX consistency and performance and debugging](../images/micro-frontends-vs-monolith-frontend/compare.png)

*Autonomy costs consistency and speed and simple debugging.*

| Area | What changes with micro frontends |
|---|---|
| Deploys | Each team ships alone and rolls back alone |
| Tooling | More pipelines and version rules and a shell to run |
| Performance | Duplicate React copies add JS unless shared |
| Testing | Each slice passes alone yet the joined page can break |

> **Golden Rule**
> 
> Golden Rule: Micro frontends solve a people problem. If your teams are not blocking each other you do not need them.

---

## 7. Conway's Law and Team Shape

Architecture follows the org chart whether you plan it or not.

Three teams in one repo will drift toward three areas anyway. Micro frontends only work when slices match real teams with real ownership. Split the code without splitting the teams and every feature needs three repos and three deploys. Start with a modular monolith and split out a slice only when one team is truly held back.

---

## 8. A Real Story: The Friday Release Train

Palanpur in north Gujarat has a long history in the diamond trade. A local startup runs an app where traders list and buy polished stones.

Founder Daksha Chaudhary had four teams on one React app. Every Friday all changes went out together. Developer Viraj Mansuri watched a broken cart test hold back a search fix that buyers needed.

> 💡 **Step by Step**
> 
> - Lead Pinal Vyas first counted how often trains were blocked.
> - She found most blocks came from one team breaking another team's tests.
> - Viraj split the app into four modules with lint rules on imports.
> - Each module got its own tests and the pipeline ran only the changed ones.
> - Releases moved to daily and micro frontends were kept for later.

![The diamond app moved from one Friday train for all teams to daily releases where a failing test blocks only one team with one React copy](../images/micro-frontends-vs-monolith-frontend/story.png)

*A modular monolith fixed the release pain with no extra JS.*

---

## 9. Simulating Both Setups in Node

This script models four teams over twenty release slots. In the monolith one failing team stops the whole train. With micro frontends each team ships alone. It also adds up the JS sent with one framework copy and with four. Node.js 18 is enough with no packages.

```js
const teams = [
  { name: "search", codeKb: 42 },
  { name: "catalog", codeKb: 65 },
  { name: "cart", codeKb: 38 },
  { name: "account", codeKb: 27 },
];

const RELEASES = 20;
const FRAMEWORK_KB = 140;
const SHELL_KB = 12;

const fails = (teamIndex, release) => (release * 7 + teamIndex * 5) % 13 === 0;

const runMonolith = () => {
  const shipped = teams.map(() => 0);
  let blockedTrains = 0;
  let blockedReady = 0;
  for (let r = 1; r <= RELEASES; r++) {
    const broken = teams.some((_, i) => fails(i, r));
    if (broken) {
      blockedTrains++;
      teams.forEach((_, i) => {
        if (!fails(i, r)) blockedReady++;
      });
      continue;
    }
    teams.forEach((_, i) => shipped[i]++);
  }
  return { shipped, blockedTrains, blockedReady };
};

const runMicro = () => {
  const shipped = teams.map(() => 0);
  let ownFailures = 0;
  for (let r = 1; r <= RELEASES; r++) {
    teams.forEach((_, i) => {
      if (fails(i, r)) ownFailures++;
      else shipped[i]++;
    });
  }
  return { shipped, ownFailures };
};

const teamCode = teams.reduce((sum, t) => sum + t.codeKb, 0);
const monolithKb = FRAMEWORK_KB + teamCode;
const microDuplicatedKb = SHELL_KB + teams.length * FRAMEWORK_KB + teamCode;
const microSharedKb = SHELL_KB + FRAMEWORK_KB + teamCode;

const mono = runMonolith();
const micro = runMicro();

console.log(`One app, ${teams.length} teams, ${RELEASES} release slots each`);
console.log("");
console.log("Releases shipped per team");
console.log("team      monolith  micro frontends");
teams.forEach((t, i) => {
  console.log(`${t.name.padEnd(10)}${String(mono.shipped[i]).padEnd(10)}${micro.shipped[i]}`);
});
const total = (list) => list.reduce((a, b) => a + b, 0);
console.log(`${"total".padEnd(10)}${String(total(mono.shipped)).padEnd(10)}${total(micro.shipped)}`);
console.log("");
console.log(`Monolith trains stopped by one failing team: ${mono.blockedTrains}`);
console.log(`Monolith ready releases blocked by others: ${mono.blockedReady}`);
console.log(`Micro frontend releases lost to own failures: ${micro.ownFailures}`);
console.log(`Micro frontend releases blocked by others: 0`);
console.log("");
console.log("JavaScript sent to the browser");
const row = (label, kb) => console.log(`${label.padEnd(42)}${kb} KB`);
row("monolith with one framework copy", monolithKb);
row(`micro frontends with ${teams.length} framework copies`, microDuplicatedKb);
row("micro frontends with a shared framework", microSharedKb);
row("extra cost of duplicated frameworks", microDuplicatedKb - monolithKb);
```

Run it with `node compare.mjs` after saving it as compare.mjs.

```plaintext
One app, 4 teams, 20 release slots each

Releases shipped per team
team      monolith  micro frontends
search    14        19
catalog   14        18
cart      14        18
account   14        19
total     56        74

Monolith trains stopped by one failing team: 6
Monolith ready releases blocked by others: 18
Micro frontend releases lost to own failures: 6
Micro frontend releases blocked by others: 0

JavaScript sent to the browser
monolith with one framework copy          312 KB
micro frontends with 4 framework copies   744 KB
micro frontends with a shared framework   324 KB
extra cost of duplicated frameworks       432 KB
```

Micro frontends shipped 74 releases against 56. Yet four framework copies more than doubled the JS. Sharing the framework brings it back close to the monolith.

---

## 10. Common Mistakes

These turn a split into a slower app.

- **Splitting with one team.** You pay for many pipelines and gain nothing.
- **Splitting by page layer.** A header team and a footer team still ship together.
- **Skipping the modular step.** Messy code becomes messy code across repos.
- **Ignoring bundle size.** Each slice brings its own React copy.
- **No shared design system.** Buttons look different on every slice.

---

## 11. Interview Questions

These come up when an interviewer asks how a large team ships one site.

| Question | Short Answer |
|---|---|
| What is a micro frontend? | A UI slice one team builds and deploys on its own. |
| What is a modular monolith? | One build and deploy with strict module boundaries. |
| Main benefit of micro frontends? | Teams release without waiting on each other. |
| Main cost? | More JS and tooling and harder debugging. |
| How does Conway's law apply? | Slices should match real team ownership. |
| Where would you start? | A modular monolith and split only when teams block. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- A monolith ships the whole site from one repo in one release.
- A modular monolith adds strict boundaries inside one build.
- Micro frontends are slices that teams build and deploy alone.
- Slices join at build time or in the browser or on the server.
- Autonomy is gained while consistency and speed and debugging get harder.
- Split along team lines and start with a modular monolith.

The next lesson **When to Use Micro Frontends** turns these trade offs into clear signals for when the split pays off.
