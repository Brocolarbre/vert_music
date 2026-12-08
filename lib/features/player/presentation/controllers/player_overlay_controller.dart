import 'package:flutter/material.dart';

class PlayerOverlayController extends ChangeNotifier {
  bool _isExpanded = false;
   bool _isVisible = false;

  bool get isExpanded => _isExpanded;
  bool get isVisible => _isVisible;

  void show() {
    if (_isVisible) return;

    _isVisible = true;
    notifyListeners();
  }

  void hide() {
    if (!_isVisible) return;

    _isVisible = false;
    _isExpanded = false;
    notifyListeners();
  }

  void expand() {
    if (!_isVisible || _isExpanded) return;

    _isExpanded = true;
    notifyListeners();
  }

  void collapse() {
    if (!_isExpanded) return;

    _isExpanded = false;
    notifyListeners();
  }
}