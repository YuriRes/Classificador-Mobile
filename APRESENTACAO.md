# 🎤 Roteiro de Apresentação - Classificador de Texto v2.0
## Duração: 10 minutos

---

## 📋 SLIDE 1: Introdução (1 min)

**O que falar:**
> "Bom dia/tarde! Hoje vou apresentar o aplicativo de Classificação de Texto que desenvolvi usando Flutter. O objetivo é demonstrar uma aplicação mobile moderna com algoritmo de **Keyword Scoring** que classifica mensagens em categorias: Pergunta, Relato ou Reclamação."

**Pontos-chave:**
- Apresentar-se brevemente
- Tecnologias: Flutter, Dart, Material Design 3
- **Diferencial**: Algoritmo de Pontuação de Palavras-Chave

---

## 📋 SLIDE 2: Arquitetura da Solução (2 min)

**Diagrama:**
```
┌─────────────────────────────────────────────────────────────┐
│                     APP FLUTTER                              │
│  ┌─────────────┐    ┌─────────────────────────────────────┐ │
│  │   UI/UX     │───▶│  LocalClassifier (Keyword Scoring)  │ │
│  │  Material3  │    │  - Padrões Regex com Pesos          │ │
│  └─────────────┘    │  - Fallback se API offline          │ │
│         │           └─────────────────────────────────────┘ │
│         ▼                         ▲                         │
│  ┌─────────────┐                  │ (fallback)              │
│  │  HTTP POST  │──────────────────┼──────────────────────┐  │
│  └─────────────┘                  │                      ▼  │
└───────────────────────────────────┼──────────────────────────┘
                                    │
                    ┌───────────────▼───────────────┐
                    │   BACKEND API (Opcional)       │
                    │   POST /classify               │
                    │   FastAPI + Python             │
                    └────────────────────────────────┘
```

**O que falar:**
> "O app possui **duas camadas de classificação**: primeiro tenta a API externa, e se não estiver disponível, usa o classificador local em Dart. Isso garante que funcione 100% standalone via ngrok."

**Pontos-chave:**
- **Standalone Mode**: Funciona sem backend
- **Fallback automático**: Tenta API → Local
- Comunicação via JSON

---

## 📋 SLIDE 3: Algoritmo de Keyword Scoring (2 min) ⭐ NOVO

**O que falar:**
> "O código original usava verificação booleana simples, gerando falsos positivos. **Minha decisão técnica**: Evoluí para um Sistema de Pontuação. O algoritmo lê a frase inteira, pontua cada termo encontrado e decide pela categoria com maior score."

**Sistema de Pesos (exemplos):**

| Categoria | Palavra | Pontos |
|-----------|---------|--------|
| 🔴 Reclamação | reclamação, reclamar | 5 pts |
| 🔴 Reclamação | péssimo, horrível, absurdo | 4 pts |
| 🔴 Reclamação | frustrado, chateado | 3 pts |
| 🔴 Reclamação | ! (exclamação) | 1 pt cada |
| 🟢 Pergunta | ? | 3 pts |
| 🟢 Pergunta | como, qual, quando | 2 pts |

**Código-chave:**
```dart
// Exemplo: "Isso é péssimo!!!"
// péssimo = 4pts + !!! = 3pts = 7pts → RECLAMAÇÃO (87% confiança)

static final Map<RegExp, int> _patternsReclamacao = {
  RegExp(r'\breclama[çc][aã]o\b', caseSensitive: false): 5,
  RegExp(r'\bpéssim[oa]\b', caseSensitive: false): 4,
  RegExp(r'!'): 1,  // Cada ! soma 1 ponto
};
```

---

## 📋 SLIDE 4: Interface do Usuário (1.5 min)

**O que falar:**
> "Utilizei Material Design 3 com tema claro/escuro automático. A UI é responsiva e funciona em qualquer dispositivo."

**Demonstrar:**
1. Tela de loading animada (ícone de cérebro)
2. Campo de texto com placeholder
3. Botão "Classificar" com ícone
4. Card de resultado com gradiente

**Pontos-chave:**
- `useMaterial3: true`
- `ColorScheme.fromSeed()` para paleta automática
- Tela de loading customizada para iOS/mobile

---

## 📋 SLIDE 5: Demonstração ao Vivo (2 min)

**Testar estas frases:**

| Frase | Esperado |
|-------|----------|
| "Qual o horário de funcionamento?" | ❓ Pergunta |
| "Recebi meu produto ontem" | 📝 Relato |
| "Isso é um absurdo!!!" | 😤 Reclamação |
| "Estou frustrado com o atendimento" | 😤 Reclamação |

**Se der erro** (backend offline):
> "Como podem ver, o app usa o classificador local automaticamente, sem interrupção para o usuário."

---

## 📋 SLIDE 6: Código - Estrutura (1 min)

**Classes principais:**
1. **TextClassifierApp** - Widget raiz, configura tema
2. **ClassificationResult** - Modelo de dados
3. **LocalClassifier** - Algoritmo de Keyword Scoring ⭐
4. **ClassifierScreen** - UI e lógica de estado

**Código-chave:**
```dart
// Tenta API externa, fallback para local
try {
  final response = await http.post(...).timeout(Duration(seconds: 3));
  if (response.statusCode == 200) { /* usa API */ }
} catch (e) {
  // Fallback: usa classificador local
  _result = LocalClassifier.classify(text);
}
```

---

## 📋 ENCERRAMENTO (30 seg)

**O que falar:**
> "Este projeto demonstra um aplicativo Flutter moderno com algoritmo inteligente de classificação. O diferencial é o **Keyword Scoring** que aumentou a precisão em frases ambíguas. Obrigado!"

**Perguntas frequentes:**
1. **"Por que usou setState ao invés de Provider/Bloc?"**
   > Para manter a simplicidade em um app de escopo limitado.

2. **"Como funciona o algoritmo de pontuação?"**
   > Cada palavra-chave tem um peso. Somamos os pontos e a categoria com maior score vence.

3. **"Funciona offline?"**
   > Sim! O classificador local roda 100% no dispositivo.

---

## ⏱️ Resumo do Tempo

| Seção | Duração |
|-------|---------|
| Introdução | 1 min |
| Arquitetura | 2 min |
| **Keyword Scoring** ⭐ | 2 min |
| Interface | 1.5 min |
| Demo | 2 min |
| Código | 1 min |
| Encerramento | 30 seg |
| **TOTAL** | **10 min** |

---

## 🎯 Dicas Finais

1. **Teste antes** - Verifique se `localhost:3000` está rodando
2. **Use ngrok** para demonstrar no celular: `ngrok http 3000`
3. **Frases de teste prontas** - Tenha os exemplos acima memorizados
4. **Fale devagar** - Nervosismo faz acelerar
5. **Destaque o diferencial** - O algoritmo de Keyword Scoring é seu ponto forte!

---

## 🚀 Comandos Úteis

```bash
# Iniciar servidor de produção
cd text_classifier
flutter build web --release
cd build/web
python -m http.server 3000

# Compartilhar via ngrok
ngrok http 3000
```

**Boa sorte na apresentação! 🎉**