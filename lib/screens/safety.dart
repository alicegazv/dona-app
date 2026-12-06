import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'business.dart';

// 18 · Central de segurança
class CentralSeguranca extends StatefulWidget {
  const CentralSeguranca({super.key});
  @override
  State<CentralSeguranca> createState() => _CentralSegurancaState();
}

class _CentralSegurancaState extends State<CentralSeguranca> {
  final codigo = TextEditingController(text: '');
  String? resultado;
  bool? valido;

  void _verificar() {
    final st = AppScope.read(context);
    final c = codigo.text.trim().toUpperCase();
    if (c.startsWith('PC-')) {
      setState(() {
        valido = c == st.codigoPassaporte && st.ensaioConcluido;
        resultado = valido! ? '${st.nome} (${st.negocio}) · passaporte de crédito verdadeiro, emitido pela Dona.' : 'Não encontramos esse passaporte. Não feche negócio.';
      });
      return;
    }
    Conversa? achou;
    for (final x in st.conversas) {
      if (x.codigo.toUpperCase() == c && c.isNotEmpty) achou = x;
    }
    setState(() {
      valido = achou != null;
      if (achou != null) {
        final p = Dados.parceira(achou.parceiraId);
        resultado = '${st.nome} (${st.negocio}) e ${p.nome} (${p.negocio}) · ${achou.titulo.split('(').first.trim()} · ${achou.confirmada ? 'confirmado pelas duas' : 'aguardando confirmação'}';
      } else {
        resultado = 'Código não encontrado. Não pague nem entregue antes de confirmar no app.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Tela(
      topo: const Cabecalho('Segurança'),
      filhos: [
        Text('Verificar um código', style: Theme.of(context).textTheme.titleLarge),
        Text('Confira um combinado (DN-...) antes de pagar, ou um passaporte de crédito (PC-...).', style: Theme.of(context).textTheme.bodyMedium),
        Row(children: [
          Expanded(child: TextField(controller: codigo, textCapitalization: TextCapitalization.characters, onSubmitted: (_) => _verificar(), decoration: const InputDecoration(hintText: 'DN-XXXX'))),
          const SizedBox(width: 10),
          SizedBox(width: 120, child: HButton('Verificar', compacto: true, onTap: _verificar)),
        ]),
        if (resultado != null)
          Aviso(resultado!, icone: valido! ? Icons.verified_outlined : Icons.error_outline, cor: valido! ? HH.venda : HH.erro, fundo: valido! ? HH.vendaClara : HH.primClara),
        const Secao('Antes de fechar, confira'),
        for (final t in const [
          'Tem o selo ✓ de vínculo institucional',
          'Tem 70 pontos de confiabilidade ou mais',
          'O combinado está no app, com código DN',
          'Pague pelo app: o dinheiro fica guardado 7 dias e você pode desistir (Código de Defesa do Consumidor, art. 49)',
          'Desconfie de pressa e preço bom demais',
        ])
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.check_circle, color: HH.venda, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 14, height: 1.4))),
          ]),
        const Secao('Denúncias'),
        Cartao(
          cor: HH.fundo,
          child: Text(
            st.denuncias.isEmpty
                ? 'Você não tem denúncias. Para denunciar, toque na bandeira no perfil ou na conversa.'
                : 'Você fez ${st.denuncias.length} ${st.denuncias.length == 1 ? 'denúncia' : 'denúncias'}, em análise pela instituição parceira. Para denunciar, toque na bandeira no perfil ou na conversa.',
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ),
        HButton('Fazer o mini-curso Segurança Digital', tipo: TipoBotao.secundario, icone: Icons.shield_outlined, onTap: () => Navigator.of(context).push(rota(const MiniCursoSeguranca()))),
      ],
    );
  }
}

// 19 · Denunciar
class Denunciar extends StatefulWidget {
  final Parceira p;
  const Denunciar(this.p, {super.key});
  @override
  State<Denunciar> createState() => _DenunciarState();
}

