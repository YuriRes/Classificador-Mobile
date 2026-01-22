"""
Backend FastAPI para Classificação de Texto
Utiliza algoritmo de Pontuação de Palavras-Chave (Keyword Scoring)

Execute com: uvicorn backend:app --reload --port 8000
Ou simplesmente: python backend.py
"""
import re
import time
from typing import Tuple

# =============================================================================
# ALGORITMO DE CLASSIFICAÇÃO POR PONTUAÇÃO DE PALAVRAS-CHAVE
# =============================================================================

# Padrões de PERGUNTA com pesos
PATTERNS_PERGUNTA = {
    # Peso alto (3 pontos) - indicadores fortes
    r'\?': 3,                          # Ponto de interrogação
    r'\bcomo\s+(faço|posso|fazer)\b': 3,  # "como faço", "como posso"
    r'\bpor\s*que\b': 3,               # "por que" ou "porque" interrogativo
    
    # Peso médio (2 pontos)
    r'\bqual\b': 2,
    r'\bquais\b': 2,
    r'\bquando\b': 2,
    r'\bonde\b': 2,
    r'\bquem\b': 2,
    r'\bo\s+que\b': 2,                 # "o que"
    r'\bcomo\b': 2,
    
    # Peso baixo (1 ponto) - complementos
    r'\bé\s+possível\b': 1,
    r'\bpoderia\b': 1,
    r'\bgostaria\s+de\s+saber\b': 1,
    r'\bpreciso\s+saber\b': 1,
}

# Padrões de RECLAMAÇÃO com pesos
PATTERNS_RECLAMACAO = {
    # Peso alto (4 pontos) - palavras muito negativas
    r'\bpéssimo\b': 4,
    r'\bhorrível\b': 4,
    r'\babsurdo\b': 4,
    r'\binaceitável\b': 4,
    r'\bdroga\b': 4,
    
    # Peso alto (3 pontos)
    r'\bnão\s+funciona\b': 3,
    r'\bnão\s+está\s+funcionando\b': 3,
    r'\btravou\b': 3,
    r'\bquebrando\b': 3,
    r'\bvou\s+processar\b': 3,
    r'\bprocon\b': 3,
    r'\breclamar\b': 3,
    
    # Peso médio (2 pontos)
    r'\berro\b': 2,
    r'\bfalha\b': 2,
    r'\bbug\b': 2,
    r'\blento\b': 2,
    r'\bdemora\b': 2,
    r'\bruim\b': 2,
    r'\bproblema\b': 2,
    r'\bdececionado\b': 2,
    r'\bfrustrado\b': 2,
    
    # Peso baixo (1 ponto)
    r'\bnão\b': 1,
    r'\binfelizmente\b': 1,
    r'\bchateado\b': 1,
}


def classify_rules(text: str) -> Tuple[str, float]:
    """
    Classifica o texto usando algoritmo de Pontuação de Palavras-Chave.
    
    Args:
        text: Texto a ser classificado
        
    Returns:
        Tuple contendo (categoria, confiança)
        - categoria: 'pergunta', 'reclamacao' ou 'relato'
        - confiança: float entre 0.0 e 0.99
    """
    # Normaliza o texto para lowercase
    text_lower = text.lower().strip()
    
    # Inicializa os scores
    score_pergunta = 0
    score_reclamacao = 0
    
    # Calcula score de PERGUNTA
    for pattern, weight in PATTERNS_PERGUNTA.items():
        matches = re.findall(pattern, text_lower, re.IGNORECASE)
        score_pergunta += len(matches) * weight
    
    # Calcula score de RECLAMAÇÃO
    for pattern, weight in PATTERNS_RECLAMACAO.items():
        matches = re.findall(pattern, text_lower, re.IGNORECASE)
        score_reclamacao += len(matches) * weight
    
    # ==========================================================================
    # DECISÃO BASEADA EM SCORES
    # ==========================================================================
    
    # Thresholds para decisão
    THRESHOLD_MIN = 2  # Score mínimo para não ser "relato"
    MAX_SCORE_REFERENCE = 10  # Referência para normalização da confiança
    
    # Determina a categoria vencedora
    if score_pergunta > score_reclamacao and score_pergunta >= THRESHOLD_MIN:
        category = 'pergunta'
        # Calcula confiança: quanto maior o score, maior a confiança (máx 0.99)
        confidence = min(0.99, 0.60 + (score_pergunta / MAX_SCORE_REFERENCE) * 0.39)
        
    elif score_reclamacao > score_pergunta and score_reclamacao >= THRESHOLD_MIN:
        category = 'reclamacao'
        confidence = min(0.99, 0.60 + (score_reclamacao / MAX_SCORE_REFERENCE) * 0.39)
        
    elif score_reclamacao == score_pergunta and score_reclamacao >= THRESHOLD_MIN:
        # Empate: prioriza pergunta se houver "?"
        if '?' in text:
            category = 'pergunta'
            confidence = 0.65
        else:
            category = 'reclamacao'
            confidence = 0.60
    else:
        # Scores muito baixos -> Relato
        category = 'relato'
        # Confiança inversamente proporcional aos scores (quanto mais vazio, mais "relato")
        total_score = score_pergunta + score_reclamacao
        if total_score == 0:
            confidence = 0.75  # Alta confiança de que é relato puro
        else:
            confidence = max(0.50, 0.70 - (total_score / 10) * 0.2)
    
    return category, round(confidence, 2)


