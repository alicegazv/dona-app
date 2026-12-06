import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'safety.dart';

// 01 · Boas-vindas com animação, entrar (login e senha) e criar novo perfil
class BoasVindas extends StatefulWidget {
  const BoasVindas({super.key});
  @override
  State<BoasVindas> createState() => _BoasVindasState();
}

class _BoasVindasState extends State<BoasVindas> with TickerProviderStateMixin {
  static const fundo = Color(0xFFFEEEF6);
  late final AnimationController entrada = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
  late final AnimationController flutua = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
  late bool modoEntrar = AppScope.read(context).cadastrada;
  final login = TextEditingController();
  final senha = TextEditingController();
  bool verSenha = false;
  String? erro;

  @override
  void dispose() {
    entrada.dispose();
    flutua.dispose();
    super.dispose();
  }

  Animation<double> _faixa(double a, double b) => CurvedAnimation(parent: entrada, curve: Interval(a, b, curve: Curves.easeOutCubic));

  void _entrar() {
    final st = AppScope.read(context);
    if (!st.cadastrada) {
      setState(() => erro = 'Ainda não existe conta neste celular. Toque em "Criar novo perfil".');
      return;
    }
    if (st.entrar(login.text, senha.text)) {
      vibrar();
      Navigator.of(context).pushReplacement(rota(const Shell()));
    } else {
      setState(() => erro = 'E-mail, celular ou senha não conferem. Confira e tente de novo.');
    }
  }

  Future<void> _novoPerfil() async {
    final st = AppScope.read(context);
    if (st.cadastrada) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Criar um novo perfil?'),
          content: const Text('Já existe uma conta neste celular. Criar outra apaga a conta atual e os dados dela.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), style: FilledButton.styleFrom(backgroundColor: HH.prim), child: const Text('Criar novo')),
          ],
        ),
      );
      if (ok != true) return;
      await st.excluirConta();
    }
    if (mounted) Navigator.of(context).push(rota(const CriarConta()));
  }

  @override
  Widget build(BuildContext context) {
    final teclado = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      backgroundColor: fundo,
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        // ondas rosa nos cantos, como na arte da marca
        Positioned.fill(child: AnimatedBuilder(animation: flutua, builder: (_, __) => CustomPaint(painter: _Ondas(flutua.value)))),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(children: [
                const Spacer(),
                BotaoIcone(Icons.accessibility_new_rounded, rotulo: 'Acessibilidade e áudio', cor: HH.primTexto, fundo: Colors.white, onTap: () => Navigator.of(context).push(rota(const Acessibilidade()))),
                const BotaoOuvir('Dona. Troque o que você sabe fazer com outras empreendedoras. Entre com seu e-mail e senha, ou crie um novo perfil.'),
              ]),
            ),
            FadeTransition(
              opacity: _faixa(0, 0.5),
              child: ScaleTransition(scale: Tween(begin: 0.8, end: 1.0).animate(_faixa(0, 0.6)), child: const DonaLogo(tamanho: 56)),
            ),
            const SizedBox(height: 6),
            FadeTransition(
              opacity: _faixa(0.3, 0.8),
              child: const Text('Troque o que você sabe fazer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: HH.texto)),
            ),
            if (!teclado)
              Expanded(
                child: FadeTransition(
                  opacity: _faixa(0.2, 0.9),
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(_faixa(0.2, 0.9)),
                    child: AnimatedBuilder(
                      animation: flutua,
                      builder: (_, c) => Transform.translate(offset: Offset(0, -8 * Curves.easeInOut.transform(flutua.value)), child: c),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Image.asset('assets/images/abraco.jpg', fit: BoxFit.contain, semanticLabel: 'Ilustração de duas mulheres se abraçando'),
                      ),
                    ),
                  ),
                ),
              )
            else
              const Spacer(),
            SlideTransition(
              position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(_faixa(0.45, 1)),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: HH.prim.withAlpha(40), blurRadius: 30, offset: const Offset(0, 10))]),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: modoEntrar ? _formEntrar() : _boasVindas(),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _boasVindas() => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Seu bolo vale uma foto profissional. Sem gastar dinheiro e com empreendedoras verificadas.', textAlign: TextAlign.center, style: TextStyle(color: HH.suave, fontSize: 15, height: 1.4)),
        const SizedBox(height: 16),
        HButton('Criar novo perfil', onTap: _novoPerfil),
        const SizedBox(height: 4),
        TextLink('Já tenho conta · Entrar', onTap: () => setState(() => modoEntrar = true)),
      ]);

  Widget _formEntrar() => AutofillGroup(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Entrar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(
            controller: login,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email, AutofillHints.username],
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => erro = null),
            decoration: const InputDecoration(hintText: 'E-mail ou celular', prefixIcon: Icon(Icons.person_outline_rounded)),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: senha,
            obscureText: !verSenha,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _entrar(),
            onChanged: (_) => setState(() => erro = null),
            decoration: InputDecoration(
              hintText: 'Senha',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              errorText: erro,
              errorMaxLines: 3,
              suffixIcon: IconButton(
                tooltip: verSenha ? 'Esconder senha' : 'Mostrar senha',
                icon: Icon(verSenha ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => verSenha = !verSenha),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextLink('Esqueci minha senha', cor: HH.suave, onTap: () => avisar(context, 'Fale com a sua instituição parceira para recuperar o acesso (demonstração).')),
          ),
          HButton('Entrar', onTap: login.text.trim().isNotEmpty && senha.text.isNotEmpty ? _entrar : null),
          const SizedBox(height: 4),
          TextLink('Criar novo perfil', onTap: _novoPerfil),
        ]),
      );
}

