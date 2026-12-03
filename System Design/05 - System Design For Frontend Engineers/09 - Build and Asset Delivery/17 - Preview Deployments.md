# Preview Deployments

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/preview-deployments

A code review shows what changed in the files. It does not show how the page looks or whether the production build even works. A preview deployment fixes that by giving every pull request its own live site.

![Without previews reviewers read a diff while with previews every pull request has a live link to click before merge](../images/preview-deployments/overview.png)

*Every pull request gets a live link before it merges.*

We cover how previews are built and removed and which API they call. Then secrets and access and tests and the promotion to production.

---

## 1. Understanding Preview Terms

These words show up in every preview setup.

- **Preview deployment:** A live copy of the site built from one pull request branch.
- **Preview URL:** The unique link for that build such as pr-41.preview.example.in.
- **Teardown:** Removing the preview once the pull request is merged or closed.
- **Ephemeral backend:** A short lived API and database made for one pull request.
- **Fork PR:** A pull request from an outside copy of the repo.
- **Promotion:** Making an already tested build the live production build.

> 💡 **Think of It Like This**
> 
> A tailor in your town stitches a trial blouse before cutting the final silk. You try it on and point at the sleeve and the tailor fixes it before the real cloth is touched.
> 
> Nobody judges the fit from the measurement slip alone. Once the trial fits the tailor stitches the final piece from the same pattern.
> 
> **The trial piece is your preview. The measurement slip is the code diff.**

---

## 2. Why Previews Pay Off

A live link brings more people into review.

| Who | What they check on the preview |
|---|---|
| Designer | Spacing and colours and fonts on a real phone |
| Product manager | The full flow with real clicks before sign off |
| QA | Edge cases on the actual bundle and not a dev server |
| Developer | Build only bugs like a missing env value or a lost CSS import |

Minifying and tree shaking only happen in the real build. A preview runs that exact build so its bugs show up before merge.

---

## 3. How a Preview Is Created and Removed

The whole flow runs in CI on pull request events.

![CI builds the commit and uploads it to its own subdomain then posts the link and tears it down on merge or close](../images/preview-deployments/lifecycle.png)

*Build then upload then post the link then tear down.*

Each push builds again and the comment gets a fresh link. The URL holds the PR number and short commit hash so every link points at one exact build. Vercel and Netlify do this out of the box and a GitHub Actions workflow does it on S3.

This is cheap thanks to the atomic deploys from **Deploying a Static Frontend**. Every build lives whole in its own folder and never changes. A preview is one more folder with a subdomain.

---

## 4. Which Backend a Preview Talks To

The frontend is easy to copy. The API behind it is the hard part.

![Staging is cheap but shared while mocks are fast but drift and an ephemeral backend is isolated but costly](../images/preview-deployments/backends.png)

*Pick the backend by how often PRs change the API.*

Most teams start with staging and add mocks for hard flows like a failed payment. Use an ephemeral backend only when frontend and API often change together. Never use the production API because one test click can place a real order.

---

## 5. Secrets and Access Control

A preview is a public URL unless you lock it.

![Previews use staging keys and fork PRs get no secrets while a password and a noindex header guard access](../images/preview-deployments/guards.png)

*Staging secrets only and a lock on the door.*

> **Golden Rule**
> 
> Golden Rule: A preview never gets production secrets. Anyone who can open a pull request can change the build script and print them.

CI providers hold back secrets from fork PRs for this reason. Send `X-Robots-Tag: noindex` so a leaked link never shows up in Google.

---

## 6. Testing Against the Preview URL

The preview is the best place to run checks that need a real browser.

| Check | What it catches |
|---|---|
| Lighthouse CI | Bundle size jumps and slower LCP before merge |
| Visual regression | Pixel changes against the main branch screenshots |
| End to end tests | Broken login or checkout on the real build |

CI waits for the preview and passes its URL to the test runner. A failed check blocks the merge.

---

## 7. Cost and Cleanup

Previews pile up fast in a busy repo.

Delete the preview when the PR merges or closes. A nightly job removes old previews in case a webhook was missed. Give ephemeral backends a short timer since they cost the most.

---

## 8. Promoting a Tested Build

The last step is shipping the build you already checked.

Rebuilding on merge can give a different bundle from the one everyone tested. A safer path moves the active pointer to the tested build. This works only when the bundle reads its API address from runtime config. A bundle with the staging URL baked in can never go live.

---

## 9. A Real Story: The Sandal Filter That Only Broke Live

Ambur in Tamil Nadu is known for its leather footwear. A local exporter runs a web portal where shop owners order sandals in bulk.

Founder Kalaiselvi Jayakumar heard from buyers that the size filter did nothing after a release. Developer Farhan Sheriff saw it work on his dev server. The production build had tree shaken away the import that set it up.

> 💡 **Step by Step**
> 
> - Lead Rizwana Begum turned on a preview build for every pull request.
> - Farhan pointed previews at the staging API and set staging keys only.
> - He put a password and a noindex header in front of every preview.
> - Playwright tests now ran the size filter against each preview URL.
> - On merge the tested build was moved to production with no rebuild.

![The footwear portal moved from screenshots and buyer found bugs to live links and tested builds](../images/preview-deployments/story.png)

*Live links and tests on previews stopped bugs reaching buyers.*

---

## 10. Simulating Preview Deployments in Node

This script plays seven events for three PRs. Each build gets a link from the PR number and commit and a comment. Close or merge tears it down. Node.js 18 is enough with no packages.

