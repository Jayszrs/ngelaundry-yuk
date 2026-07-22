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

enum _LoginMode { staff, user }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController(
    text: AppVariant.isUserApp ? 'user' : 'admin',
  );
  final _password = TextEditingController(
    text: AppVariant.isUserApp ? 'user123' : 'admin123',
  );
  _LoginMode _mode = AppVariant.isUserApp ? _LoginMode.user : _LoginMode.staff;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _setMode(_LoginMode value) {
    setState(() {
      _mode = value;
      if (value == _LoginMode.user) {
        _username.text = 'user';
        _password.text = 'user123';
      } else {
        _username.text = 'admin';
        _password.text = 'admin123';
      }
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    final ok = await auth.login(_username.text, _password.text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(auth.error ?? 'Login gagal')));
      return;
    }
    final role = auth.currentUser?.role;
    final wrongApp =
        (AppVariant.isUserApp && role != AppConstants.userRole) ||
        (AppVariant.isStaffApp && role == AppConstants.userRole);
    if (wrongApp) {
      await auth.logout();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppVariant.isUserApp
                ? 'Aplikasi ini khusus user.'
                : 'Aplikasi ini khusus admin dan kasir.',
          ),
        ),
      );
      return;
    }
    final destination = switch (auth.currentUser?.role) {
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isUser = _mode == _LoginMode.user;
    return Scaffold(
      backgroundColor: isUser ? AppColors.softBlue : AppColors.purpleSoft,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: AppCard(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: BrandLogo(width: 250)),
                      const SizedBox(height: 14),
                      if (AppVariant.isStaffApp)
                        SegmentedButton<_LoginMode>(
                          segments: const [
                            ButtonSegment(
                              value: _LoginMode.staff,
                              label: Text('Staf'),
                              icon: Icon(Icons.badge_outlined),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (value) => _setMode(value.single),
                        )
                      else
                        SegmentedButton<_LoginMode>(
                          segments: const [
                            ButtonSegment(
                              value: _LoginMode.user,
                              label: Text('User'),
                              icon: Icon(Icons.home_outlined),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (value) => _setMode(value.single),
                        ),
                      const SizedBox(height: 18),
                      Text(
                        isUser ? 'Laundry dari rumah' : 'Portal staf laundry',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isUser
                            ? 'Pesan jemput, pantau proses, dan lihat estimasi selesai.'
                            : 'Kelola order, pembayaran, laporan, dan operasional kasir.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.mutedText),
                      ),
                      const SizedBox(height: 22),
                      AppTextField(
                        controller: _username,
                        label: 'Username',
                        validator: (value) =>
                            Validators.required(value, 'Username'),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _password,
                        label: 'Password',
                        obscureText: true,
                        validator: (value) =>
                            Validators.required(value, 'Password'),
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: isUser ? 'Masuk User' : 'Login Staf',
                        icon: isUser
                            ? Icons.local_shipping_outlined
                            : Icons.login,
                        isLoading: auth.loading,
                        onPressed: _login,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isUser
                            ? 'Default user: user / user123'
                            : 'Default admin: admin / admin123\nDefault kasir: kasir / kasir123',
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