class _DenunciarState extends State<Denunciar> {
  final Set<String> motivos = {};
  final det = TextEditingController();
  static const lista = ['Pediu pagamento total adiantado', 'Não entregou o combinado', 'Pediu senha, documento ou cartão', 'Perfil ou empresa parece falso', 'Desrespeito ou assédio'];

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Cabecalho('Denunciar'),
      espaco: 12,
      filhos: [
        Text('Denunciar ${widget.p.nome}', style: Theme.of(context).textTheme.titleLarge),
        const Aviso('Sua denúncia é sigilosa. A instituição parceira analisa e pode retirar o selo ou suspender a conta.', icone: Icons.lock_outline),
        for (final m in lista)
          CheckboxListTile(
            value: motivos.contains(m),
            activeColor: HH.prim,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(m, style: const TextStyle(fontSize: 15)),
            onChanged: (v) => setState(() => v == true ? motivos.add(m) : motivos.remove(m)),
          ),
        const Rotulo('Detalhes (opcional)'),
        TextField(controller: det, maxLines: 3, minLines: 2, decoration: const InputDecoration(hintText: 'Conte o que aconteceu')),
      ],
      rodape: HButton('Enviar denúncia', tipo: TipoBotao.escuro, onTap: motivos.isEmpty
          ? null
          : () {
              final st = AppScope.read(context);
              st.denuncias.add(widget.p.id);
              st.salvar();
              Navigator.of(context).pushReplacement(rota(const CentralSeguranca()));
              avisar(context, 'Denúncia enviada com sigilo. Obrigada por proteger a rede.');
            }),
    );
  }
}

// 31 · Mini-curso Segurança Digital (5 perguntas, 4 acertos ganham o selo)
class MiniCursoSeguranca extends StatefulWidget {
  const MiniCursoSeguranca({super.key});
  @override
  State<MiniCursoSeguranca> createState() => _MiniCursoSegurancaState();
}

class _MiniCursoSegurancaState extends State<MiniCursoSeguranca> {
  static const perguntas = [
    ['Uma cliente manda o print de um Pix, mas o dinheiro não aparece na sua conta. O que você faz?', ['Entrego, o print já prova o pagamento', 'Confiro no app do banco antes de entregar', 'Peço para ela mandar outro print'], 1, 'Comprovante falso é um golpe comum. Só vale o dinheiro que aparece na sua conta.'],
    ['Qual é a senha mais segura?', ['Minha data de nascimento', 'Nome do filho + 123', 'Uma frase longa só minha, diferente em cada app'], 2, 'Dados pessoais são fáceis de adivinhar, e repetir a senha espalha o risco.'],
    ['Chegou no WhatsApp um link "atualize seu cadastro do banco". O que fazer?', ['Não clico e falo com o banco pelo app oficial', 'Clico para conferir', 'Repasso para as amigas'], 0, 'É phishing: banco não pede isso por link.'],
    ['O que é verificação em duas etapas?', ['Digitar a senha duas vezes', 'Um código extra além da senha', 'Ter dois celulares'], 1, 'Mesmo que roubem a senha, sem o código não entram.'],
    ['O que fazer com CPF e endereço das clientes?', ['Postar no grupo de entregas', 'Guardar só o necessário e não compartilhar', 'Imprimir e deixar na bancada'], 1, 'É o que pede a LGPD e protege a cliente.'],
  ];
  int i = 0, acertos = 0;
  int? escolha;

