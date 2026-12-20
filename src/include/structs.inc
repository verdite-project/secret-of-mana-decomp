; Structures (db/**/structs.txt).

.struct Actor
    slotState            .res 2
    xPos                 .res 2
    yPos                 .res 2
    xSpeed               .res 1
    ySpeed               .res 1
    zSpeed               .res 1
                         .res 1
    moveTimer            .res 1
    layerFlags           .res 1
    frameChanged         .res 1
    drawJitter           .res 1
    displayFlags         .res 1
    hideTimer            .res 1
    facing               .res 1
    animId               .res 1
    animDelay            .res 1
    diagonalMove         .res 1
                         .res 2
    animScriptPos        .res 2
    animScriptStart      .res 2
    chargeGauge          .res 2
    actionKind           .res 1
    padButtons           .res 1
                         .res 2
    screenX              .res 2
    screenY              .res 2
    weaponPieceHeader    .res 1
    weaponOffset         .res 1
    weaponPieceIndex     .res 2
    frameFlags           .res 1
    moveOverride         .res 1
    animListPtr          .res 2
    controllerMask       .res 2
    trailHitMask         .res 1
    forcedAnimId         .res 1
    animKey              .res 2
    .union
        .struct    ; view aiSpawn
            removeWhenOffscreen  .res 1
        .endstruct
    .endunion
    frameBank            .res 1
    entityOffset         .res 2
    moveSkipDelay        .res 1
    moveSkipTimer        .res 1
                         .res 1
    shakeTimer           .res 1
    pushSpeedX           .res 1
    pushSpeedY           .res 1
    spawnPlacement       .res 1
    spawnTypeId          .res 1
    objectEvent          .res 2
    animStep             .res 1
    animStepActive       .res 1
    scriptedActionPending .res 1
    offscreen            .res 1
    entityFlags          .res 1
    height               .res 1
    initClearedByte      .res 1
    colorCycle2Delay     .res 1
    groundEffect         .res 1
    groundEventHigh      .res 1
    returnTileFlag       .res 1
    triggerTile          .res 1
    groundTile           .res 1
    lastGroundEffect     .res 1
    contactLatches       .res 1
    effectColorSet       .res 1
    charOffsets          .res 9
    pendingHits          .res 1
    struckMask           .res 1
    pushedBy             .res 2
    animCallActive       .res 1
    animReturnPos        .res 2
    effectState          .res 1
    weaponTrailActive    .res 1
    aiMoveFrames         .res 1
    dashGaugeFlags       .res 1
    aiWaitAnimEnd        .res 1
    attackAnimTable      .res 2
    aiMoveActive         .res 1
    attackWeaponKind     .res 1
    baseColorSet         .res 1
    weaponPieceTable     .res 2
    effectStreamPtr      .res 2
    frameStreamPtr       .res 2
    typeRecord           .res 16
    tileBase             .res 2
    tileBank             .res 1
    framePieceCount      .res 1
    effectPieceCount     .res 1
    aiHoldCharge         .res 1
    effectTileWord       .res 2
    frameFlip            .res 1
    shadowSize           .res 1
    frameTile            .res 1
    oamAttr              .res 1
    heldControllerMask   .res 1
    trailRestream        .res 1
    groundAttr           .res 1
                         .res 1
    .union
        .struct    ; view frame
            framePieces          .res 16
        .endstruct
    .endunion
                         .res 32
    weaponBoxOffset      .res 2
    weaponBoxSize        .res 2
                         .res 4
    hurtBoxOffset        .res 2
    hurtBoxSize          .res 2
    guardBoxOffset       .res 2
    guardBoxSize         .res 2
    effectPieces         .res 40
    paletteOffset        .res 2
    colorSetOffset       .res 2
    effectScriptPtr      .res 2
    effectScriptStart    .res 2
    colorCycle           .res 4
    colorCycle2          .res 4
    pendingSpellHit      .res 1
    pendingSpellKind     .res 1
    pendingSpellId       .res 1
    pendingSpellFlags    .res 1
    pendingSpellCaster   .res 2
                         .res 2
    .union
        .struct
            effectKind           .res 1
            castFlags            .res 1
                                 .res 6
            effectX              .res 2
            effectY              .res 2
                                 .res 36
        .endstruct
        .struct
            effectWork           .res 48
        .endstruct
        .struct    ; view missileChain
                                 .res 14
            chainSlot            .res 1
                                 .res 5
            chainStepTimer       .res 1
        .endstruct
        .struct    ; view missiles
            missileSlots         .res 48
        .endstruct
        .struct    ; view numberPopup
                                 .res 12
            popupPhaseStep       .res 1
            popupAmplitude       .res 1
            popupPhase           .res 1
            popupFadeTimer       .res 1
        .endstruct
        .struct    ; view onTarget
                                 .res 12
            effectSpeedX         .res 1
            effectSpeedY         .res 1
            effectMoveDelay      .res 1
            effectMoveTimer      .res 1
                                 .res 1
            effectItemId         .res 1
            savedZSpeed          .res 2
            savedColorCycle2Hi   .res 2
                                 .res 2
            savedActionKind      .res 1
            savedAnimCallActive  .res 1
            savedAnimReturnPos   .res 2
                                 .res 2
            savedColorCycle2     .res 2
                                 .res 4
            savedSpeeds          .res 2
        .endstruct
        .struct    ; view pieceAnim
                                 .res 4
            pieceAnimFlags       .res 1
            arcSourceOffset      .res 1
            pieceAnimCount       .res 1
            arcPiecesToAdd       .res 1
                                 .res 14
            arcRingIndex         .res 1
        .endstruct
    .endunion
    aiAction             .res 1
    aiActionArgs         .res 3
    aiScriptPos          .res 2
    aiCounters           .res 2
    aiMarkX              .res 2
    aiMarkY              .res 2
    aiFlags              .res 1
    aiLastAction         .res 1
    aiClearedByte        .res 1
    aiCallDepth          .res 1
    aiCallStack          .res 32
    spellId              .res 1
    spellLevel           .res 1
    spellHitSlots        .res 3
    hpChangeKind         .res 1
    spellTargetCount     .res 1
    spellSpirit          .res 1
    spellTargets         .res 3
    hpChangeValue        .res 2
    expNext              .res 3
    .union
        .struct
            typeId               .res 1
            level                .res 1
            hp                   .res 2
            hpMax                .res 2
            mp                   .res 1
            mpMax                .res 1
            strength             .res 1
            agility              .res 1
            constitution         .res 1
            intelligence         .res 1
            wisdom               .res 1
            exp                  .res 3
            status               .res 2
            absorbFlags          .res 1
            baseElements         .res 1
            attackSpecies        .res 1
            attackElement        .res 1
            criticalRate         .res 1
            hitRate              .res 1
            attackPower          .res 1
            attackStatus         .res 2
            attackLevel          .res 1
            weaponLevel          .res 1
            saberHits            .res 1
            statusSeen           .res 2
            weakMask             .res 2
            resistMask           .res 2
            evade                .res 1
            defense              .res 2
            magicEvade           .res 1
            magicDefense         .res 2
            statusProtect        .res 2
            aiTargetA            .res 1
            aiTargetB            .res 1
            saberPower           .res 1
            hitSound             .res 1
            buffs                .res 1
            combatFlags          .res 1
            immobileTimer        .res 1
            confusionTimer       .res 1
            flinchTimer          .res 1
            formTimer            .res 1
            poisonTimer          .res 1
            attackBuffTimer      .res 1
            wallCharges          .res 1
            statusTickCounter    .res 1
            hitBuffTimer         .res 1
            evadeBuffTimer       .res 1
            defenseBuffTimer     .res 1
            barrierHp            .res 2
            barrierReduction     .res 1
            weaponLevels         .res 4
            magicLevels          .res 4
            reward               .res 2
            deathInfo            .res 1
                                 .res 3
            chestChance          .res 1
            fixedTrap            .res 1
            weaponExp            .res 8
            magicExp             .res 8
            armor                .res 3
            attackRecord         .res 1
            weaponType           .res 1
            reaction             .res 1
            damageBonus          .res 1
            baseType             .res 1
            weapon               .res 1
            weaponAlt            .res 1
                                 .res 2
            lastHitBy            .res 1
            attackRecoveryTimer  .res 1
            statusApplied        .res 2
            weaponHitBy          .res 1
            pendingDamage        .res 2
            pendingHeal          .res 2
            pendingMpLoss        .res 1
            pendingMpGain        .res 1
            statusChance         .res 1
            hitCooldown          .res 1
                                 .res 1
            refreshFlags         .res 1
            kindFlags            .res 1
            castPoseFrames       .res 1
            spellPower           .res 2
                                 .res 1
        .endstruct
        .struct    ; view stats
            statBlock            .res 128
        .endstruct
    .endunion
