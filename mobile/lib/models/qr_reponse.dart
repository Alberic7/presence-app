class QrReponse {
  final String contenu;
  final int expireDans; // secondes

  const QrReponse({required this.contenu, required this.expireDans});

  factory QrReponse.fromJson(Map<String, dynamic> json) {
    return QrReponse(
      contenu: json['contenu'] as String,
      expireDans: (json['expire_dans'] as num).toInt(),
    );
  }
}
