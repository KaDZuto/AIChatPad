#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <Speech/Speech.h>

// --- Google Gemini Luxury Dark Palette ---
#define GEM_BG_MAIN          [UIColor colorWithRed:0.07 green:0.07 blue:0.08 alpha:1.0] /* #131314 */
#define GEM_SIDEBAR_BG       [UIColor colorWithRed:0.11 green:0.11 blue:0.12 alpha:1.0] /* #1E1F20 */
#define GEM_SURFACE_CARD     [UIColor colorWithRed:0.15 green:0.16 blue:0.18 alpha:1.0] /* #27292C */
#define GEM_BORDER           [UIColor colorWithRed:0.22 green:0.23 blue:0.25 alpha:1.0] /* #383A3E */
#define GEM_TEXT_PRIMARY     [UIColor colorWithRed:0.92 green:0.93 blue:0.94 alpha:1.0] /* #E3E3E3 */
#define GEM_TEXT_SECONDARY   [UIColor colorWithRed:0.62 green:0.64 blue:0.67 alpha:1.0] /* #9DA3A9 */
#define GEM_BLUE_ACCENT      [UIColor colorWithRed:0.31 green:0.53 blue:0.96 alpha:1.0] /* #4E87F5 */
#define GEM_PURPLE_ACCENT    [UIColor colorWithRed:0.65 green:0.48 blue:0.88 alpha:1.0] /* #A67BE0 */
#define GEM_INPUT_BG         [UIColor colorWithRed:0.12 green:0.13 blue:0.14 alpha:1.0] /* #1F2022 */
#define GEM_CODE_BG          [UIColor colorWithRed:0.10 green:0.10 blue:0.11 alpha:1.0] /* #18191B */

static UIFont *GeminiFont(CGFloat size, BOOL bold) {
    if (bold) return [UIFont boldSystemFontOfSize:size];
    return [UIFont systemFontOfSize:size];
}

static UIFont *GeminiMonoFont(CGFloat size) {
    UIFont *f = [UIFont fontWithName:@"Menlo" size:size];
    if (!f) f = [UIFont fontWithName:@"Courier" size:size];
    return f ?: [UIFont systemFontOfSize:size];
}

// Markdown Formatter for Dark Gemini Theme
static NSAttributedString *FormatGeminiMarkdown(NSString *rawText, BOOL isUser) {
    if (!rawText || rawText.length == 0) return [[NSAttributedString alloc] initWithString:@""];
    
    UIColor *textColor = isUser ? [UIColor whiteColor] : GEM_TEXT_PRIMARY;
    UIColor *codeBg = GEM_CODE_BG;
    UIColor *inlineCodeColor = GEM_BLUE_ACCENT;
    
    NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
    para.lineSpacing = 5.0;
    para.paragraphSpacing = 10.0;
    
    // Large, readable fonts (17pt base for tablet)
    NSDictionary *baseAttrs = @{
        NSFontAttributeName: GeminiFont(17, NO),
        NSForegroundColorAttributeName: textColor,
        NSParagraphStyleAttributeName: para
    };
    
    NSMutableAttributedString *res = [[NSMutableAttributedString alloc] initWithString:rawText attributes:baseAttrs];
    
    // Code blocks ```code```
    NSRegularExpression *codeBlockRegex = [NSRegularExpression regularExpressionWithPattern:@"```[a-zA-Z0-9_-]*\\n?([\\s\\S]*?)```" options:0 error:nil];
    NSArray *codeMatches = [codeBlockRegex matchesInString:res.string options:0 range:NSMakeRange(0, res.string.length)];
    for (NSTextCheckingResult *m in [codeMatches reverseObjectEnumerator]) {
        NSRange blockRange = m.range;
        NSRange innerRange = [m rangeAtIndex:1];
        NSString *codeText = [res.string substringWithRange:innerRange];
        
        NSMutableParagraphStyle *cPara = [[NSMutableParagraphStyle alloc] init];
        cPara.lineSpacing = 3.0;
        cPara.paragraphSpacing = 6.0;
        
        NSDictionary *cAttrs = @{
            NSFontAttributeName: GeminiMonoFont(15),
            NSForegroundColorAttributeName: [UIColor colorWithRed:0.82 green:0.88 blue:0.98 alpha:1.0],
            NSBackgroundColorAttributeName: codeBg,
            NSParagraphStyleAttributeName: cPara
        };
        NSAttributedString *codeAttrStr = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n", codeText] attributes:cAttrs];
        [res replaceCharactersInRange:blockRange withAttributedString:codeAttrStr];
    }
    
    // Inline code `cmd`
    NSRegularExpression *inlineRegex = [NSRegularExpression regularExpressionWithPattern:@"`([^`\\n]+)`" options:0 error:nil];
    NSArray *inlineMatches = [inlineRegex matchesInString:res.string options:0 range:NSMakeRange(0, res.string.length)];
    for (NSTextCheckingResult *m in [inlineMatches reverseObjectEnumerator]) {
        NSRange fullR = m.range;
        NSRange textR = [m rangeAtIndex:1];
        NSString *code = [res.string substringWithRange:textR];
        NSDictionary *iAttrs = @{
            NSFontAttributeName: GeminiMonoFont(15),
            NSForegroundColorAttributeName: inlineCodeColor,
            NSBackgroundColorAttributeName: codeBg
        };
        NSAttributedString *rep = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %@ ", code] attributes:iAttrs];
        [res replaceCharactersInRange:fullR withAttributedString:rep];
    }
    
    // Bold **text**
    NSRegularExpression *boldRegex = [NSRegularExpression regularExpressionWithPattern:@"\\*\\*([^\\*\\n]+)\\*\\*" options:0 error:nil];
    NSArray *boldMatches = [boldRegex matchesInString:res.string options:0 range:NSMakeRange(0, res.string.length)];
    for (NSTextCheckingResult *m in [boldMatches reverseObjectEnumerator]) {
        NSRange fullR = m.range;
        NSRange textR = [m rangeAtIndex:1];
        NSString *bText = [res.string substringWithRange:textR];
        NSDictionary *bAttrs = @{
            NSFontAttributeName: GeminiFont(17, YES),
            NSForegroundColorAttributeName: isUser ? [UIColor whiteColor] : [UIColor whiteColor]
        };
        NSAttributedString *rep = [[NSAttributedString alloc] initWithString:bText attributes:bAttrs];
        [res replaceCharactersInRange:fullR withAttributedString:rep];
    }
    
    // Headers # Title
    NSRegularExpression *headerRegex = [NSRegularExpression regularExpressionWithPattern:@"^(#{1,3})\\s+(.+)$" options:NSRegularExpressionAnchorsMatchLines error:nil];
    NSArray *headerMatches = [headerRegex matchesInString:res.string options:0 range:NSMakeRange(0, res.string.length)];
    for (NSTextCheckingResult *m in [headerMatches reverseObjectEnumerator]) {
        NSRange fullR = m.range;
        NSRange textR = [m rangeAtIndex:2];
        NSString *hText = [res.string substringWithRange:textR];
        NSDictionary *hAttrs = @{
            NSFontAttributeName: GeminiFont(21, YES),
            NSForegroundColorAttributeName: [UIColor whiteColor]
        };
        NSAttributedString *rep = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n", hText] attributes:hAttrs];
        [res replaceCharactersInRange:fullR withAttributedString:rep];
    }
    
    return res;
}


// Global In-Memory Image Cache
@interface AppImageCache : NSObject
+ (instancetype)shared;
- (UIImage *)imageForURL:(NSString *)urlStr;
- (void)loadImageURL:(NSString *)urlStr completion:(void(^)(UIImage *img))completion;
@end

@implementation AppImageCache {
    NSCache *_cache;
}
+ (instancetype)shared {
    static AppImageCache *inst;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ inst = [[AppImageCache alloc] init]; });
    return inst;
}
- (instancetype)init {
    if (self = [super init]) {
        _cache = [[NSCache alloc] init];
        _cache.countLimit = 100;
    }
    return self;
}
- (UIImage *)imageForURL:(NSString *)urlStr {
    return [_cache objectForKey:urlStr];
}
- (void)loadImageURL:(NSString *)urlStr completion:(void(^)(UIImage *img))completion {
    if (!urlStr || urlStr.length == 0) { if (completion) completion(nil); return; }
    UIImage *cached = [_cache objectForKey:urlStr];
    if (cached) {
        if (completion) completion(cached);
        return;
    }
    NSURL *u = [NSURL URLWithString:urlStr];
    if (!u) { if (completion) completion(nil); return; }
    
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:u cachePolicy:NSURLRequestReturnCacheDataElseLoad timeoutInterval:15];
    [req setValue:@"Mozilla/5.0 (iPad; CPU OS 10_3_3 like Mac OS X) AppleWebKit/603.3.8" forHTTPHeaderField:@"User-Agent"];
    
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (data && !error) {
            UIImage *img = [UIImage imageWithData:data];
            if (img) {
                [self->_cache setObject:img forKey:urlStr];
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (completion) completion(img);
                });
                return;
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(nil);
        });
    }] resume];
}
@end

