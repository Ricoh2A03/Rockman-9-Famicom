.segment "BSS"


.export NametableAddress, AttrTableAddress
.export NMIFlag, isDrawing, frameFinished

.export playerX, playerY, playerXSpeed, playerYSpeed, playerXFrac, playerYFrac
.export playerDir, playerAnim, playerAnimTimer

.export screenX, scrollX, scrollY, screenY

.export currentScene, currentStage, sceneToLoad

.export fadeMode, fadeState, fadeCount, fadeWait, PalCount


NametableAddress:
    .res 1
AttrTableAddress:
    .res 1

NMIFlag:
    .res 1
isDrawing:
    .res 1
frameFinished:
    .res 1

playerX:
    .res 1
playerY:
    .res 1
playerXSpeed:
    .res 1
playerYSpeed:
    .res 1
playerXFrac:
    .res 1
playerYFrac:
    .res 1
playerDir:
    .res 1
playerAnim:
    .res 1
playerAnimTimer:
    .res 1

screenX:
    .res 1
scrollX:
    .res 1
screenY:
    .res 1
scrollY:
    .res 1

currentScene:
    .res 1
currentStage:
    .res 1

sceneToLoad:
    .res 1

fadeMode:
    .res 1
fadeState:
    .res 1
fadeCount:
    .res 1
fadeWait:
    .res 1
PalCount:
    .res 1
