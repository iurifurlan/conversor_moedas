import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/currency_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, double> cotacoes = {};
  final TextEditingController _controller = TextEditingController();
  String moedaOrigem = 'USD';
  String moedaDestino = 'BRL';
  String resultado = '';
  List<String> historico = [];

  @override
  void initState() {
    super.initState();
    carregarCotacoes();
    carregarHistorico();
  }

  Future<void> carregarCotacoes() async {
    cotacoes = await CurrencyService.buscarCotacoes();
    setState(() {});
  }

  Future<void> carregarHistorico() async {
    final prefs = await SharedPreferences.getInstance();
    historico = prefs.getStringList('historico') ?? [];
    setState(() {});
  }

  Future<void> salvarHistorico(String entrada) async {
    final prefs = await SharedPreferences.getInstance();
    historico.add(entrada);
    prefs.setStringList('historico', historico);
  }

  void converter() {
    final valor = double.tryParse(_controller.text);
    if (valor == null || !cotacoes.containsKey(moedaDestino)) return;

    final cotacao = cotacoes[moedaDestino]!;
    final convertido = CurrencyService.converterMoeda(valor, cotacao);
    final formatado = CurrencyService.formatarMoeda(convertido, moedaDestino);

    final entrada = '${CurrencyService.formatarMoeda(valor, moedaOrigem)} → $formatado';
    salvarHistorico(entrada);

    setState(() {
      resultado = entrada;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conversor de Moedas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Valor'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: moedaOrigem,
                    onChanged: (value) => setState(() => moedaOrigem = value!),
                    items: cotacoes.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  ),
                ),
                const SizedBox(width: 10),
                const Text('→'),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    value: moedaDestino,
                    onChanged: (value) => setState(() => moedaDestino = value!),
                    items: cotacoes.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: converter, child: const Text('Converter')),
            const SizedBox(height: 20),
            Text(resultado, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            const Text('Histórico', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: historico.length,
                itemBuilder: (_, index) => ListTile(title: Text(historico[index])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