#define DEFAULT_PROXY_HOST @"http://YOUR_SERVER_IP:8088"
#define DEFAULT_GEMINI_KEY @""
#define DEFAULT_OPENROUTER_KEY @""

#define PREF_PROXY_URL @"AIChat_ProxyURL"
#define PREF_GEMINI_KEY @"AIChat_GeminiKey"
#define PREF_OPENROUTER_KEY @"AIChat_OpenRouterKey"
#define PREF_CURRENT_PROVIDER @"AIChat_CurrentProvider"
#define PREF_CURRENT_MODEL @"AIChat_CurrentModel"
#define PREF_WEB_SEARCH @"AIChat_WebSearchEnabled"
#define PREF_CHATS @"AIChat_ChatsHistory"

@interface SettingsManager : NSObject
+ (instancetype)shared;
@property (nonatomic, strong) NSString *proxyUrl;
@property (nonatomic, strong) NSString *geminiKey;
@property (nonatomic, strong) NSString *openRouterKey;
@property (nonatomic, strong) NSString *currentProvider;
@property (nonatomic, strong) NSString *currentModel;
@property (nonatomic, assign) BOOL webSearchEnabled;
- (void)save;
@end

@implementation SettingsManager
+ (instancetype)shared {
    static SettingsManager *inst;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ inst = [[SettingsManager alloc] init]; });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
        self.proxyUrl = [d stringForKey:PREF_PROXY_URL] ?: DEFAULT_PROXY_HOST;
        self.geminiKey = [d stringForKey:PREF_GEMINI_KEY] ?: DEFAULT_GEMINI_KEY;
        self.openRouterKey = [d stringForKey:PREF_OPENROUTER_KEY] ?: DEFAULT_OPENROUTER_KEY;
        self.currentProvider = [d stringForKey:PREF_CURRENT_PROVIDER] ?: @"gemini";
        self.currentModel = [d stringForKey:PREF_CURRENT_MODEL] ?: @"gemini-3.5-flash-lite";
        self.webSearchEnabled = [d boolForKey:PREF_WEB_SEARCH];
    }
    return self;
}

- (void)save {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setObject:self.proxyUrl forKey:PREF_PROXY_URL];
    [d setObject:self.geminiKey forKey:PREF_GEMINI_KEY];
    [d setObject:self.openRouterKey forKey:PREF_OPENROUTER_KEY];
    [d setObject:self.currentProvider forKey:PREF_CURRENT_PROVIDER];
    [d setObject:self.currentModel forKey:PREF_CURRENT_MODEL];
    [d setBool:self.webSearchEnabled forKey:PREF_WEB_SEARCH];
    [d synchronize];
}
@end

@interface ChatStore : NSObject
+ (instancetype)shared;
- (NSMutableArray *)allChats;
- (NSDictionary *)getChatById:(NSString *)chatId;
- (NSString *)createNewChatWithTitle:(NSString *)title;
- (void)saveChat:(NSDictionary *)chatDict;
- (void)deleteChatById:(NSString *)chatId;
@end

@implementation ChatStore {
    NSMutableArray *_chats;
}

+ (instancetype)shared {
    static ChatStore *inst;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ inst = [[ChatStore alloc] init]; });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSArray *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:PREF_CHATS];
        if (saved && saved.count > 0) {
            _chats = [saved mutableCopy];
        } else {
            _chats = [NSMutableArray array];
            NSString *cid = [[NSUUID UUID] UUIDString];
            NSDictionary *firstChat = @{
                @"id": cid,
                @"title": @"Новый диалог",
                @"createdAt": @([[NSDate date] timeIntervalSince1970]),
                @"messages": @[
                    @{
                        @"role": @"assistant",
                        @"text": @"Привет! Я ваш ИИ-ассистент в дизайне Gemini.\n\nПоддерживаю текст, изображения, локальную диктовку речи и Live-аудио. Чем могу помочь?",
                        @"time": @([[NSDate date] timeIntervalSince1970])
                    }
                ]
            };
            [_chats addObject:firstChat];
            [self persist];
        }
    }
    return self;
}

- (void)persist {
    [[NSUserDefaults standardUserDefaults] setObject:_chats forKey:PREF_CHATS];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (NSMutableArray *)allChats {
    return _chats;
}

- (NSDictionary *)getChatById:(NSString *)chatId {
    for (NSDictionary *c in _chats) {
        if ([c[@"id"] isEqualToString:chatId]) return c;
    }
    return nil;
}

- (NSString *)createNewChatWithTitle:(NSString *)title {
    NSString *cid = [[NSUUID UUID] UUIDString];
    NSDictionary *chat = @{
        @"id": cid,
        @"title": title ?: @"Новый диалог",
        @"createdAt": @([[NSDate date] timeIntervalSince1970]),
        @"messages": [NSMutableArray array]
    };
    [_chats insertObject:chat atIndex:0];
    [self persist];
    return cid;
}

- (void)saveChat:(NSDictionary *)chatDict {
    for (NSUInteger i = 0; i < _chats.count; i++) {
        if ([_chats[i][@"id"] isEqualToString:chatDict[@"id"]]) {
            [_chats replaceObjectAtIndex:i withObject:chatDict];
            [self persist];
            return;
        }
    }
    [_chats insertObject:chatDict atIndex:0];
    [self persist];
}

- (void)deleteChatById:(NSString *)chatId {
    for (NSInteger i = _chats.count - 1; i >= 0; i--) {
        if ([_chats[i][@"id"] isEqualToString:chatId]) {
            [_chats removeObjectAtIndex:i];
        }
    }
    [self persist];
}
@end

@interface ChatsListViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, copy) void (^onChatSelected)(NSString *chatId);
@property (nonatomic, copy) void (^onOpenSettings)(void);
- (void)refreshList;
@end

@interface SettingsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>
@end

@interface ChatViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UITextViewDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate, AVAudioRecorderDelegate, AVAudioPlayerDelegate>
@property (nonatomic, strong) NSString *currentChatId;
- (void)loadChatWithId:(NSString *)chatId;
@end

@interface MainSplitViewController : UISplitViewController <UISplitViewControllerDelegate>
@end

@implementation MainSplitViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.delegate = self;
    self.presentsWithGesture = YES;
    self.preferredDisplayMode = UISplitViewControllerDisplayModeAutomatic;
    self.minimumPrimaryColumnWidth = 300;
    self.maximumPrimaryColumnWidth = 340;
    self.preferredPrimaryColumnWidthFraction = 0.32;
}

- (BOOL)splitViewController:(UISplitViewController *)splitViewController
collapseSecondaryViewController:(UIViewController *)secondaryViewController
 ontoPrimaryViewController:(UIViewController *)primaryViewController {
    return NO;
}
@end

// --- Chats List View Controller (Gemini Dark Sidebar) ---
@implementation ChatsListViewController {
    UITableView *_tableView;
    NSMutableArray *_chats;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Gemini AI";
    self.view.backgroundColor = GEM_SIDEBAR_BG;
    
    self.navigationController.navigationBar.barTintColor = GEM_SIDEBAR_BG;
    self.navigationController.navigationBar.tintColor = GEM_BLUE_ACCENT;
    self.navigationController.navigationBar.translucent = NO;
    self.navigationController.navigationBar.titleTextAttributes = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: GeminiFont(19, YES)
    };
    
    // New chat button with Gemini style '+'
    UIBarButtonItem *addBtn = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"ic_newchat.png"]
                                                               style:UIBarButtonItemStylePlain
                                                              target:self
                                                              action:@selector(onAddChat)];
    self.navigationItem.leftBarButtonItem = addBtn;
    
    // Settings gear button
    UIBarButtonItem *setBtn = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"ic_settings.png"]
                                                               style:UIBarButtonItemStylePlain
                                                              target:self
                                                              action:@selector(onSettings)];
    self.navigationItem.rightBarButtonItem = setBtn;
    
    _tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    _tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.backgroundColor = GEM_SIDEBAR_BG;
    _tableView.separatorColor = GEM_BORDER;
    _tableView.rowHeight = 72;
    [self.view addSubview:_tableView];
    
    [self refreshList];
}

