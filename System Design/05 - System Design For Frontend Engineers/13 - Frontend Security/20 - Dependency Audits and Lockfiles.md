# Dependency Audits and Lockfiles

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/dependency-audits-and-lockfiles

**Subresource Integrity and npm Supply Chain** showed how bad packages sneak in and promised a closer look at lockfiles and audits. Those two tools answer simple questions. What exactly did we ship? Is any of it known to be broken?

![Ranges allow drift so a lockfile pins the tree and an audit checks it and a policy decides what blocks release](../images/dependency-audits-and-lockfiles/overview.png)

*Pin the tree then check it then decide.*

You will see why the installed tree drifts without a code change and how lockfiles stop it. Then come audits and fixes and update bots and SBOMs. The lesson ends with a CI policy that teams can live with.

---

## 1. Understanding the Terms

Learn these words first.

- **Semver range:** A rule in `package.json` that allows many versions instead of one.
- **Lockfile:** A file that records the exact version and hash of every package in the tree.
- **Advisory:** A public report that a package version has a security bug.
- **Override:** A rule that forces one version of a transitive package across the whole tree.
- **SBOM:** A software bill of materials. It lists every component you ship.

> 💡 **Think of It Like This**
> 
> The midday meal kitchen at a village school in Washim orders rice by a simple rule. Any mill may supply it if the grade is right. Two cooks may get rice from two mills and both follow the rule.
> 
> The stock register is stricter. It records the mill and the lot number of every sack that came in. When the food safety office sends a notice about one bad lot the head teacher checks the register and pulls only those sacks.
> 
> **The ordering rule is the semver range. The stock register is the lockfile. The notice is the advisory and checking the register is the audit.**

---

## 2. Why the Tree Drifts

A range lets your install change while your code stays still.

A caret like `^3.4.1` accepts any 3.x version from 3.4.1 upward. A tilde like `~3.4.1` accepts only patches below 3.5.0. Transitive packages carry their own ranges too. So a fresh install on Monday can differ from one on Friday.

![The same caret range gives a new version on a fresh install but the same pinned version on a clean install from the lockfile](../images/dependency-audits-and-lockfiles/drift.png)

*The lockfile turns a range into one answer.*

Every package manager writes one: `package-lock.json` for npm and `pnpm-lock.yaml` for pnpm. Yarn writes `yarn.lock` and Bun writes `bun.lock`. Each records versions and resolved URLs and integrity hashes for the full tree.

- **Commit the lockfile.** An app without one has no fixed build.
- **Install strictly in CI.** Clean installs fail when the lockfile and `package.json` disagree.
- **Read lockfile diffs.** Look for new packages and resolved URLs that point at an unexpected registry.

```bash
npm ci --ignore-scripts
npm audit --omit=dev --audit-level=high

pnpm install --frozen-lockfile
pnpm audit --prod --audit-level high
```

> **Golden Rule**
> 
> Golden Rule: The lockfile is the real list of what you ship. Treat a change to it like a change to code.

---

## 3. Audits and the Noise Problem

An audit compares your locked tree with a list of known bugs.

Both `npm audit` and `pnpm audit` read advisories from the GitHub advisory database. Each finding has a severity of low or moderate or high or critical. A big app often shows dozens of findings and most need no panic.

- **Dev only findings.** A bug in a test runner never reaches the browser.
- **Unreachable code.** The flawed function may sit in a path your app never calls.
- **Transitive findings.** The bug lives three levels deep and only the parent can change it.

![Four kinds of audit finding beside the usual action such as upgrading the direct package or adding an override or accepting with an expiry](../images/dependency-audits-and-lockfiles/triage.png)

*Every finding gets an owner and an action.*

Start with `npm audit fix` for safe bumps. Next upgrade the direct parent that pulls the bad package. If the parent is slow you can force a patched version with `overrides` in npm. Yarn calls it `resolutions` and pnpm uses `pnpm.overrides`. Sometimes the best fix is deleting the package.

```js
{
  "dependencies": {
    "form-helper": "^4.2.0"
  },
  "overrides": {
    "deep-merge-lite": "1.2.4"
  }
}
```

Remove an override once the parent ships the fix. Old overrides can pin you to stale code later.

---

## 4. Update Bots and Knowing What You Ship

Small regular updates hurt far less than one huge jump a year.

![Update bot settings such as grouping and schedules and auto merge and a minimum release age beside why each one helps](../images/dependency-audits-and-lockfiles/bots.png)

*Steady small updates with a short wait.*

