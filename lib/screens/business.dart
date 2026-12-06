import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data.dart';
import '../rules.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'credit.dart';
import 'onboarding.dart';
import 'safety.dart';

// 11 · Minha empresa
class MinhaEmpresa extends StatefulWidget {
  const MinhaEmpresa({super.key});
  @override
  State<MinhaEmpresa> createState() => _MinhaEmpresaState();
}

class _MinhaEmpresaState extends State<MinhaEmpresa> {
  bool mais = false;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), children: [
        Row(children: [
          GestureDetector(onTap: () => Navigator.of(context).push(rota(const MeuPerfil())), child: const MeuAvatar(tamanho: 64)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(st.nomeNegocio, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                const SizedBox(width: 8),
                const Verificada(),
              ]),
              Text([st.nome, st.area, st.bairro].where((x) => x.trim().isNotEmpty).join(' · '), style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
          BotaoOuvir('Minha empresa. ${st.nomeNegocio}. ${st.pontos} pontos de confiança, nível ${st.nivel}.'),
        ]),
        const SizedBox(height: 12),
        HButton('Editar perfil', tipo: TipoBotao.contorno, icone: Icons.edit_outlined, compacto: true, onTap: () => Navigator.of(context).push(rota(const EditarPerfil()))),
        const SizedBox(height: 16),
        Cartao(
          padding: const EdgeInsets.symmetric(vertical: 12),
          onTap: () => Navigator.of(context).push(rota(const MeuPerfil())),
          child: Row(children: [
            _Num('${st.seguidoras}', 'Seguidoras'),
            _Num('${st.combinados}', st.combinados == 1 ? 'Combinado' : 'Combinados'),
            _Num('${st.pontos}', 'Confiança'),
          ]),
        ),
        const SizedBox(height: 24),
        const _Grupo('MEU NEGÓCIO'),
        _Item(Icons.receipt_long_outlined, 'Meu caixa', 'Lançamentos, estorno e limite do MEI', () => Navigator.of(context).push(rota(const Caixa()))),
        _Item(Icons.point_of_sale_outlined, 'Minhas vendas', 'Pagamento protegido de 7 dias', () => Navigator.of(context).push(rota(const MinhasVendas()))),
        _Item(Icons.account_balance_outlined, 'Crédito justo', 'Passo ${st.passoCredito} de 3', () => Navigator.of(context).push(rota(const CreditoJusto()))),
        _Item(Icons.bar_chart_rounded, 'Painel do dinheiro', 'Entradas, saídas e meta', () => Navigator.of(context).push(rota(st.pro ? const Balanco() : const AssinaturaPro())), tag: st.pro ? null : 'PRO'),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: mais
              ? Column(children: [
                  _Item(Icons.shield_outlined, 'Pontos de confiança', '${st.pontos} de 100 · ${st.nivel}', () => Navigator.of(context).push(rota(const CreditoJusto()))),
        _Item(Icons.military_tech_outlined, 'Selos e destaque', st.destaque >= 150 ? 'Seu perfil está em destaque' : 'Ganhe selos para aparecer primeiro', () => Navigator.of(context).push(rota(const Selos()))),
                  _Item(Icons.volunteer_activism_outlined, 'Seu impacto social', '${reais(st.doadoOngs)} para ONGs', () => Navigator.of(context).push(rota(const Impacto()))),
                ])
              : const SizedBox(width: double.infinity),
        ),
        TextLink(mais ? 'Ver menos' : 'Ver mais', onTap: () => setState(() => mais = !mais)),
        const SizedBox(height: 16),
        const _Grupo('APRENDER, PROTEGER E ACESSIBILIDADE'),
        _Item(Icons.school_outlined, 'Cursos', '${st.cursosConcluidos.length} de 8 concluídos', () => Navigator.of(context).push(rota(const Cursos()))),
        _Item(Icons.shield_outlined, 'Central de segurança', 'Verificar código, denúncias', () => Navigator.of(context).push(rota(const CentralSeguranca()))),
        _Item(Icons.accessibility_new_rounded, 'Acessibilidade e áudio', 'Texto maior, contraste e voz', () => Navigator.of(context).push(rota(const Acessibilidade()))),
        const SizedBox(height: 16),
        if (!st.pro) HButton('Seja Premium', tipo: TipoBotao.secundario, icone: Icons.auto_awesome, onTap: () => Navigator.of(context).push(rota(const AssinaturaPro()))),
        const SizedBox(height: 8),
        TextLink('Sair da conta', cor: HH.suave, onTap: () {
          st.sair();
          Navigator.of(context).pushAndRemoveUntil(rota(const BoasVindas()), (_) => false);
        }),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class _Grupo extends StatelessWidget {
  final String t;
  const _Grupo(this.t);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.8)));
}

class _Item extends StatelessWidget {
  final IconData icone;
  final String titulo, sub;
  final VoidCallback onTap;
  final String? tag;
  const _Item(this.icone, this.titulo, this.sub, this.onTap, {this.tag});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Cartao(
          padding: const EdgeInsets.all(14),
          onTap: onTap,
          child: Row(children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(12)), child: Icon(icone, color: HH.primTexto)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text(sub, style: const TextStyle(fontSize: 13, color: HH.suave)),
              ]),
            ),
            if (tag != null) ...[Tag(tag!, tipo: TipoTag.verificada), const SizedBox(width: 6)],
            const Icon(Icons.chevron_right, color: HH.suave),
          ]),
        ),
      );
}

class _Num extends StatelessWidget {
  final String v, r;
  const _Num(this.v, this.r);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(v, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 2),
          Text(r, style: const TextStyle(fontSize: 12, color: HH.suave)),
        ]),
      );
}

// 10 · Assinatura PRO
class AssinaturaPro extends StatefulWidget {
  const AssinaturaPro({super.key});
  @override
  State<AssinaturaPro> createState() => _AssinaturaProState();
}