```js
const events = [
  { pr: 41, type: "opened", sha: "a1f9c3e" },
  { pr: 42, type: "opened", sha: "b7d2e10" },
  { pr: 41, type: "pushed", sha: "c4e8a21" },
  { pr: 43, type: "opened", sha: "d93b7f4" },
  { pr: 42, type: "pushed", sha: "e5a0c66" },
  { pr: 43, type: "closed", sha: null },
  { pr: 41, type: "merged", sha: null },
];

const domain = "preview.example.in";
const live = new Map();
const builds = new Map();
let removed = 0;

const urlFor = (pr, sha) => `https://pr-${pr}-${sha.slice(0, 7)}.${domain}`;

const deploy = (pr, sha) => {
  const url = urlFor(pr, sha);
  const list = builds.get(pr) ?? [];
  list.push(url);
  builds.set(pr, list);
  live.set(pr, url);
  return `  comment on PR #${pr}: Preview ready at ${url}`;
};

const teardown = (pr) => {
  const count = (builds.get(pr) ?? []).length;
  removed += count;
  live.delete(pr);
  builds.delete(pr);
  return `  removed ${count} build(s) for PR #${pr}`;
};

const handle = (e) => {
  if (e.type === "opened" || e.type === "pushed") return deploy(e.pr, e.sha);
  if (e.type === "merged") return `  promote ${live.get(e.pr)} to production\n${teardown(e.pr)}`;
  return teardown(e.pr);
};

events.forEach((e, i) => {
  console.log(`event ${i + 1}: PR #${e.pr} ${e.type}${e.sha ? ` ${e.sha}` : ""}`);
  console.log(handle(e));
  console.log(`  live previews: ${live.size}`);
  for (const [pr, url] of live) console.log(`    PR #${pr} ${url}`);
});

const kept = [...builds.values()].reduce((n, list) => n + list.length, 0);
console.log(`cleanup: ${removed} builds removed and ${kept} kept for open PRs`);
```

Run it with `node previews.mjs` after saving it as previews.mjs.

```plaintext
event 1: PR #41 opened a1f9c3e
  comment on PR #41: Preview ready at https://pr-41-a1f9c3e.preview.example.in
  live previews: 1
    PR #41 https://pr-41-a1f9c3e.preview.example.in
event 2: PR #42 opened b7d2e10
  comment on PR #42: Preview ready at https://pr-42-b7d2e10.preview.example.in
  live previews: 2
    PR #41 https://pr-41-a1f9c3e.preview.example.in
    PR #42 https://pr-42-b7d2e10.preview.example.in
event 3: PR #41 pushed c4e8a21
  comment on PR #41: Preview ready at https://pr-41-c4e8a21.preview.example.in
  live previews: 2
    PR #41 https://pr-41-c4e8a21.preview.example.in
    PR #42 https://pr-42-b7d2e10.preview.example.in
event 4: PR #43 opened d93b7f4
  comment on PR #43: Preview ready at https://pr-43-d93b7f4.preview.example.in
  live previews: 3
    PR #41 https://pr-41-c4e8a21.preview.example.in
    PR #42 https://pr-42-b7d2e10.preview.example.in
    PR #43 https://pr-43-d93b7f4.preview.example.in
event 5: PR #42 pushed e5a0c66
  comment on PR #42: Preview ready at https://pr-42-e5a0c66.preview.example.in
  live previews: 3
    PR #41 https://pr-41-c4e8a21.preview.example.in
    PR #42 https://pr-42-e5a0c66.preview.example.in
    PR #43 https://pr-43-d93b7f4.preview.example.in
event 6: PR #43 closed
  removed 1 build(s) for PR #43
  live previews: 2
    PR #41 https://pr-41-c4e8a21.preview.example.in
    PR #42 https://pr-42-e5a0c66.preview.example.in
event 7: PR #41 merged
  promote https://pr-41-c4e8a21.preview.example.in to production
  removed 2 build(s) for PR #41
  live previews: 1
    PR #42 https://pr-42-e5a0c66.preview.example.in
cleanup: 3 builds removed and 2 kept for open PRs
```

Each push swaps the link for that PR. The merge promotes the reviewed build and then removes both of its builds.

---

## 11. Common Mistakes

These turn previews into a risk.

- **Using the production API.** A test order lands in the real warehouse.
- **Sharing production secrets.** Any pull request can leak them.
- **Leaving previews open.** Unfinished features get indexed and shared.
- **Never cleaning up.** Old previews and backends keep costing money.
- **Rebuilding on merge.** Production gets a bundle nobody tested.

---

## 12. Interview Questions

These come up when the talk turns to release workflow.

| Question | Short Answer |
|---|---|
| What is a preview deployment? | A live build of one pull request at its own URL. |
| Why not just review the diff? | Build bugs and design issues show only on the real build. |
| Which API should previews use? | Staging by default with mocks or an ephemeral backend when needed. |
| How do you keep previews private? | Password or SSO plus a noindex header. |
| Why do fork PRs get no secrets? | Outside code could print them in the build log. |
| How do you ship after review? | Promote the tested build instead of building again. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Every pull request gets a live link built from its branch.
- CI builds and uploads and posts the link and tears it down on merge or close.
- Point previews at staging or mocks and never at production.
- No production secrets and no secrets at all for fork PRs.
- Lock previews with a password or SSO and send noindex.
- Run Lighthouse and visual and end to end tests on the preview URL.
- Clean up old previews and promote the tested build to production.

This module ends here. The next lesson **Micro Frontends vs Monolith Frontend** opens the Micro Frontends module.
