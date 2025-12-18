import { hilog } from '@kit.PerformanceAnalysisKit';
import { Sprite } from '@ohos/core';
import Resources from '../Resources';
import { KeyCode } from '@kit.InputKit';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit'; // 1. 必须引入 common 模块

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

  // 2. 添加加载状态标记，防止资源未加载时绘制导致崩溃
  @State isLoading: boolean = true;

  build() {
    RelativeContainer() {
      // 可选：添加一个简单的 Loading 提示，避免白屏
      if (this.isLoading) {
        Text("Loading...")
          .fontColor(Color.White)
          .alignRules({
            center: { anchor: '__container__', align: VerticalAlign.Center },
            middle: { anchor: '__container__', align: HorizontalAlign.Center }
          })
      }

      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onAppear(async () => {
          // 3. 异步加载资源，并传入 Context
          if (!Resources.loaded) {
            await Resources.loadResources(getContext(this) as common.UIAbilityContext);
          }
          this.isLoading = false;

          // 如果此时屏幕尺寸已知，则进行初始化
          if (this.w > 0 && this.h > 0) {
            this.initScreenComponents();
            this.draw();
          }
        })
        .onSizeChange((oldValue, newValue) => {
          this.w = JSON.parse(JSON.stringify(newValue)).width;
          this.h = JSON.parse(JSON.stringify(newValue)).height;

          // 只有当资源已加载且不再 loading 时才初始化
          if (!this.isLoading && Resources.loaded) {
            this.initScreenComponents();
            this.draw();
          }
        })
        .onReady(() => {
          if (!this.isLoading && Resources.loaded) {
            this.draw();
          }
        })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#000000') // 设置背景色，防止透明白屏
    .onKeyEvent((e: KeyEvent) => {
      // 加载中不响应按键
      if (this.isLoading) return;

      if (e.type === KeyType.Down) {
        switch (e.keyCode) {
          case KeyCode.KEYCODE_2:
          case KeyCode.KEYCODE_DPAD_DOWN:
            this.currentPointerIndex++;
            if (this.currentPointerIndex > 1) {
              this.currentPointerIndex = 0;
            }
            break;
          case KeyCode.KEYCODE_8:
          case KeyCode.KEYCODE_DPAD_UP:
            this.currentPointerIndex--;
            if (this.currentPointerIndex < 0) {
              this.currentPointerIndex = 1;
            }
            break;
          case KeyCode.KEYCODE_4:
          case KeyCode.KEYCODE_DPAD_LEFT:
            this.currentPointerIndex--;
            if (this.currentPointerIndex < 0) {
              this.currentPointerIndex = 1;
            }
            break;
          case KeyCode.KEYCODE_6:
          case KeyCode.KEYCODE_DPAD_RIGHT:
            this.currentPointerIndex++;
            if (this.currentPointerIndex > 1) {
              this.currentPointerIndex = 0;
            }
            break;
          case KeyCode.KEYCODE_5:
          case KeyCode.KEYCODE_SPACE:
          case KeyCode.KEYCODE_ENTER:
            if (this.currentPointerIndex == 0) {
              Resources.isPlayingSound = true;
            } else {
              Resources.isPlayingSound = false;
            }
            router.replaceUrl({ url: 'screen/GameScene' }) // 确保路由地址正确，原代码可能是 SplashScreen
            break;
        }
        this.draw();
      }
    })
  }

  // 4. 将初始化逻辑提取出来，复用代码
  initScreenComponents() {
    this.imgGameHelp = Resources.getImage(Resources.GAME_HELP);
    this.imgTurnOnSound = Resources.getImage(Resources.TURN_SOUND);
    this.offsetX = this.w * .2;
    this.offsetY = this.h * .2;

    let players: ImageBitmap = Resources.getImage(Resources.PLAYER)
    // 判空保护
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
    // 如果图片未加载完成，直接返回
    if (!this.imgGameHelp || !this.imgTurnOnSound) return;

    hilog.info(0x000005, 'startScreen', "=====> draw()");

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