//
//  FirstView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "FirstView_iPhone.h"

@interface FirstView_iPhone ()

@property (nonatomic) BOOL fromFile;
@property (nonatomic,strong) NSURL *selectedFileURL;

@property (nonatomic,strong) MBProgressHUD *hud;

@property (nonatomic,strong) NSTimer *waitTimer;
@property (nonatomic,strong) NSTimer *sessionTimer;

@end

@implementation FirstView_iPhone
@synthesize header, mode, delegate, connection;
#define IS_IPHONE5 (([[UIScreen mainScreen] bounds].size.height-568)?NO:YES)
#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]

#pragma mark -
#pragma mark LOAD


- (void)viewDidLoad
{
    [super viewDidLoad];
    
    connection = [[Connect alloc] init];
    connection.connectionDelegate = self;
    
    streamNameString = [UIDevice currentDevice].name;
    
    self.navigationItem.title = header;
    
    listenSetupTable.tintColor = BLUE_COLOR;
    speakSetupTable.tintColor = BLUE_COLOR;
    translateSetupTable.tintColor = BLUE_COLOR;
    recorderSetupTable.tintColor = BLUE_COLOR;
 
    if (IS_NOT_IOS7)
    {
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
    self.navigationItem.backBarButtonItem = backButtonItem;
        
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
    startButton.enabled = NO;
    
#ifdef TESTER
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"]) {
        self.waitTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(waitTimerAction) userInfo:nil repeats:YES];
    }
    else {
        startButton.enabled = YES;
        [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
    }
#else
    startButton.enabled = YES;
    [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];

#endif
    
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
        
        savedDataArray = [[NSMutableArray alloc] init];
        listenSavedStreamsArray = [[NSMutableArray alloc] init];
        listenSavedRecordsArray = [[NSMutableArray alloc] init];
        
        
        [self reloadSavedData];
        
        
        savedDataArray = [NSMutableArray arrayWithObjects: SMLocalizedString(@"Voice recordings", nil),SMLocalizedString(@"Streams", nil),
                          nil];
        
        
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        streamNameString = [UIDevice currentDevice].name;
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
        
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        recorderModeView.hidden = NO;
        recorderSetupTable.tableFooterView = footerView;
        
        [setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
        streamNameString = SMLocalizedString(@"Recording", nil);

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
    

    [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"localRecording"];
    [setupData setObject:[NSString stringWithFormat:@"%@", @1] forKey:@"allowRec"];
    [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"protected"];
    [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"subStream"];
    [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"corp"];
#ifdef CORPORATE
    [setupData setObject:[NSString stringWithFormat:@"%@", @1] forKey:@"corp"];
#endif
     

    votingID = 0;
    wifiname =[connection currentWifiName];
    
    
}

- (void) viewDidAppear: (BOOL) animated
{
    [connection refreshBrowser];
    [connection updateInterfaceWithReachability:connection.wifiReachability];
    wifiname =[connection currentWifiName];
    [listenSetupTable reloadData];
    [super viewDidAppear: animated];
    
}

-(void) viewWillDisappear:(BOOL)animated {
    [self.waitTimer invalidate];
}

#pragma mark -
#pragma mark METHODS


-(void) waitTimerAction {
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"]) {

    NSDate *previousSessionStop = [[NSUserDefaults standardUserDefaults] objectForKey:@"sessionStop"];
        
        NSLog(@"previousSessionStop: %@", previousSessionStop);
        
    if (previousSessionStop) {
        int timeSincePreviousStop = -[previousSessionStop timeIntervalSinceNow];
        if (timeSincePreviousStop<waitInterval) {
            startButton.enabled = NO;
            int waitRemain= waitInterval-timeSincePreviousStop;
            int minutes = waitRemain / 60;
            int seconds = waitRemain % 60;
            NSString *waitTitle = [NSString stringWithFormat:@"Wait %i:%02i ", minutes, seconds];
            [startButton setTitle:waitTitle forState:UIControlStateNormal];
        }
        else {
            [self.waitTimer invalidate];
            startButton.enabled = YES;
            [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
        }
    }
    else {
        [self.waitTimer invalidate];
        startButton.enabled = YES;
        [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
    }
    }
}

-(void) sessionTimerAction {
    //NSLog(@"sessionTimerAction");
    NSDate *sessionStart = [[NSUserDefaults standardUserDefaults] objectForKey:@"sessionStart"];
    if (sessionStart) {
        int timeSinceSessionStart = -[sessionStart timeIntervalSinceNow];
        //NSLog(@"timeSincePreviousStop: %i", timeSinceSessionStart);
        if (timeSinceSessionStart>sessionInterval) {
            [self.sessionTimer invalidate];
            CustomAlertView *storeAlert = [[CustomAlertView alloc] initWithTitle:nil
                                                                         message:SMLocalizedString(@"Session time is limited to 5 minutes",nil)
                                                                        delegate:self
                                                               cancelButtonTitle:SMLocalizedString(@"Cancel",nil)
                                                               otherButtonTitles:SMLocalizedString(@"Store",nil),
                                           nil];
            storeAlert.tag = 333;
            [storeAlert show];
            
            [secondViewController done];
            
        }
    }
}



-(void) getOnAirStatus {
    [connection updateInterfaceWithReachability:connection.wifiReachability];
}

-(void) updateWiFiStatus:(BOOL) connected withName:(NSString*) name {
    if (connected) {
        if (name) {
            wifiname = name;
        }
    }
    else {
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
            [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"localRecording"];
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
    if ([passwordField.text isEqualToString:[connection.sessionSetupData objectForKey:@"passcode"]]) {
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

- (void) setupSession
{
    [self.hud hide:YES afterDelay:0];
 /*
    if (!connection.activeSession) {
        connection.activeSession = YES;
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:secondViewController];
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;}
        
        [self presentViewController:navigationController animated:YES completion:nil];
    }
*/
    
    
    
    
#ifdef LISTENER
    BOOL corporate = [[connection.sessionSetupData objectForKey:@"corp"]  boolValue];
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
    [sessionSetupData setObject:[NSString stringWithFormat:@"%i", listenLiveLocalRecording] forKey:@"localRecording"];
    secondViewController.sessionSetupData = sessionSetupData;
    streamNameString = connection.streamName;
    
    if ([[sessionSetupData objectForKey:@"protected"] boolValue]) {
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
                
                [setupData setObject:[NSString stringWithFormat:@"%i", !myBool] forKey:@"localRecording"];
                    //NSLog (@"LocalRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"localRecording"] boolValue]]]);
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Recording", nil)];
                [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"localRecording"];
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
                    myBool = [[setupData objectForKey:@"allowRec"] boolValue];
                    [setupData setObject:[NSString stringWithFormat:@"%i", !myBool] forKey:@"allowRec"];
                    //NSLog (@"AllowRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"allowRec"] boolValue]]]);
            }
            else {
                [self showStoreAlert:SMLocalizedString(@"Forbid recording", nil)];
                [setupData setObject:[NSString stringWithFormat:@"%i", 1] forKey:@"allowRec"];
                [speakSetupTable reloadData];
            }
            break;
        }

        case 3:
        // Access by Passcode
        {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
                myBool = [[setupData objectForKey:@"protected"] boolValue];
                [setupData setObject:[NSString stringWithFormat:@"%i", !myBool] forKey:@"protected"];
                
                //NSLog(@"SET NEW VALUE FOR PROTECT: %@", [setupData objectForKey:@"protected"] );
                
                NSMutableArray *insertIndexPaths = [[NSMutableArray alloc] init];
                
                for (int ind = 1; ind <= 1; ind++) {
                    NSIndexPath *newPath = [NSIndexPath indexPathForRow:ind inSection:1];
                    [insertIndexPaths addObject:newPath];
                }
                
                if ([[setupData objectForKey:@"protected"] boolValue])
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
                [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"protected"];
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

- (void) updateMessagesList:(NSDictionary *) info
{
    [secondViewController updateMessages:info];
}

- (void)updateMessagesCounter:(NSInteger) index
{
    secondViewController.messagesCounter = index;
    
}

- (void)sendMessage: (NSDictionary *) message
{
    [connection sendTextMessage:message];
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
        UIAlertView *votingAlert = [[UIAlertView alloc] initWithTitle:votingTitle
                                                              message:votingQuestionText
                                                                delegate:self
                                                    cancelButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Yea",nil),
                                                                      SMLocalizedString(@"Nay",nil),
                                                                      nil];
        votingAlert.tag = 1;
        [votingAlert show];
    }
    else {
        UIAlertView *votingAlert = [[UIAlertView alloc] initWithTitle:votingTitle
                                                              message:votingQuestionText
                                                             delegate:self
                                                    cancelButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Yea",nil),
                                                                      SMLocalizedString(@"Nay",nil),
                                                                      SMLocalizedString(@"Abstain",nil),
                                                                      nil];
        votingAlert.tag = 1;
        [votingAlert show];
    }
    
}



- (void)alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    
    //NSLog(@"alert: %li with button: %li",alertView.tag, buttonIndex);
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
            StoreView_iPhone *storeViewController = [[StoreView_iPhone alloc] initWithNibName:@"StoreView_iPhone" bundle:[NSBundle mainBundle]];
            
            storeViewController.header = SMLocalizedString(@"Store", nil);
            [self.navigationController pushViewController:storeViewController animated:YES];
        }
    }
    
    else if (alertView.tag == 333) {
        if (buttonIndex == 1) {
            NSLog(@"Go to App store");
            [self openAppStore];
        }
    }
    
    else if (alertView.tag == 2500) {
        if (buttonIndex == 1) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];
        }
    }
}

