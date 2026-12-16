# MediLembrete

Aplicativo Flutter para organizar medicamentos e receber lembretes diários nos horários cadastrados.

## Funcionalidades

- Cadastro e login com e-mail e senha pelo Firebase Authentication.
- Cadastro de medicamentos com nome, tipo, dosagem, período de uso e horários.
- Lembretes locais recorrentes para cada horário, com opção de ativar ou desativar.
- Busca, edição e exclusão de medicamentos.
- Perfil com edição do nome e foto escolhida no dispositivo.

## Tecnologias

- Flutter e Dart (`^3.8.1`).
- Firebase Authentication para autenticação.
- Cloud Firestore para uma cópia dos medicamentos na nuvem.
- Hive para armazenamento local dos medicamentos e dos dados do perfil.
- `flutter_local_notifications` e `timezone` para os lembretes.

## Requisitos

- Flutter instalado com suporte ao Dart 3.8.1 ou superior, dentro da faixa aceita pelo projeto.
- Android Studio e um emulador ou dispositivo Android para executar no Android.
- Xcode em um Mac para executar ou compilar a versão iOS.
- Um projeto Firebase com Authentication e Cloud Firestore habilitados.

## Configuração do Firebase

O projeto contém arquivos de configuração Firebase gerados para desenvolvimento. Para usar outro projeto Firebase:

1. Crie um projeto no [Firebase Console](https://console.firebase.google.com/).
2. Ative o provedor **E-mail/senha** em Authentication.
3. Crie um banco Cloud Firestore e configure regras para que cada usuário acesse apenas os próprios dados.
4. Instale o FlutterFire CLI, se ainda não estiver instalado:

   ```bash
   dart pub global activate flutterfire_cli
   ```

5. No diretório `med_lembrete_app`, associe o app ao projeto:

   ```bash
   flutterfire configure
   ```

O comando gera/atualiza `lib/firebase_options.dart` e a configuração das plataformas selecionadas. No Android, confirme também a configuração do Google Services em `android/app`.

Os medicamentos são gravados em `users/{uid}/medicines` no Firestore. As regras do banco devem validar que o usuário autenticado (`request.auth.uid`) corresponde ao `{uid}` do caminho.

## Executar

Na raiz do repositório:

```bash
cd med_lembrete_app
flutter pub get
flutter run
```

Para verificar o código Dart:

```bash
flutter analyze
```

Para gerar um APK Android de release:

```bash
flutter build apk --release
```

## Arquitetura

O código principal fica em `med_lembrete_app/lib`:

```text
lib/
├── core/                  # Constantes, formatação e modelo de usuário
├── data/repositories/     # Persistência local e sincronização com Firestore
├── pages/                 # Telas de autenticação, medicamentos e perfil
├── services/              # Agendamento e cancelamento de notificações
├── widgets/               # Componentes compartilhados pelas telas
├── firebase_options.dart  # Configuração Firebase gerada pelo FlutterFire
└── main.dart              # Inicialização do Hive, Firebase e notificações
```

As telas usam `MedicineRepository` para criar, atualizar e excluir medicamentos. O repositório grava no Hive e tenta manter uma cópia no Firestore. O Hive é a fonte lida pelo app; atualmente não há rotina de baixar ou mesclar medicamentos do Firestore ao entrar em outra instalação ou dispositivo.

`NotificationService` concentra a configuração das notificações locais. Os horários são interpretados no fuso `America/Sao_Paulo`. No Android, o app solicita permissão de notificações e configura o receiver para restaurar lembretes após reinicialização do aparelho.

## Estrutura do repositório

- `README.md`: documentação do projeto.
- `med_lembrete_app/`: aplicativo Flutter.
- `med_lembrete_app/android/`: configuração Android.
- `med_lembrete_app/ios/`: configuração iOS.
