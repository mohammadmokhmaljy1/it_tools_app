/// آلة حالات الطلب الثمانية المطابقة لملف SRS (القسم 06)
enum OrderStatus {
  newOrder('جديد', isOpen: true),
  confirmed('مؤكد', isOpen: true),
  outForDelivery('قيد التوصيل', isOpen: true),
  readyForPickup('جاهز للاستلام', isOpen: true),
  completed('مكتمل', isOpen: false),
  cancelled('ملغى', isOpen: false),
  refused('مرفوض', isOpen: false),
  returned('مُرتجع', isOpen: false);

  final String arabicLabel;
  final bool isOpen;

  const OrderStatus(this.arabicLabel, {required this.isOpen});
}
