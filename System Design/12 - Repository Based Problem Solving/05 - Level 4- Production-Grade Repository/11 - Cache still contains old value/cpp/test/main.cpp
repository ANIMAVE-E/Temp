#include <iostream>
#include <string>

void resetProducts();
void writeToDatabase(const std::string& productId, int price);
std::string deleteProduct(const std::string& productId);
bool getPrice(const std::string& productId, int& out);

bool caseP1() {
    resetProducts();
    writeToDatabase("p1", 100);
    std::string deleteResult = deleteProduct("p1");
    int price;
    bool found = getPrice("p1", price);
    return !found && deleteResult == "DELETED";
}

bool caseF1() {
    resetProducts();
    writeToDatabase("p1", 100);
    int price;
    getPrice("p1", price);
    deleteProduct("p1");
    bool found = getPrice("p1", price);
    return !found;
}

bool caseF2() {
    resetProducts();
    writeToDatabase("p2", 200);
    int price;
    getPrice("p2", price);
    getPrice("p2", price);
    deleteProduct("p2");
    bool found = getPrice("p2", price);
    return !found;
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
