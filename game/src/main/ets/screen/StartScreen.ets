import { hilog } from '@kit.PerformanceAnalysisKit';
import { Sprite } from '@ohos/core';
import Resources from '../Resources';
import { KeyCode } from '@kit.InputKit';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct StartScreen {
  private w: number = 0;
  private h: number = 0;
  private offsetX: number = 0;
  private offsetY: number = 0;
  private pointerPos: number[][] = [[0, 0], [0, 0]];
  private currentPointerIndex: number = 0;
  private imgGameHelp: ImageBitmap | undefined | null;
  private imgTurnOnSound: ImageBitmap | undefined | null;
  private pointer: Sprite | undefined | null;
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  @State isLoading: boolean = true;

  build() {
    RelativeContainer() {
      if (this.isLoading) {
        Text("Loading Resources...")
          .fontColor(Color.White)
          .alignRules({ center: { anchor: '__container__', align: VerticalAlign.Center }, middle: { anchor: '__container__', align: HorizontalAlign.Center } })
      }

      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onAppear(async () => {
          if (!Resources.loaded) {
            await Resources.loadResources(getContext(this) as common.UIAbilityContext);
          }
          this.isLoading = false;
          if (this.w > 0 && this.h > 0) {
            this.initScreenComponents();
            this.draw();
          }
        })
        .onSizeChange((oldValue, newValue) => {
          this.w = JSON.parse(JSON.stringify(newValue)).width;
          this.h = JSON.parse(JSON.stringify(newValue)).height;
          if (!this.isLoading && Resources.loaded) {
            this.initScreenComponents();
            this.draw();
          }
        })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#000000')
    .focusable(true) // 核心：允许获取焦点
    .defaultFocus(true)
    .focusOnTouch(true)
    .onKeyEvent((e: KeyEvent) => {
      if (this.isLoading) return;
      if (e.type === KeyType.Down) {
        switch (e.keyCode) {
          case KeyCode.KEYCODE_2:
          case KeyCode.KEYCODE_DPAD_DOWN:
            this.currentPointerIndex = (this.currentPointerIndex + 1) % 2;
            break;
          case KeyCode.KEYCODE_8:
          case KeyCode.KEYCODE_DPAD_UP:
            this.currentPointerIndex = (this.currentPointerIndex - 1 + 2) % 2;
            break;
          case KeyCode.KEYCODE_5:
          case KeyCode.KEYCODE_SPACE:
          case KeyCode.KEYCODE_ENTER:
            Resources.isPlayingSound = (this.currentPointerIndex == 0);
            router.replaceUrl({ url: 'screen/GameScene' });
            break;
        }
        this.draw();
      }
    })
  }

  initScreenComponents() {
    this.imgGameHelp = Resources.getImage(Resources.GAME_HELP);
    this.imgTurnOnSound = Resources.getImage(Resources.TURN_SOUND);
    this.offsetX = this.w * .2;
    this.offsetY = this.h * .2;

    let players: ImageBitmap = Resources.getImage(Resources.PLAYER)
    if (players) {
      let tkWidth = players.width / 9;
      let tkHeight = players.height / 4;
      let offCanvas: OffscreenCanvas = new OffscreenCanvas(tkWidth, tkHeight)
      let offContext = offCanvas.getContext("2d", this.settings)
      offContext.drawImage(players, 0, tkHeight, tkWidth, tkHeight, 0, 0, tkWidth, tkHeight)
      this.pointer = new Sprite(offContext.transferToImageBitmap(), tkWidth, tkHeight, this.w * .06, this.w * .06)
      this.pointer.setBorder(Resources.SHOW_BORDER);
      this.pointerPos[0][0] = this.offsetX + this.w * .17;
      this.pointerPos[0][1] = this.offsetY + this.h * .31;
      this.pointerPos[1][0] = this.offsetX + this.w * .17;
      this.pointerPos[1][1] = this.offsetY + this.h * .353;
      this.pointer.setPosition(this.pointerPos[0][0], this.pointerPos[0][1]);
    }
  }

  draw() {
    if (!this.imgGameHelp || !this.imgTurnOnSound) return;
    this.context.fillStyle = '#000000';
    this.context.fillRect(0, 0, this.w, this.h)
    this.context.drawImage(this.imgGameHelp, this.offsetX, this.offsetY, this.w * .6, this.h * .6)
    this.context.drawImage(this.imgTurnOnSound, this.offsetX, this.offsetY + this.h * .25, this.w * .6, this.h * .13)
    if (this.pointer) {
      this.pointer.setPosition(this.pointerPos[this.currentPointerIndex][0], this.pointerPos[this.currentPointerIndex][1]);
      this.pointer.paint(this.context);
    }
  }
}