.endstruct

.struct AltScene
    sprites              .res 18
    frame                .res 2
    waitFrames           .res 2
    palette              .res 1
                         .res 1
.endstruct

.struct BossObject
                         .res 20
    actionDuration       .res 2
                         .res 23
    thinkDelay           .res 2
                         .res 25
    actionStepRoutine    .res 2
    actionEndTest        .res 2
    extraStates          .res 2
                         .res 44
    .union
        .struct
            currentAction        .res 2
        .endstruct
        .struct    ; view tropicallo
            savedPiece4X         .res 1
            savedPiece3X         .res 1
        .endstruct
    .endunion
    actionFlags          .res 2
    mode                 .res 2
    castPending          .res 2
    listKind             .res 2
                         .res 37
    targetSlot           .res 1
                         .res 1
    targetDir            .res 1
                         .res 4
    actionList           .res 2
    actionListPos        .res 2
    initRoutine          .res 2
    idleRoutine          .res 2
    decideRoutine        .res 2
    hitRoutine           .res 2
    startList            .res 2
    hitList              .res 2
                         .res 320
.endstruct

.struct BurstParticle
    posX                 .res 2
    posY                 .res 2
    xSpeed               .res 2
    ySpeed               .res 2
.endstruct

.struct CameraSaveState
    cameraX1             .res 2
    cameraY1             .res 2
    cameraX2             .res 2
    cameraY2             .res 2
    mapId                .res 2
    layerFlags           .res 1
                         .res 101
    entityPositions      .res 144