- (void)refreshList {
    _chats = [[ChatStore shared] allChats];
    [_tableView reloadData];
}

- (void)onAddChat {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Новый чат"
                                                                   message:@"Тема диалога:"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.placeholder = @"Например: Анализ данных";
        tf.font = GeminiFont(16, NO);
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Создать" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *title = alert.textFields.firstObject.text;
        if (!title || title.length == 0) title = @"Новый диалог";
        NSString *newId = [[ChatStore shared] createNewChatWithTitle:title];
        [self refreshList];
        if (self.onChatSelected) self.onChatSelected(newId);
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)onSettings {
    if (self.onOpenSettings) self.onOpenSettings();
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _chats.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cid = @"GeminiChatCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cid];
        cell.backgroundColor = [UIColor clearColor];
        UIView *selBg = [[UIView alloc] init];
        selBg.backgroundColor = GEM_SURFACE_CARD;
        cell.selectedBackgroundView = selBg;
    }
    NSDictionary *chat = _chats[indexPath.row];
    cell.textLabel.text = chat[@"title"] ?: @"Диалог";
    cell.textLabel.font = GeminiFont(17, YES);
    cell.textLabel.textColor = GEM_TEXT_PRIMARY;
    
    NSArray *msgs = chat[@"messages"];
    if (msgs.count > 0) {
        NSDictionary *last = msgs.lastObject;
        NSString *prefix = [last[@"role"] isEqualToString:@"user"] ? @"Вы: " : @"ИИ: ";
        NSString *text = last[@"text"] ?: @"";
        if ([last[@"hasImage"] boolValue]) text = [@"📷 [Фото] " stringByAppendingString:text];
        cell.detailTextLabel.text = [prefix stringByAppendingString:text];
    } else {
        cell.detailTextLabel.text = @"Новый чат";
    }
    cell.detailTextLabel.font = GeminiFont(14, NO);
    cell.detailTextLabel.textColor = GEM_TEXT_SECONDARY;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *chat = _chats[indexPath.row];
    if (self.onChatSelected) self.onChatSelected(chat[@"id"]);
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        NSDictionary *chat = _chats[indexPath.row];
        [[ChatStore shared] deleteChatById:chat[@"id"]];
        [self refreshList];
    }
}
@end

// --- Settings View Controller (Gemini Dark Themed Form Sheet) ---
@implementation SettingsViewController {
    UITableView *_tableView;
    NSArray *_geminiModels;
    NSArray *_openRouterModels;
    NSDictionary *_openRouterKeyLimits;
    UIActivityIndicatorView *_spinner;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Настройки";
    self.view.backgroundColor = GEM_BG_MAIN;
    
    self.preferredContentSize = CGSizeMake(580, 640);
    self.navigationController.preferredContentSize = CGSizeMake(580, 640);
    
    self.navigationController.navigationBar.barTintColor = GEM_SIDEBAR_BG;
    self.navigationController.navigationBar.tintColor = GEM_BLUE_ACCENT;
    self.navigationController.navigationBar.translucent = NO;
    self.navigationController.navigationBar.titleTextAttributes = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: GeminiFont(18, YES)
    };
    
    UIBarButtonItem *doneBtn = [[UIBarButtonItem alloc] initWithTitle:@"Закрыть"
                                                                style:UIBarButtonItemStyleDone
                                                               target:self
                                                               action:@selector(onClose)];
    [doneBtn setTitleTextAttributes:@{NSFontAttributeName: GeminiFont(16, YES)} forState:UIControlStateNormal];
    self.navigationItem.rightBarButtonItem = doneBtn;
    
    _tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleGrouped];
    _tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.backgroundColor = GEM_BG_MAIN;
    _tableView.separatorColor = GEM_BORDER;
    _tableView.alwaysBounceHorizontal = NO;
    _tableView.showsHorizontalScrollIndicator = NO;
    _tableView.estimatedRowHeight = 65;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self.view addSubview:_tableView];
    
    _spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
    _spinner.center = CGPointMake(self.view.bounds.size.width/2, 220);
    _spinner.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    [self.view addSubview:_spinner];
    
    [self fetchModelsAndLimits];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _tableView.frame = self.view.bounds;
}

- (void)onClose {
    [[SettingsManager shared] save];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)fetchModelsAndLimits {
    [_spinner startAnimating];
    NSString *urlStr = [NSString stringWithFormat:@"%@/models", [SettingsManager shared].proxyUrl];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlStr]];
    req.timeoutInterval = 15;
    [req setValue:[SettingsManager shared].geminiKey forHTTPHeaderField:@"X-Gemini-Key"];
    [req setValue:[SettingsManager shared].openRouterKey forHTTPHeaderField:@"X-OpenRouter-Key"];
    
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->_spinner stopAnimating];
            if (data) {
                NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                if (json) {
                    self->_geminiModels = json[@"gemini"][@"models"] ?: @[];
                    self->_openRouterModels = json[@"openrouter"][@"models"] ?: @[];
                    self->_openRouterKeyLimits = json[@"openrouter"][@"key_info"] ?: @{};
                    [self->_tableView reloadData];
                }
            } else if (error) {
                UIAlertController *al = [UIAlertController alertControllerWithTitle:@"Ошибка связи"
                                                                            message:[NSString stringWithFormat:@"Не удалось опросить сервер:\n%@", error.localizedDescription]
                                                                     preferredStyle:UIAlertControllerStyleAlert];
                [al addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                [self presentViewController:al animated:YES completion:nil];
            }
        });
    }] resume];
}

