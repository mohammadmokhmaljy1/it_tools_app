/// طريقة التسليم المتاحة في المتجر
enum DeliveryMethod {
  pickup('استلام من المتجر'),
  shipping('توصيل للمحافظة');

  final String arabicLabel;
  const DeliveryMethod(this.arabicLabel);
}

/// عملة الدفع عند الاستلام
enum PaymentCurrency {
  usd('دولار أمريكي (USD)'),
  syp('ليرة سورية (SYP)');

  final String arabicLabel;
  const PaymentCurrency(this.arabicLabel);
}

/// محافظة سورية مع رسوم الشحن الخاصة بها
class Governorate {
  final String id;
  final String name;
  final double shippingFee;

  const Governorate({
    required this.id,
    required this.name,
    required this.shippingFee,
  });
}

/// عنوان الشحن الخاص بالمستخدم
class Address {
  final String id;
  final String label;
  final String governorateId;
  final String governorateName;
  final String details;
  final String phone;
  final bool isDefault;

  const Address({
    required this.id,
    required this.label,
    required this.governorateId,
    required this.governorateName,
    required this.details,
    required this.phone,
    this.isDefault = false,
  });
}

/// خيارات إتمام الطلب التي تُجلب عند فتح شاشة الدفع
class CheckoutOptions {
  final String pickupStore;
  final List<Governorate> governorates;
  final bool pickupOnly;
  final double exchangeRate;

  const CheckoutOptions({
    required this.pickupStore,
    required this.governorates,
    required this.pickupOnly,
    required this.exchangeRate,
  });
}

/// معاينة الفاتورة النهائية قبل إرسال الطلب
class CheckoutPreview {
  final double subtotal;
  final double offersDiscount;
  final double couponDiscount;
  final double shippingFee;
  final double totalUsd;
  final double exchangeRate;
  final double totalSyp;

  const CheckoutPreview({
    required this.subtotal,
    this.offersDiscount = 0,
    this.couponDiscount = 0,
    required this.shippingFee,
    required this.totalUsd,
    required this.exchangeRate,
    required this.totalSyp,
  });
}

/// طلب إنشاء الطلبية عند الضغط على «تأكيد الطلب»
class PlaceOrderRequest {
  final DeliveryMethod deliveryMethod;
  final String? addressId;
  final String? governorateId;
  final PaymentCurrency paymentCurrency;
  final String? couponCode;
  final String? notes;

  const PlaceOrderRequest({
    required this.deliveryMethod,
    this.addressId,
    this.governorateId,
    required this.paymentCurrency,
    this.couponCode,
    this.notes,
  });
}