Dependabot and Renovate open pull requests for new versions. Renovate supports a release age delay directly. That delay echoes the waiting period from the previous lesson.

| Practice | What it gives you |
|---|---|
| SBOM in CycloneDX or SPDX format | A list you can search when a new advisory lands |
| Licence check in CI | Early warning on licences your company cannot ship |
| Fail on high and critical in production | A gate people respect because it rarely cries wolf |
| Exceptions with an owner and expiry date | Accepted risk that comes back for review |

---

## 5. A Real Story: The Booking Page That Broke on a Friday

A small travel startup in Bhadrachalam in Telangana sells Godavari river cruises and temple visits.

Frontend lead Bhargavi Gaddam owned the booking site. Developer Saikiran Thummala built the date screens. Manikanta Bollineni ran the build pipeline.

> 💡 **Step by Step**
> 
> - A Friday deploy showed wrong cruise dates though nobody had touched that screen.
> - Saikiran found a date package had moved to a new minor version through a caret range.
> - Manikanta saw the lockfile sat in the ignore list so every build resolved afresh.
> - Bhargavi committed the lockfile and switched CI to clean installs and a production audit gate.
> - A grouped Renovate update later added a stray package and the lockfile diff check caught it.

![Three problems at the Bhadrachalam travel startup with the cause and the fix for each](../images/dependency-audits-and-lockfiles/story.png)

*Each fix made the build repeatable and reviewable.*

---

## 6. Resolve and Audit and Diff in Node

This Node.js 18 script uses no packages. It resolves two ranges and applies an audit policy and compares two lockfiles.

```js
const published = ["3.4.0", "3.4.1", "3.4.2", "3.5.0", "3.6.0", "4.0.0"];
const parse = (v) => v.split(".").map(Number);
const cmp = (a, b) => {
  const x = parse(a);
  const y = parse(b);
  for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] - y[i];
  return 0;
};

const upperBound = (range) => {
  const [maj, min] = parse(range.slice(1));
  if (range[0] === "^") return `${maj + 1}.0.0`;
  return `${maj}.${min + 1}.0`;
};

const resolve = (range) => {
  const low = range.slice(1);
  const high = upperBound(range);
  const ok = published.filter((v) => cmp(v, low) >= 0 && cmp(v, high) < 0);
  return ok.sort(cmp).at(-1);
};

const lockedVersion = "3.4.1";
console.log("Part A: ranges against chart-kit releases");
for (const range of ["^3.4.1", "~3.4.1"]) {
  const today = resolve(range);
  console.log(`  ${range.padEnd(8)} below ${upperBound(range).padEnd(6)} install picks ${today} lockfile pins ${lockedVersion}`);
}

const today = "2026-11-27";
const report = [
  { pkg: "tiny-markdown", severity: "high", scope: "prod", direct: true, fixedIn: "2.3.1" },
  { pkg: "deep-merge-lite", severity: "critical", scope: "prod", direct: false, parent: "form-helper", fixedIn: "1.2.4" },
  { pkg: "dev-proxy-kit", severity: "high", scope: "dev", direct: true, fixedIn: "5.0.2" },
  { pkg: "url-split", severity: "moderate", scope: "prod", direct: false, parent: "router-mini", fixedIn: "0.9.3" },
  { pkg: "svg-clean-mini", severity: "high", scope: "prod", direct: false, parent: "icon-pack", fixedIn: null },
];
const exceptions = { "svg-clean-mini": { expires: "2026-12-15", reason: "sanitizer path never called" } };

const blocking = (a) => a.scope === "prod" && (a.severity === "high" || a.severity === "critical");
const suggest = (a) => {
  const ex = exceptions[a.pkg];
  if (ex && ex.expires >= today) return `accepted until ${ex.expires} (${ex.reason})`;
  if (a.direct) return `upgrade direct dependency to ${a.fixedIn}`;
  if (a.fixedIn) return `add override ${a.pkg}@${a.fixedIn} under ${a.parent}`;
  return "no fix yet so remove it or accept with expiry";
};

console.log("");
console.log(`Part B: CI policy on ${today}`);
let failures = 0;
for (const a of report) {
  let status = "report";
  if (blocking(a)) {
    const ex = exceptions[a.pkg];
    status = ex && ex.expires >= today ? "accepted" : "BLOCK";
  }
  if (status === "BLOCK") failures++;
  console.log(`  ${status.padEnd(8)} ${a.pkg.padEnd(16)} ${a.severity.padEnd(8)} ${a.scope.padEnd(4)} ${a.direct ? "direct" : "transitive"}`);
  if (status !== "report") console.log(`           fix: ${suggest(a)}`);
}
console.log(`  result: ${failures > 0 ? "FAIL" : "PASS"} with ${failures} blocking advisories`);

const oldLock = {
  "node_modules/chart-kit": { version: "3.4.1", resolved: "https://registry.npmjs.org/chart-kit/-/chart-kit-3.4.1.tgz" },
  "node_modules/date-lite": { version: "2.1.0", resolved: "https://registry.npmjs.org/date-lite/-/date-lite-2.1.0.tgz" },
};
const newLock = {
  "node_modules/chart-kit": { version: "3.4.1", resolved: "https://registry.npmjs.org/chart-kit/-/chart-kit-3.4.1.tgz" },
  "node_modules/date-lite": { version: "2.1.0", resolved: "https://npm-mirror.example.net/date-lite/-/date-lite-2.1.0.tgz" },
  "node_modules/left-trim-x": { version: "0.0.3", resolved: "https://registry.npmjs.org/left-trim-x/-/left-trim-x-0.0.3.tgz" },
};

console.log("");
console.log("Part C: lockfile diff review");
const expectedHost = "registry.npmjs.org";
for (const [path, entry] of Object.entries(newLock)) {
  const name = path.replace("node_modules/", "");
  const before = oldLock[path];
  const host = new URL(entry.resolved).host;
  if (!before) console.log(`  NEW PACKAGE   ${name}@${entry.version} ask who added it and why`);
  else if (before.version !== entry.version) console.log(`  VERSION       ${name} ${before.version} to ${entry.version}`);
  if (host !== expectedHost) console.log(`  REGISTRY      ${name} now resolves from ${host}`);
}
for (const path of Object.keys(oldLock)) if (!newLock[path]) console.log(`  REMOVED       ${path.replace("node_modules/", "")}`);
```

