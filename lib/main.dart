// =============================================================================
// APLICATIVO DE CLASSIFICAÇÃO DE TEXTO - v2.0
// =============================================================================
// Este aplicativo Flutter demonstra uma integração com classificação de texto
// usando algoritmo de Pontuação de Palavras-Chave (Keyword Scoring).
// Utiliza Material Design 3 para uma interface moderna e intuitiva.
// =============================================================================

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// =============================================================================
// PONTO DE ENTRADA DA APLICAÇÃO
// =============================================================================
void main() {
  runApp(const TextClassifierApp());
}

// =============================================================================
// WIDGET RAIZ DA APLICAÇÃO (MaterialApp)
// =============================================================================
class TextClassifierApp extends StatelessWidget {
  const TextClassifierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Classificador de Texto',
      debugShowCheckedModeBanner: false,
      
      // Material Design 3 com paleta baseada em Indigo
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
      ),
      
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      
      themeMode: ThemeMode.system,
      home: const ClassifierScreen(),
    );
  }
}

// =============================================================================
// MODELO DE DADOS - RESULTADO DA CLASSIFICAÇÃO
// =============================================================================
class ClassificationResult {
  final String category;
  final double confidence;
  final String strategy;
  final int elapsedMs;

  ClassificationResult({
    required this.category,
    required this.confidence,
    required this.strategy,
    required this.elapsedMs,
  });

  factory ClassificationResult.fromJson(Map<String, dynamic> json) {
    return ClassificationResult(
      category: json['category'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      strategy: json['strategy'] as String,
      elapsedMs: json['elapsed_ms'] as int,
    );
  }
  
  String get categoryDisplayName {
    switch (category.toLowerCase()) {
      case 'pergunta':
        return '❓ Pergunta';
      case 'relato':
        return '📝 Relato';
      case 'reclamacao':
        return '😤 Reclamação';
      default:
        return '📋 $category';
    }
  }
  
  String get confidencePercentage => '${(confidence * 100).toStringAsFixed(1)}%';
}

// =============================================================================
// ALGORITMO DE CLASSIFICAÇÃO LOCAL (Keyword Scoring)
// =============================================================================
// Esta classe implementa o algoritmo de pontuação de palavras-chave
// diretamente no Dart, para funcionar sem backend.
class LocalClassifier {
  // Padrões de PERGUNTA com pesos
  static final Map<RegExp, int> _patternsPergunta = {
    RegExp(r'\?'): 3,
    RegExp(r'\bcomo\s+(faço|posso|fazer)\b', caseSensitive: false): 3,
    RegExp(r'\bpor\s*que\b', caseSensitive: false): 3,
    RegExp(r'\bqual\b', caseSensitive: false): 2,
    RegExp(r'\bquais\b', caseSensitive: false): 2,
    RegExp(r'\bquando\b', caseSensitive: false): 2,
    RegExp(r'\bonde\b', caseSensitive: false): 2,
    RegExp(r'\bquem\b', caseSensitive: false): 2,
    RegExp(r'\bo\s+que\b', caseSensitive: false): 2,
    RegExp(r'\bcomo\b', caseSensitive: false): 2,
    RegExp(r'\bé\s+possível\b', caseSensitive: false): 1,
    RegExp(r'\bpoderia\b', caseSensitive: false): 1,
  };

