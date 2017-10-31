//
//  SettingsView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 22.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "SettingsView_iPad.h"
#import "AdvancedSettingsViewController.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation SettingsView_iPad
@synthesize delegate;


#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    if (IS_NOT_IOS7) {
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
        self.navigationItem.backBarButtonItem = backButtonItem;
    }
    self.navigationItem.title = SMLocalizedString(@"Settings", nil);
    

    removeStore = NO;
    
#ifdef TESTER
    removeStore = YES;
#endif
    
#ifdef PRO
    removeStore = YES;
#endif

#ifdef CORPORATE
    removeStore = YES;
#endif
    
#ifdef LISTENER
    removeStore = YES;
#endif
    
#ifdef BeONAIR
    removeStore = YES;
#endif
    
   
}

-(void) viewWillAppear:(BOOL)animated
{
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    self.preferredContentSize = CGSizeMake(320, 570);
    [self setupView];
    [super viewWillAppear: animated];
}

#pragma mark -
#pragma mark METHODS

-(void) setupView
{
    self.navigationItem.title = SMLocalizedString(@"Settings", nil);
    
    
    // Language
    
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:LocalizationGetLanguage];
    NSString *lang = [currentLocale displayNameForKey:NSLocaleLanguageCode value:LocalizationGetLanguage];
    currentLanguage = lang;
    
    settingsArray = [NSArray arrayWithObjects:  SMLocalizedString(@"Language", nil),
                     SMLocalizedString(@"Store", nil),
                     SMLocalizedString(@"Do you like the app?", nil),
                     SMLocalizedString(@"Need more info?", nil),
                     SMLocalizedString(@"Have any questions?", nil),
                     nil];
    
    settingsAccountsArray = [NSMutableArray arrayWithObjects:
                             currentLanguage,
                             @"",
                             SMLocalizedString(@"Share with friends", nil),
                             @"www.facebook.com/Speakermate",
                             @"support@speakermate.com",
                             nil];
    
    settingsIconsArray = [NSArray arrayWithObjects:
                          @"icon_language.png",
                          @"icon_store.png",
                          @"",
                          @"",
                          @"",
                          nil];
    
    
    if (removeStore) {
        settingsArray = [NSArray arrayWithObjects:  SMLocalizedString(@"Language", nil),
                         SMLocalizedString(@"Do you like the app?", nil),
                         SMLocalizedString(@"Need more info?", nil),
                         SMLocalizedString(@"Have any questions?", nil),
                         nil];
        settingsAccountsArray = [NSMutableArray arrayWithObjects:
                                 currentLanguage,
                                 SMLocalizedString(@"Share with friends", nil),
                                 @"www.facebook.com/Speakermate",
                                 @"support@speakermate.com",
                                 nil];
        
        settingsIconsArray = [NSArray arrayWithObjects:
                              @"icon_language.png",
                              @"",
                              @"",
                              @"",
                              nil];
    }
    
    NSString * appname = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleDisplayName"];
    NSString * version = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleVersion"];
    NSString *shortVersionString = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleShortVersionString"];
    appVersionLabel.text = [NSString stringWithFormat:@"%@ %@.%@",appname,shortVersionString,version ];
    copyrightLabel.text = [NSString stringWithFormat:@"2017 \u00A9 Speakermate"];
    
    [settingsTable reloadData];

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
        
    }
}

