# Release Packages

*CI/CD › Artifact Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-release-packages

Harsh worked as the release engineer at a B2B HR software company in Hyderabad. Their product had a small agent called `hrsync` that ran on servers inside 42 customer offices, pulling attendance from biometric machines and sending it to the cloud payroll system. Releases went out the old way: someone zipped a folder, uploaded it to a shared drive link called `hrsync-latest.zip`, and posted install steps in a Slack channel shared with customers.

Version 2.2 went badly. The zip was missing a new SQL migration file, so the agent started fine but silently skipped a new shift code column. A manufacturing customer in Chennai ran payroll for 1,100 workers with one day of attendance missing. Another customer had downloaded the zip a day earlier, before a fix was squeezed into the same link, so the two customers were on different code with the same name. A third customer, a bank, refused to install at all because there was no checksum and no way to prove where the file came from. Support spent nine hours across three days sorting it out. Harsh's manager asked for one thing: *a release that is the same for everyone and can be checked*.

![Map of this topic. In the centre is Release Packages. Around it are six parts: what a release is, one bundle for one version. What goes inside, the binary, config and migrations. Package formats such as tar.gz, deb and Helm chart. Checksums and proof, sha256sum and attestations. Publishing from CI, from tag to GitHub Release. And interview questions, what they really ask.](../images/ci-cd-release-packages/1796034338131-885280362.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Release Package Is

> 💡 **In one line**
> 
> A release package is a versioned, self contained bundle of everything needed to install or upgrade one release, published together with checksums, notes and proof of origin, so every user gets exactly the same files and can verify them.

In the previous topic you gave every build a permanent version. A release package takes one of those versions and wraps it up for the people who will run it. A jar or a binary on its own is rarely enough. Someone also needs the config template, the database migrations, the service file, the notes that say what changed, and a way to check that nothing was altered on the way.

Release packages matter most when you do not control the servers: on premise customers, open source users, mobile and desktop apps, and internal teams that install your tool themselves. For a web service you deploy yourself, the release is often a container image, which is the next topic.

> A release is not a file. It is a promise that this exact set of files is version 2.3.0.

---

## 2. What Goes Inside, and What Sits Next to It

A good package has two parts. Inside the archive goes everything needed to run. Next to the archive, on the release page, go the files that describe and protect it.

![Anatomy of a release. At the top, in black, Release v2.3.0, one page for one version. It points to the contents of the archive, shown as six boxes in three rows of two inside a dashed border: the hrsync binary built for one CPU, in yellow, next to install.sh plus a systemd unit. A config example with safe defaults, next to CHANGELOG and LICENSE. Migrations, SQL files in order, next to a VERSION file that says 2.3.0. Below the archive sit three files next to it: SHA256SUMS with one line per file, in yellow. Release notes with changes and upgrade steps. And an attestation, the signed build provenance.](../images/ci-cd-release-packages/1796034339511-872944451.png)

*Inside the archive: what runs. Next to it: what proves and explains.*

| Item | Where it goes | Why it is needed |
|---|---|---|
| The binary or jar | Inside | The thing that actually runs |
| Config example file | Inside | Users copy it; real secrets never ship |
| Database migrations | Inside | Schema must match the code version |
| Install script and service unit | Inside | Same install steps for every user |
| VERSION file | Inside | Answers which version is this after unpacking |
| SHA256SUMS | Next to it | Detects a corrupted or altered download |
| Release notes | Next to it | Breaking changes and upgrade steps before anyone installs |
| Provenance attestation or signature | Next to it | Proves which repo and workflow built it |

---

## 3. Package Formats You Will Meet

| Format | Built with | Typical user |
|---|---|---|
| .tar.gz archive | tar and gzip | Linux servers, CLI tools, on premise agents |
| .zip archive | zip, Compress-Archive | Windows users and mixed teams |
| .deb and .rpm | dpkg-deb, rpmbuild, nfpm | Teams installing with apt or dnf |
| Helm chart .tgz | helm package | Kubernetes users installing your app |
| Container image | docker build and push | Services you deploy yourself |
| Language packages | mvn deploy, npm publish, twine upload | Developers adding your library |

Many projects ship more than one. Harsh decided on `.tar.gz` for Linux servers, one per CPU type, because most customer machines were x86 but two newer customers ran ARM servers.

---

## 4. Building the Package With a Script

Packaging should be a script in the repository, not a set of steps in someone's head. The same script runs on a laptop for testing and in CI for real releases.

```bash
#!/usr/bin/env bash
set -euo pipefail

version="${1:?usage: package.sh VERSION ARCH}"
arch="${2:?usage: package.sh VERSION ARCH}"
name="hrsync-${version}-linux-${arch}"
stage="dist/${name}"

mkdir -p "${stage}/config" "${stage}/migrations"

CGO_ENABLED=0 GOOS=linux GOARCH="${arch}" \
  go build -trimpath -ldflags "-s -w -X main.version=${version}" -o "${stage}/hrsync" ./cmd/hrsync

cp deploy/hrsync.service deploy/install.sh "${stage}/"
cp config/hrsync.example.yaml "${stage}/config/"
cp db/migrations/*.sql "${stage}/migrations/"
cp CHANGELOG.md LICENSE "${stage}/"
printf '%s\n' "${version}" > "${stage}/VERSION"

tar --sort=name --mtime="@${SOURCE_DATE_EPOCH:-0}" --owner=0 --group=0 --numeric-owner \
  -C dist -cf - "${name}" | gzip -n > "dist/${name}.tar.gz"
rm -rf "${stage}"
```

*scripts/package.sh: builds the binary for one CPU type, stages every file, then creates one archive.*

- **set -euo pipefail:** stops the script on the first failure. A missing migration folder now fails the build instead of shipping a broken package.
- **${1:?usage...}:** refuses to run without a version and an architecture.
- **-trimpath and -X main.version:** removes local paths from the binary and stamps the version inside it, so `hrsync --version` tells the truth.
- **--sort=name, --mtime, --owner=0:** GNU tar options that make the archive contents and timestamps the same on every run, which helps reproducible builds.
- **gzip -n:** leaves the file name and time out of the gzip header, for the same reason.

> **Note**
> 
> These tar flags are GNU tar, which Ubuntu runners have. macOS ships bsdtar, where `--sort` does not exist, so test this script in a Linux container or on the CI runner.

To check what went in, list the archive. On an Ubuntu 24.04 runner the output looks like this:

```bash
tar -tzf dist/hrsync-2.3.0-linux-amd64.tar.gz
```

```plaintext
hrsync-2.3.0-linux-amd64/
hrsync-2.3.0-linux-amd64/CHANGELOG.md
hrsync-2.3.0-linux-amd64/LICENSE
hrsync-2.3.0-linux-amd64/VERSION
hrsync-2.3.0-linux-amd64/config/
hrsync-2.3.0-linux-amd64/config/hrsync.example.yaml
hrsync-2.3.0-linux-amd64/hrsync
hrsync-2.3.0-linux-amd64/hrsync.service
hrsync-2.3.0-linux-amd64/install.sh
hrsync-2.3.0-linux-amd64/migrations/
hrsync-2.3.0-linux-amd64/migrations/0041_add_shift_codes.sql
hrsync-2.3.0-linux-amd64/migrations/0042_attendance_index.sql
```

*One top level folder named after the release, so unpacking never spills files into the current directory.*

---

## 5. Checksums and Proof of Origin

A checksum answers: *is this file exactly what was published?* A provenance attestation answers: *who built it, from which commit and workflow?* The bank customer needed both.

```bash
cd dist && sha256sum hrsync-*.tar.gz > SHA256SUMS
cat SHA256SUMS
```

*Create one SHA-256 line per archive.*

```plaintext
3f9a1c0e57b2d84e6a0c91f2b7d3e58a4c6f0b19d2e7a35c8b4f6d0e1a9c2b74  hrsync-2.3.0-linux-amd64.tar.gz
8c2e4b7a1d9f03e65b8a2c7d4f1e09b36a5d8c2f7e4b1a90d3c6f8e2b5a7d143  hrsync-2.3.0-linux-arm64.tar.gz
```

*Your hashes will differ. Any single changed byte gives a completely different hash.*

The customer downloads the archive they need plus `SHA256SUMS` and checks it. `--ignore-missing` skips the lines for files they did not download.

```bash
sha256sum -c SHA256SUMS --ignore-missing
```

```plaintext
hrsync-2.3.0-linux-amd64.tar.gz: OK
```

A checksum alone does not stop an attacker who can replace both files. For proof of origin, GitHub's artifact attestations sign a statement saying which repository, workflow and commit produced the file. Anyone with the GitHub CLI can check it:

```bash
gh attestation verify hrsync-2.3.0-linux-amd64.tar.gz --repo example-hr/hrsync
```

If the file was built by that repository's workflow, the command reports that verification succeeded and names the workflow file and tag that produced it. If the file was changed or built elsewhere, it fails. Other common choices are Sigstore's `cosign sign-blob` and a GPG signature on `SHA256SUMS`.

---

## 6. Publishing a Release From CI

The last piece is to stop humans uploading files. A tag triggers the workflow, and the workflow builds, packages, attests and publishes.

![Release pipeline in two rows. Top row: a tag v2.3.0 is pushed. The build runs for amd64 and arm64. The package step creates two tar.gz files, shown in yellow. Bottom row: checksums are created plus an attestation. The GitHub Release is created with the files and notes. Finally, in black, the customer verifies the download and then installs.](../images/ci-cd-release-packages/1796034340892-986798614.png)

*No step after the tag needs a human, so every release is built the same way.*

```yaml
name: release
on:
  push:
    tags: ["v*.*.*"]

jobs:
  package:
    runs-on: ubuntu-24.04
    permissions:
      contents: write
      id-token: write
      attestations: write
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - uses: actions/setup-go@v5
        with:
          go-version-file: go.mod
      - name: Build one package per CPU type
        run: |
          SOURCE_DATE_EPOCH="$(git log -1 --format=%ct)"
          export SOURCE_DATE_EPOCH
          for arch in amd64 arm64; do
            ./scripts/package.sh "${GITHUB_REF_NAME#v}" "${arch}"
          done
          cd dist && sha256sum hrsync-*.tar.gz > SHA256SUMS
      - uses: actions/attest-build-provenance@v2
        with:
          subject-path: dist/*.tar.gz
      - name: Publish the GitHub release
        run: |
          gh release create "${GITHUB_REF_NAME}" dist/*.tar.gz dist/SHA256SUMS \
            --title "hrsync ${GITHUB_REF_NAME}" --generate-notes --verify-tag
        env:
          GH_TOKEN: ${{ github.token }}
```

*.github/workflows/release.yml*

- **permissions:** `contents: write` lets the job create the release. `id-token` and `attestations` let it sign provenance without any stored key.
- **SOURCE_DATE_EPOCH:** the commit time, used by package.sh for archive timestamps, so a rebuild of the same commit gives the same archive.
- **attest-build-provenance:** creates a signed attestation for each archive and stores it with GitHub.
- **gh release create:** creates the release for the tag and uploads the files. `--verify-tag` refuses to run if the tag does not exist, and `--generate-notes` drafts notes from merged pull requests.

---

## 7. Harsh's Release, Done Properly

Version 2.3.0 was the first release on the new pipeline. This is what it looked like.

1. **Finish the changelog:** the upgrade steps for the shift code migration go into `CHANGELOG.md` before tagging.
2. **Tag:** `git tag -a v2.3.0 -m "hrsync 2.3.0"` and `git push origin v2.3.0`.
3. **Let CI build:** two archives, `SHA256SUMS` and attestations appear on the release page in about six minutes.
4. **Share one link:** customers get the release page URL, not a shared drive file that can change.
5. **Customers verify:** `sha256sum -c` for everyone, and `gh attestation verify` for the bank's security team.
6. **Install:** `install.sh` runs migrations in order, then restarts the systemd service; `hrsync --version` prints 2.3.0.

All 42 customers upgraded within a week. Every one of them ran the same bytes, the migration was always present, and the bank approved the install after one verification call. Support tickets about installs dropped from 23 for version 2.2 to 2 for 2.3, and both were about firewall rules.

> 💡 **What changed**
> 
> The code barely changed. What changed was that a release became one immutable page per version, built only by CI, with a fixed file list, checksums and signed provenance. Customers stopped trusting a link name and started trusting something they could verify.

---

## 8. Common Myths

**✅ Pros**

- Reality: the binary alone is not a release; config templates, migrations and notes are part of it.
- Reality: a checksum on the same page as the file only catches corruption; attestations or signatures prove origin.
- Reality: one release page per version beats a latest link, because a link name can point to anything tomorrow.
- Reality: packaging belongs in a script and a CI job, so every release is built the same way.

**❌ Cons**

- Myth: shipping the compiled binary is enough.
- Myth: a SHA256SUMS file proves who built the release.
- Myth: a stable download link called latest is the friendliest option.
- Myth: packaging is a quick manual step on the release owner's laptop.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Zipping a folder by hand | Files get missed, as Harsh's migration did | A packaging script with set -euo pipefail |
| Replacing files on an existing release | Two users get different bytes for one version | Publish a new version; never edit old assets |
| Shipping real config with secrets | Credentials leak to every customer | Ship an example config with safe defaults |
| No top level folder in the archive | Unpacking dumps files into the current directory | Wrap everything in name-version-os-arch/ |
| Checksums without a verify step in the docs | Nobody actually checks them | Put the sha256sum -c command in the install guide |
| Building on macOS with bsdtar | Flags fail or archives differ from CI | Package only on the Linux CI runner |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What goes into a release package? | Binary, config example, migrations, install steps, version file, plus checksums and notes beside it |
| Checksum versus signature? | Checksum detects change; signature or attestation proves who built it |
| How do you publish a release from CI? | Tag trigger, scripted packaging, gh release create, least privilege permissions |
| How do you make archives reproducible? | Fixed file order, fixed timestamps, numeric owners, gzip -n, pinned toolchain |
| A customer says the download is corrupt. What do you do? | Ask for sha256sum output, compare with SHA256SUMS, check the release was not edited |

#### A weak answer and a strong one

> We build the jar and upload it to a shared folder so customers can download the latest version.

> Each release is a tag. CI runs a packaging script that builds one tar.gz per architecture with the binary, an example config, migrations and an install script, then writes SHA256SUMS, creates a build provenance attestation and publishes everything with gh release create. Customers check with sha256sum -c, and a bank customer verified provenance with gh attestation verify before approving the install.

---

## 11. Try This Today

This takes about 30 minutes and needs only a free GitHub account.

- **Make a tiny project:** a repo with `hello.sh`, a `config.example.yaml` and a `CHANGELOG.md`.
- **Package it:** in a Linux shell or WSL, create `dist/hello-1.0.0/`, copy the files in, then run `tar -C dist -czf dist/hello-1.0.0.tar.gz hello-1.0.0`.
- **Checksum it:** `sha256sum dist/hello-1.0.0.tar.gz`. Change one byte in a file, repackage and compare the hash.
- **Publish it:** tag `v1.0.0`, push it, then run `gh release create v1.0.0 dist/hello-1.0.0.tar.gz --generate-notes`.
- **Bonus:** move the steps into a GitHub Actions workflow triggered by tags, add `actions/attest-build-provenance` and verify with `gh attestation verify`.

---

## 12. Key Takeaways

- A release package bundles everything needed to install one version, not just the binary.
- Inside the archive goes what runs; next to it go checksums, notes and proof of origin.
- Package with a script in the repository and let a tag triggered CI job build and publish.
- Checksums catch changed files; attestations or signatures prove who built them.
- Never edit a published release; a fix is a new version on a new page.
- Next up is **Docker Images as Artifacts**, which looks at the container image as the release package for services you deploy yourself.
