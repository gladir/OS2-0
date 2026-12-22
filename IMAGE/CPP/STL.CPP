// STL.CPP - conteneurs et algorithmes de la bibliotheque standard
#include <iostream>
#include <vector>
#include <map>
#include <set>
#include <list>
#include <algorithm>
#include <numeric>
#include <string>

using namespace std;

bool pair_(int x) { return x % 2 == 0; }

int main()
{
    // vector et algorithmes
    vector<int> v;
    for (int i = 0; i < 10; i++) v.push_back((i * 7) % 10);
    sort(v.begin(), v.end());
    cout << "Trie : ";
    for (size_t i = 0; i < v.size(); i++) cout << v[i] << " ";
    cout << endl;
    cout << "Somme : " << accumulate(v.begin(), v.end(), 0) << endl;
    cout << "Pairs : " << count_if(v.begin(), v.end(), pair_) << endl;
    reverse(v.begin(), v.end());
    cout << "Max : " << *max_element(v.begin(), v.end()) << ", premier : " << v.front() << endl;

    // map : compter les mots
    string texte[] = {"le", "chat", "voit", "le", "chien", "et", "le", "chat"};
    map<string, int> compte;
    for (int i = 0; i < 8; i++) compte[texte[i]]++;
    for (map<string, int>::iterator it = compte.begin(); it != compte.end(); ++it)
        cout << it->first << " : " << it->second << endl;

    // set : valeurs distinctes et triees
    set<int> s(v.begin(), v.end());
    s.insert(42);
    cout << "Ensemble (" << s.size() << ") : ";
    for (set<int>::iterator it = s.begin(); it != s.end(); ++it) cout << *it << " ";
    cout << endl;

    // list
    list<string> l;
    l.push_back("milieu");
    l.push_front("debut");
    l.push_back("fin");
    for (list<string>::iterator it = l.begin(); it != l.end(); ++it) cout << "[" << *it << "]";
    cout << endl;

    // C++11 : auto, boucle sur un intervalle, lambda
    vector<int> carres(5);
    iota(carres.begin(), carres.end(), 1);
    transform(carres.begin(), carres.end(), carres.begin(), [](int x) { return x * x; });
    for (auto x : carres) cout << x << " ";
    cout << endl;
    return 0;
}
