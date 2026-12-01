import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import 'services/attendance_api.dart';

void main() {
  runApp(const AttendanceApp());
}

class AppColors {
  static const green = Color(0xFF2C6A53);
  static const greenDark = Color(0xFF1D4B3B);
  static const paleGreen = Color(0xFFE9F1EB);
  static const background = Color(0xFFF4F7F3);
  static const text = Color(0xFF24332B);
  static const muted = Color(0xFF718078);
  static const red = Color(0xFFB4233A);
  static const paleRed = Color(0xFFFDECEF);
}

Color cardColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF111827)
      : Colors.white;
}

Color primaryText(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFF1F5F9)
      : AppColors.text;
}

Color secondaryText(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFA8B5C8)
      : AppColors.muted;
}

bool isDarkTheme(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color accentColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF8FD4B2) : AppColors.green;

Color accentSurface(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF142641) : AppColors.paleGreen;

Color successColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF6EE7B7) : const Color(0xFF26714D);

Color successSurface(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF12352D) : const Color(0xFFE7F1E9);

Color dangerColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFFFFA3B1) : AppColors.red;

Color dangerSurface(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF3B202B) : AppColors.paleRed;

Color warningColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFFF6D77A) : const Color(0xFF8A6413);

Color heroBackgroundColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF0D1B30) : const Color(0xFF285E4C);

Color heroMutedColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFFB9CBE2) : const Color(0xFFD7E7DC);

Color onAccentColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF071426) : Colors.white;

class AttendanceApp extends StatefulWidget {
  const AttendanceApp({super.key});

  @override
  State<AttendanceApp> createState() => _AttendanceAppState();
}

class _AttendanceAppState extends State<AttendanceApp> {
  bool _isDark = false;
  bool _isRestoringSession = true;
  Map<String, dynamic>? _user;
  String? _sessionError;
  final _api = AttendanceApi();

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      if (!await _api.hasToken()) {
        if (mounted) setState(() => _isRestoringSession = false);
        return;
      }
      final user = await _api.currentUser();
      if (!mounted) return;
      setState(() {
        _user = user;
        _isRestoringSession = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _sessionError = error.toString();
        _isRestoringSession = false;
      });
    }
  }

  Future<void> _signOut() async {
    await _api.clearToken();
    if (!mounted) return;
    setState(() {
      _user = null;
      _sessionError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _isDark ? Brightness.dark : Brightness.light;
    final themeAccent = _isDark ? const Color(0xFF8FD4B2) : AppColors.green;
    final themeSurface =
        _isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
    final themeBackground =
        _isDark ? const Color(0xFF070B12) : AppColors.background;
    return MaterialApp(
      title: 'AttendaCore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeAccent,
          brightness: brightness,
          surface: themeSurface,
        ).copyWith(
          primary: themeAccent,
          onPrimary: _isDark ? const Color(0xFF071426) : Colors.white,
          secondary: _isDark ? const Color(0xFF8FD4B2) : AppColors.greenDark,
          surface: themeSurface,
          onSurface: _isDark ? const Color(0xFFF1F5F9) : AppColors.text,
          error: _isDark ? const Color(0xFFFFA3B1) : AppColors.red,
          outlineVariant:
              _isDark ? const Color(0xFF34445B) : const Color(0xFFE3EAE4),
        ),
        scaffoldBackgroundColor: themeBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          foregroundColor: _isDark ? const Color(0xFFF1F5F9) : AppColors.text,
        ),
        cardTheme: CardThemeData(
          color: themeSurface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        dividerTheme: DividerThemeData(
          color: _isDark ? const Color(0xFF34445B) : const Color(0xFFE7ECE8),
          thickness: 1,
          space: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColorForBrightness(brightness),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color:
                  _isDark ? const Color(0xFF34445B) : const Color(0xFFE3EAE4),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color:
                  _isDark ? const Color(0xFF34445B) : const Color(0xFFE3EAE4),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: themeAccent, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: themeSurface,
          surfaceTintColor: Colors.transparent,
          indicatorColor:
              _isDark ? const Color(0xFF142641) : const Color(0xFFE7F0E9),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? themeAccent
                  : (_isDark
                      ? const Color(0xFFA8B5C8)
                      : const Color(0xFF79847D)),
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
      ),
      home: _isRestoringSession
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : _user != null
              ? HomeShell(
                  api: _api,
                  user: _user!,
                  isDark: _isDark,
                  onToggleTheme: () => setState(() => _isDark = !_isDark),
                  onSignOut: _signOut,
                )
              : LoginScreen(
                  errorMessage: _sessionError,
                  onSignIn: (employeeCode, pin) async {
                    final user = await _api.login(
                      employeeCode: employeeCode,
                      pin: pin,
                    );
                    if (!mounted) return;
                    setState(() {
                      _user = user;
                      _sessionError = null;
                    });
                  },
                ),
    );
  }
}

