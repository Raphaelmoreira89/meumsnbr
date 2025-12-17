# MSNBR 🦋 (Windows Live Messenger BR)

Uma recriação nostálgica e funcional da experiência do antigo MSN Messenger (2009), desenvolvida em Flutter. O projeto une o visual clássico que marcou época com funcionalidades modernas de segurança e usabilidade.

## 🚀 Funcionalidades Principais

### 🔐 Autenticação e Perfil
*   **Login por Telefone:** Sistema de entrada baseado no número do celular.
*   **Perfil Personalizável:** Altere seu **Nome de Exibição**, **Foto de Perfil** (galeria) e **Subnick** a qualquer momento.
*   **Status de Disponibilidade:** Escolha entre *Online, Ocupado, Ausente ou Invisível*. O status impacta o comportamento do app.
*   **Persistência de Dados:** Suas configurações de perfil ficam salvas no dispositivo via `shared_preferences`.

### 💬 Experiência de Chat Retrô
*   **Interface Clássica:** Janela de conversa fiel ao original, com o formato "Nome diz:", barra de ferramentas azul e mensagem de segurança do sistema.
*   **Chamar Atenção (Nudge):** Envie alertas que fazem a tela do contato tremer fisicamente e vibrar, acompanhados do som original.
*   **Emoticons:** Conversão automática de códigos clássicos (ex: `:)`, `:P`, `(L)`, `(H)`) em emojis.
*   **Envio de Mídia:** Possibilidade de enviar fotos e imagens diretamente na conversa.

### 👥 Lista de Contatos Inteligente
*   **Agrupamento:** Separação automática entre contatos *Disponíveis* (online) e *Offline*.
*   **Busca Rápida:** Barra de pesquisa para filtrar contatos na lista.
*   **Now Playing:** Exibição do que os contatos estão "ouvindo" (simulado).
*   **Notificações Multiplataforma:** 
    *   **Web:** Alertas Toast no canto inferior direito.
    *   **Mobile:** Notificações na barra de status do sistema.
*   **Sons Originais:** Som de entrada ("tudum") e alertas de sistema.

### 🛡️ Segurança e Comunidade
*   **Sistema de Vouch (Confiança):** Mecanismo onde amigos confirmam a identidade uns dos outros.
*   **Selo de Verificado:** Usuários com 3 ou mais votos de confiança ganham o **ícone verde clássico**, garantindo que o perfil é real e não um fake.

### 🎨 Personalização (MSN Plus)
*   **Subnick Colorido:** Escolha cores específicas para sua frase pessoal, dando aquele toque customizado ao seu perfil.
*   **Modo Ocupado:** Quando ativado, o app silencia automaticamente todos os sons, vibrações e notificações.

## 🛠️ Tecnologias Utilizadas
*   **Flutter & Dart**
*   **AudioPlayers:** Para os efeitos sonoros nostálgicos.
*   **Image Picker:** Para seleção de fotos de perfil e envio de imagens.
*   **Shared Preferences:** Para salvar dados locais.
*   **Flutter Local Notifications:** Para alertas no Android/iOS.
*   **Haptic Feedback:** Para a vibração do "Chamar Atenção".

## 📦 Como Instalar
1. Certifique-se de ter o Flutter instalado.
2. Clone o repositório.
3. Adicione os arquivos de som (`online.mp3` e `nudge.mp3`) em `assets/sounds/`.
4. Execute `flutter pub get`.
5. Rode o projeto com `flutter run`.

---
© **cmdesenvolvimento**  
🌐 [cmdesenvolvimento-5b6eb.web.app](https://cmdesenvolvimento-5b6eb.web.app/)  
*Projeto desenvolvido para fins de nostalgia e aprendizado em Flutter.* 🦋
