//
//  SettingsView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "SettingsView_iPhone.h"
#import "SpeakermateAppDelegate_iPhone.h"

#import "AdvancedSettingsViewController.h"


#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation SettingsView_iPhone
@synthesize delegate, header;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    
    if (IS_NOT_IOS7)
    {
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
        self.navigationItem.backBarButtonItem = backButtonItem;
    }
    UIBarButtonItem *doneButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = doneButtonItem;

    [self registerForNotifications];
    
    settingsTable.tableFooterView = footerView;
    
    removeStore = NO;
    
#ifdef CN
    removeStore = YES;
#endif
    
#ifdef PRO
    removeStore = YES;
#endif
    
#ifdef CORPORATE
    removeStore = YES;
#endif
    
#ifdef CLIENT
    removeStore = YES;
#endif
    
    [self setupView];
}

-(void) viewWillAppear:(BOOL)animated
{
    [self setupView];
    [super viewWillAppear: animated];
    
}

-(void) setupView
{
    self.navigationItem.title = SMLocalizedString(@"Settings", nil);
    
    // ===============================================================================================
    
    // Setup for dropbox
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"dropboxConnected"] == nil) {
        dropboxConnected = NO;
    }
    else {
        dropboxConnected = [[NSUserDefaults standardUserDefaults] boolForKey:@"dropboxConnected"];
    }
    
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"dropboxUser"]== nil) {
        dropboxUserName = SMLocalizedString(@"Unlinked", nil);
    }
    else {
        dropboxUserName = [[NSUserDefaults standardUserDefaults] objectForKey:@"dropboxUser"];
    }
    
    // ===============================================================================================
    
    // Setup for facebook
    
    [[NSNotificationCenter defaultCenter]
     addObserver:self
     selector:@selector(sessionStateChanged:)
     name:FBSessionStateChangedNotification
     object:nil];
    
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"facebookConnected"] == nil) {
        facebookConnected = NO;
    }
    else {
        facebookConnected = [[NSUserDefaults standardUserDefaults] boolForKey:@"facebookConnected"];
    }
    
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"]== nil) {
        facebookUserName = SMLocalizedString(@"Unlinked", nil);
    }
    else {
        facebookUserName = [[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"];
    }
    
    // ===============================================================================================
    
    // Language
    
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:LocalizationGetLanguage];
    NSString *lang = [currentLocale displayNameForKey:NSLocaleLanguageCode value:LocalizationGetLanguage];
    currentLanguage = lang;
    
    
    settingsArray = [NSArray arrayWithObjects:  SMLocalizedString(@"Language", nil),
                     @"Dropbox",
                     @"Facebook",
                     SMLocalizedString(@"Store", nil),
                     SMLocalizedString(@"Do you like the app?", nil),
                     SMLocalizedString(@"Need more info?", nil),
                     SMLocalizedString(@"Have any questions?", nil),
                     nil];
    
    settingsAccountsArray = [NSMutableArray arrayWithObjects:
                             currentLanguage,
                             dropboxUserName,
                             facebookUserName,
                             @"",
                             SMLocalizedString(@"Share with friends", nil),
                             @"www.facebook.com/Speakermate",
                             @"support@speakermate.com",
                             nil];
    
    settingsIconsArray = [NSArray arrayWithObjects:
                          @"icon_language.png",
                          @"icon_dropbox.png",
                          @"icon_facebook.png",
                          @"icon_store.png",
                          @"",
                          @"",
                          @"",
                          nil];
    
    
    if (removeStore) {
    settingsArray = [NSArray arrayWithObjects:  SMLocalizedString(@"Language", nil),
                     @"Dropbox",
                     @"Facebook",
                     SMLocalizedString(@"Do you like the app?", nil),
                     SMLocalizedString(@"Need more info?", nil),
                     SMLocalizedString(@"Have any questions?", nil),
                     nil];
    settingsAccountsArray = [NSMutableArray arrayWithObjects:
                             currentLanguage,
                             dropboxUserName,
                             facebookUserName,
                             SMLocalizedString(@"Share with friends", nil),
                             @"www.facebook.com/Speakermate",
                             @"support@speakermate.com",
                             nil];
    
    settingsIconsArray = [NSArray arrayWithObjects:
                          @"icon_language.png",
                          @"icon_dropbox.png",
                          @"icon_facebook.png",
                          @"",
                          @"",
                          @"",
                          nil];
    }
    
    //settingsTable.backgroundColor = [UIColor clearColor];
    
    [settingsTable reloadData];
    
    //NSString * version = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleShortVersionString"];
    NSString * appname = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleDisplayName"];
    NSString * version = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleVersion"];
    //NSString *versionText= SMLocalizedString(@"version",nil);
    appVersionLabel.text = [NSString stringWithFormat:@"%@ %@",appname,version ];
    copyrightLabel.text = [NSString stringWithFormat:@"2016 \u00A9 Speakermate"];
    
    [self.view setNeedsDisplay];
}

