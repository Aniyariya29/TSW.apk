import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const green = Color(0xFF1B5E20), bg = Color(0xFFF3FAF1), line = Color(0xFFDCEFD8), wa = Color(0xFF25D366);
const historyKey = 'history', customKey = 'custom', pricesKey = 'prices', unitsKey = 'units';
const units = ['કિલો', '૫૦૦ ગ્રામ', '૨૫૦ ગ્રામ', '૧૫૦ ગ્રામ', '૧૦૦ ગ્રામ', '૧ પૂડી', '૧ ડઝન', '૧ નંગ'];
const categories = ['રોજિંદા શાકભાજી', 'લીલા શાકભાજી', 'ભાજી અને મસાલા', 'ફળો'];
const catEmoji = ['🥔', '🥦', '🌿', '🍎'];

// emoji|name|unit index
const defaults = [
  ['🍅|ટામેટા|0', '🥔|બટાકા|0', '🧅|ડુંગળી (મોટી)|0', '🧅|ડુંગળી (નાની/લીલી)|2'],
  ['🥦|ફ્લાવર|0', '🥬|કોબીજ|0', '🍆|રીંગણ (ઓળાના)|0', '🍆|રીંગણા (નાના)|0', '🥕|ગાજર|1',
   '🥒|કાકડી / ચીભડાં|0', '🥒|દૂધી|1', '🟢|ગુવાર|0', '🫛|વટાણા|1', '🥜|સિંગડોડા|0'],
  ['🥬|મેથીની ભાજી|5', '🥬|પાલખ|5', '🌿|કોથમીર (ધાણા)|2', '🌶️|લીલા મરચાં|1',
   '🌶️|લાલ મરચાં|1', '🧄|લસણ|4', '🫚|આદુ|2', '🫚|આમદા|1'],
  ['🍌|કેળા|6', '🍎|સફરજન|0', '🍇|દ્રાક્ષ|1', '🥭|પપૈયું|0', '🍈|દાડમ|0', '🍐|જામફળ|0'],
];

const art = {
  'ડુંગળી (મોટી)': 'onion', 'ડુંગળી (નાની/લીલી)': 'spring', 'કોબીજ': 'cabbage', 'દૂધી': 'gourd',
  'ગુવાર': 'beans', 'વટાણા': 'pea', 'સિંગડોડા': 'singoda', 'મેથીની ભાજી': 'leaf', 'પાલખ': 'leaf',
  'લીલા મરચાં': 'chilli', 'લસણ': 'garlic', 'આદુ': 'ginger', 'આમદા': 'amba', 'પપૈયું': 'papaya', 'દાડમ': 'anar',
};
// Emoji used in the WhatsApp text for drawn icons.
const artEmoji = {
  'onion': '🧅', 'spring': '🌱', 'cabbage': '🥬', 'gourd': '🥒', 'beans': '🌿', 'pea': '🟢', 'singoda': '🌰',
  'leaf': '🌿', 'chilli': '🌶️', 'garlic': '🧄', 'ginger': '🫚', 'amba': '🥭', 'papaya': '🥭', 'anar': '🍎', 'okra': '🌿',
};
const pickIcons = ['🍅', '🥔', '🥦', '🍆', '🥕', '🥒', '🌽', '🌶️', '🌿', '🍋', '🥭', '🍉', '🍈', '🍌', '🍎', '🍇', '🍐', '🍊', '🍍', '🍓',
  'onion', 'spring', 'cabbage', 'gourd', 'beans', 'pea', 'singoda', 'leaf', 'chilli', 'garlic', 'ginger', 'amba', 'papaya', 'anar', 'okra'];
