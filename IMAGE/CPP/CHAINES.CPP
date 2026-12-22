// CHAINES.CPP - std::string et flux sur chaines (stringstream)
#include <iostream>
#include <sstream>
#include <string>
#include <iomanip>

using namespace std;

int main()
{
    string s = "Bonjour";
    s += ", OS2-Zero";
    cout << s << " (" << s.length() << " caracteres)" << endl;
    cout << "Sous-chaine : " << s.substr(9, 3) << endl;
    cout << "Position de 'Zero' : " << s.find("Zero") << endl;
    s.replace(0, 7, "Salut");
    cout << s << endl;

    // majuscules
    string m = s;
    for (size_t i = 0; i < m.size(); i++) m[i] = toupper(m[i]);
    cout << m << endl;

    // comparaison
    string a = "abricot", b = "banane";
    cout << a << (a < b ? " < " : " >= ") << b << endl;

    // ecrire dans une chaine
    ostringstream os;
    os << "pi = " << fixed << setprecision(4) << 3.14159265 << ", n = " << setw(5) << setfill('0') << 42;
    cout << os.str() << endl;

    // lire dans une chaine
    istringstream is("12 34.5 mot");
    int n;
    double d;
    string w;
    is >> n >> d >> w;
    cout << "Lu : " << n << " / " << d << " / " << w << endl;

    // decouper une ligne
    istringstream ligne("un,deux,trois");
    string champ;
    while (getline(ligne, champ, ','))
        cout << "champ : " << champ << endl;

    // conversions
    cout << to_string(123) + "!" << " " << stoi("456") + 1 << endl;
    return 0;
}
