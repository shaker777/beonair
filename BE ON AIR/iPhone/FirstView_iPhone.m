//
//  FirstView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "FirstView_iPhone.h"
//#import "CustomAlertView.h"

@interface FirstView_iPhone ()

@property (nonatomic) BOOL fromFile;
@property (nonatomic,strong) NSURL *selectedFileURL;

@property (nonatomic,strong) MBProgressHUD *hud;
@end

@implementation FirstView_iPhone
@synthesize header, mode, delegate;
#define IS_IPHONE5 (([[UIScreen mainScreen] bounds].size.height-568)?NO:YES)
#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


#pragma mark -
#pragma mark LOAD

-(void) awakeFromNib {
    NSLog(@"awakeFromNib");
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    NSLog(@"viewDidLoad");
    
    connection = [[Connect alloc] init];
    connection.connectionDelegate = self;
    
    self.navigationItem.title = header;
    
    listenSetupTable.tintColor = BLUE_COLOR;
    speakSetupTable.tintColor = BLUE_COLOR;
    translateSetupTable.tintColor = BLUE_COLOR;
    recorderSetupTable.tintColor = BLUE_COLOR;
    
    /*
    speakSetupTable.tableHeaderView = speakSetupHeaderView;
    self.fromFile = NO;
    speakSetupSegmentedControl.tintColor = BLUE_COLOR;
    [speakSetupSegmentedControl setTitle:SMLocalizedString(@"Microphone", nil) forSegmentAtIndex:0];
    [speakSetupSegmentedControl setTitle:SMLocalizedString(@"File", nil) forSegmentAtIndex:1];
    
    [speakSetupSegmentedControl addTarget:self
                           action:@selector(toggleView:)
                 forControlEvents:UIControlEventValueChanged];
    */
    if (IS_NOT_IOS7)
    {
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
    self.navigationItem.backBarButtonItem = backButtonItem;
        
        //listenSetupTable.frame = CGRectMake(0, 44, 320, [[UIScreen mainScreen] bounds].size.height-64);
    }
    _beginAudioTransfer = NO;
    
    
    if (![mode isEqualToString:@"LISTEN"]) {
    UIBarButtonItem *closeButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = closeButtonItem;
    }
    
    
    [startButton setBackgroundImage:[[UIImage imageNamed:@"button-start.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    startButton.titleLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:24];
    startButton.titleLabel.shadowOffset = CGSizeMake (0,0);
    startButton.titleLabel.shadowColor = [UIColor blackColor];
    [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
    
    [self.view addSubview:listenModeView];
    [self.view addSubview:speakModeView];
    [self.view addSubview:translateModeView];
    [self.view addSubview:recorderModeView];
    [self.view addSubview:passwordView];
    
    // For password view
    protectedStreamLabel.text = SMLocalizedString(@"Protected stream", nil);
    warningLabel.text = SMLocalizedString(@"Wrong password", nil);
    passwordField.placeholder = SMLocalizedString(@"ENTER PASSWORD", nil);
    protectedStreamLabel.frame = CGRectMake(20, 25, 280, 20);
    warningLabel.frame = CGRectMake(20, 155, 280, 20);
    passwordField.frame = CGRectMake(20, 83, 290, 34);
    passwordFieldBGView.frame = CGRectMake(10, 70, 300, 60);
    if (IS_IPHONE5) {
        protectedStreamLabel.frame = CGRectMake(20, 25+22, 280, 20);
        warningLabel.frame = CGRectMake(20, 155+22, 280, 20);
        passwordField.frame = CGRectMake(20, 83+22, 290, 34);
        passwordFieldBGView.frame = CGRectMake(10, 70+22, 300, 60);
    }
    passwordView.hidden = YES;
    warningLabel.hidden = YES;
    //-------------------
     
    
    listenModeView.hidden = YES;
    speakModeView.hidden = YES;
    translateModeView.hidden = YES;
    recorderModeView.hidden = YES;
    

    
    if ([mode isEqualToString:@"LISTEN"]) {
        listenModeView.hidden = NO;
        connection._mode = mode;
        [connection startBrowser];
        [self registerForNotifications];
        
        needsActivityIndicator = YES;
        
        listenLiveLocalRecording = NO;
        //[self showPasswordView];
        
        
        savedDataArray = [[NSMutableArray alloc] init];
        listenSavedStreamsArray = [[NSMutableArray alloc] init];
        listenSavedRecordsArray = [[NSMutableArray alloc] init];
        
        
        [self reloadSavedData];
        
        
        savedDataArray = [NSMutableArray arrayWithObjects: SMLocalizedString(@"Streams", nil),
                          SMLocalizedString(@"Voice recordings", nil),
                          nil];
        
        
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        if ([self savedStreamName]) {
            streamNameString = [self savedStreamName];}
        speakModeView.hidden = NO;
        speakSetupTable.tableFooterView = footerView;
        connection._mode = mode;
        [connection startBrowser];
        [self registerForNotifications];
        
    }
    if ([mode isEqualToString:@"TRANSLATE"]) {
        
        if ([self savedStreamName]) {
            streamNameString = [self savedStreamName];}
        
        translateModeView.hidden = NO;

        translateSetupTable.tableFooterView = footerView;
        
        connection._mode = mode;
        [connection startBrowser];
        [self registerForNotifications];
        
        needsActivityIndicator = YES;
        
        //[self showPasswordView];
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        recorderModeView.hidden = NO;
        recorderSetupTable.tableFooterView = footerView;

        //[setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
        //streamNameString = SMLocalizedString(@"Recording", nil);
    }

    listenLiveStreamsArray = [NSMutableArray arrayWithObjects:SMLocalizedString(@"Searching...",nil), nil];
    
    
    
            
    speakSetupArray = [NSArray arrayWithObjects:SMLocalizedString(@"Stream name", nil),
                                                SMLocalizedString(@"Recording", nil),
                                                SMLocalizedString(@"Forbid recording", nil),
                                                SMLocalizedString(@"Access by passcode", nil),
                                                @"12345", nil];
    
    translateSetupArray = [NSArray arrayWithObjects:@"", nil];
    
    recorderSetupArray = [NSArray arrayWithObjects:@"", nil];

    setupData = [[NSMutableDictionary alloc] init];
    sessionSetupData = [[NSMutableDictionary alloc] init];
    
    [setupData setObject:@"setup" forKey:@"id"];
    [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"localRecording"];
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"allowRecording"];
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"accessByPasscode"];
    [setupData setObject:[NSNumber numberWithBool:![connection activePersonalHotspot]] forKey:@"multicast"];
    [setupData setObject:[NSNumber numberWithInt:12345] forKey:@"udpPort"];
    
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"subStream"];
    [setupData setObject:@"" forKey:@"speakerHost"];
    [setupData setObject:[NSNumber numberWithInt:0] forKey:@"speakerPort"];
    
    votingID = 0;
    
#warning iPHONE:    ADD CORP KEY HERE FOR SPEAK
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"corporate"];
#ifdef CORPORATE
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"corporate"];
#endif
    
    wifiname =[connection currentWifiName];
    
}