.endstruct

.struct DeferNode
    .union
        .struct
            link                 .res 1
            dest                 .res 3
        .endstruct
        .struct    ; view freeList
            freeLink             .res 2
        .endstruct
    .endunion
    count                .res 1
    data                 .res 3
.endstruct

.struct DmaRequest
    dmap                 .res 1
    bbad                 .res 1
    source               .res 3
    byteCount            .res 2
                         .res 2
    vmainOrChannel       .res 1
    dest                 .res 3
    group                .res 1
                         .res 1
    type                 .res 1
.endstruct

.struct Dragon
                         .res 126
    side                 .res 2
                         .res 384
.endstruct

.struct DragonPart
                         .res 176
    dragon               .res 2
    anim                 .res 2
                         .res 332
.endstruct

.struct DrawList
    actors               .res 32
    sortKeys             .res 30
    entryBytes           .res 2
.endstruct

.struct EntityRecord
    state                .res 1
                         .res 1
    actorOffset          .res 2
                         .res 3
    flags                .res 1
    flagIndex            .res 1
    flagRange            .res 1
    tileX                .res 1
    tileY                .res 1
    placement            .res 1
    typeId               .res 1
    event                .res 2
.endstruct

.struct FlyerVars
    pieceFlipBits        .res 1
    frame                .res 1
    velocityY            .res 2
    velocityX            .res 2
    posYFrac             .res 1
    posY                 .res 2
    posXFrac             .res 1
    posX                 .res 2
    objects              .res 18
    moveCount            .res 2
    piecesLeft           .res 2
    pieceIndexOrTile     .res 2
