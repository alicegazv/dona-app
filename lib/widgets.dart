import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'data.dart';
import 'state.dart';
import 'theme.dart';

/// Leitura em voz alta (acessibilidade). Só aparece quando a usuária liga o áudio.
class Voz {
  static final FlutterTts _tts = FlutterTts();
  static bool _pronta = false;
  static final falando = ValueNotifier<bool>(false);

  static Future<void> _preparar() async {
    if (_pronta) return;
    await _tts.setLanguage('pt-BR');
    _tts.setStartHandler(() => falando.value = true);
    _tts.setCompletionHandler(() => falando.value = false);
    _tts.setCancelHandler(() => falando.value = false);
    _tts.setErrorHandler((_) => falando.value = false);
    _pronta = true;
  }

  static Future<void> falar(BuildContext context, String texto) async {
    final st = AppScope.read(context);
    await _preparar();
    await _tts.setSpeechRate([0.35, 0.5, 0.65][st.velocidade]);
    await _tts.stop();
    falando.value = true;
    await _tts.speak(texto);
  }

  static Future<void> parar() async {
    falando.value = false;
    await _tts.stop();
  }
}

/// Botão de ouvir: vira "Parar" enquanto fala. Some se o áudio estiver desligado.
class BotaoOuvir extends StatelessWidget {
  final String texto;
  const BotaoOuvir(this.texto);
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    if (!st.audio) return const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: Voz.falando,
      builder: (_, f, __) => Padding(
        padding: const EdgeInsets.only(left: 8),
        child: BotaoIcone(
          f ? Icons.stop_rounded : Icons.volume_up_outlined,
          rotulo: f ? 'Parar a leitura' : 'Ouvir esta tela',
          cor: f ? Colors.white : HH.texto,
          fundo: f ? HH.prim : HH.sup,
          onTap: () => f ? Voz.parar() : Voz.falar(context, texto),
        ),
      ),
    );
  }
}

/// Logo Dona: "d", dois círculos que se encontram (o "o") e "na".
class DonaLogo extends StatelessWidget {
  final double tamanho;
  final Color corTexto;
  const DonaLogo({this.tamanho = 30, this.corTexto = HH.texto});
  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(fontFamily: 'Helvetica', fontSize: tamanho, fontWeight: FontWeight.w700, color: corTexto, letterSpacing: -tamanho * 0.04, height: 1);
    return Semantics(
      label: 'Dona',
      child: ExcludeSemantics(
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('d', style: estilo),
          Padding(
            padding: EdgeInsets.only(bottom: tamanho * 0.02, left: tamanho * 0.02, right: tamanho * 0.04),
            child: CustomPaint(size: Size(tamanho * 0.92, tamanho * 0.56), painter: _CirculosDona()),
          ),
          Text('na', style: estilo),
        ]),
      ),
    );
  }
}

class _CirculosDona extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    final a = Rect.fromCircle(center: Offset(r, r), radius: r);
    final b = Rect.fromCircle(center: Offset(size.width - r, r), radius: r);
    final pa = Path()..addOval(a);
    final pb = Path()..addOval(b);
    canvas.drawPath(pb, Paint()..color = HH.rosaClaro);
    canvas.drawPath(pa, Paint()..color = HH.prim);
    canvas.drawPath(Path.combine(PathOperation.intersect, pa, pb), Paint()..color = HH.primEscura);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum TipoBotao { primario, secundario, escuro, contorno }

class HButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final TipoBotao tipo;
  final IconData? icone;
  final bool compacto;
  const HButton(this.label, {this.onTap, this.tipo = TipoBotao.primario, this.icone, this.compacto = false});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    BorderSide borda = BorderSide.none;
    switch (tipo) {
      case TipoBotao.primario:
        bg = HH.prim;
        fg = Colors.white;
        break;
      case TipoBotao.secundario:
        bg = HH.primClara;
        fg = HH.primTexto;
        break;
      case TipoBotao.escuro:
        bg = HH.texto;
        fg = Colors.white;
        break;
      case TipoBotao.contorno:
        bg = HH.sup;
        fg = HH.texto;
        borda = const BorderSide(color: HH.borda, width: 1.5);
        break;
    }
    final ativo = onTap != null;
    return Semantics(
      button: true,
      enabled: ativo,
      label: label,
      child: Apertar(ativo: ativo, child: Opacity(
        opacity: ativo ? 1 : 0.4,
        child: Material(
          color: bg,
          shape: StadiumBorder(side: borda),
          elevation: tipo == TipoBotao.primario && ativo ? 0 : 0,
          shadowColor: HH.prim.withAlpha(90),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap == null
                ? null
                : () {
                    vibrar();
                    onTap!();
                  },
            child: Container(
              height: compacto ? 44 : 52,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: tipo == TipoBotao.primario && ativo
                  ? BoxDecoration(borderRadius: BorderRadius.circular(999), boxShadow: [BoxShadow(color: HH.prim.withAlpha(70), blurRadius: 16, offset: const Offset(0, 6))])
                  : null,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icone != null) ...[Icon(icone, color: fg, size: 20), const SizedBox(width: 8)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 16))),
              ]),
            ),
          ),
        ),
      )),
    );
  }
}

class TextLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color cor;
  const TextLink(this.label, {required this.onTap, this.cor = HH.primTexto});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: cor, fontWeight: FontWeight.w700, fontSize: 14)),
          ),
        ),
      );
}

/// Foto local (assets/images). Sem o arquivo, mostra um fundo com ícone.
class Foto extends StatelessWidget {
  final String asset;
  final double? width, height;
  final double raio;
  final IconData iconeVazio;
  final Color corVazio;
  final String? descricao;
  const Foto(this.asset, {super.key, this.width, this.height, this.raio = 0, this.iconeVazio = Icons.image_outlined, this.corVazio = HH.primClara, this.descricao});

  @override
  Widget build(BuildContext context) {
    final vazio = Container(
      width: width,
      height: height,
      color: corVazio,
      alignment: Alignment.center,
      child: Icon(iconeVazio, color: HH.primTexto.withAlpha(150), size: 32),
    );
    return Semantics(
      image: true,
      label: descricao,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(raio),
        child: imagem(asset, width: width, height: height, erro: vazio),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  final String? foto;
  final String iniciais;
  final double tamanho;
  final Color cor;
  final bool anel;
  const Avatar({this.foto, required this.iniciais, this.tamanho = 44, this.cor = HH.primClara, this.anel = false});

  factory Avatar.de(Parceira p, {double tamanho = 44, bool anel = false}) => Avatar(foto: p.foto, iniciais: p.iniciais, tamanho: tamanho, cor: p.cor, anel: anel);

  @override
  Widget build(BuildContext context) {
    final ini = Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(iniciais, style: TextStyle(fontWeight: FontWeight.w700, fontSize: tamanho * 0.34, color: HH.texto)),
    );
    final img = foto == null
        ? ini
        : ClipOval(child: imagem(foto!, width: tamanho, height: tamanho, erro: ini));
    if (!anel) return ExcludeSemantics(child: img);
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: HH.prim),
        child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white), child: img),
      ),
    );
  }
}

enum TipoTag { troca, venda, destaque, verificada, neutra }

class Tag extends StatelessWidget {
  final String texto;
  final TipoTag tipo;
  const Tag(this.texto, {this.tipo = TipoTag.troca});
  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (tipo) {
      case TipoTag.troca:
        bg = HH.primClara;
        fg = HH.primTexto;
        break;
      case TipoTag.venda:
        bg = HH.vendaClara;
        fg = HH.venda;
        break;
      case TipoTag.destaque:
        bg = HH.destaque;
        fg = HH.texto;
        break;
      case TipoTag.verificada:
        bg = HH.prim;
        fg = Colors.white;
        break;
      case TipoTag.neutra:
        bg = HH.fundo;
        fg = HH.suave;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(texto, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

/// Pontos de confiança: escudo + número (a estrela fica só para avaliações).
class SeloConfianca extends StatelessWidget {
  final int valor;
  final double tamanho;
  final Color cor;
  const SeloConfianca(this.valor, {this.tamanho = 12, this.cor = HH.texto});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'confiança $valor',
        child: ExcludeSemantics(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.shield_outlined, size: tamanho + 3, color: HH.venda),
            const SizedBox(width: 3),
            Text('$valor', style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w700, color: cor)),
          ]),
        ),
      );
}