- (void) viewDidAppear: (BOOL) animated
{
    [connection refreshBrowser];
    [connection updateInterfaceWithReachability:connection.wifiReachability];
    wifiname =[connection currentWifiName];
    //NSLog(@"WIFI NAME: %@", wifiname);
    [listenSetupTable reloadData];
    [super viewDidAppear: animated];
    
}

#pragma mark -
#pragma mark METHODS

-(void) getOnAirStatus {
    [connection updateInterfaceWithReachability:connection.wifiReachability];
}

-(void) updateWiFiStatus:(BOOL) connected withName:(NSString*) name {
    if (connected) {
        if (name) {
            //NSLog(@"NETWORK NAME: %@", name);
            wifiname = name;
        }
    }
    else {
        //NSLog(@"NO WIFI!!!");
        wifiname = nil;
    }
    
    [listenSetupTable reloadData];
    
    [secondViewController setOnAirStatus:connected withName:name];
}

-(NSString *) savedStreamName {
    NSString *strName = [[NSUserDefaults standardUserDefaults] objectForKey:@"lastStreamName"];
    return strName;
}


-(BOOL) streamNameExist:(NSString*) name {
    if (!connection.serverList || connection.serverList.count == 0) {
        return NO;
    }
    
    for (NSNetService* server in connection.serverList) {
        NSString *serviceName = [server name];
        //NSLog(@"Found service: %@", serviceName);
        if ([name isEqualToString:serviceName]) {
            return YES;
        }
    }
    return NO;
}

- (NSString *) checkStreamName:(NSString*) name {
    //NSLog(@"checkStreamName: %@", name);
    NSString *res= name;
    BOOL exist = [self streamNameExist:name];
    if (exist == YES) {
        //NSLog(@"Stream name exist!!!!");
        res = [NSString stringWithFormat:@"%@-%@", name,[UIDevice currentDevice].name];
    }
    return res;
}





-(BOOL) standartName{
    NSURL *audioRecordPath = self.selectedFileURL;
    NSString *fileName = [[audioRecordPath lastPathComponent] stringByDeletingPathExtension];
    
    NSRange streamRange = [fileName rangeOfString:@"Stream" options:NSCaseInsensitiveSearch];
    NSRange recordRange = [fileName rangeOfString:@"Record" options:NSCaseInsensitiveSearch];
    NSRange firstRange = [fileName rangeOfString:@"__" options:NSCaseInsensitiveSearch];
    NSRange secondRange = [fileName rangeOfString:@"_" options:NSCaseInsensitiveSearch];
    NSRange thirdRange = [fileName rangeOfString:@"-" options:NSCaseInsensitiveSearch];
    
    if (streamRange.length>0 && firstRange.length>0 && secondRange.length>0 && thirdRange.length>0) {
        return YES;
    }
    else if (recordRange.length>0 && firstRange.length>0 && secondRange.length>0 && thirdRange.length>0) {
        return YES;}
    
    return NO;
}

-(NSString *) getFileName:(NSURL*) fileURL {
    NSString *fileName = nil;
    if ([self standartName]) {
        fileName = [[[[fileURL.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:1] componentsSeparatedByString:@"_"] objectAtIndex:0];
    }
    else {
        fileName = [[fileURL lastPathComponent] stringByDeletingPathExtension];
    }
    
    return fileName;
}

- (void)setFile:(NSURL*) fileURL {
    NSLog(@"SELECTED FILE: %@",fileURL);
    self.selectedFileURL = fileURL;
    [self.navigationController popToRootViewControllerAnimated:YES];
    [speakSetupTable reloadData];
}

- (void)toggleView:(id)sender
{
    UISegmentedControl *segControl = sender;
    switch (segControl.selectedSegmentIndex)
    {
        case 0:
        {
            self.fromFile = NO;
            break;
        }
        case 1:
        {
            self.fromFile = YES;
            [setupData setObject:[NSNumber numberWithBool:NO]  forKey:@"localRecording"];
            break;
        }
    }
    
    [speakSetupTable reloadData];
}

- (void) beginAudioTransfer
{
    _beginAudioTransfer = YES;
}

- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                           selector: @selector (restartBrowser)
                               name: @"UIApplicationDidBecomeActiveNotification"
                             object: nil];
}

- (void) restartBrowser
{
    if ([mode isEqualToString:@"LISTEN"]) {
        [connection startBrowser];
        //NSLog(@"Browser restarted!");
    }
}


-(void) reloadSavedData
{
    [listenSavedStreamsArray removeAllObjects];
    [listenSavedRecordsArray removeAllObjects];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSArray *dirPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *docsDir = [dirPaths objectAtIndex:0];
    
    NSArray *savedFiles = [fileManager contentsOfDirectoryAtPath:docsDir error:nil];
    for (NSString *file in savedFiles) {
        if ([file.pathExtension compare:@"wav" options:NSCaseInsensitiveSearch] == NSOrderedSame) {
            
            NSString *fullPath = [docsDir stringByAppendingPathComponent:file];
            NSString *prefix = [[fullPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:0];
            if ([prefix isEqualToString:@"Stream"]) {
                [listenSavedStreamsArray addObject:fullPath];
            }
            else {
                [listenSavedRecordsArray addObject:fullPath];}
        }
    }
    [listenSetupTable reloadData];
}

-(void) showPasswordView
{
    UIBarButtonItem *closePasswordViewButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(cancelPasswordView)];
    self.navigationItem.rightBarButtonItem = closePasswordViewButtonItem;
    passwordView.hidden = NO;
    passwordView.alpha = 0;
    [UIView animateWithDuration:0.5 animations:^{
        [passwordView setAlpha:1];
    }];
    [passwordField becomeFirstResponder];
    
}

