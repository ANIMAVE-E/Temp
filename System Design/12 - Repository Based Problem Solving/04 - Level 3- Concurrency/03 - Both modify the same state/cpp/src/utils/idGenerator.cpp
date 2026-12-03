int& nextIdCounter() {
    static int next;
    return next;
}

void resetIdGenerator() {
    nextIdCounter() = 1;
}

int nextId() {
    int val = nextIdCounter();
    nextIdCounter() = val + 1;
    return val;
}
