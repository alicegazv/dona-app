# Documentação do sistema Dona

**Hackathon Conectadas · Desafio 1: Crédito sem Barreiras**
**Grupo MEW:** Alice, Aline, Quezia e Gabriela
**Versão:** 1.0 (MVP de demonstração) · dezembro de 2026

---

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Problema e público](#2-problema-e-público)
3. [Proposta de valor](#3-proposta-de-valor)
4. [Como acessar](#4-como-acessar)
5. [Funcionalidades](#5-funcionalidades)
6. [Fluxos principais](#6-fluxos-principais)
7. [Regras de negócio](#7-regras-de-negócio)
8. [Arquitetura técnica](#8-arquitetura-técnica)
9. [Segurança e privacidade](#9-segurança-e-privacidade)
10. [Acessibilidade e inclusão](#10-acessibilidade-e-inclusão)
11. [Identidade visual](#11-identidade-visual)
12. [Indicadores de impacto](#12-indicadores-de-impacto)
13. [Modelo de sustentação](#13-modelo-de-sustentação)
14. [Limitações do MVP e próximos passos](#14-limitações-do-mvp-e-próximos-passos)
15. [Mapa de telas](#15-mapa-de-telas)

---

## 1. Visão geral

A **Dona** é um aplicativo Android para microempreendedoras trocarem serviços entre si, venderem com pagamento protegido, organizarem o caixa do negócio e construírem um histórico que abre a porta do **crédito justo**.

O nome e o logo representam a ideia central: os dois círculos que se encontram formam o "o" de Dona, uma troca entre mulheres.

**MVP em uma frase:** um app onde a empreendedora troca serviços com outras verificadas, e cada combinado vira histórico para conseguir crédito justo.

**O "arroz e feijão" do projeto:** trocar + registrar = histórico que abre a porta do crédito.

---

## 2. Problema e público

### Público

Microempreendedoras de **baixa renda** e **prestadoras de serviço** (doces, costura, beleza, fotografia, redes sociais, limpeza, aulas, consertos e outras), informais ou MEI, ligadas a instituições parceiras (incubadoras, programas de apoio, cooperativas de crédito). Inclui mulheres cis e trans.

### Problema

- Elas têm habilidade, mas **não têm dinheiro sobrando** para investir no negócio (fotos, embalagens, divulgação).
- Não têm **histórico de crédito formal**: o banco não conhece o negócio delas, nega o crédito ou cobra juros altos.
- Muitas financiam o negócio no **cartão de crédito**, a modalidade mais cara.
- O caixa costuma ser **misturado** com o dinheiro da casa, e elas ficam expostas a **golpes** (comprovante falso, pagamento adiantado).

### Persona

**Marli**, 42 anos, faz bolos em Ceilândia (DF). Precisa de fotos para o cardápio, mas não tem R$ 250. A **Ana** é fotógrafa e precisa de doces para um evento. Uma tem o que a outra precisa, e nenhuma das duas existe para o banco.

---

## 3. Proposta de valor

> Nós ajudamos **microempreendedoras de baixa renda** que enfrentam **falta de dinheiro e de histórico de crédito** por meio de **trocas de serviços com combinado registrado** para alcançar **crédito justo e um negócio que cresce sem dívida cara**.

| Antes | Com a Dona |
|---|---|
| Precisa de dinheiro para investir | Troca o que sabe fazer |
| Combinado "de boca", sem prova | Todo combinado tem código **DN-XXXX** |
| Caixa misturado e sem controle | Caixa com lançamentos, estorno e limite do MEI |
| Invisível para o banco | Passaporte de crédito com histórico comprovado |
| Medo de golpe | Vínculo verificado, pagamento guardado 7 dias e denúncia sigilosa |

---

## 4. Como acessar

| O quê | Onde |
|---|---|
| **App (APK Android)** | https://github.com/alicegazv/dona-app/releases/latest/download/Dona.apk |
| **Protótipo no Figma** | https://www.figma.com/design/nlGgnUVJn0sEvnRSgD5WwH/?node-id=244-2827 (botão ▶ Apresentar) |
| **Código-fonte** | https://github.com/alicegazv/dona-app |

**Instalação:** abra o link do APK no celular Android, baixe, toque no arquivo e permita "Instalar apps desconhecidos". O passo a passo de teste está no [README](../README.md).

**Dados de teste:**
- E-mail e senha: os que você criar no cadastro (senha com 8+ caracteres, letra e número).
- E-mail institucional: use o domínio pedido na tela (ex.: `@redeempreende.org.br`).
- Código de vínculo: **482913** (qualquer código de 6 números é aceito na demonstração).

---

## 5. Funcionalidades

### 5.1 Conta e perfil
- **Capa animada** com entrar (e-mail ou celular + senha) e criar novo perfil.
- **Cadastro em 5 passos:** conta (validação de e-mail e força da senha em tempo real), termo de compromisso com 8 combinados, vínculo institucional (e-mail da instituição + código), dados da empresa (16 categorias de serviço) e primeiro anúncio.
- **Editar perfil:** foto, capa, nome, negócio, descrição, Instagram, bairro, categoria, forma de negociar, e-mail e celular.
- **Excluir conta** e **sair da conta**.
- **Portfólio:** postar trabalhos com foto (galeria ou câmera), editar nome, trocar foto e excluir.
- **Anúncios:** criar, editar e excluir (troca ou venda).

### 5.2 Explorar e negociar
- **Lista** com busca e filtros por categoria.
- **Cartas** no formato do Tinder: foto em tela cheia, informações sobre a foto, arrastar para negociar, recusar ou dar super interesse (1 por dia), voltar a carta anterior e ver o perfil.
- **Perfil da parceira:** serviço, portfólio, avaliações, seguir, denunciar.
- **Enviar proposta:** escolher o que oferece (um dos seus anúncios, dinheiro ou troca + diferença) e escrever a mensagem.
- **Receber proposta:** aceitar ou recusar com motivo e mensagem gentil.
- **Conversa** com código do combinado, confirmação pelas duas e avaliação.

### 5.3 Dinheiro e negócio
- **Venda protegida:** cálculo da taxa, valor a receber, parte para ONGs, linha do tempo de 7 dias e **link de pagamento** para copiar ou enviar pelo WhatsApp.
- **Minhas vendas:** guardado x liberado, reenviar link, registrar devolução e liberar.
- **Meu caixa:** entradas e saídas, **estorno** (nada é apagado) e acompanhamento do **limite anual do MEI**.
- **Painel do dinheiro (PRO):** lucro ou prejuízo por quinzena, mês, semestre e ano, e "para onde foi o dinheiro".
- **Assinatura PRO** (demonstração, sem cobrança).

### 5.4 Crédito justo
1. **Construa seu histórico:** vínculo, termo, combinados e cursos viram pontos de confiança.
2. **Ensaie a parcela:** a empreendedora informa quanto sobra por mês, simula o crédito e guarda o valor da parcela por 4 semanas.
3. **Passaporte de crédito:** resumo verificável (código PC-XXXX) com vínculo, pontos, combinados, sobra mensal e ensaio, para levar à instituição parceira.

### 5.5 Aprender, proteger e acessibilidade
- **Cursos curtos com áudio** e teste no final (+5 pontos de confiança por curso).
- **Mini-curso Segurança Digital** (5 perguntas; 4 acertos dão o selo).
- **Central de segurança:** verificar códigos DN e PC, lista de cuidados e denúncias.
- **Denunciar** (sigiloso).
- **Selos e destaque** com critérios objetivos.
- **Seu impacto social:** quanto foi para ONGs e votação das causas do semestre.
- **Acessibilidade:** leitura em voz alta (opcional, com botão de parar), texto maior e alto contraste.

---

## 6. Fluxos principais

### 6.1 Cadastro
```
Capa → Criar novo perfil → Conta (e-mail + senha) → Termo de compromisso
     → Vínculo institucional (e-mail + código) → Sua empresa (nome, negócio, categoria)
     → Primeiro anúncio (ou pular) → Início
```

### 6.2 Enviar proposta
```
Explorar (lista ou cartas) → arrastar para a direita / "Quero negociar"
  → Enviar proposta → Aguardando resposta
      ├─ Parceira aceitou → Negociação iniciada (confete) → Conversa → Confirmar combinado (código DN)
      └─ Parceira recusou → Mensagem dela + parceiras parecidas → Nova proposta ou Explorar
```

### 6.3 Receber proposta
```
Negócios → proposta recebida
  ├─ Aceitar → Proposta aceita (código DN) → Conversa
  └─ Recusar → Escolher motivo + mensagem → Recusa enviada
```

### 6.4 Venda protegida
```
Início → Vender → item, cliente e valor → Enviar link de pagamento
  → Link (copiar ou enviar) → Minhas vendas: Guardado (7 dias)
      ├─ Devolver (sem taxa)
      └─ Liberar (dia 8) → entra no caixa: venda + taxa (parte para ONGs)
```

### 6.5 Crédito justo
```
Crédito justo → Passo 1 (pontos ≥ 30) → Ensaio da parcela (sobra mensal, valor, prazo, 4 semanas)
  → Passaporte de crédito (código PC) → Enviar à instituição parceira
```

---

## 7. Regras de negócio

Todas as regras estão em `lib/rules.dart` e `lib/state.dart`.

### 7.1 Planos e taxas
| Plano | Mensalidade | Taxa por venda |
|---|---|---|
| Grátis | R$ 0 | 7% |
| PRO | R$ 9,90 | 5% |

O PRO compensa a partir de **R$ 495 em vendas por mês** (2% de R$ 495 = R$ 9,90).

### 7.2 Pagamento protegido
- O dinheiro da venda fica **guardado 7 dias** (prazo de arrependimento, Código de Defesa do Consumidor, art. 49).
- Se a cliente desistir nesse prazo, recebe tudo de volta e a vendedora **não paga taxa**.
- No **dia 8** o valor é liberado e entra no caixa (venda como receita, taxa como despesa).

### 7.3 Trocas
- Não há cobrança em dinheiro sobre troca.
- Referência: 5% em créditos por troca (3% para o fundo de garantia e 2% em serviços doados a ONGs).
- A troca confirmada entra no caixa e **conta no faturamento do MEI**.

### 7.4 Fundo social
- **20% de toda taxa em dinheiro** vai para ONGs parceiras (ex.: venda de R$ 100 no grátis → taxa R$ 7 → R$ 1,40 para ONGs).
- As causas são escolhidas por votação das usuárias a cada semestre.

### 7.5 Pontos de confiança (0 a 100)
| Ação | Pontos |
|---|---|
| Cadastro com vínculo e termo | 30 |
| Combinado confirmado | +5 |
| Curso concluído | +5 |
| Proposta recebida aceita | +2 |

Níveis: Bronze (< 50), Prata (50+), Ouro (70+), Diamante (90+).

### 7.6 Selos
| Selo | Critério |
|---|---|
| Segurança Digital | 4 de 5 acertos no mini-curso |
| Rede de 10 | 10 trocas concluídas |
| Embaixadora | 10 empreendedoras indicadas |
| Bem avaliada | média 4,5 ou mais com pelo menos 5 avaliações |
| Contas em dia | lançamentos nos últimos 6 meses seguidos |
| Apoiadora social | R$ 20 ou mais gerados para ONGs |

### 7.7 Destaque
`pontos = indicador financeiro ÷ 10 + 15 × selos + nota média × 10`
A partir de **150 pontos**, o perfil aparece primeiro no Explorar e nas cartas.
O indicador financeiro (0 a 1000) considera meses com lançamentos, quantidade de lançamentos, vendas liberadas, semanas de ensaio e cursos.

### 7.8 MEI e caixa
- Teto anual do MEI: **R$ 81.000**; aviso ao chegar em **80%**.
- Faturamento = vendas + trocas do ano.
- **Nada é apagado:** para corrigir, usa-se **Estornar**, que cria um lançamento contrário e mantém o original, como a contadora precisa.

### 7.9 Crédito
- Parcela calculada pela tabela Price, com taxa de exemplo de **2,9% ao mês**.
- A parcela deve usar **no máximo um terço** do que sobra por mês.
- O ensaio é concluído com 4 semanas registradas e pelo menos 3 com valor guardado.
- A pré-aprovação só aparece quando a parcela cabe na sobra informada.

---

## 8. Arquitetura técnica

### 8.1 Tecnologias
| Item | Escolha |
|---|---|
| Linguagem / framework | Dart / Flutter (Material 3) |
| Plataforma | Android (APK) |
| Armazenamento | `shared_preferences` (JSON local, no próprio celular) |
| Voz | `flutter_tts` (pt-BR) |
| Fotos | `image_picker` + `path_provider` (galeria/câmera, cópia no armazenamento do app) |
| Compartilhar | `share_plus` (link de pagamento) |
| Build | GitHub Actions → APK publicado em Releases |

### 8.2 Estrutura de pastas
```
lib/
├── main.dart            App, tema, texto maior e alto contraste
├── theme.dart           Cores da marca e estilos (classe HH)
├── rules.dart           Regras oficiais: taxas, retenção, parcela, destaque, MEI
├── state.dart           Estado do app (AppState) e persistência local
├── data.dart            Parceiras e ofertas fictícias, categorias, instituições
├── widgets.dart         Componentes: botões, cartões, logo, voz, fotos, animações
└── screens/
    ├── onboarding.dart  Capa/login, cadastro em 5 passos, criar anúncio
    ├── home.dart        Menu inferior e Início
    ├── explore.dart     Explorar (lista e cartas) e perfil da parceira
    ├── negotiation.dart Negócios, conversa, propostas (enviar, aceitar, recusar), avaliação
    ├── credit.dart      Crédito justo, ensaio da parcela, passaporte
    ├── business.dart    Minha empresa, perfil, editar perfil, PRO, balanço, selos,
    │                    impacto, venda protegida, minhas vendas, caixa
    └── safety.dart      Segurança, denúncia, mini-curso, cursos, aula, acessibilidade
assets/
├── images/              Fotos fictícias (geradas por IA) e ilustração da capa
├── fonts/               Liberation Sans (equivalente à Helvetica)
└── icon/                Ícone do app em vários tamanhos
.github/workflows/apk.yml  Geração automática do APK
```

### 8.3 Estado e dados
- `AppState` (um `ChangeNotifier`) guarda conta, perfil, propostas, conversas, caixa, vendas, cursos, selos e preferências de acessibilidade.
- Cada alteração chama `salvar()`, que grava tudo em JSON no `shared_preferences`.
- As telas acessam o estado com `AppScope.of(context)`.
- **Dados fictícios:** só as outras pessoas (Carla, Ana, Bia, Elis e Fátima) são fictícias. A conta da usuária começa vazia.

### 8.4 Como gerar o APK
- **Automático:** cada alteração na branch `main` dispara o workflow, que cria a pasta Android, aplica nome, ícone e permissão de voz, roda `flutter build apk --release` e publica `Dona.apk` em Releases.
- **No computador:** Flutter estável instalado → `flutter create --platforms=android .` (primeira vez) → `flutter pub get` → `flutter run` ou `flutter build apk`.

---

## 9. Segurança e privacidade

- **Acesso só por vínculo institucional:** e-mail da instituição + código.
- **Termo de compromisso** com 8 combinados (cumprir, ser honesta, negociar pelo app, sinal de até 50%, respeito, proteger dados, vínculo, consequências).
- **Senha** guardada como resumo (hash), não em texto puro.
- **Código em todo combinado (DN-XXXX)** e no passaporte (PC-XXXX), verificáveis na Central de segurança.
- **Pagamento protegido** de 7 dias, com devolução sem taxa.
- **Denúncia sigilosa** por perfil ou conversa.
- **Educação contra golpes:** cursos e mini-curso de Segurança Digital.
- **LGPD:** consentimento no cadastro; dados só no celular; exclusão de conta apaga tudo.

> Na versão real, a retenção do pagamento seria feita por um intermediador com custódia e split, e a Dona não guardaria dinheiro em conta própria.

---

## 10. Acessibilidade e inclusão

- **Leitura em voz alta opcional:** quando ligada, aparece o botão de ouvir em todas as telas, que vira **"parar"** enquanto fala. Pode ler cada tela ao abrir e escolher a velocidade da voz.
- **Texto maior** (respeita também o tamanho de fonte do celular).
- **Alto contraste** em todo o app.
- **Leitor de tela (TalkBack):** botões e imagens com rótulos.
- **Linguagem simples** e uma ação principal por tela, com botões grandes (44 px ou mais).
- **Sem medo de errar:** mensagens como "Uma recusa não tira seus pontos" e "Nada é cobrado agora".

---

## 11. Identidade visual

| Elemento | Valor |
|---|---|
| Nome | **Dona** |
| Logo | "d" + dois círculos que se encontram (o "o") + "na" |
| Rosa Dona | `#F0457A` |
| Rosa forte | `#C8195A` |
| Rosa claro | `#FFB8CC` |
| Preto | `#141414` |
| Azul (selo de verificada) | `#2F7BF5` |
| Fonte | Helvetica Bold em minúsculas (no app: Liberation Sans, mesmas medidas) |

---

## 12. Indicadores de impacto

| Indicador | O que mostra |
|---|---|
| Trocas concluídas | uso real e confiança na rede |
| Dinheiro economizado com trocas | valor entregue sem gastar |
| Caixa em dia por 6 meses | organização financeira |
| Passaportes de crédito aprovados | acesso a crédito justo |
| Valor destinado a ONGs | impacto social |

---

## 13. Modelo de sustentação

- **Freemium:** trocas e caixa grátis; taxa de 7% só em vendas pelo app.
- **Plano PRO (R$ 9,90/mês):** taxa de 5%, painel do dinheiro, destaque e cursos completos.
- **Parcerias:** instituições de microcrédito recebem empreendedoras com histórico comprovado (menos risco).
- **Impacto:** 20% de cada taxa vai para ONGs escolhidas pelas usuárias.

---

## 14. Limitações do MVP e próximos passos

### Limitações (demonstração)
- Os dados ficam só no celular: não há servidor nem conversa real entre dois aparelhos.
- As respostas das parceiras são simuladas (botões "Ver: aceitou / recusou").
- O link de pagamento é de exemplo; nada é cobrado.
- Instituições, taxas e o crédito pré-aprovado são fictícios.

### Próximos passos
1. Servidor e banco de dados (ex.: Firebase) para várias usuárias reais e chat em tempo real.
2. Intermediador de pagamento com custódia e split.
3. Piloto com uma instituição parceira no DF.
4. Versão para iPhone.

---

## 15. Mapa de telas

| Área | Telas |
|---|---|
| Entrada | Capa (entrar e criar perfil), Criar conta, Termo, Vínculo, Sua empresa, Criar anúncio |
| Início | Painel de confiança, atalhos, caminho do crédito, parceiras em destaque |
| Explorar | Lista, Cartas, Perfil da parceira, Denunciar |
| Negociar | Enviar proposta, Aguardando, Negociação iniciada, Proposta recusada, Proposta recebida, Proposta aceita, Recusar com motivo, Recusa enviada, Conversa, Avaliar |
| Negócios | Parceiras recentes, em conversa, confirmados |
| Empresa | Minha empresa, Meu perfil, Editar perfil, Editar anúncio, Caixa, Minhas vendas, Venda protegida, Painel do dinheiro, Assinatura PRO, Selos, Impacto social |
| Crédito | Crédito justo, Ensaio da parcela, Passaporte de crédito |
| Aprender e proteger | Cursos, Aula com áudio, Mini-curso Segurança Digital, Central de segurança, Acessibilidade |

---

**Grupo MEW · Alice, Aline, Quezia e Gabriela · Hackathon Conectadas 2026 · Brasília**
