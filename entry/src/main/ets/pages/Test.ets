import { 
  HdsNavigation, 
  HdsNavigationTitleBarOptions,
  HdsNavigationBadgeIconOptions,
  HdsNavigationMenuContentOptions,
  ScrollEffectType,
  hdsMaterial
} from '@kit.UIDesignKit';

let icon: HdsNavigationBadgeIconOptions = {
  icon: $r('sys.symbol.magnifyingglass'),
  action: () => {}
};

let titleBar: HdsNavigationTitleBarOptions = {
  content: {
    title: { mainTitle: 'Soutkit' },
    menu: { value: [icon] }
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
  hideBackButton: false,
  backButton: $r('sys.symbol.list_bullet')
};