#pragma mark -
#pragma mark METHODS
#pragma mark -



- (void)done
{
    //AudioServicesPlaySystemSound(0x450);
	[self.delegate settingsViewController:self didSettings:YES];
}

- (IBAction)loginAction:(UIButton *) currentButton
{
    //AudioServicesPlaySystemSound(0x450);
    if (currentButton.tag == 1) {
        if (dropboxConnected == NO) {
            [[DBSession sharedSession] linkFromController:self];
        }
        else {
            UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Dropbox"
                                                                     delegate:self
                                                            cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                                       destructiveButtonTitle:SMLocalizedString(@"Log Off",nil)
                                                            otherButtonTitles:nil];
            //actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
            actionSheet.tag = 1;
            [actionSheet showInView:self.view];
        }
    }
    else if (currentButton.tag == 2)
    {
        if (FBSession.activeSession.isOpen) {
            UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Facebook"
                                                                     delegate:self
                                                            cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                                       destructiveButtonTitle:SMLocalizedString(@"Log Off",nil)
                                                            otherButtonTitles:nil];
            //actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
            actionSheet.tag = 2;
            [actionSheet showInView:self.view];
            
        } else {
            SpeakermateAppDelegate_iPhone *appDelegate = [[UIApplication sharedApplication] delegate];
            [appDelegate openSessionWithAllowLoginUI:YES];
        }
    }
    [settingsTable reloadData];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    // Dropbox log off
    if (actionSheet.tag == 1) {
        if (buttonIndex == 0) {
            [self unlinkDropbox];
        }
    }
    // Facebook log off
    else if (actionSheet.tag == 2) {
        if (buttonIndex == 0) {
            [self unlinkFacebook];
        }
    }

    // Share with friends
    else if (actionSheet.tag == 3) {
        // mail
        if (buttonIndex == 0) {
            mailToSupport = NO;
            [self checkMailClient];
        }
        // facebook
        else if (buttonIndex == 1) {
            BOOL didDialog = NO;
            didDialog = [self shareLink];
            if (!didDialog) {
                CustomAlertView *facebookAlert = [[CustomAlertView alloc]
                                initWithTitle:@"Facebook"
                                message:SMLocalizedString(@"Upgrade the Facebook application on your device and get new sharing features for this application", nil)
                                delegate:self
                                cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                otherButtonTitles: SMLocalizedString(@"Upgrade", nil), nil];
                [facebookAlert show];

            }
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
}
/*
- (void) publishAction {
    // Put together the dialog parameters
    NSMutableDictionary *params =
    [NSMutableDictionary dictionaryWithObjectsAndKeys:
     @"Speakermate for iOS", @"name",
     @"Be heared!", @"caption",
     @"Voice streaming app for iOS", @"description",
     @"https://www.facebook.com/Speakermate", @"link",
     //@"https://fbcdn-sphotos-a-a.akamaihd.net/hphotos-ak-ash3/66700_612713948762868_190177026_n.png", @"picture",
     nil];
    
    // Invoke the dialog
    [FBWebDialogs presentFeedDialogModallyWithSession:nil
                                           parameters:params
                                              handler:
     ^(FBWebDialogResult result, NSURL *resultURL, NSError *error) {
         if (error) {
             // Error launching the dialog or publishing a story.
             //NSLog(@"Error publishing story.");
         } else {
             if (result == FBWebDialogResultDialogNotCompleted) {
                 // User clicked the "x" icon
                 //NSLog(@"User canceled story publishing.");
             } else {
                 // Handle the publish feed callback
                 NSDictionary *urlParams = [self parseURLParams:[resultURL query]];
                 if (![urlParams valueForKey:@"post_id"]) {
                     // User clicked the Cancel button
                     //NSLog(@"User canceled story publishing.");
                 } else {
                     // User clicked the Share button
                     NSString *msg = [NSString stringWithFormat:
                                      @"Posted story, id: %@",
                                      [urlParams valueForKey:@"post_id"]];
                     //NSLog(@"%@", msg);
                     // Show the result in an alert
                     [[[UIAlertView alloc] initWithTitle:@"Result"
                                                 message:msg
                                                delegate:nil
                                       cancelButtonTitle:@"OK!"
                                       otherButtonTitles:nil]
                      show];
                 }
             }
         }
     }];
}

// A function for parsing URL parameters.
- (NSDictionary*)parseURLParams:(NSString *)query {
    NSArray *pairs = [query componentsSeparatedByString:@"&"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc] init];
    for (NSString *pair in pairs) {
        NSArray *kv = [pair componentsSeparatedByString:@"="];
        NSString *val =
        [kv[1] stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        params[kv[0]] = val;
    }
    return params;
}
*/

-(BOOL) shareLink
{
    NSURL* url = [NSURL URLWithString:@"http://www.facebook.com/608144582553138"];
    return nil !=
    [FBDialogs presentShareDialogWithLink:url handler:^(FBAppCall *call, NSDictionary *results, NSError *error) {
                                              if(error) {
                                                  //NSLog(@"Error: %@", error.description);
                                              } else {
                                                  //NSLog(@"Success!");
                                              }
                                          }];

}

-(void) unlinkFacebook
{
    SpeakermateAppDelegate_iPhone *appDelegate = [[UIApplication sharedApplication] delegate];
    [appDelegate closeSession];
    facebookConnected = NO;
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"facebookConnected"];
    
    facebookUserName = SMLocalizedString(@"Unlinked", nil);
    [settingsAccountsArray removeObjectAtIndex:2];
    [settingsAccountsArray insertObject:facebookUserName atIndex:2];
    [[NSUserDefaults standardUserDefaults] setObject:facebookUserName forKey:@"facebookUser"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [settingsTable reloadData];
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
    if (IS_NOT_IOS7 ){
        picker.navigationBar.barStyle = UIBarStyleBlack;
    }
    if (IS_IOS7_AND_UP) {
        picker.navigationBar.tintColor = BLUE_COLOR;
        picker.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    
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
    /*
    picker.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                                            [UIColor darkGrayColor], UITextAttributeTextColor,
                                                            [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                                            [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                                            [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
    */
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
#pragma mark DROPBOX methods

-(void)unlinkDropbox
{
    [[DBSession sharedSession] unlinkAll];
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"dropboxConnected"];
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:@"dropboxUser"];
    [[NSUserDefaults standardUserDefaults]  synchronize];
    dropboxUserName = SMLocalizedString(@"Unlinked", nil);
    [settingsAccountsArray removeObjectAtIndex:1];
    [settingsAccountsArray insertObject:dropboxUserName atIndex:1];
    dropboxConnected = NO;
    ////NSLog(@"Dropbox unlinked");
    [settingsTable reloadData];
}


- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (refreshDropboxInfo)
                                                 name: @"dropboxConnectedNotification"
                                               object: nil];

}

