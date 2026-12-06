import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'safety.dart';

// 01 · Boas-vindas
class BoasVindas extends StatelessWidget {
  const BoasVindas({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HH.sup,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const DonaLogo(tamanho: 34),
              const Spacer(),
              BotaoIcone(Icons.accessibility_new_rounded, rotulo: 'Acessibilidade e áudio', cor: HH.primTexto, fundo: HH.primClara, onTap: () => Navigator.of(context).push(rota(const Acessibilidade()))),
              const BotaoOuvir('Troque o que você sabe fazer. Seu bolo vale uma foto profissional. Sem gastar dinheiro e com empreendedoras verificadas.'),
            ]),
            const SizedBox(height: 24),
            Expanded(
              child: Stack(children: [
                Positioned.fill(child: Foto(Fotos.doces, raio: 28, descricao: 'Doces artesanais', corVazio: HH.primClara)),
                Positioned(
                  left: 16, top: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: [BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 12)]),
                    child: Row(children: [Avatar(foto: Fotos.carla, iniciais: 'CM', tamanho: 32), const SizedBox(width: 8), const Tag('Aventais'), const SizedBox(width: 8)]),
                  ),
                ),
                Positioned(
                  right: 16, bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: [BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 12)]),
                    child: Row(children: [Avatar(foto: Fotos.ana, iniciais: 'AP', tamanho: 32), const SizedBox(width: 8), const Tag('Fotos R\$ 250', tipo: TipoTag.venda), const SizedBox(width: 8)]),
                  ),
                ),
                Center(
                  child: Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(color: HH.prim, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                    child: const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 30),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 28),
            Semantics(header: true, child: Text('Troque o que você sabe fazer', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 32))),
            const SizedBox(height: 10),
            Text('Seu bolo vale uma foto profissional. Sem gastar dinheiro e com empreendedoras verificadas.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HH.suave)),
            const SizedBox(height: 24),
            HButton('Criar conta grátis', onTap: () => Navigator.of(context).push(rota(const CriarConta()))),
            const SizedBox(height: 12),
            const Text('Para empreendedoras de instituições parceiras, com selo de verificada.', textAlign: TextAlign.center, style: TextStyle(color: HH.suave, fontSize: 13)),
          ]),
        ),
      ),
    );
  }
}

// 13 · Criar conta (validação em tempo real)
class CriarConta extends StatefulWidget {
  const CriarConta({super.key});
  @override
  State<CriarConta> createState() => _CriarContaState();
}

class _CriarContaState extends State<CriarConta> {
  int modo = 0; // 0 e-mail, 1 celular
  final contato = TextEditingController();
  final senha = TextEditingController();
  final confirma = TextEditingController();
  bool lgpd = false;
  bool verSenha = false;