class Verificada extends StatelessWidget {
  final double tamanho;
  const Verificada({this.tamanho = 20});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'verificada',
        child: Icon(Icons.verified_rounded, color: HH.azul, size: tamanho * 1.15),
      );
}

class Cartao extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? cor;
  final VoidCallback? onTap;
  final bool borda;
  final Color? corBorda;
  const Cartao({required this.child, this.padding = const EdgeInsets.all(16), this.cor, this.onTap, this.borda = true, this.corBorda});
  @override
  Widget build(BuildContext context) {
    final c = cor ?? HH.sup;
    return Material(
      color: c,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HH.raio),
        side: borda && c == HH.sup ? BorderSide(color: corBorda ?? HH.borda) : (corBorda != null ? BorderSide(color: corBorda!, width: 1.5) : BorderSide.none),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Cabeçalho com voltar, título e botão de ouvir a tela.
/// Se "Ler cada tela em voz alta" estiver ligado, lê sozinho ao abrir.
class Cabecalho extends StatefulWidget {
  final String titulo;
  final bool voltar;
  final bool centro;
  final String? leitura;
  final List<Widget> acoes;
  const Cabecalho(this.titulo, {this.voltar = true, this.centro = false, this.leitura, this.acoes = const []});
  @override
  State<Cabecalho> createState() => _CabecalhoState();
}

class _CabecalhoState extends State<Cabecalho> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final st = AppScope.read(context);
      final rota = ModalRoute.of(context);
      if (st.audio && st.lerTelas && (rota == null || rota.isCurrent)) Voz.falar(context, widget.leitura ?? widget.titulo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = AppScope.of(context).audio;
    final titleW = Text(widget.titulo, style: Theme.of(context).textTheme.titleLarge, overflow: TextOverflow.ellipsis);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(children: [
        if (widget.voltar) BotaoIcone(Icons.arrow_back_ios_new_rounded, rotulo: 'Voltar', onTap: () => Navigator.of(context).maybePop()) else if (widget.centro) const SizedBox(width: 44),
        if (widget.voltar) const SizedBox(width: 12),
        Expanded(child: Semantics(header: true, child: widget.centro ? Center(child: titleW) : titleW)),
        ...widget.acoes,
        if (audio) BotaoOuvir(widget.leitura ?? widget.titulo) else if (widget.centro && widget.acoes.isEmpty) const SizedBox(width: 44),
      ]),
    );
  }
}

class BotaoIcone extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;
  final Color cor;
  final Color fundo;
  const BotaoIcone(this.icone, {required this.rotulo, required this.onTap, this.cor = HH.texto, this.fundo = HH.sup});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: rotulo,
        child: Material(
          color: fundo,
          shape: const CircleBorder(side: BorderSide(color: HH.borda)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 44, height: 44, child: Icon(icone, size: 20, color: cor)),
          ),
        ),
      );
}

class Secao extends StatelessWidget {
  final String titulo;
  final String? acao;
  final VoidCallback? onAcao;
  const Secao(this.titulo, {this.acao, this.onAcao});
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Semantics(header: true, child: Text(titulo, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w700)))),
        if (acao != null) TextLink(acao!, onTap: onAcao ?? () {}),
      ]);
}

class Rotulo extends StatelessWidget {
  final String texto;
  const Rotulo(this.texto);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: HH.texto)),
      );
}

class Aviso extends StatelessWidget {
  final String texto;
  final IconData icone;
  final Color cor;
  final Color fundo;
  const Aviso(this.texto, {this.icone = Icons.info_outline, this.cor = HH.suave, this.fundo = HH.fundo});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(12)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icone, size: 18, color: cor),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: TextStyle(fontSize: 13, color: cor == HH.suave ? HH.suave : cor, height: 1.45))),
        ]),
      );
}

