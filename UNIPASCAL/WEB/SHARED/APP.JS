// UniPascal - petites aides du navigateur
function upConfirm(msg) {
  return confirm(msg);
}

// Studio : regles des formulaires concus ("visible si", "obligatoire si") :
// les lignes portent data-vis / data-req = "Champ|op|valeur"
function upVal(f, name) {
  var e = f.elements['F_' + name];
  if (!e) return '';
  if (e.type == 'checkbox') return e.checked ? '1' : '0';
  return e.value;
}
function upTest(f, rule) {
  var p = rule.split('|'), a = upVal(f, p[0]), b = p.slice(2).join('|');
  if (p[1] == 'eq') return a == b;
  if (p[1] == 'ne') return a != b;
  if (p[1] == 'gt') return parseFloat(a.replace(',', '.')) > parseFloat(b.replace(',', '.'));
  if (p[1] == 'lt') return parseFloat(a.replace(',', '.')) < parseFloat(b.replace(',', '.'));
  if (p[1] == 'lk') return a.toUpperCase().indexOf(b.toUpperCase()) >= 0;
  return true;
}
function upRules() {
  if (!document.querySelectorAll) return;
  var rows = document.querySelectorAll('tr[data-vis], tr[data-req]');
  for (var i = 0; i < rows.length; i++) {
    var r = rows[i], f = r;
    while (f && f.tagName != 'FORM') f = f.parentNode;
    if (!f) continue;
    if (r.getAttribute('data-vis')) r.style.display = upTest(f, r.getAttribute('data-vis')) ? '' : 'none';
    if (r.getAttribute('data-req')) {
      var s = r.querySelector('span.req');
      if (s) s.style.display = upTest(f, r.getAttribute('data-req')) ? '' : 'none';
    }
  }
}
if (document.addEventListener) {
  document.addEventListener('change', upRules);
  document.addEventListener('DOMContentLoaded', upRules);
}