  // Padrões de RECLAMAÇÃO com pesos (expandido!)
  static final Map<RegExp, int> _patternsReclamacao = {
    // Peso MUITO alto (5 pontos) - palavras-chave diretas
    RegExp(r'\breclama[çc][aã]o\b', caseSensitive: false): 5,  // reclamação, reclamacao
    RegExp(r'\breclamar\b', caseSensitive: false): 5,
    RegExp(r'\bdenunci', caseSensitive: false): 5,  // denúncia, denunciar
    
    // Peso alto (4 pontos) - palavras muito negativas
    RegExp(r'\bpéssim[oa]\b', caseSensitive: false): 4,
    RegExp(r'\bhorrível\b', caseSensitive: false): 4,
    RegExp(r'\babsurdo\b', caseSensitive: false): 4,
    RegExp(r'\binaceitável\b', caseSensitive: false): 4,
    RegExp(r'\bdroga\b', caseSensitive: false): 4,
    RegExp(r'\blixo\b', caseSensitive: false): 4,
    RegExp(r'\bvergonha\b', caseSensitive: false): 4,
    RegExp(r'\bprocon\b', caseSensitive: false): 4,
    RegExp(r'\bprocessar\b', caseSensitive: false): 4,
    RegExp(r'\badvogado\b', caseSensitive: false): 4,
    
    // Peso médio-alto (3 pontos)
    RegExp(r'\bnão\s+funciona\b', caseSensitive: false): 3,
    RegExp(r'\bnão\s+consigo\b', caseSensitive: false): 3,
    RegExp(r'\btravou\b', caseSensitive: false): 3,
    RegExp(r'\bquebr(ou|ado)\b', caseSensitive: false): 3,
    RegExp(r'\bdecep[çc]', caseSensitive: false): 3,  // decepção, decepcionado
    RegExp(r'\bfrustrad[oa]\b', caseSensitive: false): 3,
    RegExp(r'\braiva\b', caseSensitive: false): 3,
    RegExp(r'\bindignad[oa]\b', caseSensitive: false): 3,
    RegExp(r'\bchateado\b', caseSensitive: false): 3,
    RegExp(r'\bcansei\b', caseSensitive: false): 3,
    RegExp(r'\bnunca\s+mais\b', caseSensitive: false): 3,
    
    // Peso médio (2 pontos)
    RegExp(r'\berro\b', caseSensitive: false): 2,
    RegExp(r'\bfalha\b', caseSensitive: false): 2,
    RegExp(r'\bbug\b', caseSensitive: false): 2,
    RegExp(r'\blento\b', caseSensitive: false): 2,
    RegExp(r'\bdemora\b', caseSensitive: false): 2,
    RegExp(r'\bruim\b', caseSensitive: false): 2,
    RegExp(r'\bproblema\b', caseSensitive: false): 2,
    RegExp(r'\bpior\b', caseSensitive: false): 2,
    RegExp(r'\bnão\s+gostei\b', caseSensitive: false): 2,
    
    // Pontos de exclamação indicam intensidade/reclamação (1 ponto cada, max 3)
    RegExp(r'!'): 1,
  };

  static ClassificationResult classify(String text) {
    final startTime = DateTime.now();
    final textLower = text.toLowerCase().trim();
    
    int scorePergunta = 0;
    int scoreReclamacao = 0;
    
    // Calcula score de PERGUNTA
    for (final entry in _patternsPergunta.entries) {
      final matches = entry.key.allMatches(textLower);
      scorePergunta += matches.length * entry.value;
    }
    
    // Calcula score de RECLAMAÇÃO
    for (final entry in _patternsReclamacao.entries) {
      final matches = entry.key.allMatches(textLower);
      scoreReclamacao += matches.length * entry.value;
    }
    
    // Decisão baseada em scores
    const thresholdMin = 2;
    const maxScoreRef = 10.0;
    
    String category;
    double confidence;
    
    if (scorePergunta > scoreReclamacao && scorePergunta >= thresholdMin) {
      category = 'pergunta';
      confidence = (0.60 + (scorePergunta / maxScoreRef) * 0.39).clamp(0.60, 0.99);
    } else if (scoreReclamacao > scorePergunta && scoreReclamacao >= thresholdMin) {
      category = 'reclamacao';
      confidence = (0.60 + (scoreReclamacao / maxScoreRef) * 0.39).clamp(0.60, 0.99);
    } else if (scoreReclamacao == scorePergunta && scoreReclamacao >= thresholdMin) {
      if (text.contains('?')) {
        category = 'pergunta';
        confidence = 0.65;
      } else {
        category = 'reclamacao';
        confidence = 0.60;
      }
    } else {
      category = 'relato';
      final totalScore = scorePergunta + scoreReclamacao;
      confidence = totalScore == 0 ? 0.75 : (0.70 - (totalScore / 10) * 0.2).clamp(0.50, 0.75);
    }
    
    final elapsedMs = DateTime.now().difference(startTime).inMilliseconds;
    
    return ClassificationResult(
      category: category,
      confidence: double.parse(confidence.toStringAsFixed(2)),
      strategy: 'keyword_scoring',
      elapsedMs: elapsedMs,
    );
  }
}

// =============================================================================
// TELA PRINCIPAL - STATEFUL WIDGET
// =============================================================================
class ClassifierScreen extends StatefulWidget {
  const ClassifierScreen({super.key});

