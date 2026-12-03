# Component Library Versioning

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/component-library-versioning

Your library is now built and documented. Ten product teams depend on your Button and one careless rename can break all ten builds. Versioning is how a library team changes its API while keeping that trust.

![Every pull request declares the size of its change and a release pull request collects the notes then versions and a changelog are written while deprecations and codemods help apps move so teams upgrade without fear](../images/component-library-versioning/overview.png)

*Versioning turns many small changes into calm releases.*

This lesson covers what counts as breaking for a UI library and the Changesets workflow. Then prerelease channels and deprecation and codemods. Last comes package layout and release cadence and migration guides.

---

## 1. Understanding the Terms

A few words show up in every release discussion.

- **Public API:** Everything a consumer touches. Props and exports and DOM and tokens.
- **Changeset:** A small file in a PR that records a bump type and a note.
- **Prerelease:** A version like 3.0.0 next.2 that only opted in users install.
- **Deprecation:** A warning that something still works but will go away.
- **Codemod:** A script that rewrites consumer code to the new API.
- **Migration guide:** A page that lists every breaking change and how to fix it.

> 💡 **Think of It Like This**
> 
> Think about the Indian Railways timetable.
> 
> Small fixes like a corrected platform number happen quietly. A new stop gets added and nobody's journey breaks. A train that changes its route is announced months ahead with a fresh number and notices at every station.
> 
> **Platform fixes are patches. New stops are minors. A changed route is a major with a public notice.**

---

## 2. What Breaks a UI Library

Breaking means consumer code or screens stop working after an upgrade.

For a UI library the API is wider than the props. Teams style your inner elements and their tests query your markup.

![Removing or renaming a prop and changing DOM or token values that shift layouts are major bumps while a new prop or variant is minor and a bug fix with the same API is a patch](../images/component-library-versioning/bumps.png)

*Ask whether old consumer code still works unchanged.*

- **Removing or renaming a prop.** Old code stops compiling.
- **Changing default behaviour.** A Modal that stops closing on outside click.
- **Changing DOM structure.** Selectors and test queries stop matching.
- **Changing token values.** Bigger spacing pushes a footer off screen.
- **Raising a peer dependency major.** Requiring React 19 forces an app upgrade.
- **Dropping a browser.** Users on older Safari get a broken page.

Visual changes are a grey area. A darker shade of blue is technically a patch but it can fail every screenshot test downstream. Write a policy and publish it. Many teams treat any visible change as minor and anything that moves layout as major.

> **Golden Rule**
> 
> Golden Rule: If an upgrade can break a consumer build or test or layout then it is a major release.

---

## 3. The Changesets Workflow

Changesets puts the version decision inside each pull request.

![A developer opens a pull request with a changeset file holding the bump type and note and a bot keeps one release pull request updated whose merge bumps versions and writes the changelog before CI publishes](../images/component-library-versioning/changesets.png)

*The author decides the bump while the bot does the paperwork.*

The author runs `npx changeset` and picks the package and bump type. That writes a markdown file like this one.

```plaintext
---
"@sankheda/button": minor
---

Add a loading prop that shows a spinner and blocks clicks.
```

A bot keeps a release PR open with every pending changeset. Merging it bumps each package by its highest bump and writes the changelog. CI then publishes to npm or a private registry.

The alternative is conventional commits with `semantic-release`. Commit messages like `feat:` and `fix:` decide the bump. It needs no extra files but every commit message must be perfect.

---

## 4. Prerelease Channels

Big changes need early testers before everyone gets them.

| Channel | Who installs it |
|---|---|
| latest | Every app by default |
| next | Teams trying the coming major |
| beta | Pilot teams once the API is frozen |
| canary | Anyone testing one PR or nightly build |

Publish with a dist tag such as `npm publish --tag next`. Teams opt in with `npm install @sankheda/button@next` and plain installs stay on latest.

---

## 5. Deprecation and Codemods

Never remove an API in the same release that replaces it.

![A minor release adds the new loading prop with a dev console warning for isLoading and docs add a deprecated badge and codemod while patch releases give teams months to migrate before the planned major removes the old prop](../images/component-library-versioning/deprecation.png)

*Warn first and remove later in a planned major.*

The warning runs only in development so production consoles stay clean. Show it once per component and name the replacement.