class _Ondas extends CustomPainter {
  final double t;
  _Ondas(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, d = 10 * t;
    final p1 = Paint()..color = HH.prim.withAlpha(200);
    final p2 = Paint()..color = HH.primEscura.withAlpha(220);
    final topo = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.55, 0)
      ..cubicTo(w * 0.42, h * 0.07 + d, w * 0.18, h * 0.06, 0, h * 0.16 + d)
      ..close();
    canvas.drawPath(topo, p1);
    final topo2 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.28, 0)
      ..cubicTo(w * 0.22, h * 0.05, w * 0.1, h * 0.06 - d, 0, h * 0.1)
      ..close();
    canvas.drawPath(topo2, p2);
    final baixo = Path()
      ..moveTo(w, h)
      ..lineTo(w * 0.35, h)
      ..cubicTo(w * 0.55, h * 0.93 - d, w * 0.8, h * 0.92, w, h * 0.82 - d)
      ..close();
    canvas.drawPath(baixo, p1);
    final baixo2 = Path()
      ..moveTo(w, h)
      ..lineTo(w * 0.65, h)
      ..cubicTo(w * 0.78, h * 0.95, w * 0.9, h * 0.94 + d, w, h * 0.9)
      ..close();
    canvas.drawPath(baixo2, p2);
  }

  @override
  bool shouldRepaint(covariant _Ondas old) => old.t != t;
}

// 13 · Criar conta (validação em tempo real)
class CriarConta extends StatefulWidget {
  const CriarConta({super.key});
  @override
  State<CriarConta> createState() => _CriarContaState();
}

class _CriarContaState extends State<CriarConta> {
  int modo = 0; // 0 e-mail, 1 celular
  final contato = TextEditingController();
  final senha = TextEditingController();
  final confirma = TextEditingController();
  bool lgpd = false;
  bool verSenha = false;

