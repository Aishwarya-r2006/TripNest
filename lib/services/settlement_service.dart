import '../data/models/settlement.dart';
import '../data/models/trip.dart';

class SettlementService {
  static List<Settlement> calculateMinimumSettlements(Trip trip) {
    final balances = <String, double>{};

    for (final participant in trip.participants) {
      balances[participant.id] = 0;
    }

    for (final expense in trip.expenses.where((e) => !e.isDeleted)) {
      balances[expense.paidById] = (balances[expense.paidById] ?? 0) + expense.amount;
      for (final split in expense.splits) {
        balances[split.participantId] = (balances[split.participantId] ?? 0) - split.amount;
      }
    }

    final debtors = <MapEntry<String, double>>[];
    final creditors = <MapEntry<String, double>>[];

    balances.forEach((id, balance) {
      if (balance < -0.01) debtors.add(MapEntry(id, -balance));
      if (balance > 0.01) creditors.add(MapEntry(id, balance));
    });

    debtors.sort((a, b) => b.value.compareTo(a.value));
    creditors.sort((a, b) => b.value.compareTo(a.value));

    int i = 0;
    int j = 0;
    final settlements = <Settlement>[];

    while (i < debtors.length && j < creditors.length) {
      final amount = debtors[i].value < creditors[j].value ? debtors[i].value : creditors[j].value;
      settlements.add(Settlement(
        id: '${trip.id}_${debtors[i].key}_${creditors[j].key}_${settlements.length}',
        fromId: debtors[i].key,
        toId: creditors[j].key,
        amount: double.parse(amount.toStringAsFixed(2)),
      ));

      debtors[i] = MapEntry(debtors[i].key, debtors[i].value - amount);
      creditors[j] = MapEntry(creditors[j].key, creditors[j].value - amount);
      if (debtors[i].value <= 0.01) i++;
      if (creditors[j].value <= 0.01) j++;
    }

    return settlements;
  }

  static List<double> equalSplit(double amount, int count) {
    if (count <= 0) throw ArgumentError('Members cannot be empty');
    final each = amount / count;
    return List.generate(count, (_) => double.parse(each.toStringAsFixed(2)));
  }
}
