import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../widgets/paypal_webview.dart';
import '../services/auth_service.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CartScreen({super.key, required this.cart});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<Map<String, dynamic>> _cart;
  double _total = 0.0;

  @override
  void initState() {
    super.initState();
    _cart = List<Map<String, dynamic>>.from(widget.cart);
    _calculateTotal();
  }

  void _calculateTotal() {
    _total = _cart.fold(0.0, (sum, item) {
      final price = double.tryParse(item['precio']?.toString() ?? '0') ?? 0.0;
      final quantity = item['cantidad'] ?? 1;
      return sum + (price * quantity);
    });
    setState(() {});
  }

  void _removeItem(int index) {
    _cart.removeAt(index);
    _calculateTotal();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto eliminado del carrito')),
    );
  }

  void _changeQuantity(int index, int delta) {
    final current = _cart[index]['cantidad'] ?? 1;
    final updated = (current + delta).clamp(1, 99);
    _cart[index]['cantidad'] = updated;
    _calculateTotal();
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _total = 0.0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Carrito vaciado')),
    );
  }

  void _startPayPalFlow() async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/create-order'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'cart': _cart, 'total': _total}),
    );

    final approvalUrl = json.decode(response.body)['approvalUrl'];

    Navigator.push(context, MaterialPageRoute(
      builder: (_) => PayPalWebView(
        approvalUrl: approvalUrl,
        onSuccess: () async {
          final email = 'cliente@correo.com';

          await AuthService.sendPurchaseSummaryEmail(
            toEmail: email,
            cart: _cart,
            total: _total,
          );

          _clearCart();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pago exitoso y resumen enviado')),
          );
        },
        onCancel: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pago cancelado')),
          );
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tu Carrito')),
      body: _cart.isEmpty
          ? const Center(child: Text('No hay productos en el carrito'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _cart.length,
                    itemBuilder: (context, index) {
                      final item = _cart[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: SizedBox(
                            width: 50,
                            height: 50,
                            child: item['imagen'] != null
                                ? item['imagen'].toString().startsWith('http')
                                    ? Image.network(item['imagen'], fit: BoxFit.cover)
                                    : Image.file(File(item['imagen']), fit: BoxFit.cover)
                                : const Icon(Icons.image),
                          ),
                          title: Text(item['nombre_product'] ?? 'Sin nombre'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cantidad: ${item['cantidad'] ?? 1}'),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () => _changeQuantity(index, -1),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () => _changeQuantity(index, 1),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _removeItem(index),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Text('\$${item['precio']?.toString() ?? '0.00'}'),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text('Total: \$${_total.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _startPayPalFlow,
                        icon: const Icon(Icons.payment),
                        label: const Text('Pagar con PayPal'),
                      ),
                      TextButton(
                        onPressed: _clearCart,
                        child: const Text('Vaciar Carrito', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
