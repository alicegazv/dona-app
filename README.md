# Dona · trocas que viram crédito

**Hackathon Conectadas · Desafio 1: Crédito sem Barreiras**
**Grupo MEW:** Alice, Aline, Quezia e Gabriela

A Dona é um aplicativo para microempreendedoras de baixa renda e prestadoras de serviço. Ela troca o que sabe fazer com outras empreendedoras verificadas (o bolo dela vale uma foto profissional), organiza o caixa do negócio e transforma cada combinado cumprido em histórico para conseguir **crédito justo**.

> **MVP em uma frase:** um app onde a empreendedora troca serviços com outras verificadas, e cada combinado vira histórico para conseguir crédito justo.

---

## Para a banca: como acessar (passo a passo)

### 1. Instalar o app no celular Android

1. No celular, abra este link: **https://github.com/alicegazv/dona-app/releases/latest/download/Dona.apk**
2. O arquivo `Dona.apk` (cerca de 52 MB) será baixado.
3. Toque no arquivo baixado. Se o Android pedir, permita **"Instalar apps desconhecidos"** para o navegador.
4. Toque em **Instalar** e depois em **Abrir**.

> O app funciona sem internet e sem servidor: os dados ficam guardados só no próprio celular (versão de demonstração). Funciona em Android 5.0 ou mais novo. Não há versão para iPhone.

### 2. Testar o app (roteiro de 5 minutos)

1. **Criar novo perfil:** na capa, toque em *Criar novo perfil* e siga os 5 passos:
   - e-mail (qualquer um, ex.: `banca@teste.com`) e uma senha com 8 ou mais caracteres, com letra e número (ex.: `banca2026`);
   - aceite o termo de compromisso;
   - vínculo institucional: escolha a instituição, use um e-mail com o domínio indicado (ex.: `banca@redeempreende.org.br`), toque em *Enviar código* e digite **482913**;
   - nome, negócio e categoria de serviço;
   - crie um anúncio ou toque em *Pular por agora*.
2. **Explorar → Cartas:** arraste a carta para a **direita** (negociar), **esquerda** (recusar) ou **cima** (super interesse). Toque nos lados da foto para ver a foto da parceira.
3. **Enviar uma proposta:** ao negociar, escreva a mensagem e envie. Na tela *Aguardando*, os botões **"Ver: aceitou"** e **"Ver: recusou"** mostram as duas respostas.
4. **Receber uma proposta:** em **Negócios**, toque na Elis Moura e escolha **Aceitar** ou **Recusar** (com motivo).
5. **Conversa e código:** abra a conversa, toque em *Confirmar combinado* e veja o código **DN-XXXX**. A troca entra sozinha no caixa.
6. **Vender com pagamento protegido:** Início → *Vender* → preencha → *Enviar link de pagamento* → copie ou envie o link.
7. **Minha empresa:** veja Caixa, Minhas vendas, Crédito justo (ensaio da parcela e passaporte), Selos, Cursos, Central de segurança e Acessibilidade.
8. **Acessibilidade:** ligue *Leitura em voz alta* para aparecer o botão de ouvir em todas as telas (toque de novo para parar), *Texto maior* e *Alto contraste*.
9. **Editar perfil:** Meu perfil → *Editar perfil* (foto, capa, descrição, dados da conta, excluir conta). No portfólio, toque num trabalho para editar ou excluir.

Para sair e entrar de novo: Minha empresa → *Sair da conta*, depois entre com o e-mail e a senha cadastrados.

### 3. Ver o protótipo no Figma

- **Protótipo navegável (página "HerHub · Certa"):** https://www.figma.com/design/nlGgnUVJn0sEvnRSgD5WwH/?node-id=244-2827
- Para clicar nas telas como num celular, abra o link e toque em **▶ Apresentar** (canto superior direito). Fluxos prontos:
  - **1 · App completo (cadastro e uso)**
  - **6 · Enviar proposta: aceita ou recusada**
  - **7 · Receber proposta: aceitar ou recusar**
  - **3 · Crédito justo**, **4 · Balanço PRO**, **5 · Acessibilidade**

> No Figma, as telas ainda usam o nome antigo do projeto (HerHub). O app instalado já usa a marca final, **Dona**.

### 4. Ler a documentação

- **Documentação completa do sistema:** [docs/DOCUMENTACAO.md](docs/DOCUMENTACAO.md)
  (problema, público, funcionalidades, fluxos, regras de negócio, arquitetura, segurança, acessibilidade, limites e próximos passos)

---

## Resumo do produto

| Pergunta | Resposta |
|---|---|
| **Quem é o público?** | Microempreendedoras de baixa renda e prestadoras de serviço, informais ou MEI, ligadas a instituições parceiras. |
| **Qual problema resolvemos?** | Elas empreendem, mas não têm dinheiro para investir nem histórico para o banco: o crédito é negado ou caro. |
| **Qual valor entregamos?** | Trocar serviços sem gastar dinheiro e transformar cada combinado em prova de boa pagadora. |
| **O que muda?** | Ela deixa de ser invisível para o banco e passa a ter um passaporte de crédito. |
| **Quem é beneficiado?** | Empreendedoras, instituições de microcrédito (emprestam com menos risco) e ONGs (20% das taxas). |
| **Como medimos?** | Trocas concluídas, dinheiro economizado, caixa em dia por 6 meses e passaportes aprovados. |
| **É seguro e inclusivo?** | Só entra quem tem vínculo verificado; todo combinado tem código; dinheiro guardado 7 dias (CDC); voz, texto maior e alto contraste. |
| **Como se mantém?** | Freemium: troca não paga em dinheiro; venda paga 7% (5% no plano PRO de R$ 9,90/mês); 20% de cada taxa vai para ONGs. |

---

## Para quem desenvolve

- **Tecnologia:** Flutter (Dart), Android. Dados locais com `shared_preferences`.
- **Pacotes:** `shared_preferences`, `flutter_tts` (voz), `image_picker` + `path_provider` (fotos), `share_plus` (enviar link).
- **APK automático:** a cada alteração na branch `main`, o GitHub Actions (`.github/workflows/apk.yml`) gera o APK e publica em **Releases**.
- **Rodar no computador:** com o Flutter instalado, `flutter create --platforms=android .` (só na primeira vez), depois `flutter pub get` e `flutter run`.
- **Estrutura:** veja a seção *Arquitetura* em [docs/DOCUMENTACAO.md](docs/DOCUMENTACAO.md).

## Créditos e avisos

- Pessoas, empresas, instituições, taxas e valores mostrados no app são **fictícios**. As fotos das parceiras foram geradas por IA (pessoas que não existem).
- Nenhum valor é cobrado e nenhum crédito é contratado pelo app (demonstração).
- Fonte do app: Liberation Sans (licença SIL OFL), com as mesmas medidas da Helvetica.

**Grupo MEW · Alice, Aline, Quezia e Gabriela · Hackathon Conectadas 2026 · Brasília**
