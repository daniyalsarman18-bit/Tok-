#import <UIKit/UIKit.h>
@interface CTSettingsViewController : UITableViewController
+ (BOOL)boolForKey:(NSString *)key;
+ (NSString *)stringForKey:(NSString *)key;
@end
