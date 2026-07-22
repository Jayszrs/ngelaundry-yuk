class AppConstants {
  static const appName = 'LaundryUK';
  static const adminRole = 'admin';
  static const cashierRole = 'cashier';
  static const userRole = 'user';

  static const operationalRoles = [cashierRole, userRole];
  static const roleLabels = {
    adminRole: 'Admin',
    cashierRole: 'Kasir',
    userRole: 'User',
  };

  static const orderStatuses = [
    'Menunggu Jemput',
    'Diterima',
    'Proses Cuci',
    'Proses Kering',
    'Proses Setrika',
    'Siap Diambil',
    'Selesai',
    'Dibatalkan',
  ];

  static const paymentStatuses = ['Belum Dibayar', 'DP', 'Lunas', 'Refund'];

  static const paymentMethods = ['Cash', 'Transfer', 'QRIS', 'E-Wallet'];
}
