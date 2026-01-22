# 📱 Text Classifier - Aplicativo Flutter

Aplicativo de classificação de texto desenvolvido em Flutter com Material Design 3. Consome uma API REST para classificar mensagens em categorias como **Pergunta**, **Relato** ou **Reclamação**.

## 🚀 Como Rodar o Aplicativo

### Pré-requisitos

1. **Flutter SDK** instalado (versão 3.5+)
2. **Emulador Android** ou dispositivo físico conectado
3. **Backend** rodando em `localhost:8000`

### Passo a Passo

```bash
# 1. Navegue até a pasta do projeto
cd text_classifier

# 2. Instale as dependências
flutter pub get

# 3. Verifique se há dispositivos conectados
flutter devices

# 4. Execute o aplicativo
flutter run
```

### Importante: Configuração de Rede

- **Emulador Android**: O app usa `10.0.2.2:8000` (IP especial que aponta para localhost do host)
- **Dispositivo Físico**: Altere o IP em `main.dart` para o IP da sua máquina na rede local

## 📦 Estrutura do Projeto

```
text_classifier/
├── lib/
│   └── main.dart          # Código principal do aplicativo
├── pubspec.yaml           # Dependências do projeto
└── README.md              # Este arquivo
```

## 🎨 Tecnologias Utilizadas

- **Flutter** - Framework de UI multiplataforma
- **Dart** - Linguagem de programação
- **Material Design 3** - Sistema de design moderno
- **HTTP Package** - Requisições REST

## 📡 Contrato da API

**Endpoint:** `POST /classify`

**Request:**
```json
{
  "text": "Qual o horário de funcionamento?",
  "strategy": "rules"
}
```

**Response:**
```json
{
  "category": "pergunta",
  "confidence": 0.85,
  "strategy": "rules",
  "elapsed_ms": 12
}
```

## 🧪 Testando o App

1. Certifique-se de que o backend está rodando
2. Digite uma mensagem no campo de texto
3. Clique em "Classificar"
4. Visualize o resultado no card

## 👤 Autor

Desenvolvido para teste técnico - 2026