  String? get erroContato {
    final v = contato.text.trim();
    if (v.isEmpty) return null;
    if (modo == 0) {
      final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]{2,}$').hasMatch(v);
      return ok ? null : 'E-mail incompleto. Termine com .com ou .com.br, como seunome@email.com';
    }
    final dig = v.replaceAll(RegExp(r'\D'), '');
    return dig.length >= 10 ? null : 'Digite o celular com DDD, como (61) 99999-0000';
  }

  int get forca {
    final s = senha.text;
    var f = 0;
    if (s.length >= 8) f++;
    if (RegExp(r'[A-Za-z]').hasMatch(s) && RegExp(r'\d').hasMatch(s)) f++;
    if (s.length >= 12 || RegExp(r'[^A-Za-z0-9]').hasMatch(s)) f++;
    return f;
  }

  String? get erroConfirma => confirma.text.isEmpty || confirma.text == senha.text ? null : 'As senhas não são iguais';

  bool get podeSeguir => contato.text.isNotEmpty && erroContato == null && forca >= 2 && confirma.text == senha.text && lgpd;

  @override
  Widget build(BuildContext context) {
    final cores = [HH.borda, HH.erro, HH.destaque, HH.venda];
    final textos = ['Mínimo de 8 caracteres, com letra e número', 'Senha fraca · use letra e número', 'Senha boa · mínimo de 8 caracteres, com letra e número', 'Senha forte'];
    return Tela(
      topo: const Passos(1, 5),
      filhos: [
        Semantics(header: true, child: Text('Crie sua conta', style: Theme.of(context).textTheme.headlineMedium)),
        Text('Uma conta por pessoa: cada e-mail ou celular só pode ser usado uma vez.', style: Theme.of(context).textTheme.bodyMedium),
        Segmentado(opcoes: const ['E-mail', 'Celular'], atual: modo, onChange: (i) => setState(() {
              modo = i;
              contato.clear();
            })),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo(modo == 0 ? 'E-mail' : 'Celular'),
          TextField(
            controller: contato,
            keyboardType: modo == 0 ? TextInputType.emailAddress : TextInputType.phone,
            autofillHints: [modo == 0 ? AutofillHints.email : AutofillHints.telephoneNumber],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: modo == 0 ? 'seunome@email.com' : '(61) 99999-0000', errorText: erroContato, errorMaxLines: 3),
          ),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Senha'),
          TextField(
            controller: senha,
            obscureText: !verSenha,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Crie uma senha',
              suffixIcon: IconButton(
                tooltip: verSenha ? 'Esconder senha' : 'Mostrar senha',
                icon: Icon(verSenha ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => verSenha = !verSenha),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              Expanded(child: Container(height: 6, decoration: BoxDecoration(color: i < forca ? cores[forca] : HH.borda, borderRadius: BorderRadius.circular(9)))),
              if (i < 2) const SizedBox(width: 4),
            ],
          ]),
          const SizedBox(height: 6),
          Text(textos[forca], style: TextStyle(fontSize: 12, color: forca >= 2 ? HH.venda : HH.suave)),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Confirmar senha'),
          TextField(controller: confirma, obscureText: true, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'Repita a senha', errorText: erroConfirma)),
        ]),
        Semantics(
          checked: lgpd,
          child: InkWell(
            onTap: () => setState(() => lgpd = !lgpd),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Checkbox(value: lgpd, activeColor: HH.prim, onChanged: (v) => setState(() => lgpd = v ?? false)),
              const Expanded(child: Padding(padding: EdgeInsets.only(top: 12), child: Text('Aceito o uso dos meus dados só para combinar trocas e vendas (LGPD).', style: TextStyle(fontSize: 14)))),
            ]),
          ),
        ),
      ],
      rodape: HButton('Continuar', onTap: podeSeguir
          ? () {
              final st = AppScope.read(context);
              st.definirSenha(senha.text);
              if (modo == 0) {
                st.email = contato.text.trim();
              } else {
                st.celular = contato.text.trim();
              }
              Navigator.of(context).push(rota(const Termo()));
            }
          : null),
    );
  }
}

