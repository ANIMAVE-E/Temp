# Build Time Integration

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/build-time-integration

Once the slices are drawn they still have to become one app in the browser. The oldest way to join them is also the simplest. Each team ships a package and the host imports it like any other library.

![Three team packages are imported by the host and built into one bundle for one deploy](../images/build-time-integration/overview.png)

*Three packages go into one host build and one deploy.*

This lesson covers how the packages are shared and what you gain and the cost of lockstep releases. Then versioning and drift and when this choice fits.

---

## 1. Understanding the Terms

These words show up in every build time setup.

- **Package:** A micro frontend bundled as a library with a version number.
- **Private registry:** An npm server only your company can read such as GitHub Packages or Verdaccio.
- **Workspace:** A package in the same monorepo linked without publishing.
- **Host app:** The app that imports every package and runs the final build.
- **Semver:** Versions written as major and minor and patch like 2.1.0.
- **Peer dependency:** A library the package expects the host to provide once.
- **Version drift:** The host stays on old package versions while teams move ahead.

> 💡 **Think of It Like This**
> 
> Think of a school annual magazine. Every class writes its own pages and hands them to the editor. The press prints the whole magazine once at the end of the year.
> 
> A class that finds a spelling error in March cannot fix the copies at home. It waits for the next printing with all the other classes.
> 
> **Every class writes alone. Every class reaches readers together.**

---

## 2. How Build Time Integration Works

The setup is the same as using any library from npm.

Each team builds its slice into a package such as `@shop/cart`. It goes to a private registry or sits in a monorepo workspace. The host lists the packages in its package.json and imports them in its routes. One bundler run then produces one set of files.

```json
{
  "name": "@shop/cart",
  "version": "2.1.0",
  "main": "dist/index.js",
  "types": "dist/index.d.ts",
  "peerDependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  }
}
```

The host uses it with a plain import of `CartPage` from `@shop/cart`. There is no loader and no remote URL.

---

## 3. What You Gain and What You Pay

Most of the gains come from having one build.

![Gains are simplicity and shared types and deduped libraries while costs are lockstep releases and host rebuilds and drift](../images/build-time-integration/tradeoffs.png)

*Build time joins are easy to run and slow to release.*

- **Simple.** Any developer who has used npm understands the setup on day one.
- **Type safety.** TypeScript checks the props the host passes to every package.
- **Deduped libraries.** The bundler keeps one copy of React and lodash.
- **Easy testing.** Tests run against the real final bundle.
- **No runtime code.** Nothing in the browser fetches or wires slices together.

---

## 4. The Big Cost: Lockstep Releases

A team can publish alone but it cannot reach users alone.

![The cart fix waits in the registry until the host rebuild day](../images/build-time-integration/lockstep.png)

*A published fix waits for the next host rebuild.*

Every change needs the host to bump a version and rebuild and redeploy. So all slices go out together on the host's schedule. This is why some engineers say build time integration is not real micro frontends. Teams own their code but not their release.

> **Golden Rule**
> 
> Golden Rule: Build time integration gives teams separate code and a shared release. Choose it only when a shared release is fine.

---

## 5. Versioning and Version Drift

Semver tells the host how risky an upgrade is.

Patch 2.1.1 fixes bugs. Minor 2.2.0 adds features and stays compatible. Only a major such as 3.0.0 may break the host. Hosts often pin exact versions to stay safe and then forget to upgrade. After a few months the host runs old cart code while the cart team supports three versions.

![Drift problems paired with Renovate and Changesets and peer dependencies and workspaces](../images/build-time-integration/drift.png)

*Each drift problem has a tool or rule that eases it.*

Peer dependencies matter most for React. If each package bundled its own React the page would load two copies and hooks would fail. With React as a peer the host provides one copy. A package that needs a new React major forces every slice to move together. A monorepo with npm or pnpm workspaces removes the publish step since packages link straight from source.

---

## 6. When Build Time Is the Right Choice

This model fits more companies than people admit.

| Situation | Build time fits? |
|---|---|
| Two to four teams | Yes and the release train is cheap |
| Weekly shared release is fine | Yes since lockstep costs little |
| Strong UI consistency needed | Yes as one build means one kit version |
| Teams must ship hourly alone | No and runtime integration fits better |
| Many teams with their own pace | No as drift grows with each team |

---

## 7. A Real Story: The Terracotta Store That Waited for Friday

