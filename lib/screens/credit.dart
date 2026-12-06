import 'package:flutter/material.dart';

import '../data.dart';
import '../rules.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

// 07 · Crédito justo
class CreditoJusto extends StatelessWidget {
  const CreditoJusto({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final semanas = st.ensaio.where((e) => e >= 0).length;
    final ensaioOk = st.ensaioConcluido;
    return Tela(
      topo: const Cabecalho('Crédito justo', leitura: 'Crédito justo. Antes de pegar dinheiro emprestado, a Dona te ajuda a provar que você é boa pagadora, em 3 passos.'),
      filhos: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: HH.primClara, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.account_balance_outlined, color: HH.primTexto, size: 32),
            const SizedBox(height: 12),
            Text('Crédito que cabe no seu bolso', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
            const SizedBox(height: 6),
            Text('Antes de pegar dinheiro emprestado, a Dona te ajuda a provar que você é boa pagadora.', style: Theme.of(context).textTheme.bodyMedium),
          ]),
        ),
        _Passo(
          numero: 1, feito: st.pontos >= 30, atual: st.pontos < 30, titulo: 'Construa seu histórico', texto: 'Vínculo, termo, combinados e cursos viram pontos.',
          extra: Text('${st.pontos} pontos · ${st.nivel}', style: const TextStyle(color: HH.venda, fontWeight: FontWeight.w700)),
        ),
        _Passo(
          numero: 2, feito: ensaioOk, atual: !ensaioOk && st.pontos >= 30, titulo: 'Ensaie a parcela', texto: 'Guarde o valor da parcela por 4 semanas.',
          extra: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ensaioOk ? 'Ensaio concluído' : 'Semana ${(semanas + 1).clamp(1, 4)} de 4', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: semanas / 4, minHeight: 6, color: HH.prim, backgroundColor: HH.borda)),
            const SizedBox(height: 12),
            HButton(ensaioOk ? 'Ver ensaio' : 'Continuar ensaio', compacto: true, onTap: () => Navigator.of(context).push(rota(const EnsaioParcela()))),
          ]),
        ),
        _Passo(
          numero: 3, feito: false, bloqueado: !ensaioOk, titulo: 'Peça com seu passaporte', texto: 'Envie seu histórico à instituição parceira.',
          extra: ensaioOk
              ? HButton('Ver meu passaporte', compacto: true, tipo: TipoBotao.secundario, onTap: () => Navigator.of(context).push(rota(const Passaporte())))
              : const Text('Disponível após o ensaio', style: TextStyle(color: HH.suave, fontSize: 13)),
        ),
        const Aviso('A Dona não empresta dinheiro: ele leva o seu histórico até a instituição parceira. Valores fictícios.'),
      ],
    );
  }
}

class _Passo extends StatelessWidget {
  final int numero;
  final bool feito, atual, bloqueado;
  final String titulo, texto;
  final Widget extra;
  const _Passo({required this.numero, required this.titulo, required this.texto, required this.extra, this.feito = false, this.atual = false, this.bloqueado = false});
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: bloqueado ? 0.6 : 1,
      child: Cartao(
        corBorda: atual ? HH.prim : null,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 32, height: 32, alignment: Alignment.center,
            decoration: BoxDecoration(color: feito ? HH.venda : (atual ? HH.prim : HH.fundo), shape: BoxShape.circle),
            child: feito
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : Text('$numero', style: TextStyle(color: atual ? Colors.white : HH.suave, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 2),
              Text(texto, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 10),
              extra,
            ]),
          ),
        ]),
      ),
    );
  }
}

// 08 · Ensaio da parcela
class EnsaioParcela extends StatefulWidget {
  const EnsaioParcela({super.key});
  @override
  State<EnsaioParcela> createState() => _EnsaioParcelaState();
}