  @override
  Widget build(BuildContext context) {
    final fim = i >= perguntas.length;
    if (fim) {
      final passou = acertos >= 4;
      return Tela(
        topo: const Cabecalho('Segurança Digital'),
        filhos: [
          const SizedBox(height: 24),
          Center(child: IconeEstado(passou ? Icons.verified_rounded : Icons.replay_rounded, cor: passou ? HH.venda : HH.primTexto, fundo: passou ? HH.vendaClara : HH.primClara, tamanho: 96)),
          Text(passou ? 'Selo conquistado!' : 'Quase lá!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
          Text(passou ? 'Você acertou $acertos de 5. O selo Segurança Digital já aparece no seu perfil (+15 pontos de destaque).' : 'Você acertou $acertos de 5. Precisa de 4 para ganhar o selo. Tente de novo!',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HH.suave)),
        ],
        rodape: passou
            ? HButton('Ver meus selos', onTap: () => Navigator.of(context).pushReplacement(rota(const Selos())))
            : HButton('Tentar de novo', onTap: () => setState(() {
                  i = 0;
                  acertos = 0;
                  escolha = null;
                })),
      );
    }
    final q = perguntas[i];
    final ops = q[1] as List<String>;
    final certa = q[2] as int;
    return Tela(
      topo: Cabecalho('Segurança Digital', leitura: '${q[0]} Opções: ${ops.join('; ')}'),
      filhos: [
        Row(children: [
          Text('Pergunta ${i + 1} de 5', style: const TextStyle(fontWeight: FontWeight.w700)),
          const Spacer(),
          const Text('2 min · com áudio', style: TextStyle(fontSize: 13, color: HH.suave)),
        ]),
        ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: (i + 1) / 5, minHeight: 6, color: HH.prim, backgroundColor: HH.borda)),
        Text(q[0] as String, style: Theme.of(context).textTheme.titleLarge),
        for (var k = 0; k < ops.length; k++)
          Cartao(
            cor: escolha == null ? HH.sup : (k == certa ? HH.vendaClara : (k == escolha ? HH.primClara : HH.sup)),
            corBorda: escolha == null ? null : (k == certa ? HH.venda : (k == escolha ? HH.erro : null)),
            onTap: escolha != null
                ? null
                : () => setState(() {
                      escolha = k;
                      if (k == certa) acertos++;
                    }),
            child: Row(children: [
              Expanded(child: Text(ops[k], style: const TextStyle(fontSize: 15))),
              if (escolha != null && k == certa) const Icon(Icons.check_circle, color: HH.venda),
              if (escolha != null && k == escolha && k != certa) const Icon(Icons.cancel, color: HH.erro),
            ]),
          ),
        if (escolha != null)
          Aviso('${escolha == certa ? 'Isso mesmo! ' : 'Não é essa. '}${q[3]}', icone: escolha == certa ? Icons.check_circle_outline : Icons.info_outline, cor: escolha == certa ? HH.venda : HH.primTexto, fundo: escolha == certa ? HH.vendaClara : HH.primClara),
        const Aviso('Acerte 4 de 5 e ganhe o selo Segurança Digital no seu perfil (+15 pontos de destaque).', icone: Icons.shield_outlined),
      ],
      rodape: HButton(i == 4 ? 'Ver resultado' : 'Próxima pergunta', onTap: escolha == null
          ? null
          : () {
              if (i == 4) {
                final st = AppScope.read(context);
                st.quizSeguranca = acertos;
                if (acertos >= 4) st.selos.add('seguranca');
                st.salvar();
              }
              setState(() {
                i++;
                escolha = null;
              });
            }),
    );
  }
}

// ---------- Cursos ----------
class Curso {
  final String id, titulo, duracao, grupo;
  final bool pro;
  final IconData icone;
  final List<String> passos;
  final String pergunta;
  final List<String> opcoes;
  final int certa;
  const Curso(this.id, this.titulo, this.duracao, this.grupo, this.icone, {this.pro = false, required this.passos, required this.pergunta, required this.opcoes, required this.certa});
}

