# Go Modules

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-go-modules

Charvi was a backend engineer at a quick commerce startup in Pune. The team's dispatch service, written in Go, matched riders to about 40,000 orders every evening across 11 dark stores. The code lived in one repository on GitHub, and every pull request ran a GitHub Actions pipeline that took a little over 9 minutes. Nobody questioned it, because Go is supposed to be fast.

Then came a Friday release at 6:30 PM. A teammate had added Redis caching on a laptop, committed `go.mod` and forgot `go.sum`. The local build worked. The CI build failed with `missing go.sum entry`, the person who wrote the change had left for the weekend, and the release slipped by two hours during peak dinner orders. On Monday Charvi opened the pipeline logs and found two more surprises: 4 minutes of every run went into downloading the same 1.1 GB of modules, and a week earlier someone had run `go get -u ./...`, quietly upgrading 23 dependencies in one commit. Charvi decided to learn Go Modules properly instead of fighting them.

![Map of this topic. A black header node labelled Go Modules points to six parts in a dashed box. go.mod and go.sum, what each line means. Modules in CI, cache, tidy check and verify. Version selection, MVS, proxy and checksum database. Charvi's broken release, 9 minutes down to 3. Everyday commands, get, tidy, why and verify. Interview questions, what they really ask.](../images/ci-cd-go-modules/1796034236819-27759482.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Go Modules Actually Are

> 💡 **In one line**
> 
> Go Modules is the dependency system built into the Go toolchain: `go.mod` declares your module path and the minimum versions you need, `go.sum` stores cryptographic hashes of everything downloaded, and the `go` command resolves, downloads and verifies dependencies by itself.

A **module** is a tree of Go packages released together, with a `go.mod` file at its root. The module path, such as `github.com/fastroute/dispatch`, is the prefix for every import inside it. Modules arrived in Go 1.11, became the default in Go 1.16, and the old `GOPATH` mode is now history.

There is no separate package manager. The same `go` binary that compiles your code also handles dependencies, so you must know which `go` commands change files and which only read them.

---

## 2. go.mod and go.sum, Line by Line

Here is the dispatch service's `go.mod`, trimmed to a few dependencies.

```plaintext
module github.com/fastroute/dispatch

go 1.26.0

require (
	github.com/go-chi/chi/v5 v5.2.1
	github.com/jackc/pgx/v5 v5.7.2
	github.com/redis/go-redis/v9 v9.7.0
)

require (
	github.com/cespare/xxhash/v2 v2.3.0 // indirect
	github.com/dgryski/go-rendezvous v0.0.0-20200823014737-9f7001d12a5f // indirect
	github.com/jackc/pgpassfile v1.0.0 // indirect
)
```

*go.mod. The first require block lists packages the code imports directly. The second lists indirect dependencies the build also needs.*

- **module:** the module path. It must match how others import it, usually the repository URL.
- **go:** the minimum Go version this module needs. Since Go 1.21 this line is enforced, and a newer line can make the toolchain download a newer Go.
- **require:** the *minimum* version of each dependency. Not an exact lock, a floor.
- **// indirect:** a dependency your code does not import itself but the build still needs. Go writes this marker for you.
- **Major versions:** from v2 onwards the major version is part of the path, so `chi/v5` and `chi` are different modules.

You will also meet `replace`, which points a module at another version or a local folder, and `retract`, which lets a library author mark a bad release.

`go.sum` holds two hashes per module version: one for the module's full contents and one for its `go.mod` file alone.

```plaintext
github.com/go-chi/chi/v5 v5.2.1 h1:KOIH...qb8=
github.com/go-chi/chi/v5 v5.2.1/go.mod h1:L2yA...+0=
```

*Two lines from go.sum, hashes shortened here. You never edit this file by hand.*

> **Note**
> 
> Commit both files, always together. `go.mod` says what you need, `go.sum` proves that what you downloaded is exactly what everyone else downloaded.

---

## 3. How Go Picks and Fetches a Version

Go uses **minimal version selection**, or MVS. If dispatch requires go-redis v9.7.0 and another dependency requires v9.5.1, Go picks v9.7.0: the highest of the stated minimums. It does not jump to the newest release on the internet. The result is the same on every machine, which is why Go does not need a separate lock file.

![How the go command resolves and fetches a dependency, top to bottom. go build ./... reads go.mod. Minimal version selection, highlighted, picks the highest required minimum. A check asks whether the module is already in the module cache, GOMODCACHE on disk. If yes, the build goes straight to compile from the module cache, shown in black, with no network needed. If no, Go downloads it from GOPROXY, which is proxy.golang.org or the source directly, and beside that step it checks the hash, highlighted, against go.sum, or against sum.golang.org if go.sum has no entry yet. On a match it compiles too.](../images/ci-cd-go-modules/1796034238375-645108195.png)

*Versions are chosen from go.mod alone, and every download is checked against a known hash before it is used.*

- **GOPROXY:** where modules come from. The default is `https://proxy.golang.org,direct`: the public Google run proxy first, then the source repository.
- **GOSUMDB:** the checksum database, `sum.golang.org` by default. It is a public log of hashes, so a tampered release is caught even the first time you download it.
- **GOPRIVATE:** a list of path patterns, such as `github.com/fastroute/*`, that skip the public proxy and checksum database. Use it for company modules.
- **GOMODCACHE:** the local download folder, `$HOME/go/pkg/mod` by default. This is what CI should cache.

```bash
go env GOPROXY GOSUMDB GOPRIVATE GOMODCACHE
```

```plaintext
https://proxy.golang.org,direct
sum.golang.org

/home/runner/go/pkg/mod
```

*Output on a fresh GitHub hosted Ubuntu runner. The empty line is GOPRIVATE, which is not set yet.*

---

## 4. The Commands You Use Every Week

| Command | What it does | Changes go.mod? |
|---|---|---|
| go mod init github.com/fastroute/dispatch | Creates a new go.mod | Creates it |
| go get github.com/redis/go-redis/v9@v9.7.0 | Adds or moves one dependency to a version | Yes |
| go get -u ./... | Upgrades every dependency of every package | Yes, often a lot |
| go mod tidy | Adds missing and removes unused requirements, updates go.sum | Yes |
| go mod tidy -diff | Shows what tidy would change, exits 1 if anything | No |
| go mod download | Fills the module cache from go.mod | No |
| go mod verify | Checks cached modules still match their hashes | No |
| go list -m -u all | Lists modules and newer versions available | No |
| go mod why -m MODULE | Explains why a module is in the build | No |

Since Go 1.16, `go build` and `go test` never edit `go.mod`. If the file is missing something, they fail and tell you what to run. That is exactly what you want in CI.

#### Why is this module here?

```bash
go mod why -m github.com/cespare/xxhash/v2
```

```plaintext
# github.com/cespare/xxhash/v2
github.com/fastroute/dispatch/internal/cache
github.com/redis/go-redis/v9
github.com/cespare/xxhash/v2
```

*Read it top to bottom: our cache package imports go-redis, and go-redis imports xxhash.*

#### What can be upgraded?

```bash
go list -m -u github.com/redis/go-redis/v9 github.com/go-chi/chi/v5
```

```plaintext
github.com/redis/go-redis/v9 v9.7.0 [v9.7.3]
github.com/go-chi/chi/v5 v5.2.1
```

*A version in square brackets is a newer release. No brackets means you are on the latest. Your versions will differ.*

---

## 5. Go Modules in a CI Pipeline

A good Go pipeline treats `go.mod` and `go.sum` as the source of truth and refuses to build when they are out of date. Here is the workflow Charvi ended up with.

```yaml
name: dispatch-ci

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-24.04
    env:
      GOPRIVATE: github.com/fastroute/*
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version-file: go.mod
          cache-dependency-path: go.sum

      - name: Allow private company modules
        env:
          MODULES_TOKEN: ${{ secrets.MODULES_TOKEN }}
        run: git config --global url."https://x-access-token:${MODULES_TOKEN}@github.com/".insteadOf "https://github.com/"

      - run: go mod download
      - run: go mod tidy -diff
      - run: go mod verify
      - run: go vet ./...
      - run: go test -race ./...
      - run: CGO_ENABLED=0 go build -trimpath -o bin/dispatch ./cmd/dispatch
```

*.github/workflows/ci.yml. Checked with actionlint.*

- **go-version-file:** setup-go reads the Go version from `go.mod`, so the runner and developers use the same version.
- **cache-dependency-path:** setup-go caches the module cache and build cache with a key based on the hash of `go.sum`. Same `go.sum`, warm cache.
- **GOPRIVATE and insteadOf:** company modules skip the public proxy and are fetched over HTTPS with a read only token.
- **go mod tidy -diff:** added in Go 1.23. It fails the job if anyone forgot to tidy, without silently fixing files on the runner.
- **-trimpath:** removes local file paths from the binary, which makes builds more reproducible.

![The Go Modules part of the CI pipeline in two rows. First row: checkout brings go.mod and go.sum. setup-go, highlighted, restores the module cache. go mod download fills any gaps. Second row: go mod tidy -diff, highlighted, fails if the files drift. go mod verify confirms the cache was not tampered with. Test and build, shown in black, produces the binary.](../images/ci-cd-go-modules/1796034239761-710032474.png)

*Restore, fill, check, then build. The checks take seconds and catch problems before a release does.*

#### Docker builds

Inside a Dockerfile the same idea applies through layer caching. Copy the two module files first, download, and only then copy the source.

```dockerfile
FROM golang:1.26-bookworm AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/dispatch ./cmd/dispatch

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/dispatch /dispatch
USER 65532:65532
ENTRYPOINT ["/dispatch"]
```

*Dockerfile. Checked with hadolint. A code change no longer invalidates the download layer.*

---

## 6. Charvi's Broken Release, Replayed Properly

This is the exact error from that Friday. Go names the missing piece and the command to fix it.

```plaintext
internal/cache/cache.go:8:2: missing go.sum entry for module providing package github.com/redis/go-redis/v9 (imported by github.com/fastroute/dispatch/internal/cache); to add:
	go get github.com/fastroute/dispatch/internal/cache
```

*From the failed CI job. The local laptop had the hash in its own go.sum, the commit did not.*

With the new pipeline the same mistake is caught on the pull request, minutes after it is pushed, not at release time. If a teammate forgets to tidy, the tidy check prints what is wrong.

```bash
go mod tidy -diff
```

```plaintext
diff current/go.mod tidy/go.mod
--- current/go.mod
+++ tidy/go.mod
@@ -4,7 +4,6 @@
 
 require (
 	github.com/go-chi/chi/v5 v5.2.1
-	github.com/google/uuid v1.6.0
 	github.com/jackc/pgx/v5 v5.7.2
 	github.com/redis/go-redis/v9 v9.7.0
 )
```

*The go.mod part of the output when go.mod still requires a module nothing imports; a matching go.sum diff follows it. The command exits with status 1, so the job fails.*

Charvi then fixed the habits around it.

1. **One upgrade per pull request:** `go get github.com/redis/go-redis/v9@v9.7.3`, never a blanket `go get -u ./...` before a release.
2. **Tidy before commit:** run `go mod tidy` and commit both files together.
3. **Gate in CI:** `go mod tidy -diff` and `go mod verify` run on every pull request.
4. **Cache on go.sum:** setup-go restores modules, so the 4 minute download became about 15 seconds on a warm cache.
5. **Private modules:** `GOPRIVATE` plus a read only token, so internal libraries never touch the public proxy.
6. **No committed local replaces:** a `replace` pointing at a laptop folder breaks every other machine.

```plaintext
Step                  Before    After (warm cache)
Set up Go             0:14      0:21
Download modules      4:02      0:15
Tidy and verify       none      0:06
Vet and test          3:41      1:52
Build                 1:12      0:24
Total                 9:09      2:58
```

*Step times Charvi copied from the Actions run summaries, one typical run each. Test and build also got faster because setup-go restores the Go build cache.*

> 💡 **What changed**
> 
> Nothing about Go itself. The same two files were always the source of truth. What changed was treating them like code: committed together, checked on every pull request, and used as the cache key so the runner never downloads what it already has.

---

## 7. Common Myths

**✅ Pros**

- Reality: go.sum together with MVS gives reproducible builds without a separate lock file.
- Reality: Go picks the minimum versions you state, not the newest releases, so builds do not drift on their own.
- Reality: since Go 1.16, go build fails instead of editing go.mod, which keeps CI honest.
- Reality: vendoring is optional; a cached module proxy is enough for most teams.

**❌ Cons**

- Myth: go.sum is a lock file you can delete and regenerate whenever it conflicts.
- Myth: every build silently pulls the latest version of each dependency.
- Myth: the build will quietly fix a missing requirement for you.
- Myth: you must commit a vendor folder for CI to work offline.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing go.mod without go.sum | CI fails with missing go.sum entry | Run go mod tidy and commit both files together |
| go get -u ./... before a release | Dozens of upgrades land at once | Upgrade one module per pull request |
| Committing a replace to ../local-folder | Builds fail on every other machine | Keep local replaces out of commits or use go.work locally |
| Forgetting /v2 in the import path | Go keeps using the old v1 module | Use the full major version path, for example chi/v5 |
| No GOPRIVATE for company modules | Proxy lookups fail or leak module names | Set GOPRIVATE to your organisation's paths |
| Caching with a fixed key | Stale or missing modules after upgrades | Key the cache on the hash of go.sum |

---

## 9. Interview Questions on This Topic

These check whether you have run Go in a real pipeline.

| Question | What a strong answer includes |
|---|---|
| What is the difference between go.mod and go.sum? | Requirements and minimum versions versus hashes that prove downloads are untouched |
| How does Go choose a dependency version? | Minimal version selection: the highest of the required minimums, same result everywhere |
| What does GOPRIVATE do? | Skips the public proxy and checksum database for matching paths |
| How do you keep go.mod clean in CI? | go mod tidy -diff as a gate, go mod verify, builds that never edit files |
| How do you speed up Go builds in CI? | Cache GOMODCACHE and GOCACHE keyed on go.sum, copy module files first in Docker |

#### A weak answer and a strong one

> go.mod has the dependencies and go.sum is like a lock file. In CI I just run go build and it downloads everything.

> go.mod states the module path, the Go version and minimum versions of each dependency. Go uses minimal version selection, so the build list is the same on every machine. go.sum stores hashes of every module and its go.mod, checked against the public checksum database the first time. In CI I key the cache on go.sum, set GOPRIVATE for internal modules, and gate on go mod tidy -diff and go mod verify. That cut our pipeline from 9 minutes to about 3 and caught a missing go.sum entry on the pull request instead of at release.

The strong answer explains MVS and ends with a measured result.

---

## 10. Try This Today

You only need Go installed and a free GitHub account. It takes about 30 minutes.

1. Create a folder, run `go mod init example.com/hello` and write a `main.go` that imports `github.com/google/uuid` and prints a new UUID.
2. Run `go build` and read the error. Then run `go mod tidy` and open `go.mod` and `go.sum`.
3. Run `go mod why -m github.com/google/uuid`, `go list -m -u all` and `go mod verify`.
4. Add an unused require line by hand and run `go mod tidy -diff`. Note the exit status with `echo $?`.
5. Push the project to a public repository and add the workflow from section 5 without the private module step. Run it twice and compare the step times.

---

## 11. Key Takeaways

- go.mod declares the module path, Go version and minimum dependency versions; go.sum holds the hashes. Commit both.
- Minimal version selection picks the highest required minimum, so builds are reproducible without a lock file.
- GOPROXY, GOSUMDB and GOPRIVATE decide where modules come from and how they are checked.
- In CI, cache the module and build caches on the go.sum hash, and gate on go mod tidy -diff and go mod verify.
- Upgrade one dependency at a time and never commit a replace that points at a local folder.
- Next up is **Build Optimization**, which takes these caching ideas beyond Go and shows how to make any CI pipeline fast with parallel jobs, smart triggers and Docker layer tricks.
