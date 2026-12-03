# Secrets

*CI/CD › Environment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-secrets

Meher was a DevOps engineer at an insurance tech startup in Chennai with 18 services and one shared GitHub organisation. On a Saturday morning the finance lead called: the SMS provider had sent a bill alert. Overnight, someone had sent about 2.1 lakh promotional messages through the company's account, and the bill had already crossed ₹38,000.

The SMS API key had never been committed to Git. Meher checked. But two months earlier a developer had passed it, along with an npm token, into a Docker build with `--build-arg`, and that image had been pushed by mistake to a public registry repository. Anyone could pull it and run `docker history --no-trunc` to read both values. Meher spent the weekend rotating nine secrets, and the following month redesigning how secrets move through every pipeline. This lesson follows that redesign.

![Map of this topic. A black header node called Secrets points to six parts. What counts as a secret, keys, tokens and passwords. Where they are stored, CI stores and vaults. Masking in logs and where it fails. Secrets in Docker builds, mounts not build args. Fetching at run time with OIDC and a vault. Interview questions, what they really ask.](../images/ci-cd-secrets/1796025151151-175802563.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Counts as a Secret in a Pipeline

> 💡 **In one line**
> 
> A secret is any value that grants access or proves identity, such as a password, API key, token, private key or certificate, and a pipeline must store it encrypted, hand it only to the steps that need it, and keep it out of code, logs and build artifacts.

The previous topic covered environment variables, which are fine for settings like an API URL. The test for a secret is simple: **if a stranger copied this value, could they do something harmful?** If yes, it is a secret. An API URL fails that test. Meher's SMS key passed it, expensively.

Pipelines handle more secrets than most apps: registry passwords, cloud credentials, package tokens, SSH deploy keys, database passwords for migrations, signing keys and third party API keys. Each one is a door into something, and the pipeline holds the keys to all of them.

---

## 2. Where Pipeline Secrets Are Stored

| Store | How a job reads it | Good to know |
|---|---|---|
| GitHub Actions secrets | ${{ secrets.NAME }} at org, repo or environment level | Encrypted, masked in logs, not passed to workflows from forked pull requests |
| GitLab CI/CD variables | $NAME in the job script | Mark them Masked and Protected so only protected branches see them |
| Jenkins credentials | withCredentials or credentials() in a Jenkinsfile | Stored in Jenkins, bound to a variable only inside the block |
| HashiCorp Vault | Vault CLI, API or a CI plugin | Can issue dynamic secrets that expire on their own |
| Cloud secret managers | AWS Secrets Manager, Azure Key Vault, Google Cloud Secret Manager | Access through IAM, with audit logs and built in rotation options |

A good rule: the CI store is fine for a handful of secrets that only the pipeline uses. Secrets shared by the pipeline and the running app, such as a database password, live in one central manager, and the pipeline fetches them when needed. That way rotating a secret means changing it in one place.

In GitHub, **environment secrets** add a gate. A job only receives production secrets if it declares `environment: production`, and if that environment has required reviewers, the job waits until someone approves it.

---

## 3. Using Secrets Safely in GitHub Actions

Here is the build workflow Meher's team uses now. Two secrets are involved, and neither ever appears in the file.

```yaml
name: build-claims-api
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v5
      - uses: docker/setup-buildx-action@v3
      - name: Build image without baking secrets
        uses: docker/build-push-action@v6
        with:
          context: .
          push: false
          tags: claims-api:${{ github.sha }}
          secrets: |
            npm_token=${{ secrets.NPM_TOKEN }}
      - name: Check SMS provider
        env:
          SMS_API_KEY: ${{ secrets.SMS_API_KEY }}
        run: |
          curl -fsS -H "Authorization: Bearer $SMS_API_KEY" https://sms.example.in/v1/health
```

*The npm token goes to the build as a BuildKit secret, not a build argument. The SMS key is mapped into one step's env and read by the shell.*

Mapping a secret into `env:` and reading it as `$SMS_API_KEY` is safer than writing `${{ secrets.SMS_API_KEY }}` straight inside `run:`. The expression form pastes the raw value into the script text before it runs, which makes accidental leaks and shell injection more likely. The step log of a successful run looks like this:

```plaintext
Run curl -fsS -H "Authorization: Bearer $SMS_API_KEY" https://sms.example.in/v1/health
  curl -fsS -H "Authorization: Bearer $SMS_API_KEY" https://sms.example.in/v1/health
  shell: /usr/bin/bash -e {0}
  env:
    SMS_API_KEY: ***
{"status":"ok"}
```

```bash
gh secret set SMS_API_KEY --env production
gh secret list --env production
```

*Run without --body, gh secret set prompts for the value, so it never lands in your shell history. The list shows names and dates, never values.*

---

## 4. How Masking Works and Where It Fails

GitHub replaces any exact copy of a registered secret in the logs with `***`. GitLab does the same for masked variables. Masking is a safety net, not a wall, and it misses more than people expect.

- **Transformed values:** if a script prints the secret in base64, URL encoded or reversed form, the new string is not masked.
- **Structured secrets:** a whole JSON blob stored as one secret may not be redacted when parts of it are printed. Store each value as its own secret.
- **Values fetched at run time:** a password pulled from a vault is unknown to GitHub until you register it with `echo "::add-mask::$value"`.
- **Debug commands:** `env`, `set -x` and verbose flags like `curl -v` print far more than you meant to.
- **Artifacts and caches:** masking only touches logs. A secret written into a test report or an uploaded artifact is stored in plain text.

> **Note**
> 
> Treat every CI log as if it will be read by a stranger one day. Public repositories have public logs, and many private logs are readable by every member of the organisation.

---

## 5. Secrets in Docker Builds

This is exactly how Meher's keys escaped. A build argument used in a `RUN` instruction is recorded in the image metadata, so it ships with the image.

```dockerfile
ARG NPM_TOKEN
RUN echo "//npm.pkg.github.com/:_authToken=${NPM_TOKEN}" > .npmrc && npm ci
```

*Do not do this. The token is visible through docker history to anyone who can pull the image, and deleting .npmrc in a later layer does not remove it.*

BuildKit, the default builder in current Docker, has a proper answer: a secret mount. The value appears as a temporary file only while one `RUN` instruction executes, and nothing is saved in any layer.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json .npmrc ./
RUN --mount=type=secret,id=npm_token \
    NPM_TOKEN="$(cat /run/secrets/npm_token)" npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/dist ./dist
COPY --from=build /app/node_modules ./node_modules
USER node
CMD ["node", "dist/server.js"]
```

*The .npmrc in the repo only holds the placeholder //npm.pkg.github.com/:_authToken=${NPM_TOKEN}, which npm expands from the environment.*

```bash
NPM_TOKEN=$(cat ~/.config/npm-token) docker build --secret id=npm_token,env=NPM_TOKEN -t claims-api:dev .
```

*The local equivalent of the workflow's secrets input. The id must match the mount id in the Dockerfile.*

![Two rows comparing build secrets. First row, the bad path: a grey node for a build arg with the token passed in. The layer history keeps the value. docker history lets anyone read it. Second row, the good path: a yellow node for a secret mount with id npm_token. It becomes a temporary file only during RUN. The black final node is the final image with no token inside.](../images/ci-cd-secrets/1796025152390-410666876.png)

*Build arguments are for settings. Secret mounts are for secrets.*

---

## 6. Fetching Secrets at Run Time From a Vault

The database password is used by the running app and by the migration job, so Meher moved it to AWS Secrets Manager and stopped copying it into GitHub at all. The pipeline gets short lived AWS access through OIDC, reads the one secret it needs and masks it.

```yaml
name: migrate-claims-db
on:
  workflow_dispatch:
permissions:
  contents: read
  id-token: write
jobs:
  migrate:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/claims-deploy
          aws-region: ap-south-1
      - name: Fetch database password
        run: |
          db_pass=$(aws secretsmanager get-secret-value --secret-id prod/claims/db --query SecretString --output text)
          echo "::add-mask::$db_pass"
          echo "DB_PASSWORD=$db_pass" >> "$GITHUB_ENV"
      - name: Run migrations
        run: ./scripts/migrate.sh
```

*id-token: write lets the job request an OIDC token. The IAM role's policy allows secretsmanager:GetSecretValue on prod/claims/db only.*

![Run time secret flow in two rows. First row: the job starts in the production environment. An OIDC token, highlighted yellow, is sent to AWS STS. A short lived role is returned that reads one secret. Second row: Secrets Manager, highlighted yellow, returns the password. The black final node says the value is masked and used, and gone after the job.](../images/ci-cd-secrets/1796025153286-774038256.png)

*No long lived cloud key and no copy of the password in GitHub. Rotation happens in one place.*

When the password rotates in Secrets Manager, the next pipeline run simply reads the new value. No one has to update GitHub, and CloudTrail records every read.

---

## 7. Meher's Clean Up, Step by Step

1. **Rotate first:** revoke and replace every exposed secret, starting with the SMS key and npm token, before anything else.
2. **Remove the bad image:** delete the public repository and rebuild all images with secret mounts.
3. **Scan history:** run gitleaks over every repository to find secrets already committed.
4. **Add a gate:** run gitleaks on every pull request so new leaks fail the build.
5. **Move shared secrets:** database passwords go to Secrets Manager and are fetched through OIDC.
6. **Scope the rest:** production secrets become environment secrets with required reviewers.

```bash
gitleaks git --redact -v .
```

*Scans the full Git history of the current repository. --redact hides the secret values in the report.*

On one of the older repositories the report showed a finding like this; your rule names and paths will differ.

```plaintext
Finding:     SMS_API_KEY=REDACTED
Secret:      REDACTED
RuleID:      generic-api-key
Entropy:     4.31
File:        deploy/staging.env
Line:        7
Commit:      9c1e4b27a0f3d8e6b5c2a1f09d7e4c3b2a1f0e9d
Date:        2025-08-14T10:22:31Z

11:42AM WRN leaks found: 1
```

> 💡 **What changed**
> 
> Meher stopped asking only "is this secret stored safely?" and started asking "where does this secret travel?" Every place it travels, a log, a layer, an artifact, a laptop, is a place it can leak, so the new pipelines give each secret the shortest path and the shortest life.

---

## 8. Common Myths

**✅ Pros**

- Reality: masking only catches exact matches in logs; encoded copies and artifacts slip through.
- Reality: a private repository is still readable by many people and by any tool with access.
- Reality: deleting a file in a later commit or layer leaves the secret in history.
- Reality: if a secret leaked, rotate it; cleaning history alone is not enough.

**❌ Cons**

- Myth: the CI masks secrets, so printing them is harmless.
- Myth: secrets in a private repo are safe enough.
- Myth: removing the file in the next commit removes the secret.
- Myth: rewriting Git history fixes a leaked key.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing secrets with --build-arg | The value ships inside the image metadata | Use BuildKit --secret mounts |
| Writing ${{ secrets.X }} directly in run scripts | Raw value lands in the script text | Map it to env and read $X |
| One JSON secret holding every value | Masking can miss parts of it | Store each value as its own secret |
| Printing env to debug a job | Every variable, including secrets, can end up in the log | Print only the names you need |
| Copying the same DB password into many repos | Rotation means editing many places, so it never happens | Keep it in one secret manager and fetch it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you handle secrets in a pipeline? | CI secret store or vault, env mapping, environment scoping, masking, least privilege |
| How do you pass a secret into a Docker build? | BuildKit --secret with RUN --mount=type=secret, never ARG or ENV |
| Is log masking enough? | No: encoded values, structured secrets, artifacts and debug output escape it |
| A key leaked in Git. What now? | Revoke and rotate first, then clean history, then add scanning |
| How do you avoid storing cloud keys in CI? | OIDC federation to short lived roles, then read from a secret manager |

#### A weak answer and a strong one

> We store our passwords in GitHub secrets, so they are encrypted and hidden.

> Pipeline only tokens live in GitHub environment secrets behind required reviewers, mapped into env for the steps that need them. Shared secrets like database passwords stay in AWS Secrets Manager, and jobs read them through OIDC and add-mask. Docker builds use secret mounts, and gitleaks runs on every pull request. When we found a key in an old image, we rotated it first and cleaned up after.

The strong answer follows the secret from storage to use, covers builds and logs, and puts rotation before clean up.

---

## 11. Try This Today

All free, about 30 minutes, on a public test repository and your laptop.

- **See the leak:** build a tiny image with `ARG DEMO_TOKEN` and `RUN echo $DEMO_TOKEN > /dev/null`, pass `--build-arg DEMO_TOKEN=fake123`, then run `docker history --no-trunc` and find fake123.
- **Fix it:** rewrite it with `RUN --mount=type=secret,id=demo` and `--secret id=demo,env=DEMO_TOKEN`, and confirm the history is clean.
- **Test masking:** add a repository secret, echo it in a workflow, then echo it piped through `base64` and compare the two log lines.
- **Scan:** install gitleaks and run `gitleaks git -v` on one of your own repositories.

---

## 12. Key Takeaways

- A secret is any value that grants access; settings like URLs are not secrets, keys and passwords are.
- Use environment secrets and required reviewers so only approved production jobs get production secrets.
- Map secrets into env and read them from the shell; masking is a safety net, not a guarantee.
- Never use build arguments for secrets; BuildKit secret mounts leave no trace in the image.
- Keep shared secrets in one manager, fetch them with OIDC, and rotate first whenever something leaks.
- Next up is **Configuration Files**, which covers how to organise non secret settings per environment in files that live next to your code.
