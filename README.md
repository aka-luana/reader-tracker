# Reader Tracker

Aplicativo de leitura diária: vários livros ao mesmo tempo, meta de minutos por dia, sequência de dias, registro de páginas e minutos em cada livro, estante de livros terminados (com nota) e retrospectiva.

## O que há neste repositório

| Pasta | O que é |
| --- | --- |
| `web/` | App web instalável (PWA). HTML, CSS e JavaScript puros, sem build. Dados no `localStorage`, com exportar e importar JSON. |
| `widget-claude/` | Widget de iPhone feito dentro do app Claude (`widget.js` e `widget.json`). Serve de referência de design para os widgets nativos. |
| `ios/` | App nativo Litto em Swift (etapas 0 e 1 do plano prontas). |
| `docs/PLANO-SWIFT.md` | Plano para transformar o app em um app nativo em Swift. |

## Rodar o app web

```sh
cd web
python3 -m http.server 8080
# abra http://localhost:8080
```

Para instalar no iPhone, publique a pasta `web/` em uma hospedagem estática com HTTPS e use Compartilhar > Adicionar à Tela de Início no Safari.

## Próximo passo

App nativo **Litto** em Swift (SwiftUI, SwiftData e WidgetKit), na pasta `ios/`. Veja `ios/README.md` e `docs/PLANO-SWIFT.md`.
