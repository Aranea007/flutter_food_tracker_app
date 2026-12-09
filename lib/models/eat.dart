class Eat {
  String? id;
  String? eatwhat;
  String? eatwhen;
  int? eatpay;
  String? eatwho;   
  DateTime? eatdate;
  String? eatimageUrl;

  Eat({
    this.id,
    this.eatwhat,
    this.eatimageUrl,
    this.eatpay,
    this.eatwho,
    this.eatwhen,
    this.eatdate,
  });

  factory Eat.fromJson(Map<String, dynamic> json) {
    return Eat(
      id: json['id'] as String?,
      eatwhat: json['eatwhat'] as String?,
      eatimageUrl: json['eatimageUrl'] as String?,
      eatpay: json['eatpay'] as int?,
      eatwho: json['eatwho'] as String?,
      eatwhen: json['eatwhen'] as String?,
      eatdate: json['eatdate'] != null
          ? DateTime.parse(json['eatdate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eatwhat': eatwhat,
      'eatimageUrl': eatimageUrl,
      'eatpay': eatpay,
      'eatwho': eatwho,
      'eatwhen': eatwhen,
      'eatdate': eatdate?.toIso8601String(),
    };
  }
}