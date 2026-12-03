int& getStockRef() {
    static int stock = 0;
    return stock;
}

void setInitialStock(int stock) {
    getStockRef() = stock;
}

int getStock() {
    return getStockRef();
}

void decrementStock(int quantity) {
    getStockRef() -= quantity;
}
