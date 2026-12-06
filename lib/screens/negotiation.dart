import 'package:flutter/material.dart';

import '../data.dart';
import '../rules.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';
import 'home.dart';
import 'safety.dart';

// 25 · Negócios
class Negocios extends StatefulWidget {
  const Negocios({super.key});
  @override
  State<Negocios> createState() => _NegociosState();
}

class _NegociosState extends State<Negocios> {
  int aba = 0;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final recebidas = st.propostas.where((p) => p.recebida && p.status == StatusProposta.aguardando).toList();
    final enviadas = st.propostas.where((p) => !p.recebida && p.status == StatusProposta.aguardando).toList();
    final emConversa = st.conversas.where((c) => !c.confirmada).toList();
    final confirmadas = st.conversas.where((c) => c.confirmada).toList();
    return SafeArea(
      child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        const Cabecalho('Negócios', voltar: false, centro: true),
        const Padding(padding: EdgeInsets.fromLTRB(24, 4, 24, 8), child: Text('Parceiras recentes', style: TextStyle(color: HH.suave, fontSize: 13))),
        SizedBox(
          height: 88,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            scrollDirection: Axis.horizontal,
            itemCount: Dados.parceiras.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final p = Dados.parceiras[i];
              final ativa = st.conversas.any((c) => c.parceiraId == p.id && !c.confirmada) || recebidas.any((r) => r.parceiraId == p.id);
              return Semantics(
                button: true,
                label: 'Perfil de ${p.nome}',
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(rota(PerfilParceira(p))),
                  child: Column(children: [
                    Avatar.de(p, tamanho: 56, anel: ativa),
                    const SizedBox(height: 6),
                    Text(p.primeiroNome, style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Segmentado(opcoes: const ['Em conversa', 'Confirmados'], atual: aba, onChange: (i) => setState(() => aba = i))),
        const SizedBox(height: 8),
        if (aba == 0) ...[
          for (final p in recebidas)
            _ItemNegocio(
              parceira: Dados.parceira(p.parceiraId),
              titulo: p.recebo,
              sub: 'Enviou uma proposta para você',
              subCor: HH.primTexto,
              tag: const Tag('Nova', tipo: TipoTag.troca),
              onTap: () => Navigator.of(context).push(rota(PropostaRecebida(p))),
            ),
          for (final p in enviadas)
            _ItemNegocio(
              parceira: Dados.parceira(p.parceiraId),
              titulo: p.recebo,
              sub: 'Proposta enviada · aguardando resposta',
              tag: const Tag('Aguardando', tipo: TipoTag.neutra),
              onTap: () => Navigator.of(context).push(rota(Aguardando(p))),
            ),
          for (final c in emConversa)
            _ItemNegocio(
              parceira: Dados.parceira(c.parceiraId),
              titulo: c.titulo.replaceFirst('Troca: ', '').replaceFirst('Venda: ', ''),
              sub: c.ultima,
              tag: c.titulo.startsWith('Venda') ? const Tag('R\$ 180', tipo: TipoTag.venda) : const Tag('Troca'),
              onTap: () => Navigator.of(context).push(rota(ConversaTela(c))),
            ),
          if (recebidas.isEmpty && enviadas.isEmpty && emConversa.isEmpty)
            const Padding(padding: EdgeInsets.all(32), child: Text('Nenhuma conversa aberta. Explore parceiras e mande uma proposta.', textAlign: TextAlign.center, style: TextStyle(color: HH.suave))),
        ] else ...[
          for (final c in confirmadas)
            _ItemNegocio(
              parceira: Dados.parceira(c.parceiraId),
              titulo: c.titulo.replaceFirst('Troca: ', ''),
              sub: 'Código ${c.codigo}${c.avaliada ? ' · avaliada' : ''}',
              tag: const Tag('✓ Combinado', tipo: TipoTag.venda),
              onTap: () => Navigator.of(context).push(rota(ConversaTela(c))),
            ),
        ],
      ]),
    );
  }
}

class _ItemNegocio extends StatelessWidget {
  final Parceira parceira;
  final String titulo, sub;
  final Color subCor;
  final Widget tag;
  final VoidCallback onTap;
  const _ItemNegocio({required this.parceira, required this.titulo, required this.sub, required this.tag, required this.onTap, this.subCor = HH.suave});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: HH.borda))),
          child: Row(children: [
            Avatar.de(parceira, tamanho: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(parceira.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: subCor, fontWeight: subCor == HH.suave ? FontWeight.w400 : FontWeight.w600)),
              ]),
            ),
            const SizedBox(width: 8),
            tag,
          ]),
        ),
      );
}

