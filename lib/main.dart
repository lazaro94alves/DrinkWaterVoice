import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_texts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  MobileAds.instance.initialize();
  runApp(const DrinkWaterVoiceApp());
}

class AdBannerBox extends StatefulWidget {
  const AdBannerBox({super.key});
  @override
  State<AdBannerBox> createState() => _AdBannerBoxState();
}

class _AdBannerBoxState extends State<AdBannerBox> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _banner = BannerAd(
      adUnitId: 'ca-app-pub-1196327630205654/9046362603',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFD5EFE5),
        border: Border(top: BorderSide(color: Colors.teal.shade200)),
      ),
      child: (_loaded && _banner != null)
          ? SizedBox(
              width: _banner!.size.width.toDouble(),
              height: _banner!.size.height.toDouble(),
              child: AdWidget(ad: _banner!),
            )
          : const Text(
              'Drink Water Voice Alarm',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1B8A5A)),
            ),
    );
  }
}

class DrinkWaterVoiceApp extends StatefulWidget {
  const DrinkWaterVoiceApp({super.key});
  @override
  State<DrinkWaterVoiceApp> createState() => _DrinkWaterVoiceAppState();
}

class _DrinkWaterVoiceAppState extends State<DrinkWaterVoiceApp> {
  static const MethodChannel _ch = MethodChannel('com.lazaro.drinkwatervoice/native');
  bool _ready = false;
  int _startScreen = 0;

  String _appLang = '';
  String _voiceLang = '';
  String _userName = '';
  double _weightKg = 0;
  List<String> _alarmTimes = [];
  double _volume = 1.0;

  @override
  void initState() {
    super.initState();
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'onSystemVolumeChanged' && mounted) {
        setState(() => _volume = (call.arguments as num).toDouble());
      }
    });
    _bootApp();
  }

  Future<void> _bootApp() async {
    final results = await Future.wait([
      SharedPreferences.getInstance(),
      _ch.invokeMethod('applySmartMaxVolume'),
      _ch.invokeMethod('getCycleState'),
      _ch.invokeMethod('isBatteryUnrestricted'),
      Permission.notification.isGranted,
    ]);

    final prefs = results[0] as SharedPreferences;
    final vol = (results[1] as num?)?.toDouble() ?? 1.0;
    final cycle = Map<String, dynamic>.from(results[2] as Map);
    final batOk = (results[3] as bool?) ?? false;
    final notifOk = (results[4] as bool?) ?? false;

    _appLang = prefs.getString('app_lang') ?? '';
    _voiceLang = prefs.getString('voice_lang') ?? '';
    _userName = prefs.getString('user_name') ?? '';
    _weightKg = prefs.getDouble('weight_kg') ?? 0;
    _alarmTimes = prefs.getStringList('alarm_times') ?? [];
    final setupDone = prefs.getBool('setup_completed') ?? false;
    final isActive = (cycle['active'] as bool?) ?? false;
    final hadPrev = (cycle['hadPreviousCycle'] as bool?) ?? false;

    int target = 0;
    if (!setupDone) {
      target = 0;
    } else if (!notifOk || !batOk) {
      target = 1;
    } else if (isActive) {
      target = 4;
    } else if (hadPrev && _alarmTimes.isNotEmpty) {
      target = 3;
    } else {
      target = 2;
    }

    if (mounted) {
      precacheImage(const AssetImage('drink_water_icon_512x512.png'), context);
      setState(() {
        _volume = vol;
        _startScreen = target;
        _ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Drink Water Voice Alarm',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFE6F7F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          primary: const Color(0xFF1E88E5),
          secondary: const Color(0xFF1B8A5A),
          surface: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        useMaterial3: true,
      ),
      home: !_ready
          ? const Scaffold(backgroundColor: Color(0xFFE6F7F0), body: SizedBox.shrink())
          : MainFlowHost(
              initialScreen: _startScreen,
              initAppLang: _appLang,
              initVoiceLang: _voiceLang,
              initName: _userName,
              initWeight: _weightKg,
              initTimes: _alarmTimes,
              initVolume: _volume,
            ),
    );
  }
}
class MainFlowHost extends StatefulWidget {
  final int initialScreen;
  final String initAppLang;
  final String initVoiceLang;
  final String initName;
  final double initWeight;
  final List<String> initTimes;
  final double initVolume;

  const MainFlowHost({
    super.key,
    required this.initialScreen,
    required this.initAppLang,
    required this.initVoiceLang,
    required this.initName,
    required this.initWeight,
    required this.initTimes,
    required this.initVolume,
  });

  @override
  State<MainFlowHost> createState() => _MainFlowHostState();
}

