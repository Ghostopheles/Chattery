local L = {
	SETTING_SPLIT_MARKER_LABEL = "Indicatore di divisione",
	SETTING_SPLIT_MARKER_HINT = "Indica dove un messaggio è stato diviso",

	SETTING_SHOW_MESSAGE_INDEX_LABEL = "Mostra indice messaggi",
	SETTING_SHOW_MESSAGE_INDEX_HINT = "Aggiunge l'indice all'inizio di ogni messaggio",

	SETTING_HANDLE_RP_SYNTAX_LABEL = "Abilita formattazione RP",
	SETTING_HANDLE_RP_SYNTAX_HINT = "Mantiene formattazione e colori RP tra i messaggi",

	SETTING_HANDLE_NPC_SPEECH_LABEL = "Abilita prefisso NPC",
	SETTING_HANDLE_NPC_SPEECH_HINT = "Aggiunge il token NPC ai messaggi quando si parla come NPC",

	SETTING_HANDLE_CAPITALIZATION_LABEL = "Maiuscole automatiche",
	SETTING_HANDLE_CAPITALIZATION_HINT = "Capitalizza il primo messaggio se necessario",

	SETTING_HANDLE_PUNCTUATION_LABEL = "Punteggiatura automatica",
	SETTING_HANDLE_PUNCTUATION_HINT = "Aggiunge un punto se l'ultimo messaggio non ha punteggiatura finale",

	SETTING_ENABLE_UNDO_LABEL = "Abilita annullamento con Ctrl+Z",
	SETTING_ENABLE_UNDO_HINT = "Premi Ctrl+Z per ripristinare un messaggio eliminato o chiuso",

	SETTING_SHOW_MINIMAP_BUTTON_LABEL = "Mostra pulsante sulla minimappa",
	SETTING_SHOW_MINIMAP_BUTTON_HINT = "Mostra il pulsante di Chattery sulla minimappa",

	SETTING_SHOW_CHARACTER_COUNT_LABEL = "Mostra conteggio caratteri messaggio",
	SETTING_SHOW_CHARACTER_COUNT_HINT = "Mostra la lunghezza attuale e massima del messaggio nella casella di chat",

	SETTING_ENABLE_CHAT_LOGGING_LABEL = "Abilita registrazione chat",
	SETTING_ENABLE_CHAT_LOGGING_HINT = "Registra tutti i messaggi della chat per cercarli o ricordarli in seguito.",

	SETTING_CHAT_LOG_RETENTION_DAYS_LABEL = "Età massima delle sessioni di chat (giorni)",
	SETTING_CHAT_LOG_RETENTION_DAYS_HINT = "Le sessioni di chat salvate più vecchie di questo valore verranno eliminate.",

	NOTIF_HW_PROMPT = "Premi [Invio] per continuare",
	NOTIF_MSG_THROTTLED = "Messaggio limitato",
	NOTIF_WAITING_FOR_THROTTLE = "In attesa...",

	MINIMAP_BUTTON_TOOLTIP_HELP_TEXT = "Clic sinistro: Apri/chiudi le impostazioni\nMaiusc+clic: Nascondi questo pulsante",

	CHAT_LOG_SEARCH_INSTRUCTIONS = "Cerca nella cronologia della chat",
	CHAT_LOG_AUTO_SCROLL_CHECKBOX_TOOLTIP = "Scorri fino al messaggio più recente ogni volta che ne arriva uno.",

	CHAT_LOG_ALL_MESSAGES_SESSION = "Tutti i messaggi",
};

------------

Chattery.Strings:Register(L);
