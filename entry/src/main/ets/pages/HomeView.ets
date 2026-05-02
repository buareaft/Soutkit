import { SymbolGlyphModifier } from "@kit.ArkUI";

// 显式声明数据接口以满足 ArkTS 严格的对象字面量校验
export interface QuickToolItemData {
  name: string;
  symbol: string;
}

export interface RecentToolItemData {
  title: string;
  desc: string;
  symbol: string;
}

@Component
export struct HomeView {
  scroller: Scroller = new Scroller();

  // 1. 使用显式接口定义数组
  private quickTools: Array<QuickToolItemData> = [
    { name: '扫一扫', symbol: 'qrcode' },
    { name: '单位换算', symbol: 'arrow_left_and_right_circle' },
    { name: '时间计算', symbol: 'clock' },
    { name: '文字识别', symbol: 'doc_text_magnifyingglass' },
    { name: '计算器', symbol: 'number_square' },
    { name: '录音机', symbol: 'mic' },
    { name: '手电筒', symbol: 'flashlight' },
    { name: '指南针', symbol: 'paperplane' },
  ];

  // 2. 使用显式接口定义数组
  private recentTools: Array<RecentToolItemData> = [
    { title: '汇率转换', desc: '实时多币种汇率', symbol: 'dollarsign_circle' },
    { title: '尺子', desc: '精准屏幕测量', symbol: 'ruler' },
    { title: '量角器', desc: '角度测量工具', symbol: 'circle_grid_2x2' }
  ];

  @Builder
  QuickToolItem(name: string, symbol: string) {
    Column() {
      Stack() {
        SymbolGlyph()
          .attributeModifier(new SymbolGlyphModifier($r('sys.symbol.' + symbol)))
          .fontSize(28)
          .fontColor(['#007DFF'] as ResourceColor[])
      }
      .width(56)
      .height(56)
      .backgroundColor('rgba(255, 255, 255, 0.7)')
      .borderRadius(16)
      .backdropBlur(20)
      .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.05)', offsetY: 4 })
      .alignContent(Alignment.Center)

      Text(name)
        .fontSize(12)
        .fontColor('#182431')
        .margin({ top: 10 })
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
  }

  // 根据系统时间获取动态问候语
  getGreeting(): string {
    const hour = new Date().getHours();
    if (hour >= 5 && hour < 9) return '早上好，';
    if (hour >= 9 && hour < 11) return '上午好，';
    if (hour >= 11 && hour < 14) return '中午好，';
    if (hour >= 14 && hour < 18) return '下午好，';
    if (hour >= 18 && hour < 23) return '晚上好，';
    return '夜深了，早点休息，';
  }

  build() {
    Scroll(this.scroller) {
      Column() {
        // --- 模块一：顶部留白与欢迎语 ---
        Column() {
          Text(this.getGreeting())
            .fontSize(20)
            .fontColor('#182431')
            .margin({ bottom: 4 })
            .fontWeight(FontWeight.Normal)
          Text('今天想用点什么？')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#182431')
            .letterSpacing(1)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 120, left: 24, right: 24, bottom: 32 })

        // --- 模块二：快捷工具区 (4列网格) ---
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.quickTools, (item: QuickToolItemData) => {
            Column() {
              this.QuickToolItem(item.name, item.symbol)
            }
            .width('25%')
            .margin({ bottom: 24 })
          })
        }
        .padding({ left: 16, right: 16 })
        .width('100%')

        // --- 模块三：最近使用/推荐卡片 (横向滚动 List) ---
        Column() {
          Text('最近使用')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#182431')
            .width('100%')
            .padding({ left: 24, bottom: 16 })

          List({ space: 16 }) {
            ForEach(this.recentTools, (item: RecentToolItemData) => {
              ListItem() {
                Row() {
                  Stack() {
                    SymbolGlyph()
                      .attributeModifier(new SymbolGlyphModifier($r('sys.symbol.' + item.symbol)))
                      .fontSize(26)
                      .fontColor(['#007DFF'] as ResourceColor[])
                  }
                  .width(48)
                  .height(48)
                  .backgroundColor('rgba(0, 125, 255, 0.1)')
                  .borderRadius(12)
                  .margin({ right: 16 })
                  .alignContent(Alignment.Center)

                  Column() {
                    Text(item.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#182431')
                    Text(item.desc).fontSize(12).fontColor('rgba(0,0,0,0.6)').margin({ top: 4 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width(260)
                .padding(16)
                .backgroundColor('rgba(255, 255, 255, 0.6)')
                .border({ width: 1, color: 'rgba(255, 255, 255, 0.8)' })
                .borderRadius(24)
                .backdropBlur(20)
                .shadow({ radius: 20, color: 'rgba(0, 0, 0, 0.04)', offsetY: 8 })
              }
            })
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .padding({ left: 24, right: 24 })
          .width('100%')
        }
        .margin({ top: 16 })

        // --- 模块四：全部分类列表 ---
        Column() {
          Text('全部分类')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#182431')
            .width('100%')
            .padding({ left: 24, bottom: 16 })

          List({ space: 16 }) {
            ForEach(['效率工具', '图像工具', '系统工具', '开发辅助'], (category: string) => {
              ListItem() {
                Column() {
                  Text(category)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#182431')
                    .width('100%')
                    .padding({ bottom: 16 })
                  
                  Row() {
                    Text('功能入口 1').fontSize(14).fontColor('rgba(0,0,0,0.8)').layoutWeight(1)
                    Text('功能入口 2').fontSize(14).fontColor('rgba(0,0,0,0.8)').layoutWeight(1)
                    Text('功能入口 3').fontSize(14).fontColor('rgba(0,0,0,0.8)').layoutWeight(1)
                  }.width('100%').padding({ bottom: 8 })
                }
                .padding({ left: 20, right: 20, top: 20, bottom: 12 })
                .width('100%')
                .backgroundColor('rgba(255, 255, 255, 0.6)')
                .border({ width: 1, color: 'rgba(255, 255, 255, 0.8)' })
                .borderRadius(24)
                .backdropBlur(20)
                .shadow({ radius: 20, color: 'rgba(0, 0, 0, 0.04)', offsetY: 8 })
              }
            })
          }
          .padding({ left: 24, right: 24 })
          .width('100%')
        }
        .margin({ top: 32 })

      }
      .width('100%')
      .padding({ bottom: 160 }) 
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