// 14 · Termo de compromisso
class Termo extends StatefulWidget {
  const Termo({super.key});
  @override
  State<Termo> createState() => _TermoState();
}

class _TermoState extends State<Termo> {
  bool concordo = false, autorizo = false;
  static const itens = [
    ['Cumprir o combinado', 'Entregar no prazo e com a qualidade anunciada.'],
    ['Ser honesta', 'Anunciar só o que faço, com preço verdadeiro.'],
    ['Negociar pelo app', 'Todo combinado confirmado com códiga Dona.'],
    ['Pagamento seguro', 'Nunca pagamento total adiantado; sinal de até 50%.'],
    ['Respeito', 'Nenhuma discriminação, assédio ou ofensa.'],
    ['Proteger dados', 'Não pedir senha, documento ou cartão (LGPD).'],
    ['Vínculo institucional', 'Meu acesso existe porque comprovo vínculo pelo e-mail da instituição.'],
    ['Consequências', 'Quem descumprir perde pontos, o selo e pode ser suspensa.'],
  ];

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Passos(2, 5),
      espaco: 12,
      filhos: [
        Semantics(header: true, child: Text('Termo de compromisso', style: Theme.of(context).textTheme.headlineMedium)),
        for (var i = 0; i < itens.length; i++)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28, height: 28, alignment: Alignment.center,
              decoration: const BoxDecoration(color: HH.primClara, shape: BoxShape.circle),
              child: Text('${i + 1}', style: const TextStyle(color: HH.primTexto, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(itens[i][0], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(itens[i][1], style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          ]),
        const Divider(color: HH.borda),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, activeColor: HH.prim,
          value: concordo, onChanged: (v) => setState(() => concordo = v ?? false),
          title: const Text('Li e concordo com os 8 combinados.', style: TextStyle(fontSize: 14)),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, activeColor: HH.prim,
          value: autorizo, onChanged: (v) => setState(() => autorizo = v ?? false),
          title: const Text('Autorizo confirmar meu vínculo pelo e-mail da instituição.', style: TextStyle(fontSize: 14)),
        ),
      ],
      rodape: HButton('Aceitar e continuar', onTap: concordo && autorizo ? () => Navigator.of(context).push(rota(const Vinculo())) : null),
    );
  }
}

// 15 · Vínculo institucional
class Vinculo extends StatefulWidget {
  const Vinculo({super.key});
  @override
  State<Vinculo> createState() => _VinculoState();
}

class _VinculoState extends State<Vinculo> {
  String inst = Dados.instituicoes.first;
  final email = TextEditingController();
  final codigo = TextEditingController();
  bool enviado = false;

  String get dominio => Dados.dominios[inst]!;
  String? get erroEmail {
    final v = email.text.trim();
    if (v.isEmpty) return null;
    return v.endsWith('@$dominio') ? null : 'Use o e-mail da instituição, terminado em @$dominio';
  }

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Passos(3, 5),
      filhos: [
        Semantics(header: true, child: Text('Confirme seu vínculo', style: Theme.of(context).textTheme.headlineMedium)),
        Text('A Dona é para empreendedoras de instituições parceiras. O e-mail institucional libera o acesso e o selo de verificada.', style: Theme.of(context).textTheme.bodyMedium),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Instituição'),
          DropdownButtonFormField<String>(
            value: inst,
            items: [for (final i in Dados.instituicoes) DropdownMenuItem(value: i, child: Text(i))],
            onChanged: (v) => setState(() {
              inst = v!;
              enviado = false;
            }),
          ),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('E-mail institucional'),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, onChanged: (_) => setState(() => enviado = false), decoration: InputDecoration(errorText: erroEmail, errorMaxLines: 2)),
          const SizedBox(height: 6),
          Text('Aceitamos e-mails terminados em @$dominio. E-mail pessoal não comprova vínculo.', style: Theme.of(context).textTheme.bodySmall),
        ]),
        if (!enviado)
          HButton('Enviar código', tipo: TipoBotao.secundario, onTap: email.text.isNotEmpty && erroEmail == null
              ? () {
                  setState(() => enviado = true);
                  avisar(context, 'Código enviado. Na demonstração, use 482913.');
                }
              : null)
        else ...[
          Row(children: const [Text('Código enviado ', style: TextStyle(color: HH.venda, fontWeight: FontWeight.w600)), Icon(Icons.check_circle, color: HH.venda, size: 18)]),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Rotulo('Código de 6 números'),
            TextField(
              controller: codigo, keyboardType: TextInputType.number, maxLength: 6, onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 22, letterSpacing: 10, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(counterText: '', hintText: '000000'),
            ),
          ]),
        ],
      ],
      rodape: HButton('Confirmar vínculo', onTap: enviado && codigo.text.length == 6
          ? () {
              final st = AppScope.read(context);
              st.instituicao = inst;
              st.salvar();
              Navigator.of(context).push(rota(const SuaEmpresa()));
            }
          : null),
    );
  }
}

