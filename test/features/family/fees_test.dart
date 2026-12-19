import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_fees.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/family/family_fees.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';

import '../../helpers/fake_family.dart';
import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart'
    show FakeIdentity, FakeRepo, admin, app, staff;

const Fee due = Fee(
  id: 'stu-testchild2_2026-12',
  studentName: 'Testchild Two',
  label: 'Violin monthly fee',
  period: '2026-12',
  amountPaise: 250000,
  dueDate: '2026-12-10',
  status: 'due',
);
const Fee paid = Fee(
  id: 'stu-testchild1_2026-12',
  studentName: 'Testchild One',
  label: 'Monthly fee',
  period: '2026-12',
  amountPaise: 180000,
  dueDate: '2026-12-10',
  status: 'paid',
  receiptNumber: 'SMV-GAC-2612-0001',
  paymentId: 'p1',
  paidOn: '2026-12-08',
);
const Receipt receipt = Receipt(
  number: 'SMV-GAC-2612-0001',
  studentName: 'Testchild One',
  label: 'Monthly fee',
  period: '2026-12',
  amountPaise: 180000,
  method: 'upiAtDesk',
  paidBy: 'Grandmother',
  paidOn: '2026-12-08',
  branchId: 'gachibowli',
);

const Fee claimed = Fee(
  id: 'stu-testchild3_2026-12',
  studentName: 'Testchild Three',
  label: 'Vocal monthly fee',
  period: '2026-12',
  amountPaise: 200000,
  dueDate: '2026-12-10',
  status: 'submitted',
  claimMethod: 'upi',
  claimReference: '412345678901',
  claimPaidOn: '2026-12-09',
);
const Fee rejected = Fee(
  id: 'stu-testchild4_2026-12',
  studentName: 'Testchild Four',
  label: 'Keyboard monthly fee',
  period: '2026-12',
  amountPaise: 150000,
  dueDate: '2026-12-20',
  status: 'rejected',
  rejectionReason: 'Not found in the account',
);

AdminContext ctx(FakeRepo r) =>
    AdminContext(session: staff, repository: r, identity: FakeIdentity());

