// VECTEUR.CPP - surcharge d'operateurs : un vecteur 2D et des fractions
#include <iostream>

using namespace std;

class Vecteur {
public:
    Vecteur(double x = 0, double y = 0) : x(x), y(y) {}
    Vecteur operator+(const Vecteur& v) const { return Vecteur(x + v.x, y + v.y); }
    Vecteur operator-(const Vecteur& v) const { return Vecteur(x - v.x, y - v.y); }
    Vecteur operator*(double k) const { return Vecteur(x * k, y * k); }
    double operator*(const Vecteur& v) const { return x * v.x + y * v.y; }   // produit scalaire
    Vecteur& operator+=(const Vecteur& v) { x += v.x; y += v.y; return *this; }
    bool operator==(const Vecteur& v) const { return x == v.x && y == v.y; }
    friend ostream& operator<<(ostream& o, const Vecteur& v) { return o << "(" << v.x << ", " << v.y << ")"; }
private:
    double x, y;
};

Vecteur operator*(double k, const Vecteur& v) { return v * k; }

class Fraction {
public:
    Fraction(int n = 0, int d = 1) : num(n), den(d) { reduire(); }
    Fraction operator+(const Fraction& f) const { return Fraction(num * f.den + f.num * den, den * f.den); }
    Fraction operator*(const Fraction& f) const { return Fraction(num * f.num, den * f.den); }
    bool operator<(const Fraction& f) const { return num * f.den < f.num * den; }
    operator double() const { return (double)num / den; }
    friend ostream& operator<<(ostream& o, const Fraction& f) { return o << f.num << "/" << f.den; }
private:
    int num, den;
    static int pgcd(int a, int b) { return b == 0 ? a : pgcd(b, a % b); }
    void reduire()
    {
        if (den < 0) { num = -num; den = -den; }
        int g = pgcd(num < 0 ? -num : num, den);
        if (g > 1) { num /= g; den /= g; }
    }
};

int main()
{
    Vecteur a(1, 2), b(3, -1);
    cout << "a = " << a << ", b = " << b << endl;
    cout << "a + b = " << a + b << endl;
    cout << "a - b = " << a - b << endl;
    cout << "2 * a = " << 2 * a << endl;
    cout << "a . b = " << a * b << endl;
    a += b;
    cout << "a += b : " << a << (a == Vecteur(4, 1) ? " (correct)" : "") << endl;

    Fraction f(1, 2), g(1, 3);
    cout << f << " + " << g << " = " << f + g << endl;
    cout << f << " * " << g << " = " << f * g << endl;
    cout << g << (g < f ? " < " : " >= ") << f << endl;
    cout << "en decimal : " << (double)(f + g) << endl;
    return 0;
}
