import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'rules.dart';

enum StatusProposta { aguardando, aceita, recusada, cancelada }

class Proposta {
  String id;
  String parceiraId;
  bool recebida; // true = a parceira enviou para a Marli
  String ofereco, recebo, mensagem;
  double valor;
  StatusProposta status;
  String codigo, motivo, resposta, quando;
  Proposta({
    required this.id,
    required this.parceiraId,
    required this.recebida,
    required this.ofereco,
    required this.recebo,
    required this.valor,
    this.mensagem = '',
    this.status = StatusProposta.aguardando,
    this.codigo = '',
    this.motivo = '',
    this.resposta = '',
    this.quando = '',
  });
  Map<String, dynamic> toJson() => {
        'id': id, 'p': parceiraId, 'r': recebida, 'o': ofereco, 'rc': recebo, 'v': valor, 'm': mensagem,
        's': status.index, 'c': codigo, 'mo': motivo, 'rs': resposta, 'q': quando,
      };
  static Proposta fromJson(Map<String, dynamic> j) => Proposta(
        id: j['id'], parceiraId: j['p'], recebida: j['r'], ofereco: j['o'], recebo: j['rc'],
        valor: (j['v'] as num).toDouble(), mensagem: j['m'] ?? '', status: StatusProposta.values[j['s']],
        codigo: j['c'] ?? '', motivo: j['mo'] ?? '', resposta: j['rs'] ?? '', quando: j['q'] ?? '',
      );
}

class Mensagem {
  final bool minha;
  final String texto;
  Mensagem(this.minha, this.texto);
  Map<String, dynamic> toJson() => {'m': minha, 't': texto};
  static Mensagem fromJson(Map<String, dynamic> j) => Mensagem(j['m'], j['t']);
}

class Conversa {
  String parceiraId, titulo, codigo, ultima;
  bool confirmada, avaliada;
  List<Mensagem> mensagens;
  Conversa({required this.parceiraId, required this.titulo, required this.codigo, required this.mensagens, this.confirmada = false, this.avaliada = false, this.ultima = ''});
  Map<String, dynamic> toJson() => {
        'p': parceiraId, 't': titulo, 'c': codigo, 'cf': confirmada, 'a': avaliada, 'u': ultima,
        'ms': mensagens.map((m) => m.toJson()).toList(),
      };
  static Conversa fromJson(Map<String, dynamic> j) => Conversa(
        parceiraId: j['p'], titulo: j['t'], codigo: j['c'], confirmada: j['cf'] ?? false, avaliada: j['a'] ?? false,
        ultima: j['u'] ?? '', mensagens: (j['ms'] as List).map((e) => Mensagem.fromJson(Map<String, dynamic>.from(e))).toList(),
      );
}

enum TipoLanc { venda, taxa, despesa, estorno, troca }

class Lancamento {
  String id, descricao, detalhe;
  double valor;
  DateTime data;
  TipoLanc tipo;
  bool estornado;
  Lancamento({required this.id, required this.descricao, required this.detalhe, required this.valor, required this.data, required this.tipo, this.estornado = false});
  Map<String, dynamic> toJson() => {'id': id, 'd': descricao, 'dt': detalhe, 'v': valor, 'data': data.toIso8601String(), 't': tipo.index, 'e': estornado};
  static Lancamento fromJson(Map<String, dynamic> j) => Lancamento(
        id: j['id'], descricao: j['d'], detalhe: j['dt'], valor: (j['v'] as num).toDouble(),
        data: DateTime.parse(j['data']), tipo: TipoLanc.values[j['t']], estornado: j['e'] ?? false,
      );
}

enum StatusVenda { guardado, liberado, devolvido }

class VendaReg {
  String id, item, cliente;
  double valor;
  DateTime data;
  StatusVenda status;
  VendaReg({required this.id, required this.item, required this.cliente, required this.valor, required this.data, this.status = StatusVenda.guardado});
  Map<String, dynamic> toJson() => {'id': id, 'i': item, 'c': cliente, 'v': valor, 'd': data.toIso8601String(), 's': status.index};
  static VendaReg fromJson(Map<String, dynamic> j) => VendaReg(
        id: j['id'], item: j['i'], cliente: j['c'], valor: (j['v'] as num).toDouble(), data: DateTime.parse(j['d']), status: StatusVenda.values[j['s']],
      );
}

