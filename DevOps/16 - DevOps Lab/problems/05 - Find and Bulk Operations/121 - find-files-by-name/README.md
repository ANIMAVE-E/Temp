# Find Files by Name

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #121** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-files-by-name

## Task

Every service under `~/services` may have a `config.yml` somewhere in its tree. List the path of every file named `config.yml`, relative to your home (for example `services/api/config.yml`), sorted, in `~/configs.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `configs.txt` lists the 3 `config.yml` files, sorted

## Hints

<details><summary>Hint 1</summary>

`find DIR -name NAME` searches the whole tree under DIR.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `services` · mode `755`
📁 `services/worker` · mode `755`
📁 `services/worker/conf` · mode `755`
📄 `services/worker/conf/config.yml` · mode `644` · 0 bytes
📁 `services/web` · mode `755`
📁 `services/web/deploy` · mode `755`
📁 `services/web/deploy/prod` · mode `755`
📄 `services/web/deploy/prod/config.yml` · mode `644` · 0 bytes
📄 `services/web/config.yaml` · mode `644` · 0 bytes
📁 `services/api` · mode `755`
📄 `services/api/config.yml` · mode `644` · 0 bytes
📁 `services/cron` · mode `755`
📄 `services/cron/settings.yml` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start find-files-by-name
```