const keywords = {
  'મરચ': '🌶️', 'લીંબુ': '🍋', 'કેરી': '🥭', 'તરબૂચ': '🍉', 'ટેટી': '🍈', 'મકાઈ': '🌽', 'ભીંડ': 'okra', 'ચીકુ': '🥔',
  'સંતરા': '🍊', 'મોસંબી': '🍊', 'અનાનસ': '🍍', 'ટામેટ': '🍅', 'બટાક': '🥔', 'રીંગ': '🍆', 'ગાજર': '🥕', 'કાકડી': '🥒',
  'ડુંગળી': 'onion', 'લસણ': 'garlic', 'દૂધી': 'gourd', 'પપૈ': 'papaya', 'દાડમ': 'anar', 'કેળા': '🍌', 'ભાજી': 'leaf',
};
const tints = {
  '🍅': Colors.red, '🥔': Colors.brown, 'onion': Colors.purple, 'spring': Colors.lightGreen, '🍆': Colors.deepPurple,
  '🥕': Colors.orange, 'garlic': Colors.amber, 'ginger': Colors.orange, 'amba': Colors.amber, 'singoda': Colors.brown,
  '🍌': Colors.yellow, '🍎': Colors.red, '🍇': Colors.purple, 'papaya': Colors.orange, 'anar': Colors.pink,
};
const defaultProfile = [
  '🥬 *તાજા શાકભાજીવાળા (Taza Sabji Wala)* 🥬',
  '_ઘર બેઠા મેળવો એકદમ તાજા, ગ્રીન અને દેશી શાકભાજી તથા ફળો!_',
  '🚛 *રૂ. 250 થી વધુના ઓર્ડર પર ફ્રી હોમ ડિલિવરી!*',
  '📞 *ઓર્ડર આપવા માટે એડમિનને પર્સનલ મેસેજ (DM) કરો.*',
  '',
];
String footer(List<String> p) => p.sublist(2).where((l) => l.trim().isNotEmpty).join('\n');

class SabjiThumbnail extends StatelessWidget {
  const SabjiThumbnail(this.icon, {super.key, this.name = ''});
  final String icon, name;
  @override
  Widget build(BuildContext context) {
    var tint = tints[icon] ?? Colors.green;
    if (name == 'લાલ મરચાં') tint = Colors.red;
    if (name == 'રીંગણા (નાના)') tint = Colors.purple;
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: tint.withAlpha(30), border: Border.all(color: tint.withAlpha(110)), borderRadius: BorderRadius.circular(12)),
      child: artEmoji.containsKey(icon)
          ? CustomPaint(size: const Size(36, 36), painter: Veg(icon))
          : Text(icon, textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 27)),
    );
  }
}