/// Estado do app, salvo no próprio celular (armazenamento local).
class AppState extends ChangeNotifier {
  // Conta e empresa
  bool cadastrada = false;
  String nome = 'Marli Souza';
  String negocio = 'Doce Encanto';
  String area = 'Alimentação';
  String email = 'marli@exemplo.com';
  String instituicao = 'Rede Empreende DF';
  String modoNegociar = 'Os dois';
  bool pro = false;
  int pontos = 60;
  int seguidoras = 43;
  double economizado = 160;
  int horasLivres = 3;

  // Fotos enviadas pela usuária (caminhos no celular)
  String? fotoPerfil;
  String? fotoCapa;
  List<Map<String, dynamic>> portfolio = [
    {'f': 'assets/images/doces.jpg', 't': 'Kit de 50 doces', 'v': 120},
    {'f': 'assets/images/bolo.jpg', 't': 'Bolo de festa (2 kg)', 'v': 207},
  ];
  List<Map<String, dynamic>> anuncios = [
    {'f': 'assets/images/doces.jpg', 't': 'Kit de 50 doces para evento', 'q': 'fotos para o cardápio', 'v': 250.0, 'troca': true},
  ];

  // Acessibilidade
  double escalaTexto = 1.0;
  bool altoContraste = false;
  bool lerTelas = false;
  bool lerMensagens = true;
  int velocidade = 1; // 0 devagar, 1 normal, 2 rápida

  // Crédito
  double valorCredito = 1500;
  int mesesCredito = 10;
  List<int> ensaio = [44, 44, -1, -1]; // valor guardado por semana; -1 = não registrado; 0 = não conseguiu

  // Cursos e selos
  Set<String> cursosConcluidos = {'golpes', 'pix'};
  int quizSeguranca = -1; // acertos no mini-curso (-1 = não fez)
  Set<String> selos = {'rede10', 'embaixadora', 'bem', 'contas'};
  String votoOng = 'Casa de acolhida para mulheres';
  bool votou = false;
  double doadoOngs = 10.01;

  // Negócios
  List<Proposta> propostas = [];
  List<Conversa> conversas = [];
  List<Lancamento> caixa = [];
  List<VendaReg> vendas = [];
  int superInteresses = 1;
  Set<String> seguindo = {};
  List<String> denuncias = ['bia'];

  SharedPreferences? _prefs;
  static const _chave = 'herhub_estado_v1';

  bool get temSeguranca => quizSeguranca >= 4 || selos.contains('seguranca');
  String get nivel => Regras.nivel(pontos);
  String get primeiroNome => nome.split(' ').first;
  double get taxaAtual => pro ? Regras.taxaPro : Regras.taxaGratis;
  int indicadorFinanceiro = 870; // saúde financeira (0 a 1000)
  double notaMedia = 4.6;
  int get qtdSelos => selos.length + (temSeguranca && !selos.contains('seguranca') ? 1 : 0);
  int get destaque => Regras.destaque(indicador: indicadorFinanceiro, selos: qtdSelos, nota: notaMedia);

  Future<void> carregar() async {
    _prefs = await SharedPreferences.getInstance();
    final txt = _prefs!.getString(_chave);
    if (txt == null) {
      _semear();
    } else {
      try {
        _deJson(jsonDecode(txt));
      } catch (_) {
        _semear();
      }
    }
    notifyListeners();
  }

