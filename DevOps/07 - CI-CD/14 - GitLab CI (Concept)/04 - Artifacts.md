# Artifacts

*CI/CD › GitLab CI (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifacts

Aarav ran the CI setup for a logistics startup in Pune whose apps were used by about 4,000 delivery riders every day. The main service, a Go API called `dispatch-api`, had a GitLab pipeline with three stages. The build job compiled the binary. Then the test job compiled it again to run checks on it. Then the deploy job compiled it a third time and copied the result to the servers. Each compile took about 6 minutes, so a 22 minute pipeline spent 18 minutes building the same thing three times.

One Thursday evening that habit caused a real outage. Between the test build and the deploy build, a teammate merged a change to a shared module, and the deploy job picked it up. The binary that reached production had never been tested. Riders could not accept orders for 25 minutes. The week before, someone had tried to fix the slowness by uploading the whole project folder, `vendor` directory included, from every job with no expiry, and project storage had quietly grown to 46 GB. Aarav decided to learn how GitLab CI artifacts really work.

![Map of this topic. A black header node labelled Artifacts points to six parts. What artifacts are, hand over, not reuse. Declaring them, paths, when and expire_in. How they move, upload, store, download. Choosing downloads, needs and dependencies. Reports, junit, coverage and dotenv. And interview questions, what they really ask.](../images/ci-cd-artifacts/1796025190373-902494656.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Artifact Is

> 💡 **In one line**
> 
> A GitLab CI artifact is a set of files a job declares under the artifacts keyword, which the runner uploads to GitLab when the job ends, so later jobs in the same pipeline can download it and people can download it from the UI.

The key word is **hand over**. Cache, which you met in the previous topic, is a best effort speed trick shared across pipelines. An artifact is a guaranteed hand over inside one pipeline: if the build job succeeded and declared `dist/`, every later job that asks for it gets exactly those bytes. That is what Aarav needed. Build once, then test and deploy the same file.

|  | Artifacts | Cache | Container registry |
|---|---|---|---|
| Main purpose | Pass job output to later jobs and people | Speed up repeated downloads | Store and version images for running |
| Guaranteed to exist? | Yes, within the pipeline until it expires | No, best effort | Yes, until you delete the tag |
| Scope | One pipeline | Shared across pipelines by key | The whole project or group |
| Typical contents | Binaries, dist/, test reports, plan files | node_modules downloads, .m2, .cache/pip | Docker and OCI images |
| Stored by | GitLab | The runner, on disk or a bucket | GitLab Container Registry |
| Download from the UI? | Yes | No | Pull with docker |

If your build output is a Docker image, push it to the registry instead of zipping it as an artifact. Artifacts suit files: binaries, static sites, reports, Terraform plans and similar outputs.

---

## 2. How Artifacts Move Through a Pipeline

![Flow from top to bottom. The build job finishes and dist/dispatch-api exists. The runner zips the paths, only what the artifacts keyword lists, highlighted in yellow. The archive is uploaded to GitLab and the job log shows 201 Created. GitLab stores it until expire_in. A later job starts and its runner downloads and unzips it, also yellow. Finally the same binary is deployed, the one that was tested, shown as the black outcome node.](../images/ci-cd-artifacts/1796025191652-658246681.png)

*Upload happens after the script, download happens before the next job's script.*

Three details explain most artifact behaviour. First, the runner uploads *after* your `script` and `after_script` finish, so files created in either are included. Second, paths are relative to `$CI_PROJECT_DIR` and must stay inside it; a path such as `/tmp/out` is not collected. Third, the later job may run on a completely different runner machine. Nothing is shared through the disk. The download from GitLab is the only bridge.

---

## 3. Declaring Artifacts

Here is the build job from Aarav's fixed pipeline. It compiles once and keeps the binary plus a checksum.

```yaml
build-binary:
  stage: build
  image: golang:1.25
  script:
    - mkdir -p dist
    - CGO_ENABLED=0 go build -trimpath -o dist/$APP ./cmd/server
    - sha256sum dist/$APP > dist/$APP.sha256
  artifacts:
    name: "$APP-$CI_COMMIT_SHORT_SHA"
    paths:
      - dist/
    exclude:
      - dist/**/*.tmp
    when: on_success
    expire_in: 1 week
```

*The artifacts block decides what is uploaded, when, under what name and for how long.*

- **paths:** files and folders to collect. Globs work, so `dist/` or `build/**/*.jar` are both fine.
- **exclude:** removes matches from `paths`, useful for source maps or temp files you do not want to ship.
- **name:** the name of the downloaded zip. Using `$CI_COMMIT_SHORT_SHA` makes each download easy to trace back to a commit.
- **when:** `on_success` is the default. `on_failure` uploads only when the job fails, for example a crash dump. `always` uploads in both cases.
- **expire_in:** how long GitLab keeps the files, for example `1 week` or `3 days`. On GitLab.com the default is 30 days.
- **untracked:** set to `true` to also include every file Git does not track. Handy, but easy to overuse.
- **expose_as:** adds a link to the artifact on the merge request page, for example a built HTML report.

When the build job runs, the end of its log on a GitLab.com shared runner looks like this. IDs and tokens will differ.

```plaintext
Uploading artifacts for successful job
Uploading artifacts...
dist/: found 3 matching artifact files and directories
Uploading artifacts as "archive" to coordinator... 201 Created  id=8812345671 responseStatus=201 Created token=glcbt-64
Cleaning up project directory and file based variables
Job succeeded
```

Three matches here means the `dist` folder itself, the binary and the checksum file. If you ever see `found 0 matching artifact files` followed by a warning, the path is wrong or the file was written somewhere else.

---

## 4. Choosing Which Artifacts a Job Downloads

By default, a job downloads the artifacts of **every job in all earlier stages**. In a big pipeline that means a deploy job might pull hundreds of megabytes of test reports it never reads. Two keywords change this.

![Decision flow. A black header asks which artifacts a job gets. First check, is needs set? If yes, the job gets artifacts only from the listed jobs, and artifacts: false skips one, highlighted in yellow. If no, is dependencies set? If yes, only those jobs, and an empty list means none. If no, the job gets artifacts from every job in earlier stages, the default behaviour, also yellow.](../images/ci-cd-artifacts/1796025192975-606043557.png)

*needs wins first, then dependencies, then the default of everything from earlier stages.*

- **needs:** starts the job as soon as the listed jobs finish, without waiting for the whole previous stage, and downloads artifacts only from those jobs. Each entry can say `artifacts: false` to keep the ordering but skip the download. `needs: []` means start immediately and download nothing.
- **dependencies:** keeps normal stage ordering but limits downloads to the named jobs. `dependencies: []` downloads nothing at all.

When the smoke test job downloads the build output, its log shows the download before the script runs:

```plaintext
Downloading artifacts for build-binary (8812345671)...
Downloading artifacts from coordinator... ok        id=8812345671 responseStatus=200 OK token=glcbt-64
$ sha256sum -c dist/$APP.sha256
dist/dispatch-api: OK
$ ./dist/$APP --version
dispatch-api v2.14.0 (commit 4f9c2ab)
```

> **Note**
> 
> Artifacts only flow forward inside one pipeline. A job cannot read artifacts from a job in the same or a later stage unless it lists that job in needs. Pulling artifacts from another project's pipeline uses needs:project, which is a GitLab Premium feature, or the API shown in section 6.

---

## 5. Reports: Artifacts GitLab Understands

Some artifacts are not just files to download. Under `artifacts:reports`, GitLab parses them and shows the results in the merge request and pipeline pages.

```yaml
test-web:
  stage: test
  image: node:22-alpine
  script:
    - npm ci
    - npx jest --ci --reporters=default --reporters=jest-junit --coverage --coverageReporters=cobertura
  artifacts:
    when: always
    expire_in: 2 weeks
    reports:
      junit: junit.xml
      coverage_report:
        coverage_format: cobertura
        path: coverage/cobertura-coverage.xml
```

*JUnit results and Cobertura coverage, uploaded even when tests fail.*

`when: always` matters here. Without it, a failing test job uploads nothing, and you lose the one report that explains the failure. With it, the merge request shows which tests failed and the diff view marks covered and uncovered lines.

#### Passing variables with dotenv

A `dotenv` report turns a file of `KEY=value` lines into CI variables for later jobs. This is the clean way to hand a computed value, such as an image tag, from build to deploy.

```yaml
stages:
  - build
  - deploy

build-image:
  stage: build
  script:
    - echo "IMAGE_TAG=$CI_COMMIT_SHORT_SHA" >> build.env
    - echo "BUILT_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> build.env
  artifacts:
    reports:
      dotenv: build.env

deploy-staging:
  stage: deploy
  script:
    - echo "Deploying image tag $IMAGE_TAG built at $BUILT_AT"
```

*IMAGE_TAG and BUILT_AT become normal variables in deploy-staging.*

```plaintext
$ echo "Deploying image tag $IMAGE_TAG built at $BUILT_AT"
Deploying image tag 4f9c2ab built at 2026-11-27T13:42:10Z
```

| Report type | File it expects | Where it shows up |
|---|---|---|
| junit | JUnit XML test results | Tests tab of the pipeline and the merge request |
| coverage_report | Cobertura or JaCoCo XML | Line coverage in the merge request diff |
| dotenv | KEY=value lines | Variables in later jobs |
| terraform | Terraform plan as JSON | Plan summary in the merge request |
| sast, dependency_scanning | GitLab security report JSON | Security widget, depending on tier |

---

## 6. Seeing, Downloading and Cleaning Up Artifacts

In the UI, every job page has a **Job artifacts** panel on the right with Download, Browse and Keep buttons. **Build > Artifacts** in the left sidebar lists every artifact in the project with its size, and lets you delete old ones in bulk. That page is where Aarav found the 46 GB.

Scripts and release tools can fetch the latest artifact for a branch through the REST API. The token needs at least the `read_api` scope.

```bash
curl --location --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  --output dispatch-api.zip \
  "https://gitlab.com/api/v4/projects/48213907/jobs/artifacts/main/download?job=build-binary"

curl --location --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "https://gitlab.com/api/v4/projects/48213907/jobs/artifacts/main/raw/dist/dispatch-api.sha256?job=build-binary"
```

*The first call downloads the whole zip from the latest successful build-binary job on main. The second reads one file directly.*

Storage needs active care. A few facts to keep in mind:

- **expire_in on everything:** set it on every job that uploads artifacts. Reports can live two weeks; throwaway build folders a few days.
- **Latest artifacts are kept:** the project setting *Keep artifacts from most recent successful jobs* is on by default, so the newest successful artifacts on each branch survive past expire_in. That is usually what you want.
- **Size limits:** GitLab.com caps a single artifact upload at 1 GB. Self managed instances set their own limit, which defaults to 100 MB, and admins can raise it.
- **Usage Quotas:** **Settings > Usage Quotas** shows how much space job artifacts use compared with repository and registry storage.

---

## 7. Aarav's Pipeline, Done Properly

Here is the pipeline Aarav merged the following week. It builds once, tests in parallel, and deploys the exact file that passed.

```yaml
stages:
  - build
  - test
  - deploy

variables:
  APP: dispatch-api

build-binary:
  stage: build
  image: golang:1.25
  script:
    - mkdir -p dist
    - CGO_ENABLED=0 go build -trimpath -o dist/$APP ./cmd/server
    - sha256sum dist/$APP > dist/$APP.sha256
  artifacts:
    name: "$APP-$CI_COMMIT_SHORT_SHA"
    paths:
      - dist/
    expire_in: 1 week

unit-tests:
  stage: test
  image: golang:1.25
  needs: []
  script:
    - go install gotest.tools/gotestsum@v1.12.0
    - gotestsum --junitfile report.xml -- ./...
  artifacts:
    when: always
    expire_in: 2 weeks
    reports:
      junit: report.xml

smoke-test:
  stage: test
  image: alpine:3.20
  needs:
    - job: build-binary
      artifacts: true
  script:
    - sha256sum -c dist/$APP.sha256
    - ./dist/$APP --version

deploy-staging:
  stage: deploy
  image: alpine:3.20
  needs:
    - job: build-binary
      artifacts: true
    - job: unit-tests
      artifacts: false
    - job: smoke-test
      artifacts: false
  environment:
    name: staging
  script:
    - ./scripts/deploy.sh dist/$APP staging
```

*One build, two kinds of test, one deploy of the same binary.*

1. **Build once:** `build-binary` compiles and uploads `dist/` with a checksum, kept for one week.
2. **Start unit tests early:** `needs: []` lets `unit-tests` run in parallel with the build because it works from source.
3. **Smoke test the real file:** `smoke-test` downloads only the build artifact, checks the SHA256 and runs `--version`.
4. **Deploy without extra downloads:** `deploy-staging` waits for all three jobs but downloads only from `build-binary`.
5. **Clean the old mess:** bulk delete the 46 GB of never expiring artifacts from Build > Artifacts.

> 💡 **What changed**
> 
> Aarav did not buy faster runners. The pipeline dropped from 22 minutes to 11 because the 6 minute compile ran once instead of three times, and project storage fell from 46 GB to under 3 GB. Most importantly, the binary on the servers is now byte for byte the one that passed the smoke test, so the Thursday outage cannot repeat in that form.

---

## 8. Common Myths

**✅ Pros**

- Reality: artifacts are guaranteed inside a pipeline; cache is the best effort one.
- Reality: expired artifacts are deleted, except the latest successful ones if that setting is on.
- Reality: needs and dependencies decide what a job downloads; the default is everything from earlier stages.
- Reality: images belong in a container registry, not in an artifact zip.

**❌ Cons**

- Myth: cache and artifacts are two names for the same feature.
- Myth: artifacts are kept forever, so storage is never a problem.
- Myth: a job only receives artifacts from the job right before it.
- Myth: a saved Docker image tarball is a good artifact for deploys.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding in every stage | Slow pipelines and an untested binary reaches production | Build once, pass it as an artifact |
| Using cache to pass build output | Later job sometimes finds old or missing files | Use artifacts for anything a later job needs |
| No expire_in, huge paths | Storage grows by gigabytes every week | Upload only what is needed and set expire_in |
| Test reports without when: always | Failing jobs upload nothing to debug with | Set when: always on report jobs |
| Writing output outside the project folder | found 0 matching files, artifact is empty | Write under $CI_PROJECT_DIR |
| Putting secrets in artifacts | Anyone with download access can read them | Keep secrets in masked variables or a vault |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Cache vs artifacts? | Cache is best effort reuse across pipelines; artifacts are guaranteed hand over within one pipeline |
| How does a deploy job get the build output? | artifacts:paths on build, needs or default stage download on deploy |
| How do you stop a job downloading everything? | needs with artifacts: false, or dependencies: [] |
| Why use when: always? | So test reports upload even when tests fail |
| How do you control artifact storage? | expire_in, small paths, exclude, bulk delete, keep latest setting |
| How do you pass a value like an image tag? | A dotenv report that becomes variables in later jobs |

#### A weak answer and a strong one

> Artifacts are files that GitLab saves from a job, kind of like cache.

> Artifacts are files a job declares under artifacts:paths. The runner uploads them to GitLab after the script, and later jobs in the same pipeline download them, by default from all earlier stages or only from jobs listed in needs. Unlike cache they are guaranteed, so I use them to build a binary once and deploy that exact file. I always set expire_in and use when: always for JUnit reports. In my last team that cut a 22 minute pipeline to 11 and storage from 46 GB to 3.

The strong answer explains the mechanism, contrasts it with cache, mentions the controls that matter in real projects and ends with a measured result.

---

## 11. Try This Today

Use a free GitLab.com account and its shared runners. This takes about 20 minutes.

- **Create:** a new blank project and add a `.gitlab-ci.yml` with a build job that runs `mkdir -p dist && date > dist/built.txt` and declares `dist/` as an artifact with `expire_in: 1 day`.
- **Add:** a test job in a later stage that runs `cat dist/built.txt`. Check its log for the Downloading artifacts line.
- **Change:** the test job to `dependencies: []` and watch it fail because the file is gone. Then switch to `needs: [build]` and see it pass again.
- **Explore:** the Job artifacts panel and Build > Artifacts. Download the zip, then try the API call from section 6 with a personal access token that has `read_api`.

---

## 12. Key Takeaways

- Artifacts are a guaranteed hand over of files between jobs in one pipeline; cache is only a speed trick.
- Declare them with artifacts:paths and always set expire_in so storage stays under control.
- By default a job downloads artifacts from all earlier stages; needs and dependencies narrow that down.
- Reports such as junit, coverage_report and dotenv are artifacts GitLab reads and shows in merge requests.
- Build once and deploy the same artifact you tested.
- Next up is **Deployment**, which shows how GitLab environments, manual gates and review apps take that tested artifact to staging and production.
