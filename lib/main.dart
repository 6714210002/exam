import 'package:flutter/material.dart';

// ---------------------------------------------------------
// Global State สำหรับ Dark Mode
// ---------------------------------------------------------
final ValueNotifier<ThemeMode> _themeNotifier = ValueNotifier(ThemeMode.light);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'My Bakery Queue',
          themeMode: mode,
          // Light Theme
          theme: ThemeData(
            primarySwatch: Colors.brown,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
                backgroundColor: Colors.brown, foregroundColor: Colors.white),
            dialogBackgroundColor: Colors.grey[100],
          ),
          // Dark Theme
          darkTheme: ThemeData(
            primarySwatch: Colors.brown,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: Colors.grey[900],
            appBarTheme: AppBarTheme(
                backgroundColor: Colors.grey[800], foregroundColor: Colors.white),
            dialogBackgroundColor: Colors.grey[800],
          ),
          home: const BakeryListScreen(),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// Widget พิเศษ: ปุ่มเด้งดึ๋ง (Animation)
// ---------------------------------------------------------
class BouncingButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;

  const BouncingButton(
      {super.key, required this.child, required this.onPressed});

  @override
  State<BouncingButton> createState() => _BouncingButtonState();
}

class _BouncingButtonState extends State<BouncingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------
// Screen 1: Bakery List
// ---------------------------------------------------------
class BakeryListScreen extends StatefulWidget {
  const BakeryListScreen({super.key});

  @override
  State<BakeryListScreen> createState() => _BakeryListScreenState();
}

class _BakeryListScreenState extends State<BakeryListScreen> {
  // ข้อมูลหลัก
  final List<String> _allBreads = [
    "ครัวซองต์เนยสด (Croissant)",
    "ขนมปังกระเทียมครีมชีส",
    "เบเกิลธัญพืช (Bagel)",
    "ซาวโดว์ (Sourdough)",
    "ขนมปังไส้สังขยา",
    "พายข้าวโพด"
  ];

  // ข้อมูลสำหรับแสดงผล (Search)
  List<String> _displayList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _displayList = List.from(_allBreads); // เริ่มต้นโชว์ทั้งหมด

