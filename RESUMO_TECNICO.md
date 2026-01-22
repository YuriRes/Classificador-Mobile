# 📋 Resumo Técnico - Classificador de Texto

## 1. 🏗️ ARQUITETURA

**Modelo**: Cliente híbrido com fallback local.

```
┌────────────────────────────────────────────────────┐
│                  FLUTTER WEB APP                   │
│  ┌──────────┐    ┌─────────────────────────────┐   │
│  │   View   │◄──►│     LocalClassifier         │   │
│  │ (UI/UX)  │    │  (Keyword Scoring em Dart)  │   │
│  └────┬─────┘    └─────────────────────────────┘   │
│       │                    ▲ fallback              │
│       ▼                    │                       │
│  ┌──────────┐              │                       │
│  │  HTTP    │──────────────┴───────────────────────┼───► API REST (opcional)
│  │  Client  │                                      │     POST /classify
│  └──────────┘                                      │
└────────────────────────────────────────────────────┘
```

**Componentes**:
- **View Layer**: Widgets Flutter com Material Design 3
- **Logic Layer**: LocalClassifier (algoritmo de scoring)
- **Network Layer**: HTTP Client com timeout de 3s
- **Fallback**: Classificação local se API indisponível

---

## 2. 🔄 FLUXO DE DADOS

```
1. [Usuário digita texto]
        ↓
2. [Clica "Classificar"]
        ↓
3. [setState: isLoading = true]
        ↓
4. [Tenta HTTP POST para API]
        ↓
   ┌────┴────┐
   │ Timeout │
   │  3 seg  │
   └────┬────┘
        ↓
5. ┌─────────────────────────────────────┐
   │ API disponível?                      │
   │  SIM → usa resposta JSON             │
   │  NÃO → LocalClassifier.classify()    │
   └─────────────────────────────────────┘
        ↓
6. [Cria ClassificationResult]
        ↓
7. [setState: _result = resultado]
        ↓
8. [UI renderiza Card com categoria + confiança]
```

---

## 3. 🧠 DECISÕES TÉCNICAS

| Decisão | Justificativa |
|---------|---------------|
| **Keyword Scoring** ao invés de ifs booleanos | Reduz falsos positivos. Cada palavra tem peso, soma-se os scores e a maior categoria vence. |
| **Regex com pesos variáveis** | Permite flexibilidade (ex: "péssimo" = 4pts, "ruim" = 2pts) |
| **Fallback local automático** | UX sem interrupção mesmo quando API está offline |
| **setState()** ao invés de Provider/Bloc | Simplicidade para escopo limitado do projeto |
| **Material Design 3** | Visual moderno com temas automáticos |
| **Tela de loading customizada** | Melhor experiência em mobile (iOS Safari) |
| **Timeout de 3 segundos** | Evita espera longa; dispara fallback rapidamente |

---

## 4. ⚠️ LIMITAÇÕES

| Limitação | Descrição | Mitigação |
|-----------|-----------|-----------|
| **Vocabulário fixo** | Não aprende novas palavras | Poderia usar ML com dataset |
| **Apenas 3 categorias** | Pergunta, Relato, Reclamação | Expandir padrões para novas categorias |
| **Regex simples** | Não entende contexto/ironia | Usar NLP avançado (ex: BERT) |
| **Sem persistência** | Não salva histórico | Adicionar SQLite ou Firebase |
| **Web-only testado** | Build de produção apenas Web | Testar em Android/iOS nativos |
| **Confiança estimada** | Não é probabilidade real | Treinar modelo supervisionado |

---

## 5. 🚀 EVOLUÇÕES FUTURAS

### Curto Prazo (Sprints 1-2)
- [ ] **Histórico local**: Salvar classificações anteriores com SQLite
- [ ] **Mais categorias**: Elogio, Sugestão, Urgente
- [ ] **Tema personalizável**: Escolher cor seed

### Médio Prazo (Sprints 3-4)
- [ ] **Machine Learning**: Substituir regex por modelo treinado (TensorFlow Lite)
- [ ] **Analytics**: Dashboard com estatísticas de uso
- [ ] **Multi-idioma**: Suporte a inglês/espanhol

### Longo Prazo
- [ ] **NLP Avançado**: Integrar API de LLM (GPT, Gemini) para classificação contextual
- [ ] **Treinamento contínuo**: Usuário corrige erros → modelo aprende
- [ ] **Análise de sentimento**: Além de categoria, medir tom (positivo/negativo/neutro)

---

## 📊 Métricas de Sucesso (KPIs)

| Métrica | Meta |
|---------|------|
| Acurácia em perguntas | > 90% |
| Acurácia em reclamações | > 85% |
| Tempo de resposta | < 500ms |
| Disponibilidade (com fallback) | 100% |