.endstruct

.struct FxBeamSegment
    sprite               .res 2
    posY                 .res 2
    posX                 .res 2
    frame                .res 2
    frameTimer           .res 2
    direction            .res 2
    framesLeft           .res 2
                         .res 2
.endstruct

.struct FxBouquetFlower
    sprites              .res 8
    posY                 .res 2
    posX                 .res 2
.endstruct

.struct FxBouquetGroup
    flowerA              .res 12
    flowerB              .res 12
    frameTimer           .res 2
    frame                .res 2
.endstruct

.struct FxBurstHalf
    sprites              .res 20
    posY                 .res 2
    posX                 .res 2
    frame                .res 1
                         .res 1
.endstruct

.struct FxDarkForce
    particles            .res 80
    targetY              .res 2
    targetX              .res 2
    lifetime             .res 2
    order                .res 1
                         .res 1
.endstruct

.struct FxDarkForceParticle
    sprite               .res 2
    posY                 .res 3
    posX                 .res 3
    velY                 .res 3
    velX                 .res 3
    age                  .res 2
.endstruct

.struct FxDma
    dmap                 .res 1
    bbad                 .res 1
    source               .res 3
    size                 .res 2
                         .res 2
    vmain                .res 1
    dest                 .res 3
    group                .res 1
                         .res 1
    kind                 .res 1
.endstruct

.struct FxEffectSlot
    target               .res 1
                         .res 1
    arg                  .res 2
    stepHandler          .res 2
    endHandler           .res 2
.endstruct

.struct FxEvilGate
    sprites              .res 32
    posY                 .res 2
    posX                 .res 2
    phase                .res 1
                         .res 1
.endstruct

.struct FxFieldDrift
    velY                 .res 3
    velX                 .res 3
.endstruct

.struct FxFieldParticle
    sprite               .res 2
    posY                 .res 3
    posX                 .res 3
    driftSet             .res 1
                         .res 1
.endstruct

.struct FxFieldParticles
    particles            .res 240
    drift                .res 18
    driftChange          .res 6
    activeCount          .res 2
    nextParticle         .res 2
    spawnTimer           .res 2
    spawnInterval        .res 2
    driftTimer           .res 1
                         .res 1
.endstruct

.struct FxFireBouquet
    groups               .res 224
    centreY              .res 2
    centreX              .res 2
    angle                .res 2
    angleStep            .res 2
    launchTimer          .res 2
    groupIndex           .res 2
    round                .res 2
.endstruct

.struct FxFireball
    trail                .res 80
    history              .res 480
    targetY              .res 2
    targetX              .res 2
    posY                 .res 3
    posX                 .res 3
    heading              .res 1
    historyIndex         .res 1
    turn                 .res 1
    phase                .res 1
    distance             .res 2
.endstruct

.struct FxFireballTrail
    sprite               .res 2
    posY                 .res 2
    posX                 .res 2
    frameBase            .res 1
    historyIndex         .res 1
.endstruct

.struct FxLucentBeam
    segments             .res 320
    targetY              .res 2
    targetX              .res 2
    posY                 .res 2
    posX                 .res 2
    velY                 .res 2
    velX                 .res 2
    direction            .res 2
    segmentLength        .res 2
    segmentIndex         .res 2
    phaseTimer           .res 2
    phase                .res 2
.endstruct

.struct FxPalette
    colour0              .res 2
    colours              .res 30
.endstruct

.struct FxPaletteLayer
    palettes             .res 16
    stepKinds            .res 2
    paletteTimer         .res 2
    paletteInterval      .res 2
    paletteFrame         .res 2
    colourSelect         .res 2
    frameColours         .res 2
                         .res 2
    colourTimer          .res 2
    colourInterval       .res 2
    pulseStep            .res 1
                         .res 1
    colourMath           .res 1
                         .res 1
    rotateTimer          .res 2