#pragma mark - Table View DataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 5;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0: return @"СЕРВЕР ПРОКСИ";
        case 1: return @"ПРОВАЙДЕР И API КЛЮЧИ";
        case 2: return @"ЛИМИТЫ И КВОТЫ КЛЮЧЕЙ";
        case 3: return @"ВЕБ-ПОИСК (GROUNDING)";
        case 4: return @"АКТИВНАЯ МОДЕЛЬ НЕЙРОСЕТИ";
        default: return nil;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0: return 1;
        case 1: return 3;
        case 2: return 3;
        case 3: return 1;
        case 4: {
            NSString *prov = [SettingsManager shared].currentProvider;
            if ([prov isEqualToString:@"gemini"]) {
                return _geminiModels.count > 0 ? _geminiModels.count : 3;
            } else {
                return _openRouterModels.count > 0 ? MIN(_openRouterModels.count, 60) : 4;
            }
        }
        default: return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    SettingsManager *sm = [SettingsManager shared];
    
    if (indexPath.section == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.backgroundColor = GEM_SURFACE_CARD;
        cell.textLabel.text = @"URL Прокси";
        cell.textLabel.font = GeminiFont(16, YES);
        cell.textLabel.textColor = GEM_TEXT_PRIMARY;
        cell.detailTextLabel.text = sm.proxyUrl;
        cell.detailTextLabel.font = GeminiFont(15, NO);
        cell.detailTextLabel.textColor = GEM_TEXT_SECONDARY;
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }
    
    if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
            cell.backgroundColor = GEM_SURFACE_CARD;
            UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Google Gemini", @"OpenRouter"]];
            seg.selectedSegmentIndex = [sm.currentProvider isEqualToString:@"openrouter"] ? 1 : 0;
            seg.frame = CGRectMake(15, 8, tableView.bounds.size.width - 30, 36);
            seg.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            seg.tintColor = GEM_BLUE_ACCENT;
            [seg setTitleTextAttributes:@{NSFontAttributeName: GeminiFont(15, YES)} forState:UIControlStateNormal];
            [seg addTarget:self action:@selector(onProviderChanged:) forControlEvents:UIControlEventValueChanged];
            [cell.contentView addSubview:seg];
            return cell;
        } else if (indexPath.row == 1) {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
            cell.backgroundColor = GEM_SURFACE_CARD;
            cell.textLabel.text = @"Gemini API Key";
            cell.textLabel.font = GeminiFont(16, YES);
            cell.textLabel.textColor = GEM_TEXT_PRIMARY;
            cell.detailTextLabel.text = [sm.geminiKey substringToIndex:MIN(sm.geminiKey.length, 16)];
            cell.detailTextLabel.font = GeminiFont(14, NO);
            cell.detailTextLabel.textColor = GEM_TEXT_SECONDARY;
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return cell;
        } else {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
            cell.backgroundColor = GEM_SURFACE_CARD;
            cell.textLabel.text = @"OpenRouter API Key";
            cell.textLabel.font = GeminiFont(16, YES);
            cell.textLabel.textColor = GEM_TEXT_PRIMARY;
            cell.detailTextLabel.text = [sm.openRouterKey substringToIndex:MIN(sm.openRouterKey.length, 16)];
            cell.detailTextLabel.font = GeminiFont(14, NO);
            cell.detailTextLabel.textColor = GEM_TEXT_SECONDARY;
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return cell;
        }
    }
    
    if (indexPath.section == 2) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.backgroundColor = GEM_SURFACE_CARD;
        cell.textLabel.font = GeminiFont(15, NO);
        cell.textLabel.textColor = GEM_TEXT_PRIMARY;
        cell.textLabel.adjustsFontSizeToFitWidth = YES;
        cell.textLabel.minimumScaleFactor = 0.7;
        cell.detailTextLabel.font = GeminiFont(15, YES);
        cell.detailTextLabel.textColor = GEM_BLUE_ACCENT;
        cell.detailTextLabel.adjustsFontSizeToFitWidth = YES;
        cell.detailTextLabel.minimumScaleFactor = 0.7;
        
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Gemini Квота";
            cell.detailTextLabel.text = @"15 RPM / 1M TPM";
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"OpenRouter Лимит/день";
            id daily = _openRouterKeyLimits[@"free_model_daily_requests"][@"limit"];
            cell.detailTextLabel.text = daily ? [NSString stringWithFormat:@"%@ запр.", daily] : @"50 запр.";
        } else {
            cell.textLabel.text = @"OpenRouter Остаток";
            id rem = _openRouterKeyLimits[@"free_model_daily_requests"][@"remaining"];
            cell.detailTextLabel.text = rem ? [NSString stringWithFormat:@"%@ ост.", rem] : @"50 ост.";
        }
        return cell;
    }
    
    if (indexPath.section == 3) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        cell.backgroundColor = GEM_SURFACE_CARD;
        cell.textLabel.text = @"Поиск в интернете (Google Search Grounding)";
        cell.textLabel.font = GeminiFont(16, NO);
        cell.textLabel.textColor = GEM_TEXT_PRIMARY;
        UISwitch *sw = [[UISwitch alloc] init];
        sw.onTintColor = GEM_BLUE_ACCENT;
        sw.on = sm.webSearchEnabled;
        [sw addTarget:self action:@selector(onWebSearchToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
        return cell;
    }
    
    static NSString *mId = @"GeminiModelCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:mId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:mId];
        cell.backgroundColor = GEM_SURFACE_CARD;
        cell.textLabel.numberOfLines = 0;
        cell.detailTextLabel.numberOfLines = 0;
    }
    
    NSString *modelId = @"";
    NSString *modelName = @"";
    NSString *details = @"";
    
    if ([sm.currentProvider isEqualToString:@"gemini"]) {
        if (_geminiModels.count > indexPath.row) {
            NSDictionary *m = _geminiModels[indexPath.row];
            modelId = m[@"id"] ?: @"";
            modelName = m[@"name"] ?: modelId;
            details = [NSString stringWithFormat:@"Контекст: %@ токенов", m[@"context_length"] ?: @"1M"];
        } else {
            NSArray *defaults = @[@"gemini-3.5-flash-lite", @"gemini-3.8-flash", @"gemini-2.5-pro"];
            modelId = defaults[indexPath.row];
            modelName = modelId;
            details = @"Google AI Studio Model";
        }
    } else {
        if (_openRouterModels.count > indexPath.row) {
            NSDictionary *m = _openRouterModels[indexPath.row];
            modelId = m[@"id"] ?: @"";
            modelName = m[@"name"] ?: modelId;
            details = [NSString stringWithFormat:@"Контекст: %@ | %@", m[@"context_length"] ?: @"8k", m[@"id"]];
        } else {
            NSArray *defaults = @[@"nvidia/nemotron-3.5-lightning:free", @"liquid/lfm-2.5-2.6b:free", @"recursive/flint-v1.0:free", @"google/gemini-2.5-flash"];
            modelId = defaults[indexPath.row];
            modelName = modelId;
            details = @"OpenRouter Model";
        }
    }
    
    cell.textLabel.text = modelName;
    cell.textLabel.font = GeminiFont(16, YES);
    cell.textLabel.textColor = GEM_TEXT_PRIMARY;
    cell.detailTextLabel.text = details;
    cell.detailTextLabel.font = GeminiFont(14, NO);
    cell.detailTextLabel.textColor = GEM_TEXT_SECONDARY;
    
    if ([sm.currentModel isEqualToString:modelId]) {
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
        cell.tintColor = GEM_BLUE_ACCENT;
    } else {
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    SettingsManager *sm = [SettingsManager shared];
    
    if (indexPath.section == 0) {
        UIAlertController *al = [UIAlertController alertControllerWithTitle:@"URL Прокси"
                                                                    message:@"Адрес сервера-прокси:"
                                                             preferredStyle:UIAlertControllerStyleAlert];
        [al addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.text = sm.proxyUrl; tf.font = GeminiFont(15, NO); }];
        [al addAction:[UIAlertAction actionWithTitle:@"Сохранить" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            sm.proxyUrl = al.textFields.firstObject.text;
            [sm save];
            [self->_tableView reloadData];
            [self fetchModelsAndLimits];
        }]];
        [al addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:al animated:YES completion:nil];
        return;
    }
    
    if (indexPath.section == 1) {
        if (indexPath.row == 1) {
            UIAlertController *al = [UIAlertController alertControllerWithTitle:@"Gemini API Key"
                                                                        message:@"Ключ Google AI Studio:"
                                                                 preferredStyle:UIAlertControllerStyleAlert];
            [al addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.text = sm.geminiKey; tf.font = GeminiFont(14, NO); }];
            [al addAction:[UIAlertAction actionWithTitle:@"Сохранить" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
                sm.geminiKey = al.textFields.firstObject.text;
                [sm save];
                [self->_tableView reloadData];
                [self fetchModelsAndLimits];
            }]];
            [al addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
            [self presentViewController:al animated:YES completion:nil];
            return;
        } else if (indexPath.row == 2) {
            UIAlertController *al = [UIAlertController alertControllerWithTitle:@"OpenRouter API Key"
                                                                        message:@"Ключ OpenRouter:"
                                                                 preferredStyle:UIAlertControllerStyleAlert];
            [al addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.text = sm.openRouterKey; tf.font = GeminiFont(14, NO); }];
            [al addAction:[UIAlertAction actionWithTitle:@"Сохранить" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
                sm.openRouterKey = al.textFields.firstObject.text;
                [sm save];
                [self->_tableView reloadData];
                [self fetchModelsAndLimits];
            }]];
            [al addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
            [self presentViewController:al animated:YES completion:nil];
            return;
        }
    }
    
    if (indexPath.section == 4) {
        NSString *selId = @"";
        if ([sm.currentProvider isEqualToString:@"gemini"]) {
            if (_geminiModels.count > indexPath.row) {
                selId = _geminiModels[indexPath.row][@"id"];
            } else {
                NSArray *defaults = @[@"gemini-3.5-flash-lite", @"gemini-3.8-flash", @"gemini-2.5-pro"];
                selId = defaults[indexPath.row];
            }
        } else {
            if (_openRouterModels.count > indexPath.row) {
                selId = _openRouterModels[indexPath.row][@"id"];
            } else {
                NSArray *defaults = @[@"nvidia/nemotron-3.5-lightning:free", @"liquid/lfm-2.5-2.6b:free", @"recursive/flint-v1.0:free", @"google/gemini-2.5-flash"];
                selId = defaults[indexPath.row];
            }
        }
        sm.currentModel = selId;
        [sm save];
        [tableView reloadSections:[NSIndexSet indexSetWithIndex:4] withRowAnimation:UITableViewRowAnimationNone];
    }
}

- (void)onProviderChanged:(UISegmentedControl *)seg {
    SettingsManager *sm = [SettingsManager shared];
    if (seg.selectedSegmentIndex == 0) {
        sm.currentProvider = @"gemini";
        sm.currentModel = @"gemini-3.5-flash-lite";
    } else {
        sm.currentProvider = @"openrouter";
        sm.currentModel = @"nvidia/nemotron-3.5-lightning:free";
    }
    [sm save];
    [_tableView reloadData];
}

- (void)onWebSearchToggled:(UISwitch *)sw {
    [SettingsManager shared].webSearchEnabled = sw.on;
    [[SettingsManager shared] save];
}
@end

