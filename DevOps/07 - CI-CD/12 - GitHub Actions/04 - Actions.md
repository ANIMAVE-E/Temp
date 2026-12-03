# Actions

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-actions

Ishita was a platform engineer at a B2B billing SaaS company in Gurugram. The product ran as 23 Node.js services, each in its own repository, and each repository had a GitHub Actions workflow that started with the same 40 lines: check out the code, install Node, restore the npm cache, log in to the private package registry, install dependencies and print versions for debugging. Somebody had written those lines once, and everyone else had copied them.

Then Node.js 20 reached end of life in April 2026 and the security team asked for every service to move to Node 22. Ishita opened 23 pull requests by hand. It took two full days, four repositories were missed because their copy of the block looked slightly different, and one service with a hand edited registry step broke its release on a Friday evening. Three customers saw failed invoice exports for about 50 minutes.

The team lead asked why a one line version change needed 23 pull requests. The honest answer was that the team was copying steps instead of packaging them. GitHub has a building block for exactly this, called an **action**, and this lesson shows how to use them and how to write your own.

![Map of this topic. A black header node reads Actions and points to six parts. What an action is, a reusable step called with uses. Using an action, with, id and outputs. Inside action.yml, inputs, outputs and runs. Composite actions, bundling steps you repeat. Docker and JavaScript, the other two types. Interview questions, what they really ask.](../images/ci-cd-actions/1796025227748-425212592.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Action Is

> 💡 **In one line**
> 
> An action is a packaged, versioned unit of work, described by an action.yml file, that a workflow step runs with the uses keyword instead of writing the commands itself.

A workflow step can do one of two things. It can `run` shell commands, or it can `uses` an action. Checking out code, installing a language, logging in to a cloud and uploading artifacts are almost always actions, because thousands of teams need the same thing and nobody wants to rewrite it.

The `uses` value tells the runner where the action lives:

| uses value | Where the action comes from | Example |
|---|---|---|
| owner/repo@ref | action.yml at the root of a repository | actions/checkout@v5 |
| owner/repo/path@ref | a subfolder of a repository | zenbill/ci-actions/setup-service@v1 |
| ./path | a folder in the current repository, after checkout | ./.github/actions/setup-service |
| docker://image:tag | a container image run directly as a step | docker://alpine:3.20 |

The `@ref` can be a tag, a branch or a full commit SHA. Tags like `v5` are the common choice; a full SHA is the safest, and the next topic explains why.

---

## 2. Using an Action: with, id and outputs

Inputs go under `with`. If a later step needs a value the action produced, give the step an `id` and read `steps.<id>.outputs.<name>`.

```yaml
name: ci
on: [pull_request]
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - id: node
        uses: actions/setup-node@v5
        with:
          node-version: "22"
          cache: npm
      - run: echo "cache-hit is ${{ steps.node.outputs.cache-hit }}"
      - run: npm ci
      - run: npm test
```

*setup-node installs Node 22, restores the npm cache and exposes a cache-hit output that the next step prints.*

On a hosted Ubuntu 24.04 runner the log for the echo step looks like this on the second run, once the cache exists:

```plaintext
Run echo "cache-hit is true"
cache-hit is true
```

Notice that the log shows the expression already replaced. GitHub evaluates `${{ }}` expressions before the shell ever sees the command.

---

## 3. What Happens When a Step Says uses

![Flow in two rows. Top row: a step says uses owner/repo@v1. The runner downloads the repository at that ref. It reads action.yml for the inputs and runs section, highlighted in yellow. Bottom row: it runs the action as node, docker or composite, highlighted in yellow. The action writes outputs to the GITHUB_OUTPUT file. The final black node shows the next step reading steps.id.outputs.](../images/ci-cd-actions/1796025228731-121445579.png)

*Every action, whatever its type, is driven by its action.yml file.*

Before the job starts, the runner downloads every action the job uses, at the exact ref you asked for. Then, when the step comes up, it reads the metadata file `action.yml` (or `action.yaml`). That file has a few important keys:

- **inputs:** named values the caller passes with `with`. Each has a description, and can be required or have a default.
- **outputs:** named values the action hands back to later steps.
- **runs:** how to execute it. `using` is `node24` for JavaScript, `docker` for a container, or `composite` for a list of steps.
- **branding:** an icon and colour, only used when the action is listed on the Marketplace.

---

## 4. The Three Types of Action

| Type | runs.using | Runs on | Best for |
|---|---|---|---|
| JavaScript | node24 | Linux, Windows, macOS | Fast actions that call the GitHub API |
| Docker container | docker | Linux runners only | Tools that need a fixed environment |
| Composite | composite | Any runner the steps support | Bundling run steps and other actions |

JavaScript actions use the `@actions/core` and `@actions/github` packages and must ship with their dependencies, usually bundled into one `dist/index.js` file. Node 20 reached end of life in April 2026 and GitHub is moving JavaScript actions to `node24`, so new actions should declare `node24`. Docker actions start slower because the image is built or pulled each time, but the environment never changes.

---

## 5. Writing a Composite Action

A composite action is the fix for Ishita's copied block. It lives in a folder with an `action.yml`, and its `runs.steps` are ordinary steps. Ishita created a repository called `zenbill/ci-actions` with this file at `setup-service/action.yml`:

```yaml
name: Setup service
description: Install Node, restore the npm cache and install dependencies from the private registry
inputs:
  node-version:
    description: Node.js version to install
    required: false
    default: "22"
  npm-token:
    description: Token for the private npm registry
    required: true
outputs:
  cache-hit:
    description: Whether the npm cache was restored
    value: ${{ steps.node.outputs.cache-hit }}
runs:
  using: composite
  steps:
    - id: node
      uses: actions/setup-node@v5
      with:
        node-version: ${{ inputs.node-version }}
        cache: npm
        registry-url: https://npm.pkg.github.com
    - name: Install dependencies
      shell: bash
      run: npm ci
      env:
        NODE_AUTH_TOKEN: ${{ inputs.npm-token }}
    - name: Print versions
      shell: bash
      run: |
        echo "node $(node --version)"
        echo "npm $(npm --version)"
```

*Every run step inside a composite action must set shell. Outputs need a value that points at an inner step's output.*

Each service workflow then shrinks to this:

```yaml
name: ci
on: [pull_request]
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - id: setup
        uses: zenbill/ci-actions/setup-service@v1
        with:
          npm-token: ${{ secrets.NPM_TOKEN }}
      - run: npm test
```

```plaintext
Run echo "node $(node --version)"
node v22.21.1
npm 10.9.4
```

Those are the versions printed on one hosted runner; your patch versions will differ. Because `zenbill/ci-actions` is private, Ishita had to open its settings, go to *Actions*, then *General*, and under *Access* choose to make it accessible from repositories in the organisation. Without that, every caller fails with a "repository not found" style error.

> **Note**
> 
> A local action such as `./.github/actions/setup-service` is read from the checked out files, so `actions/checkout` must run before it. Forgetting this is the most common reason a local action "cannot be found".

---

## 6. A Docker Container Action

When the logic is a small program, a container action keeps it self contained. This one fails a pull request if a database migration file breaks the naming rule. The runner passes each input to the container as an environment variable named `INPUT_` plus the input name in capitals.

```yaml
name: Check migration names
description: Fails when a SQL migration file name breaks the V<number>__name.sql rule
inputs:
  path:
    description: Folder that holds the migration files
    default: migrations
outputs:
  bad-count:
    description: Number of badly named files
runs:
  using: docker
  image: Dockerfile
```

*action.yml for a Docker action. image: Dockerfile tells the runner to build the image from the same folder.*

```dockerfile
FROM python:3.13-slim
COPY check.py /check.py
ENTRYPOINT ["python", "/check.py"]
```

```python
import os
import re
import sys
from pathlib import Path

folder = Path(os.environ.get("INPUT_PATH", "migrations"))
pattern = re.compile(r"^V\d+__[a-z0-9_]+\.sql$")
bad = [f.name for f in sorted(folder.glob("*.sql")) if not pattern.match(f.name)]
with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
    out.write(f"bad-count={len(bad)}\n")
for name in bad:
    print(f"::error file={folder / name}::Migration name must look like V12__add_index.sql")
sys.exit(1 if bad else 0)
```

*Outputs are written as name=value lines to the file in GITHUB_OUTPUT. The ::error line becomes an annotation on the pull request.*

```plaintext
Error: Migration name must look like V12__add_index.sql
Error: Docker run failed with exit code 1
```

---

## 7. Where Should Your Action Live?

![Decision flow. A black node says steps are repeated in several workflows. A yellow question asks: one repo only, nobody else needs it? If yes, use a local action in ./.github/actions/name. If no, a second yellow question asks: inside the org only, private to the company? If yes, use a private actions repository with access turned on and a v1 tag. If no, use a public repository with a Marketplace listing.](../images/ci-cd-actions/1796025229660-857198078.png)

*Start local, move to a shared repository only when a second repository needs it.*

For shared actions, version them like a library. Create an exact release tag such as `v1.3.0`, and move a major tag `v1` to point at it, so callers on `@v1` get fixes without breaking changes:

```bash
git tag -a v1.3.0 -m "setup-service: default to Node 22"
git push origin v1.3.0
git tag -f v1 v1.3.0
git push -f origin v1
```

*Breaking changes get a new major tag, v2, so nobody on v1 is surprised.*

---

## 8. Ishita's Fix, Start to Finish

1. **Collect:** compare the 23 copies and agree on one correct version of the setup steps.
2. **Package:** move them into `zenbill/ci-actions/setup-service/action.yml` as a composite action.
3. **Allow access:** turn on organisation access in the actions repository settings.
4. **Tag:** release `v1.0.0` and point `v1` at it.
5. **Adopt:** replace the 40 copied lines in each service with one `uses` step.
6. **Change once:** the next Node upgrade is one commit to the actions repo and a new `v1` tag.

When Node 24 became the target a few months later, the change was a single pull request reviewed by two people. All 23 services picked it up on their next run, and nobody worked on a Friday evening.

> 💡 **What changed**
> 
> The setup logic stopped being text that people copied and became a versioned product with one owner. A change now happens in one place, gets reviewed once and reaches every repository through a tag.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: you can write an action in one YAML file with a composite action, no JavaScript needed.
- Reality: actions can live in private repositories and be shared inside the organisation.
- Reality: a tag like v1 can be moved by whoever controls the repo, so pin SHAs for third party code.
- Reality: Docker actions only run on Linux runners.

**❌ Cons**

- Myth: writing an action means writing a Node.js package.
- Myth: every action has to be public on the Marketplace.
- Myth: a version tag always points at the same code forever.
- Myth: a Docker action works on Windows and macOS runners too.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No shell on a composite run step | The action fails to load with a missing shell error | Set shell: bash on every run step |
| Local action before checkout | The runner cannot find action.yml | Run actions/checkout first |
| Using @main for an action | Any push to main changes your pipeline | Use a release tag or full SHA |
| Composite output without value | The output is always empty | Map it with value: steps.id.outputs.name |
| Secrets hard coded inside action.yml | Anyone with read access sees them | Pass secrets in as inputs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a GitHub Action? | A reusable unit described by action.yml, called with uses |
| Name the types of action. | JavaScript (node24), Docker container, composite, with trade offs |
| How do outputs pass between steps? | Write to GITHUB_OUTPUT, read via steps.id.outputs.name |
| Composite action or reusable workflow? | Composite bundles steps inside a job; reusable workflows bundle whole jobs |
| How do you version an action? | Exact tags plus a moving major tag; consumers pin a tag or SHA |

#### A weak answer and a strong one

> Actions are plugins from the Marketplace that you add to your workflow with uses.

> An action is a versioned unit of work defined by action.yml, with inputs, outputs and a runs section. It can be JavaScript on node24, a Docker container on Linux runners, or a composite list of steps. We had 23 services copying the same setup block, so I moved it into a private composite action tagged v1. A Node upgrade went from 23 pull requests to one.

The strong answer shows the internals, the trade offs between types and a real result with numbers.

---

## 11. Try This Today

Free in any public repository, about 30 minutes.

- **Step 1:** create `.github/actions/hello/action.yml` as a composite action with an input `name` and a run step that echoes it. Remember `shell: bash`.
- **Step 2:** add an output `greeting` by writing `echo "greeting=Hi $NAME" >> "$GITHUB_OUTPUT"` in a step with an id, and map it in `outputs`.
- **Step 3:** call it from a workflow with `uses: ./.github/actions/hello` after checkout, and print the output in the next step.
- **Step 4:** remove the checkout step, run again, and read the error so you recognise it later.

---

## 12. Key Takeaways

- An action is a reusable, versioned step defined by action.yml and called with uses.
- Inputs go in with; outputs come back through GITHUB_OUTPUT and steps.id.outputs.
- There are three types: JavaScript on node24, Docker on Linux runners, and composite.
- Composite actions are the quickest way to stop copying the same steps across repositories.
- Version shared actions with exact tags and a moving major tag, and check out code before a local action.
- Next up is **Marketplace**, which shows how to find, judge and safely use the thousands of public actions other people have written.
