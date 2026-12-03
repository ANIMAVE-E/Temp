int& getBalanceRef() {
    static int balance = 0;
    return balance;
}

void setInitialBalance(int balance) {
    getBalanceRef() = balance;
}

int getBalance() {
    return getBalanceRef();
}

void setBalance(int balance) {
    getBalanceRef() = balance;
}
