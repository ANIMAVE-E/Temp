# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic.

withdraw(amount) must only reject a withdrawal when the balance is strictly less than the amount. A
withdrawal that exactly empties the account is valid. Fix withdraw() in services/walletService.cpp.
