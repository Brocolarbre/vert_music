import 'package:flutter/material.dart';

class SelectionController<T> extends ChangeNotifier {
  final Set<T> _selectedItems = {};

  Set<T> get selectedItems => Set.unmodifiable(_selectedItems);
  bool get hasSelection => _selectedItems.isNotEmpty;
  int get selectedCount => _selectedItems.length;

  bool isSelected(T item) {
    return _selectedItems.contains(item);
  }

  void toggle(T item) {
    if (!_selectedItems.add(item)) {
      _selectedItems.remove(item);
    }

    notifyListeners();
  }

  void select(T item) {
    if (_selectedItems.add(item)) {
      notifyListeners();
    }
  }

  void deselect(T item) {
    if (_selectedItems.remove(item)) {
      notifyListeners();
    }
  }

  void clear() {
    if (_selectedItems.isEmpty) {
      return;
    }
    
    _selectedItems.clear();
    notifyListeners();
  }
}