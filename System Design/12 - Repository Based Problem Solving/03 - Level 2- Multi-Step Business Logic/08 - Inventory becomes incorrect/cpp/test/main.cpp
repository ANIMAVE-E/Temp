#include <iostream>
#include <string>
#include <map>
#include <vector>

void setStock(const std::string& productId, int qty);
int getStock(const std::string& productId);
int createOrderSvc(const std::string& productId, int qty);
bool cancelOrder(int orderId);

struct Op {
    std::string type;
    int label;
    std::string product;
    int qty;
};

bool runCase(std::vector<Op> script, const std::string& expectedProduct, int expectedQty) {
    std::map<int, int> orderIds;
    for (auto& op : script) {
        if (op.type == "SET") setStock(op.product, op.qty);
        if (op.type == "CREATE") orderIds[op.label] = createOrderSvc(op.product, op.qty);
        if (op.type == "CANCEL") cancelOrder(orderIds[op.label]);
    }
    return getStock(expectedProduct) == expectedQty;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({
        {"SET",0,"A",100}, {"CREATE",1,"A",30}, {"CREATE",2,"A",20}
    }, "A", 50);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({
        {"SET",0,"A",100}, {"CREATE",1,"A",30}, {"CREATE",2,"A",20}, {"CANCEL",1,"",0}
    }, "A", 80);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({
        {"SET",0,"C",200}, {"CREATE",1,"C",50}, {"CANCEL",1,"",0}, {"CREATE",2,"C",30}
    }, "C", 170);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