Color cardColorForBrightness(Brightness brightness) {
  return brightness == Brightness.dark
      ? const Color(0xFF111827)
      : Colors.white;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.onSignIn,
    this.errorMessage,
    super.key,
  });

  final Future<void> Function(String employeeCode, String pin) onSignIn;
  final String? errorMessage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _employeeIdController = TextEditingController();
  final _pinController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _employeeIdController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await widget.onSignIn(
        _employeeIdController.text.trim(),
        _pinController.text,
      );
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                children: [
                  const SizedBox(height: 32),
                  Text(
                    'AttendaCore',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: accentColor(context),
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.5,
                        ),
                  ),
                  const SizedBox(height: 38),
                  Text(
                    'Hadir tepat.\nMulai dengan mudah.',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: primaryText(context),
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Absen dari kantor, terverifikasi dengan wajah dan lokasi Anda.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: secondaryText(context),
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: accentSurface(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.verified_user_outlined,
                            color: accentColor(context)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Akun terhubung ke perusahaan Anda',
                            style: TextStyle(
                              color: accentColor(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const FieldLabel('ID pekerja'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _employeeIdController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: EMP-00128',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Masukkan ID pekerja'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  const FieldLabel('PIN'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'PIN dari HR',
                      suffixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => value == null || value.length < 4
                        ? 'PIN minimal 4 digit'
                        : null,
                    onFieldSubmitted: (_) => _signIn(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => showInfo(
                        context,
                        'Lupa PIN?',
                        'Hubungi HR melalui kanal internal perusahaan untuk meminta reset PIN.',
                      ),
                      child: const Text('Lupa PIN?'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_errorMessage != null || widget.errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: dangerSurface(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage ?? widget.errorMessage!,
                        style: TextStyle(color: dangerColor(context)),
                      ),
                    ),
                  PrimaryButton(
                    label: _isSubmitting ? 'Memeriksa...' : 'Masuk',
                    onPressed: _isSubmitting ? null : _signIn,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'PIN diverifikasi oleh server. Hubungi HR bila Anda perlu mengatur ulang PIN.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: secondaryText(context),
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Mode verifikasi wajah: simulasi',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: secondaryText(context), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.api,
    required this.user,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSignOut,
    super.key,
  });

  final AttendanceApi api;
  final Map<String, dynamic> user;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0;
  bool _isLoading = true;
  String? _loadError;
  Map<String, dynamic> _today = const {};
  Map<String, dynamic> _history = const {};
  Map<String, dynamic> _overtime = const {};
  Map<String, dynamic> _corrections = const {};
  late String _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final today = await widget.api.today();
      final workDate = today['workDate']?.toString();
      final serverMonth = workDate != null && workDate.length >= 7
          ? workDate.substring(0, 7)
          : _month;
      final results = await Future.wait<Map<String, dynamic>>([
        widget.api.history(serverMonth),
        widget.api.overtime(serverMonth),
        widget.api.corrections(),
      ]);
      if (!mounted) return;
      setState(() {
        _today = today;
        _month = serverMonth;
        _history = results[0];
        _overtime = results[1];
        _corrections = results[2];
        _isLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      if (error is AttendanceApiException && error.statusCode == 401) {
        await widget.onSignOut();
        return;
      }
      setState(() {
        _loadError = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openAttendance() async {
    final canCheckIn = _today['canCheckIn'] == true;
    final canCheckOut = _today['canCheckOut'] == true;
    if (!canCheckIn && !canCheckOut) return;
    final type = canCheckIn ? AttendanceType.checkIn : AttendanceType.checkOut;
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => ScanScreen(api: widget.api, type: type),
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _selectedTab = 0);
    await _refresh();
  }

  Future<void> _requestCorrection(Map<String, dynamic> record) async {
    final attendanceId = record['id']?.toString();
    if (attendanceId == null || attendanceId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID absensi tidak tersedia.')),
      );
      return;
    }
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajukan koreksi'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Alasan koreksi',
            hintText: 'Jelaskan data yang perlu diperiksa',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted) return;
    if (reason == null) return;
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alasan koreksi wajib diisi.')),
      );
      return;
    }
    try {
      await widget.api.submitCorrection(
        attendanceId: attendanceId,
        reason: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan terkirim ke HR.')),
      );
      await _refresh();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        name: widget.user['name']?.toString() ?? 'Pekerja',
        today: _today,
        isLoading: _isLoading,
        loadError: _loadError,
        onAttend: _openAttendance,
        onRefresh: _refresh,
        onOpenNotifications: _openNotifications,
        onOpenRules: () => showInfo(
          context,
          'Aturan jam kerja',
          'Jam kerja dan jendela absensi ditentukan server dalam zona WIB.',
        ),
      ),
      HistoryScreen(
        data: _history,
        month: _month,
        onRequestCorrection: _requestCorrection,
      ),
      OvertimeScreen(data: _overtime),
      ProfileScreen(
        api: widget.api,
        user: widget.user,
        corrections: readItems(_corrections),
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
        onSignOut: widget.onSignOut,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _selectedTab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        backgroundColor: cardColor(context),
        indicatorColor: accentSurface(context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'Lembur',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          today: _today,
          corrections: readItems(_corrections),
        ),
      ),
    );
  }
}

List<Map<String, dynamic>> readItems(Map<String, dynamic> value) {
  final items = value['items'];
  if (items is! List) return const [];
  return [
    for (final item in items)
      if (item is Map<String, dynamic>)
        item
      else if (item is Map)
        Map<String, dynamic>.from(item),
  ];
}

Map<String, dynamic> readObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? readWibHour(Object? value) {
  if (value == null) return null;
  final raw = value.toString();
  final directTime = RegExp(r'^(\d{1,2}):').firstMatch(raw);
  if (directTime != null && !raw.contains('T')) {
    return int.tryParse(directTime.group(1)!);
  }
  final parsed = DateTime.tryParse(raw);
  return parsed?.toUtc().add(const Duration(hours: 7)).hour;
}

String formatWibTime(Object? value) {
  if (value == null) return '—';
  final raw = value.toString();
  final directTime = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(raw);
  if (directTime != null && !raw.contains('T')) {
    return '${directTime.group(1)!.padLeft(2, '0')}:${directTime.group(2)} WIB';
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final wib = parsed.toUtc().add(const Duration(hours: 7));
  return '${wib.hour.toString().padLeft(2, '0')}:${wib.minute.toString().padLeft(2, '0')} WIB';
}

String formatWibDate(Object? value) {
  if (value == null) return 'Tanggal absensi';
  final raw = value.toString();
  final dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw);
  final parsed = dateOnly == null ? DateTime.tryParse(raw) : null;
  final date = dateOnly == null
      ? parsed?.toUtc().add(const Duration(hours: 7))
      : DateTime(
          int.parse(dateOnly.group(1)!),
          int.parse(dateOnly.group(2)!),
          int.parse(dateOnly.group(3)!),
        );
  if (date == null) return raw;
  const weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatMonth(String month) {
  final parts = month.split('-');
  if (parts.length != 2) return month;
  final monthNumber = int.tryParse(parts[1]);
  if (monthNumber == null || monthNumber < 1 || monthNumber > 12) return month;
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${months[monthNumber - 1]} ${parts[0]}';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.name,
    required this.today,
    required this.isLoading,
    required this.loadError,
    required this.onAttend,
    required this.onRefresh,
    required this.onOpenNotifications,
    required this.onOpenRules,
    super.key,
  });

  final String name;
  final Map<String, dynamic> today;
  final bool isLoading;
  final String? loadError;
  final VoidCallback onAttend;
  final VoidCallback onRefresh;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenRules;

  @override
  Widget build(BuildContext context) {
    final attendance = readObject(today['attendance']);
    final location = readObject(today['location']);
    final canCheckIn = today['canCheckIn'] == true;
    final canCheckOut = today['canCheckOut'] == true;
    final checkedIn = attendance['checkInAt'] != null;
    final checkedOut = attendance['checkOutAt'] != null;
    final serverTime = isLoading ? '—:—' : formatWibTime(today['serverTime']);
    final checkInTime = formatWibTime(attendance['checkInAt']);
    final checkOutTime = formatWibTime(attendance['checkOutAt']);
    final lateMinutes = readInt(attendance['lateMinutes']);
    final overtimeMinutes = readInt(attendance['overtimeMinutes']);
    final radiusM =
        location['radiusM'] == null ? 100 : readInt(location['radiusM']);
    final distanceM =
        today['distanceM'] == null ? null : readInt(today['distanceM']);
    final hour = readWibHour(today['serverTime']);
    final title = checkedOut
        ? 'Terima kasih untuk hari ini'
        : hour == null
            ? 'Selamat datang, $name'
            : hour < 12
                ? 'Selamat pagi, $name'
                : 'Selamat sore, $name';
    final buttonLabel = canCheckIn
        ? 'Absen masuk'
        : canCheckOut
            ? 'Absen keluar'
            : 'Belum waktunya absen';
    final helper = today['availabilityMessage']?.toString() ??
        (checkedOut
            ? 'Kehadiran hari ini sudah tercatat'
            : canCheckIn
                ? 'Verifikasi waktu dan lokasi dengan server'
                : canCheckOut
                    ? 'Waktunya mencatat absen keluar'
                    : 'Ikuti jadwal kerja yang ditetapkan HR');
    final checkInStatus = !checkedIn
        ? 'Belum tercatat'
        : lateMinutes > 0 || attendance['inStatus'] == 'late'
            ? 'Telat $lateMinutes menit'
            : 'Tepat waktu';
    final checkOutStatus = !checkedOut
        ? 'Belum tercatat'
        : overtimeMinutes > 0 || attendance['outStatus'] == 'overtime'
            ? 'Lembur $overtimeMinutes menit'
            : 'Pulang normal';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        Row(
          children: [
            Text(
              'AttendaCore',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: accentColor(context),
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
            ),
            const Spacer(),
            IconButton.filledTonal(
              onPressed: onOpenNotifications,
              icon: const Icon(Icons.notifications_none_rounded),
              style: IconButton.styleFrom(
                backgroundColor: cardColor(context),
                foregroundColor: primaryText(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: primaryText(context),
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(formatWibDate(today['workDate'] ?? today['serverTime']),
            style: TextStyle(color: secondaryText(context), fontSize: 15)),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: heroBackgroundColor(context),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'JAM SERVER  ·  WIB',
                style: TextStyle(
                  color: heroMutedColor(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                serverTime,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 54,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                helper,
                style: TextStyle(
                  color: heroMutedColor(context),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: !isLoading && (canCheckIn || canCheckOut)
                      ? onAttend
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.greenDark,
                    disabledBackgroundColor: accentSurface(context),
                    disabledForegroundColor: accentColor(context),
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.camera_alt_outlined),
                      const SizedBox(width: 12),
                      Text(
                        buttonLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (loadError != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: dangerSurface(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    loadError!,
                    style: TextStyle(color: dangerColor(context)),
                  ),
                ),
                IconButton(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                  color: dangerColor(context),
                  tooltip: 'Coba lagi',
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 100,
                height: 100,
                child: MapTile(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location['name']?.toString() ?? 'Lokasi kerja',
                      style: TextStyle(
                        color: primaryText(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      distanceM == null
                          ? 'Radius kantor · $radiusM m'
                          : 'Jarak kantor · $distanceM m',
                      style: TextStyle(
                        color: distanceM == null || distanceM <= radiusM
                            ? successColor(context)
                            : dangerColor(context),
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      today['accuracyM'] == null
                          ? 'GPS akan dicek saat scan'
                          : 'Akurasi GPS ±${readInt(today['accuracyM'])} m',
                      style: TextStyle(
                          color: secondaryText(context), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            Text(
              'Catatan hari ini',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            TextButton(
              onPressed: onOpenRules,
              child: const Text('Aturan jam'),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: ScheduleCard(
                label: 'Masuk',
                time: checkInTime,
                status: checkInStatus,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ScheduleCard(
                label: 'Keluar',
                time: checkOutTime,
                status: checkOutStatus,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MapTile extends StatelessWidget {
  const MapTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(color: accentSurface(context)),
          CustomPaint(
            size: Size.infinite,
            painter: MapGridPainter(
              gridColor: isDarkTheme(context)
                  ? const Color(0xFF26364E)
                  : const Color(0xFFFFFFFF),
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: accentColor(context).withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
          ),
          CircleAvatar(
            radius: 15,
            backgroundColor: accentColor(context),
            child: Icon(Icons.location_on_outlined,
                size: 19, color: onAccentColor(context)),
          ),
        ],
      ),
    );
  }
}

class MapGridPainter extends CustomPainter {
  const MapGridPainter({required this.gridColor});

  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 6;
    for (var x = 0.0; x < size.width; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant MapGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor;
}

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    required this.label,
    required this.time,
    required this.status,
    super.key,
  });

  final String label;
  final String time;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: secondaryText(context))),
          const SizedBox(height: 10),
          Text(
            time,
            style: TextStyle(
              color: primaryText(context),
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            status,
            style: TextStyle(color: secondaryText(context), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    required this.data,
    required this.month,
    required this.onRequestCorrection,
    super.key,
  });

  final Map<String, dynamic> data;
  final String month;
  final ValueChanged<Map<String, dynamic>> onRequestCorrection;

  @override
  Widget build(BuildContext context) {
    final records =
        readItems(data).map(AttendanceRecord.fromMap).toList(growable: false);
    final totalLate =
        records.fold<int>(0, (total, record) => total + record.lateMinutes);
    final totalOvertime = records.fold<int>(
      0,
      (total, record) => total + record.overtimeMinutes,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        const ScreenHeading(
          title: 'Riwayat absensi',
          subtitle: 'Catatan kehadiran Anda',
          description: 'Periksa jam, status, dan pengajuan koreksi.',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_month_outlined, color: accentColor(context)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(formatMonth(month),
                    style: TextStyle(
                        color: primaryText(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
              ),
              Icon(Icons.chevron_right, color: secondaryText(context)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                label: 'Hadir',
                value: '${records.length} hari',
                color: successColor(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SummaryCard(
                label: 'Telat',
                value: '$totalLate menit',
                color: dangerColor(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SummaryCard(
                label: 'Lembur',
                value: '$totalOvertime menit',
                color: accentColor(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          '${records.length} catatan bulan ini',
          style: TextStyle(
              color: primaryText(context),
              fontSize: 16,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Belum ada catatan absensi pada bulan ini.',
              style: TextStyle(color: secondaryText(context)),
            ),
          )
        else
          ...records.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AttendanceRecordTile(
                record: record,
                onRequestCorrection: () => onRequestCorrection(record.data),
              ),
            ),
          ),
      ],
    );
  }
}

class AttendanceRecord {
  AttendanceRecord.fromMap(this.data)
      : id = data['id']?.toString() ?? '',
        workDate = data['workDate']?.toString() ?? '',
        checkInAt = data['checkInAt'],
        checkOutAt = data['checkOutAt'],
        lateMinutes = readInt(data['lateMinutes']),
        overtimeMinutes = readInt(data['overtimeMinutes']),
        inStatus = data['inStatus']?.toString() ?? '',
        outStatus = data['outStatus']?.toString() ?? '';

  final Map<String, dynamic> data;
  final String id;
  final String workDate;
  final Object? checkInAt;
  final Object? checkOutAt;
  final int lateMinutes;
  final int overtimeMinutes;
  final String inStatus;
  final String outStatus;

  String get date => formatWibDate(workDate);

  String get day => workDate.length >= 10 ? workDate.substring(8, 10) : '—';

  String get time =>
      '${formatWibTime(checkInAt)} – ${formatWibTime(checkOutAt)}';

  String get status {
    if (lateMinutes > 0 || inStatus == 'late') {
      return 'Telat $lateMinutes mnt';
    }
    if (overtimeMinutes > 0 || outStatus == 'overtime') {
      return 'Lembur $overtimeMinutes mnt';
    }
    if (checkOutAt == null) return 'Belum absen keluar';
    return 'Tepat waktu';
  }

  Color statusColor(BuildContext context) {
    if (lateMinutes > 0 || inStatus == 'late') return dangerColor(context);
    if (overtimeMinutes > 0 || outStatus == 'overtime') {
      return accentColor(context);
    }
    if (checkOutAt == null) return warningColor(context);
    return successColor(context);
  }
}

class AttendanceRecordTile extends StatelessWidget {
  const AttendanceRecordTile({
    required this.record,
    required this.onRequestCorrection,
    super.key,
  });

  final AttendanceRecord record;
  final VoidCallback onRequestCorrection;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(record.date),
          content: Text(
            'Masuk: ${formatWibTime(record.checkInAt)}\n'
            'Keluar: ${formatWibTime(record.checkOutAt)}\n'
            'Telat: ${record.lateMinutes} menit\n'
            'Lembur: ${record.overtimeMinutes} menit',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                onRequestCorrection();
              },
              child: const Text('Ajukan koreksi'),
            ),
          ],
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentSurface(context),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                record.day,
                style: TextStyle(
                    color: accentColor(context),
                    fontSize: 21,
                    fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.date,
                      style: TextStyle(
                          color: primaryText(context),
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(record.time,
                      style: TextStyle(
                          color: secondaryText(context), fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              record.status,
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: record.statusColor(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: secondaryText(context), fontSize: 12)),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                  color: color, fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class OvertimeScreen extends StatelessWidget {
  const OvertimeScreen({required this.data, super.key});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final totalMinutes = readInt(data['totalMinutes']);
    final items = readItems(data)
        .map(AttendanceRecord.fromMap)
        .where((record) => record.overtimeMinutes > 0)
        .toList(growable: false);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final month = data['month']?.toString() ?? 'Bulan berjalan';
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        ScreenHeading(
          title: 'Lembur',
          subtitle: 'Setiap menit tercatat.',
          description: '$month · ${items.length} hari lembur',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: accentSurface(context),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TOTAL LEMBUR',
                  style: TextStyle(
                      color: accentColor(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 22),
              Text('$totalMinutes menit',
                  style: TextStyle(
                      color: accentColor(context),
                      fontSize: 38,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                  '$hours jam ${minutes.toString().padLeft(2, '0')} menit · dihitung otomatis',
                  style: TextStyle(color: accentColor(context))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: accentColor(context)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mulai setelah pukul 17:00 WIB',
                        style: TextStyle(
                            color: primaryText(context),
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 10),
                    Text(
                      'Jam keluar − 17:00, dihitung per menit. Mengikuti waktu server, bukan ponsel.',
                      style: TextStyle(
                          color: secondaryText(context), height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Rincian lembur',
          style: TextStyle(
              color: primaryText(context),
              fontSize: 18,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Belum ada catatan lembur pada bulan ini.',
              style: TextStyle(color: secondaryText(context)),
            ),
          )
        else
          ...items.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OvertimeRecord(
                date: record.date,
                time: 'Keluar ${formatWibTime(record.checkOutAt)}',
                minutes: '${record.overtimeMinutes} menit',
              ),
            ),
          ),
      ],
    );
  }
}

class OvertimeRecord extends StatelessWidget {
  const OvertimeRecord({
    required this.date,
    required this.time,
    required this.minutes,
    super.key,
  });

  final String date;
  final String time;
  final String minutes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date,
                    style: TextStyle(
                        color: primaryText(context),
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text(time, style: TextStyle(color: secondaryText(context))),
              ],
            ),
          ),
          Text(minutes,
              style: TextStyle(
                  color: accentColor(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 16)),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.api,
    required this.user,
    required this.corrections,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSignOut,
    super.key,
  });

  final AttendanceApi api;
  final Map<String, dynamic> user;
  final List<Map<String, dynamic>> corrections;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final location = readObject(user['location']);
    final name = user['name']?.toString() ?? 'Pekerja';
    final employeeCode = user['employeeCode']?.toString() ?? '';
    final jobTitle =
        user['jobTitle']?.toString() ?? user['role']?.toString() ?? '';
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        Text('Profil',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                )),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: accentSurface(context),
                child:
                    Icon(Icons.person, color: accentColor(context), size: 38),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: TextStyle(
                            color: primaryText(context),
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 7),
                    Text('$employeeCode · $jobTitle',
                        style: TextStyle(color: secondaryText(context))),
                    SizedBox(height: 7),
                    Text(
                        location['name']?.toString() ??
                            'Lokasi belum ditetapkan',
                        style: TextStyle(color: accentColor(context))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ProfileItem(
          icon: Icons.phone_android_outlined,
          title: 'Perangkat terdaftar',
          subtitle: 'Perangkat ini belum didaftarkan ke server',
          onTap: () => showInfo(
            context,
            'Perangkat terdaftar',
            'Pendaftaran dan persetujuan perangkat belum diaktifkan pada MVP ini.',
          ),
        ),
        ProfileItem(
          icon: Icons.description_outlined,
          title: 'Pengajuan saya',
          subtitle: 'Koreksi dan izin kehadiran',
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => SubmissionsScreen(corrections: corrections),
            ),
          ),
        ),
        ProfileItem(
          icon: Icons.lock_outline,
          title: 'Ubah PIN',
          subtitle: 'Jaga keamanan akun Anda',
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ChangePinScreen(api: api),
            ),
          ),
        ),
        ProfileItem(
          icon: Icons.verified_user_outlined,
          title: 'Privasi data',
          subtitle: 'Penggunaan data wajah dan lokasi',
          onTap: () => showInfo(
            context,
            'Privasi data',
            'Kamera hanya digunakan untuk mengambil selfie pada perangkat. Mode ini tidak mencocokkan wajah dan tidak mengirim foto ke server. Lokasi presisi dikirim untuk validasi geofence; produksi membutuhkan persetujuan biometrik dan kebijakan retensi.',
          ),
        ),
        ProfileItem(
          icon: Icons.help_outline,
          title: 'Pusat bantuan',
          subtitle: 'Hubungi HR dan lihat aturan absensi',
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => HelpCenterScreen(
                employeeCode: employeeCode,
                locationName:
                    location['name']?.toString() ?? 'Lokasi belum ditetapkan',
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(18),
          ),
          child: SwitchListTile(
            secondary: Icon(Icons.contrast, color: accentColor(context)),
            title: Text('Tampilan gelap / terang',
                style: TextStyle(
                    color: primaryText(context), fontWeight: FontWeight.w700)),
            subtitle: const Text('Ketuk untuk mengganti tema'),
            value: isDark,
            activeThumbColor: accentColor(context),
            onChanged: (_) => onToggleTheme(),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.tonalIcon(
          onPressed: () => _confirmSignOut(context),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar akun'),
          style: FilledButton.styleFrom(
            foregroundColor: dangerColor(context),
            backgroundColor: dangerSurface(context),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 24),
        Text('AttendaCore  ·  Versi 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText(context), fontSize: 12)),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar akun?'),
        content:
            const Text('Kehadiran dan riwayat Anda tetap tersimpan di server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tetap masuk'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar akun'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) {
      try {
        await onSignOut();
      } on Exception catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    required this.today,
    required this.corrections,
    super.key,
  });

  final Map<String, dynamic> today;
  final List<Map<String, dynamic>> corrections;

  @override
  Widget build(BuildContext context) {
    final attendance = readObject(today['attendance']);
    final hasCheckedIn = attendance['checkInAt'] != null;
    final hasCheckedOut = attendance['checkOutAt'] != null;
    final pendingCorrections = corrections
        .where((item) => item['status']?.toString() == 'pending')
        .length;
    final reminderTitle = hasCheckedOut
        ? 'Absensi hari ini selesai'
        : hasCheckedIn
            ? 'Jangan lupa absen keluar'
            : 'Jangan lupa absen masuk';
    final reminderBody = hasCheckedOut
        ? 'Terima kasih. Catatan kehadiran hari ini sudah lengkap.'
        : hasCheckedIn
            ? 'Pastikan Anda mencatat waktu pulang sebelum meninggalkan lokasi kerja.'
            : 'Catat kehadiran saat jendela absensi sesuai jadwal Anda dibuka.';

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Text(
            'Kabar untuk Anda',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pengingat dan informasi seputar kehadiran.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 22),
          Text(
            'INFORMASI TERKINI',
            style: TextStyle(
              color: secondaryText(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          InfoCard(
            icon: hasCheckedOut
                ? Icons.check_circle_outline
                : Icons.notifications_none,
            title: reminderTitle,
            description: reminderBody,
            detail: formatWibDate(today['workDate'] ?? today['serverTime']),
            color: accentSurface(context),
          ),
          const SizedBox(height: 10),
          InfoCard(
            icon: Icons.access_time_rounded,
            title: 'Batas masuk pukul 08:00',
            description:
                'Kehadiran setelah batas waktu akan dicatat sesuai aturan dan jadwal dari HR.',
            detail: 'Informasi jadwal · WIB',
          ),
          const SizedBox(height: 10),
          InfoCard(
            icon: Icons.description_outlined,
            title: 'Pantau pengajuan koreksi',
            description: pendingCorrections > 0
                ? '$pendingCorrections pengajuan menunggu tinjauan HR.'
                : 'Periksa status pengajuan koreksi Anda pada menu Pengajuan saya.',
            detail: 'Pembaruan pengajuan',
          ),
          const SizedBox(height: 16),
          Text(
            'Informasi ini ditampilkan di aplikasi. Notifikasi push belum diaktifkan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText(context), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class SubmissionsScreen extends StatelessWidget {
  const SubmissionsScreen({required this.corrections, super.key});

  final List<Map<String, dynamic>> corrections;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan saya')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Text(
            'Riwayat pengajuan',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Status koreksi kehadiran yang dikirim ke HR.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 20),
          if (corrections.isEmpty)
            InfoCard(
              icon: Icons.inbox_outlined,
              title: 'Belum ada pengajuan',
              description:
                  'Pengajuan koreksi yang Anda kirim akan tampil di sini.',
            )
          else
            ...corrections.map((correction) {
              final status = correction['status']?.toString() ?? 'pending';
              final normalizedStatus = status.toLowerCase();
              final statusColor = normalizedStatus == 'approved'
                  ? successColor(context)
                  : normalizedStatus == 'rejected'
                      ? dangerColor(context)
                      : warningColor(context);
              final statusLabel = switch (normalizedStatus) {
                'approved' => 'Disetujui',
                'rejected' => 'Ditolak',
                'pending' => 'Menunggu tinjauan',
                _ => status,
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatWibDate(
                                correction['createdAt'] ??
                                    correction['created_at'],
                              ),
                              style: TextStyle(
                                color: primaryText(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        correction['reason']?.toString() ??
                            'Permintaan koreksi kehadiran',
                        style: TextStyle(
                          color: secondaryText(context),
                          height: 1.4,
                        ),
                      ),
                      if (correction['reviewNote'] != null ||
                          correction['review_note'] != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Catatan HR: ${correction['reviewNote'] ?? correction['review_note']}',
                          style: TextStyle(
                            color: secondaryText(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({
    required this.employeeCode,
    required this.locationName,
    super.key,
  });

  final String employeeCode;
  final String locationName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pusat bantuan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Text(
            'Ada yang bisa dibantu?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Informasi singkat seputar absensi dan akun Anda.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 20),
          InfoCard(
            icon: Icons.support_agent_outlined,
            title: 'HR Kantor Pusat',
            description:
                'Hubungi HR melalui kanal internal perusahaan. Sertakan ID pekerja $employeeCode dan lokasi kerja $locationName.',
            color: accentSurface(context),
          ),
          const SizedBox(height: 10),
          const InfoCard(
            icon: Icons.login_rounded,
            title: 'Jam masuk',
            description:
                'Periksa jadwal yang berlaku. Batas masuk tepat waktu mengikuti pengaturan dari HR dan waktu server WIB.',
          ),
          const SizedBox(height: 10),
          const InfoCard(
            icon: Icons.logout_rounded,
            title: 'Jam keluar & lembur',
            description:
                'Catat waktu pulang melalui aplikasi. Lembur dihitung otomatis berdasarkan aturan dan jadwal dari server.',
          ),
          const SizedBox(height: 10),
          const InfoCard(
            icon: Icons.lock_outline,
            title: 'Lupa PIN atau ganti perangkat?',
            description:
                'Jangan bagikan PIN kepada siapa pun. Jika lupa PIN, minta bantuan HR melalui kanal internal perusahaan.',
          ),
        ],
      ),
    );
  }
}

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({required this.api, super.key});

  final AttendanceApi api;

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    if (_currentPinController.text == _newPinController.text) {
      setState(
          () => _errorMessage = 'PIN baru harus berbeda dari PIN saat ini.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.api.changePin(
        currentPin: _currentPinController.text,
        newPin: _newPinController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN berhasil diubah.')),
      );
      Navigator.of(context).pop();
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _validateCurrentPin(String? value) {
    if (value == null || value.length < 4 || value.length > 12) {
      return 'PIN harus terdiri dari 4–12 karakter.';
    }
    return null;
  }

  String? _validateNewPin(String? value) {
    if (value == null || !RegExp(r'^\d{4,12}$').hasMatch(value)) {
      return 'Masukkan 4–12 digit angka.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah PIN')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
            children: [
              Text(
                'Lindungi akses akun.',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: primaryText(context),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Gunakan PIN baru yang tidak mudah ditebak.',
                style: TextStyle(color: secondaryText(context)),
              ),
              const SizedBox(height: 22),
              const FieldLabel('PIN saat ini'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _currentPinController,
                obscureText: true,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                decoration:
                    const InputDecoration(hintText: 'Masukkan PIN saat ini'),
                validator: _validateCurrentPin,
              ),
              const SizedBox(height: 16),
              const FieldLabel('PIN baru'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _newPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration:
                    const InputDecoration(hintText: 'Masukkan PIN baru'),
                validator: _validateNewPin,
              ),
              const SizedBox(height: 16),
              const FieldLabel('Ulangi PIN baru'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _confirmPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(hintText: 'Ulangi PIN baru'),
                validator: (value) {
                  final pinError = _validateNewPin(value);
                  if (pinError != null) return pinError;
                  if (value != _newPinController.text) {
                    return 'Konfirmasi PIN belum cocok.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _savePin(),
              ),
              const SizedBox(height: 16),
              InfoCard(
                icon: Icons.lock_outline,
                title: 'Jaga kerahasiaan PIN',
                description:
                    'Jangan gunakan angka berurutan atau tanggal lahir. PIN hanya disimpan dalam bentuk hash di server.',
                color: accentSurface(context),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: dangerSurface(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: dangerColor(context)),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: _isSaving ? 'Menyimpan...' : 'Simpan PIN baru',
                onPressed: _isSaving ? null : _savePin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.icon,
    required this.title,
    required this.description,
    this.detail,
    this.color,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? detail;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? cardColor(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor(context), size: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: secondaryText(context),
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 9),
                  Text(
                    detail!,
                    style: TextStyle(
                      color: secondaryText(context),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  const ProfileItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: cardColor(context),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: ListTile(
        leading: Icon(icon, color: accentColor(context)),
        title: Text(title,
            style: TextStyle(
                color: primaryText(context), fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.chevron_right, color: secondaryText(context)),
        onTap: onTap,
      ),
    );
  }
}

enum AttendanceType { checkIn, checkOut }

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    required this.api,
    required this.type,
    super.key,
  });

  final AttendanceApi api;
  final AttendanceType type;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _livenessStarted = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  final _imagePicker = ImagePicker();

  String get _action =>
      widget.type == AttendanceType.checkIn ? 'Absen masuk' : 'Absen keluar';

  Future<void> _captureAndSubmit() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final selfie = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 75,
      );
      if (selfie == null) return;

      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const AttendanceApiException(
          'Aktifkan layanan lokasi untuk melanjutkan absensi.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const AttendanceApiException(
          'Izin lokasi ditolak. Aktifkan izin lokasi presisi di Pengaturan.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final result = await widget.api.submitAttendance(
        type: widget.type == AttendanceType.checkIn ? 'check_in' : 'check_out',
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyM: position.accuracy,
        isMocked: position.isMocked,
        idempotencyKey: const Uuid().v4(),
        livenessPassed: true,
      );
      if (!mounted) return;
      final confirmed = await Navigator.of(context).push<Map<String, dynamic>>(
        MaterialPageRoute(
          builder: (_) => ResultScreen(response: result),
        ),
      );
      if (!mounted || confirmed == null) return;
      Navigator.of(context).pop(confirmed);
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(_action),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(
              _livenessStarted
                  ? 'Kedipkan mata dua kali'
                  : 'Posisikan wajah Anda',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _livenessStarted
                  ? 'Tahan ponsel tetap stabil. Foto diambil langsung.'
                  : 'Lihat ke kamera dan pastikan cahaya cukup.',
              style: TextStyle(color: secondaryText(context), height: 1.4),
            ),
            const SizedBox(height: 22),
            Container(
              height: 330,
              decoration: BoxDecoration(
                color: accentSurface(context),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.person_outline,
                      size: 138, color: secondaryText(context)),
                  Container(
                    width: 205,
                    height: 255,
                    decoration: BoxDecoration(
                      border:
                          Border.all(color: accentColor(context), width: 2.5),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 18,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _livenessStarted
                            ? 'TANTANGAN KEDIP  ·  SIMULASI'
                            : 'KAMERA DEPAN  ·  SELFIE LANGSUNG',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: accentColor(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accentSurface(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined, color: accentColor(context)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lokasi akan dicek oleh server',
                            style: TextStyle(
                                color: accentColor(context),
                                fontWeight: FontWeight.w700)),
                        SizedBox(height: 5),
                        Text('GPS dan radius diverifikasi saat pengiriman',
                            style: TextStyle(
                                color: secondaryText(context), fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dangerSurface(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: dangerColor(context)),
                ),
              ),
            PrimaryButton(
              label: _isSubmitting
                  ? 'Memverifikasi...'
                  : _livenessStarted
                      ? 'Ambil selfie & kirim'
                      : 'Mulai verifikasi',
              onPressed: _isSubmitting
                  ? null
                  : _livenessStarted
                      ? _captureAndSubmit
                      : () => setState(() => _livenessStarted = true),
            ),
            Center(
              child: TextButton(
                onPressed: () => showInfo(
                  context,
                  'Kendala verifikasi',
                  'Pastikan izin kamera dan lokasi diberikan, lalu coba lagi. Permintaan yang sama tidak akan tercatat dua kali.',
                ),
                child: const Text('Ada kendala verifikasi?'),
              ),
            ),
            Text(
              'Wajah/liveness masih simulasi. Foto selfie tidak dikirim atau disimpan oleh server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({required this.response, super.key});

  final Map<String, dynamic> response;

  @override
  Widget build(BuildContext context) {
    final event = readObject(response['event']);
    final attendance = readObject(response['attendance']);
    final location = readObject(response['location']);
    final resultCode = response['status']?.toString() ??
        event['result']?.toString() ??
        'accepted';
    final wasAccepted = resultCode == 'accepted';
    final isCheckIn =
        (event['eventType'] ?? event['type'])?.toString() == 'check_in';
    final lateMinutes = readInt(
      event['lateMinutes'] ?? attendance['lateMinutes'],
    );
    final overtimeMinutes = readInt(
      event['overtimeMinutes'] ?? attendance['overtimeMinutes'],
    );
    final status = wasAccepted
        ? (event['status']?.toString() ??
            (lateMinutes > 0
                ? 'Telat $lateMinutes menit'
                : overtimeMinutes > 0
                    ? 'Lembur $overtimeMinutes menit'
                    : isCheckIn
                        ? 'Tepat waktu'
                        : 'Pulang normal'))
        : attendanceRejectionMessage(resultCode);
    final time = formatWibTime(
      response['serverTime'] ?? event['serverTime'],
    );
    final verificationMode = response['verificationMode']?.toString() ?? 'mock';
    final description = !wasAccepted
        ? 'Absensi ditolak server dan tidak masuk ke riwayat kehadiran.'
        : verificationMode == 'mock'
            ? 'Wajah dan liveness hanya simulasi, bukan verifikasi biometrik.'
            : 'Kehadiran sudah dicatat oleh server.';
    final radiusValue = location['radiusM'];
    final distanceValue = response['distanceM'] ?? event['distanceM'];
    final locationName =
        location['name']?.toString() ?? 'Lokasi kerja terdaftar';

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil absensi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: wasAccepted
                    ? successSurface(context)
                    : dangerSurface(context),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: cardColor(context),
                    child: Icon(
                      wasAccepted
                          ? Icons.check_rounded
                          : Icons.error_outline_rounded,
                      color: wasAccepted
                          ? successColor(context)
                          : dangerColor(context),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    !wasAccepted
                        ? 'Absensi tidak tercatat'
                        : isCheckIn
                            ? 'Absen masuk berhasil'
                            : 'Absen keluar berhasil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primaryText(context),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    status,
                    style: TextStyle(
                      color: wasAccepted
                          ? successColor(context)
                          : dangerColor(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(description,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: secondaryText(context))),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor(context),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  DetailRow(
                    label: 'Tanggal',
                    value: formatWibDate(attendance['workDate']),
                  ),
                  const Divider(height: 24),
                  DetailRow(label: 'Waktu server', value: time),
                  const Divider(height: 24),
                  DetailRow(label: 'Lokasi', value: locationName),
                  const Divider(height: 24),
                  DetailRow(
                    label: 'Jarak ke kantor',
                    value: distanceValue == null || radiusValue == null
                        ? 'Diperiksa oleh server'
                        : '${readInt(distanceValue)} m / radius ${readInt(radiusValue)} m',
                  ),
                  const Divider(height: 24),
                  DetailRow(
                    label: 'Wajah & liveness',
                    value: verificationMode == 'mock'
                        ? 'Simulasi'
                        : 'Terverifikasi',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Selesai',
              onPressed: () => Navigator.of(context).pop(response),
            ),
            const SizedBox(height: 12),
            Text(
              !wasAccepted
                  ? 'Absensi ini tidak muncul di riwayat karena ditolak server.'
                  : verificationMode == 'mock'
                      ? 'Absensi tercatat; mode mock tidak membuktikan identitas wajah.'
                      : 'Kehadiran berhasil dicatat oleh server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

String attendanceRejectionMessage(String resultCode) {
  const messages = {
    'rejected_accuracy': 'Akurasi GPS terlalu rendah',
    'rejected_mock_location': 'Lokasi emulator/simulasi ditolak',
    'rejected_liveness': 'Verifikasi liveness ditolak',
    'rejected_outside_radius': 'Di luar radius lokasi kerja',
    'rejected_time_window': 'Di luar jam absensi',
    'rejected_duplicate': 'Absensi sudah tercatat',
    'rejected_no_checkin': 'Absen masuk belum tercatat',
  };
  return messages[resultCode] ?? 'Absensi ditolak server';
}

class DetailRow extends StatelessWidget {
  const DetailRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
            child:
                Text(label, style: TextStyle(color: secondaryText(context)))),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
                color: primaryText(context), fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    required this.title,
    required this.subtitle,
    required this.description,
    super.key,
  });

  final String title;
  final String subtitle;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                color: primaryText(context),
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 22),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: primaryText(context),
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
        ),
        const SizedBox(height: 8),
        Text(description,
            style: TextStyle(color: secondaryText(context), height: 1.4)),
      ],
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style:
          TextStyle(color: primaryText(context), fontWeight: FontWeight.w700),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: accentColor(context),
          foregroundColor: onAccentColor(context),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        child: Text(label),
      ),
    );
  }
}

void showInfo(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Mengerti'),
        ),
      ],
    ),
  );
}
