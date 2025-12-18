import { media } from "@kit.MediaKit";
import { audio } from "@kit.AudioKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { image } from '@kit.ImageKit';
import { common } from '@kit.AbilityKit'; // 1. 必须引入这个

export default class Resources {
  // ... (前面的常量定义保持不变) ...
  public static TILE_WIDTH: number = 48;
  public static BATTLE_FIELD_X: number = 0;
  public static BATTLE_FIELD_Y: number = 0;
  public static SHOW_GRID: boolean = false;
  public static SHOW_BORDER: boolean = false;

  public static BONUS: number = 0;
  public static EXPLODE: number = 1;
  public static BULLET: number = 2;
  public static PLAYER: number = 3;
  public static ENEMY: number = 4;
  public static SPLASH: number = 10;
  public static SCORE_SCREEN: number = 11;
  public static PLAYER_ICON: number = 12;
  public static FLAG: number = 13;
  public static ENEMY_ICON: number = 14;
  public static NUMBER_WHITE: number = 15;
  public static NUMBER_RED: number = 16;
  public static GAME_OVER_BIG: number = 17;
  public static GAME_OVER_SMALL: number = 18;
  public static SCORE: number = 19;
  public static PAUSE: number = 20;
  public static NUMBER_BLACK: number = 21;
  public static STAGE: number = 22;
  public static TURN_SOUND: number = 23;
  public static GAME_HELP: number = 27;
  public static GUIDEBEE_LOGO: number = 28;
  public static IP: number = 29;

  public static isPlayingSound: boolean = false;
  public static SCORE_SOUND: number = 1;
  public static OPEN_SOUND: number = 2;
  public static GAMEOVER_SOUND: number = 0;
  public static EXPLODE_SOUND: number = 4;
  public static SHOOT_SOUND: number = 3;

  public static loaded: boolean = false;
  public static stageFromTop2Bottom: boolean = false;
  public static highScore: number = 20000;
  public static gameLevel: number = 1;

  private static images: ImageBitmap[] = [];

  private static readonly imageNames: string[] = [
    'img00.jpeg', 'img01.jpeg', 'img02.jpeg', 'img03.jpeg', 'img04.jpeg',
    'img05.jpeg', 'img06.jpeg', 'img07.jpeg', 'img08.jpeg', 'img09.jpeg',
    'img10.jpeg', 'img11.jpeg', 'img12.png', 'img13.png', 'img14.png',
    'img15.jpeg', 'img16.jpeg', 'img17.jpeg', 'img18.png', 'img19.jpeg',
    'img20.jpeg', 'img21.png', 'img22.jpeg', 'img23.jpeg', 'img24.jpeg',
    'img25.jpeg', 'img26.jpeg', 'img27.jpeg', 'guidebee.png', 'ip.png'
  ];

  private static tileImage: ImageBitmap;
  private static settings: RenderingContextSettings = new RenderingContextSettings(true);

  private static soundPool: media.SoundPool;
  private static audioRendererInfo: audio.AudioRendererInfo = {
    usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
    rendererFlags: 1
  };
  private static playParameters: media.PlayParameters = {
    loop: 0,
    rate: audio.AudioRendererRate.RENDER_RATE_NORMAL,
    leftVolume: 1,
    rightVolume: 1,
    priority: 0
  };
  private static SOUND_IDS: number[] = [-1, -1, -1, -1, -1];

  private static createSounds(context: Context) {
    media.createSoundPool(5, Resources.audioRendererInfo, (error: BusinessError, soundPool_: media.SoundPool) => {
      if (error) {
        console.error("Failed to create sound pool");
        return;
      } else {
        Resources.soundPool = soundPool_;
        for (let i = 1; i <= 5; i++) {
          Resources.loadSound(context, i);
        }
      }
    });
  }

  private static loadSound(context: Context, no: number) {
    context.resourceManager.getRawFd('snd' + no + '.mp3', async (error, fd) => {
      if (error) {
        console.error('Failed to get raw fd for sound: ' + no, error);
        return;
      }
      await Resources.soundPool.load(fd.fd, fd.offset, fd.length).then((soundId: number) => {
        Resources.SOUND_IDS[no - 1] = soundId;
      });
    });
  }

  public static playSound(type: number) {
    if (!Resources.soundPool || Resources.SOUND_IDS[type] === -1) return;
    Resources.soundPool.play(Resources.SOUND_IDS[type], Resources.playParameters).catch((err: BusinessError) => {
      console.error('Failed to play soundpool: ' + err.message);
    });
  }

  public static getTileImage(): ImageBitmap {
    return Resources.tileImage;
  }

  // ============== 核心修改区域 Start ==============
  // 2. 这里的参数必须加上 context: common.UIAbilityContext
  public static async loadResources(context: common.UIAbilityContext) {
    if (Resources.loaded) return;

    try {
      const resourceMgr = context.resourceManager;

      // 1. 加载所有图片
      for (let i = 0; i < Resources.imageNames.length; i++) {
        const name = Resources.imageNames[i];
        try {
          const fileData = await resourceMgr.getRawFileContent(name);
          const imageSource = image.createImageSource(fileData.buffer);
          const pixelMap = await imageSource.createPixelMap();
          Resources.images[i] = new ImageBitmap(pixelMap);
        } catch (err) {
          console.error(`Failed to load image ${name}:`, err);
        }
      }

      // 2. 生成 TileImage
      if (Resources.images[5]) {
        let t: ImageBitmap = Resources.images[5];
        let offCanvas: OffscreenCanvas = new OffscreenCanvas(t.width * 6, t.height);
        let g = offCanvas.getContext("2d", Resources.settings);
        let imgWidth = 0;
        for (let i = 5; i < 10; i++) {
          if (Resources.images[i]) {
            t = Resources.images[i];
            g.drawImage(Resources.images[i], imgWidth, 0);
            imgWidth += t.width;
          }
        }
        Resources.tileImage = g.transferToImageBitmap();
      }

      // 3. 加载音频
      Resources.createSounds(context);

      Resources.loaded = true;
      console.info('Resources loaded successfully');
    } catch (e) {
      console.error('Failed to load resources:', JSON.stringify(e));
    }
  }
  // ============== 核心修改区域 End ==============

  public static getImage(index: number): ImageBitmap {
    return Resources.images[index];
  }
}