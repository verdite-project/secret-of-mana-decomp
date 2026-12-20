; Constants (db/**/consts.txt).

MENU_LEAVE_HOOK              = $C7D000

; ActionKind
ACTION_SWING                 = $20
ACTION_CHARGED_ATTACK        = $80

; ActionList
ACTION_LIST_ATTACK           = $00
ACTION_LIST_IDLE             = $01
ACTION_LIST_HIT              = $02
ACTION_LIST_END              = $FF

; ActorKind
ACTOR_KIND_SHADOW_X          = $01
ACTOR_KIND_ORB_OR_CHEST      = $10
ACTOR_KIND_NONCOMBAT         = $20
ACTOR_KIND_BOSS              = $40
ACTOR_KIND_CHARACTER         = $80

; AiAction
AI_ACTION_STOP               = $01
AI_ACTION_ATTACK             = $02
AI_ACTION_DEACTIVATE         = $04
AI_ACTION_CAST               = $44
AI_ACTION_CHANGE_TYPE        = $81
AI_ACTION_SOUND              = $C0
AI_ACTION_MOVE               = $C1

; AiDirection
AI_DIR_RIGHT                 = $01
AI_DIR_LEFT                  = $02
AI_DIR_DOWN                  = $04
AI_DIR_UP                    = $08

; AiDistance
AI_DIST_WITHIN_16            = $01
AI_DIST_WITHIN_32            = $02
AI_DIST_WITHIN_48            = $04
AI_DIST_WITHIN_64            = $08
AI_DIST_WITHIN_96            = $10
AI_DIST_FAR                  = $30

; AiType
AI_TYPE_FIRST_CHARACTER      = $80

; Bg3Scene
BG3_SCENE_SCROLL_OUT         = $03
BG3_SCENE_SHOWN_SCROLL       = $C0

; Buff
BUFF_DEFENSE_UP              = $01
BUFF_DEFENSE_DOWN            = $02
BUFF_EVADE_UP                = $04
BUFF_EVADE_DOWN              = $08
BUFF_HIT_UP                  = $10
BUFF_HIT_DOWN                = $20
BUFF_ATTACK_UP               = $40
BUFF_ATTACK_DOWN             = $80

; ChargeGauge
CHARGE_GAUGE_MAX             = $2C

; CombatFlag
COMBAT_FLAG_BARRIER          = $10
COMBAT_FLAG_WATCH_POSITION   = $20
COMBAT_FLAG_WALL             = $40
COMBAT_FLAG_CHEST            = $80

; DoorMode
DOOR_MODE_TILES_FIRST        = $05
DOOR_MODE_DIAGONAL_FIRST     = $0B
DOOR_MODE_WAIT               = $1E
DOOR_MODE_MASK               = $1F
DOOR_MODE_RESTART            = $1F

; EffectState
EFFECT_CASTING               = $20
EFFECT_NUMBER                = $40
EFFECT_CAST_ANIM             = $80
EFFECT_ON_TARGET             = $C0
EFFECT_MISSILES              = $E0
EFFECT_STATE_MASK            = $E0

; Element
ELEMENT_EARTH                = $01
ELEMENT_WIND                 = $02
ELEMENT_WATER                = $04
ELEMENT_FIRE                 = $08
ELEMENT_DARK                 = $10
ELEMENT_LIGHT                = $20
ELEMENT_MOON                 = $40
ELEMENT_TREE                 = $80

; EventId
EVENT_ID_SECOND_BANK         = $400
EVENT_ID_DOOR                = $800

; EventState
EVENT_STATE_IDLE             = $00
EVENT_STATE_RUNNING          = $01
EVENT_STATE_WAIT             = $80
EVENT_WAIT_GATHER            = $80
EVENT_WAIT_TEXT              = $81
EVENT_WAIT_TIMER             = $82
EVENT_WAIT_BUTTON            = $83
EVENT_WAIT_NONE              = $84
EVENT_WAIT_MOVES             = $85
EVENT_WAIT_SCREEN            = $86
EVENT_STATE_IN_CALL          = $FF

; FieldPhase
FIELD_PHASE_EVENT            = $03
FIELD_PHASE_COUNT            = $05

; FxDmaKind
FX_DMA_VRAM                  = $01
FX_DMA_CGRAM                 = $02
FX_DMA_WRAM                  = $03
FX_DMA_OAM                   = $04
FX_DMA_HDMA                  = $05
FX_DMA_FREE_SOURCE           = $08
FX_DMA_QUEUED                = $80

; Gold
GOLD_SUBTRACT                = $37

