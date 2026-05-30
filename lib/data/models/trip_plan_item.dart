class TripPlanItem {
  final String id;
  final String tripId;
  final DateTime date;
  final String time;
  final String title;
  final String description;
  final String icon;
  final String location;
  final int order;

  TripPlanItem({
    required this.id,
    required this.tripId,
    required this.date,
    required this.time,
    required this.title,
    this.description = '',
    this.icon = '📍',
    this.location = '',
    this.order = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'date': date.toIso8601String(),
        'time': time,
        'title': title,
        'description': description,
        'icon': icon,
        'location': location,
        'order': order,
      };

  factory TripPlanItem.fromJson(Map<String, dynamic> json) => TripPlanItem(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        date: DateTime.parse(json['date'] as String),
        time: json['time'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        icon: json['icon'] as String? ?? '📍',
        location: json['location'] as String? ?? '',
        order: json['order'] as int? ?? 0,
      );
}
