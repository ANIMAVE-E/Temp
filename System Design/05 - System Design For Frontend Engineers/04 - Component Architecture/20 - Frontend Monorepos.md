# Frontend Monorepos

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/frontend-monorepos

Most companies do not stop at one frontend. There is the customer app and an admin panel for staff. There is a portal for partners and a marketing site. All of them want the same buttons and the same API types and the same lint rules. The question is where that shared code lives. A **monorepo** keeps every app and every shared package in one repository with tools that build only what a change touches. Each app still ships on its own.

![One repository holds four apps called warranty-site and dealer-portal and admin and marketing. It also holds three packages called ui and api-client and config with a root lockfile and task config. Workspaces link the packages and a task runner builds only what changed](../images/frontend-monorepos/overview.png)

*Many apps and shared packages in one repository.*

This lesson compares one repository per project with one monorepo for all of them. It shows the layout and how workspaces link packages. It covers how task runners skip work with a dependency graph and a cache and how teams keep ownership clear. You will read how a lock maker in Aligarh moved five repositories into one. A demo then works out which apps a change affects and which builds come from a cache.

---

## 1. Understanding Frontend Monorepos

These words come up in every discussion about repository layout.

- **Polyrepo:** One repository per app or library. Shared code travels between them as published packages.
- **Monorepo:** One repository that holds many apps and packages with clear boundaries between them.
- **Monolith:** One big app built and deployed as a whole. A monorepo is not a monolith because its apps still deploy on their own.
- **Workspace:** A package manager feature that links local packages to each other without publishing them first.
- **Internal package:** Shared code such as a UI kit that lives inside the monorepo and is used only by its apps.
- **Task runner:** A tool such as Turborepo or Nx that runs build and test and lint across packages in the right order.
- **Affected:** The packages a change touches directly plus every package that depends on them.
- **Remote cache:** Saved task outputs shared by CI and laptops so the same build never runs twice.

> 💡 **Think of It Like This**
> 
> Think about a housing society with five towers. Each tower could dig its own borewell and fit its own filter. Some would fit a new filter in a week and others would wait a year.
> 
> Most societies run one water system instead. One sump and one overhead tank feed every tower. When the committee fits a better filter at the tank every flat gets clean water the same day. When a pipe leaks in tower D the plumber opens only the tower D shaft and leaves the rest alone. A board near the gate lists who looks after each tower.
> 
> The risk is shared too. If something falls into the main tank every tower suffers. So the tank stays locked and the water is tested every morning.
> 
> **The society is the monorepo and each tower is an app. The tank and its filter are shared packages. Opening only one shaft is building only affected apps. The board at the gate is the code owners file. The lock on the tank is the set of checks that guard the main branch.**

---

## 2. Many Repositories or One

Both layouts work. They put the pain in different places.

| Aspect | Polyrepo | Monorepo |
|---|---|---|
| Sharing a UI kit | Publish a version and let each app upgrade when it can | Import it from the workspace so every app uses the current code |
| A change across apps | Several pull requests merged in the right order | One pull request that updates the package and every app |
| Dependency versions | Each repo picks its own and they drift apart | One lockfile and usually one version of each library |
| CI time | Small per repo | Grows fast unless you build only what changed |
| Access control | Per repository | Read access covers everything. Code owners set who reviews each folder |

The biggest polyrepo problem is drift. Every app pins the shared package version it was last tested with. Upgrading costs effort so teams postpone it.

![The warranty site uses UI kit 2.7 and the dealer portal uses 2.3. The admin console and the marketing site use 3.1. The date picker fix shipped in 3.2 and reached nobody](../images/frontend-monorepos/drift.png)

*Four apps and three different versions of one UI kit.*

- **When a Monorepo Helps**: Several apps share components and generated types. Changes often cross app boundaries. One platform team can own the tooling. You want every app on the same version of React and TypeScript.
- **When It Costs Too Much**: One small app with no shared code. Teams that never share anything and release on very different schedules. No one has time to set up caching and boundaries and CI.

---

## 3. How a Frontend Monorepo Is Laid Out

Most frontend monorepos follow the same simple shape. Apps sit in one folder and shared packages in another.

```plaintext
aligarh-frontend/
  apps/
    warranty-site/
    dealer-portal/
    admin/
    marketing/
  packages/
    ui/
    api-client/
    config/
  package.json
  pnpm-workspace.yaml
  pnpm-lock.yaml
  turbo.json
```

The workspace file tells pnpm which folders hold packages. An app then lists an internal package as a dependency with the `workspace:*` protocol. pnpm links the local folder instead of downloading anything.

