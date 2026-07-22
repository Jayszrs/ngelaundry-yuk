import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/services/auth_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_variant.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../admin/admin_dashboard_screen.dart';
import '../shared/navigation/cashier_bottom_nav.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/brand_logo.dart';
import '../user/user_home_screen.dart';

enum _AuthMode { login, register }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController(
    text: AppVariant.isUserApp ? 'user' : 'admin',
  );
  final _password = TextEditingController(
    text: AppVariant.isUserApp ? 'user123' : 'admin123',
  );
  final _confirmPassword = TextEditingController();
  final _pageController = PageController();
  _AuthMode _authMode = _AuthMode.login;
  int _onboardIndex = 0;
  bool _showUserAuth = false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    final ok = _authMode == _AuthMode.register
        ? await auth.registerUser(
            name: _name.text,
            username: _username.text,
            password: _password.text,
          )
        : await auth.login(_username.text, _password.text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(auth.error ?? 'Login gagal')));
      return;
    }
    final role = auth.currentUser?.role;
    final wrongApp =
        (AppVariant.isAdminApp && role != AppConstants.adminRole) ||
        (AppVariant.isUserApp && role != AppConstants.userRole) ||
        (AppVariant.isStaffApp && role == AppConstants.userRole);
    if (wrongApp) {
      await auth.logout();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppVariant.isAdminApp
                ? 'Aplikasi ini khusus admin.'
                : AppVariant.isUserApp
                ? 'Aplikasi ini khusus user.'
                : 'Aplikasi ini khusus admin dan kasir.',
          ),
        ),
      );
      return;
    }
    _goToHome();
  }

  void _goToHome() {
    final role = context.read<AuthService>().currentUser?.role;
    final destination = AppVariant.isAdminApp
        ? const AdminDashboardScreen()
        : switch (role) {
            AppConstants.adminRole => const AdminDashboardScreen(),
            AppConstants.userRole => const UserHomeScreen(),
            _ => const CashierHome(),
          };
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destination),
      (_) => false,
    );
  }

  void _switchAuthMode(_AuthMode mode) {
    setState(() {
      _authMode = mode;
      _formKey.currentState?.reset();
      if (mode == _AuthMode.login) {
        _name.clear();
        _username.text = 'user';
        _password.text = 'user123';
        _confirmPassword.clear();
      } else {
        _name.clear();
        _username.clear();
        _password.clear();
        _confirmPassword.clear();
      }
    });
  }

  void _showSocialMessage(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Login $provider perlu disambungkan ke Firebase/OAuth dulu. Untuk sekarang pakai register manual.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AppVariant.isUserApp && !_showUserAuth) return _buildUserOnboarding();
    return (AppVariant.isStaffApp || AppVariant.isAdminApp)
        ? _buildStaffLogin()
        : _buildUserAuth();
  }

  Widget _buildStaffLogin() {
    final auth = context.watch<AuthService>();
    return Scaffold(
      backgroundColor: AppColors.purpleSoft,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final intro = _StaffIntro(wide: wide);
                  final login = _StaffLoginCard(
                    formKey: _formKey,
                    username: _username,
                    password: _password,
                    loading: auth.loading,
                    onSubmit: _submit,
                  );
                  if (!wide) {
                    return Column(
                      children: [intro, const SizedBox(height: 14), login],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: intro),
                      const SizedBox(width: 18),
                      SizedBox(width: 390, child: login),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserOnboarding() {
    final pages = [
      _OnboardPage(
        icon: Icons.local_shipping_outlined,
        title: 'Laundry dijemput dari rumah',
        body:
            'Isi alamat, pilih layanan, lalu tim kasir menyiapkan proses jemput.',
      ),
      _OnboardPage(
        icon: Icons.inventory_2_outlined,
        title: 'Pantau proses pakaian',
        body:
            'Status laundry terlihat jelas dari Menunggu Jemput sampai Selesai.',
      ),
      _OnboardPage(
        icon: Icons.schedule_outlined,
        title: 'Estimasi selesai transparan',
        body:
            'Setiap pesanan punya estimasi selesai dan ringkasan biaya sebelum dikirim.',
      ),
    ];
    return Scaffold(
      backgroundColor: AppColors.softBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const SizedBox(height: 10),
              const BrandLogo(width: 250),
              const SizedBox(height: 24),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (value) =>
                      setState(() => _onboardIndex = value),
                  itemBuilder: (context, index) => pages[index],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _onboardIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _onboardIndex == index
                          ? AppColors.primaryBlue
                          : AppColors.borderGray,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: _onboardIndex == pages.length - 1
                    ? 'Mulai Sekarang'
                    : 'Next',
                icon: _onboardIndex == pages.length - 1
                    ? Icons.login
                    : Icons.arrow_forward,
                onPressed: () {
                  if (_onboardIndex == pages.length - 1) {
                    setState(() => _showUserAuth = true);
                    return;
                  }
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                  );
                },
              ),
              TextButton(
                onPressed: () => setState(() => _showUserAuth = true),
                child: const Text('Saya sudah punya akun'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserAuth() {
    final auth = context.watch<AuthService>();
    final isRegister = _authMode == _AuthMode.register;
    return Scaffold(
      backgroundColor: AppColors.softBlue,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: AppCard(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: BrandLogo(width: 240)),
                      const SizedBox(height: 16),
                      SegmentedButton<_AuthMode>(
                        segments: const [
                          ButtonSegment(
                            value: _AuthMode.login,
                            label: Text('Login'),
                            icon: Icon(Icons.login),
                          ),
                          ButtonSegment(
                            value: _AuthMode.register,
                            label: Text('Register'),
                            icon: Icon(Icons.person_add_alt),
                          ),
                        ],
                        selected: {_authMode},
                        onSelectionChanged: (value) =>
                            _switchAuthMode(value.single),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        isRegister ? 'Buat akun user' : 'Masuk akun user',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Pesan jemput, cek status, dan lihat estimasi selesai.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                      const SizedBox(height: 20),
                      if (isRegister) ...[
                        AppTextField(
                          controller: _name,
                          label: 'Nama lengkap',
                          validator: (value) =>
                              Validators.required(value, 'Nama lengkap'),
                        ),
                        const SizedBox(height: 12),
                      ],
                      AppTextField(
                        controller: _username,
                        label: 'Username',
                        validator: (value) =>
                            Validators.required(value, 'Username'),
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _password,
                        label: 'Password',
                        obscureText: true,
                        validator: (value) =>
                            Validators.required(value, 'Password'),
                      ),
                      if (isRegister) ...[
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: _confirmPassword,
                          label: 'Ulangi password',
                          obscureText: true,
                          validator: (value) => value != _password.text
                              ? 'Password tidak sama'
                              : null,
                        ),
                      ],
                      const SizedBox(height: 18),
                      AppButton(
                        label: isRegister ? 'Register Manual' : 'Masuk User',
                        icon: isRegister
                            ? Icons.person_add_alt
                            : Icons.local_shipping_outlined,
                        isLoading: auth.loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'atau',
                              style: TextStyle(color: AppColors.mutedText),
                            ),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _SocialButton(
                        label: 'Lanjut dengan Google',
                        icon: Icons.g_mobiledata,
                        onPressed: () => _showSocialMessage('Google'),
                      ),
                      const SizedBox(height: 10),
                      _SocialButton(
                        label: 'Lanjut dengan Facebook',
                        icon: Icons.facebook,
                        onPressed: () => _showSocialMessage('Facebook'),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isRegister
                            ? 'Sudah punya akun? pilih Login.'
                            : 'Default user: user / user123',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StaffIntro extends StatelessWidget {
  const _StaffIntro({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(wide ? 28 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLogo(width: 260),
          const SizedBox(height: 18),
          Text(
            'Operasional laundry lebih rapi dalam satu dashboard.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            AppVariant.isAdminApp
                ? 'Admin memantau transaksi, layanan, user, kategori, dan laporan operasional laundry.'
                : 'Admin memantau transaksi dan laporan. Kasir mengelola order, pembayaran, jemput, dan status cucian harian.',
            style: TextStyle(color: AppColors.mutedText, height: 1.4),
          ),
          const SizedBox(height: 18),
          const _FeatureLine(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Admin',
            body: 'Kelola layanan, kategori, user, transaksi, dan laporan.',
          ),
          const SizedBox(height: 12),
          if (!AppVariant.isAdminApp) ...[
            const _FeatureLine(
              icon: Icons.point_of_sale_outlined,
              title: 'Kasir',
              body: 'Terima order, proses jemput, catat bayar, cetak invoice.',
            ),
            const SizedBox(height: 12),
          ],
          const _FeatureLine(
            icon: Icons.insights_outlined,
            title: 'Monitoring',
            body: 'Lihat status order masuk, siap diambil, dan selesai.',
          ),
        ],
      ),
    );
  }
}

class _StaffLoginCard extends StatelessWidget {
  const _StaffLoginCard({
    required this.formKey,
    required this.username,
    required this.password,
    required this.loading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController username;
  final TextEditingController password;
  final bool loading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppVariant.isAdminApp ? 'Masuk Admin' : 'Masuk Staff',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              AppVariant.isAdminApp
                  ? 'Khusus admin LaundryUK.'
                  : 'Khusus admin dan kasir LaundryUK.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedText),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: username,
              label: 'Username',
              validator: (value) => Validators.required(value, 'Username'),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: password,
              label: 'Password',
              obscureText: true,
              validator: (value) => Validators.required(value, 'Password'),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: AppVariant.isAdminApp ? 'Login Admin' : 'Login Staf',
              icon: Icons.login,
              isLoading: loading,
              onPressed: onSubmit,
            ),
            const SizedBox(height: 14),
            const Text(
              AppVariant.isAdminApp
                  ? 'Default admin: admin / admin123'
                  : 'Default admin: admin / admin123\nDefault kasir: kasir / kasir123',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: AppColors.purpleSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.darkBlue, size: 42),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(color: AppColors.mutedText, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        foregroundColor: AppColors.navyText,
        side: const BorderSide(color: AppColors.borderGray),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
