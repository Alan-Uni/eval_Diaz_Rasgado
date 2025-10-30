import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String _baseUrl = 'http://miapiunach.somee.com/api/Productos';

class Producto {
  final String id;
  final String nombre;
  final double precio;
  final int existencia;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.existencia,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      precio: (json['precio'] as num).toDouble(),
      existencia: json['existencia'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'Nombre': nombre,
      'Precio': precio,
      'Existencia': existencia,
    };
  }
}

Future<List<Producto>> fetchProductos() async {
  final response = await http.get(Uri.parse(_baseUrl));

  if (response.statusCode == 200) {
    List<dynamic> body = jsonDecode(response.body);
    return body.map((dynamic item) => Producto.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar productos: ${response.statusCode}');
  }
}

Future<List<Producto>> searchProductos(String nombre) async {
  if (nombre.isEmpty) return Future.value([]);
  final url = Uri.parse('$_baseUrl/buscar/$nombre');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    List<dynamic> body = jsonDecode(response.body);
    return body.map((dynamic item) => Producto.fromJson(item)).toList();
  } else if (response.statusCode == 404) {
    return [];
  } else {
    throw Exception('Error al buscar producto: ${response.statusCode}');
  }
}

Future<Producto> createProducto(String nombre, double precio, int existencia) async {
  final response = await http.post(
    Uri.parse(_baseUrl),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode({
      'Id': '00000000-0000-0000-0000-000000000000',
      'Nombre': nombre,
      'Precio': precio,
      'Existencia': existencia,
    }),
  );

  if (response.statusCode == 201 || response.statusCode == 200) {
    return Producto.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Error ${response.statusCode} al crear: ${response.body}');
  }
}

