# Update a Version String in YAML Files

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #141** · Full Access

Source: https://algorithmxlr8.io/solve-devops/bump-version-in-yaml

## Task

Release `1.5.0` is out. Replace `1.4.2` with `1.5.0` in every `.yml` file under `~/charts`, at any depth. Files of other types must not change, even if they mention `1.4.2`.

## Checks

Your answer passes when all of these are true:

- [ ] No `.yml` file mentions `1.4.2` any more
- [ ] The `.yml` files now say `1.5.0`
- [ ] Other file types were not changed

## Hints

<details><summary>Hint 1</summary>

Combine `find -name '*.yml'` with `-exec sed -i ... {} +`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `charts` · mode `755`
📁 `charts/web` · mode `755`
📄 `charts/web/meta.json` · mode `644` · 14 bytes
📄 `charts/web/Chart.yml` · mode `644` · 15 bytes
📁 `charts/api` · mode `755`
📁 `charts/api/templates` · mode `755`
📄 `charts/api/templates/deploy.yml` · mode `644` · 22 bytes
📄 `charts/api/Chart.yml` · mode `644` · 15 bytes
📄 `charts/api/NOTES.txt` · mode `644` · 25 bytes

## Try it

```bash
./lab.sh start bump-version-in-yaml
```