class _AssinaturaProState extends State<AssinaturaPro> {
  int plano = 2;
  static const planos = [
    [1, 'mês', 9.90, 9.90, ''],
    [6, 'meses', 47.90, 59.40, '20% OFF'],
    [12, 'meses', 83.90, 118.80, '30% OFF'],
  ];

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = planos[plano];
    final porMes = (p[2] as double) / (p[0] as int);
    return Tela(
      topo: const Cabecalho('Assinatura'),
      filhos: [
        Text('Seja Premium', style: Theme.of(context).textTheme.headlineMedium),
        Text('Mais clientes vendo você e seu dinheiro organizado.', style: Theme.of(context).textTheme.bodyMedium),
        for (final b in const [
          [Icons.percent_rounded, 'Taxa menor nas vendas', 'Paga 5% por venda em vez de 7%, com pagamento protegido pelo Código do Consumidor.'],
          [Icons.trending_up_rounded, 'Apareça primeiro', 'Seus anúncios no topo, com a etiqueta Destaque.'],
          [Icons.bar_chart_rounded, 'Painel do dinheiro', 'Quanto entrou, saiu e quanto economizou com trocas.'],
          [Icons.school_outlined, 'Cursos completos', 'Caixa, Instagram, MEI e atendimento.'],
        ])
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(12)), child: Icon(b[0] as IconData, color: HH.primTexto, size: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b[1] as String, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text(b[2] as String, style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          ]),
        Text('Escolha seu plano', style: Theme.of(context).textTheme.titleMedium),
        Row(children: [
          for (var i = 0; i < planos.length; i++) ...[
            Expanded(
              child: Semantics(
                selected: plano == i,
                child: Cartao(
                  cor: plano == i ? HH.primClara : HH.sup,
                  corBorda: plano == i ? HH.prim : null,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                  onTap: () => setState(() => plano = i),
                  child: Column(children: [
                    SizedBox(height: 22, child: (planos[i][4] as String).isEmpty ? null : Tag(planos[i][4] as String, tipo: TipoTag.venda)),
                    const SizedBox(height: 6),
                    Text('${planos[i][0]}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    Text(planos[i][1] as String, style: const TextStyle(fontSize: 12, color: HH.suave)),
                    const SizedBox(height: 6),
                    FittedBox(child: Text(reais(planos[i][2] as double), style: const TextStyle(fontWeight: FontWeight.w700))),
                    if (i > 0) Text(reais(planos[i][3] as double), style: const TextStyle(fontSize: 11, color: HH.suave, decoration: TextDecoration.lineThrough)),
                  ]),
                ),
              ),
            ),
            if (i < planos.length - 1) const SizedBox(width: 8),
          ],
        ]),
        Text('Sai por ${reais(porMes)} por mês', textAlign: TextAlign.center, style: const TextStyle(color: HH.venda, fontWeight: FontWeight.w700)),
        Aviso('O PRO compensa a partir de R\$ 495 em vendas por mês: 2% de R\$ 495 = R\$ 9,90.'),
      ],
      rodape: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HButton(st.pro ? 'Você já é PRO' : 'Começar 7 dias grátis', onTap: st.pro
            ? null
            : () {
                st.pro = true;
                st.salvar();
                Navigator.of(context).pushReplacement(rota(const Balanco()));
                avisar(context, 'PRO ativado por 7 dias grátis (demonstração).');
              }),
        const SizedBox(height: 8),
        const Text('Cancele quando quiser · demonstração, nada é cobrado', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: HH.suave)),
      ]),
    );
  }
}

// 22 · Balanço PRO e 23 · Lucro e perdas (calculado do caixa)
class Balanco extends StatefulWidget {
  const Balanco({super.key});
  @override
  State<Balanco> createState() => _BalancoState();
}

class _BalancoState extends State<Balanco> {
  int periodo = 1; // 0 quinzena, 1 mês, 2 semestre, 3 ano
  static const nomes = ['últimos 15 dias', 'este mês', 'últimos 6 meses', 'este ano'];

  bool _dentro(DateTime d) {
    final h = DateTime.now();
    switch (periodo) {
      case 0:
        return d.isAfter(h.subtract(const Duration(days: 15)));
      case 1:
        return d.year == h.year && d.month == h.month;
      case 2:
        return d.isAfter(DateTime(h.year, h.month - 5, 1));
      default:
        return d.year == h.year;
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final lanc = st.caixa.where((l) => !l.estornado && l.tipo != TipoLanc.estorno && l.tipo != TipoLanc.troca && _dentro(l.data)).toList();
    final entrou = lanc.where((l) => l.valor > 0).fold(0.0, (a, l) => a + l.valor);
    final saiu = -lanc.where((l) => l.valor < 0).fold(0.0, (a, l) => a + l.valor);
    final lucro = entrou - saiu;
    final margem = entrou == 0 ? 0 : (lucro / entrou * 100).round();
    final gastos = <String, double>{};
    for (final l in lanc.where((l) => l.valor < 0)) {
      gastos[l.descricao] = (gastos[l.descricao] ?? 0) + -l.valor;
    }
    final ordem = gastos.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Tela(
      topo: const Cabecalho('Balanço do dinheiro'),
      filhos: [
        Segmentado(opcoes: const ['Quinzena', 'Mês', 'Semestre', 'Ano'], atual: periodo, onChange: (i) => setState(() => periodo = i)),
        Text('Balanço: ${nomes[periodo]}', style: Theme.of(context).textTheme.titleMedium),
        if (lanc.isEmpty)
          Cartao(
            cor: HH.fundo,
            child: Column(children: [
              const Icon(Icons.bar_chart_rounded, color: HH.suave, size: 40),
              const SizedBox(height: 8),
              const Text('Ainda não há lançamentos neste período.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Registre vendas e gastos no seu caixa e o balanço aparece aqui sozinho.', textAlign: TextAlign.center, style: TextStyle(color: HH.suave)),
              const SizedBox(height: 12),
              HButton('Abrir meu caixa', compacto: true, onTap: () => Navigator.of(context).push(rota(const Caixa()))),
            ]),
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: lucro >= 0 ? HH.vendaClara : HH.primClara, borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lucro >= 0 ? 'Lucro do período' : 'Prejuízo do período', style: const TextStyle(color: HH.suave)),
              const SizedBox(height: 4),
              Text(reais(lucro), style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: lucro >= 0 ? HH.venda : HH.erro)),
              const SizedBox(height: 4),
              Text(lucro >= 0 ? 'Margem de $margem%' : 'Saiu mais do que entrou. Se foi compra de equipamento, é investimento: volta como lucro nos próximos meses.', style: const TextStyle(height: 1.4)),
            ]),
          ),
          Row(children: [
            Expanded(child: _Caixinha('entrou (vendas)', reais(entrou), HH.venda)),
            const SizedBox(width: 12),
            Expanded(child: _Caixinha('saiu (custos)', reais(saiu), HH.erro)),
          ]),
          if (ordem.isNotEmpty) ...[
            const Secao('Para onde foi o dinheiro'),
            for (final g in ordem.take(5))
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(g.key)), Text('${(g.value / saiu * 100).round()}% · ${reaisCurto(g.value)}', style: const TextStyle(fontWeight: FontWeight.w700))]),
                const SizedBox(height: 6),
                ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: g.value / saiu, minHeight: 8, color: HH.prim, backgroundColor: HH.borda)),
              ]),
            Aviso('${ordem.first.key} é o seu maior gasto. Trocar ou comprar junto com outra empreendedora pode reduzir esse custo.', icone: Icons.lightbulb_outline),
          ],
        ],
      ],
    );
  }
}

