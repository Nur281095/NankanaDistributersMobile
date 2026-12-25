import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/error_presenter.dart';
import '../../../core/widgets/media/app_image.dart';
import '../models/home_models.dart';

class HomeOrderEditor extends StatefulWidget {
  const HomeOrderEditor({
    super.key,
    required this.section,
    required this.onSave,
  });

  final HomeSection section;
  final Future<void> Function(List<int>? itemIds) onSave;

  @override
  State<HomeOrderEditor> createState() => _HomeOrderEditorState();
}

class _HomeOrderEditorState extends State<HomeOrderEditor> {
  late final List<({int id, String label, String image})> _items = [
    for (final product in widget.section.products)
      (
        id: int.parse(product.id),
        label: product.name,
        image: product.imageAsset,
      ),
    for (final slide in widget.section.slides)
      (id: slide.id!, label: slide.title ?? '', image: slide.imageAsset),
  ];
  late final List<int> _original = _items.map((item) => item.id).toList();

  bool _saving = false;
  bool _stale = false;
  String? _error;

  List<int> get _order => _items.map((item) => item.id).toList();

  void _move(int from, int to) {
    if (_saving || _stale) return;
    setState(() {
      _items.insert(to, _items.removeAt(from));
      _error = null;
    });
  }

  Future<void> _save(List<int>? ids) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(ids);
      if (mounted) Navigator.of(context).pop(HomeOrderEditorResult.saved);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = presentApiError(error);
        _stale = error is ApiException && error.statusCode == 409;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final changed = !listEquals(_original, _order);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.section.title?.trim().isNotEmpty == true
                  ? widget.section.title!
                  : 'Edit order',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 176,
              child: ReorderableListView.builder(
                scrollDirection: Axis.horizontal,
                primary: false,
                buildDefaultDragHandles: false,
                itemCount: _items.length,
                onReorder: (from, to) => _move(from, to > from ? to - 1 : to),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final label = item.label.isEmpty
                      ? 'Slide ${index + 1}'
                      : item.label;
                  return SizedBox(
                    key: ValueKey(item.id),
                    width: 144,
                    child: Card(
                      margin: const EdgeInsets.only(right: 8),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Expanded(
                            child: AppImage(item.image, width: double.infinity),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton(
                                tooltip: 'Move earlier',
                                icon: const Icon(Icons.chevron_left),
                                onPressed: _saving || _stale || index == 0
                                    ? null
                                    : () => _move(index, index - 1),
                              ),
                              ReorderableDelayedDragStartListener(
                                index: index,
                                enabled: !_saving && !_stale,
                                child: const SizedBox(
                                  width: 32,
                                  height: 44,
                                  child: ColoredBox(
                                    color: Colors.transparent,
                                    child: Icon(Icons.drag_indicator),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Move later',
                                icon: const Icon(Icons.chevron_right),
                                onPressed:
                                    _saving ||
                                        _stale ||
                                        index == _items.length - 1
                                    ? null
                                    : () => _move(index, index + 1),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                if (widget.section.hasOrderOverride && !_stale)
                  TextButton(
                    onPressed: _saving ? null : () => _save(null),
                    child: const Text('Reset to automatic'),
                  ),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                if (_stale)
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context).pop(HomeOrderEditorResult.reload),
                    child: const Text('Reload section'),
                  )
                else
                  FilledButton(
                    onPressed: _saving || !changed ? null : () => _save(_order),
                    child: Text(_saving ? 'Saving…' : 'Save'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum HomeOrderEditorResult { saved, reload }
