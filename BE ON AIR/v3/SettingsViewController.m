//
//  SettingsViewController.m
//  BE ON AIR
//
//  Created by Alexander Troitsky on 14.08.17.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "SettingsViewController.h"
#import "AdvancedSettingsViewController.h"
#import "LocalizationSystem.h"
#import "LanguagesViewController.h"

@interface SettingsViewController ()
@property (nonatomic, strong) NSString *currentLanguage;
@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.98 alpha:1.0];
    self.tableView.tintColor = [UIColor colorWithHue:.6 saturation:.9 brightness:.7 alpha:1.0];
    self.tableView.rowHeight = 60;
    
    UIBarButtonItem *closeButton = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"bar-button-close"] style:UIBarButtonItemStylePlain target:self action:@selector(closeAction)];
    self.navigationItem.rightBarButtonItem = closeButton;
    
    [self setupFooter];
}

- (void) viewWillAppear:(BOOL)animated {
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:LocalizationGetLanguage];
    NSString *lang = [currentLocale displayNameForKey:NSLocaleLanguageCode value:LocalizationGetLanguage];
    self.currentLanguage = lang;
    
    self.title = SMLocalizedString(@"Settings", nil);
    [self.tableView reloadData];
    
}

- (void) closeAction {
    [self.delegate settingsViewController:self didSettings:YES];
}

- (void) setupFooter {
    UIView *footerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.tableView.frame.size.width, 40)];
    footerView.backgroundColor = [UIColor clearColor];
    
    UILabel *infoLabel = [[UILabel alloc] initWithFrame:CGRectMake(15, 0, self.tableView.frame.size.width-30, 40)];
    infoLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:13];
    infoLabel.textColor = [UIColor lightGrayColor];
    infoLabel.numberOfLines = 2;
    infoLabel.textAlignment = NSTextAlignmentLeft;
    NSString * appname = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleDisplayName"];
    NSString * version = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleShortVersionString"];
    NSString * build = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleVersion"];
    NSString * copyright = [NSString stringWithFormat:@"2017 \u00A9 Speakermate"];
    
    infoLabel.text = [NSString stringWithFormat:@"%@ %@.%@\n%@", appname,version,build,copyright];
    
    
    
    [footerView addSubview:infoLabel];
    
    self.tableView.tableFooterView =footerView;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"Cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellIdentifier];
    
    cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:17];
    cell.detailTextLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:14];
    
    cell.textLabel.textColor = [UIColor darkTextColor];
    cell.detailTextLabel.textColor = [UIColor grayColor];
    
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.accessoryType = UITableViewCellAccessoryNone;
    if (indexPath.section == 0) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    
    NSString *title = @"";
    NSString *subTitle = @"";
    
    if (indexPath.section == 0) {
        switch (indexPath.row) {
            case 0:
                title = SMLocalizedString(@"Subscription", nil);
                subTitle = SMLocalizedString(@"No active subscription", nil);
                break;
            case 1:
                title = SMLocalizedString(@"Language", nil);
                subTitle = self.currentLanguage;
                break;
            case 2:
                title = SMLocalizedString(@"Advanced settings", nil);
                subTitle = nil;
                break;
                
            default:
                break;
        }
    }

    
    else if (indexPath.section == 1) {
        switch (indexPath.row) {
            case 0:
                title = SMLocalizedString(@"Do you like the app?", nil);
                subTitle = SMLocalizedString(@"Share with friends", nil);
                break;
            case 1:
                title = SMLocalizedString(@"Need more info?", nil);
                subTitle = @"www.facebook.com/Speakermate";
                break;
            case 2:
                title = SMLocalizedString(@"Have any questions?", nil);
                subTitle = @"support@speakermate.com";
                break;
                
            default:
                break;
        }
    }
    
    
    
    cell.textLabel.text = title;
    cell.detailTextLabel.text = subTitle;
    
    return cell;
}


#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self.tableView deselectRowAtIndexPath:[self.tableView indexPathForSelectedRow] animated:YES];
    if (indexPath.section == 0 ) {
        if (indexPath.row == 0) {
            NSLog(@"Subscriptions");
        }
        else if (indexPath.row == 1) {
            LanguagesViewController *languageView_iPhone = [[LanguagesViewController alloc] initWithStyle:UITableViewStylePlain];
            [self.navigationController pushViewController:languageView_iPhone animated:YES];
        }
        else if (indexPath.row == 2) {
            AdvancedSettingsViewController *v = [[AdvancedSettingsViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:v animated:YES];
        }
    }
}



@end