#pragma mark - APP STORE

- (void)openAppStore {
    // Initialize Product View Controller
    SKStoreProductViewController *storeProductViewController = [[SKStoreProductViewController alloc] init];
    
    //1021092378
    // Configure View Controller
    [storeProductViewController setDelegate:self];
    [storeProductViewController loadProductWithParameters:@{SKStoreProductParameterITunesItemIdentifier : @"1021092378"} completionBlock:^(BOOL result, NSError *error) {
        if (error) {
            NSLog(@"Error %@ with User Info %@.", error, [error userInfo]);
            
        } else {
            // Present Store Product View Controller
            dispatch_async(dispatch_get_main_queue(), ^{
                [self presentViewController:storeProductViewController animated:YES completion:nil];
            });
        }
    }];
}

- (void)productViewControllerDidFinish:(SKStoreProductViewController *)viewController {
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark -


-(BOOL) checkMicPermission {
    __block BOOL res = NO;
    [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
        if (granted) {
            res = YES;
            NSLog(@"Microphone OK");
        }
        else {
            res = NO;
            NSLog(@"Microphone disabled");
            
            CustomAlertView *myAlert = [[CustomAlertView alloc] initWithTitle:@"IMPORTANT"
                                                                          message:@"Please give the application permission to use the microphone"
                                                                         delegate:self
                                                                cancelButtonTitle:@"Ok"
                                                                otherButtonTitles: SMLocalizedString(@"Settings", nil), nil];
            myAlert.tag = 2500;
            [myAlert show];
            
            
            
            //Please give the application permission to use the microphone
            //[[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];

        }
    }];
    
    return res;
}

