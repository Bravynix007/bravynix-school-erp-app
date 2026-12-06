import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:flutter_test/flutter_test.dart';

const _tuition = FeeCategoryFields(name: 'Tuition', amount: '30000', discount: '2000');
const _books = FeeCategoryFields(name: 'Books', amount: '1500.50');

FeeFormFields _fields({
  List<FeeCategoryFields> categories = const [_tuition, _books],
  List<String?> dates = const ['2026-06-15', '2026-11-15'],
  String? year = 'y1',
  String? classId = 'c1',
  FeeApplyTo applyTo = FeeApplyTo.wholeClass,
  String? sectionId,
}) => FeeFormFields(
  academicYearId: year,
  classId: classId,
  applyTo: applyTo,
  sectionId: sectionId,
  categories: categories,
  instalmentDates: dates,
);

FeeFormProblems _check(FeeFormFields fields, {bool chooseScope = true}) =>
    checkFeeForm(fields, chooseScope: chooseScope, yearStart: '2026-06-01', yearEnd: '2027-03-31');

void main() {
  group('totalPaise', () {
    test('is the categories less their discounts, in whole paise', () {
      expect(_fields().totalPaise, 2950050);
    });

    test('counts what is not yet an amount as nothing, and never lets a discount take a category below zero', () {
      expect(
        _fields(
          categories: const [
            FeeCategoryFields(name: 'a', amount: '100', discount: '250'),
            FeeCategoryFields(name: 'b', amount: 'x', discount: '5'),
            FeeCategoryFields(name: 'c', amount: '10.5'),
          ],
        ).totalPaise,
        1050,
      );
    });
  });

  group('checkFeeForm', () {
    test('finds nothing wrong with a complete form', () {
      expect(_check(_fields()), isEmpty);
    });

    test('asks for the year, the class and, for a section structure, the section', () {
      expect(_check(_fields(year: null, classId: null)), {
        'academicYearId': FeeFieldProblem.required,
        'classId': FeeFieldProblem.required,
      });
      expect(_check(_fields(applyTo: FeeApplyTo.wholeSection)), {'sectionId': FeeFieldProblem.required});
      expect(_check(_fields(applyTo: FeeApplyTo.wholeSection, sectionId: 'e1')), isEmpty);
    });

    test('does not ask for them when editing, where they are fixed', () {
      expect(_check(_fields(year: null, classId: null), chooseScope: false), isEmpty);
    });

    test('wants a name, and an amount above zero, for each category', () {
      final problems = _check(
        _fields(
          categories: const [
            FeeCategoryFields(name: ' ', amount: '10'),
            FeeCategoryFields(name: 'Books', amount: '0'),
            FeeCategoryFields(name: 'Lab'),
            FeeCategoryFields(name: 'Bus', amount: '1.234'),
          ],
        ),
      );
      expect(problems, {
        'categories[0].categoryName': FeeFieldProblem.required,
        'categories[1].amount': FeeFieldProblem.invalidAmount,
        'categories[2].amount': FeeFieldProblem.invalidAmount,
        'categories[3].amount': FeeFieldProblem.invalidAmount,
      });
    });

    test('allows a discount from nothing up to the whole amount, and no more', () {
      FeeFormProblems discount(String text) => _check(
        _fields(
          categories: [FeeCategoryFields(name: 'T', amount: '100', discount: text)],
        ),
      );
      expect(discount(''), isEmpty);
      expect(discount('0'), isEmpty);
      expect(discount('100'), isEmpty);
      expect(discount('100.01'), {'categories[0].discountAmount': FeeFieldProblem.invalidDiscount});
      expect(discount('1.234'), {'categories[0].discountAmount': FeeFieldProblem.invalidDiscount});
    });

    test('refuses a name used twice, in any letter case, on the second', () {
      expect(
        _check(
          _fields(
            categories: const [
              FeeCategoryFields(name: 'Tuition', amount: '10'),
              FeeCategoryFields(name: ' tuition ', amount: '10'),
            ],
          ),
        ),
        {'categories[1].categoryName': FeeFieldProblem.duplicateName},
      );
    });

    test('wants a due date for every instalment, in order, inside the year, both ends of it allowed', () {
      expect(_check(_fields(dates: const ['2026-06-01', '2027-03-31'])), isEmpty);
      expect(_check(_fields(dates: const [null, '2026-11-15'])), {'instalments[0].dueDate': FeeFieldProblem.required});
      expect(_check(_fields(dates: const ['2026-11-15', '2026-11-15'])), {
        'instalments[1].dueDate': FeeFieldProblem.notAscending,
      });
      expect(_check(_fields(dates: const ['2026-11-15', '2026-06-15'])), {
        'instalments[1].dueDate': FeeFieldProblem.notAscending,
      });
      expect(_check(_fields(dates: const ['2026-05-31', '2026-11-15'])), {
        'instalments[0].dueDate': FeeFieldProblem.outsideYear,
      });
      expect(_check(_fields(dates: const ['2026-06-15', '2027-04-01'])), {
        'instalments[1].dueDate': FeeFieldProblem.outsideYear,
      });
    });

    test('does not compare a date with one that is missing', () {
      expect(_check(_fields(dates: const ['2026-11-15', null, '2026-06-15'])), {
        'instalments[1].dueDate': FeeFieldProblem.required,
      });
    });
  });

  test('feeCategoriesOf writes the amounts the way the API takes them, and keeps the IDs', () {
    expect(
      feeCategoriesOf(
        _fields(
          categories: const [
            FeeCategoryFields(id: 'k1', name: ' Tuition ', amount: '30000', discount: '2000.5'),
            FeeCategoryFields(name: 'Books', amount: '1500.50'),
          ],
        ),
      ),
      const [
        FeeCategory(id: 'k1', name: 'Tuition', amount: '30000.00', discountAmount: '2000.50'),
        FeeCategory(name: 'Books', amount: '1500.50'),
      ],
    );
  });
}