  void _semear() {
    final hoje = DateTime.now();
    propostas = [
      Proposta(
        id: 'p-elis', parceiraId: 'elis', recebida: true, ofereco: 'Kit de doces', recebo: 'Maquiagem para fotos', valor: 150,
        mensagem: 'Oi, Marli! Faço a maquiagem das modelos para as fotos do seu cardápio. Em troca, queria um kit de doces para a minha cliente.',
        quando: 'Sáb, 14/12 · 9h',
      ),
    ];
    conversas = [
      Conversa(parceiraId: 'carla', titulo: 'Troca: aventais com a sua marca (vale R\$ 160) pelo seu kit de doces', codigo: 'HH-7K2P', confirmada: true, ultima: 'Combinado!', mensagens: [
        Mensagem(false, 'Oi! Topa trocar? Eu faço os aventais e preciso de doces para a inauguração.'),
        Mensagem(true, 'Topo a troca! Entrego no sábado.'),
        Mensagem(false, 'Combinado!'),
      ]),
      Conversa(parceiraId: 'ana', titulo: 'Troca: ensaio de fotos para cardápio pelo kit de doces', codigo: '', ultima: 'Oi! Topa trocar? Eu faço o ensaio...', mensagens: [
        Mensagem(false, 'Oi! Topa trocar? Eu faço o ensaio de fotos do seu cardápio e preciso de doces para um evento.'),
      ]),
      Conversa(parceiraId: 'bia', titulo: 'Venda: gestão de Instagram por 1 mês · R\$ 180', codigo: '', ultima: 'Aceita 50% de sinal?', mensagens: [
        Mensagem(false, 'Oi, Marli! Faço a gestão do seu Instagram por 1 mês. Aceita 50% de sinal?'),
      ]),
    ];
    caixa = [
      Lancamento(id: 'l1', descricao: 'Venda: kit 30 brigadeiros', detalhe: 'HerHub', valor: 95, data: DateTime(hoje.year, 12, 5), tipo: TipoLanc.venda),
      Lancamento(id: 'l2', descricao: 'Taxa HerHub 7%', detalhe: 'R\$ 1,33 para ONGs', valor: -6.65, data: DateTime(hoje.year, 12, 5), tipo: TipoLanc.taxa),
      Lancamento(id: 'l3', descricao: 'Ingredientes', detalhe: 'cartão', valor: -180, data: DateTime(hoje.year, 12, 3), tipo: TipoLanc.despesa),
      Lancamento(id: 'l4', descricao: 'Embalagens', detalhe: 'Pix', valor: -900, data: DateTime(hoje.year, 12, 2), tipo: TipoLanc.despesa, estornado: true),
      Lancamento(id: 'l5', descricao: 'Estorno: valor digitado errado', detalhe: 'corrige "Embalagens"', valor: 900, data: DateTime(hoje.year, 12, 2), tipo: TipoLanc.estorno),
      Lancamento(id: 'l6', descricao: 'Troca com Carla (aventais)', detalhe: 'troca', valor: 160, data: DateTime(hoje.year, 12, 1), tipo: TipoLanc.troca),
    ];
    vendas = [
      VendaReg(id: 'v1', item: 'Kit de 50 doces', cliente: 'Ana', valor: 200, data: hoje),
      VendaReg(id: 'v2', item: 'Bolo de aniversário', cliente: 'Paula', valor: 180, data: hoje.subtract(const Duration(days: 2))),
      VendaReg(id: 'v3', item: 'Kit 30 brigadeiros', cliente: 'Rita', valor: 95, data: hoje.subtract(const Duration(days: 12)), status: StatusVenda.liberado),
      VendaReg(id: 'v4', item: 'Docinhos festa junina', cliente: 'Escola Arco-Íris', valor: 240, data: hoje.subtract(const Duration(days: 20)), status: StatusVenda.liberado),
      VendaReg(id: 'v5', item: 'Bolo de pote (10)', cliente: 'Bia', valor: 60, data: hoje.subtract(const Duration(days: 25)), status: StatusVenda.devolvido),
    ];
  }

  Map<String, dynamic> _paraJson() => {
        'cad': cadastrada, 'nome': nome, 'neg': negocio, 'area': area, 'email': email, 'inst': instituicao, 'modo': modoNegociar,
        'pro': pro, 'pts': pontos, 'seg': seguidoras, 'eco': economizado, 'hl': horasLivres,
        'esc': escalaTexto, 'ac': altoContraste, 'lt': lerTelas, 'lm': lerMensagens, 'vel': velocidade,
        'vc': valorCredito, 'mc': mesesCredito, 'ens': ensaio,
        'cur': cursosConcluidos.toList(), 'quiz': quizSeguranca, 'selos': selos.toList(), 'voto': votoOng, 'votou': votou, 'doado': doadoOngs,
        'props': propostas.map((p) => p.toJson()).toList(),
        'conv': conversas.map((c) => c.toJson()).toList(),
        'caixa': caixa.map((l) => l.toJson()).toList(),
        'vendas': vendas.map((v) => v.toJson()).toList(),
        'fp': fotoPerfil, 'fc': fotoCapa, 'port': portfolio, 'anu': anuncios,
        'si': superInteresses, 'sgd': seguindo.toList(), 'den': denuncias,
      };

