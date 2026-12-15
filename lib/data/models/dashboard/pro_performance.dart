import 'package:immoplus_pro/data/models/reliability/pro_reliability_snapshot.dart';

class PerformanceEvolution {
  PerformanceEvolution.fromJson(Map<String, dynamic> json)
      : delta = (json['delta'] as num?)?.toDouble(),
        direction = json['direction'] as String? ?? 'unavailable',
        available = json['available'] == true;

  final double? delta;
  final String direction;
  final bool available;
  bool get canDisplay =>
      available && delta != null && direction != 'unavailable';
}

class ProPerformance {
  ProPerformance.fromJson(Map<String, dynamic> json)
      : reliability =
            ProReliabilitySnapshot.fromJson(_section(json, 'reliability')),
        reliabilityEvolution = PerformanceEvolution.fromJson(
            _section(_section(json, 'reliability'), 'evolution')),
        certification =
            CertificationPerformance(_section(json, 'certification')),
        requests = RequestsPerformance(_section(json, 'requests')),
        gains = GainsPerformance(_section(json, 'gains'));

  final ProReliabilitySnapshot reliability;
  final PerformanceEvolution reliabilityEvolution;
  final CertificationPerformance certification;
  final RequestsPerformance requests;
  final GainsPerformance gains;
}

Map<String, dynamic> _section(Map<String, dynamic> json, String key) =>
    Map<String, dynamic>.from(json[key] as Map);

class CertificationPerformance {
  CertificationPerformance(Map<String, dynamic> json)
      : score = json['score'] as num,
        maxScore = json['maxScore'] as num,
        target = json['targetScore'] as num,
        pointsToTarget = json['pointsToTarget'] as num,
        status = json['status'] as String,
        evolution = PerformanceEvolution.fromJson(_section(json, 'evolution'));

  final num score, maxScore, target, pointsToTarget;
  final String status;
  final PerformanceEvolution evolution;
}

class RequestsPerformance {
  RequestsPerformance(Map<String, dynamic> json)
      : acceptanceRate = json['acceptanceRate'] as num?,
        accepted = (json['accepted'] as num).toInt(),
        eligible = (json['eligible'] as num).toInt(),
        pending = (json['pending'] as num).toInt(),
        expiringWithinHour = (json['expiringWithinHour'] as num).toInt(),
        evolution = PerformanceEvolution.fromJson(_section(json, 'evolution'));

  final num? acceptanceRate;
  final int accepted, eligible, pending, expiringWithinHour;
  final PerformanceEvolution evolution;
}

class GainsPerformance {
  factory GainsPerformance(Map<String, dynamic> json) {
    final forecast = json['forecast'];
    return GainsPerformance._(
      forecast is Map ? Map<String, dynamic>.from(forecast) : json,
      json,
      forecast is Map ? (forecast['period']['days'] as num).toInt() : null,
    );
  }

  GainsPerformance._(Map<String, dynamic> values, Map<String, dynamic> source,
      this.forecastDays)
      : amount = values['netAmountFcfa'] as num,
        goalAmount = (source['goal'] as Map?)?['targetNetAmountFcfa'] as num? ??
            values['netAmountFcfa'] as num,
        goalAccepted =
            ((source['goal'] as Map?)?['acceptedRequests'] as num?)?.toInt() ??
                (values['requestsToAccept'] as num).toInt(),
        goalTarget =
            ((source['goal'] as Map?)?['targetRequests'] as num?)?.toInt() ??
                (values['eligibleRequests'] as num).toInt(),
        goalResidences =
            ((source['goal'] as Map?)?['residenceCount'] as num?)?.toInt() ?? 0,
        requestsToAccept = (values['requestsToAccept'] as num).toInt(),
        eligibleRequests = (values['eligibleRequests'] as num).toInt(),
        residences = (values['residences'] as List)
            .map(
                (item) => GainResidence(Map<String, dynamic>.from(item as Map)))
            .toList(),
        conditions = List<String>.from(source['conditions'] as List),
        disclaimer = source['disclaimer'] as String,
        // The historical snapshot covers all dates, not this future window.
        evolution = PerformanceEvolution.fromJson(forecastDays == null
            ? _section(source, 'evolution')
            : {'available': false, 'direction': 'unavailable', 'delta': null});

  final num amount;
  final num goalAmount;
  final int goalAccepted, goalTarget, goalResidences;
  final int requestsToAccept, eligibleRequests;
  final int? forecastDays;
  final List<GainResidence> residences;
  int get residenceCount => residences
      .where((item) => item.requestsToAccept > 0)
      .map((item) => item.id)
      .toSet()
      .length;
  final List<String> conditions;
  final String disclaimer;
  final PerformanceEvolution evolution;
}

class GainResidence {
  GainResidence(Map<String, dynamic> json)
      : id = json['residenceId'] as String,
        name = json['residenceName'] as String,
        amount = json['netAmountFcfa'] as num,
        requestsToAccept = (json['requestsToAccept'] as num).toInt(),
        eligibleRequests = (json['eligibleRequests'] as num?)?.toInt();

  final String id, name;
  final num amount;
  final int requestsToAccept;
  final int? eligibleRequests;
}
