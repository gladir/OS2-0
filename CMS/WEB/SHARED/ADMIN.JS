/* CMS OS2-Zero - barre d'outils de l'editeur (POST.PSP) : insere des
   balises autour de la selection de la zone de texte "content". */
function edBox() { return document.getElementById('content'); }
function edWrap(a, b) {
  var t = edBox();
  if (!t) return;
  var s = t.selectionStart, e = t.selectionEnd;
  if (typeof s != 'number') { t.value = t.value + a + b; return; }
  var v = t.value;
  t.value = v.substring(0, s) + a + v.substring(s, e) + b + v.substring(e);
  t.focus();
  t.selectionStart = s + a.length;
  t.selectionEnd = e + a.length;
}
function edTag(n) { edWrap('<' + n + '>', '</' + n + '>'); }
function edLink() {
  var u = prompt('Adresse du lien :', 'http://');
  if (u) edWrap('<a href="' + u + '">', '</a>');
}
function edList() { edWrap('<ul>\n<li>', '</li>\n</ul>'); }
function edMore() { edWrap('\n\n<!--suite-->\n\n', ''); }
function edPreview() {
  var p = document.getElementById('preview');
  var t = edBox();
  if (!p || !t) return;
  if (p.style.display == 'none') {
    var h = t.value.split('\n\n').join('</p><p>');
    p.innerHTML = '<p>' + h + '</p>';
    p.style.display = 'block';
  } else p.style.display = 'none';
}
