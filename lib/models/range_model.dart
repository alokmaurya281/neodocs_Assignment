class RangeModel {
  final double start;
  final double end;
  final String label;
  final String color;

  RangeModel({
    required this.start,
    required this.end,
    required this.label,
    required this.color,
  });

  factory RangeModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v, [double fallback = 0]) {
      if (v == null) return fallback;
      if (v is num) return v.toDouble();
      final s = v.toString();
      return double.tryParse(s) ?? fallback;
    }

    double start = 0;
    double end = 0;
    if (json.containsKey('range')) {
      final r = json['range'].toString();
      final parts = r.split('-').map((p) => p.trim()).toList();
      if (parts.length == 2) {
        start = parseDouble(parts[0], 0);
        end = parseDouble(parts[1], start + 1);
      } else {
        start = parseDouble(json['start'], 0);
        end = parseDouble(json['end'], start + 1);
      }
    } else {
      start = parseDouble(json['start'], 0);
      end = parseDouble(json['end'], start + 1);
    }

    if (start > end) {
      final tmp = start;
      start = end;
      end = tmp;
    }

    final label = (json['meaning'] ?? json['label'] ?? '').toString();
    final color = (json['color'] ?? '#808080').toString();

    return RangeModel(
      start: start,
      end: end,
      label: label,
      color: color,
    );
  }

  @override
  String toString() => 'Range($start - $end, $label, $color)';
}
