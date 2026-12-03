int& getAvailableTicketCount() {
    static int availableTicketCount = 0;
    return availableTicketCount;
}

void setAvailableTicketCount(int count) {
    getAvailableTicketCount() = count;
}

int readAvailableTicketCount() {
    return getAvailableTicketCount();
}

void decrementAvailableTicketCount() {
    getAvailableTicketCount() -= 1;
}