class _MainFlowHostState extends State<MainFlowHost> with WidgetsBindingObserver {
  static const MethodChannel _ch = MethodChannel('com.lazaro.drinkwatervoice/native');
  late int _screen;
  late String _appLang;
  late String _voiceLang;
  late TextEditingController _nameCtrl;
  late TextEditingController _weightCtrl;
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _weightFocus = FocusNode();
  late List<String> _alarmTimes;
  int _activeTableTargetCount = 0;
  late double _volume;

  bool _notifGranted = false;
  bool _batGranted = false;
  String _nextAlarmFormatted = '--:--';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _screen = widget.initialScreen;
    _appLang = widget.initAppLang;
    _voiceLang = widget.initVoiceLang;
    _nameCtrl = TextEditingController(text: widget.initName);
    _weightCtrl = TextEditingController(
      text: widget.initWeight > 0 ? widget.initWeight.toStringAsFixed(0) : '',
    );
    _alarmTimes = List<String>.from(widget.initTimes);
    _volume = widget.initVolume;
    _refreshPermissionsAndState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameFocus.dispose();
    _weightFocus.dispose();
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissionsAndState();
      Future.delayed(const Duration(milliseconds: 500), _refreshPermissionsAndState);
      Future.delayed(const Duration(milliseconds: 1200), _refreshPermissionsAndState);
    }
  }

  Future<void> _refreshPermissionsAndState() async {
    final nOk = await Permission.notification.isGranted;
    final bOk = (await _ch.invokeMethod('isBatteryUnrestricted') as bool?) ?? false;
    final cycle = Map<String, dynamic>.from(await _ch.invokeMethod('getCycleState') as Map);
    final isActive = (cycle['active'] as bool?) ?? false;
    final nextTs = (cycle['nextAlarmTs'] as num?)?.toInt() ?? 0;

    String nextStr = '--:--';
    if (nextTs > 0) {
      final dt = DateTime.fromMillisecondsSinceEpoch(nextTs);
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      nextStr = '$hh:$mm';
    }

    if (!mounted) return;
    setState(() {
      _notifGranted = nOk;
      _batGranted = bOk;
      _nextAlarmFormatted = nextStr;
      if (_screen == 4 && !isActive) {
        _screen = 3;
      }
    });
  }

  int _goodCount(double kg) => ((kg * 30.0) / 250.0).round().clamp(3, 30);
  int _optimalCount(double kg) => ((kg * 35.0) / 250.0).round().clamp(3, 35);

  List<String> _generateDaytimeSchedule(int count) {
    const int startMin = 7 * 60 + 30;
    const int endMin = 21 * 60 + 30;
    if (count <= 1) return ['09:00'];
    final double step = (endMin - startMin) / (count - 1);
    return List.generate(count, (i) {
      final totalMin = (startMin + (step * i)).round();
      final hh = (totalMin ~/ 60).toString().padLeft(2, '0');
      final mm = (totalMin % 60).toString().padLeft(2, '0');
      return '$hh:$mm';
    });
  }

  String tr(String key) => AppTexts.t(_appLang.isEmpty ? 'en' : _appLang, key);

  void _openLanguagePicker({required bool isAppReadingLang}) {
    _nameFocus.unfocus();
    _weightFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    String query = '';
    String tempSelected = isAppReadingLang ? _appLang : _voiceLang;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final filtered = kWorldLanguages.where((l) {
              return l.nativeName.toLowerCase().contains(query.toLowerCase()) ||
                  l.code.toLowerCase().contains(query.toLowerCase());
            }).toList();
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.68,
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText: tr('search_lang'),
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (v) => setModal(() => query = v),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final lang = filtered[idx];
                            final val = isAppReadingLang ? lang.code : lang.voiceLocale;
                            final isSel = tempSelected == val;
                            return ListTile(
                              leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                              title: Text(
                                lang.nativeName,
                                style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.normal),
                              ),
                              trailing: isSel
                                  ? const Icon(Icons.check_circle, color: Color(0xFF1B8A5A))
                                  : null,
                              onTap: () => setModal(() => tempSelected = val),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tempSelected.isNotEmpty
                                ? const Color(0xFF1B8A5A)
                                : Colors.grey.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: tempSelected.isEmpty
                              ? null
                              : () {
                                  setState(() {
                                    if (isAppReadingLang) {
                                      _appLang = tempSelected;
                                    } else {
                                      _voiceLang = tempSelected;
                                    }
                                  });
                                  Navigator.pop(ctx);
                                },
                          child: Text(tr('ok'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      _nameFocus.unfocus();
      _weightFocus.unfocus();
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  bool get _isSetupValid {
    final nameOk = _nameCtrl.text.trim().isNotEmpty;
    final w = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    return _appLang.isNotEmpty && _voiceLang.isNotEmpty && nameOk && w >= 20 && w <= 250;
  }

  Future<void> _submitSetupScreen() async {
    _nameFocus.unfocus();
    _weightFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_isSetupValid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('invalid_input'))));
      return;
    }
    final name = _nameCtrl.text.trim();
    final weight = double.parse(_weightCtrl.text.trim().replaceAll(',', '.'));
    final needed = _optimalCount(weight);
    _activeTableTargetCount = needed;
    if (_alarmTimes.length != needed) {
      _alarmTimes = List<String>.filled(needed, '');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', _appLang);
    await prefs.setString('voice_lang', _voiceLang);
    await prefs.setString('user_name', name);
    await prefs.setDouble('weight_kg', weight);
    await prefs.setStringList('alarm_times', _alarmTimes);
    await prefs.setBool('setup_completed', true);

    await _refreshPermissionsAndState();
    if (!mounted) return;
    setState(() {
      _screen = (_notifGranted && _batGranted) ? 2 : 1;
    });
  }
  Widget _buildMultiFlagBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F7F0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1B8A5A)),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🇺🇸 🇧🇷 🇪🇸', style: TextStyle(fontSize: 12)),
          Text('🇫🇷 🇩🇪 🇯🇵', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('privacy_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(tr('privacy_body')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B8A5A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('ok')),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupScreen() {
    final appLangObj = _appLang.isEmpty
        ? null
        : kWorldLanguages.firstWhere((l) => l.code == _appLang, orElse: () => kWorldLanguages.first);
    final voiceLangObj = _voiceLang.isEmpty
        ? null
        : kWorldLanguages.firstWhere((l) => l.voiceLocale == _voiceLang, orElse: () => kWorldLanguages.first);
    final canProceed = _isSetupValid;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('drink_water_icon_512x512.png', width: 92, height: 92),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr('app_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 4),
        Text(
          tr('subtitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF2C5347)),
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: appLangObj != null
                ? Text(appLangObj.flag, style: const TextStyle(fontSize: 28))
                : _buildMultiFlagBadge(),
            title: Text(tr('app_lang_btn'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(
              appLangObj != null ? appLangObj.nativeName : tr('tap_choose'),
              style: TextStyle(
                color: appLangObj != null ? const Color(0xFF1B8A5A) : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.translate_rounded, color: Color(0xFF1E88E5)),
            onTap: () => _openLanguagePicker(isAppReadingLang: true),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nameCtrl,
          focusNode: _nameFocus,
          maxLength: 25,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: tr('name_label'),
            prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF1E88E5)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _weightCtrl,
          focusNode: _weightFocus,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: tr('weight_label'),
            prefixIcon: const Icon(Icons.scale_rounded, color: Color(0xFF1B8A5A)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Text(voiceLangObj?.flag ?? '🗣️', style: const TextStyle(fontSize: 28)),
            title: Text(tr('voice_lang_btn'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(
              voiceLangObj != null ? voiceLangObj.nativeName : tr('tap_choose'),
              style: TextStyle(
                color: voiceLangObj != null ? const Color(0xFF1E88E5) : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _openLanguagePicker(isAppReadingLang: false),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canProceed ? const Color(0xFF1E88E5) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: canProceed ? _submitSetupScreen : null,
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: _showPrivacyDialog,
            icon: const Icon(Icons.privacy_tip_outlined, size: 16, color: Color(0xFF2C5347)),
            label: Text(
              tr('privacy_title'),
              style: const TextStyle(fontSize: 12, color: Color(0xFF2C5347), decoration: TextDecoration.underline),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openBatteryUnrestrictedWithGuide() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('bat_guide_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(tr('bat_guide_msg')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B8A5A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('continue')),
          ),
        ],
      ),
    );
    await _ch.invokeMethod('requestBatteryUnrestricted');
    await Future.delayed(const Duration(milliseconds: 500));
    await _refreshPermissionsAndState();
  }

  Widget _buildPermissionsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const Icon(Icons.verified_user_rounded, size: 64, color: Color(0xFF1E88E5)),
        const SizedBox(height: 12),
        Text(
          tr('perm_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 8),
        Text(tr('perm_desc'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF2C5347))),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            title: Text(tr('perm_notif'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _notifGranted ? const Color(0xFF1B8A5A) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await Permission.notification.request();
                await _refreshPermissionsAndState();
              },
              child: Text(_notifGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            title: Text(tr('perm_bat'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _batGranted ? const Color(0xFF1B8A5A) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: _openBatteryUnrestrictedWithGuide,
              child: Text(_batGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: (_notifGranted && _batGranted) ? const Color(0xFF1B8A5A) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: (_notifGranted && _batGranted) ? () => setState(() => _screen = 2) : null,
            child: Text(tr('continue'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Future<void> _pickAlarmTime(int index) async {
    TimeOfDay initial = const TimeOfDay(hour: 8, minute: 0);
    if (_alarmTimes[index].contains(':')) {
      final p = _alarmTimes[index].split(':');
      initial = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final alreadyExists = _alarmTimes.asMap().entries.any((e) => e.key != index && e.value == formatted);
    if (alreadyExists) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('dup_time'))));
      return;
    }
    setState(() => _alarmTimes[index] = formatted);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _removeAlarmCard(int index) async {
    if (_alarmTimes.length <= 1) {
      setState(() => _alarmTimes[0] = '');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('alarm_times', _alarmTimes);
      return;
    }
    setState(() => _alarmTimes.removeAt(index));
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          duration: const Duration(milliseconds: 900),
          content: Text('${tr('alarm_removed')} (${_alarmTimes.length})'),
        ));
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _applySmartTable(int count) async {
    final generated = _generateDaytimeSchedule(count);
    setState(() {
      _activeTableTargetCount = count;
      _alarmTimes = generated;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _resetAlarmsEmpty() async {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final targetCount = _activeTableTargetCount > 0 ? _activeTableTargetCount : _optimalCount(weight);
    final emptyList = List<String>.filled(targetCount, '');
    setState(() => _alarmTimes = emptyList);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }
  Widget _buildTimesScreen() {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final goodLiters = (weight * 30.0) / 1000.0;
    final optLiters = (weight * 35.0) / 1000.0;
    final goodTimes = _goodCount(weight);
    final optTimes = _optimalCount(weight);
    final allFilled = _alarmTimes.isNotEmpty && _alarmTimes.every((t) => t.contains(':'));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('table_title'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0D3B2E))),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('good_water')),
                    Text('${goodLiters.toStringAsFixed(2)} L ($goodTimes x)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('optimal_water')),
                    Text('${optLiters.toStringAsFixed(2)} L ($optTimes x)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B8A5A))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(tr('health_note'), style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
                label: Text(tr('btn_good_table'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _applySmartTable(goodTimes),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B8A5A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
                label: Text(tr('btn_opt_table'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _applySmartTable(optTimes),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.restore_rounded, size: 18),
          label: Text(tr('btn_reset_alarms')),
          onPressed: _resetAlarmsEmpty,
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _alarmTimes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.72,
          ),
          itemBuilder: (_, i) {
            final val = _alarmTimes[i];
            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 2, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${tr('alarm_n')} ${i + 1}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.close_rounded, size: 19, color: Color(0xFFD32F2F)),
                          onPressed: () => _removeAlarmCard(i),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          val.isEmpty ? tr('tap_time') : val,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: val.isEmpty ? Colors.grey : const Color(0xFF1B8A5A),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => _pickAlarmTime(i),
                          icon: const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF1E88E5)),
                          label: Text(
                            tr('edit_btn'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: allFilled ? const Color(0xFF1B8A5A) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              if (!allFilled) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('confirm_or_remove'))));
                return;
              }
              setState(() => _screen = 3);
            },
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
  Future<void> _startRewardedSequence({required int requiredAds, required int daysCount}) async {
    final online = (await _ch.invokeMethod('hasInternet') as bool?) ?? false;
    if (!online) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('no_net'))));
      return;
    }

    int watched = 0;
    while (watched < requiredAds) {
      if (watched > 0) {
        if (!mounted) return;
        final proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(tr('next_ad_msg'), style: const TextStyle(fontSize: 15))),
                const SizedBox(width: 8),
                Text(
                  '$watched / $requiredAds',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B8A5A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text('${tr('next_ad_btn')} (${watched + 1}/$requiredAds)'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(tr('cancel'), style: const TextStyle(color: Color(0xFFD32F2F))),
                  ),
                ),
              ],
            ),
          ),
        );
        if (proceed != true) return;
      }

      final earned = await _loadAndShowSingleRewardedAd();
      if (!earned) return;
      watched++;
    }

    await _ch.invokeMethod('scheduleWaterAlarms', {
      'times': _alarmTimes,
      'daysCount': daysCount,
      'userName': _nameCtrl.text.trim(),
      'voiceLang': _voiceLang,
      'appLang': _appLang,
      'stopBtnLabel': tr('stop_this_alarm'),
      'ringingTitle': tr('ringing_title'),
      'expiredTitle': tr('expired_title'),
      'expiredBody': tr('expired_body'),
    });

    await _refreshPermissionsAndState();
    if (!mounted) return;
    setState(() => _screen = 4);
  }

  Future<bool> _loadAndShowSingleRewardedAd() async {
    if (!mounted) return false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(tr('ad_loading'))),
          ],
        ),
      ),
    );

    final completer = Completer<bool>();
    RewardedAd.load(
      adUnitId: 'ca-app-pub-1196327630205654/7754170924',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          bool rewarded = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (a) {
              a.dispose();
              if (!completer.isCompleted) completer.complete(rewarded);
            },
            onAdFailedToShowFullScreenContent: (a, _) {
              a.dispose();
              if (!completer.isCompleted) completer.complete(true);
            },
          );
          ad.show(onUserEarnedReward: (_, __) {
            rewarded = true;
          });
        },
        onAdFailedToLoad: (_) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          if (!completer.isCompleted) completer.complete(true);
        },
      ),
    );
    return completer.future;
  }

  Widget _buildAdsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        const Icon(Icons.notifications_active_rounded, size: 58, color: Color(0xFF1B8A5A)),
        const SizedBox(height: 10),
        Text(
          tr('ads_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 6),
        Text(tr('ads_sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF2C5347))),
        const SizedBox(height: 20),
        _adOptionCard(tr('plan_1'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 1, daysCount: 1)),
        const SizedBox(height: 12),
        _adOptionCard(tr('plan_3'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 3, daysCount: 3)),
        const SizedBox(height: 12),
        _adOptionCard(tr('plan_7'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 5, daysCount: 7)),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_calendar),
          label: Text(tr('edit_times')),
          onPressed: () => setState(() => _screen = 2),
        ),
      ],
    );
  }

  Widget _adOptionCard(String label, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: const Icon(Icons.play_circle_fill_rounded, size: 28, color: Colors.white),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        onPressed: onTap,
      ),
    );
  }

  Future<void> _confirmAndTurnOffAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
          tr('confirm_off_msg'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('cancel'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(tr('ok'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _ch.invokeMethod('cancelAllAlarms');
    if (!mounted) return;
    setState(() => _screen = 2);
  }

  Widget _buildActiveScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        Card(
          color: const Color(0xFFDDF5EA),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF1B8A5A), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.alarm_on_rounded, size: 54, color: Color(0xFF1E88E5)),
                    SizedBox(width: 12),
                    Icon(Icons.check_circle_rounded, size: 54, color: Color(0xFF1B8A5A)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  tr('active_status'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B8A5A)),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_nameCtrl.text.trim()} • ${tr('next_alarm')}: $_nextAlarmFormatted',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0D3B2E)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tr('volume')}: ${(_volume * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  value: _volume,
                  activeColor: const Color(0xFF1E88E5),
                  onChanged: (v) async {
                    setState(() => _volume = v);
                    await _ch.invokeMethod('setMediaVolume', {'level': v});
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF1E88E5)),
                    label: Text(tr('test_alarm')),
                    onPressed: () async {
                      await _ch.invokeMethod('testAlarmOnce', {
                        'userName': _nameCtrl.text.trim(),
                        'voiceLang': _voiceLang,
                        'stopBtnLabel': tr('stop_this_alarm'),
                        'ringingTitle': tr('ringing_title'),
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: Text(tr('restart_app'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: () async {
              await _ch.invokeMethod('cancelAllAlarms');
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('setup_completed', false);
              if (!mounted) return;
              setState(() => _screen = 0);
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.alarm_off_rounded, color: Colors.white),
            label: Text(tr('turn_off_all'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: _confirmAndTurnOffAll,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_screen) {
      case 0:
        body = _buildSetupScreen();
        break;
      case 1:
        body = _buildPermissionsScreen();
        break;
      case 2:
        body = _buildTimesScreen();
        break;
      case 3:
        body = _buildAdsScreen();
        break;
      default:
        body = _buildActiveScreen();
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            Expanded(child: body),
            const AdBannerBox(),
          ],
        ),
      ),
    );
  }
}

  void _openLanguagePicker({required bool isAppReadingLang}) {
    _nameFocus.unfocus();
    _weightFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    String query = '';
    String tempSelected = isAppReadingLang ? _appLang : _voiceLang;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final filtered = kWorldLanguages.where((l) {
              return l.nativeName.toLowerCase().contains(query.toLowerCase()) ||
                  l.code.toLowerCase().contains(query.toLowerCase());
            }).toList();
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.68,
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText: tr('search_lang'),
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (v) => setModal(() => query = v),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final lang = filtered[idx];
                            final val = isAppReadingLang ? lang.code : lang.voiceLocale;
                            final isSel = tempSelected == val;
                            return ListTile(
                              leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                              title: Text(
                                lang.nativeName,
                                style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.normal),
                              ),
                              trailing: isSel
                                  ? const Icon(Icons.check_circle, color: Color(0xFF1B8A5A))
                                  : null,
                              onTap: () => setModal(() => tempSelected = val),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tempSelected.isNotEmpty
                                ? const Color(0xFF1B8A5A)
                                : Colors.grey.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: tempSelected.isEmpty
                              ? null
                              : () {
                                  setState(() {
                                    if (isAppReadingLang) {
                                      _appLang = tempSelected;
                                    } else {
                                      _voiceLang = tempSelected;
                                    }
                                  });
                                  Navigator.pop(ctx);
                                },
                          child: Text(tr('ok'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      _nameFocus.unfocus();
      _weightFocus.unfocus();
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  bool get _isSetupValid {
    final nameOk = _nameCtrl.text.trim().isNotEmpty;
    final w = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    return _appLang.isNotEmpty && _voiceLang.isNotEmpty && nameOk && w >= 20 && w <= 250;
  }

  Future<void> _submitSetupScreen() async {
    _nameFocus.unfocus();
    _weightFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_isSetupValid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('invalid_input'))));
      return;
    }
    final name = _nameCtrl.text.trim();
    final weight = double.parse(_weightCtrl.text.trim().replaceAll(',', '.'));
    final needed = _optimalCount(weight);
    _activeTableTargetCount = needed;
    if (_alarmTimes.length != needed) {
      _alarmTimes = List<String>.filled(needed, '');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', _appLang);
    await prefs.setString('voice_lang', _voiceLang);
    await prefs.setString('user_name', name);
    await prefs.setDouble('weight_kg', weight);
    await prefs.setStringList('alarm_times', _alarmTimes);
    await prefs.setBool('setup_completed', true);

    await _refreshPermissionsAndState();
    if (!mounted) return;
    setState(() {
      _screen = (_notifGranted && _batGranted) ? 2 : 1;
    });
  }
  Widget _buildMultiFlagBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F7F0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1B8A5A)),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🇺🇸 🇧🇷 🇪🇸', style: TextStyle(fontSize: 12)),
          Text('🇫🇷 🇩🇪 🇯🇵', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('privacy_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(tr('privacy_body')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B8A5A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('ok')),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupScreen() {
    final appLangObj = _appLang.isEmpty
        ? null
        : kWorldLanguages.firstWhere((l) => l.code == _appLang, orElse: () => kWorldLanguages.first);
    final voiceLangObj = _voiceLang.isEmpty
        ? null
        : kWorldLanguages.firstWhere((l) => l.voiceLocale == _voiceLang, orElse: () => kWorldLanguages.first);
    final canProceed = _isSetupValid;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('drink_water_icon_512x512.png', width: 92, height: 92),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr('app_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 4),
        Text(
          tr('subtitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF2C5347)),
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: appLangObj != null
                ? Text(appLangObj.flag, style: const TextStyle(fontSize: 28))
                : _buildMultiFlagBadge(),
            title: Text(tr('app_lang_btn'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(
              appLangObj != null ? appLangObj.nativeName : tr('tap_choose'),
              style: TextStyle(
                color: appLangObj != null ? const Color(0xFF1B8A5A) : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.translate_rounded, color: Color(0xFF1E88E5)),
            onTap: () => _openLanguagePicker(isAppReadingLang: true),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nameCtrl,
          focusNode: _nameFocus,
          maxLength: 25,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: tr('name_label'),
            prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF1E88E5)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _weightCtrl,
          focusNode: _weightFocus,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: tr('weight_label'),
            prefixIcon: const Icon(Icons.scale_rounded, color: Color(0xFF1B8A5A)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Text(voiceLangObj?.flag ?? '🗣️', style: const TextStyle(fontSize: 28)),
            title: Text(tr('voice_lang_btn'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(
              voiceLangObj != null ? voiceLangObj.nativeName : tr('tap_choose'),
              style: TextStyle(
                color: voiceLangObj != null ? const Color(0xFF1E88E5) : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _openLanguagePicker(isAppReadingLang: false),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canProceed ? const Color(0xFF1E88E5) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: canProceed ? _submitSetupScreen : null,
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: _showPrivacyDialog,
            icon: const Icon(Icons.privacy_tip_outlined, size: 16, color: Color(0xFF2C5347)),
            label: Text(
              tr('privacy_title'),
              style: const TextStyle(fontSize: 12, color: Color(0xFF2C5347), decoration: TextDecoration.underline),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openBatteryUnrestrictedWithGuide() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('bat_guide_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(tr('bat_guide_msg')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B8A5A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('continue')),
          ),
        ],
      ),
    );
    await _ch.invokeMethod('requestBatteryUnrestricted');
    await Future.delayed(const Duration(milliseconds: 500));
    await _refreshPermissionsAndState();
  }

  Widget _buildPermissionsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const Icon(Icons.verified_user_rounded, size: 64, color: Color(0xFF1E88E5)),
        const SizedBox(height: 12),
        Text(
          tr('perm_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 8),
        Text(tr('perm_desc'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF2C5347))),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            title: Text(tr('perm_notif'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _notifGranted ? const Color(0xFF1B8A5A) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await Permission.notification.request();
                await _refreshPermissionsAndState();
              },
              child: Text(_notifGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            title: Text(tr('perm_bat'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _batGranted ? const Color(0xFF1B8A5A) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: _openBatteryUnrestrictedWithGuide,
              child: Text(_batGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: (_notifGranted && _batGranted) ? const Color(0xFF1B8A5A) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: (_notifGranted && _batGranted) ? () => setState(() => _screen = 2) : null,
            child: Text(tr('continue'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
  Future<void> _pickAlarmTime(int index) async {
    TimeOfDay initial = const TimeOfDay(hour: 8, minute: 0);
    if (_alarmTimes[index].contains(':')) {
      final p = _alarmTimes[index].split(':');
      initial = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final alreadyExists = _alarmTimes.asMap().entries.any((e) => e.key != index && e.value == formatted);
    if (alreadyExists) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('dup_time'))));
      return;
    }
    setState(() => _alarmTimes[index] = formatted);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _removeAlarmCard(int index) async {
    if (_alarmTimes.length <= 1) {
      setState(() => _alarmTimes[0] = '');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('alarm_times', _alarmTimes);
      return;
    }
    setState(() => _alarmTimes.removeAt(index));
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          duration: const Duration(milliseconds: 900),
          content: Text('${tr('alarm_removed')} (${_alarmTimes.length})'),
        ));
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _applySmartTable(int count) async {
    final generated = _generateDaytimeSchedule(count);
    setState(() {
      _activeTableTargetCount = count;
      _alarmTimes = generated;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _resetAlarmsEmpty() async {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final targetCount = _activeTableTargetCount > 0 ? _activeTableTargetCount : _optimalCount(weight);
    final emptyList = List<String>.filled(targetCount, '');
    setState(() => _alarmTimes = emptyList);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }
  Widget _buildTimesScreen() {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final goodLiters = (weight * 30.0) / 1000.0;
    final optLiters = (weight * 35.0) / 1000.0;
    final goodTimes = _goodCount(weight);
    final optTimes = _optimalCount(weight);
    final allFilled = _alarmTimes.isNotEmpty && _alarmTimes.every((t) => t.contains(':'));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('table_title'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0D3B2E))),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('good_water')),
                    Text('${goodLiters.toStringAsFixed(2)} L ($goodTimes x)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('optimal_water')),
                    Text('${optLiters.toStringAsFixed(2)} L ($optTimes x)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B8A5A))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(tr('health_note'), style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
                label: Text(tr('btn_good_table'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _applySmartTable(goodTimes),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B8A5A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
                label: Text(tr('btn_opt_table'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _applySmartTable(optTimes),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.restore_rounded, size: 18),
          label: Text(tr('btn_reset_alarms')),
          onPressed: _resetAlarmsEmpty,
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _alarmTimes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.50,
          ),
          itemBuilder: (_, i) {
            final val = _alarmTimes[i];
            return Card(
              key: ValueKey('alarm_card_${i}_${_alarmTimes.length}_$val'),
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 4, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${tr('alarm_n')} ${i + 1}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _removeAlarmCard(i),
                            child: const SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(Icons.close_rounded, size: 20, color: Color(0xFFD32F2F)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          val.isEmpty ? tr('tap_time') : val,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: val.isEmpty ? Colors.grey : const Color(0xFF1B8A5A),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => _pickAlarmTime(i),
                          icon: const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF1E88E5)),
                          label: Text(
                            tr('edit_btn'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: allFilled ? const Color(0xFF1B8A5A) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              if (!allFilled) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('confirm_or_remove'))));
                return;
              }
              setState(() => _screen = 3);
            },
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
  Future<void> _startRewardedSequence({required int requiredAds, required int daysCount}) async {
    final online = (await _ch.invokeMethod('hasInternet') as bool?) ?? false;
    if (!online) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('no_net'))));
      return;
    }

    int watched = 0;
    while (watched < requiredAds) {
      if (watched > 0) {
        if (!mounted) return;
        final proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(tr('next_ad_msg'), style: const TextStyle(fontSize: 15))),
                const SizedBox(width: 8),
                Text(
                  '$watched / $requiredAds',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B8A5A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text('${tr('next_ad_btn')} (${watched + 1}/$requiredAds)'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(tr('cancel'), style: const TextStyle(color: Color(0xFFD32F2F))),
                  ),
                ),
              ],
            ),
          ),
        );
        if (proceed != true) return;
      }

      final earned = await _loadAndShowSingleRewardedAd();
      if (!earned) return;
      watched++;
    }

    await _ch.invokeMethod('scheduleWaterAlarms', {
      'times': _alarmTimes,
      'daysCount': daysCount,
      'userName': _nameCtrl.text.trim(),
      'voiceLang': _voiceLang,
      'appLang': _appLang,
      'stopBtnLabel': tr('stop_this_alarm'),
      'ringingTitle': tr('ringing_title'),
      'expiredTitle': tr('expired_title'),
      'expiredBody': tr('expired_body'),
    });

    await _refreshPermissionsAndState();
    if (!mounted) return;
    setState(() => _screen = 4);
  }

  Future<bool> _loadAndShowSingleRewardedAd() async {
    if (!mounted) return false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(tr('ad_loading'))),
          ],
        ),
      ),
    );

    final completer = Completer<bool>();
    RewardedAd.load(
      adUnitId: 'ca-app-pub-1196327630205654/7754170924',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          bool rewarded = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (a) {
              a.dispose();
              if (!completer.isCompleted) completer.complete(rewarded);
            },
            onAdFailedToShowFullScreenContent: (a, _) {
              a.dispose();
              if (!completer.isCompleted) completer.complete(true);
            },
          );
          ad.show(onUserEarnedReward: (_, __) {
            rewarded = true;
          });
        },
        onAdFailedToLoad: (_) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          if (!completer.isCompleted) completer.complete(true);
        },
      ),
    );
    return completer.future;
  }

  Widget _buildAdsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        const Icon(Icons.notifications_active_rounded, size: 58, color: Color(0xFF1B8A5A)),
        const SizedBox(height: 10),
        Text(
          tr('ads_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 6),
        Text(tr('ads_sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF2C5347))),
        const SizedBox(height: 20),
        _adOptionCard(tr('plan_1'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 1, daysCount: 1)),
        const SizedBox(height: 12),
        _adOptionCard(tr('plan_3'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 3, daysCount: 3)),
        const SizedBox(height: 12),
        _adOptionCard(tr('plan_7'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 5, daysCount: 7)),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_calendar),
          label: Text(tr('edit_times')),
          onPressed: () => setState(() => _screen = 2),
        ),
      ],
    );
  }

  Widget _adOptionCard(String label, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: const Icon(Icons.play_circle_fill_rounded, size: 28, color: Colors.white),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        onPressed: onTap,
      ),
    );
  }

  Future<void> _confirmAndTurnOffAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
          tr('confirm_off_msg'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('cancel'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(tr('ok'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _ch.invokeMethod('cancelAllAlarms');
    if (!mounted) return;
    setState(() => _screen = 2);
  }

  Widget _buildActiveScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        Card(
          color: const Color(0xFFDDF5EA),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF1B8A5A), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.alarm_on_rounded, size: 54, color: Color(0xFF1E88E5)),
                    SizedBox(width: 12),
                    Icon(Icons.check_circle_rounded, size: 54, color: Color(0xFF1B8A5A)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  tr('active_status'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B8A5A)),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_nameCtrl.text.trim()} • ${tr('next_alarm')}: $_nextAlarmFormatted',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0D3B2E)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tr('volume')}: ${(_volume * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  value: _volume,
                  activeColor: const Color(0xFF1E88E5),
                  onChanged: (v) async {
                    setState(() => _volume = v);
                    await _ch.invokeMethod('setMediaVolume', {'level': v});
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF1E88E5)),
                    label: Text(tr('test_alarm')),
                    onPressed: () async {
                      await _ch.invokeMethod('testAlarmOnce', {
                        'userName': _nameCtrl.text.trim(),
                        'voiceLang': _voiceLang,
                        'stopBtnLabel': tr('stop_this_alarm'),
                        'ringingTitle': tr('ringing_title'),
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: Text(tr('restart_app'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: () async {
              await _ch.invokeMethod('cancelAllAlarms');
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('setup_completed', false);
              if (!mounted) return;
              setState(() => _screen = 0);
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.alarm_off_rounded, color: Colors.white),
            label: Text(tr('turn_off_all'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: _confirmAndTurnOffAll,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_screen) {
      case 0:
        body = _buildSetupScreen();
        break;
      case 1:
        body = _buildPermissionsScreen();
        break;
      case 2:
        body = _buildTimesScreen();
        break;
      case 3:
        body = _buildAdsScreen();
        break;
      default:
        body = _buildActiveScreen();
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            Expanded(child: body),
            const AdBannerBox(),
          ],
        ),
      ),
    );
  }
}