Future<Producto> updateProducto(String id, String nombre, double precio, int existencia) async {
  final response = await http.put(
    Uri.parse('$_baseUrl/$id'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode({
      'Id': id,
      'Nombre': nombre,
      'Precio': precio,
      'Existencia': existencia,
    }),
  );

  if (response.statusCode == 200) {
    return Producto.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Error ${response.statusCode} al actualizar: ${response.body}');
  }
}

Future<void> deleteProducto(String id) async {
  final response = await http.delete(
    Uri.parse('$_baseUrl/$id'),
  );

  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception('Error al eliminar: ${response.statusCode}');
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD API Productos',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
      ),
      home: const ProductHomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProductHomeScreen extends StatefulWidget {
  const ProductHomeScreen({super.key});

  @override
  State<ProductHomeScreen> createState() => _ProductHomeScreenState();
}

class _ProductHomeScreenState extends State<ProductHomeScreen> {
  late Future<List<Producto>> futureProductos;
  final TextEditingController _searchController = TextEditingController();
  Future<List<Producto>> futureSearchResults = Future.value([]);

  final _postNombreController = TextEditingController();
  final _postPrecioController = TextEditingController();
  final _postExistenciaController = TextEditingController();
  
  final _putIdController = TextEditingController();
  final _putNombreController = TextEditingController();
  final _putPrecioController = TextEditingController();
  final _putExistenciaController = TextEditingController();

  final _deleteIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _searchController.addListener(_onSearchChanged);
  }

  void _loadProducts() {
    setState(() {
      futureProductos = fetchProductos();
    });
  }

  void _onSearchChanged() {
    setState(() {
      futureSearchResults = searchProductos(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _postNombreController.dispose();
    _postPrecioController.dispose();
    _putIdController.dispose();
    _putNombreController.dispose();
    _putPrecioController.dispose();
    _deleteIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('API Productos'),
          centerTitle: true,
          bottom: const TabBar(
            
            indicatorColor: Colors.teal,
            tabs: [
              Tab(icon: Icon(Icons.shopping_bag), text: 'Lista'),
              Tab(icon: Icon(Icons.add), text: 'Crear'),
              Tab(icon: Icon(Icons.edit), text: 'Actualizar'),
              Tab(icon: Icon(Icons.delete), text: 'Eliminar'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildViewAndSearchTab(),
            _buildPostTab(context),
            _buildPutTab(context),
            _buildDeleteTab(context),
          ],
        ),
      ),
    );
  }

  Widget _buildViewAndSearchTab() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: <Widget>[
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Buscar Producto',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Lista de Productos',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
          const Divider(),
          Expanded(
            child: _searchController.text.isNotEmpty
                ? _buildProductsList(futureSearchResults, isSearch: true)
                : _buildProductsList(futureProductos, isSearch: false),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList(Future<List<Producto>> future, {required bool isSearch}) {
    return FutureBuilder<List<Producto>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.indigo));
        } else if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
          );
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              Producto producto = snapshot.data![index];
              final shortId = producto.id.substring(0, 8).toUpperCase();

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Text(shortId.substring(0, 3), style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                  title: Text(
                    producto.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text('ID: ${producto.id}\nExistencia: ${producto.existencia}'),
                  isThreeLine: true,
                  trailing: Text(
                    '\$${producto.precio.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w600),
                  ),
                ),
              );
            },
          );
        } else {
          return Center(
            child: Text(isSearch ? 'No se encontraron resultados.' : 'No hay productos disponibles.'),
          );
        }
      },
    );
  }

  Widget _buildPostTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Añadir Nuevo Producto',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
            textAlign: TextAlign.center,
          ),
          const Divider(height: 30),
          TextField(
            controller: _postNombreController,
            decoration: const InputDecoration(labelText: 'Nombre del Producto'),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _postPrecioController,
            decoration: const InputDecoration(labelText: 'Precio'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _postExistenciaController,
            decoration: const InputDecoration(labelText: 'Existencia'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.save_alt),
            label: const Text('Crear Producto'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              _handlePostRequest(context);
            },
          ),
        ],
      ),
    );
  }

  void _handlePostRequest(BuildContext context) async {
    try {
      final nombre = _postNombreController.text;
      final precio = double.tryParse(_postPrecioController.text.replaceAll(',', '.'));
      final existencia = int.tryParse(_postExistenciaController.text);
      
      if (nombre.isEmpty || precio == null || existencia == null) {
        throw Exception('Por favor, completa el nombre, el precio y la existencia.');
      }

      final newProduct = await createProducto(nombre, precio, existencia);
      
      _showSnackBar(context, 'Creado: ${newProduct.nombre} (ID: ${newProduct.id.substring(0, 8)})', Colors.green);
      
      _postNombreController.clear();
      _postPrecioController.clear();
      _postExistenciaController.clear();
      _loadProducts();

    } catch (e) {
      _showSnackBar(context, 'Error al crear: ${e.toString().split(':').last.trim()}', Colors.red);
    }
  }

  Widget _buildPutTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Actualizar Producto (PUT)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
            textAlign: TextAlign.center,
          ),
          const Divider(height: 30),
          TextField(
            controller: _putIdController,
            decoration: const InputDecoration(labelText: 'ID Completo del Producto a Actualizar'),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _putNombreController,
            decoration: const InputDecoration(labelText: 'Nuevo Nombre'),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _putPrecioController,
            decoration: const InputDecoration(labelText: 'Nuevo Precio'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _putExistenciaController,
            decoration: const InputDecoration(labelText: 'Nueva Existencia'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.system_update_alt),
            label: const Text('Actualizar Producto'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              _handlePutRequest(context);
            },
          ),
        ],
      ),
    );
  }

  void _handlePutRequest(BuildContext context) async {
    try {
      final id = _putIdController.text;
      final nombre = _putNombreController.text;
      final precio = double.tryParse(_putPrecioController.text.replaceAll(',', '.'));
      final existencia = int.tryParse(_putExistenciaController.text);
      
      if (id.isEmpty || nombre.isEmpty || precio == null || existencia == null) {
        throw Exception('Por favor, ingresa ID, nombre, precio y existencia válidos.');
      }

      final updatedProduct = await updateProducto(id, nombre, precio, existencia);
      
      _showSnackBar(context, 'Actualizado: ${updatedProduct.nombre} (ID: ${id.substring(0, 8)})', Colors.green);
      
      _putIdController.clear();
      _putNombreController.clear();
      _putPrecioController.clear();
      _putExistenciaController.clear();
      _loadProducts();

    } catch (e) {
      _showSnackBar(context, 'Error al actualizar: ${e.toString().split(':').last.trim()}', Colors.red);
    }
  }

  Widget _buildDeleteTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Eliminar Producto (DELETE)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
            textAlign: TextAlign.center,
          ),
          const Divider(height: 30),
          TextField(
            controller: _deleteIdController,
            decoration: const InputDecoration(
              labelText: 'ID Completo del Producto a Eliminar',
              hintText: 'Copia y pega el ID completo desde la lista.',
              prefixIcon: Icon(Icons.vpn_key),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.delete),
            label: const Text('Eliminar Producto'),
            
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              _handleDeleteRequest(context);
            },
          ),
        ],
      ),
    );
  }

  void _handleDeleteRequest(BuildContext context) async {
    try {
      final id = _deleteIdController.text.trim();
      
      if (id.isEmpty) {
        throw Exception('Por favor, ingresa el ID del producto a eliminar.');
      }

      await deleteProducto(id);
      
      _showSnackBar(context, 'Producto con ID ${id.substring(0, 8)} eliminado con éxito.', Colors.green);
      
      _deleteIdController.clear();
      _loadProducts();

    } catch (e) {
      _showSnackBar(context, 'Error al eliminar: ${e.toString().split(':').last.trim()}', Colors.red);
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}