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

; AiTarget
AI_TARGET_NONE               = $FF

; AiType
AI_TYPE_FIRST_BOSS           = $57
AI_TYPE_FIRST_CHARACTER      = $80
AI_TYPE_FIRST_NONCOMBAT      = $83

; AnimKey
ANIM_KEY_RESTART             = $FF

; Bg3Scene
BG3_SCENE_SCROLL_OUT         = $03
BG3_SCENE_SHOWN_SCROLL       = $C0

; BramblerState
BRAMBLER_START_VINE          = $01
BRAMBLER_END_ATTACK          = $02
BRAMBLER_WAIT_EMERGE         = $03
BRAMBLER_GROW_VINE           = $04
BRAMBLER_HOLD_VINE           = $05
BRAMBLER_RETRACT_VINE        = $06
BRAMBLER_WAIT_HIT_DISPLAY    = $07
BRAMBLER_REST                = $08
BRAMBLER_DIE                 = $09

; Buff
BUFF_DEFENSE_UP              = $01
BUFF_DEFENSE_DOWN            = $02
BUFF_EVADE_UP                = $04
BUFF_EVADE_DOWN              = $08
BUFF_HIT_UP                  = $10
BUFF_HIT_DOWN                = $20
BUFF_ATTACK_UP               = $40
BUFF_ATTACK_DOWN             = $80

; Cgwsel
CGWSEL_DIRECT_COLOUR         = $01
CGWSEL_SUBSCREEN             = $02
CGWSEL_MATH_INSIDE_WINDOW    = $10
CGWSEL_MATH_OUTSIDE_WINDOW   = $20
CGWSEL_MATH_NEVER            = $30

; ChargeGauge
CHARGE_GAUGE_MAX             = $2C

; Coldata
COLDATA_RED                  = $20
COLDATA_GREEN                = $40
COLDATA_BLUE                 = $80

; CombatEvent
COMBAT_EVENT_REFRESH_PARTY   = $40
COMBAT_EVENT_BOSS_DIED       = $80

; CombatFlag
COMBAT_FLAG_BARRIER          = $10
COMBAT_FLAG_WATCH_POSITION   = $20
COMBAT_FLAG_WALL             = $40
COMBAT_FLAG_CHEST            = $80

; DialogueDma
DIALOGUE_DMA_STAGING_TILEMAP = $01
DIALOGUE_DMA_CREDITS_TILES   = $04
DIALOGUE_DMA_CLEAR_TILEMAP   = $08

; DialogueFlag
DIALOGUE_ROW_FULL            = $01
DIALOGUE_GOLD_PENDING        = $04
DIALOGUE_IN_SUBSTRING        = $08
DIALOGUE_KEEP_POSITION       = $10
DIALOGUE_PAGE_CLEAR          = $40
DIALOGUE_PAGE_ENDED          = $80

; DialogueReq
DIALOGUE_REQ_STREAM          = $01
DIALOGUE_REQ_TILES           = $02
DIALOGUE_REQ_UPLOAD          = $04
DIALOGUE_REQ_WINDOW          = $20
DIALOGUE_REQ_TILEMAP         = $40
DIALOGUE_REQ_CHOICE          = $80

; DmaChannel
DMA_CH0                      = $01
DMA_CH1                      = $02
DMA_CH2                      = $04
DMA_CH3                      = $08
DMA_CH4                      = $10
DMA_CH5                      = $20
DMA_CH6                      = $40
DMA_CH7                      = $80

; Dmap
DMAP_1REG                    = $00
DMAP_2REGS                   = $01
DMAP_1REG_TWICE              = $02
DMAP_2REGS_TWICE             = $03
DMAP_4REGS                   = $04
DMAP_FIXED                   = $08
DMAP_DECREMENT               = $10
DMAP_INDIRECT                = $40
DMAP_B_TO_A                  = $80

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

; Facing
FACING_UP                    = $00
FACING_DOWN                  = $01
FACING_RIGHT                 = $02
FACING_LEFT_BIT              = $80
FACING_LEFT                  = $82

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

; Hvbjoy
HVBJOY_JOYPAD_BUSY           = $01
HVBJOY_HBLANK                = $40
HVBJOY_VBLANK                = $80

; Inidisp
INIDISP_BRIGHTNESS_MAX       = $0F
INIDISP_FORCE_BLANK          = $80

; Interrupts
NMITIMEN_JOYPAD              = $01
NMITIMEN_H_IRQ               = $10
NMITIMEN_V_IRQ               = $20
NMITIMEN_NMI                 = $80
NMITIMEN_GAME                = $B1

; JabberHead
JABBERHEAD_IDLE              = $01
JABBERHEAD_RECOIL            = $02
JABBERHEAD_LUNGE             = $03
JABBERHEAD_DIE               = $04
JABBERHEAD_RETURN            = $05
JABBERHEAD_WITHER            = $06

; Joypad
JOY_R                        = $10
JOY_L                        = $20
JOY_X                        = $40
JOY_A                        = $80
JOY_RIGHT                    = $100
JOY_LEFT                     = $200
JOY_DOWN                     = $400
JOY_UP                       = $800
JOY_START                    = $1000
JOY_SELECT                   = $2000
JOY_Y                        = $4000
JOY_B                        = $8000

; Layer
LAYER_BG1                    = $01
LAYER_BG2                    = $02
LAYER_BG3                    = $04
LAYER_BG4                    = $08
LAYER_OBJ                    = $10
CGADSUB_BACKDROP             = $20
CGADSUB_HALF                 = $40
CGADSUB_SUBTRACT             = $80

