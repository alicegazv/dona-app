import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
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
  // Conta e empresa (começa vazia: a usuária preenche no cadastro)
  bool cadastrada = false;
  bool logado = false;
  String senhaHash = '';
  String nome = '';
  String negocio = '';
  String area = 'Alimentação';
  String email = '';
  String celular = '';
  String instituicao = 'Rede Empreende DF';
  String modoNegociar = 'Os dois';
  String bio = '';
  String arroba = '';
  String bairro = '';
  bool pro = false;
  int pontos = 0;
  int seguidoras = 0;
  int horasLivres = 10;
  double sobraMensal = 0; // quanto sobra por mês no negócio (informado pela usuária)

  // Fotos enviadas pela usuária (caminhos no celular)
  String? fotoPerfil;
  String? fotoCapa;
  List<Map<String, dynamic>> portfolio = [];
  List<Map<String, dynamic>> anuncios = [];

  // Acessibilidade
  bool audio = false; // botões de ouvir só aparecem quando ligado
  double escalaTexto = 1.0;
  bool altoContraste = false;
  bool lerTelas = false;
  bool lerMensagens = true;
  int velocidade = 1; // 0 devagar, 1 normal, 2 rápida

  // Crédito
  double valorCredito = 1500;
  int mesesCredito = 10;
  List<int> ensaio = [-1, -1, -1, -1]; // valor guardado por semana; -1 = não registrado; 0 = não conseguiu

  // Cursos e selos
  Set<String> cursosConcluidos = {};
  int quizSeguranca = -1; // acertos no mini-curso (-1 = não fez)
  Set<String> selos = {};
  String votoOng = '';
  bool votou = false;
  double doadoOngs = 0;
  int indicadas = 0;

  // Negócios
  List<Proposta> propostas = [];
  List<Conversa> conversas = [];
  List<Lancamento> caixa = [];
  List<VendaReg> vendas = [];
  List<double> avaliacoesRecebidas = [];
  int superInteresses = 1;
  Set<String> seguindo = {};
  List<String> denuncias = [];

  SharedPreferences? _prefs;
  static const _chave = 'dona_estado_v2';

  // ---------- Critérios calculados ----------
  String get nivel => Regras.nivel(pontos);
  String get primeiroNome => nome.trim().isEmpty ? 'você' : nome.trim().split(' ').first;
  String get nomeNegocio => negocio.trim().isEmpty ? 'Meu negócio' : negocio.trim();
  double get taxaAtual => pro ? Regras.taxaPro : Regras.taxaGratis;
  int get combinados => conversas.where((c) => c.confirmada).length;
  double get economizado => caixa.where((l) => l.tipo == TipoLanc.troca && !l.estornado).fold(0.0, (a, l) => a + l.valor);
  double get notaMedia => avaliacoesRecebidas.isEmpty ? 0 : avaliacoesRecebidas.reduce((a, b) => a + b) / avaliacoesRecebidas.length;
  bool get temSeguranca => quizSeguranca >= 4;
  int get mesesComLancamento {
    final hoje = DateTime.now();
    var n = 0;
    for (var k = 0; k < 6; k++) {
      final m = DateTime(hoje.year, hoje.month - k);
      if (caixa.any((l) => l.data.year == m.year && l.data.month == m.month)) {
        n++;
      } else {
        break;
      }
    }
    return n;
  }

  /// Selos pelos critérios oficiais.
  Map<String, bool> get selosConquistados => {
        'seguranca': temSeguranca,
        'rede10': combinados >= 10,
        'embaixadora': indicadas >= 10,
        'bem': avaliacoesRecebidas.length >= 5 && notaMedia >= 4.5,
        'contas': mesesComLancamento >= 6,
        'apoiadora': doadoOngs + creditosDoados >= 20,
      };
  int get qtdSelos => selosConquistados.values.where((v) => v).length;
  double get creditosDoados => caixa.where((l) => l.tipo == TipoLanc.troca && !l.estornado).fold(0.0, (a, l) => a + l.valor * Regras.trocaOngs);

  /// Indicador de saúde financeira (0 a 1000): caixa em dia, vendas liberadas, ensaio e cursos.
  int get indicadorFinanceiro {
    var v = 0;
    v += min(300, mesesComLancamento * 50);
    v += min(200, caixa.length * 10);
    v += min(150, vendas.where((x) => x.status == StatusVenda.liberado).length * 30);
    v += ensaio.where((e) => e > 0).length * 50;
    v += min(150, cursosConcluidos.length * 20);
    return min(1000, v);
  }

  int get destaque => Regras.destaque(indicador: indicadorFinanceiro, selos: qtdSelos, nota: notaMedia);
  String get codigoPassaporte => 'PC-${((nome + email + negocio).hashCode.abs() % 1679616).toRadixString(36).toUpperCase().padLeft(4, 'K')}';
  bool get ensaioConcluido => ensaio.where((e) => e >= 0).length >= 4 && ensaio.where((e) => e > 0).length >= 3;
  int get passoCredito => ensaioConcluido ? 3 : (pontos >= 30 ? 2 : 1);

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

  /// Só as outras pessoas (fictícias) aparecem com movimento; a conta da usuária começa limpa.
  void _semear() {
    propostas = [
      Proposta(
        id: 'p-elis', parceiraId: 'elis', recebida: true, ofereco: 'Um produto ou serviço seu', recebo: 'Maquiagem para fotos', valor: 150,
        mensagem: 'Oi! Vi seu perfil na Dona. Faço maquiagem para as fotos do seu negócio. Topa trocar por algo que você faz?',
        quando: 'Sáb, 14/12 · 9h',
      ),
    ];
    conversas = [
      Conversa(parceiraId: 'ana', titulo: 'Troca: ensaio de fotos para cardápio', codigo: '', ultima: 'Oi! Topa trocar? Faço um ensaio...', mensagens: [
        Mensagem(false, 'Oi! Topa trocar? Faço um ensaio de fotos para o seu negócio e preciso de doces para um evento.'),
      ]),
    ];
    caixa = [];
    vendas = [];
  }

  Map<String, dynamic> _paraJson() => {
        'cad': cadastrada, 'log': logado, 'sh': senhaHash, 'nome': nome, 'neg': negocio, 'area': area, 'email': email, 'cel': celular, 'inst': instituicao, 'modo': modoNegociar,
        'bio': bio, 'arr': arroba, 'bai': bairro, 'pro': pro, 'pts': pontos, 'seg': seguidoras, 'hl': horasLivres, 'sobra': sobraMensal,
        'au': audio, 'esc': escalaTexto, 'ac': altoContraste, 'lt': lerTelas, 'lm': lerMensagens, 'vel': velocidade,
        'vc': valorCredito, 'mc': mesesCredito, 'ens': ensaio,
        'cur': cursosConcluidos.toList(), 'quiz': quizSeguranca, 'selos': selos.toList(), 'voto': votoOng, 'votou': votou, 'doado': doadoOngs, 'ind': indicadas,
        'props': propostas.map((p) => p.toJson()).toList(),
        'conv': conversas.map((c) => c.toJson()).toList(),
        'caixa': caixa.map((l) => l.toJson()).toList(),
        'vendas': vendas.map((v) => v.toJson()).toList(),
        'aval': avaliacoesRecebidas,
        'fp': fotoPerfil, 'fc': fotoCapa, 'port': portfolio, 'anu': anuncios,
        'si': superInteresses, 'sgd': seguindo.toList(), 'den': denuncias,
      };

  void _deJson(Map<String, dynamic> j) {
    cadastrada = j['cad'] ?? false;
    logado = j['log'] ?? false;
    senhaHash = j['sh'] ?? '';
    nome = j['nome'] ?? ''; negocio = j['neg'] ?? ''; area = j['area'] ?? 'Alimentação'; email = j['email'] ?? ''; celular = j['cel'] ?? '';
    instituicao = j['inst'] ?? 'Rede Empreende DF'; modoNegociar = j['modo'] ?? 'Os dois';
    bio = j['bio'] ?? ''; arroba = j['arr'] ?? ''; bairro = j['bai'] ?? '';
    pro = j['pro'] ?? false; pontos = j['pts'] ?? 0; seguidoras = j['seg'] ?? 0; horasLivres = j['hl'] ?? 10; sobraMensal = ((j['sobra'] ?? 0) as num).toDouble();
    audio = j['au'] ?? false; escalaTexto = ((j['esc'] ?? 1) as num).toDouble(); altoContraste = j['ac'] ?? false; lerTelas = j['lt'] ?? false; lerMensagens = j['lm'] ?? true; velocidade = j['vel'] ?? 1;
    valorCredito = ((j['vc'] ?? 1500) as num).toDouble(); mesesCredito = j['mc'] ?? 10; ensaio = List<int>.from(j['ens'] ?? [-1, -1, -1, -1]);
    cursosConcluidos = Set<String>.from(j['cur'] ?? []); quizSeguranca = j['quiz'] ?? -1; selos = Set<String>.from(j['selos'] ?? []);
    votoOng = j['voto'] ?? ''; votou = j['votou'] ?? false; doadoOngs = ((j['doado'] ?? 0) as num).toDouble(); indicadas = j['ind'] ?? 0;
    propostas = ((j['props'] ?? []) as List).map((e) => Proposta.fromJson(Map<String, dynamic>.from(e))).toList();
    conversas = ((j['conv'] ?? []) as List).map((e) => Conversa.fromJson(Map<String, dynamic>.from(e))).toList();
    caixa = ((j['caixa'] ?? []) as List).map((e) => Lancamento.fromJson(Map<String, dynamic>.from(e))).toList();
    vendas = ((j['vendas'] ?? []) as List).map((e) => VendaReg.fromJson(Map<String, dynamic>.from(e))).toList();
    avaliacoesRecebidas = ((j['aval'] ?? []) as List).map((e) => (e as num).toDouble()).toList();
    fotoPerfil = j['fp'];
    fotoCapa = j['fc'];
    portfolio = ((j['port'] ?? []) as List).map((e) => Map<String, dynamic>.from(e)).toList();
    anuncios = ((j['anu'] ?? []) as List).map((e) => Map<String, dynamic>.from(e)).toList();
    superInteresses = j['si'] ?? 1; seguindo = Set<String>.from(j['sgd'] ?? []); denuncias = List<String>.from(j['den'] ?? []);
  }

  void salvar() {
    notifyListeners();
    _prefs?.setString(_chave, jsonEncode(_paraJson()));
  }

  /// Apaga tudo e volta para a tela de boas-vindas.
  Future<void> excluirConta() async {
    await _prefs?.remove(_chave);
    final novo = AppState();
    novo._semear();
    _deJson(novo._paraJson());
    salvar();
  }

  /// Senha guardada como resumo (não fica em texto puro no celular).
  static String resumo(String senha) {
    var h = 0x811C9DC5;
    for (final c in utf8.encode('dona:$senha')) {
      h ^= c;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16);
  }

  void definirSenha(String senha) => senhaHash = resumo(senha);

  /// Entrar com e-mail (ou celular) e senha.
  bool entrar(String login, String senha) {
    final l = login.trim().toLowerCase();
    final ok = cadastrada && senhaHash.isNotEmpty && resumo(senha) == senhaHash && (l == email.trim().toLowerCase() || l.replaceAll(RegExp(r'\D'), '') == celular.replaceAll(RegExp(r'\D'), '') && l.replaceAll(RegExp(r'\D'), '').isNotEmpty);
    if (ok) {
      logado = true;
      salvar();
    }
    return ok;
  }

  void sair() {
    logado = false;
    salvar();
  }

  /// Cadastro concluído: vínculo verificado (+20) e termo aceito (+10).
  void concluirCadastro() {
    cadastrada = true;
    logado = true;
    if (pontos < 30) pontos = 30;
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
    p.codigo = novoCodigo('DN');
    final c = _abrirConversa(p, 'Troca: ${p.recebo} · você oferece: ${p.ofereco.toLowerCase()}', [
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
    p.codigo = novoCodigo('DN');
    final c = _abrirConversa(p, 'Troca: ${p.recebo} · você oferece: ${p.ofereco.toLowerCase()}', [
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
    if (c.codigo.isEmpty) c.codigo = novoCodigo('DN');
    c.confirmada = true;
    c.mensagens.add(Mensagem(false, 'Confirmado do meu lado também!'));
    // A troca entra no caixa (conta no faturamento do MEI) e no que ela economizou.
    final p = Dados.parceira(c.parceiraId);
    final valor = Dados.ofertas.firstWhere((o) => o.parceiraId == p.id).valor;
    caixa.insert(0, Lancamento(id: 'l${DateTime.now().millisecondsSinceEpoch}', descricao: 'Troca com ${p.primeiroNome}', detalhe: 'troca · ${c.codigo}', valor: valor, data: DateTime.now(), tipo: TipoLanc.troca));
    horasLivres = max(0, horasLivres - 2);
    pontos = min(100, pontos + 5);
    salvar();
  }

  /// Quem avalia costuma ser avaliada de volta: a parceira avalia a usuária.
  void avaliar(Conversa c) {
    c.avaliada = true;
    avaliacoesRecebidas.add(5);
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

  /// Faturamento do ano para o MEI: vendas + trocas (estornos descontam).
  double get faturamentoAno {
    final ano = DateTime.now().year;
    return caixa.where((l) => l.data.year == ano && (l.tipo == TipoLanc.venda || l.tipo == TipoLanc.troca)).fold(0.0, (a, l) => a + (l.estornado ? 0 : l.valor));
  }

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
    lancar('Venda: ${v.item.toLowerCase()}', v.valor, TipoLanc.venda, detalhe: 'Dona');
    lancar('Taxa Dona ${(calc.percentual * 100).round()}%', -calc.taxa, TipoLanc.taxa, detalhe: '${reais(calc.ongs)} para ONGs');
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