const cursos = <Curso>[
  Curso('golpes', 'Como evitar golpes', '3 min', 'Segurança · grátis', Icons.shield_outlined,
      passos: ['Desconfie de pressa e de preço bom demais.', 'Confira o pagamento no app do banco, nunca pelo print.', 'Feche tudo pelo app, com códiga Dona.'],
      pergunta: 'Uma cliente diz que já pagou e manda um print. O que fazer?', opcoes: ['Entregar na hora', 'Conferir no app do banco', 'Pedir outro print'], certa: 1),
  Curso('pix', 'Pix e sinal seguros', '2 min', 'Segurança · grátis', Icons.payments_outlined,
      passos: ['Peça no máximo 50% de sinal.', 'Nunca pague o total adiantado.', 'Pelo app, o dinheiro fica guardado 7 dias.'],
      pergunta: 'Qual o sinal máximo recomendado?', opcoes: ['30%', '50%', '100%'], certa: 1),
  Curso('cobrar', 'Quanto cobrar pelo seu serviço', '3 min', 'Segurança · grátis', Icons.calculate_outlined,
      passos: ['Some o material, o seu tempo (horas × valor da hora) e uma margem de lucro.', 'Na troca, use o valor de referência para as duas saírem no justo.', 'Reveja seus preços a cada 3 meses.'],
      pergunta: 'R\$ 60 de material e 2 horas a R\$ 20/hora. Qual o custo antes do lucro?', opcoes: ['R\$ 60', 'R\$ 80', 'R\$ 100'], certa: 2),
  Curso('mei', 'MEI sem complicação', '4 min', 'Segurança · grátis', Icons.badge_outlined,
      passos: ['O MEI pode faturar até R\$ 81 mil por ano.', 'Trocas também contam no faturamento.', 'Pague o DAS todo mês, até o dia 20.'],
      pergunta: 'Trocas contam no faturamento do MEI?', opcoes: ['Sim', 'Não', 'Só acima de R\$ 1.000'], certa: 0),
  Curso('caixa', 'Fluxo de caixa em 15 minutos', '5 min', 'Gestão e vendas · PRO', Icons.menu_book_outlined, pro: true,
      passos: ['Anote toda entrada e saída no mesmo dia.', 'Separe o dinheiro da casa do dinheiro do negócio.', 'No fim do mês, veja quanto sobrou.'],
      pergunta: 'Qual o primeiro passo do fluxo de caixa?', opcoes: ['Anotar tudo no mesmo dia', 'Abrir uma conta nova', 'Contratar contadora'], certa: 0),
  Curso('insta', 'Vender pelo Instagram sem anúncio', '6 min', 'Gestão e vendas · PRO', Icons.phone_iphone, pro: true,
      passos: ['Poste foto com boa luz natural.', 'Mostre o preço e como pedir.', 'Responda rápido nas mensagens.'],
      pergunta: 'O que mais ajuda a vender no post?', opcoes: ['Esconder o preço', 'Mostrar preço e como pedir', 'Postar uma vez por mês'], certa: 1),
  Curso('atendimento', 'Atendimento que fideliza', '4 min', 'Gestão e vendas · PRO', Icons.support_agent, pro: true,
      passos: ['Combine prazo e cumpra.', 'Avise antes se algo atrasar.', 'Peça avaliação depois da entrega.'],
      pergunta: 'Se for atrasar, o que fazer?', opcoes: ['Não falar nada', 'Avisar antes', 'Cancelar'], certa: 1),
  Curso('credito', 'Crédito sem medo', '4 min', 'Gestão e vendas · PRO', Icons.account_balance_outlined, pro: true,
      passos: ['A parcela deve usar no máximo um terço do que sobra.', 'Ensaie a parcela antes de pegar o crédito.', 'Compare a taxa total, não só a parcela.'],
      pergunta: 'Quanto da sobra a parcela deve usar, no máximo?', opcoes: ['Metade', 'Um terço', 'Tudo'], certa: 1),
];

// 20 · Cursos
class Cursos extends StatelessWidget {
  const Cursos({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final feitos = st.cursosConcluidos.length;
    final grupos = <String>[];
    for (final c in cursos) {
      if (!grupos.contains(c.grupo)) grupos.add(c.grupo);
    }
    return Tela(
      topo: const Cabecalho('Cursos', centro: true),
      espaco: 12,
      filhos: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$feitos de ${cursos.length} cursos concluídos', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: feitos / cursos.length, minHeight: 6, color: HH.prim, backgroundColor: Colors.white)),
            const SizedBox(height: 8),
            const Text('Cada curso concluído vale +5 pontos de confiabilidade.', style: TextStyle(fontSize: 13, color: HH.suave)),
          ]),
        ),
        for (final g in grupos) ...[
          const SizedBox(height: 4),
          Secao(g),
          for (final c in cursos.where((x) => x.grupo == g))
            Cartao(
              padding: const EdgeInsets.all(12),
              onTap: () => Navigator.of(context).push(rota(c.pro && !st.pro ? const AssinaturaPro() : Aula(c))),
              child: Row(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(14)), child: Icon(c.icone, color: HH.primTexto)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      st.cursosConcluidos.contains(c.id) ? '${c.duracao} · ✓ Concluído' : (c.pro && !st.pro ? '${c.duracao} · Exclusivo PRO' : '${c.duracao} · com áudio'),
                      style: TextStyle(fontSize: 13, color: st.cursosConcluidos.contains(c.id) ? HH.venda : HH.suave),
                    ),
                  ]),
                ),
                if (c.pro && !st.pro) const Tag('PRO', tipo: TipoTag.verificada),
              ]),
            ),
        ],
      ],
    );
  }
}

// 21 · Aula com áudio
class Aula extends StatefulWidget {
  final Curso c;
  const Aula(this.c, {super.key});
  @override
  State<Aula> createState() => _AulaState();
}

class _AulaState extends State<Aula> {
  int? escolha;

