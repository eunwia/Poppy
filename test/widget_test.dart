import 'package:flutter_test/flutter_test.dart';
import 'package:poppy/main.dart';
import 'package:poppy/models/poppy_models.dart';
import 'package:poppy/state/poppy_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PoppyStore calculates totals and syncs checked items', () async {
    final store = PoppyStore();
    await store.load();

    await store.addTransaction(
      type: TransactionType.payday,
      amount: 5000,
      date: DateTime(2026, 12, 25),
      note: 'Payday',
    );
    await store.addItem(
      name: 'Kettle',
      price: 1200,
      category: ItemCategory.appliances,
      timing: BuyTiming.thisPayday,
    );
    await store.addItem(
      name: 'Lamp',
      price: 800,
      category: ItemCategory.household,
      timing: BuyTiming.later,
    );

    expect(store.moneyLeft, 5000);
    expect(store.toBuyTotal, 1200);
    expect(store.freeToUse, 3800);

    // Checking Kettle logs 1200 as spent and removes it from To buy.
    final kettleId = store.items.firstWhere((e) => e.name == 'Kettle').id;
    final checked = await store.toggleItemChecked(kettleId);
    expect(checked, isTrue);
    expect(store.moneyLeft, 3800);
    expect(store.toBuyTotal, 0);
    expect(store.freeToUse, 3800);
    expect(store.transactions.length, 2);

    // Unchecking Kettle removes the spent entry.
    final unchecked = await store.toggleItemChecked(kettleId);
    expect(unchecked, isFalse);
    expect(store.moneyLeft, 5000);
    expect(store.toBuyTotal, 1200);
    expect(store.transactions.length, 1);

    // Re-check and archive moves Kettle to archivedItems with timestamp.
    await store.toggleItemChecked(kettleId);
    final archivedCount = await store.archiveBoughtItems();
    expect(archivedCount, 1);
    expect(store.items.length, 1);
    expect(store.archivedItems.length, 1);
    expect(store.archivedItems.first.name, 'Kettle');
    expect(store.archivedItems.first.archivedAt, isNotNull);
  });

  testWidgets('Poppy bottom tabs navigate between Buy, Money, and History', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('Money left'), findsWidgets);
    expect(find.text('+ Add item'), findsOneWidget);

    await tester.tap(find.text('Money'));
    await tester.pumpAndSettle();
    expect(find.text('Log it'), findsOneWidget);
    expect(find.text('Free to use'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Work day'), findsOneWidget);
    expect(find.text('Holiday'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
  });
}