class _Caixinha extends StatelessWidget {
  final String r, v;
  final Color cor;
  const _Caixinha(this.r, this.v, this.cor);
  @override
  Widget build(BuildContext context) => Cartao(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(child: Text(v, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: cor))),
          Text(r, style: const TextStyle(fontSize: 12, color: HH.suave)),
        ]),
      );
}

// 26 · Meu perfil (portfólio)
class MeuPerfil extends StatefulWidget {
  const MeuPerfil({super.key});
  @override
  State<MeuPerfil> createState() => _MeuPerfilState();
}

class _MeuPerfilState extends State<MeuPerfil> {
  int aba = 0;

  Future<void> _trocar(BuildContext context, {required bool capa}) async {
    final f = await EscolherFoto.abrir(context, titulo: capa ? 'Foto de capa' : 'Foto de perfil');
    if (f == null || !context.mounted) return;
    final st = AppScope.read(context);
    if (capa) {
      st.fotoCapa = f;
    } else {
      st.fotoPerfil = f;
    }
    st.salvar();
    avisar(context, capa ? 'Capa atualizada!' : 'Foto de perfil atualizada!');
  }

  Future<String?> _nome(BuildContext context, String foto, {String inicial = '', String titulo = 'Nome do trabalho'}) async {
    final ctrl = TextEditingController(text: inicial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(titulo),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Foto(foto, height: 140, width: double.infinity, raio: 14),
          const SizedBox(height: 12),
          TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'Ex.: Bolo de aniversário')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), style: FilledButton.styleFrom(backgroundColor: HH.prim), child: const Text('Salvar')),
        ],
      ),
    );
    if (ok != true) return null;
    return ctrl.text.trim().isEmpty ? 'Novo trabalho' : ctrl.text.trim();
  }

  Future<void> _postar(BuildContext context) async {
    final f = await EscolherFoto.abrir(context, titulo: 'Postar trabalho');
    if (f == null || !context.mounted) return;
    final t = await _nome(context, f);
    if (t != null && context.mounted) {
      AppScope.read(context).adicionarTrabalho(f, t);
      setState(() => aba = 0);
      avisar(context, 'Trabalho postado no seu portfólio!');
    }
  }

  Future<bool> _confirmarExclusao(BuildContext context, String oque) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Excluir $oque?'),
        content: const Text('Isso não pode ser desfeito.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), style: FilledButton.styleFrom(backgroundColor: HH.erro), child: const Text('Excluir')),
        ],
      ),
    );
    return ok == true;
  }

  /// Opções de um trabalho do portfólio: editar nome, trocar foto ou excluir.
  Future<void> _opcoesTrabalho(BuildContext context, int k) async {
    final st = AppScope.read(context);
    final item = st.portfolio[k];
    final acao = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(item['t'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ListTile(leading: const Icon(Icons.edit_outlined), title: const Text('Editar nome'), onTap: () => Navigator.of(ctx).pop('nome')),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Trocar foto'), onTap: () => Navigator.of(ctx).pop('foto')),
            ListTile(leading: const Icon(Icons.delete_outline, color: HH.erro), title: const Text('Excluir trabalho', style: TextStyle(color: HH.erro)), onTap: () => Navigator.of(ctx).pop('excluir')),
          ]),
        ),
      ),
    );
    if (!context.mounted || acao == null) return;
    if (acao == 'nome') {
      final t = await _nome(context, item['f'] as String, inicial: item['t'] as String, titulo: 'Editar trabalho');
      if (t != null) {
        item['t'] = t;
        st.salvar();
      }
    } else if (acao == 'foto') {
      final f = await EscolherFoto.abrir(context, titulo: 'Trocar foto');
      if (f != null) {
        item['f'] = f;
        st.salvar();
      }
    } else if (await _confirmarExclusao(context, 'este trabalho')) {
      st.portfolio.removeAt(k);
      st.salvar();
      if (context.mounted) avisar(context, 'Trabalho excluído.');
    }
  }

  /// Opções de um anúncio: editar ou excluir.
  Future<void> _opcoesAnuncio(BuildContext context, int k) async {
    final st = AppScope.read(context);
    final a = st.anuncios[k];
    final acao = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(a['t'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ListTile(leading: const Icon(Icons.edit_outlined), title: const Text('Editar anúncio'), onTap: () => Navigator.of(ctx).pop('editar')),
            ListTile(leading: const Icon(Icons.delete_outline, color: HH.erro), title: const Text('Excluir anúncio', style: TextStyle(color: HH.erro)), onTap: () => Navigator.of(ctx).pop('excluir')),
          ]),
        ),
      ),
    );
    if (!context.mounted || acao == null) return;
    if (acao == 'editar') {
      await Navigator.of(context).push(rota(EditarAnuncio(k)));
    } else if (await _confirmarExclusao(context, 'este anúncio')) {
      st.anuncios.removeAt(k);
      st.salvar();
      if (context.mounted) avisar(context, 'Anúncio excluído.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: EdgeInsets.zero, children: [
          Stack(clipBehavior: Clip.none, children: [
            GestureDetector(
              onTap: () => _trocar(context, capa: true),
              child: st.fotoCapa != null
                  ? Foto(st.fotoCapa!, height: 150, width: double.infinity, descricao: 'Capa do perfil')
                  : Container(height: 150, width: double.infinity, color: HH.primClara, alignment: Alignment.center, child: const Text('Toque para adicionar uma capa', style: TextStyle(color: HH.primTexto, fontWeight: FontWeight.w700))),
            ),
            Positioned(left: 16, top: 12, child: BotaoIcone(Icons.arrow_back_ios_new_rounded, rotulo: 'Voltar', onTap: () => Navigator.of(context).pop())),
            Positioned(right: 16, top: 12, child: BotaoIcone(Icons.photo_camera_outlined, rotulo: 'Trocar capa', onTap: () => _trocar(context, capa: true))),
            Positioned(
              left: 24, bottom: -40,
              child: Semantics(
                button: true,
                label: 'Trocar foto de perfil',
                child: GestureDetector(
                  onTap: () => _trocar(context, capa: false),
                  child: Stack(children: [
                    Container(padding: const EdgeInsets.all(3), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const MeuAvatar(tamanho: 84)),
                    Positioned(right: 2, bottom: 2, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: HH.prim, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.camera_alt, size: 15, color: Colors.white))),
                  ]),
                ),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Flexible(child: Text(st.nomeNegocio, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800))), const SizedBox(width: 8), const Verificada()]),
              Text([if (st.arroba.isNotEmpty) '@${st.arroba.replaceAll('@', '')}', if (st.bairro.isNotEmpty) st.bairro, st.area].join(' · '), style: const TextStyle(color: HH.suave)),
              const SizedBox(height: 8),
              Text(st.bio.trim().isEmpty ? 'Conte em uma frase o que você faz. Toque em Editar perfil.' : st.bio, style: TextStyle(fontSize: 15, color: st.bio.trim().isEmpty ? HH.suave : HH.texto)),
              const SizedBox(height: 16),
              Cartao(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  _Num('${st.seguidoras}', 'Seguidoras'),
                  _Num('${st.combinados}', st.combinados == 1 ? 'Combinado' : 'Combinados'),
                  _Num('${st.pontos}', 'Confiança'),
                ]),
              ),
              const SizedBox(height: 16),
              HButton('Editar perfil', tipo: TipoBotao.contorno, icone: Icons.edit_outlined, onTap: () => Navigator.of(context).push(rota(const EditarPerfil()))),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: HButton('Postar trabalho', tipo: TipoBotao.secundario, icone: Icons.add_a_photo_outlined, onTap: () => _postar(context))),
                const SizedBox(width: 12),
                Expanded(child: HButton(st.pro ? 'PRO ativo' : 'Ser PRO', icone: Icons.auto_awesome, onTap: st.pro ? null : () => Navigator.of(context).push(rota(const AssinaturaPro())))),
              ]),
              const SizedBox(height: 20),
              Segmentado(opcoes: const ['Portfólio', 'Meus anúncios'], atual: aba, onChange: (i) => setState(() => aba = i)),
              const SizedBox(height: 16),
              if (aba == 0 && st.portfolio.isEmpty)
                _Vazio(Icons.photo_library_outlined, 'Seu portfólio está vazio', 'Poste fotos dos seus trabalhos para as parceiras conhecerem o que você faz.', 'Postar trabalho', () => _postar(context))
              else if (aba == 0)
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.95,
                  children: [
                    for (var k = 0; k < st.portfolio.length; k++)
                      Entrar(
                        atraso: k * 60,
                        child: GestureDetector(
                          onTap: () => _opcoesTrabalho(context, k),
                          onLongPress: () => _opcoesTrabalho(context, k),
                          child: _Trabalho(st.portfolio[k]['f'] as String, st.portfolio[k]['t'] as String),
                        ),
                      ),
                  ],
                )
              else if (st.anuncios.isEmpty)
                _Vazio(Icons.campaign_outlined, 'Nenhum anúncio ainda', 'Anuncie um serviço para trocar ou vender.', 'Criar anúncio', () => Navigator.of(context).push(rota(const CriarAnuncio())))
              else
                Column(children: [
                  for (var k = 0; k < st.anuncios.length; k++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Cartao(
                        padding: EdgeInsets.zero,
                        onTap: () => _opcoesAnuncio(context, k),
                        child: Row(children: [
                          Foto(st.anuncios[k]['f'] as String, width: 96, height: 96),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Tag(st.anuncios[k]['troca'] == true ? 'Troca' : 'Venda', tipo: st.anuncios[k]['troca'] == true ? TipoTag.troca : TipoTag.venda),
                              const SizedBox(height: 6),
                              Text(st.anuncios[k]['t'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(st.anuncios[k]['troca'] == true ? 'Troca por: ${st.anuncios[k]['q']}' : '${reaisCurto((st.anuncios[k]['v'] as num).toDouble())} por serviço',
                                  style: TextStyle(color: st.anuncios[k]['troca'] == true ? HH.primTexto : HH.venda, fontSize: 13)),
                            ]),
                          ),
                          const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.more_vert, color: HH.suave)),
                        ]),
                      ),
                    ),
                ]),
              if (aba == 0 && st.portfolio.isNotEmpty) const Padding(padding: EdgeInsets.only(top: 10), child: Text('Toque em um trabalho para editar ou excluir.', style: TextStyle(fontSize: 12, color: HH.suave))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Vazio extends StatelessWidget {
  final IconData icone;
  final String titulo, texto, botao;
  final VoidCallback onTap;
  const _Vazio(this.icone, this.titulo, this.texto, this.botao, this.onTap);
  @override
  Widget build(BuildContext context) => Cartao(
        cor: HH.fundo,
        child: Column(children: [
          Icon(icone, color: HH.suave, size: 40),
          const SizedBox(height: 8),
          Text(titulo, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 4),
          Text(texto, textAlign: TextAlign.center, style: const TextStyle(color: HH.suave)),
          const SizedBox(height: 12),
          HButton(botao, compacto: true, onTap: onTap),
        ]),
      );
}

class _Trabalho extends StatelessWidget {
  final String foto, titulo;
  const _Trabalho(this.foto, this.titulo);
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(fit: StackFit.expand, children: [
          Foto(foto, descricao: titulo),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.center, colors: [Color(0x99000000), Color(0x00000000)]))),
          Positioned(left: 10, top: 10, right: 34, child: Text(titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
          const Positioned(right: 6, top: 6, child: Icon(Icons.more_vert, color: Colors.white)),
        ]),
      );
}