  void _deJson(Map<String, dynamic> j) {
    cadastrada = j['cad'] ?? false;
    nome = j['nome']; negocio = j['neg']; area = j['area']; email = j['email']; instituicao = j['inst']; modoNegociar = j['modo'];
    pro = j['pro']; pontos = j['pts']; seguidoras = j['seg']; economizado = (j['eco'] as num).toDouble(); horasLivres = j['hl'];
    escalaTexto = (j['esc'] as num).toDouble(); altoContraste = j['ac']; lerTelas = j['lt']; lerMensagens = j['lm']; velocidade = j['vel'];
    valorCredito = (j['vc'] as num).toDouble(); mesesCredito = j['mc']; ensaio = List<int>.from(j['ens']);
    cursosConcluidos = Set<String>.from(j['cur']); quizSeguranca = j['quiz']; selos = Set<String>.from(j['selos']);
    votoOng = j['voto']; votou = j['votou']; doadoOngs = (j['doado'] as num).toDouble();
    propostas = (j['props'] as List).map((e) => Proposta.fromJson(Map<String, dynamic>.from(e))).toList();
    conversas = (j['conv'] as List).map((e) => Conversa.fromJson(Map<String, dynamic>.from(e))).toList();
    caixa = (j['caixa'] as List).map((e) => Lancamento.fromJson(Map<String, dynamic>.from(e))).toList();
    vendas = (j['vendas'] as List).map((e) => VendaReg.fromJson(Map<String, dynamic>.from(e))).toList();
    fotoPerfil = j['fp'];
    fotoCapa = j['fc'];
    if (j['port'] != null) portfolio = (j['port'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
    if (j['anu'] != null) anuncios = (j['anu'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
    superInteresses = j['si']; seguindo = Set<String>.from(j['sgd']); denuncias = List<String>.from(j['den']);
  }

  void salvar() {
    notifyListeners();
    _prefs?.setString(_chave, jsonEncode(_paraJson()));
  }

  Future<void> recomecarDemonstracao() async {
    await _prefs?.remove(_chave);
    final novo = AppState();
    novo._semear();
    _deJson(novo._paraJson());
    cadastrada = false;
    salvar();
  }

  // ---------- Códigos ----------
  String novoCodigo(String prefixo) {
    const letras = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return '$prefixo-${List.generate(4, (_) => letras[r.nextInt(letras.length)]).join()}';
  }

  // ---------- Propostas ----------
  Proposta enviarProposta({required String parceiraId, required String ofereco, required String recebo, required double valor, required String mensagem}) {
    final p = Proposta(id: 'p${DateTime.now().millisecondsSinceEpoch}', parceiraId: parceiraId, recebida: false, ofereco: ofereco, recebo: recebo, valor: valor, mensagem: mensagem);
    propostas.insert(0, p);
    salvar();
    return p;
  }

  /// A parceira aceitou a proposta enviada pela Marli.
  Conversa propostaAceitaPelaParceira(Proposta p, String nomeParceira) {
    p.status = StatusProposta.aceita;
    p.codigo = novoCodigo('HH');
    final c = _abrirConversa(p, 'Troca: ${p.recebo.toLowerCase()} pelo seu ${p.ofereco.toLowerCase()}', [
      if (p.mensagem.isNotEmpty) Mensagem(true, p.mensagem),
      Mensagem(false, 'Topo! Vamos combinar o dia?'),
    ]);
    salvar();
    return c;
  }

  void propostaRecusadaPelaParceira(Proposta p) {
    p.status = StatusProposta.recusada;
    p.motivo = 'Agenda cheia';
    p.resposta = 'Adorei a proposta! Só consigo pegar novos pedidos depois do dia 20. Me chama de novo?';
    salvar();
  }

  void cancelarProposta(Proposta p) {
    p.status = StatusProposta.cancelada;
    salvar();
  }

  /// A Marli aceitou uma proposta recebida.
  Conversa aceitarRecebida(Proposta p) {
    p.status = StatusProposta.aceita;
    p.codigo = novoCodigo('HH');
    final c = _abrirConversa(p, 'Troca: ${p.recebo.toLowerCase()} pelo seu ${p.ofereco.toLowerCase()}', [
      Mensagem(false, p.mensagem),
      Mensagem(true, 'Aceito! Combinado para ${p.quando}.'),
    ]);
    pontos = min(100, pontos + 2);
    salvar();
    return c;
  }

  void recusarRecebida(Proposta p, String motivo, String mensagem) {
    p.status = StatusProposta.recusada;
    p.motivo = motivo;
    p.resposta = mensagem;
    salvar();
  }

  Conversa _abrirConversa(Proposta p, String titulo, List<Mensagem> ms) {
    conversas.removeWhere((c) => c.parceiraId == p.parceiraId && !c.confirmada);
    final c = Conversa(parceiraId: p.parceiraId, titulo: titulo, codigo: p.codigo, mensagens: ms, ultima: ms.isNotEmpty ? ms.last.texto : '');
    conversas.insert(0, c);
    return c;
  }

  Conversa? conversaCom(String parceiraId) {
    for (final c in conversas) {
      if (c.parceiraId == parceiraId) return c;
    }
    return null;
  }

  void enviarMensagem(Conversa c, String texto) {
    c.mensagens.add(Mensagem(true, texto));
    c.ultima = texto;
    salvar();
  }

  void confirmarCombinado(Conversa c) {
    if (c.codigo.isEmpty) c.codigo = novoCodigo('HH');
    c.confirmada = true;
    c.mensagens.add(Mensagem(false, 'Confirmado do meu lado também!'));
    salvar();
  }

  // ---------- Caixa ----------
  void lancar(String descricao, double valor, TipoLanc tipo, {String detalhe = ''}) {
    caixa.insert(0, Lancamento(id: 'l${DateTime.now().millisecondsSinceEpoch}', descricao: descricao, detalhe: detalhe, valor: valor, data: DateTime.now(), tipo: tipo));
    salvar();
  }

  /// Nada é apagado: o estorno cria um lançamento contrário.
  void estornar(Lancamento l, String motivo) {
    l.estornado = true;
    caixa.insert(0, Lancamento(
      id: 'l${DateTime.now().millisecondsSinceEpoch}', descricao: 'Estorno: $motivo', detalhe: 'corrige "${l.descricao}"',
      valor: -l.valor, data: DateTime.now(), tipo: TipoLanc.estorno,
    ));
    salvar();
  }

  double get faturamentoAno => 10275 + caixa.where((l) => l.data.isAfter(DateTime(DateTime.now().year, 12, 5)) && (l.tipo == TipoLanc.venda || l.tipo == TipoLanc.troca)).fold(0.0, (a, l) => a + l.valor);

  // ---------- Vendas ----------
  VendaReg registrarVenda(String item, String cliente, double valor) {
    final v = VendaReg(id: 'v${DateTime.now().millisecondsSinceEpoch}', item: item, cliente: cliente, valor: valor, data: DateTime.now());
    vendas.insert(0, v);
    salvar();
    return v;
  }

  void devolver(VendaReg v) {
    v.status = StatusVenda.devolvido;
    salvar();
  }

  /// Simula a passagem dos 7 dias: libera a venda e lança no caixa.
  void liberar(VendaReg v) {
    v.status = StatusVenda.liberado;
    final calc = Regras.calcularVenda(v.valor, pro: pro);
    lancar('Venda: ${v.item.toLowerCase()}', v.valor, TipoLanc.venda, detalhe: 'HerHub');
    lancar('Taxa HerHub ${(calc.percentual * 100).round()}%', -calc.taxa, TipoLanc.taxa, detalhe: '${reais(calc.ongs)} para ONGs');
    doadoOngs += calc.ongs;
    salvar();
  }

  // ---------- Fotos ----------
  void adicionarTrabalho(String foto, String titulo) {
    portfolio.insert(0, {'f': foto, 't': titulo, 'v': 0});
    salvar();
  }

  void adicionarAnuncio({required String? foto, required String titulo, required String trocaPor, required double valor, required bool troca}) {
    anuncios.insert(0, {'f': foto ?? 'assets/images/doces.jpg', 't': titulo, 'q': trocaPor, 'v': valor, 'troca': troca});
    salvar();
  }

  // ---------- Cursos ----------
  void concluirCurso(String id) {
    if (cursosConcluidos.add(id)) pontos = min(100, pontos + 5);
    salvar();
  }
}

/// Dá acesso ao estado em qualquer tela: AppScope.of(context)
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
