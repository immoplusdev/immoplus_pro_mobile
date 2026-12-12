class ResidenceRejectionNotice {
  const ResidenceRejectionNotice({
    required this.id,
    required this.residenceId,
    required this.residenceName,
    required this.reasons,
    this.comment,
  });

  final String id;
  final String residenceId;
  final String residenceName;
  final List<String> reasons;
  final String? comment;

  factory ResidenceRejectionNotice.fromJson(Map<String, dynamic> json) {
    final rawReasons = json['reasons'];
    return ResidenceRejectionNotice(
      id: json['id']?.toString() ?? '',
      residenceId: json['residenceId']?.toString() ?? '',
      residenceName: json['residenceName']?.toString() ?? '',
      reasons: rawReasons is List
          ? rawReasons
              .whereType<Map>()
              .map((reason) => reason['label']?.toString() ?? '')
              .where((label) => label.isNotEmpty)
              .toList()
          : const [],
      comment: json['comment']?.toString(),
    );
  }
}