-(void) cancelPasswordView
{
    [connection disconnect];
    [listenSetupTable reloadData];
    [self closePasswordView];
}

-(void) closePasswordView
{
    warningLabel.hidden = YES;
    passwordView.alpha = 1;
    [UIView animateWithDuration:0.5 animations:^{
        [passwordView setAlpha:0];
        
    }];
    [passwordField resignFirstResponder];
    [self performSelector:@selector(hidePasswordView) withObject:nil afterDelay:.5];
    self.navigationItem.rightBarButtonItem = nil;
    if ([mode isEqualToString:@"TRANSLATE"]) {
        UIBarButtonItem *closeButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
        self.navigationItem.rightBarButtonItem = closeButtonItem;
    }
}
-(void) hidePasswordView
{
    passwordView.hidden = YES;
}

-(void) checkPassword
{
    if ([passwordField.text isEqualToString:[sessionSetupData objectForKey:@"passcode"]]) {
        passwordField.text = nil;
        warningLabel.hidden = YES;
        connection.activeSession = YES;
        [self closePasswordView];
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:secondViewController];
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
        
        [self presentViewController:navigationController animated:YES completion:nil];
    }
    else {
        [passwordField becomeFirstResponder];
        passwordField.text = nil;
        warningLabel.hidden = NO;
    }
}

#warning iPhone - ЗДЕСЬ ПРОВЕРЯТЬ ВЕРСИЮ CORPORATE
- (void) setupSession
{
    [self.hud hide:YES afterDelay:0];
#ifdef CLIENT
     BOOL corporate = [[connection.sessionSetupData objectForKey:@"corporate"] boolValue] ;
     if (!corporate) {
         NSLog (@"IT'S NOT CORPORATE VERSION");
         [self updateServerList];
         needsActivityIndicator = NO;
         [listenSetupTable reloadData];
         
         CustomAlertView *myAlert = [[CustomAlertView alloc] initWithTitle:nil
                                                                      message:SMLocalizedString(@"This app can only connect to the stream created by BeOnAir Corporate",nil)
                                                                     delegate:self
                                                            cancelButtonTitle:SMLocalizedString(@"Ok",nil)
                                                            otherButtonTitles:nil];
         myAlert.tag = 9999;
         [myAlert show];
         return;
     }
     
#endif
     
     
    
    sessionSetupData = [NSMutableDictionary dictionaryWithDictionary:connection.sessionSetupData];
    [sessionSetupData setObject:[NSNumber numberWithBool:listenLiveLocalRecording] forKey:@"localRecording"];
    secondViewController.sessionSetupData = sessionSetupData;
    
    if ([[sessionSetupData objectForKey:@"accessByPasscode"] boolValue]) {
        [self showPasswordView];
    }
    else {
        
        if (!connection.activeSession) {
            connection.activeSession = YES;
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:secondViewController];
            if (IS_IOS7_AND_UP) {
                navigationController.navigationBar.tintColor = BLUE_COLOR;
                navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;}
            
        [self presentViewController:navigationController animated:YES completion:nil];
        }
    }
}

- (IBAction) switchAction:(id)sender
{
    //AudioServicesPlaySystemSound(0x450);
    UISwitch *setSwitch = sender;
    BOOL myBool;
    switch (setSwitch.tag)
    {
        
        case 1:
        // Speak local Recording
        {
            if (self.fromFile) {
                [speakSetupTable reloadData];
            }
            else {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
                    myBool = [[setupData objectForKey:@"localRecording"] boolValue];
                    [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"localRecording"];
                    //NSLog (@"LocalRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"localRecording"] boolValue]]]);
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Recording", nil)];
                [setupData setObject:[NSNumber numberWithBool:NO]  forKey:@"localRecording"];
                [speakSetupTable reloadData];
            }
            }
            break;
        }
        case 2:
        // Speak remote Recording
        {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
                    myBool = [[setupData objectForKey:@"allowRecording"] boolValue];
                    [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"allowRecording"];
                    //NSLog (@"AllowRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"allowRecording"] boolValue]]]);
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Forbid recording", nil)];
                [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"allowRecording"];
                [speakSetupTable reloadData];
            }
            break;
        }

        case 3:
        // Access by Passcode
        {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
            myBool = [[setupData objectForKey:@"accessByPasscode"] boolValue];
            [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"accessByPasscode"];
            //NSLog (@"AccessByPasscode: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"accessByPasscode"] boolValue]]]);

            NSMutableArray *insertIndexPaths = [[NSMutableArray alloc] init];
            
            for (int ind = 1; ind <= 1; ind++) {
                    NSIndexPath *newPath = [NSIndexPath indexPathForRow:ind inSection:1];
                    [insertIndexPaths addObject:newPath];
                }
            
            if ([[setupData objectForKey:@"accessByPasscode"] boolValue])
            {
                [speakSetupTable insertRowsAtIndexPaths:insertIndexPaths withRowAnimation:UITableViewRowAnimationBottom];
            }
            else
            {
                [speakSetupTable deleteRowsAtIndexPaths:insertIndexPaths withRowAnimation:UITableViewRowAnimationBottom];
                [setupData removeObjectForKey:@"passcode"];
            }
            
            [speakSetupTable reloadData];
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Access by passcode", nil)];
                [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"accessByPasscode"];
                [speakSetupTable reloadData];
            }
            break;
        }
        case 4:
        // Listen Live Recording
        {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.listenerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
                listenLiveLocalRecording = !listenLiveLocalRecording;
                //NSLog (@"LocalRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:listenLiveLocalRecording]]);
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Recording", nil)];
                listenLiveLocalRecording = NO;
                [listenSetupTable reloadData];
            }
            break;
        }
    }
}

