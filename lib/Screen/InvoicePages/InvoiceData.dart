import 'package:shared_preferences/shared_preferences.dart';

class InvoiceData {
  static const String _invoiceKey = 'invoice_data';

  static Future<void> saveInvoiceData(
  String invoiceId, // Pass the invoice ID
  List<Map<String, dynamic>> addedItems,
  List<Map<String, dynamic>> returnedItems,
  List<Map<String, dynamic>> freeIssue,
  double cash,
  double cheque,
  double balance,
  double totalPrice,
  double totalReturn,
  double totalDiscount,
  double total,
  String route,
  String name,
  String address,
) async {
  final prefs = await SharedPreferences.getInstance();
  final existingInvoices = prefs.getString(_invoiceKey);
  String invoiceString = '';

  if (existingInvoices != null) {
    final existingInvoicesList = existingInvoices.split('||');

    // Find and update the existing invoice
    for (var invoice in existingInvoicesList) {
      final invoiceMap = _parseMap(invoice);
      if (invoiceMap['id'] == invoiceId) {
        // Update the invoice data
        invoiceMap['addedItems'] = addedItems;
        invoiceMap['returnedItems'] = returnedItems;
        invoiceMap['freeIssue'] = freeIssue;
        invoiceMap['cash'] = cash;
        invoiceMap['cheque'] = cheque;
        invoiceMap['balance'] = balance;
        invoiceMap['totalPrice'] = totalPrice;
        invoiceMap['totalReturn'] = totalReturn;
        invoiceMap['totalDiscount'] = totalDiscount;
        invoiceMap['total'] = total;
        invoiceMap['route'] = route;
        invoiceMap['name'] = name;
        invoiceMap['address'] = address;

        // Construct the updated string representation
        invoiceString = invoiceMap.entries.map((entry) {
          return '${entry.key}:${entry.value.toString()}';
        }).join('||');
        break;
      }
    }

    // Replace the updated invoice in the list
    existingInvoicesList.removeWhere((invoice) => _parseMap(invoice)['id'] == invoiceId);
    existingInvoicesList.add(invoiceString);
    await prefs.setString(_invoiceKey, existingInvoicesList.join('||'));
  }
}

  static Future<List<Map<String, dynamic>>> getInvoiceData() async {
  final prefs = await SharedPreferences.getInstance();
  final invoiceData = prefs.getString(_invoiceKey);
  if (invoiceData != null) {
    final invoices = invoiceData.split('||');
    return invoices.map((e) => _parseMap(e)).toList();
  } else {
    return [];
  }
}

  static Future<void> removeInvoiceData(String invoiceId) async {
    final prefs = await SharedPreferences.getInstance();
    final existingInvoices = prefs.getString(_invoiceKey);
    
    if (existingInvoices != null) {
      final existingInvoicesList = existingInvoices.split('||');
      existingInvoicesList.removeWhere((invoice) {
        final invoiceMap = _parseMap(invoice);
        return invoiceMap['id'] == invoiceId; // Remove the invoice with the matching ID
      });
      await prefs.setString(_invoiceKey, existingInvoicesList.join('||'));
    }
  }

  static Map<String, dynamic> _parseMap(String mapString) {
  final map = <String, dynamic>{};
  for (var pair in mapString.split(',')) {
    final keyValue = pair.split(':');
    if (keyValue.length == 2) {
      String key = keyValue[0].trim();
      String value = keyValue[1].trim();

      // Handle different types based on the key
      if (key == 'addedItems' || key == 'returnedItems' || key == 'freeIssue') {
        // Convert string representation of list back to list of maps
        map[key] = _parseList(value);
      } else if (value.contains('.')) {
        // Convert to double if it contains a decimal point
        map[key] = double.tryParse(value) ?? 0;
      } else {
        // Otherwise, treat it as a string
        map[key] = value;
      }
    }
  }
  return map;
}

static List<Map<String, dynamic>> _parseList(String listString) {
  // Assuming the list is stored as a string representation of a list of maps
  // Example: "[{itemName: 'Item1', quantity: 2}, {itemName: 'Item2', quantity: 3}]"
  final List<Map<String, dynamic>> list = [];
  // Split by '},' to separate items
  final items = listString.split('},');
  for (var item in items) {
    // Clean up the item string and parse it
    item = item.replaceAll(RegExp(r'[\[\]{}]'), '').trim();
    final itemMap = <String, dynamic>{};
    for (var pair in item.split(',')) {
      final keyValue = pair.split(':');
      if (keyValue.length == 2) {
        String key = keyValue[0].trim();
        String value = keyValue[1].trim();
        itemMap[key] = value;
      }
    }
    list.add(itemMap);
  }
  return list;
}


}