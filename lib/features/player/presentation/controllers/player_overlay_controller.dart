import 'package:flutter/material.dart';

class PlayerOverlayController extends ChangeNotifier {
  bool _isExpanded = false;

  bool get isExpanded => _isExpanded;

  void expand() {
    if (_isExpanded) return;

    _isExpanded = true;
    notifyListeners();
  }

  void collapse() {
    if (!_isExpanded) return;

    _isExpanded = false;
    notifyListeners();
  }
}