-(void) refreshDropboxInfo
{
    if ([[DBSession sharedSession] isLinked]) {
        [[self restClient] loadAccountInfo];
    }
    [settingsTable reloadData];
}


- (DBRestClient *)restClient {
    if (!restClient) {
        restClient =
        [[DBRestClient alloc] initWithSession:[DBSession sharedSession]];
        restClient.delegate = self;
    }
    return restClient;
}

- (void)restClient:(DBRestClient*)client loadedAccountInfo:(DBAccountInfo*)info
{
    ////NSLog(@"UserID: %@", [info displayName]);
    dropboxUserName = [info displayName];
    [settingsAccountsArray removeObjectAtIndex:1];
    [settingsAccountsArray insertObject:dropboxUserName atIndex:1];
    
    dropboxConnected = YES;
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"dropboxConnected"];
    
    [[NSUserDefaults standardUserDefaults] setObject:dropboxUserName forKey:@"dropboxUser"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [settingsTable reloadData];
}

- (void)restClient:(DBRestClient*)client loadAccountInfoFailedWithError:(NSError*)error
{
    //NSLog(@"loadAccountInfoFailedWithError: %@", error);
}

#pragma mark -
#pragma mark - Facebook methods
// Configure the logged in versus logged out UI

- (void)sessionStateChanged:(NSNotification*)notification {
    if (FBSession.activeSession.isOpen) {
        //[self.authButton setTitle:@"Logout" forState:UIControlStateNormal];
        //facebookConnected = !facebookConnected;
        //[[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"facebookConnected"];
        [self getInfo];
    } else {
        // [self.authButton setTitle:@"Login" forState:UIControlStateNormal];
        
        
    }
    //[settingsTable reloadData];
}