// 06 · Negociação com código (conversa)
class ConversaTela extends StatefulWidget {
  final Conversa c;
  const ConversaTela(this.c, {super.key});
  @override
  State<ConversaTela> createState() => _ConversaTelaState();
}

class _ConversaTelaState extends State<ConversaTela> {
  final msg = TextEditingController();
  final foco = FocusNode();

  @override
  void initState() {
    super.initState();
    foco.addListener(() => setState(() {}));
  }

  void _enviar() {
    final t = msg.text.trim();
    if (t.isEmpty) return;
    AppScope.read(context).enviarMensagem(widget.c, t);
    msg.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = widget.c;
    final p = Dados.parceira(c.parceiraId);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(children: [
              BotaoIcone(Icons.arrow_back_ios_new_rounded, rotulo: 'Voltar', onTap: () => Navigator.of(context).pop()),
              const SizedBox(width: 12),
              GestureDetector(onTap: () => Navigator.of(context).push(rota(PerfilParceira(p))), child: Avatar.de(p, tamanho: 44)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Row(children: [
                    Flexible(child: Text('${p.negocio} · ', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: HH.suave))),
                    SeloConfianca(p.confianca, cor: HH.suave),
                  ]),
                ]),
              ),
              BotaoIcone(Icons.flag_outlined, rotulo: 'Denunciar', onTap: () => Navigator.of(context).push(rota(Denunciar(p)))),
              const SizedBox(width: 8),
              BotaoIcone(Icons.volume_up_outlined, rotulo: 'Ouvir a conversa', onTap: () => Voz.falar(context, c.mensagens.map((m) => '${m.minha ? 'Você' : p.primeiroNome}: ${m.texto}').join('. '))),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), children: [
              Cartao(
                cor: HH.primClara,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 6),
                  const Text('✓ Horas reservadas na sua semana', style: TextStyle(color: HH.venda, fontWeight: FontWeight.w700, fontSize: 13)),
                  if (c.codigo.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                        child: Text(c.codigo, style: const TextStyle(color: HH.primTexto, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5)),
                      ),
                      const SizedBox(width: 10),
                      const Text('código do combinado', style: TextStyle(fontSize: 12, color: HH.suave)),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: 16),
              for (final m in c.mensagens)
                Entrar(child: Align(
                  alignment: m.minha ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.minha ? HH.prim : HH.fundo,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(m.minha ? 18 : 4), bottomRight: Radius.circular(m.minha ? 4 : 18),
                      ),
                    ),
                    child: Text(m.texto, style: TextStyle(color: m.minha ? Colors.white : HH.texto, fontSize: 15, height: 1.4)),
                  ),
                )),
              if (c.confirmada) ...[
                const SizedBox(height: 8),
                const Text('✓ As duas confirmaram. Qualquer pessoa pode conferir o código na Central de segurança.', textAlign: TextAlign.center, style: TextStyle(color: HH.venda, fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                if (!c.avaliada)
                  TextLink('Deixe uma avaliação: quem avalia costuma ser avaliada de volta.', cor: HH.suave, onTap: () => Navigator.of(context).push(rota(AvaliarCombinado(c)))),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: msg,
                  focusNode: foco,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _enviar(),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Escreva uma mensagem',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: HH.borda)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: HH.borda)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: HH.prim, width: 2)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Enviar mensagem',
                child: Material(
                  color: msg.text.trim().isEmpty ? HH.primClara : HH.prim,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _enviar,
                    child: SizedBox(width: 52, height: 52, child: Icon(Icons.send_rounded, color: msg.text.trim().isEmpty ? HH.primTexto : Colors.white)),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
            child: c.confirmada
                ? Container(
                    height: 52, alignment: Alignment.center,
                    decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(999)),
                    child: const Text('✓ Combinado confirmado pelas duas', style: TextStyle(color: HH.primTexto, fontWeight: FontWeight.w700, fontSize: 16)),
                  )
                : HButton('Confirmar combinado', onTap: () {
                    st.confirmarCombinado(c);
                    setState(() {});
                    avisar(context, 'Combinado confirmado! Código ${c.codigo}.');
                  }),
          ),
        ]),
      ),
    );
  }
}

