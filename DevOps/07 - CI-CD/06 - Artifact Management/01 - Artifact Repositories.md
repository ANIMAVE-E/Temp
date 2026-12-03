# Artifact Repositories

*CI/CD › Artifact Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifact-repositories

Yuvan ran the platform team at a logistics software company in Chennai. The company had 28 microservices, and 30 self hosted CI runners sat behind a single NAT gateway. Every build pulled base images straight from Docker Hub and npm packages straight from the public npm registry. Built JAR files went into an S3 bucket with names like `tracking-final-new.jar`.

One Monday morning every build started failing with `toomanyrequests: You have reached your unauthenticated pull rate limit`. Docker Hub counts anonymous pulls per IP address, and all 30 runners shared one IP. For three hours, 140 pipeline runs failed and nothing could ship.

Two days later a customer reported a bug in tracking API version 1.3.2. The team wanted to roll back to the last good build, but the image tag `latest` had been overwritten 11 times that month, and nobody could say which image was running in production. Rebuilding the old version took two days because the rebuild pulled newer npm packages than the original. Yuvan's manager asked a fair question: why do we not have one reliable place for everything we build and everything we download? The answer was an **artifact repository**.

![Map of this topic. A black header node reads Artifact Repositories and points to six parts in a dashed box. What they store, built outputs, not source. Packages on CodeArtifact, npm through a proxy. Formats and tools, Nexus, Artifactory and ECR. Images on ECR, immutable tags and a pull through cache. Hosted, proxy and group, the three repository types. And interview questions, what they really ask.](../images/ci-cd-artifact-repositories/1796034150407-92719191.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Artifact Repository Is

> 💡 **In one line**
> 
> An artifact repository is a server that stores, versions and serves the things your builds produce and consume, such as JARs, npm and Python packages, Docker images and Helm charts, so every pipeline and every deploy pulls exactly the same files from one trusted place.

Git stores *source code*. An artifact repository stores *built outputs* and the third party packages your builds need. They solve different problems, and a Git repository is a poor place for a 400 MB Docker image or a 60 MB JAR.

A good artifact repository does four jobs: it **stores** your own artifacts with version numbers, it **caches** public packages so builds do not depend on the internet, it **controls access** so only CI can publish, and it **keeps history** so you can always get back the exact file that went to production.

> If you cannot download the exact artifact that is running in production right now, you cannot roll back with confidence.

---

## 2. Formats and the Tools That Serve Them

Every package ecosystem speaks its own protocol. `npm` expects an npm registry, `pip` expects a PyPI style index and `docker pull` expects a container registry. A repository tool supports a set of these formats.

| Tool | Formats | Hosting | Good fit |
|---|---|---|---|
| JFrog Artifactory | Maven, npm, PyPI, Docker, Helm, Go and many more | SaaS or self hosted | Large companies with many languages |
| Sonatype Nexus Repository | Maven, npm, PyPI, Docker, NuGet, raw files | Self hosted, free Community Edition | Teams wanting full control on their own servers |
| GitHub Packages | npm, Maven, NuGet, RubyGems, containers on ghcr.io | SaaS | Code already lives on GitHub |
| AWS CodeArtifact | npm, PyPI, Maven, NuGet, generic | Managed by AWS | AWS teams; containers go to ECR |
| Amazon ECR, Azure Container Registry | Container images, Helm charts as OCI artifacts | Managed by the cloud | Images for EKS, ECS, AKS |
| Google Artifact Registry | Containers, Maven, npm, Python, Go, Apt, Yum | Managed by Google Cloud | GKE and Cloud Run teams |
| Harbor | Container images and OCI artifacts | Self hosted, CNCF project | Private registry with scanning on premises |

Many companies use two: a package repository like Nexus, Artifactory or CodeArtifact for libraries, and a container registry like ECR for images. Yuvan picked CodeArtifact and ECR, because the company already ran on AWS in Mumbai (`ap-south-1`).

---

## 3. Hosted, Proxy and Group Repositories

Inside any of these tools you create repositories of three kinds. Nexus calls them hosted, proxy and group; Artifactory calls them local, remote and virtual. The idea is the same.

- **Hosted (local):** stores artifacts your team publishes, such as the internal `@shipfast/geo-utils` package or the `tracking-api` JAR.
- **Proxy (remote):** sits in front of a public registry like registry.npmjs.org. The first download goes to the internet; every later one comes from the cache.
- **Group (virtual):** combines several repositories behind one URL, so developers and CI need only a single registry address.

![How a build resolves packages, top to bottom. A CI runner runs npm ci against one registry URL. In yellow, the group repository gives one address for everything. It reads from two places: a hosted repository with internal @shipfast packages, and a proxy repository that caches public packages. The proxy fetches from the public registry, registry.npmjs.org, shown in black.](../images/ci-cd-artifact-repositories/1796034151637-107599861.png)

*Builds talk only to the group. The proxy is the only thing that ever reaches the internet.*

In AWS CodeArtifact the same shape is built with **upstream repositories**: one repository holds an *external connection* to npmjs, and your team repository lists it as an upstream.

---

## 4. Packages Through AWS CodeArtifact

These are the commands Yuvan ran once to set up npm. They need an AWS account and the AWS CLI v2.

```bash
aws codeartifact create-domain --domain shipfast
aws codeartifact create-repository --domain shipfast --repository npm-store --description "Proxy of the public npm registry"
aws codeartifact associate-external-connection --domain shipfast --repository npm-store --external-connection public:npmjs
aws codeartifact create-repository --domain shipfast --repository team-npm --upstreams repositoryName=npm-store
aws codeartifact login --tool npm --domain shipfast --domain-owner 111122223333 --repository team-npm
npm install express@4.21.2
npm publish
```

*Create a domain, a proxy repository connected to public npm, and a team repository that uses it as upstream. Then log npm in and use it as normal.*

- **create-domain:** a domain groups repositories and stores each package version once, even if many repositories use it.
- **associate-external-connection:** `public:npmjs` turns `npm-store` into a proxy of the public npm registry.
- **--upstreams:** makes `team-npm` fall back to `npm-store` for anything it does not host.
- **login --tool npm:** writes the registry URL and a temporary token into your `~/.npmrc`. The token lasts 12 hours by default.

The login step prints the registry it configured. In your account the domain owner number and the time will differ.

```plaintext
Successfully configured npm to use AWS CodeArtifact repository https://shipfast-111122223333.d.codeartifact.ap-south-1.amazonaws.com/npm/team-npm/
Login expires in 12 hours at 2026-11-30 22:41:09+05:30
$ npm config get registry
https://shipfast-111122223333.d.codeartifact.ap-south-1.amazonaws.com/npm/team-npm/
```

From now on `npm install` and `npm publish` go to `team-npm`. Internal packages are published there, and public ones are fetched once through `npm-store` and then served from the cache.

---

## 5. Container Images on Amazon ECR

For images, Yuvan created a private ECR repository with immutable tags and scanning, and a **pull through cache** rule for Docker Hub.

```bash
aws ecr create-repository --repository-name tracking-api --image-tag-mutability IMMUTABLE --image-scanning-configuration scanOnPush=true --region ap-south-1
aws ecr create-pull-through-cache-rule --ecr-repository-prefix docker-hub --upstream-registry-url registry-1.docker.io --credential-arn arn:aws:secretsmanager:ap-south-1:111122223333:secret:ecr-pullthroughcache/docker-hub-AbCdEf --region ap-south-1
```

*The pull through cache needs Docker Hub credentials saved in Secrets Manager under a name starting with ecr-pullthroughcache/.*

The first command returns the new repository. On a real account the output looks like this:

```plaintext
{
    "repository": {
        "repositoryArn": "arn:aws:ecr:ap-south-1:111122223333:repository/tracking-api",
        "registryId": "111122223333",
        "repositoryName": "tracking-api",
        "repositoryUri": "111122223333.dkr.ecr.ap-south-1.amazonaws.com/tracking-api",
        "createdAt": "2026-11-30T10:42:17.512000+05:30",
        "imageTagMutability": "IMMUTABLE",
        "imageScanningConfiguration": {
            "scanOnPush": true
        },
        "encryptionConfiguration": {
            "encryptionType": "AES256"
        }
    }
}
```

Dockerfiles now start with `FROM 111122223333.dkr.ecr.ap-south-1.amazonaws.com/docker-hub/library/node:22-alpine` instead of `FROM node:22-alpine`. ECR pulls the image from Docker Hub once with the company's login, then serves every runner from its cache, so the rate limit no longer matters.

Immutable tags mean a tag can never point at a different image. If a pipeline tries to push `v1.3.2` a second time, the push is refused:

```plaintext
tag invalid: The image tag 'v1.3.2' already exists in the 'tracking-api' repository and cannot be overwritten because the repository is immutable.
```

---

## 6. The Release Pipeline Using Both

Here is the release workflow for the tracking API. It runs when a version tag is pushed, installs dependencies through CodeArtifact, tests, and pushes an image tagged with that version to ECR.

```yaml
name: release-tracking-api
on:
  push:
    tags: ["v*"]

permissions:
  id-token: write
  contents: read

jobs:
  release:
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    env:
      IMAGE: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/tracking-api
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-release
          aws-region: ap-south-1
      - run: aws codeartifact login --tool npm --domain shipfast --domain-owner 111122223333 --repository team-npm
      - run: npm ci
      - run: npm test
      - uses: aws-actions/amazon-ecr-login@v2
      - name: Build and push image
        run: |
          docker build -t "$IMAGE:$GITHUB_REF_NAME" .
          docker push "$IMAGE:$GITHUB_REF_NAME"
```

*.github/workflows/release.yml. No long lived AWS keys: OIDC gives the job a short lived role.*

- **on: push: tags:** only a tag like `v1.4.0` creates a release artifact, so versions map one to one with Git tags.
- **npm ci:** installs exactly what `package-lock.json` lists, through the proxy, so a rebuild next year gets the same packages.
- **amazon-ecr-login:** logs Docker in to the account's ECR registry for this job only.
- **$GITHUB_REF_NAME:** is the tag name, so the image tag matches the Git tag exactly.

![Release flow in two rows. Top row, left to right: a tag v1.4.0 is pushed on main. npm ci installs through CodeArtifact. Tests pass with the same dependencies every time. Bottom row: in yellow, the image is pushed to ECR as immutable v1.4.0. Then a black final node, deploy pulls exactly v1.4.0.](../images/ci-cd-artifact-repositories/1796034152593-481625493.png)

*What gets tested is what gets stored, and what gets stored is what gets deployed.*

Give the release role permission to publish, and give deploy roles and developer laptops read only access. Add an ECR lifecycle policy that expires untagged images after a few days, so storage does not grow forever.

---

## 7. Yuvan's Week, Replayed Properly

1. **Proxy everything public:** npm through CodeArtifact, base images through the ECR pull through cache.
2. **Host everything internal:** internal npm packages in `team-npm`, service images in ECR.
3. **Make tags immutable:** no more `latest` in production manifests; every deploy names a version.
4. **Publish only from CI:** the release role can push, humans and deploy roles can only pull.
5. **Retire the S3 bucket:** old JARs are moved in with proper version numbers, then the bucket is locked.
6. **Clean up on a schedule:** lifecycle rules remove untagged images and old snapshots.

> 💡 **What changed**
> 
> Two months later Docker Hub limits hit the runners again, and nothing happened: every base image came from the ECR cache. The same week a bad release of tracking API needed a rollback. Yuvan set the image back to v1.3.2, the exact image that had run before, and the rollback took 4 minutes instead of 2 days.

---

## 8. Common Myths

**✅ Pros**

- Reality: an artifact repository versions, caches and controls access; a bucket does none of that by itself.
- Reality: even small teams hit public rate limits and outages, and a proxy fixes both.
- Reality: managed options like CodeArtifact, ECR and GitHub Packages need almost no maintenance.
- Reality: Git is built for text history; large binaries belong in a repository made for them.

**❌ Cons**

- Myth: an S3 bucket with good file names is the same as an artifact repository.
- Myth: only big companies need to proxy public registries.
- Myth: running an artifact repository needs a full time admin.
- Myth: build outputs can just be committed to Git.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | Nobody knows what runs, and rollback is guesswork | Deploy a version or digest from an immutable repository |
| Builds pulling straight from the internet | Rate limits and outages stop every pipeline | Route all pulls through a proxy repository |
| Giving everyone publish rights | A laptop build overwrites a real release | Only CI roles can publish; others read only |
| Long lived tokens in CI secrets | A leaked token gives lasting access | Use OIDC and short lived tokens |
| Never cleaning up | Storage bills grow every month | Lifecycle rules for untagged and old snapshot artifacts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an artifact repository? | Stores versioned build outputs and caches dependencies; single source for deploys |
| Hosted vs proxy vs group? | Own artifacts, cached public ones, one URL combining both |
| Name some tools. | Artifactory, Nexus, GitHub Packages, CodeArtifact, ECR, Artifact Registry, Harbor |
| Why proxy public registries? | Speed, rate limits, outages, and control over what enters builds |
| How do you make rollbacks reliable? | Immutable tags, deploy by version or digest, keep old releases |

#### A weak answer and a strong one

> An artifact repository is where we store our build files, like Nexus or JFrog.

> It is the single place for everything our builds produce and consume. We host internal npm packages in CodeArtifact, proxy public npm through it, and keep service images in ECR with immutable tags and a pull through cache for Docker Hub. Only the CI role can publish, using OIDC. Because tags never change, a rollback is just deploying the previous version, which took us four minutes during a real incident.

---

## 11. Try This Today

You need Docker on your laptop. Everything here is free and takes about 30 minutes.

```bash
docker run -d --name nexus -p 8081:8081 -v nexus-data:/nexus-data sonatype/nexus3
docker exec nexus cat /nexus-data/admin.password
npm config set registry http://localhost:8081/repository/npm-proxy/
npm install lodash
```

*Start Nexus, read the first admin password, point npm at a proxy repository and install a package through it.*

- **Start:** run the first command and wait two or three minutes, then open `http://localhost:8081`.
- **Log in:** as `admin` with the password from the second command, and set a new password.
- **Create a proxy:** add an *npm (proxy)* repository named `npm-proxy` with remote URL `https://registry.npmjs.org`.
- **Install:** run the last two commands in an empty folder, then browse `npm-proxy` in the UI and find lodash cached there.
- **Clean up:** run `npm config delete registry` so your laptop goes back to the public registry, then `docker rm -f nexus`.

---

## 12. Key Takeaways

- An artifact repository stores versioned build outputs and caches the public packages your builds use.
- Hosted repositories hold your own artifacts, proxies cache public ones, and a group gives one URL for both.
- Use a package repository for libraries and a container registry for images, with immutable tags.
- Publish only from CI with short lived credentials, and clean up old artifacts with lifecycle rules.
- With exact artifacts stored, a rollback is minutes of work instead of days of rebuilding.
- Next up is **Artifact Versioning**, which explains how to name and number these artifacts so every version is clear and traceable.
