#include <cmath>

double round2(double n) {
    return std::floor(n * 100 + 0.5) / 100.0;
}
