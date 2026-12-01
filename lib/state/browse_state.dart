import 'package:flutter/foundation.dart';

/// Remembers the search text and sector filter on the Browse tab.
class BrowseState extends ChangeNotifier {
  String _query = '';
  String? _sector;

  String get query => _query;
  String? get sector => _sector;

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  /// Tapping the selected sector again clears it.
  void toggleSector(String s) {
    _sector = _sector == s ? null : s;
    notifyListeners();
  }
  void clearSector() {
    _sector = null;
    notifyListeners();
  }
}
