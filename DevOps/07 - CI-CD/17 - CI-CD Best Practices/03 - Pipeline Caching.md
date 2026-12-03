# Pipeline Caching

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-caching

Ira was the only DevOps engineer at a logistics startup in Gurugram whose dispatch API assigns about 30,000 parcels a day to delivery riders. The API was a Java 21 service built with Gradle, and every pull request build took 14 minutes. Six of those minutes went on downloading the same 700 MB of dependencies from Maven Central, again and again, about 120 times a day.

A teammate added caching in an afternoon and builds dropped to 7 minutes. Everyone was happy for three weeks. Then one Tuesday the riders' app started showing blank pickup slots. The backend had added a new `pickupWindow` field to the API spec, but the service had shipped with an old generated API client that did not know the field existed. The cache key for the generated code was just the branch name, so CI had happily reused the old client for every build. Two hours of confused riders and about 1,100 delayed parcels later, Ira was asked to "fix caching properly".

This lesson is what proper caching looks like: fast when inputs have not changed, and impossible to fool when they have.

![Map of this topic. A black header node says Pipeline Caching and points to six parts. Cache vs artifact, speed or output. What to cache, downloads and layers. Good keys, hashFiles and restore-keys. Scope and safety, branches and poisoning. GitLab CI caching, key files and pull policy. Ira's stale client, a cache that lied.](../images/ci-cd-pipeline-caching/1796025627969-153762190.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pipeline Caching Is

> 💡 **In one line**
> 
> Pipeline caching saves files that are slow to produce but fully determined by known inputs, such as downloaded dependencies, and restores them in later runs so the pipeline skips repeated work without ever changing the result.

The key words are *fully determined by known inputs*. If you know exactly what produced a folder, you can safely reuse it whenever those inputs are the same. If you cannot list the inputs, you should not cache it.

Beginners often mix up caches and artifacts. They are stored in similar places but have opposite jobs.

|  | Cache | Artifact |
|---|---|---|
| Purpose | Make a later run faster | Pass a build output to later jobs or people |
| If it disappears | Run is slower but still correct | Deploy or later job fails |
| Typical contents | ~/.gradle/caches, ~/.npm, pip cache, Docker layers | JAR file, test report, container image |
| Lifetime on GitHub | Evicted after 7 days unused or when over the size limit | Kept for the retention period you set |
| GitHub Actions tool | actions/cache | actions/upload-artifact |

A good test: delete every cache and run the pipeline. It must still pass, only slower. If it fails, something that belongs in an artifact or in the build itself is hiding in your cache.

---

## 2. What Is Worth Caching

| Candidate | Example paths | Safe key input |
|---|---|---|
| Package downloads | ~/.gradle/caches, ~/.m2/repository, ~/.npm, ~/.cache/pip | Lock or build files |
| Tool downloads | ~/.gradle/wrapper, Terraform provider plugin cache | Tool version files |
| Compiler build caches | Go build cache, ccache, Gradle build cache | OS plus tool version; the tool checks contents itself |
| Docker layers | BuildKit cache with type=gha or a registry cache | Handled per layer by BuildKit |
| Generated code | OpenAPI clients, protobuf stubs | Hash of the spec plus generator version |

Some things should never go in a cache: secrets or tokens, anything a job deploys or publishes, and the release artifact itself. Caching `node_modules` directly is also risky, because `npm ci` deletes it anyway; cache the download cache `~/.npm` instead.

---

## 3. How a Cache Key Works

In GitHub Actions, `actions/cache` takes a `path`, a `key` and optional `restore-keys`. At the start of the job it restores, and in a post step after the job succeeds it saves.

```yaml
      - name: Restore Gradle cache
        uses: actions/cache@v4
        with:
          path: |
            ~/.gradle/caches
            ~/.gradle/wrapper
          key: gradle-${{ runner.os }}-${{ hashFiles('**/*.gradle.kts', 'gradle/libs.versions.toml', 'gradle/wrapper/gradle-wrapper.properties') }}
          restore-keys: |
            gradle-${{ runner.os }}-
```

*`hashFiles` produces one SHA-256 hash over all matching files, so any change to build files, the version catalog or the wrapper version gives a new key.*

- **Exact hit:** an entry with exactly this key exists. It is restored and the step output `cache-hit` is `true`. Nothing is saved at the end, because the entry already exists.
- **Partial hit:** no exact match, but an entry starting with a restore key exists. The newest one is restored, `cache-hit` is `false`, and a new entry is saved under the full key.
- **Miss:** nothing matches. The job starts empty and saves a fresh entry if it succeeds.

![Cache lookup flow from top to bottom. A black node says the job asks for a cache with a key plus restore-keys. A yellow node asks whether the exact key is found. If yes, an exact hit, and cache-hit is true. If no, it tries the prefixes and picks the newest matching entry. That leads to either a partial hit, restored with cache-hit false, or a grey miss that starts from empty. Both lead to a black node: the job succeeds and saves under the new key.](../images/ci-cd-pipeline-caching/1796025628749-76538839.png)

*Entries are never updated in place. A changed input always means a new key and a new entry.*

A partial hit is the reason caches stay useful after a dependency bump. Gradle gets the old 700 MB, downloads only the two changed libraries, and the next run gets an exact hit. On a GitHub hosted Ubuntu runner, the job log looks like this; your hash will differ.

```plaintext
Run actions/cache@v4
Cache restored from key: gradle-Linux-0b7c41e9f2d85a3c6e1f04b9a8d27c5e13f6a9b0c4d8e2f7a1b5c9d3e6f0a2b4
...
Post job cleanup.
Cache hit occurred on the primary key gradle-Linux-0b7c41e9f2d85a3c6e1f04b9a8d27c5e13f6a9b0c4d8e2f7a1b5c9d3e6f0a2b4, not saving cache.
```

---

## 4. Keys That Invalidate Correctly

Ira's outage came from a key that missed an input. The old step looked like this in spirit: key `codegen-${{ github.ref_name }}`, and code generation skipped on a hit. The branch name never changes when the API spec changes, so the cache could never notice.

The rule Ira wrote on the team wiki: **a key must change whenever anything that could change the cached output changes**. For generated code that means the spec file and the generator version.

```yaml
      - name: Restore generated API client
        id: codegen
        uses: actions/cache@v4
        with:
          path: build/generated/openapi
          key: openapi-${{ hashFiles('api/openapi.yaml') }}-gen7.10.0
      - name: Generate API client
        if: steps.codegen.outputs.cache-hit != 'true'
        run: ./gradlew openApiGenerate --no-daemon
```

*No restore-keys here on purpose. Generated code must match the spec exactly, so a partial match is worse than no match.*

Notice the two different strategies. Dependency caches use `restore-keys`, because a slightly old download cache is still correct: Gradle verifies versions and fetches what is missing. Output caches that are used as is, like generated code, should only accept exact hits.

> 💡 **Ask one question about every key**
> 
> If this key matched, could the restored files be different from what a clean run would produce? If the answer is ever yes, an input is missing from the key. Add it, or stop caching that folder.

---

## 5. Scope, Size and Safety

GitHub Actions caches are not one shared bucket. They are scoped by branch, which protects you more than people realise.

![Cache scope in GitHub Actions. A black node at the top is main branch caches, written by pushes to main. It points to two white nodes side by side: a feature branch run that reads its own caches and main's, and a pull request run that reads the PR's own caches, the base branch and main. The pull request run points to a white node saying the PR run saves into the PR's own scope, which points to a yellow node saying main never restores caches made by PR runs.](../images/ci-cd-pipeline-caching/1796025629514-722454851.png)

*Caches flow down from the default branch, never back up from pull requests.*

- **Scope:** a run can restore caches created on its own branch or on the default branch. Pull request runs can also use the base branch. A cache written by a pull request run is not visible to main.
- **Size and eviction:** each repository gets 10 GB of cache storage by default. Entries not used for 7 days are removed, and when the limit is reached the least recently used entries go first.
- **Seeding:** because branches read main's caches, make sure pushes to main save the important ones. Otherwise every new branch starts cold.

The GitHub CLI shows what is stored and lets you clear a bad entry without touching the workflow.

```bash
gh cache list --limit 4
gh cache delete openapi-9c2e5d17a4b8f0e3c6d1a7b2e5f8c4d0a9b3e6f1c7d2a8b4e0f5c9d3a6b1e7f2
```

*`gh cache list` shows key, size and last access time. `gh cache delete` removes one entry by key or ID.*

```plaintext
Showing 4 of 31 caches in shipfast/dispatch-api

ID          KEY                              SIZE        CREATED             ACCESSED
4407128851  gradle-Linux-0b7c41e9f2d85a3...  698.42 MiB  about 2 hours ago   about 9 minutes ago
4407120276  openapi-9c2e5d17a4b8f0e3c6d...   1.21 MiB    about 2 hours ago   about 9 minutes ago
4406551930  buildkit-blob-1-sha256:4f1a...   212.07 MiB  about 1 day ago     about 2 hours ago
4405990184  gradle-Linux-a91f03c6e7b2d85...  691.10 MiB  about 3 days ago    about 3 days ago
```

#### Cache poisoning

If untrusted code can write a cache that trusted runs later restore, an attacker can plant a modified dependency or tool. Branch scoping blocks the common case, because a fork's pull request run cannot write to main's scope. The danger is `pull_request_target`, which runs in the context of the base branch. Never check out and build untrusted fork code in such a workflow, because whatever it saves to the cache lands in main's scope.

---

## 6. Caching in GitLab CI

GitLab uses the same ideas with different words. Cache paths must be inside the project directory, so Gradle's home is moved there with `GRADLE_USER_HOME`.

```yaml
default:
  image: eclipse-temurin:21-jdk

variables:
  GRADLE_USER_HOME: "$CI_PROJECT_DIR/.gradle"

build:
  stage: build
  cache:
    key:
      files:
        - gradle/libs.versions.toml
        - gradle/wrapper/gradle-wrapper.properties
      prefix: gradle
    paths:
      - .gradle/caches/
      - .gradle/wrapper/
    policy: pull-push
  script:
    - ./gradlew assemble --no-daemon

test:
  stage: test
  cache:
    key:
      files:
        - gradle/libs.versions.toml
        - gradle/wrapper/gradle-wrapper.properties
      prefix: gradle
    paths:
      - .gradle/caches/
      - .gradle/wrapper/
    policy: pull
  script:
    - ./gradlew test --no-daemon
```

*`key:files` builds the key from up to two files. The test job uses `policy: pull`, so it restores but never uploads, which saves time at the end of every job.*

Two GitLab details trip people up. Caches are stored per runner unless the runners share a distributed cache such as an S3 bucket, so a job on a different runner can miss. And by default, protected branches and unprotected branches use separate caches, which plays the same safety role as GitHub's branch scoping.

---

## 7. Ira's Pipeline, Fixed Properly

Ira rebuilt caching in one day, in this order.

1. **Listed every cache** with `gh cache list` and deleted the old branch keyed codegen entries.
2. **Wrote down the inputs** for each cached folder: build files for Gradle, spec plus generator version for codegen.
3. **Rewrote the keys** with `hashFiles`, kept `restore-keys` only for the Gradle download cache.
4. **Made main save caches** so new branches start warm.
5. **Ran the clean test:** a run with all caches deleted still passed, in 14 minutes.
6. **Added a weekly check** of cache size and hit rate in the platform review.

Warm builds now take about 6 minutes 30 seconds. Two weeks later the API team changed the spec again, adding a `riderRating` field. The codegen key changed, the client was regenerated, and nobody even noticed. That was the point.

---

## 8. Common Myths

**✅ Pros**

- Reality: a cache must only change speed; a run with no cache must give the same result.
- Reality: a key needs every input that can change the output, not just the branch or OS.
- Reality: restore-keys suit download caches, but outputs used as is need exact hits.
- Reality: branch scoping is a security feature that limits cache poisoning.

**❌ Cons**

- Myth: if the build is green with the cache, the cache must be fine.
- Myth: a key like the branch name is good enough.
- Myth: always add restore-keys, a partial hit is always better.
- Myth: branch scoped caches are just an annoying limitation.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Key missing an input | Stale output reused after the input changed | Hash every file that affects the output |
| Caching node_modules with npm ci | Restored folder is deleted straight away | Cache ~/.npm, the download cache |
| Using a cache as an artifact | Deploy fails when the cache is evicted | Use upload-artifact or a registry |
| Only feature branches save caches | Every new branch starts cold | Let pushes to main save caches |
| Building fork code in pull_request_target | Poisoned cache reaches main | Use pull_request for untrusted code |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Cache vs artifact? | Cache only speeds up and may vanish; artifact is a required output with retention |
| How do you design a cache key? | Every input that changes the output, usually hashFiles of lock files plus OS and tool version |
| What are restore-keys? | Prefix fallbacks for a partial hit, fine for downloads, wrong for exact outputs |
| How do you debug a stale cache? | Check the key inputs, list and delete entries, run once with no cache |
| What is cache poisoning? | Untrusted code writing a cache trusted runs restore; branch scope and avoiding pull_request_target |

#### A weak answer and a strong one

> I cache node_modules with the branch name as the key so builds are faster.

> I cache download caches like ~/.gradle/caches or ~/.npm, keyed on a hash of the lock files plus the OS, with a restore key prefix so a dependency bump still gets a partial hit. For exact outputs like generated code, I key on the spec and generator version and accept only exact hits. My rule is that deleting every cache must still give a green build, just slower. Once a branch name key shipped a stale API client for us, so I now list every input before adding a cache.

The strong answer separates download caches from output caches, explains the key and shows a real lesson learned.

---

## 11. Try This Today

Use a public repository on GitHub, where hosted runners and the Actions cache are free. It takes about 30 minutes.

- **Add a cache:** use `actions/cache@v4` for your package manager's download folder, keyed on `hashFiles` of the lock file.
- **Watch the log:** run twice and find "Cache restored from key" and "Cache hit occurred on the primary key".
- **Force a partial hit:** change one dependency, push, and confirm the old cache was restored and a new key saved.
- **Inspect and clean:** run `gh cache list`, delete one entry with `gh cache delete`, and run again to see a miss.

---

## 12. Key Takeaways

- A cache must only change speed. A run with every cache deleted must still pass.
- Cache downloads, toolchains, layers and generated code; never secrets or release artifacts.
- A key must include every input that can change the cached output, usually through hashFiles.
- Use restore-keys for download caches, and exact hits only for outputs used as is.
- GitHub caches are branch scoped, capped at 10 GB per repository by default and evicted after 7 days unused.
- Next up is **Immutable Artifacts**, which covers why the output you build once should never change after it is built.
