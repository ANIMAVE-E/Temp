# Build a Health Report

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #293** · Full Access

Source: https://algorithmxlr8.io/solve-devops/service-health-report

## Task

Create `~/report.sh DIR`. DIR holds files named `<service>.status` containing `up` or `down`. Print `<service>: <state>` for each service sorted by name, then a final line `<up count>/<total> services up`. Exit with code 1 if any service is down, otherwise 0.

## Checks

Your answer passes when all of these are true:

- [ ] `report.sh` is executable
- [ ] The report lists each service and the summary
- [ ] It exits 1 when a service is down
- [ ] It exits 0 when everything is up

## Hints

<details><summary>Hint 1</summary>

`basename FILE .status` strips the suffix.

</details>

<details><summary>Hint 2</summary>

End with a test so the exit code reflects whether everything is up.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `status` · mode `755`
📄 `status/cache.status` · mode `644` · 5 bytes
📄 `status/api.status` · mode `644` · 3 bytes
📄 `status/web.status` · mode `644` · 3 bytes

## Try it

```bash
./lab.sh start service-health-report
```