- (void)alertView:(CustomAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    if (buttonIndex == 1) {
        // launch itunes to get the Facebook application installed/upgraded
        [[UIApplication sharedApplication]
         openURL:[NSURL URLWithString:@"itms-apps://itunes.com/apps/Facebook"]];
    }
    [self.view setNeedsDisplay];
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
    picker.modalPresentationStyle = UIModalPresentationFormSheet;
    //picker.navigationBar.barStyle = UIBarStyleBlack;
    

    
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
        // Attach an image to the email
        NSString *path = [[NSBundle mainBundle] pathForResource:@"speakermate_128" ofType:@"png"];
        NSData *myData = [NSData dataWithContentsOfFile:path];
        [picker addAttachmentData:myData mimeType:@"image/png" fileName:@"speakermate_128"];
    }
    
    
    // Set body text
    if (mailToSupport == YES) {
        [picker setMessageBody:[sharing setMailBody:SHARE_DATA_SUPPORT withAttachmentFileSize:0] isHTML:YES];
	}
    else {
        [picker setMessageBody:[sharing setMailBody:SHARE_DATA_FRIEND withAttachmentFileSize:0] isHTML:YES];
    }
    
    if (IS_IOS7_AND_UP) {
        picker.navigationBar.tintColor = BLUE_COLOR;
        picker.navigationBar.barStyle = UIStatusBarStyleDefault;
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





#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (removeStore) {
        return 3;
    }
    return 4;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
#ifdef LISTENER
        return 1;
#endif
        return 2;
    }
    else if (section == 1) {
        return 2;
    }
    else if (section == 2) {
        //return 1;
        if (!removeStore) {
            return 1;
        }
    }
    
    
    return 3;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    return 14;
}

-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    
    return nil;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return nil;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int rowHeight =50.0f;
    
    return rowHeight;
}

// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellSettings *cell = (CellSettings *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellSettings" owner:self options:nil];
        cell = cellSettings;
    }

    
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.backgroundColor = [UIColor whiteColor];
    
    if (removeStore) {
        
        if (indexPath.section == 1) {
            [cell hideInfoLabels:YES];
            [cell setTitle:[settingsArray objectAtIndex:indexPath.row+1]];
            [cell setIcon:[settingsIconsArray objectAtIndex:indexPath.row+1]];
            [cell setAccount:[settingsAccountsArray objectAtIndex:indexPath.row+1]];
            [cell hideButton:NO];
            [cell setupButton:(int)(indexPath.row+1)];
            [cell positionTitleLabel:NO];
            [cell hideAccountLabel:NO];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            
        }
        if (indexPath.section == 0) {
            // Languages
            if (indexPath.row == 0) {
                cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                [cell hideInfoLabels:YES];
                [cell setTitle:[settingsArray objectAtIndex:indexPath.row]];
                [cell setIcon:[settingsIconsArray objectAtIndex:indexPath.row]];
                [cell setAccount:[settingsAccountsArray objectAtIndex:indexPath.row]];
                [cell hideButton:YES];
                //[cell setupButton:(indexPath.row+1)];
                [cell positionTitleLabel:NO];
                [cell hideAccountLabel:NO];
            }
            // Advanced settings
            if (indexPath.row == 1) {
                cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                [cell setTitle:SMLocalizedString(@"Advanced settings", nil)];
                [cell setIcon:@"advanced.png"];
                [cell hideInfoLabels:YES];
                [cell hideButton:YES];
                [cell positionTitleLabel:YES];
                [cell hideAccountLabel:YES];
            }
        }
        
        if (indexPath.section == 2 ) {
            [cell hideInfoLabels:NO];
            [cell hideButton:YES];
            [cell positionTitleLabel:YES];
            [cell setInfo:[settingsArray objectAtIndex:indexPath.row+3]];
            [cell setLink:[settingsAccountsArray objectAtIndex:indexPath.row+3]];
        }
        
    }
    else {
        
        if (indexPath.section == 2) {
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            [cell hideInfoLabels:YES];
            [cell hideButton:YES];
            [cell setTitle:[settingsArray objectAtIndex:indexPath.row+3]];
            [cell setIcon:[settingsIconsArray objectAtIndex:indexPath.row+3]];
            [cell setAccount:[settingsAccountsArray objectAtIndex:indexPath.row+3]];
            [cell positionTitleLabel:YES];
            [cell hideAccountLabel:YES];
            
        }
        if (indexPath.section == 1) {
            [cell hideInfoLabels:YES];
            [cell setTitle:[settingsArray objectAtIndex:indexPath.row+1]];
            [cell setIcon:[settingsIconsArray objectAtIndex:indexPath.row+1]];
            [cell setAccount:[settingsAccountsArray objectAtIndex:indexPath.row+1]];
            [cell hideButton:NO];
            [cell setupButton:((int)indexPath.row+1)];
            [cell positionTitleLabel:NO];
            [cell hideAccountLabel:NO];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            
            
        }
        if (indexPath.section == 0) {
            // Languages
            if (indexPath.row == 0) {
                cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                [cell hideInfoLabels:YES];
                [cell setTitle:[settingsArray objectAtIndex:indexPath.row]];
                [cell setIcon:[settingsIconsArray objectAtIndex:indexPath.row]];
                [cell setAccount:[settingsAccountsArray objectAtIndex:indexPath.row]];
                [cell hideButton:YES];
                [cell positionTitleLabel:NO];
                [cell hideAccountLabel:NO];
            }
            // Advanced settings
            if (indexPath.row == 1) {
                cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                [cell setTitle:SMLocalizedString(@"Advanced settings", nil)];
                [cell setIcon:@"advanced.png"];
                [cell hideInfoLabels:YES];
                [cell hideButton:YES];
                [cell positionTitleLabel:YES];
                [cell hideAccountLabel:YES];
            }
        }
        
        if (indexPath.section == 3 ) {
            [cell hideInfoLabels:NO];
            [cell hideButton:YES];
            [cell positionTitleLabel:YES];
            [cell setInfo:[settingsArray objectAtIndex:indexPath.row+4]];
            [cell setLink:[settingsAccountsArray objectAtIndex:indexPath.row+4]];
        }
    }
    return cell;
}