# =============================================================================
# SERVIDOR FASTAPI
# =============================================================================

try:
    from fastapi import FastAPI
    from fastapi.middleware.cors import CORSMiddleware
    from pydantic import BaseModel
    
    app = FastAPI(title="Text Classifier API", version="2.0")
    
    # Configuração CORS para permitir requisições do Flutter Web
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    
    class ClassifyRequest(BaseModel):
        text: str
        strategy: str = "rules"
    
    class ClassifyResponse(BaseModel):
        category: str
        confidence: float
        strategy: str
        elapsed_ms: int
    
    @app.post("/classify", response_model=ClassifyResponse)
    async def classify_text(request: ClassifyRequest):
        start_time = time.time()
        
        category, confidence = classify_rules(request.text)
        
        elapsed_ms = int((time.time() - start_time) * 1000)
        
        return ClassifyResponse(
            category=category,
            confidence=confidence,
            strategy=request.strategy,
            elapsed_ms=elapsed_ms
        )
    
    @app.get("/health")
    async def health_check():
        return {"status": "healthy", "version": "2.0"}

except ImportError:
    # Fallback para servidor HTTP simples se FastAPI não estiver instalado
    from http.server import HTTPServer, BaseHTTPRequestHandler
    import json
    
    class ClassifierHandler(BaseHTTPRequestHandler):
        def do_OPTIONS(self):
            self.send_response(200)
            self.send_header('Access-Control-Allow-Origin', '*')
            self.send_header('Access-Control-Allow-Methods', 'POST, OPTIONS')
            self.send_header('Access-Control-Allow-Headers', 'Content-Type')
            self.end_headers()
        
        def do_POST(self):
            if self.path == '/classify':
                content_length = int(self.headers.get('Content-Length', 0))
                body = self.rfile.read(content_length).decode('utf-8')
                data = json.loads(body)
                
                start_time = time.time()
                category, confidence = classify_rules(data.get('text', ''))
                elapsed_ms = int((time.time() - start_time) * 1000)
                
                response = {
                    'category': category,
                    'confidence': confidence,
                    'strategy': data.get('strategy', 'rules'),
                    'elapsed_ms': elapsed_ms
                }
                
                self.send_response(200)
                self.send_header('Content-Type', 'application/json')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.end_headers()
                self.wfile.write(json.dumps(response).encode('utf-8'))
                
                print(f"✓ '{data.get('text', '')[:40]}...' -> {category} ({confidence*100:.0f}%)")
            else:
                self.send_response(404)
                self.end_headers()
    
    app = None  # Flag para indicar modo HTTP simples


# =============================================================================
# EXECUÇÃO DIRETA
# =============================================================================
if __name__ == '__main__':
    print('=' * 60)
    print('🚀 TEXT CLASSIFIER API v2.0 - Keyword Scoring Algorithm')
    print('=' * 60)
    
    if app is not None:
        # Modo FastAPI
        import uvicorn
        print('📡 Iniciando servidor FastAPI...')
        print('   Endpoint: POST http://localhost:8000/classify')
        print('   Docs: http://localhost:8000/docs')
        print('=' * 60)
        uvicorn.run(app, host="0.0.0.0", port=8000)
    else:
        # Modo HTTP simples (fallback)
        server = HTTPServer(('localhost', 8000), ClassifierHandler)
        print('📡 Iniciando servidor HTTP simples...')
        print('   Endpoint: POST http://localhost:8000/classify')
        print('=' * 60)
        print('Pressione Ctrl+C para parar.')
        server.serve_forever()
