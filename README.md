<div align="center">
  <img src="app_meuviveiro/assets/icon/icone.png" alt="Logo Meu Viveiro" width="130" />

  # 🌱 Meu Viveiro
  ### Aplicativo Inteligente para Gestão de Plantas, Sementes (Sementoteca) e Eficiência Hídrica no Semiárido

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-Material%203-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Firebase-Firestore%20%7C%20Auth%20%7C%20Storage-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
    <img src="https://img.shields.io/badge/Android-APK%20v1.0-2D5A27?style=for-the-badge&logo=android&logoColor=white" alt="Android APK" />
  </p>

  <p>
    <a href="https://github.com/PabloBr4ndao/App-Meu-Viveiro/releases/download/v1.0/MeuViveiro.apk"><strong>📲 Baixar APK Funcional (Android)</strong></a> •
    <a href="https://youtu.be/-AWvnG_PX9E"><strong>🎥 Assistir Vídeo Demonstrativo</strong></a> •
    <a href="https://github.com/PabloBr4ndao/App-Meu-Viveiro"><strong>📂 Repositório Completo</strong></a>
  </p>
</div>

---

## 🔗 Links Rápidos do Projeto

| Recurso | Acesso Direto |
| :--- | :--- |
| **📂 Repositório no GitHub (Código-fonte e Materiais)** | https://github.com/PabloBr4ndao/App-Meu-Viveiro |
| **🎥 Vídeo do Aplicativo em Funcionamento (YouTube)** | https://youtu.be/-AWvnG_PX9E |
| **📲 Download Direto do APK Funcional (Android v1.0)** | https://github.com/PabloBr4ndao/App-Meu-Viveiro/releases/download/v1.0/MeuViveiro.apk |

---

## 🌍 Sobre o Projeto

O **Meu Viveiro** é uma solução móvel de Tecnologia da Informação e Comunicação (TIC) desenvolvida para a disciplina de **Educação Ambiental** da **Universidade Federal do Ceará (UFC — Campus Quixadá)**.

No contexto do semiárido nordestino e do bioma **Caatinga**, a escassez hídrica sazonal, as altas taxas de evapotranspiração e a falta de acompanhamento técnico frequentemente resultam em desperdício de água e alta mortalidade de mudas. O **Meu Viveiro** atua como um assistente educativo e operacional que combina **monitoramento agroclimático em tempo real**, **visão computacional por Inteligência Artificial** e um **banco de sementes digital (Sementoteca)** para incentivar a conservação da flora nativa e o uso racional da água.

---

## ✨ Funcionalidades Principais

* **🌿 Meu Viveiro (Inventário e Alertas Hídricos):** Cadastro de plantas e mudas com fotografia (câmera ou galeria), classificação obrigatória de origem (**Nativa da Caatinga** vs. **Exótica**), fase de desenvolvimento (*Muda* ou *Planta Adulta*), cálculo automático de intervalo de rega (`BEM-REGADA` vs. `REGA NECESSÁRIA!`) e seleção múltipla para **rega em lote**.
* **🌦️ Monitoramento Hidroclimático (OpenWeather API):** Consulta meteorológica em tempo real para Quixadá-CE (e coordenadas locais), cruzando temperatura ($T \ge 31^\circ\text{C}$), umidade relativa ($UR < 45\%$) e previsão de chuva para estimar a evapotranspiração, sugerir suspensão de rega em dias chuvosos ou recomendar janelas térmicas amenas (**06h–08h** ou **após 17h**) e uso de *mulching*.
* **📷 Scanner Botânico com IA (Pl@ntNet API v2):** Identificação taxonômica de folhas, flores, caules e mudas (`organs=auto`) pela câmera ou galeria do aparelho, exibindo nome popular, nome científico, nível de confiança e alerta ecológico de espécies nativas da Caatinga (*Umbuzeiro, Catingueira, Juazeiro, Angico-branco, Jurema-preta e Aroeira-do-sertão*), com importação direta para o viveiro.
* **📅 Perfil Fenológico e Timeline:** Histórico cronológico em nuvem para cada espécie com registros rápidos de **Rega**, **Adubação**, **Poda**, **Quebra de Dormência** e **Cobertura Morta (*Mulching*)**.
* **🌰 Sementoteca Digital:** Gestão de lotes de sementes (espécie, local/data de coleta, quantidade e protocolo de germinação) com botão **GERMINOU**, que converte automaticamente o lote germinado em uma nova muda ativa no *Meu Viveiro*.