Bishnupur in West Bengal is known for its terracotta temples and Baluchari sarees. A local startup sells terracotta horses and sarees online across India.

Founder Sudipta Garai had three teams for catalog and cart and account. Each team published a package to a private registry. The host rebuilt every Friday. Developer Arindam Pal fixed a coupon bug on Monday and buyers hit it until Friday.

> 💡 **Step by Step**
> 
> - Lead Sohini Bauri listed every release and the day it reached buyers.
> - The average lag came to about four days per release.
> - Two packages on the host were months behind their teams.
> - Arindam moved all three packages into one monorepo with pnpm workspaces.
> - Sohini added Changesets and a build on every merge to main.

![The craft store moved from a Friday registry build to monorepo workspaces and lag fell under one day](../images/build-time-integration/story.png)

*Workspaces and a build on every merge cut the lag.*

The teams still release together but now it happens daily.

---

## 8. Modelling Release Lag in Node

This script models a host and three package teams over 21 days. It tracks published versions and host pins and the lag from each release to users. The host rebuilds only on days 7 and 14 and 21. It also flags a React peer mismatch. Node.js 18 is enough with no packages.

```js
const hostReact = 18;
const rebuildDays = [7, 14, 21];
const lastDay = 21;

const releases = [
  { day: 2, pkg: "@shop/catalog", version: "1.4.0", react: 18 },
  { day: 3, pkg: "@shop/cart", version: "2.1.0", react: 18 },
  { day: 5, pkg: "@shop/catalog", version: "1.5.0", react: 18 },
  { day: 9, pkg: "@shop/account", version: "3.0.1", react: 18 },
  { day: 10, pkg: "@shop/cart", version: "3.0.0", react: 19 },
  { day: 12, pkg: "@shop/catalog", version: "1.5.1", react: 18 },
  { day: 15, pkg: "@shop/account", version: "3.1.0", react: 18 },
  { day: 16, pkg: "@shop/cart", version: "2.1.1", react: 18 },
];

const published = {
  "@shop/catalog": [{ version: "1.3.0", react: 18 }],
  "@shop/cart": [{ version: "2.0.0", react: 18 }],
  "@shop/account": [{ version: "3.0.0", react: 18 }],
};
const pinned = { "@shop/catalog": "1.3.0", "@shop/cart": "2.0.0", "@shop/account": "3.0.0" };
const reachedOn = new Map();
const warnings = [];

const cmp = (a, b) => {
  const x = a.split(".").map(Number);
  const y = b.split(".").map(Number);
  for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] - y[i];
  return 0;
};

const pad = (s, n) => String(s).padEnd(n);

console.log("== Timeline ==");
for (let day = 1; day <= lastDay; day++) {
  for (const r of releases.filter((x) => x.day === day)) {
    published[r.pkg].push({ version: r.version, react: r.react });
    console.log(`day ${pad(day, 3)} publish ${pad(r.pkg, 14)} ${pad(r.version, 6)} needs react ${r.react}`);
  }
  if (!rebuildDays.includes(day)) continue;
  const changes = [];
  for (const pkg of Object.keys(published)) {
    const ok = published[pkg].filter((v) => v.react === hostReact).sort((a, b) => cmp(b.version, a.version));
    const newest = [...published[pkg]].sort((a, b) => cmp(b.version, a.version))[0];
    if (newest.react !== hostReact) {
      const msg = `${pkg} ${newest.version} wants react ${newest.react} but host has react ${hostReact}`;
      if (!warnings.includes(msg)) warnings.push(msg);
      console.log(`day ${pad(day, 3)} PEER MISMATCH ${msg}`);
    }
    const target = ok[0].version;
    if (target !== pinned[pkg]) {
      changes.push(`${pkg} ${pinned[pkg]} -> ${target}`);
      pinned[pkg] = target;
    }
    for (const v of published[pkg]) {
      const key = `${pkg}@${v.version}`;
      if (!reachedOn.has(key) && v.react === hostReact && cmp(v.version, target) <= 0) reachedOn.set(key, day);
    }
  }
  console.log(`day ${pad(day, 3)} HOST REBUILD and deploy: ${changes.length ? changes.join(", ") : "no changes"}`);
}

console.log("");
console.log("== Lag from team release to users ==");
console.log(`${pad("package", 15)}${pad("version", 9)}${pad("released", 10)}${pad("live", 8)}lag`);
let total = 0;
let count = 0;
for (const r of releases) {
  const live = reachedOn.get(`${r.pkg}@${r.version}`);
  const lag = live ? `${live - r.day} days` : "never shipped";
  if (live) {
    total += live - r.day;
    count++;
  }
  console.log(`${pad(r.pkg, 15)}${pad(r.version, 9)}${pad(`day ${r.day}`, 10)}${pad(live ? `day ${live}` : "none", 8)}${lag}`);
}

console.log("");
console.log("== Summary ==");
console.log(`host react ${hostReact} pins: ${Object.entries(pinned).map(([k, v]) => `${k}@${v}`).join(" ")}`);
console.log(`releases live: ${count} of ${releases.length}`);
console.log(`average lag: ${(total / count).toFixed(1)} days`);
for (const w of warnings) console.log(`blocked: ${w}`);
```

