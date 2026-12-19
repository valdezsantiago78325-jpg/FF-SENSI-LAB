import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const FFSensiLabApp());

const navy = Color(0xFF071426);
const panel = Color(0xFF10243D);
const blue = Color(0xFF18A8FF);
const muted = Color(0xFF9CB1C8);

class FFSensiLabApp extends StatelessWidget {
  const FFSensiLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FF SENSI LAB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class SensitivityProfile {
  final String name;
  final String device;
  final String style;
  final int fingers;
  final int general, redDot, scope2, scope4, sniper, freeLook, fireButton;

  const SensitivityProfile({
    required this.name, required this.device, required this.style,
    required this.fingers, required this.general, required this.redDot,
    required this.scope2, required this.scope4, required this.sniper,
    required this.freeLook, required this.fireButton,
  });

  Map<String, dynamic> toJson() => {
    'name': name, 'device': device, 'style': style, 'fingers': fingers,
    'general': general, 'redDot': redDot, 'scope2': scope2, 'scope4': scope4,
    'sniper': sniper, 'freeLook': freeLook, 'fireButton': fireButton,
  };

  factory SensitivityProfile.fromJson(Map<String, dynamic> j) => SensitivityProfile(
    name: j['name'] ?? 'Mi configuración', device: j['device'] ?? 'Mi celular',
    style: j['style'] ?? 'Precisión estable', fingers: j['fingers'] ?? 4,
    general: j['general'] ?? 90, redDot: j['redDot'] ?? 85,
    scope2: j['scope2'] ?? 80, scope4: j['scope4'] ?? 75,
    sniper: j['sniper'] ?? 45, freeLook: j['freeLook'] ?? 70,
    fireButton: j['fireButton'] ?? 48,
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String device = 'Xiaomi Redmi Note 15 Pro';
  String style = 'Precisión estable';
  int fingers = 4;
  SensitivityProfile? profile;
  List<SensitivityProfile> saved = [];
  bool generated = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('profiles') ?? [];
    if (!mounted) return;
    setState(() => saved = raw.map((e) => SensitivityProfile.fromJson(jsonDecode(e))).toList());
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('profiles', saved.map((e) => jsonEncode(e.toJson())).toList());
  }

  void _generate() {
    // Valores orientativos para empezar; cada jugador debe probarlos y ajustarlos.
    final base = style == 'Arrastre rápido' ? 96 : style == 'Control' ? 78 : 88;
    final fingerAdj = (fingers - 3) * 2;
    final deviceAdj = device.toLowerCase().contains('redmi') ? 2 : 0;
    int clamp(int v) => v.clamp(0, 200);
    setState(() {
      profile = SensitivityProfile(
        name: 'Configuración ${saved.length + 1}',
        device: device, style: style, fingers: fingers,
        general: clamp(base + fingerAdj + deviceAdj),
        redDot: clamp(base - 5 + fingerAdj),
        scope2: clamp(base - 10 + fingerAdj),
        scope4: clamp(base - 16 + fingerAdj),
        sniper: clamp(base - 40),
        freeLook: clamp(base - 18),
        fireButton: (style == 'Arrastre rápido' ? 44 : style == 'Control' ? 52 : 48) + (fingers == 2 ? 4 : 0),
      );
      generated = true;
    });
  }

  Future<void> _saveProfile() async {
    if (profile == null) return;
    setState(() => saved.insert(0, profile!));
    await _persist();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Configuración guardada')));
  }

  Future<void> _openWifi() async {
    // Android puede abrir ajustes; iOS restringe los enlaces directos a Ajustes.
    final uri = Uri.parse('android.settings.WIFI_SETTINGS');
    final fallback = Uri.parse('https://support.google.com/android/answer/9075847');
    try {
      if (Theme.of(context).platform == TargetPlatform.android) {
        await launchUrl(Uri(scheme: 'intent', path: '//settings', queryParameters: {'action': 'android.settings.WIFI_SETTINGS'}));
      } else {
        await launchUrl(fallback, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await launchUrl(fallback, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openGame(String packageName) async {
    final uri = Uri.parse('https://play.google.com/store/apps/details?id=$packageName');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          _header(),
          Expanded(child: IndexedStack(index: tab, children: [
            _sensiPage(), _optimizePage(), _playPage(), _savedPage(),
          ])),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF091B30),
        indicatorColor: blue.withOpacity(.18),
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.tune), label: 'Sensi'),
          NavigationDestination(icon: Icon(Icons.speed), label: 'Optimizar'),
          NavigationDestination(icon: Icon(Icons.sports_esports), label: 'Jugar'),
          NavigationDestination(icon: Icon(Icons.bookmark), label: 'Guardadas'),
        ],
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
    child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(
        color: blue.withOpacity(.14), borderRadius: BorderRadius.circular(13),
        border: Border.all(color: blue.withOpacity(.6))),
        child: const Icon(Icons.bolt, color: blue, size: 27)),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('FF SENSI LAB', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
        Text('AJUSTES • CONTROL • JUEGO', style: TextStyle(fontSize: 9, color: muted, letterSpacing: 1.3)),
      ]),
      const Spacer(),
      const Icon(Icons.circle, color: Color(0xFF36D98A), size: 9),
      const SizedBox(width: 6),
      const Text('LISTO', style: TextStyle(fontSize: 10, color: muted)),
    ]),
  );

  Widget _pageTitle(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
    ]),
  );

  Widget _card(Widget child) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withOpacity(.06))),
    child: child,
  );

  Widget _sensiPage() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 20), children: [
    _pageTitle('Generador de Sensi', 'Crea una base y ajústala dentro del juego.'),
    _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('TU DISPOSITIVO', style: TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: device, isExpanded: true, decoration: _decoration(),
        items: ['Xiaomi Redmi Note 15 Pro', 'Samsung Galaxy', 'iPhone', 'Otro Android']
          .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) => setState(() => device = v ?? device),
      ),
      const SizedBox(height: 14),
      const Text('CANTIDAD DE DEDOS', style: TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
      const SizedBox(height: 8),
      DropdownButtonFormField<int>(
        value: fingers, decoration: _decoration(),
        items: [2,3,4,5].map((e) => DropdownMenuItem(value: e, child: Text('$e dedos'))).toList(),
        onChanged: (v) => setState(() => fingers = v ?? fingers),
      ),
      const SizedBox(height: 14),
      const Text('ESTILO DE JUEGO', style: TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: style, decoration: _decoration(),
        items: ['Precisión estable', 'Arrastre rápido', 'Control']
          .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) => setState(() => style = v ?? style),
      ),
      const SizedBox(height: 18),
      SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white),
        onPressed: _generate, icon: const Icon(Icons.auto_awesome), label: const Text('GENERAR SENSIBILIDAD', style: TextStyle(fontWeight: FontWeight.w900)),
      )),
    ])),
    if (profile != null) _profileCard(profile!),
    if (saved.isNotEmpty) _card(Row(children: [
      const Icon(Icons.bookmark_added, color: blue), const SizedBox(width: 10),
      Expanded(child: Text('${saved.length} configuraciones guardadas', style: const TextStyle(fontWeight: FontWeight.bold))),
      TextButton(onPressed: () => setState(() => tab = 3), child: const Text('Ver')),
    ])),
  ]);

  InputDecoration _decoration() => InputDecoration(
    filled: true, fillColor: navy, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
  );

  Widget _profileCard(SensitivityProfile p) => _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Expanded(child: Text('TU CONFIGURACIÓN', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .8))),
      IconButton(onPressed: _saveProfile, icon: const Icon(Icons.save_alt, color: blue), tooltip: 'Guardar')]),
    _valueRow('General', p.general), _valueRow('Punto rojo', p.redDot),
    _valueRow('Mira 2x', p.scope2), _valueRow('Mira 4x', p.scope4),
    _valueRow('Francotirador', p.sniper), _valueRow('Vista libre', p.freeLook),
    const Divider(color: Colors.white12, height: 22),
    Row(children: [
      const Icon(Icons.radio_button_checked, color: blue),
      const SizedBox(width: 8),
      Expanded(child: Text('Botón de disparo calculado: ${p.fireButton}%', style: const TextStyle(fontWeight: FontWeight.bold))),
    ]),
    const SizedBox(height: 6),
    const Text('Son valores iniciales orientativos; pruébalos y ajústalos a tu comodidad.', style: TextStyle(color: muted, fontSize: 11)),
  ]));

  Widget _valueRow(String label, int value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [Expanded(child: Text(label, style: const TextStyle(color: muted))),
      Text('$value', style: const TextStyle(fontWeight: FontWeight.w900, color: blue, fontSize: 16))]),
  );

  Widget _optimizePage() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 20), children: [
    _pageTitle('Optimizar', 'Herramientas seguras para preparar tu teléfono.'),
    _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.speed, color: blue, size: 34),
      const SizedBox(height: 10),
      const Text('MODO JUEGO', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('Esta app no puede cerrar procesos del sistema ni cambiar la potencia del Wi-Fi automáticamente. Usa estas recomendaciones antes de jugar.', style: TextStyle(color: muted, fontSize: 12)),
      const SizedBox(height: 14),
      _tip(Icons.memory, 'RAM', 'Cierra manualmente las apps que no estés usando.'),
      _tip(Icons.thermostat, 'Temperatura', 'Si el teléfono se calienta, pausa el juego y déjalo enfriar en un lugar ventilado.'),
      _tip(Icons.wifi, 'Wi-Fi', 'Acércate al router y evita descargas mientras juegas.'),
      _tip(Icons.gamepad, 'Game Turbo', 'Si tu Xiaomi incluye Game Turbo, agrega Free Fire desde sus ajustes.'),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        onPressed: _openWifi, icon: const Icon(Icons.settings), label: const Text('ABRIR AYUDA DE WI-FI'),
      )),
    ])),
  ]);

  Widget _tip(IconData icon, String title, String body) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: blue, size: 21), const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(body, style: const TextStyle(color: muted, fontSize: 11)),
      ])),
    ]),
  );

  Widget _playPage() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 20), children: [
    _pageTitle('Jugar', 'Abre la página oficial del juego.'),
    _gameTile('Free Fire', 'Garena Free Fire', Icons.local_fire_department, 'com.dts.freefireth'),
    _gameTile('Free Fire MAX', 'Garena Free Fire MAX', Icons.flash_on, 'com.dts.freefiremax'),
    const Padding(padding: EdgeInsets.all(8), child: Text('Si ya tienes el juego instalado, puedes abrirlo desde su icono. Los enlaces llevan a Google Play.', style: TextStyle(color: muted, fontSize: 11))),
  ]);

  Widget _gameTile(String title, String subtitle, IconData icon, String packageName) => _card(
    Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(color: blue.withOpacity(.14), borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: blue, size: 27)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
      ])),
      IconButton(onPressed: () => _openGame(packageName), icon: const Icon(Icons.open_in_new, color: blue)),
    ]),
  );

  Widget _savedPage() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 20), children: [
    _pageTitle('Mis configuraciones', 'Tus perfiles guardados en este teléfono.'),
    if (saved.isEmpty) _card(const Text('Todavía no has guardado configuraciones. Genera una sensibilidad y toca el icono de guardar.', style: TextStyle(color: muted))),
    ...saved.asMap().entries.map((entry) => _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(entry.value.name, style: const TextStyle(fontWeight: FontWeight.w900))),
        IconButton(onPressed: () async { setState(() => saved.removeAt(entry.key)); await _persist(); },
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
      ]),
      Text('${entry.value.device} • ${entry.value.fingers} dedos • ${entry.value.style}', style: const TextStyle(color: muted, fontSize: 11)),
      const SizedBox(height: 8),
      Text('General ${entry.value.general}  ·  Punto rojo ${entry.value.redDot}  ·  Botón ${entry.value.fireButton}%',
        style: const TextStyle(color: blue, fontWeight: FontWeight.bold, fontSize: 12)),
    ]))),
  ]);
}

