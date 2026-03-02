import 'package:flutter/material.dart';
import 'data_row.dart';

class DataSection extends StatefulWidget {
  final String title;
  final Map<String, dynamic> data;
  final bool initiallyExpanded;

  const DataSection({
    super.key,
    required this.title,
    required this.data,
    this.initiallyExpanded = false,
  });

  @override
  State<DataSection> createState() => _DataSectionState();
}

class _DataSectionState extends State<DataSection> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.data.length} fields',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black45,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            const SizedBox(height: 4),
            ..._buildRows(widget.data, ''),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildRows(Map<String, dynamic> data, String prefix) {
    final rows = <Widget>[];
    for (final entry in data.entries) {
      final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
      if (entry.value is Map<String, dynamic>) {
        rows.addAll(_buildRows(entry.value as Map<String, dynamic>, key));
      } else if (entry.value is List) {
        rows.add(DataRowWidget(
          label: key,
          value: (entry.value as List).join(', '),
        ));
      } else {
        rows.add(DataRowWidget(label: key, value: entry.value));
      }
    }
    return rows;
  }
}
