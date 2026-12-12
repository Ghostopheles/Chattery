local L = {
	SETTING_SPLIT_MARKER_LABEL = "Trennmarkierung",
	SETTING_SPLIT_MARKER_HINT = "Zeigt an, wo eine Nachricht geteilt wurde",

	SETTING_SHOW_MESSAGE_INDEX_LABEL = "Nachrichtenindex anzeigen",
	SETTING_SHOW_MESSAGE_INDEX_HINT = "Stellt jeder Nachricht den Index voran",

	SETTING_HANDLE_RP_SYNTAX_LABEL = "RP-Formatierung aktivieren",
	SETTING_HANDLE_RP_SYNTAX_HINT = "Behält RP-Formatierung und Farben über Nachrichten hinweg bei",

	SETTING_HANDLE_NPC_SPEECH_LABEL = "NPC-Sprachpräfix aktivieren",
	SETTING_HANDLE_NPC_SPEECH_HINT = "Fügt Nachrichten ein NPC-Sprachtoken hinzu, wenn als NPC gesprochen wird",

	SETTING_HANDLE_CAPITALIZATION_LABEL = "Automatische Großschreibung",
	SETTING_HANDLE_CAPITALIZATION_HINT = "Schreibt den ersten Buchstaben der ersten Nachricht groß, falls nötig",

	SETTING_HANDLE_PUNCTUATION_LABEL = "Automatische Zeichensetzung",
	SETTING_HANDLE_PUNCTUATION_HINT = "Fügt einen Punkt hinzu, wenn die letzte Nachricht kein Satzzeichen hat",

	SETTING_ENABLE_UNDO_LABEL = "Rückgängig mit Strg+Z aktivieren",
	SETTING_ENABLE_UNDO_HINT = "Drücke Strg+Z, um eine gelöschte oder geschlossene Nachricht wiederherzustellen",

	SETTING_SHOW_MINIMAP_BUTTON_LABEL = "Minimap-Button anzeigen",
	SETTING_SHOW_MINIMAP_BUTTON_HINT = "Zeigt den Chattery-Minimap-Button an",

	SETTING_SHOW_CHARACTER_COUNT_LABEL = "Zeichenanzahl der Nachricht anzeigen",
	SETTING_SHOW_CHARACTER_COUNT_HINT = "Zeigt die aktuelle und maximale Nachrichtenlänge im Chat-Eingabefeld an",

	SETTING_ENABLE_CHAT_LOGGING_LABEL = "Chatprotokollierung aktivieren",
	SETTING_ENABLE_CHAT_LOGGING_HINT = "Protokolliert alle Chatnachrichten, um sie später zu durchsuchen oder in Erinnerungen zu schwelgen.",

	SETTING_CHAT_LOG_RETENTION_DAYS_LABEL = "Maximales Alter von Chatsitzungen (Tage)",
	SETTING_CHAT_LOG_RETENTION_DAYS_HINT = "Gespeicherte Chatsitzungen, die älter als dieser Wert sind, werden gelöscht.",

	NOTIF_HW_PROMPT = "Drücke [Enter], um fortzufahren",
	NOTIF_MSG_THROTTLED = "Nachricht gedrosselt",
	NOTIF_WAITING_FOR_THROTTLE = "Warten...",

	MINIMAP_BUTTON_TOOLTIP_HELP_TEXT = "Linksklick: Einstellungsfenster umschalten\nUmschalt-Klick: Diesen Button ausblenden",

	CHAT_LOG_SEARCH_INSTRUCTIONS = "Durchsuche deinen Chatverlauf",
	CHAT_LOG_AUTO_SCROLL_CHECKBOX_TOOLTIP = "Bei jeder neuen Nachricht zur neuesten Nachricht scrollen.",

	CHAT_LOG_ALL_MESSAGES_SESSION = "Alle Nachrichten",
};

------------

Chattery.Strings:Register(L);