; HpChange
HP_CHANGE_HP_LOST            = $D0
HP_CHANGE_HP_GAINED          = $D8
HP_CHANGE_MP_LOST            = $E0
HP_CHANGE_MP_GAINED          = $E8

; Interrupts
NMITIMEN_GAME                = $B1

; JabberHead
JABBERHEAD_IDLE              = $01
JABBERHEAD_RECOIL            = $02
JABBERHEAD_LUNGE             = $03
JABBERHEAD_DIE               = $04
JABBERHEAD_RETURN            = $05
JABBERHEAD_WITHER            = $06

; MapChangeFlags
MAP_CHANGE_BG3_SCENE         = $03
MAP_CHANGE_MODE7_SCENE       = $04
MAP_CHANGE_KEEP_CAMERA       = $80

; MapChangeState
MAP_STATE_FLIGHT_LANDING     = $01
MAP_STATE_DOOR_WALK          = $20
MAP_STATE_DOOR               = $40
MAP_STATE_FLIGHT             = $80

; MenuMode
MENU_MODE_NAMING             = $00
MENU_MODE_FILE_SELECT        = $06
MENU_MODE_SAVE               = $07

; MenuResult
MENU_RESULT_ITEM             = $00
MENU_RESULT_SPELL            = $01
MENU_RESULT_EQUIPMENT        = $02
MENU_RESULT_NONE             = $80
MENU_RESULT_SCREEN           = $C0

; MenuState
MENU_STATE_FILE_SELECT       = $00
MENU_STATE_SAVE              = $01
MENU_STATE_FILE_SUBMENU      = $02
MENU_STATE_NAMING            = $03
MENU_STATE_ACTION_GRID       = $04
MENU_STATE_WINDOW_EDIT       = $05
MENU_STATE_CONTROLLER        = $06
MENU_STATE_STATUS            = $07
MENU_STATE_MAGIC_LEVELS      = $08
MENU_STATE_WEAPON_LEVELS     = $09
MENU_STATE_SAVE_CONFIRM      = $0A
MENU_STATE_EXIT              = $FF

; NmiRequest
NMI_REQUEST_FRAME            = $01
NMI_REQUEST_WAIT             = $02
NMI_REQUEST_PALETTE          = $04
NMI_REQUEST_OAM              = $08

; Refresh
REFRESH_TYPE                 = $01
REFRESH_STATUS               = $02
REFRESH_STATS                = $04

; Ring
RING_ITEMS                   = $00
RING_MAGIC                   = $01
RING_SETTINGS                = $02
RING_WEAPONS                 = $03
RING_HEAD                    = $04
RING_BODY                    = $05
RING_ACCESSORY               = $06

; RingState
RING_STATE_IDLE              = $00
RING_STATE_GROW              = $01
RING_STATE_FLY_OUT           = $02
RING_STATE_FLY_IN            = $03
RING_STATE_SHRINK            = $04
RING_STATE_ENTER             = $05
RING_STATE_EXIT              = $06

; ScreenEffects
SCREEN_FX_FADE               = $01
SCREEN_FX_MOSAIC             = $02
SCREEN_FX_FLASH              = $04
SCREEN_FX_RECENTRE           = $08
SCREEN_FX_COLOUR_MATH_TIMER  = $10

; SetupObj
SETUPOBJ_COUNT               = $09

; SetupObjDraw
SETUPOBJ_DRAW_GRAVITY        = $01
SETUPOBJ_DRAW_HIDDEN         = $02
SETUPOBJ_DRAW_FLICKER        = $04
SETUPOBJ_DRAW_LOW_PRIORITY   = $08

; SetupObjFlags
SETUPOBJ_CAMERA_MASK         = $03
SETUPOBJ_MODE7               = $04
SETUPOBJ_BG_FRAME            = $08
SETUPOBJ_SOLID               = $10
SETUPOBJ_FIXED_SCREEN_Y      = $20
SETUPOBJ_HFLIP               = $40
SETUPOBJ_VFLIP               = $80
SETUPOBJ_PHASE_MASK          = $300
SETUPOBJ_MAP_COLLISION       = $400
SETUPOBJ_ANIMATED            = $800
SETUPOBJ_LOW_CELLS           = $1000
SETUPOBJ_UPPER_SLOT          = $2000
SETUPOBJ_EVERY_FRAME         = $4000
SETUPOBJ_CELL_TILES          = $8000

; SetupRng
SETUP_RNG_LAG                = $1F
SETUP_RNG_SIZE               = $37

