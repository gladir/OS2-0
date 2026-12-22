// PILE.CPP - un template de classe : une pile de taille quelconque
#include <iostream>
#include <string>
#include <stdexcept>

using namespace std;

template <class T>
class Pile {
public:
    Pile() : elems(0), nb(0), cap(0) {}
    ~Pile() { delete[] elems; }
    void empiler(const T& v)
    {
        if (nb == cap) {                       // agrandir le tableau
            int nc = cap ? cap * 2 : 4;
            T* t = new T[nc];
            for (int i = 0; i < nb; i++) t[i] = elems[i];
            delete[] elems;
            elems = t;
            cap = nc;
        }
        elems[nb++] = v;
    }
    T depiler()
    {
        if (nb == 0) throw underflow_error("pile vide");
        return elems[--nb];
    }
    bool vide() const { return nb == 0; }
    int taille() const { return nb; }
private:
    T* elems;
    int nb, cap;
};

int main()
{
    Pile<int> p;
    for (int i = 1; i <= 10; i++) p.empiler(i * i);
    cout << "Pile d'entiers : " << p.taille() << " elements" << endl;
    while (!p.vide()) cout << p.depiler() << " ";
    cout << endl;

    Pile<string> mots;
    mots.empiler("premier");
    mots.empiler("deuxieme");
    mots.empiler("troisieme");
    while (!mots.vide()) cout << mots.depiler() << endl;

    try {
        mots.depiler();
    } catch (const exception& e) {
        cout << "Erreur : " << e.what() << endl;
    }
    return 0;
}