```json
{
  "name": "@aligarh/dealer-portal",
  "private": true,
  "dependencies": {
    "@aligarh/ui": "workspace:*",
    "@aligarh/api-client": "workspace:*",
    "react": "^19.0.0"
  }
}
```

Yarn supports the same protocol and npm has workspaces too. Either way a change to `packages/ui` reaches every app on the next build with no publishing step.

Each shared package should have a front door. The `exports` field in its package.json lists the entry points other code may import. Node and most modern bundlers refuse paths that are not listed there. So an app cannot quietly reach into a private file inside the UI kit.

---

## 4. Build Only What Changed

A monorepo with ten apps would be painful if every commit built all ten. Task runners avoid that with two ideas. The first is a dependency graph.

![packages/config feeds packages/ui and packages/api-client. The ui package feeds all four apps. The api-client package feeds warranty-site and dealer-portal and admin. A change in api-client rebuilds those three apps and skips marketing](../images/frontend-monorepos/graph.png)

*A change in api-client touches three apps. Marketing is skipped.*

The task runner reads each package.json to learn who depends on whom. When a file changes it marks that package and walks the graph upward to every package that uses it. Nx calls these the affected projects. Turborepo can filter tasks to packages that changed since a given git commit.

The second idea is a cache keyed by a hash of the inputs.

![The source files and the dependency hashes and the task config are hashed together. If that hash was seen before the old output is restored in seconds. If not the task runs and its output is saved under that hash](../images/frontend-monorepos/cache.png)

*Same inputs give the same hash. A known hash skips the work.*

Turborepo and Nx both work this way. With a shared remote cache a build that ran on CI this morning is restored on your laptop in seconds. Here is a small turbo.json that builds each package after the packages it depends on.

```json
{
  "tasks": {
    "build": { "dependsOn": ["^build"], "outputs": ["dist/**"] },
    "test": { "dependsOn": ["^build"] },
    "lint": {}
  }
}
```

The caret in `^build` means build my dependencies first. The `outputs` list tells the cache which files to save and restore.

> **Golden Rule**
> 
> Without an affected graph and a cache a monorepo only moves your problems into one place. Set both up before the second app moves in.

---

## 5. Boundaries and Ownership

One repository makes it easy to import anything from anywhere. That freedom has to be fenced in or the monorepo turns into one tangled app.

- **Apps never import apps.** Code that two apps need moves into a package.
- **Packages have a front door.** The exports field lists what others may use.
- **Lint guards the edges.** Nx has a module boundary rule that works with tags. ESLint import rules can block paths in any setup.
- **Code owners review their folders.** A CODEOWNERS file maps folders to teams so a change to the UI kit asks the design system team for review.
- **Apps deploy on their own.** Each app keeps its own pipeline and release date even though the code sits together.

```plaintext
/apps/dealer-portal/     @aligarh-locks/dealer-team
/apps/warranty-site/     @aligarh-locks/customer-team
/packages/ui/            @aligarh-locks/design-system
/packages/api-client/    @aligarh-locks/platform
```

Breaking changes need care too. When the UI kit renames a prop the same pull request must fix every app that uses it. For a large rename add the new prop first and mark the old one deprecated. Remove it once every app has moved. If some packages must also be published for outside users a tool such as Changesets can version and publish them.

---

## 6. A Real Story: Four Apps and Four Versions of One Button

Aligarh in western Uttar Pradesh has made locks for more than a century and the city is often called the lock city of India. A lock maker there sells padlocks and door locks and newer digital locks across the country.

Its frontend had grown into five repositories. A warranty site let customers register a lock and book a service visit. A dealer portal took stock orders. An admin console served staff and a marketing site showed the catalogue. The fifth repository published the UI kit to a private npm registry.

Three problems kept coming back. The date picker in the UI kit showed the wrong month on some phones and the fix shipped in version 3.2. The warranty site picked it up after a week. But the dealer portal never did because it was stuck on 2.3 and the jump to 3.x had breaking changes. Each app also kept its own copy of the API types. When the backend renamed `warrantyEnd` to `warrantyEndsOn` the admin console was updated and the dealer portal was not. Dealers saw Invalid Date on every order for two days.

Frontend lead Faizan Qureshi took the problem to engineering manager Rachna Varshney. They agreed to move everything into one monorepo over a quarter.

> 💡 **Step by Step**
> 
> - Faizan created the new repository with apps and packages folders and pnpm workspaces. Each app moved in its own pull request.
> - The UI kit moved into packages/ui. Every app now imported it with workspace:* so only one version existed.
> - The API types were generated from the backend's OpenAPI file into packages/api-client. A renamed field now failed type checks in every app at once.
> - Shared TypeScript and lint settings moved into packages/config.
> - Turborepo ran build and test only for affected packages and a remote cache was shared by CI and laptops.
> - A CODEOWNERS file sent UI kit changes to the design system team. Each app kept its own deploy pipeline.