/// Small drawings on a 100x100 grid, independent of the phone's emoji font.
class Veg extends CustomPainter {
  Veg(this.kind);
  final String kind;
  @override
  bool shouldRepaint(Veg old) => old.kind != kind;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    Paint fill(int v) => Paint()..color = Color(v);
    Paint pen(int v, double w) => fill(v)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    void oval(double x, double y, double w, double h, int v) =>
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), fill(v));
    void curve(double x, double y, double cx, double cy, double ex, double ey, int v, double w) =>
        c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(cx, cy, ex, ey), pen(v, w));
    const dark = 0xFF2E7D32, light = 0xFF7CB342;
    switch (kind) {
      case 'onion':
      case 'garlic':
        final body = kind == 'onion' ? 0xFF9C4A8B : 0xFFF3EAD3;
        final rib = kind == 'onion' ? 0xFFE1BEE7 : 0xFFB8A57E;
        curve(50, 40, 48, 18, 58, 6, 0xFFA1887F, 8);
        oval(50, 62, 78, 62, body);
        curve(48, 34, 10, 62, 46, 90, rib, 3);
        curve(52, 34, 90, 62, 54, 90, rib, 3);
      case 'spring':
        for (final x in [20.0, 50.0, 80.0]) {
          curve(50, 70, 50, 40, x, 6, dark, 9);
        }
        oval(50, 76, 34, 34, 0xFFFFFFFF);
        c.drawCircle(const Offset(50, 76), 17, pen(0xFF8E7CA8, 3));
      case 'cabbage':
        oval(50, 55, 88, 80, light);
        curve(20, 30, 0, 70, 50, 90, 0xFFDCEDC8, 5);
        curve(80, 30, 100, 70, 50, 90, 0xFFDCEDC8, 5);
        oval(50, 48, 42, 44, 0xFFAED581);
      case 'gourd':
        curve(70, 14, 74, 6, 84, 4, 0xFF795548, 7);
        curve(68, 20, 62, 46, 46, 60, light, 22);
        oval(38, 68, 54, 52, light);
      case 'beans':
        for (final x in [20.0, 38.0, 56.0, 74.0]) {
          curve(50, 14, x - 8, 40, x, 90, x % 36 == 2 ? light : dark, 9);
        }
      case 'pea':
        curve(8, 36, 50, 112, 94, 24, dark, 16);
        for (final p in const [Offset(28, 52), Offset(50, 60), Offset(70, 50)]) {
          c.drawCircle(p, 13, fill(light));
        }
      case 'singoda':
        curve(14, 26, 6, 58, 40, 58, 0xFF4E342E, 12);
        curve(86, 26, 94, 58, 60, 58, 0xFF4E342E, 12);
        oval(50, 64, 60, 46, 0xFF5D4037);
      case 'leaf':
        for (final x in [18.0, 82.0, 50.0]) {
          curve(50, 92, 50, 70, x, 30, light, 6);
          oval(x, x == 50 ? 30 : 42, 34, 48, x == 50 ? dark : 0xFF43A047);
        }
      case 'chilli':
      case 'okra':
        curve(70, 24, 72, 70, 18, 90, kind == 'okra' ? light : dark, kind == 'okra' ? 24 : 18);
        curve(70, 24, 68, 10, 84, 6, 0xFF795548, 8);
        if (kind == 'okra') curve(68, 30, 62, 66, 24, 88, dark, 3);
      case 'ginger':
      case 'amba':
        final v = kind == 'ginger' ? 0xFFC9A15A : 0xFFE0A030;
        oval(46, 62, 68, 34, v);
        oval(70, 42, 26, 42, v);
        oval(30, 44, 22, 36, v);
        curve(30, 56, 38, 66, 34, 76, 0xFF8D6E40, 3);
        curve(58, 52, 66, 62, 62, 74, 0xFF8D6E40, 3);
      case 'papaya':
        oval(50, 52, 60, 92, 0xFFF9A825);
        oval(50, 58, 34, 58, 0xFFFF7043);
        for (final p in const [Offset(45, 48), Offset(55, 56), Offset(46, 66), Offset(54, 74)]) {
          c.drawCircle(p, 4, fill(0xFF263238));
        }
      case 'anar':
        for (final x in [38.0, 50.0, 62.0]) {
          curve(50, 30, x, 22, x, 8, 0xFF8E1537, 7);
        }
        oval(50, 60, 76, 70, 0xFFC2185B);
        oval(36, 48, 14, 20, 0xFFF06292);
    }
  }
}

class Item {
  Item(this.emoji, this.name, this.cat, this.unit, {this.custom = false, String? icon}) : icon = icon ?? art[name] ?? emoji;
  final String icon;
  final String emoji, name;
  final int cat;
  String unit;
  final bool custom;
  final price = TextEditingController();
}

String two(int n) => n.toString().padLeft(2, '0');
String shortDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${two(d.year % 100)}';
String isoDate(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
String gu(int n) => n.toString().split('').map((c) => '૦૧૨૩૪૫૬૭૮૯'[int.parse(c)]).join();
String clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Loads history and permanently deletes records older than 30 days.
Future<Map<String, dynamic>> loadHistory() async {
  final p = await SharedPreferences.getInstance();
  Map<String, dynamic> h = {};
  try {
    h = Map<String, dynamic>.from(jsonDecode(p.getString(historyKey) ?? '{}'));
  } catch (_) {}
  h.removeWhere((k, _) {
    final d = DateTime.tryParse(k);
    return d == null || DateTime.now().difference(d).inDays > 30;
  });
  await p.setString(historyKey, jsonEncode(h));
  return h;
}

void snack(BuildContext c, String text, {Color color = green}) {
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(
      backgroundColor: color, content: Text(text, style: const TextStyle(fontSize: 17))));
}

Future<void> copyText(BuildContext c, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (c.mounted) snack(c, 'મેસેજ કોપી થઈ ગયો છે, WhatsApp માં પેસ્ટ કરો!');
}

Future<void> share(BuildContext c, String text) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'),
        mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && c.mounted) await copyText(c, text);
}

