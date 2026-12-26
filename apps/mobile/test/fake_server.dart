import 'dart:typed_data';

typedef Json = Map<String, dynamic>;

/// The products of one account, with the same sync rules as the real API.
class FakeServer {
  final products = <String, Json>{};
  final images = <String, Uint8List>{};
  final _done = <String, Json>{};
  int _seq = 0;

  /// How often each operation arrived.
  final received = <String>[];

  /// Refuses every operation, like a server with stricter rules.
  bool rejectAll = false;

  String newImage(Uint8List image) {
    final key = 'receipts/me/${images.length + 1}';
    images[key] = image;
    return key;
  }

  Json pull(int cursor) {
    final changes =
        products.values.where((p) => p['seq'] as int > cursor).toList()
          ..sort((a, b) => (a['seq'] as int).compareTo(b['seq'] as int));
    // Small pages, so tests always cover more than one.
    final page = changes.take(2).toList();
    return {
      'changes': page,
      'cursor': page.isEmpty ? cursor : page.last['seq'],
      'hasMore': changes.length > 2,
    };
  }

  List<Json> push(List<Json> operations) => [
    for (final operation in operations) _run(operation),
  ];

  Json _run(Json operation) {
    final opId = operation['opId'] as String;
    final id = operation['productId'] as String;
    received.add(opId);
    final result = _done[opId] ??= _apply(operation, id);
    return {'opId': opId, ...result, 'product': products[id]};
  }

  Json _apply(Json operation, String id) {
    const applied = {'status': 'applied', 'conflicts': <Json>[]};
    if (rejectAll) return {'status': 'rejected', 'conflicts': <Json>[]};
    final product = products[id];
    if (operation['type'] == 'create') {
      if (product != null) return applied;
      const time = '2026-12-26T06:00:00.000Z';
      products[id] = {
        ...operation['fields'] as Json,
        'id': id,
        'createdAt': time,
        'updatedAt': time,
        'deletedAt': null,
        'seq': ++_seq,
      };
      return applied;
    }
    if (product == null) return {'status': 'rejected', 'conflicts': <Json>[]};
    products[id] = {...product, 'seq': ++_seq};
    switch (operation['type']) {
      case 'delete':
        products[id]!['deletedAt'] = '2026-12-26T07:00:00.000Z';
        return applied;
      case 'restore':
        products[id]!['deletedAt'] = null;
        return applied;
    }
    final changes = (operation['changes'] as Json).cast<String, Json>();
    if (changes.containsKey('price') != changes.containsKey('currency')) {
      throw StateError('The real API refuses a price without its currency');
    }
    bool changedElsewhere(String field) =>
        changes[field] != null && product[field] != changes[field]!['base'];
    final priceTaken =
        changedElsewhere('price') || changedElsewhere('currency');
    final conflicts = <Json>[];
    for (final MapEntry(:key, :value) in changes.entries) {
      final mine = value['value'];
      if (mine == product[key]) continue;
      final lost =
          product['deletedAt'] != null ||
          (key == 'price' || key == 'currency'
              ? priceTaken
              : changedElsewhere(key));
      if (lost) {
        conflicts.add({'field': key, 'yours': mine, 'saved': product[key]});
      } else {
        products[id]![key] = mine;
      }
    }
    return conflicts.isEmpty
        ? applied
        : {'status': 'conflict', 'conflicts': conflicts};
  }
}
