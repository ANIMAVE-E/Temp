# Resource Locks

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-resource-locks

Yuvan was a platform engineer at an edtech company in Hyderabad that ran online exams for about 2.3 lakh students. Test environments piled up fast, so every Friday a cleanup script deleted resource groups whose names started with `rg-exam-test`. One Friday a teammate "improved" the filter to `rg-exam` so it would also catch older names. At 7:40 PM the script deleted `rg-exam-prod`, with its PostgreSQL server, results storage account and App Service inside.

The script ran under a service principal with Owner rights, so Azure did exactly what it was told. Results for 48,000 students who had written a mock test that afternoon vanished from the site, and getting the database back took 6 hours and 20 minutes and a support ticket. In the review, the CTO asked Yuvan a simple question: "Why was it even possible to delete production with one command?" The fix that came out of that review takes about ten seconds to apply.

![Map of this topic. A black header node labelled Resource Locks points to a dashed box with six parts. Two lock levels, CanNotDelete and ReadOnly, in yellow. Scope and inheritance, from subscription down to resource, in yellow. Hands on CLI, create, list and delete. Control plane only, surprises and gotchas. Locks as code, Terraform and roles. And interview questions, what they really ask, in grey.](../images/azure-resource-locks/1796034168506-220410575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Lock Is

> 💡 **In one line**
> 
> A resource lock is a setting on a subscription, resource group or resource that blocks delete or change operations through Azure Resource Manager for everyone, including Owners, until someone deliberately removes the lock.

Azure RBAC answers *who* may do something. A lock adds a second question: *should anyone be doing this right now?* Even a Global Administrator with Owner on the subscription is stopped by a lock. To get past it, a person with lock permissions must remove the lock first, which turns an accident into a deliberate, visible two step action.

Locks are a native Azure Resource Manager feature, so they are free and work the same in the portal, Azure CLI, PowerShell, ARM templates, Bicep and Terraform. In the portal you find them under **Settings, Locks** on any subscription, resource group or resource.

---

## 2. The Two Lock Levels

|  | CanNotDelete | ReadOnly |
|---|---|---|
| Portal name | Delete | Read-only |
| Read the resource | Allowed | Allowed |
| Change settings, scale, tag | Allowed | Blocked |
| Delete the resource | Blocked | Blocked |
| POST actions such as listing keys or restarting | Allowed | Blocked |
| Typical use | Production databases, vaults, networks | Frozen config, legal hold style cases |

Most teams use CanNotDelete on almost everything important and ReadOnly rarely, because ReadOnly blocks far more than people expect. More on that in section 5.

---

## 3. Scope and Inheritance

A lock applies to the scope it is placed on and everything below it. A lock on a resource group protects every resource inside, including resources created after the lock. If several locks apply, the most restrictive one wins.

![Inheritance diagram from top to bottom. The subscription has no lock. Below it, the resource group rg-exam-prod has a CanNotDelete lock, in yellow. The resource group points to three resources in a row: a PostgreSQL server that inherits CanNotDelete, a storage account with its own ReadOnly lock shown in black, and an App Service that inherits CanNotDelete.](../images/azure-resource-locks/1796034169365-68106734.png)

*Locks flow down from the scope they are set on. The storage account ends up ReadOnly because the most restrictive lock wins.*

- **Subscription lock:** protects every resource group in it, but does not stop the subscription itself from being cancelled.
- **Resource group lock:** the most common choice. The group and everything in it cannot be deleted.
- **Resource lock:** for one critical item, such as a Key Vault or a Recovery Services vault in a shared group.

---

## 4. Creating and Managing Locks With Azure CLI

Yuvan started with the resource group that was deleted and the storage account holding final results.

```bash
az lock create --name lock-exam-prod --resource-group rg-exam-prod --lock-type CanNotDelete --notes "Production exams. Ask the platform team before removing."

az lock create --name lock-results-ro --resource-group rg-exam-prod --resource stexamresults --resource-type Microsoft.Storage/storageAccounts --lock-type ReadOnly
```

*A delete lock on the whole group, and a ReadOnly lock on one storage account. Leaving out --resource-group creates a lock at subscription scope.*

```bash
az lock list --resource-group rg-exam-prod --query "[].{name:name, level:level, notes:notes}" --output table
```

```plaintext
Name             Level         Notes
---------------  ------------  -------------------------------------------------------
lock-exam-prod   CanNotDelete  Production exams. Ask the platform team before removing.
lock-results-ro  ReadOnly
```

That output is from Azure Cloud Shell; your names will differ. Now the same cleanup script fails safely:

```bash
az group delete --name rg-exam-prod --yes
```

```plaintext
(ScopeLocked) The scope '/subscriptions/6c1e8f2a-0d4b-4c71-9a55-2f7b3e9d1a08/resourcegroups/rg-exam-prod' cannot perform delete operation because following scope(s) are locked: '/subscriptions/6c1e8f2a-0d4b-4c71-9a55-2f7b3e9d1a08/resourceGroups/rg-exam-prod'. Please remove the lock and try again.
Code: ScopeLocked
```

![Request flow in two rows. First row, left to right: the script runs az group delete. Resource Manager receives the request. The RBAC check sees Owner, so it is allowed. An arrow goes down to the second row: the lock check finds the scope is locked, in yellow. The request is rejected with a ScopeLocked error, in black.](../images/azure-resource-locks/1796034170119-872638101.png)

*RBAC says the caller may delete. The lock still says no.*

Removing a lock is one command, which is the point: it has to be a conscious step that shows up in the Activity Log.

```bash
az lock delete --name lock-exam-prod --resource-group rg-exam-prod
```

---

## 5. Control Plane Only, and the Surprises

Locks only guard Azure Resource Manager operations, the *control plane*. Anything that talks directly to the service, the *data plane*, is not blocked. This catches people in both directions.

| Situation | What actually happens |
|---|---|
| CanNotDelete on a storage account | The account cannot be deleted, but blobs inside can still be deleted |
| Lock on an Azure SQL or PostgreSQL server | Server cannot be deleted through Azure, but DROP TABLE still works |
| ReadOnly on a storage account | Listing access keys is blocked because it is a POST, so key based apps can break |
| ReadOnly on a group with VMs | Nobody can start, stop or restart those VMs |
| CanNotDelete on a group used by Azure Backup | Old restore point collections cannot be cleaned up and backups can start failing |
| CanNotDelete on a busy resource group | Old deployment history cannot be auto deleted, so deployments may hit the history limit |

> **Note**
> 
> A lock is not a backup and not data protection. For data, you still need soft delete, backups, point in time restore and least privilege on data plane access.

---

## 6. Who Can Create and Remove Locks

Managing locks needs `Microsoft.Authorization/locks/*`. The built in **Owner** and **User Access Administrator** roles have it. **Contributor** does not, so a Contributor can be fully productive but can neither remove a lock nor add one. Yuvan created a small custom role for the two platform leads instead of handing out Owner.

```json
{
  "Name": "Lock Manager",
  "IsCustom": true,
  "Description": "Can create, view and remove management locks.",
  "Actions": [
    "Microsoft.Authorization/locks/*",
    "Microsoft.Resources/subscriptions/resourceGroups/read"
  ],
  "NotActions": [],
  "AssignableScopes": [
    "/subscriptions/6c1e8f2a-0d4b-4c71-9a55-2f7b3e9d1a08"
  ]
}
```

*lock-manager.json, created with az role definition create --role-definition @lock-manager.json*

The deployment pipeline's service principal was then moved from Owner to Contributor, so automation can no longer remove locks by itself.

---

## 7. Locks as Code

Locks clicked in the portal get forgotten. Yuvan put them next to the resources in Terraform, using the azurerm provider's management lock resource.

```hcl
resource "azurerm_resource_group" "exam_prod" {
  name     = "rg-exam-prod"
  location = "centralindia"
}

resource "azurerm_management_lock" "exam_prod" {
  name       = "lock-exam-prod"
  scope      = azurerm_resource_group.exam_prod.id
  lock_level = "CanNotDelete"
  notes      = "Production exam platform. Remove only through a reviewed change."
}
```

*The lock scope can be a subscription, resource group or resource ID. lock_level takes CanNotDelete or ReadOnly.*

Because the lock lives in the same state, `terraform destroy` on this stack would remove the lock first and then the group, so protect the pipeline that runs destroy as well. For stronger guardrails, Azure Policy with a deployIfNotExists effect can add a lock to every resource group that has a production tag, and Bicep deployment stacks offer deny settings that block changes to managed resources.

#### Rolling locks out safely

1. List production subscriptions and resource groups, and mark which ones hold state (databases, vaults, storage, networks).
2. Add CanNotDelete locks to those groups in code, with notes that say who owns them.
3. Check for side effects: Azure Backup groups, deployment history, AKS managed node groups.
4. Use ReadOnly only where you have tested every operation the workload needs.
5. Remove Owner from automation identities and give lock rights only to a small group.
6. Alert on `Microsoft.Authorization/locks/delete` in the Activity Log.

#### Knowing when a lock disappears

A lock only helps if someone notices when it is removed. Every lock change is an Administrative event in the Activity Log, so an activity log alert can page the platform channel within minutes.

```bash
az monitor activity-log alert create --name alert-lock-deleted --resource-group rg-platform --scope /subscriptions/6c1e8f2a-0d4b-4c71-9a55-2f7b3e9d1a08 --condition "category=Administrative and operationName=Microsoft.Authorization/locks/delete" --action-group ag-platform-oncall
```

*Fires whenever any lock in the subscription is deleted and notifies the on call action group.*

Yuvan also added a weekly report that compares the list of production resource groups with `az lock list` output, so a new group created without a lock shows up on Monday morning instead of during the next accident.

> 💡 **Back to Friday**
> 
> Three weeks later, the old cleanup filter came back in an unrelated branch. This time the job log showed ScopeLocked for rg-exam-prod, the test groups were deleted as intended, and the only cost was a five minute fix to the script. No student noticed anything.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: locks stop Owners too, until someone with lock rights removes them.
- Reality: locks block management operations only; data inside can still be deleted.
- Reality: CanNotDelete still allows changes, so a bad setting can still break things.
- Reality: a lock on a resource group covers resources created later as well.

**❌ Cons**

- Myth: if RBAC is set up well, locks are not needed.
- Myth: a locked database means the data is safe.
- Myth: CanNotDelete freezes the resource completely.
- Myth: you must lock every resource one by one.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| ReadOnly on a whole production group | VMs cannot restart, keys cannot be listed, deployments fail | Use CanNotDelete by default and test ReadOnly first |
| Giving automation Owner | A script can remove the lock and then delete | Run pipelines as Contributor |
| Locks only in the portal | New environments are created without them | Define locks in Terraform or Bicep next to resources |
| Locking the Azure Backup restore point group | Backups start failing after the restore point limit | Leave service managed groups unlocked |
| No notes on locks | People remove locks they do not understand | Write the owner and reason in the notes |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the two lock types? | CanNotDelete blocks delete, ReadOnly blocks delete and change, including POST actions |
| Does a lock stop an Owner? | Yes, Owner must remove the lock first; lock rights come from locks/* permissions |
| How does inheritance work? | Locks apply to child scopes, including new resources; most restrictive wins |
| Does a lock protect data? | No, control plane only; data plane deletes still work |
| Any side effects you have seen? | ReadOnly blocking listKeys or VM restarts, Backup restore point cleanup |

#### A weak answer and a strong one

> Locks stop people from deleting resources. We put them on production.

> Azure has CanNotDelete and ReadOnly locks at subscription, group or resource scope, and they flow down to children. They stop even Owners, so we keep CanNotDelete on stateful production groups in Terraform, run pipelines as Contributor, and alert when a lock is deleted. They only cover the control plane, so for data we still rely on backups and soft delete. We avoid ReadOnly on groups with VMs because it blocks restarts.

---

## 10. Try This Today

Free with any Azure subscription, because locks and resource groups cost nothing. Use Cloud Shell.

- **Create:** a resource group `rg-lock-lab` and an empty storage account inside it.
- **Lock it:** add a CanNotDelete lock on the group and try `az group delete`. Read the ScopeLocked error.
- **Go stricter:** add a ReadOnly lock on the storage account and run `az storage account keys list`. Notice it fails.
- **Check data plane:** remove ReadOnly, keep CanNotDelete, upload and delete a blob. It works, which proves locks are control plane only.
- **Clean up:** delete the locks with `az lock delete`, then the group.

---

## 11. Key Takeaways

- A lock blocks delete (CanNotDelete) or delete and change (ReadOnly) for everyone, including Owners.
- Locks inherit down from subscription to group to resource, and the most restrictive one wins.
- They guard only control plane operations, so they are not a replacement for backups.
- ReadOnly has real side effects; CanNotDelete on stateful production groups is the safe default.
- Keep locks in code, run pipelines as Contributor and alert on lock deletion.
- Next up is **Tags**, which shows how to label every resource with owner, environment and cost centre so you can report, govern and automate across a whole estate.