-(void) getInfo
{
    
    // Fetch user data
    [FBRequestConnection
     startForMeWithCompletionHandler:^(FBRequestConnection *connection,
                                       id<FBGraphUser> user,
                                       NSError *error) {
         if (!error) {
             facebookConnected = YES;
             facebookUserName = user.name;
             [settingsAccountsArray removeObjectAtIndex:2];
             [settingsAccountsArray insertObject:facebookUserName atIndex:2];
             [[NSUserDefaults standardUserDefaults] setObject:facebookUserName forKey:@"facebookUser"];
             [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"facebookConnected"];
             [[NSUserDefaults standardUserDefaults] synchronize];
             [settingsTable reloadData];
         }
     }];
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
    
    float headerHeight= 10;
    /*
    if (IS_IOS7_AND_UP) {
        if (section == 0) {
            headerHeight = 1;
        }
        else {
        headerHeight = 14;
        }
    }
     */
    return headerHeight;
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
            
            // Dropbox
            if (indexPath.row == 0) {
                [cell setButtonStatus:dropboxConnected];
            }
            // Facebook
            if (indexPath.row == 1) {
                [cell setButtonStatus:facebookConnected];
            }
            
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
        [cell setupButton:(int)(indexPath.row+1)];
        [cell positionTitleLabel:NO];
        [cell hideAccountLabel:NO];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        // Dropbox
        if (indexPath.row == 0) {
            [cell setButtonStatus:dropboxConnected];
        }
        // Facebook
        if (indexPath.row == 1) {
            [cell setButtonStatus:facebookConnected];
        }
    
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
        //AudioServicesPlaySystemSound(0x450);
        [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];

        StoreView_iPhone *storeViewController = [[StoreView_iPhone alloc] initWithNibName:@"StoreView_iPhone" bundle:[NSBundle mainBundle]];
        
        storeViewController.header = SMLocalizedString(@"Store", nil);
        [self.navigationController pushViewController:storeViewController animated:YES];
    }
    }
    
    // Language
    if (indexPath.section == 0 ) {
        if (indexPath.row == 0) {
        [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
        
        LanguageView_iPhone *languageView_iPhone = [[LanguageView_iPhone alloc] initWithNibName:@"LanguageView_iPhone" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:languageView_iPhone animated:YES];
        }
        if (indexPath.row == 1) {
            NSLog(@"Advanced settings view");
            [settingsTable deselectRowAtIndexPath:[settingsTable indexPathForSelectedRow] animated:YES];
            AdvancedSettingsViewController *v = [[AdvancedSettingsViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:v animated:YES];
        }
    }
    
    // Info block
    
    if (removeStore) {
        if (indexPath.section == 2 ) {
            //AudioServicesPlaySystemSound(0x450);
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
                //actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
                actionSheet.tag = 3;
                [actionSheet showInView:self.view];
            }
            // Open facebook page
            else if (indexPath.row ==1) {
                //NSString * link = [settingsAccountsArray objectAtIndex:indexPath.row+3];
                ////NSLog(@"Open facebook page: %@", link);
                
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
    
    else{
    
    if (indexPath.section == 3 ) {
        //AudioServicesPlaySystemSound(0x450);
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
            //actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
            actionSheet.tag = 3;
            [actionSheet showInView:self.view];
        }
        // Open facebook page
        else if (indexPath.row ==1) {
            //NSString * link = [settingsAccountsArray objectAtIndex:indexPath.row+3];
            ////NSLog(@"Open facebook page: %@", link);
            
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

- (void) unregisterForNotifications {

    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"dropboxConnectedNotification"
                                                  object: nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


- (void)viewDidUnload
{
    [super viewDidUnload];
    [self unregisterForNotifications];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}


@end