.endstruct

.struct FxPosition
    posY                 .res 2
    posX                 .res 2
.endstruct

.struct FxRegShadows
    inidisp              .res 1
                         .res 47
    cgwsel               .res 1
    cgadsub              .res 1
    coldata              .res 1
                         .res 45
.endstruct

.struct FxRegWrite
    .union
        .struct
            register             .res 1
            next                 .res 1
        .endstruct
        .struct    ; view freeList
            nextFree             .res 2
        .endstruct
    .endunion
    value                .res 2
.endstruct

.struct FxSpellEffect
    slots                .res 32
    posY                 .res 2
    posX                 .res 2
    heading              .res 1
    kind                 .res 1
    flags                .res 1
    targetCount          .res 1
    caster               .res 2
    frameLimit           .res 2
    repeat               .res 1
                         .res 1
.endstruct

.struct FxSprite
    flags                .res 1
    palette              .res 1
    posY                 .res 2
    posX                 .res 2
    tile                 .res 1
    tileHigh             .res 1
    active               .res 1
                         .res 1
    oamIndex             .res 1
    priority             .res 1
    group                .res 2
                         .res 2
.endstruct

.struct FxSpriteGroup
    sprites              .res 8
    active               .res 1
    firstOamIndex        .res 1
    groupTimes8          .res 1
    priority             .res 1
                         .res 4
.endstruct

.struct FxStreak
    sprite               .res 2
    posY                 .res 2
    posX                 .res 2
    posXFraction         .res 1
                         .res 1
    velX                 .res 2
    velXFraction         .res 1
                         .res 1
    frame                .res 2
    frameTimer           .res 2
.endstruct

.struct FxStreaks
    streaks              .res 320
    targetY              .res 2
    targetX              .res 2
    nextStreak           .res 2
    spawnsLeft           .res 2
    spawnTimer           .res 2
.endstruct

.struct FxTargetBurst
    sprites              .res 20
    posY                 .res 2
    posX                 .res 2
    frame                .res 1
                         .res 1
    sprites2             .res 20
    posY2                .res 2
    posX2                .res 2
    frame2               .res 1
                         .res 1
    originY              .res 2
    originX              .res 2
    phase                .res 1
    burstsLeft           .res 1
.endstruct

.struct HdmaTableSlot
    table                .res 2
    request              .res 2
.endstruct

.struct HuffNode
    zeroChild            .res 2
    oneChild             .res 2
.endstruct

.struct HuffReader
    pointer              .res 3
                         .res 1
    bitBuffer            .res 2
    bitsLeft             .res 1
    pendingRun           .res 1
.endstruct

.struct IrisSparkle
    radius               .res 1
    pulsePhase           .res 1
    pulseSpeed           .res 1
    angle                .res 1
                         .res 1
    animCounter          .res 1
    oamTileAttr          .res 2
.endstruct

.struct JabberHead
                         .res 21
    timer                .res 2
                         .res 50
    step                 .res 2
                         .res 43
    targetX              .res 2
    targetY              .res 2
    headIndex            .res 2
                         .res 5
    command              .res 2
    lost                 .res 2
                         .res 43
    body                 .res 2
                         .res 2
    headTile             .res 2
    historyIndex         .res 2
    offsetX              .res 2
    offsetY              .res 2
    velocityX            .res 2
    velocityY            .res 2
                         .res 320
.endstruct

.struct Jabberwocky
                         .res 176
    head0                .res 2
    head1                .res 2
                         .res 4
    cooldown             .res 2
                         .res 2
    savedValue           .res 2
    hpThreshold          .res 2
                         .res 320
.endstruct

.struct JoyPadRecord
    connected            .res 1
    owner                .res 1
    held                 .res 2
    pressed              .res 2
    released             .res 2
    pressMask            .res 2
    releaseMask          .res 2
                         .res 4
