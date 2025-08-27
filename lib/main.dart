// @dart=2.9
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:gps_golfav/InputIP.dart';
import 'package:gps_golfav/transactions.dart';
import 'package:location/location.dart';

import 'customMarker.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Maps',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MyHomePage(
        title: 'SmartCar',
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({this.title});
  final String title;

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  StreamSubscription _locationSubscription;
  Location _locationTracker = Location();
  List<Marker> markers = [];
  Marker marker;
  Circle circle;
  GoogleMapController _controller;

  bool _onconnectbutton = false;
  bool _onconnectcommand = true;
  bool portinput = true;
  StreamSubscription iomessage;
  List<int> onePress = [0, 0, 0, 0, 0, 0, 0, 0];
  List<int> buttonColors = [1, 1, 1, 1, 1, 1, 1, 1];
  String comButton = "";
  String ipconnect;
  String recv;
  // late IO.Socket socket;
  Socket socket;
  Socket socket_send;
  String Message_socket;
  int data = 1;
  var sd;
  bool go_stop = true; //true == 'go'
  bool connectStatus = false;
  String IP = "";
  int port = 0;
  bool firstconnnect = true;

  String recvConnect = "idle|idle from StationApp";

  Color _changeColors(int color) {
    switch (color) {
      case 1:
        {
          return Colors.blueGrey;
        }

      case 2:
        {
          return Colors.redAccent;
        }

      case 3:
        {
          return Colors.greenAccent;
        }
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> sendMesssage(String message) async {
    Message_socket = message;
    socket.write(Message_socket);
    // try {
    //   await Socket.connect(IP, port).then((sock) {
    //     socket_send = sock;
    //     socket_send.listen(dataHandler,
    //         onError: errorHandler, onDone: sendsocket, cancelOnError: false);
    //   });
    // } on Exception catch (_) {
    //   print("error");
    // }
  }

  void dataHandler(data) {
    recv = new String.fromCharCodes(data);
    if (firstconnnect) {
      if (recv == recvConnect) {
        print(recv);
        setState(() {
          connectStatus = true;
        });
      } else {
        print("disconnct ${recv}");
        setState(() {
          connectStatus = false;
        });
      }
      firstconnnect = false;
    } else {
      print(recv);
    }

    // recvdata(recv);
  }

  void errorHandler(error, StackTrace trace) {
    print(error);
    socket.destroy();
  }

  void doneHandler() {
    socket.destroy();
  }

  void pressbutton(String buttom) {
    comButton = comButton + buttom + ",";
  }

  Future<void> connect() async {
    List listData =
        await TransactionIPSave(ip_address: "192.168.101.2", port: "8555")
            .loadData();
    print(listData);
    setState(() {
      IP = listData[0].toString();
      port = int.parse(listData[1]);
    });

    if (connectStatus != true && listData.isNotEmpty) {
      Socket.connect(IP, port).then((Socket sock) {
        socket = sock;
        socket.listen(dataHandler,
            onError: errorHandler, onDone: doneHandler, cancelOnError: false);
      });
    } else {
      for (int i = 0; i < 8; i++) {
        buttonColors[i] = 1;
        onePress[i] = 0;
        go_stop = true;
      }
      comButton = "";
      firstconnnect = false;
      setState(() {
        connectStatus = false;
      });
    }
  }

  // recvdata(String data) {
  //   if(){

  //   }
  // }

  static final CameraPosition initialLocation = CameraPosition(
    target: LatLng(12.927180, 100.867853),
    zoom: 16,
  );

  Future<Uint8List> getMarker() async {
    ByteData byteData =
        await DefaultAssetBundle.of(context).load("assets/car_icon.png");
    return byteData.buffer.asUint8List();
  }

  void updateMarkerAndCircle(LocationData newLocalData, Uint8List imageData) {
    LatLng latlng = LatLng(newLocalData.latitude, newLocalData.longitude);
    marker = Marker(
        markerId: MarkerId("home"),
        position: latlng,
        rotation: newLocalData.heading,
        draggable: false,
        zIndex: 2,
        flat: true,
        anchor: Offset(0.5, 0.5),
        icon: BitmapDescriptor.fromBytes(imageData));
    circle = Circle(
        circleId: CircleId("car"),
        radius: newLocalData.accuracy,
        zIndex: 1,
        strokeColor: Colors.blue,
        center: latlng,
        fillColor: Colors.blue.withAlpha(70));

    if (markers.length > 4) {
      markers.removeLast();
      setState(() {
        markers.add(marker);
      });
    } else {
      setState(() {
        markers.add(marker);
      });
    }
  }

  void getCurrentLocation() async {
    try {
      Uint8List imageData = await getMarker();
      var location = await _locationTracker.getLocation();
      //print(location);

      updateMarkerAndCircle(location, imageData);
      // _locationSubscription =
      //     _locationTracker.onLocationChanged.listen((event) {
      //   print(event.latitude);
      //   print(event.longitude);
      // });

      _locationSubscription =
          _locationTracker.onLocationChanged.listen((newLocalData) {
        if (_controller != null) {
          _controller.animateCamera(CameraUpdate.newCameraPosition(
              new CameraPosition(
                  bearing: 192.8334901395799,
                  target: LatLng(newLocalData.latitude, newLocalData.longitude),
                  tilt: 0,
                  zoom: 18.00)));
          updateMarkerAndCircle(newLocalData, imageData);
        }
      });
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        debugPrint("Permission Denied");
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    marker = Marker(
      markerId: MarkerId("home"),
    );
    circle = Circle(
      circleId: CircleId("car"),
    );
    intilize();
    loaddata();
  }

  void loaddata() async {
    List listIP =
        await TransactionIPSave(ip_address: "192.168.101.2", port: "8555")
            .loadData();
    setState(() {
      IP = listIP[0].toString();
      port = int.parse(listIP[1]);
    });

    print(listIP);
  }

  void intilize() async {
    Marker station1 = Marker(
        markerId: MarkerId("station1"),
        position: LatLng(12.926532, 100.867805),
        infoWindow: InfoWindow(title: "station 1"),
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet));
    Marker station2 = Marker(
        markerId: MarkerId("station2"),
        position: LatLng(12.927426, 100.867930),
        infoWindow: InfoWindow(title: "station 2"),
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet));
    Marker station3 = Marker(
        markerId: MarkerId("station3"),
        position: LatLng(12.928414, 100.867953),
        infoWindow: InfoWindow(title: "station 3"),
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet));
    Marker station4 = Marker(
        markerId: MarkerId("station4"),
        position: LatLng(12.928853, 100.867417),
        infoWindow: InfoWindow(title: "station 4"),
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet));

    markers = [station1, station2, station3, station4];
  }

  @override
  void dispose() {
    if (_locationSubscription != null) {
      _locationSubscription.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Row(
            children: [
              FloatingActionButton(
                  mini: true,
                  backgroundColor:
                      connectStatus ? Colors.greenAccent : Colors.red,
                  child: Icon(Icons.power_settings_new),
                  onPressed: () {
                    connect();
                  }),
              SizedBox(width: 10),
              PopupMenuButton(
                itemBuilder: (BuildContext context) {
                  return [
                    const PopupMenuItem(
                      child: Text('วิธีใช้'),
                      value: 0,
                    ),
                    const PopupMenuItem(
                      child: Text('ตั้งค่า'),
                      value: 1,
                    )
                  ];
                },
                onSelected: (result) {
                  if (result == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => InputIP()),
                    );
                  }
                },
              ),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
              flex: 4,
              child: Container(
                color: Colors.amber,
              )
              // child: Stack(
              //   children: [
              //     GoogleMap(
              //       mapType: MapType.normal,
              //       initialCameraPosition: initialLocation,
              //       markers: markers.map((e) => e).toSet(),
              //       circles: Set.of((circle != null) ? [circle] : []),
              //       onMapCreated: (GoogleMapController controller) {
              //         _controller = controller;
              //       },
              //     ),
              //     Positioned(
              //       child: FloatingActionButton(
              //           child: Icon(Icons.location_searching),
              //           onPressed: () {
              //             getCurrentLocation();
              //           }),
              //       right: 10,
              //       top: 220,
              //     ),
              //   ],
              // ),
              ),
          Expanded(
              flex: 3,
              child: Container(
                color: Colors.blue[100],
                child: Column(
                  children: [
                    Container(
                        margin: EdgeInsets.only(left: 50, right: 50, top: 20),
                        // color: Colors.red,
                        height: 120,
                        width: MediaQuery.of(context).size.width,
                        child: Column(
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[0] == 0)
                                              pressbutton("1");
                                            setState(() {
                                              buttonColors[0] = 2;
                                            });
                                            onePress[0] = 1;
                                            print(buttonColors[0]);
                                          }
                                        : null,
                                    child: Text('1'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[0]),
                                    )),
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[1] == 0)
                                              pressbutton("2");
                                            setState(() {
                                              buttonColors[1] = 2;
                                            });
                                            onePress[1] = 1;
                                          }
                                        : null,
                                    child: Text('2'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[1]),
                                    )),
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[2] == 0)
                                              pressbutton("3");
                                            setState(() {
                                              buttonColors[2] = 2;
                                            });
                                            onePress[2] = 1;
                                          }
                                        : null,
                                    child: Text('3'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[2]),
                                    )),
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[3] == 0)
                                              pressbutton("4");
                                            setState(() {
                                              buttonColors[3] = 2;
                                            });
                                            onePress[3] = 1;
                                          }
                                        : null,
                                    child: Text('4'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[3]),
                                    )),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[4] == 0)
                                              pressbutton("5");
                                            setState(() {
                                              buttonColors[4] = 2;
                                            });
                                            onePress[4] = 1;
                                          }
                                        : null,
                                    child: Text('5'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[4]),
                                    )),
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[5] == 0)
                                              pressbutton("6");
                                            setState(() {
                                              buttonColors[5] = 2;
                                            });
                                            onePress[5] = 1;
                                          }
                                        : null,
                                    child: Text('6'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[5]),
                                    )),
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[6] == 0)
                                              pressbutton("7");
                                            setState(() {
                                              buttonColors[6] = 2;
                                            });
                                            onePress[6] = 1;
                                          }
                                        : null,
                                    child: Text('7'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[6]),
                                    )),
                                ElevatedButton(
                                    onPressed: connectStatus
                                        ? () {
                                            if (onePress[7] == 0)
                                              pressbutton("8");
                                            setState(() {
                                              buttonColors[7] = 2;
                                            });
                                            onePress[7] = 1;
                                          }
                                        : null,
                                    child: Text('8'),
                                    style: ElevatedButton.styleFrom(
                                      primary: _changeColors(buttonColors[7]),
                                    )),
                              ],
                            ),
                          ],
                        )),
                    Container(
                        padding: EdgeInsets.only(left: 60, right: 60),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: comButton.isNotEmpty
                                  ? () {
                                      comButton = comButton.substring(
                                          0, comButton.length - 1);
                                      print(go_stop);
                                      if (go_stop)
                                        sendMesssage(
                                            '{"command":"go","position":"${comButton}"}');
                                      else
                                        sendMesssage(
                                            '{"command":"stop","position":"${comButton}"}');
                                      comButton = comButton + ",";
                                      setState(() {
                                        go_stop = !go_stop; // true == "go"
                                      });
                                    }
                                  : null,
                              child: Text(go_stop ? 'GO' : 'STOP'),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.blueGrey,
                              ),
                            ),
                            ElevatedButton(
                              onPressed: comButton.isNotEmpty
                                  ? () {
                                      comButton = comButton.substring(
                                          0, comButton.length - 1);
                                      sendMesssage(
                                          '{"command":"next","position":"${comButton}"}');
                                      comButton = comButton + ",";
                                    }
                                  : null,
                              child: Text('NEXT'),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.blueGrey,
                              ),
                            ),
                            ElevatedButton(
                              onPressed: connectStatus
                                  ? () {
                                      setState(() {
                                        for (int i = 0; i < 8; i++) {
                                          buttonColors[i] = 1;
                                          onePress[i] = 0;
                                          go_stop = true;
                                        }
                                      });
                                      comButton = "";
                                    }
                                  : null,
                              child: Text('CLR ALL'),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.blueGrey,
                              ),
                            ),
                          ],
                        )),
                    Container(
                        padding: EdgeInsets.only(left: 60, right: 60),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            ElevatedButton(
                              onPressed: comButton.isNotEmpty
                                  ? () => sendMesssage('data pause')
                                  : null,
                              child: Text('PAUSE'),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.blueGrey,
                              ),
                            ),
                            ElevatedButton(
                              onPressed: connectStatus
                                  ? () => sendMesssage(
                                      '{"command":"home","position":"0"}')
                                  : null,
                              child: Text('HOME'),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.blueGrey,
                              ),
                            ),
                          ],
                        )),
                    Text("Connect ${IP} : ${port}")
                  ],
                ),
              ))
        ],
      ),
    );
  }
}
