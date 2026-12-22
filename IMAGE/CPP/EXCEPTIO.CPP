// EXCEPTIO.CPP - exceptions : try, throw, catch, classes derivees
#include <iostream>
#include <stdexcept>
#include <string>

using namespace std;

class ErreurCompte : public runtime_error {
public:
    ErreurCompte(const string& m, double s) : runtime_error(m), solde(s) {}
    double solde;
};

class Compte {
public:
    Compte(double s) : solde(s) {}
    void retirer(double m)
    {
        if (m <= 0) throw invalid_argument("montant negatif ou nul");
        if (m > solde) throw ErreurCompte("solde insuffisant", solde);
        solde -= m;
    }
    double getSolde() const { return solde; }
private:
    double solde;
};

// objet dont le destructeur montre le deroulement de la pile
struct Trace {
    Trace(const char* n) : nom(n) { cout << "  entree dans " << nom << endl; }
    ~Trace() { cout << "  sortie de " << nom << endl; }
    const char* nom;
};

int division(int a, int b)
{
    Trace t("division");
    if (b == 0) throw 0;
    return a / b;
}

int main()
{
    Compte c(100);
    double montants[] = {30, -5, 200, 50};
    for (int i = 0; i < 4; i++) {
        try {
            c.retirer(montants[i]);
            cout << "Retrait de " << montants[i] << " : solde " << c.getSolde() << endl;
        } catch (ErreurCompte& e) {
            cout << "Refus : " << e.what() << " (solde " << e.solde << ")" << endl;
        } catch (exception& e) {
            cout << "Erreur : " << e.what() << endl;
        }
    }
    try {
        cout << division(10, 2) << endl;
        cout << division(1, 0) << endl;
    } catch (int) {
        cout << "Division par zero interceptee" << endl;
    }
    try {
        throw string("une chaine");
    } catch (...) {
        cout << "Exception quelconque interceptee" << endl;
    }
    return 0;
}
