# Independent Deployments and Versioning

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/independent-deployments-and-versioning

The **Shared Authentication and Session** lesson gave every app one login. The real promise of micro frontends is that each team ships when it is ready. With eight teams shipping every day how do you stop one release from breaking the other seven?

![Each team uploads a bundle and contract tests run before the manifest points users at a version while a canary watches errors and one pointer promotes or rolls back](../images/independent-deployments-and-versioning/overview.png)

*Teams ship bundles and one manifest decides what users see.*

This lesson covers team pipelines and the release manifest. Then contracts and their tests. Then canaries and skew and what is live.

---

## 1. Understanding the Terms

These words come up whenever many teams release on their own.

- **Deployment manifest:** A small file or import map that names the live version of every app.
- **Immutable bundle:** A build stored under its version that never changes after upload.
- **Contract:** The mount API and events and props and shared deps that apps agree on.
- **Canary:** A new version served to a small slice of users first.
- **Version skew:** An open tab running old code while the server already serves new code.

> 💡 **Think of It Like This**
> 
> Think of a wedding buffet in Mysuru with five food counters.
> 
> Each cook prepares his own dish in his own kitchen. The caterer keeps one board that says which pot goes on which counter. A new rasam recipe goes to one table first. If guests frown the board points back to the old pot that is still warm.
> 
> **The cooks are teams and the pots are immutable bundles. The board is the manifest and the first table is the canary.**

---

## 2. One Pipeline per Team

Independence starts with separate pipelines and storage.

Each team has its own repo or monorepo folder. A merge builds only that team's bundle and uploads it to a path like `/cart/2.4.1/` that is never overwritten.

![Teams own their repo and pipeline and bundle path and release time while the platform owns the manifest and contract checks and canary rules and the dashboard](../images/independent-deployments-and-versioning/pipeline.png)

*Teams own their builds and the platform owns the manifest.*

Uploading is a deploy and changes nothing for users. Going live is a separate step.

---

## 3. The Manifest Is the Only Switch

One small file decides which version every user gets.

```js
{
  "header": { "version": "1.4.0", "url": "/header/1.4.0/remote.js" },
  "cart": { "version": "2.4.1", "url": "/cart/2.4.1/remote.js" },
  "search": { "version": "3.2.0", "url": "/search/3.2.0/remote.js" }
}
```

The shell reads this at boot as shown in **App Shell for Micro Frontends**. Releasing changes one line and rolling back changes it back. Old bundles stay in storage so rollback needs no rebuild.

Each change is logged with who made it and when.

> **Golden Rule**
> 
> Golden Rule: Upload freely but change the manifest only through checks.

---

## 4. Contracts and Compatibility Rules

Teams can ship alone only if nobody breaks the shared contract.

The contract is the mount API plus events and props and shared singletons. Three rules keep it safe. Add and never remove in a minor. Deprecate first and remove only after every consumer moves. Each app must accept version N and N minus 1 of any payload.

![Adding events or optional fields and deprecating and accepting two payload versions are safe in a minor while removing events or changing mount or bumping a shared singleton need a major](../images/independent-deployments-and-versioning/compat.png)

*Additions are safe and removals need a planned major.*

Each build ships a contract file listing the events it emits and consumes. CI then runs a consumer driven check against every live app. If header consumes `cart:updated` and the new cart stops emitting it then the manifest change is blocked.

---

## 5. Canaries and Feature Flags

Even a passing contract can hide a runtime bug.

So the manifest can hold a second entry per cohort. A stable hash of the user id picks a bucket from 0 to 99 and buckets under 10 get the new cart. Nobody flips between versions.

![A new cart version that passed contract tests goes to 10 percent of users by stable hash and its error rate is compared with the stable version so it either rolls back or goes to everyone](../images/independent-deployments-and-versioning/canary.png)

*The canary either rolls back or gets promoted.*

Feature flags split deploy from release in a different way. A new checkout step ships dark behind a flag and product turns it on later with no new bundle.

---

## 6. Skew and Observability

Users keep tabs open for days so two versions always run at once.

A tab may hold header 1.4.0 while a lazy route fetches cart 2.4.1. This is why N minus 1 support matters. The shell polls the manifest and shows a refresh banner or reloads on the next route change. Old bundles stay in storage for weeks so lazy chunks still load.

Every error carries the app name and version as tags so a spike points at `cart@2.4.0` alone. A release dashboard shows each app with its live version and canary share and error rate.

---

## 7. A Real Story: The Chilli Store That Broke Its Badge

Byadgi in Haveri district is known for its deep red chilli. A small brand there sells chilli powder online.

Founder Siddalingesh Byahatti split the store into header and search and cart apps. Developer Kavyashree Malagi renamed a cart event and the header badge froze at zero.

> 💡 **Step by Step**
> 
> - Lead Kalmeshwar Hosmani found that the header still listened for the old event name.
> - Kavyashree added contract files and a CI check that blocked removed events.
> - The cart emitted both names and the old one was marked deprecated.
> - A later cart release doubled checkout errors for every buyer at once.
> - Kalmeshwar added a 10 percent canary with automatic rollback on error spikes.
> - Kavyashree tagged every error with app name and version and built a dashboard.