void main() {
  test('rupees use Indian grouping', () {
    expect(rupees(250000), '₹2,500');
    expect(rupees(12500000), '₹1,25,000');
    expect(rupees(99), '₹0.99');
    expect(monthLabel('2026-12'), 'December 2026');
  });

  testWidgets('parent sees what is due and opens a receipt', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeFamily f = FakeFamily(
      feeList: const <Fee>[due, paid],
      receiptList: const <Receipt>[
        receipt,
        Receipt(
          number: 'SMV-GAC-2612-0002',
          studentName: 'Withdrawn',
          label: 'x',
          period: '2026-12',
          amountPaise: 1,
          method: 'cash',
          paidBy: 'Family',
          paidOn: '2026-12-08',
          branchId: 'gachibowli',
          voided: true,
        ),
      ],
    );
    await t.pumpWidget(
      app(
        FamilyFees(
          guardianId: 'gd-1',
          repository: f,
          today: DateTime(2026, 12, 11),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Testchild Two · December 2026'), findsOneWidget);
    expect(find.text('₹2,500'), findsOneWidget);
    expect(find.text('Was due Thu 10 Dec'), findsOneWidget);
    expect(find.text('Withdrawn · December 2026'), findsNothing);
    await t.tap(find.text('Testchild One · December 2026'));
    await t.pumpAndSettle();
    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text('SMV-GAC-2612-0001'), findsOneWidget);
    expect(find.text('Grandmother'), findsOneWidget);
    expect(find.text('UPI at the desk'), findsOneWidget);
    expect(find.text('SaMaVeDa Music Academy, Gachibowli'), findsOneWidget);
  });

  testWidgets('desk records a payment', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeRepo r = FakeRepo()..feeList = <Fee>[due, paid];
    await t.pumpWidget(
      app(
        Scaffold(
          body: FeesTab(ctx: ctx(r), today: DateTime(2026, 12, 11)),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('1 due · 1 overdue'), findsOneWidget);
    expect(find.text('Overdue since Thu 10 Dec'), findsOneWidget);
    expect(find.text('Undo payment'), findsNothing, reason: 'paid earlier');
    await t.tap(find.text('Record payment'));
    await t.pumpAndSettle();
    await t.tap(find.text('Card'));
    await t.enterText(find.byType(TextField).first, 'Grandfather');
    await t.tap(find.widgetWithText(SvPill, 'Record payment').last);
    await t.pumpAndSettle();
    expect(r.calls, <String>[
      'pay stu-testchild2_2026-12 card Grandfather null',
    ]);
    expect(
      find.text('Payment recorded. The receipt is in the family’s app.'),
      findsOneWidget,
    );
  });

  testWidgets("today's payment can be undone", (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeRepo r = FakeRepo()..feeList = <Fee>[paid];
    await t.pumpWidget(
      app(
        Scaffold(
          body: FeesTab(ctx: ctx(r), today: DateTime(2026, 12, 8)),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Undo payment'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Undo payment'));
    await t.pumpAndSettle();
    expect(r.calls, <String>['undoPay p1']);
  });

  testWidgets('add a fee checks student and amount', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeRepo r = FakeRepo()
      ..studentList = <StudentRecord>[
        const StudentRecord(
          id: 'stu-testchild2',
          firstName: 'Testchild Two',
          lastName: '',
          branchId: 'kondapur',
        ),
      ];
    await t.pumpWidget(
      app(FeeForm(ctx: ctx(r), today: DateTime(2026, 12, 11))),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Add fee'));
    await t.pumpAndSettle();
    expect(find.text('Choose a student.'), findsOneWidget);
    await t.tap(find.byType(DropdownButtonFormField<StudentRecord>));
    await t.pumpAndSettle();
    await t.tap(find.text('Testchild Two · Kondapur').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, '2500');
    await t.tap(find.text('Admission fee'));
    await t.pump();
    await t.tap(find.text('Add fee'));
    await t.pumpAndSettle();
    expect(r.calls, <String>[
      'fee stu-testchild2 2026-12 250000 2026-12-11 Admission fee',
    ]);
  });

  testWidgets('parent shares payment details for a due fee', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeFamily f = FakeFamily(
      feeList: const <Fee>[due, claimed, rejected],
    );
    await t.pumpWidget(
      app(
        FamilyFees(
          guardianId: 'gd-1',
          repository: f,
          today: DateTime(2026, 12, 11),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Awaiting Verification'), findsOneWidget);
    expect(
      find.text("Why it wasn't accepted: Not found in the account"),
      findsOneWidget,
    );
    expect(find.text('Share Correct Details'), findsOneWidget);
    await t.tap(find.text('Already Paid? Share Payment Details'));
    await t.pumpAndSettle();
    expect(find.text('Share Your Payment Details'), findsOneWidget);
    await t.tap(find.widgetWithText(SvPill, 'Share Payment Details'));
    await t.pumpAndSettle();
    expect(f.calls, isEmpty, reason: 'reference is required');
    expect(find.textContaining('6 to 40 letters'), findsOneWidget);
    await t.tap(find.text('Bank Transfer'));
    await t.enterText(find.byType(TextField), 'UTR-99887766');
    await t.tap(find.widgetWithText(SvPill, 'Share Payment Details'));
    await t.pumpAndSettle();
    expect(f.calls, <String>[
      'submitPaymentClaim stu-testchild2_2026-12 bankTransfer UTR-99887766 '
          '2026-12-11',
    ]);
    expect(find.text('Payment Details Shared'), findsOneWidget);
  });

  testWidgets('admin confirms or rejects a payment claim', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeRepo r = FakeRepo()..feeList = <Fee>[claimed, due];
    await t.pumpWidget(
      app(
        Scaffold(
          body: FeesTab(
            ctx: AdminContext(
              session: admin,
              repository: r,
              identity: FakeIdentity(),
            ),
            today: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Payment verification · 1 to check'), findsOneWidget);
    expect(find.text('1 due · 1 overdue'), findsOneWidget);
    await t.tap(find.text('Confirm payment'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Confirm payment'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(SvPill, 'Not accepted'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(SvPill, 'Not accepted').last);
    await t.pumpAndSettle();
    expect(find.text('Give the family a reason.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Amount does not match');
    await t.tap(find.widgetWithText(SvPill, 'Not accepted').last);
    await t.pumpAndSettle();
    expect(r.calls, <String>[
      'claim stu-testchild3_2026-12 accept null',
      'claim stu-testchild3_2026-12 reject Amount does not match',
    ]);
  });

  testWidgets('branch staff cannot verify claims', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeRepo r = FakeRepo()..feeList = <Fee>[claimed];
    await t.pumpWidget(
      app(
        Scaffold(
          body: FeesTab(ctx: ctx(r), today: DateTime(2026, 12, 11)),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Only an admin can verify this payment.'), findsOneWidget);
    expect(find.text('Confirm payment'), findsNothing);
  });

  testWidgets('claim screens fit at 2x text', (t) async {
    setViewport(t, logical: const Size(360, 1400));
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final FakeFamily f = FakeFamily(feeList: const <Fee>[claimed, rejected]);
    await t.pumpWidget(
      app(
        FamilyFees(
          guardianId: 'gd-1',
          repository: f,
          today: DateTime(2026, 12, 11),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text('Share Correct Details'));
    await t.pumpAndSettle();
    await t.tap(find.text('Share Correct Details'));
    await t.pumpAndSettle();
    expect(find.text('Share Your Payment Details'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
