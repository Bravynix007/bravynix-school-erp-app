import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a due opens at its own location, with the id encoded', () {
    expect(AppRoutes.platformDue('d1'), '/platform-dues/d1');
    expect(AppRoutes.platformDue('a/b c'), '/platform-dues/a%2Fb%20c');
  });

  test('an exam schedule opens on the exam it is about, with the id encoded', () {
    expect(AppRoutes.examScheduleOf('e1'), '/exam-schedule?examId=e1');
    expect(AppRoutes.examScheduleOf('a/b c'), '/exam-schedule?examId=a%2Fb+c');
    expect(AppRoutes.examScheduleOf(null), '/exam-schedule');
  });
}
