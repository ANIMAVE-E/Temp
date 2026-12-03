# Environment Variables

*CI/CD › Environment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-environment-variables

Harsh was the only DevOps engineer at an edtech startup in Noida that ran live evening classes for about 12,000 students. The React frontend was built in GitHub Actions, tested on staging and then copied to production. One Tuesday at 6:55 PM, five minutes before the biggest class of the week, the new build went live and every student saw the same message: *Network error, please try again*.

The production site was calling `https://api-staging.learnportal.in`. The staging API ran on one small 2 vCPU server, and it fell over in under a minute. The cause was a single line: the build job read `VITE_API_URL` from the staging settings, and Vite baked that value into the JavaScript bundle. The same bundle was then promoted to production. It took 35 minutes to rebuild and redeploy, and the class started 40 minutes late. Harsh spent the next week learning how environment variables really flow through a pipeline.

![Map of this topic. A black header node called Environment Variables points to six parts. What they do, same build with different settings. Where they live, levels and scopes. Default variables, CI, SHA, branch and runner. Passing values with GITHUB_ENV and outputs. Build vs run time, Harsh's staging URL bug. Interview questions, what they really ask.](../images/ci-cd-environment-variables/1796024835871-529266698.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Do in a Pipeline

> 💡 **In one line**
> 
> An environment variable is a named value, like API_URL=https://api.learnportal.in, that the operating system hands to a process when it starts, so the same code or artifact can behave differently in dev, staging and production without being changed.

This module is about **environment management**: keeping dev, staging and production separate while shipping the same thing to all of them. Environment variables are the simplest tool for that, and every language can read them: `process.env.API_URL` in Node, `os.environ["API_URL"]` in Python, `System.getenv("API_URL")` in Java.

In a pipeline they show up in two places. **Pipeline variables** configure the CI jobs themselves, such as which Node version to use or which cluster to deploy to. **Application variables** are handed to the running app, such as its API URL, log level or feature switches. Mixing these two up is exactly what hurt Harsh.

---

## 2. Where Variables Live: Levels and Scopes

GitHub Actions lets you set variables at several levels. The closer a value is to the step, the higher its priority.

| Where it is set | How you use it | Typical use |
|---|---|---|
| Workflow env: | env: block at the top of the file | Values every job shares, like APP_NAME |
| Job env: | env: under one job | Values for one job, like the target cluster |
| Step env: | env: under one step | A value only one command needs |
| Configuration variables | ${{ vars.NAME }}, set in repo, org or environment settings | Non secret settings that change per environment |
| Secrets | ${{ secrets.NAME }}, encrypted and masked in logs | Passwords and tokens, covered in the next topic |
| Default variables | GITHUB_SHA, RUNNER_OS and others, always present | Commit, branch and run details |

For `env:` blocks, a step value overrides a job value, which overrides a workflow value. For configuration variables, an **environment** variable wins over a repository one, which wins over an organisation one. That second rule is what makes per environment settings work: create `API_URL` under the *staging* environment and again under *production*, and any job that declares `environment: production` gets the production value.

```bash
gh variable set API_URL --env staging --body https://api-staging.learnportal.in
gh variable set API_URL --env production --body https://api.learnportal.in
gh variable list --env production
```

*The GitHub CLI sets environment scoped configuration variables. Values in vars are not masked, so never put secrets there.*

```plaintext
NAME     VALUE                        UPDATED
API_URL  https://api.learnportal.in   less than a minute ago
```

---

## 3. Setting Variables in a Workflow

Here is the workflow Harsh ended up with. It builds once, then deploys the same build to staging and production, each with its own settings.

```yaml
name: build-and-deploy
on:
  push:
    branches: [main]
env:
  NODE_VERSION: "22"
  APP_NAME: learn-portal
jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      image_tag: ${{ steps.meta.outputs.image_tag }}
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: ${{ env.NODE_VERSION }}
      - name: Work out the image tag
        id: meta
        run: |
          tag="${GITHUB_SHA::7}"
          echo "image_tag=$tag" >> "$GITHUB_OUTPUT"
          echo "BUILD_TAG=$tag" >> "$GITHUB_ENV"
      - name: Build once
        run: |
          npm ci
          npm run build
          echo "Built $APP_NAME:$BUILD_TAG on $RUNNER_OS"
  deploy-staging:
    needs: build
    runs-on: ubuntu-latest
    environment: staging
    env:
      API_URL: ${{ vars.API_URL }}
      IMAGE_TAG: ${{ needs.build.outputs.image_tag }}
    steps:
      - run: echo "Deploying $APP_NAME:$IMAGE_TAG with API_URL=$API_URL"
  deploy-production:
    needs: [build, deploy-staging]
    runs-on: ubuntu-latest
    environment: production
    env:
      API_URL: ${{ vars.API_URL }}
      IMAGE_TAG: ${{ needs.build.outputs.image_tag }}
    steps:
      - run: echo "Deploying $APP_NAME:$IMAGE_TAG with API_URL=$API_URL"
```

*The build job never sees API_URL. Each deploy job reads vars.API_URL from its own environment.*

In the logs of the two deploy jobs you would see lines like these; the tag is the first 7 characters of your commit SHA.

```plaintext
Deploying learn-portal:4f9c2ab with API_URL=https://api-staging.learnportal.in
Deploying learn-portal:4f9c2ab with API_URL=https://api.learnportal.in
```

Notice the two syntaxes. `$API_URL` is read by the shell at run time on the runner. `${{ vars.API_URL }}` is an expression that GitHub fills in before the step runs. Use expressions to wire values into `env:`, and plain shell variables inside `run:` scripts.

---

## 4. Default Variables Every Job Gets

Every CI platform injects variables describing the run. You will use these constantly for tags, logs and conditions.

| Meaning | GitHub Actions | GitLab CI/CD |
|---|---|---|
| Running in CI | CI=true | CI=true |
| Full commit SHA | GITHUB_SHA | CI_COMMIT_SHA |
| Branch or tag name | GITHUB_REF_NAME | CI_COMMIT_REF_NAME |
| Run or pipeline number | GITHUB_RUN_NUMBER | CI_PIPELINE_IID |
| Checked out code folder | GITHUB_WORKSPACE | CI_PROJECT_DIR |
| Runner name | RUNNER_NAME | CI_RUNNER_DESCRIPTION |

Many tools change behaviour when `CI=true` is set. Jest, for example, refuses to write new snapshots in CI, so a missing snapshot fails the run instead of being created silently.

---

## 5. Passing Values Between Steps and Jobs

Each step runs in a new shell, so a plain `export` disappears when the step ends. GitHub gives you two files to write to instead.

- **$GITHUB_ENV:** a line like `BUILD_TAG=4f9c2ab` written here becomes an environment variable for every *later* step in the same job, not the current one.
- **$GITHUB_OUTPUT:** a line like `image_tag=4f9c2ab` becomes a step output, read as `steps.meta.outputs.image_tag`. Declare it under the job's `outputs:` and other jobs can read it through `needs.build.outputs.image_tag`.

![Two rows showing how values move. First row: a yellow step works out the tag, 4f9c2ab. It writes BUILD_TAG=4f9c2ab to the GITHUB_ENV file. Later steps in the same job read it. Second row, linked from the same step: the GITHUB_OUTPUT file holds image_tag=4f9c2ab. The job outputs block declares it on the build job. The black final node is the deploy jobs, which read it through needs.build.outputs.](../images/ci-cd-environment-variables/1796024837007-281890842.png)

*GITHUB_ENV shares a value inside one job. GITHUB_OUTPUT plus job outputs share it across jobs.*

> **Note**
> 
> Jobs run on separate runner machines. Environment variables never travel between jobs on their own; only declared outputs and artifacts do.

---

## 6. Build Time vs Run Time: The Bug That Hit Harsh

Server apps in Node, Python or Java read environment variables when they start, so one image can serve every environment. Frontend builds are different. Vite replaces `import.meta.env.VITE_API_URL` with its literal value during `npm run build`, and Create React App and Next.js public variables work the same way. Whatever value was present at build time is frozen into the bundle forever.

Harsh had two options: build separately for each environment, or keep the build free of environment values and inject them when the container starts. The team chose the second, because it keeps **build once, deploy many**: the exact bundle tested on staging is the one production runs.

![Build once, deploy many. A yellow node at the top: build once in CI, with no environment values baked in. It feeds two white nodes side by side: staging deploy, with vars from the staging environment, and production deploy, with vars from the production environment. Both lead to the black final node: the container starts, reads API_URL and writes config.js.](../images/ci-cd-environment-variables/1796024842618-178022132.png)

*One artifact, many environments. The settings arrive at run time, never at build time.*

```bash
#!/bin/sh
set -eu
: "${API_URL:?API_URL must be set}"
cat > /usr/share/nginx/html/config.js <<CONFIG
window.APP_CONFIG = { apiUrl: "${API_URL}", env: "${APP_ENV:-production}" };
CONFIG
exec nginx -g 'daemon off;'
```

*The container entrypoint. `${API_URL:?}` stops the container with an error if the variable is missing, instead of silently serving a broken site. The app reads window.APP_CONFIG at load time.*

On Kubernetes, the values come from a ConfigMap per environment, and the Deployment loads all its keys as environment variables.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: learn-portal-config
  namespace: prod
data:
  API_URL: https://api.learnportal.in
  APP_ENV: production
  LOG_LEVEL: info
```

*In the Deployment's container spec, `envFrom` with a `configMapRef` to learn-portal-config turns every key here into an environment variable.*

---

## 7. Harsh's Pipeline, Fixed

1. **Split the variables:** pipeline settings stay in workflow `env:`; app settings move to per environment configuration variables and ConfigMaps.
2. **Remove build time values:** the frontend reads `window.APP_CONFIG` instead of `import.meta.env.VITE_API_URL`.
3. **Build once:** the build job produces one image tagged with the short commit SHA.
4. **Deploy with environments:** staging and production jobs declare `environment:` and read their own `vars.API_URL`.
5. **Fail loudly:** the entrypoint exits if `API_URL` is missing.
6. **Check after deploy:** a smoke test fetches `/config.js` and checks it does not contain the word staging.

> 💡 **What changed**
> 
> Harsh did not add any new tool. The fix was deciding which values belong to the pipeline and which belong to the running app, and making sure app values arrive when the app starts, not when it is built.

The next Tuesday's release went out at 6:30 PM. The same image ran on staging at 6:10 and on production twenty minutes later, and 12,000 students joined class on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: frontend bundles freeze build time values; only server apps read them fresh at start.
- Reality: configuration variables in vars are visible in logs; secrets need the secrets store.
- Reality: one artifact with run time config is safer than separate builds per environment.
- Reality: each step is a new shell, so exported values must go through GITHUB_ENV.

**❌ Cons**

- Myth: an environment variable is always read when the app runs.
- Myth: anything in a CI variable is hidden from the logs.
- Myth: every environment should get its own fresh build.
- Myth: export in one step makes the value available in the next one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Baking API URLs into frontend builds | Staging values leak into production | Inject config at container start |
| Putting passwords in env: or vars | Values appear in logs and in the repo | Use secrets, covered next |
| Using export to share values between steps | The value is empty in the next step | Write to $GITHUB_ENV |
| Expecting env values to cross jobs | Deploy job gets an empty tag | Use job outputs or artifacts |
| No check for missing variables | App starts with blank config and fails later | Fail fast with ${VAR:?} or startup validation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use environment variables for config? | Same artifact across environments, no rebuilds, twelve factor config |
| How do you pass a value between steps and jobs? | GITHUB_ENV inside a job, GITHUB_OUTPUT plus job outputs and needs across jobs |
| What is the precedence order? | Step over job over workflow; environment over repo over org for vars |
| Variables vs secrets? | Secrets are encrypted and masked; vars are plain and visible |
| Why can a frontend show the wrong API URL? | Build time substitution in Vite or Next.js, fixed with run time config |

#### A weak answer and a strong one

> We put all the settings in environment variables in the pipeline so we can change them easily.

> We build one image per commit and keep environment values out of it. Each deploy job uses a GitHub environment, so vars.API_URL resolves to that environment's value, and the container writes its config at start up. We once shipped a staging URL to production because Vite baked it in at build time, so now the entrypoint fails fast if a variable is missing.

The strong answer explains build once, deploy many, names the exact mechanism and shows a real lesson learned.

---

## 11. Try This Today

Use a free public GitHub repository and about 20 minutes.

- **Create two environments:** in Settings, Environments, add *staging* and *production*, each with a variable `API_URL` holding a different value.
- **Add the workflow:** copy the workflow from section 3 and replace the npm commands with `echo building` if you have no app.
- **Run it:** push to main and compare the deploy job logs; the same tag should show two different URLs.
- **Break it on purpose:** move `echo "BUILD_TAG=$tag" >> "$GITHUB_ENV"` into a plain `export` and watch the next step print an empty tag.

---

## 12. Key Takeaways

- Environment variables let one artifact behave correctly in dev, staging and production.
- Step beats job beats workflow for env:, and environment beats repo beats org for vars.
- GITHUB_ENV shares values within a job; GITHUB_OUTPUT and job outputs share them across jobs.
- Frontend builds freeze values at build time, so inject app config at run time instead.
- vars and env: are not secret; anything sensitive goes in the secrets store.
- Next up is **Secrets**, which covers how to store, inject, mask and rotate passwords and tokens safely in a pipeline.
