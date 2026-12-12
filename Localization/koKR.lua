local L = {
	SETTING_SPLIT_MARKER_LABEL = "분할 표시",
	SETTING_SPLIT_MARKER_HINT = "메시지가 분할된 위치를 표시합니다",

	SETTING_SHOW_MESSAGE_INDEX_LABEL = "메시지 인덱스 표시",
	SETTING_SHOW_MESSAGE_INDEX_HINT = "각 메시지 앞에 인덱스를 추가합니다",

	SETTING_HANDLE_RP_SYNTAX_LABEL = "RP 형식 활성화",
	SETTING_HANDLE_RP_SYNTAX_HINT = "메시지 간 RP 형식과 색상을 유지합니다",

	SETTING_HANDLE_NPC_SPEECH_LABEL = "NPC 접두사 활성화",
	SETTING_HANDLE_NPC_SPEECH_HINT = "NPC로 말할 때 메시지에 NPC 토큰을 추가합니다",

	SETTING_HANDLE_CAPITALIZATION_LABEL = "자동 대문자화",
	SETTING_HANDLE_CAPITALIZATION_HINT = "필요한 경우 첫 메시지를 대문자로 시작합니다",

	SETTING_HANDLE_PUNCTUATION_LABEL = "자동 구두점",
	SETTING_HANDLE_PUNCTUATION_HINT = "마지막 메시지에 문장부호가 없으면 마침표를 추가합니다",

	SETTING_ENABLE_UNDO_LABEL = "Ctrl+Z로 실행 취소 활성화",
	SETTING_ENABLE_UNDO_HINT = "Ctrl+Z를 눌러 삭제되거나 닫힌 메시지를 복원합니다",

	SETTING_SHOW_MINIMAP_BUTTON_LABEL = "미니맵 버튼 표시",
	SETTING_SHOW_MINIMAP_BUTTON_HINT = "미니맵에 Chattery 버튼을 표시합니다",

	SETTING_SHOW_CHARACTER_COUNT_LABEL = "메시지 글자 수 표시",
	SETTING_SHOW_CHARACTER_COUNT_HINT = "채팅 입력창에 현재 및 최대 메시지 길이를 표시합니다",

	SETTING_ENABLE_CHAT_LOGGING_LABEL = "채팅 기록 활성화",
	SETTING_ENABLE_CHAT_LOGGING_HINT = "나중에 검색하거나 추억할 수 있도록 모든 채팅 메시지를 기록합니다.",

	SETTING_CHAT_LOG_RETENTION_DAYS_LABEL = "채팅 세션 최대 보관 기간 (일)",
	SETTING_CHAT_LOG_RETENTION_DAYS_HINT = "이 값보다 오래된 저장된 채팅 세션은 삭제됩니다.",

	NOTIF_HW_PROMPT = "[Enter] 키를 눌러 계속",
	NOTIF_MSG_THROTTLED = "메시지 제한됨",
	NOTIF_WAITING_FOR_THROTTLE = "대기 중...",

	MINIMAP_BUTTON_TOOLTIP_HELP_TEXT = "좌클릭: 설정 창 열기/닫기\nShift+클릭: 이 버튼 숨기기",

	CHAT_LOG_SEARCH_INSTRUCTIONS = "채팅 기록 검색",
	CHAT_LOG_AUTO_SCROLL_CHECKBOX_TOOLTIP = "새 메시지가 도착할 때마다 최신 메시지로 스크롤합니다.",

	CHAT_LOG_ALL_MESSAGES_SESSION = "모든 메시지",
};

------------

Chattery.Strings:Register(L);