Future<bool> confirm(BuildContext context, String question) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(question, style: const TextStyle(fontSize: 20)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('ના', style: TextStyle(fontSize: 19))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('હા', style: TextStyle(fontSize: 19))),
        ],
      ),
    ) ??
    false;

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'તાજા શાકભાજીવાળા',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
          scaffoldBackgroundColor: bg,
          appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white),
        ),
        // Cap very large system fonts so rows do not overflow.
        builder: (c, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.2, child: child!),
        home: const Home(),
      );
}

Widget card(Widget child) => Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: line, width: 1.5), borderRadius: BorderRadius.circular(14)),
      child: child,
    );

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  final items = <Item>[
    for (var c = 0; c < defaults.length; c++)
      for (final s in defaults[c])
        Item(s.split('|')[0], s.split('|')[1], c, units[int.parse(s.split('|')[2])]),
  ];
  SharedPreferences? prefs;
  List<String> profile = List.of(defaultProfile);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final i in items) {
      i.price.dispose();
    }
    super.dispose();
  }

  // Refresh the date when the app is reopened on a new day.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      loadHistory();
    }
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    await loadHistory();
    try {
      for (final m in jsonDecode(p.getString(customKey) ?? '[]')) {
        items.add(Item(artEmoji[m['icon']] ?? m['icon'] ?? catEmoji[m['cat']], m['name'], m['cat'], m['unit'], custom: true, icon: m['icon']));
      }
      final stored = p.getStringList('profile');
      if (stored?.length == 5) profile = stored!;
      final prices = jsonDecode(p.getString(pricesKey) ?? '{}');
      final saved = jsonDecode(p.getString(unitsKey) ?? '{}');
      for (final i in items) {
        i.price.text = prices[i.name] ?? '';
        if (units.contains(saved[i.name])) i.unit = saved[i.name];
      }
    } catch (_) {}
    if (mounted) setState(() => prefs = p);
  }

  void save() {
    prefs?.setString(pricesKey, jsonEncode({for (final i in items) i.name: i.price.text}));
    prefs?.setString(unitsKey, jsonEncode({for (final i in items) i.name: i.unit}));
    prefs?.setString(customKey, jsonEncode([
      for (final i in items.where((i) => i.custom)) {'name': i.name, 'icon': i.icon, 'cat': i.cat, 'unit': i.unit}
    ]));
  }

  List<Item> get priced => items.where((i) => i.price.text.isNotEmpty).toList();

  String message() {
    final b = StringBuffer('${profile[0]}\n${profile[1]}\n\n'
        '📅 *આજનો ભાવ:* ${shortDate(DateTime.now())}\n━━━━━━━━━━━━━━━━━━\n');
    for (var c = 0; c < categories.length; c++) {
      final list = priced.where((i) => i.cat == c);
      if (list.isEmpty) continue;
      b.write('\n${catEmoji[c]} *${categories[c]}*\n');
      for (final i in list) {
        b.write('• ${i.emoji} ${i.name} — *₹${i.price.text}* / ${i.unit}\n');
      }
    }
    b.write('\n━━━━━━━━━━━━━━━━━━\n${footer(profile)}');
    return b.toString();
  }

  Future<void> send() async {
    FocusScope.of(context).unfocus();
    if (priced.isEmpty) {
      snack(context, 'કૃપા કરીને ઓછામાં ઓછા એક શાકભાજી કે ફળનો ભાવ લખો!', color: Colors.red);
      return;
    }
    final now = DateTime.now(), text = message();
    final h = await loadHistory();
    h[isoDate(now)] = {
      'date': shortDate(now),
      'items': [
        for (final i in priced) {'emoji': i.emoji, 'name': i.name, 'price': i.price.text, 'unit': i.unit}
      ],
      'text': text,
    };
    await prefs?.setString(historyKey, jsonEncode(h));
    if (mounted) await share(context, text);
  }

  Future<void> addItem() async {
    var name = '', unit = units[0];
    var cat = 1;
    var icon = '🌿';
    var picked = false;
    String? error;
    final item = await showDialog<Item>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: const Text('+ નવી વસ્તુ'),
          scrollable: true,
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(labelText: 'વસ્તુનું નામ', errorText: error, errorMaxLines: 2),
              onChanged: (v) => set(() {
                name = v;
                if (picked) return;
                icon = '🌿';
                for (final k in keywords.entries) {
                  if (v.contains(k.key)) {
                    icon = k.value;
                    break;
                  }
                }
              }),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final x in pickIcons)
                GestureDetector(
                  onTap: () => set(() {
                    icon = x;
                    picked = true;
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                        border: Border.all(width: 3, color: icon == x ? green : Colors.transparent),
                        borderRadius: BorderRadius.circular(14)),
                    child: SabjiThumbnail(x),
                  ),
                ),
            ]),
            DropdownButton<int>(
              isExpanded: true,
              value: cat,
              items: [for (var i = 0; i < categories.length; i++) DropdownMenuItem(value: i, child: Text(categories[i]))],
              onChanged: (v) => set(() => cat = v!),
            ),
            DropdownButton<String>(
              isExpanded: true,
              value: unit,
              items: [for (final u in units) DropdownMenuItem(value: u, child: Text(u))],
              onChanged: (v) => set(() => unit = v!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('રદ કરો')),
            FilledButton(
              onPressed: () {
                final n = clean(name);
                if (n.isEmpty) {
                  set(() => error = 'નામ લખો');
                } else if (items.any((i) => clean(i.name).toLowerCase() == n.toLowerCase())) {
                  set(() => error = 'આ વસ્તુ પહેલેથી લિસ્ટમાં છે!');
                } else {
                  Navigator.pop(c, Item(artEmoji[icon] ?? icon, n, cat, unit, custom: true, icon: icon));
                }
              },
              child: const Text('ઉમેરો'),
            ),
          ],
        ),
      ),
    );
    if (item != null && mounted) {
      setState(() => items.add(item));
      save();
    }
  }

  Widget row(Item i) => KeyedSubtree(
        key: ValueKey(i.name),
        child: card(Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
          child: Row(children: [
            SabjiThumbnail(i.icon, name: i.name),
            const SizedBox(width: 8),
            Expanded(
                child: Text(i.name,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
            if (i.custom)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                onPressed: () async {
                  if (await confirm(context, '"${i.name}" કાઢી નાખવું છે?') && mounted) {
                    setState(() => items.remove(i));
                    save();
                  }
                },
              ),
            SizedBox(
              width: 82,
              child: TextField(
                controller: i.price,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                    prefixText: '₹ ', hintText: '--', isDense: true, border: OutlineInputBorder()),
                onChanged: (_) {
                  setState(() {});
                  save();
                },
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 94,
              child: DropdownButton<String>(
                isExpanded: true,
                value: i.unit,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                items: [for (final u in units) DropdownMenuItem(value: u, child: Text(u))],
                onChanged: (v) {
                  setState(() => i.unit = v!);
                  save();
                },
              ),
            ),
          ]),
        )),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          titleSpacing: 4,
          leading: Padding(
            padding: const EdgeInsets.all(6),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipOval(
                  child: Image.asset('assets/logo.png',
                      errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: green))),
            ),
          ),
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const FittedBox(child: Text('તાજા શાકભાજીવાળા', style: TextStyle(fontWeight: FontWeight.bold))),
            FittedBox(child: Text('📅 આજની તારીખ: ${shortDate(DateTime.now())}', style: const TextStyle(fontSize: 14))),
          ]),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(
              onPressed: prefs == null ? null : addItem,
              child: const Text('+ નવું',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            IconButton(
              tooltip: 'ઇતિહાસ',
              color: Colors.white,
              icon: const Icon(Icons.history_rounded),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const History())),
            ),
            IconButton(
              tooltip: 'સાફ કરો',
              color: Colors.white,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () async {
                if (await confirm(context, 'બધા ભાવ સાફ કરવા છે?') && mounted) {
                  setState(() {
                    for (final i in items) {
                      i.price.clear();
                    }
                  });
                  save();
                }
              },
            ),
            IconButton(
              tooltip: 'સેટિંગ્સ',
              color: Colors.white,
              icon: const Icon(Icons.settings_rounded),
              onPressed: prefs == null
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => Settings(profile, (v) {
                                profile = v;
                                prefs!.setStringList('profile', v);
                              }))),
            ),
          ]),
          ),
        ),
        body: prefs == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var c = 0; c < categories.length; c++) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
                      child: Text('${catEmoji[c]} ${categories[c]}',
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: green)),
                    ),
                    for (final i in items.where((i) => i.cat == c)) row(i),
                  ],
                ]),
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('કુલ ${priced.length} વસ્તુઓ પસંદ કરી', style: const TextStyle(fontSize: 17)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: wa, foregroundColor: Colors.white),
                  onPressed: prefs == null ? null : send,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('WhatsApp પર મોકલો', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ),
        ),
      );
}