// --- Chat View Controller (Gemini Canvas & Elegant Bubbles) ---
@implementation ChatViewController {
    UITableView *_tableView;
    UIView *_inputPillContainer;
    UITextView *_textView;
    UIButton *_sendButton;
    UIButton *_attachButton;
    UIButton *_voiceButton;
    UIButton *_liveButton;
    UIImageView *_attachmentThumb;
    
    UIImage *_currentAttachedImage;
    AVAudioRecorder *_audioRecorder;
    AVAudioPlayer *_audioPlayer;
    NSURL *_audioFileURL;
    SFSpeechRecognizer *_speechRecognizer;
    BOOL _isRecording;
    BOOL _isLiveMode;
    UIActivityIndicatorView *_typingIndicator;
    UILabel *_modelHeaderBanner;
    
    NSMutableArray *_messages;
    NSDictionary *_chatData;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = GEM_BG_MAIN;
    
    self.navigationController.navigationBar.barTintColor = GEM_BG_MAIN;
    self.navigationController.navigationBar.tintColor = GEM_BLUE_ACCENT;
    self.navigationController.navigationBar.translucent = NO;
    self.navigationController.navigationBar.titleTextAttributes = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: GeminiFont(19, YES)
    };
    
    UIBarButtonItem *toggleBtn = self.splitViewController.displayModeButtonItem;
    if (toggleBtn) {
        toggleBtn.tintColor = GEM_BLUE_ACCENT;
        self.navigationItem.leftBarButtonItem = toggleBtn;
    }
    self.navigationItem.leftItemsSupplementBackButton = YES;
    
    _messages = [NSMutableArray array];
    
    [self setupHeaderBanner];
    [self setupTableView];
    [self setupInputBar];
    [self setupAudio];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillChange:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillChange:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];
    
    if (!self.currentChatId) {
        NSArray *all = [[ChatStore shared] allChats];
        if (all.count > 0) [self loadChatWithId:all.firstObject[@"id"]];
    }
}

- (void)setupHeaderBanner {
    _modelHeaderBanner = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 30)];
    _modelHeaderBanner.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _modelHeaderBanner.backgroundColor = GEM_SIDEBAR_BG;
    _modelHeaderBanner.textAlignment = NSTextAlignmentCenter;
    _modelHeaderBanner.textColor = GEM_TEXT_SECONDARY;
    _modelHeaderBanner.font = GeminiFont(13, YES);
    _modelHeaderBanner.adjustsFontSizeToFitWidth = YES;
    _modelHeaderBanner.minimumScaleFactor = 0.7;
    _modelHeaderBanner.lineBreakMode = NSLineBreakByTruncatingMiddle;
    [self.view addSubview:_modelHeaderBanner];
    [self updateBannerInfo];
}

- (void)updateBannerInfo {
    SettingsManager *sm = [SettingsManager shared];
    NSString *searchInfo = sm.webSearchEnabled ? @" • Search: On" : @"";
    NSString *shortModel = sm.currentModel;
    if ([shortModel containsString:@"/"]) {
        NSArray *parts = [shortModel componentsSeparatedByString:@"/"];
        shortModel = parts.lastObject;
    }
    _modelHeaderBanner.text = [NSString stringWithFormat:@"%@ • %@%@", sm.currentProvider.uppercaseString, shortModel, searchInfo];
}

- (void)setupAudio {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
    [session setActive:YES error:nil];
    
    NSString *tmp = NSTemporaryDirectory();
    NSString *soundPath = [tmp stringByAppendingPathComponent:@"voice_record.wav"];
    _audioFileURL = [NSURL fileURLWithPath:soundPath];
    
    NSLocale *locale = [NSLocale localeWithLocaleIdentifier:@"ru-RU"];
    _speechRecognizer = [[SFSpeechRecognizer alloc] initWithLocale:locale];
    if (!_speechRecognizer) {
        _speechRecognizer = [[SFSpeechRecognizer alloc] initWithLocale:[NSLocale currentLocale]];
    }
    
    [SFSpeechRecognizer requestAuthorization:^(SFSpeechRecognizerAuthorizationStatus status) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSLog(@"iOS Speech Recognition status: %ld", (long)status);
        });
    }];
}

- (void)loadChatWithId:(NSString *)chatId {
    self.currentChatId = chatId;
    _chatData = [[ChatStore shared] getChatById:chatId];
    if (_chatData) {
        self.title = _chatData[@"title"] ?: @"Диалог";
        _messages = [_chatData[@"messages"] mutableCopy] ?: [NSMutableArray array];
    } else {
        _messages = [NSMutableArray array];
    }
    [self updateBannerInfo];
    [_tableView reloadData];
    [self scrollToBottom:NO];
}

- (void)setupTableView {
    CGFloat topY = 30;
    CGFloat barH = 74;
    CGRect tblFrame = CGRectMake(0, topY, self.view.bounds.size.width, self.view.bounds.size.height - topY - barH);
    _tableView = [[UITableView alloc] initWithFrame:tblFrame style:UITableViewStylePlain];
    _tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.backgroundColor = GEM_BG_MAIN;
    _tableView.estimatedRowHeight = 90;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self.view addSubview:_tableView];
}

// Gemini Floating Rounded Input Pill
- (void)setupInputBar {
    CGFloat barH = 74;
    _inputPillContainer = [[UIView alloc] initWithFrame:CGRectMake(16, self.view.bounds.size.height - barH + 6, self.view.bounds.size.width - 32, 58)];
    _inputPillContainer.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    _inputPillContainer.backgroundColor = GEM_INPUT_BG;
    _inputPillContainer.layer.cornerRadius = 28;
    _inputPillContainer.layer.borderWidth = 1.0;
    _inputPillContainer.layer.borderColor = GEM_BORDER.CGColor;
    _inputPillContainer.clipsToBounds = YES;
    [self.view addSubview:_inputPillContainer];
    
    // Attach Button
    _attachButton = [UIButton buttonWithType:UIButtonTypeCustom];
    _attachButton.frame = CGRectMake(12, 11, 36, 36);
    [_attachButton setImage:[UIImage imageNamed:@"btn_attach.png"] forState:UIControlStateNormal];
    [_attachButton addTarget:self action:@selector(onAttachTapped) forControlEvents:UIControlEventTouchUpInside];
    [_inputPillContainer addSubview:_attachButton];
    
    // Voice Record Button (Tap or Hold)
    _voiceButton = [UIButton buttonWithType:UIButtonTypeCustom];
    _voiceButton.frame = CGRectMake(54, 11, 36, 36);
    [_voiceButton setImage:[UIImage imageNamed:@"btn_mic.png"] forState:UIControlStateNormal];
    [_voiceButton addTarget:self action:@selector(onVoiceTapped) forControlEvents:UIControlEventTouchUpInside];
    UILongPressGestureRecognizer *holdMic = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onVoiceHeld:)];
    holdMic.minimumPressDuration = 0.3;
    [_voiceButton addGestureRecognizer:holdMic];
    [_inputPillContainer addSubview:_voiceButton];
    
    // Live Voice Mode Button
    _liveButton = [UIButton buttonWithType:UIButtonTypeCustom];
    _liveButton.frame = CGRectMake(94, 11, 36, 36);
    [_liveButton setImage:[UIImage imageNamed:@"btn_live.png"] forState:UIControlStateNormal];
    [_liveButton addTarget:self action:@selector(onLiveTapped) forControlEvents:UIControlEventTouchUpInside];
    [_inputPillContainer addSubview:_liveButton];
    
    // Thumbnail preview
    _attachmentThumb = [[UIImageView alloc] initWithFrame:CGRectMake(136, 9, 40, 40)];
    _attachmentThumb.layer.cornerRadius = 8;
    _attachmentThumb.layer.borderColor = GEM_BLUE_ACCENT.CGColor;
    _attachmentThumb.layer.borderWidth = 1.5;
    _attachmentThumb.clipsToBounds = YES;
    _attachmentThumb.contentMode = UIViewContentModeScaleAspectFill;
    _attachmentThumb.hidden = YES;
    _attachmentThumb.userInteractionEnabled = YES;
    UITapGestureRecognizer *tapImg = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(removeAttachment)];
    [_attachmentThumb addGestureRecognizer:tapImg];
    [_inputPillContainer addSubview:_attachmentThumb];
    
    // Text View (Large 17pt font, spacious)
    CGFloat textX = 138;
    CGFloat sendW = 76;
    _textView = [[UITextView alloc] initWithFrame:CGRectMake(textX, 8, _inputPillContainer.bounds.size.width - textX - sendW - 8, 42)];
    _textView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _textView.font = GeminiFont(17, NO);
    _textView.textColor = GEM_TEXT_PRIMARY;
    _textView.backgroundColor = [UIColor clearColor];
    _textView.delegate = self;
    [_inputPillContainer addSubview:_textView];
    
    // Send Button (Gemini Blue Accent)
    _sendButton = [UIButton buttonWithType:UIButtonTypeCustom];
    _sendButton.frame = CGRectMake(_inputPillContainer.bounds.size.width - sendW - 8, 9, sendW, 40);
    _sendButton.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [_sendButton setTitle:@"Ввод" forState:UIControlStateNormal];
    _sendButton.titleLabel.font = GeminiFont(16, YES);
    _sendButton.backgroundColor = GEM_BLUE_ACCENT;
    [_sendButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _sendButton.layer.cornerRadius = 20;
    [_sendButton addTarget:self action:@selector(onSendTapped) forControlEvents:UIControlEventTouchUpInside];
    [_inputPillContainer addSubview:_sendButton];
    
    _typingIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhite];
    _typingIndicator.frame = _sendButton.frame;
    _typingIndicator.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    _typingIndicator.hidden = YES;
    [_inputPillContainer addSubview:_typingIndicator];
}