![The Byadgi store moved from a broken header badge and a release that hit every buyer to contract checks and a canary with rollback and a version dashboard](../images/independent-deployments-and-versioning/story.png)

*Contracts and canaries and tags made solo releases safe.*

The next bad cart build reached only a few buyers and rolled back in two minutes.

---

## 8. A Release Manager in Node

This script keeps a manifest store and runs a contract check and a canary with rollback. Node.js 18 is enough.

```js
const registry = new Map();
const manifest = { live: {}, canary: null };

function hash(text) {
  let h = 2166136261;
  for (const ch of text) {
    h ^= ch.charCodeAt(0);
    h = Math.imul(h, 16777619) >>> 0;
  }
  return h;
}

function printManifest(step) {
  const live = Object.entries(manifest.live).map(([app, v]) => `${app}@${v}`).join(" ");
  const canary = manifest.canary ? `${manifest.canary.app}@${manifest.canary.version} for ${manifest.canary.percent}%` : "none";
  console.log(`  manifest after ${step}: live [${live}] canary [${canary}]`);
}

function publish(app, version, contract) {
  registry.set(`${app}@${version}`, { app, version, ...contract });
  console.log(`publish ${app}@${version} emits [${contract.emits.join(", ")}] consumes [${contract.consumes.join(", ")}]`);
}

function contractCheck(app, version) {
  const candidate = registry.get(`${app}@${version}`);
  const problems = [];
  for (const [other, v] of Object.entries(manifest.live)) {
    if (other === app) continue;
    const consumer = registry.get(`${other}@${v}`);
    for (const event of consumer.consumes) {
      const ownedByCandidate = registry.get(`${app}@${manifest.live[app]}`)?.emits.includes(event);
      if (ownedByCandidate && !candidate.emits.includes(event)) problems.push(`${other}@${v} consumes ${event}`);
    }
  }
  return problems;
}

function promote(app, version) {
  const problems = contractCheck(app, version);
  if (problems.length) {
    console.log(`  contract check BLOCKED ${app}@${version}: ${problems.join("; ")}`);
    return false;
  }
  console.log(`  contract check passed for ${app}@${version}`);
  manifest.live[app] = version;
  return true;
}

function startCanary(app, version, percent) {
  const problems = contractCheck(app, version);
  if (problems.length) {
    console.log(`  contract check BLOCKED ${app}@${version}: ${problems.join("; ")}`);
    return false;
  }
  console.log(`  contract check passed for ${app}@${version}`);
  manifest.canary = { app, version, percent };
  return true;
}

function versionFor(userId, app) {
  const c = manifest.canary;
  if (c && c.app === app && hash(userId) % 100 < c.percent) return c.version;
  return manifest.live[app];
}

const bugRate = { "cart@2.3.0": 1, "cart@2.4.0": 30, "cart@2.4.1": 1 };
const users = Array.from({ length: 60 }, (_, i) => `user${String(i + 1).padStart(3, "0")}`);

function runTraffic(app) {
  const stats = {};
  for (const user of users) {
    const version = versionFor(user, app);
    const key = `${app}@${version}`;
    stats[key] ??= { users: 0, requests: 0, errors: 0 };
    stats[key].users += 1;
    for (let r = 0; r < 5; r++) {
      stats[key].requests += 1;
      if (hash(`${user}:${version}:${r}`) % 100 < bugRate[key]) stats[key].errors += 1;
    }
  }
  for (const [key, s] of Object.entries(stats)) {
    const rate = ((s.errors / s.requests) * 100).toFixed(1);
    console.log(`  traffic ${key}: ${s.users} users ${s.requests} requests ${s.errors} errors (${rate}%)`);
  }
  return stats;
}

function judgeCanary(app) {
  const c = manifest.canary;
  const stats = runTraffic(app);
  const stable = stats[`${app}@${manifest.live[app]}`];
  const canary = stats[`${app}@${c.version}`];
  const stableRate = (stable.errors / stable.requests) * 100;
  const canaryRate = (canary.errors / canary.requests) * 100;
  if (canaryRate > stableRate + 5) {
    console.log(`  canary error rate ${canaryRate.toFixed(1)}% is above ${stableRate.toFixed(1)}% + 5: automatic rollback`);
    manifest.canary = null;
    return;
  }
  console.log(`  canary healthy: promoting ${app}@${c.version} to every user`);
  manifest.live[app] = c.version;
  manifest.canary = null;
}

console.log("step 1: first release");
publish("header", "1.4.0", { emits: [], consumes: ["cart:updated"] });
publish("cart", "2.3.0", { emits: ["cart:updated", "cart:cleared"], consumes: [] });
publish("search", "3.1.0", { emits: ["search:done"], consumes: [] });
promote("header", "1.4.0");
promote("cart", "2.3.0");
promote("search", "3.1.0");
printManifest("step 1");

console.log("step 2: search ships a minor on its own");
publish("search", "3.2.0", { emits: ["search:done", "search:cleared"], consumes: [] });
promote("search", "3.2.0");
printManifest("step 2");

console.log("step 3: cart renames its event");
publish("cart", "3.0.0", { emits: ["cart:changed", "cart:cleared"], consumes: [] });
promote("cart", "3.0.0");
printManifest("step 3");

console.log("step 4: cart keeps the old event and adds the new one");
publish("cart", "2.4.0", { emits: ["cart:updated", "cart:changed", "cart:cleared"], consumes: [] });
startCanary("cart", "2.4.0", 10);
const canaryUsers = users.filter((u) => versionFor(u, "cart") === "2.4.0");
console.log(`  canary cohort (${canaryUsers.length} of ${users.length}): ${canaryUsers.join(" ")}`);
printManifest("step 4");

console.log("step 5: watch the canary");
judgeCanary("cart");
printManifest("step 5");

console.log("step 6: cart ships the fix as a new immutable version");
publish("cart", "2.4.1", { emits: ["cart:updated", "cart:changed", "cart:cleared"], consumes: [] });
startCanary("cart", "2.4.1", 10);
judgeCanary("cart");
printManifest("step 6");

console.log(`registry keeps ${registry.size} bundles so any rollback is one pointer change`);
```

