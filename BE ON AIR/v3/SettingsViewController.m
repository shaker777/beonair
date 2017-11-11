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
#import "Sharing.h"
#import "BeONAIR-Swift.h"
#import "SubscriptionsViewController.h"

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
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_SubscriptionStatusUpdated object:nil];
    
    //NSLog(@"SUBSCRIPTIONS: %@", AppStoreManager.sharedInstance.products);
}

- (void) viewWillAppear:(BOOL)animated {
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:LocalizationGetLanguage];
    NSString *lang = [currentLocale displayNameForKey:NSLocaleLanguageCode value:LocalizationGetLanguage];
    self.currentLanguage = lang;
    
    self.title = SMLocalizedString(@"Settings", nil);
    [self.tableView reloadData];
    
}

- (void) refresh {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        [self.tableView reloadData];
    });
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

- (CGFloat) tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        return 44;
    }
    return 60;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"Cell";
    
    NSInteger style = UITableViewCellStyleSubtitle;
    if (indexPath.section == 0) {
        style = UITableViewCellStyleValue1;
    }
    
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
        cell = [[UITableViewCell alloc] initWithStyle:style reuseIdentifier:cellIdentifier];
    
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
                title = SMLocalizedString(@"Store", nil);
                /*
                subTitle = SMLocalizedString(@"No active subscription", nil);
                if ([AppStoreManager.sharedInstance stateFromKeychain]) {
                    subTitle = SMLocalizedString(@"Subscription is active", nil);
                }
                 */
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
            SubscriptionsViewController *vc = [[SubscriptionsViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:vc animated:YES];
        }
        else if (indexPath.row == 1) {
            LanguagesViewController *vc = [[LanguagesViewController alloc] initWithStyle:UITableViewStylePlain];
            [self.navigationController pushViewController:vc animated:YES];
        }
        else if (indexPath.row == 2) {
            AdvancedSettingsViewController *vc = [[AdvancedSettingsViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
    
    else if (indexPath.section == 1) {
        if (indexPath.row ==0) {
            NSString *headerForActionView = SMLocalizedString(@"Share with friends", nil);
            UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:headerForActionView
                                                                     delegate:self
                                                            cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                                       destructiveButtonTitle:nil
                                                            otherButtonTitles:SMLocalizedString(@"Mail", nil),
                                          @"Facebook", nil];
            actionSheet.tag = 3;
            [actionSheet showInView:self.view];
        }
        else if (indexPath.row ==1) {
            NSURL *facebookURL = [NSURL URLWithString:@"fb://profile/608144582553138"];
            if ([[UIApplication sharedApplication] canOpenURL:facebookURL]) {
                [[UIApplication sharedApplication] openURL:facebookURL];
            } else {
                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://www.facebook.com/608144582553138"]];
            }
        }
        else if (indexPath.row ==2) {
            mailToSupport = YES;
            [self checkMailClient];
        }
    }
}

#pragma mark MAIL methods
-(void) checkMailClient
{
    sharing = [[Sharing alloc]  init];
    Class mailClass = (NSClassFromString(@"MFMailComposeViewController"));
    if (mailClass != nil){
        if ([mailClass canSendMail])
        {
            [self displayComposerSheet];
        }
        else
        {
            [self launchMailAppOnDevice];
        }
    }
}

-(void)displayComposerSheet
{
    MFMailComposeViewController *picker = [[MFMailComposeViewController alloc] init];
    picker.mailComposeDelegate = self;
    
    //picker.navigationBar.tintColor = BLUE_COLOR;
    //picker.navigationBar.barStyle = UIStatusBarStyleDefault;
    
    // Set up recipients
    [picker setToRecipients:nil];
    [picker setCcRecipients:nil];
    [picker setBccRecipients:nil];
    
    if (mailToSupport == YES) {
        NSArray *recipientsArray = [NSArray arrayWithObject:@"support@speakermate.com"];
        [picker setToRecipients:recipientsArray];
    }
    
    // Set subject
    if (mailToSupport == YES) {
        [picker setSubject:[sharing setMailSubject:SHARE_DATA_SUPPORT]];
    }
    else {
        [picker setSubject:[sharing setMailSubject:SHARE_DATA_FRIEND]];
    }
    
    
    // Set body text
    if (mailToSupport == YES) {
        [picker setMessageBody:[sharing setMailBody:SHARE_DATA_SUPPORT withAttachmentFileSize:0] isHTML:YES];
    }
    else {
        [picker setMessageBody:[sharing setMailBody:SHARE_DATA_FRIEND withAttachmentFileSize:0] isHTML:YES];
        // Attach an image to the email
        NSString *path = [[NSBundle mainBundle] pathForResource:@"speakermate_128" ofType:@"png"];
        NSData *myData = [NSData dataWithContentsOfFile:path];
        [picker addAttachmentData:myData mimeType:@"image/png" fileName:@"speakermate_128"];
        
    }
    
    [self presentViewController:picker animated:YES completion:nil];
}



- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(void)launchMailAppOnDevice
{
    NSString *recipients = @"mailto:support@speakermate.com&subject=";
    NSString *bodytext = [sharing setMailSubject:SHARE_DATA_SUPPORT];
    NSString *body = [NSString stringWithFormat:@"&body=%@",bodytext];
    NSString *email = [NSString stringWithFormat:@"%@%@%@", recipients,bodytext, body];
    email = [email stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:email]];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{

    // Share with friends
    if (actionSheet.tag == 3) {
        // mail
        if (buttonIndex == 0) {
            mailToSupport = NO;
            [self checkMailClient];
        }
        else if (buttonIndex == 1) {
            // launch itunes to get the Facebook application installed/upgraded
            [[UIApplication sharedApplication]
             openURL:[NSURL URLWithString:@"https://www.facebook.com"]];
            
        }
    }
}



@end