  String? get erroContato {
    final v = contato.text.trim();
    if (v.isEmpty) return null;
    if (modo == 0) {
      final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]{2,}$').hasMatch(v);
      return ok ? null : 'E-mail incompleto. Termine com .com ou .com.br, como seunome@email.com';
    }
    final dig = v.replaceAll(RegExp(r'\D'), '');
    return dig.length >= 10 ? null : 'Digite o celular com DDD, como (61) 99999-0000';
  }

  int get forca {
    final s = senha.text;
    var f = 0;
    if (s.length >= 8) f++;
    if (RegExp(r'[A-Za-z]').hasMatch(s) && RegExp(r'\d').hasMatch(s)) f++;
    if (s.length >= 12 || RegExp(r'[^A-Za-z0-9]').hasMatch(s)) f++;
    return f;
  }

  String? get erroConfirma => confirma.text.isEmpty || confirma.text == senha.text ? null : 'As senhas não são iguais';

  bool get podeSeguir => contato.text.isNotEmpty && erroContato == null && forca >= 2 && confirma.text == senha.text && lgpd;

  @override
  Widget build(BuildContext context) {
    final cores = [HH.borda, HH.erro, HH.destaque, HH.venda];
    final textos = ['Mínimo de 8 caracteres, com letra e número', 'Senha fraca · use letra e número', 'Senha boa · mínimo de 8 caracteres, com letra e número', 'Senha forte'];
    return Tela(
      topo: const Passos(1, 5),
      filhos: [
        Semantics(header: true, child: Text('Crie sua conta', style: Theme.of(context).textTheme.headlineMedium)),
        Text('Uma conta por pessoa: cada e-mail ou celular só pode ser usado uma vez.', style: Theme.of(context).textTheme.bodyMedium),
        Segmentado(opcoes: const ['E-mail', 'Celular'], atual: modo, onChange: (i) => setState(() {
              modo = i;
              contato.clear();
            })),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo(modo == 0 ? 'E-mail' : 'Celular'),
          TextField(
            controller: contato,
            keyboardType: modo == 0 ? TextInputType.emailAddress : TextInputType.phone,
            autofillHints: [modo == 0 ? AutofillHints.email : AutofillHints.telephoneNumber],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: modo == 0 ? 'seunome@email.com' : '(61) 99999-0000', errorText: erroContato, errorMaxLines: 3),
          ),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Senha'),
          TextField(
            controller: senha,
            obscureText: !verSenha,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Crie uma senha',
              suffixIcon: IconButton(
                tooltip: verSenha ? 'Esconder senha' : 'Mostrar senha',
                icon: Icon(verSenha ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => verSenha = !verSenha),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              Expanded(child: Container(height: 6, decoration: BoxDecoration(color: i < forca ? cores[forca] : HH.borda, borderRadius: BorderRadius.circular(9)))),
              if (i < 2) const SizedBox(width: 4),
            ],
          ]),
          const SizedBox(height: 6),
          Text(textos[forca], style: TextStyle(fontSize: 12, color: forca >= 2 ? HH.venda : HH.suave)),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Confirmar senha'),
          TextField(controller: confirma, obscureText: true, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'Repita a senha', errorText: erroConfirma)),
        ]),
        Semantics(
          checked: lgpd,
          child: InkWell(
            onTap: () => setState(() => lgpd = !lgpd),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Checkbox(value: lgpd, activeColor: HH.prim, onChanged: (v) => setState(() => lgpd = v ?? false)),
              const Expanded(child: Padding(padding: EdgeInsets.only(top: 12), child: Text('Aceito o uso dos meus dados só para combinar trocas e vendas (LGPD).', style: TextStyle(fontSize: 14)))),
            ]),
          ),
        ),
      ],
      rodape: HButton('Continuar', onTap: podeSeguir
          ? () {
              final st = AppScope.read(context);
              if (modo == 0) {
                st.email = contato.text.trim();
              } else {
                st.celular = contato.text.trim();
              }
              Navigator.of(context).push(rota(const Termo()));
            }
          : null),
    );
  }
}

// 14 · Termo de compromisso
class Termo extends StatefulWidget {
  const Termo({super.key});
  @override
  State<Termo> createState() => _TermoState();
}

class _TermoState extends State<Termo> {
  bool concordo = false, autorizo = false;
  static const itens = [
    ['Cumprir o combinado', 'Entregar no prazo e com a qualidade anunciada.'],
    ['Ser honesta', 'Anunciar só o que faço, com preço verdadeiro.'],
    ['Negociar pelo app', 'Todo combinado confirmado com códiga Dona.'],
    ['Pagamento seguro', 'Nunca pagamento total adiantado; sinal de até 50%.'],
    ['Respeito', 'Nenhuma discriminação, assédio ou ofensa.'],
    ['Proteger dados', 'Não pedir senha, documento ou cartão (LGPD).'],
    ['Vínculo institucional', 'Meu acesso existe porque comprovo vínculo pelo e-mail da instituição.'],
    ['Consequências', 'Quem descumprir perde pontos, o selo e pode ser suspensa.'],
  ];

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Passos(2, 5),
      espaco: 12,
      filhos: [
        Semantics(header: true, child: Text('Termo de compromisso', style: Theme.of(context).textTheme.headlineMedium)),
        for (var i = 0; i < itens.length; i++)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28, height: 28, alignment: Alignment.center,
              decoration: const BoxDecoration(color: HH.primClara, shape: BoxShape.circle),
              child: Text('${i + 1}', style: const TextStyle(color: HH.primTexto, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(itens[i][0], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(itens[i][1], style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          ]),
        const Divider(color: HH.borda),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, activeColor: HH.prim,
          value: concordo, onChanged: (v) => setState(() => concordo = v ?? false),
          title: const Text('Li e concordo com os 8 combinados.', style: TextStyle(fontSize: 14)),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, activeColor: HH.prim,
          value: autorizo, onChanged: (v) => setState(() => autorizo = v ?? false),
          title: const Text('Autorizo confirmar meu vínculo pelo e-mail da instituição.', style: TextStyle(fontSize: 14)),
        ),
      ],
      rodape: HButton('Aceitar e continuar', onTap: concordo && autorizo ? () => Navigator.of(context).push(rota(const Vinculo())) : null),
    );
  }
}

// 15 · Vínculo institucional
class Vinculo extends StatefulWidget {
  const Vinculo({super.key});
  @override
  State<Vinculo> createState() => _VinculoState();
}