// Editar perfil: foto, capa, dados da conta e da empresa, excluir conta
class EditarPerfil extends StatefulWidget {
  const EditarPerfil({super.key});
  @override
  State<EditarPerfil> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends State<EditarPerfil> {
  late final st = AppScope.read(context);
  late final nome = TextEditingController(text: st.nome);
  late final negocio = TextEditingController(text: st.negocio);
  late final arroba = TextEditingController(text: st.arroba);
  late final bairro = TextEditingController(text: st.bairro);
  late final bio = TextEditingController(text: st.bio);
  late final email = TextEditingController(text: st.email);
  late final celular = TextEditingController(text: st.celular);
  late String area = st.area;
  late String modo = st.modoNegociar;
  late String? foto = st.fotoPerfil;
  late String? capa = st.fotoCapa;
  static final areas = Dados.areas.map((a) => a[0] as String).toList();

  String? get erroEmail {
    final v = email.text.trim();
    if (v.isEmpty) return null;
    return RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]{2,}$').hasMatch(v) ? null : 'E-mail incompleto, como seunome@email.com';
  }

  Widget _campo(String rotulo, TextEditingController c, {String? dica, int linhas = 1, TextInputType? teclado, String? erro, int? max}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Rotulo(rotulo),
        TextField(
          controller: c, maxLines: linhas, minLines: 1, keyboardType: teclado, maxLength: max,
          textCapitalization: teclado == null ? TextCapitalization.sentences : TextCapitalization.none,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: dica, errorText: erro),
        ),
      ]);

  Future<void> _excluirConta() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Excluir sua conta?'),
        content: const Text('Seu perfil, fotos, anúncios, caixa e histórico serão apagados deste celular. Isso não pode ser desfeito.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), style: FilledButton.styleFrom(backgroundColor: HH.erro), child: const Text('Excluir conta')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await st.excluirConta();
    if (mounted) Navigator.of(context).pushAndRemoveUntil(rota(const BoasVindas()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final podeSalvar = nome.text.trim().isNotEmpty && negocio.text.trim().isNotEmpty && erroEmail == null;
    return Tela(
      topo: const Cabecalho('Editar perfil'),
      filhos: [
        Rotulo('Foto de capa'),
        CampoFoto(foto: capa, altura: 120, texto: 'Adicionar capa', onEscolher: (f) => setState(() => capa = f)),
        Row(children: [
          GestureDetector(
            onTap: () async {
              final f = await EscolherFoto.abrir(context, titulo: 'Foto de perfil');
              if (f != null) setState(() => foto = f);
            },
            child: Stack(children: [
              Avatar(foto: foto, iniciais: nome.text.trim().isEmpty ? 'EU' : nome.text.trim()[0].toUpperCase(), tamanho: 76, cor: HH.rosaClaro),
              Positioned(right: 0, bottom: 0, child: Container(width: 26, height: 26, decoration: BoxDecoration(color: HH.prim, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.camera_alt, size: 14, color: Colors.white))),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Foto de perfil', style: TextStyle(fontWeight: FontWeight.w700)),
            const Text('Uma foto sua, de rosto, passa mais confiança.', style: TextStyle(fontSize: 13, color: HH.suave)),
            if (foto != null) TextLink('Remover foto', cor: HH.erro, onTap: () => setState(() => foto = null)),
          ])),
        ]),
        _campo('Seu nome', nome, dica: 'Nome e sobrenome'),
        _campo('Nome do negócio', negocio, dica: 'Ex.: Doces da Ana'),
        _campo('Descrição', bio, dica: 'O que você faz, desde quando, para quem', linhas: 3, max: 160),
        Row(children: [
          Expanded(child: _campo('Instagram', arroba, dica: '@seunegocio', teclado: TextInputType.text)),
          const SizedBox(width: 12),
          Expanded(child: _campo('Bairro', bairro, dica: 'Ex.: Ceilândia')),
        ]),
        const Rotulo('O que você faz?'),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final a in areas) Pilula(a, ativa: area == a, onTap: () => setState(() => area = a))]),
        const Rotulo('Como você quer negociar?'),
        Wrap(spacing: 8, children: [for (final m in ['Trocar', 'Vender', 'Os dois']) Pilula(m, ativa: modo == m, onTap: () => setState(() => modo = m))]),
        const Divider(color: HH.borda),
        const Text('CONTA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.8)),
        _campo('E-mail', email, dica: 'seunome@email.com', teclado: TextInputType.emailAddress, erro: erroEmail),
        _campo('Celular', celular, dica: '(61) 99999-0000', teclado: TextInputType.phone),
        Cartao(
          cor: HH.fundo,
          child: Row(children: [
            const Icon(Icons.verified_rounded, color: HH.azul),
            const SizedBox(width: 10),
            Expanded(child: Text('Vínculo verificado: ${st.instituicao}', style: const TextStyle(fontWeight: FontWeight.w600))),
          ]),
        ),
        TextLink('Excluir minha conta', cor: HH.erro, onTap: _excluirConta),
      ],
      rodape: HButton('Salvar alterações', onTap: podeSalvar
          ? () {
              st.nome = nome.text.trim();
              st.negocio = negocio.text.trim();
              st.arroba = arroba.text.trim().replaceAll('@', '');
              st.bairro = bairro.text.trim();
              st.bio = bio.text.trim();
              st.email = email.text.trim();
              st.celular = celular.text.trim();
              st.area = area;
              st.modoNegociar = modo;
              st.fotoPerfil = foto;
              st.fotoCapa = capa;
              st.salvar();
              Navigator.of(context).pop();
              avisar(context, 'Perfil atualizado!');
            }
          : null),
    );
  }
}

