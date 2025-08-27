import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';

import '../transactions.dart';

class TransactionDB {
  String dbName;

  TransactionDB(this.dbName);
  var s0;
  var s1;

  Future<Database> openDataBase() async {
    var apploca = await getApplicationDocumentsDirectory();
    String dbLocation = join(apploca.path, dbName);

    DatabaseFactory dbFactory = await databaseFactoryIo;
    Database db = await dbFactory.openDatabase(dbLocation);
    //print(db);
    return db;
  }

  Future<int> InsertData(TransactionIPSave statement) async {
    var db = await this.openDataBase();
    var store = intMapStoreFactory.store('expanse');
    var keyid = store.add(db, {
      'ip': statement.ip_address,
      'port': statement.port
    });
    //print(keyid);
    db.close();
    return keyid;
  }

  Future<List<String>> loadAllData() async {
    var db = await this.openDataBase();
    var store = intMapStoreFactory.store('expanse');
    var snapshot = await store.find(db);
    List<String> transactionList;
    if (snapshot.isEmpty) {
      return [];
    } else {
      s0 = snapshot[0]['ip'].toString();
      s1 = snapshot[0]['port'].toString();

      transactionList = [s0, s1];
      return transactionList;
    }

    // var snapshot3 = snapshot[0]['chooseroom'];
    // print(snapshot);
    // print(snapshot3);
    // print(transactionList ?? 'null !!!!');
  }

  Future<bool> DeleteData() async {
    var db = await this.openDataBase();
    var store = intMapStoreFactory.store('expanse');
    var stapshot = await store.delete(db);
    print("$stapshot");
    return true;
  }
}
