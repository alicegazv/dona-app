import 'package:flutter/material.dart';

import '../data.dart';
import '../rules.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'business.dart';
import 'credit.dart';
import 'explore.dart';
import 'negotiation.dart';
import 'onboarding.dart';
import 'safety.dart';

/// Estrutura com menu inferior: Início, Explorar, Anunciar, Negócios, Empresa.
class Shell extends StatefulWidget {
  final int aba;
  const Shell({super.key, this.aba = 0});
  static final aba$ = ValueNotifier<int>(0);
  static void irPara(BuildContext context, int aba) => aba$.value = aba;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int get aba => Shell.aba$.value;
  void mudar(int i) => Shell.aba$.value = i;
  void _ouvir() => setState(() {});

  @override
  void initState() {
    super.initState();
    Shell.aba$.value = widget.aba;
    Shell.aba$.addListener(_ouvir);
  }

  @override
  void dispose() {
    Shell.aba$.removeListener(_ouvir);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final telas = [const Inicio(), const Explorar(), const SizedBox(), const Negocios(), const MinhaEmpresa()];
    return Scaffold(
      body: IndexedStack(index: aba, children: telas),
      bottomNavigationBar: MenuInferior(atual: aba, onTap: (i) {
        if (i == 2) {
          Navigator.of(context).push(rota(const CriarAnuncio()));
        } else {
          mudar(i);
        }
      }),
    );
  }
}

class MenuInferior extends StatelessWidget {
  final int atual;
  final ValueChanged<int> onTap;
  const MenuInferior({required this.atual, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const itens = [
      [Icons.home_outlined, Icons.home_rounded, 'Início'],
      [Icons.search, Icons.search, 'Explorar'],
      [Icons.add, Icons.add, 'Anunciar'],
      [Icons.chat_bubble_outline, Icons.chat_bubble, 'Negócios'],
      [Icons.storefront_outlined, Icons.storefront, 'Empresa'],
    ];
    return Container(
      decoration: const BoxDecoration(color: HH.sup, border: Border(top: BorderSide(color: HH.borda))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(children: [
            for (var i = 0; i < itens.length; i++)
              Expanded(
                child: i == 2
                    ? Semantics(
                        button: true,
                        label: 'Anunciar',
                        child: Center(
                          child: Material(
                            color: HH.prim,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => onTap(2),
                              child: const SizedBox(width: 52, height: 52, child: Icon(Icons.add, color: Colors.white, size: 28)),
                            ),
                          ),
                        ),
                      )
                    : Semantics(
                        button: true,
                        selected: atual == i,
                        label: itens[i][2] as String,
                        child: InkWell(
                          onTap: () => onTap(i),
                          child: ExcludeSemantics(
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon((atual == i ? itens[i][1] : itens[i][0]) as IconData, color: atual == i ? HH.prim : HH.suave, size: 24),
                              const SizedBox(height: 4),
                              Text(itens[i][2] as String, style: TextStyle(fontSize: 11, fontWeight: atual == i ? FontWeight.w700 : FontWeight.w500, color: atual == i ? HH.prim : HH.suave)),
                            ]),
                          ),
                        ),
                      ),
              ),
          ]),
        ),
      ),
    );
  }
}

