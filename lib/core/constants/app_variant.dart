enum AppAudience { admin, user, staff }

class AppVariant {
  static const _audienceValue = String.fromEnvironment(
    'APP_AUDIENCE',
    defaultValue: 'staff',
  );

  static const audience = _audienceValue == 'admin'
      ? AppAudience.admin
      : _audienceValue == 'user'
      ? AppAudience.user
      : AppAudience.staff;

  static const isAdminApp = audience == AppAudience.admin;
  static const isUserApp = audience == AppAudience.user;
  static const isStaffApp = audience == AppAudience.staff;

  static const displayName = isAdminApp
      ? 'LaundryUK Admin'
      : isUserApp
      ? 'LaundryUK User'
      : 'LaundryUK Staff';
}