class _EnsaioParcelaState extends State<EnsaioParcela> {
  late final sobraCtrl = TextEditingController(text: AppScope.read(context).sobraMensal > 0 ? AppScope.read(context).sobraMensal.toStringAsFixed(0) : '');

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final parcela = Regras.parcela(st.valorCredito, st.mesesCredito);
    final sobra = st.sobraMensal;
    final uso = sobra <= 0 ? 0.0 : parcela / sobra;
    final cabe = uso <= 0.35;
    final semanal = Regras.arred(parcela / 4);
    final proxima = st.ensaio.indexWhere((e) => e < 0);
    return Tela(
      topo: const Cabecalho('Ensaio da parcela'),
      filhos: [
        Text('Quanto você precisa?', style: Theme.of(context).textTheme.titleLarge),
        Cartao(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Valor do crédito', style: TextStyle(color: HH.suave, fontSize: 13)),
            Text(reaisCurto(st.valorCredito), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
            Slider(
              value: st.valorCredito, min: 500, max: 5000, divisions: 18, activeColor: HH.prim,
              label: reaisCurto(st.valorCredito),
              onChanged: (v) {
                st.valorCredito = v;
                st.salvar();
              },
            ),
            Wrap(spacing: 8, children: [
              for (final m in [6, 10, 12]) Pilula('$m meses', ativa: st.mesesCredito == m, onTap: () {
                st.mesesCredito = m;
                st.salvar();
              }),
            ]),
          ]),
        ),
        Cartao(
          cor: HH.fundo,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Quanto sobra por mês no negócio', style: TextStyle(color: HH.suave, fontSize: 13)),
            const SizedBox(height: 4),
            const SizedBox(height: 6),
            TextField(
              controller: sobraCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(prefixText: 'R\$ ', hintText: 'Ex.: 600', fillColor: Colors.white),
              onChanged: (v) {
                st.sobraMensal = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                st.salvar();
              },
            ),
            const SizedBox(height: 4),
            const Text('Entradas menos gastos do negócio em um mês comum. O seu caixa ajuda a calcular.', style: TextStyle(fontSize: 12, color: HH.suave)),
            const Divider(height: 24, color: HH.borda),
            const Text('Parcela estimada · taxa de exemplo 2,9% a.m.', style: TextStyle(color: HH.suave, fontSize: 13)),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(reaisCurto(parcela.roundToDouble()), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const Padding(padding: EdgeInsets.only(bottom: 5, left: 4), child: Text('/mês', style: TextStyle(color: HH.suave))),
            ]),
            const SizedBox(height: 8),
            if (sobra <= 0)
              const Text('Informe quanto sobra por mês para ver se a parcela cabe.', style: TextStyle(color: HH.suave, fontWeight: FontWeight.w600))
            else
              Text(cabe ? '✓ Cabe: usa ${(uso * 100).round()}% do que sobra' : 'Atenção: usa ${(uso * 100).round()}% do que sobra. Tente um valor menor ou mais meses.',
                  style: TextStyle(color: cabe ? HH.venda : HH.erro, fontWeight: FontWeight.w700)),
          ]),
        ),
        Text('Guarde ${reais(semanal)} por semana', style: Theme.of(context).textTheme.titleMedium),
        Row(children: [
          for (var i = 0; i < 4; i++) ...[
            Expanded(
              child: Semantics(
                label: 'Semana ${i + 1}: ${st.ensaio[i] < 0 ? 'não registrada' : (st.ensaio[i] == 0 ? 'não conseguiu' : 'guardou ${st.ensaio[i]} reais')}',
                child: Column(children: [
                  Container(
                    height: 48, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: st.ensaio[i] > 0 ? HH.venda : (st.ensaio[i] == 0 ? HH.primClara : HH.fundo),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: i == proxima ? HH.prim : HH.borda, width: i == proxima ? 2 : 1),
                    ),
                    child: st.ensaio[i] > 0
                        ? const Icon(Icons.check, color: Colors.white)
                        : Text(st.ensaio[i] == 0 ? '—' : '${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700, color: HH.suave)),
                  ),
                  const SizedBox(height: 4),
                  const Text('semana', style: TextStyle(fontSize: 11, color: HH.suave)),
                ]),
              ),
            ),
            if (i < 3) const SizedBox(width: 8),
          ],
        ]),
        if (proxima < 0)
          Aviso('Ensaio concluído! Você provou que consegue guardar o valor da parcela. Seu passaporte de crédito está liberado.', icone: Icons.verified_outlined, cor: HH.venda, fundo: HH.vendaClara),
      ],
      rodape: proxima < 0
          ? HButton('Ver meu passaporte', onTap: () => Navigator.of(context).pushReplacement(rota(const Passaporte())))
          : Row(children: [
              Expanded(child: HButton('Não consegui', tipo: TipoBotao.contorno, onTap: () {
                st.ensaio[proxima] = 0;
                st.salvar();
                avisar(context, 'Tudo bem. Registramos e o ensaio continua na próxima semana.');
              })),
              const SizedBox(width: 12),
              Expanded(child: HButton('Guardei ${reaisCurto(semanal.roundToDouble())}', onTap: () {
                st.ensaio[proxima] = semanal.round();
                st.salvar();
              })),
            ]),
    );
  }
}

