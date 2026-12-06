# HerHub (app Flutter)

App do Hackathon Conectadas · Desafio 1: Crédito sem Barreiras.
Trocas e vendas entre empreendedoras, caixa, crédito justo, cursos, segurança e acessibilidade.
Os dados ficam salvos só no celular (demonstração).

## Como baixar o APK

1. Toda vez que o código muda, o GitHub gera o APK sozinho (aba **Actions**).
2. Abra a aba **Releases** do repositório no celular e baixe `HerHub.apk`.
3. Instale, liberando "instalar apps de fontes desconhecidas".

## Fotos

Coloque as fotos em `assets/images/` com estes nomes (JPG):

| Arquivo | Onde aparece |
|---|---|
| marli.jpg | Foto da Marli (usuária) |
| carla.jpg, ana.jpg, bia.jpg, elis.jpg, fatima.jpg | Fotos das parceiras |
| aventais.jpg | Aventais da Carla |
| ensaio.jpg | Ensaio de fotos da Ana |
| social.jpg | Instagram da Bia |
| doces.jpg | Doces da Marli (capa e anúncio) |
| bolo.jpg | Bolo de festa (portfólio) |
| manicure.jpg | Manicure da Fátima |
| maquiagem.jpg | Maquiagem da Elis |

Sem a foto, o app mostra as iniciais ou um ícone no lugar.

## Telas (iguais ao Figma "HerHub · Certa")

01 Boas-vindas · 02 Início · 03 Explorar · 04 Cartas · 05 Perfil da parceira · 06 Conversa com código ·
07 Crédito justo · 08 Ensaio da parcela · 09 Passaporte · 10 Assinatura PRO · 11 Minha empresa ·
12 Negociação iniciada · 13–17 Cadastro em 5 passos · 18 Central de segurança · 19 Denunciar ·
20 Cursos · 21 Aula com áudio · 22–23 Balanço e lucro/perdas · 24 Acessibilidade · 25 Negócios ·
26 Meu perfil · 27 Venda protegida · 28 Minhas vendas · 29 Avaliar · 30 Selos · 31 Mini-curso ·
32 Impacto social · 33 Caixa e estorno · 34–40 Enviar, aceitar e recusar propostas.

## Regras de negócio (lib/rules.dart)

- Taxa por venda: 7% no grátis, 5% no PRO (R$ 9,90/mês; compensa a partir de R$ 495/mês).
- 20% de toda taxa vai para ONGs.
- Pagamento guardado 7 dias (CDC, art. 49); devolução no prazo sem taxa; libera no dia 8.
- Troca: 5% em créditos (3% fundo de garantia, 2% serviços doados).
- Destaque = indicador ÷ 10 + 15 por selo + nota × 10; destaque a partir de 150.
- MEI: teto de R$ 81.000, aviso em 80%; nada é apagado no caixa, só estornado.
