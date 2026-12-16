# Plano: Reader Tracker em Swift

## 1. Objetivo

Levar o app web para um app nativo de iPhone, mantendo o design e as regras que já existem, e resolvendo o que o web e o widget do Claude não conseguiram:

- **Widget com os mesmos dados do app.** Hoje o widget e o app não conversam. No nativo, os dois leem o mesmo banco.
- **Lembrete de verdade.** Notificação diária no horário escolhido, que some se você já leu naquele dia.
- **Registrar sem abrir o app.** Botões do widget (+10 min, +10 págs) e um controle na Central de Controle.
- **Dados seguros.** Banco no aparelho, com sincronização pelo iCloud como etapa opcional.

## 2. Tecnologias

| Necessidade | Escolha | Por quê |
| --- | --- | --- |
| Interface | SwiftUI | Declarativa, parecida com como o `render()` do web já funciona |
| Dados | SwiftData | Modelos como structs anotadas, sem SQL |
| Widgets | WidgetKit + App Intents | Widgets interativos, Tela de Bloqueio e Controle |
| Gráficos | Swift Charts | Páginas por mês e tempo por livro |
| Lembretes | UserNotifications | Notificação local, sem servidor |
| Dados compartilhados | App Group | App e widget no mesmo banco |
| Sincronização (opcional) | CloudKit via SwiftData | iCloud do próprio usuário, sem servidor nosso |
| Projeto | XcodeGen (`project.yml`) | O projeto Xcode nasce de um arquivo de texto, fácil de versionar |
| Testes | Swift Testing / XCTest | Regras de sequência e estatística testadas |

Versão mínima sugerida: **iOS 17** (SwiftData e widgets interativos).

## 3. Visão geral

```
            +-------------------------- App Group --------------------------+
            |                  banco SwiftData compartilhado                |
            +------------------------------+--------------------------------+
                                           |
        +----------------+-----------------+-----------------+----------------+
        |                |                 |                 |                |
   App (SwiftUI)    Widgets (Home)    Tela de Bloqueio   Controle      Notificações
   Hoje / Livros /  anel, estante,    circular,          "Ler +10 min"  lembrete diário
   Retrospectiva    botões (Intents)  retangular, linha  (Intent)       (se ainda não leu)
```

## 4. Modelo de dados

Equivale ao que o web guarda em `books`, `logs` e `settings`.

```swift
import SwiftData

@Model
final class Book {
    var id: UUID
    var title: String
    var author: String
    var totalPages: Int        // 0 = desconhecido
    var currentPage: Int
    var startedAt: Date
    var finishedAt: Date?      // nil = ainda lendo
    var rating: Int            // 0 a 5
    var colorIndex: Int        // cor da lombada

    @Relationship(deleteRule: .cascade, inverse: \ReadingLog.book)
    var logs: [ReadingLog] = []

    var isFinished: Bool { finishedAt != nil }
}

@Model
final class ReadingLog {
    var date: Date             // dia do registro (início do dia)
    var pages: Int
    var minutes: Int
    var note: String
    var book: Book?
}
```

A meta diária fica em `@AppStorage` (compartilhado com o widget pelo App Group).

## 5. Regras de negócio a portar (com testes)

Estas são funções puras e viram a primeira coisa testada. Cada uma já existe em JavaScript no `web/index.html`.

| Regra | Origem no web | Em Swift |
| --- | --- | --- |
| Sequência de dias | `streak(days)` | `StreakCalculator.current(days:today:)` |
| Maior sequência | `bestStreak(days)` | `StreakCalculator.best(days:)` |
| Estimativa de término | `bookStats().eta` | `Book.estimatedDaysLeft` |
| Totais do período | `viewRetro()` | `RetrospectiveStats(period:logs:)` |
| Intensidade do mapa de calor | `l1` a `l4` | `HeatLevel(minutes:goal:)` |

Exemplo de teste (mesma ideia de um teste de tabela em Go):

```swift
@Test("sequência conta dias seguidos até hoje", arguments: [
    ([0, 1, 2], 3),    // hoje, ontem e anteontem
    ([1, 2],    2),    // hoje ainda aberto não quebra
    ([2, 3],    0),    // faltou ontem
])
func streak(daysAgo: [Int], expected: Int) {
    let days = Set(daysAgo.map { Calendar.current.date(byAdding: .day, value: -$0, to: .now)!.startOfDay })
    #expect(StreakCalculator.current(days: days, today: .now) == expected)
}
```

## 6. Telas (do web para SwiftUI)

| Web | SwiftUI |
| --- | --- |
| Barra de abas (Hoje, Livros, Retrospectiva) | `TabView` |
| Folhas que sobem de baixo | `.sheet` com `presentationDetents` |
| Cartão de livro com capa | `BookCard` |
| Estante de lombadas | `ShelfView` (`LazyVGrid` por prateleira) |
| Anel da meta | `Gauge` ou `Circle().trim` |
| Mapa de calor | `Grid` com 18 semanas |
| Páginas por mês, tempo por livro | `Swift Charts` (`BarMark`) |
| Confirmação em dois toques | `.confirmationDialog` |

Design: as cores do web (terracota, creme, cor por lombada) viram um `Assets.xcassets` com variações clara e escura, e as fontes ficam as do sistema (SF Rounded) para respeitar o Dynamic Type.