- (IBAction) start:(id)sender
{
    if (![self checkMicPermission]) {
        return;
    }
    // ============ FOR SPEAK MODE ======================
    
    if ([mode isEqualToString:@"SPEAK"]) {
     
        
        if ([setupData objectForKey:@"passcode"]) {

        NSString * passCheck = [setupData objectForKey:@"passcode"];
        if (![setupData objectForKey:@"passcode"] || passCheck.length == 0) {
            [setupData setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"protected"];
        }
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
        
        self.hud = [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        self.hud.mode = MBProgressHUDModeIndeterminate;
        
    }
    
    // =====================================================
    /*
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        if (streamNameString == nil) {
            [setupData setObject:SMLocalizedString(@"Recording", nil) forKey:@"streamName"];
            streamNameString = SMLocalizedString(@"Recording", nil);
        }
    }
    */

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
    
    secondViewController.wifiNameString =wifiname;
    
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
    [[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    
#ifdef TESTER
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"]) {
        if ([mode isEqualToString:@"TRANSLATE"]) {
            if (subStreamNameString == nil) {return;}
        }
        startButton.enabled = NO;
        self.sessionTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(sessionTimerAction) userInfo:nil repeats:YES];
    }
#endif
    
}

- (void)done
{
    
    if ([mode isEqualToString:@"LISTEN"] || [mode isEqualToString:@"TRANSLATE"]) {
        [connection disconnect];
    }
     
	[self.delegate firstViewController:self didFirst:YES];
}

- (void)sendUdpAudioData:(NSData *) audioData
{
    [connection sendUdpAudioData:audioData];
}

- (void)recieveUdpAudioData:(NSData *) audioData
{
    if (_beginAudioTransfer == YES) {
        [secondViewController recieveUdpAudioData:audioData];
    }
    else {
        audioData= nil;
    }

}

- (void)secondViewController:(SecondView_iPhone *)secondViewController didSecond:(BOOL) second
{

#ifdef TESTER
    [self.sessionTimer invalidate];
    //self.sessionTimer = nil;
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"]) {
        self.waitTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(waitTimerAction) userInfo:nil repeats:YES];
    }
#endif
    
    connection.activeSession = NO;
    if ([mode isEqualToString:@"LISTEN"]) {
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
        [translateSetupTable reloadData];
        [connection stopServer];
        [connection disconnect];
        [connection closeByUser];
        streamNameString = [self savedStreamName];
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
    if (currentTextField.tag == 1 || currentTextField.tag == 2 || currentTextField.tag == 4) {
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
        
        NSLog(@"PASS TO SETUP: %@", [setupData objectForKey:@"passcode"]);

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
#ifdef LISTENER
            return 1;
#endif
            return 2;
        }
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        
        if (section == 0) {
            return 2;
        }
        
        if ([[setupData objectForKey:@"protected"] boolValue] == YES) {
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
                [cell setIcon:@"icon_dictaphone.png"];
                [cell setInfo:[NSString stringWithFormat:@"%lu", (unsigned long)[listenSavedRecordsArray count]]];
            }
            if (indexPath.row == 1) {
                [cell setIcon:@"icon_stream.png"];
                [cell setInfo:[NSString stringWithFormat:@"%lu", (unsigned long)[listenSavedStreamsArray count]]];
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
                [cell setSwitchState:![[setupData objectForKey:@"allowRec"] boolValue]];
                
            }
           
            if (indexPath.row == 1) {
                [cell setSwitchState:[[setupData objectForKey:@"protected"] boolValue]];
                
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
                secondViewController.mode = @"LISTEN_LIVE";
                secondViewController.messageViewController = messageViewController;
                secondViewController.sessionSetupData = sessionSetupData;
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
                savedViewController.recordsArray = listenSavedRecordsArray;
            }
            if (indexPath.row == 1) {
                savedViewController.recordsArray = listenSavedStreamsArray;
            }
            
            
            
            
            
            [self.navigationController pushViewController:savedViewController animated:YES];
        }
    }

    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (indexPath.section == 0) {
            if ([connection.serverList count] > 0) {
                
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                subStreamNameString = [server name];
                secondViewController.mode = @"TRANSLATE";
                secondViewController.sessionSetupData = sessionSetupData;
                
                connection.selectedStream = indexPath.row;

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

}



@end
