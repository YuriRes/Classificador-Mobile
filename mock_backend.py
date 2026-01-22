"""
Mock Backend para testes do Classificador de Texto.
Execute com: python mock_backend.py
"""
from http.server import HTTPServer, BaseHTTPRequestHandler
import json

class ClassifierHandler(BaseHTTPRequestHandler):
    def do_OPTIONS(self):
        """Handle CORS preflight requests"""
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.end_headers()
    
    def do_POST(self):
        if self.path == '/classify':
            # Lê o body da requisição
            content_length = int(self.headers.get('Content-Length', 0))
            body = self.rfile.read(content_length).decode('utf-8')
            data = json.loads(body)
            text = data.get('text', '').lower()
            
            # Classificação simples baseada em regras
            if '?' in text or any(word in text for word in ['qual', 'como', 'quando', 'onde', 'por que', 'quem']):
                category = 'pergunta'
                confidence = 0.92
            elif any(word in text for word in ['ruim', 'péssimo', 'horrível', 'reclamar', 'problema', 'não funciona']):
                category = 'reclamacao'
                confidence = 0.87
            else:
                category = 'relato'
                confidence = 0.78
            
            # Resposta conforme contrato da API
            response = {
                'category': category,
                'confidence': confidence,
                'strategy': 'rules',
                'elapsed_ms': 15
            }
            
            # Envia resposta
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            self.wfile.write(json.dumps(response).encode('utf-8'))
            print(f"✓ Classificado: '{text[:30]}...' -> {category} ({confidence*100:.0f}%)")
        else:
            self.send_response(404)
            self.end_headers()

if __name__ == '__main__':
    server = HTTPServer(('localhost', 8000), ClassifierHandler)
    print('=' * 50)
    print('🚀 Mock Backend rodando em http://localhost:8000')
    print('=' * 50)
    print('Endpoints:')
    print('  POST /classify - Classifica texto')
    print('')
    print('Pressione Ctrl+C para parar.')
    print('=' * 50)
    server.serve_forever()