// 34 · Enviar proposta (com digitação)
class EnviarProposta extends StatefulWidget {
  final Parceira p;
  final Oferta o;
  const EnviarProposta(this.p, this.o, {super.key});
  @override
  State<EnviarProposta> createState() => _EnviarPropostaState();
}

class _EnviarPropostaState extends State<EnviarProposta> {
  int escolha = 0;
  late final msg = TextEditingController(text: '');
  static const limite = 200;

  @override
  Widget build(BuildContext context) {
    final p = widget.p, o = widget.o;
    final opcoes = ['Kit de doces · ${reaisCurto(o.valor)}', 'Pagar em dinheiro', 'Troca + diferença'];
    final calc = Regras.calcularVenda(o.valor);
    return Tela(
      topo: Cabecalho('Proposta para ${p.primeiroNome}'),
      filhos: [
        Cartao(
          padding: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Foto(o.foto, height: 132, descricao: o.titulo),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Avatar.de(p, tamanho: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(o.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    Text('${p.nome} · vale ${reaisCurto(o.valor)}', style: const TextStyle(fontSize: 13, color: HH.suave)),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
        const Rotulo('O que você oferece em troca'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < opcoes.length; i++) Escolha(opcoes[i], ativa: escolha == i, onTap: () => setState(() => escolha = i)),
        ]),
        if (escolha == 1)
          Aviso('Pagando pelo app, o dinheiro fica guardado 7 dias. ${p.primeiroNome} recebe ${reais(calc.recebe)} e ${reais(calc.ongs)} da taxa vão para ONGs.', icone: Icons.shield_outlined, cor: HH.venda, fundo: HH.vendaClara),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo('Mensagem para a ${p.primeiroNome}'),
          TextField(
            controller: msg,
            maxLines: 3,
            minLines: 2,
            maxLength: limite,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: 'Oi, ${p.primeiroNome}! Faço o kit de doces para a inauguração e entrego no sábado', counterText: ''),
          ),
          const SizedBox(height: 6),
          Row(children: [
            const Expanded(child: Text('Seja direta: o que, quando e onde', style: TextStyle(fontSize: 12, color: HH.suave))),
            Text('${msg.text.length}/$limite', style: const TextStyle(fontSize: 12, color: HH.suave)),
          ]),
        ]),
        Aviso('Nada é cobrado agora. Se a ${p.primeiroNome} aceitar, as horas da troca entram na sua semana.'),
      ],
      rodape: HButton('Enviar proposta', onTap: msg.text.trim().length >= 5
          ? () {
              final st = AppScope.read(context);
              final prop = st.enviarProposta(
                parceiraId: p.id,
                ofereco: escolha == 0 ? 'Kit de doces' : (escolha == 1 ? 'Pagamento de ${reaisCurto(o.valor)}' : 'Troca + diferença'),
                recebo: o.titulo,
                valor: o.valor,
                mensagem: msg.text.trim(),
              );
              Navigator.of(context).pushReplacement(rota(Aguardando(prop)));
            }
          : null),
    );
  }
}

// 35 · Proposta enviada (aguardando)
class Aguardando extends StatelessWidget {
  final Proposta prop;
  const Aguardando(this.prop, {super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = Dados.parceira(prop.parceiraId);
    return Tela(
      topo: const Cabecalho('Proposta enviada'),
      filhos: [
        const SizedBox(height: 8),
        const Center(child: IconeEstado(Icons.schedule_rounded, tamanho: 80)),
        Text('Aguardando a ${p.primeiroNome}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
        Text('Ela costuma responder em até 2 horas. Você recebe um aviso assim que ela responder.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        Cartao(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            Linha('Você oferece', prop.ofereco),
            Linha('Você recebe', prop.recebo.length > 22 ? '${prop.recebo.substring(0, 22)}…' : prop.recebo),
            Linha('Valor estimado', reaisCurto(prop.valor)),
            const Linha('Status', 'Aguardando', corValor: HH.primTexto, ultima: true),
          ]),
        ),
        const Text('PARA A BANCA · VER AS DUAS RESPOSTAS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: HH.suave, letterSpacing: 0.6)),
      ],
      rodape: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HButton('Ver: ${p.primeiroNome} aceitou', onTap: () {
          final c = st.propostaAceitaPelaParceira(prop, p.primeiroNome);
          Navigator.of(context).pushReplacement(rota(Comemoracao(p, c)));
        }),
        const SizedBox(height: 10),
        HButton('Ver: ${p.primeiroNome} recusou', tipo: TipoBotao.contorno, onTap: () {
          st.propostaRecusadaPelaParceira(prop);
          Navigator.of(context).pushReplacement(rota(PropostaRecusada(prop)));
        }),
        TextLink('Cancelar proposta', onTap: () {
          st.cancelarProposta(prop);
          Navigator.of(context).pop();
          avisar(context, 'Proposta cancelada.');
        }),
      ]),
    );
  }
}

