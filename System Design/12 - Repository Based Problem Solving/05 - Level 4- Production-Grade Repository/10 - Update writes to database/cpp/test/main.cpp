#include <iostream>
#include <string>

void resetProducts();
void writeToDatabase(const std::string& productId, int price);
std::string updatePrice(const std::string& productId, int newPrice);
bool getPrice(const std::string& productId, int& out);

bool caseP1() {
    resetProducts();
    writeToDatabase("p1", 100);
    std::string updateResult = updatePrice("p1", 150);
    int price;
    bool found = getPrice("p1", price);
    return found && updateResult == "UPDATED" && price == 150;
}

bool caseF1() {
    resetProducts();
    writeToDatabase("p1", 100);
    int price;
    getPrice("p1", price);
    updatePrice("p1", 150);
    bool found = getPrice("p1", price);
    return found && price == 150;
}

bool caseF2() {
    resetProducts();
    writeToDatabase("p2", 200);
    int price;
    getPrice("p2", price);
    getPrice("p2", price);
    updatePrice("p2", 999);
    bool found = getPrice("p2", price);
    return found && price == 999;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = caseP1();
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = caseF1();
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = caseF2();
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
