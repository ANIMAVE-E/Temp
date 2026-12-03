# Code Formatting

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-code-formatting

Charvi was a backend engineer at a B2B invoicing SaaS company in Pune. The team of 14 developers shared one repository with a Python billing service and a TypeScript web app. Nobody had ever agreed on a style. Some editors used tabs, some used four spaces, some used two. Some people liked single quotes, others double. Every editor quietly reformatted whatever file it opened.

The cost showed up in small, annoying ways. A pull request that changed 3 lines of tax logic showed 412 changed lines, because the author's editor had reindented the whole file. Charvi counted the review comments for one sprint: 38 percent of them were about spacing, quotes or line length. Merge conflicts on pure whitespace ate about 6 developer hours a week. Then a GST hotfix was delayed by 50 minutes on a Friday evening because two branches had reformatted the same file differently and the conflict looked like real logic changes.

The engineering manager asked Charvi to fix it for good. The answer was not another style guide document. It was a formatter that nobody argues with, run automatically on every laptop and enforced on every pull request in CI.

![Map of this topic. A black header node reads Code Formatting and points to six parts. What formatting is, one style applied by a tool. Check in CI, where the check flag fails the build. Formatter versus linter, layout versus bugs. Pre-commit hooks, fix before you push. Tools per stack, Prettier, Ruff and gofmt. Interview questions, what they really ask.](../images/ci-cd-code-formatting/1796024202293-614060867.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Code Formatting Means in CI

> 💡 **In one line**
> 
> Code formatting in CI means a formatter tool rewrites code into one fixed layout on developer machines, and the pipeline runs the same tool in check mode so any pull request whose files would change fails before it can be merged.

A **formatter** only changes how code looks: indentation, spaces, line breaks, quotes, trailing commas. It never changes what the code does. Because the output is decided by the tool and not by a person, two developers who format the same file always get the same bytes.

Every serious formatter has two modes. The **write mode** fixes files in place and is what developers run. The **check mode** changes nothing, prints the files that would change and exits with a non zero code. CI uses check mode, because a pipeline should report problems, not silently push commits on your behalf.

> Style is decided once, by a config file, and then never discussed again in code review.

---

## 2. Formatter vs Linter

Beginners often mix these two up. They usually run in the same CI stage, but they answer different questions.

|  | Formatter | Linter |
|---|---|---|
| Question it answers | Does the code look the standard way? | Does the code have likely bugs or bad patterns? |
| Examples | Prettier, Ruff formatter, Black, gofmt, google-java-format | ESLint, Ruff linter, Pylint, golangci-lint, Checkstyle |
| Can it change behaviour? | No, layout only | Auto fixes can change behaviour, so review them |
| Typical finding | Line longer than 88 characters, wrong indentation | Unused variable, missing await, mutable default argument |
| Arguments in review | Ends them, the tool decides | Rules are discussed and tuned per team |
| Speed in CI | Usually a few seconds | Seconds to minutes, depending on rules |

Linting gets its own topic. In this lesson the focus is the formatter, which is the cheapest quality gate you can add to any pipeline.

---

## 3. The Formatter Each Stack Uses

Most languages now have one formatter that almost everyone uses. Pick the standard one for your stack instead of inventing your own rules.

| Language | Common formatter | Check command for CI | Fix command for developers |
|---|---|---|---|
| JavaScript, TypeScript, CSS, JSON, YAML | Prettier | npx prettier --check . | npx prettier --write . |
| Python | Ruff formatter or Black | ruff format --check . | ruff format . |
| Go | gofmt (ships with Go) | gofmt -l . | gofmt -w . |
| Java | Spotless with google-java-format | mvn spotless:check | mvn spotless:apply |
| C# and .NET | dotnet format | dotnet format --verify-no-changes | dotnet format |
| Terraform | terraform fmt | terraform fmt -check -recursive | terraform fmt -recursive |
| Rust | rustfmt | cargo fmt --check | cargo fmt |

Charvi's repository needed two of these: Prettier for the `web` folder and the Ruff formatter for the Python code under `services`. Ruff's formatter is designed to produce output very close to Black, and it runs much faster on large codebases.

---

## 4. Running a Format Check by Hand

Before touching the pipeline, Charvi ran the check commands locally to see how bad things were. The outputs below are from a MacBook with Prettier 3 and Ruff installed; your file names and counts will differ.

#### Prettier

```bash
cd web
npx prettier --check .
echo "exit code: $?"
```

*Check mode lists every file that does not match the configured style and exits with code 1.*

```plaintext
Checking formatting...
[warn] src/api/invoices.ts
[warn] src/components/InvoiceTable.tsx
[warn] Code style issues found in 2 files. Run Prettier with --write to fix.
exit code: 1
```

#### Ruff formatter

```bash
ruff format --check services
ruff format --diff services/billing/tax.py
```

*`--check` lists files that would change; `--diff` shows exactly what would change without writing anything.*

```plaintext
Would reformat: services/billing/invoice.py
Would reformat: services/billing/tax.py
2 files would be reformatted, 41 files already formatted
```

#### gofmt

`gofmt -l` prints file names but always exits 0, so a CI step has to fail on its own when the list is not empty. This small script is a common pattern.

```bash
#!/usr/bin/env bash
set -euo pipefail
unformatted=$(gofmt -l .)
if [ -n "$unformatted" ]; then
  echo "These files need gofmt:"
  echo "$unformatted"
  exit 1
fi
```

*check-gofmt.sh: fail the build when gofmt would change any file.*

> **Note**
> 
> The exit code is the whole contract between a tool and CI. A step that exits 0 passes, any other code fails. Always check that your check command really exits non zero on a problem, as gofmt shows.

---

## 5. Config Files That Keep Everyone Agreed

Formatters work best with almost no configuration. Charvi kept the settings small and committed them to the repository so laptops and CI read the same rules.

```json
{
  "printWidth": 100,
  "singleQuote": true,
  "trailingComma": "all",
  "semi": true
}
```

*web/.prettierrc.json: four choices the team agreed once.*

```plaintext
root = true

[*]
end_of_line = lf
insert_final_newline = true
charset = utf-8

[*.{ts,tsx,json,yml,yaml}]
indent_style = space
indent_size = 2

[*.py]
indent_style = space
indent_size = 4
```

*.editorconfig at the repository root: basic rules most editors understand, even for file types no formatter touches.*

```plaintext
dist/
coverage/
node_modules/
package-lock.json
src/generated/
```

*web/.prettierignore: skip build output, lock files and generated code.*

One more file matters a lot: `web/package.json` pins Prettier to an exact version such as `"prettier": "3.6.2"` in `devDependencies`. Formatters change their output slightly between versions. If a laptop runs one version and CI runs another, CI fails on code that looked perfectly formatted locally. Pin the version everywhere: in package.json, in the CI install step and in the pre-commit config.

---

## 6. Adding the Format Check to the Pipeline

The format job should run on every pull request and on pushes to main. It is fast, so it is a good first gate before slower jobs like tests.

![Flow of the format check in CI from top to bottom. A black node, pull request opened, starts the format workflow. Next, install the pinned formatter, the same version as laptops. Then run in check mode with prettier check and ruff format check, highlighted in yellow. Then a yellow decision, would any file change, where the exit code decides. If yes with exit code 1, the job fails and the log lists the files. If no with exit code 0, a black node shows the job passes and merge is allowed.](../images/ci-cd-code-formatting/1796024203616-727205406.png)

*Check mode never edits files. It only decides pass or fail through the exit code.*

```yaml
name: format

on:
  pull_request:
  push:
    branches: [main]

jobs:
  format:
    runs-on: ubuntu-latest
    timeout-minutes: 5
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
          cache-dependency-path: web/package-lock.json
      - name: Install web packages
        working-directory: web
        run: npm ci
      - name: Prettier check
        working-directory: web
        run: npx prettier --check .
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
      - name: Ruff format check
        run: |
          pip install ruff==0.12.0
          ruff format --check services
```

*.github/workflows/format.yml*

- **on: pull_request and push to main:** every pull request is checked, and main is checked again after merge.
- **timeout-minutes: 5:** a format job should take under a minute; a hung job should not burn runner minutes for six hours.
- **npm ci:** installs the exact Prettier version from package-lock.json, so CI matches laptops.
- **ruff==0.12.0:** pins the Python formatter version for the same reason.
- **--check:** the key flag. Nothing is written; a non zero exit fails the job.

A failing job only blocks merges if the repository requires it. In GitHub, add the `format` job as a required status check in a branch ruleset or branch protection rule for `main`. GitLab CI does the same with a job in the `test` stage and the project setting that pipelines must succeed before merge.

---

## 7. Catching It Before CI With Pre-commit Hooks

A red CI job five minutes after pushing is annoying. Better to fix formatting on the laptop before the commit is even created. Two layers do this: format on save in the editor, and a Git pre-commit hook as a safety net.

![Developer loop in two rows. First row: save in editor, where format on save runs. Then git commit, which starts the pre-commit hook. Then, in yellow, the hook formats files and stops the commit if anything changed. Second row: git add and commit again, and now it passes. Then a black node, push to GitHub, where the CI check confirms.](../images/ci-cd-code-formatting/1796024204741-804036845.png)

*The hook fixes files on the laptop; CI only confirms what the hook already did.*

```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v5.0.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.12.0
    hooks:
      - id: ruff-format
```

*.pre-commit-config.yaml at the repository root. The ruff-pre-commit rev matches the Ruff version CI installs.*

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files
```

*`pre-commit install` writes the hook into .git/hooks once per clone. `run --all-files` checks the whole repository.*

```plaintext
trim trailing whitespace.................................................Passed
fix end of files.........................................................Passed
ruff format..............................................................Failed
- hook id: ruff-format
- files were modified by this hook

1 file reformatted, 41 files left unchanged
```

When a hook modifies files, the commit is stopped. The developer runs `git add` and commits again, and this time it passes. For the TypeScript side, many teams use Husky with lint-staged to run `prettier --write` on staged files only. Hooks can be skipped with `git commit --no-verify`, which is exactly why the CI check still exists.

---

## 8. Rolling It Out on an Old Codebase

Charvi's repository already had 43 Python files and about 300 TypeScript files in mixed styles. Turning on the CI check without preparation would have failed every open pull request. This is the order that worked.

1. **Agree once:** pick the formatters, keep the config tiny and pin the versions.
2. **Pick a quiet slot:** Charvi announced a Friday 6 PM freeze and asked everyone to push their work first.
3. **One formatting commit:** run `npx prettier --write .` in web and `ruff format services`, and merge it as a single pull request with no logic changes.
4. **Protect git blame:** add that commit's full hash to a `.git-blame-ignore-revs` file. GitHub's blame view reads this file automatically, and locally you run `git config blame.ignoreRevsFile .git-blame-ignore-revs`.
5. **Turn on the gate:** merge the format workflow and make it a required check on main.
6. **Help open branches:** ask authors to run the formatter on their branch, commit, then rebase, so conflicts stay small.
7. **Make it automatic:** share editor settings for format on save and add the pre-commit config.

> 💡 **What changed for Charvi's team**
> 
> Within two sprints, style comments in code review dropped from 38 percent to almost zero. The 3 line tax fix that once showed 412 changed lines would now show 3. Whitespace conflicts stopped, and the format job adds about 40 seconds to each pipeline. Reviews went back to discussing logic, which is what reviewers are for.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: formatters change only layout, so the code behaves exactly the same afterwards.
- Reality: a formatter ends style debates in review because the tool decides, not a senior developer.
- Reality: with pinned versions, laptops and CI produce identical output.
- Reality: a one time formatting commit plus .git-blame-ignore-revs keeps history useful.

**❌ Cons**

- Myth: a formatter can break working code.
- Myth: formatting is personal taste, so it should be left to each developer.
- Myth: CI and local results will always drift apart.
- Myth: reformatting the whole codebase ruins git blame forever.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running write mode in CI | CI edits files nobody reviews, or the job passes while the branch stays messy | Use --check in CI and write mode only on laptops |
| Not pinning the formatter version | CI fails on code that looked fine locally | Pin it in package.json, CI install and pre-commit rev |
| Mixing logic and formatting in one PR | Reviewers cannot see the real change | Do one formatting only PR first |
| Trusting gofmt -l to fail the job | It exits 0, so the job always passes | Fail when its output is not empty |
| Formatting generated or vendored code | Huge noisy diffs on every regeneration | List those paths in the ignore file |
| Relying only on pre-commit hooks | --no-verify skips them and bad code lands | Keep the CI check as the real gate |

---

## 10. Interview Questions on This Topic

Formatting questions are usually short, but they reveal whether a candidate has actually set up a pipeline.

| Question | What a strong answer includes |
|---|---|
| Formatter vs linter? | Layout only versus likely bugs; formatter output is deterministic; both run early in CI |
| Why --check in CI and not --write? | CI should report, not push unreviewed commits; non zero exit fails the job |
| Local passes, CI fails formatting. Why? | Different formatter versions or config; pin versions, use npm ci |
| How do you add a formatter to a large old repo? | One formatting commit, .git-blame-ignore-revs, then required check |
| Are pre-commit hooks enough? | No, they can be skipped with --no-verify; CI is the real gate |

#### A weak answer and a strong one

> We use Prettier so the code looks nice. Developers run it before pushing.

> We pin Prettier 3 and Ruff in the repo, run them on save and in a pre-commit hook, and CI runs prettier --check and ruff format --check as a required status check, so any unformatted file fails the pull request with exit code 1. When we adopted it, we did one formatting only commit and added its hash to .git-blame-ignore-revs, and style comments in review dropped to almost zero.

The strong answer explains check mode, version pinning, the required check and a real rollout. Each of those invites a follow up the candidate can answer from experience.

---

## 11. Try This Today

This takes about 20 minutes on a free GitHub account with public repository runners.

- **Create a repo:** add a `package.json` with Prettier pinned in devDependencies and one badly indented `app.js`.
- **Run locally:** `npx prettier --check .`, note the exit code with `echo $?`, then fix it with `--write`.
- **Add the workflow:** copy the format.yml above, keep only the Node steps, and push.
- **Break it on purpose:** open a pull request with messy spacing and watch the job fail and list the file.
- **Make it required:** add the format check to a branch ruleset on main and confirm the merge button is blocked.

---

## 12. Key Takeaways

- A formatter changes only layout, so the tool, not people, decides style.
- Developers use write mode; CI uses check mode, which fails through a non zero exit code.
- Pin the formatter version everywhere so laptops and CI produce identical output.
- Pre-commit hooks catch problems early, but only a required CI check truly enforces the rule.
- Roll out on old code with one formatting only commit and a .git-blame-ignore-revs file.
- Next up is **Code Coverage**, which shows how to measure how much of your code the tests actually run and how to use that number in CI without fooling yourself.
