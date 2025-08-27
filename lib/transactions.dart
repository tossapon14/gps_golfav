import 'database/transaction_db.dart';

class TransactionIPSave {
  final String ip_address;
  final String port;

  TransactionIPSave({required this.ip_address, required this.port});
  List<String> listIP_port = [];

  void addtransaction(TransactionIPSave statement) async {
    var db = TransactionDB('transaction.db');
    // print(statement.chooseroom);
    // print(statement.date.toIso8601String());

    await db.InsertData(statement);
    //await db.loadAllData();

    //transactionchooseroom.insert(0, statement);
  }

  Future<List<String>> loadData() async {
    var db = TransactionDB('transaction.db');
    listIP_port = await db.loadAllData();
    //print(listIP_port );
    return listIP_port;
  }

  void DeleteData() async {
    var db = TransactionDB('transaction.db');
    await db.DeleteData();
  }
}
