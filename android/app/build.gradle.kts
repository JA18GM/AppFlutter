import 'package:flutter/material.dart';
import 'package:esc_pos_bluetooth/esc_pos_bluetooth.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart'; 
import 'package:permission_handler/permission_handler.dart';

class BluetoothPrintScreen extends StatefulWidget {
  const BluetoothPrintScreen({super.key});

  @override
  State<BluetoothPrintScreen> createState() => _BluetoothPrintScreenState();
}

class _BluetoothPrintScreenState extends State<BluetoothPrintScreen> {
  final PrinterBluetoothManager printerManager = PrinterBluetoothManager();
  List<PrinterBluetooth> _devices = [];
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    // 1. ESCUCHA EL ESTADO DEL ESCANEO (Mejora: para saber cuándo se detiene)
    printerManager.state.listen((state) {
      if (mounted && state == BluetoothManager.STATE_STOPPED) {
        setState(() {
          _isScanning = false;
        });
      }
    });
    
    _startScan();
  }
  
  // No olvides limpiar los recursos
  @override
  void dispose() {
    printerManager.stopScan();
    super.dispose();
  }

  Future<void> _startScan() async {
    // Limpia la lista al iniciar un nuevo escaneo
    setState(() {
      _isScanning = true;
      _devices = [];
    });

    // 1. SOLICITAR PERMISOS
    // Se añade `locationWhenInUse` ya que es a menudo necesario para el escaneo.
    var status = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    // Comprueba si los permisos críticos fueron denegados
    if (status[Permission.bluetoothScan] != PermissionStatus.granted ||
        status[Permission.bluetoothConnect] != PermissionStatus.granted) {
      setState(() => _isScanning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permisos de Bluetooth denegados.')),
      );
      return;
    }

    // 2. VERIFICAR EL ESTADO DEL BLUETOOTH (NUEVA CORRECCIÓN)
    final BluetoothStatus btStatus = await printerManager.checkState();

    if (btStatus != BluetoothStatus.on) {
      setState(() => _isScanning = false);
      // Muestra un mensaje para que el usuario encienda el Bluetooth
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, enciende el Bluetooth para escanear.')),
      );
      return;
    }

    // 3. INICIAR ESCANEO
    printerManager.startScan(const Duration(seconds: 4));

    // 4. ESCUCHAR LOS RESULTADOS
    // Se hace la limpieza de dispositivos duplicados internamente en la librería,
    // pero actualizamos el estado para mostrarlos.
    printerManager.scanResults.listen((devices) {
      if (mounted) {
        setState(() {
          // Asigna los dispositivos encontrados
          _devices = devices; 
        });
      }
    });

    // La variable _isScanning ahora se pone en 'false' a través del listener de printerManager.state
  }
  
  // La función _printTicket(PrinterBluetooth printer) queda IGUAL, es correcta.
  Future<void> _printTicket(PrinterBluetooth printer) async {
    printerManager.selectPrinter(printer);

    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    final List<int> ticket = [];

    ticket.addAll(generator.text('Tienda Online Jesús',
        styles: const PosStyles(align: PosAlign.center, bold: true)));
    ticket.addAll(generator.text('-----------------------------'));
    ticket.addAll(generator.text('Producto: Paleta'));
    ticket.addAll(generator.text('Precio: \$2.00'));
    ticket.addAll(generator.text('Cantidad: 1'));
    ticket.addAll(generator.text('-----------------------------'));
    ticket.addAll(generator.text('Gracias por tu compra!',
        styles: const PosStyles(align: PosAlign.center)));
    ticket.addAll(generator.feed(2));
    ticket.addAll(generator.cut());

    final result = await printerManager.printTicket(ticket);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Resultado: ${result.msg}')),
    );
  }

  // El Widget build() queda IGUAL, es correcto.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impresión por Bluetooth')),
      body: _isScanning
          ? const Center(child: CircularProgressIndicator())
          : _devices.isEmpty
              ? Center(
                  child: Text(
                    'No se encontraron dispositivos' +
                    (printerManager.state.value != BluetoothManager.STATE_ON 
                      ? '\n(Bluetooth Apagado)' : '')
                  )
                )
              : ListView.builder(
                  itemCount: _devices.length,
                  itemBuilder: (context, index) {
                    final device = _devices[index];
                    return ListTile(
                      title: Text(device.name ?? 'Sin nombre'),
                      subtitle: Text(device.address),
                      trailing: ElevatedButton(
                        onPressed: () => _printTicket(device),
                        child: const Text('Imprimir'),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isScanning ? null : _startScan, // Deshabilita si ya está escaneando
        child: const Icon(Icons.refresh),
        tooltip: 'Escanear de nuevo',
      ),
    );
  }
}