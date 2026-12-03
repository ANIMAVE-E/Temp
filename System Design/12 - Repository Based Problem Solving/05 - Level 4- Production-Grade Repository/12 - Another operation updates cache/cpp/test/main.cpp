#include <iostream>
#include <string>

void resetProducts();
void writeToDatabase(const std::string& productId, int price);
bool readFromDatabase(const std::string& productId, int& out);
void evictFromCache(const std::string& productId);
int getPrice(const std::string& productId);
int applyDiscount(const std::string& productId, int discountPercent);

bool caseP1() {
    resetProducts();
    writeToDatabase("p1", 100);
    int discounted = applyDiscount("p1", 10);
    int price = getPrice("p1");
    return discounted == 90 && price == 90;
}

bool caseF1() {
    resetProducts();
    writeToDatabase("p1", 100);
    applyDiscount("p1", 10);
    int dbPrice;
    bool found = readFromDatabase("p1", dbPrice);
    return found && dbPrice == 90;
}

bool caseF2() {
    resetProducts();
    writeToDatabase("p2", 200);
    applyDiscount("p2", 50);
    evictFromCache("p2");
    int price = getPrice("p2");
    return price == 100;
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
