#import "CTSettingsViewController.h"

#define CT_BG     [UIColor colorWithRed:0.961 green:0.957 blue:0.929 alpha:1] // cream
#define CT_CARD   [UIColor colorWithRed:0.988 green:0.985 blue:0.968 alpha:1]
#define CT_ACCENT [UIColor colorWithRed:0.851 green:0.467 blue:0.341 alpha:1] // Claude terracotta
#define CT_TEXT   [UIColor colorWithRed:0.133 green:0.125 blue:0.113 alpha:1]

static NSArray *CTSections(void) {
  return @[
    @{@"title":@"Анимации", @"items":@[
      @{@"k":@"ct_anim", @"t":@"Анимация листания", @"d":@"Плавное затухание и масштаб при смене видео"},
      @{@"k":@"ct_haptic", @"t":@"Тактильный отклик", @"d":@"Лёгкая вибрация при смене видео"}]},
    @{@"title":@"Защита данных", @"items":@[
      @{@"k":@"ct_block_telemetry", @"t":@"Блокировать телеметрию", @"d":@"Режет запросы к хостам аналитики и трекинга"},
      @{@"k":@"ct_clip", @"t":@"Не читать буфер обмена", @"d":@"Запрещает приложению читать UIPasteboard"},
      @{@"k":@"ct_privacy_blur", @"t":@"Размытие в переключателе приложений", @"d":@"Скрывает содержимое в App Switcher"}]},
    @{@"title":@"Лента", @"items":@[
      @{@"k":@"ct_hide_ads", @"t":@"Скрывать рекламные ячейки", @"d":@"Пропускает ads/promo в ленте"},
      @{@"k":@"ct_autoscroll", @"t":@"Автолистание", @"d":@"Переход к следующему видео после окончания"}]},
    @{@"title":@"Скачивание", @"items":@[
      @{@"k":@"ct_info", @"t":@"Скачивание без водяного знака", @"d":@"Уже есть в BHTikTok++: кнопка «Поделиться» → Download", @"info":@YES}]}
  ];
}

@implementation CTSettingsViewController
+ (BOOL)boolForKey:(NSString *)key {
  id v = [[NSUserDefaults standardUserDefaults] objectForKey:key];
  return v ? [v boolValue] : YES;
}
+ (NSString *)stringForKey:(NSString *)key { return [[NSUserDefaults standardUserDefaults] stringForKey:key]; }

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"ClaudeTok";
  self.view.backgroundColor = CT_BG;
  self.tableView.backgroundColor = CT_BG;
  self.tableView.separatorColor = [CT_TEXT colorWithAlphaComponent:0.08];
  UILabel *h = [[UILabel alloc] initWithFrame:CGRectMake(0,0,0,110)];
  h.numberOfLines = 0; h.textAlignment = NSTextAlignmentCenter;
  NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString:@"✺ Claude\n" attributes:@{
    NSFontAttributeName:[UIFont fontWithName:@"Georgia" size:30] ?: [UIFont systemFontOfSize:30],
    NSForegroundColorAttributeName:CT_ACCENT}];
  [a appendAttributedString:[[NSAttributedString alloc] initWithString:@"Настройки для TikTok" attributes:@{
    NSFontAttributeName:[UIFont systemFontOfSize:14], NSForegroundColorAttributeName:[CT_TEXT colorWithAlphaComponent:.6]}]];
  h.attributedText = a;
  self.tableView.tableHeaderView = h;
  UINavigationBarAppearance *ap = [UINavigationBarAppearance new];
  [ap configureWithOpaqueBackground];
  ap.backgroundColor = CT_BG;
  ap.titleTextAttributes = @{NSForegroundColorAttributeName:CT_TEXT};
  self.navigationItem.standardAppearance = ap;
  self.navigationItem.scrollEdgeAppearance = ap;
  self.navigationController.navigationBar.tintColor = CT_ACCENT;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t { return CTSections().count; }
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return [CTSections()[s][@"items"] count]; }
- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s { return CTSections()[s][@"title"]; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
  NSDictionary *it = CTSections()[ip.section][@"items"][ip.row];
  UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
  c.backgroundColor = CT_CARD;
  c.textLabel.text = it[@"t"]; c.textLabel.textColor = CT_TEXT;
  c.detailTextLabel.text = it[@"d"]; c.detailTextLabel.numberOfLines = 0;
  c.detailTextLabel.textColor = [CT_TEXT colorWithAlphaComponent:.55];
  c.selectionStyle = UITableViewCellSelectionStyleNone;
  if (![it[@"info"] boolValue]) {
    UISwitch *sw = [UISwitch new]; sw.onTintColor = CT_ACCENT;
    sw.on = [CTSettingsViewController boolForKey:it[@"k"]];
    sw.accessibilityIdentifier = it[@"k"];
    [sw addTarget:self action:@selector(toggled:) forControlEvents:UIControlEventValueChanged];
    c.accessoryView = sw;
  }
  return c;
}
- (void)toggled:(UISwitch *)sw {
  [[NSUserDefaults standardUserDefaults] setBool:sw.on forKey:sw.accessibilityIdentifier];
}
@end