```js
if (process.env.NODE_ENV !== "production" && props.isLoading !== undefined && !warned) {
  warned = true;
  console.warn("Button: isLoading is deprecated. Use loading. Run npx @sankheda/codemods loading-prop");
}
```

A codemod built on jscodeshift reads each file as a syntax tree. It finds Button elements and renames the attribute and writes the file back.

---

## 6. Package Layout and Cadence

How you split packages changes how versions feel.

| Choice | Trade off |
|---|---|
| A single package for all | One version to track but any break bumps everything |
| One package per component | Upgrade parts alone but version combinations multiply |
| Per component with fixed group | Separate installs that share one version number |

Pick a predictable cadence too. Patches and minors ship weekly. A major lands once or twice a year on a published date. Every major ships with a migration guide listing each break with before and after code and its codemod.

---

## 7. A Real Story: The Lacquer Furniture Store

Sankheda in Gujarat is famous for lacquered teak furniture. A store there sells swings and chairs online and runs separate apps for retail and hotel orders.

Founder Kantaben Kharadi saw the hotel app break twice in one month after library releases. Developer Bhavik Ravalia had renamed props inside minor releases.

> 💡 **Step by Step**
> 
> - Lead Dhwani Chhatbar wrote a versioning policy that listed props and DOM and tokens as public API.
> - Bhavik added Changesets so every library PR carried a bump type and a note.
> - Dhwani set up a next channel and the hotel app tested the coming major early.
> - Bhavik added a dev only warning for isLoading and wrote a codemod for it.
> - The team shipped 3.0 on its planned date with a migration guide.

![The Sankheda store moved from hand written notes and quiet breaks in minors and two days of manual upgrades to generated changelogs and breaks held for the major and one codemod run](../images/component-library-versioning/story.png)

*A clear process made upgrades boring again.*

Both apps now upgrade the library in the same week it ships.

---

## 8. Changesets and a Codemod in Plain Node

This Node.js 18 script holds changeset entries in memory. It bumps each package by its highest bump and prints a grouped changelog. Then it runs a tiny codemod that renames isLoading to loading on Button only.

```js
const current = {
  "@sankheda/button": "2.4.1",
  "@sankheda/tokens": "1.9.0",
  "@sankheda/date-picker": "0.8.3",
};

const changesets = [
  { pkg: "@sankheda/button", bump: "patch", note: "Fix focus ring clipped inside cards" },
  { pkg: "@sankheda/button", bump: "minor", note: "Add loading prop with spinner" },
  { pkg: "@sankheda/button", bump: "major", note: "Remove isLoading prop in favour of loading" },
  { pkg: "@sankheda/tokens", bump: "minor", note: "Add festive accent colour token" },
  { pkg: "@sankheda/date-picker", bump: "patch", note: "Fix wrong week start for en-IN" },
  { pkg: "@sankheda/date-picker", bump: "minor", note: "Add minDate and maxDate props" },
];

const rank = { patch: 1, minor: 2, major: 3 };

const bumpVersion = (version, bump) => {
  const [major, minor, patch] = version.split(".").map(Number);
  if (bump === "major") return `${major + 1}.0.0`;
  if (bump === "minor") return `${major}.${minor + 1}.0`;
  return `${major}.${minor}.${patch + 1}`;
};

const grouped = {};
for (const c of changesets) {
  grouped[c.pkg] ??= [];
  grouped[c.pkg].push(c);
}

console.log("Release plan");
const releases = {};
for (const pkg of Object.keys(current)) {
  const entries = grouped[pkg] ?? [];
  if (entries.length === 0) continue;
  const highest = entries.reduce((a, c) => (rank[c.bump] > rank[a] ? c.bump : a), "patch");
  releases[pkg] = { from: current[pkg], to: bumpVersion(current[pkg], highest), highest, entries };
  console.log(`  ${pkg.padEnd(22)} ${current[pkg].padEnd(6)} -> ${releases[pkg].to.padEnd(6)} (${highest}, ${entries.length} ${entries.length === 1 ? "changeset" : "changesets"})`);
}

console.log("");
console.log("CHANGELOG");
const titles = { major: "Major Changes", minor: "Minor Changes", patch: "Patch Changes" };
for (const [pkg, r] of Object.entries(releases)) {
  console.log(`## ${pkg} ${r.to}`);
  for (const bump of ["major", "minor", "patch"]) {
    const notes = r.entries.filter((e) => e.bump === bump);
    if (notes.length === 0) continue;
    console.log(`### ${titles[bump]}`);
    for (const n of notes) console.log(`- ${n.note}`);
  }
  console.log("");
}