// 16 · Sua empresa
class SuaEmpresa extends StatefulWidget {
  const SuaEmpresa({super.key});
  @override
  State<SuaEmpresa> createState() => _SuaEmpresaState();
}

class _SuaEmpresaState extends State<SuaEmpresa> {
  late final nome = TextEditingController(text: AppScope.read(context).nome);
  late final negocio = TextEditingController(text: AppScope.read(context).negocio);
  String area = 'Alimentação';
  String modo = 'Os dois';
  static const areas = Dados.areas;

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Passos(4, 5),
      filhos: [
        Semantics(header: true, child: Text('Sua empresa', style: Theme.of(context).textTheme.headlineMedium)),
        Cartao(
          cor: HH.primClara,
          child: Row(children: [
            Semantics(
              button: true,
              label: 'Trocar foto de perfil',
              child: GestureDetector(
                onTap: () async {
                  final f = await EscolherFoto.abrir(context, titulo: 'Foto de perfil');
                  if (f != null && context.mounted) {
                    final st = AppScope.read(context);
                    st.fotoPerfil = f;
                    st.salvar();
                  }
                },
                child: Stack(children: [
                  const MeuAvatar(tamanho: 56),
                  Positioned(right: 0, bottom: 0, child: Container(width: 22, height: 22, decoration: BoxDecoration(color: HH.prim, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.camera_alt, size: 12, color: Colors.white))),
                ]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(nome.text.isEmpty ? 'Seu nome' : nome.text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text('${negocio.text.isEmpty ? 'Seu negócio' : negocio.text} · $area', style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          ]),
        ),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Seu nome'), TextField(controller: nome, textCapitalization: TextCapitalization.words, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Nome e sobrenome'))])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Negócio'), TextField(controller: negocio, textCapitalization: TextCapitalization.words, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Nome do negócio'))])),
        ]),
        const Rotulo('O que você faz?'),
        GridView.count(
          crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.0,
          children: [
            for (final a in areas)
              Cartao(
                padding: const EdgeInsets.all(8),
                cor: area == a[0] ? HH.primClara : HH.sup,
                corBorda: area == a[0] ? HH.prim : null,
                onTap: () => setState(() => area = a[0] as String),
                child: Semantics(
                  selected: area == a[0],
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(a[1] as IconData, color: area == a[0] ? HH.primTexto : HH.texto),
                    const SizedBox(height: 6),
                    Text(a[0] as String, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 12.5, height: 1.15, fontWeight: FontWeight.w700, color: area == a[0] ? HH.primTexto : HH.texto)),
                  ]),
                ),
              ),
          ],
        ),
        const Rotulo('Como você quer negociar?'),
        Wrap(spacing: 8, children: [
          for (final m in ['Trocar', 'Vender', 'Os dois']) Pilula(m, ativa: modo == m, onTap: () => setState(() => modo = m)),
        ]),
      ],
      rodape: HButton('Continuar', onTap: nome.text.trim().isNotEmpty && negocio.text.trim().isNotEmpty
          ? () {
              final st = AppScope.read(context);
              st.nome = nome.text.trim();
              st.negocio = negocio.text.trim();
              st.area = area;
              st.modoNegociar = modo;
              st.salvar();
              Navigator.of(context).push(rota(const CriarAnuncio(cadastro: true)));
            }
          : null),
    );
  }
}