- (void)showStoreAlert:(NSString *) title
{
    NSString *alertText = SMLocalizedString(@"You can add this option through in-app purchase", nil);
    CustomAlertView *storeAlert = [[CustomAlertView alloc] initWithTitle:title
                                                            message:alertText
                                                            delegate:self
                                                    cancelButtonTitle:SMLocalizedString(@"Cancel",nil)
                                                    otherButtonTitles:SMLocalizedString(@"Add",nil),
                                                                                      nil];
    storeAlert.tag = 3;
    [storeAlert show];
}


- (void)updateServerList {
    
    //NSLog(@"UPDATE SERVER LIST %@", connection.serverList);
    
    if (![mode isEqualToString:@"SPEAK"]) {
        
    needsActivityIndicator = NO;
    
    if (!listenLiveStreamsArray) {
        listenLiveStreamsArray = [NSMutableArray new];
    }
    [listenLiveStreamsArray removeAllObjects];
    listenLiveStreamsArray = [NSMutableArray arrayWithArray:connection.serverList];
    
    
    
    
    if ([listenLiveStreamsArray count] ==1) {
        NSNetService* server = [listenLiveStreamsArray objectAtIndex:0];
        subStreamNameString = [server name];
    }
     
    
    if ([listenLiveStreamsArray count] == 0) {
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:SMLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    
    [listenSetupTable reloadData];
    [translateSetupTable reloadData];
    [speakSetupTable reloadData];
    }
}

- (void) numberOfListeners
{
    [secondViewController numberOfListeners:[connection.connectedSockets count]];
    voteViewController.numberOfListenersCount = (int)[connection.connectedSockets count];
    [voteViewController updateNumberOfListeners];
}

- (void) connectionStatus
{
    [secondViewController connectionStatus:connection.connectStatus];
}

- (void) updateMessagesList
{
    [secondViewController updateMessages:connection.receivedMessage];
}

- (void)updateMessagesCounter:(NSInteger) index
{
    secondViewController.messagesCounter = index;
    
}

- (void)sendMessage: (NSDictionary *) message
{
    [connection sendMessage:message];
}

#pragma mark Voting

- (void)sendVotingData:(NSDictionary *) newVotingData
{
    [connection sendVotingData:newVotingData];
    secondViewController.votingActive = YES;
    if (secondViewController.recievedAnswersCount >0) {
        secondViewController.recievedAnswersCount = 0;
    }
}

- (void)sendVotingResult:(NSDictionary *) newVotingResult
{
    ////NSLog(@"sended");
    [connection sendVotingData:newVotingResult];
}

- (void) recieveVotingData
{
    [self showVotingAlert:connection.receivedVotingData];
}

- (void) recieveVotingResult
{
    [self showVotingResultAlert:connection.receivedVotingData];
}

-(void) showVotingResultAlert:(NSDictionary *) newVotingResult
{
    NSString *votingResultQuestion= [newVotingResult objectForKey:@"question"];
    
    NSMutableArray *answerTypeArray  = [[NSMutableArray alloc] init];
    [answerTypeArray addObject:SMLocalizedString(@"Answered yea", nil)];
    [answerTypeArray addObject:SMLocalizedString(@"Answered nay", nil)];
    if ([[newVotingResult objectForKey:@"answerType"] boolValue])
    {
        [answerTypeArray addObject:SMLocalizedString(@"Abstained", nil)];
    }
    
    // Setup answers string
    NSMutableString *answersString = [NSMutableString stringWithFormat:@"%@: %li, %@: %li",
                                      [answerTypeArray objectAtIndex:0],
                                      (long)[[newVotingResult objectForKey:@"yesCount"] integerValue],
                                      [answerTypeArray objectAtIndex:1],
                                      (long)[[newVotingResult objectForKey:@"noCount"] integerValue]];
    if ([[newVotingResult objectForKey:@"answerType"] boolValue])
    {
        NSString *refrainedString = [NSString stringWithFormat:@", %@: %li",
                                     [answerTypeArray objectAtIndex:2],
                                     (long)[[newVotingResult objectForKey:@"refrainCount"] integerValue]];
        [answersString appendString:refrainedString];
    }
    
    CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:votingResultQuestion
                                                          message:answersString
                                                         delegate:self
                                                cancelButtonTitle:@"Ok"
                                                otherButtonTitles: nil];
    votingAlert.tag = 2;
    [votingAlert show];
}

- (void) recieveVotingAnswer
{
    secondViewController.recievedAnswersCount = secondViewController.recievedAnswersCount + 1;
    [secondViewController updateTable];
    [voteViewController updateVotingResult:connection.receivedVotingData];
}

-(void) showVotingAlert:(NSDictionary *) newVotingData
{
    NSString *votingQuestionText = [newVotingData objectForKey:@"questionText"];
    votingID = (int)[[newVotingData objectForKey:@"votingID"] integerValue];
    
    
    NSString *votingTitle = SMLocalizedString(@"Voting", nil);
    if ([[newVotingData objectForKey:@"anonymous"] boolValue]) {
        votingTitle = SMLocalizedString(@"Anonymous voting", nil);
    }
    if (![[newVotingData objectForKey:@"answerType"] boolValue]) {
        CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:votingTitle
                                                              message:votingQuestionText
                                                                delegate:self
                                                    cancelButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Yea",nil),
                                                                      SMLocalizedString(@"No",nil),
                                                                      nil];
        votingAlert.tag = 1;
        [votingAlert show];
    }
    else {
        CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:votingTitle
                                                              message:votingQuestionText
                                                             delegate:self
                                                    cancelButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Yea",nil),
                                                                      SMLocalizedString(@"No",nil),
                                                                      SMLocalizedString(@"Abstain",nil),
                                                                      nil];
        votingAlert.tag = 1;
        [votingAlert show];
    }
    
}

