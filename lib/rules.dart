/// Regras oficiais da plataforma HerHub (v2, dez/2026).
/// Mesmas regras do plugin "HerHub Contábil".
class Regras {
  static const taxaGratis = 0.07;
  static const taxaPro = 0.05;
  static const mensalidadePro = 9.90;
  static const parteOngs = 0.20; // 20% de toda taxa em dinheiro
  static const diasRetencao = 7; // CDC, art. 49
  static const taxaTroca = 0.05; // em créditos
  static const trocaFundo = 0.03;
  static const trocaOngs = 0.02;
  static const tetoMei = 81000.0;
  static const avisoMei = 0.80;
  static const pontosDestaque = 150;
  static const taxaCreditoExemplo = 0.029; // 2,9% ao mês (fictícia)

  static double arred(double v) => (v * 100).roundToDouble() / 100;

  static Venda calcularVenda(double valor, {bool pro = false, DateTime? data}) {
    final pct = pro ? taxaPro : taxaGratis;
    final taxa = arred(valor * pct);
    final d = data ?? DateTime.now();
    return Venda(
      valor: valor,
      percentual: pct,
      taxa: taxa,
      recebe: arred(valor - taxa),
      ongs: arred(taxa * parteOngs),
      liberacao: d.add(const Duration(days: diasRetencao + 1)),
    );
  }

  /// O PRO compensa quando 2% das vendas do mês passam de R$ 9,90 (R$ 495).
  static bool proCompensa(double vendasMes) => vendasMes * (taxaGratis - taxaPro) > mensalidadePro;

  /// Parcela pela tabela Price.
  static double parcela(double valor, int meses, {double taxa = taxaCreditoExemplo}) {
    if (meses <= 0) return valor;
    double f = 1;
    for (var i = 0; i < meses; i++) {
      f *= (1 + taxa);
    }
    return arred(valor * taxa * f / (f - 1));
  }

  /// Pontos de destaque = indicador ÷ 10 + 15 por selo + nota × 10.
  static int destaque({required int indicador, required int selos, required double nota}) =>
      (indicador / 10).round() + 15 * selos + (nota * 10).round();

  static TrocaTaxa taxaDaTroca(double valorReferencia) => TrocaTaxa(
        total: arred(valorReferencia * taxaTroca),
        fundo: arred(valorReferencia * trocaFundo),
        ongs: arred(valorReferencia * trocaOngs),
      );

  /// Nível de confiança pelos pontos de confiabilidade.
  static String nivel(int pontos) {
    if (pontos >= 90) return 'Diamante';
    if (pontos >= 70) return 'Ouro';
    if (pontos >= 50) return 'Prata';
    return 'Bronze';
  }
}

class Venda {
  final double valor, percentual, taxa, recebe, ongs;
  final DateTime liberacao;
  Venda({required this.valor, required this.percentual, required this.taxa, required this.recebe, required this.ongs, required this.liberacao});
}

class TrocaTaxa {
  final double total, fundo, ongs;
  TrocaTaxa({required this.total, required this.fundo, required this.ongs});
}

String reais(double v, {bool sinal = false}) {
  final neg = v < 0;
  final abs = v.abs();
  final inteiro = abs.truncate();
  final cent = ((abs - inteiro) * 100).round();
  var s = inteiro.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  final txt = 'R\$ ${buf.toString()},${cent.toString().padLeft(2, '0')}';
  if (neg) return '− $txt';
  if (sinal) return '+ $txt';
  return txt;
}

String reaisCurto(double v) {
  final s = reais(v);
  return s.endsWith(',00') ? s.substring(0, s.length - 3) : s;
}

String dataCurta(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
