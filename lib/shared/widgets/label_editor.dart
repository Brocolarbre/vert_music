import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';

class LabelEditor extends StatefulWidget {
  final Future<bool> Function(String name, Color color) onConfirm;
  final VoidCallback onCancel;

  final String? name;
  final Color? color;

  final String? hint;

  const LabelEditor({
    super.key,
    required this.onConfirm,
    required this.onCancel,
    this.name,
    this.color,
    this.hint,
  });

  @override
  State<LabelEditor> createState() => _TagEditionState();
}

class _TagEditionState extends State<LabelEditor> {
  late TextEditingController _controller;
  late Color _color;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name ?? '');
    _color = widget.color ?? Colors.blue;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.color_lens),
          onPressed: () async {
            final selectedColor = await showDialog<Color>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(t.selectColor),
                content: SingleChildScrollView(
                  child: BlockPicker(
                    pickerColor: _color,
                    onColorChanged: (color) {
                      Navigator.of(context).pop(color);
                    },
                  ),
                ),
              ),
            );

            if (selectedColor == null || !mounted) return;

            setState(() {
              _color = selectedColor;
            });
          }
        ),
        Expanded(
          child: TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: widget.hint,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.check),
          iconSize: ApplicationDimensions.iconMedium,
          onPressed: _controller.text.isEmpty
            ? null
            : () async {
              final success = await widget.onConfirm(_controller.text, _color);

              if (!mounted || !success) return;

              setState(() {
                _controller.clear();
                _color = Colors.blue;
              });
            },
        ),
        IconButton(
          icon: const Icon(Icons.close),
          iconSize: ApplicationDimensions.iconMedium,
          onPressed: () {
            setState(() {
              widget.onCancel();

              _controller.clear();
              _color = Colors.blue;
            });
          },
        ),
      ]
    );
  }
}