class _VinculoState extends State<Vinculo> {
  String inst = Dados.instituicoes.first;
  final email = TextEditingController();
  final codigo = TextEditingController();
  bool enviado = false;

  String get dominio => Dados.dominios[inst]!;
  String? get erroEmail {
    final v = email.text.trim();
    if (v.isEmpty) return null;
    return v.endsWith('@$dominio') ? null : 'Use o e-mail da instituição, terminado em @$dominio';
  }

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Passos(3, 5),
      filhos: [
        Semantics(header: true, child: Text('Confirme seu vínculo', style: Theme.of(context).textTheme.headlineMedium)),
        Text('A Dona é para empreendedoras de instituições parceiras. O e-mail institucional libera o acesso e o selo de verificada.', style: Theme.of(context).textTheme.bodyMedium),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Instituição'),
          DropdownButtonFormField<String>(
            value: inst,
            items: [for (final i in Dados.instituicoes) DropdownMenuItem(value: i, child: Text(i))],
            onChanged: (v) => setState(() {
              inst = v!;
              enviado = false;
            }),
          ),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('E-mail institucional'),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, onChanged: (_) => setState(() => enviado = false), decoration: InputDecoration(errorText: erroEmail, errorMaxLines: 2)),
          const SizedBox(height: 6),
          Text('Aceitamos e-mails terminados em @$dominio. E-mail pessoal não comprova vínculo.', style: Theme.of(context).textTheme.bodySmall),
        ]),
        if (!enviado)
          HButton('Enviar código', tipo: TipoBotao.secundario, onTap: email.text.isNotEmpty && erroEmail == null
              ? () {
                  setState(() => enviado = true);
                  avisar(context, 'Código enviado. Na demonstração, use 482913.');
                }
              : null)
        else ...[
          Row(children: const [Text('Código enviado ', style: TextStyle(color: HH.venda, fontWeight: FontWeight.w600)), Icon(Icons.check_circle, color: HH.venda, size: 18)]),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Rotulo('Código de 6 números'),
            TextField(
              controller: codigo, keyboardType: TextInputType.number, maxLength: 6, onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 22, letterSpacing: 10, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(counterText: '', hintText: '000000'),
            ),
          ]),
        ],
      ],
      rodape: HButton('Confirmar vínculo', onTap: enviado && codigo.text.length == 6
          ? () {
              final st = AppScope.read(context);
              st.instituicao = inst;
              st.salvar();
              Navigator.of(context).push(rota(const SuaEmpresa()));
            }
          : null),
    );
  }
}

// 16 · Sua empresa
class SuaEmpresa extends StatefulWidget {
  const SuaEmpresa({super.key});
  @override
  State<SuaEmpresa> createState() => _SuaEmpresaState();
}

class _SuaEmpresaState extends State<SuaEmpresa> {
  late final nome = TextEditingController(text: AppScope.read(context).nome);
  late final negocio = TextEditingController(text: AppScope.read(context).negocio);
  String area = 'Alimentação';
  String modo = 'Os dois';
  static const areas = [
    ['Alimentação', Icons.cake_outlined],
    ['Fotografia', Icons.photo_camera_outlined],
    ['Costura', Icons.content_cut],
    ['Beleza', Icons.auto_awesome_outlined],
  ];

  @override
  Widget build(BuildContext context) {
    return Tela(
      topo: const Passos(4, 5),
      filhos: [
        Semantics(header: true, child: Text('Sua empresa', style: Theme.of(context).textTheme.headlineMedium)),
        Cartao(
          cor: HH.primClara,
          child: Row(children: [
            Semantics(
              button: true,
              label: 'Trocar foto de perfil',
              child: GestureDetector(
                onTap: () async {
                  final f = await EscolherFoto.abrir(context, titulo: 'Foto de perfil');
                  if (f != null && context.mounted) {
                    final st = AppScope.read(context);
                    st.fotoPerfil = f;
                    st.salvar();
                  }
                },
                child: Stack(children: [
                  const MeuAvatar(tamanho: 56),
                  Positioned(right: 0, bottom: 0, child: Container(width: 22, height: 22, decoration: BoxDecoration(color: HH.prim, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.camera_alt, size: 12, color: Colors.white))),
                ]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(nome.text.isEmpty ? 'Seu nome' : nome.text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text('${negocio.text.isEmpty ? 'Seu negócio' : negocio.text} · $area', style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          ]),
        ),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Seu nome'), TextField(controller: nome, textCapitalization: TextCapitalization.words, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Nome e sobrenome'))])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Rotulo('Negócio'), TextField(controller: negocio, textCapitalization: TextCapitalization.words, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Nome do negócio'))])),
        ]),
        const Rotulo('O que você faz?'),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.7,
          children: [
            for (final a in areas)
              Cartao(
                cor: area == a[0] ? HH.primClara : HH.sup,
                corBorda: area == a[0] ? HH.prim : null,
                onTap: () => setState(() => area = a[0] as String),
                child: Semantics(
                  selected: area == a[0],
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(a[1] as IconData, color: area == a[0] ? HH.primTexto : HH.texto),
                    const SizedBox(height: 6),
                    Text(a[0] as String, style: TextStyle(fontWeight: FontWeight.w700, color: area == a[0] ? HH.primTexto : HH.texto)),
                  ]),
                ),
              ),
          ],
        ),
        const Rotulo('Como você quer negociar?'),
        Wrap(spacing: 8, children: [
          for (final m in ['Trocar', 'Vender', 'Os dois']) Pilula(m, ativa: modo == m, onTap: () => setState(() => modo = m)),
        ]),
      ],
      rodape: HButton('Continuar', onTap: nome.text.trim().isNotEmpty && negocio.text.trim().isNotEmpty
          ? () {
              final st = AppScope.read(context);
              st.nome = nome.text.trim();
              st.negocio = negocio.text.trim();
              st.area = area;
              st.modoNegociar = modo;
              st.salvar();
              Navigator.of(context).push(rota(const CriarAnuncio(cadastro: true)));
            }
          : null),
    );
  }
}