---

## 🛠️ Stack Tecnológico e Arquitetura

O aplicativo segue arquitetura cliente-servidor em três camadas desacopladas:

* **Frontend Mobile:** Flutter SDK 3.x + Dart (Material Design 3), com pacotes `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `http`, `image_picker`, `geolocator`, `intl` e `flutter_launcher_icons`.
* **Backend-as-a-Service (BaaS):** Google Firebase (Autenticação Anônima automática para acesso sem barreiras, Cloud Firestore em tempo real com coleções isoladas por `uid` e Cloud Storage com fallback seguro).
* **APIs Externas:** OpenWeather API (dados climáticos) e Pl@ntNet API v2 (visão computacional botânica).
* **Design & Prototipação:** Figma (identidade visual em verde-floresta `#2D5A27` e fundo sálvia `#EBF2EA`).

### Estrutura de Pastas do Aplicativo

```text
App-Meu-Viveiro/
├── README.md
└── app_meuviveiro/
    ├── android/                   # Configurações nativas Android, permissões e ícones mipmap
    ├── assets/
    │   └── icon/icone.png         # Logomarca oficial do aplicativo Meu Viveiro
    ├── lib/
    │   ├── main.dart              # Inicialização Firebase, Auth anônimo e navegação principal
    │   ├── firebase_options.dart  # Configurações geradas via FlutterFire CLI
    │   ├── models/                # planta_model.dart e semente_model.dart
    │   ├── screens/               # viveiro_screen, scanner_screen, sementoteca_screen, perfil_planta_screen
    │   └── services/              # clima_service, scanner_service e database_service
    ├── test/
    │   └── widget_test.dart       # Suíte de testes unitários e de widgets (flutter test)
    └── pubspec.yaml               # Dependências e configuração do flutter_launcher_icons
```

---

## 📲 Instalação Rápida do APK (Sem Compilação)

Para testar o aplicativo imediatamente em um smartphone Android ou emulador no PC (**BlueStacks** ou **Android Studio**):