class Linha extends StatelessWidget {
  final String rotulo, valor;
  final Color? corValor;
  final bool ultima;
  final bool forte;
  const Linha(this.rotulo, this.valor, {this.corValor, this.ultima = false, this.forte = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: ultima ? null : const Border(bottom: BorderSide(color: HH.borda))),
        child: Row(children: [
          Expanded(child: Text(rotulo, style: TextStyle(fontSize: 14, color: forte ? HH.texto : HH.suave, fontWeight: forte ? FontWeight.w700 : FontWeight.w400))),
          Text(valor, style: TextStyle(fontSize: forte ? 16 : 14, fontWeight: FontWeight.w700, color: corValor ?? HH.texto)),
        ]),
      );
}

class Pilula extends StatelessWidget {
  final String texto;
  final bool ativa;
  final VoidCallback onTap;
  final IconData? icone;
  const Pilula(this.texto, {required this.ativa, required this.onTap, this.icone});
  @override
  Widget build(BuildContext context) => Semantics(
        selected: ativa,
        button: true,
        child: Material(
          color: ativa ? HH.prim : HH.sup,
          shape: StadiumBorder(side: BorderSide(color: ativa ? HH.prim : HH.borda)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icone != null) ...[Icon(icone, size: 16, color: ativa ? Colors.white : HH.texto), const SizedBox(width: 6)],
                Text(texto, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: ativa ? Colors.white : HH.texto)),
              ]),
            ),
          ),
        ),
      );
}

/// Opção selecionável em formato de pílula clara (ex.: "Kit de doces").
class Escolha extends StatelessWidget {
  final String texto;
  final bool ativa;
  final VoidCallback onTap;
  const Escolha(this.texto, {required this.ativa, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        selected: ativa,
        button: true,
        child: Material(
          color: ativa ? HH.primClara : HH.sup,
          shape: StadiumBorder(side: BorderSide(color: ativa ? HH.prim : HH.borda, width: ativa ? 1.5 : 1)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (ativa) ...[const Icon(Icons.check, size: 16, color: HH.primTexto), const SizedBox(width: 6)],
                Text(texto, style: TextStyle(fontSize: 13, fontWeight: ativa ? FontWeight.w700 : FontWeight.w500, color: ativa ? HH.primTexto : HH.texto)),
              ]),
            ),
          ),
        ),
      );
}

class Segmentado extends StatelessWidget {
  final List<String> opcoes;
  final int atual;
  final ValueChanged<int> onChange;
  const Segmentado({required this.opcoes, required this.atual, required this.onChange});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: HH.fundo, borderRadius: BorderRadius.circular(999), border: Border.all(color: HH.borda)),
        child: Row(children: [
          for (var i = 0; i < opcoes.length; i++)
            Expanded(
              child: Semantics(
                selected: i == atual,
                button: true,
                child: GestureDetector(
                  onTap: () => onChange(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == atual ? HH.sup : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: i == atual ? [BoxShadow(color: Colors.black.withAlpha(18), blurRadius: 8, offset: const Offset(0, 2))] : null,
                    ),
                    child: Text(opcoes[i], style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: i == atual ? HH.texto : HH.suave)),
                  ),
                ),
              ),
            ),
        ]),
      );
}

class IconeEstado extends StatelessWidget {
  final IconData icone;
  final Color cor, fundo;
  final double tamanho;
  const IconeEstado(this.icone, {this.cor = HH.primTexto, this.fundo = HH.primClara, this.tamanho = 88});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (_, v, c) => Transform.scale(scale: 0.4 + 0.6 * v, child: c),
        child: Container(
          width: tamanho,
          height: tamanho,
          decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
          child: Icon(icone, color: cor, size: tamanho * 0.42),
        ),
      );
}

class Passos extends StatelessWidget {
  final int atual, total;
  const Passos(this.atual, this.total);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(children: [
          BotaoIcone(Icons.arrow_back_ios_new_rounded, rotulo: 'Voltar', onTap: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              label: 'Passo $atual de $total',
              child: Row(children: [
                for (var i = 1; i <= total; i++) ...[
                  Expanded(child: Container(height: 5, decoration: BoxDecoration(color: i <= atual ? HH.prim : HH.borda, borderRadius: BorderRadius.circular(9)))),
                  if (i < total) const SizedBox(width: 6),
                ],
              ]),
            ),
          ),
          const SizedBox(width: 12),
          Text('$atual/$total', style: const TextStyle(color: HH.suave, fontSize: 13)),
        ]),
      );
}

