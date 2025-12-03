import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() => runApp(const ChandApp());

class ChandApp extends StatelessWidget {
  const ChandApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'چند',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            brightness: Brightness.dark,
            fontFamily: 'Vazir',
            useMaterial3: true),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, double> rates = {};
  String lastUpdate = 'در حال بارگیری...';
  Timer? timer;

  final List<Map<String, String>> items = [
    {'code': 'USD', 'name': 'دلار آمریکا', 'flag': '🇺🇸'},
    {'code': 'EUR', 'name': 'یورو', 'flag': '🇪🇺'},
    {'code': 'GBP', 'name': 'پوند انگلیس', 'flag': '🇬🇧'},
    {'code': 'AED', 'name': 'درهم امارات', 'flag': '🇦🇪'},
    {'code': 'TRY', 'name': 'لیر ترکیه', 'flag': '🇹🇷'},
    {'code': 'CAD', 'name': 'دلار کانادا', 'flag': '🇨🇦'},
    {'code': 'BTC', 'name': 'بیت‌کوین', 'flag': '₿'},
    {'code': 'ETH', 'name': 'اتریوم', 'flag': 'Ξ'},
    {'code': 'GOLD18', 'name': 'طلای ۱۸ عیار', 'flag': '🥇'},
    {'code': 'GOLD', 'name': 'طلای آب‌شده', 'flag': '🪙'},
  ];

  @override
  void initState() {
    super.initState();
    loadCache();
    fetchRates();
    timer = Timer.periodic(const Duration(seconds: 60), (_) => fetchRates());
  }

  Future<void> loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('rates');
    if (cached != null)
      setState(() => rates = Map<String, double>.from(json.decode(cached)));
  }

  Future<void> fetchRates() async {
    try {
      final resp = await http.get(Uri.parse(
          'https://raw.githubusercontent.com/iamf30/chand-data/main/latest.json'));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body)['rates'];
        setState(() {
          rates = Map<String, double>.from(data);
          lastUpdate =
              'به‌روزرسانی: ${DateFormat('HH:mm:ss').format(DateTime.now())}';
        });
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('rates', json.encode(rates));
      }
    } catch (e) {
      setState(() => lastUpdate = 'آفلاین');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('چند',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.black,
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: fetchRates)
          ],
        ),
        body: Column(
          children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(lastUpdate)),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final code = items[i]['code']!;
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: Text(items[i]['flag']!,
                          style: const TextStyle(fontSize: 32)),
                      title: Text(items[i]['name']!,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: Text(
                        rates[code] != null
                            ? NumberFormat('#,##0').format(rates[code]!.round())
                            : '—',
                        style: const TextStyle(
                            fontSize: 18, color: Colors.greenAccent),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
