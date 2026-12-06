import 'package:flutter/material.dart';

import '../data.dart';
import '../rules.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'negotiation.dart';
import 'safety.dart';

// 03 · Explorar (lista) e 04 · Cartas
class Explorar extends StatefulWidget {
  const Explorar({super.key});
  @override
  State<Explorar> createState() => _ExplorarState();
}

class _ExplorarState extends State<Explorar> {
  String filtro = 'Todas';
  int modo = 0; // 0 lista, 1 cartas
  String busca = '';
  final filtros = const ['Todas', 'Comida', 'Fotos', 'Redes', 'Costura', 'Beleza'];

  List<Oferta> get lista {
    final b = busca.toLowerCase();
    return Dados.ofertas.where((o) {
      final okF = filtro == 'Todas' || o.categoria == filtro || (filtro == 'Comida' && o.trocaPor.contains('doce'));
      final okB = b.isEmpty || o.titulo.toLowerCase().contains(b) || Dados.parceira(o.parceiraId).nome.toLowerCase().contains(b) || o.categoria.toLowerCase().contains(b);
      return okF && okB;
    }).toList()
      ..sort((a, b) => (b.destaque ? 1 : 0) - (a.destaque ? 1 : 0));
  }

  @override
  Widget build(BuildContext context) {
    final itens = lista;
    return SafeArea(
      child: Column(children: [
        const Cabecalho('Explorar', voltar: false, centro: true, leitura: 'Explorar. Busque parceiras e serviços para trocar ou comprar.'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TextField(
            onChanged: (v) => setState(() => busca = v),
            decoration: InputDecoration(
              hintText: 'Buscar fotos, doces, Instagram...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: HH.borda)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: HH.borda)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: HH.prim, width: 2)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            scrollDirection: Axis.horizontal,
            itemCount: filtros.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Pilula(filtros[i], ativa: filtro == filtros[i], onTap: () => setState(() => filtro = filtros[i])),
          ),
        ),
        const SizedBox(height: 12),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Segmentado(opcoes: const ['Lista', 'Cartas'], atual: modo, onChange: (i) => setState(() => modo = i))),
        const SizedBox(height: 12),
        Expanded(
          child: itens.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Nada encontrado. Tente outra palavra ou outro filtro.', textAlign: TextAlign.center, style: TextStyle(color: HH.suave))))
              : modo == 0
                  ? ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      itemCount: itens.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => Entrar(atraso: i * 60, child: CartaoOfertaLista(itens[i])),
                    )
                  : Cartas(itens),
        ),
      ]),
    );
  }
}