## 7. Widgets nativos

Os mesmos tamanhos que já desenhamos, agora lendo o banco real:

| Tamanho | Conteúdo |
| --- | --- |
| Small | Anel de minutos, sequência, botão +10 min |
| Medium | Anel, livro ativo, mini estante dos últimos 7 dias, botões |
| Large | Anel grande, livro ativo com Terminei, estante dos 7 dias, mapa de calor curto |
| Tela de Bloqueio | Circular (anel), retangular (3 linhas) e linha |
| Controle | "Ler +10 min" |

Cada botão é um `AppIntent` (por exemplo `LogReadingIntent`) que grava no mesmo banco e recarrega a linha do tempo do widget. O **livro ativo** passa a ser uma escolha de verdade (configuração do widget), sem depender de lista enviada no chat.

## 8. Etapas

Tamanho: P (pequena), M (média), G (grande).

| # | Etapa | Entrega | Tam. |
| --- | --- | --- | --- |
| 0 | Preparação | Projeto gerado por XcodeGen, bundle id, App Group, CI rodando testes | P |
| 1 | Domínio | Modelos, regras de sequência e estatísticas, com testes | M |
| 2 | App: Hoje | Anel, mensagem de incentivo, cartões de livros, registrar leitura | M |
| 3 | App: Livros | Adicionar livro, terminar com nota, estante, detalhes por livro | M |
| 4 | App: Retrospectiva | Totais, mapa de calor, gráficos, tempo por livro | M |
| 5 | Importação | Ler o JSON exportado pelo app web e criar livros e registros | P |
| 6 | Widgets | Small, medium, large, Tela de Bloqueio e Controle com Intents | G |
| 7 | Lembretes | Notificação diária que não dispara se a meta já foi batida | P |
| 8 | Sincronização | iCloud via CloudKit entre iPhone e iPad (opcional) | M |
| 9 | Polimento | Acessibilidade, Dynamic Type, modo escuro, ícone, textos em pt-BR | M |
| 10 | Distribuição | TestFlight e depois App Store | P |

Ordem recomendada: 0, 1, 2, 3, 5, 6, 7, 4, 9, 8, 10. Assim o app já fica usável no seu dia a dia depois da etapa 3 e ganha o widget em seguida.

## 9. Estrutura de pastas sugerida

```
ReaderTracker/
  project.yml                 # XcodeGen
  App/
    ReaderTrackerApp.swift
    Models/        Book.swift  ReadingLog.swift
    Domain/        StreakCalculator.swift  RetrospectiveStats.swift
    Features/
      Today/       TodayView.swift  BookCard.swift  LogSheet.swift
      Library/     LibraryView.swift  ShelfView.swift  FinishSheet.swift
      Retro/       RetroView.swift  HeatmapView.swift
      Settings/    SettingsView.swift  ImportFromJSON.swift
    Notifications/ ReminderScheduler.swift
  Widgets/
    ReadingWidget.swift  Provider.swift  LogReadingIntent.swift  ControlWidget.swift
  Shared/          Persistence.swift  Theme.swift   # usado por app e widgets
  Tests/           StreakTests.swift  StatsTests.swift
```

## 10. Decisões tomadas

- **App:** Litto (referência a literatura).
- **Mac:** sim. O Xcode ainda precisa ser instalado.
- **Conta de desenvolvedor:** nenhuma por enquanto (app instalado pelo Xcode, expira em 7 dias). Fica para depois.
- **iCloud:** fica para depois. O modelo já tem valores padrão em todos os campos, então não será preciso refazê-lo.
- **iOS mínimo:** 17.
- **Bundle id:** `com.akaluana.litto`. App Group (etapa 6): `group.com.akaluana.litto`.
- **Progresso:** etapas 0 e 1 concluídas (projeto, CI, modelos e regras com testes).

## 10.1 Decisões que ainda existiam (resolvidas acima)

1. **Mac com Xcode.** Compilar, testar no simulador e instalar no iPhone exige macOS e Xcode. Este ambiente de trabalho é Linux e não compila apps de iPhone. O código pode ser escrito aqui, mas a verificação precisa de um Mac ou de um runner macOS no GitHub Actions.
2. **Conta de desenvolvedor.** Conta gratuita instala no seu iPhone, mas o app expira a cada 7 dias. A conta paga (US$ 99 por ano) permite TestFlight, App Store, iCloud e App Group estável.
3. **Sincronização com iCloud.** Quer desde o começo ou depois? Ela muda o modelo de dados (tudo precisa ter valor padrão).
4. **Versão mínima do iOS.** O plano usa iOS 17.
5. **Nome e identificador.** Exemplo: nome "Leitura diária", bundle id `br.com.seunome.readertracker`.

## 11. Riscos

| Risco | Como tratar |
| --- | --- |
| Widget e app lendo o mesmo banco | Usar App Group desde a etapa 0 e testar cedo |
| Dados antigos do web | A etapa 5 importa o JSON exportado, sem perda |
| Mudar o banco depois de publicado | Versionar o schema do SwiftData desde o início |
| Sem Mac | Planejar CI em runner macOS e usar o simulador na nuvem só para testes |