.endstruct

.struct LimeSlime
                         .res 10
    counterSpell         .res 1
                         .res 165
    element              .res 2
    hitFlag              .res 2
    body                 .res 2
    blobsThrown          .res 2
                         .res 328
.endstruct

.struct LimeSlimeBlob
                         .res 176
    slime                .res 2
    target               .res 2
    lastZSpeed           .res 2
                         .res 330
.endstruct

.struct LimeSlimeBody
                         .res 176
    wobbleAngle          .res 2
    rotation             .res 2
    scale                .res 2
    slime                .res 2
    targetScale          .res 2
                         .res 326
.endstruct

.struct LimeSlimeFlash
                         .res 176
    step                 .res 2
                         .res 334
.endstruct

.struct ManaBeast
                         .res 176
    scale                .res 2
    angle                .res 2
    spin                 .res 2
    phase                .res 2
    scaleXStep           .res 2
    scaleYStep           .res 2
    spinStep             .res 2
                         .res 322
.endstruct

.struct MissileSlot
    kind                 .res 1
                         .res 1
    .union
        .struct
            heading              .res 1
        .endstruct
        .struct    ; view trail
            trailBytesDelay      .res 1
        .endstruct
    .endunion
    .union
        .struct
            speed                .res 1
        .endstruct
        .struct    ; view trail
            trailBytes           .res 1
        .endstruct
    .endunion
    delay                .res 1
    maxSpeed             .res 1
    target               .res 2
    posX                 .res 2
    posY                 .res 2
    .union
        .struct
            fracX                .res 1
            fracY                .res 1
        .endstruct
        .struct    ; view trail
            trailOffset          .res 2
        .endstruct
    .endunion
                         .res 2
.endstruct

.struct MsgRecord
    link                 .res 2
    kind                 .res 1
    payload              .res 5
.endstruct

.struct OamBuffer
    entries              .res 512
    highTable            .res 32
.endstruct

.struct OamEntry
    posX                 .res 1
    posY                 .res 1
    tile                 .res 1
    attr                 .res 1
.endstruct

.struct PaletteAnimEntry
    kind                 .res 1
    direction            .res 1
    delay                .res 1
    delayReload          .res 1
    rowOffset            .res 2
    step                 .res 2
    dataPtr              .res 2
    firstColour          .res 1
    lastColour           .res 1
    colourSpan           .res 1
                         .res 3
.endstruct

.struct PaletteTask
                         .res 41
    rowAddress           .res 2
                         .res 105
    state                .res 2
                         .res 4
    stepsLeft            .res 2
    paletteId            .res 2
    target               .res 2
    currentRgb           .res 2
                         .res 1
    targetRgb            .res 2
                         .res 347
.endstruct

.struct PicColour
    red                  .res 1
    green                .res 1
    blue                 .res 1
                         .res 1
.endstruct

.struct PieceList
    count                .res 1
    pieces               .res 124
                         .res 3
.endstruct

.struct PpuWriteNode
    .union
        .struct
            register             .res 1
            next                 .res 1
        .endstruct
        .struct    ; view freeList
            freeLink             .res 2
        .endstruct
    .endunion
    value                .res 2
.endstruct

.struct Projectile
                         .res 176
    parent               .res 2
    target               .res 2
    kind                 .res 2
    paletteId            .res 2
    targetSlot           .res 2
    paletteTimer         .res 2
    flashColor           .res 2
    pullSide             .res 2
                         .res 320
.endstruct

.struct Rect
    left                 .res 2
    top                  .res 2
    right                .res 2
    bottom               .res 2
.endstruct

.struct RingEntrySprite
    state                .res 2
    screenX              .res 2
    screenY              .res 2
    tileAttr             .res 2
    angle                .res 2
    markerOam            .res 2
                         .res 4
.endstruct

