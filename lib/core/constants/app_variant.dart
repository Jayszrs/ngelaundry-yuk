enum AppAudience { user, staff }

class AppVariant {
  static const _audienceValue = String.fromEnvironment(
    'APP_AUDIENCE',
    defaultValue: 'staff',
  );

  static const audience = _audienceValue == 'user'
      ? AppAudience.user
      : AppAudience.staff;

  static const isUserApp = audience == AppAudience.user;
  static const isStaffApp = audience == AppAudience.staff;

  static const displayName = isUserApp ? 'LaundryUK User' : 'LaundryUK Staff';
}