#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (!removeStore) {
    
    if (indexPath.section == 2 && indexPath.row == 0) {
        [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
        
        /*
        storeViewController = [[StoreView_iPad alloc] initWithNibName:@"StoreView_iPad" bundle:[NSBundle mainBundle]];
        storeViewController.header = SMLocalizedString(@"Store", nil);
        
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:storeViewController];
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
                navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        
        [self presentViewController:navigationController animated:YES completion:nil];
        */
    }
    }
    
    // Language
    if (indexPath.section == 0 ) {
        if (indexPath.row == 0) {
        [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
        LanguageView_iPad *languageView_iPad = [[LanguageView_iPad alloc] initWithNibName:@"LanguageView_iPad" bundle:[NSBundle mainBundle]];
        
        [self.navigationController pushViewController:languageView_iPad animated:YES];
    }
        if (indexPath.row == 1) {
            [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
            AdvancedSettingsViewController *v = [[AdvancedSettingsViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:v animated:YES];
        }
    }
    
    // Info block
    
    if (removeStore) {
        
        if (indexPath.section == 2 ) {
            [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
            // Share with Friends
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
            // Open facebook page
            else if (indexPath.row ==1) {
                
                NSURL *facebookURL = [NSURL URLWithString:@"fb://profile/608144582553138"];
                if ([[UIApplication sharedApplication] canOpenURL:facebookURL]) {
                    [[UIApplication sharedApplication] openURL:facebookURL];
                } else {
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://www.facebook.com/608144582553138"]];
                }
            }
            // Write email to support
            else if (indexPath.row ==2) {
                mailToSupport = YES;
                [self checkMailClient];
            }
        }

        
    }
    
    else {
    
    
    if (indexPath.section == 3 ) {
        [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
        // Share with Friends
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
        // Open facebook page
        else if (indexPath.row ==1) {
            
            NSURL *facebookURL = [NSURL URLWithString:@"fb://profile/608144582553138"];
            if ([[UIApplication sharedApplication] canOpenURL:facebookURL]) {
                [[UIApplication sharedApplication] openURL:facebookURL];
            } else {
                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://www.facebook.com/608144582553138"]];
            }
        }
        // Write email to support
        else if (indexPath.row ==2) {
            mailToSupport = YES;
            [self checkMailClient];
        }
    }
    }

}



#pragma mark -
#pragma mark OTHER

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
	return YES;
}




@end