// 09 · Passaporte de crédito
class Passaporte extends StatelessWidget {
  const Passaporte({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final parcela = Regras.parcela(st.valorCredito, st.mesesCredito);
    final combinados = st.conversas.where((c) => c.confirmada).toList();
    return Tela(
      topo: const Cabecalho('Passaporte de crédito'),
      filhos: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: HH.texto, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PASSAPORTE DE CRÉDITO HERHUB', style: TextStyle(color: HH.destaque, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
            const SizedBox(height: 14),
            Row(children: [
              MeuAvatar(tamanho: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(st.nome, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                  Text('${st.negocio} · ${st.area}', style: TextStyle(color: Colors.white.withAlpha(190), fontSize: 13)),
                ]),
              ),
            ]),
          ]),
        ),
        Cartao(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            Linha('✓ Vínculo institucional', st.instituicao, corValor: HH.texto),
            const Linha('✓ Termo de compromisso', 'aceito no cadastro'),
            Linha('✓ Pontos de confiabilidade', '${st.pontos} · ${st.nivel}'),
            Linha('✓ Combinados cumpridos', '${combinados.length} (${combinados.isEmpty ? '-' : combinados.first.codigo})'),
            Linha('✓ Sobra média por mês', st.sobraMensal > 0 ? reaisCurto(st.sobraMensal) : 'não informada'),
            Linha('✓ Ensaio da parcela', '${reaisCurto(parcela.roundToDouble())} · ${st.ensaio.where((e) => e > 0).length}/4', ultima: true),
          ]),
        ),
        Cartao(
          cor: HH.fundo,
          child: Row(children: [
            const Expanded(child: Text('Código de verificação', style: TextStyle(color: HH.suave))),
            Text(st.codigoPassaporte, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, color: HH.primTexto)),
          ]),
        ),
        if (st.sobraMensal > 0 && parcela <= st.sobraMensal * 0.35)
          Cartao(
          cor: HH.vendaClara,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('✓ Pré-aprovado pela Cooperativa Crédito Delas', style: TextStyle(color: HH.venda, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(reaisCurto(st.valorCredito), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Taxa de exemplo 2,9% ao mês · parcela de ${reaisCurto(parcela.roundToDouble())} em ${st.mesesCredito} meses, o mesmo valor que você já provou que consegue pagar.', style: Theme.of(context).textTheme.bodyMedium),
          ]),
        ),
        else
          const Aviso('Para a pré-aprovação, informe no ensaio quanto sobra por mês e escolha uma parcela que use até um terço disso.', icone: Icons.info_outline),
        const Text('Instituição e taxas fictícias. Nada é contratado pelo app.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: HH.suave)),
      ],
      rodape: HButton('Enviar à instituição', onTap: st.ensaioConcluido ? () => avisar(context, 'Passaporte enviado à Cooperativa Crédito Delas (demonstração).') : null),
    );
  }
}