class History extends StatefulWidget {
  const History({super.key});
  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  final future = loadHistory();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const FittedBox(child: Text('📅 છેલ્લા ૩૦ દિવસનો ઇતિહાસ'))),
        body: FutureBuilder<Map<String, dynamic>>(
          future: future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final h = snap.data!;
            if (h.isEmpty) {
              return const Center(child: Text('હજુ સુધી કોઈ ઇતિહાસ સેવ થયો નથી.', style: TextStyle(fontSize: 19)));
            }
            final keys = h.keys.toList()..sort((a, b) => b.compareTo(a));
            return ListView(children: [
              for (final k in keys)
                card(ExpansionTile(
                  shape: const Border(),
                  title: Text('📅 ${h[k]['date']}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                  subtitle: Text('${gu((h[k]['items'] as List).length)} વસ્તુઓ', style: const TextStyle(fontSize: 16)),
                  children: [
                    for (final i in h[k]['items'])
                      ListTile(
                        dense: true,
                        leading: SabjiThumbnail(art[i['name']] ?? i['emoji'], name: i['name']),
                        title: Text('${i['name']}', style: const TextStyle(fontSize: 18)),
                        trailing: Text('₹${i['price']} / ${i['unit']}', style: const TextStyle(fontSize: 17)),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Wrap(spacing: 12, runSpacing: 8, children: [
                        OutlinedButton.icon(
                            onPressed: () => copyText(context, h[k]['text']),
                            icon: const Icon(Icons.copy),
                            label: const Text('કોપી કરો')),
                        FilledButton.icon(
                            onPressed: () => share(context, h[k]['text']),
                            icon: const Icon(Icons.send),
                            label: const Text('WhatsApp પર મોકલો')),
                      ]),
                    ),
                  ],
                )),
            ]);
          },
        ),
      );
}

