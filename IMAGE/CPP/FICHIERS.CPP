// FICHIERS.CPP - ecrire et relire un fichier texte (fstream)
#include <iostream>
#include <fstream>
#include <string>

using namespace std;

int main()
{
    const char* nom = "NOTES.TXT";
    {
        ofstream f(nom);
        if (!f) {
            cerr << "Impossible de creer " << nom << endl;
            return 1;
        }
        f << "Liste de courses" << endl;
        f << "pommes 6" << endl;
        f << "pain 1" << endl;
        f << "lait 2" << endl;
    }                                   // le fichier est ferme ici

    ifstream g(nom);
    string titre;
    getline(g, titre);
    cout << titre << " :" << endl;
    string article;
    int quantite, total = 0;
    while (g >> article >> quantite) {
        cout << "  " << article << " x " << quantite << endl;
        total += quantite;
    }
    cout << "Total : " << total << " articles" << endl;
    g.close();

    // ajout en fin de fichier
    ofstream h(nom, ios::app);
    h << "oeufs 12" << endl;
    h.close();

    ifstream k(nom);
    int lignes = 0;
    string l;
    while (getline(k, l)) lignes++;
    cout << nom << " contient maintenant " << lignes << " lignes" << endl;
    return 0;
}