// Editar anúncio
class EditarAnuncio extends StatefulWidget {
  final int indice;
  const EditarAnuncio(this.indice, {super.key});
  @override
  State<EditarAnuncio> createState() => _EditarAnuncioState();
}

class _EditarAnuncioState extends State<EditarAnuncio> {
  late final a = AppScope.read(context).anuncios[widget.indice];
  late final titulo = TextEditingController(text: a['t'] as String);
  late final quero = TextEditingController(text: (a['q'] ?? '') as String);
  late final valor = TextEditingController(text: (a['v'] as num).toStringAsFixed(0));
  late bool troca = a['troca'] == true;
  late String? foto = a['f'] as String?;

  @override
  Widget build(BuildContext context) {
    final v = double.tryParse(valor.text.replaceAll(',', '.')) ?? 0;
    return Tela(
      topo: const Cabecalho('Editar anúncio'),
      filhos: [
        CampoFoto(foto: foto, onEscolher: (f) => setState(() => foto = f)),
        Segmentado(opcoes: const ['Trocar', 'Vender'], atual: troca ? 0 : 1, onChange: (i) => setState(() => troca = i == 0)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Serviço'), TextField(controller: titulo, onChanged: (_) => setState(() {}))]),
        if (troca) Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('O que você quer em troca'), TextField(controller: quero)]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo(troca ? 'Quanto custaria sem troca' : 'Preço'),
          TextField(controller: valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixText: 'R\$ ')),
        ]),
      ],
      rodape: HButton('Salvar anúncio', onTap: titulo.text.trim().isNotEmpty && v > 0
          ? () {
              final st = AppScope.read(context);
              a['t'] = titulo.text.trim();
              a['q'] = quero.text.trim().toLowerCase();
              a['v'] = v;
              a['troca'] = troca;
              if (foto != null) a['f'] = foto;
              st.salvar();
              Navigator.of(context).pop();
              avisar(context, 'Anúncio atualizado!');
            }
          : null),
    );
  }
}

