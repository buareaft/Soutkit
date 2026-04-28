
import { 
  HdsNavigation, 
  HdsNavigationTitleMode, 
  HdsTabs, 
  HdsTabsController, 
  HdsNavigationMenuContentOptions, 
  ScrollEffectType, 
  hdsMaterial
} from '@kit.UIDesignKit';
import { SymbolGlyphModifier, curves } from "@kit.ArkUI";
import { vibrator } from '@kit.SensorServiceKit';

@Entry
@Component
struct Index {
  private scrollerForScroll: Scroller = new Scroller();
  private controller: HdsTabsController = new HdsTabsController();
  
  // 核心状态
  @State currentIndex: number = 0;
  @State customMaterialLevel: hdsMaterial.MaterialLevel = hdsMaterial.MaterialLevel.EXQUISITE;
  
  // 修正：存储相对于悬浮条内部的局部 X 坐标
  @State itemRelativeXs: number[] = [0, 0, 0];
  @State itemWidth: number = 100;
  
  // 泡泡动态状态
  @State bubbleScale: number = 1.0;
  @State isDragging: boolean = false;
  @State dragBubbleX: number = 0; 

  // 1. 顶部菜单配置
  private menus: HdsNavigationMenuContentOptions = {
    value: [] 
  };

  aboutToAppear(): void {
    let materialTypes: Array<hdsMaterial.MaterialType> = hdsMaterial.getSystemMaterialTypes();
    if (materialTypes.indexOf(hdsMaterial.MaterialType.IMMERSIVE) < 0) {
      this.customMaterialLevel = hdsMaterial.MaterialLevel.SMOOTH; 
    }
  }

  triggerHaptic(effectId: string) {
    try {
      vibrator.startVibration({
        type: 'preset',
        effectId: effectId,
        count: 1
      }, { id: 0, usage: 'unknown' });
    } catch (e) {}
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 第一层：最底层的沉浸式高对比背景，用于衬托光感
      Column()
        .width('100%').height('100%')
        .linearGradient({ 
          direction: GradientDirection.LeftTop, 
          colors: [[0xFF020E26, 0.0], [0xFF007DFF, 0.6], [0xFF1A1A1A, 1.0]] 
        })

      // 第二层：HDS 导航架构
      HdsNavigation() {
        Stack({ alignContent: Alignment.Bottom }) {
          // 自定义 TabBar 渲染：消除原生随页签移动的指示器干扰
          HdsTabs({ controller: this.controller }) {
            TabContent() { this.PageContent('主页') }.tabBar(this.TabItemBuilder('主页', 0, $r('sys.symbol.house')))
            TabContent() { this.PageContent('功能') }.tabBar(this.TabItemBuilder('功能', 1, $r('sys.symbol.square_grid_2x2')))
            TabContent() { this.PageContent('关于') }.tabBar(this.TabItemBuilder('关于', 2, $r('sys.symbol.person')))
          }
          .backgroundColor(Color.Transparent) 
          .barOverlap(true)
          .barPosition(BarPosition.End)
          .barFloatingStyle({
            barBottomMargin: 28,
            systemMaterialEffect: {
              materialType: hdsMaterial.MaterialType.ADAPTIVE,
              materialLevel: this.customMaterialLevel 
            }
          })
          .onChange((index: number) => {
            this.currentIndex = index;
          })

          // 【第三层】像素级对齐的拖拽泡泡指示器层
          this.BubbleIndicatorOverlay()
        }
        .width('100%').height('100%')
      }
      .backgroundColor(Color.Transparent)
      .mode(NavigationMode.Stack)
      .titleBar({
        content: { title: { mainTitle: 'Soutkit' }, menu: this.menus },
        style: {
          systemMaterialEffect: { materialType: hdsMaterial.MaterialType.ADAPTIVE, materialLevel: this.customMaterialLevel },
          scrollEffectOpts: { enableScrollEffect: true, scrollEffectType: ScrollEffectType.GRADIENT_BLUR }
        }
      })
      .titleMode(HdsNavigationTitleMode.MINI)
      .bindToScrollable([this.scrollerForScroll])
      .hideBackButton(true)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .width('100%').height('100%')
  }

