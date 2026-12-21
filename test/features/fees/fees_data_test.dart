import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/fees/data/fee_models.dart';
import 'package:bravynix_school_erp/features/fees/data/fees_repository_impl.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fees.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({FeesRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: FeesRepositoryImpl(api: api), adapter: adapter);
  }

  group('models', () {
    test('read a structure with its categories and instalment dates', () {
      expect(FeeModels.structure(feeStructureJson()), feeStructure);
      expect(
        FeeModels.structure(
          feeStructureJson(id: 'f2', sectionId: 'e1', applyTo: 2, version: 1, affectedStudentCount: 1),
        ).applyTo,
        FeeApplyTo.wholeSection,
      );
    });

    test('read the tiles and the students, a student without an account among them', () {
      final page = FeeModels.summaryPage(feeSummaryJson());
      expect(page.summary, feeSummary);
      expect(page.students, [ashaFees, balaFees]);
    });

    test('read a student account with its breakdown, instalments and receipts', () {
      expect(FeeModels.account(feeAccountJson()), feeAccount);
    });

    test('read a parent account, which has no concession note, receipt note or cancel reason', () {
      final account = FeeModels.account(feeAccountJson(parent: true));
      expect(account, parentFeeAccount);
      expect(account.breakdown.concessionNote, isNull);
      expect(account.receipts.map((receipt) => (receipt.note, receipt.cancelReason)), [(null, null), (null, null)]);
    });

    test('read every payment mode and instalment status, and refuse one it does not know', () {
      expect(FeePaymentMode.values.map((mode) => FeePaymentMode.of(mode.code)), FeePaymentMode.values);
      expect(
        FeeInstalmentStatus.values.map((status) => FeeInstalmentStatus.of(status.code)),
        FeeInstalmentStatus.values,
      );
      expect(() => FeePaymentMode.of(9), throwsStateError);
      expect(() => FeeInstalmentStatus.of('late'), throwsStateError);
    });

    test('refuse an answer they cannot read instead of showing a wrong figure', () {
      expect(() => FeeModels.structure('x'), throwsFormatException);
      expect(() => FeeModels.summaryPage({'summary': null}), throwsFormatException);
      expect(() => FeeModels.structure({...feeStructureJson(), 'applyTo': 9}), throwsStateError);
    });

    test('send a whole-class structure with no section, and the categories in the order typed', () {
      final body = FeeModels.addBody(
        const FeeStructureDraft(
          institutionId: 'i1',
          academicYearId: 'y1',
          classId: 'c1',
          applyTo: FeeApplyTo.wholeClass,
          sectionId: 'e1',
          categories: [FeeCategory(name: 'Tuition', amount: '30000.00', discountAmount: '2000.00')],
          instalmentDates: ['2026-06-15', '2026-11-15'],
        ),
      );
      expect(body, {
        'institutionId': 'i1',
        'academicYearId': 'y1',
        'classId': 'c1',
        'applyTo': 1,
        'categories': [
          {'categoryName': 'Tuition', 'amount': '30000.00', 'discountAmount': '2000.00', 'displayOrder': 1},
        ],
        'instalments': [
          {'instalmentNo': 1, 'dueDate': '2026-06-15'},
          {'instalmentNo': 2, 'dueDate': '2026-11-15'},
        ],
      });
    });

    test('send the section of a whole-section structure', () {
      final body = FeeModels.addBody(
        const FeeStructureDraft(
          institutionId: 'i1',
          academicYearId: 'y1',
          classId: 'c1',
          applyTo: FeeApplyTo.wholeSection,
          sectionId: 'e1',
          categories: [FeeCategory(name: 'Tuition', amount: '1.00')],
          instalmentDates: ['2026-06-15'],
        ),
      );
      expect(body['applyTo'], 2);
      expect(body['sectionId'], 'e1');
    });

    test('send an edit with the version, the IDs of the categories it keeps, and the confirmation only when given', () {
      final kept = FeeModels.editBody(
        feeStructure,
        feeStructure.categories,
        ['2026-06-15'],
        confirmAffectsPaidAccounts: false,
      );
      expect(kept['version'], 3);
      expect(kept.containsKey('confirmAffectsPaidAccounts'), isFalse);
      expect((kept['categories']! as List).first, containsPair('id', 'k1'));
      expect(
        FeeModels.editBody(feeStructure, feeStructure.categories, ['2026-06-15'], confirmAffectsPaidAccounts: true),
        containsPair('confirmAffectsPaidAccounts', true),
      );
    });
  });

  group('repository', () {
    test('reads the structure that applies with FEE-01', () async {
      final (:repository, :adapter) = build(() => okReply(feeStructureJson()));
      expect(await repository.structure(institutionId: 'i1', classId: 'c1', sectionId: 'e1'), feeStructure);
      expect(
        adapter.requests.single.uri.toString(),
        'http://api.test/v1/fee-structures?institutionId=i1&classId=c1&sectionId=e1',
      );
    });

    test('answers null when no structure applies', () async {
      final (:repository, :adapter) = build(() => okReply(null, code: 'NO_FEE_STRUCTURE'));
      expect(await repository.structure(institutionId: 'i1', classId: 'c1', academicYearId: 'y1'), isNull);
      expect(adapter.requests.single.uri.query, contains('academicYearId=y1'));
    });

    test('reads the tiles and a page of students with FEE-06, with the page count from meta', () async {
      final (:repository, :adapter) = build(
        () => okReply(
          feeSummaryJson(),
          meta: {'page': 2, 'limit': 20, 'totalItems': 42, 'totalPages': 3},
        ),
      );
      final page = await repository.summary(institutionId: 'i1', classId: 'c1', page: 2);
      expect(page.summary, feeSummary);
      expect(page.students.items, [ashaFees, balaFees]);
      expect((page.students.page, page.students.totalPages, page.students.hasMore), (2, 3, true));
      expect(adapter.paths, ['/v1/fees/summary']);
      expect(adapter.requests.single.uri.query, contains('page=2'));
      expect(adapter.requests.single.uri.query, isNot(contains('paymentStatus')));
    });

    test('asks FEE-06 for only the students of a payment status, and reads how many students owe', () async {
      final (:repository, :adapter) = build(() => okReply(feeSummaryJson()));
      final page = await repository.summary(
        institutionId: 'i1',
        classId: 'c1',
        paymentStatus: FeePaymentStatus.partiallyPaid,
      );
      expect(adapter.requests.single.uri.queryParameters['paymentStatus'], '2');
      expect(page.summary.owingStudentCount, 2);
    });

    test('reads a student account with FEE-07, for the year asked for', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      expect((await repository.tab('p1', academicYearId: 'y1')).account, feeAccount);
      expect(adapter.paths, ['/v1/students/p1/fee-account']);
      expect(adapter.requests.single.uri.query, 'academicYearId=y1');
    });

    test('takes the years to choose among from meta, and none when the server sends none', () async {
      final (:repository, :adapter) = build(
        () => okReply(
          feeAccountJson(),
          meta: {
            'years': [
              {'id': 'y1', 'name': '2026-2027', 'isCurrent': true},
              {'id': 'y0', 'name': '2025-2026', 'isCurrent': false},
            ],
          },
        ),
      );
      expect((await repository.tab('p1')).years, feeYears);
      final (repository: bare, adapter: _) = build(() => okReply(feeAccountJson()));
      expect((await bare.tab('p1')).years, isEmpty);
    });

    test('asks for the current year when none is named, and encodes the ID in the path', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      await repository.tab('a/b');
      expect(adapter.requests.single.uri.path, '/v1/students/a%2Fb/fee-account');
      expect(adapter.requests.single.uri.hasQuery, isFalse);
    });

    test('answers no account, with the years, for a student no structure bills that year', () async {
      final (:repository, :adapter) = build(
        () => okReply(
          null,
          code: 'NO_FEE_STRUCTURE',
          meta: {
            'years': [
              {'id': 'y1', 'name': '2026-2027', 'isCurrent': true},
              {'id': 'y0', 'name': '2025-2026', 'isCurrent': false},
            ],
          },
        ),
      );
      final tab = await repository.tab('p1');
      expect(tab.account, isNull);
      expect(tab.years, feeYears);
    });

    test('asks for the receipt link with FEE-15', () async {
      final (:repository, :adapter) = build(
        () => okReply({'url': 'https://files.test/r1.pdf', 'expiresAt': '2026-12-06T10:00:00.000Z'}),
      );
      expect(await repository.receiptLink('r/1'), Uri.parse('https://files.test/r1.pdf'));
      expect(adapter.requests.single.uri.path, '/v1/fee-receipts/r%2F1/download');
    });

    test('tells a receipt that is not drawn yet, with how long to wait', () async {
      final (:repository, :adapter) = build(() => errorReply(409, 'FILE_NOT_READY', headers: {'retry-after': '5'}));
      await expectLater(
        repository.receiptLink('r1'),
        throwsA(
          isA<ApiFailure>()
              .having((failure) => failure.code, 'code', 'FILE_NOT_READY')
              .having((failure) => failure.retryAfter, 'retryAfter', const Duration(seconds: 5)),
        ),
      );
    });

    test('adds a structure with FEE-02', () async {
      final (:repository, :adapter) = build(() => okReply(feeStructureJson(), status: 201));
      final saved = await repository.add(
        const FeeStructureDraft(
          institutionId: 'i1',
          academicYearId: 'y1',
          classId: 'c1',
          applyTo: FeeApplyTo.wholeClass,
          categories: [FeeCategory(name: 'Tuition', amount: '30000.00')],
          instalmentDates: ['2026-06-15'],
        ),
      );
      expect(saved, feeStructure);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.paths, ['/v1/fee-structures']);
    });

    test('edits a structure with FEE-04, sending the version it read', () async {
      final (:repository, :adapter) = build(() => okReply(feeStructureJson(version: 4)));
      final saved = await repository.edit(
        feeStructure,
        categories: feeStructure.categories,
        instalmentDates: const ['2026-06-15'],
        confirmAffectsPaidAccounts: true,
      );
      expect(saved.version, 4);
      expect(adapter.requests.single.method, 'PATCH');
      expect(adapter.paths, ['/v1/fee-structures/f1']);
      expect(adapter.requests.single.data, containsPair('version', 3));
      expect(adapter.requests.single.data, containsPair('confirmAffectsPaidAccounts', true));
    });

    test('deactivates a structure with FEE-05, encoding the ID it puts in the path', () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'a/b', 'status': 0}));
      await repository.deactivate('a/b');
      expect(adapter.paths, ['/v1/fee-structures/a%2Fb']);
      expect(adapter.requests.single.method, 'DELETE');
    });

    test('sets the extra concession with FEE-08, with the version it read and the note trimmed', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      expect(await repository.setConcession(feeAccount, amount: '500.00', note: '  Sibling  '), feeAccount);
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.uri.path, '/v1/fee-accounts/${feeAccount.id}/concession');
      expect(request.data, {
        'version': feeAccount.version,
        'additionalConcessionAmount': '500.00',
        'concessionNote': 'Sibling',
      });
    });

    test('leaves the note out of FEE-08 when it is blank', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      await repository.setConcession(feeAccount, amount: '0.00', note: '   ');
      expect(adapter.requests.single.data, {'version': feeAccount.version, 'additionalConcessionAmount': '0.00'});
    });

    test('reverts the concession with FEE-09, sending the version in the query', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      await repository.revertConcession(feeAccount);
      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.uri.path, '/v1/fee-accounts/${feeAccount.id}/concession');
      expect(request.uri.query, 'version=${feeAccount.version}');
    });

    test('sets a category discount with FEE-10, encoding the category in the path', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      await repository.setLineDiscount(feeAccount, 'c/1', '250.00');
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.uri.path, '/v1/fee-accounts/${feeAccount.id}/lines/c%2F1/discount');
      expect(request.data, {'version': feeAccount.version, 'discountAmount': '250.00'});
    });

    test('records a payment with FEE-12 under its idempotency key, and reads the receipt out of the answer', () async {
      final (:repository, :adapter) = build(
        () => okReply({
          'receipt': (feeAccountJson()['receipts']! as List).first,
          'account': {'version': 5},
        }, status: 201),
      );
      final receipt = await repository.recordPayment(
        feeAccount,
        const FeePaymentRequest(
          amount: '5000.00',
          paidDate: '2026-12-06',
          mode: FeePaymentMode.upi,
          referenceNo: 'UPI-9',
          note: 'At the office',
          proofFileId: 'f1',
        ),
        idempotencyKey: 'key-1',
      );
      expect(receipt, feeAccount.receipts.first);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/v1/fee-accounts/${feeAccount.id}/payments');
      expect(request.headers['Idempotency-Key'], 'key-1');
      expect(request.data, {
        'amount': '5000.00',
        'paidDate': '2026-12-06',
        'paymentMode': 3,
        'referenceNo': 'UPI-9',
        'note': 'At the office',
        'proofFileId': 'f1',
      });
    });

    test('leaves out of FEE-12 what the payment does not have', () async {
      final (:repository, :adapter) = build(
        () => okReply({'receipt': (feeAccountJson()['receipts']! as List).first}, status: 201),
      );
      await repository.recordPayment(
        feeAccount,
        const FeePaymentRequest(amount: '100.00', paidDate: '2026-12-06', mode: FeePaymentMode.cash),
        idempotencyKey: 'key-2',
      );
      expect(adapter.requests.single.data, {'amount': '100.00', 'paidDate': '2026-12-06', 'paymentMode': 1});
    });

    test('cancels a receipt with FEE-14 for the reason, trimmed', () async {
      final (:repository, :adapter) = build(
        () => okReply({'receipt': (feeAccountJson()['receipts']! as List).first}),
      );
      expect(await repository.cancelReceipt(feeAccount.receipts.first, reason: '  Wrong student  '), isNotNull);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/v1/fee-receipts/r1/cancel');
      expect(request.data, {'reason': 'Wrong student'});
    });

    test('sets every instalment with FEE-11, by its number', () async {
      final (:repository, :adapter) = build(() => okReply(feeAccountJson()));
      final amounts = [for (final _ in feeAccount.instalments) '1.00'];
      await repository.setInstalments(feeAccount, amounts);
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.uri.path, '/v1/fee-accounts/${feeAccount.id}/instalments');
      expect(request.data, {
        'version': feeAccount.version,
        'instalments': [
          for (final instalment in feeAccount.instalments)
            {'instalmentNo': instalment.instalmentNo, 'amountDue': '1.00'},
        ],
      });
    });

    test('turns a refusal into a failure with its code and details', () async {
      final (:repository, adapter: _) = build(
        () => errorReply(
          409,
          'CONFIRMATION_REQUIRED',
          extra: {
            'data': {'paidAccountCount': 4},
          },
        ),
      );
      await expectLater(
        repository.edit(feeStructure, categories: feeStructure.categories, instalmentDates: const ['2026-06-15']),
        throwsA(
          isA<ApiFailure>()
              .having((failure) => failure.code, 'code', 'CONFIRMATION_REQUIRED')
              .having((failure) => failure.details['paidAccountCount'], 'paidAccountCount', 4),
        ),
      );
    });
  });
}