![With five repositories three versions of the UI kit were in use and API types copied by hand four times. A fix took weeks to reach all apps and every commit ran a full build. With one monorepo every app imports one UI kit and types are generated once. A fix lands in one pull request and only affected apps build with a cache](../images/frontend-monorepos/story.png)

*The same four apps. One place to change shared code.*

The move was not free. Bringing the dealer portal up to the current UI kit took two weeks of fixes on its own. After that the next date picker bug was fixed for all four apps in a single pull request. A typical pull request built in about four minutes because most packages came from the cache. A full build of everything took fourteen.

---

## 7. Affected Builds and a Cache in JavaScript

This demo describes the Aligarh monorepo as plain data. For each change it lists the affected packages and hashes every package's inputs to decide between a build and a cache hit.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createHash } from "node:crypto";

const workspace = {
  "packages/config": { deps: [], minutes: 0.2, files: { "tsconfig.json": "strict" } },
  "packages/ui": { deps: ["packages/config"], minutes: 1.5, files: { "Button.tsx": "v1", "DatePicker.tsx": "v1" } },
  "packages/api-client": { deps: ["packages/config"], minutes: 0.5, files: { "types.ts": "warrantyEnd" } },
  "apps/warranty-site": { deps: ["packages/ui", "packages/api-client"], minutes: 3, files: { "App.tsx": "v1" } },
  "apps/dealer-portal": { deps: ["packages/ui", "packages/api-client"], minutes: 4, files: { "App.tsx": "v1" } },
  "apps/admin": { deps: ["packages/ui", "packages/api-client"], minutes: 3.5, files: { "App.tsx": "v1" } },
  "apps/marketing": { deps: ["packages/ui"], minutes: 2, files: { "App.tsx": "v1" } },
};

function buildOrder() {
  const done = [];
  const visit = (name) => {
    if (done.includes(name)) return;
    workspace[name].deps.forEach(visit);
    done.push(name);
  };
  Object.keys(workspace).forEach(visit);
  return done;
}

function packageOf(file) {
  return Object.keys(workspace).find((name) => file.startsWith(`${name}/`));
}

function affected(changedFiles) {
  const hit = new Set(changedFiles.map(packageOf));
  let grew = true;
  while (grew) {
    grew = false;
    for (const [name, pkg] of Object.entries(workspace)) {
      if (!hit.has(name) && pkg.deps.some((d) => hit.has(d))) {
        hit.add(name);
        grew = true;
      }
    }
  }
  return buildOrder().filter((name) => hit.has(name));
}

const cache = new Map();

function run(label, changes = {}) {
  console.log(label);
  for (const [file, content] of Object.entries(changes)) {
    const name = packageOf(file);
    workspace[name].files[file.slice(name.length + 1)] = content;
  }
  if (Object.keys(changes).length) console.log(`   affected   ${affected(Object.keys(changes)).join(", ")}`);
  const hashes = {};
  let built = 0;
  let restored = 0;
  let minutes = 0;
  for (const name of buildOrder()) {
    const pkg = workspace[name];
    const input = JSON.stringify([name, pkg.files, pkg.deps.map((d) => hashes[d])]);
    hashes[name] = createHash("sha256").update(input).digest("hex").slice(0, 8);
    if (cache.has(hashes[name])) {
      restored++;
      console.log(`   cache hit  ${name.padEnd(20)} ${hashes[name]}`);
    } else {
      cache.set(hashes[name], true);
      built++;
      minutes += pkg.minutes;
      console.log(`   build      ${name.padEnd(20)} ${hashes[name]}  ${pkg.minutes} min`);
    }
  }
  console.log(`   ${built} built and ${restored} restored from cache in ${minutes.toFixed(1)} min\n`);
}

run("1. First CI run with an empty cache");
run("2. Backend renames a field in packages/api-client", { "packages/api-client/types.ts": "warrantyEndsOn" });
run("3. Date picker fix in packages/ui", { "packages/ui/DatePicker.tsx": "v2" });
run("4. The date picker fix is reverted", { "packages/ui/DatePicker.tsx": "v1" });
run("5. Copy change inside apps/marketing only", { "apps/marketing/App.tsx": "v2" });
```

Save the file as monorepo_build.mjs and run `node monorepo_build.mjs` in a terminal.

```plaintext
1. First CI run with an empty cache
   build      packages/config      eb7a4a2d  0.2 min
   build      packages/ui          087583bd  1.5 min
   build      packages/api-client  9a8e7a50  0.5 min
   build      apps/warranty-site   aae02783  3 min
   build      apps/dealer-portal   4e40f8c8  4 min
   build      apps/admin           9635e459  3.5 min
   build      apps/marketing       c9ed1d66  2 min
   7 built and 0 restored from cache in 14.7 min