  @override
  State<ClassifierScreen> createState() => _ClassifierScreenState();
}

class _ClassifierScreenState extends State<ClassifierScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isLoading = false;
  ClassificationResult? _result;
  String? _errorMessage;

  // Endpoint da API (quando disponível)
  static const String _apiUrl = 'http://localhost:8000/classify';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _classifyText() async {
    final text = _textController.text.trim();
    
    if (text.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor, digite uma mensagem para classificar.';
        _result = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      // Tenta usar a API remota primeiro
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text, 'strategy': 'rules'}),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _result = ClassificationResult.fromJson(jsonData);
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      // Fallback: usa classificador local se API não estiver disponível
      debugPrint('API indisponível, usando classificador local: $e');
    }

    // Classificação local (fallback)
    // Simula um pequeno delay para UX mais natural
    await Future.delayed(const Duration(milliseconds: 300));
    
    setState(() {
      _result = LocalClassifier.classify(text);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classificador de Texto'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ícone e Título
                  Icon(
                    Icons.psychology_outlined,
                    size: 80,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Análise de Texto com IA',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Digite uma mensagem e descubra sua classificação',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  
                  // Campo de Texto
                  TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      labelText: 'Digite sua mensagem',
                      hintText: 'Ex: Qual o horário de funcionamento?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.message_outlined),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _textController.clear();
                          setState(() {
                            _result = null;
                            _errorMessage = null;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    ),
                    maxLines: 5,
                    minLines: 3,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _classifyText(),
                  ),
                  const SizedBox(height: 24),
                  
                  // Botão Classificar
                  SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _classifyText,
                      icon: _isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        _isLoading ? 'Analisando...' : 'Classificar',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Indicador de Loading
                  if (_isLoading)
                    Column(
                      children: [
                        CircularProgressIndicator(
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Processando sua mensagem...',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  
                  // Mensagem de Erro
                  if (_errorMessage != null && !_isLoading)
                    Card(
                      color: colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  color: colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // Card de Resultado
                  if (_result != null && !_isLoading)
                    _buildResultCard(colorScheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(ColorScheme colorScheme) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primaryContainer,
              colorScheme.secondaryContainer,
            ],
          ),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              'Resultado da Análise',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            
            // Categoria
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                _result!.categoryDisplayName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Métricas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetricItem(
                  icon: Icons.verified,
                  label: 'Confiança',
                  value: _result!.confidencePercentage,
                  colorScheme: colorScheme,
                ),
                _buildMetricItem(
                  icon: Icons.rule,
                  label: 'Estratégia',
                  value: _result!.strategy,
                  colorScheme: colorScheme,
                ),
                _buildMetricItem(
                  icon: Icons.timer,
                  label: 'Tempo',
                  value: '${_result!.elapsedMs}ms',
                  colorScheme: colorScheme,
                ),
              ],
            ),
            
            // Barra de Confiança
            const SizedBox(height: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nível de Confiança',
                  style: TextStyle(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _result!.confidence,
                    minHeight: 12,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getConfidenceColor(_result!.confidence),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required String label,
    required String value,
    required ColorScheme colorScheme,
  }) {
    return Column(
      children: [
        Icon(icon, color: colorScheme.onPrimaryContainer),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onPrimaryContainer.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.lightGreen;
    if (confidence >= 0.4) return Colors.orange;
    return Colors.red;
  }
}
