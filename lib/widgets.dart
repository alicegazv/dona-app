import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'data.dart';
import 'state.dart';
import 'theme.dart';

/// Leitura em voz alta (acessibilidade).
class Voz {
  static final FlutterTts _tts = FlutterTts();
  static bool _pronta = false;

  static Future<void> falar(BuildContext context, String texto) async {
    final st = AppScope.read(context);
    if (!_pronta) {
      await _tts.setLanguage('pt-BR');
      _pronta = true;
    }
    await _tts.setSpeechRate([0.35, 0.5, 0.65][st.velocidade]);
    await _tts.stop();
    await _tts.speak(texto);
  }

  static Future<void> parar() => _tts.stop();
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
      child: Opacity(
        opacity: ativo ? 1 : 0.4,
        child: Material(
          color: bg,
          shape: StadiumBorder(side: borda),
          elevation: tipo == TipoBotao.primario && ativo ? 0 : 0,
          shadowColor: HH.prim.withAlpha(90),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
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
      ),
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
  const Foto(this.asset, {this.width, this.height, this.raio = 0, this.iconeVazio = Icons.image_outlined, this.corVazio = HH.primClara, this.descricao});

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
        child: Image.asset(asset, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => vazio),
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
        : ClipOval(child: Image.asset(foto!, width: tamanho, height: tamanho, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ini));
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

class Verificada extends StatelessWidget {
  final double tamanho;
  const Verificada({this.tamanho = 20});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'verificada',
        child: Container(
          width: tamanho + 8,
          height: tamanho,
          decoration: BoxDecoration(color: HH.prim, borderRadius: BorderRadius.circular(8)),
          child: Icon(Icons.check, color: Colors.white, size: tamanho * 0.75),
        ),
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
      if (st.lerTelas && (rota == null || rota.isCurrent)) Voz.falar(context, widget.leitura ?? widget.titulo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final titleW = Text(widget.titulo, style: Theme.of(context).textTheme.titleLarge, overflow: TextOverflow.ellipsis);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(children: [
        if (widget.voltar) BotaoIcone(Icons.arrow_back_ios_new_rounded, rotulo: 'Voltar', onTap: () => Navigator.of(context).maybePop()) else if (widget.centro) const SizedBox(width: 44),
        if (widget.voltar) const SizedBox(width: 12),
        Expanded(child: Semantics(header: true, child: widget.centro ? Center(child: titleW) : titleW)),
        ...widget.acoes,
        BotaoIcone(Icons.volume_up_outlined, rotulo: 'Ouvir esta tela', onTap: () => Voz.falar(context, widget.leitura ?? widget.titulo)),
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
  Widget build(BuildContext context) => Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
        child: Icon(icone, color: cor, size: tamanho * 0.42),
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
                  for (var i = 0; i < filhos.length; i++) ...[filhos[i], if (i < filhos.length - 1) SizedBox(height: espaco)],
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

Route<T> rota<T>(Widget tela) => MaterialPageRoute<T>(builder: (_) => tela);
