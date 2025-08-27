import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:gps_golfav/transactions.dart';
// ignore: import_of_legacy_library_into_null_safe
import 'package:regexed_validator/regexed_validator.dart';

class InputIP extends StatefulWidget {
  const InputIP({Key? key}) : super(key: key);

  @override
  _InputIPState createState() => _InputIPState();
}

class _InputIPState extends State<InputIP> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey2 = GlobalKey<FormState>();
  bool portinput = true;
  late String ip_address;
  late String port;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Input Ip Adress"),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: new LinearGradient(
            colors: [
              Color.fromRGBO(212, 249, 251, 0.9),
              Color.fromRGBO(154, 244, 251, 0.9),
            ],
            begin: FractionalOffset.topCenter,
            end: FractionalOffset.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                margin: EdgeInsets.only(
                  left: 40,
                  bottom: 10,
                ),
                color: Colors.blueAccent,
                padding: EdgeInsets.all(8.0),
                height: 50,
                width: MediaQuery.of(context).size.width,
                child: Text(
                  'IPADDRESS OF ROBOT',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
              Form(
                key: _formKey,
                child: TextFormField(
                    validator: (value) {
                      if (value!.isEmpty)
                        return 'Input cannot be empty!';
                      else if (!validator.ip(value))
                        return 'ip address not corract';
                      else
                        return null;
                    },
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintStyle: TextStyle(color: Colors.black45),
                      hintText: "ex 192.162.1.1",
                      labelText: "IP address",
                      errorStyle: TextStyle(color: Colors.redAccent),
                      border: OutlineInputBorder(),
                      icon: Icon(Icons.wifi),
                    ),
                    onSaved: (String? value) {
                      ip_address = value!;
                      print(value);
                    }),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                margin: EdgeInsets.only(
                  left: 40,
                  bottom: 10,
                ),
                color: Colors.blueAccent,
                padding: EdgeInsets.all(8.0),
                height: 50,
                width: MediaQuery.of(context).size.width,
                child: Text(
                  'PORT',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
              Form(
                key: _formKey2,
                child: TextFormField(
                  validator: (value) {
                    if (value!.isEmpty)
                      return "Please enter port";
                    else {
                      final v = int.tryParse(value);
                      if (v == null)
                        return 'Please enter an integer!';
                      else
                        return null;
                    }
                  },
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintStyle: TextStyle(color: Colors.black45),
                    hintText: "ex 8555",
                    labelText: "IP Port",
                    errorText: portinput ? null : "Please enter an integer!",
                    errorStyle: TextStyle(color: Colors.redAccent),
                    border: OutlineInputBorder(),
                    icon: Icon(Icons.wifi),
                  ),
                  onChanged: (data) {
                    final v = int.tryParse(data);
                    log("$v");
                    if (v == null) {
                      setState(() => portinput = false);
                    } else {
                      setState(() => portinput = true);
                    }
                  },
                  onSaved: (value) => port = value!,
                ),
              ),
              SizedBox(
                height: 30,
              ),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                  }
                  if (_formKey2.currentState!.validate()) {
                    _formKey2.currentState!.save();
                  }
                  if (ip_address.isNotEmpty && port.isNotEmpty) {
                   TransactionIPSave statement = TransactionIPSave(ip_address: ip_address, port: port);
                   statement.DeleteData();
                   statement.addtransaction(statement);
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                    child: Text(
                      'press',
                      style: TextStyle(
                        fontSize: 20,
                      ),
                    ),
                  ),
                  height: 50,
                  width: MediaQuery.of(context).size.width,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
