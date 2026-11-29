import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';

const topBand = GradeBand(
  id: 'g1',
  institutionId: 'i1',
  name: 'A1',
  minPercentage: 91,
  maxPercentage: 100,
  gradePoint: 10,
  description: 'Outstanding',
  version: 2,
);

const lowBand = GradeBand(
  id: 'g2',
  institutionId: 'i1',
  name: 'B2',
  minPercentage: 60.5,
  maxPercentage: 70.99,
  version: 1,
);

Map<String, Object?> gradeBandJson({
  String id = 'g1',
  String name = 'A1',
  num minPercentage = 91,
  num maxPercentage = 100,
  num? gradePoint = 10,
  String? description = 'Outstanding',
  int version = 2,
}) => {
  'id': id,
  'institutionId': 'i1',
  'name': name,
  'minPercentage': minPercentage,
  'maxPercentage': maxPercentage,
  'gradePoint': gradePoint,
  'description': description,
  'status': 1,
  'version': version,
  'createdBy': {'id': 'p1', 'displayName': 'A. Rao'},
};
