# MySQL Database Basics

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Service Control, Server Connection, Database Lifecycle, User Accounts, Privileges, Authentication |
| Lab page | [https://labex.io/labs/database-persistence-641224](https://labex.io/labs/database-persistence-641224) |

> In this challenge, you will provision a MariaDB database server, manage users and permissions, and verify data persistence.

## Steps

1. Introduction
2. MySQL Database Basics *(checked)*
3. Summary

---

## 1. Introduction

Welcome to **Project: Hybrid Infrastructure Deployment**.

#### Phase 2: Database Persistence

With the web tier containerized in Phase 1, the next priority is data storage. GlobalTech needs a centralized, reliable database server for its upcoming applications.

Your task is to install the MariaDB database server on the host system (simulating a dedicated database node). You must create a specific database for the application, provision a dedicated user with limited privileges, and prove you can manage the service.

**Goals:**

1. **Install** and configure the MariaDB server.
2. **Create** a dedicated database for the application.
3. **Secure** access by creating a user with specific privileges.

Security and proper access control are paramount.

## 2. MySQL Database Basics

You need to set up the data persistence layer. This involves installing MariaDB, creating a dedicated database for the application, and securing it with a specific user account.

### Tasks

Install `mariadb-server`, start the database service, create the `globaltech_data` database, create `app_user@localhost` with the password `securepass`, grant that user full privileges on `globaltech_data`, and flush privileges.

### Requirements

- **Package**: `mariadb-server` installed.
- **Service**: `mariadb` (or `mysql`) service active.
- **Database**: `globaltech_data` exists.
- **User**: `app_user@localhost` exists.
- **Password**: `securepass`.
- **Permissions**: `app_user` has full access to `globaltech_data` but *should not* have access to other system databases.

### Examples

Verifying the user and database:

```bash
mysql -u app_user -psecurepass -e "SHOW DATABASES;"
## Output should include globaltech_data
```

### Hints

<details>
<summary>Hint: SQL tasks</summary>

This challenge has four SQL actions in order: create the database, create the user, grant privileges on that one database, and flush privileges so the changes are active.

</details>

*This step is checked by the lab.*

## 3. Summary

Mission accomplished. You have successfully:

1. Provisioned the data persistence layer using MariaDB.
2. Secured the database with user-specific privileges.
3. Verified connectivity and access control.

The data layer is now ready. In the next phase, you will implement a **Reverse Proxy** to manage traffic between the outside world and your internal services.