// 02 · Início
class Inicio extends StatelessWidget {
  const Inicio({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final destaques = Dados.ofertas.where((o) => o.destaque).toList();
    const passos = ['construir seu histórico', 'ensaiar a parcela', 'pedir com seu passaporte'];
    final perfilIncompleto = st.fotoPerfil == null || st.bio.trim().isEmpty;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Row(children: [
            Semantics(
              button: true,
              label: 'Meu perfil',
              child: GestureDetector(onTap: () => Navigator.of(context).push(rota(const MeuPerfil())), child: MeuAvatar(tamanho: 52)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Olá,', style: TextStyle(color: HH.suave, fontSize: 14)),
                Row(children: [
                  Flexible(child: Text(st.primeiroNome, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                  const SizedBox(width: 8),
                  const Verificada(),
                ]),
              ]),
            ),
            BotaoOuvir('Olá, ${st.primeiroNome}. Confiança nível ${st.nivel}, ${st.pontos} pontos. Você tem ${st.horasLivres} horas livres, ${st.combinados} combinados e economizou ${reaisCurto(st.economizado)}. Seu caminho para o crédito: passo ${st.passoCredito} de 3, ${passos[st.passoCredito - 1]}.'),
          ]),
          if (perfilIncompleto) ...[
            const SizedBox(height: 16),
            Cartao(
              cor: HH.primClara,
              onTap: () => Navigator.of(context).push(rota(const EditarPerfil())),
              child: Row(children: [
                const Icon(Icons.person_outline_rounded, color: HH.primTexto),
                const SizedBox(width: 12),
                const Expanded(child: Text('Complete seu perfil com foto e descrição para receber mais propostas.', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
                const Icon(Icons.chevron_right, color: HH.primTexto),
              ]),
            ),
          ],
          const SizedBox(height: 20),
          PainelConfianca(st: st),
          const SizedBox(height: 20),
          Row(children: [
            _Atalho(Icons.swap_horiz_rounded, 'Trocar', () => Navigator.of(context).push(rota(const CriarAnuncio()))),
            _Atalho(Icons.payments_outlined, 'Vender', () => Navigator.of(context).push(rota(const VendaProtegida()))),
            _Atalho(Icons.account_balance_outlined, 'Crédito', () => Navigator.of(context).push(rota(const CreditoJusto()))),
            _Atalho(Icons.school_outlined, 'Cursos', () => Navigator.of(context).push(rota(const Cursos()))),
          ]),
          const SizedBox(height: 24),
          const Secao('Seu caminho para o crédito'),
          const SizedBox(height: 8),
          Cartao(
            onTap: () => Navigator.of(context).push(rota(const CreditoJusto())),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.account_balance_outlined, color: HH.primTexto)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Passo ${st.passoCredito} de 3: ${passos[st.passoCredito - 1]}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: LinearProgressIndicator(value: st.passoCredito / 3, minHeight: 6, backgroundColor: HH.borda, color: HH.prim),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          Secao('Parceiras para o seu negócio', acao: 'Ver todas', onAcao: () => Shell.irPara(context, 1)),
          const SizedBox(height: 8),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: destaques.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => SizedBox(width: 200, child: CartaoOfertaVertical(destaques[i])),
            ),
          ),
        ],
      ),
    );
  }
}

class PainelConfianca extends StatelessWidget {
  final AppState st;
  const PainelConfianca({required this.st});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Confiança nível ${st.nivel}, ${st.pontos} pontos',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: HH.prim, borderRadius: BorderRadius.circular(24)),
        child: Column(children: [
          Row(children: [
            SizedBox(
              width: 64, height: 64,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox(width: 64, height: 64, child: CircularProgressIndicator(value: st.pontos / 100, strokeWidth: 6, color: Colors.white, backgroundColor: Colors.white.withAlpha(60))),
                Text('${st.pontos}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Confiança nível ${st.nivel}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Faça um curso ou feche um combinado para subir.', style: TextStyle(color: Colors.white.withAlpha(230), fontSize: 13)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            _Num('${st.horasLivres} h', 'livres'),
            const SizedBox(width: 8),
            _Num('${st.combinados}', st.combinados == 1 ? 'combinado' : 'combinados'),
            const SizedBox(width: 8),
            _Num(reaisCurto(st.economizado), 'economizado'),
          ]),
        ]),
      ),
    );
  }
}

class _Num extends StatelessWidget {
  final String valor, rotulo;
  const _Num(this.valor, this.rotulo);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withAlpha(45), borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(child: Text(valor, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18))),
            Text(rotulo, style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 12)),
          ]),
        ),
      );
}

class _Atalho extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;
  const _Atalho(this.icone, this.rotulo, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Semantics(
          button: true,
          label: rotulo,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: ExcludeSemantics(
              child: Column(children: [
                Container(width: 60, height: 60, decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(18)), child: Icon(icone, color: HH.primTexto, size: 26)),
                const SizedBox(height: 8),
                Text(rotulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
            ),
          ),
        ),
      );
}

/// Cartão de oferta com foto em cima (Início).
class CartaoOfertaVertical extends StatelessWidget {
  final Oferta o;
  const CartaoOfertaVertical(this.o);
  @override
  Widget build(BuildContext context) {
    return Cartao(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(rota(PerfilParceira(Dados.parceira(o.parceiraId), oferta: o))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Foto(o.foto, height: 120, descricao: o.titulo),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (o.destaque) const Tag('★ Destaque', tipo: TipoTag.destaque),
            const SizedBox(height: 8),
            Text(o.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 4),
            Text('vale ${reaisCurto(o.valor)}', style: const TextStyle(color: HH.primTexto, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}
