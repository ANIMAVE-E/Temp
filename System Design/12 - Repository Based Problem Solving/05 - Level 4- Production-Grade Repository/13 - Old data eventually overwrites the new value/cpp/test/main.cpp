#include <iostream>
#include <string>

struct ReadToken {
    std::string productId;
    bool hit;
    int value;
};

void resetProducts();
void writeToDatabase(const std::string& productId, int price);
std::string updatePrice(const std::string& productId, int newPrice);
int getPrice(const std::string& productId);
ReadToken startRead(const std::string& productId);
int commitRead(const ReadToken& token);

bool caseP1() {
    resetProducts();
    writeToDatabase("p1", 100);
    ReadToken token = startRead("p1");
    int value = commitRead(token);
    return value == 100 && getPrice("p1") == 100;
}

bool caseF1() {
    resetProducts();
    writeToDatabase("p1", 100);
    ReadToken token = startRead("p1");
    updatePrice("p1", 150);
    commitRead(token);
    int finalPrice = getPrice("p1");
    return finalPrice == 150;
}

bool caseF2() {
    resetProducts();
    writeToDatabase("p2", 200);
    ReadToken token = startRead("p2");
    updatePrice("p2", 999);
    commitRead(token);
    int finalPrice = getPrice("p2");
    return finalPrice == 999;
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
