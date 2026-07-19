import 'package:flutter/material.dart';

const _allCategories = [
  'Flooding',
  'Broken Streetlight',
  'Graffiti',
  'Pothole',
  'Illegal Dumping',
  'Damaged Sign',
  'Fallen Tree',
  'Broken Sidewalk',
  'Other',
];

class MapSearchBar extends StatefulWidget {
  final ValueChanged<String?> onCategorySelected;

  const MapSearchBar({
    super.key,
    required this.onCategorySelected,
  });

  @override
  State<MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends State<MapSearchBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  List<String> _filtered = [];
  bool _showResults = false;
  String? _selected;

  void _onQueryChanged(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _filtered = _allCategories;
        _showResults = true;
      });
      return;
    }

    setState(() {
      _filtered = _allCategories
          .where((c) => c.toLowerCase().contains(q))
          .toList();
      _showResults = _filtered.isNotEmpty;
    });
  }

  void _selectCategory(String category) {
    _controller.text = category;
    _focusNode.unfocus();
    setState(() {
      _showResults = false;
      _selected = category;
    });
    widget.onCategorySelected(category);
  }

  void _clearFilter() {
    _controller.clear();
    setState(() {
      _filtered = [];
      _showResults = false;
      _selected = null;
    });
    widget.onCategorySelected(null);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(28),
          shadowColor: Colors.black26,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onQueryChanged,
            onTap: () {
              setState(() {
                _filtered = _allCategories;
                _showResults = true;
              });
            },
            decoration: InputDecoration(
              hintText: 'Filter by category',
              prefixIcon: const Icon(Icons.search, size: 22),
              suffixIcon: _selected != null || _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: _clearFilter,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
            ),
          ),
        ),
        if (_showResults)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final category = _filtered[index];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        _categoryIcon(category),
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(category),
                      onTap: () => _selectCategory(category),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Flooding' => Icons.water_drop,
      'Broken Streetlight' => Icons.lightbulb_outline,
      'Graffiti' => Icons.brush,
      'Pothole' => Icons.construction,
      'Illegal Dumping' => Icons.delete,
      'Fallen Tree' => Icons.park,
      'Broken Sidewalk' => Icons.construction,
      'Damaged Sign' => Icons.warning,
      _ => Icons.report,
    };
  }
}
