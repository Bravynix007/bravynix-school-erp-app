import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:equatable/equatable.dart';

/// Most categories and instalments a structure holds (API design 10.17).
const maxFeeCategories = 20;
const maxFeeInstalments = 12;

/// One category as it is typed.
class FeeCategoryFields extends Equatable {
  const new({this.id, this.name = '', this.amount = '', this.discount = ''});

  /// The ID of a category the structure already has, so that an edit keeps it.
  final String? id;
  final String name;
  final String amount;
  final String discount;

  @override
  List<Object?> get props => [id, name, amount, discount];
}

/// What is wrong with one field of the form.
enum FeeFieldProblem {
  /// Nothing chosen or typed.
  required,

  /// Not an amount above zero.
  invalidAmount,

  /// Not an amount, or more than the category costs.
  invalidDiscount,

  /// The name is used by another category.
  duplicateName,

  /// A due date not after the one before it.
  notAscending,

  /// A due date outside the academic year.
  outsideYear,
}

/// What the Add and Edit form holds, as typed.
class FeeFormFields extends Equatable {
  const new({
    required this.categories,
    required this.instalmentDates,
    this.academicYearId,
    this.classId,
    this.applyTo = FeeApplyTo.wholeClass,
    this.sectionId,
  });

  final String? academicYearId;
  final String? classId;
  final FeeApplyTo applyTo;
  final String? sectionId;
  final List<FeeCategoryFields> categories;

  /// A due date per instalment, `YYYY-MM-DD`; null for one not chosen yet.
  final List<String?> instalmentDates;

  /// The categories less their discounts, in whole paise; what is not an amount counts as nothing.
  int get totalPaise {
    var total = 0;
    for (final category in categories) {
      final amount = paiseOf(category.amount) ?? 0;
      final discount = paiseOf(category.discount) ?? 0;
      total += amount - (discount > amount ? amount : discount);
    }
    return total;
  }

  @override
  List<Object?> get props => [academicYearId, classId, applyTo, sectionId, categories, instalmentDates];
}

/// What the form is refused for, by the field's name in the API (`categories[0].amount`, `instalments[2].dueDate`), so
/// that a refusal from the server and one found here are shown the same way.
typedef FeeFormProblems = Map<String, FeeFieldProblem>;

/// Checks the form before it is sent (PRD 8.2). [yearStart] and [yearEnd] are the academic year's first and last day; the
/// API refuses a due date outside them. [chooseScope] is false when editing, where the year, class and section are fixed.
FeeFormProblems checkFeeForm(
  FeeFormFields fields, {
  required bool chooseScope,
  String? yearStart,
  String? yearEnd,
}) {
  final problems = <String, FeeFieldProblem>{};
  if (chooseScope) {
    if (fields.academicYearId == null) problems['academicYearId'] = FeeFieldProblem.required;
    if (fields.classId == null) problems['classId'] = FeeFieldProblem.required;
    if (fields.applyTo == FeeApplyTo.wholeSection && fields.sectionId == null) {
      problems['sectionId'] = FeeFieldProblem.required;
    }
  }
  final names = <String>{};
  for (final (index, category) in fields.categories.indexed) {
    final name = category.name.trim();
    if (name.isEmpty) {
      problems['categories[$index].categoryName'] = FeeFieldProblem.required;
    } else if (!names.add(name.toLowerCase())) {
      problems['categories[$index].categoryName'] = FeeFieldProblem.duplicateName;
    }
    final amount = paiseOf(category.amount);
    if (amount == null || amount <= 0) {
      problems['categories[$index].amount'] = FeeFieldProblem.invalidAmount;
    }
    if (category.discount.trim().isNotEmpty) {
      final discount = paiseOf(category.discount);
      if (discount == null || discount < 0 || (amount != null && discount > amount)) {
        problems['categories[$index].discountAmount'] = FeeFieldProblem.invalidDiscount;
      }
    }
  }
  String? before;
  for (final (index, date) in fields.instalmentDates.indexed) {
    if (date == null) {
      problems['instalments[$index].dueDate'] = FeeFieldProblem.required;
      before = null;
      continue;
    }
    // `YYYY-MM-DD` sorts as the days do.
    if (before != null && date.compareTo(before) <= 0) {
      problems['instalments[$index].dueDate'] = FeeFieldProblem.notAscending;
    } else if ((yearStart != null && date.compareTo(yearStart) < 0) ||
        (yearEnd != null && date.compareTo(yearEnd) > 0)) {
      problems['instalments[$index].dueDate'] = FeeFieldProblem.outsideYear;
    }
    before = date;
  }
  return problems;
}

/// The categories as the API takes them: a name trimmed, amounts with two decimals, no discount as `0.00`.
List<FeeCategory> feeCategoriesOf(FeeFormFields fields) => [
  for (final category in fields.categories)
    FeeCategory(
      id: category.id,
      name: category.name.trim(),
      amount: decimalOfPaise(paiseOf(category.amount)!),
      discountAmount: decimalOfPaise(paiseOf(category.discount) ?? 0),
    ),
];
