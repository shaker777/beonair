//
//  SetupView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 15.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "SetupView_iPad.h"
#import "RootView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]

@interface SetupView_iPad ()
@property (nonatomic,strong) MBProgressHUD *hud;
@end

@implementation SetupView_iPad
@synthesize header, mode;

#pragma mark -
#pragma mark LOAD
- (void)viewDidLoad
{
    [super viewDidLoad];
    
    setupTable.tintColor = BLUE_COLOR;
    
    if (IS_IOS7_AND_UP) {
        self.navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        
        self.navigationController.navigationBar.tintColor = BLUE_COLOR;
    }
    
    UIBarButtonItem *settingsButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-settings.png"]
                                                                          style:UIBarButtonItemStyleBordered target:self action:@selector(settings:)];
    
    self.navigationItem.rightBarButtonItem = settingsButtonItem;
    
    if (IS_NOT_IOS7)
    {
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
    [self.navigationItem setBackBarButtonItem:backButtonItem];
    }
    
    [[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(setupView)
												 name:@"localizationChangeNotification"
											   object:nil];
    
    _beginAudioTransfer = NO;
    
    
    header = SMLocalizedString(@"Listen",nil);
    self.navigationItem.title = header;
    
    appDelegate = (SpeakermateAppDelegate_iPad *)[[UIApplication sharedApplication] delegate];
    
    [startButton setBackgroundImage:[[UIImage imageNamed:@"button-start.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    startButton.titleLabel.shadowOffset = CGSizeMake (0,-1);
    startButton.titleLabel.shadowColor = [UIColor blackColor];
    [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
    
    connection = [[Connect alloc] init];
    connection.connectionDelegate = self;
    //[connection setupReachability];
    
    mode = @"LISTEN";
    [self refresh];
   
    listenLiveStreamsArray = [NSMutableArray arrayWithObjects:SMLocalizedString(@"Searching...",nil), nil];
    
    savedDataArray = [[NSMutableArray alloc] init];
    listenSavedStreamsArray = [[NSMutableArray alloc] init];
    listenSavedRecordsArray = [[NSMutableArray alloc] init];
    
    
    
    
    savedDataArray = [NSMutableArray arrayWithObjects: SMLocalizedString(@"Streams", nil),
                                                SMLocalizedString(@"Voice recordings", nil),
                                                nil];
    
    
    speakSetupArray = [NSArray arrayWithObjects:SMLocalizedString(@"Stream name", nil),
                       SMLocalizedString(@"Recording", nil),
                       SMLocalizedString(@"Forbid recording", nil),
                       SMLocalizedString(@"Access by passcode", nil),
                       @"12345", nil];
    
    [self reloadSavedData];
    
    translateSetupArray = [NSArray arrayWithObjects:@"", nil];
    
    recorderSetupArray = [NSArray arrayWithObjects:@"", nil];
    
    conferenceSetupArray = [NSArray arrayWithObjects: @"",nil];
    
    setupData = [[NSMutableDictionary alloc] init];
    sessionSetupData = [[NSMutableDictionary alloc] init];
    
    [self initSetup];
    
    settingsView = [[SettingsView_iPad alloc] init];
    settingsView.delegate = self;
    
    UINavigationController *settingsNavbar = [[UINavigationController alloc]  initWithRootViewController:settingsView];
    [settingsNavbar.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    /*
    if (IS_IOS7_AND_UP) {
        settingsNavbar.navigationBar.tintColor = [UIColor blackColor];
        settingsNavbar.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    */
    
    if (IS_IOS7_AND_UP) {
        settingsNavbar.navigationBar.tintColor = BLUE_COLOR;
        settingsNavbar.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    /*
    settingsNavbar.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                                            [UIColor darkGrayColor], UITextAttributeTextColor,
                                                            [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                                            [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                                            [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
    */
    self.settingsViewPopover = [[UIPopoverController alloc] initWithContentViewController:settingsNavbar];
	self.settingsViewPopover.popoverContentSize = CGSizeMake(320, 570+44);
	self.settingsViewPopover.delegate = self;
    
    [self registerForNotifications];
    
    votingID = 0;
    
    listenLiveLocalRecording = NO;
    
    //[setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
    //streamNameString = SMLocalizedString(@"Recording", nil);
    
    
    wifiname =[connection currentWifiName];

}

- (void) viewWillAppear: (BOOL) animated
{
    [connection refreshBrowser];
    [setupTable reloadData];
    [super viewWillAppear: animated];
}

#pragma mark -
#pragma mark METHODS

-(void) getOnAirStatus {
    [connection updateInterfaceWithReachability:connection.wifiReachability];
}

-(void) updateWiFiStatus:(BOOL) connected withName:(NSString*) name {
    if (connected) {
        if (name) {
            NSLog(@"NETWORK NAME: %@", name);
            wifiname = name;
        }
    }
    else {
        NSLog(@"NO WIFI!!!");
        wifiname = nil;
    }
    
    [setupTable reloadData];
    
    [audioView setOnAirStatus:connected withName:name];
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
    [setupTable reloadData];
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

    [setupTable reloadData];
}

- (void) beginAudioTransfer
{
    _beginAudioTransfer = YES;
}

-(void) setupView
{
    [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
    savedDataArray = [NSMutableArray arrayWithObjects: SMLocalizedString(@"Streams", nil),
                      SMLocalizedString(@"Voice recordings", nil),
                      nil];
    
    
    speakSetupArray = [NSArray arrayWithObjects:SMLocalizedString(@"Stream name", nil),
                       SMLocalizedString(@"Recording", nil),
                       SMLocalizedString(@"Forbid recording", nil),
                       SMLocalizedString(@"Access by passcode", nil),
                       @"12345", nil];
    
    
    
    if ([mode isEqualToString:@"LISTEN"]) {
        header = SMLocalizedString(@"Listen",nil);
        self.navigationItem.title = header;
    }
    else if ([mode isEqualToString:@"SPEAK"]) {
        header = SMLocalizedString(@"Speak",nil);
        self.navigationItem.title = header;
        if ([self savedStreamName]) {
            streamNameString = [self savedStreamName];}
        
    }
    else if ([mode isEqualToString:@"TRANSLATE"]) {
        header = SMLocalizedString(@"Listen and Speak",nil);
        self.navigationItem.title = header;
        if ([self savedStreamName]) {
            streamNameString = [self savedStreamName];}
    }
    
    else if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        header = SMLocalizedString(@"Voice recorder",nil);
        self.navigationItem.title = header;
    }
    
    else if ([mode isEqualToString:@"CONFERENCE"]) {
        header = SMLocalizedString(@"Conference",nil);
        self.navigationItem.title = header;
    }
    
    
    
    
    [setupTable reloadData];
    [self.view setNeedsDisplay];
}

-(void) initSetup
{
    [setupData setObject:@"setup" forKey:@"id"];
    [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"localRecording"];
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"allowRecording"];
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"accessByPasscode"];
    [setupData setObject:@"" forKey:@"passcode"];
    [setupData setObject:[NSNumber numberWithBool:![connection activePersonalHotspot]] forKey:@"multicast"];
    [setupData setObject:[NSNumber numberWithInt:12345] forKey:@"udpPort"];
    
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"subStream"];
    [setupData setObject:@"" forKey:@"speakerHost"];
    [setupData setObject:[NSNumber numberWithInt:0] forKey:@"speakerPort"];
    
#warning iPAD:    ADD CORP KEY HERE FOR SPEAK
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"corporate"];
#ifdef CORPORATE
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"corporate"];
#endif
    
    if ([self savedStreamName]) {
        streamNameString = [self savedStreamName];}

}

- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (restartBrowser)
                                                 name: @"UIApplicationDidBecomeActiveNotification"
                                               object: nil];
}

