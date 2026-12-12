local L = {
	SETTING_SPLIT_MARKER_LABEL = "Marcador de divisão",
	SETTING_SPLIT_MARKER_HINT = "Indica onde uma mensagem foi dividida",

	SETTING_SHOW_MESSAGE_INDEX_LABEL = "Mostrar índice de mensagens",
	SETTING_SHOW_MESSAGE_INDEX_HINT = "Adiciona o índice no início de cada mensagem",

	SETTING_HANDLE_RP_SYNTAX_LABEL = "Ativar formatação RP",
	SETTING_HANDLE_RP_SYNTAX_HINT = "Mantém a formatação e cores RP entre mensagens",

	SETTING_HANDLE_NPC_SPEECH_LABEL = "Ativar prefixo de NPC",
	SETTING_HANDLE_NPC_SPEECH_HINT = "Adiciona o token de NPC às mensagens ao falar como NPC",

	SETTING_HANDLE_CAPITALIZATION_LABEL = "Capitalização automática",
	SETTING_HANDLE_CAPITALIZATION_HINT = "Capitaliza a primeira mensagem se necessário",

	SETTING_HANDLE_PUNCTUATION_LABEL = "Pontuação automática",
	SETTING_HANDLE_PUNCTUATION_HINT = "Adiciona um ponto se a última mensagem não tiver pontuação final",

	SETTING_ENABLE_UNDO_LABEL = "Ativar desfazer com Ctrl+Z",
	SETTING_ENABLE_UNDO_HINT = "Pressione Ctrl+Z para restaurar uma mensagem excluída ou fechada",

	SETTING_SHOW_MINIMAP_BUTTON_LABEL = "Mostrar botão do minimapa",
	SETTING_SHOW_MINIMAP_BUTTON_HINT = "Mostra o botão do Chattery no minimapa",

	SETTING_SHOW_CHARACTER_COUNT_LABEL = "Mostrar contagem de caracteres da mensagem",
	SETTING_SHOW_CHARACTER_COUNT_HINT = "Mostra o comprimento atual e máximo da mensagem na caixa de bate-papo",

	SETTING_ENABLE_CHAT_LOGGING_LABEL = "Ativar registro do chat",
	SETTING_ENABLE_CHAT_LOGGING_HINT = "Registra todas as mensagens do chat para pesquisar ou relembrar depois.",

	SETTING_CHAT_LOG_RETENTION_DAYS_LABEL = "Idade máxima das sessões de chat (dias)",
	SETTING_CHAT_LOG_RETENTION_DAYS_HINT = "Sessões de chat salvas mais antigas que este valor serão excluídas.",

	NOTIF_HW_PROMPT = "Pressione [Enter] para continuar",
	NOTIF_MSG_THROTTLED = "Mensagem limitada",
	NOTIF_WAITING_FOR_THROTTLE = "Aguardando...",

	MINIMAP_BUTTON_TOOLTIP_HELP_TEXT = "Clique esquerdo: Abrir/fechar as configurações\nShift+clique: Ocultar este botão",

	CHAT_LOG_SEARCH_INSTRUCTIONS = "Pesquise seu histórico de chat",
	CHAT_LOG_AUTO_SCROLL_CHECKBOX_TOOLTIP = "Rolar até a mensagem mais recente sempre que uma chegar.",

	CHAT_LOG_ALL_MESSAGES_SESSION = "Todas as mensagens",
};

------------

Chattery.Strings:Register(L);