Save it as release.mjs and run `node release.mjs` to see this output.

```plaintext
step 1: first release
publish header@1.4.0 emits [] consumes [cart:updated]
publish cart@2.3.0 emits [cart:updated, cart:cleared] consumes []
publish search@3.1.0 emits [search:done] consumes []
  contract check passed for header@1.4.0
  contract check passed for cart@2.3.0
  contract check passed for search@3.1.0
  manifest after step 1: live [header@1.4.0 cart@2.3.0 search@3.1.0] canary [none]
step 2: search ships a minor on its own
publish search@3.2.0 emits [search:done, search:cleared] consumes []
  contract check passed for search@3.2.0
  manifest after step 2: live [header@1.4.0 cart@2.3.0 search@3.2.0] canary [none]
step 3: cart renames its event
publish cart@3.0.0 emits [cart:changed, cart:cleared] consumes []
  contract check BLOCKED cart@3.0.0: header@1.4.0 consumes cart:updated
  manifest after step 3: live [header@1.4.0 cart@2.3.0 search@3.2.0] canary [none]
step 4: cart keeps the old event and adds the new one
publish cart@2.4.0 emits [cart:updated, cart:changed, cart:cleared] consumes []
  contract check passed for cart@2.4.0
  canary cohort (6 of 60): user028 user030 user035 user042 user049 user055
  manifest after step 4: live [header@1.4.0 cart@2.3.0 search@3.2.0] canary [cart@2.4.0 for 10%]
step 5: watch the canary
  traffic cart@2.3.0: 54 users 270 requests 2 errors (0.7%)
  traffic cart@2.4.0: 6 users 30 requests 10 errors (33.3%)
  canary error rate 33.3% is above 0.7% + 5: automatic rollback
  manifest after step 5: live [header@1.4.0 cart@2.3.0 search@3.2.0] canary [none]
step 6: cart ships the fix as a new immutable version
publish cart@2.4.1 emits [cart:updated, cart:changed, cart:cleared] consumes []
  contract check passed for cart@2.4.1
  traffic cart@2.3.0: 54 users 270 requests 2 errors (0.7%)
  traffic cart@2.4.1: 6 users 30 requests 0 errors (0.0%)
  canary healthy: promoting cart@2.4.1 to every user
  manifest after step 6: live [header@1.4.0 cart@2.4.1 search@3.2.0] canary [none]
registry keeps 7 bundles so any rollback is one pointer change
```

The rename is blocked and the buggy canary rolls back by itself.

---

## 9. Common Mistakes

These show up in most first attempts.

- **Overwriting a bundle path.** Rollback needs a rebuild and open tabs load mixed files.
- **Editing the manifest by hand.** No checks run and no history is kept.
- **Removing an event in a minor.** Consumers break silently with no error.
- **Random canary buckets.** Users flip between versions on every visit.
- **Errors without version tags.** Nobody knows which release caused the spike.

---

## 10. Interview Questions

These come up when interviewers ask how many teams release safely.

| Question | Short Answer |
|---|---|
| What decides which version users get? | A deployment manifest or import map that the shell reads at boot. |
| Why keep bundles immutable? | Rollback becomes a pointer change and open tabs never load mixed files. |
| How do you stop breaking changes? | Add and never remove and run consumer driven contract checks in CI. |
| How does a canary pick users? | A stable hash of the user id so each user stays in one bucket. |
| How do you handle an old open tab? | Support N minus 1 and poll the manifest to prompt a refresh. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Each team owns its repo and pipeline and bundle path.
- Uploading is a deploy and editing the manifest is a release.
- Bundles are immutable so rollback is one pointer change.
- Add and deprecate before you remove and support N minus 1.
- Contract checks block a manifest change that breaks a consumer.
- Canaries use a stable hash and roll back on error spikes.
- Flags turn features on without a new bundle.
- Tag errors with app and version and show it all on a dashboard.

The next lesson **Performance Cost of Micro Frontends** looks at what all these separate bundles cost the user in load time.