- (void)alertView:(CustomAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    if (alertView.tag == 1) {
        NSMutableDictionary *newAnswerObject = [[NSMutableDictionary alloc] init];
        [newAnswerObject setObject:@"votingAnswer" forKey:@"id"];
        [newAnswerObject setObject:[NSNumber numberWithInt:votingID] forKey:@"votingID"];
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] !=nil) {
            [newAnswerObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] forKey:@"name"];
        }
        else {
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] != nil) {
                [newAnswerObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] forKey:@"name"];
            }
            else {
                [newAnswerObject setObject:[UIDevice currentDevice].name forKey:@"name"];
            }
        }
        
        [newAnswerObject setObject:[NSNumber numberWithInt:(int)buttonIndex] forKey:@"answer"];
    
        [connection sendVotingAnswer:newAnswerObject];
    }
    else if (alertView.tag == 3) {
        if (buttonIndex == 1) {
           ////NSLog(@"go to store");
            StoreView_iPhone *storeViewController = [[StoreView_iPhone alloc] initWithNibName:@"StoreView_iPhone" bundle:[NSBundle mainBundle]];
            
            storeViewController.header = SMLocalizedString(@"Store", nil);
            [self.navigationController pushViewController:storeViewController animated:YES];
        }
        
    }
}

#pragma mark -

