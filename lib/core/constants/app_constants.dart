class AppConstants {
  static const appName = 'LaundryKasir Pro';
  static const adminRole = 'admin';
  static const cashierRole = 'cashier';

  static const orderStatuses = [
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