- (void)keyboardWillChange:(NSNotification *)note {
    NSDictionary *userInfo = note.userInfo;
    CGRect kEnd = [userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGRect kEndConverted = [self.view convertRect:kEnd fromView:nil];
    NSTimeInterval duration = [userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    UIViewAnimationCurve curve = [userInfo[UIKeyboardAnimationCurveUserInfoKey] integerValue];
    
    CGFloat bottomInset = self.view.bounds.size.height - kEndConverted.origin.y;
    if (bottomInset < 0) bottomInset = 0;
    
    [UIView animateWithDuration:duration delay:0 options:(curve << 16) animations:^{
        self->_inputPillContainer.frame = CGRectMake(16, self.view.bounds.size.height - bottomInset - 68, self.view.bounds.size.width - 32, 58);
        self->_tableView.frame = CGRectMake(0, 30, self.view.bounds.size.width, self.view.bounds.size.height - bottomInset - 74 - 30);
    } completion:^(BOOL finished) {
        [self scrollToBottom:NO];
    }];
}

- (void)scrollToBottom:(BOOL)animated {
    if (_messages.count > 0) {
        NSIndexPath *ip = [NSIndexPath indexPathForRow:_messages.count - 1 inSection:0];
        [_tableView scrollToRowAtIndexPath:ip atScrollPosition:UITableViewScrollPositionBottom animated:animated];
    }
}

#pragma mark - Voice Recording & Live Mode

- (void)onVoiceHeld:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [self startAudioCaptureWithStatus:@"Запись голоса... удерживайте для разговора"];
    } else if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        [self stopAudioCaptureAndSendForDictation];
    }
}

- (void)onVoiceTapped {
    if (!_isRecording) {
        [self startAudioCaptureWithStatus:@"Слушаю вас... нажмите повторно для отправки"];
    } else {
        [self stopAudioCaptureAndSendForDictation];
    }
}

- (void)onLiveTapped {
    if (!_isRecording) {
        _isLiveMode = YES;
        UIImage *recImg = [UIImage imageNamed:@"btn_mic_rec.png"];
        if (recImg) [_liveButton setImage:recImg forState:UIControlStateNormal];
        [self startAudioCaptureWithStatus:@"[LIVE]: Слушаю... скажите вопрос для голосового ответа"];
    } else {
        _isLiveMode = NO;
        UIImage *liveImg = [UIImage imageNamed:@"btn_live.png"];
        if (liveImg) [_liveButton setImage:liveImg forState:UIControlStateNormal];
        [self stopAudioCaptureAndProcessLive];
    }
}

- (void)startAudioCaptureWithStatus:(NSString *)statusText {
    NSDictionary *settings = @{
        AVFormatIDKey: @(kAudioFormatLinearPCM),
        AVSampleRateKey: @(16000.0),
        AVNumberOfChannelsKey: @(1),
        AVLinearPCMBitDepthKey: @(16),
        AVLinearPCMIsBigEndianKey: @(NO),
        AVLinearPCMIsFloatKey: @(NO)
    };
    NSError *err = nil;
    _audioRecorder = [[AVAudioRecorder alloc] initWithURL:_audioFileURL settings:settings error:&err];
    if (err) return;
    [_audioRecorder record];
    _isRecording = YES;
    
    UIImage *recImg = [UIImage imageNamed:@"btn_mic_rec.png"];
    if (recImg && !_isLiveMode) [_voiceButton setImage:recImg forState:UIControlStateNormal];
    [_textView setText:statusText];
}

- (void)stopAudioCaptureAndSendForDictation {
    if (!_isRecording) return;
    [_audioRecorder stop];
    _isRecording = NO;
    
    UIImage *micImg = [UIImage imageNamed:@"btn_mic.png"];
    if (micImg) [_voiceButton setImage:micImg forState:UIControlStateNormal];
    
    NSData *audioData = [NSData dataWithContentsOfURL:_audioFileURL];
    if (!audioData || audioData.length < 1000) {
        [_textView setText:@""];
        return;
    }
    
    [_textView setText:@"Распознавание речи..."];
    [self sendVoiceForTranscription:audioData];
}

- (void)stopAudioCaptureAndProcessLive {
    if (!_isRecording) return;
    [_audioRecorder stop];
    _isRecording = NO;
    
    NSData *audioData = [NSData dataWithContentsOfURL:_audioFileURL];
    if (!audioData || audioData.length < 1000) {
        [_textView setText:@""];
        return;
    }
    
    [_textView setText:@"[LIVE]: Обработка голосового запроса..."];
    [self sendVoiceForLiveInteraction:audioData];
}

- (void)sendVoiceForTranscription:(NSData *)audioData {
    if (_speechRecognizer && _speechRecognizer.isAvailable) {
        SFSpeechURLRecognitionRequest *req = [[SFSpeechURLRecognitionRequest alloc] initWithURL:_audioFileURL];
        req.shouldReportPartialResults = NO;
        
        [_speechRecognizer recognitionTaskWithRequest:req resultHandler:^(SFSpeechRecognitionResult *result, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (result && result.isFinal) {
                    NSString *txt = result.bestTranscription.formattedString;
                    if (txt && txt.length > 0) {
                        self->_textView.text = txt;
                        return;
                    }
                }
                if (error) {
                    [self fallbackServerTranscription:audioData];
                }
            });
        }];
    } else {
        [self fallbackServerTranscription:audioData];
    }
}

- (void)fallbackServerTranscription:(NSData *)audioData {
    NSString *b64 = [audioData base64EncodedStringWithOptions:0];
    SettingsManager *sm = [SettingsManager shared];
    NSString *urlStr = [NSString stringWithFormat:@"%@/transcribe", sm.proxyUrl];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlStr]];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 30;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    
    NSDictionary *body = @{
        @"audio_base64": b64,
        @"mime_type": @"audio/wav",
        @"gemini_api_key": sm.geminiKey
    };
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (data) {
                NSDictionary *res = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                NSString *transcript = res[@"transcript"];
                if (transcript && transcript.length > 0) {
                    self->_textView.text = transcript;
                } else {
                    self->_textView.text = @"";
                }
            } else {
                self->_textView.text = @"";
            }
        });
    }] resume];
}

- (void)sendVoiceForLiveInteraction:(NSData *)audioData {
    NSString *b64 = [audioData base64EncodedStringWithOptions:0];
    SettingsManager *sm = [SettingsManager shared];
    NSString *urlStr = [NSString stringWithFormat:@"%@/live_audio", sm.proxyUrl];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlStr]];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 45;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    
    NSDictionary *body = @{
        @"audio_base64": b64,
        @"mime_type": @"audio/wav",
        @"gemini_api_key": sm.geminiKey
    };
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    
    NSMutableDictionary *uMsg = [NSMutableDictionary dictionary];
    uMsg[@"role"] = @"user";
    uMsg[@"text"] = @"🎙 [Голосовой запрос LIVE]";
    uMsg[@"time"] = @([[NSDate date] timeIntervalSince1970]);
    [_messages addObject:uMsg];
    [_tableView reloadData];
    [self scrollToBottom:YES];
    
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_textView.text = @"";
            if (error) {
                [self addAssistantMessage:[NSString stringWithFormat:@"[LIVE Ошибка связи: %@]", error.localizedDescription]];
                return;
            }
            if (data) {
                NSDictionary *res = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                NSString *textReply = res[@"text_reply"] ?: @"(ответ)";
                [self addAssistantMessage:[NSString stringWithFormat:@"[LIVE] %@", textReply]];
                
                NSString *audioB64 = res[@"audio_reply_base64"];
                if (audioB64 && audioB64.length > 0) {
                    NSData *soundData = [[NSData alloc] initWithBase64EncodedString:audioB64 options:0];
                    if (soundData) {
                        NSError *pErr = nil;
                        self->_audioPlayer = [[AVAudioPlayer alloc] initWithData:soundData error:&pErr];
                        if (!pErr) {
                            [self->_audioPlayer prepareToPlay];
                            [self->_audioPlayer play];
                        }
                    }
                }
            }
        });
    }] resume];
}

