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
  String input = "";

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

  void _onNumberPressed(String value) {
    setState(() {
      input += value;
    });
  }

  void _onClear() {
    setState(() {
      input = "";
    });
  }

  void _onSend() {
    _connectAndPrint("$input");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Printing Input: $input")),
    );

    _onClear();
  }

  Future<void> _connectAndPrint(String value) async {
    List<int> bytes = [
      27, 33, 0,
      ...'$value\n'.codeUnits,
      27, 100, 4,
    ];

    if (selectedDevice != null) {
      await bluetooth.connect(selectedDevice!);
      bluetooth.printCustom(value, 2, 1);
      bluetooth.printNewLine();
      bluetooth.paperCut();
    } else {
      await saveToFile(bytes);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Saved ESC/POS data to Download/print_test.bin")),
      );
    }
  }

  Widget _buildButton(String text, {Color? color, VoidCallback? onPressed}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(24),
        backgroundColor: color ?? Colors.blue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: onPressed ?? () => _onNumberPressed(text),
      child: Text(
        text,
        style: TextStyle(fontSize: 24, color: Colors.white),
      ),
    );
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
          children: [
            // Section 1: Printer selection
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text("Hello World", style: TextStyle(fontSize: 20)),
                SizedBox(height: 30),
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
                // SizedBox(height: 20),
                // ElevatedButton.icon(
                //   icon: Icon(Icons.print),
                //   label: Text("Print Test"),
                //   onPressed: _connectAndPrint,
                // ),
              ],
            ),

            SizedBox(height: 30),

            // Section 2: Number Pad
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Display input
                  Container(
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.all(20),
                    child: Text(
                      input,
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                  ),

                  // Keypad
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      padding: EdgeInsets.all(16),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        for (var i = 1; i <= 9; i++)
                          _buildButton(i.toString()),
                        _buildButton("C", color: Colors.red, onPressed: _onClear),
                        _buildButton("0"),
                        _buildButton("Send", color: Colors.green, onPressed: _onSend),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
