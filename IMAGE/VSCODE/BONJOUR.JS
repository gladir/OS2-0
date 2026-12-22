// BONJOUR.JS - exemple JavaScript (NODE) du projet de Vitrine Studio Code
// Ctrl+F5 : executer avec NODE dans le terminal

function carre(n) {
    return n * n;
}

console.log("Bonjour de Vitrine Studio Code (JavaScript) !");
for (let i = 1; i <= 5; i++) {
    console.log(`Le carre de ${i} est ${carre(i)}`);
}