// 17 · Criar anúncio
class CriarAnuncio extends StatefulWidget {
  final bool cadastro;
  const CriarAnuncio({super.key, this.cadastro = false});
  @override
  State<CriarAnuncio> createState() => _CriarAnuncioState();
}

class _CriarAnuncioState extends State<CriarAnuncio> {
  bool troca = true;
  final servico = TextEditingController();
  final quero = TextEditingController();
  final valor = TextEditingController();
  String? foto;

  @override
  Widget build(BuildContext context) {
    final v = double.tryParse(valor.text.replaceAll(',', '.')) ?? 0;
    return Tela(
      topo: widget.cadastro ? const Passos(5, 5) : const Cabecalho('Novo anúncio'),
      filhos: [
        Semantics(header: true, child: Text('O que você oferece?', style: Theme.of(context).textTheme.headlineMedium)),
        CampoFoto(foto: foto, onEscolher: (f) => setState(() => foto = f)),
        Segmentado(opcoes: const ['Trocar', 'Vender'], atual: troca ? 0 : 1, onChange: (i) => setState(() => troca = i == 0)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Rotulo('Serviço'),
          TextField(controller: servico, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Ex.: Kit de 50 doces para evento')),
        ]),
        if (troca)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Rotulo('O que você quer em troca'),
            TextField(controller: quero, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'Ex.: Fotos para o cardápio')),
          ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Rotulo(troca ? 'Quanto custaria sem troca' : 'Preço'),
          TextField(controller: valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixText: 'R\$ ', hintText: '0')),
        ]),
        const Text('Prévia do anúncio', style: TextStyle(fontWeight: FontWeight.w700, color: HH.suave, fontSize: 12, letterSpacing: 0.6)),
        Cartao(
          padding: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (foto != null) Foto(foto!, height: 110, descricao: 'Foto do serviço') else Container(height: 110, color: HH.primClara, child: const Icon(Icons.image_outlined, color: HH.primTexto)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tag(troca ? 'Troca' : 'Venda', tipo: troca ? TipoTag.troca : TipoTag.venda),
                const SizedBox(height: 8),
                Text(servico.text.isEmpty ? 'Nome do seu serviço' : servico.text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(troca ? 'Troca por: ${quero.text.toLowerCase()}' : 'R\$ ${valor.text} por serviço',
                    style: TextStyle(color: troca ? HH.primTexto : HH.venda, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ],
      rodape: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HButton('Publicar anúncio', onTap: servico.text.trim().isNotEmpty && v > 0
          ? () {
              final st = AppScope.read(context);
              st.adicionarAnuncio(foto: foto, titulo: servico.text.trim(), trocaPor: quero.text.trim().toLowerCase(), valor: v, troca: troca);
              if (widget.cadastro) {
                st.concluirCadastro();
              } else {
                st.salvar();
              }
              Navigator.of(context).pushAndRemoveUntil(rota(const Shell()), (_) => false);
              avisar(context, 'Anúncio publicado! Veja em Meu perfil › Meus anúncios.');
            }
          : null),
        if (widget.cadastro)
          TextLink('Pular por agora', cor: HH.suave, onTap: () {
            AppScope.read(context).concluirCadastro();
            Navigator.of(context).pushAndRemoveUntil(rota(const Shell()), (_) => false);
          }),
      ]),
    );
  }
}
