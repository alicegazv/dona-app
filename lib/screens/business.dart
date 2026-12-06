import 'dart:math';

import 'package:flutter/material.dart';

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
                Flexible(child: Text(st.negocio, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                const SizedBox(width: 8),
                const Verificada(),
              ]),
              Text('${st.nome} · ${st.area} · Ceilândia', style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
          BotaoIcone(Icons.volume_up_outlined, rotulo: 'Ouvir esta tela', onTap: () => Voz.falar(context, 'Minha empresa. ${st.negocio}. ${st.pontos} pontos de confiabilidade, nível ${st.nivel}.')),
        ]),
        const SizedBox(height: 16),
        Cartao(
          padding: const EdgeInsets.symmetric(vertical: 12),
          onTap: () => Navigator.of(context).push(rota(const MeuPerfil())),
          child: Row(children: [
            _Num('${st.seguidoras}', 'Seguidoras'),
            _Num('${st.conversas.where((c) => c.confirmada).length}', 'Combinado'),
            _Num('${st.pontos}', 'Confiança'),
          ]),
        ),
        const SizedBox(height: 24),
        const _Grupo('MEU NEGÓCIO'),
        _Item(Icons.receipt_long_outlined, 'Meu caixa', 'Lançamentos, estorno e limite do MEI', () => Navigator.of(context).push(rota(const Caixa()))),
        _Item(Icons.point_of_sale_outlined, 'Minhas vendas', 'Pagamento protegido de 7 dias', () => Navigator.of(context).push(rota(const MinhasVendas()))),
        _Item(Icons.account_balance_outlined, 'Crédito justo', 'Passo 2 de 3', () => Navigator.of(context).push(rota(const CreditoJusto()))),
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
        const _Grupo('APRENDER E PROTEGER'),
        _Item(Icons.school_outlined, 'Cursos', '${st.cursosConcluidos.length} de 8 concluídos', () => Navigator.of(context).push(rota(const Cursos()))),
        _Item(Icons.shield_outlined, 'Central de segurança', 'Verificar código, denúncias', () => Navigator.of(context).push(rota(const CentralSeguranca()))),
        _Item(Icons.accessibility_new_rounded, 'Acessibilidade e áudio', 'Texto maior, contraste e voz', () => Navigator.of(context).push(rota(const Acessibilidade()))),
        const SizedBox(height: 16),
        if (!st.pro) HButton('Seja Premium', tipo: TipoBotao.secundario, icone: Icons.auto_awesome, onTap: () => Navigator.of(context).push(rota(const AssinaturaPro()))),
        const SizedBox(height: 8),
        TextLink('Recomeçar a demonstração', cor: HH.suave, onTap: () async {
          await st.recomecarDemonstracao();
          if (context.mounted) Navigator.of(context).pushAndRemoveUntil(rota(const BoasVindas()), (_) => false);
        }),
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

// 22 · Balanço PRO e 23 · Lucro e perdas
class Balanco extends StatefulWidget {
  const Balanco({super.key});
  @override
  State<Balanco> createState() => _BalancoState();
}

class _BalancoState extends State<Balanco> {
  int periodo = 2; // 0 quinzena, 1 mês, 2 semestre, 3 ano

  static const dados = [
    ['Balanço: 1ª quinzena de dezembro', 'em andamento', 1180.0, 590.0, 'vs 2ª quinzena de novembro', 4],
    ['Exemplo: mês com prejuízo (agosto)', '', 1920.0, 2560.0, 'vs julho', -12],
    ['Balanço: 2º semestre de 2026', 'em andamento', 11300.0, 5650.0, 'vs 1º semestre', 3],
    ['Balanço: 2026', 'em andamento', 22100.0, 10900.0, 'vs 2025', 18],
  ];

