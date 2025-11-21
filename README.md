# 🧑‍⚕️ FísioMais: App para Reabilitação

<p align="center">
  <img src="https://img.icons8.com/color/96/000000/physical-therapy.png" alt="FisioMais Logo" width="100"/>
</p>

Este é o **FísioMais**, um aplicativo de saúde de plataforma cruzada (Cross-Platform Application) focado em conectar Pacientes e Fisioterapeutas de maneira eficiente e em tempo real.

**🚨 Status do Projeto:** MVP Funcional - Em Desenvolvimento

## 🎯 Proposta de Valor

### Para o Paciente:
Ajuda o paciente a encontrar o Fisioterapeuta ideal para suas necessidades de reabilitação, permitindo:
- Visualizar o perfil completo do profissional
- Agendar consultas (Appointments)
- Acompanhar plano de exercícios personalizado
- Comunicar-se diretamente com o fisioterapeuta

### Para o Fisioterapeuta:
Facilita a gestão da prática clínica, permitindo:
- Gerenciar carteira de pacientes
- Prescrever e acompanhar exercícios
- Organizar agenda de consultas
- Oferecer atendimento remoto

## ✨ Funcionalidades Principais

### ✅ Implementadas
- **Acesso Unificado:** Aplicativo comum para Paciente e Fisioterapeuta
- **Autenticação Segura:** Login com Firebase Authentication
- **Dashboard Personalizado:** Interface diferente para cada tipo de usuário
- **Gestão de Pacientes:** Lista completa com busca e filtros
- **Planos de Exercícios:** Prescrição e acompanhamento
- **Navegação Intuitiva:** Interface moderna e responsiva

### 🚧 Em Desenvolvimento
- Sistema completo de agendamentos
- Chat em tempo real
- Chamadas de vídeo/áudio
- Notificações push

## 💻 Tecnologias Utilizadas

O projeto foi construído usando uma arquitetura moderna e escalável:

### **Flutter:**
- Linguagem Dart
- Desenvolvimento Frontend (UI/UX)
- Lógica de negócio e estado da aplicação

### **Firebase (Google):**
- **Authentication:** Gerenciamento seguro de usuários
- **Firestore:** Armazenamento de dados de pacientes e fisioterapeutas
- **Realtime Database:** Base para funcionalidade de chat
- **Storage:** Armazenamento de imagens de perfil

<p align="center">
  <img src="https://img.icons8.com/color/96/000000/flutter.png" title="Flutter" width="50"/>
  <img src="https://img.icons8.com/color/96/000000/dart.png" title="Dart" width="50"/>
  <img src="https://img.icons8.com/color/96/000000/firebase.png" title="Firebase" width="50"/>
</p>

## 📱 Telas Implementadas

### 1. **Autenticação**
- Tela de Login com validação
- Tela de Cadastro para ambos os perfis
- Seleção de tipo de usuário (Paciente/Fisioterapeuta)

### 2. **Dashboard Fisioterapeuta**
- Lista de pacientes em tratamento
- Busca por nome ou condição
- Visualização rápida do progresso

### 3. **Dashboard Paciente**
- Plano de exercícios diário
- Acompanhamento de progresso
- Histórico de atividades

### 4. **Navegação**
- Bottom Navigation Bar intuitiva
- Fluxo diferenciado por tipo de usuário
- Navegação consistente entre telas

## 🚀 Como Executar

### Pré-requisitos
- Flutter 3.0+
- Dart 2.17+
- Dispositivo/Emulador Android/iOS
- Conta Firebase configurada

### Passos
```bash
# 1. Clone o repositório
git clone https://github.com/seu-usuario/fisio-mais-app.git

# 2. Entre na pasta do projeto
cd fisio-mais-app

# 3. Instale as dependências
flutter pub get

# 4. Execute o aplicativo
flutter run