    // === ส่วน Popup (แก้ไข: เปิดใช้งานแล้ว) ===
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showSequencePopups();
    });
  }

  // --- เพิ่มฟังก์ชัน Popup กลับเข้ามา ---
  Future<void> showSequencePopups() async {
    // Popup 1
    if (!mounted) return;
    await showCustomDialog(
        title: "ยินดีต้อนรับ!",
        message: "สวัสดีครับ เช้านี้รับขนมปังอะไรดีครับ?");

    // Popup 2
    if (!mounted) return;
    await showCustomDialog(
        title: "โปรโมชั่น",
        message: "วันนี้ครัวซองต์ลดราคา 50% สำหรับสมาชิกใหม่");

    // Popup 3
    if (!mounted) return;
    await showCustomDialog(
        title: "คำแนะนำ",
        message: "คุณสามารถลากเพื่อจัดลำดับ หรือปัดซ้าย/ขวา เพื่อจัดการรายการ");
  }

  Future<void> showCustomDialog(
      {required String title, required String message}) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
            ],
          ),
          actions: [
            Center(
              child: BouncingButton( // ใช้ BouncingButton กับ Popup ด้วย
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text("รับทราบ", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  // -------------------------------------

  void _runFilter(String keyword) {
    List<String> results = [];
    if (keyword.isEmpty) {
      results = List.from(_allBreads);
    } else {
      results = _allBreads
          .where((item) => item.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _displayList = results;
    });
  }

  Future<void> _editItem(String item, int originalIndex) async {
    TextEditingController editController = TextEditingController(text: item);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("แก้ไขรายการ"),
        content: TextField(controller: editController),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ยกเลิก")),
          TextButton(
            onPressed: () {
              setState(() {
                _allBreads[originalIndex] = editController.text;
                _runFilter(_searchController.text);
              });
              Navigator.pop(context);
            },
            child: const Text("บันทึก"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isSearching = _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🍞 คิวขนมปัง (Pro)'),
        actions: [
          IconButton(
            icon: Icon(_themeNotifier.value == ThemeMode.light
                ? Icons.dark_mode
                : Icons.light_mode),
            onPressed: () {
              _themeNotifier.value = _themeNotifier.value == ThemeMode.light
                  ? ThemeMode.dark
                  : ThemeMode.light;
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'ค้นหาขนมปัง...',
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: _runFilter,
            ),
          ),
          
          if (!isSearching)
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text("ลากเพื่อจัดลำดับ | ปัดขวา=แก้ไข | ปัดซ้าย=ลบ",
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ),

          Expanded(
            child: isSearching
                ? ListView.builder(
                    itemCount: _displayList.length,
                    itemBuilder: (context, index) =>
                        _buildListItem(_displayList[index], index, false),
                  )
                : ReorderableListView(
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (oldIndex < newIndex) newIndex -= 1;
                        final String item = _allBreads.removeAt(oldIndex);
                        _allBreads.insert(newIndex, item);
                        _displayList = List.from(_allBreads);
                      });
                    },
                    children: [
                      for (int index = 0; index < _displayList.length; index++)
                        _buildListItem(_displayList[index], index, true),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: BouncingButton(
        onPressed: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const OrderFormScreen()));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.brown,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 5,
                  offset: const Offset(0, 3))
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart, color: Colors.white),
              SizedBox(width: 8),
              Text("สั่งจองเลย",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListItem(String item, int index, bool isReorderable) {
    int realIndex = _allBreads.indexOf(item);

    return Dismissible(
      key: ValueKey(item), 
      // ปัดขวา -> แก้ไข
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Row(
          children: [Icon(Icons.edit, color: Colors.white), Text(" แก้ไข", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))],
        ),
      ),
      // ปัดซ้าย -> ลบ
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [Text("ลบ ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Icon(Icons.delete, color: Colors.white)],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await _editItem(item, realIndex);
          return false; 
        } else {
          return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("ยืนยันการลบ"),
              content: Text("ต้องการลบ '$item' ใช่หรือไม่?"),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text("ยกเลิก")),
                TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text("ลบเลย",
                        style: TextStyle(color: Colors.red))),
              ],
            ),
          );
        }
      },
      onDismissed: (direction) {
        setState(() {
          _allBreads.removeAt(realIndex);
          _displayList = List.from(_allBreads);
          if (_searchController.text.isNotEmpty) _runFilter(_searchController.text);
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('ลบรายการแล้ว')));
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        elevation: 2,
        child: ListTile(
          leading: const Icon(Icons.bakery_dining, color: Colors.orange),
          title: Text(item),
          trailing: isReorderable ? const Icon(Icons.drag_handle) : null,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Screen 2: Order Form
// ---------------------------------------------------------
class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📝 ใบจองขนมปัง")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text("กรุณากรอกข้อมูลผู้รับ",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: "ชื่อผู้สั่ง",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person)),
                validator: (v) =>
                    v == null || v.isEmpty ? 'กรุณากรอกชื่อ' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: "เบอร์โทร",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone)),
                validator: (v) =>
                    (v == null || v.length < 10) ? 'เบอร์ไม่ครบ' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                    labelText: "หมายเหตุ",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note)),
              ),
              const SizedBox(height: 30),
              
              BouncingButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => SuccessScreen(
                                name: _nameController.text)));
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.brown,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text("ยืนยันการจอง",
                      style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Screen 3: Success
// ---------------------------------------------------------
class SuccessScreen extends StatelessWidget {
  final String name;
  const SuccessScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark 
          ? Colors.grey[800] 
          : Colors.brown[50],
      appBar: AppBar(
          title: const Text("สำเร็จ"),
          backgroundColor: Colors.green,
          automaticallyImplyLeading: false),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),
            const SizedBox(height: 20),
            Text("ขอบคุณครับ คุณ $name",
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            BouncingButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20)),
                child: const Text("กลับหน้าหลัก",
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}