// 30 · Selos e destaque
class Selos extends StatelessWidget {
  const Selos({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.selosConquistados;
    final lista = [
      ['seguranca', Icons.shield_outlined, 'Segurança Digital', s['seguranca']! ? 'Conquistado' : 'Faça o mini-curso (4 de 5 acertos)'],
      ['rede10', Icons.swap_horiz_rounded, 'Rede de 10', s['rede10']! ? 'Conquistado' : '${st.combinados} de 10 trocas'],
      ['embaixadora', Icons.campaign_outlined, 'Embaixadora', s['embaixadora']! ? 'Conquistado' : '${st.indicadas} de 10 indicadas'],
      ['bem', Icons.star_outline_rounded, 'Bem avaliada', s['bem']! ? 'Conquistado' : '${st.avaliacoesRecebidas.length} de 5 avaliações (nota 4,5+)'],
      ['contas', Icons.check_circle_outline, 'Contas em dia', s['contas']! ? 'Conquistado' : '${st.mesesComLancamento} de 6 meses com lançamentos'],
      ['apoiadora', Icons.volunteer_activism_outlined, 'Apoiadora social', s['apoiadora']! ? 'Conquistado' : '${reais(st.doadoOngs + st.creditosDoados)} de R\$ 20 para ONGs'],
    ];
    final pts = st.destaque;
    final emDestaque = pts >= Regras.pontosDestaque;
    return Tela(
      topo: const Cabecalho('Selos e destaque'),
      filhos: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(emDestaque ? Icons.trending_up_rounded : Icons.flag_outlined, color: HH.primTexto),
              const SizedBox(width: 8),
              Expanded(child: Text(emDestaque ? 'Seu perfil está em destaque' : (pts >= 100 ? 'Quase em destaque' : 'Comece a ganhar destaque'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: HH.primTexto))),
            ]),
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: min(1.0, pts / Regras.pontosDestaque), minHeight: 8, color: HH.prim, backgroundColor: Colors.white)),
            const SizedBox(height: 10),
            Text(
              emDestaque
                  ? 'Você aparece primeiro no Explorar e nas cartas. Continue com selos, boas avaliações e contas em dia para manter.'
                  : 'Ganhe selos, boas avaliações e mantenha o caixa em dia para aparecer primeiro no Explorar e nas cartas.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ]),
        ),
        Text('SEUS SELOS · ${st.qtdSelos} DE 6', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.8)),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.05,
          children: [
            for (final x in lista)
              Cartao(
                cor: s[x[0]]! ? HH.sup : HH.fundo,
                onTap: x[0] == 'seguranca' && !s['seguranca']! ? () => Navigator.of(context).push(rota(const MiniCursoSeguranca())) : null,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: s[x[0]]! ? HH.prim : HH.borda, shape: BoxShape.circle),
                    child: Icon(x[1] as IconData, color: s[x[0]]! ? Colors.white : HH.suave, size: 20),
                  ),
                  const Spacer(),
                  Text(x[2] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(x[3] as String, style: TextStyle(fontSize: 12, color: s[x[0]]! ? HH.venda : HH.suave)),
                ]),
              ),
          ],
        ),
        const Aviso('Cada selo segue um critério: curso, trocas, indicações, avaliações, contas em dia e doações. Ninguém compra selo.', icone: Icons.info_outline),
      ],
    );
  }
}

// 32 · Seu impacto social
class Impacto extends StatefulWidget {
  const Impacto({super.key});
  @override
  State<Impacto> createState() => _ImpactoState();
}

class _ImpactoState extends State<Impacto> {
  static const causas = [['Casa de acolhida para mulheres', 46], ['Alfabetização de adultas', 32], ['Horta comunitária', 22]];
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Tela(
      topo: const Cabecalho('Seu impacto'),
      filhos: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: HH.vendaClara, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Você já destinou', style: TextStyle(color: HH.suave)),
            Text(reais(st.doadoOngs), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: HH.venda)),
            Text('a ONGs e ${st.creditosDoados.toStringAsFixed(1).replaceAll('.', ',')} créditos em serviços doados.'),
          ]),
        ),
        const Secao('Como funciona'),
        const Cartao(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            Linha('De toda taxa de venda, vai para ONGs', '20%'),
            Linha('De cada troca, vira serviço doado', '2%'),
            Linha('De cada troca, vai para o fundo que protege a rede', '3%', ultima: true),
          ]),
        ),
        Row(children: [const Expanded(child: Secao('Votação do semestre')), const Tag('até 31/12', tipo: TipoTag.neutra)]),
        for (final c in causas)
          Semantics(
            selected: st.votoOng == c[0],
            child: Cartao(
              cor: st.votoOng == c[0] ? HH.primClara : HH.sup,
              corBorda: st.votoOng == c[0] ? HH.prim : null,
              onTap: st.votou
                  ? null
                  : () {
                      st.votoOng = c[0] as String;
                      st.salvar();
                    },
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(st.votoOng == c[0] ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: st.votoOng == c[0] ? HH.prim : HH.suave, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(c[0] as String, style: const TextStyle(fontWeight: FontWeight.w600))),
                  Text('${c[1]}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: (c[1] as int) / 100, minHeight: 6, color: HH.prim, backgroundColor: HH.borda)),
              ]),
            ),
          ),
        const Text('Causas de exemplo. Prestação de contas aberta no app.', style: TextStyle(fontSize: 12, color: HH.suave)),
      ],
      rodape: HButton(st.votou ? 'Voto confirmado' : 'Confirmar meu voto', onTap: st.votou || st.votoOng.isEmpty
          ? null
          : () {
              st.votou = true;
              st.salvar();
              avisar(context, 'Voto confirmado: ${st.votoOng}.');
            }),
    );
  }
}

// 27 · Venda protegida
class VendaProtegida extends StatefulWidget {
  const VendaProtegida({super.key});
  @override
  State<VendaProtegida> createState() => _VendaProtegidaState();
}

