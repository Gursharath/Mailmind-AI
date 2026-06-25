<div align="center">

```
███╗   ███╗ █████╗ ██╗██╗     ███╗   ███╗██╗███╗   ██╗██████╗ 
████╗ ████║██╔══██╗██║██║     ████╗ ████║██║████╗  ██║██╔══██╗
██╔████╔██║███████║██║██║     ██╔████╔██║██║██╔██╗ ██║██║  ██║
██║╚██╔╝██║██╔══██║██║██║     ██║╚██╔╝██║██║██║╚██╗██║██║  ██║
██║ ╚═╝ ██║██║  ██║██║███████╗██║ ╚═╝ ██║██║██║ ╚████║██████╔╝
╚═╝     ╚═╝╚═╝  ╚═╝╚═╝╚══════╝╚═╝     ╚═╝╚═╝╚═╝  ╚═══╝╚═════╝ 
```

**[ YOUR AI CHIEF OF STAFF — LIVES IN YOUR POCKET ]**

<br/>

[![Flutter](https://img.shields.io/badge/Flutter-3.29+-02569B?style=for-the-badge&logo=flutter&logoColor=00D4FF)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.7+-0175C2?style=for-the-badge&logo=dart&logoColor=00D4FF)](https://dart.dev)
[![Groq](https://img.shields.io/badge/Groq-LLaMA_3.3_70B-FF6B35?style=for-the-badge&logo=meta&logoColor=white)](https://groq.com)
[![Gmail API](https://img.shields.io/badge/Gmail-API_v1-EA4335?style=for-the-badge&logo=gmail&logoColor=white)](https://developers.google.com/gmail/api)
[![License](https://img.shields.io/badge/License-MIT-00FF88?style=for-the-badge)](LICENSE)

<br/>

> *"Stop reading email. Start commanding it."*

<br/>

---

</div>

## ◈ WHAT IS THIS?

**MailMind** is not an email client. It's an intelligence layer.

Connect your Gmail. Walk away. In seconds, a **16-step AI orchestrator** powered by Groq + LLaMA 3.3 has silently processed your entire inbox — filtered the noise, decoded the threads, ranked the urgency — and handed you back a single, structured command briefing.

No more drowning in promotional clutter. No more missing the critical meeting buried in thread #47.  
Just signal. Zero noise.

<br/>

---

## ◈ SYSTEM ARCHITECTURE

```
┌─────────────────────────────────────────────────────────────────────┐
│                        MAILMIND CORE ENGINE                         │
│                                                                     │
│   GMAIL API ──► MIME PARSER ──► FILTER LAYER ──► AI ORCHESTRATOR   │
│       │               │               │                │            │
│   OAuth 2.0     Base64 Decode    Spam Removal    16-Step Pipeline   │
│   Read-Only     HTML Strip       Promo Filter    ────────────────   │
│                 Plain Text       Smart Pass      Groq /completions  │
│                                                                     │
│                              ▼                                      │
│                    EXECUTIVE REPORT ENGINE                          │
│              ┌────────────────────────────────┐                     │
│              │  JSON Parser → MD Stripper →   │                     │
│              │  Regex Fallback (3-layer safe) │                     │
│              └────────────────────────────────┘                     │
│                              │                                      │
│                    ┌─────────▼──────────┐                           │
│                    │  RIVERPOD STATE    │                           │
│                    │  MANAGEMENT MESH  │                           │
│                    └─────────┬──────────┘                           │
│                              │                                      │
│         ┌────────────────────┼────────────────────┐                 │
│         ▼                    ▼                    ▼                 │
│   DASHBOARD UI          AI CHAT              PDF EXPORT             │
│   Glass Cards        Inbox Memory           Share + Print           │
└─────────────────────────────────────────────────────────────────────┘
```

<br/>

---

## ◈ THE 16-STEP ORCHESTRATOR

> Every analysis run fires this pipeline — fully automated, fully silent.

```
  ① CONNECT GMAIL          →   OAuth handshake + scope verification
  ② CHECK PERMISSIONS      →   Read-only access confirmed
  ③ FETCH EMAILS           →   Up to 40 messages, parallelized
  ④ READ THREADS & META    →   Headers, senders, timestamps decoded
  ⑤ STRIP PROMOTIONS       →   Label-based category detection
  ⑥ PURGE SPAM             →   Clutter isolation before LLM pass
  ⑦ UNDERSTAND CONTEXT     →   Semantic pre-processing layer
  ⑧ GROUP THREADS          →   Conversation clustering
  ⑨ DETECT URGENCY         →   Signal scoring per message
  ⑩ FIND MEETINGS          →   Calendar invite + link extraction
  ⑪ DETECT DEADLINES       →   Milestone and date parsing
  ⑫ FIND ACTION TASKS      →   Checklist item identification
  ⑬ SCAN BILLS & SUBS      →   Payment and subscription alerts
  ⑭ FLAG WAITING REPLIES   →   Unanswered direct queries
  ⑮ SORT BY PRIORITY       →   Final ranked signal stack
  ⑯ GROQ COMPLETION CALL   →   Structured JSON generation → REPORT
```

<br/>

---

## ◈ INTELLIGENCE OUTPUT

One run. One report. Everything that matters.

| Category | What It Catches |
|---|---|
| 🔴 **Immediate Attention** | High-urgency alerts requiring action now |
| 📅 **Meetings** | Calendar invites, links, scheduling threads |
| ⏰ **Deadlines** | Milestones, due dates, expiring items |
| ✅ **Tasks Assigned** | Action items explicitly directed at you |
| 💬 **Waiting for Reply** | Direct questions you haven't answered |
| 💼 **Work** | Professional correspondence, filtered |
| 🧾 **Bills & Payments** | Invoices, renewals, payment confirmations |
| ✈️ **Travel** | Bookings, itineraries, check-in alerts |
| 🎓 **Education** | Course updates, academic communication |
| 🛒 **Purchases** | Order confirmations, shipping updates |
| 👤 **Personal** | Non-work, non-commercial threads |
| 📊 **Statistics** | Volume metrics, urgency breakdown |
| ⚡ **Next Actions** | Exactly 5 prioritized recommendations |

<br/>

---

## ◈ TECH STACK

```
FRAMEWORK      Flutter 3.29+  ·  Dart 3.7+
AI ENGINE      Groq API  ·  LLaMA 3.3 70B (default)
               ├─ llama-3.1-70b-versatile
               ├─ llama-3.1-8b-instant
               └─ mixtral-8x7b-32768
GOOGLE         Google Sign-In  ·  Gmail API v1  ·  OAuth 2.0
STATE          Riverpod 2.5+
ROUTING        go_router 14.2+
STORAGE        flutter_secure_storage (keys, tokens, settings)
NETWORKING     Dio 5.5  ·  http 1.2
EXPORT         PDF generation  ·  Markdown share  ·  Printing
UI             Glassmorphism  ·  flutter_animate  ·  Shimmer loaders
FONTS          Outfit (display)  ·  Inter (body)
```

<br/>

---

## ◈ GETTING STARTED

### Prerequisites

- Flutter SDK `≥ 3.29.0`
- A Google Cloud project with Gmail API enabled
- A [Groq API key](https://console.groq.com) *(free tier works)*

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/mailmind.git
cd mailmind

# 2. Install dependencies
flutter pub get

# 3. Configure environment
cp .env.example .env
# → Add your GROQ_API_KEY and Google OAuth credentials

# 4. Run
flutter run
```

### Google Cloud Configuration

```
1. Enable the Gmail API in Google Cloud Console
2. Create OAuth 2.0 credentials (iOS + Android client IDs)
3. Add credentials to your .env file
4. Set OAuth scope: https://www.googleapis.com/auth/gmail.readonly
```

> **No Groq key?** The app launches in **Demo Mode** — full UI with simulated inbox data and mock AI responses. Try before you configure.

<br/>

---

## ◈ PROJECT STRUCTURE

```
lib/
├── main.dart                       ← App entry · config init · router boot
├── core/
│   ├── config/app_config.dart      ← Env wrapper · model defaults
│   └── theme/app_theme.dart        ← Glassmorphic dark/light system
├── models/
│   ├── agent_state.dart            ← Orchestrator pipeline state
│   ├── email_item.dart             ← Parsed email data structure
│   └── executive_report.dart       ← 3-layer resilient JSON parser
├── services/
│   ├── google_auth_service.dart    ← OAuth flow · client retrieval
│   ├── gmail_service.dart          ← Fetch · MIME decode · mock feed
│   ├── email_filter_service.dart   ← Promo/spam isolation
│   ├── groq_service.dart           ← LLM completion · chat API
│   ├── ai_agent_service.dart       ← 16-step orchestrator
│   └── pdf_export_service.dart     ← Report → PDF renderer
├── repositories/
│   └── settings_repository.dart   ← Secure on-disk persistence
├── providers/                      ← Riverpod state mesh
├── screens/                        ← 8 full application screens
└── widgets/                        ← Glass containers · cards · buttons
```

<br/>

---

## ◈ VISUAL SYSTEM

The UI is built on a custom **Apple-inspired glassmorphic design language**:

- **Glass Containers** — Translucent surfaces with gradient borders (`opacity: 0.03`) and `1px` soft edges
- **Orbit Loader** — Rotating outer ring + pulsing gradient orb that responds to live completion percentage  
- **Live Search Highlighting** — Real-time query matching with `RichText` accent overlays (`accentColor` at `0.35` opacity)
- **AI Chat Renderer** — On-the-fly markdown parsing: bold headings, bullet lists, numbered items
- **Shimmer Skeletons** — Data loading states that feel premium, never frozen

<br/>

---

## ◈ RESILIENT PARSING

LLMs don't always return clean JSON. MailMind handles it with a **three-layer fallback system**:

```
LAYER 1  →  Direct JSON.decode()
              ↓ fails?
LAYER 2  →  Strip ```json ... ``` markdown fences → decode
              ↓ fails?
LAYER 3  →  Regex map on emoji headers (🔥 📅 ⏰) + markdown subheadings
```

The report renders correctly whether the model returns clean JSON, fenced code, or freeform markdown.

<br/>

---

## ◈ ROADMAP

- [ ] Android + iOS simultaneous release
- [ ] Outlook / Microsoft 365 connector
- [ ] Weekly digest push notifications
- [ ] On-device model support (Phi-3 / Gemma)
- [ ] Calendar write-back from detected meetings
- [ ] Multi-account inbox merging

<br/>

---

## ◈ CONTRIBUTING

Pull requests are welcome. For major changes, open an issue first to discuss what you'd like to change.

```bash
# Fork → Branch → Commit → PR
git checkout -b feature/your-feature-name
git commit -m "feat: describe your change"
git push origin feature/your-feature-name
```

<br/>

---

## ◈ LICENSE

MIT — see [LICENSE](LICENSE) for details.

<br/>

---

<div align="center">

**Built with Flutter · Powered by Groq · Designed for humans who get too many emails**

<br/>

*If this saved you from missing a deadline, give it a ⭐*

</div>