// 17 · Criar anúncio
class CriarAnuncio extends StatefulWidget {
  final bool cadastro;
  const CriarAnuncio({super.key, this.cadastro = false});
  @override
  State<CriarAnuncio> createState() => _CriarAnuncioState();
}

class _CriarAnuncioState extends State<CriarAnuncio> {
  bool troca = true;
  final servico = TextEditingController();
  final quero = TextEditingController();
  final valor = TextEditingController();
  String? foto;

  @override
  Widget build(BuildContext context) {
    final v = double.tryParse(valor.text.replaceAll(',', '.')) ?? 0;
    return Tela(
      topo: widget.cadastro ? const Passos(5, 5) : const Cabecalho('Novo anúncio'),
      filhos: [
        Semantics(header: true, child: Text('O que você oferece?', style: Theme.of(context).textTheme.headlineMedium)),
        CampoFoto(foto: foto, onEscolher: (f) => setState(() => foto = f)),
        Segmentado(opcoes: const ['Trocar', 'Vender'], atual: troca ? 0 : 1, onChange: (i) => setState(() => troca = i == 0)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Serviço'),
          TextField(controller: servico, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Ex.: Kit de 50 doces para evento')),
        ]),
        if (troca)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Rotulo('O que você quer em troca'),
            TextField(controller: quero, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Ex.: Fotos para o cardápio')),
          ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo(troca ? 'Quanto custaria sem troca' : 'Preço'),
          TextField(controller: valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixText: 'R\$ ', hintText: '0')),
        ]),
        const Text('Prévia do anúncio', style: TextStyle(fontWeight: FontWeight.w700, color: HH.suave, fontSize: 12, letterSpacing: 0.6)),
        Cartao(
          padding: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (foto != null) Foto(foto!, height: 110, descricao: 'Foto do serviço') else Container(height: 110, color: HH.primClara, child: const Icon(Icons.image_outlined, color: HH.primTexto)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tag(troca ? 'Troca' : 'Venda', tipo: troca ? TipoTag.troca : TipoTag.venda),
                const SizedBox(height: 8),
                Text(servico.text.isEmpty ? 'Nome do seu serviço' : servico.text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(troca ? 'Troca por: ${quero.text.toLowerCase()}' : 'R\$ ${valor.text} por serviço',
                    style: TextStyle(color: troca ? HH.primTexto : HH.venda, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ],
      rodape: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HButton('Publicar anúncio', onTap: servico.text.trim().isNotEmpty && v > 0
          ? () {
              final st = AppScope.read(context);
              st.adicionarAnuncio(foto: foto, titulo: servico.text.trim(), trocaPor: quero.text.trim().toLowerCase(), valor: v, troca: troca);
              if (widget.cadastro) {
                st.concluirCadastro();
              } else {
                st.salvar();
              }
              Navigator.of(context).pushAndRemoveUntil(rota(const Shell()), (_) => false);
              avisar(context, 'Anúncio publicado! Veja em Meu perfil › Meus anúncios.');
            }
          : null),
        if (widget.cadastro)
          TextLink('Pular por agora', cor: HH.suave, onTap: () {
            AppScope.read(context).concluirCadastro();
            Navigator.of(context).pushAndRemoveUntil(rota(const Shell()), (_) => false);
          }),
      ]),
    );
  }
}