2. Backend renames a field in packages/api-client
   affected   packages/api-client, apps/warranty-site, apps/dealer-portal, apps/admin
   cache hit  packages/config      eb7a4a2d
   cache hit  packages/ui          087583bd
   build      packages/api-client  9930471d  0.5 min
   build      apps/warranty-site   1195e03f  3 min
   build      apps/dealer-portal   e084a6d3  4 min
   build      apps/admin           69c0c0e4  3.5 min
   cache hit  apps/marketing       c9ed1d66
   4 built and 3 restored from cache in 11.0 min

3. Date picker fix in packages/ui
   affected   packages/ui, apps/warranty-site, apps/dealer-portal, apps/admin, apps/marketing
   cache hit  packages/config      eb7a4a2d
   build      packages/ui          a98ff2e2  1.5 min
   cache hit  packages/api-client  9930471d
   build      apps/warranty-site   66fbddf2  3 min
   build      apps/dealer-portal   718e401a  4 min
   build      apps/admin           1bcbeff8  3.5 min
   build      apps/marketing       03f46a6e  2 min
   5 built and 2 restored from cache in 14.0 min

4. The date picker fix is reverted
   affected   packages/ui, apps/warranty-site, apps/dealer-portal, apps/admin, apps/marketing
   cache hit  packages/config      eb7a4a2d
   cache hit  packages/ui          087583bd
   cache hit  packages/api-client  9930471d
   cache hit  apps/warranty-site   1195e03f
   cache hit  apps/dealer-portal   e084a6d3
   cache hit  apps/admin           69c0c0e4
   cache hit  apps/marketing       c9ed1d66
   0 built and 7 restored from cache in 0.0 min

5. Copy change inside apps/marketing only
   affected   apps/marketing
   cache hit  packages/config      eb7a4a2d
   cache hit  packages/ui          087583bd
   cache hit  packages/api-client  9930471d
   cache hit  apps/warranty-site   1195e03f
   cache hit  apps/dealer-portal   e084a6d3
   cache hit  apps/admin           69c0c0e4
   build      apps/marketing       3d45ffcf  2 min
   1 built and 6 restored from cache in 2.0 min
```

Here is what each part of the code does.

1. **workspace.** Each package with what it depends on and its files and a pretend build time.
2. **buildOrder.** Sorts packages so every dependency builds before the packages that use it.
3. **affected.** Starts from the changed packages and keeps adding anything that depends on them.
4. **run.** Hashes each package's name and files with its dependencies' hashes. A known hash is a cache hit and a new one is a build.

The first run builds all seven packages in 14.7 minutes. The field rename rebuilds only api-client and the three apps that use it. Then the date picker fix rebuilds the UI kit and all four apps. Reverting that fix builds nothing because every hash matches a build saved earlier. The cache cares about content and not about time. A copy change in marketing rebuilds only marketing.

Try these changes yourself.

1. Make marketing depend on api-client and run step 2 again.
2. Clear the cache before step 4 and compare the minutes.

---

## 8. Common Mistakes

These mistakes turn a monorepo into a slower version of the old problem.

- Moving apps into one repository without affected builds or a cache.
- Letting one app import files from another app.
- Importing deep private files from a package instead of its entry points.
- Keeping different versions of React or TypeScript in different apps.
- Releasing every app together because the code now sits together.
- Making breaking package changes without fixing every app in the same pull request.

---

## 9. Interview Questions

These questions check whether you can explain when a monorepo is worth it and how to run one.

| Question | Short Answer |
|---|---|
| What is a monorepo? | One repository holding many apps and shared packages with clear boundaries between them. |
| Is a monorepo the same as a monolith? | No. The code lives together but each app still builds and deploys on its own. |
| What problem does it solve for frontend teams? | Shared code such as a UI kit and API types stays on one version and a cross app change fits in one pull request. |
| How do you keep CI fast? | Build only the affected packages and restore the rest from a cache keyed by a hash of the inputs. |
| What are workspaces? | A package manager feature that links local packages so apps import them without publishing. |
| How do you stop teams stepping on each other? | Boundary lint rules and package entry points and a code owners file for each folder. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A monorepo holds many apps and packages in one repository.
- It is not a monolith because each app still deploys on its own.
- Workspaces link internal packages so every app uses the current shared code.
- Polyrepos let shared package versions drift apart across apps.
- Task runners build only affected packages and cache the rest by input hash.
- Boundaries and entry points and code owners keep the repository from tangling.

The next lesson opens the State Management module. It sorts the state in an app into five kinds called **local and global and server and URL and form state**.
