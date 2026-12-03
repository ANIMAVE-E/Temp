int& getAvailableSeatCount() {
    static int availableSeatCount = 0;
    return availableSeatCount;
}

void setAvailableSeatCount(int count) {
    getAvailableSeatCount() = count;
}

int readAvailableSeatCount() {
    return getAvailableSeatCount();
}

void decrementAvailableSeatCount() {
    getAvailableSeatCount() -= 1;
}