/// Tela padrão: área segura + rolagem + rodapé fixo opcional.
class Tela extends StatelessWidget {
  final Widget? topo;
  final List<Widget> filhos;
  final Widget? rodape;
  final EdgeInsets padding;
  final Color fundo;
  final double espaco;
  const Tela({this.topo, required this.filhos, this.rodape, this.padding = const EdgeInsets.fromLTRB(24, 8, 24, 24), this.fundo = HH.sup, this.espaco = 16});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: fundo,
        body: SafeArea(
          child: Column(children: [
            if (topo != null) topo!,
            Expanded(
              child: ListView(
                padding: padding,
                children: [
                  for (var i = 0; i < filhos.length; i++) ...[Entrar(atraso: math.min(i, 8) * 45, child: filhos[i]), if (i < filhos.length - 1) SizedBox(height: espaco)],
                ],
              ),
            ),
            if (rodape != null) Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), child: rodape!),
          ]),
        ),
      );
}

void avisar(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}

/// Transição entre telas: aparece deslizando de leve e com fade.
Route<T> rota<T>(Widget tela) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => tela,
      transitionsBuilder: (_, anim, __, child) {
        final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: curva,
          child: SlideTransition(position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(curva), child: child),
        );
      },
    );

/// Mostra uma imagem do app (assets/...) ou uma foto enviada pela usuária (caminho no celular).
Widget imagem(String caminho, {double? width, double? height, required Widget erro}) {
  if (caminho.startsWith('/')) {
    return Image.file(File(caminho), width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => erro);
  }
  return Image.asset(caminho, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => erro);
}

/// Foto de perfil da usuária (a que ela enviou, ou a de exemplo).
class MeuAvatar extends StatelessWidget {
  final double tamanho;
  const MeuAvatar({this.tamanho = 44});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final ini = st.nome.trim().split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
    return Avatar(foto: st.fotoPerfil, iniciais: ini.isEmpty ? 'EU' : ini, tamanho: tamanho, cor: HH.rosaClaro);
  }
}

/// Abre a galeria ou a câmera e guarda a foto escolhida no celular.
class EscolherFoto {
  static Future<String?> abrir(BuildContext context, {String titulo = 'Adicionar foto'}) async {
    final origem = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: HH.borda, borderRadius: BorderRadius.circular(9)))),
            const SizedBox(height: 16),
            Text(titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _OpcaoFoto(Icons.photo_library_outlined, 'Escolher da galeria', () => Navigator.of(ctx).pop(ImageSource.gallery)),
            const SizedBox(height: 10),
            _OpcaoFoto(Icons.photo_camera_outlined, 'Tirar foto agora', () => Navigator.of(ctx).pop(ImageSource.camera)),
          ]),
        ),
      ),
    );
    if (origem == null) return null;
    try {
      final x = await ImagePicker().pickImage(source: origem, maxWidth: 1600, imageQuality: 85);
      if (x == null) return null;
      final pasta = Directory('${(await getApplicationDocumentsDirectory()).path}/fotos');
      if (!await pasta.exists()) await pasta.create(recursive: true);
      final destino = '${pasta.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(x.path).copy(destino);
      return destino;
    } catch (_) {
      if (context.mounted) avisar(context, 'Não foi possível abrir a foto. Confira a permissão do app.');
      return null;
    }
  }
}

class _OpcaoFoto extends StatelessWidget {
  final IconData icone;
  final String texto;
  final VoidCallback onTap;
  const _OpcaoFoto(this.icone, this.texto, this.onTap);
  @override
  Widget build(BuildContext context) => Cartao(
        onTap: onTap,
        child: Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(12)), child: Icon(icone, color: HH.primTexto)),
          const SizedBox(width: 14),
          Text(texto, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        ]),
      );
}

