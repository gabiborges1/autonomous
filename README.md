# Autonomous

> Plataforma completa de gestão automotiva para iOS — manutenção preventiva, histórico, marketplace e muito mais.

---

## Sobre o projeto

**Autonomous** é um aplicativo iOS que centraliza tudo que um dono de carro precisa. O usuário cadastra seu veículo, acompanha a saúde de cada componente por quilometragem e tempo, registra manutenções, agenda serviços e em breve poderá comprar peças e encontrar mecânicos diretamente pelo app.

O design é inspirado em produtos de luxo — tema escuro total, tipografia Georgia serif, identidade visual construída em torno do símbolo **Λ** da marca.

---

## Funcionalidades

### Implementadas
| Funcionalidade | Descrição |
|---|---|
| Splash screen | Animação de abertura com o logo Λ |
| Cadastro de veículo | Fluxo em 4 etapas: marca, modelo, ano, quilometragem |
| Foto do veículo | Seleção da galeria via PhotosPicker |
| Saúde do veículo | Score geral (0–100%) calculado por km e tempo desde cada serviço |
| Saúde Preventiva | Cards individuais por componente com barra de desgaste colorida |
| Controle Preventivo | Toggles por item; ao ativar, registra data e km do último serviço |
| Atualizar quilometragem | Toque no card de km para atualizar o odômetro |
| Adicionar sintoma | Registra problema por categoria (motor, freios, suspensão…) |
| Histórico | Timeline agrupada por data com todos os eventos do veículo |
| Agendamentos | Tela de agendamentos com estado vazio e FAB + |
| Marketplace | Stub preparado para fase seguinte |

### Roadmap
- [ ] **Fase 3** — Agendamentos completos (criar, editar, cancelar)
- [ ] **Fase 4** — Marketplace de peças com filtro por veículo
- [ ] **Fase 5** — Busca de mecânicos por localização
- [ ] **Fase 6** — Compra e venda de veículos

---

## Tech stack

| Camada | Tecnologia |
|---|---|
| UI | SwiftUI |
| Persistência | SwiftData |
| Arquitetura | MVVM |
| Imagens | PhotosUI (PhotosPicker) |
| Mínimo iOS | 17.0 |
| Linguagem | Swift 6 |

---

## Estrutura do projeto

```
Autonomous/
├── AutonomousApp.swift              # Entry point — ModelContainer + SplashView
├── DesignSystem.swift               # Cores, tipografia, estilos, componentes
│
├── Models/
│   ├── Car.swift                    # Veículo (marca, modelo, km, foto, saúde)
│   ├── MaintenanceItem.swift        # Item de manutenção (intervalo km/dias)
│   ├── MaintenanceRecord.swift      # Registro histórico de serviço
│   └── Appointment.swift            # Agendamento de serviço
│
└── Views/
    ├── Splash/
    │   └── SplashView.swift         # Tela de abertura com logo animado
    ├── Home/
    │   ├── HomeView.swift           # Dashboard principal
    │   ├── AddVehicleView.swift     # Onboarding de veículo (4 etapas)
    │   ├── AddSymptomView.swift     # Registro de sintoma/problema
    │   └── UpdateMileageView.swift  # Atualização de quilometragem
    ├── VehicleHealth/
    │   └── VehicleHealthView.swift  # Saúde por componente
    ├── PreventiveControl/
    │   └── PreventiveControlView.swift
    ├── Appointments/
    │   └── AppointmentsView.swift
    ├── History/
    │   └── HistoryView.swift
    ├── Marketplace/
    │   └── MarketplaceView.swift
    └── Components/
        └── CarImageView.swift       # PhotosPicker com fallback
```

---

## Design system

### Paleta de cores

| Token | Hex | Uso |
|---|---|---|
| `appBackground` | `#0D0D0D` | Fundo geral |
| `appSurface` | `#1C1C1E` | Cards e painéis |
| `appSurface2` | `#2B2B2E` | Campos, barras inativas |
| `healthGreen` | `#34C759` | Componente saudável (< 50% desgaste) |
| `healthYellow` | `#FF9F0A` | Atenção (50–80% desgaste) |
| `healthRed` | `#FF3B30` | Crítico (> 80% desgaste) |
| `logoSilver` | `#D1D1D1` | Símbolo Λ |

### Tipografia

| Token | Fonte | Uso |
|---|---|---|
| `appLargeTitle` | Georgia Bold 32 | Títulos de seção |
| `appTitle` | Georgia Bold 24 | Cabeçalhos de tela |
| `appTitle2` | Georgia Regular 20 | Subtítulos |
| `appHeadline` | System Regular 17 | Labels de cards |
| `appNumber` | System Thin Rounded 48 | Percentual e quilometragem |
| `appBody` | System Light 15 | Texto corrido |
| `appCaption` | System Light 12 | Datas, labels secundários |

---

## Como rodar

### Pré-requisitos
- macOS 14+
- Xcode 15+
- iOS Simulator (iPhone 15 recomendado)

### Passos

```bash
git clone https://github.com/gabiborges1/autonomous.git
cd autonomous/Autonomous
open Autonomous.xcodeproj
```

No Xcode: selecione um simulador iOS 17+ e pressione **⌘R**.

---

## Convenções de desenvolvimento

- Cada funcionalidade em uma **branch própria** (`feature/`, `fix/`, `docs/`)
- **Commits semânticos**: `feat:`, `fix:`, `chore:`, `docs:`
- Pull Request obrigatório antes de mergear na `main`
- Sem dependências externas — apenas frameworks nativos da Apple

---

## Identidade visual

O símbolo **Λ** representa autonomia e precisão — derivado da letra grega usada em física para constantes fundamentais. O corte horizontal no meio do símbolo é a assinatura visual da marca, reproduzido no app como logo mark, badge e splash screen.
