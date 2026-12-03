# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic.

withdraw(amount) must always compute against the CURRENT balance, not a value cached once when the
service was created. Fix src/services/WalletService.js so a second withdrawal correctly builds on the
first one's result instead of ignoring it.
