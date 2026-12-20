#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "CTSettingsViewController.h"

// ---- Заголовки приватных классов TikTok (проверь через class-dump для своей версии) ----
@interface AWESettingItemModel : NSObject
@property (nonatomic, copy) NSString *title, *identifier, *detail;
@property (nonatomic, assign) NSInteger type, cellType;
@property (nonatomic, copy) NSString *iconImageName;
@property (nonatomic, copy) void (^cellTappedBlock)(void);
@end
@interface AWESettingSectionModel : NSObject
@property (nonatomic, copy) NSString *sectionHeaderTitle;
@property (nonatomic, assign) NSInteger type;
@property (nonatomic, copy) NSArray *itemArray;
@end
@interface AWESettingsViewModel : NSObject
@property (nonatomic, weak) id controllerDelegate;
@end

static UIViewController *CTTop(void) {
  UIViewController *v = UIApplication.sharedApplication.keyWindow.rootViewController;
  while (v.presentedViewController) v = v.presentedViewController;
  return v;
}

// ---- 1. Раздел «Claude» в настройках TikTok ----
%hook AWESettingsViewModel
- (NSArray *)sectionDataArray {
  NSArray *orig = %orig;
  if (!orig.count) return orig;
  AWESettingItemModel *item = [[%c(AWESettingItemModel) alloc] init];
  item.identifier = @"claudetok"; item.title = @"ClaudeTok"; item.detail = @"Claude";
  item.type = 0; item.cellType = 26;
  item.cellTappedBlock = ^{
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:[CTSettingsViewController new]];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [CTTop() presentViewController:nav animated:YES completion:nil];
  };
  AWESettingSectionModel *sec = [[%c(AWESettingSectionModel) alloc] init];
  sec.sectionHeaderTitle = @"Claude"; sec.type = 0; sec.itemArray = @[item];
  NSMutableArray *m = [orig mutableCopy];
  [m insertObject:sec atIndex:0];
  return m;
}
%end

// ---- 2. Анимация листания ленты ----
%hook UIScrollView
- (void)setContentOffset:(CGPoint)o {
  %orig;
  if (![CTSettingsViewController boolForKey:@"ct_anim"]) return;
  if (!self.pagingEnabled || self.bounds.size.height < 400) return;
  CGFloat h = self.bounds.size.height;
  CGFloat p = fabs(fmod(o.y, h)) / h;          // 0..1 внутри страницы
  CGFloat d = MIN(p, 1 - p) * 2;               // 0 на странице, 1 между страницами
  self.layer.sublayers.firstObject.opacity = 1;
  for (UIView *v in self.subviews) {
    CGFloat s = 1 - 0.06 * d;
    v.transform = CGAffineTransformMakeScale(s, s);
    v.alpha = 1 - 0.25 * d;
  }
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)sv { %orig; }
%end

// ---- 3. Защита данных ----
static NSArray *CTBlockedHosts(void) {
  return @[@"log.tiktokv.com", @"mon.tiktokv.com", @"applog.", @"mcs-", @"sf16-ttcdn-tos", @"ib.snssdk.com", @"log.byteoversea.com", @"mon.musical.ly", @"xlog.", @"metrics"];
}
@interface CTBlockProtocol : NSURLProtocol @end
@implementation CTBlockProtocol
+ (BOOL)canInitWithRequest:(NSURLRequest *)r {
  if (![CTSettingsViewController boolForKey:@"ct_block_telemetry"]) return NO;
  NSString *h = r.URL.host ?: @"";
  for (NSString *b in CTBlockedHosts()) if ([h containsString:b]) return YES;
  return NO;
}
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)r { return r; }
- (void)startLoading { [self.client URLProtocol:self didFailWithError:[NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCancelled userInfo:nil]]; }
- (void)stopLoading {}
@end

%hook NSURLSessionConfiguration
+ (NSURLSessionConfiguration *)defaultSessionConfiguration {
  NSURLSessionConfiguration *c = %orig;
  NSMutableArray *p = [c.protocolClasses mutableCopy] ?: [NSMutableArray new];
  [p insertObject:[CTBlockProtocol class] atIndex:0];
  c.protocolClasses = p; return c;
}
%end

%hook UIPasteboard
- (NSString *)string { return [CTSettingsViewController boolForKey:@"ct_clip"] ? nil : %orig; }
- (NSArray *)strings { return [CTSettingsViewController boolForKey:@"ct_clip"] ? @[] : %orig; }
- (NSURL *)URL { return [CTSettingsViewController boolForKey:@"ct_clip"] ? nil : %orig; }
%end

// размытие в App Switcher
static UIVisualEffectView *CTBlur;
%hook AppDelegate
- (void)applicationWillResignActive:(UIApplication *)a {
  %orig;
  if (![CTSettingsViewController boolForKey:@"ct_privacy_blur"]) return;
  UIWindow *w = a.keyWindow;
  CTBlur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
  CTBlur.frame = w.bounds; [w addSubview:CTBlur];
}
- (void)applicationDidBecomeActive:(UIApplication *)a { %orig; [CTBlur removeFromSuperview]; CTBlur = nil; }
%end

// ---- 4. Тактильный отклик при смене видео ----
%hook AWEFeedCellViewController
- (void)viewDidAppear:(BOOL)animated {
  %orig;
  if ([CTSettingsViewController boolForKey:@"ct_haptic"])
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
}
%end
