import { 
  HdsNavigation, 
  HdsNavigationTitleMode, 
  HdsTabs, 
  HdsTabsController, 
  HdsNavigationMenuContentOptions, 
  ScrollEffectType, 
  hdsMaterial,
  HdsNavigationTitleBarOptions,
  HdsNavigationBadgeIconOptions
} from '@kit.UIDesignKit';
import { SymbolGlyphModifier } from "@kit.ArkUI";
import { HomeView } from './HomeView';

@Entry
@Component
struct Index {
  private scrollerForScroll: Scroller = new Scroller();
  private controller: HdsTabsController = new HdsTabsController();
  @State currentIndex: number = 0;

  // 统一的品牌色与未选中文字色 (浅色模式)
  private brandColor: string = '#007DFF'; // 华为鸿蒙标准科技蓝
  private unselectedColor: string = 'rgba(0, 0, 0, 0.6)'; // 浅色模式下的次级文字/图标色

  // 右上角搜索按钮配置
  private searchIcon: HdsNavigationBadgeIconOptions = {
    content: {
      icon: $r('sys.symbol.magnifyingglass'),
      action: () => { console.log('Search Clicked'); }
    }
  };

  private menus: HdsNavigationMenuContentOptions = {
    value: [this.searchIcon]
  };

  // 标题栏配置
  private titleBarConfig: HdsNavigationTitleBarOptions = {
    content: {
      title: { mainTitle: 'Soutkit' },
      menu: this.menus,
      backIcon: {
        icon: $r('sys.symbol.list_bullet'),
        action: () => { console.log('Menu Clicked'); }
      }
    },
    style: {
      scrollEffectOpts: {
        enableScrollEffect: true,
        scrollEffectType: ScrollEffectType.GRADIENT_BLUR
      },
      systemMaterialEffect: {
        materialType: hdsMaterial.MaterialType.ADAPTIVE,
        materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
      }
    },
    avoidLayoutSafeArea: true,
    enableComponentSafeArea: true
  };

  @Builder
  TabItemBuilder(title: string, index: number, symbol: string) {
    Column() {
      SymbolGlyph()
        .attributeModifier(new SymbolGlyphModifier($r('sys.symbol.' + symbol)))
        .fontSize(24)
        .fontColor([this.currentIndex === index ? this.brandColor : this.unselectedColor] as ResourceColor[])
      Text(title)
        .fontSize(11)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentIndex === index ? this.brandColor : this.unselectedColor)
        .margin({ top: 4 })
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
  }

  @Builder
  PageContent(title: string) {
    Scroll(this.scrollerForScroll) {
      Column() {
        // 页面标题优化 - 浅色模式使用深色文字
        Text(title)
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor('#182431') // 鸿蒙默认深色文本
          .width('100%')
          .padding({ left: 24 })
          .margin({ top: 120, bottom: 24 })
          .letterSpacing(1)

        // 占位卡片优化：浅色模式玻璃拟态
        ForEach([1, 2, 3, 4, 5, 6, 7, 8], () => {
          Row()
            .width('92%')
            .height(140)
            .borderRadius(24)
            .backgroundColor('rgba(255, 255, 255, 0.6)') // 半透明白色背景
            .border({ width: 1, color: 'rgba(255, 255, 255, 0.8)' }) // 白色高光边框
            .shadow({ radius: 30, color: 'rgba(0, 0, 0, 0.05)', offsetY: 10 }) // 极浅的柔和阴影
            .margin({ bottom: 16 })
            .backdropBlur(20) // 内部毛玻璃
        })
      }
      .width('100%')
      .padding({ bottom: 140 }) 
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  build() {
    Stack() {
      // 浅色模式背景：柔和的灰白渐变，提供清爽明亮的视觉体验
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#F1F3F5', 0.0], ['#E4E8EC', 1.0]] // 清爽明亮的浅色渐变
        })

      HdsNavigation() {
        HdsTabs({ controller: this.controller }) {
          TabContent() { HomeView({ scroller: this.scrollerForScroll }) }.tabBar(this.TabItemBuilder('主页', 0, 'house'))
          TabContent() { this.PageContent('功能') }.tabBar(this.TabItemBuilder('功能', 1, 'square_grid_2x2'))
          TabContent() { this.PageContent('关于') }.tabBar(this.TabItemBuilder('关于', 2, 'person'))
        }
        .width('100%')
        .height('100%')
        .barOverlap(true)
        .barPosition(BarPosition.End)
        .barFloatingStyle({
          barBottomMargin: 24,
          systemMaterialEffect: {
            materialType: hdsMaterial.MaterialType.ADAPTIVE,
            materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
          }
        })
        .onChange((index: number) => { this.currentIndex = index; })
      }
      .mode(NavigationMode.Stack)
      .titleBar(this.titleBarConfig)
      .bindToScrollable([this.scrollerForScroll])
      .hideBackButton(false)
      .titleMode(HdsNavigationTitleMode.MINI)
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])
    }
    .width('100%')
    .height('100%')
  }
}
