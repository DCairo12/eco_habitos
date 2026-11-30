// Tipos de hábito que o usuário pode registrar.
// Cada tipo tem uma economia estimada por vez que é feito
// (litros de água e kg de CO2), usada no cálculo de impacto.
class TipoHabito {
  final String nome;
  final String icone;
  final double aguaLitros;
  final double co2Kg;

  const TipoHabito(this.nome, this.icone, this.aguaLitros, this.co2Kg);
}

// Valores aproximados, só para fins educativos.
const List<TipoHabito> tiposHabito = [
  TipoHabito('Banho de até 5 minutos', '🚿', 45, 0.10),
  TipoHabito('Ir de bike/a pé em vez de carro', '🚲', 0, 1.20),
  TipoHabito('Usar ecobag / recusar sacola', '🛍️', 0, 0.03),
  TipoHabito('Separar o lixo reciclável', '♻️', 0, 0.50),
  TipoHabito('Desligar aparelhos da tomada', '🔌', 0, 0.15),
  TipoHabito('Usar garrafa reutilizável', '🥤', 3, 0.08),
  TipoHabito('Refeição sem carne', '🥗', 1500, 2.00),
];

// Um registro da lista: qual hábito, quando foi criado e se já foi concluído.
class Habito {
  final String id;
  final int tipoIndex;
  final String observacao;
  bool concluido;
  final DateTime criadoEm;

  Habito({
    required this.id,
    required this.tipoIndex,
    this.observacao = '',
    this.concluido = false,
    required this.criadoEm,
  });

  TipoHabito get tipo => tiposHabito[tipoIndex];

  // Converte o objeto em Map para virar JSON e ser salvo.
  Map<String, dynamic> toJson() => {
        'id': id,
        'tipoIndex': tipoIndex,
        'observacao': observacao,
        'concluido': concluido,
        'criadoEm': criadoEm.toIso8601String(),
      };

  // Faz o caminho inverso: recebe o Map lido do JSON e recria o objeto.
  factory Habito.fromJson(Map<String, dynamic> json) => Habito(
        id: json['id'],
        tipoIndex: json['tipoIndex'],
        observacao: json['observacao'] ?? '',
        concluido: json['concluido'] ?? false,
        criadoEm: DateTime.parse(json['criadoEm']),
      );
}