const files = {
  "Checkout.jsx": `<Button isLoading={paying} onClick={pay}>Pay now</Button>`,
  "Cart.jsx": `<Button variant="ghost">Clear</Button>\n<Button isLoading onClick={save}>Save cart</Button>`,
  "Orders.jsx": `<Button isLoading={busy}>Reorder</Button>\n<Spinner isLoading={busy} />\n<Button isLoading={false}>Track</Button>`,
};

const renameProp = (source, component, from, to) => {
  let count = 0;
  const tag = new RegExp(`<${component}\\b[^>]*>`, "g");
  const output = source.replace(tag, (open) =>
    open.replace(new RegExp(`\\b${from}\\b(?==|\\s|/?>)`, "g"), () => {
      count++;
      return to;
    }),
  );
  return { output, count };
};

console.log("Codemod: Button isLoading -> loading");
let total = 0;
for (const [name, source] of Object.entries(files)) {
  const { output, count } = renameProp(source, "Button", "isLoading", "loading");
  total += count;
  console.log(`  ${name.padEnd(13)} ${count} changed`);
  if (count > 0) for (const line of output.split("\n")) console.log(`    ${line}`);
}
console.log(`  Total call sites changed: ${total} in ${Object.keys(files).length} files`);
console.log("  Spinner isLoading left alone because it is a different component");
```

Save it as release.mjs and run `node release.mjs` to see this output.

```plaintext
Release plan
  @sankheda/button       2.4.1  -> 3.0.0  (major, 3 changesets)
  @sankheda/tokens       1.9.0  -> 1.10.0 (minor, 1 changeset)
  @sankheda/date-picker  0.8.3  -> 0.9.0  (minor, 2 changesets)

CHANGELOG
## @sankheda/button 3.0.0
### Major Changes
- Remove isLoading prop in favour of loading
### Minor Changes
- Add loading prop with spinner
### Patch Changes
- Fix focus ring clipped inside cards

## @sankheda/tokens 1.10.0
### Minor Changes
- Add festive accent colour token

## @sankheda/date-picker 0.9.0
### Minor Changes
- Add minDate and maxDate props
### Patch Changes
- Fix wrong week start for en-IN

Codemod: Button isLoading -> loading
  Checkout.jsx  1 changed
    <Button loading={paying} onClick={pay}>Pay now</Button>
  Cart.jsx      1 changed
    <Button variant="ghost">Clear</Button>
    <Button loading onClick={save}>Save cart</Button>
  Orders.jsx    2 changed
    <Button loading={busy}>Reorder</Button>
    <Spinner isLoading={busy} />
    <Button loading={false}>Track</Button>
  Total call sites changed: 4 in 3 files
  Spinner isLoading left alone because it is a different component
```

Button had a patch and a minor and a major so it jumps to 3.0.0. The codemod skipped Spinner because it targets one component.

---

## 9. Common Mistakes

These make teams afraid of your releases.

- **Treating only props as API.** DOM and token changes break apps too.
- **Breaking changes in a minor.** Caret ranges pull them in silently.
- **Removing without warning.** Teams get no time to migrate.
- **Warnings in production.** User consoles fill with noise.
- **Majors with no guide.** Every team reverse engineers the same diff.

---

## 10. Interview Questions

These come up when a round goes deep on design systems.

| Question | Short Answer |
|---|---|
| Is a DOM change breaking? | Yes if consumers style or test against that markup. |
| How does Changesets pick a version? | It applies the highest bump among pending changesets. |
| Why use a next channel? | Pilot teams test a major before it reaches latest. |
| How do you deprecate a prop? | Add the new prop and warn in dev and remove in the next major. |
| What does a codemod do? | It rewrites consumer code from the old API to the new one. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Public API includes props and DOM and tokens and peers.
- Changesets records the bump inside each PR.
- A release PR bumps versions and writes the changelog.
- Prerelease tags let pilot teams test early.
- Deprecate with dev warnings and a codemod first.
- Ship majors on a schedule with a migration guide.

The next lesson is **Adopting a Design System Across Teams**.
