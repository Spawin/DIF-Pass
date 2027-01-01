/// Case- and accent-insensitive "contains", so "helene" finds "Hélène".
bool matchesQuery(String text, String query) =>
    _fold(text).contains(_fold(query.trim()));

String _fold(String value) {
  const accented = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿ';
  const plain = 'aaaaaaceeeeiiiinooooouuuuyy';
  return value.toLowerCase().split('').map((c) {
    final i = accented.indexOf(c);
    return i < 0 ? c : plain[i];
  }).join();
}