Save it as lag.mjs and run `node lag.mjs` to see this output.

```plaintext
== Timeline ==
day 2   publish @shop/catalog  1.4.0  needs react 18
day 3   publish @shop/cart     2.1.0  needs react 18
day 5   publish @shop/catalog  1.5.0  needs react 18
day 7   HOST REBUILD and deploy: @shop/catalog 1.3.0 -> 1.5.0, @shop/cart 2.0.0 -> 2.1.0
day 9   publish @shop/account  3.0.1  needs react 18
day 10  publish @shop/cart     3.0.0  needs react 19
day 12  publish @shop/catalog  1.5.1  needs react 18
day 14  PEER MISMATCH @shop/cart 3.0.0 wants react 19 but host has react 18
day 14  HOST REBUILD and deploy: @shop/catalog 1.5.0 -> 1.5.1, @shop/account 3.0.0 -> 3.0.1
day 15  publish @shop/account  3.1.0  needs react 18
day 16  publish @shop/cart     2.1.1  needs react 18
day 21  PEER MISMATCH @shop/cart 3.0.0 wants react 19 but host has react 18
day 21  HOST REBUILD and deploy: @shop/cart 2.1.0 -> 2.1.1, @shop/account 3.0.1 -> 3.1.0

== Lag from team release to users ==
package        version  released  live    lag
@shop/catalog  1.4.0    day 2     day 7   5 days
@shop/cart     2.1.0    day 3     day 7   4 days
@shop/catalog  1.5.0    day 5     day 7   2 days
@shop/account  3.0.1    day 9     day 14  5 days
@shop/cart     3.0.0    day 10    none    never shipped
@shop/catalog  1.5.1    day 12    day 14  2 days
@shop/account  3.1.0    day 15    day 21  6 days
@shop/cart     2.1.1    day 16    day 21  5 days

== Summary ==
host react 18 pins: @shop/catalog@1.5.1 @shop/cart@2.1.1 @shop/account@3.1.0
releases live: 7 of 8
average lag: 4.1 days
blocked: @shop/cart 3.0.0 wants react 19 but host has react 18
```

Releases wait four days on average even though each team published on time. Cart 3.0.0 needs React 19 and never ships because the host is on React 18. The cart team had to cut 2.1.1 on the old major.

---

## 9. Common Mistakes

These turn a simple setup into a slow one.

- **Bundling React inside each package.** Two copies load and hooks fail.
- **Pinning and forgetting.** The host drifts months behind every team.
- **Calling it independent deploys.** Teams still wait for the host release.
- **Publishing for every small change.** Workspaces avoid the registry round trip.

---

## 10. Interview Questions

These come up when an interviewer asks how slices join at build time.

| Question | Short Answer |
|---|---|
| What is build time integration? | Slices ship as packages and the host builds one bundle. |
| Why is it simple? | Plain imports with shared types and no runtime loader. |
| What is its main drawback? | Every change needs a host rebuild so releases are lockstep. |
| Why use peer dependencies? | So the host supplies one copy of React to every package. |
| How do you fight version drift? | Renovate and Changesets or a monorepo with workspaces. |
| When would you pick it? | Few teams and a shared release train and strong consistency. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Each slice is an npm package or a monorepo workspace.
- The host imports them all and builds one bundle.
- Gains are simplicity and types and deduped libraries and easy tests.
- The cost is lockstep release on the host's schedule.
- React belongs in peer dependencies so one copy loads.
- Workspaces and Renovate and Changesets reduce the pain.
- Pick it for few teams that accept a shared release.

The next lesson **Runtime Integration with Module Federation** shows how slices can load in the browser without a host rebuild.