- (IBAction) start:(id)sender
{
    //AudioServicesPlaySystemSound(0x450);
    
    // ============ FOR SPEAK MODE ======================
    
    if ([mode isEqualToString:@"SPEAK"]) {
        
        if (streamNameString == nil) {
            streamNameString = [UIDevice currentDevice].name;
        }
        if (self.fromFile) {
            if (self.selectedFileURL) {
            streamNameString = [self getFileName:self.selectedFileURL];
            }
            else {
                return;
            }
        }
    
        

        NSString * passCheck = [setupData objectForKey:@"passcode"];
        if (![setupData objectForKey:@"passcode"] || passCheck.length == 0) {
            BOOL myBool = NO;
            [setupData setObject:[NSNumber numberWithBool:myBool] forKey:@"accessByPasscode"];
        }
        
        
        connection._mode = mode;
        connection.streamName = [self checkStreamName:streamNameString];
        streamNameString = connection.streamName;
        connection.sessionSetupData = setupData;
        sessionSetupData = setupData;
        [connection startServer];
        
        //NSLog(@"SETUP: %@", setupData);
        
        voteViewController = [[VoteView_iPhone alloc] initWithNibName:@"VoteView_iPhone" bundle:[NSBundle mainBundle]];
        voteViewController.delegate = self;
        secondViewController.voteViewController = voteViewController;
    }
    // =====================================================
    
    
    // ============ FOR TRANSLATE MODE ======================
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (subStreamNameString == nil) {
            return;
        }
        
        if (streamNameString == nil) {
            streamNameString = [UIDevice currentDevice].name;
        }
        connection._mode = mode;
        connection.streamName = [self checkStreamName:streamNameString];
        streamNameString = connection.streamName;
        connection.sessionSetupData = setupData;
        sessionSetupData = setupData;
        [connection connect];
        //[connection startServer];
        
        self.hud = [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        self.hud.mode = MBProgressHUDModeIndeterminate;
        
    }
    
    // =====================================================
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        if (streamNameString == nil) {
            [setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
            streamNameString = SMLocalizedString(@"Recording", nil);
        }
    }
    

    messageViewController = [[MessageView_iPhone alloc] initWithNibName:@"MessageView_iPhone" bundle:[NSBundle mainBundle]];
    messageViewController.delegate = self;
    
    voteViewController = [[VoteView_iPhone alloc] initWithNibName:@"VoteView_iPhone" bundle:[NSBundle mainBundle]];
    voteViewController.delegate = self;
    
    secondViewController = [[SecondView_iPhone alloc] initWithNibName:@"SecondView_iPhone" bundle:nil];
    secondViewController.delegate = self;
    secondViewController.header = header;
    secondViewController.mode = mode;
    secondViewController.streamNameString = streamNameString;
    secondViewController.subStreamNameString = subStreamNameString;
    secondViewController.messageViewController = messageViewController;
    secondViewController.voteViewController = voteViewController;
    secondViewController.sessionSetupData = setupData;
    
    //NSString *wifiname =[connection currentWifiName];
    secondViewController.wifiNameString =wifiname;
    [secondViewController updatePortInfo:connection.tcpPort];
    
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"]) {
        if (streamNameString != nil) {
            [[NSUserDefaults standardUserDefaults] setObject:streamNameString forKey:@"lastStreamName"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
    
    

    if (![mode isEqualToString:@"TRANSLATE"]) {
        connection.activeSession = YES;
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:secondViewController];
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
        
        [self presentViewController:navigationController animated:YES completion:nil];
    }
    // Disable lock screen
    //[[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    
}

- (void)done
{
    //AudioServicesPlaySystemSound(0x450);
    
    if ([mode isEqualToString:@"LISTEN"] || [mode isEqualToString:@"TRANSLATE"]) {
        [connection disconnect];
    }
     
	[self.delegate firstViewController:self didFirst:YES];
}

- (void)sendUdpData:(NSData *) audioData
{
    [connection sendUdpData:audioData];
}

- (void)recieveUdpData:(NSData *) audioData
{
    if (_beginAudioTransfer == YES) {
        [secondViewController recieveUdpData:audioData];
    }
    else {
        audioData= nil;
    }

}

- (void)secondViewController:(SecondView_iPhone *)secondViewController didSecond:(BOOL) second
{
    if ([mode isEqualToString:@"LISTEN"]) {
        NSLog(@"DONE!");
        //[self updateServerList];
        ////NSLog(@"array count: %i", [connection.serverList count]);
        ////NSLog(@"Name: %@", [connection.serverList objectAtIndex:0]);
        //listenLiveStreamsArray = connection.serverList;
        //[listenSetupTable reloadData];
        [connection disconnect];
        [connection closeByUser];
        connection.restoreConnection = NO;
        [connection.reconnectTimer invalidate];
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        [connection stopServer];
        [connection disconnect];
        [connection closeByUser];
        connection.restoreConnection = NO;
        [connection.reconnectTimer invalidate];
        connection = nil;
        [self.delegate firstViewController:self didFirst:YES];

    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        //[self updateServerList];
        [translateSetupTable reloadData];
        [connection disconnect];
        [connection closeByUser];
        connection.restoreConnection = NO;
        [connection.reconnectTimer invalidate];
        [self.delegate firstViewController:self didFirst:YES];

    }
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        [self.delegate firstViewController:self didFirst:YES];
        
    }
    
    [self reloadSavedData];
    
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    if (textField.tag == 2) {
        [UIView animateWithDuration:0.5 animations:^{
            [speakSetupTable setContentInset:UIEdgeInsetsMake(0, 0, 220, 0)];
        }];
        
        [speakSetupTable scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:2 inSection:1] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
    return  YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    if (textField.tag== 1) {
        if (streamNameString) {
            textField.text = streamNameString;
        }
    }
    if (textField.tag== 2) {
        if ([setupData objectForKey:@"passcode"]) {
            textField.text = [setupData objectForKey:@"passcode"];
        }
        else {
            textField.text = nil;
        }
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (streamNameString) {
            textField.text = streamNameString;
        }
        if (textField.tag == 3) {
            textField.text = nil;
        }
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)currentTextField {

    [self processTextInput:currentTextField];    
    
    [currentTextField resignFirstResponder];
	return YES;
}

-(IBAction) updateInputText :(UITextField *) currentTextField
{
    if (currentTextField.tag == 1 || currentTextField.tag == 4) {
        [self processTextInput:currentTextField];
    }
}

- (NSString *) checkText: (NSString *) inputText
{
    NSString *processedText = inputText;
    processedText = [inputText stringByReplacingOccurrencesOfString:@"/" withString:@""];
    processedText = [processedText stringByReplacingOccurrencesOfString:@":" withString:@""];
    processedText = [processedText stringByReplacingOccurrencesOfString:@"%" withString:@""];
    processedText = [processedText stringByReplacingOccurrencesOfString:@"_" withString:@""];
    processedText = [processedText stringByReplacingOccurrencesOfString:@"*" withString:@""];
    return processedText;
}

-(void) processTextInput: (UITextField *) currentTextField
{
        // Stream name and voice record name
    if (currentTextField.tag == 1) {
        
        streamNameString = [self checkText:currentTextField.text];
        [setupData setObject:streamNameString forKey:@"streamName"];
        if (currentTextField.text == nil || currentTextField.text.length ==0) {
            
            if ([mode isEqualToString:@"VOICE_RECORDER"])
            {
                [setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
                streamNameString = SMLocalizedString(@"Recording", nil);
            }
            else {
                [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
                streamNameString = [UIDevice currentDevice].name;
            }
        }

    }
    
    // Set password
    else if (currentTextField.tag == 2) {
        [setupData setValue:currentTextField.text forKey:@"passcode"];

        [UIView animateWithDuration:0.5 animations:^{
            [speakSetupTable setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
        }];
        [speakSetupTable scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:2 inSection:1] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
    // Input password
    else if (currentTextField.tag == 3) {
        [self checkPassword];
    }
     
    // Substream name
    else if (currentTextField.tag == 4) {
        streamNameString = [self checkText:currentTextField.text];
        [setupData setObject:streamNameString forKey:@"streamName"];
        if (currentTextField.text == nil || currentTextField.text.length ==0) {
            [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
            streamNameString = [UIDevice currentDevice].name;
        }
    }
}

/*
- (void) updatePortInfo:(NSUInteger) port {
    NSLog(@"FIRST PORT: %li", port);
    [secondViewController updatePortInfo:port];
}
*/

#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        return 1;
    }
    if ([mode isEqualToString:@"SPEAK"])
    {
        return 2;
    }
    if ([mode isEqualToString:@"LISTEN"]) {
        return 3;
    }
    return 2;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([mode isEqualToString:@"LISTEN"]) {
        if (section == 0) {
            return [listenLiveStreamsArray count];
        }
        if (section == 1) {
            return 1;
        }
        if (section == 2) {
            return 2;
        }
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        
        if (section == 0) {
            return 2;
        }
        
        if ([[setupData objectForKey:@"accessByPasscode"] boolValue] == YES) {
            return 3;
        }
         
        return 2;
    }
    if (section == 0) {
        return [listenLiveStreamsArray count];
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        return [recorderSetupArray count];
    }
    return 1;//[translateSetupArray count];
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if ([mode isEqualToString:@"LISTEN"]) {
        if (section == 1) {
            return 10;
        }
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        if (section == 0) {
            return 10;}
    }
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        return 15;
    }
    
    return 30;
}


-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *headerString;
    if ([mode isEqualToString:@"LISTEN"]) {
        if (section == 0) {
            if (wifiname) {
                headerString = [NSString stringWithFormat:@"%@ (wifi: %@)",SMLocalizedString(@"Streams On Air",nil), wifiname ];}
            else {
                headerString = SMLocalizedString(@"Streams On Air",nil);}
        }
        if (section == 2) {
            headerString = SMLocalizedString(@"Saved data",nil);
        }
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        if (section == 0) {
            headerString = nil;}
        if (section == 1) {
            headerString = SMLocalizedString(@"For recipients",nil);}
    }
    if ([mode isEqualToString:@"TRANSLATE"]) {
    if (section == 0) {
        if (wifiname) {
            headerString = [NSString stringWithFormat:@"%@ (wifi: %@)",SMLocalizedString(@"Streams On Air",nil), wifiname ];}
        else {
            headerString = SMLocalizedString(@"Streams On Air",nil);}
    }
    if (section == 1) {
        headerString = SMLocalizedString(@"For recipients",nil);}
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        headerString = nil;
    }
    
    return headerString;
    
    
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{  
        CustomHeader *customHeader = [[CustomHeader alloc] init];
        customHeader.titleLabel.text = [self tableView:tableView titleForHeaderInSection:section];
    
    
        return customHeader;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}



- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellSetup *cell = (CellSetup *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellSetup" owner:self options:nil];
        cell = cellSetup;
    }
    
    cell.backgroundColor = [UIColor whiteColor];

    [cell setTextFieldPlaceholder:SMLocalizedString(@"SET TITLE", nil)];
    [cell hideIcon:YES];

    
    if ([mode isEqualToString:@"LISTEN"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:NO];
        [cell hideTitleTextField:YES];

 
        if (indexPath.section == 0) {
           
            if (needsActivityIndicator) {
                [cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
                [cell hideSwitch:YES];
                [cell setTitleColor:YES];
            }
            else {
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                [cell setTitle:[server name]];
                [cell hideSwitch:YES];
                [cell setTitleColor:NO];
            }
            UIImageView *onlineView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 25, 25)];
            onlineView.image = [UIImage imageNamed:@"icon_online.png"];
            cell.accessoryView = onlineView;
            if (needsActivityIndicator) {
                    CGRect frame = CGRectMake(0.0, 0.0, 20, 20);
                    UIActivityIndicatorView* spinner = [[UIActivityIndicatorView alloc] initWithFrame:frame];
                    [spinner startAnimating];
                    spinner.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
                    [spinner sizeToFit];
                    spinner.autoresizingMask = (UIViewAutoresizingFlexibleLeftMargin |
                                                UIViewAutoresizingFlexibleRightMargin |
                                                UIViewAutoresizingFlexibleTopMargin |
                                                UIViewAutoresizingFlexibleBottomMargin);
                    cell.accessoryView = spinner;
                
                }
           
        }
        
        if (indexPath.section == 1) {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            [cell setTitle:SMLocalizedString(@"Recording", nil)];
            [cell hideSwitch:NO];
            [cell hideIcon:YES];
            [cell hideInfoLabel:YES];
            [cell setSwitchTag:4];
            [cell setSwitchState:listenLiveLocalRecording];
        }
        
        if (indexPath.section == 2) {
            
            
            // LISTEN SAVED
            
            NSString *nameText = [savedDataArray objectAtIndex:indexPath.row];
                       
            [cell setTitle:nameText];
            [cell hideSwitch:YES];
            [cell hideIcon:NO];
            [cell hideInfoLabel:NO];
            
            if (indexPath.row == 0) {
                [cell setIcon:@"icon_stream.png"];
                [cell setInfo:[NSString stringWithFormat:@"%lu", (unsigned long)[listenSavedStreamsArray count]]];
            }
            if (indexPath.row == 1) {
                [cell setIcon:@"icon_dictaphone.png"];
                [cell setInfo:[NSString stringWithFormat:@"%lu", (unsigned long)[listenSavedRecordsArray count]]];
            }
            
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        }
    }

    
    if ([mode isEqualToString:@"SPEAK"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:NO];
        [cell hideTitleTextField:YES];


        if (indexPath.section == 0) {
            [cell setTitle:[speakSetupArray objectAtIndex:indexPath.row]];
            [cell hideSwitch:YES];
            if (indexPath.row == 0) {
                if (self.fromFile == YES) {
                    NSString *fileName = SMLocalizedString(@"Select file", nil);
                    [cell setTitleColor:NO];
                    if (self.selectedFileURL) {
                        fileName = [self getFileName:self.selectedFileURL];
                        [cell setTitleColor:YES];
                    }
                    [cell setTitle:fileName];
                    [cell hideTitle:NO];
                    [cell hideTitleTextField:YES];
                    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                }
                else {
                    [cell hideTitle:YES];
                    [cell hideTitleTextField:NO];
                    [cell setupTextFieldView:1];
                    [cell setStreamName:streamNameString];
                    [cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
                    [cell setTitleColor:NO];
                    cell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
            }
           
            if (indexPath.row == 1) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                [cell hideSwitch:NO];
                [cell setSwitchTag:(int)(indexPath.row)];
                [cell setSwitchState:[[setupData objectForKey:@"localRecording"] boolValue]];
            }
        }
        if (indexPath.section == 1) {
            [cell setTitle:[speakSetupArray objectAtIndex:indexPath.row+2]];
            [cell hideSwitch:NO];
            [cell setSwitchTag:(int)(indexPath.row+2)];
            if (indexPath.row == 0) {
                [cell setSwitchState:![[setupData objectForKey:@"allowRecording"] boolValue]];
            }
           
            if (indexPath.row == 1) {
                [cell setSwitchState:[[setupData objectForKey:@"accessByPasscode"] boolValue]];
            }
            if (indexPath.row == 2) {
                [cell hideTitle:YES];
                [cell hideSwitch:YES];
                [cell hideTitleTextField:NO];
                
                [cell setTextFieldPlaceholder:SMLocalizedString(@"SET PASSWORD", nil)];
                [cell setupTextFieldView:2];
            }
            
            if (indexPath.row < 3) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
            }
        }

    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:NO];
        [cell hideTitleTextField:YES];


        if (indexPath.section == 0) {
            if (needsActivityIndicator) {
                [cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
                [cell hideSwitch:YES];
                [cell setTitleColor:YES];
            }
            else {
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                [cell setTitle:[server name]];
                [cell hideSwitch:YES];
                [cell setTitleColor:NO];
                
                cell.accessoryView = nil;
                cell.accessoryType = UITableViewCellAccessoryNone;
                /*
                CGRect frame = CGRectMake(0.0, 0.0, 30, 30);
                UIImageView* checkmarkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
                checkmarkView.frame = frame;
                */
                if (indexPath.row == connection.selectedStream) {
                    cell.accessoryType = UITableViewCellAccessoryCheckmark;
                }
            }
            
            if (needsActivityIndicator) { 
                CGRect frame = CGRectMake(0.0, 0.0, 20, 20);
                UIActivityIndicatorView* spinner = [[UIActivityIndicatorView alloc] initWithFrame:frame];
                [spinner startAnimating];
                spinner.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
                [spinner sizeToFit];
                spinner.autoresizingMask = (UIViewAutoresizingFlexibleLeftMargin |
                                            UIViewAutoresizingFlexibleRightMargin |
                                            UIViewAutoresizingFlexibleTopMargin |
                                            UIViewAutoresizingFlexibleBottomMargin);
                cell.accessoryView = spinner;
            }
        }
        
        if (indexPath.section == 1) {
            [cell setTitle:[translateSetupArray objectAtIndex:indexPath.row]];
            [cell hideSwitch:YES];
            if (indexPath.row == 0) {
                [cell hideTitle:YES];
                [cell hideTitleTextField:NO];
                [cell setupTextFieldView:4];
                if (streamNameString) {
                    [cell setStreamName:streamNameString];}
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
            }
        }
    }
    
    
    // RECORDER MODE
    
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:YES];
        [cell hideTitleTextField:NO];
        [cell setupTextFieldView:1];
        [cell hideSwitch:YES];
        [cell setTitle:[recorderSetupArray objectAtIndex:indexPath.row]];
        [cell setStreamName:streamNameString];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [cell setTextFieldPlaceholder:SMLocalizedString(@"SET TITLE", nil)];
    }


    /*
    // Configure the cell...
	cell.backgroundView = [[UIImageView alloc] init];	
	cell.selectedBackgroundView = [[UIImageView alloc] init];	
	
	UIImage *rowBackground;
	UIImage *selectionBackground;
    NSInteger sectionRows;
	if ([mode isEqualToString:@"LISTEN"]) {
        sectionRows = [listenSetupTable numberOfRowsInSection:[indexPath section]];}
    if ([mode isEqualToString:@"SPEAK"]) {
        sectionRows = [speakSetupTable numberOfRowsInSection:[indexPath section]];}
    if ([mode isEqualToString:@"TRANSLATE"]) {
        sectionRows = [translateSetupTable numberOfRowsInSection:[indexPath section]];}
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        sectionRows = [recorderSetupTable numberOfRowsInSection:[indexPath section]];}
	NSInteger row = [indexPath row];
    
    
    
    if (row == 0 && row == (sectionRows - 1))
	{
        rowBackground = [UIImage imageNamed:@"cells60_single.png"];
        selectionBackground = [UIImage imageNamed:@"cells60_single-sel.png"];
	}
	else if (row == 0)
	{
		rowBackground = [UIImage imageNamed:@"cells60_top.png"];
        selectionBackground = [UIImage imageNamed:@"cells60_top-sel.png"];
	}
	else if (row == (sectionRows - 1))
	{
		rowBackground = [UIImage imageNamed:@"cells60_bottom.png"];
        selectionBackground = [UIImage imageNamed:@"cells60_bottom-sel.png"];
	}
	else
	{
		rowBackground = [UIImage imageNamed:@"cells60_center.png"];
        selectionBackground = [UIImage imageNamed:@"cells60_center-sel.png"];
	}
    
    
	((UIImageView *)cell.backgroundView).image = rowBackground;
	((UIImageView *)cell.selectedBackgroundView).image = selectionBackground;
    */

	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    //AudioServicesPlaySystemSound(0x450);
    
    [listenSetupTable deselectRowAtIndexPath:[listenSetupTable indexPathForSelectedRow] animated:YES];
    [speakSetupTable deselectRowAtIndexPath:[speakSetupTable indexPathForSelectedRow] animated:YES];
    [translateSetupTable deselectRowAtIndexPath:[translateSetupTable indexPathForSelectedRow] animated:YES];

    
    
    if ([mode isEqualToString:@"LISTEN"]) {
        messageViewController = [[MessageView_iPhone alloc] initWithNibName:@"MessageView_iPhone" bundle:[NSBundle mainBundle]];
        messageViewController.delegate = self;
        
        secondViewController = [[SecondView_iPhone alloc] initWithNibName:@"SecondView_iPhone" bundle:nil];
        secondViewController.delegate = self;
        secondViewController.header = header;
        if (indexPath.section == 0) {

            if ([connection.serverList count] > 0) {

                connection.selectedStream = indexPath.row;
                [connection connect];
                
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                secondViewController.streamNameString = [server name];
               // //NSLog(@"Selected server: %@",[server name]);
                secondViewController.mode = @"LISTEN_LIVE";
                secondViewController.messageViewController = messageViewController;
                secondViewController.sessionSetupData = sessionSetupData;
                
                //NSString *wifiname =[connection currentWifiName];
                secondViewController.wifiNameString =wifiname;
                
                
                // While connecting
                
                needsActivityIndicator = YES;
                listenLiveStreamsArray = [NSMutableArray arrayWithObjects:@"Connecting...", nil];
                [listenSetupTable reloadData];
                
            }
        }
        if (indexPath.section == 2) {
            
            SavedDataView_iPhone *savedViewController = [[SavedDataView_iPhone alloc] initWithNibName:@"SavedDataView_iPhone" bundle:[NSBundle mainBundle]];
            savedViewController.header = [savedDataArray objectAtIndex:indexPath.row];
            
            if (indexPath.row == 0) {
                savedViewController.recordsArray = listenSavedStreamsArray;
            }
            if (indexPath.row == 1) {
                savedViewController.recordsArray = listenSavedRecordsArray;
            }
            
            [self.navigationController pushViewController:savedViewController animated:YES];
        }
    }
    
    /*
    if ([mode isEqualToString:@"SPEAK"]) {
        if (indexPath.section == 0 && indexPath.row == 0) {
            NSLog(@"PICK FILE");
            FilesView_iPhone *filesView_iPhone = [[FilesView_iPhone alloc] initWithNibName:@"FilesView_iPhone" bundle:[NSBundle mainBundle]];
            filesView_iPhone.delegate = self;
            [self.navigationController pushViewController:filesView_iPhone animated:YES];
            
        }
        
    }
     */
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (indexPath.section == 0) {
            if ([connection.serverList count] > 0) {
                
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                subStreamNameString = [server name];
                secondViewController.mode = @"TRANSLATE";
                secondViewController.sessionSetupData = sessionSetupData;
                
                connection.selectedStream = indexPath.row;
                //[connection connect];

                //[translateSetupTable reloadData];
                [translateSetupTable reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationAutomatic];
            }
        }
    }
}


#pragma mark -
#pragma mark OTHER

- (void)didMoveToParentViewController:(UIViewController *)parent
{
    if (![parent isEqual:self.parentViewController]) {
        //if ([mode isEqualToString:@"LISTEN"] || [mode isEqualToString:@"TRANSLATE"]) {
        //NSLog(@"Back pressed");
        setupData = nil;
        sessionSetupData = nil;
        [self closePasswordView];
        [connection disconnect];
        [connection closeByUser];
        connection.restoreConnection = NO;
        [connection.reconnectTimer invalidate];
        connection = nil;
        //}
    }
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}



@end
