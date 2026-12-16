# Litto (iOS)

App nativo em SwiftUI e SwiftData. Veja o plano completo em `../docs/PLANO-SWIFT.md`.

## Pastas

- `LittoCore/`: pacote Swift com as regras do app (sequência, estatísticas, mapa de calor, estimativas, mensagem de incentivo). Sem UI e sem banco, testado com `swift test` em qualquer sistema.
- `Litto/`: o app (modelos SwiftData e telas).
- `LittoTests/`: testes do app.
- `project.yml`: descreve o projeto do Xcode (XcodeGen).

## Abrir no Xcode (primeira vez)

1. Instale o **Xcode** pela Mac App Store (gratuito, é a IDE da Apple para apps de iPhone). Abra uma vez e aceite a licença.
2. Instale o XcodeGen e gere o projeto:
   ```sh
   brew install xcodegen
   cd ios
   xcodegen
   open Litto.xcodeproj
   ```
3. No Xcode, escolha um simulador de iPhone na barra de cima e aperte o botão de play.

O arquivo `Litto.xcodeproj` é gerado a partir do `project.yml` e não vai para o Git.

## Rodar no seu iPhone (sem conta paga)

1. Em Xcode > Settings > Accounts, entre com o seu Apple ID.
2. Clique no projeto Litto > Signing & Capabilities, marque "Automatically manage signing" e escolha seu nome em Team.
3. Conecte o iPhone, ative o Modo Desenvolvedor (Ajustes > Privacidade e Segurança) e escolha o aparelho no lugar do simulador.

Com conta gratuita o app expira em 7 dias e precisa ser instalado de novo pelo Xcode.

## Identificadores

- Bundle id: `com.akaluana.litto`. É o "endereço" único do app, escrito do domínio ao nome. Não precisa existir um site.
- App Group (etapa dos widgets): `group.com.akaluana.litto`.

## Testes

```sh
cd LittoCore && swift test          # regras, roda em qualquer sistema
cd .. && xcodegen && xcodebuild test -scheme Litto -destination 'platform=iOS Simulator,name=iPhone 15'
```
