import 'package:flutter/material.dart';
import '../models/habito.dart';
import '../services/armazenamento.dart';
import 'tela_impacto.dart';

// TELA PRINCIPAL: lista de hábitos sustentáveis.
// Aqui dá para adicionar, concluir (checkbox) e remover (arrastar pro lado).
class TelaLista extends StatefulWidget {
  const TelaLista({super.key});

  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {
  List<Habito> _habitos = [];
  int _meta = 10;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarDados(); // ao abrir o app, busca o que estava salvo
  }

  Future<void> _carregarDados() async {
    final habitos = await Armazenamento.carregarHabitos();
    final meta = await Armazenamento.carregarMeta();
    setState(() {
      _habitos = habitos;
      _meta = meta;
      _carregando = false;
    });
  }

  // Toda alteração na lista chama este método para gravar de novo.
  Future<void> _salvar() => Armazenamento.salvarHabitos(_habitos);

  void _adicionar(int tipoIndex, String obs) {
    setState(() {
      _habitos.insert(
        0,
        Habito(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          tipoIndex: tipoIndex,
          observacao: obs,
          criadoEm: DateTime.now(),
        ),
      );
    });
    _salvar();
  }

  void _alternarConcluido(Habito h) {
    setState(() => h.concluido = !h.concluido);
    _salvar();
  }

  void _remover(Habito h) {
    final posicao = _habitos.indexOf(h);
    setState(() => _habitos.remove(h));
    _salvar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${h.tipo.nome}" removido'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () {
            setState(() => _habitos.insert(posicao, h));
            _salvar();
          },
        ),
      ),
    );
  }

  Future<void> _abrirDialogoAdicionar() async {
    int tipoSelecionado = 0;
    final obsController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Novo hábito'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: tipoSelecionado,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Hábito'),
                items: List.generate(
                  tiposHabito.length,
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Text('${tiposHabito[i].icone} ${tiposHabito[i].nome}',
                        overflow: TextOverflow.ellipsis),
                  ),
                ),
                onChanged: (v) => setDialogState(() => tipoSelecionado = v!),
              ),
              TextField(
                controller: obsController,
                decoration:
                    const InputDecoration(labelText: 'Observação (opcional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                _adicionar(tipoSelecionado, obsController.text.trim());
                Navigator.pop(ctx);
              },
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final concluidos = _habitos.where((h) => h.concluido).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🌱 EcoHábitos'),
        actions: [
          // Navegação para a segunda tela
          IconButton(
            icon: const Icon(Icons.eco),
            tooltip: 'Meu impacto',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TelaImpacto(habitos: _habitos, meta: _meta),
                ),
              );
              _carregarDados(); // a meta pode ter mudado na outra tela
            },
          ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '$concluidos de ${_habitos.length} hábitos concluídos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Expanded(
                  child: _habitos.isEmpty
                      ? const Center(
                          child: Text(
                            'Nenhum hábito ainda.\nToque no + para começar!',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
                          itemCount: _habitos.length,
                          itemBuilder: (_, i) {
                            final h = _habitos[i];
                            return Dismissible(
                              key: Key(h.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              onDismissed: (_) => _remover(h),
                              child: CheckboxListTile(
                                value: h.concluido,
                                onChanged: (_) => _alternarConcluido(h),
                                secondary: Text(h.tipo.icone,
                                    style: const TextStyle(fontSize: 28)),
                                title: Text(
                                  h.tipo.nome,
                                  style: TextStyle(
                                    decoration: h.concluido
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  [
                                    '${h.criadoEm.day.toString().padLeft(2, '0')}/'
                                        '${h.criadoEm.month.toString().padLeft(2, '0')}',
                                    if (h.observacao.isNotEmpty) h.observacao,
                                  ].join(' • '),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirDialogoAdicionar,
        child: const Icon(Icons.add),
      ),
    );
  }
}