.struct SaveSlot
    headMarker           .res 1
    checksum             .res 2
    gameState            .res 128
    packedFlags          .res 128
    character0           .res 128
    character1           .res 128
    character2           .res 128
    actorHead0           .res 6
    actorHead1           .res 6
    actorHead2           .res 6
    savedControllerConfig .res 3
    controllerMask       .res 1
    windowSettings       .res 17
    entrance             .res 2
    patternsAndGrid      .res 11
    saveCount            .res 1
    latestSaveCount      .res 1
    savedReturnDoor      .res 2
    tailMarker           .res 1
                         .res 324
.endstruct

.struct SavedEntityPos
    tileX                .res 1
    tileY                .res 1
    placement            .res 1
.endstruct

.struct SceneSprite
    highBits             .res 1
    posX                 .res 1
    posY                 .res 1
    tile                 .res 2
.endstruct

.struct SetupObject
                         .res 24
    paletteRows          .res 4
                         .res 2
    sizeIndex            .res 2
                         .res 9
    mapXSub              .res 2
    mapX                 .res 2
                         .res 3
    mapYSub              .res 2
    mapY                 .res 2
    hitReaction          .res 1
                         .res 5
    xSpeedSub            .res 2
    xSpeed               .res 2
    ySpeedSub            .res 2
    ySpeed               .res 2
    spawnParam           .res 2
                         .res 10
    blockedDirs          .res 1
                         .res 1
    charOffsets          .res 9
                         .res 2
    contactBits          .res 1
                         .res 6
    centerYOffset        .res 2
    zSub                 .res 2
    z                    .res 2
                         .res 8
    drawFlags            .res 2
    defeatEvent          .res 2
                         .res 2
    actionTable          .res 2
    deathRoutine         .res 2
                         .res 14
    pieceXOffset         .res 1
    pieceYOffset         .res 1
                         .res 2
    selfDraw             .res 2
    updateHandler        .res 2
    actionHandler        .res 2
                         .res 2
    state                .res 2
    stateTimer           .res 2
    flags                .res 2
    animScript           .res 2
    animPos              .res 2
    animDelay            .res 2
    framePtr             .res 3
    paletteBase          .res 2
    groundOffset         .res 2
    shadowSize           .res 2
    targetSlot           .res 1
                         .res 3
    frameCounter         .res 2
                         .res 1
    params               .res 16
    weaponBoxOffset      .res 2
    weaponBoxSize        .res 2
    zSpeedSub            .res 2
    zSpeed               .res 2
    hurtBoxOffset        .res 2
    hurtBoxSize          .res 2
    guardBoxOffset       .res 2
    guardBoxSize         .res 2
                         .res 304
.endstruct

.struct ShootStar
    sprite               .res 2
    phase                .res 1
                         .res 1
    holdCount            .res 1
                         .res 1
.endstruct

.struct ShopPriceGroup
    firstId              .res 2
                         .res 2
    priceTable           .res 2
.endstruct

.struct SprGroup
    objects              .res 8
    inUse                .res 1
    order                .res 1
    index                .res 1
    kind                 .res 1
                         .res 4
.endstruct

.struct SprObject
    flags                .res 1
    palette              .res 1
    yPos                 .res 2
    xPos                 .res 2
    tile                 .res 1
    tilePage             .res 1
    inUse                .res 1
    order                .res 1
    oamSlot              .res 1
    kind                 .res 1
    group                .res 2
                         .res 2
.endstruct

.struct SpritePiece
    offsetX              .res 1
    offsetY              .res 1
    tile                 .res 2
.endstruct

.struct StartingEquipment
    armor                .res 3
    weapon               .res 1
.endstruct

.struct SwapFlight
    posX                 .res 1
    posY                 .res 1
    height               .res 1
    liftSpeed            .res 1
    velX                 .res 2
    fracX                .res 1
                         .res 1
    velY                 .res 2
    fracY                .res 1
                         .res 1
    oamEntry             .res 2
                         .res 2
.endstruct

