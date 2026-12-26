import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pawket/main.dart';
import 'package:pawket/models/poppy_models.dart';
import 'package:pawket/state/poppy_store.dart';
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

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Home screen widgets'), findsOneWidget);
    expect(find.text('Add summary widget'), findsOneWidget);
    expect(find.text('Add checklist widget'), findsOneWidget);
  });

  testWidgets('Swiping left on To Buy item shows delete and confirms before deleting', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.addItem(
      name: 'Matcha whisk',
      price: 350,
      category: ItemCategory.household,
      timing: BuyTiming.thisPayday,
    );

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('Matcha whisk'), findsOneWidget);

    // Swipe left past dismiss threshold.
    await tester.fling(find.text('Matcha whisk'), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    // Confirmation dialog appears alongside the swipe-left Delete background.
    expect(find.text('Delete item?'), findsOneWidget);
    final topDialog = find.byType(Dialog).last;
    expect(
      find.descendant(of: topDialog, matching: find.text('Cancel')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: topDialog, matching: find.text('Delete')),
      findsOneWidget,
    );

    // Cancel keeps the item.
    await tester.tap(
      find.descendant(of: topDialog, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Matcha whisk'), findsOneWidget);
    expect(store.items.length, 1);

    // Swipe left again and confirm deletion.
    await tester.fling(find.text('Matcha whisk'), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Delete item?'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Delete')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Matcha whisk'), findsNothing);
    expect(store.items, isEmpty);
  });

  testWidgets('Edit item dialog delete icon requires confirmation', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.addItem(
      name: 'Desk lamp',
      price: 650,
      category: ItemCategory.appliances,
      timing: BuyTiming.thisPayday,
    );

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Desk lamp'));
    await tester.pumpAndSettle();
    expect(find.text('Edit item'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete item'));
    await tester.pumpAndSettle();
    expect(find.text('Delete item?'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(store.items.length, 1);

    await tester.tap(find.byTooltip('Delete item'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Delete')),
    );
    await tester.pumpAndSettle();
    expect(store.items, isEmpty);
  });

  testWidgets('History swipe-left and edit sheet delete require confirmation', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.addTransaction(
      type: TransactionType.spent,
      amount: 250,
      date: DateTime(2026, 12, 25),
      note: 'Coffee',
    );

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsOneWidget);

    // Swipe left on transaction row -> confirmation dialog.
    await tester.fling(find.text('Coffee'), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Delete entry?'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(store.transactions.length, 1);

    // Open edit sheet and tap delete icon -> confirmation dialog.
    await tester.tap(find.text('Coffee'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete entry'));
    await tester.pumpAndSettle();
    expect(find.text('Delete entry?'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Delete')),
    );
    await tester.pumpAndSettle();
    expect(store.transactions, isEmpty);
  });

  testWidgets('Item history delete and Calendar clear require confirmation', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.addItem(
      name: 'Tea set',
      price: 900,
      category: ItemCategory.household,
      timing: BuyTiming.thisPayday,
    );
    await store.toggleItemChecked(store.items.first.id);
    await store.archiveBoughtItems();
    await store.setDayMood(DateTime(2026, 12, 25), DayMood.workDay, note: 'Shift');

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    // Item history delete button -> confirmation dialog.
    await tester.tap(find.text('Item history'));
    await tester.pumpAndSettle();
    expect(find.text('Tea set'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete permanently?'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(store.archivedItems.length, 1);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Delete')),
    );
    await tester.pumpAndSettle();
    expect(store.archivedItems, isEmpty);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Calendar day clear button -> confirmation dialog.
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Clear day?'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(store.moodForDate(DateTime(2026, 12, 25)), DayMood.workDay);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog).last, matching: find.text('Clear')),
    );
    await tester.pumpAndSettle();
    expect(store.moodForDate(DateTime(2026, 12, 25)), isNull);
  });

  testWidgets('To Buy separates This payday and Later and supports drag reorder', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.addItem(
      name: 'First',
      price: 100,
      category: ItemCategory.groceries,
      timing: BuyTiming.thisPayday,
    );
    await store.addItem(
      name: 'Second',
      price: 200,
      category: ItemCategory.food,
      timing: BuyTiming.thisPayday,
    );
    await store.addItem(
      name: 'Later item',
      price: 300,
      category: ItemCategory.household,
      timing: BuyTiming.later,
    );

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('This payday (2)'), findsOneWidget);
    expect(find.text('Later (1)'), findsOneWidget);
    expect(find.byIcon(Icons.drag_indicator_rounded), findsNWidgets(3));

    // Reorder the two This payday items in the store and verify order updates.
    final paydaySubset = store.items
        .where((e) => !e.isChecked && e.timing == BuyTiming.thisPayday)
        .toList();
    expect(paydaySubset.map((e) => e.name).toList(), ['Second', 'First']);

    await store.reorderItems(paydaySubset, 0, 1);
    await tester.pumpAndSettle();

    final reorderedPayday = store.items
        .where((e) => !e.isChecked && e.timing == BuyTiming.thisPayday)
        .toList();
    expect(reorderedPayday.map((e) => e.name).toList(), ['First', 'Second']);
    // Later item remains intact.
    expect(
      store.items.where((e) => e.timing == BuyTiming.later).single.name,
      'Later item',
    );
  });

  testWidgets('App lock supports PIN unlock, text unlock, and confirmed disable', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.setAppLock(type: AppLockType.pin, secret: '1234');

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    // AppLockScreen should be shown with PIN pad.
    expect(find.text('Enter PIN'), findsOneWidget);

    // Wrong PIN shows error.
    for (final d in ['9', '9', '9', '9']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();
    expect(find.text('Wrong PIN, try again!'), findsOneWidget);

    // Correct PIN unlocks to To Buy screen.
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();
    expect(find.text('Money left'), findsWidgets);

    // Navigate to Profile: Lock app now instantly locks the app.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Enabled · Numerical PIN'), findsOneWidget);

    await tester.ensureVisible(find.text('Lock app now'));
    await tester.tap(find.text('Lock app now'));
    await tester.pumpAndSettle();
    expect(find.text('Enter PIN'), findsOneWidget);

    // Unlock again and navigate back to Profile.
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Enabled · Numerical PIN'), findsOneWidget);

    // Change lock & Turn off require passcode verification.

    await tester.ensureVisible(find.text('Change lock'));
    await tester.tap(find.text('Change lock'));
    await tester.pumpAndSettle();
    expect(find.text('Verify passcode'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '0000');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect PIN. Try again.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Change app lock'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(Dialog).last,
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();

    // Turn off requires passcode verification first, then confirmation dialog.
    await tester.ensureVisible(find.text('Turn off'));
    await tester.tap(find.text('Turn off'));
    await tester.pumpAndSettle();
    expect(find.text('Verify passcode'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Turn off app lock?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(Dialog).last,
        matching: find.text('Turn off'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.isAppLockEnabled, isFalse);
    expect(find.text('Set up app lock'), findsOneWidget);

    // When app lock is off, Set up app lock opens directly without verification.
    await tester.ensureVisible(find.text('Set up app lock'));
    await tester.tap(find.text('Set up app lock'));
    await tester.pumpAndSettle();
    expect(find.text('Verify passcode'), findsNothing);
    expect(find.text('Set up app lock'), findsWidgets);
  });

  testWidgets('Checklist widget slider switches between General and Online shopping', (
    tester,
  ) async {
    final store = PoppyStore();
    await store.load();
    await store.addItem(
      name: 'Rice',
      price: 500,
      category: ItemCategory.groceries,
      timing: BuyTiming.thisPayday,
    );
    await store.addItem(
      name: 'Phone case',
      price: 150,
      category: ItemCategory.onlineShopping,
      timing: BuyTiming.thisPayday,
      platform: OnlinePlatform.shopee,
    );

    await tester.pumpWidget(PoppyApp(store: store, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Default is General: shows Rice, not Phone case.
    expect(find.text('To Buy · General'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('Phone case'), findsNothing);

    // Switch slider to Online shopping: shows Phone case, not Rice.
    await tester.ensureVisible(find.text('Online shopping'));
    await tester.tap(find.text('Online shopping'));
    await tester.pumpAndSettle();

    expect(find.text('To Buy · Online'), findsOneWidget);
    expect(find.text('Phone case'), findsOneWidget);
    expect(find.text('Rice'), findsNothing);
  });
}