1. Baixe o instalador oficial diretamente pelo link:  
   👉 **[Download MeuViveiro.apk (v1.0)](https://github.com/PabloBr4ndao/App-Meu-Viveiro/releases/download/v1.0/MeuViveiro.apk)**
2. **No smartphone Android:** abra o arquivo `MeuViveiro.apk` baixado e autorize *"Instalar apps desconhecidos"* quando solicitado.
3. **No BlueStacks / Emulador Android:** arraste e solte o arquivo `MeuViveiro.apk` diretamente sobre a janela do emulador em execução.
4. Certifique-se de estar conectado à internet para carregar os dados climáticos, sincronizar o Firebase e consultar o Scanner IA.

---

## 💻 Guia de Replicação (Ambiente de Desenvolvimento)

### 1. Pré-requisitos
* **Git** e **Flutter SDK (3.x ou superior)** configurados no `PATH`.
* **Android Studio** com *Android SDK*, *Command-line Tools* e **NDK (Side by side) `28.2.13676358`**.
* **Node.js (LTS)** e **Firebase CLI** (caso deseje conectar a um novo projeto Firebase).
* **Windows:** ative o *Modo de Desenvolvedor* (`start ms-settings:developers`) e mantenha o projeto em um caminho **sem acentos ou caracteres especiais** (ex.: `C:\src\`) para evitar falhas no Gradle.

### 2. Clonagem, Dependências e Testes Automatizados

```bash
git clone [https://github.com/PabloBr4ndao/App-Meu-Viveiro.git](https://github.com/PabloBr4ndao/App-Meu-Viveiro.git)
cd App-Meu-Viveiro/app_meuviveiro
flutter pub get
dart run flutter_launcher_icons
flutter test
```

### 3. Configuração do Firebase e Chaves de API
1. No [Console do Firebase](https://console.firebase.google.com/), ative **Authentication (Login Anônimo)**, **Cloud Firestore** (`southamerica-east1`) e **Storage**.
2. Publique a regra de segurança definitiva no **Cloud Firestore**:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId}/{document=**} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```
3. Vincule seu projeto Firebase gerando `lib/firebase_options.dart`:
   ```bash
   firebase login
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure
   ```
4. Insira suas chaves de API nos arquivos de serviço:
   * **OpenWeather API:** constante `_apiKey` em `lib/services/clima_service.dart` ([obter chave](https://openweathermap.org/api)).
   * **Pl@ntNet API v2:** constante `_apiKey` em `lib/services/scanner_service.dart` ([obter chave](https://my.plantnet.org/)).

### 4. Execução Local e Compilação do APK

```bash
# Rodar em modo de depuração (emulador ou Android via USB)
flutter run

# Compilar o instalador Android (.apk) de produção
flutter build apk --release
```
O pacote gerado estará disponível em `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🧪 Validação Científica, Testes e Resultados

* **Validação Científica (Stakeholder):** Revisado pelo **Prof. Lucas da Silva (IFCE / LEEABC)**, que orientou a correção taxonômica voltada à flora nativa da Caatinga, a inclusão do cálculo de evapotranspiração, a adequação terminológica (*Meu Viveiro*), a criação da *Sementoteca* e o registro de *mulching* e quebra de dormência na timeline.
* **Testes Automatizados:** `flutter test` executado com **100% de aprovação** (3/3 casos de teste validando regras de ciclo hídrico e renderização).
* **Validação Prática com Usuários (8 participantes — UFC Quixadá e cultivo doméstico):**

| Tarefa Avaliada | Taxa de Sucesso | Tempo Médio |
| :--- | :---: | :---: |
| **T1:** Leitura do Painel Climático + Cadastro de Muda Nativa | 100% | 42s |
| **T2:** Identificação Botânica via Scanner IA (Pl@ntNet) | 87,5% | 28s |
| **T3:** Registro de Rega e *Mulching* na Timeline | 100% | 18s |
| **T4:** Cadastro de Sementes e Conversão em Muda (*Germinou*) | 100% | 35s |

* **Índice Geral de Usabilidade e Aplicabilidade (Escala Likert 1–5):** **4,78 / 5,0 (95,6% de aprovação)**.

---

## 🚀 Trabalhos Futuros

* Suporte a cache local (*offline-first*) para manejo em zonas rurais sem sinal contínuo.
* Notificações push/locais agendadas para as janelas térmicas ideais de rega (06h e 17h).
* Compilação e assinatura nativa para iOS (`.ipa`) via ambiente macOS/Xcode.
* Expansão da base taxonômica da Caatinga em parceria com o LEEABC/IFCE e campo de anotações livres na timeline.

---

## 👥 Equipe e Créditos Acadêmicos

Projeto desenvolvido na **Universidade Federal do Ceará (UFC) — Campus Quixadá** | Disciplina de **Educação Ambiental** (2026).

* **Desenvolvedores:**
  * **Antonio Weybson Martins de Souza** — Matrícula `610289`
  * **Pablo Brandão Passos** — Matrícula `539730`
* **Docente Orientador:** Prof. Paulo Armando Cavalcante Aguilar (UFC Quixadá)
* **Stakeholder Especialista:** Prof. Lucas da Silva (IFCE — Coordenador do LEEABC)
