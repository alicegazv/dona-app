import 'package:flutter/material.dart';

/// Fotos: coloque os arquivos em assets/images/ com estes nomes.
/// Se a foto não existir, o app mostra iniciais ou um ícone no lugar.
class Fotos {
  static const carla = 'assets/images/carla.jpg';
  static const ana = 'assets/images/ana.jpg';
  static const bia = 'assets/images/bia.jpg';
  static const elis = 'assets/images/elis.jpg';
  static const fatima = 'assets/images/fatima.jpg';
  static const aventais = 'assets/images/aventais.jpg';
  static const ensaio = 'assets/images/ensaio.jpg';
  static const social = 'assets/images/social.jpg';
  static const doces = 'assets/images/doces.jpg';
  static const bolo = 'assets/images/bolo.jpg';
  static const manicure = 'assets/images/manicure.jpg';
  static const maquiagem = 'assets/images/maquiagem.jpg';
}

class Parceira {
  final String id, nome, iniciais, negocio, area, bairro, bio, foto, arroba;
  final double km;
  final int confianca, seguidoras, combinados;
  final Color cor;
  final String resposta;
  const Parceira({
    required this.id,
    required this.nome,
    required this.iniciais,
    required this.negocio,
    required this.area,
    required this.bairro,
    required this.bio,
    required this.foto,
    required this.arroba,
    required this.km,
    required this.confianca,
    required this.seguidoras,
    required this.combinados,
    required this.cor,
    this.resposta = 'responde em até 2 h',
  });
  String get primeiroNome => nome.split(' ').first;
}

enum TipoOferta { troca, venda }

class Oferta {
  final String id, parceiraId, titulo, trocaPor, foto, categoria;
  final TipoOferta tipo;
  final double valor;
  final bool destaque;
  final int horas;
  const Oferta({
    required this.id,
    required this.parceiraId,
    required this.titulo,
    required this.trocaPor,
    required this.foto,
    required this.categoria,
    required this.tipo,
    required this.valor,
    this.destaque = false,
    this.horas = 2,
  });
}

class Dados {
  static const parceiras = <Parceira>[
    Parceira(
      id: 'carla', nome: 'Carla Mendes', iniciais: 'CM', negocio: 'Ateliê Carla', area: 'Costura e moda',
      bairro: 'Ceilândia', km: 2, arroba: '@ateliecarla', confianca: 100, seguidoras: 860, combinados: 5,
      bio: 'Costureira há 12 anos. Aventais, uniformes e ecobags com a marca do seu negócio.',
      foto: Fotos.carla, cor: Color(0xFFFFE4EA),
    ),
    Parceira(
      id: 'ana', nome: 'Ana Paula', iniciais: 'AP', negocio: 'Ana Paula Fotografia', area: 'Fotografia',
      bairro: 'Taguatinga', km: 5, arroba: '@anapaulafoto', confianca: 95, seguidoras: 1240, combinados: 9,
      bio: 'Fotos de produto e cardápio com luz natural. Atendo em casa ou no seu espaço.',
      foto: Fotos.ana, cor: Color(0xFFFFF1CC), resposta: 'responde em 1 h',
    ),
    Parceira(
      id: 'bia', nome: 'Bia Santos', iniciais: 'BS', negocio: 'Bia Social Media', area: 'Redes sociais',
      bairro: 'Samambaia', km: 7, arroba: '@biasocial', confianca: 80, seguidoras: 530, combinados: 4,
      bio: 'Cuido do Instagram de pequenos negócios: posts, stories e respostas.',
      foto: Fotos.bia, cor: Color(0xFFDDF5EA),
    ),
    Parceira(
      id: 'elis', nome: 'Elis Moura', iniciais: 'EM', negocio: 'Elis Make', area: 'Beleza',
      bairro: 'Guará', km: 9, arroba: '@elismake', confianca: 88, seguidoras: 710, combinados: 12,
      bio: 'Maquiadora para fotos, eventos e noivas.',
      foto: Fotos.elis, cor: Color(0xFFF3E8FA),
    ),
    Parceira(
      id: 'fatima', nome: 'Fátima Lima', iniciais: 'FL', negocio: 'Unhas da Fátima', area: 'Beleza',
      bairro: 'Ceilândia', km: 3, arroba: '@unhasdafatima', confianca: 76, seguidoras: 390, combinados: 6,
      bio: 'Manicure e pedicure em casa, com material esterilizado.',
      foto: Fotos.fatima, cor: Color(0xFFFFE9D6),
    ),
  ];

  static const ofertas = <Oferta>[
    Oferta(id: 'o1', parceiraId: 'carla', titulo: 'Aventais personalizados com a sua marca', trocaPor: 'doces para a inauguração do ateliê',
        foto: Fotos.aventais, categoria: 'Costura', tipo: TipoOferta.troca, valor: 160, destaque: true),
    Oferta(id: 'o2', parceiraId: 'ana', titulo: 'Ensaio de fotos para cardápio', trocaPor: 'doces para evento',
        foto: Fotos.ensaio, categoria: 'Fotos', tipo: TipoOferta.troca, valor: 250, destaque: true, horas: 3),
    Oferta(id: 'o3', parceiraId: 'bia', titulo: 'Gestão de Instagram por 1 mês', trocaPor: '',
        foto: Fotos.social, categoria: 'Redes', tipo: TipoOferta.venda, valor: 180),
    Oferta(id: 'o4', parceiraId: 'fatima', titulo: 'Manicure em casa para a equipe', trocaPor: 'bolo de aniversário',
        foto: Fotos.manicure, categoria: 'Beleza', tipo: TipoOferta.troca, valor: 120),
    Oferta(id: 'o5', parceiraId: 'elis', titulo: 'Maquiagem para fotos do negócio', trocaPor: 'kit de doces',
        foto: Fotos.maquiagem, categoria: 'Beleza', tipo: TipoOferta.troca, valor: 150),
  ];

  static Parceira parceira(String id) => parceiras.firstWhere((p) => p.id == id);
  static Oferta oferta(String id) => ofertas.firstWhere((o) => o.id == id);

  /// Categorias de serviço para o cadastro e o perfil.
  static const areas = <List<Object>>[
    ['Alimentação', Icons.cake_outlined],
    ['Fotografia', Icons.photo_camera_outlined],
    ['Costura', Icons.content_cut],
    ['Beleza', Icons.auto_awesome_outlined],
    ['Redes sociais', Icons.phone_iphone],
    ['Artesanato', Icons.palette_outlined],
    ['Moda e brechó', Icons.checkroom_outlined],
    ['Limpeza', Icons.cleaning_services_outlined],
    ['Aulas e reforço', Icons.menu_book_outlined],
    ['Cuidados', Icons.favorite_border_rounded],
    ['Consertos', Icons.build_outlined],
    ['Eventos e decoração', Icons.celebration_outlined],
    ['Saúde e bem-estar', Icons.spa_outlined],
    ['Design e marca', Icons.brush_outlined],
    ['Transporte e entrega', Icons.local_shipping_outlined],
    ['Outro', Icons.more_horiz],
  ];

  static const instituicoes = ['Rede Empreende DF', 'Sebrae Mulher DF', 'IFB Incubadora', 'Banco do Povo DF'];
  static const dominios = {
    'Rede Empreende DF': 'redeempreende.org.br',
    'Sebrae Mulher DF': 'sebraemulher.org.br',
    'IFB Incubadora': 'ifb.edu.br',
    'Banco do Povo DF': 'bancodopovo.df.gov.br',
  };
}