#pragma mark - Photo Attachment

- (void)onAttachTapped {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Прикрепить изображение"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Сделать снимок (Камера)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            [self showPicker:UIImagePickerControllerSourceTypeCamera];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Выбрать из Фотогалереи" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [self showPicker:UIImagePickerControllerSourceTypePhotoLibrary];
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    sheet.popoverPresentationController.sourceView = _attachButton;
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)showPicker:(UIImagePickerControllerSourceType)source {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = source;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info {
    [picker dismissViewControllerAnimated:YES completion:nil];
    UIImage *img = info[UIImagePickerControllerOriginalImage];
    if (img) {
        _currentAttachedImage = img;
        _attachmentThumb.image = img;
        _attachmentThumb.hidden = NO;
        _textView.frame = CGRectMake(184, 8, _inputPillContainer.bounds.size.width - 184 - 84, 42);
    }
}

- (void)removeAttachment {
    _currentAttachedImage = nil;
    _attachmentThumb.image = nil;
    _attachmentThumb.hidden = YES;
    _textView.frame = CGRectMake(138, 8, _inputPillContainer.bounds.size.width - 138 - 84, 42);
}

#pragma mark - Send Message

- (void)onSendTapped {
    NSString *text = [_textView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (text.length == 0 && !_currentAttachedImage) return;
    
    NSMutableDictionary *userMsg = [NSMutableDictionary dictionary];
    userMsg[@"role"] = @"user";
    userMsg[@"text"] = text ?: @"";
    userMsg[@"time"] = @([[NSDate date] timeIntervalSince1970]);
    
    NSString *imageBase64 = nil;
    if (_currentAttachedImage) {
        userMsg[@"hasImage"] = @YES;
        CGSize maxSz = CGSizeMake(1200, 1200);
        UIImage *scaled = _currentAttachedImage;
        if (scaled.size.width > maxSz.width || scaled.size.height > maxSz.height) {
            CGFloat scale = MIN(maxSz.width / scaled.size.width, maxSz.height / scaled.size.height);
            CGSize newSz = CGSizeMake(scaled.size.width * scale, scaled.size.height * scale);
            UIGraphicsBeginImageContextWithOptions(newSz, NO, 1.0);
            [scaled drawInRect:CGRectMake(0, 0, newSz.width, newSz.height)];
            scaled = UIGraphicsGetImageFromCurrentImageContext();
            UIGraphicsEndImageContext();
        }
        NSData *imgData = UIImageJPEGRepresentation(scaled, 0.7);
        imageBase64 = [imgData base64EncodedStringWithOptions:0];
        userMsg[@"image_base64"] = imageBase64;
    }
    
    [_messages addObject:userMsg];
    [_tableView reloadData];
    [self scrollToBottom:YES];
    
    _textView.text = @"";
    [self removeAttachment];
    
    [self persistCurrentChat];
    [self sendChatRequestWithUserMessage:userMsg imageBase64:imageBase64];
}

- (void)persistCurrentChat {
    if (!self.currentChatId) return;
    NSMutableDictionary *chat = [[ChatStore shared] getChatById:self.currentChatId] ?
        [[[ChatStore shared] getChatById:self.currentChatId] mutableCopy] : [NSMutableDictionary dictionary];
    chat[@"id"] = self.currentChatId;
    chat[@"messages"] = _messages;
    [[ChatStore shared] saveChat:chat];
}

- (void)sendChatRequestWithUserMessage:(NSDictionary *)latestMsg imageBase64:(NSString *)imgB64 {
    SettingsManager *sm = [SettingsManager shared];
    
    _sendButton.hidden = YES;
    _typingIndicator.hidden = NO;
    [_typingIndicator startAnimating];
    
    NSMutableArray *apiMessages = [NSMutableArray array];
    for (NSDictionary *m in _messages) {
        NSString *role = m[@"role"];
        NSString *mText = m[@"text"] ?: @"";
        NSMutableArray *parts = [NSMutableArray array];
        if (mText.length > 0) [parts addObject:mText];
        
        if ([m[@"hasImage"] boolValue] && m[@"image_base64"]) {
            [parts addObject:@{
                @"image_base64": m[@"image_base64"],
                @"mime_type": @"image/jpeg"
            }];
        }
        [apiMessages addObject:@{@"role": role, @"parts": parts}];
    }
    
    NSDictionary *payload = @{
        @"provider": sm.currentProvider,
        @"model": sm.currentModel,
        @"gemini_api_key": sm.geminiKey,
        @"openrouter_api_key": sm.openRouterKey,
        @"web_search": @(sm.webSearchEnabled),
        @"messages": apiMessages
    };
    
    NSString *urlStr = [NSString stringWithFormat:@"%@/chat", sm.proxyUrl];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlStr]];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 60;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];
    
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_sendButton.hidden = NO;
            self->_typingIndicator.hidden = YES;
            [self->_typingIndicator stopAnimating];
            
            if (error) {
                [self addAssistantMessage:[NSString stringWithFormat:@"Ошибка связи: %@", error.localizedDescription]];
                return;
            }
            if (data) {
                NSDictionary *res = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                if (res[@"error"]) {
                    [self addAssistantMessage:[NSString stringWithFormat:@"Ошибка API (%@): %@", sm.currentProvider, res[@"error"]]];
                } else {
                    NSString *reply = res[@"reply"] ?: @"(пустой ответ)";
                    if (res[@"grounding"]) {
                        reply = [reply stringByAppendingString:@"\n\n🌐 [Результаты поиска Google включены]"];
                    }
                    NSArray *gallery = res[@"gallery"];
                    NSArray *diagrams = res[@"diagrams"];
                    NSArray *svgs = res[@"svgs"];
                    [self addAssistantMessage:reply gallery:gallery diagrams:diagrams svgs:svgs];
                }
            }
        });
    }] resume];
}

- (void)addAssistantMessage:(NSString *)reply {
    [self addAssistantMessage:reply gallery:nil diagrams:nil svgs:nil];
}

- (void)addAssistantMessage:(NSString *)reply gallery:(NSArray *)gallery diagrams:(NSArray *)diagrams svgs:(NSArray *)svgs {
    NSMutableDictionary *aMsg = [NSMutableDictionary dictionary];
    aMsg[@"role"] = @"assistant";
    aMsg[@"text"] = reply;
    aMsg[@"time"] = @([[NSDate date] timeIntervalSince1970]);
    if (gallery && gallery.count > 0) aMsg[@"gallery"] = gallery;
    if (diagrams && diagrams.count > 0) aMsg[@"diagrams"] = diagrams;
    if (svgs && svgs.count > 0) aMsg[@"svgs"] = svgs;
    [_messages addObject:aMsg];
    [_tableView reloadData];
    [self scrollToBottom:YES];
    [self persistCurrentChat];
}