// 12 · Comemoração (negociação iniciada)
class Comemoracao extends StatelessWidget {
  final Parceira p;
  final Conversa c;
  const Comemoracao(this.p, this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HH.texto.withAlpha(235),
      body: Stack(children: [
        Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (_, v, filho) => Transform.scale(scale: 0.7 + 0.3 * v, child: Opacity(opacity: v.clamp(0.0, 1.0), child: filho)),
            child: Container(
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 16),
            decoration: BoxDecoration(color: HH.sup, borderRadius: BorderRadius.circular(28)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                MeuAvatar(tamanho: 64),
                const SizedBox(width: 8),
                const IconeEstado(Icons.handshake_outlined, tamanho: 56),
                const SizedBox(width: 8),
                Avatar.de(p, tamanho: 64),
              ]),
              const SizedBox(height: 18),
              Text('Negociação iniciada!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: HH.primTexto, fontSize: 26)),
              const SizedBox(height: 8),
              Text('Você e ${p.primeiroNome} podem trocar. A troca cabe na sua semana.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HH.suave)),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: HButton('Abrir conversa', onTap: () => Navigator.of(context).pushReplacement(rota(ConversaTela(c))))),
              TextLink('Continuar explorando', onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                Shell.irPara(context, 1);
              }),
            ]),
          ),
        ),
        ),
      ),
        const Positioned.fill(child: Confete()),
      ]),
    );
  }
}

// 36 · Proposta recusada (lado de quem enviou)
class PropostaRecusada extends StatelessWidget {
  final Proposta prop;
  const PropostaRecusada(this.prop, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Dados.parceira(prop.parceiraId);
    final parecidas = Dados.parceiras.where((x) => x.id != p.id && x.id != 'elis').take(2).toList();
    return Tela(
      topo: Cabecalho('Resposta da ${p.primeiroNome}'),
      filhos: [
        const SizedBox(height: 8),
        const Center(child: IconeEstado(Icons.event_busy_outlined, cor: HH.suave, fundo: HH.fundo, tamanho: 80)),
        Text('A ${p.primeiroNome} não pode agora', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
        Text('Ela está com a agenda cheia nesta semana. Uma recusa não tira seus pontos de confiança.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        Cartao(
          cor: HH.fundo,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Mensagem da ${p.primeiroNome}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HH.suave)),
            const SizedBox(height: 6),
            Text('"${prop.resposta}"', style: const TextStyle(fontSize: 15, height: 1.45)),
          ]),
        ),
        const Secao('Parceiras que fazem parecido'),
        for (final x in parecidas)
          Cartao(
            padding: const EdgeInsets.all(12),
            onTap: () => Navigator.of(context).push(rota(PerfilParceira(x))),
            child: Row(children: [
              Avatar.de(x, tamanho: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(x.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${x.area} · ${x.resposta}', style: const TextStyle(fontSize: 13, color: HH.suave)),
                ]),
              ),
              const Icon(Icons.chevron_right, color: HH.suave),
            ]),
          ),
      ],
      rodape: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HButton('Ver outras parceiras', onTap: () {
          Navigator.of(context).popUntil((r) => r.isFirst);
          Shell.irPara(context, 1);
        }),
        TextLink('Fazer nova proposta para depois do dia 20', onTap: () {
          final o = Dados.ofertas.firstWhere((x) => x.parceiraId == p.id);
          Navigator.of(context).pushReplacement(rota(EnviarProposta(p, o)));
        }),
      ]),
    );
  }
}