class CartaoOfertaLista extends StatelessWidget {
  final Oferta o;
  const CartaoOfertaLista(this.o);
  @override
  Widget build(BuildContext context) {
    final p = Dados.parceira(o.parceiraId);
    final troca = o.tipo == TipoOferta.troca;
    return Cartao(
      cor: o.destaque ? HH.primClara : HH.sup,
      corBorda: o.destaque ? HH.prim : null,
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context).push(rota(PerfilParceira(p, oferta: o))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Foto(o.foto, width: 96, height: 104, raio: 12, descricao: o.titulo),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 6, runSpacing: 4, children: [
              if (o.destaque) const Tag('★ Destaque', tipo: TipoTag.destaque),
              Tag(troca ? 'Troca' : 'Venda', tipo: troca ? TipoTag.troca : TipoTag.venda),
            ]),
            const SizedBox(height: 6),
            Text(o.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, height: 1.3)),
            const SizedBox(height: 4),
            Text(troca ? 'Troca por: ${o.trocaPor}' : '${reaisCurto(o.valor)} por serviço',
                maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: troca ? HH.primTexto : HH.venda, fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            Row(children: [
              Avatar.de(p, tamanho: 22),
              const SizedBox(width: 6),
              Expanded(child: Text(p.nome, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: HH.suave))),
              SeloConfianca(p.confianca),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// 04 · Cartas: arraste para a direita (negociar), esquerda (recusar) ou cima (super interesse).
/// A carta voa para fora com animação e a próxima sobe por trás.
class Cartas extends StatefulWidget {
  final List<Oferta> ofertas;
  const Cartas(this.ofertas);
  @override
  State<Cartas> createState() => _CartasState();
}

class _CartasState extends State<Cartas> with SingleTickerProviderStateMixin {
  int i = 0;
  Offset arraste = Offset.zero;
  Offset inicio = Offset.zero;
  Offset fim = Offset.zero;
  String? saindo; // 'negociar' | 'recusar' | 'super'
  late final AnimationController anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void initState() {
    super.initState();
    anim.addListener(() => setState(() => arraste = Offset.lerp(inicio, fim, Curves.easeOutCubic.transform(anim.value))!));
    anim.addStatusListener((s) {
      if (s == AnimationStatus.completed) _concluir();
    });
  }

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  Oferta get atual => widget.ofertas[i % widget.ofertas.length];
  Oferta get proxima => widget.ofertas[(i + 1) % widget.ofertas.length];

  void _voar(String tipo) {
    if (anim.isAnimating) return;
    final st = AppScope.read(context);
    if (tipo == 'super' && st.superInteresses <= 0) {
      avisar(context, 'Você já usou o super interesse de hoje. Amanhã tem mais um.');
      _voltar();
      return;
    }
    vibrar();
    final w = MediaQuery.of(context).size.width;
    saindo = tipo;
    inicio = arraste;
    fim = tipo == 'negociar' ? Offset(w * 1.5, arraste.dy + 40) : (tipo == 'recusar' ? Offset(-w * 1.5, arraste.dy + 40) : Offset(arraste.dx, -900));
    anim.duration = const Duration(milliseconds: 320);
    anim.forward(from: 0);
  }

  void _voltar() {
    saindo = null;
    inicio = arraste;
    fim = Offset.zero;
    anim.duration = const Duration(milliseconds: 260);
    anim.forward(from: 0);
  }

  void _concluir() {
    final tipo = saindo;
    if (tipo == null) return;
    final o = atual;
    final p = Dados.parceira(o.parceiraId);
    final st = AppScope.read(context);
    setState(() {
      saindo = null;
      arraste = Offset.zero;
      i++;
    });
    if (tipo == 'negociar') {
      Navigator.of(context).push(rota(EnviarProposta(p, o)));
    } else if (tipo == 'super') {
      st.superInteresses--;
      st.salvar();
      avisar(context, 'Super interesse enviado para ${p.primeiroNome}!');
    } else {
      avisar(context, 'Você recusou ${o.titulo.toLowerCase()}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final dx = arraste.dx, dy = arraste.dy;
    final forca = (dx.abs() / 140).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(children: [
        Expanded(
          child: Stack(clipBehavior: Clip.none, children: [
            // carta de trás (sobe enquanto a da frente sai)
            Positioned.fill(
              child: Transform.scale(
                scale: 0.92 + 0.08 * forca.clamp(0.0, 1.0),
                child: Opacity(opacity: 0.6 + 0.4 * forca, child: _CartaOferta(proxima, mostrarCarimbo: 0)),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                onPanStart: (_) => anim.stop(),
                onPanUpdate: (d) => setState(() => arraste += d.delta),
                onPanEnd: (d) {
                  final v = d.velocity.pixelsPerSecond;
                  if (dx > 110 || v.dx > 900) {
                    _voar('negociar');
                  } else if (dx < -110 || v.dx < -900) {
                    _voar('recusar');
                  } else if (dy < -120 || v.dy < -900) {
                    _voar('super');
                  } else {
                    _voltar();
                  }
                },
                child: Transform.translate(
                  offset: arraste,
                  child: Transform.rotate(
                    angle: dx / 900,
                    child: Semantics(
                      label: '${atual.titulo}. Arraste para a direita para negociar, para a esquerda para recusar, ou use os botões abaixo.',
                      child: _CartaOferta(atual, mostrarCarimbo: dx, cima: dy),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _Redondo(Icons.close_rounded, 'Recusar', HH.texto, 60, () => _voar('recusar')),
          Stack(clipBehavior: Clip.none, children: [
            _Redondo(Icons.star_rounded, 'Super interesse', HH.destaque, 52, () => _voar('super')),
            Positioned(
              right: -2, top: -2,
              child: Container(
                width: 20, height: 20, alignment: Alignment.center,
                decoration: const BoxDecoration(color: HH.texto, shape: BoxShape.circle),
                child: Text('${st.superInteresses}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
          _Redondo(Icons.handshake_outlined, 'Quero negociar', HH.prim, 68, () => _voar('negociar'), cheio: true),
        ]),
        const SizedBox(height: 10),
        const Text('Arraste a carta: → negociar · ← recusar · ↑ super interesse (1 por dia)', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: HH.suave)),
      ]),
    );
  }
}

class _CartaOferta extends StatelessWidget {
  final Oferta o;
  final double mostrarCarimbo;
  final double cima;
  const _CartaOferta(this.o, {this.mostrarCarimbo = 0, this.cima = 0});

  Widget _carimbo(String texto, Color cor, double opacidade, double angulo) => Opacity(
        opacity: opacidade.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: angulo,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(border: Border.all(color: cor, width: 3.5), borderRadius: BorderRadius.circular(10), color: Colors.white.withAlpha(215)),
            child: Text(texto, style: TextStyle(color: cor, fontWeight: FontWeight.w900, fontSize: 26, letterSpacing: 1)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = Dados.parceira(o.parceiraId);
    final troca = o.tipo == TipoOferta.troca;
    final dx = mostrarCarimbo;
    return Container(
      decoration: BoxDecoration(color: HH.sup, borderRadius: BorderRadius.circular(24), border: Border.all(color: HH.borda), boxShadow: [BoxShadow(color: Colors.black.withAlpha(22), blurRadius: 24, offset: const Offset(0, 10))]),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            Foto(o.foto, descricao: o.titulo),
            // escurece de leve para os carimbos aparecerem
            if (dx.abs() > 10 || cima < -10) Container(color: (dx > 0 ? HH.venda : (dx < 0 ? HH.texto : HH.destaque)).withAlpha(((dx.abs() > cima.abs() ? dx.abs() : cima.abs()) / 4).clamp(0, 70).round())),
            Positioned(left: 12, top: 12, child: Row(children: [if (o.destaque) const Tag('★ Destaque', tipo: TipoTag.destaque), const SizedBox(width: 6), Tag(troca ? 'Troca' : 'Venda', tipo: troca ? TipoTag.troca : TipoTag.venda)])),
            Positioned(right: 12, top: 12, child: Tag('${p.km.round()} km', tipo: TipoTag.neutra)),
            Positioned(left: 20, top: 64, child: _carimbo('NEGOCIAR', HH.venda, dx / 100, -0.25)),
            Positioned(right: 20, top: 64, child: _carimbo('RECUSAR', HH.texto, -dx / 100, 0.25)),
            Positioned(left: 0, right: 0, bottom: 24, child: Center(child: _carimbo('SUPER', HH.destaque, -cima / 110, 0))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(o.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 4),
            Text(troca ? 'Troca por: ${o.trocaPor}' : '${reaisCurto(o.valor)} por serviço', style: TextStyle(color: troca ? HH.primTexto : HH.venda, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(children: [
              Avatar.de(p, tamanho: 28),
              const SizedBox(width: 8),
              Expanded(child: Text('${p.nome} · ${p.negocio}', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: HH.suave))),
              const Verificada(tamanho: 16),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: HH.vendaClara, borderRadius: BorderRadius.circular(999)),
              child: Text('✓ Cabe na sua semana · leva ${o.horas} h', style: const TextStyle(color: HH.venda, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Redondo extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final Color cor;
  final double tam;
  final VoidCallback onTap;
  final bool cheio;
  const _Redondo(this.icone, this.rotulo, this.cor, this.tam, this.onTap, {this.cheio = false});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: rotulo,
        child: Apertar(child: Material(
          color: cheio ? cor : HH.sup,
          shape: CircleBorder(side: BorderSide(color: cheio ? cor : HH.borda, width: 1.5)),
          elevation: 2,
          shadowColor: Colors.black26,
          child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox(width: tam, height: tam, child: Icon(icone, color: cheio ? Colors.white : cor, size: tam * 0.45))),
        )),
      );
}

// 05 · Perfil da parceira
class PerfilParceira extends StatefulWidget {
  final Parceira p;
  final Oferta? oferta;
  const PerfilParceira(this.p, {super.key, this.oferta});
  @override
  State<PerfilParceira> createState() => _PerfilParceiraState();
}

class _PerfilParceiraState extends State<PerfilParceira> {
  int aba = 0;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = widget.p;
    final o = widget.oferta ?? Dados.ofertas.firstWhere((x) => x.parceiraId == p.id);
    final seguindo = st.seguindo.contains(p.id);
    final troca = o.tipo == TipoOferta.troca;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: EdgeInsets.zero, children: [
          Stack(children: [
            Foto(o.foto, height: 180, width: double.infinity, descricao: 'Capa de ${p.nome}'),
            Positioned(
              left: 16, top: 12, right: 16,
              child: Row(children: [
                BotaoIcone(Icons.arrow_back_ios_new_rounded, rotulo: 'Voltar', onTap: () => Navigator.of(context).pop()),
                const Spacer(),
                BotaoIcone(Icons.flag_outlined, rotulo: 'Denunciar ${p.nome}', onTap: () => Navigator.of(context).push(rota(Denunciar(p)))),
              ]),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Avatar.de(p, tamanho: 72, anel: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.nome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: HH.azul, borderRadius: BorderRadius.circular(999)),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified_rounded, color: Colors.white, size: 14), SizedBox(width: 4), Text('Verificada', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))]),
                    ),
                  ]),
                ),
              ]),
              const SizedBox(height: 10),
              Text('${p.arroba} · ${p.area} · ${p.bairro}, ${p.km.round()} km', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(p.bio, style: const TextStyle(fontSize: 15, height: 1.45)),
              const SizedBox(height: 16),
              Cartao(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  _Stat('${p.seguidoras + (seguindo ? 1 : 0)}', 'Seguidoras'),
                  _Stat('${p.combinados}', 'Combinados'),
                  _Stat('${p.confianca}', 'Confiança'),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: HButton(seguindo ? 'Seguindo' : 'Seguir', tipo: TipoBotao.contorno, icone: seguindo ? Icons.check : Icons.add, onTap: () {
                  seguindo ? st.seguindo.remove(p.id) : st.seguindo.add(p.id);
                  st.salvar();
                })),
                const SizedBox(width: 12),
                Expanded(child: HButton('Quero negociar', onTap: () => Navigator.of(context).push(rota(EnviarProposta(p, o))))),
              ]),
              const SizedBox(height: 20),
              Segmentado(opcoes: const ['Serviço', 'Portfólio', 'Avaliações'], atual: aba, onChange: (i) => setState(() => aba = i)),
              const SizedBox(height: 16),
              if (aba == 0)
                Cartao(
                  padding: EdgeInsets.zero,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Foto(o.foto, height: 130, descricao: o.titulo),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tag(troca ? 'Troca' : 'Venda', tipo: troca ? TipoTag.troca : TipoTag.venda),
                        const SizedBox(height: 8),
                        Text(o.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(troca ? 'Troca por: ${o.trocaPor} · vale ${reaisCurto(o.valor)}' : '${reaisCurto(o.valor)} por serviço', style: TextStyle(color: troca ? HH.primTexto : HH.venda, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ]),
                )
              else if (aba == 1)
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10,
                  children: [for (final f in [o.foto, Fotos.aventais, Fotos.ensaio, Fotos.social]) Foto(f, raio: 14, descricao: 'Trabalho de ${p.primeiroNome}')],
                )
              else
                Column(children: [
                  for (final a in [
                    ['Joana Ribeiro', 5, 'Caprichosa e pontual. Recomendo!'],
                    ['Rita Alves', 5, 'Combinou tudo pelo app, muito segura.'],
                    ['Joana Lima', 4, 'Ótimo trabalho, atrasou um dia mas avisou.'],
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Cartao(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(a[0] as String, style: const TextStyle(fontWeight: FontWeight.w700))),
                            Text('★' * (a[1] as int), style: const TextStyle(color: HH.destaque)),
                          ]),
                          const SizedBox(height: 4),
                          Text(a[2] as String, style: Theme.of(context).textTheme.bodyMedium),
                        ]),
                      ),
                    ),
                  const Text('Só quem fechou o combinado pelo app pode avaliar.', style: TextStyle(fontSize: 12, color: HH.suave)),
                ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String v, r;
  const _Stat(this.v, this.r);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(v, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 2),
          Text(r, style: const TextStyle(fontSize: 12, color: HH.suave)),
        ]),
      );
}
