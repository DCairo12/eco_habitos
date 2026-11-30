import 'package:flutter/material.dart';
import '../models/habito.dart';
import '../services/armazenamento.dart';

// SEGUNDA TELA (diferencial criativo):
// - soma a água e o CO2 economizados pelos hábitos concluídos
// - converte o CO2 em "árvores equivalentes"
// - mostra o progresso da meta semanal (editável)
// - mostra uma dica do dia
class TelaImpacto extends StatefulWidget {
  final List<Habito> habitos;
  final int meta;

  const TelaImpacto({super.key, required this.habitos, required this.meta});

  @override
  State<TelaImpacto> createState() => _TelaImpactoState();
}

const List<String> dicas = [
  'Feche a torneira enquanto escova os dentes: economiza até 12 litros.',
  'Lâmpadas LED gastam até 80% menos energia que as incandescentes.',
  'Óleo de cozinha usado nunca vai na pia: leve a um ponto de coleta.',
  'Leve sua garrafa d\'água e evite copos descartáveis.',
  'Aproveite a água da máquina de lavar para limpar o quintal.',
  'Prefira produtos da feira local: menos transporte, menos CO2.',
  'Tire o carregador da tomada quando não estiver usando.',
];

class _TelaImpactoState extends State<TelaImpacto> {
  late int _meta;

  @override
  void initState() {
    super.initState();
    _meta = widget.meta;
  }

  // Uma árvore adulta absorve cerca de 22 kg de CO2 por ano.
  static const double co2PorArvoreAno = 22;

  bool _ehDaSemana(DateTime d) {
    final agora = DateTime.now();
    final inicioSemana = DateTime(agora.year, agora.month, agora.day)
        .subtract(Duration(days: agora.weekday - 1));
    return !d.isBefore(inicioSemana);
  }

  @override
  Widget build(BuildContext context) {
    final concluidos = widget.habitos.where((h) => h.concluido).toList();
    final agua = concluidos.fold<double>(0, (s, h) => s + h.tipo.aguaLitros);
    final co2 = concluidos.fold<double>(0, (s, h) => s + h.tipo.co2Kg);
    final arvores = co2 / co2PorArvoreAno;

    final daSemana = concluidos.where((h) => _ehDaSemana(h.criadoEm)).length;
    final progresso = (_meta == 0 ? 0.0 : daSemana / _meta).clamp(0.0, 1.0);

    // A dica muda conforme o dia do ano.
    final diaDoAno =
        DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    final dica = dicas[diaDoAno % dicas.length];

    return Scaffold(
      appBar: AppBar(title: const Text('Meu impacto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _cartao('💧', '${agua.toStringAsFixed(0)} L', 'água poupada'),
              _cartao('🌍', '${co2.toStringAsFixed(1)} kg', 'CO₂ evitado'),
              _cartao('🌳', arvores.toStringAsFixed(2), 'árvores/ano'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Meta semanal', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progresso, minHeight: 14),
          const SizedBox(height: 8),
          Text('$daSemana de $_meta hábitos concluídos nesta semana'
              '${progresso >= 1 ? ' 🎉 Meta batida!' : ''}'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _meta > 1
                    ? () {
                        setState(() => _meta--);
                        Armazenamento.salvarMeta(_meta);
                      }
                    : null,
              ),
              Text('Meta: $_meta',
                  style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () {
                  setState(() => _meta++);
                  Armazenamento.salvarMeta(_meta);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡 Dica do dia',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(dica),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartao(String icone, String valor, String legenda) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Column(
            children: [
              Text(icone, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(valor,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text(legenda,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