  // 自定义页签项：通过 position.x 捕捉每个页签在悬浮条内部的精确局部坐标
  @Builder
  TabItemBuilder(title: string, index: number, symbolId: Resource) {
    Column() {
      SymbolGlyph(symbolId).fontSize(24)
        .fontColor([this.currentIndex === index ? '#007DFF' : 'rgba(255,255,255,0.45)'])
      Text(title).fontSize(11).fontWeight(FontWeight.Bold).margin({ top: 2 })
        .fontColor(this.currentIndex === index ? '#007DFF' : 'rgba(255,255,255,0.45)')
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
    .onAreaChange((_, newValue: Area) => {
      // 核心修正：使用 newValue.position.x 获取相对于 HdsTabs 容器的局部坐标
      this.itemRelativeXs[index] = Number(newValue.position.x) + (Number(newValue.width) / 2);
      if (index === this.currentIndex) {
        this.itemWidth = Number(newValue.width);
      }
    })
  }

  // 泡泡指示器：通过局部物理坐标精准驱动，修复 X/Y 轴偏移
  @Builder
  BubbleIndicatorOverlay() {
    Row() {
      Row()
        .width(this.itemWidth - 6) 
        .height(60)           
        .backgroundColor('rgba(255,255,255,0.92)') // 奶白色泡泡底座
        .borderRadius(30)
        .shadow({ radius: 35, color: 'rgba(0,125,255,0.2)', offsetY: 12 })
        .scale({ x: this.bubbleScale, y: this.bubbleScale })
        .position({ 
          // 修正：16 为 HDS 悬浮条内部标准左边距
          x: this.isDragging ? 
             (this.dragBubbleX - (this.itemWidth - 6) / 2) : 
             (16 + this.itemRelativeXs[this.currentIndex] - (this.itemWidth - 6) / 2), 
          y: '87.5%' // 固定在悬浮条所在的垂直轨道
        })
        .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.Transparent)
    .gesture(
      GestureGroup(GestureMode.Parallel,
        LongPressGesture({ repeat: false })
          .onAction(() => {
            this.isDragging = true;
            this.triggerHaptic('haptic.effect.hard');
            this.getUIContext().animateTo({ curve: curves.springMotion(0.3, 0.6) }, () => {
              this.bubbleScale = 1.18; 
            })
          }),
        PanGesture()
          .onActionUpdate((event) => {
            if (this.isDragging) {
              this.dragBubbleX = event.fingerList[0].localX;
            }
          })
          .onActionEnd(() => {
            this.isDragging = false;
            this.triggerHaptic('haptic.effect.sharp');
            // 计算最终位置距离哪个页签中心最近
            let minDist = 99999;
            let targetIdx = this.currentIndex;
            for (let i = 0; i < 3; i++) {
              let absoluteSlotCenterX = 16 + this.itemRelativeXs[i];
              let dist = Math.abs(this.dragBubbleX - absoluteSlotCenterX);
              if (dist < minDist) {
                minDist = dist;
                targetIdx = i;
              }
            }
            this.getUIContext().animateTo({ curve: curves.springMotion(0.4, 0.8) }, () => {
              this.bubbleScale = 1.0;
              this.controller.changeIndex(targetIdx);
            })
          })
      )
    )
  }

  @Builder
  PageContent(title: string) {
    Scroll(this.scrollerForScroll) {
      Column() {
        Text(title)
          .fontSize(34).fontWeight(FontWeight.Bold).fontColor(Color.White)
          .width('100%').padding({ left: 24 }).margin({ top: 120, bottom: 30 })
        
        ForEach([1, 2, 3, 4], () => {
          Row()
            .width('92%').height(180).borderRadius(24)
            .backgroundColor('rgba(255,255,255,0.06)')
            .margin({ bottom: 16 })
            .border({ width: 0.5, color: 'rgba(255,255,255,0.1)' })
        })
      }.width('100%').padding({ bottom: 200 })
    }
    .width('100%').height('100%')
    .scrollBar(BarState.Off)
    .backgroundColor(Color.Transparent)
  }
}