; LimeSlimeState
LIMESLIME_CREEP              = $01
LIMESLIME_HIT_PAUSE          = $03
LIMESLIME_DEATH_FADE         = $06

; M7sel
M7SEL_HFLIP                  = $01
M7SEL_VFLIP                  = $02
M7SEL_OUTSIDE_TRANSPARENT    = $80
M7SEL_OUTSIDE_TILE0          = $C0

; ManaBeastState
MANABEAST_ZOOM_OUT_OF_VIEW   = $01
MANABEAST_SHRINK_AWAY        = $05
MANABEAST_DESCEND_FROM_TOP   = $06
MANABEAST_FLY_ACROSS         = $07
MANABEAST_START_FLY_IN       = $08
MANABEAST_RECOVER_FROM_DIVE  = $09
MANABEAST_HOVER              = $0B
MANABEAST_ASCEND_FROM_BOTTOM = $0D
MANABEAST_SHOW_RISING_FORM   = $0E
MANABEAST_SHOW_FLY_BY_FORM   = $0F
MANABEAST_FINAL_ZOOM         = $10
MANABEAST_RESTART_FLY_IN     = $11
MANABEAST_CHECK_DEFEATED     = $12

; MapChangeFlags
MAP_CHANGE_BG3_SCENE         = $03
MAP_CHANGE_MODE7_SCENE       = $04
MAP_CHANGE_KEEP_CAMERA       = $80

; MapChangeState
MAP_STATE_FLIGHT_LANDING     = $01
MAP_STATE_DOOR_WALK          = $20
MAP_STATE_DOOR               = $40
MAP_STATE_FLIGHT             = $80

; MenuFlags
MENU_LEAVE_STATE             = $01
MENU_UPLOAD_TILEMAP          = $02
MENU_UPLOAD_OAM              = $04
MENU_ITEM_CURSOR             = $40
MENU_SETTING_UP              = $80

; MenuMode
MENU_MODE_NAMING             = $00
MENU_MODE_FILE_SELECT        = $06
MENU_MODE_SAVE               = $07

; MenuModeFlags
MENU_TEXT_ENDED              = $01
MENU_SKIP_FADES              = $10
MENU_EDITING                 = $20
MENU_VALUE_CHANGED           = $80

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
NMI_REQUEST_MODE7_LINES      = $80

; PicBlock
PIC_COL                      = $02
PIC_ROW                      = $10
PIC_SCRATCH                  = $80

; Reaction
REACTION_RELEASED            = $0E
REACTION_NONE                = $FF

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

; RingModeFlags
RING_TEXT_OFF                = $01
RING_SELECTION_DONE          = $02
RING_EQUIPMENT               = $08
RING_CHOOSING_TARGET         = $20
RING_ENTRY_PICKED            = $40
RING_SPIRIT_SPELLS           = $80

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

; ScriptedObjState
SCRIPTEDOBJ_RUN_NEXT_ACTION  = $02
SCRIPTEDOBJ_CHECK_DEFEATED   = $04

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

; SlotState
SLOT_ACTIVE                  = $01
SLOT_OFF                     = $80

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

; Spell
SPELL_CURE_WATER             = $0B
SPELL_REVIVIFIER             = $21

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

; TaskState
TASK_FREE                    = $00
TASK_RUNNING                 = $01
TASK_READY                   = $02
TASK_WAITING                 = $04
TASK_CREATED                 = $08
TASK_ENDING                  = $10

; TextCode
TEXT_CODE_OPEN               = $50
TEXT_CODE_CLOSE              = $51
TEXT_CODE_CLEAR              = $52
TEXT_CODE_PRINT              = $53
TEXT_CODE_CHOOSE_STEP        = $5A
TEXT_CODE_CREDITS            = $7D

; TimerState
TIMER_FREE                   = $00
TIMER_STOPPED                = $01
TIMER_COUNTING               = $02

; TropicalloState
TROPICALLO_WAIT_APPEAR       = $01
TROPICALLO_READY             = $02
TROPICALLO_SPAWN_BRAMBLERS   = $03
TROPICALLO_START_THROW       = $04
TROPICALLO_RELEASE_SHOT      = $06
TROPICALLO_LOWER_PIECES      = $07
TROPICALLO_END_THROW         = $08
TROPICALLO_SWING_PIECES_THEN_CAST = $09
TROPICALLO_PULL_PIECES_BACK  = $0A
TROPICALLO_REAPPEAR          = $0B
TROPICALLO_IDLE              = $0C
TROPICALLO_CHECK_DEFEATED    = $0E
TROPICALLO_DEATH_EXPLOSIONS  = $0F

; UiSound
UI_SFX_OPEN                  = $00
UI_SFX_CLOSE                 = $01
UI_SFX_SAVED                 = $02
UI_SFX_ERROR                 = $03
UI_SFX_CURSOR                = $04
UI_SFX_CANCEL                = $05
UI_SFX_CONFIRM               = $06
UI_SFX_NAME_DONE             = $07

; Vmain
VMAIN_STEP_32                = $01
VMAIN_STEP_128               = $02
VMAIN_INCREMENT_HIGH         = $80

; WallFaceEyeState
WALLFACEEYE_WAIT_INTRO_LEFT  = $01
WALLFACEEYE_WAIT_INTRO_RIGHT = $01

; WallFaceState
WALLFACE_CHECK_DEFEATED      = $04
WALLFACE_DEATH_FADE          = $06

; Weapon
WEAPON_MANA_SWORD            = $11

; WindowKind
WINDOW_KIND_DIALOGUE         = $00
WINDOW_KIND_SINGLE_LINE      = $01
WINDOW_KIND_GOLD             = $02