  @override
  void dispose() {
    Voz.parar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final st = AppScope.of(context);
    final acertou = escolha == c.certa;
    return Tela(
      topo: Cabecalho(c.duracao, leitura: '${c.titulo}. ${c.passos.join(' ')}'),
      filhos: [
        Text(c.titulo, style: Theme.of(context).textTheme.headlineMedium),
        ValueListenableBuilder<bool>(
          valueListenable: Voz.falando,
          builder: (_, f, __) => f
              ? HButton('Parar o áudio', tipo: TipoBotao.escuro, icone: Icons.stop_rounded, onTap: Voz.parar)
              : HButton('Ouvir a aula', tipo: TipoBotao.secundario, icone: Icons.volume_up_outlined, onTap: () => Voz.falar(context, '${c.titulo}. ${c.passos.asMap().entries.map((e) => 'Passo ${e.key + 1}: ${e.value}').join(' ')}')),
        ),
        for (var i = 0; i < c.passos.length; i++)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 32, height: 32, alignment: Alignment.center,
              decoration: const BoxDecoration(color: HH.prim, shape: BoxShape.circle),
              child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Padding(padding: const EdgeInsets.only(top: 4), child: Text(c.passos[i], style: const TextStyle(fontSize: 16, height: 1.45)))),
          ]),
        Cartao(
          cor: HH.fundo,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Teste rápido: ${c.pergunta}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var k = 0; k < c.opcoes.length; k++)
                Escolha(c.opcoes[k], ativa: escolha == k, onTap: () {
                  setState(() => escolha = k);
                  if (k == c.certa) st.concluirCurso(c.id);
                }),
            ]),
            if (escolha != null) ...[
              const SizedBox(height: 12),
              Text(acertou ? '✓ Isso mesmo! +5 pontos de confiabilidade.' : 'Quase! Releia os passos e tente de novo.', style: TextStyle(color: acertou ? HH.venda : HH.erro, fontWeight: FontWeight.w700)),
            ],
          ]),
        ),
      ],
      rodape: HButton('Concluir aula', onTap: acertou || st.cursosConcluidos.contains(c.id) ? () => Navigator.of(context).pop() : null),
    );
  }
}

// 24 · Acessibilidade e áudio
class Acessibilidade extends StatelessWidget {
  const Acessibilidade({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    Widget chave(String t, String s, bool v, ValueChanged<bool> on) => Cartao(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: HH.prim,
            title: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            subtitle: s.isEmpty ? null : Text(s, style: const TextStyle(fontSize: 13)),
            value: v,
            onChanged: (x) {
              on(x);
              st.salvar();
            },
          ),
        );
    return Tela(
      topo: const Cabecalho('Acessibilidade'),
      espaco: 12,
      filhos: [
        Text('Para pessoas com deficiência visual, baixa visão ou dificuldade de leitura.', style: Theme.of(context).textTheme.bodyMedium),
        chave('Leitura em voz alta', 'Mostra o botão de ouvir em todas as telas', st.audio, (x) {
          st.audio = x;
          if (!x) {
            st.lerTelas = false;
            Voz.parar();
          }
        }),
        if (st.audio) ...[
          chave('Ler cada tela ao abrir', 'Lê sozinho quando você entra numa tela', st.lerTelas, (x) => st.lerTelas = x),
          chave('Ler mensagens novas', 'Avisos e respostas no chat', st.lerMensagens, (x) => st.lerMensagens = x),
          const Rotulo('Velocidade da voz'),
          Segmentado(opcoes: const ['Devagar', 'Normal', 'Rápida'], atual: st.velocidade, onChange: (i) {
            st.velocidade = i;
            st.salvar();
          }),
          ValueListenableBuilder<bool>(
            valueListenable: Voz.falando,
            builder: (_, f, __) => f
                ? HButton('Parar a voz', tipo: TipoBotao.escuro, icone: Icons.stop_rounded, onTap: Voz.parar)
                : HButton('Testar voz', icone: Icons.volume_up_outlined, onTap: () => Voz.falar(context, 'Olá, ${st.primeiroNome}! Esta é a voz da Dona. Para parar, toque no botão Parar.')),
          ),
          const Aviso('Enquanto a voz lê, o botão de alto-falante no topo vira um quadrado: toque nele para parar.', icone: Icons.lightbulb_outline),
        ],
        chave('Texto maior', '', st.escalaTexto > 1, (x) => st.escalaTexto = x ? 1.3 : 1.0),
        chave('Alto contraste', '', st.altoContraste, (x) => st.altoContraste = x),
        const Aviso('O app também funciona com o TalkBack do Android.', icone: Icons.accessibility_new_rounded),
      ],
    );
  }
}
