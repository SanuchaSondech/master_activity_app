/// 🇹🇭 โมเดลข้อมูลวันหยุดนักขัตฤกษ์ (Holiday Model)
class Holiday {
  final DateTime date;      // วันที่หยุด (YYYY-MM-DD)
  final String localName;   // ชื่อวันหยุดภาษาไทย (เช่น "วันสงกรานต์", "วันเฉลิมพระชนมพรรษา")
  final String name;        // ชื่อวันหยุดภาษาอังกฤษ (เช่น "Songkran Festival")
  final String countryCode; // รหัสประเทศ (เช่น "TH")
  final bool isOfficial;    // เป็นวันหยุดราชการทางการหรือไม่

  const Holiday({
    required this.date,
    required this.localName,
    required this.name,
    this.countryCode = 'TH',
    this.isOfficial = true,
  });

  /// แปลง JSON จาก Nager.Date API เป็น Holiday Object
  factory Holiday.fromJson(Map<String, dynamic> json) {
    return Holiday(
      date: DateTime.parse(json['date'] as String),
      localName: json['localName'] as String? ?? json['name'] as String? ?? 'วันหยุด',
      name: json['name'] as String? ?? 'Public Holiday',
      countryCode: json['countryCode'] as String? ?? 'TH',
      isOfficial: json['isOfficial'] as bool? ??
          (json['types'] != null && (json['types'] as List).contains('Public')),
    );
  }

  /// แปลงเป็น Map สำหรับบันทึก Cache
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().substring(0, 10),
      'localName': localName,
      'name': name,
      'countryCode': countryCode,
      'isOfficial': isOfficial,
    };
  }
}