class Settings extends StatefulWidget {
  const Settings(this.initial, this.onSave, {super.key});
  final List<String> initial;
  final void Function(List<String>) onSave;
  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  static const labels = ['દુકાનનું નામ / હેડર', 'ટેગલાઇન', 'ડિલિવરી નોટ', 'ઓર્ડર / સંપર્ક મેસેજ', 'વધારાની નોંધ (વૈકલ્પિક)'];
  late final fields = [for (final v in widget.initial) TextEditingController(text: v)];
  List<String> get values => [for (final f in fields) f.text.trim()];

  @override
  void dispose() {
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  void store() {
    widget.onSave(values);
    snack(context, 'સેટિંગ્સ સેવ થઈ ગઈ!');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const FittedBox(child: Text('પ્રોફાઇલ અને સેટિંગ્સ'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: TextField(
                  controller: fields[i],
                  minLines: 1,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(labelText: labels[i], border: const OutlineInputBorder()),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            FilledButton(onPressed: store, child: const Text('સેવ કરો', style: TextStyle(fontSize: 19))),
            TextButton(
              onPressed: () async {
                if (await confirm(context, 'ડિફોલ્ટ લખાણ પાછું લાવવું છે?') && mounted) {
                  setState(() {
                    for (var i = 0; i < 5; i++) {
                      fields[i].text = defaultProfile[i];
                    }
                  });
                  store();
                }
              },
              child: const Text('ડિફોલ્ટ રીસેટ કરો', style: TextStyle(fontSize: 17)),
            ),
            const Text('WhatsApp પ્રીવ્યૂ', style: TextStyle(fontWeight: FontWeight.bold)),
            card(Padding(
              padding: const EdgeInsets.all(12),
              child: Text('${values[0]}\n${values[1]}\n\n📅 *આજનો ભાવ:* ${shortDate(DateTime.now())}\n…\n\n${footer(values)}'),
            )),
          ]),
        ),
      );
}