// 37 · Proposta recebida (aceitar ou recusar)
class PropostaRecebida extends StatelessWidget {
  final Proposta prop;
  const PropostaRecebida(this.prop, {super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = Dados.parceira(prop.parceiraId);
    final o = Dados.ofertas.firstWhere((x) => x.parceiraId == p.id);
    return Tela(
      topo: Cabecalho('Proposta recebida', leitura: 'Proposta recebida de ${p.nome}. ${prop.mensagem}. Ela oferece ${prop.recebo} e pede ${prop.ofereco}. Valor estimado ${reaisCurto(prop.valor)}. Quando: ${prop.quando}.'),
      filhos: [
        Cartao(
          padding: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Foto(o.foto, height: 120, descricao: o.titulo),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Avatar.de(p, tamanho: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    Text('${p.area} · verificada · ${p.combinados} combinados', style: const TextStyle(fontSize: 13, color: HH.suave)),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
        Cartao(cor: HH.fundo, child: Text('"${prop.mensagem}"', style: const TextStyle(fontSize: 15, height: 1.45))),
        Cartao(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            Linha('${p.primeiroNome} oferece', prop.recebo),
            Linha('${p.primeiroNome} pede', prop.ofereco),
            Linha('Valor estimado', reaisCurto(prop.valor)),
            Linha('Quando', prop.quando, ultima: true),
          ]),
        ),
      ],
      rodape: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: HButton('Recusar', tipo: TipoBotao.contorno, onTap: () => Navigator.of(context).push(rota(RecusarMotivo(prop))))),
          const SizedBox(width: 12),
          Expanded(child: HButton('Aceitar', onTap: () {
            final c = st.aceitarRecebida(prop);
            Navigator.of(context).pushReplacement(rota(PropostaAceita(prop, c)));
          })),
        ]),
        TextLink('Sugerir outra troca', onTap: () => Navigator.of(context).push(rota(EnviarProposta(p, o)))),
      ]),
    );
  }
}

// 38 · Proposta aceita
class PropostaAceita extends StatelessWidget {
  final Proposta prop;
  final Conversa c;
  const PropostaAceita(this.prop, this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Dados.parceira(prop.parceiraId);
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Confete()),
        SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(alignment: Alignment.centerRight, child: BotaoIcone(Icons.volume_up_outlined, rotulo: 'Ouvir esta tela', onTap: () => Voz.falar(context, 'Proposta aceita. A ${p.primeiroNome} já foi avisada. Código do combinado: ${prop.codigo.split('').join(' ')}.'))),
            const Spacer(),
            const Center(child: IconeEstado(Icons.check_rounded, cor: HH.venda, fundo: HH.vendaClara, tamanho: 96)),
            const SizedBox(height: 16),
            Text('Proposta aceita', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('A ${p.primeiroNome} já foi avisada. Este código protege as duas: confiram juntas no dia da troca.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HH.suave)),
            const SizedBox(height: 20),
            Cartao(
              cor: HH.primClara,
              child: Column(children: [
                Text(prop.codigo, style: const TextStyle(color: HH.primTexto, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 3)),
                const SizedBox(height: 4),
                const Text('código do combinado', style: TextStyle(fontSize: 12, color: HH.suave)),
              ]),
            ),
            const SizedBox(height: 16),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.shield_outlined, color: HH.venda, size: 18),
              SizedBox(width: 8),
              Text('Horas reservadas na sua semana', style: TextStyle(color: HH.venda, fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
            const Spacer(),
            HButton('Abrir conversa', onTap: () => Navigator.of(context).pushReplacement(rota(ConversaTela(c)))),
            const SizedBox(height: 10),
            HButton('Voltar para Negócios', tipo: TipoBotao.contorno, onTap: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              Shell.irPara(context, 3);
            }),
          ]),
        ),
      ),
      ]),
    );
  }
}

// 39 · Recusar com motivo
class RecusarMotivo extends StatefulWidget {
  final Proposta prop;
  const RecusarMotivo(this.prop, {super.key});
  @override
  State<RecusarMotivo> createState() => _RecusarMotivoState();
}