.struct TaskBlock
    link                 .res 2
    state                .res 1
    priority             .res 1
    id                   .res 1
    creatorId            .res 1
    savedStack           .res 2
    privateBlock         .res 2
    messageQueue         .res 2
    timer                .res 2
                         .res 2
.endstruct

.struct TaskCreateFrame
                         .res 2
    newTask              .res 2
    descriptor           .res 10
.endstruct

.struct TaskRecord
    mainRoutine          .res 3
    priority             .res 1
    exitRoutine          .res 2
    unused               .res 2
    privateSize          .res 2
.endstruct

.struct TaskStackPage
                         .res 247
    entryReturn          .res 3
    trampolineReturn     .res 3
    exitReturn           .res 3
.endstruct

.struct Tile3bpp
    row0                 .res 3
    row1                 .res 3
    row2                 .res 3
    row3                 .res 3
    row4                 .res 3
    row5                 .res 3
    row6                 .res 3
    row7                 .res 3
.endstruct

.struct TileAnim2Record
    uploadPending        .res 1
    mode                 .res 1
    framesAddr           .res 2
    frameOffset          .res 2
    vramAddr             .res 2
    delayCounter         .res 1
    delay                .res 1
    uploadSource         .res 2
    uploadVram           .res 2
                         .res 2
.endstruct

.struct TileAnim2WordUpload
    vram0                .res 2
    data0                .res 2
    vram1                .res 2
    data1                .res 2
    vram2                .res 2
    data2                .res 2
    vram3                .res 2
    data3                .res 2
.endstruct

.struct TileAnimEntry
    kind                 .res 1
    phase                .res 1
    framesAddr           .res 2
    vramAddr             .res 2
    frameOffset          .res 2
.endstruct

.struct TileArea
    vramUnit             .res 1
    unitCount            .res 1
    depth                .res 1
                         .res 1
    nextTile             .res 2
    ownerMap             .res 2
.endstruct

.struct TilemapRecord
    vramUnit             .res 1
    sizeCode             .res 1
    buffer               .res 2
    clearedWord          .res 2
    clearedWord2         .res 2
.endstruct

.struct TimerSlot
    state                .res 1
    owner                .res 1
    frames               .res 2
.endstruct

.struct ViperSegment
                         .res 20
    signalOut            .res 2
                         .res 96
    path2Y               .res 2
    path3X               .res 2
    path3Y               .res 2
    path4X               .res 2
    path4Y               .res 2
    signal0              .res 2
    signal1              .res 2
                         .res 39
    faceDir              .res 2
                         .res 3
    leader               .res 2
    bobAngle             .res 2
    bobHeight            .res 2
    path0X               .res 2
    path0Y               .res 2
    path1X               .res 2
    path1Y               .res 2
    path2X               .res 2
                         .res 320
.endstruct

.struct WallFace
                         .res 171
    targetAngle          .res 2
                         .res 3
    activePart           .res 2
    lostEyesCount        .res 2
    eyeOrder             .res 2
    bothEyesLost         .res 2
    shotSide             .res 2
                         .res 326
.endstruct

.struct WallFaceCaster
                         .res 171
    targetAngle          .res 2
                         .res 3
    eye                  .res 2
    wall                 .res 2
    attack               .res 2
                         .res 330
.endstruct

.struct WallFaceEye
                         .res 171
    targetAngle          .res 2
                         .res 3
    wall                 .res 2
                         .res 334
.endstruct

.struct WallFaceOverlay
                         .res 176
    eye                  .res 2
    wall                 .res 2
                         .res 332
.endstruct

.struct WeaponTrail
    kindAndDelay         .res 1
    direction            .res 1
    posX                 .res 2
    posY                 .res 2
    height               .res 1
    lingerTimer          .res 1
    advancePhase         .res 1
    risePhase            .res 1
    phaseStep            .res 1
    startHeightUnread    .res 1
    piece                .res 4
.endstruct

.struct WeaponTrailSlot
    records              .res 48
    kind                 .res 1
                         .res 7
    doublePieces         .res 8
.endstruct
