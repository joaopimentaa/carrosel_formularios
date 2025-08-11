import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carrossel de Formulários',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const FormularioCarrosselPage(),
    );
  }
}

class FormularioCarrosselPage extends StatefulWidget {
  const FormularioCarrosselPage({super.key});

  @override
  _FormularioCarrosselPageState createState() => _FormularioCarrosselPageState();
}

class _FormularioCarrosselPageState extends State<FormularioCarrosselPage> {
  final List<GlobalKey<FormState>> _formKeys = [GlobalKey<FormState>()];
  final List<TextEditingController> _nomeControllers = [TextEditingController()];
  final List<TextEditingController> _dataNascimentoControllers = [TextEditingController()];
  final List<String?> _sexoSelecionado = [null];

  void _adicionarFormulario() {
    setState(() {
      _formKeys.add(GlobalKey<FormState>());
      _nomeControllers.add(TextEditingController());
      _dataNascimentoControllers.add(TextEditingController());
      _sexoSelecionado.add(null);
    });
  }

  Future<void> _selecionarData(BuildContext context, int index) async {
    final DateTime? dataSelecionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (dataSelecionada != null) {
      setState(() {
        _dataNascimentoControllers[index].text =
            DateFormat('dd/MM/yyyy').format(dataSelecionada);
      });
    }
  }

  bool _validarIdade(String dataNascimento) {
    if (dataNascimento.isEmpty) return false;

    final partes = dataNascimento.split('/');
    if (partes.length != 3) return false;

    final dia = int.tryParse(partes[0]);
    final mes = int.tryParse(partes[1]);
    final ano = int.tryParse(partes[2]);

    if (dia == null || mes == null || ano == null) return false;

    final dataDeNascimento = DateTime(ano, mes, dia);
    final hoje = DateTime.now();
    int idade = hoje.year - dataDeNascimento.year;

    if (hoje.month < dataDeNascimento.month ||
        (hoje.month == dataDeNascimento.month && hoje.day < dataDeNascimento.day)) {
      idade--;
    }

    return idade >= 18;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrossel de Formulários'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _adicionarFormulario,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _formKeys.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: Card(
                      elevation: 4.0,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Form(
                          key: _formKeys[index],
                          child: ListView(
                            children: <Widget>[
                              Text('Formulário ${index + 1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),

                              // Campo: Nome Completo
                              TextFormField(
                                controller: _nomeControllers[index],
                                decoration: const InputDecoration(
                                  labelText: 'Nome Completo',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor, insira o nome completo.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              // Campo: Data de Nascimento
                              TextFormField(
                                controller: _dataNascimentoControllers[index],
                                decoration: InputDecoration(
                                  labelText: 'Data de Nascimento',
                                  hintText: 'DD/MM/AAAA',
                                  border: const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.calendar_today),
                                    onPressed: () => _selecionarData(context, index),
                                  ),
                                ),
                                readOnly: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Selecione a data.';
                                  }
                                  if (!_validarIdade(value)) {
                                    return 'Maior de 18 anos.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              // Campo: Sexo
                              DropdownButtonFormField<String>(
                                value: _sexoSelecionado[index],
                                decoration: const InputDecoration(
                                  labelText: 'Sexo',
                                  border: OutlineInputBorder(),
                                ),
                                items: ['Homem', 'Mulher'].map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (String? newValue) {
                                  setState(() {
                                    _sexoSelecionado[index] = newValue;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Selecione o sexo.';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                bool todosValidados = true;
                for (var key in _formKeys) {
                  if (key.currentState != null && !key.currentState!.validate()) {
                    todosValidados = false;
                  }
                }
                if (todosValidados) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Todos os formulários validados com sucesso!')),
                  );
                }
              },
              child: const Text('Validar Todos os Formulários'),
            ),
          ),
        ],
      ),
    );
  }
}