Save it as audit.mjs and run `node audit.mjs` to see this output.

```plaintext
Part A: ranges against chart-kit releases
  ^3.4.1   below 4.0.0  install picks 3.6.0 lockfile pins 3.4.1
  ~3.4.1   below 3.5.0  install picks 3.4.2 lockfile pins 3.4.1

Part B: CI policy on 2026-11-27
  BLOCK    tiny-markdown    high     prod direct
           fix: upgrade direct dependency to 2.3.1
  BLOCK    deep-merge-lite  critical prod transitive
           fix: add override deep-merge-lite@1.2.4 under form-helper
  report   dev-proxy-kit    high     dev  direct
  report   url-split        moderate prod transitive
  accepted svg-clean-mini   high     prod transitive
           fix: accepted until 2026-12-15 (sanitizer path never called)
  result: FAIL with 2 blocking advisories

Part C: lockfile diff review
  REGISTRY      date-lite now resolves from npm-mirror.example.net
  NEW PACKAGE   left-trim-x@0.0.3 ask who added it and why
```

The caret range drifts two minors ahead while the lockfile holds steady. Only production findings at high or critical block the build. The dev tool and the moderate bug stay as reports. The diff flags a mirror registry and a package that nobody requested.

---

## 7. Common Mistakes

These show up in many frontend repos.

- **Ignoring the lockfile in git.** Every build becomes a different app.
- **Running a plain install in CI.** It can rewrite the lockfile and hide drift.
- **Approving lockfile diffs unread.** Stray packages and odd registries hide there.
- **Blocking on every audit warning.** People learn to skip the gate.
- **Forcing npm audit fix with the force flag.** It can jump major versions and break the app.
- **Exceptions with no expiry.** Accepted risk turns into forgotten risk.

---

## 8. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Caret or tilde? | Caret allows minor updates and tilde allows only patches. |
| Why commit the lockfile? | Every machine installs the same exact tree. |
| What does a clean CI install do? | It installs from the lockfile and fails if it is stale. |
| How do you fix a transitive advisory? | Upgrade the parent or force a patched version with an override. |
| How do you cut audit noise? | Gate only on high and critical in production code. |
| Why wait before new versions? | Most bad releases are pulled within days. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

- Ranges let the installed tree drift without any code change.
- Lockfiles pin exact versions and hashes and must be committed.
- Use clean installs in CI and read every lockfile diff.
- Fix findings by upgrading or overriding or removing the package.
- Use update bots with groups and a short wait and keep an SBOM.
- Gate on high and critical in production and give exceptions an expiry.

This ends the Frontend Security module. The next lesson is **Polling vs Long Polling vs SSE vs WebSocket on the Client**.