class _VendaProtegidaState extends State<VendaProtegida> {
  final item = TextEditingController();
  final cliente = TextEditingController();
  final valor = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final v = double.tryParse(valor.text.replaceAll(',', '.')) ?? 0;
    final calc = Regras.calcularVenda(v, pro: st.pro);
    final comPro = Regras.calcularVenda(v, pro: true);
    return Tela(
      topo: const Cabecalho('Nova venda'),
      filhos: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('O que você vendeu'), TextField(controller: item, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Ex.: Kit de 50 doces'))]),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Cliente'), TextField(controller: cliente, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Nome'))])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Rotulo('Valor'),
            TextField(controller: valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixText: 'R\$ ', hintText: '0')),
          ])),
        ]),
        const Secao('Quanto você recebe'),
        Cartao(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            Linha('Valor da venda', reais(v)),
            Linha('Taxa Dona (${(calc.percentual * 100).round()}% no plano ${st.pro ? 'PRO' : 'grátis'})', '− ${reais(calc.taxa)}'),
            Linha('Você recebe', reais(calc.recebe), corValor: HH.venda, forte: true, ultima: true),
          ]),
        ),
        Text('Da taxa, ${reais(calc.ongs)} vão para ONGs parceiras.', style: const TextStyle(fontSize: 13, color: HH.suave)),
        Cartao(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.shield_outlined, color: HH.venda, size: 18), SizedBox(width: 8), Text('Pagamento protegido', style: TextStyle(fontWeight: FontWeight.w700))]),
            const SizedBox(height: 14),
            Row(children: [
              _Etapa('Hoje', 'cliente paga', true),
              _Etapa('7 dias', 'dinheiro guardado', false),
              _Etapa('Dia 8', 'cai na sua conta · ${dataCurta(calc.liberacao)}', false),
            ]),
            const SizedBox(height: 12),
            const Text('Se a cliente desistir em 7 dias, recebe tudo de volta e você não paga taxa (Código de Defesa do Consumidor, art. 49).', style: TextStyle(fontSize: 13, color: HH.suave, height: 1.4)),
          ]),
        ),
        if (!st.pro)
          Cartao(
            cor: HH.primClara,
            onTap: () => Navigator.of(context).push(rota(const AssinaturaPro())),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Com o PRO a taxa é 5%', style: TextStyle(fontWeight: FontWeight.w700, color: HH.primTexto)),
              const SizedBox(height: 4),
              Text('Nesta venda você receberia ${reais(comPro.recebe)}. Vale a pena a partir de R\$ 495 em vendas por mês.', style: const TextStyle(fontSize: 13)),
            ]),
          ),
      ],
      rodape: HButton('Enviar link de pagamento', onTap: v > 0 && item.text.trim().isNotEmpty
          ? () {
              final venda = st.registrarVenda(item.text.trim(), cliente.text.trim().isEmpty ? 'Cliente' : cliente.text.trim(), v);
              Navigator.of(context).pushReplacement(rota(const MinhasVendas()));
              mostrarLinkPagamento(context, venda);
            }
          : null),
    );
  }
}

class _Etapa extends StatelessWidget {
  final String t, s;
  final bool ativa;
  const _Etapa(this.t, this.s, this.ativa);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(height: 6, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: ativa ? HH.venda : HH.borda, borderRadius: BorderRadius.circular(9))),
          const SizedBox(height: 8),
          Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text(s, style: const TextStyle(fontSize: 11, color: HH.suave)),
        ]),
      );
}

/// Link de pagamento protegido: copiar ou mandar pelo WhatsApp e outros apps.
String linkDaVenda(VendaReg v) => 'https://dona.app/pagar/${v.id.substring(v.id.length - 6)}';

Future<void> mostrarLinkPagamento(BuildContext context, VendaReg v) async {
  final link = linkDaVenda(v);
  final st = AppScope.read(context);
  final calc = Regras.calcularVenda(v.valor, pro: st.pro, data: v.data);
  final texto = 'Oi, ${v.cliente}! Segue o link para pagar "${v.item}" (${reais(v.valor)}). O pagamento fica protegido por 7 dias pela Dona. $link';
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: HH.borda, borderRadius: BorderRadius.circular(9)))),
          const SizedBox(height: 16),
          const Center(child: IconeEstado(Icons.link_rounded, cor: HH.venda, fundo: HH.vendaClara, tamanho: 72)),
          const SizedBox(height: 12),
          const Text('Link de pagamento pronto', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${v.item} · ${reais(v.valor)} · você recebe ${reais(calc.recebe)} no dia 8', textAlign: TextAlign.center, style: const TextStyle(color: HH.suave)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: HH.fundo, borderRadius: BorderRadius.circular(14), border: Border.all(color: HH.borda)),
            child: Row(children: [
              const Icon(Icons.link_rounded, color: HH.suave, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(link, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
            ]),
          ),
          const SizedBox(height: 16),
          HButton('Enviar para ${v.cliente}', icone: Icons.send_rounded, onTap: () => Share.share(texto, subject: 'Link de pagamento')),
          const SizedBox(height: 10),
          HButton('Copiar link', tipo: TipoBotao.contorno, icone: Icons.copy_rounded, onTap: () async {
            await Clipboard.setData(ClipboardData(text: link));
            if (ctx.mounted) {
              Navigator.of(ctx).pop();
              avisar(context, 'Link copiado! Cole na conversa com a cliente.');
            }
          }),
          const SizedBox(height: 8),
          const Text('Demonstração: o link é de exemplo, nenhum valor é cobrado.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: HH.suave)),
        ]),
      ),
    ),
  );
}

