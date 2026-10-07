import 'package:flutter/material.dart';

class SelectionController<T> extends ChangeNotifier {
  final Set<T> _selectedItems = {};

  Set<T> get selectedItems => Set.unmodifiable(_selectedItems);
  bool get hasSelection => _selectedItems.isNotEmpty;

  bool isItemSelected(T item) => _selectedItems.contains(item);

  void toggleSelection(T item) {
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
    _selectedItems.clear();
    notifyListeners();
  }
}