#pragma mark - Table View Data Source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _messages.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cid = @"GeminiBubbleCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cid];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        
        UIView *bubble = [[UIView alloc] init];
        bubble.tag = 100;
        bubble.layer.cornerRadius = 16;
        [cell.contentView addSubview:bubble];
        
        UILabel *senderHeader = [[UILabel alloc] init];
        senderHeader.tag = 103;
        senderHeader.font = GeminiFont(13, YES);
        [bubble addSubview:senderHeader];
        
        // Single image (diagram, svg, or user attachment)
        UIImageView *imgView = [[UIImageView alloc] init];
        imgView.tag = 101;
        imgView.layer.cornerRadius = 10;
        imgView.clipsToBounds = YES;
        imgView.contentMode = UIViewContentModeScaleAspectFit;
        imgView.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.8];
        [bubble addSubview:imgView];
        
        // Gallery Horizontal Scroll View
        UIScrollView *galleryScroll = [[UIScrollView alloc] init];
        galleryScroll.tag = 104;
        galleryScroll.showsHorizontalScrollIndicator = NO;
        galleryScroll.clipsToBounds = YES;
        galleryScroll.layer.cornerRadius = 10;
        [bubble addSubview:galleryScroll];
        
        UILabel *lbl = [[UILabel alloc] init];
        lbl.tag = 102;
        lbl.numberOfLines = 0;
        [bubble addSubview:lbl];
    }
    
    NSDictionary *m = _messages[indexPath.row];
    BOOL isUser = [m[@"role"] isEqualToString:@"user"];
    NSString *text = m[@"text"] ?: @"";
    BOOL hasUserImg = [m[@"hasImage"] boolValue];
    NSArray *gallery = m[@"gallery"];
    NSArray *diagrams = m[@"diagrams"];
    NSArray *svgs = m[@"svgs"];
    
    BOOL hasDiagram = (diagrams && diagrams.count > 0);
    BOOL hasSvg = (svgs && svgs.count > 0);
    BOOL hasGallery = (gallery && gallery.count > 0);
    
    UIView *bubble = [cell.contentView viewWithTag:100];
    UILabel *senderHeader = (UILabel *)[bubble viewWithTag:103];
    UIImageView *imgView = (UIImageView *)[bubble viewWithTag:101];
    UIScrollView *galleryScroll = (UIScrollView *)[bubble viewWithTag:104];
    UILabel *lbl = (UILabel *)[bubble viewWithTag:102];
    
    NSAttributedString *attrText = FormatGeminiMarkdown(text, isUser);
    
    CGFloat maxW = tableView.bounds.size.width * 0.86;
    CGRect txtRect = [attrText boundingRectWithSize:CGSizeMake(maxW - 32, CGFLOAT_MAX)
                                            options:(NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading)
                                            context:nil];
    CGSize txtSize = CGSizeMake(ceil(txtRect.size.width), ceil(txtRect.size.height));
    
    CGFloat headerH = 22;
    CGFloat galleryH = hasGallery ? 170 : 0;
    CGFloat diagramH = (hasDiagram || hasSvg) ? 260 : (hasUserImg ? 220 : 0);
    
    CGFloat minBubbleW = (hasGallery || hasDiagram || hasSvg) ? (tableView.bounds.size.width * 0.84) : (hasUserImg ? 280 : 140);
    CGFloat bubbleW = MAX(txtSize.width + 36, minBubbleW);
    bubbleW = MIN(bubbleW, maxW);
    
    CGFloat bubbleH = txtSize.height + headerH + 28;
    if (hasGallery) bubbleH += galleryH + 12;
    if (hasDiagram || hasSvg || hasUserImg) bubbleH += diagramH + 12;
    
    CGFloat bubbleX = isUser ? (tableView.bounds.size.width - bubbleW - 16) : 16;
    bubble.frame = CGRectMake(bubbleX, 8, bubbleW, bubbleH);
    
    if (isUser) {
        bubble.backgroundColor = GEM_SURFACE_CARD;
        bubble.layer.borderColor = GEM_BORDER.CGColor;
        bubble.layer.borderWidth = 1.0;
        senderHeader.text = @"ВЫ";
        senderHeader.textColor = GEM_TEXT_SECONDARY;
    } else {
        bubble.backgroundColor = GEM_INPUT_BG;
        bubble.layer.borderColor = GEM_BORDER.CGColor;
        bubble.layer.borderWidth = 1.0;
        senderHeader.text = @"GEMINI";
        senderHeader.textColor = GEM_BLUE_ACCENT;
    }
    
    senderHeader.frame = CGRectMake(16, 10, bubbleW - 32, 18);
    CGFloat currentY = headerH + 10;
    
    // 1. Render Gallery Carousel
    if (hasGallery) {
        galleryScroll.hidden = NO;
        galleryScroll.frame = CGRectMake(14, currentY, bubbleW - 28, galleryH);
        for (UIView *v in galleryScroll.subviews) [v removeFromSuperview];
        
        CGFloat cardW = 160;
        CGFloat cardH = galleryH;
        CGFloat pad = 10;
        CGFloat curX = 0;
        
        for (NSInteger i = 0; i < gallery.count; i++) {
            NSString *urlStr = gallery[i];
            UIImageView *cardImg = [[UIImageView alloc] initWithFrame:CGRectMake(curX, 0, cardW, cardH)];
            cardImg.layer.cornerRadius = 10;
            cardImg.clipsToBounds = YES;
            cardImg.contentMode = UIViewContentModeScaleAspectFill;
            cardImg.backgroundColor = GEM_SURFACE_CARD;
            cardImg.layer.borderColor = GEM_BORDER.CGColor;
            cardImg.layer.borderWidth = 1.0;
            
            UIActivityIndicatorView *spin = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhite];
            spin.center = CGPointMake(cardW / 2.0, cardH / 2.0);
            [spin startAnimating];
            [cardImg addSubview:spin];
            
            [[AppImageCache shared] loadImageURL:urlStr completion:^(UIImage *img) {
                [spin stopAnimating];
                [spin removeFromSuperview];
                if (img) cardImg.image = img;
            }];
            
            [galleryScroll addSubview:cardImg];
            curX += cardW + pad;
        }
        galleryScroll.contentSize = CGSizeMake(curX, galleryH);
        currentY += galleryH + 12;
    } else {
        galleryScroll.hidden = YES;
    }
    
    // 2. Render Single Diagram / SVG / User Upload
    if (hasDiagram || hasSvg || hasUserImg) {
        imgView.hidden = NO;
        imgView.frame = CGRectMake(14, currentY, bubbleW - 28, diagramH);
        
        if (hasDiagram) {
            NSData *d = [[NSData alloc] initWithBase64EncodedString:diagrams[0] options:0];
            imgView.image = [UIImage imageWithData:d];
        } else if (hasSvg) {
            NSData *d = [[NSData alloc] initWithBase64EncodedString:svgs[0] options:0];
            imgView.image = [UIImage imageWithData:d];
        } else if (hasUserImg && m[@"image_base64"]) {
            NSData *d = [[NSData alloc] initWithBase64EncodedString:m[@"image_base64"] options:0];
            imgView.image = [UIImage imageWithData:d];
        }
        currentY += diagramH + 12;
    } else {
        imgView.hidden = YES;
    }
    
    lbl.frame = CGRectMake(16, currentY, bubbleW - 32, txtSize.height);
    lbl.attributedText = attrText;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *m = _messages[indexPath.row];
    NSString *text = m[@"text"] ?: @"";
    BOOL isUser = [m[@"role"] isEqualToString:@"user"];
    BOOL hasUserImg = [m[@"hasImage"] boolValue];
    NSArray *gallery = m[@"gallery"];
    NSArray *diagrams = m[@"diagrams"];
    NSArray *svgs = m[@"svgs"];
    
    BOOL hasDiagram = (diagrams && diagrams.count > 0);
    BOOL hasSvg = (svgs && svgs.count > 0);
    BOOL hasGallery = (gallery && gallery.count > 0);
    
    NSAttributedString *attrText = FormatGeminiMarkdown(text, isUser);
    
    CGFloat maxW = tableView.bounds.size.width * 0.86;
    CGRect txtRect = [attrText boundingRectWithSize:CGSizeMake(maxW - 32, CGFLOAT_MAX)
                                            options:(NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading)
                                            context:nil];
    CGFloat txtH = ceil(txtRect.size.height);
    CGFloat galleryH = hasGallery ? 170 : 0;
    CGFloat diagramH = (hasDiagram || hasSvg) ? 260 : (hasUserImg ? 220 : 0);
    
    CGFloat totalH = txtH + 24 + 22 + 16;
    if (hasGallery) totalH += galleryH + 12;
    if (hasDiagram || hasSvg || hasUserImg) totalH += diagramH + 12;
    return totalH;
}
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    
    ChatsListViewController *chatsVC = [[ChatsListViewController alloc] init];
    UINavigationController *masterNav = [[UINavigationController alloc] initWithRootViewController:chatsVC];
    
    ChatViewController *detailVC = [[ChatViewController alloc] init];
    UINavigationController *detailNav = [[UINavigationController alloc] initWithRootViewController:detailVC];
    
    MainSplitViewController *splitVC = [[MainSplitViewController alloc] init];
    splitVC.viewControllers = @[masterNav, detailNav];
    
    chatsVC.onChatSelected = ^(NSString *chatId) {
        [detailVC loadChatWithId:chatId];
    };
    
    chatsVC.onOpenSettings = ^{
        SettingsViewController *setVC = [[SettingsViewController alloc] init];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:setVC];
        nav.modalPresentationStyle = UIModalPresentationFormSheet;
        [splitVC presentViewController:nav animated:YES completion:nil];
    };
    
    self.window.rootViewController = splitVC;
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char * argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