  @override
  Widget build(BuildContext context) {
    final d = dados[periodo];
    final entrou = d[2] as double;
    final saiu = d[3] as double;
    final lucro = entrou - saiu;
    final margem = entrou == 0 ? 0 : (lucro / entrou * 100).round();
    return Tela(
      topo: const Cabecalho('Balanço do dinheiro'),
      filhos: [
        Segmentado(opcoes: const ['Quinzena', 'Mês', 'Semestre', 'Ano'], atual: periodo, onChange: (i) => setState(() => periodo = i)),
        Row(children: [
          Expanded(child: Text(d[0] as String, style: Theme.of(context).textTheme.titleMedium)),
          if ((d[1] as String).isNotEmpty) Tag(d[1] as String, tipo: TipoTag.neutra),
        ]),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: lucro >= 0 ? HH.vendaClara : HH.primClara, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(lucro >= 0 ? 'Lucro do período' : 'Prejuízo do período', style: const TextStyle(color: HH.suave)),
            const SizedBox(height: 4),
            Text(reaisCurto(lucro), style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: lucro >= 0 ? HH.venda : HH.erro)),
            const SizedBox(height: 4),
            if (lucro >= 0)
              Text('Margem de $margem% · ${(d[5] as int) >= 0 ? '▲' : '▼'} ${(d[5] as int).abs()}% ${d[4]}', style: const TextStyle(fontWeight: FontWeight.w600))
            else
              const Text('Comprou batedeira e forno novos. É investimento: volta como lucro nos próximos meses.', style: TextStyle(height: 1.4)),
          ]),
        ),
        Row(children: [
          Expanded(child: _Caixinha('entrou (vendas)', reaisCurto(entrou), HH.venda)),
          const SizedBox(width: 12),
          Expanded(child: _Caixinha('saiu (custos e perdas)', reaisCurto(saiu), HH.erro)),
        ]),
        if (periodo == 1) ...[
          const Secao('Lucro e perdas'),
          Cartao(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(children: const [
              Linha('(+) Vendas e serviços', 'R\$ 1.920', corValor: HH.venda),
              Linha('(−) Equipamentos', 'R\$ 1.890'),
              Linha('(−) Ingredientes', 'R\$ 420'),
              Linha('(−) Embalagens', 'R\$ 130'),
              Linha('(−) Contas', 'R\$ 120'),
              Linha('(=) Prejuízo', '− R\$ 640', corValor: HH.erro, ultima: true, forte: true),
            ]),
          ),
          const Secao('Para onde foi o dinheiro'),
          for (final g in const [['Equipamentos', 74], ['Ingredientes', 16], ['Embalagens', 5], ['Perdas', 2]])
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text(g[0] as String)), Text('${g[1]}%', style: const TextStyle(fontWeight: FontWeight.w700))]),
              const SizedBox(height: 6),
              ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: (g[1] as int) / 100, minHeight: 8, color: HH.prim, backgroundColor: HH.borda)),
            ]),
          const Aviso('Equipamentos é o seu maior gasto. Trocar ou comprar junto com outra empreendedora pode reduzir esse custo.', icone: Icons.lightbulb_outline),
        ] else ...[
          const Secao('Evolução por semestre'),
          const _Barras(),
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

class _Barras extends StatelessWidget {
  const _Barras();
  @override
  Widget build(BuildContext context) {
    const sem = [['1º 25', 8.4, 4.2], ['2º 25', 12.6, 6.3], ['1º 26', 11.0, 5.5], ['2º 26', 11.3, 5.7]];
    return Semantics(
      label: 'Gráfico de entradas e saídas por semestre. Lucro: 4,2 mil, 6,3 mil, 5,5 mil e 5,7 mil reais.',
      child: Cartao(
        child: Column(children: [
          SizedBox(
            height: 160,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (final s in sem)
                Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text('+${s[2]}k', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: HH.venda)),
                    const SizedBox(height: 4),
                    Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Container(width: 14, height: (s[1] as double) * 9, decoration: BoxDecoration(color: HH.prim, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(width: 4),
                      Container(width: 14, height: ((s[1] as double) - (s[2] as double)) * 9, decoration: BoxDecoration(color: HH.borda, borderRadius: BorderRadius.circular(4))),
                    ]),
                    const SizedBox(height: 6),
                    Text(s[0] as String, style: const TextStyle(fontSize: 11, color: HH.suave)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 10, height: 10, color: HH.prim), const SizedBox(width: 6), const Text('Entrou', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 16),
            Container(width: 10, height: 10, color: HH.borda), const SizedBox(width: 6), const Text('Saiu', style: TextStyle(fontSize: 12)),
          ]),
        ]),
      ),
    );
  }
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

  Future<void> _postar(BuildContext context) async {
    final f = await EscolherFoto.abrir(context, titulo: 'Postar trabalho');
    if (f == null || !context.mounted) return;
    final titulo = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Nome do trabalho'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Foto(f, height: 140, width: double.infinity, raio: 14),
          const SizedBox(height: 12),
          TextField(controller: titulo, autofocus: true, decoration: const InputDecoration(hintText: 'Ex.: Bolo de aniversário')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), style: FilledButton.styleFrom(backgroundColor: HH.prim), child: const Text('Postar')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      AppScope.read(context).adicionarTrabalho(f, titulo.text.trim().isEmpty ? 'Novo trabalho' : titulo.text.trim());
      setState(() => aba = 0);
      avisar(context, 'Trabalho postado no seu portfólio!');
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
              child: Foto(st.fotoCapa ?? Fotos.doces, height: 150, width: double.infinity, descricao: 'Capa do perfil'),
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
              Row(children: [Text(st.negocio, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)), const SizedBox(width: 8), const Verificada()]),
              const Text('@doceencanto · Ceilândia', style: TextStyle(color: HH.suave)),
              const SizedBox(height: 8),
              const Text('Bolos e doces artesanais para festas desde 2019.', style: TextStyle(fontSize: 15)),
              const SizedBox(height: 16),
              Cartao(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  _Num('${st.seguidoras}', 'Seguidoras'),
                  _Num('${st.conversas.where((c) => c.confirmada).length}', 'Combinado'),
                  _Num('${st.pontos}', 'Confiança'),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: HButton('Postar trabalho', tipo: TipoBotao.contorno, icone: Icons.add_a_photo_outlined, onTap: () => _postar(context))),
                const SizedBox(width: 12),
                Expanded(child: HButton(st.pro ? 'PRO ativo' : 'Ser PRO', icone: Icons.auto_awesome, onTap: st.pro ? null : () => Navigator.of(context).push(rota(const AssinaturaPro())))),
              ]),
              const SizedBox(height: 20),
              Segmentado(opcoes: const ['Portfólio', 'Meus anúncios'], atual: aba, onChange: (i) => setState(() => aba = i)),
              const SizedBox(height: 16),
              if (aba == 0)
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.95,
                  children: [
                    for (var k = 0; k < st.portfolio.length; k++)
                      Entrar(atraso: k * 60, child: _Trabalho(st.portfolio[k]['f'] as String, st.portfolio[k]['t'] as String, (st.portfolio[k]['v'] as num).toInt())),
                  ],
                )
              else
                Column(children: [
                  for (final a in st.anuncios)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Cartao(
                        padding: EdgeInsets.zero,
                        child: Row(children: [
                          Foto(a['f'] as String, width: 96, height: 96),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Tag(a['troca'] == true ? 'Troca' : 'Venda', tipo: a['troca'] == true ? TipoTag.troca : TipoTag.venda),
                              const SizedBox(height: 6),
                              Text(a['t'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(a['troca'] == true ? 'Troca por: ${a['q']}' : '${reaisCurto((a['v'] as num).toDouble())} por serviço',
                                  style: TextStyle(color: a['troca'] == true ? HH.primTexto : HH.venda, fontSize: 13)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Trabalho extends StatelessWidget {
  final String foto, titulo;
  final int views;
  const _Trabalho(this.foto, this.titulo, this.views);
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(fit: StackFit.expand, children: [
          Foto(foto, descricao: titulo),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.center, colors: [Color(0x99000000), Color(0x00000000)]))),
          Positioned(
            left: 10, top: 10, right: 10,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              Text(views > 0 ? '▶ $views' : 'novo', style: const TextStyle(color: Colors.white, fontSize: 12)),
            ]),
          ),
        ]),
      );
}

// 30 · Selos e destaque
class Selos extends StatelessWidget {
  const Selos({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final lista = [
      ['seguranca', Icons.shield_outlined, 'Segurança Digital', st.temSeguranca ? 'Conquistado' : 'Faça o mini-curso (4 de 5 acertos)'],
      ['rede10', Icons.swap_horiz_rounded, 'Rede de 10', 'Conquistado'],
      ['embaixadora', Icons.campaign_outlined, 'Embaixadora', 'Conquistado'],
      ['bem', Icons.star_outline_rounded, 'Bem avaliada', 'Conquistado'],
      ['contas', Icons.check_circle_outline, 'Contas em dia', 'Conquistado'],
      ['apoiadora', Icons.volunteer_activism_outlined, 'Apoiadora social', '${reais(st.doadoOngs)} de R\$ 20 para ONGs'],
    ];
    final tem = (String id) => id == 'seguranca' ? st.temSeguranca : (id == 'apoiadora' ? st.doadoOngs >= 20 : st.selos.contains(id));
    final qtd = lista.where((s) => tem(s[0] as String)).length;
    final pts = Regras.destaque(indicador: st.indicadorFinanceiro, selos: qtd, nota: st.notaMedia);
    return Tela(
      topo: const Cabecalho('Selos e destaque'),
      filhos: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(pts >= Regras.pontosDestaque ? Icons.trending_up_rounded : Icons.flag_outlined, color: HH.primTexto),
              const SizedBox(width: 8),
              Expanded(child: Text(pts >= Regras.pontosDestaque ? 'Seu perfil está em destaque' : 'Quase em destaque', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: HH.primTexto))),
            ]),
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: min(1.0, pts / Regras.pontosDestaque), minHeight: 8, color: HH.prim, backgroundColor: Colors.white)),
            const SizedBox(height: 10),
            Text(
              pts >= Regras.pontosDestaque
                  ? 'Você aparece primeiro no Explorar e nas cartas. Continue com selos, boas avaliações e contas em dia para manter.'
                  : 'Ganhe mais selos e boas avaliações para aparecer primeiro no Explorar e nas cartas.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ]),
        ),
        Text('SEUS SELOS · $qtd DE 6', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.8)),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.15,
          children: [
            for (final s in lista)
              Cartao(
                cor: tem(s[0] as String) ? HH.sup : HH.fundo,
                onTap: s[0] == 'seguranca' && !st.temSeguranca ? () => Navigator.of(context).push(rota(const MiniCursoSeguranca())) : null,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: tem(s[0] as String) ? HH.prim : HH.borda, shape: BoxShape.circle),
                    child: Icon(s[1] as IconData, color: tem(s[0] as String) ? Colors.white : HH.suave, size: 20),
                  ),
                  const Spacer(),
                  Text(s[2] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(s[3] as String, style: TextStyle(fontSize: 12, color: tem(s[0] as String) ? HH.venda : HH.suave)),
                ]),
              ),
          ],
        ),
        const Aviso('Embaixadora: você já trouxe 10 empreendedoras. Convide mais e ajude a rede a crescer.', icone: Icons.campaign_outlined),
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
            const Text('a ONGs e 8,8 créditos em serviços doados.'),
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
      rodape: HButton(st.votou ? 'Voto confirmado' : 'Confirmar meu voto', onTap: st.votou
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
  final item = TextEditingController(text: 'Kit de 50 doces');
  final cliente = TextEditingController(text: 'Paula');
  final valor = TextEditingController(text: '100');

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final v = double.tryParse(valor.text.replaceAll(',', '.')) ?? 0;
    final calc = Regras.calcularVenda(v, pro: st.pro);
    final comPro = Regras.calcularVenda(v, pro: true);
    return Tela(
      topo: const Cabecalho('Nova venda'),
      filhos: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('O que você vendeu'), TextField(controller: item, onChanged: (_) => setState(() {}))]),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Cliente'), TextField(controller: cliente, onChanged: (_) => setState(() {}))])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Rotulo('Valor'),
            TextField(controller: valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixText: 'R\$ ')),
          ])),
        ]),
        const Secao('Quanto você recebe'),
        Cartao(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            Linha('Valor da venda', reais(v)),
            Linha('Taxa HerHub (${(calc.percentual * 100).round()}% no plano ${st.pro ? 'PRO' : 'grátis'})', '− ${reais(calc.taxa)}'),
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
              st.registrarVenda(item.text.trim(), cliente.text.trim().isEmpty ? 'Cliente' : cliente.text.trim(), v);
              Navigator.of(context).pushReplacement(rota(const MinhasVendas()));
              avisar(context, 'Link enviado para ${cliente.text}. A venda aparece como guardada.');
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
      filhos: [
        Row(children: [
          Expanded(child: _Caixinha('Guardado · no prazo de 7 dias', reais(guardado), HH.texto)),
          const SizedBox(width: 12),
          Expanded(child: _Caixinha('Liberado · já na sua conta', reais(liberado), HH.venda)),
        ]),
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
                const Spacer(),
                if (v.status == StatusVenda.guardado) ...[
                  TextLink('Registrar devolução', cor: HH.erro, onTap: () {
                    st.devolver(v);
                    avisar(context, 'Devolução registrada: a cliente recebe tudo e você não paga taxa.');
                  }),
                  TextLink('Liberar', onTap: () {
                    st.liberar(v);
                    avisar(context, 'Venda liberada e lançada no caixa.');
                  }),
                ],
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
        const Text('LANÇAMENTOS DE DEZEMBRO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.8)),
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