// 28 · Minhas vendas
class MinhasVendas extends StatelessWidget {
  const MinhasVendas({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    double recebe(VendaReg v) => Regras.calcularVenda(v.valor, pro: st.pro, data: v.data).recebe;
    final guardado = st.vendas.where((v) => v.status == StatusVenda.guardado).fold(0.0, (a, v) => a + recebe(v));
    final liberado = st.vendas.where((v) => v.status == StatusVenda.liberado).fold(0.0, (a, v) => a + recebe(v));
    return Tela(
      topo: const Cabecalho('Minhas vendas'),
      rodape: HButton('Nova venda · gerar link', icone: Icons.add_link_rounded, onTap: () => Navigator.of(context).push(rota(const VendaProtegida()))),
      filhos: [
        Row(children: [
          Expanded(child: _Caixinha('Guardado · no prazo de 7 dias', reais(guardado), HH.texto)),
          const SizedBox(width: 12),
          Expanded(child: _Caixinha('Liberado · já na sua conta', reais(liberado), HH.venda)),
        ]),
        if (st.vendas.isEmpty)
          _Vazio(Icons.point_of_sale_outlined, 'Nenhuma venda ainda', 'Quando você vender pelo app, o dinheiro fica guardado 7 dias e aparece aqui.', 'Registrar uma venda', () => Navigator.of(context).push(rota(const VendaProtegida()))),
        for (final v in st.vendas)
          Cartao(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(v.item, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                Text(v.status == StatusVenda.devolvido ? reais(0) : reais(recebe(v)), style: const TextStyle(fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 2),
              Text('${v.cliente} · ${dataCurta(v.data)}', style: const TextStyle(fontSize: 13, color: HH.suave)),
              const SizedBox(height: 10),
              Row(children: [
                if (v.status == StatusVenda.guardado) Tag('Guardado até ${dataCurta(v.data.add(const Duration(days: 7)))}', tipo: TipoTag.destaque),
                if (v.status == StatusVenda.liberado) Tag('Liberado em ${dataCurta(v.data.add(const Duration(days: 8)))}', tipo: TipoTag.venda),
                if (v.status == StatusVenda.devolvido) const Tag('Devolvido sem taxa', tipo: TipoTag.neutra),
              ]),
              if (v.status == StatusVenda.guardado)
                Row(children: [
                  TextLink('Reenviar link', onTap: () => mostrarLinkPagamento(context, v)),
                  const Spacer(),
                  TextLink('Devolver', cor: HH.erro, onTap: () {
                    st.devolver(v);
                    avisar(context, 'Devolução registrada: a cliente recebe tudo e você não paga taxa.');
                  }),
                  TextLink('Liberar', onTap: () {
                    st.liberar(v);
                    avisar(context, 'Venda liberada e lançada no caixa.');
                  }),
                ]),
            ]),
          ),
        const Aviso('A taxa só sai quando o dinheiro é liberado. Venda liberada entra sozinha no seu caixa. ("Liberar" simula os 7 dias na demonstração.)'),
      ],
    );
  }
}

// 33 · Caixa: lançamentos e estorno
class Caixa extends StatelessWidget {
  const Caixa({super.key});

  Future<void> _novo(BuildContext context) async {
    final st = AppScope.read(context);
    final desc = TextEditingController();
    final val = TextEditingController();
    bool entrada = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Novo lançamento', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Segmentado(opcoes: const ['Saída', 'Entrada'], atual: entrada ? 1 : 0, onChange: (i) => set(() => entrada = i == 1)),
            const SizedBox(height: 12),
            TextField(controller: desc, decoration: const InputDecoration(hintText: 'Descrição, ex.: Ingredientes')),
            const SizedBox(height: 12),
            TextField(controller: val, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(prefixText: 'R\$ ', hintText: '0,00')),
            const SizedBox(height: 16),
            HButton('Lançar', onTap: () {
              final v = double.tryParse(val.text.replaceAll(',', '.')) ?? 0;
              if (v <= 0 || desc.text.trim().isEmpty) return;
              st.lancar(desc.text.trim(), entrada ? v : -v, entrada ? TipoLanc.venda : TipoLanc.despesa, detalhe: 'manual');
              Navigator.of(ctx).pop();
            }),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final fat = st.faturamentoAno;
    final pct = fat / Regras.tetoMei;
    return Tela(
      topo: Cabecalho('Meu caixa', acoes: [BotaoIcone(Icons.add, rotulo: 'Novo lançamento', onTap: () => _novo(context)), const SizedBox(width: 8)]),
      filhos: [
        Cartao(
          cor: pct >= Regras.avisoMei ? HH.primClara : HH.fundo,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Faturamento MEI em ${DateTime.now().year}', style: const TextStyle(fontWeight: FontWeight.w700))),
              Text('${(pct * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w800, color: HH.primTexto)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: pct.clamp(0.0, 1.0).toDouble(), minHeight: 8, color: pct >= Regras.avisoMei ? HH.erro : HH.prim, backgroundColor: HH.borda)),
            const SizedBox(height: 8),
            Text('${reaisCurto(fat)} de ${reaisCurto(Regras.tetoMei)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const Text('Soma vendas + trocas, como pede a contadora. Avisamos quando chegar em 80%.', style: TextStyle(fontSize: 12, color: HH.suave)),
          ]),
        ),
        const Text('LANÇAMENTOS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.8)),
        if (st.caixa.isEmpty)
          _Vazio(Icons.receipt_long_outlined, 'Seu caixa está vazio', 'Anote cada entrada e saída do negócio. Vendas pelo app e trocas entram sozinhas.', 'Novo lançamento', () => _novo(context)),
        for (final l in st.caixa)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: HH.borda))),
            child: Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: l.valor >= 0 ? HH.vendaClara : HH.fundo, shape: BoxShape.circle),
                child: Icon(
                  l.tipo == TipoLanc.troca ? Icons.swap_horiz_rounded : (l.tipo == TipoLanc.estorno ? Icons.undo_rounded : (l.valor >= 0 ? Icons.south_west_rounded : Icons.north_east_rounded)),
                  size: 18, color: l.valor >= 0 ? HH.venda : HH.suave,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.descricao, style: TextStyle(fontWeight: FontWeight.w600, decoration: l.estornado ? TextDecoration.lineThrough : null)),
                  Text('${dataCurta(l.data)} · ${l.detalhe}', style: const TextStyle(fontSize: 12, color: HH.suave)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(l.tipo == TipoLanc.troca ? '⇄ ${reais(l.valor)}' : reais(l.valor, sinal: true),
                    style: TextStyle(fontWeight: FontWeight.w700, color: l.valor >= 0 ? HH.venda : HH.texto, decoration: l.estornado ? TextDecoration.lineThrough : null)),
                if (l.estornado)
                  const Text('estornado', style: TextStyle(fontSize: 11, color: HH.suave))
                else if (l.tipo == TipoLanc.despesa)
                  InkWell(
                    onTap: () {
                      st.estornar(l, 'valor digitado errado');
                      avisar(context, 'Estorno lançado. O registro original continua guardado.');
                    },
                    child: const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Estornar', style: TextStyle(fontSize: 12, color: HH.primTexto, fontWeight: FontWeight.w700))),
                  ),
              ]),
            ]),
          ),
        const Aviso('Nada é apagado: para corrigir, use Estornar. O registro original fica guardado, do jeito que a contadora precisa.', icone: Icons.lock_outline),
      ],
    );
  }
}
