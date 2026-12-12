import 'package:flutter/foundation.dart';

/// The selected bottom-navigation tab. Lets screens jump between tabs
/// (e.g. tapping a search result opens the Now tab).
class NavProvider extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void goTo(int i) {
    if (i == _index) return;
    _index = i;
    notifyListeners();
  }
}
