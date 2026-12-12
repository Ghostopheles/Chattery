local L = {
	SETTING_SPLIT_MARKER_LABEL = "Marqueur de séparation",
	SETTING_SPLIT_MARKER_HINT = "Indique où un message a été scindé",

	SETTING_SHOW_MESSAGE_INDEX_LABEL = "Afficher l'index des messages",
	SETTING_SHOW_MESSAGE_INDEX_HINT = "Ajoute l'index au début de chaque message",

	SETTING_HANDLE_RP_SYNTAX_LABEL = "Activer le format RP",
	SETTING_HANDLE_RP_SYNTAX_HINT = "Préserve le format et les couleurs RP entre les messages",

	SETTING_HANDLE_NPC_SPEECH_LABEL = "Activer le préfixe NPC",
	SETTING_HANDLE_NPC_SPEECH_HINT = "Ajoute le token NPC aux messages lorsque vous parlez en tant que NPC",

	SETTING_HANDLE_CAPITALIZATION_LABEL = "Capitalisation automatique",
	SETTING_HANDLE_CAPITALIZATION_HINT = "Met en majuscule le premier message si nécessaire",

	SETTING_HANDLE_PUNCTUATION_LABEL = "Ponctuation automatique",
	SETTING_HANDLE_PUNCTUATION_HINT = "Ajoute un point si le dernier message n'a pas de ponctuation finale",

	SETTING_ENABLE_UNDO_LABEL = "Activer l'annulation avec Ctrl+Z",
	SETTING_ENABLE_UNDO_HINT = "Appuyez sur Ctrl+Z pour restaurer un message supprimé ou fermé",

	SETTING_SHOW_MINIMAP_BUTTON_LABEL = "Afficher le bouton de la minicarte",
	SETTING_SHOW_MINIMAP_BUTTON_HINT = "Affiche le bouton Chattery sur la minicarte",

	SETTING_SHOW_CHARACTER_COUNT_LABEL = "Afficher le nombre de caractères du message",
	SETTING_SHOW_CHARACTER_COUNT_HINT = "Affiche la longueur actuelle et maximale du message dans la zone de discussion",

	SETTING_ENABLE_CHAT_LOGGING_LABEL = "Activer la journalisation du chat",
	SETTING_ENABLE_CHAT_LOGGING_HINT = "Enregistre tous les messages du chat pour les rechercher ou s'en remémorer plus tard.",

	SETTING_CHAT_LOG_RETENTION_DAYS_LABEL = "Âge maximal des sessions de chat (jours)",
	SETTING_CHAT_LOG_RETENTION_DAYS_HINT = "Les sessions de chat enregistrées plus anciennes que cette valeur seront supprimées.",

	NOTIF_HW_PROMPT = "Appuyez sur [Entrée] pour continuer",
	NOTIF_MSG_THROTTLED = "Message limité",
	NOTIF_WAITING_FOR_THROTTLE = "En attente...",

	MINIMAP_BUTTON_TOOLTIP_HELP_TEXT = "Clic gauche : Ouvrir/fermer les paramètres\nMaj+clic : Masquer ce bouton",

	CHAT_LOG_SEARCH_INSTRUCTIONS = "Rechercher dans votre historique de chat",
	CHAT_LOG_AUTO_SCROLL_CHECKBOX_TOOLTIP = "Défiler jusqu'au message le plus récent à chaque nouveau message.",

	CHAT_LOG_ALL_MESSAGES_SESSION = "Tous les messages",
};

------------

Chattery.Strings:Register(L);