class _RecusarMotivoState extends State<RecusarMotivo> {
  static const motivos = ['Minha agenda está cheia', 'O valor não fecha para mim', 'Não trabalho com esse tipo de troca', 'Outro motivo'];
  String? motivo;
  final msg = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final p = Dados.parceira(widget.prop.parceiraId);
    return Tela(
      topo: const Cabecalho('Recusar proposta'),
      espaco: 12,
      filhos: [
        Text('Contar o motivo ajuda a ${p.primeiroNome} a fazer uma proposta melhor. Ninguém perde pontos.', style: Theme.of(context).textTheme.bodyMedium),
        for (final m in motivos)
          Semantics(
            selected: motivo == m,
            child: Cartao(
              cor: motivo == m ? HH.primClara : HH.sup,
              corBorda: motivo == m ? HH.prim : null,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () => setState(() => motivo = m),
              child: Row(children: [
                Icon(motivo == m ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: motivo == m ? HH.prim : HH.suave),
                const SizedBox(width: 12),
                Expanded(child: Text(m, style: TextStyle(fontSize: 15, fontWeight: motivo == m ? FontWeight.w700 : FontWeight.w400))),
              ]),
            ),
          ),
        const SizedBox(height: 4),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo('Mensagem para a ${p.primeiroNome} (opcional)'),
          TextField(controller: msg, maxLines: 3, minLines: 2, decoration: const InputDecoration(hintText: 'Obrigada pelo convite! Depois do dia 20 consigo, pode me chamar?')),
        ]),
      ],
      rodape: HButton('Enviar recusa', tipo: TipoBotao.escuro, onTap: motivo == null
          ? null
          : () {
              AppScope.read(context).recusarRecebida(widget.prop, motivo!, msg.text.trim());
              Navigator.of(context).pushAndRemoveUntil(rota(RecusaEnviada(p)), (r) => r.isFirst);
            }),
    );
  }
}

// 40 · Recusa enviada
class RecusaEnviada extends StatelessWidget {
  final Parceira p;
  const RecusaEnviada(this.p, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Spacer(),
              const Center(child: IconeEstado(Icons.favorite_border_rounded, tamanho: 96)),
              const SizedBox(height: 16),
              Text('Recusa enviada com cuidado', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('A ${p.primeiroNome} recebeu seu motivo e sua mensagem. A porta fica aberta para uma nova proposta.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HH.suave)),
              const Spacer(),
              HButton('Voltar para Negócios', onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                Shell.irPara(context, 3);
              }),
              const SizedBox(height: 10),
              HButton('Explorar parceiras', tipo: TipoBotao.contorno, onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                Shell.irPara(context, 1);
              }),
            ]),
          ),
        ),
      );
}

// 29 · Avaliar combinado
class AvaliarCombinado extends StatefulWidget {
  final Conversa c;
  const AvaliarCombinado(this.c, {super.key});
  @override
  State<AvaliarCombinado> createState() => _AvaliarCombinadoState();
}

class _AvaliarCombinadoState extends State<AvaliarCombinado> {
  int estrelas = 4;
  final Set<String> marcas = {'Pontual', 'Caprichosa', 'Combinou direitinho'};
  final txt = TextEditingController(text: 'Aventais lindos, entregues no sábado como combinamos. Recomendo!');
  static const textos = ['', 'Ruim', 'Regular', 'Bom', 'Muito bom', 'Excelente'];

  @override
  Widget build(BuildContext context) {
    final p = Dados.parceira(widget.c.parceiraId);
    return Tela(
      topo: const Cabecalho('Avaliar combinado'),
      filhos: [
        Center(child: Avatar.de(p, tamanho: 72)),
        Text('Como foi com ${p.nome}?', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        Text('${widget.c.titulo.split('(').first.trim()} · combinado ${widget.c.codigo}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              tooltip: '$i estrelas',
              iconSize: 40,
              onPressed: () => setState(() => estrelas = i),
              icon: Icon(i <= estrelas ? Icons.star_rounded : Icons.star_outline_rounded, color: HH.destaque),
            ),
        ]),
        Text('$estrelas de 5 · ${textos[estrelas]}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
        const Rotulo('O que ela fez bem?'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in ['Pontual', 'Caprichosa', 'Combinou direitinho', 'Boa conversa', 'Preço justo'])
            Escolha(m, ativa: marcas.contains(m), onTap: () => setState(() => marcas.contains(m) ? marcas.remove(m) : marcas.add(m))),
        ]),
        TextField(controller: txt, maxLines: 3, minLines: 2),
        const Aviso('Só quem fechou o combinado pelo app pode avaliar. Assim as estrelas são de verdade.', icone: Icons.verified_outlined),
      ],
      rodape: HButton('Enviar avaliação', onTap: () {
        final st = AppScope.read(context);
        widget.c.avaliada = true;
        st.salvar();
        Navigator.of(context).pop();
        avisar(context, 'Avaliação enviada. Obrigada!');
      }),
    );
  }
}
