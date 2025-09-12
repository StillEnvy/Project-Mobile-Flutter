import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'dart:io';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> devices = [];
  BluetoothDevice? selectedDevice;

  @override
  void initState() {
    super.initState();
    _initBluetooth();
  }

  Future<void> _initBluetooth() async {
    devices = await bluetooth.getBondedDevices();
    setState(() {});
  }

  Future<void> saveToFile(List<int> bytes) async {
    final file = File("/storage/emulated/0/Download/print_test.bin");
    await file.writeAsBytes(bytes);
    print("Saved ESC/POS data to print_test.bin");
  }

  Future<void> _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
  }

  Future<void> _connectAndPrint() async {
    List<int> bytes = [
      27, 33, 0,
      ...'Hello World\n'.codeUnits,
      27, 100, 4,
    ];

    if (selectedDevice != null) {
      await bluetooth.connect(selectedDevice!);
      bluetooth.printCustom("Hello World", 2, 1);
      bluetooth.printNewLine();
      bluetooth.paperCut();
    } else {
      await saveToFile(bytes);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Saved ESC/POS data to Download/print_test.bin")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Home"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _logout(context),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Hello World.", style: TextStyle(fontSize: 20)),
            SizedBox(height: 30),

            // Dropdown for selecting printer
            DropdownButton<BluetoothDevice>(
              hint: Text("Select Printer"),
              value: selectedDevice,
              items: devices.map((device) {
                return DropdownMenuItem(
                  child: Text(device.name ?? ""),
                  value: device,
                );
              }).toList(),
              onChanged: (device) {
                setState(() {
                  selectedDevice = device;
                });
              },
            ),
            SizedBox(height: 20),

            // Print button
            ElevatedButton.icon(
              icon: Icon(Icons.print),
              label: Text("Print Test"),
              onPressed: _connectAndPrint,
            ),
          ],
        ),
      ),
    );
  }
}
