#include <string>
#include <map>
double round2(double n);

static std::map<std::string, double> RATES = {
    {"US", 0.08}, {"EU", 0.20}, {"IN", 0.18}, {"UK", 0.20}, {"CA", 0.13}, {"AU", 0.10}, {"NONE", 0.0}
};

double calculateTax(double amount, std::string region) {
    double rate = RATES.count(region) ? RATES[region] : 0.0;
    return round2(amount * rate);
}