; ShopMode
SHOP_MODE_FIELD              = $00
SHOP_MODE_BUY                = $01
SHOP_MODE_SELL               = $02
SHOP_MODE_FORGE              = $03

; Sound
SFX_CHARGE_TICK              = $A7
SFX_CHARGE_LEVEL             = $A8

; SoundAram
SOUND_ECHO_BUFFER_END_HI     = $FA
SOUND_ARAM_DRIVER            = $200
SOUND_SONG_SIZE_LIMIT        = $1200
SOUND_ARAM_STATIC_TUNING     = $1800
SOUND_ARAM_SONG_TUNING       = $1840
SOUND_ARAM_STATIC_ADSR       = $1880
SOUND_ARAM_SONG_ADSR         = $18C0
SOUND_ARAM_STATIC_DIRECTORY  = $1900
SOUND_ARAM_SONG_DIRECTORY    = $1980
SOUND_ARAM_SONG              = $1A00
SOUND_ARAM_SFX_TABLE         = $2C00
SOUND_ARAM_BOOT_SAMPLES      = $4800

; SoundCommand
SOUND_CMD_NONE               = $00
SOUND_CMD_PLAY_SONG          = $01
SOUND_CMD_PLAY_SFX           = $02
SOUND_CMD_BUILTIN_SFX        = $10
SOUND_CMD_MACRO              = $70
SOUND_CMD_MUSIC_VOLUME       = $80
SOUND_CMD_MUSIC_FADE_REPORT  = $83
SOUND_CMD_TEMPO              = $86
SOUND_CMD_PITCH              = $89
SOUND_CMD_STOP_ALL           = $F0
SOUND_CMD_STOP_MUSIC         = $F1
SOUND_CMD_STOP_SFX           = $F2
SOUND_CMD_STEREO             = $F3
SOUND_CMD_MONO               = $F4
SOUND_CMD_MUTE_VOICES        = $F5
SOUND_CMD_PAUSE              = $F6
SOUND_CMD_RESUME             = $F7
SOUND_CMD_FAST_FORWARD       = $F8
SOUND_CMD_FAST_FORWARD_2     = $F9
SOUND_CMD_FAST_FORWARD_OFF   = $FA
SOUND_CMD_SIGNAL             = $FB
SOUND_CMD_SWAP_SFX_SIDES     = $FC
SOUND_CMD_TRANSFER           = $FE
SOUND_CMD_LEVEL_METER        = $FF

; SpellTargets
SPELL_TARGETS_ALL            = $01
SPELL_TARGETS_OBJECTS        = $02

; Sram
SAVE_SLOT_COUNT              = $04
SAVE_TAIL_MARKER             = $3A
SAVE_HEAD_MARKER             = $C5
SAVE_CHECKSUM_BYTES          = $2B8
SAVE_SLOT_SIZE               = $400
SAVE_BACKUP_OFFSET           = $1000
SRAM_SLOTS                   = $306000
SRAM_SLOTS_BACKUP            = $307000
SRAM_LAST_SLOT               = $307FFF

; Status
STATUS_FLINCH                = $03
STATUS_TANGLED               = $04
STATUS_IMMOBILE              = $08
STATUS_UNCONSCIOUS           = $10
STATUS_FROZEN                = $20
STATUS_PETRIFIED             = $40
STATUS_CONFUSED              = $80
STATUS_SPACED_OUT            = $100
STATUS_PYGMY                 = $200
STATUS_BARREL                = $400
STATUS_TRANSFORMED           = $800
STATUS_MOOGLE                = $1000
STATUS_POISONED              = $2000
STATUS_ENGULFED              = $4000
STATUS_DEAD                  = $8000

; TextCode
TEXT_CODE_OPEN               = $50
TEXT_CODE_CLOSE              = $51
TEXT_CODE_CLEAR              = $52
TEXT_CODE_PRINT              = $53
TEXT_CODE_CHOOSE_STEP        = $5A
TEXT_CODE_CREDITS            = $7D

; UiSound
UI_SFX_OPEN                  = $00
UI_SFX_CLOSE                 = $01
UI_SFX_SAVED                 = $02
UI_SFX_ERROR                 = $03
UI_SFX_CURSOR                = $04
UI_SFX_CANCEL                = $05
UI_SFX_CONFIRM               = $06
UI_SFX_NAME_DONE             = $07

; Weapon
WEAPON_MANA_SWORD            = $11

; WindowKind
WINDOW_KIND_DIALOGUE         = $00
WINDOW_KIND_SINGLE_LINE      = $01
WINDOW_KIND_GOLD             = $02