/// Área para enviar foto: mostra a foto escolhida ou um convite para adicionar.
class CampoFoto extends StatelessWidget {
  final String? foto;
  final double altura;
  final ValueChanged<String> onEscolher;
  final String texto;
  const CampoFoto({required this.foto, required this.onEscolher, this.altura = 160, this.texto = 'Adicionar foto do serviço'});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: foto == null ? texto : 'Trocar foto',
        child: GestureDetector(
          onTap: () async {
            final f = await EscolherFoto.abrir(context);
            if (f != null) onEscolher(f);
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: foto == null
                ? Container(
                    key: const ValueKey('vazio'),
                    height: altura,
                    decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(HH.raio), border: Border.all(color: HH.prim.withAlpha(90), width: 1.5)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.add_a_photo_outlined, color: HH.primTexto, size: 32),
                      const SizedBox(height: 8),
                      Text(texto, style: const TextStyle(color: HH.primTexto, fontWeight: FontWeight.w700)),
                      const Text('Galeria ou câmera', style: TextStyle(color: HH.suave, fontSize: 12)),
                    ]),
                  )
                : Stack(key: ValueKey(foto), children: [
                    Foto(foto!, height: altura, width: double.infinity, raio: HH.raio),
                    Positioned(
                      right: 10, bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: Colors.black.withAlpha(150), borderRadius: BorderRadius.circular(999)),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.edit_outlined, color: Colors.white, size: 16),
                          SizedBox(width: 6),
                          Text('Trocar foto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                        ]),
                      ),
                    ),
                  ]),
          ),
        ),
      );
}

/// Entrada suave (fade + subida) com atraso, para listas.
class Entrar extends StatelessWidget {
  final Widget child;
  final int atraso;
  const Entrar({required this.child, this.atraso = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 380 + atraso),
        curve: Interval(atraso / (380 + atraso), 1, curve: Curves.easeOutCubic),
        builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: c)),
        child: child,
      );
}

/// Aperto do botão (encolhe um pouco ao tocar).
class Apertar extends StatefulWidget {
  final Widget child;
  final bool ativo;
  const Apertar({required this.child, this.ativo = true});
  @override
  State<Apertar> createState() => _ApertarState();
}

class _ApertarState extends State<Apertar> {
  bool baixo = false;
  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: widget.ativo ? (_) => setState(() => baixo = true) : null,
        onPointerUp: (_) => setState(() => baixo = false),
        onPointerCancel: (_) => setState(() => baixo = false),
        child: AnimatedScale(scale: baixo ? 0.96 : 1, duration: const Duration(milliseconds: 110), child: widget.child),
      );
}

/// Confete caindo (comemoração).
class Confete extends StatefulWidget {
  const Confete();
  @override
  State<Confete> createState() => _ConfeteState();
}

class _ConfeteState extends State<Confete> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  final pecas = List.generate(46, (i) {
    final r = math.Random(i * 7 + 3);
    return [r.nextDouble(), r.nextDouble() * 0.4, 0.5 + r.nextDouble(), r.nextDouble() * 6, r.nextInt(4).toDouble()];
  });
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(animation: c, builder: (_, __) => CustomPaint(size: Size.infinite, painter: _ConfetePintor(c.value, pecas))),
      );
}

class _ConfetePintor extends CustomPainter {
  final double t;
  final List<List<double>> pecas;
  _ConfetePintor(this.t, this.pecas);
  static const cores = [HH.prim, HH.destaque, HH.venda, Color(0xFFB9AEFF)];
  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pecas) {
      final prog = ((t - p[1]) / (1 - p[1])).clamp(0.0, 1.0);
      if (prog <= 0) continue;
      final x = p[0] * size.width + math.sin(prog * 8 + p[3]) * 18;
      final y = -20 + prog * (size.height + 40) * p[2];
      final paint = Paint()..color = cores[p[4].toInt()].withAlpha(((1 - prog * 0.6) * 255).round());
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(prog * 10 + p[3]);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -7, 8, 14), const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfetePintor old) => old.t != t;
}

void vibrar() => HapticFeedback.lightImpact();