- (void) restartBrowser
{
    if ([mode isEqualToString:@"LISTEN"] || [mode isEqualToString:@"TRANSLATE"]) {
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
    [setupTable reloadData];
}

- (void) setupSession
{
    
    [self.hud hide:YES afterDelay:0];
    
#ifdef CLIENT
    BOOL corporate = [[connection.sessionSetupData objectForKey:@"corporate"] boolValue] ;
    if (!corporate) {
        // NSLog (@"IT'S NOT CORPORATE VERSION");
        [self updateServerList];
        needsActivityIndicator = NO;
        [setupTable reloadData];
        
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
    
    sessionSetupData = connection.sessionSetupData;
    [sessionSetupData setObject:[NSNumber numberWithBool:listenLiveLocalRecording] forKey:@"localRecording"];
    audioView.sessionSetupData = sessionSetupData;
    
    if ([[sessionSetupData objectForKey:@"accessByPasscode"] boolValue]) {
        
        passwordViewContriller = [[PasswordView_iPad alloc] initWithNibName:@"PasswordView_iPad" bundle:[NSBundle mainBundle]];
        passwordViewContriller.delegate = self;
        passwordViewContriller.password = [sessionSetupData objectForKey:@"passcode"];
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:passwordViewContriller];
        
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
        
        navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        [self presentViewController:navigationController animated:YES completion:nil];
        
    }
    else {
        if (!connection.activeSession) {
            connection.activeSession = YES;
            UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
            
            if (IS_IOS7_AND_UP) {
                navigationController.navigationBar.tintColor = BLUE_COLOR;
                navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
            }
           
            navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
            [self presentViewController:navigationController animated:YES completion:nil];
        }
    }
}

- (BOOL)disablesAutomaticKeyboardDismissal {
    return NO;
}

-(void) settings:(id)sender {
    
   // //NSLog(@"Babaka");
	// Set the sender to a UIBarButtonItem.
	UIBarButtonItem *tappedButton = (UIBarButtonItem *)sender;
	
	// If the master list popover is showing, dismiss it before presenting the popover from the bar button item.
	if (self.settingsViewPopover != nil) {
        [self.settingsViewPopover dismissPopoverAnimated:YES];
    }
	
	// If the popover is already showing from the bar button item, dismiss it. Otherwise, present it.
	if (self.settingsViewPopover.popoverVisible == NO) {
        
        
		[self.settingsViewPopover presentPopoverFromBarButtonItem:tappedButton permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
	}
	else {
		[self.settingsViewPopover dismissPopoverAnimated:YES];
	}
}

-(void) settingsDismissPopover
{
    [self.settingsViewPopover dismissPopoverAnimated:NO];
}

-(void) refresh
{
    [self.hud hide:YES afterDelay:0];
    
    self.navigationItem.title = header;
    streamNameString = nil;
    [connection disconnect];
    
    setupTable.tableHeaderView = nil;
    
    
    if ([mode isEqualToString:@"LISTEN"]) {
        setupTable.tableFooterView = nil;
        connection._mode = mode;
        [connection startBrowser];
        [listenLiveStreamsArray removeAllObjects];
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:SMLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        setupTable.tableFooterView = footerView;
        self.fromFile = NO;
        /*
        setupTable.tableHeaderView = speakSetupHeaderView;
        
        speakSetupSegmentedControl.tintColor = BLUE_COLOR;
        [speakSetupSegmentedControl setTitle:SMLocalizedString(@"Microphone", nil) forSegmentAtIndex:0];
        [speakSetupSegmentedControl setTitle:SMLocalizedString(@"File", nil) forSegmentAtIndex:1];
        [speakSetupSegmentedControl addTarget:self
                                       action:@selector(toggleView:)
                             forControlEvents:UIControlEventValueChanged];
         */
    }
    if ([mode isEqualToString:@"TRANSLATE"]) {
        setupTable.tableFooterView = footerView;
        connection._mode = mode;
        [connection startBrowser];
        [listenLiveStreamsArray removeAllObjects];
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:SMLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        setupTable.tableFooterView = footerView;
    }
    
    if ([mode isEqualToString:@"CONFERENCE"]) {
        setupTable.tableFooterView = nil;
    }
    
    if ([mode isEqualToString:@"LISTEN"] || [mode isEqualToString:@"TRANSLATE"]) {
        [connection refreshBrowser];}
    
    wifiname =[connection currentWifiName];
    //NSLog(@"WIFI NAME: %@", wifiname);
    
    
    if ([mode isEqualToString:@"SPEAK"]) {
        if ([self savedStreamName]) {
            streamNameString = [self savedStreamName];}
        
    }
    else if ([mode isEqualToString:@"TRANSLATE"]) {
        if ([self savedStreamName]) {
            streamNameString = [self savedStreamName];}
    }

    
    
    [setupTable reloadData];
    [self.view setNeedsDisplay];
}

- (void)updateServerList {
    
    
    
    needsActivityIndicator = NO;
    listenLiveStreamsArray = connection.serverList;
    
    
    if ([connection.serverList count] ==1) {
        NSNetService* server = [connection.serverList objectAtIndex:0];
        subStreamNameString = [server name];
    }
    
    
    if ([connection.serverList count] == 0) {
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:SMLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    [setupTable reloadData];    
    
}

- (void) numberOfListeners
{
    [audioView numberOfListeners:[connection.connectedSockets count]];
    voteViewController.numberOfListenersCount = (int)[connection.connectedSockets count];
    [voteViewController updateNumberOfListeners];
}

- (void) connectionStatus
{
    [audioView connectionStatus:connection.connectStatus];
}

- (void) updateMessagesList
{
    [audioView updateMessages:connection.receivedMessage];
}

- (void)updateMessagesCounter:(NSInteger) index
{
    audioView.messagesCounter = index;
    
}

- (void)sendMessage: (NSDictionary *) message
{
    [connection sendMessage:message];
}

#pragma mark Voting

- (void)sendVotingData:(NSDictionary *) newVotingData
{
    [connection sendVotingData:newVotingData];
    audioView.votingActive = YES;
    if (audioView.recievedAnswersCount >0) {
        audioView.recievedAnswersCount = 0;
    }
}

- (void)sendVotingResult:(NSDictionary *) newVotingResult
{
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
    audioView.recievedAnswersCount = audioView.recievedAnswersCount + 1;
    [audioView updateTable];
    [voteViewController updateVotingResult:connection.receivedVotingData];
}

-(void) showVotingAlert:(NSDictionary *) newVotingData
{
    NSString *votingQuestionText = [newVotingData objectForKey:@"questionText"];
    votingID = [[newVotingData objectForKey:@"votingID"] integerValue];
    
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
        //NSLog(@"bams");
    NSMutableDictionary *newAnswerObject = [[NSMutableDictionary alloc] init];
    [newAnswerObject setObject:@"votingAnswer" forKey:@"id"];
    [newAnswerObject setObject:[NSNumber numberWithInt:(int)votingID] forKey:@"votingID"];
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
        //AudioServicesPlaySystemSound(0x450);
        if (buttonIndex == 1) {
            ////NSLog(@"go to store");
            StoreView_iPad *storeViewController = [[StoreView_iPad alloc] initWithNibName:@"StoreView_iPad" bundle:[NSBundle mainBundle]];
            storeViewController.header = SMLocalizedString(@"Store", nil);
            
            UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:storeViewController];
            if (IS_IOS7_AND_UP) {
                //navigationController.navigationBar.tintColor = [UIColor whiteColor];
                //navigationController.navigationBar.barStyle = UIStatusBarStyleLightContent;
            }
            navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
            
            [self presentViewController:navigationController animated:YES completion:nil];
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
    
    
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"]) {
        if (streamNameString != nil) {
            [[NSUserDefaults standardUserDefaults] setObject:streamNameString forKey:@"lastStreamName"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
    
    
    
    // =====================================================
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        if (streamNameString == nil) {
            [setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
            streamNameString = SMLocalizedString(@"Recording", nil);
        }
    }
    
    
    messageViewController = [[MessageView_iPad alloc] initWithNibName:@"MessageView_iPad" bundle:[NSBundle mainBundle]];
    messageViewController.delegate = self;
    voteViewController = [[VoteView_iPad alloc] initWithNibName:@"VoteView_iPad" bundle:[NSBundle mainBundle]];
    voteViewController.delegate = self;
    audioView = [[AudioView_iPad alloc] initWithNibName:@"AudioView_iPad" bundle:[NSBundle mainBundle]];
    audioView.delegate = self;
    audioView.header = header;
    audioView.mode = mode;
    audioView.streamNameString = streamNameString;
    audioView.subStreamNameString = subStreamNameString;
    audioView.messageViewController = messageViewController;
    audioView.voteViewController = voteViewController;
    audioView.sessionSetupData = setupData;
    
    //NSString *wifiname =[connection currentWifiName];
    audioView.wifiNameString =wifiname;
    
    
    if (![mode isEqualToString:@"TRANSLATE"]) {
        connection.activeSession = YES;
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
        
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
                navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        [self presentViewController:navigationController animated:YES completion:nil];
    }
    // Disable lock screen
    //[[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    
}


- (void)sendUdpData:(NSData *) audioData
{
    [connection sendUdpData:audioData];
}

- (void)recieveUdpData:(NSData *) audioData
{
    if (_beginAudioTransfer == YES) {
        [audioView recieveUdpData:audioData];
    }
    else {
        audioData= nil;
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
                [setupTable reloadData];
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
                [setupTable reloadData];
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
                [setupTable reloadData];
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
                    [setupTable insertRowsAtIndexPaths:insertIndexPaths withRowAnimation:UITableViewRowAnimationBottom];
                }
                else
                {
                    [setupTable deleteRowsAtIndexPaths:insertIndexPaths withRowAnimation:UITableViewRowAnimationBottom];
                    [setupData removeObjectForKey:@"passcode"];
                }
            
                [setupTable reloadData];
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Access by passcode", nil)];
                [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"accessByPasscode"];
                [setupTable reloadData];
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
                [setupTable reloadData];
            }
            break;
        }
    }
}

- (void)showStoreAlert:(NSString *) title
{
    NSString *alertText = SMLocalizedString(@"You can add this option through in-app purchase", nil);
    CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:title
                                                                  message:alertText
                                                                 delegate:self
                                                        cancelButtonTitle:SMLocalizedString(@"Cancel",nil)
                                                        otherButtonTitles:SMLocalizedString(@"Add",nil),
                                    nil];
    votingAlert.tag = 3;
    [votingAlert show];
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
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
            [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
            streamNameString = [UIDevice currentDevice].name;
            if ([mode isEqualToString:@"VOICE_RECORDER"])
            {
                [setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
                streamNameString = SMLocalizedString(@"Recording", nil);
            }
        }
        
    }
    // Set password
    else if (currentTextField.tag == 2) {
        [setupData setValue:currentTextField.text forKey:@"passcode"];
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










- (void)audioViewController:(AudioView_iPad *)audioViewController didAudio:(BOOL) audio
{
    //[connection stopServer];
    //[self dismissViewControllerAnimated:YES completion:nil];
    
    if ([mode isEqualToString:@"LISTEN"]) {

        //listenLiveLocalRecording = NO;
        [setupTable reloadData];
        [connection disconnect];
        [connection closeByUser];
        connection.restoreConnection = NO;
        [connection.reconnectTimer invalidate];
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        [connection stopServer];
        [self initSetup];
        [setupTable reloadData];
        [self dismissViewControllerAnimated:YES completion:nil];
        
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        //[self updateServerList];
        [setupTable reloadData];
        [connection disconnect];
        [connection closeByUser];
        [self dismissViewControllerAnimated:YES completion:nil];
        
    }
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        [self dismissViewControllerAnimated:YES completion:nil];
        
    }
    //streamNameString = nil;
    [self reloadSavedData];
}

- (void)passwordViewController:(PasswordView_iPad *)passwordViewController didPass:(BOOL) pass
{
    if (pass) {
        ////NSLog(@"Ready to start");
        connection.activeSession = YES;
        [self dismissViewControllerAnimated:NO completion:nil];
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
        if (IS_IOS7_AND_UP) {
            //navigationController.navigationBar.tintColor = [UIColor whiteColor];
            //navigationController.navigationBar.barStyle = UIStatusBarStyleLightContent;
        }
        navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        [self presentViewController:navigationController animated:YES completion:nil];
    }
    else {
        ////NSLog(@"Just close");
        [self refresh];
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}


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
    if ([mode isEqualToString:@"TRANSLATE"])
    {
        return 1;//[translateSetupArray count];
    }
    //return [conferenceSetupArray count];
    return 0;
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
                    //[cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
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
            
            if (indexPath.row < 2) {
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
    
    

	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    //AudioServicesPlaySystemSound(0x450);
    
    [setupTable deselectRowAtIndexPath:[setupTable indexPathForSelectedRow] animated:YES];
    
    if ([mode isEqualToString:@"LISTEN"]) {
        messageViewController = [[MessageView_iPad alloc] initWithNibName:@"MessageView_iPad" bundle:[NSBundle mainBundle]];
        messageViewController.delegate = self;
        
        audioView = [[AudioView_iPad alloc] initWithNibName:@"AudioView_iPad" bundle:[NSBundle mainBundle]];
        audioView.delegate = self;
        audioView.header = header;
        if (indexPath.section == 0) {
            if ([connection.serverList count] > 0) {
                
                connection.selectedStream = indexPath.row;
                [connection connect];
                
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                audioView.streamNameString = [server name];
                // //NSLog(@"Selected server: %@",[server name]);
                audioView.mode = @"LISTEN_LIVE";
                audioView.messageViewController = messageViewController;
                audioView.sessionSetupData = sessionSetupData;
                //NSString *wifiname =[connection currentWifiName];
                audioView.wifiNameString =wifiname;
                
                // While connecting
                
                needsActivityIndicator = YES;
                listenLiveStreamsArray = [NSMutableArray arrayWithObjects:@"Connecting...", nil];
                [setupTable reloadData];
                
            }
        }
        if (indexPath.section == 2) {
            
            SavedDataView_iPad *savedViewController = [[SavedDataView_iPad alloc] initWithNibName:@"SavedDataView_iPad" bundle:[NSBundle mainBundle]];
            savedViewController.header = [savedDataArray objectAtIndex:indexPath.row];
            
            if (indexPath.row == 0) {
                savedViewController.recordsArray = listenSavedStreamsArray;
            }
            if (indexPath.row == 1) {
                savedViewController.recordsArray = listenSavedRecordsArray;
            }
            
            [appDelegate.detailNav pushViewController:savedViewController animated:YES];
        }
    }
    /*
    if ([mode isEqualToString:@"SPEAK"]) {
        if (indexPath.section == 0 && indexPath.row == 0) {
            NSLog(@"PICK FILE");
            FilesView_iPad *filesView_iPhone = [[FilesView_iPad alloc] initWithNibName:@"FilesView_iPad" bundle:[NSBundle mainBundle]];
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
                audioView.mode = @"TRANSLATE";
                audioView.sessionSetupData = sessionSetupData;
                
                connection.selectedStream = indexPath.row;
                //[connection connect];
                
                //[setupTable reloadData];
                [setupTable reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationAutomatic];
            }
        }
    }

}




- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Split view support

- (void)splitViewController: (UISplitViewController*)svc willHideViewController:(UIViewController *)aViewController withBarButtonItem:(UIBarButtonItem*)barButtonItem forPopoverController: (UIPopoverController*)pc {
    /*
    barButtonItem.title = @"Master List";
    NSMutableArray *items = [[self.toolbar items] mutableCopy];
    [items insertObject:barButtonItem atIndex:0];
    [self.toolbar setItems:items animated:YES];
    self.mainPopoverController = pc;
     */
}

// Called when the view is shown again in the split view, invalidating the button and popover controller.
- (void)splitViewController: (UISplitViewController*)svc willShowViewController:(UIViewController *)aViewController invalidatingBarButtonItem:(UIBarButtonItem *)barButtonItem {
    /*
    NSMutableArray *items = [[self.toolbar items] mutableCopy];
    [items removeObjectAtIndex:0];
    [self.toolbar setItems:items animated:YES];
    self.mainPopoverController = nil;
     */
}

// Called when the hidden view controller is about to be displayed in a popover.
- (void)splitViewController:(UISplitViewController*)svc popoverController:(UIPopoverController*)pc willPresentViewController:(UIViewController *)aViewController {
    /*
	// Check to see if the popover presented from the "Tap" UIBarButtonItem is visible.
	if ([self.barButtonItemPopover isPopoverVisible]) {
		// Dismiss the popover.
        [self.barButtonItemPopover dismissPopoverAnimated:YES];
    }
     */
}

- (BOOL)splitViewController:(UISplitViewController *)svc
   shouldHideViewController:(UIViewController *)vc
              inOrientation:(UIInterfaceOrientation)orientation
{
    //return UIInterfaceOrientationIsPortrait(orientation);
    return NO;
}


#pragma mark - Rotation support

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
	/*
    // If the detail popover is presented, dismiss it.
	if (self.detailViewPopover != nil) {
		[self.detailViewPopover dismissPopoverAnimated:YES];
	}
     */
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    /*
	// If the last button tapped is not nil, present the popover from that button.
	if (self.lastTappedButton != nil) {
		[self showPopover:self.lastTappedButton];
	}
     */
}

// Ensure that the view controller supports rotation and that the split view can
// therefore show in both portrait and landscape.
//
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
    
    return YES;
}


@end
