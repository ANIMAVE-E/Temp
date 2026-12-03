# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic.

withdraw(svc, amount) must always compute against the CURRENT balance, not a value cached once when the
service was created. Fix withdraw() in services/walletService.cpp so a second withdrawal correctly
builds on the first one's result instead of ignoring it.
