import 'package:flutter/material.dart';

class TabPopScope extends StatelessWidget {
  final int? tabIndex;
  final bool canPop;
  final VoidCallback onBack;
  final Widget child;

  const TabPopScope({
    super.key,
    this.tabIndex,
    required this.canPop,
    required this.onBack,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final controller = tabIndex == null ? null : DefaultTabController.maybeOf(context);
    if (controller == null) return _scope(isActive: true);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _scope(isActive: controller.index == tabIndex),
    );
  }

  Widget _scope({required bool isActive}) {
    return PopScope(
      canPop: !isActive || canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isActive) onBack();
      },
      child: child,
    );
  }
}